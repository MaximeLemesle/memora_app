/// A photo placed in a book, with what the layout engine needs to know.
class BookPhoto {
  final String url;
  final int width;
  final int height;
  final DateTime? takenAt;

  const BookPhoto({
    required this.url,
    required this.width,
    required this.height,
    this.takenAt,
  });

  bool get isLandscape => width > height * 1.1;
  bool get isPortrait => height > width * 1.1;
  double get aspectRatio => height == 0 ? 1 : width / height;

  Map<String, dynamic> toJson() => {
        'url': url,
        'width': width,
        'height': height,
        'taken_at': takenAt?.toIso8601String(),
      };

  factory BookPhoto.fromJson(Map<String, dynamic> json) => BookPhoto(
        url: json['url'] as String,
        width: (json['width'] as num?)?.toInt() ?? 0,
        height: (json['height'] as num?)?.toInt() ?? 0,
        takenAt: json['taken_at'] == null
            ? null
            : DateTime.tryParse(json['taken_at'] as String),
      );
}
