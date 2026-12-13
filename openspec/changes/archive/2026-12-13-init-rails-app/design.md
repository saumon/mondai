# Design

## Context

Le dépôt existe déjà (branche `dev`, remote GitHub `origin`) et contient `README.md` (vide), `.ruby-version` (`ruby-3.4.13`) et `openspec/`. La machine de développement dispose de Ruby 3.4.13 (rvm), Rails 8.1.4.1, Node 24, Docker et Kamal. Aucun `~/.railsrc` n'influence `rails new`. Voir `proposal.md` pour la motivation et les exigences dans `specs/`.

## Goals / Non-Goals

**Goals:**
- Rester au plus près des valeurs par défaut de Rails 8.1 (omakase) : on ne s'en écarte que sur la locale, le fuseau et l'absence de devcontainer.
- Livrer un dépôt où `bin/ci` et la CI GitHub sont verts dès le premier commit.

**Non-Goals:**
- Aucun modèle métier, aucune migration applicative.
- Pas de configuration réelle du serveur de production (IP, registry, domaine) : elle sera faite au premier déploiement.
- Pas de design visuel au-delà d'une feuille de style de base.

## Decisions

### D1. Ruby 3.4.13 plutôt que 3.4.12
La demande initiale citait 3.4.12, mais le dépôt fixe déjà 3.4.13 et c'est la version installée. 3.4.13 est un patch de la même branche (correctifs uniquement). `rails new` reportera la version active dans le `Dockerfile` et la CI.

### D2. Génération en place : `rails new .`
Générer d'abord dans un dossier temporaire, hors du dépôt, puis copier le résultat dans le dépôt :

```
rails _8.1.4.1_ new <tmp>/mondai --database=sqlite3 --skip-devcontainer
```

- Le dossier temporaire s'appelle `mondai`, ce qui donne le nom du module `Mondai`.
- Copier tout le contenu (fichiers cachés compris), sauf le `.git/` créé par Rails, vers la racine du dépôt.
- Cela évite tout conflit interactif avec `README.md` et `.ruby-version`, garantit d'obtenir `.gitignore` et `.gitattributes`, et laisse `openspec/` et `.git/` intacts.
- Alternatives écartées : `rails new . --force`, qui écrase sans contrôle ; `--skip-git`, qui priverait du `.gitignore` et du `.gitattributes` générés.
- `.ruby-version` généré doit être identique à l'existant (`ruby-3.4.13`).
- `README.md` : le README actuel (vide) est volontairement écrasé par celui généré par Rails lors de la copie, puis réécrit à la main (tâche 6.1).

### D3. CSS natif, sans `--css`
Propshaft sert directement `app/assets/stylesheets/`. Pas de Node à l'exécution ni au build. Alternative écartée : Tailwind (`tailwindcss-rails`), qui reste ajoutable plus tard sans casser l'existant.

### D4. Minitest
Défaut de Rails : générateurs, fixtures et CI générée fonctionnent sans adaptation. Tests système (Capybara + Selenium) conservés. Rails 8.1 ne génère plus `test/application_system_test_case.rb` : il est ajouté à la main. Capybara 3.40.0 est incompatible avec Chrome 159+ au nettoyage entre tests (`Storage.clearDataForOrigin` avec `origin: "*"` est refusé) : un correctif temporaire `test/support/capybara_chrome_reset_patch.rb` efface les cookies de tout le navigateur et le stockage de l'origine du serveur de test ; il est à supprimer dès qu'une version de Capybara corrige le problème. Alternative écartée : RSpec, faute d'habitude d'équipe qui la justifie.

### D5. Localisation
- Gem `rails-i18n` (traductions FR des messages Rails).
- `config/application.rb` : `default_locale = :fr`, `available_locales = [:fr]`, `time_zone = "Europe/Paris"` (stockage en UTC, comportement par défaut d'Active Record).
- `config/locales/fr.yml` pour les clés de l'application ; le `en.yml` généré est supprimé.
- `lang` du layout piloté par `I18n.locale`.
- `config.i18n.raise_on_missing_translations = true` en environnements de test et de développement, pour faire échouer les tests sur une clé manquante (exigence « textes externalisés »).

### D6. Page d'accueil
Un contrôleur `PagesController#home` (ou équivalent) routé sur `root`, avec une vue dont les textes passent par `t(...)`. Couverte par un test d'intégration (statut 200, nom « Mondai », `lang="fr"`) et un test système minimal. Le point `/up` généré par Rails est conservé tel quel.

### D7. Contrôles qualité
- Conserver `config/ci.rb` / `bin/ci` générés (Rails 8.1), en laissant l'étape `gh signoff` commentée : elle ferait doublon avec GitHub Actions pour un développeur seul.
- Conserver `.github/workflows/ci.yml` (brakeman, bundler-audit, importmap audit, rubocop, tests, tests système) et `.github/dependabot.yml`.
- La CI se déclenche sur les PR et sur la branche par défaut du dépôt GitHub (`main`).

### D8. Déploiement Kamal
Conserver `Dockerfile`, `bin/docker-entrypoint`, `config/deploy.yml`, `.kamal/secrets` générés. Le volume `<service>_storage:/rails/storage` du `deploy.yml` par défaut porte les bases SQLite de production (primaire, cache, queue, cable) et Active Storage. Les valeurs factices (IP, registry) restent en place, signalées en commentaire et dans le README. `config/master.key` n'est jamais versionnée (ignorée par `.gitignore`).

## Risks / Trade-offs

- [Le flux « génération en dossier temporaire puis copie » peut oublier des fichiers cachés] → copier avec une commande qui inclut les fichiers cachés (`rsync -a`), puis comparer l'arborescence au témoin.
- [Tests système en CI dépendants de Chrome] → utiliser la configuration générée par Rails, qui l'installe dans le job dédié ; vérifier le premier run.
- [SQLite en production limite à un seul serveur] → accepté : la cible est un VPS unique ; un passage à plusieurs serveurs demanderait de changer de base, hors périmètre.
- [`raise_on_missing_translations` peut gêner en développement] → c'est voulu : on préfère l'erreur immédiate à un texte manquant en production.
- [Valeurs factices dans `deploy.yml`] → un `kamal deploy` échouera tant qu'elles ne sont pas renseignées ; documenté dans le README.

## Migration Plan

Aucune donnée existante. L'implémentation s'arrête au dépôt local vérifié par `bin/ci` : le push de `dev` et la PR `dev` → `main` sont faits par l'utilisateur, et c'est à ce moment que la CI GitHub s'exécute pour la première fois. Le retour arrière consiste à ne pas fusionner (ou à révoquer le commit).

## Open Questions

- Registry d'images et nom de domaine de production : à fixer au premier déploiement, sans effet sur cette initialisation.
