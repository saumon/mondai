# Proposal

## Why

La landing page https://saumon.github.io/mondai/ n'existe qu'en français. Les décideurs et les visiteurs du dépôt qui ne lisent pas le français ne peuvent pas comprendre le constat ni ce que fait Mondai. Une version anglaise élargit l'audience sans toucher à l'application.

## What Changes

- Ajout d'une version anglaise de la landing page, servie sous `/en/` (`docs/en/index.html`). Le français reste à la racine : les liens déjà partagés et l'aperçu en cache ne changent pas.
- Ajout d'un sélecteur de langue **FR | EN** visible dans l'en-tête des deux pages. Il garde la section en cours quand JavaScript est actif.
- Liaison des deux versions par des balises `hreflang` (`fr`, `en`, `x-default` vers la racine).
- Aperçu de partage propre à chaque langue : balises Open Graph et Twitter Card en anglais, `og:locale` et `og:locale:alternate`, et une image anglaise `docs/og-en.png` générée depuis `script/og-image-en.html`.
- Mention, sur la page anglaise, que l'interface de l'application n'existe pour l'instant qu'en français.
- Mise à jour du README (section *Landing page*) et du skill `saumon-finish` : toute modification d'une des deux pages doit être reportée dans l'autre.

Hors périmètre :
- traduire l'application Rails elle-même ;
- toute autre langue que le français et l'anglais ;
- une redirection automatique selon la langue du navigateur.

## Capabilities

### New Capabilities
_Aucune._

### Modified Capabilities
- `landing-page` : la page existe en français et en anglais, avec un sélecteur de langue ; les exigences sur les idéogrammes, la maquette, l'auto-hébergement et l'aperçu de partage s'appliquent à chaque langue.

## Impact

- `docs/index.html` (sélecteur, `hreflang`, `og:locale:alternate`).
- Nouveaux fichiers `docs/en/index.html`, `docs/og-en.png`, `script/og-image-en.html`.
- `docs/assets/landing.css` (style du sélecteur) et `docs/assets/landing.js` (conservation de la section au changement de langue).
- `README.md`, `.claude/skills/saumon-finish/SKILL.md`.
- Aucun effet sur l'application Rails, ses tests ou son déploiement.
