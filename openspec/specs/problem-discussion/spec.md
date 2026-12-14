# problem-discussion Specification

## Purpose

Permet aux salariés connectés d'échanger sur chaque problème signalé, dans un fil de discussion où ils commentent le problème et répondent aux commentaires de leurs collègues, en signant de leur pseudo.

## Requirements

### Requirement: Commenter un problème
L'application SHALL permettre à un utilisateur connecté de publier un commentaire sur n'importe quel problème, y compris le sien, depuis la page de détail du problème, par `POST /problems/:id/comments`. Le premier commentaire d'un problème démarre son fil de discussion.

#### Scenario: Premier commentaire
- **WHEN** un utilisateur connecté publie un commentaire valide sur un problème qui n'a encore aucun commentaire
- **THEN** le commentaire est enregistré, associé au problème et à son auteur, et il apparaît dans la section « Discussion » de la page du problème

#### Scenario: Commentaire sur son propre problème
- **WHEN** l'auteur d'un problème publie un commentaire sur ce problème
- **THEN** le commentaire est enregistré comme celui de n'importe quel autre utilisateur

#### Scenario: Problème inexistant
- **WHEN** un utilisateur connecté publie un commentaire sur un problème qui n'existe pas
- **THEN** l'application répond avec le statut 404 et aucun commentaire n'est créé

#### Scenario: Visiteur non connecté
- **WHEN** un visiteur non connecté envoie `POST /problems/:id/comments`
- **THEN** l'application le redirige vers `/session/new` sans créer de commentaire

### Requirement: Répondre à un commentaire
L'application SHALL permettre à un utilisateur connecté de répondre à n'importe quel commentaire d'un problème, y compris à une réponse, sans limite de profondeur. Une réponse MUST appartenir au même problème que le commentaire auquel elle répond.

#### Scenario: Réponse à un commentaire
- **WHEN** un utilisateur connecté clique sur « Répondre » sous un commentaire et publie un texte valide
- **THEN** la réponse est enregistrée comme réponse à ce commentaire et s'affiche sous lui

#### Scenario: Réponse à une réponse
- **WHEN** un utilisateur répond à un commentaire qui est déjà une réponse de cinquième niveau
- **THEN** la réponse est enregistrée au sixième niveau

#### Scenario: Commentaire parent d'un autre problème
- **WHEN** un utilisateur envoie une réponse à un problème en désignant comme parent un commentaire d'un autre problème
- **THEN** aucun commentaire n'est créé

### Requirement: Contenu d'un commentaire
Un commentaire SHALL comporter un texte brut de 1 à 2 000 caractères. Les espaces autour du texte MUST être retirés avant la validation. Le texte est affiché sans interpréter le HTML, en conservant les retours à la ligne.

#### Scenario: Commentaire vide
- **WHEN** un utilisateur publie un commentaire vide ou composé uniquement d'espaces
- **THEN** aucun commentaire n'est créé et un message en français indique que le texte est obligatoire

#### Scenario: Commentaire trop long
- **WHEN** un utilisateur publie un commentaire de plus de 2 000 caractères
- **THEN** aucun commentaire n'est créé et un message en français indique la longueur maximale

#### Scenario: Texte brut
- **WHEN** un commentaire contenant du HTML et des retours à la ligne est affiché
- **THEN** le HTML est affiché comme du texte, sans être interprété, et les retours à la ligne sont conservés

### Requirement: Commentaires signés
Chaque commentaire SHALL être signé du pseudo de son auteur, sans option d'anonymat. Le formulaire MUST rappeler que le commentaire sera signé du pseudo. L'adresse e-mail d'un auteur de commentaire MUST ne jamais apparaître.

#### Scenario: Commentaire d'un autre utilisateur
- **WHEN** un utilisateur consulte un commentaire publié par bruno
- **THEN** le commentaire affiche « bruno » comme auteur, avec sa date de publication à l'heure de Paris, et jamais son adresse e-mail

#### Scenario: Son propre commentaire
- **WHEN** un utilisateur consulte un commentaire qu'il a lui-même publié
- **THEN** le commentaire affiche son pseudo

#### Scenario: Rappel de signature
- **WHEN** un utilisateur connecté affiche le formulaire de commentaire ou de réponse
- **THEN** le formulaire indique en français « Votre commentaire sera signé de votre pseudo. »

### Requirement: Badge de l'auteur du problème
Les commentaires de l'auteur d'un problème signé SHALL porter un badge « Auteur ». Sur un problème publié anonymement, aucun commentaire MUST ne porter ce badge ni aucune autre marque qui relie son auteur au problème.

#### Scenario: Problème signé
- **WHEN** l'auteur d'un problème signé commente ce problème
- **THEN** son commentaire affiche son pseudo et le badge « Auteur »

#### Scenario: Problème anonyme
- **WHEN** l'auteur d'un problème publié anonymement commente ce problème
- **THEN** son commentaire affiche son pseudo sans badge « Auteur », et rien dans la page ne le désigne comme auteur du problème

#### Scenario: Rappel à l'auteur d'un problème anonyme
- **WHEN** l'auteur d'un problème publié anonymement affiche le formulaire de commentaire de ce problème
- **THEN** le formulaire précise en français que son commentaire ne révèle pas qu'il est l'auteur du problème, sauf s'il l'écrit lui-même

### Requirement: Affichage du fil en arbre
La section « Discussion » de la page d'un problème SHALL afficher tous ses commentaires sous forme d'arbre : les réponses sous le commentaire auquel elles répondent et, dans chaque niveau, du plus ancien au plus récent. La section MUST indiquer le nombre total de commentaires, réponses comprises.

#### Scenario: Ordre dans un niveau
- **WHEN** un commentaire a reçu trois réponses à des dates différentes
- **THEN** les trois réponses sont affichées sous lui, de la plus ancienne à la plus récente

#### Scenario: Nombre total
- **WHEN** un problème a deux commentaires et trois réponses
- **THEN** la section est intitulée « Discussion » et indique 5 commentaires

#### Scenario: Aucun commentaire
- **WHEN** un utilisateur consulte un problème sans commentaire
- **THEN** la section « Discussion » indique en français qu'aucune discussion n'a encore commencé et propose le formulaire pour la lancer

### Requirement: Décalage plafonné des réponses
L'affichage SHALL décaler chaque niveau de réponse vers la droite jusqu'au troisième niveau inclus. Au-delà, les réponses MUST être alignées sur le troisième niveau et indiquer « en réponse à » suivi du pseudo de l'auteur du commentaire parent.

#### Scenario: Réponse de troisième niveau
- **WHEN** un fil contient une réponse de troisième niveau
- **THEN** elle est décalée de trois crans et n'affiche pas la mention « en réponse à »

#### Scenario: Réponse de quatrième niveau
- **WHEN** chloe répond à une réponse de troisième niveau publiée par bruno
- **THEN** la réponse de chloe est alignée sur le troisième niveau et affiche « en réponse à bruno »

### Requirement: Pas de modification ni de suppression des commentaires
L'application SHALL refuser toute modification ou suppression d'un commentaire après sa publication, y compris par son auteur.

#### Scenario: Aucune action disponible
- **WHEN** l'auteur d'un commentaire consulte la page du problème
- **THEN** son commentaire ne propose ni modification ni suppression, et aucune route ne permet de modifier ou de supprimer un commentaire

### Requirement: Publication sans rechargement de page
Lorsque le navigateur le permet, la publication d'un commentaire ou d'une réponse SHALL l'insérer à sa place dans le fil, mettre à jour le nombre de commentaires et vider le formulaire, sans recharger la page, et MUST afficher un message de confirmation en français, annoncé aux technologies d'assistance puis masqué automatiquement. Sans JavaScript, la publication MUST fonctionner par rechargement de la page.

#### Scenario: Commentaire publié
- **WHEN** un utilisateur publie un commentaire alors que JavaScript est actif
- **THEN** la page n'est pas rechargée, le commentaire apparaît à la fin du fil, le nombre de commentaires augmente de 1 et le message « Commentaire publié. » s'affiche

#### Scenario: Réponse publiée
- **WHEN** un utilisateur publie une réponse alors que JavaScript est actif
- **THEN** la réponse apparaît sous le commentaire auquel elle répond, après ses réponses existantes, et le formulaire de réponse se referme

#### Scenario: Commentaire refusé
- **WHEN** un utilisateur publie un commentaire invalide alors que JavaScript est actif
- **THEN** rien n'est enregistré, le texte saisi est conservé et un message d'erreur en français s'affiche

#### Scenario: Sans JavaScript
- **WHEN** un utilisateur publie un commentaire alors que JavaScript est désactivé
- **THEN** le commentaire est enregistré et il revient sur la page du problème, à l'emplacement de son commentaire
