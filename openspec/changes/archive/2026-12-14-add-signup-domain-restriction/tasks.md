# Tasks

## 1. Réglage et règle d'inscription

- [x] 1.1 Créer la migration de la table `settings` (`signup_restricted` booléen faux par défaut, `allowed_domains` texte JSON `[]`) et le modèle `Setting.instance` ; vérifier avec `bin/rails db:migrate`, `db:rollback` puis `db:migrate`, et que `db/schema.rb` est à jour
- [x] 1.2 Normaliser et valider les domaines dans `Setting` (minuscules, espaces retirés, sans doublon, format de domaine) ; vérifier par des tests modèle : `Exemple.fr` devient `exemple.fr`, doublons fusionnés, `exemple` et `@exemple.fr` refusés
- [x] 1.3 Appliquer la restriction dans `User.sign_up` : comparaison exacte du domaine, exemption du premier compte, message générique en français sans liste ; vérifier par des tests modèle et d'intégration : domaine autorisé, non autorisé, sous-domaine refusé, plusieurs domaines, restriction inactive, liste vide, première inscription avec restriction active (administrateur), compte existant hors liste qui peut se reconnecter

## 2. Zone d'administration

- [x] 2.1 Ajouter `admin_root` (`Admin::HomeController#show`) avec deux boutons « Utilisateurs » et « Réglages », textes en français dans `config/locales/fr.yml` et styles dans l'identité existante ; vérifier par des tests d'intégration : administrateur 200 avec les deux liens, non-administrateur 404, visiteur redirigé vers `/session/new`
- [x] 2.2 Faire pointer le lien « Administration » de `/space` vers `/admin` et mettre à jour les tests existants ; vérifier que les tests de `/space` passent (présent pour l'administrateur vers `/admin`, absent pour les autres)
- [x] 2.3 Ajouter `resource :settings` et `Admin::SettingsController` (`show`, `update`) avec la section « Zone de danger » (case de restriction, champ des domaines, avertissement de liste vide, erreurs en français) ; vérifier par des tests d'intégration : accès administrateur, 404 non-administrateur (y compris `PATCH`), redirection visiteur, activation avec domaines, domaine invalide refusé, liste excluant l'administrateur acceptée, liste vide acceptée avec avertissement, désactivation qui conserve la liste
- [x] 2.4 Vérifier visuellement en local sur desktop et mobile (390 px) les pages `/admin` et `/admin/settings`, et que le test de localisation passe (aucune clé manquante)

## 3. Intégration

- [x] 3.1 Lancer `bin/ci` (tests, RuboCop, Brakeman) et vérifier qu'il passe sans erreur
- [x] 3.2 Parcourir le flux en local : l'administrateur active la restriction pour `exemple.fr`, une inscription `@autre.org` est refusée, une inscription `@exemple.fr` aboutit, puis la restriction est désactivée

## Workflow follow-up

- Après déploiement, vérifier en production que `/admin/settings` est accessible à l'administrateur et que la restriction est inactive par défaut.
- Archiver la change une fois la vérification faite.
