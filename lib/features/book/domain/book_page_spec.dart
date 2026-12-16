import 'book_photo.dart';
import 'page_template.dart';

/// One interior page of a book: a template filled with photos.
class BookPageSpec {
  final PageTemplate template;
  final List<BookPhoto> photos;
  final String? caption;

  /// Heading of a text page.
  final String? title;

  const BookPageSpec({
    required this.template,
    required this.photos,
    this.caption,
    this.title,
  });

  bool get hasCaption =>
      caption != null &&
      caption!.trim().isNotEmpty &&
      template != PageTemplate.full &&
      template != PageTemplate.text;

  List<FrameRect> get frames => framesFor(template, hasCaption: hasCaption);
}
