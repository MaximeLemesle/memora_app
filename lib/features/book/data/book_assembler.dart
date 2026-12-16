import 'package:intl/intl.dart';
import 'package:memora_app/features/album/domain/entities/album.entity.dart';
import 'package:memora_app/features/book/domain/book.dart';
import 'package:memora_app/features/book/domain/book_page_spec.dart';
import 'package:memora_app/features/book/domain/book_photo.dart';
import 'package:memora_app/features/book/domain/page_template.dart';
import 'package:memora_app/features/page/domain/entities/page.entity.dart';

/// Builds a printable [Book] from an album and its pages, whatever the
/// page types: v1 pages (text, image) and v2 pages (mosaic) mix freely.
class BookAssembler {
  const BookAssembler();

  Book assemble(AlbumEntity album, List<PageEntity> pages, {String? locale}) {
    final sorted = [...pages]
      ..sort((a, b) => a.pageNumber.compareTo(b.pageNumber));
    String? coverUrl =
        album.backgroundImage.isEmpty ? null : album.backgroundImage;
    final specs = <BookPageSpec>[];

    for (final page in sorted) {
      switch (page.type) {
        case 'cover':
          coverUrl = page.backgroundImage ?? coverUrl;
          break;
        case 'mosaic':
          final photos = [
            for (final raw in page.photos ?? const [])
              if (raw is Map)
                BookPhoto.fromJson(Map<String, dynamic>.from(raw)),
          ];
          if (photos.isEmpty) break;
          var template = PageTemplate.fromId(page.layout);
          if (template.photoCount != photos.length) {
            template = _templateFor(photos.length);
          }
          specs.add(BookPageSpec(
            template: template,
            photos: photos,
            caption: _firstText(page.texts),
          ));
          break;
        case 'image':
          final url = _firstText(page.images);
          if (url == null) break;
          specs.add(BookPageSpec(
            template: PageTemplate.single,
            // v1 pages did not store the photo size; the PDF renderer
            // reads it from the image itself.
            photos: [BookPhoto(url: url, width: 0, height: 0)],
            caption: _joinCaption(page.title, _firstText(page.texts)),
          ));
          break;
        case 'text':
          specs.add(BookPageSpec(
            template: PageTemplate.text,
            photos: const [],
            title: page.title,
            caption: (page.texts ?? const []).whereType<String>().join('\n\n'),
          ));
          break;
      }
    }

    return Book(
      albumId: album.uid,
      title: album.title,
      subtitle: formatPeriod(album.startDate.toDate(), album.endDate.toDate(),
          locale: locale),
      coverPhotoUrl: coverUrl,
      pages: specs,
    );
  }

  static PageTemplate _templateFor(int count) {
    switch (count) {
      case 1:
        return PageTemplate.full;
      case 2:
        return PageTemplate.duoSide;
      case 3:
        return PageTemplate.trio;
      default:
        return PageTemplate.quad;
    }
  }

  static String? _firstText(List<dynamic>? values) {
    if (values == null) return null;
    for (final v in values) {
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  static String? _joinCaption(String? title, String? text) {
    final parts =
        [title, text].whereType<String>().where((s) => s.trim().isNotEmpty);
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// "14 – 21 juillet 2024", "28 juin – 3 juillet 2024", "1 juin 2024".
  static String formatPeriod(DateTime start, DateTime end, {String? locale}) {
    final loc = locale ?? 'fr';
    String day(DateTime d) => DateFormat('d', loc).format(d);
    String dayMonth(DateTime d) => DateFormat('d MMMM', loc).format(d);
    String full(DateTime d) => DateFormat('d MMMM y', loc).format(d);

    if (start.year == end.year && start.month == end.month) {
      if (start.day == end.day) return full(start);
      return '${day(start)} – ${full(end)}';
    }
    if (start.year == end.year) return '${dayMonth(start)} – ${full(end)}';
    return '${full(start)} – ${full(end)}';
  }
}
