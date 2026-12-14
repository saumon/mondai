# Tasks

## 1. Rôle administrateur

- [x] 1.1 Créer la migration qui ajoute `users.admin` (`null: false, default: false`) et rend administrateur le compte d'`id` minimal en SQL brut, avec un `down` qui retire la colonne ; vérifier sur une copie de base peuplée (`bin/rails db:migrate`) que seul le compte le plus ancien est administrateur, puis que `db:rollback` puis `db:migrate` passent et que `db/schema.rb` contient la colonne
- [x] 1.2 Mettre à jour les fixtures (`users(:one)` administrateur, les autres non) et vérifier que la suite de tests existante passe toujours
- [x] 1.3 Attribuer le rôle à l'inscription dans une transaction (`admin = User.none?` puis sauvegarde), sans ajouter `admin` aux paramètres autorisés ; vérifier par des tests : base vide → premier compte administrateur, base peuplée → non administrateur, paramètre `user[admin]=1` ignoré

## 2. Zone d'administration

- [x] 2.1 Ajouter `namespace :admin { resources :users, only: :index }` et `Admin::BaseController` avec la garde `require_admin` (404 pour un non-administrateur) ; vérifier par des tests d'intégration : administrateur → 200, non-administrateur → 404 sans pseudo ni e-mail d'autres comptes, visiteur → redirection vers `/session/new`
- [x] 2.2 Implémenter `Admin::UsersController#index` (requête unique avec le nombre de problèmes, tri du plus ancien au plus récent) et sa vue en tableau accessible : pseudo, e-mail, date d'inscription, nombre de problèmes, mention « Administrateur » ; textes en français dans `config/locales/fr.yml` ; vérifier par des tests : chaque compte affiché une fois avec ses champs, ordre correct, problèmes anonymes comptés, aucun titre ni lien de problème sur la page
- [x] 2.3 Styler la page dans l'identité visuelle existante, avec une carte par compte sur écran étroit (≤ 45rem), sans défilement horizontal ; vérifier visuellement en local sur desktop et en largeur mobile (390 px, adresse e-mail longue comprise), et que le test de localisation passe (aucune clé manquante)

## 3. Point d'entrée

- [x] 3.1 Afficher le lien « Administration » vers `/admin/users` sur `/space` pour les administrateurs uniquement ; vérifier par des tests d'intégration : présent pour l'administrateur, absent pour un autre utilisateur, et `_navigation` et `_tabbar` inchangés

## 4. Intégration

- [x] 4.1 Lancer `bin/ci` (tests, RuboCop, Brakeman) et vérifier qu'il passe sans erreur
- [x] 4.2 Parcourir le flux complet en local : s'inscrire sur une base vide, voir le lien sur `/space`, ouvrir la liste ; inscrire un second compte et vérifier qu'il obtient un 404 sur `/admin/users`

## Workflow follow-up

- Après déploiement, vérifier en production que le propriétaire (compte n°1) voit le lien « Administration » sur `/space` et que `/admin/users` liste les comptes.
- Archiver la change une fois la vérification faite.
