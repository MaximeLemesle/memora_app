import 'package:flutter/material.dart';
import 'package:memora_app/features/book/domain/book_page_spec.dart';
import 'package:memora_app/features/book/domain/book_photo.dart';
import 'package:memora_app/features/book/domain/page_template.dart';
import 'package:memora_app/features/book/presentation/widgets/book_page_view.widget.dart';
import 'package:memora_app/features/page/domain/entities/page.entity.dart';

/// A v2 page: several photos laid out by the book engine.
class MosaicPageWidget extends StatelessWidget {
  final PageEntity page;

  const MosaicPageWidget({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    final photos = [
      for (final raw in page.photos ?? const [])
        if (raw is Map) BookPhoto.fromJson(Map<String, dynamic>.from(raw)),
    ];
    return SizedBox(
      width: 300,
      child: BookPageView(
        page: BookPageSpec(
          template: PageTemplate.fromId(page.layout),
          photos: photos,
          caption: (page.texts ?? const []).whereType<String>().firstOrNull,
        ),
      ),
    );
  }
}
