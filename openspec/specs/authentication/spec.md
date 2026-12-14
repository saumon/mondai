# authentication Specification

## Purpose

Permet à une personne de créer un compte Mondai, de se connecter et de se déconnecter avec une adresse e-mail et un mot de passe, et réserve certaines pages aux utilisateurs connectés.

## Requirements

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

### Requirement: Unicité de l'adresse e-mail
L'application SHALL refuser l'inscription d'une adresse e-mail déjà associée à un compte, sans tenir compte de la casse ni des espaces autour de l'adresse, et SHALL l'indiquer explicitement à l'utilisateur.

#### Scenario: Adresse déjà utilisée
- **WHEN** un visiteur soumet `POST /sign_up` avec une adresse e-mail déjà associée à un compte
- **THEN** aucun compte n'est créé, le formulaire est réaffiché avec le statut 422 et un message en français indiquant que cette adresse est déjà prise

#### Scenario: Casse et espaces ignorés
- **WHEN** un visiteur soumet `POST /sign_up` avec l'adresse « Alice@Example.com » alors que le compte « alice@example.com » existe
- **THEN** l'application refuse l'inscription comme adresse déjà prise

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

### Requirement: Mot de passe protégé
L'application SHALL exiger un mot de passe d'au moins 12 caractères et MUST ne jamais stocker ni afficher le mot de passe en clair.

#### Scenario: Mot de passe trop court
- **WHEN** un visiteur soumet `POST /sign_up` avec un mot de passe de moins de 12 caractères
- **THEN** l'inscription est refusée avec un message d'erreur en français indiquant la longueur minimale

#### Scenario: Stockage
- **WHEN** un compte est créé
- **THEN** la base de données ne contient qu'une empreinte irréversible du mot de passe, jamais le mot de passe lui-même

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

### Requirement: Déconnexion
L'application SHALL permettre à un utilisateur connecté de se déconnecter par `DELETE /session`. La session MUST être détruite et l'utilisateur redirigé vers `/`.

#### Scenario: Déconnexion
- **WHEN** un utilisateur connecté envoie `DELETE /session`
- **THEN** sa session est supprimée et l'application redirige vers `/`

#### Scenario: Accès après déconnexion
- **WHEN** un utilisateur déconnecté demande `/space`
- **THEN** l'application le redirige vers `/session/new`

### Requirement: Page privée réservée aux connectés
L'application SHALL servir `/space` uniquement aux utilisateurs connectés. Un visiteur non connecté MUST être redirigé vers le formulaire de connexion, puis ramené sur la page demandée après s'être connecté.

#### Scenario: Utilisateur connecté
- **WHEN** un utilisateur connecté demande `/space`
- **THEN** l'application répond avec le statut 200 et une page en français affichant son pseudo, sans afficher son adresse e-mail, et un moyen de se déconnecter

#### Scenario: Visiteur non connecté
- **WHEN** un visiteur non connecté demande `/space`
- **THEN** l'application le redirige vers `/session/new` sans afficher le contenu de la page

### Requirement: Session persistante
L'application SHALL conserver l'utilisateur connecté d'une visite à l'autre grâce à un cookie de session signé, non lisible par le JavaScript de la page.

#### Scenario: Retour sur le site
- **WHEN** un utilisateur connecté revient sur le site avec son cookie de session
- **THEN** il reste connecté sans ressaisir ses identifiants

### Requirement: Limitation des tentatives
L'application SHALL limiter le nombre de tentatives de connexion et d'inscription provenant d'une même origine sur une courte période.

#### Scenario: Trop de tentatives de connexion
- **WHEN** une même origine envoie plus de 10 requêtes `POST /session` en 3 minutes
- **THEN** l'application refuse les requêtes suivantes en redirigeant vers le formulaire de connexion avec un message en français invitant à réessayer plus tard

#### Scenario: Trop de tentatives d'inscription
- **WHEN** une même origine envoie plus de 10 requêtes `POST /sign_up` en 3 minutes
- **THEN** l'application refuse les requêtes suivantes en redirigeant vers le formulaire d'inscription avec un message en français invitant à réessayer plus tard

### Requirement: URLs en anglais, interface en français
Les URLs d'authentification SHALL être en anglais et suivre les conventions des routes Rails (`/sign_up`, `/session`, `/space`). Tout texte affiché par ces pages, y compris les messages d'erreur et d'information, MUST être en français.

#### Scenario: Messages en français
- **WHEN** une erreur de validation ou un message d'information est affiché sur une page d'authentification
- **THEN** son texte est en français et provient des fichiers de traduction

### Requirement: Premier compte administrateur
L'application SHALL donner le rôle d'administrateur au compte créé lorsque aucun autre compte n'existe. Tout compte créé ensuite MUST ne pas être administrateur. Le rôle n'est jamais choisi par le visiteur au moment de l'inscription.

#### Scenario: Toute première inscription
- **WHEN** un visiteur réussit `POST /sign_up` alors qu'aucun compte n'existe
- **THEN** le compte créé est administrateur

#### Scenario: Inscriptions suivantes
- **WHEN** un visiteur réussit `POST /sign_up` alors qu'au moins un compte existe déjà
- **THEN** le compte créé n'est pas administrateur

#### Scenario: Rôle demandé dans le formulaire
- **WHEN** un visiteur soumet `POST /sign_up` en ajoutant un paramètre demandant le rôle d'administrateur, alors qu'un compte existe déjà
- **THEN** le compte créé n'est pas administrateur

#### Scenario: Inscriptions simultanées sur une base vide
- **WHEN** deux visiteurs s'inscrivent au même moment alors qu'aucun compte n'existe
- **THEN** un seul des deux comptes créés est administrateur

### Requirement: Administrateur des comptes existants
Lors de la mise en place du rôle sur une base qui contient déjà des comptes, l'application SHALL rendre administrateur le compte créé en premier, et lui seul.

#### Scenario: Base déjà peuplée
- **WHEN** le rôle d'administrateur est mis en place sur une base contenant plusieurs comptes
- **THEN** le compte le plus ancien est administrateur et aucun autre ne l'est

#### Scenario: Base vide
- **WHEN** le rôle d'administrateur est mis en place sur une base sans compte
- **THEN** aucun compte n'est créé ; le premier inscrit deviendra administrateur

### Requirement: Restriction d'inscription par nom de domaine
Lorsque la restriction est active, l'application SHALL refuser `POST /sign_up` dont l'adresse e-mail n'a pas exactement pour domaine l'un des domaines autorisés (comparaison insensible à la casse, sans sous-domaines). Le refus MUST afficher une alerte générique en français qui ne révèle pas la liste des domaines. Quand la restriction est inactive, tout domaine est accepté.

#### Scenario: Domaine autorisé
- **WHEN** la restriction est active avec le domaine « exemple.fr » et un visiteur soumet un `POST /sign_up` valide avec « alice@Exemple.fr »
- **THEN** le compte est créé

#### Scenario: Domaine non autorisé
- **WHEN** la restriction est active avec le domaine « exemple.fr » et un visiteur soumet un `POST /sign_up` valide avec « alice@autre.org »
- **THEN** aucun compte n'est créé et le formulaire est affiché de nouveau avec une alerte générique qui ne cite aucun domaine autorisé

#### Scenario: Sous-domaine
- **WHEN** la restriction est active avec le domaine « exemple.fr » et un visiteur soumet un `POST /sign_up` valide avec « alice@mail.exemple.fr »
- **THEN** aucun compte n'est créé

#### Scenario: Plusieurs domaines autorisés
- **WHEN** la restriction est active avec les domaines « exemple.fr » et « exemple.org » et un visiteur s'inscrit avec « bob@exemple.org »
- **THEN** le compte est créé

#### Scenario: Restriction inactive
- **WHEN** la restriction est inactive et un visiteur s'inscrit avec « alice@autre.org »
- **THEN** le compte est créé

#### Scenario: Liste vide
- **WHEN** la restriction est active sans aucun domaine, qu'au moins un compte existe et qu'un visiteur soumet un `POST /sign_up` valide
- **THEN** aucun compte n'est créé

### Requirement: Premier compte exempté de la restriction
L'application MUST laisser le tout premier compte s'inscrire quel que soit son domaine, même si la restriction est active, afin que l'application ait toujours un premier administrateur. Ce compte est administrateur selon la règle du premier compte.

#### Scenario: Première inscription avec restriction active
- **WHEN** la restriction est active avec le domaine « exemple.fr », aucun compte n'existe et un visiteur s'inscrit avec « alice@autre.org »
- **THEN** le compte est créé et il est administrateur

### Requirement: Comptes existants non affectés par la restriction
L'activation ou la modification de la restriction MUST ne supprimer, désactiver ni déconnecter aucun compte existant, quel que soit son domaine, et ne pas l'empêcher de se connecter.

#### Scenario: Compte hors liste après activation
- **WHEN** la restriction est activée avec une liste qui exclut le domaine d'un compte existant
- **THEN** ce compte garde sa session et peut se reconnecter via `/session/new`
