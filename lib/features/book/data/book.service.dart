import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:memora_app/features/album/data/data_sources/album.data_source.dart';
import 'package:memora_app/features/album/data/models/album.model.dart';
import 'package:memora_app/features/album/domain/entities/album.entity.dart';
import 'package:memora_app/features/book/data/book_assembler.dart';
import 'package:memora_app/features/book/data/book_pdf_renderer.dart';
import 'package:memora_app/features/book/data/photo_import.service.dart';
import 'package:memora_app/features/book/domain/auto_layout.dart';
import 'package:memora_app/features/book/domain/book.dart';
import 'package:memora_app/features/book/domain/book_photo.dart';
import 'package:memora_app/features/page/data/data_sources/page.data_source.dart';
import 'package:memora_app/features/page/data/models/page.model.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:uuid/uuid.dart';

/// Creates books from photos and loads albums as books.
class BookService {
  final FirebaseFirestore firestore;
  final PhotoImportService photos;
  final AutoLayout layout;

  BookService({
    FirebaseFirestore? firestore,
    PhotoImportService? photos,
    this.layout = const AutoLayout(),
  })  : firestore = firestore ?? FirebaseFirestore.instance,
        photos = photos ?? PhotoImportService();

  /// Uploads the photos, lays them out and saves the album with its pages.
  /// The first photo (in time) becomes the cover.
  Future<({AlbumEntity album, int pageCount})> createBook({
    required String title,
    required List<PickedPhoto> picked,
    void Function(int done, int total)? onProgress,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final albumId = const Uuid().v4();
    final uploaded = <BookPhoto>[];
    for (var i = 0; i < picked.length; i++) {
      onProgress?.call(i, picked.length);
      uploaded.add(await photos.upload(
          picked[i], 'albums/$albumId/photos/${const Uuid().v4()}.jpg'));
    }
    onProgress?.call(picked.length, picked.length);

    final sorted = AutoLayout.sortChronologically(uploaded);
    final dates = sorted.map((p) => p.takenAt).whereType<DateTime>().toList();
    final start = dates.isEmpty ? DateTime.now() : dates.first;
    final end = dates.isEmpty ? DateTime.now() : dates.last;
    final cover = sorted.firstWhere((p) => p.isLandscape || p.isPortrait,
        orElse: () => sorted.first);

    final album = AlbumModel(
      uid: albumId,
      title: title,
      backgroundImage: cover.url,
      startDate: Timestamp.fromDate(start),
      endDate: Timestamp.fromDate(end),
      ownerId: uid,
      description: '',
      members: const [],
    );

    final specs = layout.layout(uploaded);
    final pages = <PageModel>[
      PageModel(
        uid: const Uuid().v4(),
        albumId: albumId,
        type: 'cover',
        pageNumber: 0,
        title: title,
        backgroundImage: cover.url,
      ),
      for (var i = 0; i < specs.length; i++)
        PageModel(
          uid: const Uuid().v4(),
          albumId: albumId,
          type: 'mosaic',
          pageNumber: i + 1,
          layout: specs[i].template.id,
          photos: [for (final p in specs[i].photos) p.toJson()],
          texts: const [],
          images: const [],
        ),
    ];

    // Album and pages land together or not at all.
    final batch = firestore.batch();
    batch.set(firestore.collection('albums').doc(albumId), album.toJson());
    for (final page in pages) {
      batch.set(firestore.collection('pages').doc(page.uid), page.toJson());
    }
    await batch.commit();
    return (album: album as AlbumEntity, pageCount: specs.length);
  }

  Future<Book> loadBook(AlbumEntity album, {String? locale}) async {
    final pages =
        await PageDataSource(firestore: firestore).getPagesByAlbum(album.uid);
    return const BookAssembler().assemble(album, pages, locale: locale);
  }

  Future<AlbumEntity> loadAlbum(String albumId) =>
      AlbumDataSource(firestore: firestore).getAlbumById(albumId);

  /// Renderer with the app fonts embedded.
  static Future<BookPdfRenderer> renderer() async {
    final body = pw.Font.ttf(
        await rootBundle.load('assets/fonts/DM_Sans/DMSans-VariableFont.ttf'));
    final title = pw.Font.ttf(await rootBundle.load(
        'assets/fonts/Montserrat_Alternates/MontserratAlternates-SemiBold.ttf'));
    return BookPdfRenderer(fonts: BookFonts(body: body, title: title));
  }
}
