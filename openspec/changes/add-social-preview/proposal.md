# Proposal

## Why

Un lien vers https://saumon.github.io/mondai/ partagé dans Teams, WhatsApp, LinkedIn ou Slack ne montre aucun aperçu visuel : la landing n'a ni balises Open Graph ni image de partage. Or le partage de ce lien est le principal moyen de faire connaître Mondai aux décideurs ; une autre landing de l'auteur (Fideback) montre qu'un aperçu soigné est attendu.

## What Changes

- Ajout dans le `<head>` de `docs/index.html` de l'URL canonique et des balises Open Graph (`og:type`, `og:locale`, `og:site_name`, `og:title`, `og:description`, `og:url`, `og:image` et ses dimensions et texte alternatif) et Twitter Card (`summary_large_image`), lues par les messageries et réseaux sociaux.
- Ajout d'une image de partage `docs/og.png` de 1 200 × 630 px aux couleurs Hanko : logo-sceau 問題, nom « Mondai », accroche et filigrane.
- Ajout de la page source de cette image, `script/og-image.html`, qui utilise les polices de la landing, et de sa commande de régénération dans le README.

Hors périmètre :
- un aperçu pour une autre page que la racine de la landing ;
- un aperçu pour l'application Rails elle-même ;
- la purge des caches des plateformes, qui reste manuelle.

## Capabilities

### New Capabilities
_Aucune._

### Modified Capabilities
- `landing-page` : la page doit fournir un aperçu de partage (titre, description, image) aux messageries et réseaux sociaux.

## Impact

- `docs/index.html` (balises du `<head>`), nouveau fichier `docs/og.png`.
- Nouveau fichier `script/og-image.html`, hors du site publié.
- `README.md`, section *Landing page*.
- Aucun effet sur l'application Rails, ses tests ou son déploiement.
