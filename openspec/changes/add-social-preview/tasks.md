# Tasks

## 1. Image de partage

- [x] 1.1 Créer `script/og-image.html` (1 200 × 630, fond blanc, logo-sceau 問題, « Mondai », accroche, trait de pinceau, filigrane 問題, sans animation) en s'appuyant sur `docs/assets/hanko.css` et les polices de `docs/assets/fonts/` ; vérifier dans Chrome headless que toutes les polices sont chargées, sans police de secours
- [x] 1.2 Générer `docs/og.png` par capture Chrome headless à 1 200 × 630 ; vérifier avec `file` qu'il s'agit d'un PNG de 1 200 × 630, qu'il pèse moins de 300 Ko, et à l'œil qu'il respecte l'identité Hanko

## 2. Balises et documentation

- [x] 2.1 Ajouter l'URL canonique et les balises Open Graph et Twitter Card au `<head>` de `docs/index.html`, selon `design.md` ; vérifier en servant `docs/` en local que chaque balise est présente, que les URL sont absolues et visent `https://saumon.github.io/mondai/`, et que `og:image` désigne `og.png`
- [x] 2.2 Compléter la section *Landing page* du README (image de partage, commande de régénération, caches des plateformes) ; vérifier que la commande documentée régénère `docs/og.png` à l'identique

## Workflow follow-up

- Après le push et la publication Pages, vérifier que `https://saumon.github.io/mondai/og.png` répond 200 en `image/png`, puis tester l'aperçu avec LinkedIn Post Inspector.
- Archiver le change une fois l'aperçu vérifié.
