# Tasks

## 1. Migration

- [x] 1.1 Générer une migration qui vide `sessions` puis `users` en SQL, ajoute `users.pseudo` (`NOT NULL`) et un index unique sur `lower(pseudo)`, avec un commentaire expliquant la suppression exceptionnelle ; vérifier avec `bin/rails db:migrate` sur une base de développement contenant un compte (la migration réussit et le compte disparaît), que `db/schema.rb` contient la colonne et l'index, et que `bin/rails db:rollback` retire l'index et la colonne

## 2. Modèle

- [x] 2.1 Ajouter à `User` la normalisation du pseudo (espaces retirés) et les validations (présence, longueur de 3 à 20, format, unicité insensible à la casse), puis mettre à jour `test/fixtures/users.yml` avec un pseudo par utilisateur et `test/models/user_test.rb` avec les scénarios « Pseudo absent », « Pseudo trop court ou trop long », « Caractères non autorisés », « Espaces autour du pseudo », « Pseudo déjà utilisé » et « Casse ignorée » ; vérifier avec `bin/rails test test/models`

## 3. Inscription et page privée

- [x] 3.1 Autoriser `:pseudo` dans `SignUpsController`, ajouter le champ « Pseudo » au formulaire `sign_ups/show` et les textes dans `config/locales/fr.yml` (libellé, message d'unicité « est déjà pris », message de format) ; compléter `test/integration/sign_ups_test.rb` pour les scénarios de pseudo (absent, invalide, déjà pris, casse, espaces, pseudo identique avec des e-mails différents, inscription réussie) ; vérifier avec `bin/rails test test/integration/sign_ups_test.rb`
- [x] 3.2 Afficher le pseudo à la place de l'adresse e-mail dans `spaces/show` et mettre à jour `test/integration/spaces_test.rb` (le pseudo est affiché, l'e-mail ne l'est pas) ; vérifier avec `bin/rails test test/integration/spaces_test.rb`
- [x] 3.3 Mettre à jour les autres tests qui créent ou affichent un compte (`test/integration/sessions_test.rb`, `test/system/authentication_test.rb` avec le champ « Pseudo ») ; vérifier avec `bin/rails test` puis `bin/rails test:system`

## 4. Contrôles qualité

- [x] 4.1 Vérifier visuellement `/sign_up` et `/space` avec `bin/dev`, puis exécuter `bin/ci` et vérifier que tout passe sans avertissement

## Workflow follow-up

- Archiver la change après revue, puis vérifier que `openspec/specs/authentication/spec.md` contient les requirements « Pseudo obligatoire et valide » et « Unicité du pseudo ».
- Déployer avec `/saumon-deploy` : la migration supprime les comptes et sessions de production au démarrage du conteneur.
