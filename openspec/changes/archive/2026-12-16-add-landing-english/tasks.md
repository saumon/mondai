# Tasks

## 1. Sélecteur de langue

- [x] 1.1 Ajouter le sélecteur **FR | EN** à l'en-tête de `docs/index.html`, avec son style dans `docs/assets/landing.css` selon `design.md` ; vérifier dans Chrome headless qu'il est visible dès l'arrivée et sur la première ligne de l'en-tête à 360 px, que ses liens font au moins 44 × 44 px avec un focus visible, que la langue courante porte `aria-current`, qu'il n'y a aucun débordement de 360 à 1 920 px, et qu'il ne s'anime pas quand les animations sont réduites
- [x] 1.2 Ajouter à `docs/assets/landing.js` le sélecteur flottant et la conservation de la section au changement de langue ; vérifier qu'avec JS, le sélecteur reste visible pendant le défilement sans débordement de 360 à 1 920 px, que cliquer sur le lien depuis la section Lean ouvre l'autre version sur `#lean`, et que sans JS le sélecteur reste dans l'en-tête et le lien mène en haut de l'autre page

## 2. Version anglaise

- [x] 2.1 Créer `docs/en/index.html`, traduction complète de `docs/index.html` (texte, maquette, noms accessibles, `lang="en"`, ressources en `../assets/`, mêmes identifiants de sections, sélecteur avec EN courant), avec la mention de l'interface en français seulement dans la section « chez vous » ; vérifier que toutes les ressources se chargent, sans erreur dans la console, que les deux pages ont les mêmes identifiants de sections dans le même ordre, et qu'aucun texte français ne reste visible
- [x] 2.2 Faire relire la traduction anglaise par l'utilisateur et appliquer ses corrections

## 3. Aperçus de partage

- [x] 3.1 Créer `script/og-image-en.html` et générer `docs/og-en.png` ; vérifier qu'il s'agit d'un PNG de 1 200 × 630 px de moins de 300 Ko, que toutes les polices sont chargées, et que le rendu correspond à l'image française
- [x] 3.2 Ajouter les balises `hreflang` aux deux pages, `og:locale:alternate` à la page française, et les balises d'aperçu en anglais à la page anglaise ; vérifier en servant `docs/` en local que chaque balise est présente, que les URL sont absolues, et que la canonique de la page anglaise est `https://saumon.github.io/mondai/en/`

## 4. Documentation

- [x] 4.1 Mettre à jour la section *Landing page* du README (deux langues, emplacement de la version anglaise, image `og-en.png` et sa commande, règle de report entre les deux pages) et la ligne *Landing page* du tableau « Où écrire quoi » de `.claude/skills/saumon-finish/SKILL.md` ; vérifier que chaque chemin cité existe
- [x] 4.2 Lancer `bin/ci` et vérifier qu'il passe

## Workflow follow-up

- Après le push et la publication Pages, vérifier que `https://saumon.github.io/mondai/en/` et `https://saumon.github.io/mondai/og-en.png` répondent 200, puis tester l'aperçu anglais avec LinkedIn Post Inspector.
- Archiver le change une fois ces vérifications faites.
