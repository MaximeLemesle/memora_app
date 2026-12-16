import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:exif/exif.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memora_app/features/book/domain/book_photo.dart';

/// A photo picked on the device, before upload.
class PickedPhoto {
  final XFile file;
  final Uint8List bytes;
  final int width;
  final int height;
  final DateTime? takenAt;

  const PickedPhoto({
    required this.file,
    required this.bytes,
    required this.width,
    required this.height,
    this.takenAt,
  });
}

/// Picks photos, reads their size and date, and uploads them.
class PhotoImportService {
  /// Longest side kept on upload. 3000 px prints a 20 cm page at about
  /// 380 dpi, and keeps an upload under ~1.5 MB.
  static const double maxSide = 3000;
  static const int jpegQuality = 90;

  final ImagePicker _picker;
  final FirebaseStorage _storage;

  PhotoImportService({ImagePicker? picker, FirebaseStorage? storage})
      : _picker = picker ?? ImagePicker(),
        _storage = storage ?? FirebaseStorage.instance;

  Future<List<PickedPhoto>> pickPhotos({int? limit}) async {
    final files = await _picker.pickMultiImage(
      maxWidth: maxSide,
      maxHeight: maxSide,
      imageQuality: jpegQuality,
      limit: limit,
    );
    final photos = <PickedPhoto>[];
    for (final file in files) {
      final photo = await readPhoto(file);
      if (photo != null) photos.add(photo);
    }
    return photos;
  }

  /// Reads size and capture date. Returns null for a file that is not an
  /// image the engine can decode.
  static Future<PickedPhoto?> readPhoto(XFile file) async {
    final bytes = await file.readAsBytes();
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final photo = PickedPhoto(
        file: file,
        bytes: bytes,
        width: descriptor.width,
        height: descriptor.height,
        takenAt: await readCaptureDate(bytes),
      );
      descriptor.dispose();
      buffer.dispose();
      return photo;
    } catch (_) {
      return null;
    }
  }

  /// EXIF DateTimeOriginal ("2024:07:14 18:03:22"), or null.
  static Future<DateTime?> readCaptureDate(Uint8List bytes) async {
    try {
      final tags = await readExifFromBytes(bytes);
      final raw =
          (tags['EXIF DateTimeOriginal'] ?? tags['Image DateTime'])?.printable;
      return parseExifDate(raw);
    } catch (_) {
      return null;
    }
  }

  static DateTime? parseExifDate(String? raw) {
    if (raw == null) return null;
    final match = RegExp(r'^(\d{4}):(\d{2}):(\d{2})[ T](\d{2}):(\d{2}):(\d{2})')
        .firstMatch(raw.trim());
    if (match == null) return null;
    final parts = [for (var i = 1; i <= 6; i++) int.parse(match.group(i)!)];
    if (parts[0] < 1900) return null;
    return DateTime(parts[0], parts[1], parts[2], parts[3], parts[4], parts[5]);
  }

  Future<BookPhoto> upload(PickedPhoto photo, String path) async {
    final task = await _storage.ref(path).putData(
          photo.bytes,
          SettableMetadata(contentType: 'image/jpeg'),
        );
    final url = await task.ref.getDownloadURL();
    return BookPhoto(
      url: url,
      width: photo.width,
      height: photo.height,
      takenAt: photo.takenAt,
    );
  }
}
