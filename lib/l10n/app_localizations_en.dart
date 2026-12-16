// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get landingTagline => 'Memories you can hold.';

  @override
  String get landingCta => 'Make my book';

  @override
  String get landingLogin => 'I already have an account';

  @override
  String get saveAccount => 'Save my account';

  @override
  String errorGeneric(String message) {
    return 'Oops, that didn\'t work: $message';
  }

  @override
  String get createBookTitle => 'Your photo book';

  @override
  String get createBookIntro => 'Pick your photos, we handle the layout.';

  @override
  String get createBookNameLabel => 'Book title';

  @override
  String get createBookNameHint => 'Summer 2024 in Brittany';

  @override
  String get createBookPickPhotos => 'Pick my photos';

  @override
  String get createBookAddPhotos => 'Add photos';

  @override
  String createBookPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'No photos',
    );
    return '$_temp0';
  }

  @override
  String createBookMinPhotos(int min) {
    return 'Add at least $min photos to fill a book.';
  }

  @override
  String get createBookTitleMissing => 'Give your book a title.';

  @override
  String get createBookSubmit => 'Lay it out';

  @override
  String createBookUploading(int done, int total) {
    return 'Uploading photos $done/$total';
  }

  @override
  String get createBookLayingOut => 'Laying out…';

  @override
  String get previewTitle => 'Book preview';

  @override
  String previewPageCount(int count) {
    return '$count pages · 20 × 20 cm · hardcover';
  }

  @override
  String previewPageOf(int index, int count) {
    return 'Page $index of $count';
  }

  @override
  String get previewCover => 'Cover';

  @override
  String previewLowRes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos may print blurry',
      one: '1 photo may print blurry',
    );
    return '$_temp0';
  }

  @override
  String previewBlankPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blank pages will be added at the end',
      one: '1 blank page will be added at the end',
    );
    return '$_temp0 (print minimum: 24 pages).';
  }

  @override
  String previewTooLong(int max) {
    return 'Your book is over $max pages. Remove a few to print it.';
  }

  @override
  String get previewEmpty => 'Add photos to see your book.';

  @override
  String previewOrder(String price) {
    return 'Order my book · $price';
  }

  @override
  String previewExportPdf(String price) {
    return 'Export as PDF · $price';
  }

  @override
  String get albumSeeBook => 'See my book';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get checkoutCopies => 'Copies';

  @override
  String get checkoutCopiesHint =>
      '−10% from 2 copies, −15% from 3. One for you, one for grandma.';

  @override
  String get checkoutDelivery => 'Delivery';

  @override
  String get checkoutFranceOnly => 'Delivery to mainland France only for now.';

  @override
  String get checkoutFirstName => 'First name';

  @override
  String get checkoutLastName => 'Last name';

  @override
  String get checkoutAddress1 => 'Address';

  @override
  String get checkoutAddress2 => 'Address line 2 (optional)';

  @override
  String get checkoutPostcode => 'Postcode';

  @override
  String get checkoutCity => 'City';

  @override
  String get checkoutEmail => 'Email (for tracking)';

  @override
  String get checkoutPhone => 'Phone (for the courier)';

  @override
  String get checkoutRequired => 'Required';

  @override
  String get checkoutInvalidPostcode => 'Mainland France postcode expected';

  @override
  String get checkoutInvalidEmail => 'Invalid email';

  @override
  String checkoutBookPrice(int copies, int pages) {
    return '$copies × $pages-page book';
  }

  @override
  String checkoutCopiesDiscount(int percent) {
    return 'Copies discount (−$percent%)';
  }

  @override
  String get checkoutFirstOrderDiscount => 'First book discount';

  @override
  String get checkoutShippingIncluded => 'Delivery included';

  @override
  String get checkoutTotal => 'Total';

  @override
  String checkoutPay(String price) {
    return 'Pay $price';
  }

  @override
  String get checkoutPreparing => 'Preparing your book…';

  @override
  String get checkoutPaid =>
      'Order confirmed! You\'ll get an email at every step.';

  @override
  String get checkoutCanceled => 'Payment canceled.';

  @override
  String get checkoutLegal =>
      'By paying you accept the terms of sale. Personalised product: no right of withdrawal.';

  @override
  String get ordersTitle => 'My orders';

  @override
  String get ordersEmpty => 'No orders yet. Your first book is waiting.';

  @override
  String get orderStatusPendingPayment => 'Awaiting payment';

  @override
  String get orderStatusPaid => 'Paid, sending to the printer';

  @override
  String get orderStatusInProduction => 'Printing';

  @override
  String get orderStatusShipped => 'Shipped';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderStatusFailed => 'Problem, we\'re on it';

  @override
  String get orderStatusCanceled => 'Canceled';

  @override
  String get orderTrack => 'Track parcel';

  @override
  String get exportPreparing => 'Creating the PDF…';

  @override
  String get exportUnavailable => 'Purchase unavailable right now.';
}
