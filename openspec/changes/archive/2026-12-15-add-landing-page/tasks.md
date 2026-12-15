# Tasks

## 1. Socle statique et identité Hanko

- [x] 1.1 Créer `docs/index.html` (squelette `lang="fr"`, un `h1` « Mondai », un `h2` par section dans l'ordre du récit), `docs/.nojekyll` et `docs/assets/favicon.svg` (copie de `public/icon.svg`) ; vérifier que la page s'ouvre en `file://` et que l'outline des titres suit l'ordre de la spec
- [x] 1.2 Copier les polices Zen Kaku Gothic New et Reggae One ainsi que leurs `OFL-*.txt` dans `docs/assets/fonts/`, générer `yuji-syuku-landing.woff2` à partir des caractères `問題改善現場行灯見える化宝一二三賛否匿名受理上印話`, puis documenter la liste et la régénération dans `docs/assets/fonts/README.md` ; vérifier au navigateur que chaque idéogramme s'affiche en Yuji Syuku, sans police de secours
- [x] 1.3 Créer `docs/assets/hanko.css` (tokens `:root`, `@font-face` avec chemins relatifs, `@keyframes` et règle `prefers-reduced-motion` copiés de `base.css`, avec un commentaire qui indique la source) ; vérifier par un diff que les tokens et les keyframes sont identiques à ceux de `app/assets/stylesheets/base.css`
- [x] 1.4 Dans `landing.css`, recopier depuis `layout.css` et `home.css` l'en-tête avec le logo-sceau 問題, le titre encré (lettres `span.ink__letter` avec `--i`), le trait de pinceau, le filigrane 問題, les idéogrammes flottants (問, 題, 賛, 宝…) et les boutons ; vérifier au chargement l'impression du sceau, l'encrage lettre par lettre, le trait, le filigrane et les flottants, et que la page n'envoie aucune requête vers un autre domaine (onglet réseau)

## 2. Contenu et récit

- [x] 2.1 Rédiger le hero (signification de 問題, accroche « un problème est un trésor » 問題 = 宝, CTA vers https://github.com/saumon/mondai) ; vérifier que le seul lien pointe vers le dépôt
- [x] 2.2 Rédiger les sections constat (pyramide Direction / N+2 / N+1 / Terrain 現場, avec un texte qui la décrit) et pourquoi (raisons du filtrage), sur un ton constructif qui ne met pas l'encadrement en cause ; vérifier à la relecture que le constat se comprend par le texte seul
- [x] 2.3 Rédiger la section Lean (genba 現場, andon 行灯, kaizen 改善, mieruka 見える化), chaque principe étant nommé et expliqué en français, idéogrammes `aria-hidden` ; vérifier avec un lecteur d'écran ou l'arbre d'accessibilité que les idéogrammes sont ignorés
- [x] 2.4 Rédiger la section Mondai (publication anonyme ou signée, soutien et contestation, Top, discussions) et la section open source (un serveur unique, données stockées chez soi, inscription limitée au domaine e-mail, « code source disponible sur GitHub » tant qu'aucune licence n'est choisie, CTA GitHub), puis le pied de page (lien GitHub, mention des polices OFL) ; vérifier par une recherche dans `docs/` qu'aucune adresse d'instance (`saumon.cc`) n'y figure

## 3. Animations au défilement et pyramide

- [x] 3.1 Créer `docs/assets/landing.js` : un `IntersectionObserver` ajoute `is-visible` aux éléments `data-reveal`, et la classe qui masque n'est posée qu'au démarrage du script ; vérifier que les sections s'encrent en entrant dans l'écran et que tout reste visible quand JavaScript est désactivé
- [x] 3.2 Animer la pyramide : des sceaux partent du terrain et s'effacent d'étage en étage, puis traversent jusqu'à la direction avec Mondai (`stamp-hit`) ; vérifier que l'animation se lance à l'entrée de la section et que le texte reste lisible pendant qu'elle se joue

## 4. Maquette animée

- [x] 4.1 Construire en HTML et CSS le cadre de téléphone : en-tête avec le logo-sceau, Top de trois problèmes fictifs (rangs 一二三, scores, boutons 賛), `aria-hidden="true"`, paragraphe de description en français et légende « illustration, contenu fictif » ; vérifier son rendu à 390 et 1 440 px
- [x] 4.2 Écrire la timeline en boucle dans `landing.js` : comptage des scores, vote 賛 (`stamp-hit`, `ring-out`, `spark`), score qui augmente, remontée de la ligne au rang 二 (FLIP et `flash-row`), publication avec le tampon 受理, retour à l'état initial, et pause hors de l'écran ; vérifier une boucle complète et la pause en faisant défiler la page

## 5. Réduction des animations, responsive, accessibilité

- [x] 5.1 Avec `prefers-reduced-motion: reduce` (émulé dans les outils de développement), vérifier qu'il n'y a aucune animation ni transition, que la pyramide affiche son état final et que la maquette est figée avec le problème remonté
- [x] 5.2 Vérifier l'absence de défilement horizontal à 360, 390, 1 440 et 1 920 px, et la largeur de colonne lisible sur grand écran
- [x] 5.3 Vérifier les contrastes (4,5:1 pour le texte, 3:1 pour le grand texte et les contrôles), les zones cliquables d'au moins 44 × 44 px, le focus visible et l'ordre de tabulation au clavier

## 6. Documentation

- [x] 6.1 Ajouter au `README.md` une section « Landing page » : contenu de `docs/`, ouverture en local, publication GitHub Pages (`dev`, `/docs`), et rappel de répercuter dans `docs/assets/hanko.css` toute modification de `base.css` ; vérifier que les instructions fonctionnent telles qu'elles sont écrites

## Workflow follow-up

- L'utilisateur rend le dépôt public et active GitHub Pages (« Deploy from a branch », `dev`, `/docs`), puis on vérifie que `https://saumon.github.io/mondai/` affiche la page sans requête tierce.
- Choisir la licence du dépôt, puis ajuster le texte de la section open source.
- Archiver le change une fois la page en ligne vérifiée.
