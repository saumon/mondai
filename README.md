# Mondai

Application web Ruby on Rails, en français.

## Pile technique

- Ruby 3.4.13 (voir `.ruby-version`), Rails 8.1.4.1
- SQLite pour la base de données, le cache, la file de tâches et Action Cable (Solid Cache, Solid Queue, Solid Cable)
- Hotwire (Turbo, Stimulus) avec Importmap : pas de build JavaScript
- CSS natif servi par Propshaft (`app/assets/stylesheets/`) : pas de préprocesseur ni de framework CSS
- Tests avec Minitest ; tests système avec Capybara et Chrome headless
- Déploiement avec Docker et Kamal sur un VPS

## Prérequis

- Ruby 3.4.13
- SQLite 3
- Google Chrome pour les tests système (si absent, Selenium Manager télécharge automatiquement Chrome for Testing au premier lancement)
- Docker, pour construire l'image et déployer

## Démarrage

```sh
bin/setup        # installe les gems, prépare la base, puis lance le serveur
```

Pour relancer le serveur de développement plus tard :

```sh
bin/dev          # http://localhost:3000
```

`bin/dev` écoute sur toutes les interfaces réseau : l'application est aussi accessible depuis les autres machines du réseau local, via l'adresse IP de la machine (par exemple `http://192.168.1.23:3000`). Pour la limiter à cette machine : `bin/dev -b 127.0.0.1`.

## Langue et fuseau horaire

L'application est uniquement en français (`fr`) et affiche les heures dans le fuseau `Europe/Paris` ; elles sont stockées en UTC.

Tout texte affiché vient de `config/locales/fr.yml` via `t(...)` : n'écrivez pas de texte en dur dans les vues. Une clé de traduction manquante lève une erreur en développement et en test. Les messages de Rails (validations, dates, nombres) sont traduits par la gem `rails-i18n`.

## Tests et contrôles qualité

```sh
bin/rails test           # tests unitaires et d'intégration
bin/rails test:system    # tests système (Chrome headless)
bin/ci                   # tous les contrôles : style, sécurité, tests
```

`bin/ci` (étapes définies dans `config/ci.rb`) exécute RuboCop, bundler-audit, l'audit Importmap, Brakeman, les tests, les seeds et les tests système. Lancez-le avant chaque push.

Sur GitHub, `.github/workflows/ci.yml` exécute les mêmes contrôles sur chaque pull request et sur chaque push sur `dev`. Dependabot propose chaque semaine les mises à jour des gems et des actions GitHub.

`test/support/capybara_chrome_reset_patch.rb` est un correctif temporaire pour une incompatibilité entre Capybara 3.40.0 et Chrome 159+. Son en-tête explique comment vérifier s'il est encore nécessaire.

## Déploiement

Mondai se déploie avec [Kamal](https://kamal-deploy.org) sur un serveur unique. Les bases SQLite de production et les fichiers téléversés sont dans `/rails/storage`, monté sur le volume Docker `mondai_storage` : ils survivent aux redéploiements. SQLite limite le déploiement à un seul serveur.

Avant le premier déploiement, complétez `config/deploy.yml` :

1. `servers.web` : l'adresse IP du VPS (à la place de `192.168.0.1`)
2. `registry` : le registre d'images (Docker Hub, GHCR…) et ses identifiants, référencés dans `.kamal/secrets`
3. `proxy` : décommentez la section et renseignez le domaine pour obtenir un certificat Let's Encrypt, puis activez `config.assume_ssl` et `config.force_ssl` dans `config/environments/production.rb`

Les secrets ne sont jamais écrits dans le dépôt : `.kamal/secrets` ne contient que des références (par exemple, `RAILS_MASTER_KEY` est lu dans `config/master.key`, ignoré par git). Conservez `config/master.key` en lieu sûr : sans elle, les credentials chiffrés sont illisibles.

```sh
bin/kamal setup     # première installation sur le serveur
bin/kamal deploy    # déploiements suivants
```

Pour vérifier l'image en local :

```sh
docker build -t mondai .
docker run --rm -e RAILS_MASTER_KEY=$(cat config/master.key) -p 8080:80 mondai
# http://localhost:8080/up doit répondre 200
```
