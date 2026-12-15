# Design

## Context

L'identité Hanko de l'application est en CSS natif et ne dépend d'aucun framework :
- les tokens et les keyframes sont dans `app/assets/stylesheets/base.css` ;
- les composants visuels sont dans `layout.css` (logo-sceau, filigrane, idéogrammes flottants, titre encré, trait de pinceau) et dans `home.css` ;
- les polices sont des sous-ensembles woff2 sous licence OFL, rangés dans `app/assets/fonts/`, dont le README décrit la régénération.

Deux éléments dépendent de Rails : le helper `ink_heading`, qui découpe un titre en lettres portant `--i`, et le contrôleur Stimulus `count_up`. La landing est servie par GitHub Pages, hors de Rails, et ne peut donc s'appuyer ni sur Propshaft, ni sur Importmap, ni sur les fichiers de traduction.

Le sous-ensemble `yuji-syuku-decor.woff2` de l'application ne contient que les idéogrammes de l'app : 改善, 現場, 行灯, 見える化 et 宝 n'y figurent pas.

Voir `proposal.md` pour le pourquoi et `specs/landing-page/spec.md` pour les exigences.

## Goals / Non-Goals

**Goals:**
- Une page unique `docs/index.html`, sans build, qui s'ouvre aussi bien sur GitHub Pages qu'en local.
- Rendre le même résultat que l'app en recopiant ses tokens, ses keyframes et ses composants plutôt qu'en les réinventant.
- Pas plus de JavaScript qu'il n'en faut pour piloter les animations et la maquette.

**Non-Goals:**
- Partager une source unique de styles entre l'app et la landing.
- Générer la page depuis Rails ou un générateur de site statique.
- Mettre en place des tests automatisés de la landing dans `bin/ci` : la vérification est manuelle, au navigateur.

## Decisions

### 1. Arborescence de `docs/`

```
docs/
  index.html
  .nojekyll                 GitHub Pages sert les fichiers tels quels
  assets/
    hanko.css               copie des tokens + keyframes de base.css
    landing.css             composants et sections de la landing
    landing.js              encrage, révélation au défilement, maquette
    fonts/
      zen-kaku-gothic-new-{regular,bold,black}.woff2   (copies)
      reggae-one-latin.woff2                            (copie)
      yuji-syuku-landing.woff2                          (nouveau sous-ensemble)
      OFL-*.txt
      README.md             caractères du sous-ensemble et régénération
    favicon.svg             copie de public/icon.svg
```

Tous les chemins sont relatifs (`assets/...`), pour fonctionner à la racine de `https://saumon.github.io/mondai/` comme en `file://`.

### 2. Copie figée de l'identité, avec sa source indiquée

`hanko.css` reprend à l'identique le bloc `:root`, les `@font-face` (avec des URL adaptées) et les `@keyframes` de `base.css`, ainsi que la règle `prefers-reduced-motion`. Un commentaire en tête du fichier indique sa source et demande de le mettre à jour en même temps qu'elle.
Les composants (logo-sceau, filigrane, idéogrammes flottants, titre encré, trait de pinceau, boutons) sont recopiés depuis `layout.css` et `home.css` dans `landing.css`, en ne gardant que ce dont la page se sert.

*Alternative écartée :* un script qui copie `base.css` dans `docs/`. Il garantirait la synchronisation, mais ajouterait un outil à maintenir pour une page qui changera peu. *Alternative écartée :* pointer vers `app/assets/` depuis `docs/`. GitHub Pages ne sert que `docs/`, donc c'est impossible.

### 3. Sous-ensemble de police propre à la landing

Un fichier `yuji-syuku-landing.woff2` est généré avec la même procédure que celle de l'app (`pyftsubset --text=...`), à partir de ces caractères :

```
問題改善現場行灯見える化宝一二三賛否匿名受理上印話
```

La liste fait foi dans `docs/assets/fonts/README.md`. Les polices latines sont copiées sans changement, car leur sous-ensemble couvre le français.

*Alternative écartée :* élargir le sous-ensemble de l'app. Elle chargerait des glyphes inutiles, et le test qui compare `fr.decor` au README des polices serait à adapter.

### 4. Structure de la page

```
 header    logo-sceau 問題 + « Mondai »                (stamp-in)
 #hero     h1 encré, trait de pinceau, « 問題 : problème »,
           accroche 問題 = 宝, CTA GitHub, filigrane 問題 (brush-down)
 #constat  pyramide : Direction / N+2 / N+1 / Terrain (現場)
 #pourquoi raisons du filtrage (peur, lissage, « pas mon périmètre »…)
 #lean     genba 現場, andon 行灯, kaizen 改善, mieruka 見える化
 #mondai   fonctionnalités + maquette animée
 #open-source  auto-hébergement, données chez soi, domaine e-mail, CTA GitHub
 footer    lien GitHub, mention des polices OFL
 fond      idéogrammes flottants (問, 題, 賛, 宝…)   (float-up)
```

Un seul `h1` (« Mondai »), puis un `h2` par section.

### 5. Animations pilotées par une classe et un IntersectionObserver

- Le chargement (sceau, titre encré, trait, filigrane, idéogrammes flottants) reprend tel quel le CSS de l'app.
- Le titre encré est écrit directement en HTML, avec un `span.ink__letter` et un `--i` par lettre, comme le produit `ink_heading`. Il n'y a qu'un seul titre de ce type.
- Les sections ont `data-reveal`. `landing.js` leur ajoute la classe `is-visible` à l'entrée dans l'écran, ce qui déclenche `ink-in` en CSS. Sans JS, ou si `IntersectionObserver` est absent, tout est visible : la classe qui masque n'est posée par le JS qu'au démarrage.
- **Pyramide** : quatre étages en HTML et CSS. Des pastilles-sceaux partent du terrain. Une première séquence les fait pâlir et disparaître d'étage en étage (opacité, flou). Une seconde, avec Mondai, les fait traverser tous les étages jusqu'à la direction avec `stamp-hit`. Un texte français décrit la même chose, pour que l'information ne soit portée ni par l'animation ni par la couleur seule.
- Toutes les animations restent soumises à la règle `prefers-reduced-motion`. Dans ce cas, `landing.js` n'ajoute aucun état intermédiaire et pose directement l'état final.

*Alternative écartée :* une bibliothèque d'animation. Elle serait inutile au vu de l'existant et ferait une ressource de plus.

### 6. Maquette animée

- Un cadre de téléphone en HTML et CSS, qui contient un en-tête avec le logo-sceau et une liste Top de trois problèmes fictifs (rang 一二三, score, bouton 賛).
- Une timeline JS en boucle d'environ 8 s, qui ne fait que poser et retirer des classes :
  1. les scores comptent jusqu'à leur valeur (comptage en `requestAnimationFrame`, à la manière de `count_up`) ;
  2. un curseur se pose sur le 賛 du n°3, avec `stamp-hit`, `ring-out` et `spark` ;
  3. le score augmente, puis la ligne monte au rang 二 avec `flash-row` (les lignes sont réordonnées par FLIP) ;
  4. un nouveau problème est publié et le tampon 受理 s'imprime ;
  5. retour à l'état initial.
- Un `IntersectionObserver` met la boucle en pause hors de l'écran.
- La maquette a `aria-hidden="true"` et un paragraphe voisin la décrit en français. Avec `prefers-reduced-motion`, elle affiche l'état figé après l'étape 3.
- Elle n'a aucun contrôle focalisable : c'est une illustration.

### 7. Publication

Les réglages GitHub (passer le dépôt en public, puis Pages : source « Deploy from a branch », `dev` et `/docs`) sont faits par l'utilisateur. On n'ajoute aucun workflow GitHub Actions : la publication depuis une branche suffit pour un site sans build. Le fichier `.nojekyll` évite que Jekyll ne traite `docs/`.

## Risks / Trade-offs

- [La copie de l'identité dérive de l'app] → Commentaire de source en tête de `hanko.css`, et ajout d'une ligne au README pour rappeler de répercuter les changements de `base.css`.
- [Le dossier `docs/` peut être confondu avec de la documentation technique] → Le README de la racine indique que `docs/` contient la landing publiée par GitHub Pages.
- [GitHub Pages publie `dev` dès chaque push, y compris une landing en cours de travail] → Rien n'est poussé sans validation de l'utilisateur, et la page est relue en local avant.
- [Les polices latines ne couvrent pas un caractère utilisé dans le texte (par exemple une flèche ou un symbole)] → Le texte se limite aux caractères du sous-ensemble latin documenté, et le rendu est vérifié au navigateur.
- [La page parle d'« open source » alors qu'aucune licence n'est choisie] → Tant que la licence n'est pas décidée, le texte dit « code source disponible sur GitHub » et non « open source ».
- [La maquette peut être lue comme une vraie démo] → Une légende indique qu'il s'agit d'une illustration au contenu fictif.

## Migration Plan

1. Construire `docs/` et vérifier en local (largeurs 360, 390, 1 440 et 1 920 px, clavier, réduction des animations, onglet réseau sans requête tierce).
2. L'utilisateur pousse sur `dev`, rend le dépôt public et active Pages sur `dev` et `/docs`.
3. Retour arrière : désactiver Pages ou supprimer `docs/`. L'application n'est pas concernée.

## Open Questions

- La formulation définitive de la section open source dépendra de la licence choisie plus tard. Seul le texte change, pas la structure.
- Ajouter ou non un domaine personnalisé pour GitHub Pages. Ce serait un fichier `CNAME`, sans effet sur le reste.
