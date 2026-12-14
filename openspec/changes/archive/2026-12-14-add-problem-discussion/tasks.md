# Tasks

## 1. Modèle des commentaires

- [x] 1.1 Créer la migration de la table `comments` (`problem_id`, `user_id`, `parent_id` facultatif, `depth`, `body`, clés étrangères, index `[problem_id, created_at]` et `parent_id`). Vérifier avec `bin/rails db:migrate`, `db:rollback` puis `db:migrate`, et que `db/schema.rb` est à jour.
- [x] 1.2 Créer le modèle `Comment` (associations, `strip` du texte, présence, 2 000 caractères au plus, parent du même problème, `depth` calculée à la création) et les associations de `Problem` (`dependent: :delete_all`) et de `User`, avec les fixtures. Vérifier par des tests modèle : texte vide ou d'espaces refusé, 2 000 caractères acceptés et 2 001 refusés, parent d'un autre problème refusé, `depth` de 0 pour une racine et de 5 pour une réponse de cinquième niveau, suppression d'un problème qui supprime tout son fil.
- [x] 1.3 Ajouter `Problem.with_comments_count` et l'utiliser dans `top` et `recent`. Vérifier par des tests modèle : nombre total réponses comprises, 0 sans commentaire, scores et nombres de votes identiques avec et sans commentaires, ordre du Top inchangé à score égal.

## 2. Publication et affichage du fil

- [x] 2.1 Ajouter la route `resources :comments, only: :create` sous `problems`, `CommentsController#create` (parent cherché dans le problème, réponse HTML par redirection 303 vers l'ancre du commentaire, alerte en cas d'échec, `rate_limit`) et les traductions françaises. Vérifier par des tests d'intégration : commentaire et réponse créés avec la bonne redirection, problème inexistant en 404, visiteur redirigé vers `/session/new`, texte vide refusé avec un message en français, parent d'un autre problème refusé, aucune route de modification ni de suppression.
- [x] 2.2 Ajouter `CommentsHelper` (`comment_author`, `comment_by_problem_author?`, `comment_anonymity_notice?`) avec des tests helper. Cas à couvrir : badge pour l'auteur d'un problème signé, aucun badge pour l'auteur d'un problème anonyme, rappel affiché seulement à l'auteur d'un problème anonyme.
- [x] 2.3 Afficher la section « Discussion » (`id="discussion"`) sur `/problems/:id` : nombre total, partial récursive en `<ol>` imbriquées, plus ancien d'abord dans chaque niveau, auteur signé et date à l'heure de Paris, badge « Auteur », mention « en réponse à X » à partir de `depth >= 4`, formulaire principal avec rappel de signature, « Répondre » dans un `<details>`, message quand aucune discussion n'existe. Vérifier par des tests d'intégration : ordre, nombre, HTML échappé et retours à la ligne conservés, pas d'e-mail dans la page, aucun badge ni élément reliant l'auteur à un problème anonyme, mention présente au quatrième niveau et absente au troisième.
- [x] 2.4 Styler le fil dans l'identité hanko (décalage sur trois niveaux puis aligné, badge, formulaire, `<details>`). Vérifier visuellement en local sur desktop et sur mobile (390 px) avec un fil de six niveaux.

## 3. Publication sans rechargement

- [x] 3.1 Ajouter les réponses Turbo Stream de `CommentsController#create` (insertion à la fin du bon `<ol>`, mise à jour du nombre, formulaire vidé ou `<details>` refermé, toast « Commentaire publié. », 422 avec texte conservé et toast d'alerte en cas d'échec). Vérifier par des tests d'intégration Turbo Stream, sur le modèle de `votes_turbo_stream_test.rb`.
- [x] 3.2 Écrire les tests système : publier un commentaire puis une réponse de quatrième niveau sans rechargement de page (position de défilement conservée, mention « en réponse à », toast). Vérifier qu'ils passent avec `bin/rails test:system`.

## 4. Bulle dans les listes

- [x] 4.1 Ajouter la partial de bulle (SVG, nombre, lien vers `#discussion`, `aria-label` pluralisé) dans `problems/_problem`, et rien quand le nombre vaut zéro. Vérifier par des tests d'intégration sur `/problems` et `/problems?sort=recent` : bulle « 3 commentaires » avec le bon lien, aucune bulle sans commentaire. Vérifier aussi visuellement en local sur desktop et mobile.

## 5. Données de développement

- [x] 5.1 Ajouter les fils à `db/seeds/development.rb`, avec une constante `THREADS` déclarative, des dates relatives au problème et toujours passées, et la suppression des commentaires retirés. Le seed doit couvrir 8 problèmes sur 12 : un fil d'au moins 5 niveaux sur « Chauffage en panne au bâtiment B », le badge « Auteur » sur un problème signé, l'auteur d'un problème anonyme qui commente, des commentaires sans réponse et un fil d'un seul commentaire. Mettre à jour le résumé affiché en fin de seed. Vérifier que `bin/rails db:seed` lancé deux fois de suite donne le même nombre de commentaires et les mêmes arbres, puis parcourir `/problems` et les fils en local.

## 6. Intégration

- [x] 6.1 Lancer `bin/ci` (tests, RuboCop, Brakeman) et vérifier qu'il passe sans erreur, y compris le test de localisation (aucune clé manquante).
- [x] 6.2 Parcourir le flux en local avec les données du seed. Un utilisateur voit les bulles dans le Top, ouvre un fil, commente, répond au cinquième niveau, puis revient à la liste : le nombre a augmenté. L'auteur d'un problème anonyme commente son problème : il voit le rappel, et un autre compte ne voit aucun badge.

## Workflow follow-up

- Après déploiement, vérifier en production que les problèmes existants s'affichent sans bulle et qu'un premier commentaire fait apparaître la bulle.
- Archiver la change une fois la vérification faite.
