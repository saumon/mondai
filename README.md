# Mondai

Application web Ruby on Rails, en français, de remontée de problèmes en entreprise : les salariés inscrits signalent des problèmes, en signant ou anonymement, et votent pour ou contre ceux de leurs collègues afin de faire ressortir les plus partagés. Chaque problème a un fil de discussion où les salariés commentent et se répondent, en signant de leur pseudo. Le premier compte inscrit est administrateur : il accède à une zone d'administration qui liste les utilisateurs et permet de restreindre l'inscription à certains noms de domaine d'e-mail. Le comportement détaillé est décrit dans `openspec/specs/`.

Présentation du projet : [https://saumon.github.io/mondai/](https://saumon.github.io/mondai/)

## Pile technique

- Ruby 3.4.13 (voir `.ruby-version`), Rails 8.1.4.1
- SQLite pour la base de données, le cache, la file de tâches et Action Cable (Solid Cache, Solid Queue, Solid Cable)
- Authentification native de Rails 8 (`has_secure_password` avec bcrypt, sessions enregistrées en base)
- Hotwire (Turbo, Stimulus) avec Importmap : pas de build JavaScript
- CSS natif servi par Propshaft (`app/assets/stylesheets/`) : pas de préprocesseur ni de framework CSS
- Polices servies par l'application, sans service tiers : sous-ensembles woff2 sous licence OFL dans `app/assets/fonts/`, dont le README explique la régénération
- Tests avec Minitest ; tests système avec Capybara et Chrome headless
- Déploiement avec Docker et Kamal sur un serveur unique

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

En développement, la base contient des données d'exemple (`db/seeds/development.rb`) : une dizaine de comptes `<pseudo>@example.com` (par exemple `alice@example.com`), tous avec le mot de passe `motdepasse-dev`, des problèmes, des votes et des fils de discussion. Sur une base sans administrateur, `alice@example.com` est administratrice. `bin/setup` les charge à la création de la base ; `bin/rails db:seed` les remet en état, et `bin/setup --reset` repart d'une base vide.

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

Mondai se déploie avec [Kamal](https://kamal-deploy.org) sur un serveur unique (`mondai`, `192.168.1.32`, utilisateur SSH `root`). Les bases SQLite de production et les fichiers téléversés sont dans `/rails/storage`, monté sur le volume Docker `mondai_storage` : ils survivent aux redéploiements. SQLite limite le déploiement à un seul serveur. Les migrations s'appliquent au démarrage du conteneur (`bin/rails db:prepare`). Les comptes sont stockés dans la base SQLite du volume `mondai_storage`. La migration `AddPseudoToUsers` a supprimé tous les comptes et toutes les sessions existants lors de son déploiement, le pseudo étant devenu obligatoire.

```
Navigateur --https--> Nginx Proxy Manager --http:80--> kamal-proxy --> Rails
            mondai.saumon.cc   (TLS, redirection)      (host: mondai.saumon.cc)
```

Nginx Proxy Manager termine le TLS pour `https://mondai.saumon.cc` et transmet en HTTP au port 80 du serveur. Kamal ne gère donc aucun certificat (`proxy.ssl: false`) et ne répond que pour le nom `mondai.saumon.cc` : un accès par l'adresse IP n'atteint pas l'application. En contrepartie, Rails est configuré avec `assume_ssl` et `force_ssl` (`config/environments/production.rb`), `/up` étant exclu de la redirection. L'image est publiée dans le registre local de Kamal (`localhost:5555`, via tunnel SSH) : aucun compte de registre n'est nécessaire.

Les secrets ne sont jamais écrits dans le dépôt : `.kamal/secrets` ne contient que des références (`RAILS_MASTER_KEY` est lu dans `config/master.key`, ignoré par git). Conservez `config/master.key` en lieu sûr : sans elle, les credentials chiffrés sont illisibles.

### Première installation (une seule fois)

1. Autorisez votre clé SSH sur `root@192.168.1.32` et vérifiez : `ssh root@192.168.1.32 true`.
2. Committez la configuration, puis installez Docker et le proxy sur le serveur : `bin/kamal setup` (déploie aussi la version courante).
3. Vérifiez `https://mondai.saumon.cc/up`.

### Déploiements suivants

Lancez `bin/ci`, committez, puis `/saumon-deploy` dans Claude Code. Le skill contrôle l'état local, montre les commits qui partent, demande confirmation, exécute `bin/kamal deploy` et vérifie `https://mondai.saumon.cc/up`. Sans le skill : `bin/kamal deploy`.

Pour vérifier l'image en local :

```sh
docker build -t mondai .
docker run --rm -e RAILS_MASTER_KEY=$(cat config/master.key) -p 8080:80 mondai
# http://localhost:8080/up doit répondre 200
```

## Landing page

`docs/` contient la page de présentation publique de Mondai, publiée par GitHub Pages à l'adresse [https://saumon.github.io/mondai/](https://saumon.github.io/mondai/) (source « Deploy from a branch », branche `dev`, dossier `/docs`). C'est un site statique sans build : `index.html`, les styles et le script de `docs/assets/`, et les polices de `docs/assets/fonts/`, dont le README liste les idéogrammes du sous-ensemble et explique sa régénération. `docs/.nojekyll` demande à GitHub Pages de servir les fichiers tels quels.

Pour la voir en local, ouvrez `docs/index.html` dans un navigateur, ou servez le dossier :

```sh
python3 -m http.server 8000 -d docs   # http://localhost:8000
```

La page reprend l'identité Hanko de l'application sans passer par Rails : `docs/assets/hanko.css` est une copie de `app/assets/stylesheets/base.css`, et `docs/assets/landing.css` recopie les composants de `layout.css` et `home.css` qu'elle utilise. Toute modification de ces fichiers doit être reportée à la main dans `docs/`.
