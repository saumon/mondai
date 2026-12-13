# Spec Delta

## MODIFIED Requirements

### Requirement: Inscription
L'application SHALL permettre à un visiteur de créer un compte depuis `/sign_up` en fournissant un pseudo, une adresse e-mail, un mot de passe et sa confirmation. Après une création réussie, l'utilisateur MUST être connecté automatiquement et redirigé vers `/problems`.

#### Scenario: Affichage du formulaire
- **WHEN** un visiteur demande `GET /sign_up`
- **THEN** l'application répond avec le statut 200 et un formulaire d'inscription en français comportant un champ « Pseudo »

#### Scenario: Inscription réussie
- **WHEN** un visiteur soumet `POST /sign_up` avec un pseudo valide non utilisé, une adresse e-mail valide non utilisée, un mot de passe d'au moins 12 caractères et une confirmation identique
- **THEN** un compte est créé, une session est ouverte pour ce compte et l'application redirige vers `/problems`

#### Scenario: Données invalides
- **WHEN** un visiteur soumet `POST /sign_up` avec une adresse e-mail mal formée, un mot de passe trop court ou une confirmation différente
- **THEN** aucun compte n'est créé, le formulaire est réaffiché avec le statut 422 et des messages d'erreur en français

### Requirement: Connexion
L'application SHALL permettre à un utilisateur de se connecter depuis `/session/new` avec son adresse e-mail et son mot de passe. Après une connexion réussie, l'utilisateur MUST être redirigé vers `/problems`.

#### Scenario: Affichage du formulaire
- **WHEN** un visiteur demande `GET /session/new`
- **THEN** l'application répond avec le statut 200 et un formulaire de connexion en français

#### Scenario: Connexion réussie
- **WHEN** un visiteur soumet `POST /session` avec l'adresse e-mail et le mot de passe d'un compte existant
- **THEN** une session est ouverte et l'application redirige vers `/problems`

#### Scenario: Identifiants incorrects
- **WHEN** un visiteur soumet `POST /session` avec un mot de passe erroné ou une adresse inconnue
- **THEN** aucune session n'est ouverte, l'application redirige vers le formulaire de connexion avec un message en français indiquant que l'adresse ou le mot de passe est incorrect, sans préciser lequel des deux
