# Design

## Context

Voir `proposal.md` pour la motivation. L'application dispose de l'authentification native de Rails 8 (concern `Authentication`, `Current.user`, `require_authentication` par défaut sur tous les contrôleurs), d'un pseudo par utilisateur, d'une page `/space` et de textes en français via `fr.yml`. La base est SQLite, sans pagination ni JavaScript applicatif (Turbo par défaut). Les exigences sont dans `specs/problems` et `specs/problem-voting`.

## Goals / Non-Goals

**Goals:**
- Garantir l'anonymat dans le rendu : un problème anonyme ne doit jamais exposer son auteur, même dans le HTML.
- Garantir les règles du vote en base (une valeur +1 ou −1, un vote par personne et par problème), pas seulement dans les validations.
- Un score toujours exact, sans compteur à resynchroniser.

**Non-Goals:**
- Mise à jour du score sans rechargement de page (Turbo Streams) : un rechargement suffit pour ce lot.
- Pagination, recherche, filtres par catégorie ou par période.
- Modération, statuts, doublons.

## Decisions

### 1. Modèle de données
```
users 1---n problems 1---n votes n---1 users
problems : user_id (NOT NULL), title, description, category (NOT NULL),
           anonymous (boolean, NOT NULL, défaut true), timestamps
votes    : user_id, problem_id, value (+1 / -1), timestamps
           unique (user_id, problem_id) ; CHECK (value IN (-1, 1))
```
Les clés étrangères sont déclarées. Un problème n'étant jamais supprimé, aucune suppression en cascade n'est prévue au-delà de celle de l'utilisateur, qui n'existe pas encore.

*Alternative :* une colonne `score` mise à jour à chaque vote (lecture plus rapide, mais deux sources de vérité qui peuvent diverger). Écartée pour ce volume : voir la décision 3.

### 2. Catégories
`enum :category, { organization: "organization", ..., other: "other" }, validate: true`, stocké en chaîne (lisible en base et indépendant de l'ordre). Les neuf clés et leur ordre sont définis dans le modèle ; les libellés viennent de `fr.yml` (`problems.categories.<clé>`). `validate: true` transforme une valeur inconnue en erreur de validation au lieu d'une exception.

### 3. Score calculé à la lecture
Une portée `Problem.with_scores` fait une jointure externe sur `votes` et calcule en SQL `upvotes_count`, `downvotes_count` et `score` (`SUM(value)`, ramené à 0 sans vote) avec `GROUP BY problems.id`. Le Top trie par `score DESC, created_at DESC`, les Récents par `created_at DESC`. Le score est donc toujours exact.

*Alternative :* compteurs dénormalisés (`counter_cache` ou colonnes mises à jour). Plus rapides à lire, mais à maintenir lors des changements et annulations de vote. À reconsidérer avec la pagination si la liste grossit.

### 4. Vote de l'utilisateur courant
Pour une liste, les votes de `Current.user` sur les problèmes affichés sont chargés en une requête (`Vote.where(user:, problem_id: ids).pluck(:problem_id, :value).to_h`), pour mettre en évidence le bouton correspondant sans requête par ligne.

### 5. Routes et contrôleurs
```ruby
resources :problems, only: %i[index show new create] do
  resource :vote, only: %i[update destroy]   # PUT/PATCH et DELETE /problems/:id/vote
end
```
`VotesController#update` reçoit `value` (`1` ou `-1`) : il crée ou remplace le vote. `#destroy` le supprime s'il existe. Les deux refusent le vote sur son propre problème (message en français) et redirigent vers la page d'origine (`redirect_back_or_to`). Les boutons sont des `button_to` avec `method: :put` ou `:delete`. L'absence de routes `edit`, `update` et `destroy` pour `problems` garantit qu'un problème ne peut être ni modifié ni supprimé.

`ProblemsController#index` lit `params[:sort]` : `recent` donne les Récents, toute autre valeur le Top. Un identifiant inexistant lève `ActiveRecord::RecordNotFound`, rendu en 404.

### 6. Affichage de l'auteur
Un seul helper, `problem_author(problem)`, décide de l'affichage : « Vous » (et « publié anonymement ») si l'auteur est l'utilisateur courant, « Un salarié » si le problème est anonyme, sinon le pseudo. Les vues n'accèdent jamais directement à `problem.user` ; aucune donnée de l'auteur (pseudo, e-mail, identifiant) n'est placée dans des attributs HTML. Les tests vérifient que le pseudo de l'auteur est absent du corps de la réponse pour un problème anonyme.

### 7. Texte brut
Le titre et la description sont affichés avec l'échappement par défaut d'ERB ; les retours à la ligne de la description sont conservés par la règle CSS `white-space: pre-line`, sans `simple_format` ni `html_safe`. Les espaces autour du titre et de la description sont retirés par `normalizes`.

### 8. Destination après authentification et navigation
`after_authentication_url` et `SignUpsController` redirigent vers `problems_url`, et `PagesController#home` redirige un connecté vers `problems_path`. Le lien de retour vers la page demandée avant la connexion est conservé. La barre de navigation est un partiel rendu dans la mise en page seulement si `authenticated?`. `/space` liste `Current.user.problems` du plus récent au plus ancien.

### 9. Textes et dates
Tous les libellés, messages flash et messages de validation dans `fr.yml` (`activerecord.attributes.problem.*`). Les dates sont affichées avec `l(..., format: :long)`, donc à l'heure de Paris.

### 10. Tests
Fixtures `problems.yml` et `votes.yml` (un problème anonyme, un problème signé, des votes de différents utilisateurs). Tests de modèle : validations, catégories, `with_scores`, contraintes de base (unicité, valeur). Tests d'intégration par requirement : publication, listes et ordres, détail et 404, anonymat (pseudo absent du HTML), Mon espace, votes (création, changement, annulation, refus sur son propre problème, valeur invalide), redirections après authentification. Un test système couvre le parcours : publier anonymement, voter depuis un autre compte, voir le classement.

## Risks / Trade-offs

- [Liste sans pagination] → acceptable avec peu de problèmes ; à traiter dans un lot dédié quand le volume l'exigera, avec éventuellement des compteurs dénormalisés.
- [Calcul du score à chaque affichage] → une requête agrégée par liste, rapide pour quelques centaines de problèmes.
- [Anonymat relatif : l'auteur est en base] → choix validé ; l'interface dit « anonyme pour les autres salariés » plutôt que de promettre un anonymat total.
- [Fuite de l'auteur par le rendu] → helper unique et test sur le corps de la réponse.
- [Rechargement de page à chaque vote] → la position dans la liste est perdue ; amélioration possible avec Turbo Streams dans un lot ultérieur.
- [Contenu injurieux ou mettant en cause des personnes] → aucune modération dans ce lot ; risque assumé, traité par la change de modération.
- [Inscription ouverte à tous] → des personnes extérieures pourraient publier et voter ; traité par une change ultérieure.
