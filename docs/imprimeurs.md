# Imprimeurs de livres photo : comparatif hors Gelato

Recherche du 16/12/2026. Critères qui comptent pour Memora : une **API** (sinon rien n'est automatisable), une **impression dans l'UE** (sinon TVA et frais d'import à la livraison en France, point soulevé par Jeff), un **format carré à couverture rigide**, et le **prix de gros**.

Le code n'est lié à aucun imprimeur en particulier : seul `functions/src/gelato.ts` parle à Gelato. Changer d'imprimeur, c'est réécrire ce fichier (une centaine de lignes) et le format dans `lib/features/book/domain/book_format.dart`.

## Synthèse

| Imprimeur | API | Impression UE pour la France | Livre carré rigide | Prix indicatif | Verdict |
|---|---|---|---|---|---|
| **Gelato** (référence) | Oui, v4 | Oui, réseau local | Oui | À confirmer par devis | Choix par défaut |
| **Lulu** | Oui, gratuite | Oui, usine en France | 8,5 × 8,5 po (21,6 cm), pas 20 × 20 | Dès 14,76 $ + frais de commande | Meilleur plan B |
| **Prodigi** (ex-Peecho) | Oui, v5, bac à sable | Non confirmé pour les livres | Oui, rigide et à plat (layflat) | Layflat dès 17,53 £, rigide ~22 $ les 24 pages | Bon produit, risque d'import UK |
| **Blurb** | Oui | Pays-Bas | Oui, spécialiste layflat | ~109 $ le layflat 20 pages | Trop cher pour 44 € de prix public |
| **Printful** | Oui | Non, livres imprimés aux USA | Limité | n.c. | À écarter |
| **HP Brand Centre** | Oui, vers 700+ imprimeurs | Selon l'imprimeur routé | Selon l'imprimeur | Sur devis | Option si on grossit |
| **Printofoto** | API JSON gratuite (2015) | France | n.c. | n.c. | Statut actuel non vérifié |
| Photoweb, CEWE, Cheerz, Lalalab, Printoclock, Hexaprint, Rhinos | Pas d'API publique trouvée | Oui | Oui | n.c. | Inutilisables en automatique |

## Détail

### Lulu
**Pour.** API gratuite, on ne paie que l'impression et le port. Usines en Australie, Canada, France, Inde, Royaume-Uni et USA, la commande part vers la plus proche : un livre pour la France est imprimé en France. Endpoint de validation des fichiers avant commande, utile pour attraper un PDF mal formé avant de payer. Production en 3 à 5 jours ouvrés, environ 5 pour la couverture rigide.
**Contre.** Pas de 20 × 20 cm : le carré est en 8,5 × 8,5 pouces (21,6 cm). Il faudrait ajouter ce format dans `book_format.dart`, ce qui prend dix minutes. Le calculateur de port affiche les prix **hors TVA UE** : vérifier le prix TTC réel avant de fixer la marge. Positionnement historique sur le livre texte, rendu photo à juger sur un exemplaire.

### Prodigi (a racheté Peecho)
**Pour.** API v5 propre avec bac à sable, livres rigides, souples et à plat (layflat), impression HP Indigo. C'est l'imprimeur derrière les livres de Polarsteps (via Peecho), donc éprouvé sur exactement ce cas d'usage.
**Contre.** Siège et production principale au Royaume-Uni. Une source parle de sites en Europe continentale, mais je n'ai pas trouvé de confirmation que les **livres photo** y sont imprimés. Si le livre part du Royaume-Uni, la TVA à l'import et les frais de dédouanement tombent sur ton client à la livraison, ce que Jeff a déconseillé. Abonnement payant pour les meilleurs tarifs (35 à 40 £ par mois).

### Blurb
**Pour.** Spécialiste du livre photo haut de gamme et du layflat, API d'impression, usine aux Pays-Bas.
**Contre.** Prix de gros incompatible avec un livre vendu 44 € : un layflat 20 pages en 10 × 8 pouces tourne autour de 109 $. Utile seulement pour une future gamme « premium ».

### Printful
**Pour.** Plateforme connue, API solide.
**Contre.** Les livres sont imprimés aux USA. Port, délais et import vers la France : à écarter.

### HP Brand Centre
**Pour.** Une seule API qui route vers plus de 700 imprimeurs.
**Contre.** Pensé pour des volumes et des marques. Sur devis, onboarding plus lourd. À regarder à partir de quelques centaines de livres par mois.

### Printofoto
**Pour.** Français, API JSON gratuite, impression via un réseau de partenaires.
**Contre.** La seule source date de 2015. Je n'ai pas pu vérifier que le service existe encore et sous quelle forme. Un mail de 5 minutes avant d'y penser.

### Les marques grand public françaises
Photoweb, CEWE (et Cheerz), Lalalab, Printoclock, Hexaprint, Rhinos : bons produits, mais aucune API publique trouvée. Sans API, chaque commande serait une saisie manuelle, ce qui casse le « 100 % automatisé ». Seule piste : un partenariat négocié en direct, une fois des volumes à montrer.

## Recommandation

1. **Gelato reste le premier choix** : API, impression en France, et c'est ce qui est branché. Commander un exemplaire test avant le lancement.
2. **Lulu comme plan B** si le devis ou l'exemplaire Gelato déçoit : impression en France, API gratuite. Coût du changement : réécrire `gelato.ts` et ajouter le format 21,6 cm.
3. **Prodigi** seulement s'ils confirment par écrit une impression des livres dans l'UE.

## Sources

- gelato.com/gelato-vs-prodigi, ecommerceceo.com, bootstrappingecommerce.com (comparatifs Gelato, Prodigi, Printful)
- lulu.com/print-api et le guide PDF « scaling » de Lulu (usines, prix, validation de fichiers)
- prodigi.com/blog/photo-books-now-available (gamme livres)
- europeanpurpose.com/tool/peecho (rachat de Peecho)
- github.com/pm100/pixie, issue 131 (prix Prodigi relevés par un tiers)
- lemondeinformatique.fr, article Printofoto (2015)
- hp.com, HP Brand Centre
