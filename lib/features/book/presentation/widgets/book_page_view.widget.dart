import 'package:flutter/material.dart';
import 'package:memora_app/features/book/domain/book_page_spec.dart';
import 'package:memora_app/features/book/domain/page_template.dart';

/// Draws one square book page, the same way the PDF prints it.
class BookPageView extends StatelessWidget {
  final BookPageSpec page;

  /// Indexes of photos to flag as low resolution.
  final Set<int> lowResolution;

  const BookPageView(
      {super.key, required this.page, this.lowResolution = const {}});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(builder: (context, constraints) {
        final side = constraints.maxWidth;
        Widget at(FrameRect r, Widget child) => Positioned(
              left: r.left * side,
              top: r.top * side,
              width: r.width * side,
              height: r.height * side,
              child: child,
            );

        final children = <Widget>[];
        if (page.template == PageTemplate.text) {
          children.add(Padding(
            padding: EdgeInsets.all(side * 0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if ((page.title ?? '').isNotEmpty)
                  Text(page.title!,
                      style: Theme.of(context).textTheme.titleMedium),
                SizedBox(height: side * 0.04),
                Expanded(
                  child: Text(
                    page.caption ?? '',
                    overflow: TextOverflow.fade,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ));
        } else {
          final frames = page.frames;
          for (var i = 0; i < frames.length && i < page.photos.length; i++) {
            children.add(at(
              frames[i],
              Stack(fit: StackFit.expand, children: [
                Image.network(
                  page.photos[i].url,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) =>
                      const ColoredBox(color: Color(0xFFE6E1D8)),
                ),
                if (lowResolution.contains(i))
                  const Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.warning_amber_rounded,
                          color: Colors.amber, size: 20),
                    ),
                  ),
              ]),
            ));
          }
          if (page.hasCaption) {
            children.add(at(
              captionFrame,
              Center(
                child: Text(
                  page.caption!,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ));
          }
        }

        return DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: const [
              BoxShadow(
                  blurRadius: 8, color: Color(0x22000000), offset: Offset(0, 2))
            ],
          ),
          child: ClipRect(child: Stack(children: children)),
        );
      }),
    );
  }
}
