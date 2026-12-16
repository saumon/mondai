# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Page en français`
- TO: `### Requirement: Page en français et en anglais`

## MODIFIED Requirements

### Requirement: Page en français et en anglais
La landing page SHALL exister en français à la racine du site (https://saumon.github.io/mondai/) et en anglais sous `/en/` (https://saumon.github.io/mondai/en/). Chaque version MUST être rédigée entièrement dans sa langue, déclarer cette langue (`fr` ou `en`) et présenter le même contenu dans le même ordre. Les deux versions MUST se désigner l'une l'autre par des balises `hreflang` (`fr`, `en`, et `x-default` vers la version française).

#### Scenario: Langue du document
- **WHEN** un visiteur ouvre la version française ou la version anglaise
- **THEN** tout le texte lisible est dans la langue de la version, et le document déclare cette langue

#### Scenario: Version par défaut
- **WHEN** un visiteur ouvre https://saumon.github.io/mondai/
- **THEN** il voit la version française, sans redirection selon la langue de son navigateur

#### Scenario: Versions liées
- **WHEN** on examine le `<head>` de l'une ou l'autre version
- **THEN** il contient des balises `hreflang` vers la version française, la version anglaise et `x-default` vers la version française, avec des URL absolues

### Requirement: Section open source et auto-hébergement
La landing page SHALL présenter Mondai comme une application à héberger soi-même sur un serveur unique, dont les données restent dans l'entreprise et dont l'inscription peut être restreinte au domaine e-mail de l'entreprise. La version anglaise MUST indiquer que l'interface de l'application n'est disponible pour l'instant qu'en français.

#### Scenario: Arguments d'auto-hébergement
- **WHEN** la section open source est affichée
- **THEN** elle indique que l'application s'installe sur un seul serveur de l'entreprise, que les signalements et les votes y restent stockés, et que l'inscription peut être limitée à certains domaines e-mail

#### Scenario: Langue de l'application
- **WHEN** un visiteur lit la section d'auto-hébergement de la version anglaise
- **THEN** il apprend que l'interface de l'application n'est disponible pour l'instant qu'en français

### Requirement: Idéogrammes décoratifs
Les idéogrammes japonais de la landing page SHALL être purement décoratifs : chaque information qu'ils portent MUST aussi être donnée dans la langue de la page, et ils MUST être ignorés par les lecteurs d'écran.

#### Scenario: Idéogramme Lean
- **WHEN** un principe Lean est illustré par un idéogramme, par exemple 改善 pour le kaizen
- **THEN** le nom et le sens du principe sont écrits dans la langue de la page, et l'idéogramme est ignoré par les technologies d'assistance

### Requirement: Maquette animée de l'application
La landing page SHALL montrer une maquette animée de l'application, avec un contenu fictif : une liste Top, un vote 賛 qui fait remonter un problème et la publication d'un problème accueillie par le tampon 受理. Le contenu de la maquette et sa description aux technologies d'assistance MUST être dans la langue de la page.

#### Scenario: Scène de vote
- **WHEN** la maquette est visible à l'écran
- **THEN** un vote 賛 s'imprime sur un problème, son score augmente et le problème monte dans le Top

#### Scenario: Contenu fictif
- **WHEN** on examine la maquette
- **THEN** ses problèmes, pseudos et scores sont fictifs et ne proviennent d'aucune instance réelle

#### Scenario: Maquette hors de l'écran
- **WHEN** la maquette sort de l'écran
- **THEN** son animation se met en pause et reprend lorsqu'elle revient à l'écran

#### Scenario: Maquette en anglais
- **WHEN** un visiteur regarde la maquette de la version anglaise
- **THEN** les titres des problèmes, les catégories et les libellés sont en anglais

### Requirement: Aperçu de partage
Chaque version de la landing page SHALL fournir aux messageries et réseaux sociaux un aperçu de partage dans sa langue : URL canonique, balises Open Graph (type, langue `fr_FR` ou `en_US`, langue alternative, nom du site, titre, description, URL, image) et Twitter Card `summary_large_image`. Toutes les URL de ces balises MUST être absolues et viser le domaine de la landing.

#### Scenario: Lien partagé
- **WHEN** un utilisateur partage https://saumon.github.io/mondai/ dans une messagerie ou un réseau social qui lit Open Graph
- **THEN** l'aperçu affiche le titre et la description de Mondai en français et l'image de partage française

#### Scenario: Lien anglais partagé
- **WHEN** un utilisateur partage https://saumon.github.io/mondai/en/
- **THEN** l'aperçu affiche le titre et la description de Mondai en anglais et l'image de partage anglaise

#### Scenario: URL absolues
- **WHEN** on examine les balises d'aperçu de l'une ou l'autre version
- **THEN** l'URL canonique, `og:url`, `og:image` et `twitter:image` commencent par `https://saumon.github.io/mondai/`, et l'URL canonique de la version anglaise est `https://saumon.github.io/mondai/en/`

### Requirement: Image de partage
Chaque version SHALL avoir son image de partage : un fichier PNG de 1 200 × 630 px, servi depuis le dossier de la landing, qui reprend l'identité Hanko (logo-sceau 問題, nom « Mondai », accroche dans la langue de la version). Chaque image MUST peser moins de 300 Ko et avoir un texte alternatif dans la langue de la version.

#### Scenario: Format de l'image
- **WHEN** on télécharge l'image désignée par `og:image` de l'une ou l'autre version
- **THEN** c'est un PNG de 1 200 × 630 px de moins de 300 Ko, et `og:image:width`, `og:image:height` et `og:image:alt` le décrivent

#### Scenario: Identité de l'image
- **WHEN** on regarde l'image de partage d'une version
- **THEN** elle montre le logo-sceau 問題, le nom « Mondai » et l'accroche dans la langue de la version, sur fond blanc avec le rouge sceau comme seul accent

## ADDED Requirements

### Requirement: Sélecteur de langue
Chaque version de la landing page SHALL afficher dans son en-tête un sélecteur de langue visible dès l'arrivée sur la page, qui mène à l'autre version. Lorsque JavaScript est actif, le sélecteur MUST rester accessible pendant tout le défilement : quand l'en-tête sort de l'écran, il se fixe dans le coin supérieur de la fenêtre. La langue courante MUST y être signalée visuellement et aux technologies d'assistance, et chaque choix MUST avoir un nom accessible complet (« Français », « English »).

#### Scenario: Changer de langue
- **WHEN** un visiteur de la version française active « EN » dans l'en-tête
- **THEN** il arrive sur la version anglaise, et inversement depuis la version anglaise avec « FR »

#### Scenario: Sélecteur flottant
- **WHEN** JavaScript est actif et le visiteur fait défiler la page au-delà de l'en-tête
- **THEN** le sélecteur reste visible dans le coin supérieur de la fenêtre, sur fond blanc, sans masquer de contenu de manière durable ni provoquer de débordement horizontal

#### Scenario: Garder la section en cours
- **WHEN** JavaScript est actif et le visiteur change de langue alors qu'il lit une section
- **THEN** l'autre version s'ouvre sur la même section

#### Scenario: Sans JavaScript
- **WHEN** JavaScript est désactivé et le visiteur change de langue
- **THEN** l'autre version s'ouvre en haut de page

#### Scenario: Sélecteur accessible
- **WHEN** un visiteur atteint le sélecteur au clavier ou avec un lecteur d'écran
- **THEN** chaque choix offre une zone d'au moins 44 × 44 px et un focus visible, la langue courante est annoncée comme courante, et les liens déclarent la langue de leur cible

#### Scenario: Sélecteur sur mobile
- **WHEN** la page est affichée sur un écran de 360 px de large
- **THEN** le sélecteur reste visible sur la première ligne de l'en-tête, à côté du logo
