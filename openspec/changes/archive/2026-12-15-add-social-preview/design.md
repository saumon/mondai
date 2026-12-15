# Design

## Context

- `docs/index.html` n'a dans son `<head>` qu'un `<title>`, une `meta description` et un favicon SVG. Aucune balise Open Graph.
- La landing Fideback (https://saumon.github.io/fideback/) sert de référence : `canonical`, `og:*` complets, `og:image` en PNG 1 200 × 630 et `twitter:card` `summary_large_image`.
- Les plateformes (Teams, WhatsApp, LinkedIn, Slack) n'acceptent pas le SVG pour l'aperçu et demandent des URL absolues. WhatsApp ignore les images trop lourdes (environ 300 Ko).
- La landing est servie par GitHub Pages depuis `docs/` ; tout ce qui est sous `docs/` est publié.

Voir `proposal.md` pour le pourquoi et `specs/landing-page/spec.md` pour les exigences.

## Goals / Non-Goals

**Goals:**
- Un aperçu complet (titre, description, grande image) partout où Open Graph est lu.
- Une image dans l'identité Hanko, régénérable sans outil de dessin.

**Non-Goals:**
- Automatiser la génération de l'image en CI.
- Ajouter un traceur ou un paramètre de campagne aux URL.

## Decisions

### 1. Balises du `<head>`

À la suite de la `meta description` :

```html
<link rel="canonical" href="https://saumon.github.io/mondai/">
<meta property="og:type" content="website">
<meta property="og:locale" content="fr_FR">
<meta property="og:site_name" content="Mondai">
<meta property="og:title" content="Mondai : faites remonter les problèmes du terrain">
<meta property="og:description" content="(texte de la meta description)">
<meta property="og:url" content="https://saumon.github.io/mondai/">
<meta property="og:image" content="https://saumon.github.io/mondai/og.png">
<meta property="og:image:type" content="image/png">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta property="og:image:alt" content="(description française de l'image)">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="(idem og:title)">
<meta name="twitter:description" content="(idem og:description)">
<meta name="twitter:image" content="https://saumon.github.io/mondai/og.png">
```

L'URL de base est écrite en dur : la landing n'a qu'une adresse. Si un domaine personnalisé est ajouté un jour (`CNAME`), ces URL changent avec lui.

### 2. Image générée depuis une page HTML

- **`script/og-image.html`** : une page de 1 200 × 630 px qui charge `../docs/assets/hanko.css` et les polices de `docs/assets/fonts/`. On y trouve, sur fond blanc, le logo-sceau 問題 et « Mondai » en Reggae One, l'accroche en Zen Kaku Gothic New, le trait de pinceau rouge et le grand filigrane 問題 en rouge pâle. Aucune animation : la page affiche directement l'état final.
- **`docs/og.png`** : la capture de cette page par Chrome headless à 1 200 × 630, avec un facteur d'échelle de 1.
- Le source est rangé dans `script/` et non dans `docs/`, pour ne pas publier une page sans intérêt pour les visiteurs. Il n'utilise que les idéogrammes déjà présents dans le sous-ensemble de police (問題).

*Alternative écartée :* réutiliser `docs/images/logo.png`. Son format (1 128 × 425) ne correspond pas au ratio 1,91:1 attendu, il serait rogné ou entouré de vide, et il ne porte pas l'accroche.

### 3. Documentation

La section *Landing page* du README indique ce que contient `docs/og.png`, comment le régénérer (commande Chrome headless sur `script/og-image.html`), et rappelle que les plateformes gardent l'aperçu en cache (Post Inspector pour LinkedIn).

## Risks / Trade-offs

- [Les plateformes gardent l'ancien aperçu (sans image) en cache] → Post Inspector pour LinkedIn ; pour les autres, partager temporairement une URL avec un paramètre (`?v=2`).
- [L'image se désynchronise de l'identité si celle-ci évolue] → Elle se régénère avec une commande, à partir des mêmes fichiers de styles et de polices que la landing.
- [Chrome headless n'est pas installé au même endroit partout] → Le README donne la commande avec un nom de binaire générique et indique d'adapter le chemin.

## Migration Plan

Pousser sur `dev`, attendre la publication Pages, vérifier que `https://saumon.github.io/mondai/og.png` répond en `image/png`, puis tester l'aperçu avec LinkedIn Post Inspector. Pour revenir en arrière, il suffit d'un revert.
