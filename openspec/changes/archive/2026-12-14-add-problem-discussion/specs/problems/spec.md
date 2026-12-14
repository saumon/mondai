# Spec Delta

## MODIFIED Requirements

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

## ADDED Requirements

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
