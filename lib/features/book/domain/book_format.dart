/// Physical format of a printed book.
///
/// All sizes are in millimetres. The "trim" is the final page once cut,
/// the "bleed" is the extra margin printed around it and cut away, and the
/// "safe" margin is where text and important content must stay inside.
class BookFormat {
  final String id;
  final double trimWidthMm;
  final double trimHeightMm;
  final double bleedMm;
  final double safeMarginMm;

  /// Minimum and maximum number of interior pages the printer accepts.
  final int minPages;
  final int maxPages;

  /// Interior page count must be a multiple of this value (sheets are
  /// printed recto verso).
  final int pageMultiple;

  const BookFormat({
    required this.id,
    required this.trimWidthMm,
    required this.trimHeightMm,
    required this.bleedMm,
    required this.safeMarginMm,
    required this.minPages,
    required this.maxPages,
    required this.pageMultiple,
  });

  double get pageWidthWithBleedMm => trimWidthMm + 2 * bleedMm;
  double get pageHeightWithBleedMm => trimHeightMm + 2 * bleedMm;

  /// Number of interior pages to print for [contentPages] pages of content:
  /// at least [minPages], rounded up to [pageMultiple].
  int printedPageCount(int contentPages) {
    var count = contentPages < minPages ? minPages : contentPages;
    final rest = count % pageMultiple;
    if (rest != 0) count += pageMultiple - rest;
    return count;
  }

  bool fits(int contentPages) => contentPages <= maxPages;
}

/// Square 20x20 cm hardcover, the launch format.
///
/// TODO(print): confirm bleed, page limits and multiple against the
/// printer's product spec (Gelato photobook template) before launch.
const BookFormat squareHardcover20 = BookFormat(
  id: 'square_20_hardcover',
  trimWidthMm: 200,
  trimHeightMm: 200,
  bleedMm: 3,
  safeMarginMm: 10,
  minPages: 24,
  maxPages: 200,
  pageMultiple: 2,
);

const double mmPerInch = 25.4;

/// Resolution reached when [pixels] are printed across [millimetres].
double effectiveDpi(int pixels, double millimetres) {
  if (millimetres <= 0) return 0;
  return pixels / (millimetres / mmPerInch);
}
