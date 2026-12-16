import { test } from "node:test";
import assert from "node:assert/strict";

import { buildGelatoOrder, findTrackingUrl, isForward, mapGelatoStatus } from "../src/gelato";
import { isMainlandPostCode, parseCreateOrder } from "../src/orders";

const uid = "user1";
const orderId = "0b7c6a4e-1f2d-4c3b-9a8e-7d6c5b4a3f21";
const valid = {
  orderId,
  albumId: "album1",
  title: "Été 2024",
  copies: 2,
  pageCount: 24,
  interiorPath: `orders/${uid}/${orderId}/interior.pdf`,
  coverPath: `orders/${uid}/${orderId}/cover.pdf`,
  shipping: {
    firstName: "Camille",
    lastName: "Martin",
    addressLine1: "1 rue de la Paix",
    postCode: "49000",
    city: "Angers",
    email: "camille@example.com",
    phone: "0600000000",
  },
};

test("a valid order parses", () => {
  const parsed = parseCreateOrder(valid, uid);
  assert.equal(parsed.copies, 2);
  assert.equal(parsed.shipping.country, "FR");
});

test("files outside the user's order folder are refused", () => {
  assert.throws(() => parseCreateOrder({ ...valid, interiorPath: `orders/other/${orderId}/interior.pdf` }, uid));
});

test("odd or too small page counts are refused", () => {
  assert.throws(() => parseCreateOrder({ ...valid, pageCount: 25 }, uid));
  assert.throws(() => parseCreateOrder({ ...valid, pageCount: 20 }, uid));
});

test("overseas and foreign post codes are refused", () => {
  assert.equal(isMainlandPostCode("49000"), true);
  assert.equal(isMainlandPostCode("20000"), true);
  assert.equal(isMainlandPostCode("97400"), false);
  assert.equal(isMainlandPostCode("1000"), false);
  assert.throws(() => parseCreateOrder({ ...valid, shipping: { ...valid.shipping, postCode: "97400" } }, uid));
});

test("Gelato payload carries the order reference and page count", () => {
  const body = buildGelatoOrder(
    { orderId, uid, copies: 2, pageCount: 24, interiorUrl: "https://i", coverUrl: "https://c", shipping: parseCreateOrder(valid, uid).shipping },
    { productUid: "photobook_test", orderType: "draft" },
  );
  assert.equal(body.orderType, "draft");
  assert.equal(body.orderReferenceId, orderId);
  assert.equal(body.items[0].pageCount, 24);
  assert.equal(body.items[0].quantity, 2);
  assert.equal("addressLine2" in body.shippingAddress, false);
});

test("statuses only move forward", () => {
  assert.equal(mapGelatoStatus("shipped"), "shipped");
  assert.equal(mapGelatoStatus("whatever"), null);
  assert.equal(isForward("shipped", "in_production"), false);
  assert.equal(isForward("paid", "in_production"), true);
});

test("tracking url is found in items", () => {
  assert.equal(findTrackingUrl({ items: [{ fulfillments: [{ trackingUrl: "https://t" }] }] }), "https://t");
});
