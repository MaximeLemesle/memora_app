// Memora backend: printed book orders.
//
// App -> createOrder (price computed here, Stripe PaymentIntent)
// Stripe -> stripeWebhook (payment confirmed -> Gelato order)
// Gelato -> gelatoWebhook (production and shipping status)
//
// Secrets live in Secret Manager, never in the repository:
//   firebase functions:secrets:set STRIPE_SECRET_KEY
//   firebase functions:secrets:set STRIPE_WEBHOOK_SECRET
//   firebase functions:secrets:set GELATO_API_KEY
//   firebase functions:secrets:set GELATO_WEBHOOK_TOKEN

import { initializeApp } from "firebase-admin/app";
import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { defineSecret, defineString } from "firebase-functions/params";
import { logger, setGlobalOptions } from "firebase-functions/v2";
import { HttpsError, onCall, onRequest } from "firebase-functions/v2/https";
import { PDFDocument } from "pdf-lib";
import Stripe from "stripe";

import { buildGelatoOrder, createGelatoOrder, findTrackingUrl, isForward, mapGelatoStatus } from "./gelato";
import { OrderStatus, parseCreateOrder, paidStatuses } from "./orders";
import { quote } from "./pricing";

initializeApp();
setGlobalOptions({ region: "europe-west1", maxInstances: 10 });

const STRIPE_SECRET_KEY = defineSecret("STRIPE_SECRET_KEY");
const STRIPE_WEBHOOK_SECRET = defineSecret("STRIPE_WEBHOOK_SECRET");
const GELATO_API_KEY = defineSecret("GELATO_API_KEY");
const GELATO_WEBHOOK_TOKEN = defineSecret("GELATO_WEBHOOK_TOKEN");
const GELATO_PRODUCT_UID = defineString("GELATO_PRODUCT_UID");
// "draft" until the test order is validated: drafts are never printed.
const GELATO_ORDER_TYPE = defineString("GELATO_ORDER_TYPE", { default: "draft" });

const db = () => getFirestore();
const stripe = () => new Stripe(STRIPE_SECRET_KEY.value());

/** Counts the pages of an uploaded PDF, so the price never trusts the app. */
async function pdfPageCount(path: string): Promise<number> {
  const [bytes] = await getStorage().bucket().file(path).download();
  const pdf = await PDFDocument.load(bytes, { updateMetadata: false });
  return pdf.getPageCount();
}

export const createOrder = onCall(
  { secrets: [STRIPE_SECRET_KEY], memory: "1GiB", timeoutSeconds: 120, enforceAppCheck: false },
  async (request) => {
    const uid = request.auth?.uid;
    if (!uid) throw new HttpsError("unauthenticated", "Sign in first.");

    let input;
    try {
      input = parseCreateOrder(request.data, uid);
    } catch (e) {
      throw new HttpsError("invalid-argument", (e as Error).message);
    }

    const album = await db().collection("albums").doc(input.albumId).get();
    if (!album.exists || album.get("owner_id") !== uid) {
      throw new HttpsError("permission-denied", "This album is not yours.");
    }

    const bucket = getStorage().bucket();
    const [[interiorExists], [coverExists]] = await Promise.all([
      bucket.file(input.interiorPath).exists(),
      bucket.file(input.coverPath).exists(),
    ]);
    if (!interiorExists || !coverExists) throw new HttpsError("failed-precondition", "Print files are missing.");

    const pages = await pdfPageCount(input.interiorPath);
    if (pages !== input.pageCount) {
      throw new HttpsError("invalid-argument", `The PDF has ${pages} pages, not ${input.pageCount}.`);
    }

    const previous = await db()
      .collection("orders")
      .where("uid", "==", uid)
      .where("status", "in", paidStatuses)
      .limit(1)
      .get();
    const firstOrder = previous.empty;
    const price = quote(pages, input.copies, firstOrder);

    const intent = await stripe().paymentIntents.create(
      {
        amount: price.totalCents,
        currency: "eur",
        automatic_payment_methods: { enabled: true },
        receipt_email: input.shipping.email,
        description: `Livre Memora « ${input.title} » (${pages} pages × ${input.copies})`,
        metadata: { orderId: input.orderId, uid },
      },
      { idempotencyKey: `order-${input.orderId}` },
    );

    await db().collection("orders").doc(input.orderId).set({
      uid,
      album_id: input.albumId,
      title: input.title,
      copies: input.copies,
      page_count: pages,
      amount_cents: price.totalCents,
      unit_price_cents: price.unitPriceCents,
      copies_discount_cents: price.copiesDiscountCents,
      first_order_discount_cents: price.firstOrderDiscountCents,
      first_order: firstOrder,
      currency: "eur",
      status: OrderStatus.pendingPayment,
      shipping: input.shipping,
      interior_path: input.interiorPath,
      cover_path: input.coverPath,
      payment_intent_id: intent.id,
      created_at: FieldValue.serverTimestamp(),
    });

    return { clientSecret: intent.client_secret, amountCents: price.totalCents };
  },
);

/** Sends a paid order to the printer. Safe to call twice: a second call
 *  finds gelato_order_id already set and stops. */
async function sendToPrinter(orderId: string): Promise<void> {
  const ref = db().collection("orders").doc(orderId);
  const order = (await ref.get()).data();
  if (!order || order.gelato_order_id) return;

  const bucket = getStorage().bucket();
  const expires = Date.now() + 7 * 24 * 3600 * 1000;
  const [[interiorUrl], [coverUrl]] = await Promise.all([
    bucket.file(order.interior_path).getSignedUrl({ action: "read", expires }),
    bucket.file(order.cover_path).getSignedUrl({ action: "read", expires }),
  ]);

  const orderType = GELATO_ORDER_TYPE.value() === "order" ? "order" : "draft";
  const body = buildGelatoOrder(
    {
      orderId,
      uid: order.uid,
      copies: order.copies,
      pageCount: order.page_count,
      interiorUrl,
      coverUrl,
      shipping: order.shipping,
    },
    { productUid: GELATO_PRODUCT_UID.value(), orderType },
  );

  try {
    const created = await createGelatoOrder(body, GELATO_API_KEY.value());
    await ref.update({
      gelato_order_id: created.id,
      gelato_order_type: orderType,
      sent_to_printer_at: FieldValue.serverTimestamp(),
    });
  } catch (e) {
    // The customer has paid: this needs a human. The log line is the alert
    // (see SETUP.md, log-based alert on "PRINTER_ORDER_FAILED").
    logger.error("PRINTER_ORDER_FAILED", { orderId, error: (e as Error).message });
    await ref.update({ status: OrderStatus.failed, error: (e as Error).message });
  }
}

export const stripeWebhook = onRequest(
  { secrets: [STRIPE_SECRET_KEY, STRIPE_WEBHOOK_SECRET, GELATO_API_KEY] },
  async (req, res) => {
    let event: Stripe.Event;
    try {
      event = stripe().webhooks.constructEvent(
        req.rawBody,
        req.headers["stripe-signature"] as string,
        STRIPE_WEBHOOK_SECRET.value(),
      );
    } catch (e) {
      logger.warn("stripe signature", (e as Error).message);
      res.status(400).send("bad signature");
      return;
    }

    if (event.type === "payment_intent.succeeded") {
      const intent = event.data.object as Stripe.PaymentIntent;
      const orderId = intent.metadata.orderId;
      if (orderId) {
        const ref = db().collection("orders").doc(orderId);
        const moved = await db().runTransaction(async (tx) => {
          const snap = await tx.get(ref);
          if (!snap.exists || snap.get("status") !== OrderStatus.pendingPayment) return false;
          if (snap.get("amount_cents") !== intent.amount_received) {
            logger.error("AMOUNT_MISMATCH", { orderId, expected: snap.get("amount_cents"), got: intent.amount_received });
          }
          tx.update(ref, { status: OrderStatus.paid, paid_at: FieldValue.serverTimestamp() });
          return true;
        });
        // order_paid: the funnel's last step, counted from Firestore
        // (orders with paid_at), the only source that sees real payments.
        if (moved) await sendToPrinter(orderId);
      }
    } else if (event.type === "charge.refunded") {
      const charge = event.data.object as Stripe.Charge;
      const intentId = typeof charge.payment_intent === "string" ? charge.payment_intent : charge.payment_intent?.id;
      if (intentId && charge.refunded) {
        const found = await db().collection("orders").where("payment_intent_id", "==", intentId).limit(1).get();
        if (!found.empty) await found.docs[0].ref.update({ status: OrderStatus.canceled, refunded_at: FieldValue.serverTimestamp() });
      }
    }
    res.json({ received: true });
  },
);

export const gelatoWebhook = onRequest({ secrets: [GELATO_WEBHOOK_TOKEN] }, async (req, res) => {
  // Gelato webhooks carry no signature: the URL holds a secret token
  // (…/gelatoWebhook?token=…), compared here.
  if (req.method !== "POST" || req.query.token !== GELATO_WEBHOOK_TOKEN.value()) {
    res.status(403).send("forbidden");
    return;
  }
  const payload = req.body ?? {};
  const orderId: string | undefined = payload.orderReferenceId;
  if (!orderId) {
    res.json({ ignored: true });
    return;
  }
  const ref = db().collection("orders").doc(orderId);
  const snap = await ref.get();
  if (!snap.exists) {
    res.json({ ignored: true });
    return;
  }
  const update: Record<string, unknown> = { gelato_last_event: payload.event ?? null, updated_at: FieldValue.serverTimestamp() };
  const next = mapGelatoStatus(payload.fulfillmentStatus);
  if (next && isForward(snap.get("status"), next)) update.status = next;
  const tracking = findTrackingUrl(payload);
  if (tracking) update.tracking_url = tracking;
  await ref.update(update);
  res.json({ received: true });
});
