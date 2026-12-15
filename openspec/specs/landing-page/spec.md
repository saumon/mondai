# landing-page Specification

## Purpose

Fournit la page de présentation publique et statique de Mondai, publiée par GitHub Pages : elle explique aux décideurs pourquoi faire remonter les problèmes du terrain, selon le Lean, et présente aux développeurs le projet open source et son auto-hébergement.

## Requirements

### Requirement: Page statique publiée depuis le dépôt
La landing page SHALL être un site statique versionné dans le dossier `docs/` du dépôt, publiable par GitHub Pages depuis la branche `dev` sans étape de build ni serveur applicatif.

#### Scenario: Publication par GitHub Pages
- **WHEN** GitHub Pages publie le dossier `docs/` de la branche `dev`
- **THEN** la landing page s'affiche entièrement, avec ses polices, styles, scripts et animations

#### Scenario: Ouverture locale
- **WHEN** un développeur ouvre `docs/index.html` dans un navigateur, à partir d'un clone du dépôt
- **THEN** la page s'affiche sans compilation préalable

### Requirement: Page en français
La landing page SHALL être rédigée entièrement en français et déclarer la langue `fr`.

#### Scenario: Langue du document
- **WHEN** un visiteur ouvre la landing page
- **THEN** tout le texte lisible est en français et le document déclare la langue `fr`

### Requirement: Récit du constat hiérarchique et du Lean
La landing page SHALL expliquer, dans cet ordre, qu'un problème caché ne peut pas être résolu, que les problèmes du terrain s'atténuent à chaque étage de la hiérarchie avant d'atteindre la direction et pourquoi, les principes Lean qui répondent à ce constat, puis comment Mondai les met en œuvre.

#### Scenario: Ordre du récit
- **WHEN** un visiteur fait défiler la page du haut vers le bas
- **THEN** il lit successivement le titre Mondai et sa signification, le constat de la pyramide hiérarchique, les raisons pour lesquelles les problèmes ne remontent pas, les principes Lean, la présentation de Mondai et la section open source

#### Scenario: Principes Lean expliqués
- **WHEN** la section Lean est affichée
- **THEN** elle présente au moins le genba, l'andon, le kaizen et le mieruka, chacun nommé et expliqué en français

#### Scenario: Ton constructif
- **WHEN** la page décrit la remontée des problèmes
- **THEN** elle présente le signalement comme une occasion d'amélioration partagée, et non comme une mise en cause de l'encadrement

### Requirement: Présentation des fonctionnalités de Mondai
La landing page SHALL présenter les fonctionnalités de Mondai qui répondent au constat : la publication anonyme ou signée, les votes pour et contre, le classement Top et les fils de discussion.

#### Scenario: Fonctionnalités présentées
- **WHEN** la section Mondai est affichée
- **THEN** elle décrit la publication anonyme ou signée, le soutien et la contestation par vote, le Top des problèmes les plus partagés et la discussion sous chaque problème

### Requirement: Section open source et auto-hébergement
La landing page SHALL présenter Mondai comme une application à héberger soi-même sur un serveur unique, dont les données restent dans l'entreprise et dont l'inscription peut être restreinte au domaine e-mail de l'entreprise.

#### Scenario: Arguments d'auto-hébergement
- **WHEN** la section open source est affichée
- **THEN** elle indique que l'application s'installe sur un seul serveur de l'entreprise, que les signalements et les votes y restent stockés, et que l'inscription peut être limitée à certains domaines e-mail

### Requirement: Liens sortants limités au dépôt et au contact
Les liens sortants de la landing page SHALL mener uniquement au dépôt https://github.com/saumon/mondai ou à l'adresse e-mail de demande de licence commerciale, gregoire.baudrimont@gmail.com. La page MUST ne contenir aucun lien vers une instance de Mondai en service ni mentionner son adresse.

#### Scenario: Appel à l'action
- **WHEN** un visiteur active un appel à l'action de la page
- **THEN** il est mené vers https://github.com/saumon/mondai

#### Scenario: Liens sortants autorisés
- **WHEN** on examine les liens de la landing page qui sortent de la page
- **THEN** chacun mène soit à https://github.com/saumon/mondai, soit à `mailto:gregoire.baudrimont@gmail.com`

#### Scenario: Aucune instance en service
- **WHEN** on examine le contenu de la landing page
- **THEN** elle ne contient aucun lien vers une instance de Mondai en service et ne mentionne l'adresse d'aucune instance

### Requirement: Identité Hanko
La landing page SHALL suivre l'identité visuelle « Hanko » de l'application : même palette (fond blanc, texte encre, rouge sceau comme seul accent), mêmes polices et logo-sceau portant 問題 à côté du nom « Mondai ».

#### Scenario: En-tête et titre
- **WHEN** un visiteur ouvre la landing page
- **THEN** l'en-tête montre le logo-sceau 問題 et le nom « Mondai » dans les polices de l'application, et la page explique que 問題 (Mondai) signifie « problème » en japonais

#### Scenario: Idéogramme 問題 omniprésent
- **WHEN** la page est affichée
- **THEN** 問題 apparaît au moins dans le logo-sceau, dans le filigrane peint le long du bord de la page et parmi les idéogrammes qui flottent en arrière-plan

### Requirement: Idéogrammes décoratifs
Les idéogrammes japonais de la landing page SHALL être purement décoratifs : chaque information qu'ils portent MUST aussi être donnée en français, et ils MUST être ignorés par les lecteurs d'écran.

#### Scenario: Idéogramme Lean
- **WHEN** un principe Lean est illustré par un idéogramme, par exemple 改善 pour le kaizen
- **THEN** le nom et le sens du principe sont écrits en français, et l'idéogramme est ignoré par les technologies d'assistance

### Requirement: Animations de la page
La landing page SHALL reprendre les animations de l'application : impression du logo-sceau, titre qui s'encre lettre par lettre, trait de pinceau, filigrane peint et idéogrammes flottants. Les sections MUST s'animer lorsqu'elles entrent dans l'écran, sans jamais retarder l'accès au contenu.

#### Scenario: Chargement de la page
- **WHEN** un visiteur ouvre la landing page
- **THEN** le logo-sceau s'imprime, le titre « Mondai » s'encre lettre par lettre et un trait de pinceau rouge se dessine sous le titre

#### Scenario: Pyramide animée
- **WHEN** la section du constat hiérarchique entre dans l'écran
- **THEN** une animation montre des problèmes nés sur le terrain qui disparaissent d'étage en étage avant la direction, puis qui l'atteignent grâce à Mondai

#### Scenario: Contenu lisible pendant l'animation
- **WHEN** un élément de la page est en train de s'animer
- **THEN** son texte reste lisible et ses liens restent utilisables

### Requirement: Maquette animée de l'application
La landing page SHALL montrer une maquette animée de l'application, avec un contenu fictif : une liste Top, un vote 賛 qui fait remonter un problème et la publication d'un problème accueillie par le tampon 受理. La maquette MUST être décrite en français aux technologies d'assistance.

#### Scenario: Scène de vote
- **WHEN** la maquette est visible à l'écran
- **THEN** un vote 賛 s'imprime sur un problème, son score augmente et le problème monte dans le Top

#### Scenario: Contenu fictif
- **WHEN** on examine la maquette
- **THEN** ses problèmes, pseudos et scores sont fictifs et ne proviennent d'aucune instance réelle

#### Scenario: Maquette hors de l'écran
- **WHEN** la maquette sort de l'écran
- **THEN** son animation se met en pause et reprend lorsqu'elle revient à l'écran

### Requirement: Réduction des animations
Lorsque le visiteur a demandé à son système de réduire les animations, la landing page MUST n'afficher aucune animation ni transition et MUST présenter directement l'état final de chaque élément, maquette comprise.

#### Scenario: Préférence de réduction
- **WHEN** un visiteur dont le système demande de réduire les animations ouvre la landing page et la fait défiler
- **THEN** aucun élément ne s'anime, la pyramide montre son état final et la maquette affiche un état figé avec le problème déjà remonté

### Requirement: Aucune ressource tierce
Toutes les polices, feuilles de style, scripts et images de la landing page SHALL être servis depuis le dossier `docs/`. Aucune page MUST charger de ressource depuis un service tiers, et la page MUST n'inclure aucun traceur ni outil de mesure d'audience.

#### Scenario: Chargement de la page
- **WHEN** la landing page est chargée
- **THEN** toutes les requêtes du navigateur visent le même domaine que la page

### Requirement: Mise en page responsive
La landing page SHALL être lisible et utilisable sans défilement horizontal de 360 px à 1 920 px de large.

#### Scenario: Écran de téléphone
- **WHEN** un visiteur affiche la landing page sur un écran de 390 px de large
- **THEN** aucun contenu ne déborde horizontalement, et la pyramide comme la maquette restent lisibles

#### Scenario: Écran d'ordinateur
- **WHEN** un visiteur affiche la landing page sur un écran de 1 440 px de large
- **THEN** le texte reste dans une colonne de largeur lisible

### Requirement: Accessibilité visuelle
La landing page SHALL offrir un contraste d'au moins 4,5:1 pour le texte courant et 3:1 pour le grand texte et les contrôles, des zones cliquables d'au moins 44 × 44 px, un indicateur de focus visible au clavier, et une structure de titres hiérarchique. Une information MUST ne jamais être portée par la couleur seule.

#### Scenario: Navigation au clavier
- **WHEN** un visiteur parcourt la page avec la touche Tabulation
- **THEN** chaque lien reçoit le focus dans un ordre logique et le focus est visible

#### Scenario: Structure de titres
- **WHEN** un lecteur d'écran liste les titres de la page
- **THEN** il trouve un unique titre de niveau 1 « Mondai » et un titre par section, dans l'ordre du récit

### Requirement: Mention de la licence
La landing page SHALL indiquer que Mondai est distribué sous la licence PolyForm Noncommercial 1.0.0, que l'usage non commercial est gratuit et que les entreprises obtiennent une licence commerciale sur demande par e-mail. La page MUST ne jamais présenter Mondai comme un logiciel open source.

#### Scenario: Section auto-hébergement
- **WHEN** un visiteur lit la section sur l'hébergement de Mondai
- **THEN** il apprend que l'usage non commercial (particuliers, associations, établissements d'enseignement, administrations) est gratuit, et qu'une entreprise doit demander une licence commerciale par e-mail, avec un lien vers l'adresse de contact

#### Scenario: Pied de page
- **WHEN** un visiteur lit le pied de page
- **THEN** il y trouve le nom de la licence, PolyForm Noncommercial 1.0.0

#### Scenario: Pas d'« open source »
- **WHEN** on examine le texte de la landing page
- **THEN** l'expression « open source » n'y figure pas

### Requirement: Aperçu de partage
La landing page SHALL fournir aux messageries et réseaux sociaux un aperçu de partage : URL canonique, balises Open Graph (type, langue `fr_FR`, nom du site, titre, description, URL, image) et Twitter Card `summary_large_image`. Toutes les URL de ces balises MUST être absolues et viser le domaine de la landing.

#### Scenario: Lien partagé
- **WHEN** un utilisateur partage https://saumon.github.io/mondai/ dans une messagerie ou un réseau social qui lit Open Graph
- **THEN** l'aperçu affiche le titre et la description de Mondai en français et l'image de partage

#### Scenario: URL absolues
- **WHEN** on examine les balises d'aperçu de la page
- **THEN** l'URL canonique, `og:url`, `og:image` et `twitter:image` commencent par `https://saumon.github.io/mondai/`

### Requirement: Image de partage
L'image de partage SHALL être un fichier PNG de 1 200 × 630 px, servi depuis le dossier de la landing, qui reprend l'identité Hanko (logo-sceau 問題, nom « Mondai », accroche). Elle MUST peser moins de 300 Ko et avoir un texte alternatif en français.

#### Scenario: Format de l'image
- **WHEN** on télécharge l'image désignée par `og:image`
- **THEN** c'est un PNG de 1 200 × 630 px de moins de 300 Ko, et `og:image:width`, `og:image:height` et `og:image:alt` le décrivent

#### Scenario: Identité de l'image
- **WHEN** on regarde l'image de partage
- **THEN** elle montre le logo-sceau 問題, le nom « Mondai » et l'accroche, sur fond blanc avec le rouge sceau comme seul accent
