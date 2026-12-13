# Tasks

## 1. Générateur et nettoyage

- [x] 1.1 Lancer `bin/rails generate authentication`, puis `bin/rails db:migrate`, et vérifier que `db/schema.rb` contient les tables `users` et `sessions` et que `bcrypt` figure dans `Gemfile.lock`
- [x] 1.2 Supprimer le mot de passe oublié (contrôleur, mailer, vues, prévisualisation, tests générés, route `resources :passwords`, lien dans la vue de connexion) et vérifier avec `bin/rails routes` qu'aucune route `passwords` ne subsiste et avec `grep -ri password_mailer\|PasswordsController app config test` qu'il ne reste aucune référence

## 2. Modèle utilisateur

- [x] 2.1 Configurer `User` (normalisation de l'adresse, format, unicité, mot de passe de 12 caractères minimum avec confirmation) et ajouter `test/models/user_test.rb` couvrant les scénarios « Adresse déjà utilisée », « Casse et espaces ignorés », « Mot de passe trop court » et « Stockage » ; vérifier avec `bin/rails test test/models`
- [x] 2.2 Ajouter `test/fixtures/users.yml` avec une empreinte `bcrypt` valide et vérifier que les tests de modèle l'utilisent

## 3. Routes, contrôleurs et redirections

- [x] 3.1 Déclarer `resource :sign_up, only: %i[show create]` et `resource :space, only: :show`, et vérifier avec `bin/rails routes` que `/sign_up`, `/session`, `/session/new` et `/space` existent et que toutes les URLs sont en anglais
- [x] 3.2 Créer `SignUpsController` (affichage, création, connexion automatique, statut 422 en cas d'échec, `rate_limit`) et `test/integration/sign_ups_test.rb` couvrant les scénarios de la requirement « Inscription » et « Limitation des tentatives » (inscription) ; vérifier avec `bin/rails test test/integration/sign_ups_test.rb`
- [x] 3.3 Créer `SpacesController#show` protégé, adapter `after_authentication_url` vers `/space`, la déconnexion vers `/`, et ajouter `test/integration/sessions_test.rb` et `test/integration/spaces_test.rb` couvrant connexion, identifiants incorrects, déconnexion, accès à `/space` connecté et non connecté, et limitation de la connexion ; vérifier avec `bin/rails test test/integration`
- [x] 3.4 Rendre `PagesController#home` public et rediriger un utilisateur connecté vers `/space`, en complétant `test/integration/home_page_test.rb` pour les scénarios « Visite de la racine », « Liens d'accès au compte » et « Visite de la racine par un utilisateur connecté » ; vérifier avec `bin/rails test test/integration/home_page_test.rb`

## 4. Vues et textes en français

- [x] 4.1 Réécrire les vues de connexion, d'inscription, de page privée et d'accueil avec des clés `t(".clé")`, y compris liens, boutons et messages flash, et compléter `config/locales/fr.yml` (libellés d'attributs et validations) ; vérifier que `bin/rails test test/i18n` passe et qu'aucun texte anglais n'apparaît dans les réponses des tests d'intégration
- [x] 4.2 Ajouter les styles des formulaires et de la page privée, cohérents avec `base.css`, et vérifier visuellement `/`, `/sign_up`, `/session/new` et `/space` avec `bin/dev`

## 5. Parcours complet et contrôles qualité

- [x] 5.1 Ajouter `test/system/authentication_test.rb` : inscription, arrivée sur `/space`, déconnexion, retour sur `/`, reconnexion ; vérifier avec `bin/rails test:system`
- [x] 5.2 Exécuter `bin/ci` (rubocop, bundler-audit, brakeman, tests, seeds, tests système) et vérifier que tout passe sans avertissement

## Workflow follow-up

- Archiver la change après revue, puis vérifier que `openspec/specs/authentication/spec.md` existe et que `home-page` contient la requirement modifiée.
