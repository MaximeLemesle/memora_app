import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:memora_app/core/services/analytics.service.dart';
import 'package:memora_app/features/book/data/book.service.dart';
import 'package:memora_app/features/book/domain/book.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// HD PDF export, sold as a consumable in-app purchase (digital good, so
/// it goes through Apple / Google billing, unlike the printed book).
///
/// TODO(iap): validate receipts server-side before trusting a purchase
/// once volumes justify it. For a 4,99 € export the local check is the
/// accepted trade-off at launch.
class PdfExportService {
  static const String productId = 'memora_pdf_export';

  PdfExportService._();
  static final PdfExportService instance = PdfExportService._();

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Completer<bool>? _pending;
  ProductDetails? _product;

  /// Call once at startup so purchases finished while the app was closed
  /// are completed.
  void init() {
    _subscription ??=
        _iap.purchaseStream.listen(_onPurchases, onError: (Object e) {
      _pending?.complete(false);
      _pending = null;
    });
  }

  Future<ProductDetails?> product() async {
    if (_product != null) return _product;
    try {
      if (!await _iap.isAvailable()) return null;
      final response = await _iap.queryProductDetails({productId});
      _product = response.productDetails.isEmpty
          ? null
          : response.productDetails.first;
    } catch (e) {
      debugPrint('iap product: $e');
    }
    return _product;
  }

  /// Opens the store sheet. Completes with true once paid.
  Future<bool> buy() async {
    final details = await product();
    if (details == null) return false;
    _pending = Completer<bool>();
    final started = await _iap.buyConsumable(
        purchaseParam: PurchaseParam(productDetails: details));
    if (!started) {
      _pending = null;
      return false;
    }
    return _pending!.future;
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != productId) continue;
      switch (purchase.status) {
        case PurchaseStatus.pending:
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          await Analytics.pdfExportPurchased();
          _pending?.complete(true);
          _pending = null;
          break;
        case PurchaseStatus.error:
        case PurchaseStatus.canceled:
          if (purchase.pendingCompletePurchase) {
            await _iap.completePurchase(purchase);
          }
          _pending?.complete(false);
          _pending = null;
          break;
      }
    }
  }

  /// Renders the book (cover first, then the pages) and opens the share
  /// sheet so the user saves or sends the file.
  Future<void> exportAndShare(Book book) async {
    final renderer = await BookService.renderer();
    final interior = await renderer.renderInterior(book);
    final dir = await getTemporaryDirectory();
    final safeName = book.title.replaceAll(RegExp(r'[^\w\- ]+'), '').trim();
    final file =
        File('${dir.path}/${safeName.isEmpty ? 'memora' : safeName}.pdf');
    await file.writeAsBytes(interior, flush: true);
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path, mimeType: 'application/pdf')],
      subject: book.title,
    ));
  }
}
