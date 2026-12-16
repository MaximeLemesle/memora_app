import 'book.dart';
import 'book_format.dart';
import 'page_template.dart';

/// Below this, a photo looks soft on paper.
const double minimumGoodDpi = 150;

class LowResolutionWarning {
  /// Index of the page in the book (0 = first interior page).
  final int pageIndex;
  final int photoIndex;
  final double dpi;

  const LowResolutionWarning(this.pageIndex, this.photoIndex, this.dpi);
}

/// Photos printed below [minimumGoodDpi]. Photos of unknown size
/// (v1 pages) are skipped.
List<LowResolutionWarning> lowResolutionPhotos(Book book) {
  final warnings = <LowResolutionWarning>[];
  final format = book.format;
  for (var p = 0; p < book.pages.length; p++) {
    final page = book.pages[p];
    final frames = page.frames;
    for (var i = 0; i < frames.length && i < page.photos.length; i++) {
      final photo = page.photos[i];
      if (photo.width <= 0 || photo.height <= 0) continue;
      final dpi = photoDpi(photo.width, photo.height, frames[i], format);
      if (dpi < minimumGoodDpi) warnings.add(LowResolutionWarning(p, i, dpi));
    }
  }
  return warnings;
}

/// Effective resolution of a photo cropped to fill [frame] (cover fit):
/// the side that limits the crop sets the dpi.
double photoDpi(int width, int height, FrameRect frame, BookFormat format) {
  final frameW = frame.width * format.trimWidthMm;
  final frameH = frame.height * format.trimHeightMm;
  final dpiW = effectiveDpi(width, frameW);
  final dpiH = effectiveDpi(height, frameH);
  // Cover fit scales the photo by the larger ratio, so the lower dpi wins.
  return dpiW < dpiH ? dpiW : dpiH;
}
