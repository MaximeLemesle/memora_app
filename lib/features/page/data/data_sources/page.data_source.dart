import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:memora_app/features/page/data/models/page.model.dart';

class PageDataSource {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  PageDataSource({
    required this.firestore,
    FirebaseStorage? storage,
  }) : storage = storage ?? FirebaseStorage.instance;

  Future<List<PageModel>> getPagesByAlbum(String albumId) async {
    try {
      // Get all the pages in an album
      final snapshot = await firestore
          .collection("pages")
          .where("album_id", isEqualTo: albumId)
          .orderBy('page_number')
          .get();

      List<PageModel> pages = [];
      for (var doc in snapshot.docs) {
        PageModel page = PageModel.fromJson(doc.data(), doc.id);
        pages.add(page);
      }

      return pages;
    } catch (e) {
      throw Exception("Error fetching pages: $e");
    }
  }

  Future<void> createPage(PageModel page) async {
    try {
      await firestore.collection("pages").doc(page.uid).set(page.toJson());
    } catch (e) {
      throw Exception("Error creating page: $e");
    }
  }

  Future<void> updatePage(PageModel page) async {
    try {
      await firestore.collection("pages").doc(page.uid).update(page.toJson());
    } catch (e) {
      throw Exception("Error updating page: $e");
    }
  }

  Future<int> getPageCountByAlbum(String albumId) async {
    try {
      final snapshot = await firestore
          .collection('pages')
          .where('album_id', isEqualTo: albumId)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      throw Exception("Error fetching page count: $e");
    }
  }

  Future<void> deletePage(PageModel page) async {
    try {
      final urls = <String>[
        ...?page.images?.whereType<String>(),
        ...?page.photos
            ?.whereType<Map>()
            .map((photo) => photo['url'])
            .whereType<String>(),
      ];
      for (final url in urls) {
        try {
          await storage.refFromURL(url).delete();
        } on FirebaseException catch (e) {
          // A photo already gone must not block the page deletion.
          if (e.code != 'object-not-found') rethrow;
        }
      }

      await firestore.collection("pages").doc(page.uid).delete();
    } catch (e) {
      throw Exception("Error deleting page: $e");
    }
  }
}
