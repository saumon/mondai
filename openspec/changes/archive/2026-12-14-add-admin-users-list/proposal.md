# Proposal

## Why

Mondai est en production, mais personne ne peut voir qui s'y est inscrit sans ouvrir une console sur le serveur. L'application n'a aucune notion de rôle : il faut un administrateur, désigné sans configuration, et une première zone d'administration qui liste les comptes.

## What Changes

- Ajouter un rôle administrateur porté par chaque compte (non administrateur par défaut).
- Rendre administrateur le tout premier compte créé : à l'inscription, un compte devient administrateur si aucun autre compte n'existe encore.
- En production, rendre administrateur le compte existant le plus ancien (celui du propriétaire de l'application) au moment de la migration.
- Ajouter une zone d'administration à `/admin/users`, réservée aux administrateurs, qui liste tous les utilisateurs avec leur pseudo, leur adresse e-mail, leur date d'inscription, le nombre de problèmes signalés et leur statut d'administrateur.
- Répondre 404 à un utilisateur connecté non administrateur, sans révéler l'existence de la zone ; rediriger un visiteur non connecté vers la connexion.
- Afficher un lien « Administration » sur `/space`, pour les administrateurs uniquement. La navigation et la barre d'onglets ne changent pas.
- Hors périmètre : promouvoir ou rétrograder un compte, supprimer ou bannir un compte, pagination, accès aux problèmes d'un utilisateur depuis la liste.

## Capabilities

### New Capabilities
- `administration`: zone réservée aux administrateurs, son contrôle d'accès, son point d'entrée et la liste des utilisateurs.

### Modified Capabilities
- `authentication`: ajoute l'attribution du rôle administrateur au premier compte créé.

## Impact

- Base de données : nouvelle colonne `users.admin` et migration qui l'initialise pour le compte existant le plus ancien.
- `app/models/user.rb`, `app/controllers/sign_ups_controller.rb`, nouveau contrôleur `Admin::UsersController` et sa vue, `app/views/spaces/show.html.erb`, `config/routes.rb`, traductions françaises, styles.
- Tests : modèle, intégration (inscription, contrôle d'accès, liste, lien sur `/space`), fixtures.
- Données personnelles : l'adresse e-mail devient visible, mais uniquement pour l'administrateur.
