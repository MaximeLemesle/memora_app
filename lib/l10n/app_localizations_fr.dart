// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get landingTagline => 'Des souvenirs que vous pouvez toucher.';

  @override
  String get landingCta => 'Créer mon livre';

  @override
  String get landingLogin => 'J\'ai déjà un compte';

  @override
  String get saveAccount => 'Sauvegarder mon compte';

  @override
  String errorGeneric(String message) {
    return 'Oups, ça n\'a pas marché : $message';
  }

  @override
  String get createBookTitle => 'Ton livre photo';

  @override
  String get createBookIntro =>
      'Choisis tes photos, on s\'occupe de la mise en page.';

  @override
  String get createBookNameLabel => 'Titre du livre';

  @override
  String get createBookNameHint => 'Été 2024 en Bretagne';

  @override
  String get createBookPickPhotos => 'Choisir mes photos';

  @override
  String get createBookAddPhotos => 'Ajouter des photos';

  @override
  String createBookPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'Aucune photo',
    );
    return '$_temp0';
  }

  @override
  String createBookMinPhotos(int min) {
    return 'Ajoute au moins $min photos pour remplir un livre.';
  }

  @override
  String get createBookTitleMissing => 'Donne un titre à ton livre.';

  @override
  String get createBookSubmit => 'Mettre en page';

  @override
  String createBookUploading(int done, int total) {
    return 'Envoi des photos $done/$total';
  }

  @override
  String get createBookLayingOut => 'Mise en page…';

  @override
  String get previewTitle => 'Aperçu du livre';

  @override
  String previewPageCount(int count) {
    return '$count pages · 20 × 20 cm · couverture rigide';
  }

  @override
  String previewPageOf(int index, int count) {
    return 'Page $index sur $count';
  }

  @override
  String get previewCover => 'Couverture';

  @override
  String previewLowRes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos risquent d\'être floues à l\'impression',
      one: '1 photo risque d\'être floue à l\'impression',
    );
    return '$_temp0';
  }

  @override
  String previewBlankPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages blanches seront ajoutées à la fin',
      one: '1 page blanche sera ajoutée à la fin',
    );
    return '$_temp0 (minimum d\'impression : 24 pages).';
  }

  @override
  String previewTooLong(int max) {
    return 'Ton livre dépasse $max pages. Retire quelques pages pour pouvoir l\'imprimer.';
  }

  @override
  String get previewEmpty => 'Ajoute des photos pour voir ton livre.';

  @override
  String previewOrder(String price) {
    return 'Commander mon livre · $price';
  }

  @override
  String previewExportPdf(String price) {
    return 'Exporter en PDF · $price';
  }

  @override
  String get albumSeeBook => 'Voir mon livre';

  @override
  String get checkoutTitle => 'Commande';

  @override
  String get checkoutCopies => 'Exemplaires';

  @override
  String get checkoutCopiesHint =>
      '−10 % dès 2 exemplaires, −15 % dès 3. Un pour toi, un pour mamie.';

  @override
  String get checkoutDelivery => 'Livraison';

  @override
  String get checkoutFranceOnly =>
      'Livraison en France métropolitaine uniquement pour l\'instant.';

  @override
  String get checkoutFirstName => 'Prénom';

  @override
  String get checkoutLastName => 'Nom';

  @override
  String get checkoutAddress1 => 'Adresse';

  @override
  String get checkoutAddress2 => 'Complément (facultatif)';

  @override
  String get checkoutPostcode => 'Code postal';

  @override
  String get checkoutCity => 'Ville';

  @override
  String get checkoutEmail => 'E-mail (pour le suivi)';

  @override
  String get checkoutPhone => 'Téléphone (pour le livreur)';

  @override
  String get checkoutRequired => 'Obligatoire';

  @override
  String get checkoutInvalidPostcode =>
      'Code postal de France métropolitaine attendu';

  @override
  String get checkoutInvalidEmail => 'E-mail invalide';

  @override
  String checkoutBookPrice(int copies, int pages) {
    return '$copies × livre $pages pages';
  }

  @override
  String checkoutCopiesDiscount(int percent) {
    return 'Remise exemplaires (−$percent %)';
  }

  @override
  String get checkoutFirstOrderDiscount => 'Remise premier livre';

  @override
  String get checkoutShippingIncluded => 'Livraison incluse';

  @override
  String get checkoutTotal => 'Total';

  @override
  String checkoutPay(String price) {
    return 'Payer $price';
  }

  @override
  String get checkoutPreparing => 'Préparation de ton livre…';

  @override
  String get checkoutPaid =>
      'Commande validée ! Tu recevras un e-mail à chaque étape.';

  @override
  String get checkoutCanceled => 'Paiement annulé.';

  @override
  String get checkoutLegal =>
      'En payant, tu acceptes les conditions générales de vente. Livre personnalisé : pas de droit de rétractation (art. L221-28 du Code de la consommation).';

  @override
  String get ordersTitle => 'Mes commandes';

  @override
  String get ordersEmpty =>
      'Pas encore de commande. Ton premier livre t\'attend.';

  @override
  String get orderStatusPendingPayment => 'En attente de paiement';

  @override
  String get orderStatusPaid => 'Payée, envoi à l\'imprimeur';

  @override
  String get orderStatusInProduction => 'En impression';

  @override
  String get orderStatusShipped => 'Expédiée';

  @override
  String get orderStatusDelivered => 'Livrée';

  @override
  String get orderStatusFailed => 'Problème, on s\'en occupe';

  @override
  String get orderStatusCanceled => 'Annulée';

  @override
  String get orderTrack => 'Suivre le colis';

  @override
  String get exportPreparing => 'Création du PDF…';

  @override
  String get exportUnavailable => 'Achat indisponible pour le moment.';
}
