<h1 align="center">
  <img src="docs/images/logo.png" alt="Mondai" width="420">
</h1>

<p align="center"><strong>Faites remonter les problèmes du terrain jusqu'à ceux qui peuvent agir.</strong></p>

<p align="center">
  <a href="https://github.com/saumon/mondai/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/saumon/mondai/actions/workflows/ci.yml/badge.svg?branch=dev"></a>
  <img alt="Ruby 3.4.13" src="https://img.shields.io/badge/Ruby-3.4.13-CC342D?logo=ruby&logoColor=white">
  <img alt="Rails 8.1" src="https://img.shields.io/badge/Rails-8.1-D30001?logo=rubyonrails&logoColor=white">
  <img alt="SQLite 3" src="https://img.shields.io/badge/SQLite-3-003B57?logo=sqlite&logoColor=white">
  <img alt="i18n : fr" src="https://img.shields.io/badge/i18n-fr-0A77F1">
  <a href=".rubocop.yml"><img alt="RuboCop omakase" src="https://img.shields.io/badge/code_style-rubocop--rails--omakase-brightgreen"></a>
  <a href="LICENSE"><img alt="Licence : PolyForm Noncommercial 1.0.0" src="https://img.shields.io/badge/license-PolyForm%20Noncommercial-blue"></a>
  <a href="openspec/specs"><img alt="Spec-driven : OpenSpec" src="https://img.shields.io/badge/spec--driven-OpenSpec-d7261e"></a>
  <a href="#construit-avec-lia"><img alt="Construit avec l'IA" src="https://img.shields.io/badge/built_with-AI-1f1d1a"></a>
</p>

<p align="center">
  <a href="https://saumon.github.io/mondai/">Site web</a> ·
  <a href="#démarrage-rapide">Démarrage rapide</a> ·
  <a href="#fonctionnalités">Fonctionnalités</a> ·
  <a href="#construit-avec-lia">Construit avec l'IA</a> ·
  <a href="#déploiement">Déploiement</a> ·
  <a href="#licence">Licence</a>
</p>

<p align="center">
  <img src="docs/images/top.png" alt="Le Top des problèmes de Mondai : chaque problème affiche son rang, sa catégorie, son score et les sceaux de vote." width="900">
</p>

## Pourquoi Mondai

Dans une organisation hiérarchique, les problèmes naissent sur le terrain et s'atténuent à chaque étage avant d'atteindre la direction : crainte d'être mal vu, synthèse qui efface les signaux faibles, sujets qui n'appartiennent à personne. Le Lean part du principe inverse : un problème que l'on voit est un problème que l'on peut résoudre.

Mondai (問題, « problème » en japonais) donne à chaque salarié un moyen simple de signaler un problème, en signant ou anonymement, et laisse ses collègues le soutenir ou le contester. Le Top montre à tous, direction comprise, les problèmes que le terrain partage le plus. La [page de présentation](https://saumon.github.io/mondai/) développe ce constat.

## Fonctionnalités

**Pour les salariés**
- Publier un problème avec un titre, une description et une catégorie, en signant de son pseudo ou anonymement (choix par défaut).
- Soutenir (賛) ou contester (否) les problèmes de ses collègues ; le sens de chaque vote reste confidentiel.
- Consulter le Top, classé par score, ou les problèmes récents.
- Discuter sous chaque problème, dans un fil de commentaires et de réponses signés du pseudo.
- Retrouver ses propres publications dans *Mon espace*.

**Pour l'administrateur**
- Le premier compte créé devient administrateur.
- Consulter la liste des comptes, sans jamais voir quels problèmes chacun a signalés.
- Restreindre l'inscription aux adresses e-mail de certains domaines.

Le comportement détaillé de chaque fonctionnalité est spécifié dans [`openspec/specs/`](openspec/specs/).

## Démarrage rapide

Prérequis : Ruby 3.4.13, SQLite 3 et, pour les tests système, Google Chrome (si absent, Selenium Manager télécharge Chrome for Testing au premier lancement). Docker sert à construire l'image et à déployer.

```sh
git clone https://github.com/saumon/mondai.git && cd mondai
bin/setup        # installe les gems, prépare la base, puis lance le serveur
bin/dev          # relance le serveur plus tard : http://localhost:3000
```

En développement, la base contient des données d'exemple (`db/seeds/development.rb`) : une dizaine de comptes `<pseudo>@example.com` (par exemple `alice@example.com`), tous avec le mot de passe `motdepasse-dev`, des problèmes, des votes et des fils de discussion. Sur une base sans administrateur, `alice@example.com` est administratrice. `bin/rails db:seed` remet ces données en état, et `bin/setup --reset` repart d'une base vide.

`bin/dev` écoute sur toutes les interfaces réseau : l'application est aussi accessible depuis les autres machines du réseau local, via l'adresse IP de la machine. Pour la limiter à cette machine : `bin/dev -b 127.0.0.1`.

## Construit avec l'IA

Mondai a été écrit avec l'IA, en **Spec-Driven Development** avec [OpenSpec](https://github.com/Fission-AI/OpenSpec) : le comportement attendu est spécifié avant d'écrire le code, et c'est la spécification qui guide l'implémentation.

Chaque évolution suit le même cycle :

```
exploration --> proposal --> design --> specs --> tasks --> implémentation --> archive
               (pourquoi)   (comment)  (exigences) (étapes)  (code + tests)
```

- [`openspec/specs/`](openspec/specs/) décrit le comportement de l'application, capability par capability, avec des exigences et des scénarios vérifiables. C'est la source de vérité.
- [`openspec/changes/archive/`](openspec/changes/archive/) garde chaque évolution passée, avec son pourquoi, ses choix de conception et ses tâches : l'historique des décisions du projet.
- Les tâches d'un change indiquent comment vérifier leur résultat, et `bin/ci` doit passer avant chaque commit.

## Pile technique

- Ruby 3.4.13 (voir `.ruby-version`), Rails 8.1.4.1
- SQLite pour la base de données, le cache, la file de tâches et Action Cable (Solid Cache, Solid Queue, Solid Cable)
- Authentification native de Rails 8 (`has_secure_password` avec bcrypt, sessions enregistrées en base)
- Hotwire (Turbo, Stimulus) avec Importmap : pas de build JavaScript
- CSS natif servi par Propshaft (`app/assets/stylesheets/`) : pas de préprocesseur ni de framework CSS
- Polices servies par l'application, sans service tiers : sous-ensembles woff2 sous licence OFL dans `app/assets/fonts/`, dont le README explique la régénération
- Tests avec Minitest ; tests système avec Capybara et Chrome headless
- Déploiement avec Docker et Kamal sur un serveur unique

## Langue et fuseau horaire

L'application est uniquement en français (`fr`) et affiche les heures dans le fuseau `Europe/Paris` ; elles sont stockées en UTC.

Tout texte affiché vient de `config/locales/fr.yml` via `t(...)` : n'écrivez pas de texte en dur dans les vues. Une clé de traduction manquante lève une erreur en développement et en test. Les messages de Rails (validations, dates, nombres) sont traduits par la gem `rails-i18n`.

## Tests et contrôles qualité

```sh
bin/rails test           # tests unitaires et d'intégration
bin/rails test:system    # tests système (Chrome headless)
bin/ci                   # tous les contrôles : style, sécurité, tests
```

`bin/ci` (étapes définies dans `config/ci.rb`) exécute RuboCop, bundler-audit (après mise à jour de la base d'avis de sécurité, ce qui demande un accès réseau), l'audit Importmap, Brakeman, les tests, les seeds et les tests système. Lancez-le avant chaque push.

Sur GitHub, `.github/workflows/ci.yml` exécute les mêmes contrôles sur chaque pull request et sur chaque push sur `dev`. Dependabot propose chaque semaine les mises à jour des gems et des actions GitHub.

`test/support/capybara_chrome_reset_patch.rb` est un correctif temporaire pour une incompatibilité entre Capybara 3.40.0 et Chrome 159+. Son en-tête explique comment vérifier s'il est encore nécessaire.

## Déploiement

Mondai se déploie avec [Kamal](https://kamal-deploy.org) sur un serveur unique, dans un conteneur Docker construit à partir du `Dockerfile` :

- **Configuration** : `config/deploy.yml` (serveur, nom de domaine, registre d'images) ; adaptez-la à votre infrastructure.
- **Données** : les bases SQLite sont dans `/rails/storage`, à monter sur un volume persistant pour qu'elles survivent aux redéploiements. SQLite limite le déploiement à un seul serveur.
- **Migrations** : elles s'appliquent au démarrage du conteneur (`bin/rails db:prepare`).
- **Secrets** : `.kamal/secrets` ne contient que des références ; `RAILS_MASTER_KEY` est lu dans `config/master.key`, ignoré par git. Conservez cette clé en lieu sûr.
- **Santé** : `/up` répond 200 quand l'application a démarré ; Kamal s'en sert pour valider un nouveau conteneur.

```sh
bin/kamal setup     # première installation : Docker, proxy et première version
bin/kamal deploy    # déploiements suivants
```

Pour vérifier l'image en local :

```sh
docker build -t mondai .
docker run --rm -e RAILS_MASTER_KEY=$(cat config/master.key) -p 8080:80 mondai
# http://localhost:8080/up doit répondre 200
```

L'instance de l'auteur (TLS terminé par un reverse proxy, registre local) est décrite dans [`docs/deployment.md`](docs/deployment.md).

## Landing page

`docs/` contient la page de présentation publique de Mondai, publiée par GitHub Pages à l'adresse [https://saumon.github.io/mondai/](https://saumon.github.io/mondai/) (source « Deploy from a branch », branche `dev`, dossier `/docs`). C'est un site statique sans build : `index.html`, les styles et le script de `docs/assets/`, et les polices de `docs/assets/fonts/`, dont le README liste les idéogrammes du sous-ensemble et explique sa régénération. `docs/.nojekyll` demande à GitHub Pages de servir les fichiers tels quels.

La page existe en deux langues : le français à la racine (`docs/index.html`) et l'anglais sous `/en/` (`docs/en/index.html`, [https://saumon.github.io/mondai/en/](https://saumon.github.io/mondai/en/)). Les deux pages partagent `docs/assets/`, se désignent l'une l'autre par des balises `hreflang`, et affichent dans l'en-tête un sélecteur **FR | EN** qui garde la section en cours. Elles doivent présenter le même contenu dans le même ordre, avec les mêmes identifiants de sections : toute modification de l'une doit être reportée dans l'autre. La page anglaise précise que l'interface de l'application n'existe qu'en français.

Pour la voir en local, ouvrez `docs/index.html` dans un navigateur, ou servez le dossier, ce qui est nécessaire pour tester le sélecteur de langue (en ouverture directe, ses liens affichent le contenu d'un dossier au lieu de la page) :

```sh
python3 -m http.server 8000 -d docs   # http://localhost:8000
```

La page reprend l'identité Hanko de l'application sans passer par Rails : `docs/assets/hanko.css` est une copie de `app/assets/stylesheets/base.css`, et `docs/assets/landing.css` recopie les composants de `layout.css` et `home.css` qu'elle utilise. Toute modification de ces fichiers doit être reportée à la main dans `docs/`.

### Aperçu de partage

Les balises Open Graph et Twitter Card du `<head>` de chaque page fournissent l'aperçu affiché quand le lien est partagé (Teams, WhatsApp, LinkedIn, Slack…). Chaque langue a son image (PNG de 1 200 × 630 px) : `docs/og.png` pour le français et `docs/og-en.png` pour l'anglais. Ce sont les captures de `script/og-image.html` et `script/og-image-en.html`, deux pages hors du site publié qui utilisent les styles et les polices de la landing. Après avoir modifié l'une d'elles, régénérez son image avec Chrome ou Chromium (adaptez le nom du binaire) :

```sh
chrome --headless --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
  --window-size=1200,630 --virtual-time-budget=5000 \
  --screenshot=docs/og.png "file://$PWD/script/og-image.html"
```

Pour l'image anglaise, remplacez `docs/og.png` par `docs/og-en.png` et `script/og-image.html` par `script/og-image-en.html`.

Les plateformes gardent l'aperçu d'une URL en cache plusieurs jours. Pour LinkedIn, [Post Inspector](https://www.linkedin.com/post-inspector/) force une nouvelle lecture ; ailleurs, partagez temporairement l'URL avec un paramètre (`?v=2`).

## Licence

Mondai est distribué sous la licence [PolyForm Noncommercial 1.0.0](LICENSE).

- **Usage non commercial : gratuit.** Usage personnel, associations, établissements d'enseignement, organismes de recherche publics et administrations, dans les conditions de la licence.
- **Entreprises : licence commerciale sur demande.** Écrivez à [gregoire.baudrimont@gmail.com](mailto:gregoire.baudrimont@gmail.com).

Les polices sont distribuées sous leur propre licence, la SIL Open Font License 1.1 (`app/assets/fonts/OFL-*.txt`).
