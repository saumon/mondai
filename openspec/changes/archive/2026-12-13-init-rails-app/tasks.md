# Tasks

## 1. Génération du squelette Rails

- [x] 1.1 Vérifier l'outillage : `ruby -v` affiche 3.4.13 et `rails _8.1.4.1_ -v` affiche Rails 8.1.4.1
- [x] 1.2 Générer l'application dans un dossier temporaire `<tmp>/mondai` avec `rails _8.1.4.1_ new <tmp>/mondai --database=sqlite3 --skip-devcontainer` (design D2) et vérifier que la génération et le `bundle install` réussissent
- [x] 1.3 Copier le contenu généré (fichiers cachés compris, sans son `.git/`) à la racine du dépôt, en écrasant le `README.md` actuel (il sera réécrit en 6.1) ; vérifier que `openspec/` et `.git/` sont intacts, que `.ruby-version` vaut toujours `ruby-3.4.13` et que `.gitignore` ignore `config/master.key`
- [x] 1.4 Vérifier que `bin/rails db:prepare` réussit et que `bin/rails test` passe sur le squelette vierge

## 2. Localisation (spec `localization`)

- [x] 2.1 Ajouter la gem `rails-i18n` au Gemfile et vérifier que `bundle install` réussit
- [x] 2.2 Configurer `default_locale = :fr`, `available_locales = [:fr]` et `time_zone = "Europe/Paris"` dans `config/application.rb` ; activer `raise_on_missing_translations` en test et en développement (design D5) ; remplacer `config/locales/en.yml` par `config/locales/fr.yml`
- [x] 2.3 Rendre l'attribut `lang` du layout dépendant de `I18n.locale` et vérifier qu'il vaut `fr` dans le rendu
- [x] 2.4 Écrire les tests couvrant les scénarios de la spec : message de validation en français, mois en français au format long, horodatage UTC affiché à l'heure de Paris, locale non disponible refusée ; vérifier que `bin/rails test` passe

## 3. Page d'accueil (spec `home-page`)

- [x] 3.1 Créer le contrôleur et la vue de la page d'accueil routés sur `root`, avec des textes passant uniquement par `t(...)` et des styles en CSS natif dans `app/assets/stylesheets/` (design D3, D6)
- [x] 3.2 Écrire un test d'intégration (`GET /` → 200, nom « Mondai », `lang="fr"`) et un test système minimal qui affiche la page ; vérifier que `bin/rails test` et `bin/rails test:system` passent
- [x] 3.3 Vérifier que `/up` répond 200 dans un test d'intégration

## 4. Contrôles qualité (spec `quality-gates`)

- [x] 4.1 Vérifier que `config/ci.rb` contient les étapes style, sécurité (bundler-audit, importmap audit, brakeman) et tests, et laisser l'étape `gh signoff` commentée (design D7)
- [x] 4.2 Vérifier que `.github/workflows/ci.yml` se déclenche sur les PR et sur `main`, et qu'il exécute brakeman, bundler-audit, importmap audit, rubocop, les tests et les tests système ; vérifier que `.github/dependabot.yml` suit bundler et github-actions
- [x] 4.3 Lancer `bin/ci` et vérifier que toutes les étapes sont vertes (corriger les éventuelles offenses RuboCop)

## 5. Déploiement (spec `deployment`)

- [x] 5.1 Vérifier que `config/deploy.yml` monte le volume `storage` sur `/rails/storage`, que `config/database.yml` place les bases SQLite de production dans `storage/` et que `.kamal/secrets` ne contient que des références à des secrets (design D8)
- [x] 5.2 Construire l'image avec `docker build -t mondai .`, la lancer avec `RAILS_MASTER_KEY` et vérifier que `/up` répond 200

## 6. Documentation

- [x] 6.1 Réécrire `README.md` : présentation, prérequis (Ruby 3.4.13), démarrage (`bin/setup`, `bin/dev`), tests et `bin/ci`, déploiement Kamal avec les valeurs de `config/deploy.yml` à renseigner ; vérifier que les commandes documentées fonctionnent telles qu'écrites

## 7. Intégration

- [x] 7.1 Lancer `bin/ci` sur l'état final du dépôt et vérifier que toutes les étapes sont vertes ; vérifier que `.github/workflows/ci.yml` est un YAML valide. Ne rien pousser et n'ouvrir aucune PR : le push et la PR sont faits par l'utilisateur.
