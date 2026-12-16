import 'package:cloud_firestore/cloud_firestore.dart';

class PageEntity {
  final String uid;
  final String albumId;
  final String type;
  final int pageNumber;
  final String? title;
  final List<dynamic>? texts;
  final List<dynamic>? images;
  final String? backgroundImage;
  final Timestamp? startDate;
  final Timestamp? endDate;
  final List<dynamic>? members;

  /// Book layout of a 'mosaic' page (see PageTemplate ids).
  final String? layout;

  /// Photos of a 'mosaic' page, as BookPhoto json maps.
  final List<dynamic>? photos;

  const PageEntity({
    required this.uid,
    required this.albumId,
    required this.type,
    required this.pageNumber,
    this.title,
    this.texts,
    this.images,
    this.backgroundImage,
    this.startDate,
    this.endDate,
    this.members,
    this.layout,
    this.photos,
  });
}
