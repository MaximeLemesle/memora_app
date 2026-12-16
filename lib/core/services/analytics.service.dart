import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// The funnel events of the book. order_paid is logged by the server
/// (Stripe webhook), the only place that knows a payment really went
/// through.
class Analytics {
  Analytics._();

  static Future<void> _log(String name, [Map<String, Object>? params]) async {
    try {
      await FirebaseAnalytics.instance.logEvent(name: name, parameters: params);
    } catch (e) {
      debugPrint('analytics $name: $e');
    }
  }

  static Future<void> bookStarted() => _log('book_started');

  static Future<void> bookCreated({required int photos, required int pages}) =>
      _log('book_created', {'photos': photos, 'pages': pages});

  static Future<void> previewOpened({required int pages}) =>
      _log('preview_opened', {'pages': pages});

  static Future<void> checkoutStarted({required int pages}) =>
      _log('checkout_started', {'pages': pages});

  static Future<void> paymentSheetCompleted(
          {required int copies, required int amountCents}) =>
      _log('payment_sheet_completed',
          {'copies': copies, 'value': amountCents / 100, 'currency': 'EUR'});

  static Future<void> pdfExportPurchased() => _log('pdf_export_purchased');

  static Future<void> accountSaved() => _log('account_saved');
}
