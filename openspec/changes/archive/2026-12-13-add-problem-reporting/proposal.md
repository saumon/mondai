# Proposal

## Why

Mondai sert à faire remonter les problèmes rencontrés en entreprise (organisation, moyens, locaux, etc.) jusqu'au top management. Aujourd'hui l'application ne gère que des comptes : un salarié ne peut encore ni signaler un problème, ni soutenir celui d'un collègue, ni voir lesquels préoccupent le plus de monde. Ce premier lot fournit ce cœur fonctionnel : publier, voter, classer.

## What Changes

- Un utilisateur connecté peut publier un problème : titre, description et catégorie obligatoire parmi une liste fixe de neuf catégories.
- À la publication, l'auteur choisit de signer de son pseudo ou de rester anonyme (« Publier anonymement » coché par défaut). Ce choix est définitif. Un problème anonyme apparaît aux autres comme publié par « Un salarié ».
- Un problème ne peut être ni modifié ni supprimé après publication.
- Tout utilisateur connecté peut voter +1 ou −1 sur le problème d'un autre, changer son vote ou l'annuler. Le score (votes pour moins votes contre) et les nombres de votes pour et contre sont affichés ; les votants ne le sont jamais.
- Deux vues de la liste : Top (score total, à égalité le plus récent d'abord) et Récents (date de publication).
- Une page de détail par problème.
- La destination après connexion et après inscription devient la liste `/problems` au lieu de `/space`, et la racine redirige un utilisateur connecté vers `/problems`.
- `/space` devient « Mon espace » et liste les problèmes publiés par l'utilisateur, y compris anonymement.
- Une barre de navigation pour les utilisateurs connectés : Top, Récents, Dénoncer un problème, Mon espace, Se déconnecter.

Hors périmètre de ce lot : modération, statuts de traitement, regroupement des doublons, filtre du top par période, restriction de l'inscription, pagination.

## Capabilities

### New Capabilities
- `problems`: publication d'un problème (champs, catégories, anonymat), liste Top et Récents, page de détail, problèmes de l'utilisateur dans Mon espace.
- `problem-voting`: vote +1 / −1 sur les problèmes des autres, changement et annulation du vote, score et décompte affichés, confidentialité des votants.

### Modified Capabilities
- `authentication`: après inscription et après connexion, l'utilisateur arrive sur `/problems` au lieu de `/space`.
- `home-page`: la racine redirige un utilisateur connecté vers `/problems` au lieu de `/space`.

## Impact

- Code : modèles `Problem` et `Vote`, contrôleurs `ProblemsController` et `VotesController`, `SpacesController`, concern `Authentication` (destination après connexion), `SignUpsController`, `PagesController`, vues, mise en page (barre de navigation), `config/routes.rb`, `config/locales/fr.yml`, styles.
- Base de données : tables `problems` et `votes` (deux migrations additives, sans perte de données).
- Tests : fixtures, tests de modèle, d'intégration et de système ; tests existants de redirection à mettre à jour.
- Déploiement : aucun changement de configuration.
