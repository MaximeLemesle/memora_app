/// Prices of the printed book. Amounts are in euro cents, VAT included
/// (the business is under the VAT franchise, so no VAT is added).
///
/// The server computes the price again from the same rules before charging:
/// see functions/src/pricing.ts. Both must stay in step, and the shared
/// cases in test/fixtures/pricing_cases.json check it.
class PricingConfig {
  /// Price of one book with [includedPages] interior pages, delivery in
  /// France included.
  final int basePriceCents;
  final int includedPages;

  /// Price of each block of [extraPagesBlock] pages beyond the included ones.
  final int extraBlockPriceCents;
  final int extraPagesBlock;

  /// Discount on every copy when ordering 2 copies, and 3 copies or more.
  final int twoCopiesDiscountPercent;
  final int threeCopiesDiscountPercent;

  /// Discount on the first order of a customer.
  final int firstOrderDiscountPercent;

  /// Price of the HD PDF export (in-app purchase, set in App Store Connect;
  /// shown here for display only).
  final int pdfExportPriceCents;

  const PricingConfig({
    required this.basePriceCents,
    required this.includedPages,
    required this.extraBlockPriceCents,
    required this.extraPagesBlock,
    required this.twoCopiesDiscountPercent,
    required this.threeCopiesDiscountPercent,
    required this.firstOrderDiscountPercent,
    required this.pdfExportPriceCents,
  });
}

/// TODO(pricing): confirm with the Gelato quote and the test order.
/// The extra page price and the first order discount are placeholders.
const PricingConfig launchPricing = PricingConfig(
  basePriceCents: 4400,
  includedPages: 24,
  extraBlockPriceCents: 150,
  extraPagesBlock: 2,
  twoCopiesDiscountPercent: 10,
  threeCopiesDiscountPercent: 15,
  firstOrderDiscountPercent: 0,
  pdfExportPriceCents: 499,
);

class PriceQuote {
  final int pages;
  final int copies;
  final int unitPriceCents;
  final int copiesDiscountCents;
  final int firstOrderDiscountCents;
  final int totalCents;

  const PriceQuote({
    required this.pages,
    required this.copies,
    required this.unitPriceCents,
    required this.copiesDiscountCents,
    required this.firstOrderDiscountCents,
    required this.totalCents,
  });

  int get subtotalCents => unitPriceCents * copies;
}

class BookPricing {
  final PricingConfig config;

  const BookPricing([this.config = launchPricing]);

  /// Price of one copy of a book of [pages] printed interior pages.
  int unitPrice(int pages) {
    final extraPages = pages - config.includedPages;
    if (extraPages <= 0) return config.basePriceCents;
    final blocks =
        (extraPages + config.extraPagesBlock - 1) ~/ config.extraPagesBlock;
    return config.basePriceCents + blocks * config.extraBlockPriceCents;
  }

  int copiesDiscountPercent(int copies) {
    if (copies >= 3) return config.threeCopiesDiscountPercent;
    if (copies == 2) return config.twoCopiesDiscountPercent;
    return 0;
  }

  PriceQuote quote({
    required int pages,
    int copies = 1,
    bool firstOrder = false,
  }) {
    if (copies < 1) throw ArgumentError.value(copies, 'copies', 'must be >= 1');
    final unit = unitPrice(pages);
    final subtotal = unit * copies;
    final copiesDiscount = _percent(subtotal, copiesDiscountPercent(copies));
    final afterCopies = subtotal - copiesDiscount;
    final firstDiscount = firstOrder
        ? _percent(afterCopies, config.firstOrderDiscountPercent)
        : 0;
    return PriceQuote(
      pages: pages,
      copies: copies,
      unitPriceCents: unit,
      copiesDiscountCents: copiesDiscount,
      firstOrderDiscountCents: firstDiscount,
      totalCents: afterCopies - firstDiscount,
    );
  }

  static int _percent(int amount, int percent) =>
      (amount * percent / 100).round();
}

/// "44,00 €" style formatting, without depending on the device locale.
String formatEuros(int cents) {
  final euros = cents ~/ 100;
  final rest = (cents % 100).toString().padLeft(2, '0');
  return '$euros,$rest\u00a0€';
}
