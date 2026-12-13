# Proposal

## Why

Mondai n'a aucune notion de compte : toutes les pages sont publiques. Pour proposer un jour des fonctionnalités propres à chaque personne, l'application doit d'abord permettre de créer un compte, de se connecter et de se déconnecter, avec le mécanisme d'authentification natif de Rails 8 plutôt qu'une solution tierce.

## What Changes

- Ajout de l'authentification native Rails (`bin/rails generate authentication`) : modèle `User` (e-mail + mot de passe haché), modèle `Session` en base, concern `Authentication`, connexion et déconnexion via `resource :session`.
- Suppression du mot de passe oublié que le générateur ajoute (`PasswordsController`, `PasswordsMailer`, vues, routes) : hors périmètre, il exigerait un envoi de mails non configuré en production.
- Ajout de l'inscription, que le générateur ne fournit pas : `resource :sign_up` (`GET /sign_up`, `POST /sign_up`), connexion automatique après création du compte.
- Ajout d'une page privée `GET /space`, accessible uniquement aux utilisateurs connectés. C'est la destination après inscription et après connexion.
- La page publique `/` redirige un utilisateur déjà connecté vers `/space` ; un visiteur y voit des liens « Se connecter » et « S'inscrire ».
- Toutes les URLs restent en anglais ; tous les textes affichés (vues, messages flash, validations) sont en français dans les fichiers de traduction.
- Limitation de débit sur la connexion et l'inscription.

## Capabilities

### New Capabilities
- `authentication`: inscription, connexion, déconnexion, session persistante et page privée réservée aux utilisateurs connectés.

### Modified Capabilities
- `home-page`: la page d'accueil à la racine reste publique pour les visiteurs, mais redirige un utilisateur connecté vers sa page privée et propose les liens d'inscription et de connexion.

## Impact

- Code : `User`, `Session`, `Current`, contrôleurs `SessionsController`, `SignUpsController`, `SpacesController`, `PagesController`, concern `Authentication`, `ApplicationController`, vues, `config/routes.rb`, `config/locales/fr.yml`.
- Base de données : tables `users` et `sessions` (deux migrations).
- Dépendances : gem `bcrypt`.
- Tests : fixtures `User`, tests de modèle, d'intégration et de système ; la suite doit rester verte (rubocop, brakeman).
- Déploiement : aucun changement de configuration ; les migrations s'exécutent au déploiement existant.
