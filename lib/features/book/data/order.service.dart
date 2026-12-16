import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:memora_app/features/book/data/book.service.dart';
import 'package:memora_app/features/book/domain/book.dart';
import 'package:memora_app/features/book/domain/order.dart';
import 'package:uuid/uuid.dart';

/// Stripe keys come from the build, never from the repository:
/// flutter run --dart-define=STRIPE_PUBLISHABLE_KEY=pk_... \
///   --dart-define=APPLE_MERCHANT_ID=merchant.fr.memora
const String stripePublishableKey =
    String.fromEnvironment('STRIPE_PUBLISHABLE_KEY');
const String appleMerchantId = String.fromEnvironment('APPLE_MERCHANT_ID');

const String functionsRegion = 'europe-west1';

enum CheckoutResult { paid, canceled }

/// Physical book orders. The printed book is a physical good: payment goes
/// through Stripe (card, Apple Pay, Google Pay), not in-app purchase.
class OrderService {
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;
  final FirebaseFunctions functions;

  OrderService(
      {FirebaseFirestore? firestore,
      FirebaseStorage? storage,
      FirebaseFunctions? functions})
      : firestore = firestore ?? FirebaseFirestore.instance,
        storage = storage ?? FirebaseStorage.instance,
        functions =
            functions ?? FirebaseFunctions.instanceFor(region: functionsRegion);

  static bool get paymentsConfigured => stripePublishableKey.isNotEmpty;

  /// Called once at startup.
  static Future<void> initStripe() async {
    if (!paymentsConfigured) {
      debugPrint(
          'Stripe is not configured: STRIPE_PUBLISHABLE_KEY is missing.');
      return;
    }
    Stripe.publishableKey = stripePublishableKey;
    if (appleMerchantId.isNotEmpty) Stripe.merchantIdentifier = appleMerchantId;
    await Stripe.instance.applySettings();
  }

  /// True when the signed-in user has never paid an order (first book
  /// discount). The server checks it again before pricing.
  Future<bool> isFirstOrder() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return true;
    final paid = await firestore
        .collection('orders')
        .where('uid', isEqualTo: uid)
        .where('status',
            whereIn: OrderStatus.paidStatuses.map((s) => s.id).toList())
        .limit(1)
        .get();
    return paid.docs.isEmpty;
  }

  /// Renders and uploads the print files, creates the order on the server
  /// (which computes the price), then shows the payment sheet.
  Future<CheckoutResult> checkout({
    required Book book,
    required int copies,
    required ShippingAddress address,
    void Function(String step)? onStep,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final orderId = const Uuid().v4();
    final folder = 'orders/$uid/$orderId';

    onStep?.call('render');
    final renderer = await BookService.renderer();
    final interior = await renderer.renderInterior(book);
    final cover = await renderer.renderCover(book);

    onStep?.call('upload');
    final pdf = SettableMetadata(contentType: 'application/pdf');
    await storage.ref('$folder/interior.pdf').putData(interior, pdf);
    await storage.ref('$folder/cover.pdf').putData(cover, pdf);

    onStep?.call('order');
    final response = await functions
        .httpsCallable('createOrder')
        .call<Map<String, dynamic>>({
      'orderId': orderId,
      'albumId': book.albumId,
      'title': book.title,
      'copies': copies,
      'pageCount': book.printedPageCount,
      'interiorPath': '$folder/interior.pdf',
      'coverPath': '$folder/cover.pdf',
      'shipping': address.toJson(),
    });
    final clientSecret = response.data['clientSecret'] as String;

    onStep?.call('pay');
    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        paymentIntentClientSecret: clientSecret,
        merchantDisplayName: 'Memora',
        applePay: const PaymentSheetApplePay(merchantCountryCode: 'FR'),
        googlePay: const PaymentSheetGooglePay(
            merchantCountryCode: 'FR', currencyCode: 'EUR'),
        billingDetails: BillingDetails(
          email: address.email,
          name: '${address.firstName} ${address.lastName}',
        ),
      ),
    );
    try {
      await Stripe.instance.presentPaymentSheet();
      return CheckoutResult.paid;
    } on StripeException catch (e) {
      if (e.error.code == FailureCode.Canceled) return CheckoutResult.canceled;
      rethrow;
    }
  }

  Stream<List<BookOrder>> watchMyOrders() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return Stream.value(const []);
    return firestore
        .collection('orders')
        .where('uid', isEqualTo: uid)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((s) =>
            [for (final d in s.docs) BookOrder.fromJson(d.id, d.data())]);
  }
}
