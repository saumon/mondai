# Spec Delta

## ADDED Requirements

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
