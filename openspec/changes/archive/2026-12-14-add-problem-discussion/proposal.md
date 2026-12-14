# Proposal

## Why

Aujourd'hui, un salarié ne peut réagir à un problème signalé qu'en votant pour ou contre. Il n'a aucun moyen d'apporter un témoignage, une précision ou une piste de solution, ni de répondre à un collègue. Un fil de discussion par problème, sur le modèle de Reddit, donne cet espace d'échange tout en gardant le vote comme mesure du soutien.

## What Changes

- Ajouter, sur la page de détail d'un problème, une section « Discussion » où un utilisateur connecté peut commenter le problème ou répondre à n'importe quel commentaire.
- Organiser les commentaires en arbre sans limite de profondeur. Dans chaque niveau, ils sont classés du plus ancien au plus récent. Le décalage vers la droite s'arrête au troisième niveau ; au-delà, chaque réponse indique « en réponse à X ».
- Signer chaque commentaire du pseudo de son auteur, sans option d'anonymat. Un rappel l'indique sous le champ de saisie.
- Afficher un badge « Auteur » sur les commentaires de l'auteur d'un problème signé, et jamais sur un problème anonyme, pour ne pas lever cet anonymat.
- Interdire la modification et la suppression d'un commentaire publié, y compris par son auteur, comme pour les problèmes.
- Publier un commentaire sans rechargement de page, avec un message de confirmation, lorsque le navigateur le permet. Sans JavaScript, la publication fonctionne et recharge la page.
- Dans les listes Top et Récents, afficher une icône en forme de bulle avec le nombre total de commentaires (réponses comprises) lorsqu'un fil a commencé. Elle mène à la discussion du problème.
- Compléter le seed de développement avec des fils représentatifs : un fil profond, des commentaires sans réponse, le badge « Auteur », l'auteur d'un problème anonyme qui commente, et des problèmes sans fil.
- Hors périmètre : vote sur les commentaires, modification, suppression ou modération des commentaires, mise à jour en direct du fil, notifications, mentions.

## Capabilities

### New Capabilities
- `problem-discussion` : fil de discussion d'un problème. Couvre la publication de commentaires et de réponses, l'arbre et son affichage, la signature et la protection de l'anonymat de l'auteur du problème, l'immuabilité et la publication sans rechargement.

### Modified Capabilities
- `problems` : les listes Top et Récents affichent la bulle et le nombre de commentaires ; la page de détail comporte la section « Discussion » ; le pseudo de l'auteur d'un problème anonyme peut apparaître sur ses propres commentaires signés, sans rien qui le relie au problème.
- `problem-voting` : le pseudo d'un votant peut apparaître sur ses propres commentaires signés, sans rien qui révèle son vote.

## Impact

- Base de données : nouvelle table `comments` (problème, auteur, commentaire parent facultatif, texte).
- Code : modèles `Comment` et `Problem` (association, nombre de commentaires dans les listes), nouveau contrôleur et nouvelles routes imbriquées sous `problems`, vues du détail et de la liste, réponses Turbo Stream, traductions françaises, styles de l'identité visuelle hanko.
- Données de développement : `db/seeds/development.rb`.
- Tests : modèle, intégration (publication, réponse, refus, anonymat, accès), système (publication sans rechargement, bulle dans la liste), fixtures.
