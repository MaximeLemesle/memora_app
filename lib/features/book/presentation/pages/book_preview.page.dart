import 'package:flutter/material.dart';
import 'package:memora_app/core/services/analytics.service.dart';
import 'package:memora_app/features/album/domain/entities/album.entity.dart';
import 'package:memora_app/features/book/data/book.service.dart';
import 'package:memora_app/features/book/data/pdf_export.service.dart';
import 'package:memora_app/features/book/domain/book.dart';
import 'package:memora_app/features/book/domain/pricing.dart';
import 'package:memora_app/features/book/domain/print_quality.dart';
import 'package:memora_app/features/book/presentation/widgets/book_page_view.widget.dart';
import 'package:memora_app/l10n/app_localizations.dart';

/// The book as it will be printed, with its price and the two ways to buy.
class BookPreviewPage extends StatefulWidget {
  const BookPreviewPage({super.key});

  @override
  State<BookPreviewPage> createState() => _BookPreviewPageState();
}

class _BookPreviewPageState extends State<BookPreviewPage> {
  Future<Book>? _book;
  String? _pdfPrice;
  bool _exporting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_book != null) return;
    final album = ModalRoute.of(context)!.settings.arguments as AlbumEntity;
    final locale = Localizations.localeOf(context).languageCode;
    _book = BookService().loadBook(album, locale: locale).then((book) {
      Analytics.previewOpened(pages: book.printedPageCount);
      return book;
    });
    PdfExportService.instance.product().then((p) {
      if (mounted && p != null) setState(() => _pdfPrice = p.price);
    });
  }

  Future<void> _exportPdf(Book book) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _exporting = true);
    try {
      final paid = await PdfExportService.instance.buy();
      if (!paid) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportUnavailable)));
        return;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportPreparing)));
      await PdfExportService.instance.exportAndShare(book);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorGeneric('$e'))));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.previewTitle)),
      body: FutureBuilder<Book>(
        future: _book,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.errorGeneric('${snapshot.error}')));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final book = snapshot.data!;
          if (book.isEmpty) return Center(child: Text(l10n.previewEmpty));

          final warnings = lowResolutionPhotos(book);
          final flagged = <int, Set<int>>{};
          for (final w in warnings) {
            flagged.putIfAbsent(w.pageIndex, () => <int>{}).add(w.photoIndex);
          }
          final price = const BookPricing().quote(pages: book.printedPageCount);
          final fits = book.format.fits(book.pages.length);

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.86),
                    itemCount: book.pages.length + 1,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          i == 0
                              ? _CoverPreview(book: book)
                              : BookPageView(
                                  page: book.pages[i - 1],
                                  lowResolution: flagged[i - 1] ?? const {}),
                          const SizedBox(height: 12),
                          Text(
                            i == 0
                                ? l10n.previewCover
                                : l10n.previewPageOf(i, book.pages.length),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Text(l10n.previewPageCount(book.printedPageCount),
                          style: theme.textTheme.titleSmall),
                      if (book.blankPageCount > 0)
                        Text(l10n.previewBlankPages(book.blankPageCount),
                            style: theme.textTheme.bodySmall),
                      if (warnings.isNotEmpty)
                        Row(children: [
                          const Icon(Icons.warning_amber_rounded,
                              color: Colors.amber, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                              child: Text(l10n.previewLowRes(warnings.length),
                                  style: theme.textTheme.bodySmall)),
                        ]),
                      if (!fits)
                        Text(l10n.previewTooLong(book.format.maxPages),
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: theme.colorScheme.error)),
                      const SizedBox(height: 4),
                      FilledButton(
                        onPressed: fits
                            ? () {
                                Analytics.checkoutStarted(
                                    pages: book.printedPageCount);
                                Navigator.pushNamed(context, '/checkout_page',
                                    arguments: book);
                              }
                            : null,
                        style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52)),
                        child: Text(
                            l10n.previewOrder(formatEuros(price.totalCents))),
                      ),
                      TextButton(
                        onPressed: _exporting ? null : () => _exportPdf(book),
                        child: Text(l10n.previewExportPdf(_pdfPrice ??
                            formatEuros(launchPricing.pdfExportPriceCents))),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CoverPreview extends StatelessWidget {
  final Book book;

  const _CoverPreview({required this.book});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFF334C48),
          boxShadow: [
            BoxShadow(
                blurRadius: 10, color: Color(0x33000000), offset: Offset(0, 3))
          ],
        ),
        child: Stack(fit: StackFit.expand, children: [
          if (book.coverPhotoUrl != null)
            Image.network(book.coverPhotoUrl!, fit: BoxFit.cover),
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(10),
              color: Colors.white.withValues(alpha: 0.85),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title,
                      style: Theme.of(context).textTheme.titleMedium),
                  if ((book.subtitle ?? '').isNotEmpty)
                    Text(book.subtitle!,
                        style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
