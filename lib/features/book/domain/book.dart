import 'book_format.dart';
import 'book_page_spec.dart';

/// Everything needed to print one book.
class Book {
  final String albumId;
  final String title;
  final String? subtitle;
  final String? coverPhotoUrl;
  final List<BookPageSpec> pages;
  final BookFormat format;

  const Book({
    required this.albumId,
    required this.title,
    required this.pages,
    this.subtitle,
    this.coverPhotoUrl,
    this.format = squareHardcover20,
  });

  /// Interior pages that will be printed, blank pages included.
  int get printedPageCount => format.printedPageCount(pages.length);

  /// Blank pages added at the end to reach the printer's minimum.
  int get blankPageCount => printedPageCount - pages.length;

  bool get isEmpty => pages.isEmpty;
}
