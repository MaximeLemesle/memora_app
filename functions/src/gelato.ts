// Gelato order API v4. Docs: https://dashboard.gelato.com/docs/orders/v4/create/
//
// TODO(print): before the first real order, check against the docs and a
// draft order: the photobook productUid for 20x20 hardcover, the file types
// expected for interior and cover, and the shipment method. Orders are
// created as drafts (never printed) until GELATO_ORDER_TYPE is "order".

import { OrderStatus, Shipping } from "./orders";

export const GELATO_ORDERS_URL = "https://order.gelatoapis.com/v4/orders";

export interface GelatoConfig {
  productUid: string;
  orderType: "draft" | "order";
}

export interface GelatoOrderInput {
  orderId: string;
  uid: string;
  copies: number;
  pageCount: number;
  interiorUrl: string;
  coverUrl: string;
  shipping: Shipping;
}

export function buildGelatoOrder(input: GelatoOrderInput, config: GelatoConfig) {
  const s = input.shipping;
  return {
    orderType: config.orderType,
    orderReferenceId: input.orderId,
    customerReferenceId: input.uid,
    currency: "EUR",
    items: [
      {
        itemReferenceId: `${input.orderId}-book`,
        productUid: config.productUid,
        quantity: input.copies,
        pageCount: input.pageCount,
        files: [
          { type: "default", url: input.interiorUrl },
          { type: "cover", url: input.coverUrl },
        ],
      },
    ],
    shippingAddress: {
      firstName: s.firstName,
      lastName: s.lastName,
      addressLine1: s.addressLine1,
      ...(s.addressLine2 ? { addressLine2: s.addressLine2 } : {}),
      city: s.city,
      postCode: s.postCode,
      country: s.country,
      email: s.email,
      phone: s.phone,
    },
  };
}

export async function createGelatoOrder(
  body: ReturnType<typeof buildGelatoOrder>,
  apiKey: string,
  fetchImpl: typeof fetch = fetch,
): Promise<{ id: string; fulfillmentStatus?: string }> {
  const response = await fetchImpl(GELATO_ORDERS_URL, {
    method: "POST",
    headers: { "Content-Type": "application/json", "X-API-KEY": apiKey },
    body: JSON.stringify(body),
  });
  const text = await response.text();
  if (!response.ok) throw new Error(`Gelato ${response.status}: ${text.slice(0, 500)}`);
  return JSON.parse(text);
}

/** Maps a Gelato fulfillment status to ours. Unknown values return null. */
export function mapGelatoStatus(status: string | undefined): OrderStatus | null {
  switch ((status ?? "").toLowerCase()) {
    case "created":
    case "uploading":
    case "passed":
    case "pending_approval":
    case "printed":
    case "in_production":
      return OrderStatus.inProduction;
    case "shipped":
      return OrderStatus.shipped;
    case "delivered":
      return OrderStatus.delivered;
    case "canceled":
    case "cancelled":
      return OrderStatus.canceled;
    case "failed":
    case "not_connected":
      return OrderStatus.failed;
    default:
      return null;
  }
}

/** Order of statuses, so a late webhook never moves an order backwards. */
const rank: Record<string, number> = {
  pending_payment: 0,
  paid: 1,
  in_production: 2,
  shipped: 3,
  delivered: 4,
  failed: 5,
  canceled: 5,
};

export function isForward(from: string, to: string): boolean {
  return (rank[to] ?? -1) > (rank[from] ?? -1);
}

/** Pulls the first tracking URL out of a Gelato webhook payload. */
export function findTrackingUrl(payload: unknown): string | undefined {
  const p = payload as { trackingUrl?: string; items?: { fulfillments?: { trackingUrl?: string }[] }[] };
  if (p?.trackingUrl) return p.trackingUrl;
  for (const item of p?.items ?? []) {
    for (const f of item.fulfillments ?? []) {
      if (f.trackingUrl) return f.trackingUrl;
    }
  }
  return undefined;
}
