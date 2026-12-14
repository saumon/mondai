# problems Specification

## Purpose

Permet aux salariés connectés de signaler les problèmes qu'ils rencontrent dans l'entreprise, en signant ou anonymement, et de consulter tous les problèmes signalés, classés par soutien ou par date.

## Requirements

### Requirement: Publication d'un problème
L'application SHALL permettre à un utilisateur connecté de publier un problème depuis `/problems/new` en fournissant un titre, une description et une catégorie. Après une publication réussie, l'utilisateur MUST être redirigé vers la page de détail du problème.

#### Scenario: Affichage du formulaire
- **WHEN** un utilisateur connecté demande `GET /problems/new`
- **THEN** l'application répond avec le statut 200 et un formulaire en français comportant un titre, une description, un choix de catégorie et un choix entre « Publier anonymement » et « Signer de mon pseudo »

#### Scenario: Publication réussie
- **WHEN** un utilisateur connecté soumet `POST /problems` avec un titre, une description et une catégorie valides
- **THEN** un problème est créé, associé à son auteur, et l'application redirige vers sa page de détail

#### Scenario: Visiteur non connecté
- **WHEN** un visiteur non connecté demande `/problems/new` ou soumet `POST /problems`
- **THEN** l'application le redirige vers `/session/new` sans créer de problème

### Requirement: Contenu d'un problème
Un problème SHALL avoir un titre de 5 à 120 caractères, une description de 10 à 5 000 caractères en texte brut et une catégorie. Les espaces autour du titre et de la description MUST être retirés avant la validation.

#### Scenario: Champ manquant
- **WHEN** un utilisateur soumet `POST /problems` sans titre, sans description ou sans catégorie
- **THEN** aucun problème n'est créé, le formulaire est réaffiché avec le statut 422 et un message en français pour chaque champ manquant

#### Scenario: Longueur invalide
- **WHEN** un utilisateur soumet un titre de moins de 5 ou de plus de 120 caractères, ou une description de moins de 10 ou de plus de 5 000 caractères
- **THEN** aucun problème n'est créé et un message en français indique la longueur attendue

#### Scenario: Texte brut
- **WHEN** une description contenant du HTML ou des retours à la ligne est affichée
- **THEN** le HTML est affiché comme du texte, sans être interprété, et les retours à la ligne sont conservés

### Requirement: Catégories
L'application SHALL proposer une liste fixe de catégories : Organisation et processus ; Communication et management ; Charge de travail et effectifs ; Moyens et outils ; Locaux et environnement de travail ; Santé, sécurité et conditions de travail ; Formation et évolution ; Rémunération et avantages ; Autre.

#### Scenario: Liste proposée
- **WHEN** un utilisateur ouvre le formulaire de publication
- **THEN** il peut choisir parmi ces neuf catégories, dans cet ordre, avec leurs libellés en français

#### Scenario: Catégorie inconnue
- **WHEN** un utilisateur soumet `POST /problems` avec une catégorie absente de la liste
- **THEN** aucun problème n'est créé et un message en français indique que la catégorie n'est pas valide

### Requirement: Publication anonyme ou signée
L'auteur SHALL choisir à la publication s'il signe de son pseudo ou s'il publie anonymement ; l'option « Publier anonymement » MUST être sélectionnée par défaut. Ce choix ne peut plus être changé. L'auteur reste enregistré, mais un problème anonyme ne MUST jamais révéler son auteur aux autres utilisateurs.

#### Scenario: Problème anonyme vu par un autre utilisateur
- **WHEN** un utilisateur consulte la liste ou le détail d'un problème publié anonymement par quelqu'un d'autre
- **THEN** l'auteur est affiché comme « Un salarié », son adresse e-mail n'apparaît pas dans la page, et son pseudo n'y apparaît que sur les commentaires qu'il a lui-même publiés dans le fil, sans rien qui le désigne comme l'auteur du problème

#### Scenario: Problème signé
- **WHEN** un utilisateur consulte un problème publié avec l'option « Signer de mon pseudo »
- **THEN** le pseudo de l'auteur est affiché, jamais son adresse e-mail

#### Scenario: Problème vu par son auteur
- **WHEN** l'auteur consulte l'un de ses propres problèmes
- **THEN** l'auteur est affiché comme « Vous », avec la mention « publié anonymement » si c'est le cas

#### Scenario: Option par défaut
- **WHEN** un utilisateur ouvre le formulaire de publication
- **THEN** l'option « Publier anonymement » est sélectionnée et le formulaire précise que les autres salariés verront « Un salarié »

#### Scenario: Choix signé
- **WHEN** un utilisateur sélectionne « Signer de mon pseudo » dans le formulaire
- **THEN** le formulaire précise que les autres salariés verront son pseudo, et le problème publié est signé

### Requirement: Pas de modification ni de suppression
L'application SHALL refuser toute modification ou suppression d'un problème après sa publication, y compris par son auteur.

#### Scenario: Aucune action disponible
- **WHEN** l'auteur consulte la page de détail de son problème
- **THEN** la page ne propose ni modification ni suppression, et aucune route ne permet de modifier ou de supprimer un problème

### Requirement: Liste Top
L'application SHALL afficher sur `/problems` tous les problèmes, classés par score décroissant, puis du plus récent au plus ancien à score égal. Chaque élément MUST montrer le titre, la catégorie, l'auteur, la date de publication, le score et les nombres de votes pour et contre.

#### Scenario: Ordre du Top
- **WHEN** un utilisateur connecté demande `GET /problems` alors qu'il existe des problèmes de scores +5, 0 et −2
- **THEN** ils sont listés dans l'ordre +5, 0, −2

#### Scenario: Égalité de score
- **WHEN** deux problèmes ont le même score
- **THEN** le plus récemment publié est listé en premier

#### Scenario: Score négatif
- **WHEN** un problème a un score négatif
- **THEN** il reste listé, en bas du classement

#### Scenario: Aucun problème
- **WHEN** un utilisateur connecté demande `/problems` alors qu'aucun problème n'existe
- **THEN** la page indique en français qu'aucun problème n'a encore été signalé et propose d'en dénoncer un

#### Scenario: Visiteur non connecté
- **WHEN** un visiteur non connecté demande `/problems`
- **THEN** l'application le redirige vers `/session/new`

#### Scenario: Commentaires sans effet sur le classement
- **WHEN** deux problèmes ont le même score et que le plus ancien a reçu des commentaires
- **THEN** le plus récemment publié reste listé en premier, et les nombres de votes affichés ne changent pas

### Requirement: Liste Récents
L'application SHALL afficher sur `/problems?sort=recent` tous les problèmes, du plus récent au plus ancien, avec les mêmes informations que la liste Top.

#### Scenario: Ordre des Récents
- **WHEN** un utilisateur connecté demande `GET /problems?sort=recent`
- **THEN** les problèmes sont listés du plus récemment publié au plus ancien, quel que soit leur score

#### Scenario: Tri inconnu
- **WHEN** un utilisateur demande `/problems` avec une valeur de `sort` autre que `recent`
- **THEN** la liste Top est affichée

### Requirement: Détail d'un problème
L'application SHALL afficher sur `/problems/:id` le titre, la description complète, la catégorie, l'auteur, la date de publication, le score et les nombres de votes pour et contre d'un problème, aux seuls utilisateurs connectés.

#### Scenario: Consultation
- **WHEN** un utilisateur connecté demande `GET /problems/:id` pour un problème existant
- **THEN** l'application répond avec le statut 200 et affiche toutes ces informations en français, la date à l'heure de Paris

#### Scenario: Problème inexistant
- **WHEN** un utilisateur connecté demande `/problems/:id` pour un identifiant qui n'existe pas
- **THEN** l'application répond avec le statut 404

### Requirement: Mes problèmes dans Mon espace
L'application SHALL lister sur `/space` les problèmes publiés par l'utilisateur connecté, y compris ceux publiés anonymement, du plus récent au plus ancien, avec un lien vers leur détail.

#### Scenario: Problèmes de l'utilisateur
- **WHEN** un utilisateur connecté qui a publié un problème signé et un problème anonyme demande `/space`
- **THEN** les deux problèmes sont listés, et aucun problème d'un autre utilisateur ne l'est

#### Scenario: Aucun problème publié
- **WHEN** un utilisateur connecté qui n'a rien publié demande `/space`
- **THEN** la page indique en français qu'il n'a encore publié aucun problème

### Requirement: Navigation
Toute page servie à un utilisateur connecté SHALL comporter une barre de navigation en français donnant accès au Top, aux Récents, à la publication d'un problème, à Mon espace et à la déconnexion.

#### Scenario: Barre de navigation
- **WHEN** un utilisateur connecté affiche une page de l'application
- **THEN** la page contient des liens « Top » vers `/problems`, « Récents » vers `/problems?sort=recent`, « Dénoncer un problème » vers `/problems/new`, « Mon espace » vers `/space`, et un bouton « Se déconnecter »

#### Scenario: Visiteur
- **WHEN** un visiteur non connecté affiche la page d'accueil ou un formulaire d'authentification
- **THEN** la barre de navigation n'est pas affichée

### Requirement: Aide à la saisie d'un problème
Le formulaire de publication SHALL afficher, pendant la saisie, le nombre de caractères du titre et de la description au regard de leur limite, et un aperçu du problème tel qu'il apparaîtra dans la liste (titre, catégorie, auteur affiché selon le choix d'anonymat). Ces aides MUST rester facultatives : sans JavaScript, le formulaire fonctionne et les règles de validation du serveur s'appliquent seules.

#### Scenario: Compteurs
- **WHEN** un utilisateur saisit un titre de 12 caractères
- **THEN** le formulaire affiche « 12 / 120 » pour le titre

#### Scenario: Aperçu de l'auteur
- **WHEN** un utilisateur passe de « Publier anonymement » à « Signer de mon pseudo »
- **THEN** l'aperçu remplace « Un salarié » par son pseudo

#### Scenario: Aperçu du contenu
- **WHEN** un utilisateur saisit un titre et choisit une catégorie
- **THEN** l'aperçu affiche ce titre et cette catégorie sans attendre l'envoi du formulaire

### Requirement: Signalement d'un fil de discussion dans les listes
Dans les listes Top et Récents, chaque problème qui a au moins un commentaire SHALL afficher une icône en forme de bulle avec le nombre total de ses commentaires, réponses comprises, et un libellé accessible en français. Cette icône MUST être un lien vers la section « Discussion » de sa page de détail. Un problème sans commentaire n'affiche pas de bulle.

#### Scenario: Problème avec un fil
- **WHEN** un utilisateur consulte la liste alors qu'un problème a deux commentaires et une réponse
- **THEN** ce problème affiche une bulle avec le nombre 3, annoncée aux technologies d'assistance comme « 3 commentaires », qui mène à `/problems/:id#discussion`

#### Scenario: Problème sans fil
- **WHEN** un utilisateur consulte la liste alors qu'un problème n'a aucun commentaire
- **THEN** ce problème n'affiche pas de bulle

#### Scenario: Liste Récents
- **WHEN** un utilisateur demande `/problems?sort=recent`
- **THEN** les problèmes qui ont un fil affichent la même bulle que dans la liste Top

### Requirement: Section Discussion sur le détail d'un problème
La page `/problems/:id` SHALL comporter, sous le problème et ses votes, une section « Discussion » repérée par l'ancre `discussion`, qui contient le fil de discussion du problème et le formulaire pour commenter.

#### Scenario: Section présente
- **WHEN** un utilisateur connecté demande `GET /problems/:id`
- **THEN** la page contient, après le problème, une section « Discussion » d'identifiant `discussion` avec le fil et le formulaire de commentaire
