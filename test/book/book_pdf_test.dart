import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:memora_app/features/album/domain/entities/album.entity.dart';
import 'package:memora_app/features/book/data/book_assembler.dart';
import 'package:memora_app/features/book/data/book_pdf_renderer.dart';
import 'package:memora_app/features/book/domain/page_template.dart';
import 'package:memora_app/features/page/domain/entities/page.entity.dart';

// 4x4 white PNG.
final Uint8List pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAIAAAAmkwkpAAAAD0lEQVR4nGP4jwQYiOMAANuQL9FuRbCyAAAAAElFTkSuQmCC',
);

void main() {
  setUpAll(() => initializeDateFormatting());

  final album = AlbumEntity(
    uid: 'album1',
    title: 'Été en Bretagne',
    backgroundImage: 'https://x/cover.jpg',
    startDate: Timestamp.fromDate(DateTime(2024, 7, 14)),
    endDate: Timestamp.fromDate(DateTime(2024, 7, 21)),
    ownerId: 'u',
  );

  final pages = [
    const PageEntity(uid: 'p0', albumId: 'album1', type: 'cover', pageNumber: 0, title: 'Été', backgroundImage: 'https://x/cover.jpg'),
    const PageEntity(uid: 'p2', albumId: 'album1', type: 'text', pageNumber: 2, title: 'Jour 1', texts: ['Arrivée à Brest.']),
    const PageEntity(uid: 'p1', albumId: 'album1', type: 'mosaic', pageNumber: 1, layout: 'duo_side', photos: [
      {'url': 'https://x/1.jpg', 'width': 2000, 'height': 3000},
      {'url': 'https://x/2.jpg', 'width': 2000, 'height': 3000},
    ]),
    const PageEntity(uid: 'p3', albumId: 'album1', type: 'image', pageNumber: 3, images: ['https://x/3.jpg'], texts: ['Le phare']),
    const PageEntity(uid: 'p4', albumId: 'album1', type: 'image', pageNumber: 4, images: []),
  ];

  test('assembler mixes v1 and v2 pages in page order', () {
    final book = const BookAssembler().assemble(album, pages);
    expect(book.coverPhotoUrl, 'https://x/cover.jpg');
    expect(book.pages.map((p) => p.template), [PageTemplate.duoSide, PageTemplate.text, PageTemplate.single]);
    expect(book.pages.last.caption, 'Le phare');
    expect(book.printedPageCount, 24);
    expect(book.blankPageCount, 21);
    expect(book.subtitle, '14 – 21 juillet 2024');
  });

  test('period formatting', () {
    expect(BookAssembler.formatPeriod(DateTime(2024, 6, 28), DateTime(2024, 7, 3)), '28 juin – 3 juillet 2024');
    expect(BookAssembler.formatPeriod(DateTime(2024, 6, 1), DateTime(2024, 6, 1)), '1 juin 2024');
  });

  test('interior and cover render as PDFs at print size', () async {
    final book = const BookAssembler().assemble(album, pages);
    final loaded = <String>[];
    final renderer = BookPdfRenderer(loadImage: (url) async {
      loaded.add(url);
      return pixel;
    });
    final interior = await renderer.renderInterior(book);
    expect(ascii.decode(interior.sublist(0, 5)), '%PDF-');
    // Each image is fetched once, whatever the number of pages using it.
    expect(loaded.toSet().length, loaded.length);

    final cover = await renderer.renderCover(book);
    expect(ascii.decode(cover.sublist(0, 5)), '%PDF-');
  });

  test('cover spine estimate grows with pages', () {
    expect(CoverSpec.estimate(24).spineMm, 6);
    expect(CoverSpec.estimate(64).spineMm, 8);
  });
}
