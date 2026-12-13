# Design

## Context

Voir `proposal.md` pour la motivation. La table `users` (`email_address`, `password_digest`) et la table `sessions` (clé étrangère vers `users`) existent déjà **en production** : elles y ont été créées par le dernier déploiement. Les migrations s'appliquent au démarrage du conteneur (`bin/rails db:prepare`). La base est SQLite. L'e-mail est normalisé (minuscules, espaces retirés), validé en unicité et protégé par un index unique.

## Goals / Non-Goals

**Goals:**
- Un pseudo obligatoire et unique, garanti par la validation **et** par la base.
- Un déploiement qui ne plante pas sur la colonne obligatoire.

**Non-Goals:**
- Modification du pseudo après l'inscription, page de profil.
- Connexion par pseudo : elle reste par e-mail.
- Accents ou autres caractères Unicode dans les pseudos.
- Conservation des comptes de production existants.

## Decisions

### 1. Colonne obligatoire d'emblée, production vidée par la migration
`users.pseudo` est `NOT NULL` dès la création de la colonne. L'utilisateur a autorisé la destruction de toutes les données de production de l'application : la migration vide donc `sessions` puis `users` (dans cet ordre, à cause de la clé étrangère) avant d'ajouter la colonne et son index. Elle n'utilise que du SQL (`execute "DELETE FROM ..."`), pas les modèles, pour ne dépendre d'aucun code applicatif. Les tables Solid (cache, file de tâches, câble) ne sont pas touchées.

Cette suppression est exceptionnelle : elle est justifiée par l'absence de comptes réels et par l'autorisation explicite de l'utilisateur, et le commentaire de la migration le dit. La migration est irréversible pour les données : son `down` retire l'index et la colonne, sans restaurer les comptes supprimés.

*Alternatives :* génération de pseudos provisoires pour les comptes existants (code de migration inutile sans comptes réels) ; colonne nullable (contredit « obligatoire », et laisse des comptes sans pseudo) ; vidage manuel avant déploiement (le skill de déploiement interdit `app exec`, et l'opération sortirait du dépôt).

### 2. Unicité insensible à la casse, casse d'origine conservée
Le pseudo est stocké tel que saisi (« Alice » reste « Alice »), après retrait des espaces (`normalizes :pseudo, with: ->(p) { p.strip }`). L'unicité est vérifiée de deux façons :
- côté modèle, `validates :pseudo, uniqueness: { case_sensitive: false }`, pour le message d'erreur explicite ;
- côté base, un index unique sur l'expression `lower(pseudo)`, garde-fou contre deux inscriptions simultanées. Les accents étant interdits, le `lower()` de SQLite (limité à l'ASCII) suffit.

*Alternative :* stocker le pseudo en minuscules (plus simple, mais l'utilisateur perdrait sa casse) ; colonne avec collation `NOCASE` (moins lisible dans le schéma).

### 3. Format
`validates :pseudo, presence: true, length: { in: 3..20 }, format: { with: /\A[A-Za-z0-9_-]+\z/ }`. Les ancres `\A` et `\z` (et non `^` et `$`) empêchent un retour à la ligne de se glisser dans le pseudo.

### 4. Formulaire, paramètres et affichage
`SignUpsController` ajoute `:pseudo` aux paramètres autorisés. Le champ « Pseudo » est placé avant l'adresse e-mail dans `sign_ups/show`, avec `autocomplete: "nickname"`, `minlength` et `maxlength`. `/space` affiche « Connecté en tant que <pseudo> » et n'affiche plus l'e-mail.

### 5. Textes
`fr.yml` reçoit : le libellé d'attribut « Pseudo », le message d'unicité « est déjà pris », le message de format (« ne peut contenir que des lettres sans accent, des chiffres, _ et - ») et la nouvelle phrase de `spaces.show`. Les messages de présence et de longueur viennent de `rails-i18n`.

### 6. Tests
Fixtures `users.yml` avec un pseudo par utilisateur ; tests de modèle (format, longueur, espaces, unicité et casse) ; tests d'intégration de l'inscription et de `/space` ; test système du parcours avec le champ « Pseudo ». Un test de migration n'est pas ajouté : la migration est exécutée par `bin/rails db:migrate` et vérifiée par `db/schema.rb`.

## Risks / Trade-offs

- [Perte irréversible des comptes de production] → autorisée explicitement ; limitée aux tables `users` et `sessions` ; documentée dans la migration et dans la proposition.
- [Un compte créé entre cette décision et le déploiement sera aussi supprimé] → même autorisation ; le déploiement est lancé juste après la validation.
- [SQLite refuse d'ajouter une colonne `NOT NULL` sans valeur par défaut avec un `ALTER TABLE` simple] → Rails recopie alors la table ; la tâche de migration vérifie le résultat avec `bin/rails db:migrate` sur une base contenant des lignes puis sur une base vide.
- [Un pseudo restreint à l'ASCII exclut « Élodie »] → choix assumé pour une première version ; élargir plus tard demandera de normaliser les caractères.
- [Index sur expression `lower(pseudo)`] → `db/schema.rb` le consigne ; à vérifier qu'il se recharge avec `db:schema:load` (utilisé par les tests).
