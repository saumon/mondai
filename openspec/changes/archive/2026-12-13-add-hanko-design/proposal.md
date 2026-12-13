# Proposal

## Why

Mondai fonctionne mais son interface est un style minimal provisoire, sans identité. « Mondai » signifie « problème » en japonais (問題) : la direction artistique « Hanko », validée sur maquette, fait de chaque vote un coup de tampon (判子, le sceau japonais) et donne à l'application une identité forte, animée et lisible sur mobile comme sur ordinateur.

Maquette de référence : la toile « Mondai — directions artistiques » (artboards Hanko desktop, Hanko mobile et Hanko · Dénoncer un problème).

## What Changes

- Nouvelle identité visuelle « Hanko » sur toutes les pages (accueil, inscription, connexion, Top, Récents, détail, publication, Mon espace) : fond blanc, encre sumi, rouge sceau, logo-sceau 問題, idéogrammes décoratifs (一 二 三 pour les rangs, 賛 et 否 pour les votes, 匿名 et 署名 pour l'anonymat, 受理 à la publication).
- Polices Zen Kaku Gothic New (texte) et Yuji Syuku (idéogrammes au pinceau), **hébergées dans l'application** sous forme de sous-ensembles, sans appel à Google Fonts.
- Mise en page responsive : barre de navigation en haut sur ordinateur, barre d'onglets en bas avec un bouton central « Dénoncer un problème » sur mobile.
- Animations : impression du sceau au chargement, titre qui s'encre lettre à lettre, trait de pinceau, lignes qui apparaissent dans un flou d'encre, scores qui comptent jusqu'à leur valeur, kanji qui flottent en fond, effets au survol, tampon qui s'écrase au vote avec éclaboussures, champ qui tremble en cas d'erreur, grand tampon 受理 à la publication. Toutes désactivées quand l'utilisateur demande de réduire les animations.
- Vote sans rechargement de page, avec un message de confirmation (« Sceau apposé », « Contestation enregistrée », « Vote retiré »).
- Formulaire de publication enrichi : catégories en pastilles, choix « Publier anonymement » / « Signer de mon pseudo » sous forme de deux sceaux (anonyme par défaut), compteurs de caractères et aperçu en direct du problème tel qu'il apparaîtra dans la liste.

Hors périmètre : mode sombre, nouvelles pages, changement des règles métier (validation, classement, anonymat, droits de vote), images ou illustrations autres que les idéogrammes.

## Capabilities

### New Capabilities
- `visual-identity` : identité visuelle de l'application (palette, polices hébergées, logo-sceau, idéogrammes décoratifs), mise en page responsive, animations et leur désactivation, exigences d'accessibilité visuelle.

### Modified Capabilities
- `problem-voting` : le vote s'applique sans rechargement de page et affiche un message de confirmation.
- `problems` : le choix de l'anonymat devient un choix entre deux options (anonyme sélectionnée par défaut) au lieu d'une case à cocher ; le formulaire affiche des compteurs de caractères et un aperçu en direct.

## Impact

- Vues : layout, navigation (desktop et mobile), accueil, authentification, liste, détail, formulaire, Mon espace, partiels de problème et de vote.
- CSS : refonte complète de `app/assets/stylesheets/` ; polices `woff2` dans `app/assets/fonts/`.
- JavaScript : contrôleurs Stimulus (comptage des scores, aperçu et compteurs du formulaire, messages de confirmation) ; aucune dépendance npm ni étape de build.
- `VotesController` : réponse Turbo Stream en plus de la redirection HTML existante.
- Traductions : nouveaux textes et idéogrammes décoratifs dans `config/locales/fr.yml`.
- Tests : adaptation des tests d'intégration et système aux nouveaux sélecteurs, nouveaux tests pour le vote sans rechargement et l'aperçu.
- Aucune migration, aucun changement de route.
