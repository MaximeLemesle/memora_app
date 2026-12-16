# Memora v2 : ce qu'il reste à faire à la main

Le code est prêt sur la branche `claude/memora-v2`. Ce qui suit demande ton compte, ta carte ou ta signature : je ne peux pas le faire à ta place. Compte environ 2 h au total, hors délais de validation d'Apple.

Rien n'est déployé. Rien n'est en production. Tant que `GELATO_ORDER_TYPE` vaut `draft`, aucune commande n'est imprimée, même payée.

## 0. Avant tout (5 min)

- [ ] Vérifier si ton dossier local `/Applications/Flutter/05_memora/memora_app` a des changements non poussés sur `main`. J'ai travaillé à partir de GitHub. Si oui : pousse-les, puis `git merge main` dans la branche.
- [ ] Flutter 3.50.3 en local (`flutter upgrade`), puis `flutter pub get` et `cd ios && pod install`.

## 1. Firebase (20 min)

- [ ] Passer le projet `memora-5db6f` au **forfait Blaze** (paiement à l'usage, obligatoire pour les Cloud Functions). Mettre une alerte budget à 10 €.
- [ ] Authentication > Sign-in method : activer **Anonyme**.
- [ ] Analytics : vérifier qu'il est activé sur le projet.
- [ ] **Comparer les règles** `firestore.rules` et `storage.rules` du dépôt avec celles de la console avant de les déployer : elles remplacent l'existant.
- [ ] IAM : donner au compte de service des Functions le rôle **Service Account Token Creator** (nécessaire pour les URL signées envoyées à l'imprimeur).
- [ ] Déployer : `firebase deploy --only firestore,storage,functions`

## 2. Stripe (30 min)

- [ ] Créer le compte Stripe (micro-entreprise, IBAN pro).
- [ ] Secrets (jamais dans le code ni dans le chat) :
  ```
  firebase functions:secrets:set STRIPE_SECRET_KEY
  firebase functions:secrets:set STRIPE_WEBHOOK_SECRET
  ```
- [ ] Webhook Stripe vers `https://europe-west1-memora-5db6f.cloudfunctions.net/stripeWebhook`, événements `payment_intent.succeeded` et `charge.refunded`.
- [ ] Apple Pay : créer un Merchant ID `merchant.fr.memora` (Apple Developer), téléverser le certificat demandé par Stripe, puis cocher la capability Apple Pay dans Xcode (Runner > Signing & Capabilities).
- [ ] Lancer l'app avec les clés publiques :
  ```
  flutter run --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_... --dart-define=APPLE_MERCHANT_ID=merchant.fr.memora
  ```

## 3. Gelato (30 min)

- [ ] Compte Gelato, clé API, puis :
  ```
  firebase functions:secrets:set GELATO_API_KEY
  firebase functions:secrets:set GELATO_WEBHOOK_TOKEN   # une longue chaîne aléatoire
  ```
- [ ] Trouver le `productUid` du livre photo **20 × 20 cm, couverture rigide** dans le catalogue Gelato, et le mettre dans `functions/.env` : `GELATO_PRODUCT_UID=...`
- [ ] Vérifier dans leur doc **le gabarit du livre** : fond perdu, pages min et max, multiple de pages, épaisseur du dos, types de fichiers attendus (`default` et `cover` aujourd'hui). Les valeurs à reporter sont marquées `TODO(print)` dans `book_format.dart`, `book_pdf_renderer.dart` et `gelato.ts`.
- [ ] Webhook Gelato vers `https://europe-west1-memora-5db6f.cloudfunctions.net/gelatoWebhook?token=<GELATO_WEBHOOK_TOKEN>`.
- [ ] **Commande test** : un vrai livre payé avec ta carte en mode test Stripe, qui arrive chez Gelato en brouillon. Vérifier le brouillon dans leur tableau de bord, puis le valider à la main pour recevoir l'exemplaire.
- [ ] Une fois l'exemplaire validé : `GELATO_ORDER_TYPE=order` dans `functions/.env`, redéployer. C'est l'interrupteur de la production.

## 4. App Store Connect (20 min + validation Apple)

- [ ] Créer l'achat intégré **consommable** `memora_pdf_export` à 4,99 €.
- [ ] Remplir le questionnaire de confidentialité (photos, e-mail, adresse de livraison, Analytics).
- [ ] Note de revue : « Les livres imprimés sont des biens physiques payés via Stripe (règle 3.1.3(e)). L'export PDF est un bien numérique vendu en achat intégré. »

## 5. Juridique (avec Jeff et un modèle)

- [ ] **CGV** : produit personnalisé sans droit de rétractation (art. L221-28 du Code de la consommation), délais, réclamations sur défaut d'impression. Le texte de l'écran de paiement y fait référence.
- [ ] Mentions légales et politique de confidentialité à jour (Stripe et Gelato comme sous-traitants).
- [ ] Confirmer avec Jeff que le prix Gelato est **HT** (piste 64 de `optimisations.md`).

## 6. Alerte « commande payée mais pas imprimée »

- [ ] Cloud Logging > Alertes basées sur les journaux : filtre `jsonPayload.message="PRINTER_ORDER_FAILED"`, notification par e-mail. C'est le seul cas où un client a payé sans que rien ne parte : il faut le voir dans l'heure.

## Où se règlent les choses

| Quoi | Où |
|---|---|
| Prix, remises | `lib/features/book/domain/pricing.dart` **et** `functions/src/pricing.ts`, plus `test/fixtures/pricing_cases.json` (les tests vérifient que les trois s'accordent) |
| Format du livre | `lib/features/book/domain/book_format.dart` |
| Gabarits de pages | `lib/features/book/domain/page_template.dart` |
| Nombre minimum de photos | `CreateBookPage.minPhotos` (12) |
| Textes FR et EN | `lib/l10n/app_fr.arb`, `app_en.arb`, puis `flutter gen-l10n` |
| Imprimeur | `functions/src/gelato.ts`, comparatif dans `docs/imprimeurs.md` |
