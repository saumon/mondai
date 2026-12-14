# administration Specification

## Purpose

Offre aux administrateurs de Mondai une zone réservée pour superviser l'application, en commençant par la liste des utilisateurs inscrits.

## Requirements

### Requirement: Zone réservée aux administrateurs
L'application SHALL servir les pages sous `/admin` uniquement aux utilisateurs connectés administrateurs. Un utilisateur connecté non administrateur MUST recevoir une réponse 404 qui ne révèle pas l'existence de la zone. Un visiteur non connecté MUST être redirigé vers le formulaire de connexion.

#### Scenario: Administrateur
- **WHEN** un administrateur connecté demande `/admin/users`
- **THEN** l'application répond avec le statut 200

#### Scenario: Utilisateur non administrateur
- **WHEN** un utilisateur connecté non administrateur demande `/admin/users`
- **THEN** l'application répond avec le statut 404 et n'affiche ni la liste, ni aucun pseudo ou adresse e-mail d'un autre compte

#### Scenario: Visiteur non connecté
- **WHEN** un visiteur non connecté demande `/admin/users`
- **THEN** l'application le redirige vers `/session/new` sans afficher le contenu de la page

### Requirement: Liste des utilisateurs
La page `/admin/users` SHALL lister tous les comptes, du plus ancien au plus récent. Pour chaque compte, elle MUST afficher le pseudo, l'adresse e-mail, la date d'inscription, le nombre de problèmes signalés et s'il est administrateur.

#### Scenario: Contenu de la liste
- **WHEN** un administrateur demande `/admin/users`
- **THEN** chaque compte apparaît une fois, avec son pseudo, son adresse e-mail, sa date d'inscription, son nombre de problèmes signalés et une mention indiquant s'il est administrateur

#### Scenario: Ordre
- **WHEN** un administrateur demande `/admin/users`
- **THEN** les comptes sont affichés du plus anciennement inscrit au plus récemment inscrit

#### Scenario: Problèmes anonymes comptés
- **WHEN** un utilisateur a signalé des problèmes anonymes et nominatifs
- **THEN** son nombre de problèmes signalés les compte tous

### Requirement: Anonymat préservé dans la zone d'administration
La liste des utilisateurs MUST ne permettre ni d'afficher ni d'atteindre les problèmes signalés par un compte donné. Elle n'affiche que leur nombre.

#### Scenario: Aucun lien vers les problèmes d'un compte
- **WHEN** un administrateur consulte `/admin/users`
- **THEN** la page ne contient aucun titre de problème ni aucun lien vers un problème

### Requirement: Accès à l'administration depuis l'espace personnel
La page `/space` SHALL afficher un lien « Administration » vers `/admin/users` aux administrateurs, et MUST ne pas l'afficher aux autres utilisateurs. La navigation principale et la barre d'onglets ne comportent pas ce lien.

#### Scenario: Administrateur sur son espace
- **WHEN** un administrateur connecté demande `/space`
- **THEN** la page contient un lien « Administration » vers `/admin/users`

#### Scenario: Utilisateur non administrateur sur son espace
- **WHEN** un utilisateur connecté non administrateur demande `/space`
- **THEN** la page ne contient aucun lien vers `/admin/users`

### Requirement: Interface d'administration en français
Les URLs de la zone d'administration SHALL être en anglais (`/admin/users`). Tout texte affiché par ces pages MUST être en français et provenir des fichiers de traduction.

#### Scenario: Libellés en français
- **WHEN** un administrateur consulte `/admin/users`
- **THEN** le titre et les en-têtes de colonnes sont en français et proviennent des fichiers de traduction
