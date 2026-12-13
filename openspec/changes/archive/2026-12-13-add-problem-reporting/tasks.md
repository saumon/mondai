# Tasks

## 1. Modèle des problèmes

- [x] 1.1 Créer la migration et le modèle `Problem` (auteur, titre, description, catégorie en `enum` à neuf valeurs avec `validate: true`, `anonymous` à `true` par défaut, normalisation et longueurs) avec `has_many :problems` sur `User`, les libellés d'attributs et de catégories dans `fr.yml`, les fixtures `problems.yml` et `test/models/problem_test.rb` (champ manquant, longueurs, espaces retirés, catégorie inconnue, anonyme par défaut) ; vérifier avec `bin/rails db:migrate` et `bin/rails test test/models`

## 2. Modèle des votes et score

- [x] 2.1 Créer la migration et le modèle `Vote` (valeur +1 ou −1 avec contrainte `CHECK`, index unique utilisateur et problème, refus du vote sur son propre problème) et la portée `Problem.with_scores` (score, votes pour et contre, tri Top et Récents), avec les fixtures `votes.yml` et des tests de modèle (contraintes en base, refus sur son propre problème, score à 0 sans vote, ordre Top avec égalité, ordre Récents) ; vérifier avec `bin/rails test test/models`

## 3. Publication, listes et détail

- [x] 3.1 Déclarer les routes `problems` (index, show, new, create) et créer `ProblemsController` avec les vues de formulaire, de liste (Top et Récents, message si vide) et de détail (404 si inexistant), la description rendue en texte brut, et `test/integration/problems_test.rb` couvrant les requirements « Publication d'un problème », « Contenu d'un problème », « Catégories », « Pas de modification ni de suppression », « Liste Top », « Liste Récents » et « Détail d'un problème » ; vérifier avec `bin/rails test test/integration/problems_test.rb`
- [x] 3.2 Ajouter le helper `problem_author` (« Vous », « Un salarié », pseudo) utilisé par toutes les vues, et des tests d'intégration du requirement « Publication anonyme ou signée » vérifiant notamment l'absence du pseudo de l'auteur dans le corps HTML d'un problème anonyme ; vérifier avec `bin/rails test test/integration`

## 4. Votes

- [x] 4.1 Déclarer la ressource imbriquée `vote` (update, destroy), créer `VotesController` et les boutons de vote (mise en évidence de mon vote, absents sur mes problèmes, décompte pour et contre), et `test/integration/votes_test.rb` couvrant les requirements de `problem-voting` (premier vote, vote négatif, unicité, valeur invalide, visiteur, changement, annulation, annulation sans vote, refus sur son propre problème, décompte, confidentialité des votants) ; vérifier avec `bin/rails test test/integration/votes_test.rb`

## 5. Navigation, Mon espace et redirections

- [x] 5.1 Rediriger vers `/problems` après connexion, après inscription et depuis `/` pour un connecté, et mettre à jour les tests existants (`sessions_test`, `sign_ups_test`, `spaces_test`, `home_page_test`, test système d'authentification) ; vérifier avec `bin/rails test` et `bin/rails test:system`
- [x] 5.2 Ajouter la barre de navigation des utilisateurs connectés et la liste « Mes problèmes » dans `/space`, avec des tests d'intégration des requirements « Navigation » et « Mes problèmes dans Mon espace » ; vérifier avec `bin/rails test test/integration`

## 6. Interface et parcours complet

- [x] 6.1 Ajouter les styles de la liste, du détail, du formulaire, des boutons de vote et de la navigation, cohérents avec `base.css`, et vérifier visuellement `/problems`, `/problems?sort=recent`, `/problems/new`, `/problems/:id` et `/space`
- [x] 6.2 Ajouter `test/system/problems_test.rb` : publier un problème anonyme, le retrouver dans Mon espace, voter dessus depuis un autre compte, vérifier le score et l'ordre du Top ; vérifier avec `bin/rails test:system`
- [x] 6.3 Exécuter `bin/ci` et vérifier que tout passe sans avertissement

## Workflow follow-up

- Archiver la change après revue, puis vérifier que `openspec/specs/problems/spec.md` et `openspec/specs/problem-voting/spec.md` existent et que `authentication` et `home-page` redirigent vers `/problems`.
- Déployer avec `/saumon-deploy` : migrations additives, sans perte de données.
