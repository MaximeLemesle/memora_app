// Mirror of lib/features/book/domain/pricing.dart. The app shows the
// price, this file charges it. test/fixtures/pricing_cases.json keeps both
// in step: change the two files and the fixture together.

export interface PricingConfig {
  basePriceCents: number;
  includedPages: number;
  extraBlockPriceCents: number;
  extraPagesBlock: number;
  twoCopiesDiscountPercent: number;
  threeCopiesDiscountPercent: number;
  firstOrderDiscountPercent: number;
}

// TODO(pricing): confirm with the printer quote and the test order.
export const launchPricing: PricingConfig = {
  basePriceCents: 4400,
  includedPages: 24,
  extraBlockPriceCents: 150,
  extraPagesBlock: 2,
  twoCopiesDiscountPercent: 10,
  threeCopiesDiscountPercent: 15,
  firstOrderDiscountPercent: 0,
};

export interface PriceQuote {
  pages: number;
  copies: number;
  unitPriceCents: number;
  copiesDiscountCents: number;
  firstOrderDiscountCents: number;
  totalCents: number;
}

export function unitPrice(pages: number, c: PricingConfig = launchPricing): number {
  const extra = pages - c.includedPages;
  if (extra <= 0) return c.basePriceCents;
  return c.basePriceCents + Math.ceil(extra / c.extraPagesBlock) * c.extraBlockPriceCents;
}

export function copiesDiscountPercent(copies: number, c: PricingConfig = launchPricing): number {
  if (copies >= 3) return c.threeCopiesDiscountPercent;
  if (copies === 2) return c.twoCopiesDiscountPercent;
  return 0;
}

export function quote(
  pages: number,
  copies: number,
  firstOrder: boolean,
  c: PricingConfig = launchPricing,
): PriceQuote {
  if (!Number.isInteger(copies) || copies < 1) throw new Error("copies must be >= 1");
  const unit = unitPrice(pages, c);
  const subtotal = unit * copies;
  const copiesDiscount = Math.round((subtotal * copiesDiscountPercent(copies, c)) / 100);
  const afterCopies = subtotal - copiesDiscount;
  const firstDiscount = firstOrder ? Math.round((afterCopies * c.firstOrderDiscountPercent) / 100) : 0;
  return {
    pages,
    copies,
    unitPriceCents: unit,
    copiesDiscountCents: copiesDiscount,
    firstOrderDiscountCents: firstDiscount,
    totalCents: afterCopies - firstDiscount,
  };
}
