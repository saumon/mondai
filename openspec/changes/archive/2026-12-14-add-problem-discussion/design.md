# Design

## Context

La motivation est dans proposal.md (section Why), les exigences dans `specs/`.

État actuel :
- `Problem.with_scores` calcule le score et les nombres de votes à chaque lecture, avec `LEFT JOIN votes` et `GROUP BY problems.id`. Le projet a choisi de ne pas stocker ces compteurs pour qu'ils ne puissent jamais diverger des votes.
- `ProblemsHelper#problem_author` est le seul endroit qui décide comment afficher l'auteur d'un problème. Les vues ne lisent jamais `problem.user` elles-mêmes.
- Le vote passe par `VotesController` : une réponse Turbo Stream remplace des fragments identifiés par `dom_id` et ajoute un toast dans `#toasts`. Sans JavaScript, l'application redirige vers la page d'origine.
- Le seed `db/seeds/development.rb` est idempotent et déterministe : un problème est retrouvé par son auteur et son titre, et les votants sont choisis par rotation fixe.
- `rate_limit` protège déjà les créations de session et de compte.

```
GET  /problems              --> ProblemsController#index   (+ comments_count par probleme)
GET  /problems/:id          --> ProblemsController#show    (+ arbre des commentaires)
POST /problems/:id/comments --> CommentsController#create
                                  turbo_stream : insere le commentaire, met a jour
                                                 le nombre, vide le formulaire, toast
                                  html         : redirection vers /problems/:id#comment_N
```

## Goals / Non-Goals

**Goals:**
- Afficher un fil complet en deux requêtes, sans N+1, quel que soit le nombre de niveaux.
- Garder les scores et le classement strictement inchangés par l'ajout des commentaires.
- Centraliser, comme pour `problem_author`, la décision d'afficher le badge « Auteur ».

**Non-Goals:**
- Pagination du fil ou chargement progressif des réponses.
- Diffusion en direct (Action Cable) des nouveaux commentaires.
- Anti-spam au-delà d'une limite de débit.

## Decisions

- **Table `comments`, arbre par `parent_id`.** Colonnes : `problem_id` (non nul, FK), `user_id` (non nul, FK), `parent_id` (nul pour un commentaire racine, FK vers `comments`), `depth` (entier non nul, 0 pour la racine), `body` (texte non nul), horodatages. Index sur `[problem_id, created_at]` et `parent_id`. `Problem has_many :comments, dependent: :delete_all` : une seule instruction supprime tout le fil, ce qui évite l'ordre de suppression parent puis enfant. `User has_many :comments`. Alternatives écartées : le *nested set* et les chemins matérialisés, qui servent à interroger des sous-arbres ; ici, on charge toujours le fil entier d'un problème.
- **`depth` stockée à la création.** Elle vaut `parent.depth + 1`. Comme un commentaire est immuable, elle ne peut pas devenir fausse. Elle permet d'afficher une réponse insérée par Turbo (décalage plafonné, mention « en réponse à ») sans remonter ses ancêtres. Alternative écartée : la calculer en remontant les parents, ce qui coûte une requête par niveau à chaque insertion.
- **Validations dans `Comment`.** `body` est normalisé par `strip`, obligatoire, avec 2 000 caractères au plus (et `maxlength` dans le champ). Le parent, s'il existe, doit avoir le même `problem_id` ; sinon, l'erreur est ajoutée sur `parent`. Le contrôleur cherche le parent dans `@problem.comments` : un parent d'un autre problème donne alors une erreur de validation, pas une fuite d'existence.
- **Nombre de commentaires par sous-requête corrélée.** Le scope `Problem.with_comments_count` ajoute `(SELECT COUNT(*) FROM comments WHERE comments.problem_id = problems.id) AS comments_count`. Il se combine à `with_scores` dans `top` et `recent`. Alternatives écartées :
  - un second `LEFT JOIN comments`, qui multiplierait les lignes de votes et fausserait `SUM` et `COUNT` ;
  - un `counter_cache`, qui irait contre le choix du projet de calculer à la lecture ;
  - un `COUNT` par problème dans la vue, qui provoquerait un N+1.

  L'index `[problem_id, created_at]` couvre la sous-requête.
- **Chargement du fil en une requête, arbre en mémoire.** `@problem.comments.includes(:user).order(:created_at, :id)`, puis `group_by(&:parent_id)`. Une partial récursive affiche les enfants de `nil`, puis ceux de chaque commentaire. Le tri `created_at, id` donne l'ordre chronologique dans chaque niveau. Alternative écartée : une CTE récursive, inutile puisque tout le fil est chargé.
- **Le DOM reste un vrai arbre ; seul le style plafonne le décalage.** Chaque commentaire est un `<li id="comment_N">` qui contient un `<ol id="comment_N_replies">`. Le décalage est donné par le CSS sur les trois premiers niveaux d'imbrication, puis remis à zéro. La mention « en réponse à <pseudo du parent> » est affichée quand `depth >= 4` : une réponse de quatrième niveau a une profondeur de 4, le commentaire racine une profondeur de 0. Cette structure garde la sémantique de liste imbriquée pour les lecteurs d'écran. Elle permet aussi à Turbo d'ajouter une réponse par `append` dans `comment_N_replies`, ou dans `problem_N_comments` pour une racine.
- **Formulaire de réponse dans un `<details>`.** Le bouton « Répondre » est le `<summary>` d'un `<details>` qui contient le formulaire avec `parent_id` en champ caché. Il fonctionne sans JavaScript et sans contrôleur Stimulus. Après une réponse publiée, le flux Turbo remplace ce `<details>` par une version fermée et vide. Alternative écartée : un seul formulaire déplacé en JavaScript, qui ne fonctionne pas sans JS.
- **Réponses de `CommentsController#create`.** Elles suivent le modèle de `VotesController` :
  - succès en Turbo Stream : `append` du commentaire à sa place, `replace` du nombre dans l'en-tête de la section (`dom_id(problem, :comments_count)`), `replace` du formulaire concerné à vide, toast « Commentaire publié. » ;
  - échec en Turbo Stream : statut 422, `replace` du formulaire avec le texte saisi et les erreurs, toast d'alerte ;
  - en HTML : redirection `303` vers `problem_path(@problem, anchor: dom_id(comment))`, ou vers la page avec une alerte en cas d'échec.
- **Signature et badge centralisés dans `CommentsHelper`.** `comment_author(comment)` renvoie toujours `comment.user.pseudo`. `comment_by_problem_author?(comment, problem)` renvoie vrai seulement si `!problem.anonymous? && comment.user_id == problem.user_id`. `comment_anonymity_notice?(problem)` décide d'afficher le rappel à l'auteur d'un problème anonyme. Les vues n'utilisent que ces helpers, pour qu'un futur changement ne puisse pas lever l'anonymat par erreur, sur le modèle de `problem_author`.
- **Bulle dans la liste.** Un SVG en ligne (partial `problems/_comments_bubble`, comme `votes/_thumb`) dans les teintes de l'identité hanko, suivi du nombre. Le lien vers `problem_path(problem, anchor: "discussion")` porte un `aria-label` pluralisé (« 1 commentaire », « 3 commentaires »). La partial ne rend rien si `comments_count` vaut zéro.
- **Limite de débit.** `rate_limit to: 10, within: 1.minute, only: :create` sur `CommentsController`. Au-delà, l'application redirige vers le problème avec une alerte en français. Ce n'est pas une exigence fonctionnelle, mais un garde-fou peu coûteux, aligné sur les sessions et les inscriptions.
- **Seed : arbre déclaratif, idempotent.** Une constante `THREADS` associe le titre d'un problème à une liste de nœuds `[pseudo, heures après le parent, texte, [réponses…]]`. Le parcours crée chaque nœud par `find_or_initialize_by(problem:, user:, parent:, body:)`, puis fixe `created_at` à la date du parent (ou du problème) plus le décalage, et `depth`. Les commentaires du seed qui n'existent plus dans `THREADS` sont supprimés pour les problèmes concernés, comme le seed le fait déjà pour les votes. Pour 8 problèmes sur 12, le seed couvre :
  - un fil d'au moins 5 niveaux sur « Chauffage en panne au bâtiment B » ;
  - le badge « Auteur » sur un problème signé ;
  - l'auteur d'un problème anonyme qui commente sans badge ;
  - des commentaires racines sans réponse ;
  - un fil d'un seul commentaire.

  Les quatre autres problèmes restent sans fil. Toutes les dates restent dans le passé : un décalage ne doit jamais dépasser l'instant présent.

## Risks / Trade-offs

- [Un auteur de problème anonyme se trahit par le contenu de son commentaire] → hors du contrôle de l'application ; le rappel du formulaire l'avertit.
- [Recoupement par l'horaire : l'auteur anonyme commente son problème quelques secondes après l'avoir publié] → accepté, car les dates des commentaires sont nécessaires à la lecture du fil. L'affichage reste au jour près dans la liste, et seule la page de détail donne l'heure.
- [Commentaire injurieux ou regretté, impossible à retirer] → choix assumé pour cette version (immuabilité) ; une modération pourra être ajoutée plus tard en vidant le texte sans supprimer la ligne, pour ne pas casser l'arbre.
- [Fil très long : page lourde, pas de pagination] → acceptable vu le volume attendu dans une entreprise ; le chargement en une requête reste linéaire.
- [Sous-requête de comptage sur chaque ligne de la liste] → indexée ; la liste n'est pas paginée aujourd'hui, donc le coût suit le nombre de problèmes, comme le calcul des scores.
- [Seed non déterministe si les dates dépendent de `Time.current`] → les décalages sont relatifs à la date du problème, elle-même relative à aujourd'hui, comme pour les problèmes existants.

## Migration Plan

1. Déployer : la migration crée la table `comments`, vide. Rien ne change pour les problèmes existants, qui s'affichent sans bulle.
2. Retour arrière : `bin/kamal rollback`. La table reste en place sans effet ; la migration est réversible si on veut la retirer.
