import 'book_page_spec.dart';
import 'book_photo.dart';
import 'page_template.dart';

/// Turns a pile of photos into book pages.
///
/// Photos are put in chronological order, each day starts a new page, and
/// the templates rotate so that two pages in a row rarely look the same.
/// The result only depends on the input, so the same photos always give the
/// same book.
class AutoLayout {
  /// Templates used in turn when a day still has four photos or more.
  static const List<PageTemplate> rhythm = [
    PageTemplate.quad,
    PageTemplate.trio,
    PageTemplate.full,
    PageTemplate.duoSide,
  ];

  const AutoLayout();

  List<BookPageSpec> layout(List<BookPhoto> photos) {
    final days = groupByDay(sortChronologically(photos));
    final pages = <BookPageSpec>[];
    var step = 0;

    for (final day in days) {
      final queue = [...day];
      while (queue.isNotEmpty) {
        final remaining = queue.length;
        PageTemplate template;
        if (remaining >= 4) {
          template = rhythm[step % rhythm.length];
          step++;
        } else if (remaining == 3) {
          template = PageTemplate.trio;
        } else if (remaining == 2) {
          template = PageTemplate.duoSide;
        } else {
          template = PageTemplate.full;
        }

        final taken = queue.sublist(0, template.photoCount);
        queue.removeRange(0, template.photoCount);
        pages.add(_fill(template, taken));
      }
    }
    return pages;
  }

  /// Picks the variant of [template] that suits the photos and orders them
  /// so that each lands in the frame closest to its shape.
  BookPageSpec _fill(PageTemplate template, List<BookPhoto> photos) {
    switch (template) {
      case PageTemplate.duoSide:
      case PageTemplate.duoStack:
        final bothLandscape = photos.every((p) => p.isLandscape);
        return BookPageSpec(
          template:
              bothLandscape ? PageTemplate.duoStack : PageTemplate.duoSide,
          photos: photos,
        );
      case PageTemplate.trio:
        // The big frame is tall: give it a portrait when there is one.
        final ordered = [...photos];
        final portraitIndex = ordered.indexWhere((p) => p.isPortrait);
        if (portraitIndex > 0) {
          final portrait = ordered.removeAt(portraitIndex);
          ordered.insert(0, portrait);
        }
        return BookPageSpec(template: template, photos: ordered);
      default:
        return BookPageSpec(template: template, photos: photos);
    }
  }

  /// Stable chronological sort. A photo without a date keeps its place
  /// right after the photo that came before it.
  static List<BookPhoto> sortChronologically(List<BookPhoto> photos) {
    final keyed = <({BookPhoto photo, DateTime key, int index})>[];
    DateTime? last;
    for (var i = 0; i < photos.length; i++) {
      final photo = photos[i];
      final key =
          photo.takenAt ?? last ?? DateTime.fromMillisecondsSinceEpoch(0);
      last = key;
      keyed.add((photo: photo, key: key, index: i));
    }
    keyed.sort((a, b) {
      final byDate = a.key.compareTo(b.key);
      return byDate != 0 ? byDate : a.index.compareTo(b.index);
    });
    return [for (final k in keyed) k.photo];
  }

  /// Splits chronologically sorted photos into calendar days. Photos
  /// without a date stay with the day before them.
  static List<List<BookPhoto>> groupByDay(List<BookPhoto> sorted) {
    final days = <List<BookPhoto>>[];
    DateTime? currentDay;
    for (final photo in sorted) {
      final taken = photo.takenAt;
      final day = taken == null
          ? currentDay
          : DateTime(taken.year, taken.month, taken.day);
      if (days.isEmpty || (day != null && day != currentDay)) {
        days.add([]);
      }
      currentDay = day ?? currentDay;
      days.last.add(photo);
    }
    return days;
  }
}
