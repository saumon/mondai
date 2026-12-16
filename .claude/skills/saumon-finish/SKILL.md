---
name: saumon-finish
description: "Termine une session de travail sur Mondai : avertit si un change OpenSpec n'est pas archivé, vérifie si le README est à jour, lance les vérifications (tests, RuboCop, tests système, bin/ci) sous la version de Ruby du projet, committe tous les fichiers modifiés en conventional commit en anglais après validation du message, puis propose le push. À invoquer explicitement avec /saumon-finish."
disable-model-invocation: true
---

Termine le travail en cours : README, vérifications, commit, push. Chaque étape qui écrit (modification du README, commit, push) attend une confirmation explicite de l'utilisateur. Réponds en français ; le message de commit est en anglais.

Pour toutes les questions à l'utilisateur, utilise `AskUserQuestion`.

## 1. État des lieux

Lance `git status --short` et `git branch --show-current`.

- Si l'arbre est propre, dis-le et arrête-toi : il n'y a rien à committer.
- Sinon, garde en tête la liste des fichiers modifiés et non suivis, elle sert aux étapes suivantes.

### Changes OpenSpec non archivés

Lance ensuite `openspec list --json` et lis le tableau `changes` : il contient les changes actifs, c'est-à-dire pas encore archivés, avec `completedTasks` et `totalTasks`.

- Si le tableau est vide, continue sans rien dire.
- Si la commande échoue ou ne renvoie pas de JSON valide, signale-le en une phrase et continue : ce contrôle n'est qu'un avertissement.
- Sinon, avertis dès qu'un change est actif, que le diff le concerne ou non. Ce n'est **pas** un blocage : committer un change actif est légitime, par exemple quand une vérification ne peut se faire qu'après le push et la publication.

La question doit se suffire à elle-même : elle liste chaque change actif avec son avancement, par exemple « add-social-preview (4/4 tâches) ». Pour chacun, elle précise :
- tâches toutes faites : « toutes ses tâches sont faites : il a peut-être été oublié à l'archivage » ;
- tâches restantes : « travail en cours » ;
- aucune tâche suivie (`totalTasks` à 0) : rien de plus.

Les choix sont :
- *Archiver d'abord* : arrête le skill sans rien stager ni lancer. Indique de lancer `/openspec-archive-change <nom>`, puis de relancer `/saumon-finish`. N'archive pas toi-même.
- *Committer quand même* : continue à l'étape 2, et rappelle dans le résumé final quels changes restent à archiver.
- *Annuler* : arrête le skill sans rien faire.

Une réponse vide ou ambiguë n'est pas un choix : repose la question.

## 2. README

Demande : « Faut-il vérifier que le README est à jour ? » (oui / non).

Si non, passe à l'étape 3.

Si oui :
1. Lis `README.md` et le diff (`git diff HEAD` et les fichiers non suivis).
2. Vérifie chaque affirmation touchée par le diff, et cherche ce que le diff introduit sans que le README en parle. Contrôle les faits dans le code (versions, routes, noms de fichiers, variables) au lieu de supposer.
3. Si tout est exact, dis-le brièvement.
4. Sinon, liste les écarts et les modifications proposées, puis demande confirmation avant d'écrire. Applique uniquement ce qui est accepté. Les fichiers modifiés seront inclus dans le commit.

### Où écrire quoi

Le README est la vitrine du projet sur GitHub : il présente d'abord le produit, puis ce qu'un contributeur doit savoir, et il reste exact. Le comportement de l'application est décrit dans `openspec/specs/`, qui reste la source de vérité ; le README n'en recopie pas le contenu.

Le README suit ce plan :

1. En-tête centré : logo de l'application en guise de titre (`docs/images/logo.png`, dans le `<h1>`, texte alternatif « Mondai »), accroche, badges, liens rapides (*Site web*, *Démarrage rapide*, *Fonctionnalités*, *Construit avec l'IA*, *Déploiement*, *Licence*), capture d'écran (`docs/images/top.png`).
2. *Pourquoi Mondai*
3. *Fonctionnalités* (pour les salariés, pour l'administrateur)
4. *Démarrage rapide* (prérequis, installation, données de démonstration)
5. *Construit avec l'IA* (Spec-Driven Development avec OpenSpec)
6. *Pile technique*
7. *Langue et fuseau horaire*
8. *Tests et contrôles qualité*
9. *Déploiement* (générique ; l'instance de l'auteur est dans `docs/deployment.md`)
10. *Landing page*
11. *Licence*

| Le diff introduit… | À mettre à jour |
|---|---|
| une capacité visible nouvelle pour l'utilisateur | une ligne dans *Fonctionnalités* (et, si elle change le propos, dans *Pourquoi Mondai*) ; le détail reste dans `openspec/specs/`. Si l'écran du Top change nettement, proposer de reprendre `docs/images/top.png` avec les seeds de développement |
| une commande, un prérequis, un changement de version (Ruby, Rails) | *Démarrage rapide*, *Pile technique*, les badges Ruby et Rails, `.ruby-version` et l'`ARG RUBY_VERSION` du `Dockerfile` en cohérence |
| un changement de langue, de traduction ou de fuseau horaire | *Langue et fuseau horaire* et le badge i18n |
| une étape de vérification ou de CI (`config/ci.rb`, `.github/workflows/`) | *Tests et contrôles qualité* |
| un point de déploiement générique (migration au démarrage, volume, secret, contrôle de santé) | *Déploiement* |
| un détail de l'instance de l'auteur (serveur, reverse proxy, registre, domaine, `/saumon-deploy`) | `docs/deployment.md`, jamais le README |
| un changement dans la méthode de travail (OpenSpec, cycle d'un change) | *Construit avec l'IA* |
| un changement de la page de présentation (`docs/`) | *Landing page* ; reporter la modification dans l'autre langue (`docs/index.html` en français, `docs/en/index.html` en anglais, mêmes sections dans le même ordre), et régénérer l'image de partage de la langue concernée si son texte change |
| un changement de licence ou de contact commercial | *Licence*, le badge de licence et la landing (`docs/index.html`) en cohérence avec `LICENSE` |
| un sujet sans section existante | proposer une nouvelle section (et son lien dans l'en-tête si besoin), sans l'écrire avant l'accord de l'utilisateur |

### Règles de rédaction

- Français, vouvoiement. Orienté produit mais factuel : chaque affirmation se vérifie dans le dépôt (code, specs, configuration), sans superlatif ni promesse.
- Ne répète pas une information : le README renvoie vers `openspec/specs/` au lieu de les recopier.
- Ne grave pas de chiffres qui vieillissent (nombre de tests, de spécifications, de changements archivés).
- Garde la structure et l'ordre des sections. Si tu ajoutes ou renommes une section, mets à jour les liens rapides de l'en-tête ; les ancres suivent la règle de GitHub (minuscules, ponctuation retirée, espaces remplacés par des tirets, accents conservés : « Construit avec l'IA » donne `#construit-avec-lia`).
- Ne présente jamais Mondai comme « open source » : la licence PolyForm Noncommercial n'est pas une licence open source.
- Ne nomme aucun agent ni modèle d'IA dans *Construit avec l'IA* sans que l'utilisateur le demande.
- Badges : n'en ajoute ni n'en retire sans que l'utilisateur le demande, sauf pour refléter un changement réel. Chaque badge reflète une source vérifiable :

  | Badge | Source |
  |---|---|
  | CI | `.github/workflows/ci.yml`, qui doit passer sur `dev` |
  | Ruby | `.ruby-version` |
  | Rails | `Gemfile.lock` |
  | SQLite | `config/database.yml` |
  | i18n | `config/locales/` |
  | code style | `.rubocop.yml` |
  | licence | `LICENSE` |
  | spec-driven OpenSpec | `openspec/` |
  | built with AI | section *Construit avec l'IA* |

  N'invente jamais un badge dont tu ne peux pas vérifier la source (couverture de tests, version publiée, déploiement non configuré, workflow qui ne passe pas).
- Ne documente pas ce que le code dit déjà (noms de classes, détails d'implémentation) : seulement ce qu'un utilisateur ou un contributeur doit savoir.

## 3. Vérifications (bloquantes)

### Version de Ruby

Avant toute commande, compare la version affichée par `ruby -v` (par exemple `3.4.13`) à celle de `.ruby-version`, sans son préfixe `ruby-` (`ruby-3.4.13` → `3.4.13`). Le Ruby par défaut du shell peut différer de celle du projet (installation RVM). S'ils diffèrent, charge la bonne version pour chaque commande de vérification, par exemple :

```bash
source /usr/local/rvm/scripts/rvm && rvm use "$(cat .ruby-version)" >/dev/null && <commande>
```

Si la version demandée n'est pas installée ou ne peut pas être chargée, arrête-toi et explique : ne lance pas les vérifications avec une autre version.

### Commandes

Lance, dans cet ordre :

```bash
bin/rails test
bin/rubocop
bin/rails test:system
bin/ci
```

**Tests système.** La commande est obligatoire : elle lance Chrome headless et dure plus longtemps que les autres, laisse-lui le temps de finir (délai de la commande relevé) au lieu de l'interrompre. Si Chrome n'est pas installé, Selenium Manager télécharge Chrome for Testing au premier lancement (accès réseau nécessaire). `test/support/capybara_chrome_reset_patch.rb` est un correctif temporaire pour Capybara : ne le supprime pas pour faire passer ou échouer les tests.

`bin/ci` (étapes dans `config/ci.rb`) rejoue les tests, RuboCop et les tests système, et ajoute `bin/setup --skip-server`, les audits (gems, importmap), Brakeman et les seeds : ne saute aucune des commandes obligatoires parce qu'une précédente a déjà passé.

**Refus de committer.** Si l'une des commandes obligatoires échoue, ou ne peut pas s'exécuter (Chrome impossible à obtenir, délai dépassé, commande interrompue), **arrête-toi** : montre la sortie utile (échecs, offenses, avertissements Brakeman, vulnérabilités) et refuse de passer aux étapes 4 à 7. Aucun fichier n'est stagé, aucun commit ni push n'est fait, même si l'utilisateur le demande en cours de route : seul un nouveau passage du skill avec toutes les commandes obligatoires au vert permet de committer. Ne contourne pas l'échec, ne désactive aucun test ni aucune règle, ne relance pas en boucle un test instable pour obtenir un vert sans en parler. L'utilisateur corrige, ou te demande de le faire, puis relance le skill.

## 4. Fichiers à committer

Tous les fichiers modifiés sont committés, y compris les fichiers non suivis non ignorés. Avant de stager :

1. Liste les fichiers non suivis (`git status --short | grep '^??'`).
2. Signale explicitement tout fichier suspect : secrets ou identifiants (`.env` et ses variantes, `*.key`, `*.pem`, `master.key`, `credentials`), artefacts ou dumps (`tmp/`, `log/`, `storage/`, `*.sqlite3`, `*.log`, archives), captures d'écran de tests, gros fichiers binaires, réglages locaux de Claude Code (`.claude/settings.local.json`). Les skills de `.claude/skills/` sont versionnés : ils ne sont pas suspects.
3. S'il y a des fichiers suspects, demande lesquels exclure et ne les stage pas. S'il n'y en a pas, passe directement à la suite.

Stage ensuite tout le reste (`git add -A`, en retirant avec `git restore --staged` ce que l'utilisateur a exclu) puis montre `git status --short`.

## 5. Message de commit

Rédige **un seul** commit couvrant tout le diff stagé, en lisant `git diff --cached` (pas seulement les noms de fichiers), et en t'alignant sur le style de `git log --oneline -10`.

Format conventional commit, en anglais :

```
<type>(<scope optionnel>): <description>

<corps optionnel>
```

- `type` parmi `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`. Choisis celui qui décrit l'effet principal du diff.
- Description à l'impératif, en minuscules, sans point final, 72 caractères au maximum.
- Corps seulement s'il apporte le pourquoi ou un détail non évident, lignes de 72 caractères au maximum.
- Changement incompatible : `!` après le type/scope et un pied `BREAKING CHANGE:`.
- Aucune ligne d'attribution (`Co-Authored-By`, « Generated with », etc.).

Si le diff mélange nettement plusieurs sujets sans rapport, signale-le en une phrase dans ta présentation, mais produis quand même un seul commit.

**Le message complet doit figurer dans la question elle-même.** La boîte de dialogue de `AskUserQuestion` peut s'afficher seule, sans le texte écrit avant l'appel : un message affiché uniquement en texte normal risque de ne jamais être vu. Dans le champ `question`, écris donc le message de commit intégral (titre, corps) suivi de « Ce message de commit convient-il ? ». Mets-le aussi en `preview` de l'option *Oui, committer*.

Les choix sont : *Oui, committer*, *Modifier* (l'utilisateur précise les changements, tu corriges et tu reposes la question avec la nouvelle version complète), *Annuler* (ne committe rien et laisse les fichiers stagés tels quels).

Ne committe qu'après un « oui » explicite sur la dernière version posée. Une réponse vide, « sans préférence » ou ambiguë n'est pas un « oui » : explique-le et reposte la question.

## 6. Commit

Commite avec le message validé, transmis tel quel (heredoc ou `-F`). N'utilise pas `--no-verify` et ne fais pas de `--amend`.

Si un hook échoue, montre l'erreur, ne contourne rien, et arrête-toi : le commit n'a pas eu lieu.

Affiche ensuite `git log --oneline -1`.

## 7. Push

Avant de poser la question, lance `git log --oneline @{u}..HEAD` (sans amont, `git log --oneline` limité aux derniers commits) pour connaître les commits réellement non poussés. N'annonce jamais un nombre ou une liste de commits que cette commande ne montre pas.

Demande : « Pousser maintenant ? » en indiquant la branche courante et la liste exacte des commits non poussés. Comme pour le message de commit, cette information doit figurer dans la question elle-même.

- Pas de `--force`, jamais.
- La branche principale du projet est `dev`, et le travail courant se fait directement dessus : un push sur `dev` est le cas normal, sans avertissement particulier. Si la branche courante est une autre branche, indique-le dans la question.
- Si la branche n'a pas d'amont (`git rev-parse --abbrev-ref @{u}` échoue), propose `git push -u origin <branche>`.
- Sinon, `git push`.

Si l'utilisateur refuse, termine sans pousser. En cas d'échec du push (branche en retard, droits), affiche l'erreur et ne tente rien d'autre sans accord.

## 8. Résumé

Termine par un résumé court : README (vérifié / modifié / ignoré), vérifications (tests, RuboCop, tests système, `bin/ci` passés), hash et titre du commit, push (fait / non fait). Si l'utilisateur a choisi *Committer quand même* à l'étape 1, rappelle les changes OpenSpec qui restent à archiver.
