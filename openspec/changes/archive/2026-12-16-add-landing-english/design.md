# Design

## Context

- `docs/index.html` contient tout le texte de la landing, maquette animée comprise ; `docs/assets/landing.js` n'affiche aucun texte.
- Le sous-ensemble latin de Zen Kaku Gothic New couvre l'anglais ; aucun nouvel idéogramme n'est nécessaire.
- GitHub Pages ne fait pas de négociation de langue côté serveur.
- La spec impose un site statique sans étape de build.
- L'application elle-même n'existe qu'en français (spec `localization`).

Voir `proposal.md` pour le pourquoi et `specs/landing-page/spec.md` pour les exigences.

## Goals / Non-Goals

**Goals:**
- Une version anglaise complète, fidèle à la version française, avec la même identité et les mêmes animations.
- Un changement de langue en un clic, visible dès l'arrivée.
- Un aperçu de partage correct dans chaque langue.

**Non-Goals:**
- Traduire l'application.
- Détecter la langue du navigateur.
- Générer les pages depuis un gabarit.

## Decisions

### 1. Deux pages statiques

Le site garde deux pages : `docs/index.html` en français à la racine et `docs/en/index.html` en anglais. Les styles, le script, les polices et le favicon restent partagés : la page anglaise les charge avec `../assets/…`. Les identifiants de sections (`#constat`, `#pourquoi`, `#lean`, `#mondai`, `#chez-vous`) restent identiques dans les deux pages : le sélecteur peut ainsi garder la section, et `landing.js` n'a pas à connaître la langue.

*Alternatives écartées :*
- **Une page dont un script remplace les textes.** Sans JS, seul le français reste ; un seul aperçu de partage ; les robots ne voient qu'une langue.
- **Un gabarit et un script de génération.** Il éviterait la duplication, mais ajoute un outil et une étape de build que la spec exclut.

La duplication du texte est assumée. Le README et le skill `saumon-finish` imposent de reporter toute modification d'une page dans l'autre.

### 2. Sélecteur de langue

Dans `.masthead`, entre le logo et le bouton GitHub :

```html
<nav class="lang-switch" aria-label="Langue">
  <a class="lang-switch__link" href="./" hreflang="fr" lang="fr" aria-current="true"><abbr title="Français" aria-label="Français">FR</abbr></a>
  <a class="lang-switch__link" href="en/" hreflang="en" lang="en">EN</a>
</nav>
```

Ce balisage est indicatif : le nom accessible doit être « Français » ou « English », sans que le lecteur d'écran épelle « F R ». La version anglaise porte `aria-label="Language"`.

- **Style.** Un cadre fin à la couleur du filet. Chaque lien fait au moins 44 × 44 px. La langue courante est remplie en rouge sceau, avec le texte en blanc ; l'autre est en encre et se souligne au survol. Le focus reprend celui des boutons.
- **Aucune animation** sur le sélecteur : il est visible immédiatement, y compris quand les animations sont réduites.
- **Mobile.** L'en-tête passe déjà à la ligne (`flex-wrap`). Le sélecteur doit rester sur la première ligne avec le logo, et c'est le bouton GitHub qui descend. On l'obtient avec `order` et une marge automatique : à vérifier à 360 px.
- **Sélecteur flottant.** L'en-tête n'est pas fixe : sans autre mesure, il faudrait remonter en haut de page pour changer de langue, et il n'y aurait alors plus de section à conserver. `landing.js` observe donc l'en-tête (`IntersectionObserver`). Dès qu'il sort de l'écran, le sélecteur reçoit la classe `is-floating`, qui le fixe dans le coin supérieur droit, avec un fond blanc et une ombre légère. Il revient dans l'en-tête quand celui-ci réapparaît. L'en-tête étant alors hors de l'écran, le saut de mise en page qu'il subit reste invisible. Sans JS, le sélecteur reste dans l'en-tête. *Alternatives écartées :* un en-tête entièrement collant (environ 150 px sur mobile, trop encombrant), ou renoncer à conserver la section.
- **Conserver la section.** Au clic, `landing.js` ajoute au `href` du lien l'ancre de la section visible : le hash courant, ou la dernière section passée au défilement. Sans JS, le lien mène en haut de l'autre page.

### 3. `<head>` de chaque page

Dans chaque page :

```html
<link rel="alternate" hreflang="fr" href="https://saumon.github.io/mondai/">
<link rel="alternate" hreflang="en" href="https://saumon.github.io/mondai/en/">
<link rel="alternate" hreflang="x-default" href="https://saumon.github.io/mondai/">
```

Version anglaise :
- `canonical` et `og:url` valent `https://saumon.github.io/mondai/en/` ;
- `og:locale` vaut `en_US`, et `og:locale:alternate` vaut `fr_FR` ;
- titre, description et `og:image:alt` sont en anglais ;
- `og:image` vaut `https://saumon.github.io/mondai/og-en.png`.

La version française ajoute `og:locale:alternate` à `en_US`.

### 4. Image de partage anglaise

`script/og-image-en.html` est une copie de `script/og-image.html` avec `lang="en"`. Seuls deux textes changent :
- l'accroche : *Bring problems from the shop floor up to the people who can act.* ;
- la ligne de pied : *Signed or anonymous · Votes · Lean thinking*.

L'image est capturée vers `docs/og-en.png` avec la commande du README, en changeant la source et la cible. On choisit deux fichiers plutôt qu'un paramètre lu en JS, pour garder une capture sans script, comme aujourd'hui.

### 5. Traduction

La traduction est fidèle au français, sans ajout de promesses. Les termes Lean gardent leur nom d'usage en anglais : *kaizen*, *gemba*, *andon*, *visual management*, *respect for people*. La maquette garde des données fictives : titres, catégories et pseudos sont traduits, les scores restent les mêmes.

La mention de la langue de l'application va dans la section « chez vous » de la version anglaise : *The application interface is currently available in French only.*

## Risks / Trade-offs

- [Les deux pages divergent avec le temps] → Une règle dans le README et dans `saumon-finish`, et des identifiants de sections communs pour comparer facilement.
- [Une traduction maladroite ou inexacte] → Relecture par l'utilisateur avant le commit (tâche dédiée).
- [Le sélecteur pousse le bouton GitHub sur une deuxième ligne sur mobile] → Comportement voulu. On vérifie l'absence de débordement de 360 à 1 920 px.
- [Les aperçus déjà mis en cache] → Aucun effet sur la racine française, dont l'URL et l'image ne changent pas.

## Migration Plan

Pousser sur `dev` et attendre la publication Pages. Vérifier ensuite que `https://saumon.github.io/mondai/en/` et `og-en.png` répondent 200, puis tester l'aperçu anglais avec LinkedIn Post Inspector. Pour revenir en arrière, il suffit d'un revert.
