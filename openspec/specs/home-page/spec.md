# home-page Specification

## Purpose

Fournit la page servie à la racine du site Mondai : le point d'entrée des visiteurs, qui prouve aussi que l'application est en ligne.

## Requirements

### Requirement: Page d'accueil à la racine
L'application SHALL répondre à une requête sur la racine du site (`/`) par une page d'accueil en français, sans exiger d'authentification.

#### Scenario: Visite de la racine
- **WHEN** un visiteur non authentifié demande `/`
- **THEN** l'application répond avec le statut 200 et une page HTML en français portant le nom « Mondai »

### Requirement: Point de contrôle de santé
L'application SHALL exposer un point de contrôle de santé qui indique si elle a démarré correctement, pour le proxy de déploiement et la supervision.

#### Scenario: Application démarrée
- **WHEN** le point de contrôle de santé `/up` est appelé alors que l'application a démarré sans erreur
- **THEN** il répond avec le statut 200

#### Scenario: Application en erreur au démarrage
- **WHEN** le point de contrôle de santé `/up` est appelé alors que l'application a levé une exception au démarrage
- **THEN** il répond avec le statut 500
