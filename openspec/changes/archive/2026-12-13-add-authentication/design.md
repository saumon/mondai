# Design

## Context

Voir `proposal.md` pour la motivation. État actuel : application Rails 8.1 sans modèle ni authentification, une seule page publique (`PagesController#home`), SQLite persistant en production (volume Kamal `mondai_storage`), migrations appliquées au démarrage par `db:prepare`. La spec `localization` impose des textes en français via `t(...)`, avec échec des tests si une clé manque ; la spec `home-page` impose une racine publique.

Le générateur `bin/rails generate authentication` fournit `User`, `Session`, `Current`, le concern `Authentication` (qui impose `require_authentication` à tout contrôleur) et `SessionsController`. Il ne fournit pas l'inscription, et ses vues, messages et mails sont en anglais et en dur.

## Goals / Non-Goals

**Goals:**
- Utiliser le mécanisme natif de Rails, sans gem d'authentification tierce (seule `bcrypt`, ajoutée par le générateur).
- Respecter les conventions de routes Rails, avec des URLs en anglais.
- Garder la suite de tests et `bin/ci` verts, avec des tests pour chaque scénario des specs.

**Non-Goals:**
- Mot de passe oublié, confirmation d'adresse e-mail, changement de mot de passe ou d'adresse, suppression de compte : hors périmètre.
- Rôles, autorisations, administration.
- Configuration d'un serveur SMTP.
- Gestion des appareils connectés (liste ou révocation des `Session`).

## Decisions

### 1. Générateur natif, puis retrait du mot de passe oublié
On lance `bin/rails generate authentication`, puis on supprime `PasswordsController`, `PasswordsMailer`, leurs vues, la route `resources :passwords`, les tests et la prévisualisation de mailer générés, ainsi que le lien « mot de passe oublié » de la vue de connexion.
*Alternatives :* écrire l'authentification à la main (plus de code à maintenir, s'écarte du standard) ; garder le mot de passe oublié (exige un SMTP de production, non configuré).

### 2. Routes
```ruby
resource :session                  # GET /session/new, POST /session, DELETE /session
resource :sign_up, only: %i[show create]   # GET /sign_up, POST /sign_up
resource :space, only: :show       # GET /space
root "pages#home"
```
Les ressources singulières sont routées vers des contrôleurs au pluriel : `SessionsController`, `SignUpsController`, `SpacesController`. L'inscription suit le guide officiel Rails 8.1 (« Sign Up and Settings »). Le formulaire d'inscription fournit explicitement `url: sign_up_path`, sinon `form_with` posterait vers `/users`.
*Alternatives :* `/register` ou `resources :users, only: %i[new create]` (écartés : le standard documenté est `sign_up`) ; `/login` et `/logout` (écartés : `session` est le standard du générateur).

### 3. Inscription
`SignUpsController#show` instancie un `User`. `#create` enregistre l'utilisateur ; en cas de succès il appelle `start_new_session_for(user)` (fourni par le concern) puis redirige vers `space_path` ; en cas d'échec il réaffiche `show` avec le statut 422. Les paramètres passent par `params.expect(user: [...])`. Le contrôleur autorise l'accès non authentifié (`allow_unauthenticated_access`).

### 4. Modèle `User`
`has_secure_password`, `normalizes :email_address` (minuscules, espaces retirés), `validates :email_address` (présence, format `URI::MailTo::EMAIL_REGEXP`, unicité), `validates :password, length: { minimum: 12 }` (appliqué uniquement quand un mot de passe est défini) et confirmation. L'index unique en base reste le garde-fou contre une course entre deux inscriptions.

L'unicité est révélée explicitement (« adresse déjà utilisée ») : choix assumé pour la clarté, au prix d'une énumération possible des comptes ; atténuée par la limitation de débit.

### 5. Redirections après authentification
`after_authentication_url` du concern renvoie vers `session.delete(:return_to_after_authenticating) || space_url` : retour à la page demandée, sinon `/space`. `SessionsController#destroy` redirige vers `root_path`. `PagesController#home` autorise l'accès non authentifié et redirige vers `space_path` si `authenticated?` (méthode du concern, à rendre disponible au contrôleur ; c'est le cas via `resume_session`/`authenticated?` selon la version générée — à vérifier à l'implémentation).

### 6. Limitation de débit
Le générateur place `rate_limit to: 10, within: 3.minutes, only: :create` sur `SessionsController`. On applique la même limite à `SignUpsController#create`, avec un message en français. Le magasin de limitation est `solid_cache` en production ; en test, le cache est `null_store`, donc les tests de limitation activent un magasin mémoire.

### 7. Textes en français
Toutes les vues générées sont réécrites avec `t(".clé")` et les messages flash du générateur (« Try another email address or password. », etc.) sont remplacés par des clés. Les libellés d'attributs (`activerecord.attributes.user.*`) et messages de validation spécifiques sont ajoutés à `fr.yml`. La suite `localization` garantit l'absence de clé manquante.

### 8. Interface
Pas de refonte graphique : on reprend le style existant (`base.css`, `home.css`) et on ajoute un petit fichier de styles pour les formulaires et la page privée. La page d'accueil publique reçoit deux liens ; `/space` affiche l'e-mail et un bouton « Se déconnecter » (`button_to ... method: :delete`).

### 9. Tests
Fixtures `users.yml` avec `password_digest` généré par `BCrypt::Password.create` (via ERB). Tests de modèle (validations, normalisation), d'intégration (inscription, connexion, déconnexion, accès à `/space`, redirection de `/`, limitation) et un test système du parcours complet. Le test existant de la page d'accueil reste valide pour un visiteur.

## Risks / Trade-offs

- [Énumération des comptes via le message « adresse déjà utilisée »] → choix produit explicite ; la limitation de débit réduit l'abus.
- [`require_authentication` global : un oubli de `allow_unauthenticated_access` rend une page inaccessible] → tests d'intégration sur `/`, `/sign_up`, `/session/new` et `/up` pour un visiteur.
- [Le point de contrôle de santé `/up` hérite d'un contrôleur Rails interne] → non concerné par le concern ; vérifié par le test existant.
- [Cache `null_store` en test neutralise `rate_limit`] → magasin mémoire local dans les tests de limitation.
- [SQLite en production : écritures de sessions à chaque connexion] → volume faible, acceptable pour le trafic actuel.
- [Migrations appliquées au démarrage du conteneur] → réversibles et additives (nouvelles tables seulement) ; pas de rupture pour l'existant.
