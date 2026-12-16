import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora_app/features/book/data/photo_import.service.dart';
import 'package:memora_app/features/book/domain/auto_layout.dart';
import 'package:memora_app/features/book/domain/book.dart';
import 'package:memora_app/features/book/domain/book_format.dart';
import 'package:memora_app/features/book/domain/book_page_spec.dart';
import 'package:memora_app/features/book/domain/book_photo.dart';
import 'package:memora_app/features/book/domain/order.dart';
import 'package:memora_app/features/book/domain/page_template.dart';
import 'package:memora_app/features/book/domain/pricing.dart';
import 'package:memora_app/features/book/domain/print_quality.dart';

BookPhoto photo(int i, {int w = 3000, int h = 2000, DateTime? at}) =>
    BookPhoto(url: 'https://x/$i.jpg', width: w, height: h, takenAt: at);

void main() {
  group('BookFormat', () {
    test('pads to the minimum and to an even count', () {
      expect(squareHardcover20.printedPageCount(3), 24);
      expect(squareHardcover20.printedPageCount(24), 24);
      expect(squareHardcover20.printedPageCount(25), 26);
      expect(squareHardcover20.fits(200), isTrue);
      expect(squareHardcover20.fits(201), isFalse);
    });

    test('effective dpi', () {
      expect(effectiveDpi(2362, 200), closeTo(300, 0.5));
      expect(effectiveDpi(100, 0), 0);
    });
  });

  group('templates', () {
    test('every template has one frame per photo, inside the page', () {
      for (final t in PageTemplate.values) {
        final frames = framesFor(t);
        expect(frames.length, t.photoCount, reason: t.id);
        if (t == PageTemplate.full) continue;
        for (final f in frames) {
          expect(f.left, greaterThanOrEqualTo(0));
          expect(f.top, greaterThanOrEqualTo(0));
          expect(f.right, lessThanOrEqualTo(1));
          expect(f.bottom, lessThanOrEqualTo(1));
        }
      }
    });

    test('a caption shrinks the photos and never overlaps them', () {
      final frames = framesFor(PageTemplate.single, hasCaption: true);
      expect(frames.single.bottom, lessThanOrEqualTo(captionFrame.top));
    });

    test('ids round trip, unknown ids fall back to single', () {
      for (final t in PageTemplate.values) {
        expect(PageTemplate.fromId(t.id), t);
      }
      expect(PageTemplate.fromId('nope'), PageTemplate.single);
    });
  });

  group('AutoLayout', () {
    test('uses every photo exactly once, in time order', () {
      final day1 = DateTime(2024, 7, 14, 10);
      final photos = [
        for (var i = 0; i < 37; i++) photo(i, at: day1.add(Duration(hours: i * 3))),
      ]..shuffle();
      final pages = const AutoLayout().layout(photos);
      final out = [for (final p in pages) ...p.photos];
      expect(out.length, 37);
      expect(out.map((p) => p.url).toSet().length, 37);
      // Chronological overall (trio reordering stays inside a page).
      final firstOfPage = [for (final p in pages) p.photos.map((x) => x.takenAt!).reduce((a, b) => a.isBefore(b) ? a : b)];
      for (var i = 1; i < firstOfPage.length; i++) {
        expect(firstOfPage[i].isAfter(firstOfPage[i - 1]), isTrue);
      }
    });

    test('a new day starts a new page', () {
      final photos = [
        photo(1, at: DateTime(2024, 7, 14, 9)),
        photo(2, at: DateTime(2024, 7, 14, 18)),
        photo(3, at: DateTime(2024, 7, 15, 9)),
      ];
      final pages = const AutoLayout().layout(photos);
      expect(pages.length, 2);
      expect(pages.first.photos.length, 2);
      expect(pages.last.template, PageTemplate.full);
    });

    test('two landscapes stack, two portraits sit side by side', () {
      final at = DateTime(2024, 1, 1);
      final land = const AutoLayout().layout([photo(1, at: at), photo(2, at: at)]);
      expect(land.single.template, PageTemplate.duoStack);
      final port = const AutoLayout().layout([photo(1, w: 2000, h: 3000, at: at), photo(2, w: 2000, h: 3000, at: at)]);
      expect(port.single.template, PageTemplate.duoSide);
    });

    test('photos without a date keep their place', () {
      final sorted = AutoLayout.sortChronologically([
        photo(1, at: DateTime(2024, 1, 2)),
        photo(2),
        photo(3, at: DateTime(2024, 1, 1)),
      ]);
      expect(sorted.map((p) => p.url), ['https://x/3.jpg', 'https://x/1.jpg', 'https://x/2.jpg']);
    });

    test('same input, same book', () {
      final photos = [for (var i = 0; i < 20; i++) photo(i, at: DateTime(2024, 1, 1, i))];
      final a = const AutoLayout().layout(photos).map((p) => p.template).toList();
      final b = const AutoLayout().layout(photos).map((p) => p.template).toList();
      expect(a, b);
    });
  });

  group('pricing', () {
    test('matches the cases shared with the server', () {
      final fixture = jsonDecode(File('test/fixtures/pricing_cases.json').readAsStringSync()) as Map<String, dynamic>;
      for (final c in (fixture['cases'] as List).cast<Map<String, dynamic>>()) {
        final quote = const BookPricing().quote(
          pages: c['pages'] as int,
          copies: c['copies'] as int,
          firstOrder: c['firstOrder'] as bool,
        );
        expect(quote.totalCents, c['total'], reason: '$c');
      }
    });

    test('formats euros the French way', () {
      expect(formatEuros(4400), '44,00\u00a0€');
      expect(formatEuros(499), '4,99\u00a0€');
    });
  });

  group('print quality', () {
    test('a 3000 px photo on a full page is fine, 800 px is flagged', () {
      final ok = Book(albumId: 'a', title: 't', pages: [
        BookPageSpec(template: PageTemplate.full, photos: [photo(1)]),
      ]);
      expect(lowResolutionPhotos(ok), isEmpty);
      final blurry = Book(albumId: 'a', title: 't', pages: [
        BookPageSpec(template: PageTemplate.full, photos: [photo(1, w: 800, h: 600)]),
      ]);
      expect(lowResolutionPhotos(blurry).single.dpi, lessThan(minimumGoodDpi));
    });

    test('photos of unknown size are not flagged', () {
      final book = Book(albumId: 'a', title: 't', pages: [
        BookPageSpec(template: PageTemplate.single, photos: [photo(1, w: 0, h: 0)]),
      ]);
      expect(lowResolutionPhotos(book), isEmpty);
    });
  });

  group('photo import', () {
    test('parses EXIF dates', () {
      expect(PhotoImportService.parseExifDate('2024:07:14 18:03:22'), DateTime(2024, 7, 14, 18, 3, 22));
      expect(PhotoImportService.parseExifDate('0000:00:00 00:00:00'), isNull);
      expect(PhotoImportService.parseExifDate(null), isNull);
    });
  });

  group('shipping', () {
    test('mainland France only', () {
      expect(ShippingAddress.isMainlandPostCode('49000'), isTrue);
      expect(ShippingAddress.isMainlandPostCode('20090'), isTrue);
      expect(ShippingAddress.isMainlandPostCode('97400'), isFalse);
      expect(ShippingAddress.isMainlandPostCode('4900'), isFalse);
      expect(ShippingAddress.isEmail('a@b.fr'), isTrue);
      expect(ShippingAddress.isEmail('a@b'), isFalse);
    });
  });
}
