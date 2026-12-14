# Spec Delta

## ADDED Requirements

### Requirement: Page d'accueil de l'administration
La page `/admin` SHALL être réservée aux administrateurs, avec les mêmes règles d'accès que le reste de la zone, et MUST afficher deux boutons : « Utilisateurs » vers `/admin/users` et « Réglages » vers `/admin/settings`.

#### Scenario: Administrateur
- **WHEN** un administrateur connecté demande `/admin`
- **THEN** l'application répond avec le statut 200 et la page contient un lien « Utilisateurs » vers `/admin/users` et un lien « Réglages » vers `/admin/settings`

#### Scenario: Utilisateur non administrateur
- **WHEN** un utilisateur connecté non administrateur demande `/admin`
- **THEN** l'application répond avec le statut 404

#### Scenario: Visiteur non connecté
- **WHEN** un visiteur non connecté demande `/admin`
- **THEN** l'application le redirige vers `/session/new`

### Requirement: Écran des réglages
La page `/admin/settings` SHALL être réservée aux administrateurs (404 pour un utilisateur connecté non administrateur, redirection vers la connexion pour un visiteur) et MUST afficher une section « Zone de danger » qui contient la restriction d'inscription par nom de domaine. Tout texte affiché MUST être en français et provenir des fichiers de traduction.

#### Scenario: Administrateur
- **WHEN** un administrateur connecté demande `/admin/settings`
- **THEN** l'application répond avec le statut 200 et la page affiche la section « Zone de danger » avec l'état courant de la restriction et la liste des domaines autorisés

#### Scenario: Utilisateur non administrateur
- **WHEN** un utilisateur connecté non administrateur demande `/admin/settings` ou tente de la modifier
- **THEN** l'application répond avec le statut 404 et aucun réglage n'est modifié

#### Scenario: Visiteur non connecté
- **WHEN** un visiteur non connecté demande `/admin/settings`
- **THEN** l'application le redirige vers `/session/new`

### Requirement: Gestion de la restriction d'inscription
Depuis `/admin/settings`, un administrateur SHALL pouvoir activer ou désactiver la restriction d'inscription par nom de domaine et modifier la liste des domaines autorisés. Les domaines MUST être normalisés (espaces retirés, minuscules, sans doublon) et validés comme des noms de domaine. Aucune garde ne lie la liste au domaine de l'administrateur : celui-ci peut activer la restriction avec une liste qui exclut son propre domaine ou avec une liste vide.

#### Scenario: Activer avec des domaines
- **WHEN** un administrateur active la restriction avec les domaines « Exemple.fr » et « exemple.org »
- **THEN** la restriction est active et la liste enregistrée est « exemple.fr » et « exemple.org »

#### Scenario: Domaine invalide
- **WHEN** un administrateur enregistre un domaine mal formé, par exemple « exemple » ou « @exemple.fr »
- **THEN** l'application refuse l'enregistrement, affiche une erreur en français et ne modifie aucun réglage

#### Scenario: Liste excluant l'administrateur
- **WHEN** un administrateur dont l'adresse est en « exemple.fr » active la restriction avec le seul domaine « autre.org »
- **THEN** la restriction est active, son compte reste connecté et utilisable

#### Scenario: Liste vide avec restriction active
- **WHEN** un administrateur active la restriction sans aucun domaine
- **THEN** la restriction est active et l'écran indique qu'aucune nouvelle inscription n'est possible

#### Scenario: Désactiver
- **WHEN** un administrateur désactive la restriction
- **THEN** les inscriptions sont de nouveau ouvertes à tout domaine, et la liste des domaines est conservée

## MODIFIED Requirements

### Requirement: Accès à l'administration depuis l'espace personnel
La page `/space` SHALL afficher un lien « Administration » vers `/admin` aux administrateurs, et MUST ne pas l'afficher aux autres utilisateurs. La navigation principale et la barre d'onglets ne comportent pas ce lien.

#### Scenario: Administrateur sur son espace
- **WHEN** un administrateur connecté demande `/space`
- **THEN** la page contient un lien « Administration » vers `/admin`

#### Scenario: Utilisateur non administrateur sur son espace
- **WHEN** un utilisateur connecté non administrateur demande `/space`
- **THEN** la page ne contient aucun lien vers `/admin`
