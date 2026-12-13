# Design

## Context

Voir `proposal.md` pour la motivation, et la maquette « Hanko » (toile « Mondai — directions artistiques ») pour le rendu visé. Aujourd'hui :

- **CSS :** 5 feuilles CSS natives servies par Propshaft (`base`, `auth`, `home`, `problems`, `application`). `base.css` déclare `color-scheme: light dark` et une police système.
- **JavaScript :** Hotwire via importmap, avec Turbo Drive actif et un seul contrôleur Stimulus d'exemple (`hello_controller.js`).
- **Vote :** chaque vote est un `button_to` (`PUT` ou `DELETE /problems/:id/vote`), et `VotesController` répond par `redirect_back_or_to`.
- **Messages :** les messages flash sont rendus par `shared/_flash` en haut de page.
- **Textes :** tout texte affiché vient de `fr.yml`, comme l'exige la spec `localization`.

## Goals / Non-Goals

**Goals:**
- Reproduire fidèlement la maquette Hanko sur toutes les pages, sans dépendance npm ni étape de build.
- Garder chaque page utilisable sans JavaScript : les animations et le vote sans rechargement s'ajoutent à un fonctionnement HTML complet.
- Des tests système déterministes malgré les animations.

**Non-Goals:**
- Mode sombre. L'application force le mode clair.
- Bibliothèque d'animation JavaScript : CSS, plus quelques contrôleurs Stimulus courts.
- Refonte des règles métier, des routes ou du modèle de données.

## Decisions

### 1. Jetons de design en variables CSS
`base.css` porte les jetons, et chaque page consomme uniquement ces variables.

| Jeton | Valeur | Usage |
|---|---|---|
| `--paper` | `#FFFFFF` | fond (forcé avec `color-scheme: light`) |
| `--ink` | `#1F1D1A` | texte, sceau 否 |
| `--ink-muted` | `#6B6760` | textes secondaires (contraste 5,6:1) |
| `--seal` | `#D7261E` | accent, sceau 賛, boutons principaux |
| `--seal-text` | `#B81F18` | texte rouge sur blanc (≥ 5,9:1) |
| `--seal-pale` | `#FBE7E4` | filigrane, flash d'une ligne votée |
| `--rule` | `#EAE6DF` | filets |

Le rayon, les espacements et les durées d'animation sont aussi des variables. Par exemple, `--ease-stamp` vaut `cubic-bezier(.2,1.6,.4,1)`.

*Alternative écartée :* un framework CSS. Il contredit le choix « CSS natif » du projet et n'apporterait rien pour des composants aussi spécifiques.

### 2. Polices auto-hébergées en sous-ensembles
- **Zen Kaku Gothic New** (400, 700, 900) sert au texte, réduite au sous-ensemble latin avec les accents français.
- **Yuji Syuku** sert aux idéogrammes, réduite aux seuls caractères décoratifs utilisés :
  - logo : 問題 ;
  - rangs : 一 à 十, 百 ;
  - votes : 賛 否 ;
  - publication : 印 匿名 署名 受理 ;
  - navigation mobile : 上 新 私 ;
  - confirmation : 消 済 ;
  - chiffres et point pour les dates des Récents.

- **Reggae One** sert au nom « Mondai » dans l'en-tête et aux titres des pages (accueil, Top, Récents, Mon espace, publication, inscription, connexion) : son trait de pinceau, inspiré des enseignes japonaises, leur donne une allure japonaise tout en restant lisible. Elle est réduite au même sous-ensemble latin que le texte (10 Ko). Le titre d'un problème, écrit par son auteur, garde la police du texte.

Les fichiers `woff2` sont générés une fois avec `pyftsubset` (fonttools), lancé depuis un environnement Python temporaire, hors du projet. Ils sont committés dans `app/assets/fonts/` avec la licence OFL de chaque police, puis déclarés par `@font-face` avec `font-display: swap`. La commande et la liste des caractères sont notées dans `app/assets/fonts/README.md`, pour régénérer les fichiers si un idéogramme est ajouté.

*Alternative écartée :* Google Fonts. Cela crée une dépendance tierce et un transfert d'adresses IP hors de l'UE, et les polices japonaises complètes pèsent plusieurs Mo.

### 3. Idéogrammes dans `fr.yml`
Les idéogrammes sont du texte affiché : ils vont dans `fr.yml`, sous une clé `decor`, pour respecter la spec `localization`. Ils sont toujours rendus avec `aria-hidden="true"`, et l'information qu'ils portent est donnée en français à côté (texte visible, `aria-label` ou texte réservé aux lecteurs d'écran).

Le rang en chiffres japonais est produit par un helper `kanji_numeral(n)`, à partir des chiffres définis dans `fr.yml`. Il couvre 1 à 999, ce qui dépasse largement le nombre de problèmes affichés.

### 4. Navigation responsive
Le partiel `shared/_navigation` rend deux navigations :
- la barre du haut pour les écrans larges ;
- la barre d'onglets du bas (`nav.tabbar`) pour les écrans de 720 px ou moins.

Une seule est visible à la fois, avec `display: none`, qui la retire aussi de l'arbre d'accessibilité. Sur mobile, la déconnexion reste dans l'en-tête. Le contenu de la page reçoit une marge basse égale à la hauteur de la barre d'onglets.

*Alternative écartée :* un menu burger. Il cache les quatre destinations principales et ajoute un état à gérer.

### 5. Animations : CSS d'abord, quelques contrôleurs Stimulus
**Animations du chargement**, en CSS pur :
- l'impression du sceau ;
- le titre qui s'encre lettre à lettre : un helper entoure chaque lettre d'un `<span>` en ligne, sans rien masquer, si bien que le titre reste un texte continu pour les lecteurs d'écran et les tests ;
- le trait de pinceau, en SVG avec `stroke-dashoffset` ;
- l'apparition des lignes, décalées avec `--i` ;
- les kanji flottants ;
- les effets au survol.

**Contrôleurs Stimulus :**
- `count-up` : fait compter les scores au premier affichage d'une page. Il ne s'exécute que si l'élément porte `data-count-up-animate-value="true"`. Les fragments renvoyés après un vote ne le portent pas, sinon le score repartirait de 0.
- `problem-preview` : met à jour les compteurs de caractères et l'aperçu du formulaire.
- `toast` : masque un message de confirmation après 4 s, avec une pause tant que le pointeur le survole. Les messages d'erreur restent affichés.

**Animations en réponse à une action :**
- Le tampon au vote est une animation CSS déclenchée par l'apparition du sceau plein dans le fragment remplacé.
- Le tremblement d'un champ en erreur est une animation CSS sur `[aria-invalid="true"]`. Un `field_error_proc` pose cet attribut sur le champ lui-même, à la place du `div.field_with_errors` de Rails, ce qui l'annonce aussi aux technologies d'assistance (réponse 422 du serveur).
- Le tampon 受理 de la page de détail est affiché si le flash `stamped` est présent après une publication.

**Réduction des animations :** une règle globale `@media (prefers-reduced-motion: reduce)` annule animations et transitions. Le contrôleur `count-up` vérifie `matchMedia` et affiche directement la valeur finale.

*Alternative écartée :* une bibliothèque d'animation, comme GSAP ou anime.js. Elle ajouterait une dépendance pour des effets que CSS couvre.

### 6. Vote sans rechargement avec Turbo Streams
Les formulaires de vote restent des `button_to`. Turbo les envoie avec l'en-tête `Accept: text/vnd.turbo-stream.html`.

`VotesController#update` et `#destroy` répondent par `respond_to` :
- `format.turbo_stream` :
  - recharge le problème avec ses scores (`Problem.with_scores.find`) ;
  - remplace `dom_id(problem, :vote)` (boutons et score) et `dom_id(problem, :counts)` (« X pour, Y contre ») ;
  - ajoute un message dans `#toasts`.
- `format.html` : redirection actuelle, inchangée. C'est le mode sans JavaScript.

En cas de refus (propre problème, valeur invalide), le flux Turbo Stream ne remplace rien et ajoute un message d'erreur, avec le statut 422.

Un message de confirmation est un élément `role="status"` dans une région `aria-live="polite"` du layout. Les messages flash existants passent dans la même région et adoptent le même style.

*Alternative écartée :* un fetch JavaScript personnalisé. Turbo Streams fait la même chose, sans code client et avec un repli HTML gratuit.

### 7. Formulaire de publication
- **Catégories :** de vrais boutons radio (`collection_radio_buttons`), stylés en pastilles. Le sélecteur actuel disparaît, et le validateur du serveur reste la référence.
- **Anonymat :** deux boutons radio, « Publier anonymement » (cochée par défaut) et « Signer de mon pseudo », stylés en sceaux 匿名 et 署名. Ils remplacent la case à cocher. Le paramètre `problem[anonymous]` garde ses valeurs `1` et `0`, donc ni le contrôleur ni le modèle ne changent.
- **Compteurs et aperçu :** ils sont rendus côté serveur avec leur état initial, puis tenus à jour par `problem-preview`. Sans JavaScript, ils restent dans leur état initial.

### 8. Tests
- Les tests système tournent avec `--force-prefers-reduced-motion`, ajouté aux options Chrome. Les animations n'introduisent donc ni attente ni instabilité.
- Un test système vérifie le vote sans rechargement : il pose un marqueur `window` avant le vote et vérifie qu'il est toujours là après, avec la mise à jour du score et le message de confirmation.
- Des tests d'intégration vérifient :
  - les réponses `turbo_stream` de `VotesController` (cibles remplacées, message, statut 422 en cas de refus) ;
  - le repli HTML ;
  - l'absence de ressource tierce (aucune URL externe dans le `<head>`) ;
  - les nouveaux libellés du formulaire.
- La vérification visuelle se fait par captures d'écran, à 1 440 px et 390 px, au moyen d'un test système temporaire supprimé ensuite.

## Risks / Trade-offs

- **Beaucoup d'animations peuvent fatiguer ou distraire.** → Les animations de chargement ne se jouent qu'une fois par page, la réduction des mouvements est respectée, et le contenu n'est jamais masqué en attendant une animation.
- **Le poids des polices japonaises.** → Le sous-ensemble Yuji Syuku limité à une quarantaine de caractères devrait peser quelques Ko, `font-display: swap` évite un texte invisible, et `<link rel="preload">` charge la police du texte en avance.
- **Un idéogramme ajouté plus tard sans régénérer le sous-ensemble s'affichera dans une police de secours.** → La liste des caractères et la commande sont documentées dans `app/assets/fonts/README.md`, et une tâche vérifie que chaque idéogramme de `fr.yml` est couvert.
- **Le remplacement par Turbo Stream peut faire perdre le focus clavier du bouton cliqué.** → Le fragment remplacé redonne le focus au bouton équivalent, via l'attribut `autofocus` du bouton rendu dans le flux, que Turbo applique.
- **Les tests existants dépendent des sélecteurs actuels** (`.vote__button`, `.problem-meta__author`…). → Les tests sont adaptés dans la même tâche que chaque vue, et les classes reprises lorsque c'est possible.

### 9. Pouces sur les boutons de vote
Chaque sceau de vote porte, sur son bord, une pastille avec un pouce levé (賛, rouge) ou baissé (否, encre), pour que le sens des boutons soit compris par qui ne lit pas les idéogrammes. Le pouce est un petit SVG en ligne (`votes/_thumb`), masqué aux lecteurs d'écran comme les idéogrammes : le nom accessible du bouton porte déjà l'action.

*Alternative écartée :* les emoji 👍 et 👎. Leur rendu varie selon le système et jure avec le trait des sceaux.

### 10. Favicon
Le favicon (`public/icon.svg` et `public/icon.png`) devient le sceau 問題 rouge. Le SVG dessine le sceau sous forme de tracés, sans dépendre d'une police chez le visiteur.

## Migration Plan

Aucune donnée ni route ne change : un déploiement normal suffit. En cas de problème, `bin/kamal rollback` vers la version précédente rétablit l'ancienne interface.
