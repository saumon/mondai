# visual-identity Specification

## Purpose

Définit l'identité visuelle « Hanko » de Mondai (le sceau japonais, en écho à 問題, « problème ») : palette, polices, logo et idéogrammes décoratifs, mise en page responsive, animations et accessibilité visuelle, communes à toutes les pages.

## Requirements

### Requirement: Identité Hanko sur toutes les pages
Toutes les pages de l'application SHALL suivre l'identité « Hanko » : fond blanc, texte couleur encre, rouge sceau comme unique couleur d'accent, et le logo-sceau rouge portant les idéogrammes 問題 à côté du nom « Mondai ».

#### Scenario: Logo-sceau
- **WHEN** un visiteur ou un utilisateur connecté affiche une page de l'application
- **THEN** l'en-tête montre le logo-sceau 問題 et le nom « Mondai », qui mène à la page d'accueil du visiteur ou au Top de l'utilisateur connecté

#### Scenario: Pages couvertes
- **WHEN** un utilisateur affiche l'accueil, l'inscription, la connexion, le Top, les Récents, le détail d'un problème, le formulaire de publication ou Mon espace
- **THEN** la page utilise les mêmes couleurs, polices et composants de l'identité Hanko

### Requirement: Idéogrammes décoratifs
Les idéogrammes japonais SHALL être purement décoratifs : chaque information qu'ils portent MUST aussi être donnée en français, et ils MUST être ignorés par les lecteurs d'écran.

#### Scenario: Rang dans le Top
- **WHEN** la liste Top est affichée
- **THEN** chaque problème montre son rang en idéogramme (一, 二, 三…) et son rang est donné en français aux technologies d'assistance

#### Scenario: Boutons de vote
- **WHEN** les boutons de vote sont affichés
- **THEN** ils portent les idéogrammes 賛 (pour) et 否 (contre), accompagnés d'un pouce levé et d'un pouce baissé pour que leur sens soit compris sans connaître les idéogrammes, avec un nom accessible en français indiquant l'action, par exemple « Soutenir ce problème » et « Contester ce problème »

### Requirement: Polices hébergées par l'application
Les polices de l'application SHALL être servies par l'application elle-même. Aucune page MUST charger de police, de feuille de style ou de script depuis un service tiers.

#### Scenario: Aucune ressource tierce
- **WHEN** une page de l'application est chargée
- **THEN** toutes les polices, feuilles de style et scripts proviennent du domaine de l'application

### Requirement: Mise en page responsive
Chaque page SHALL être utilisable sans défilement horizontal de 360 px à 1 920 px de large. Sur un écran étroit, la navigation d'un utilisateur connecté MUST passer dans une barre d'onglets fixée en bas de l'écran, avec la publication d'un problème au centre ; sur un écran large, elle reste en haut de la page.

#### Scenario: Écran de téléphone
- **WHEN** un utilisateur connecté affiche une page sur un écran de 390 px de large
- **THEN** la barre d'onglets en bas donne accès au Top, aux Récents, à « Dénoncer un problème » et à Mon espace, la déconnexion reste accessible dans l'en-tête, et aucun contenu ne déborde horizontalement

#### Scenario: Écran d'ordinateur
- **WHEN** un utilisateur connecté affiche une page sur un écran de 1 440 px de large
- **THEN** la navigation complète est affichée en haut de la page et le contenu reste dans une colonne de largeur lisible

### Requirement: Animations
L'interface SHALL animer le chargement des pages (impression du logo-sceau, titre qui s'encre, apparition des éléments de liste, comptage des scores) et répondre aux actions de l'utilisateur par des animations (tampon au vote, tremblement d'un champ en erreur, tampon 受理 après une publication). Les animations MUST ne jamais retarder l'accès au contenu ni à une action : chaque élément reste lisible et utilisable pendant qu'il s'anime.

#### Scenario: Vote animé
- **WHEN** un utilisateur vote pour un problème
- **THEN** le sceau 賛 s'imprime sur le bouton et le score du problème est mis en évidence

#### Scenario: Publication animée
- **WHEN** un utilisateur publie un problème avec succès
- **THEN** la page de détail du nouveau problème affiche le tampon 受理 et le message de confirmation

### Requirement: Réduction des animations
Lorsque l'utilisateur a demandé à son système de réduire les animations, l'application MUST n'afficher aucune animation ni transition et MUST présenter directement l'état final (scores à leur valeur, textes complets).

#### Scenario: Préférence de réduction
- **WHEN** un utilisateur dont le système demande de réduire les animations affiche le Top puis vote
- **THEN** la page et le vote s'affichent sans animation, avec les scores à leur valeur finale

### Requirement: Accessibilité visuelle
L'interface SHALL offrir un contraste d'au moins 4,5:1 pour le texte courant et 3:1 pour le grand texte et les contrôles, des zones cliquables d'au moins 44 × 44 px, et un indicateur de focus visible au clavier sur chaque élément interactif. Une information MUST ne jamais être portée par la couleur seule.

#### Scenario: Navigation au clavier
- **WHEN** un utilisateur parcourt une page avec la touche Tabulation
- **THEN** chaque lien, bouton et champ reçoit le focus dans un ordre logique et le focus est visible

#### Scenario: Vote mis en évidence sans la couleur seule
- **WHEN** un utilisateur a voté pour un problème
- **THEN** son vote est signalé par la forme du bouton (sceau plein) et par son état annoncé aux technologies d'assistance, en plus de la couleur
