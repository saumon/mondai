# Proposal

## Why

Un compte Mondai n'est identifié que par son adresse e-mail, une donnée privée qu'on ne souhaite pas afficher. Chaque utilisateur doit pouvoir être désigné par un pseudo public, choisi à l'inscription et unique.

## What Changes

- Le formulaire d'inscription (`/sign_up`) demande un pseudo, obligatoire.
- Le pseudo est unique, sans tenir compte de la casse ni des espaces autour, et le refus d'un pseudo déjà pris est signalé explicitement.
- Le pseudo contient de 3 à 20 caractères : lettres sans accent, chiffres, `_` et `-`, sans espace.
- La page privée `/space` affiche le pseudo à la place de l'adresse e-mail.
- Nouvelle colonne `pseudo`, obligatoire et indexée de façon unique, sur la table `users`.
- **BREAKING** : la migration supprime tous les comptes et toutes les sessions existants avant d'ajouter la colonne obligatoire. Les données de production sont jetables : cette suppression a été autorisée explicitement. Les tables de cache, de file de tâches et de câble de Solid ne sont pas touchées.
- La connexion reste par adresse e-mail et mot de passe. Modifier son pseudo après l'inscription est hors périmètre.

## Capabilities

### New Capabilities

Aucune.

### Modified Capabilities
- `authentication`: l'inscription exige un pseudo valide et unique ; la page privée affiche le pseudo.

## Impact

- Code : modèle `User`, `SignUpsController` (paramètres autorisés), vues `sign_ups/show` et `spaces/show`, `config/locales/fr.yml`.
- Base de données : une migration qui vide `sessions` puis `users`, ajoute `users.pseudo` (`NOT NULL`) et son index unique ; `db/schema.rb` mis à jour.
- Production : tous les comptes et sessions existants sont perdus au déploiement, et toutes les personnes connectées sont déconnectées.
- Tests : fixtures `users.yml`, tests de modèle, d'intégration et de système, qui doivent fournir un pseudo.
- README : aucune section ne change, sauf si la migration destructive doit y être mentionnée (à décider à l'implémentation).
