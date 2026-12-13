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

### Requirement: Accès public par domaine HTTPS
En production, l'application SHALL être servie en HTTP sur le port 80 du serveur, derrière un reverse proxy externe qui termine le TLS, et SHALL n'être accessible publiquement que par le domaine `mondai.saumon.cc` en HTTPS.

#### Scenario: Accès par le domaine
- **WHEN** un navigateur ouvre `https://mondai.saumon.cc`
- **THEN** la page d'accueil de l'application s'affiche

#### Scenario: Accès direct par l'adresse du serveur
- **WHEN** une requête HTTP vise l'adresse IP du serveur sans le nom de domaine de l'application
- **THEN** l'application ne répond pas avec son contenu

### Requirement: Contrôle de santé sans redirection
Le point de contrôle de santé `/up` MUST répondre 200 en HTTP simple sur le port 80, sans redirection vers HTTPS, afin que le déploiement puisse valider un nouveau conteneur.

#### Scenario: Contrôle interne du déploiement
- **WHEN** le déploiement interroge `/up` en HTTP sur le nouveau conteneur
- **THEN** la réponse est 200 et non une redirection

### Requirement: Liens absolus sur le domaine public
Les liens absolus générés par l'application, notamment dans les mails, SHALL utiliser le protocole HTTPS et le domaine public de production.

#### Scenario: Lien dans un mail
- **WHEN** l'application génère un lien absolu dans un mail en production
- **THEN** le lien commence par `https://mondai.saumon.cc`

### Requirement: Déploiement vérifié
Un déploiement en production SHALL être confirmé explicitement par l'utilisateur avant de démarrer, puis vérifié : le domaine public répond 200 sur `/up` et la version en service est celle du commit déployé.

#### Scenario: Déploiement réussi
- **WHEN** l'utilisateur confirme et que le déploiement se termine sans erreur
- **THEN** `https://mondai.saumon.cc/up` répond 200 et la version en production est le commit déployé

#### Scenario: Déploiement refusé
- **WHEN** l'utilisateur refuse la confirmation
- **THEN** aucune commande de déploiement n'est exécutée

#### Scenario: Échec avant la bascule
- **WHEN** le nouveau conteneur ne répond pas au contrôle de santé
- **THEN** la version précédente reste en service et aucun retour arrière n'est nécessaire
