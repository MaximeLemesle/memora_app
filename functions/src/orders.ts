// Order model shared with lib/features/book/domain/order.dart.

export const OrderStatus = {
  pendingPayment: "pending_payment",
  paid: "paid",
  inProduction: "in_production",
  shipped: "shipped",
  delivered: "delivered",
  failed: "failed",
  canceled: "canceled",
} as const;
export type OrderStatus = (typeof OrderStatus)[keyof typeof OrderStatus];

export const paidStatuses: OrderStatus[] = [
  OrderStatus.paid,
  OrderStatus.inProduction,
  OrderStatus.shipped,
  OrderStatus.delivered,
];

export const MAX_COPIES = 10;
export const MIN_PAGES = 24;
export const MAX_PAGES = 200;

export interface Shipping {
  firstName: string;
  lastName: string;
  addressLine1: string;
  addressLine2?: string;
  postCode: string;
  city: string;
  country: "FR";
  email: string;
  phone: string;
}

export interface CreateOrderInput {
  orderId: string;
  albumId: string;
  title: string;
  copies: number;
  pageCount: number;
  interiorPath: string;
  coverPath: string;
  shipping: Shipping;
}

/** Mainland France only at launch: 01 to 95, Corsica included. */
export function isMainlandPostCode(value: string): boolean {
  if (!/^\d{5}$/.test(value)) return false;
  const dept = Number(value.slice(0, 2));
  return dept >= 1 && dept <= 95;
}

function text(value: unknown, field: string, max = 200, optional = false): string {
  if (value === undefined || value === null || value === "") {
    if (optional) return "";
    throw new Error(`${field} is required`);
  }
  if (typeof value !== "string") throw new Error(`${field} must be a string`);
  const v = value.trim();
  if (!optional && v.length === 0) throw new Error(`${field} is required`);
  if (v.length > max) throw new Error(`${field} is too long`);
  return v;
}

/** Validates the callable payload. Throws an Error with a readable message. */
export function parseCreateOrder(data: unknown, uid: string): CreateOrderInput {
  if (typeof data !== "object" || data === null) throw new Error("invalid payload");
  const d = data as Record<string, unknown>;
  const orderId = text(d.orderId, "orderId", 64);
  if (!/^[0-9a-f-]{36}$/i.test(orderId)) throw new Error("orderId must be a uuid");
  const copies = Number(d.copies);
  if (!Number.isInteger(copies) || copies < 1 || copies > MAX_COPIES) throw new Error("copies out of range");
  const pageCount = Number(d.pageCount);
  if (!Number.isInteger(pageCount) || pageCount < MIN_PAGES || pageCount > MAX_PAGES || pageCount % 2 !== 0) {
    throw new Error("pageCount out of range");
  }
  const folder = `orders/${uid}/${orderId}/`;
  const interiorPath = text(d.interiorPath, "interiorPath", 300);
  const coverPath = text(d.coverPath, "coverPath", 300);
  if (interiorPath !== `${folder}interior.pdf` || coverPath !== `${folder}cover.pdf`) {
    throw new Error("print files must be in the order folder");
  }

  const s = (d.shipping ?? {}) as Record<string, unknown>;
  const postCode = text(s.postCode, "postCode", 5);
  if (!isMainlandPostCode(postCode)) throw new Error("delivery is limited to mainland France");
  const email = text(s.email, "email", 254);
  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) throw new Error("invalid email");

  return {
    orderId,
    albumId: text(d.albumId, "albumId", 64),
    title: text(d.title, "title", 120),
    copies,
    pageCount,
    interiorPath,
    coverPath,
    shipping: {
      firstName: text(s.firstName, "firstName", 80),
      lastName: text(s.lastName, "lastName", 80),
      addressLine1: text(s.addressLine1, "addressLine1", 120),
      addressLine2: text(s.addressLine2, "addressLine2", 120, true) || undefined,
      postCode,
      city: text(s.city, "city", 80),
      country: "FR",
      email,
      phone: text(s.phone, "phone", 30),
    },
  };
}
