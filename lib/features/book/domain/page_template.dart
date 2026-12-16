/// A rectangle in page coordinates, normalised to the trimmed page:
/// (0, 0) is the top-left corner of the final page, (1, 1) the bottom-right.
/// Values below 0 or above 1 reach into the bleed.
class FrameRect {
  final double left;
  final double top;
  final double width;
  final double height;

  const FrameRect(this.left, this.top, this.width, this.height);

  double get right => left + width;
  double get bottom => top + height;
  double get aspectRatio => height == 0 ? 1 : width / height;

  @override
  bool operator ==(Object other) =>
      other is FrameRect &&
      other.left == left &&
      other.top == top &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(left, top, width, height);

  @override
  String toString() => 'FrameRect($left, $top, $width, $height)';
}

/// The page layouts the book engine knows.
enum PageTemplate {
  /// One photo printed edge to edge, into the bleed.
  full('full', 1),

  /// One photo with a white margin.
  single('single', 1),

  /// Two photos side by side, for portraits.
  duoSide('duo_side', 2),

  /// Two photos stacked, for landscapes.
  duoStack('duo_stack', 2),

  /// One tall photo on the left, two on the right.
  trio('trio', 3),

  /// Four photos in a grid.
  quad('quad', 4),

  /// A page of text only: a title and a body.
  text('text', 0);

  final String id;
  final int photoCount;

  const PageTemplate(this.id, this.photoCount);

  static PageTemplate fromId(String? id) => PageTemplate.values.firstWhere(
        (t) => t.id == id,
        orElse: () => PageTemplate.single,
      );
}

/// Outer margin and gap between photos, as a fraction of the page side.
const double pageMargin = 0.06;
const double pageGutter = 0.025;

/// Height kept at the bottom of the page for a caption.
const double captionBand = 0.09;

/// Frame of the caption, when the page has one.
const FrameRect captionFrame = FrameRect(
    pageMargin,
    1 - pageMargin - captionBand + 0.02,
    1 - 2 * pageMargin,
    captionBand - 0.02);

/// Frames of the photos of [template], in the order photos fill them.
List<FrameRect> framesFor(PageTemplate template, {bool hasCaption = false}) {
  if (template == PageTemplate.text) return const [];
  if (template == PageTemplate.full) {
    // Covers the bleed; a caption is not drawn on a full-bleed page.
    return const [FrameRect(-0.02, -0.02, 1.04, 1.04)];
  }

  const m = pageMargin;
  const g = pageGutter;
  final top = m;
  final bottom = hasCaption ? 1 - m - captionBand : 1 - m;
  final left = m;
  final right = 1 - m;
  final w = right - left;
  final h = bottom - top;

  switch (template) {
    case PageTemplate.text:
      return const [];
    case PageTemplate.full:
    case PageTemplate.single:
      return [FrameRect(left, top, w, h)];
    case PageTemplate.duoSide:
      final cw = (w - g) / 2;
      return [
        FrameRect(left, top, cw, h),
        FrameRect(left + cw + g, top, cw, h),
      ];
    case PageTemplate.duoStack:
      final rh = (h - g) / 2;
      return [
        FrameRect(left, top, w, rh),
        FrameRect(left, top + rh + g, w, rh),
      ];
    case PageTemplate.trio:
      final bigW = (w - g) * 0.58;
      final smallW = w - g - bigW;
      final rh = (h - g) / 2;
      return [
        FrameRect(left, top, bigW, h),
        FrameRect(left + bigW + g, top, smallW, rh),
        FrameRect(left + bigW + g, top + rh + g, smallW, rh),
      ];
    case PageTemplate.quad:
      final cw = (w - g) / 2;
      final rh = (h - g) / 2;
      return [
        FrameRect(left, top, cw, rh),
        FrameRect(left + cw + g, top, cw, rh),
        FrameRect(left, top + rh + g, cw, rh),
        FrameRect(left + cw + g, top + rh + g, cw, rh),
      ];
  }
}
