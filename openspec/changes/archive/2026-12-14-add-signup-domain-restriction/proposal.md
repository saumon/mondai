# Proposal

## Why

Aujourd'hui, toute personne ayant une adresse e-mail valide peut créer un compte sur Mondai. Pour un usage réservé à une organisation, l'administrateur doit pouvoir limiter les inscriptions à un ou plusieurs noms de domaine d'e-mail, sans intervenir sur le serveur.

## What Changes

- Ajouter une page d'accueil de l'administration à `/admin`, avec deux boutons : « Utilisateurs » (`/admin/users`) et « Réglages » (`/admin/settings`).
- Ajouter l'écran `/admin/settings`, réservé aux administrateurs, avec une section « Zone de danger » qui permet d'activer ou de désactiver la restriction d'inscription par nom de domaine et de gérer la liste des domaines autorisés.
- Quand la restriction est active, refuser l'inscription dont l'adresse e-mail n'a pas exactement un domaine autorisé (pas de sous-domaines), avec un message générique qui ne révèle pas la liste.
- Laisser le tout premier compte s'inscrire même si la restriction est active, pour ne jamais priver l'application de son premier administrateur.
- Ne pas toucher aux comptes existants : la restriction ne vise que les nouvelles inscriptions. L'administrateur peut activer la restriction avec une liste qui exclut son propre domaine ; une liste vide avec restriction active est un état valide, signalé dans l'écran.
- Faire pointer le lien « Administration » de `/space` vers `/admin` au lieu de `/admin/users`.
- Hors périmètre : sous-domaines ou jokers, suppression des comptes hors liste, vérification de la propriété de l'adresse e-mail, autres réglages.

## Capabilities

### New Capabilities

Aucune.

### Modified Capabilities
- `administration`: page d'accueil `/admin`, écran `/admin/settings` avec zone de danger, lien depuis `/space` vers `/admin`.
- `authentication`: restriction de l'inscription par nom de domaine d'e-mail.

## Impact

- Base de données : nouvelle table de réglages à ligne unique (restriction active, domaines autorisés).
- `config/routes.rb`, nouveaux contrôleurs `Admin` pour l'accueil et les réglages et leurs vues, modèle de réglages, `User` (validation à l'inscription), `app/views/spaces/show.html.erb`, traductions françaises, styles.
- Tests : modèle, intégration (accès, réglages, inscription refusée ou acceptée, premier compte, lien sur `/space`), fixtures.
