# Tasks

## 1. Fondations : jetons, polices, idéogrammes

- [x] 1.1 Générer les sous-ensembles `woff2` de Zen Kaku Gothic New (400, 700, 900 ; latin et accents français) et de Yuji Syuku (idéogrammes décoratifs listés dans `design.md`) avec `pyftsubset` depuis un environnement Python temporaire hors du projet, les placer dans `app/assets/fonts/` avec les licences OFL et un `README.md` (sources, commande, liste des caractères) ; vérifier que chaque fichier fait moins de 60 Ko et s'ouvre dans le navigateur
- [x] 1.2 Réécrire `base.css` avec les jetons de `design.md` (couleurs, `color-scheme: light`, `@font-face` avec `font-display: swap`, durées et courbes d'animation, focus visible, règle globale `prefers-reduced-motion`), et ajouter les idéogrammes décoratifs sous `decor` dans `fr.yml` avec le helper `kanji_numeral` et son test (1, 10, 11, 20, 99, 100, 999) ; vérifier avec `bin/rails test`
- [x] 1.3 Ajouter un test d'intégration qui vérifie qu'aucune page (accueil, connexion, Top) ne référence d'URL externe dans son `<head>`, et un test qui vérifie que chaque caractère de `fr.decor` figure dans la liste des caractères du sous-ensemble Yuji Syuku (`app/assets/fonts/README.md`) ; vérifier avec `bin/rails test`

## 2. Layout et navigation responsive

- [x] 2.1 Refaire le layout : en-tête avec logo-sceau 問題 animé, région `aria-live` `#toasts` qui accueille aussi les messages flash, kanji flottants décoratifs, et le favicon au sceau 問題 (`public/icon.svg`, `public/icon.png`) ; vérifier visuellement l'en-tête à 1 440 px et 390 px
- [x] 2.2 Refaire `shared/_navigation` en barre du haut (écrans larges) et barre d'onglets du bas avec le bouton central « Dénoncer un problème » (720 px ou moins), et adapter les tests du requirement « Navigation » (liens présents, visiteur sans navigation) ; vérifier avec `bin/rails test test/integration/spaces_test.rb`
- [x] 2.3 Ajouter le contrôleur Stimulus `toast` (masquage après 4 s, pause au survol, erreurs persistantes, aucun masquage animé si mouvement réduit) et l'appliquer aux messages flash ; vérifier par un test système que le message « Votre problème a été publié. » apparaît puis disparaît

## 3. Pages publiques et authentification

- [x] 3.1 Restyler l'accueil, l'inscription et la connexion à l'identité Hanko (titre qui s'encre, trait de pinceau, champs avec soulignement animé au focus, champ en erreur qui tremble) ; vérifier avec `bin/rails test` et une capture à 1 440 px et 390 px de chaque page

## 4. Listes, détail et Mon espace

- [x] 4.1 Refaire `problems/index` et `problems/_problem` : onglets Top et Récents avec pastille glissante, rang en idéogramme (`kanji_numeral`) avec rang en français pour les lecteurs d'écran, date au pinceau dans les Récents, apparition décalée des lignes, survol (rang qui pivote, soulignement du titre), cible `dom_id(problem, :counts)` pour les décomptes ; adapter `test/integration/problems_test.rb` et `problem_anonymity_test.rb` ; vérifier avec `bin/rails test test/integration`
- [x] 4.2 Ajouter le contrôleur Stimulus `count-up` (comptage des scores au premier affichage, valeur finale directe si mouvement réduit ou si `data-count-up-animate-value` est faux) ; vérifier par un test système que le score affiché correspond à la valeur finale
- [x] 4.3 Restyler le détail d'un problème (description en texte brut avec retours à la ligne) et Mon espace (pseudo, liste de mes problèmes, état vide) ; vérifier avec `bin/rails test test/integration` et une capture à 1 440 px et 390 px

## 5. Votes animés sans rechargement

- [x] 5.1 Refaire `votes/_vote` en sceaux 賛 et 否 (cible `dom_id(problem, :vote)`, sceau plein et `aria-pressed` pour mon vote, éclaboussures et onde à l'apparition, noms accessibles « Soutenir ce problème » et « Contester ce problème », score seul pour l'auteur), et adapter `test/integration/votes_test.rb` ; vérifier avec `bin/rails test test/integration/votes_test.rb`
- [x] 5.2 Faire répondre `VotesController` en `turbo_stream` (remplacement du vote et des décomptes, message de confirmation dans `#toasts`, statut 422 et message d'erreur en cas de refus) en gardant la redirection HTML, avec des tests d'intégration couvrant chaque scénario du requirement « Vote sans rechargement de page » côté serveur ; vérifier avec `bin/rails test test/integration/votes_test.rb`
- [x] 5.3 Ajouter un test système de vote sans rechargement (marqueur `window` conservé, sceau plein, score et décomptes mis à jour, message affiché, focus conservé sur le bouton) ; vérifier avec `bin/rails test:system`

## 6. Formulaire de publication

- [x] 6.1 Refaire `problems/new` : catégories en boutons radio stylés en pastilles tamponnées, anonymat en deux boutons radio « Publier anonymement » (cochée par défaut) et « Signer de mon pseudo » en sceaux 匿名 et 署名 avec la phrase d'explication, champs en erreur qui tremblent ; adapter les tests des requirements « Publication d'un problème » et « Publication anonyme ou signée » (option par défaut, choix signé) ; vérifier avec `bin/rails test test/integration`
- [x] 6.2 Ajouter le contrôleur Stimulus `problem-preview` (compteurs « n / 120 » et « n / 5000 », aperçu du titre, de la catégorie et de l'auteur selon l'anonymat) et un test système couvrant les scénarios du requirement « Aide à la saisie d'un problème » ; vérifier avec `bin/rails test:system`
- [x] 6.3 Afficher le tampon 受理 sur la page de détail après une publication réussie (flash `stamped`), avec un test d'intégration (présent juste après la publication, absent à la visite suivante) ; vérifier avec `bin/rails test test/integration/problems_test.rb`

## 7. Vérification d'ensemble

- [x] 7.1 Ajouter `--force-prefers-reduced-motion` aux options Chrome des tests système et vérifier que toute la suite passe sans attente liée aux animations ; vérifier avec `bin/rails test:system` lancé trois fois de suite
- [x] 7.2 Vérifier visuellement toutes les pages (accueil, inscription, connexion, Top, Récents, détail, publication, Mon espace) à 1 440 px et 390 px par captures depuis un test système temporaire supprimé ensuite, en contrôlant l'absence de débordement horizontal, le contraste et la conformité à la maquette Hanko
- [x] 7.3 Exécuter `bin/ci` et vérifier que tout passe sans avertissement

## Workflow follow-up

- Archiver le change (`/openspec-archive-change`), puis `/saumon-finish` et `/saumon-deploy`.
