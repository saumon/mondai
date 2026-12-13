# Spec Delta

## MODIFIED Requirements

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

### Requirement: Publication anonyme ou signée
L'auteur SHALL choisir à la publication s'il signe de son pseudo ou s'il publie anonymement ; l'option « Publier anonymement » MUST être sélectionnée par défaut. Ce choix ne peut plus être changé. L'auteur reste enregistré, mais un problème anonyme ne MUST jamais révéler son auteur aux autres utilisateurs.

#### Scenario: Problème anonyme vu par un autre utilisateur
- **WHEN** un utilisateur consulte la liste ou le détail d'un problème publié anonymement par quelqu'un d'autre
- **THEN** l'auteur est affiché comme « Un salarié », et ni son pseudo ni son adresse e-mail n'apparaissent dans la page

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
