# Design

## Context

Voir proposal.md pour la motivation et specs/ pour les exigences. État actuel : la table `users` n'a aucune notion de rôle (`email_address`, `password_digest`, `pseudo`). L'accès est géré par le concern `Authentication` : tout contrôleur exige une session, sauf exceptions déclarées par `allow_unauthenticated_access`. La base est SQLite, sur un serveur unique ; l'adaptateur SQLite de Rails 8.1 ouvre ses transactions en mode `IMMEDIATE` (verrou d'écriture pris dès le `BEGIN`). La production contient déjà des comptes ; le compte d'`id` 1 est celui du propriétaire.

```
POST /sign_up --> SignUpsController#create
                    transaction (BEGIN IMMEDIATE)
                      admin = User.none?
                      User.create(..., admin:)
                  --> start_new_session_for

GET /admin/users --> Admin::BaseController  (require_authentication, puis require_admin -> 404)
                 --> Admin::UsersController#index
```

## Goals / Non-Goals

**Goals:**
- Un rôle administrateur stocké, attribué automatiquement et une seule fois, sans configuration ni secret.
- Une base de zone d'administration (espace de noms, garde d'accès) réutilisable par de futures pages.

**Non-Goals:**
- Gestion des rôles depuis l'interface, plusieurs niveaux de rôles, journal d'audit.

## Decisions

- **Booléen `users.admin` (`null: false, default: false`) plutôt qu'un enum `role`.** Un seul rôle est nécessaire ; un booléen est le plus simple à lire et à tester. Passer à un enum le jour où un rôle intermédiaire apparaît est une migration triviale. Alternative écartée : déduire l'administrateur du plus petit `id`. Il n'y a pas de migration, mais si ce compte disparaissait, le suivant deviendrait administrateur à son insu, et l'approche ne permet aucune évolution.
- **Attribution dans `SignUpsController#create`, dans une transaction.** `User.transaction { @user.admin = User.none?; @user.save }`. Le mode `IMMEDIATE` sérialise deux inscriptions simultanées : la seconde attend le verrou et voit le premier compte. Une méthode de classe sur `User` (par ex. `User.sign_up(params)`) peut porter cette logique pour la tester au niveau modèle. Alternative écartée : un `before_create` sur le modèle. Il s'appliquerait aussi aux fixtures et aux comptes créés en console, ce qui rendrait le rôle implicite partout.
- **`admin` absent des paramètres autorisés.** `params.expect` de l'inscription reste limité à pseudo, e-mail et mots de passe : un paramètre `user[admin]` est ignoré.
- **Migration avec backfill.** La migration ajoute la colonne, puis exécute `UPDATE users SET admin = 1 WHERE id = (SELECT MIN(id) FROM users)`. C'est la même règle que le code, et le déploiement ne demande aucune étape manuelle. SQL brut pour ne pas dépendre de la classe `User` dans la migration. Le `down` supprime la colonne.
- **Espace de noms `admin` et `Admin::BaseController`.** `namespace :admin { resources :users, only: :index }`. Le contrôleur de base ajoute `before_action :require_admin`, qui lève `ActionController::RoutingError` (rendu 404 par Rails) quand `Current.user` n'est pas administrateur. `require_authentication` s'exécute avant : un visiteur non connecté est redirigé vers la connexion comme ailleurs. Alternative écartée : un 403 ou une redirection avec message, qui révèlent l'existence de la zone.
- **Requête de la liste.** `User.left_joins(:problems).select("users.*, COUNT(problems.id) AS problems_count").group("users.id").order(:created_at, :id)` : une seule requête, sans N+1. Les problèmes anonymes sont comptés comme les autres, et seul ce nombre est affiché.
- **Vue.** Un tableau HTML sémantique (`<table>`, `<th scope="col">`), dans le style existant (`page`, `ink_heading`). Sur un écran étroit (≤ 45rem, le point de rupture du projet), chaque ligne devient une carte : pseudo et badge sur la première ligne, adresse e-mail coupée si besoin, puis date et nombre de problèmes précédés de leur libellé (attribut `data-label` repris des en-têtes, qui restent lisibles par les lecteurs d'écran). Aucun défilement horizontal. Alternative écartée : faire défiler le tableau horizontalement, ce qui masque l'e-mail et le rôle sur mobile. Date affichée avec `l(user.created_at.to_date, format: :long)`. Statut admin affiché en texte (« Administrateur ») et pas seulement par une couleur. Textes dans `config/locales/fr.yml` sous `admin.users.index`.
- **Lien sur `/space`.** Rendu conditionnel `if Current.user.admin?` dans `spaces/show.html.erb`, sous l'identité. Aucun changement de `_navigation` ni `_tabbar`.
- **Fixtures.** `users(:one)` devient administrateur (`admin: true`), les autres non, pour refléter la règle. Les tests d'inscription « premier compte » partent d'une table vidée (`User.delete_all` et dépendances) dans le test lui-même.

## Risks / Trade-offs

- [Le compte d'`id` minimal en production n'est pas celui du propriétaire] → confirmé par l'utilisateur. Vérification après déploiement : le propriétaire voit le lien « Administration » sur `/space`.
- [Fuite d'adresses e-mail si la garde est contournée] → la garde est dans un contrôleur de base dont héritent toutes les pages admin, et des tests d'intégration vérifient le 404 sans contenu pour un non-administrateur et la redirection pour un visiteur.
- [Plus aucun administrateur si le compte administrateur est supprimé] → aucune suppression de compte n'existe aujourd'hui. Le jour où elle arrivera, elle devra traiter ce cas.
- [Le premier visiteur d'une nouvelle instance vide devient administrateur] → c'est le comportement voulu. Sur une instance publique fraîchement déployée, le propriétaire doit s'inscrire en premier.

## Migration Plan

1. Déployer : la migration ajoute `users.admin` et rend administrateur le compte d'`id` minimal.
2. Vérifier en production que le propriétaire voit « Administration » sur `/space` et que `/admin/users` liste les comptes.
3. Retour arrière : `bin/kamal rollback` vers la version précédente ; la colonne reste en base mais n'est pas lue, ce qui est sans effet.
