import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @landingTagline.
  ///
  /// In fr, this message translates to:
  /// **'Des souvenirs que vous pouvez toucher.'**
  String get landingTagline;

  /// No description provided for @landingCta.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon livre'**
  String get landingCta;

  /// No description provided for @landingLogin.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte'**
  String get landingLogin;

  /// No description provided for @saveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarder mon compte'**
  String get saveAccount;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Oups, ça n\'a pas marché : {message}'**
  String errorGeneric(String message);

  /// No description provided for @createBookTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ton livre photo'**
  String get createBookTitle;

  /// No description provided for @createBookIntro.
  ///
  /// In fr, this message translates to:
  /// **'Choisis tes photos, on s\'occupe de la mise en page.'**
  String get createBookIntro;

  /// No description provided for @createBookNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Titre du livre'**
  String get createBookNameLabel;

  /// No description provided for @createBookNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Été 2024 en Bretagne'**
  String get createBookNameHint;

  /// No description provided for @createBookPickPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Choisir mes photos'**
  String get createBookPickPhotos;

  /// No description provided for @createBookAddPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des photos'**
  String get createBookAddPhotos;

  /// No description provided for @createBookPhotoCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune photo} =1{1 photo} other{{count} photos}}'**
  String createBookPhotoCount(int count);

  /// No description provided for @createBookMinPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute au moins {min} photos pour remplir un livre.'**
  String createBookMinPhotos(int min);

  /// No description provided for @createBookTitleMissing.
  ///
  /// In fr, this message translates to:
  /// **'Donne un titre à ton livre.'**
  String get createBookTitleMissing;

  /// No description provided for @createBookSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en page'**
  String get createBookSubmit;

  /// No description provided for @createBookUploading.
  ///
  /// In fr, this message translates to:
  /// **'Envoi des photos {done}/{total}'**
  String createBookUploading(int done, int total);

  /// No description provided for @createBookLayingOut.
  ///
  /// In fr, this message translates to:
  /// **'Mise en page…'**
  String get createBookLayingOut;

  /// No description provided for @previewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu du livre'**
  String get previewTitle;

  /// No description provided for @previewPageCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} pages · 20 × 20 cm · couverture rigide'**
  String previewPageCount(int count);

  /// No description provided for @previewPageOf.
  ///
  /// In fr, this message translates to:
  /// **'Page {index} sur {count}'**
  String previewPageOf(int index, int count);

  /// No description provided for @previewCover.
  ///
  /// In fr, this message translates to:
  /// **'Couverture'**
  String get previewCover;

  /// No description provided for @previewLowRes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 photo risque d\'être floue à l\'impression} other{{count} photos risquent d\'être floues à l\'impression}}'**
  String previewLowRes(int count);

  /// No description provided for @previewBlankPages.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 page blanche sera ajoutée à la fin} other{{count} pages blanches seront ajoutées à la fin}} (minimum d\'impression : 24 pages).'**
  String previewBlankPages(int count);

  /// No description provided for @previewTooLong.
  ///
  /// In fr, this message translates to:
  /// **'Ton livre dépasse {max} pages. Retire quelques pages pour pouvoir l\'imprimer.'**
  String previewTooLong(int max);

  /// No description provided for @previewEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute des photos pour voir ton livre.'**
  String get previewEmpty;

  /// No description provided for @previewOrder.
  ///
  /// In fr, this message translates to:
  /// **'Commander mon livre · {price}'**
  String previewOrder(String price);

  /// No description provided for @previewExportPdf.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en PDF · {price}'**
  String previewExportPdf(String price);

  /// No description provided for @albumSeeBook.
  ///
  /// In fr, this message translates to:
  /// **'Voir mon livre'**
  String get albumSeeBook;

  /// No description provided for @checkoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get checkoutTitle;

  /// No description provided for @checkoutCopies.
  ///
  /// In fr, this message translates to:
  /// **'Exemplaires'**
  String get checkoutCopies;

  /// No description provided for @checkoutCopiesHint.
  ///
  /// In fr, this message translates to:
  /// **'−10 % dès 2 exemplaires, −15 % dès 3. Un pour toi, un pour mamie.'**
  String get checkoutCopiesHint;

  /// No description provided for @checkoutDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get checkoutDelivery;

  /// No description provided for @checkoutFranceOnly.
  ///
  /// In fr, this message translates to:
  /// **'Livraison en France métropolitaine uniquement pour l\'instant.'**
  String get checkoutFranceOnly;

  /// No description provided for @checkoutFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get checkoutFirstName;

  /// No description provided for @checkoutLastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get checkoutLastName;

  /// No description provided for @checkoutAddress1.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get checkoutAddress1;

  /// No description provided for @checkoutAddress2.
  ///
  /// In fr, this message translates to:
  /// **'Complément (facultatif)'**
  String get checkoutAddress2;

  /// No description provided for @checkoutPostcode.
  ///
  /// In fr, this message translates to:
  /// **'Code postal'**
  String get checkoutPostcode;

  /// No description provided for @checkoutCity.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get checkoutCity;

  /// No description provided for @checkoutEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail (pour le suivi)'**
  String get checkoutEmail;

  /// No description provided for @checkoutPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone (pour le livreur)'**
  String get checkoutPhone;

  /// No description provided for @checkoutRequired.
  ///
  /// In fr, this message translates to:
  /// **'Obligatoire'**
  String get checkoutRequired;

  /// No description provided for @checkoutInvalidPostcode.
  ///
  /// In fr, this message translates to:
  /// **'Code postal de France métropolitaine attendu'**
  String get checkoutInvalidPostcode;

  /// No description provided for @checkoutInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail invalide'**
  String get checkoutInvalidEmail;

  /// No description provided for @checkoutBookPrice.
  ///
  /// In fr, this message translates to:
  /// **'{copies} × livre {pages} pages'**
  String checkoutBookPrice(int copies, int pages);

  /// No description provided for @checkoutCopiesDiscount.
  ///
  /// In fr, this message translates to:
  /// **'Remise exemplaires (−{percent} %)'**
  String checkoutCopiesDiscount(int percent);

  /// No description provided for @checkoutFirstOrderDiscount.
  ///
  /// In fr, this message translates to:
  /// **'Remise premier livre'**
  String get checkoutFirstOrderDiscount;

  /// No description provided for @checkoutShippingIncluded.
  ///
  /// In fr, this message translates to:
  /// **'Livraison incluse'**
  String get checkoutShippingIncluded;

  /// No description provided for @checkoutTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get checkoutTotal;

  /// No description provided for @checkoutPay.
  ///
  /// In fr, this message translates to:
  /// **'Payer {price}'**
  String checkoutPay(String price);

  /// No description provided for @checkoutPreparing.
  ///
  /// In fr, this message translates to:
  /// **'Préparation de ton livre…'**
  String get checkoutPreparing;

  /// No description provided for @checkoutPaid.
  ///
  /// In fr, this message translates to:
  /// **'Commande validée ! Tu recevras un e-mail à chaque étape.'**
  String get checkoutPaid;

  /// No description provided for @checkoutCanceled.
  ///
  /// In fr, this message translates to:
  /// **'Paiement annulé.'**
  String get checkoutCanceled;

  /// No description provided for @checkoutLegal.
  ///
  /// In fr, this message translates to:
  /// **'En payant, tu acceptes les conditions générales de vente. Livre personnalisé : pas de droit de rétractation (art. L221-28 du Code de la consommation).'**
  String get checkoutLegal;

  /// No description provided for @ordersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes commandes'**
  String get ordersTitle;

  /// No description provided for @ordersEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de commande. Ton premier livre t\'attend.'**
  String get ordersEmpty;

  /// No description provided for @orderStatusPendingPayment.
  ///
  /// In fr, this message translates to:
  /// **'En attente de paiement'**
  String get orderStatusPendingPayment;

  /// No description provided for @orderStatusPaid.
  ///
  /// In fr, this message translates to:
  /// **'Payée, envoi à l\'imprimeur'**
  String get orderStatusPaid;

  /// No description provided for @orderStatusInProduction.
  ///
  /// In fr, this message translates to:
  /// **'En impression'**
  String get orderStatusInProduction;

  /// No description provided for @orderStatusShipped.
  ///
  /// In fr, this message translates to:
  /// **'Expédiée'**
  String get orderStatusShipped;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Livrée'**
  String get orderStatusDelivered;

  /// No description provided for @orderStatusFailed.
  ///
  /// In fr, this message translates to:
  /// **'Problème, on s\'en occupe'**
  String get orderStatusFailed;

  /// No description provided for @orderStatusCanceled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get orderStatusCanceled;

  /// No description provided for @orderTrack.
  ///
  /// In fr, this message translates to:
  /// **'Suivre le colis'**
  String get orderTrack;

  /// No description provided for @exportPreparing.
  ///
  /// In fr, this message translates to:
  /// **'Création du PDF…'**
  String get exportPreparing;

  /// No description provided for @exportUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Achat indisponible pour le moment.'**
  String get exportUnavailable;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
