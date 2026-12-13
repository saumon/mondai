# Spec Delta

## ADDED Requirements

### Requirement: Pseudo obligatoire et valide
L'application SHALL exiger un pseudo à l'inscription. Un pseudo contient de 3 à 20 caractères parmi les lettres non accentuées, les chiffres, `_` et `-`, sans espace. Les espaces autour du pseudo saisi MUST être retirés avant la validation.

#### Scenario: Pseudo absent
- **WHEN** un visiteur soumet `POST /sign_up` sans pseudo
- **THEN** aucun compte n'est créé, le formulaire est réaffiché avec le statut 422 et un message en français indiquant que le pseudo doit être rempli

#### Scenario: Pseudo trop court ou trop long
- **WHEN** un visiteur soumet `POST /sign_up` avec un pseudo de moins de 3 ou de plus de 20 caractères
- **THEN** aucun compte n'est créé et un message en français indique la longueur attendue

#### Scenario: Caractères non autorisés
- **WHEN** un visiteur soumet `POST /sign_up` avec un pseudo contenant un espace, un accent ou un caractère autre que lettre, chiffre, `_` ou `-`
- **THEN** aucun compte n'est créé et un message en français indique que le format du pseudo est invalide

#### Scenario: Espaces autour du pseudo
- **WHEN** un visiteur soumet `POST /sign_up` avec le pseudo « ␣alice_01␣ » (espaces avant et après)
- **THEN** le compte est créé avec le pseudo « alice_01 »

### Requirement: Unicité du pseudo
L'application SHALL refuser l'inscription d'un pseudo déjà porté par un autre compte, sans tenir compte de la casse, et SHALL l'indiquer explicitement à l'utilisateur.

#### Scenario: Pseudo déjà utilisé
- **WHEN** un visiteur soumet `POST /sign_up` avec un pseudo déjà porté par un compte
- **THEN** aucun compte n'est créé, le formulaire est réaffiché avec le statut 422 et un message en français indiquant que ce pseudo est déjà pris

#### Scenario: Casse ignorée
- **WHEN** un visiteur soumet `POST /sign_up` avec le pseudo « Alice » alors que le compte « alice » existe
- **THEN** l'application refuse l'inscription comme pseudo déjà pris

#### Scenario: Pseudo identique à celui d'un autre, adresses différentes
- **WHEN** deux visiteurs s'inscrivent avec des adresses e-mail différentes mais le même pseudo
- **THEN** seule la première inscription aboutit

## MODIFIED Requirements

### Requirement: Inscription
L'application SHALL permettre à un visiteur de créer un compte depuis `/sign_up` en fournissant un pseudo, une adresse e-mail, un mot de passe et sa confirmation. Après une création réussie, l'utilisateur MUST être connecté automatiquement et redirigé vers `/space`.

#### Scenario: Affichage du formulaire
- **WHEN** un visiteur demande `GET /sign_up`
- **THEN** l'application répond avec le statut 200 et un formulaire d'inscription en français comportant un champ « Pseudo »

#### Scenario: Inscription réussie
- **WHEN** un visiteur soumet `POST /sign_up` avec un pseudo valide non utilisé, une adresse e-mail valide non utilisée, un mot de passe d'au moins 12 caractères et une confirmation identique
- **THEN** un compte est créé, une session est ouverte pour ce compte et l'application redirige vers `/space`

#### Scenario: Données invalides
- **WHEN** un visiteur soumet `POST /sign_up` avec une adresse e-mail mal formée, un mot de passe trop court ou une confirmation différente
- **THEN** aucun compte n'est créé, le formulaire est réaffiché avec le statut 422 et des messages d'erreur en français

### Requirement: Page privée réservée aux connectés
L'application SHALL servir `/space` uniquement aux utilisateurs connectés. Un visiteur non connecté MUST être redirigé vers le formulaire de connexion, puis ramené sur la page demandée après s'être connecté.

#### Scenario: Utilisateur connecté
- **WHEN** un utilisateur connecté demande `/space`
- **THEN** l'application répond avec le statut 200 et une page en français affichant son pseudo, sans afficher son adresse e-mail, et un moyen de se déconnecter

#### Scenario: Visiteur non connecté
- **WHEN** un visiteur non connecté demande `/space`
- **THEN** l'application le redirige vers `/session/new` sans afficher le contenu de la page
