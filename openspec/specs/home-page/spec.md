# home-page Specification

## Purpose

Fournit la page servie à la racine du site Mondai : le point d'entrée des visiteurs, qui prouve aussi que l'application est en ligne.

## Requirements

### Requirement: Page d'accueil à la racine
L'application SHALL répondre à une requête sur la racine du site (`/`) par une page d'accueil en français, sans exiger d'authentification. Cette page propose aux visiteurs de se connecter ou de s'inscrire. Un utilisateur déjà connecté MUST être redirigé vers `/problems` au lieu de la voir.

#### Scenario: Visite de la racine
- **WHEN** un visiteur non authentifié demande `/`
- **THEN** l'application répond avec le statut 200 et une page HTML en français portant le nom « Mondai »

#### Scenario: Liens d'accès au compte
- **WHEN** un visiteur non authentifié demande `/`
- **THEN** la page contient un lien « Se connecter » vers `/session/new` et un lien « S'inscrire » vers `/sign_up`

#### Scenario: Visite de la racine par un utilisateur connecté
- **WHEN** un utilisateur connecté demande `/`
- **THEN** l'application le redirige vers `/problems`

### Requirement: Point de contrôle de santé
L'application SHALL exposer un point de contrôle de santé qui indique si elle a démarré correctement, pour le proxy de déploiement et la supervision.

#### Scenario: Application démarrée
- **WHEN** le point de contrôle de santé `/up` est appelé alors que l'application a démarré sans erreur
- **THEN** il répond avec le statut 200

#### Scenario: Application en erreur au démarrage
- **WHEN** le point de contrôle de santé `/up` est appelé alors que l'application a levé une exception au démarrage
- **THEN** il répond avec le statut 500
