# Design

## Context

- Le dépôt `saumon/mondai` est public et GitHub Pages sert la landing depuis `dev` et `/docs`.
- La CI GitHub échoue sur le job `scan_ruby` : `bundler-audit` signale deux failles critiques dans `image_processing` 1.14.0 (GHSA-jm85-wxjw-3vv5, GHSA-v99p-m5vm-fqqc). L'application n'utilise ni Active Storage ni variantes d'images.
- En local, `bin/ci` passe malgré tout : `bin/bundler-audit` lance `check` sans `--update`, avec une base d'avis restée en septembre 2026. La CI GitHub, elle, clone une base à jour.
- Le dépôt `saumon/lockswap` est sous PolyForm Noncommercial 1.0.0, avec la ligne `Required Notice: Copyright (c) 2026 Grégoire BAUDRIMONT`. GitHub le classe « Other ».
- Le README actuel (plan : présentation, pile technique, prérequis, démarrage, langue, tests, déploiement, landing page) mêle la présentation du projet et l'infrastructure de l'auteur. Le skill `.claude/skills/saumon-finish` fige ce plan et interdit toute formulation promotionnelle.

Voir `proposal.md` pour le pourquoi, et `specs/landing-page/spec.md` pour les exigences de la landing.

## Goals / Non-Goals

**Goals:**
- Un badge CI vert et honnête, avec un contrôle local qui voit les mêmes failles que la CI.
- Un README qui présente le produit en premier, et qui reste factuel et vérifiable.
- Une licence claire partout : `LICENSE`, README, landing.
- Un skill `saumon-finish` cohérent avec le nouveau README.

**Non-Goals:**
- Traduire le README en anglais.
- Ajouter des badges dont la source n'existe pas (couverture de tests, version publiée, déploiement).
- Changer la configuration Kamal ou le déploiement de l'auteur : on déplace seulement leur documentation.

## Decisions

### 1. CI verte : retirer `image_processing`, mettre à jour la base d'avis

- Retirer `gem "image_processing"` du `Gemfile` et lancer `bundle install`. La gem vient du modèle Rails et n'est requise par aucun code. La monter en 2.x laisserait une dépendance inutile et sa surface d'attaque.
- Dans `config/ci.rb`, l'étape d'audit devient `bin/bundler-audit check --update` : `bin/ci` télécharge alors les avis récents, comme la CI. Sans réseau, la commande échoue au lieu de passer à tort, ce qui respecte l'exigence « Dépendance vulnérable » de `quality-gates`.

*Alternative écartée :* ignorer les avis dans `config/bundler-audit.yml`. Ce serait masquer des failles critiques.

### 2. Licence

`LICENSE` est une copie octet pour octet du `LICENSE` de `saumon/lockswap`, récupérée avec `gh api` : ligne `Required Notice`, puis texte PolyForm Noncommercial 1.0.0. On ne modifie rien, pour que le texte reste celui publié par le projet PolyForm.

La licence commerciale n'a pas de fichier à part : le README et la landing indiquent de la demander par e-mail.

### 3. Structure du README

```
<h1 align="center"> logo de l'application (docs/images/logo.png, 420 px, alt « Mondai ») </h1>
<p align="center"><strong>accroche</strong></p>
<p align="center"> badges </p>
<p align="center"> Site web · Démarrage rapide · Fonctionnalités · Construit avec l'IA · Déploiement · Licence </p>
capture d'écran (docs/images/top.png)

## Pourquoi Mondai           constat Lean, 3 à 5 phrases, lien vers la landing
## Fonctionnalités           Pour les salariés / Pour l'administrateur
## Démarrage rapide          prérequis, bin/setup, bin/dev, comptes de démo
## Construit avec l'IA       Spec-Driven Development avec OpenSpec
## Pile technique
## Langue et fuseau horaire
## Tests et contrôles qualité
## Déploiement               générique Kamal + renvoi vers docs/deployment.md
## Landing page
## Licence                   PolyForm NC, gratuit non commercial, e-mail
```

Le README reste en français et vouvoie le lecteur. *Fonctionnalités* résume ce qu'on peut faire en une ligne par point et renvoie à `openspec/specs/` pour le détail. On ne recopie pas les exigences.

### 4. Badges

On n'affiche que des badges dont la source est vérifiable, dans le style de lockswap :

| Badge | Source |
|---|---|
| CI | `actions/workflows/ci.yml/badge.svg?branch=dev`, lien vers le workflow |
| Ruby 3.4.13 | `.ruby-version` |
| Rails 8.1 | `Gemfile.lock` |
| SQLite 3 | `config/database.yml` |
| i18n fr | `config/locales/fr.yml` |
| code style rubocop-rails-omakase | `.rubocop.yml` |
| license PolyForm Noncommercial | `LICENSE` |
| spec-driven OpenSpec | `openspec/` |
| built with AI | section « Construit avec l'IA » |
| website | https://saumon.github.io/mondai/ |

Les badges statiques viennent de shields.io : ce sont des images externes affichées par GitHub, pas des ressources de l'application.

### 5. Section « Construit avec l'IA »

Elle décrit la méthode en faits vérifiables dans le dépôt :
- le Spec-Driven Development avec OpenSpec ;
- le cycle d'un change (proposal, design, specs, tasks, implémentation, archivage) ;
- `openspec/specs/` comme source de vérité du comportement ;
- `openspec/changes/archive/` comme historique des décisions.

Elle dit que le code a été écrit avec l'IA, sans nommer d'agent ni de modèle, et sans aucun chiffre qui vieillit.

### 6. Déploiement

- **Le README** garde un déploiement générique : une image Docker, Kamal vers un serveur unique, le volume persistant pour SQLite, les secrets fournis au déploiement, et le contrôle de santé `/up`.
- **`docs/deployment.md`** reprend les éléments propres à l'instance de l'auteur : Nginx Proxy Manager qui termine le TLS, `proxy.ssl: false`, le registre local par tunnel SSH, la première installation, `/saumon-deploy` et la vérification locale de l'image.
- `docs/` étant publié par Pages, ce fichier y est accessible en Markdown brut (`.nojekyll`). C'est accepté : son contenu figure déjà dans `config/deploy.yml`, qui est public.

### 7. Capture d'écran

On prend `docs/images/top.png` (environ 1 200 px de large) sur l'application de développement avec les seeds, donc sans données réelles. La capture se fait avec un script Selenium jetable rangé dans le scratchpad, comme pour la vérification de la landing ; rien n'est ajouté aux tests.

### 8. Landing page

- **Section « Chez vous »** : un paragraphe sur la licence. L'usage non commercial (particuliers, associations, établissements d'enseignement, administrations) est gratuit ; une entreprise demande une licence commerciale par e-mail, via un lien `mailto:gregoire.baudrimont@gmail.com`.
- **Pied de page** : « Licence PolyForm Noncommercial 1.0.0 ».
- **Identifiant de section** : `id="open-source"` devient `id="chez-vous"`, pour que le vocabulaire « open source » disparaisse aussi du code de la page.
- Le texte reste dans le sous-ensemble latin des polices ; aucun idéogramme n'est ajouté.

### 9. Skill `saumon-finish`

- Le plan du README devient celui de la décision 3.
- La règle « Pas de formulation promotionnelle » devient : *orienté produit mais factuel : chaque affirmation se vérifie dans le dépôt, sans superlatifs*.
- La table « Où écrire quoi » ajoute les lignes *Fonctionnalités*, *Construit avec l'IA*, *Licence* et *Landing page*, et renvoie les détails d'infrastructure de l'auteur vers `docs/deployment.md`.
- La règle des badges s'appuie sur la table de la décision 4 : un badge ne reflète qu'un fichier existant ou un workflow qui passe.
- Le reste du skill (vérifications, commit, push) ne change pas.

## Risks / Trade-offs

- [L'adresse e-mail publique attire du spam] → C'est le choix de l'utilisateur. Rien n'est fait en plus.
- [GitHub affiche la licence comme « Other »] → Le badge et la section *Licence* du README la nomment explicitement.
- [`bundler-audit check --update` exige le réseau] → `bin/ci` échoue hors ligne. C'est voulu : un audit sur une base périmée donne un faux vert.
- [Le README orienté produit vieillit plus vite (fonctionnalités, capture)] → `saumon-finish` vérifie le README à chaque fin de session.
- [Les badges shields.io dépendent d'un service tiers] → Ils ne concernent que l'affichage du README sur GitHub, pas l'application ni la landing.

## Migration Plan

1. Pousser le retrait d'`image_processing` et vérifier que la CI GitHub passe au vert avant de publier le badge.
2. Le reste suit dans le même push. Pour revenir en arrière, il suffit d'un revert : aucune donnée n'est concernée.
