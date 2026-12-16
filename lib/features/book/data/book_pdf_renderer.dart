import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:memora_app/features/book/domain/book.dart';
import 'package:memora_app/features/book/domain/book_format.dart';
import 'package:memora_app/features/book/domain/book_page_spec.dart';
import 'package:memora_app/features/book/domain/page_template.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

typedef ImageBytesLoader = Future<Uint8List> Function(String url);

/// Fonts used in the printed book. When null, the PDF falls back to the
/// standard Helvetica, which is enough for tests.
class BookFonts {
  final pw.Font body;
  final pw.Font title;

  const BookFonts({required this.body, required this.title});
}

/// Cover geometry. Hardcover books wrap the printed cover around the board.
///
/// TODO(print): take the spine width and the wrap from the printer's
/// cover template for the final page count before launch. The values here
/// are placeholders that keep the layout safe, not the printer's numbers.
class CoverSpec {
  final double spineMm;
  final double wrapMm;

  const CoverSpec({required this.spineMm, this.wrapMm = 15});

  /// Rough spine estimate: 6 mm, plus 1 mm every 20 pages above 24.
  factory CoverSpec.estimate(int printedPages) => CoverSpec(
        spineMm: 6 + ((printedPages - 24).clamp(0, 1000) / 20).ceilToDouble(),
      );
}

/// Turns a [Book] into print-ready PDFs: one for the interior pages, with
/// bleed on every side, one for the cover spread.
class BookPdfRenderer {
  static const double pointsPerMm = PdfPageFormat.mm;

  final ImageBytesLoader loadImage;
  final BookFonts? fonts;

  final Map<String, Future<Uint8List>> _cache = {};

  BookPdfRenderer({ImageBytesLoader? loadImage, this.fonts})
      : loadImage = loadImage ?? _httpLoader;

  static Future<Uint8List> _httpLoader(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('Image ${response.statusCode}: $url');
    }
    return response.bodyBytes;
  }

  Future<Uint8List> _bytes(String url) =>
      _cache.putIfAbsent(url, () => loadImage(url));

  Future<pw.MemoryImage> _image(String url) async =>
      pw.MemoryImage(await _bytes(url));

  pw.ThemeData get _theme => fonts == null
      ? pw.ThemeData.base()
      : pw.ThemeData.withFont(base: fonts!.body, bold: fonts!.title);

  /// Interior PDF: one PDF page per book page, blank pages added at the end
  /// up to the printed page count.
  Future<Uint8List> renderInterior(Book book) async {
    final format = book.format;
    final pageFormat = PdfPageFormat(
      format.pageWidthWithBleedMm * pointsPerMm,
      format.pageHeightWithBleedMm * pointsPerMm,
    );
    final doc = pw.Document(
      title: book.title,
      creator: 'Memora',
      theme: _theme,
    );

    for (final spec in book.pages) {
      final images = [for (final photo in spec.photos) await _image(photo.url)];
      doc.addPage(pw.Page(
        pageFormat: pageFormat,
        margin: pw.EdgeInsets.zero,
        build: (_) => _interiorPage(spec, images, format),
      ));
    }
    for (var i = 0; i < book.blankPageCount; i++) {
      doc.addPage(pw.Page(
        pageFormat: pageFormat,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Container(color: PdfColors.white),
      ));
    }
    return doc.save();
  }

  pw.Widget _interiorPage(
    BookPageSpec spec,
    List<pw.MemoryImage> images,
    BookFormat format,
  ) {
    final bleed = format.bleedMm * pointsPerMm;
    final trimW = format.trimWidthMm * pointsPerMm;
    final trimH = format.trimHeightMm * pointsPerMm;
    final pageW = trimW + 2 * bleed;
    final pageH = trimH + 2 * bleed;

    pw.Widget at(FrameRect r, pw.Widget child) {
      // Clamp to the page with bleed: nothing is drawn outside it.
      final left = (bleed + r.left * trimW).clamp(0.0, pageW);
      final top = (bleed + r.top * trimH).clamp(0.0, pageH);
      final right = (bleed + r.right * trimW).clamp(0.0, pageW);
      final bottom = (bleed + r.bottom * trimH).clamp(0.0, pageH);
      return pw.Positioned(
        left: left,
        top: top,
        child: pw.SizedBox(
          width: right - left,
          height: bottom - top,
          child: child,
        ),
      );
    }

    final children = <pw.Widget>[
      pw.Positioned.fill(child: pw.Container(color: PdfColors.white)),
    ];

    if (spec.template == PageTemplate.text) {
      final safe = format.safeMarginMm * pointsPerMm;
      children.add(pw.Positioned(
        left: bleed + safe * 2,
        right: bleed + safe * 2,
        top: bleed + safe * 3,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            if ((spec.title ?? '').isNotEmpty)
              pw.Text(
                spec.title!,
                style: pw.TextStyle(
                  font: fonts?.title,
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            pw.SizedBox(height: 18),
            pw.Text(
              spec.caption ?? '',
              style: pw.TextStyle(fontSize: 12, lineSpacing: 5),
            ),
          ],
        ),
      ));
    } else {
      final frames = spec.frames;
      for (var i = 0; i < frames.length && i < images.length; i++) {
        children.add(at(
          frames[i],
          pw.ClipRect(child: pw.Image(images[i], fit: pw.BoxFit.cover)),
        ));
      }
      if (spec.hasCaption) {
        children.add(at(
          captionFrame,
          pw.Center(
            child: pw.Text(
              spec.caption!,
              textAlign: pw.TextAlign.center,
              maxLines: 2,
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey800),
            ),
          ),
        ));
      }
    }

    return pw.Stack(children: children);
  }

  /// Cover spread: back, spine and front side by side, with the wrap
  /// around the edges. The front shows the cover photo and the title.
  Future<Uint8List> renderCover(Book book, {CoverSpec? cover}) async {
    final spec = cover ?? CoverSpec.estimate(book.printedPageCount);
    final format = book.format;
    final mm = pointsPerMm;
    final wrap = spec.wrapMm * mm;
    final trimW = format.trimWidthMm * mm;
    final trimH = format.trimHeightMm * mm;
    final spine = spec.spineMm * mm;
    final width = 2 * wrap + 2 * trimW + spine;
    final height = 2 * wrap + trimH;
    final frontLeft = wrap + trimW + spine;

    final photo =
        book.coverPhotoUrl == null ? null : await _image(book.coverPhotoUrl!);

    final doc = pw.Document(
        title: '${book.title} (cover)', creator: 'Memora', theme: _theme);
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat(width, height),
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Stack(children: [
        pw.Positioned.fill(
            child: pw.Container(color: PdfColor.fromHex('#334C48'))),
        if (photo != null)
          pw.Positioned(
            left: frontLeft,
            top: 0,
            child: pw.SizedBox(
              width: trimW + wrap,
              height: height,
              child: pw.ClipRect(child: pw.Image(photo, fit: pw.BoxFit.cover)),
            ),
          ),
        // Title band on the front, inside the safe area.
        pw.Positioned(
          left: frontLeft + format.safeMarginMm * mm,
          right: wrap + format.safeMarginMm * mm,
          bottom: wrap + format.safeMarginMm * 2 * mm,
          child: pw.Container(
            padding: const pw.EdgeInsets.all(12),
            color: PdfColor(1, 1, 1, 0.85),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  book.title,
                  style: pw.TextStyle(
                    font: fonts?.title,
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#1F1B2E'),
                  ),
                ),
                if ((book.subtitle ?? '').isNotEmpty)
                  pw.Text(
                    book.subtitle!,
                    style: pw.TextStyle(
                        fontSize: 11, color: PdfColor.fromHex('#1F1B2E')),
                  ),
              ],
            ),
          ),
        ),
        // Back cover: small brand mark.
        pw.Positioned(
          left: wrap,
          bottom: wrap + format.safeMarginMm * mm,
          child: pw.SizedBox(
            width: trimW,
            child: pw.Center(
              child: pw.Text(
                'Memora',
                style: pw.TextStyle(
                    font: fonts?.title, fontSize: 10, color: PdfColors.white),
              ),
            ),
          ),
        ),
      ]),
    ));
    return doc.save();
  }
}
