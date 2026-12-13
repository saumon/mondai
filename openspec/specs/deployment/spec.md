# deployment Specification

## Purpose

Définit comment Mondai est empaqueté pour la production et déployé sur un serveur unique, en garantissant que ses données SQLite survivent aux déploiements.

## Requirements

### Requirement: Image de production
Le projet SHALL pouvoir produire une image de conteneur de production autonome qui démarre l'application sans dépendance installée sur l'hôte.

#### Scenario: Construction de l'image
- **WHEN** l'image de production est construite depuis le dépôt
- **THEN** la construction réussit et l'image démarre un serveur web qui répond au point de contrôle de santé

### Requirement: Persistance des données entre déploiements
Les bases de données SQLite et les fichiers téléversés MUST être stockés sur un volume persistant du serveur, hors de l'image, afin de survivre à un redéploiement.

#### Scenario: Redéploiement
- **WHEN** une nouvelle version de l'application est déployée sur le serveur
- **THEN** les données enregistrées avant le déploiement sont toujours présentes

### Requirement: Déploiement sur un serveur unique
Le projet SHALL fournir une configuration de déploiement par SSH vers un serveur unique, sans secret écrit en clair dans le dépôt.

#### Scenario: Secrets de déploiement
- **WHEN** la configuration de déploiement est versionnée
- **THEN** elle ne contient aucune clé ni aucun mot de passe en clair, seulement des références à des secrets fournis au moment du déploiement
