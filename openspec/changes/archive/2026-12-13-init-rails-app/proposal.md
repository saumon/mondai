# Proposal

## Why

Le dépôt Mondai ne contient encore qu'un README vide, la configuration OpenSpec et un `.ruby-version`. Avant toute fonctionnalité, il faut un socle Ruby on Rails à l'état de l'art : une application qui démarre, qui parle français, qui est vérifiée automatiquement (style, sécurité, tests) et qui sait se déployer, pour que chaque change suivant parte d'une base saine et verte.

## What Changes

- Génération d'une application Rails 8.1.4.1 (Ruby 3.4.13, SQLite) dans le dépôt existant, avec la pile omakase par défaut : Propshaft, Importmap, Turbo, Stimulus, Solid Cache / Queue / Cable, Puma + Thruster.
- CSS natif servi par Propshaft, sans préprocesseur ni framework CSS (pas d'option `--css`).
- Tests avec Minitest, tests système inclus.
- Application en français uniquement : locale par défaut `fr`, fuseau horaire `Europe/Paris`, traductions Rails via la gem `rails-i18n`, textes des vues passant par `t(...)`.
- Une page d'accueil minimale en français, servie à la racine.
- Contrôles qualité : RuboCop (omakase), Brakeman, bundler-audit, audit Importmap, exécutés en local par `bin/ci` (sans `gh signoff`) et sur GitHub Actions ; Dependabot activé.
- Déploiement : Dockerfile de production et configuration Kamal pour un VPS unique, base SQLite sur le volume persistant `storage/` ; les valeurs propres au serveur (IP, registry, domaine) restent à compléter.
- Remplacement du README vide par un README décrivant le projet et son démarrage.

Hors périmètre :
- Authentification : elle fera l'objet d'un change séparé (`add-authentication`).
- Devcontainer : non généré.
- Toute autre langue que le français.

## Capabilities

### New Capabilities

- `localization` : langue (français uniquement) et fuseau horaire de l'application, et traduction des textes affichés.
- `home-page` : page servie à la racine du site.
- `quality-gates` : contrôles automatiques (style, sécurité, tests) qu'un changement doit passer, en local et sur la CI.
- `deployment` : construction de l'image de production et persistance des données SQLite sur le serveur cible.

### Modified Capabilities

Aucune : le projet n'a encore aucune spec.

## Impact

- Création de toute l'arborescence Rails (`app/`, `config/`, `db/`, `bin/`, `test/`, etc.) à la racine du dépôt, à côté de `openspec/` et `.git/`.
- Nouvelles dépendances : celles du Gemfile Rails 8.1 par défaut, plus `rails-i18n`.
- Nouveaux fichiers d'outillage : `.github/workflows/ci.yml`, `.github/dependabot.yml`, `config/ci.rb`, `Dockerfile`, `config/deploy.yml`, `.kamal/secrets`.
- `README.md` réécrit ; `.ruby-version` inchangé (`ruby-3.4.13`).
- Pas d'API publique ni de données métier.
