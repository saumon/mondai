# Design

## Context

Voir proposal.md pour la motivation et specs/ pour les exigences. État actuel : aucune table de réglages ; l'inscription passe par `SignUpsController#create` puis `User.sign_up`, qui ouvre une transaction (SQLite, mode `IMMEDIATE`) et rend administrateur le compte créé si `none?`. La zone `/admin` hérite de `Admin::BaseController` (404 pour un non-administrateur). Il n'existe que `/admin/users`, sans page d'accueil.

```
GET /admin           --> Admin::HomeController#show       (boutons)
GET /admin/users     --> Admin::UsersController#index
GET /admin/settings  --> Admin::SettingsController#show   (zone de danger)
PATCH /admin/settings--> Admin::SettingsController#update

POST /sign_up --> User.sign_up
                    transaction
                      premier compte ? --> pas de contrôle de domaine
                      sinon Setting.signup_domain_allowed?(email)
```

## Goals / Non-Goals

**Goals:**
- Un réglage persistant, modifiable depuis l'interface, lu à chaque inscription.
- Une structure qui accueillera d'autres réglages sans nouvelle route.

**Non-Goals:**
- Sous-domaines ou jokers, vérification de l'adresse e-mail, nettoyage des comptes existants, historique des modifications.

## Decisions

- **Écran `/admin/settings`, ressource singulière.** `namespace :admin { root "home#show"; resources :users, only: :index; resource :settings, only: %i[show update] }`. Nom idiomatique Rails plutôt que `danger-zone` : un futur réglage s'ajoute sans nouvelle route ; l'avertissement « Zone de danger » est une section de la vue, pas une URL. Le lien de `/space` pointe vers `admin_root_path`.
- **Modèle `Setting` à ligne unique, en base.** Colonnes `signup_restricted` (booléen, défaut faux) et `allowed_domains` (texte, JSON via `serialize`/attribut `json`, défaut `[]`). Accès par `Setting.instance` (`first_or_create!`). Alternatives écartées : un fichier YAML ou une variable d'environnement, non modifiables depuis l'écran ; une table clé/valeur, plus générique qu'utile pour un seul réglage.
- **Normalisation et validation des domaines dans `Setting`.** Chaque domaine est nettoyé (espaces retirés, minuscules, `@` initial refusé), dédoublonné, puis validé par une expression simple de nom de domaine (au moins un point, étiquettes alphanumériques et tirets). Saisie par un champ texte, un domaine par ligne ou séparés par des virgules.
- **Contrôle au moment de l'inscription, dans `User.sign_up`.** Dans la transaction, après avoir établi `none?` : si ce n'est pas le premier compte et que la restriction est active, le domaine de l'e-mail (après la dernière `@`, en minuscules) doit être égal à un domaine autorisé, sinon une erreur est ajoutée sur `email_address` avec un message générique. La comparaison est exacte (pas de sous-domaines). Mettre le contrôle ici, et non dans un `validates` du modèle, évite qu'il s'applique aux fixtures et à la console, et garde l'exemption du premier compte au même endroit que la règle du premier administrateur. Alternative écartée : filtre dans le contrôleur, qui dupliquerait la décision « premier compte » hors de la transaction.
- **Pas de garde sur le domaine de l'administrateur.** Les comptes existants ne sont pas réévalués : se reconnecter ne passe pas par `User.sign_up`. L'écran affiche un avertissement quand la liste est vide et la restriction active (« aucune nouvelle inscription possible »).
- **Message de refus générique.** Une seule clé de traduction, sans énumérer les domaines, pour ne pas révéler la politique à un visiteur.
- **Confirmation de la zone de danger.** L'activation passe par un bouton d'enregistrement distinct, en style « danger », dans la section de la vue ; aucune confirmation JavaScript supplémentaire.

## Risks / Trade-offs

- [L'administrateur se trompe de liste et ferme les inscriptions] → réversible depuis l'écran ; l'avertissement de liste vide limite l'erreur ; son compte n'est pas affecté.
- [Domaines à casse ou espaces inattendus] → normalisation à l'enregistrement et à la comparaison.
- [Plusieurs lignes `Setting` créées par concurrence] → `Setting.instance` lit la première ligne ; une contrainte unique sur une colonne constante n'est pas nécessaire ici (un seul administrateur modifie, écritures sérialisées par SQLite).
- [Message générique frustrant pour un visiteur légitime] → accepté ; la liste n'est pas publique.

## Migration Plan

1. Déployer : la migration crée la table `settings` ; sans ligne, `Setting.instance` la crée avec la restriction inactive. Comportement inchangé tant que l'administrateur n'active rien.
2. Retour arrière : `bin/kamal rollback` ; la table reste sans effet.
