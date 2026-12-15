# Proposal

## Why

Mondai n'a aucune présentation publique : le dépôt va devenir public, mais rien n'explique à un décideur pourquoi l'outil existe ni à un développeur comment l'adopter. Dans une organisation hiérarchique, les problèmes du terrain s'atténuent à chaque étage avant d'atteindre la direction ; le Lean affirme au contraire qu'un problème caché ne peut pas être résolu. Une landing page doit porter ce récit et présenter Mondai comme le moyen de faire remonter ces problèmes.

## What Changes

- Ajout d'une landing page statique en français dans `docs/`, publiée par GitHub Pages depuis la branche `dev`, dossier `/docs`.
- Récit en sections pour deux publics :
  - **décideurs** : le problème comme trésor (Lean), la pyramide hiérarchique qui filtre les problèmes, les raisons pour lesquelles ils ne remontent pas, les principes Lean (genba, andon, kaizen, mieruka), puis Mondai (anonymat, votes, Top) ;
  - **vitrine open source** : application auto-hébergée sur un serveur unique, données conservées chez soi, inscription restreinte au domaine de l'entreprise, et lien vers le dépôt https://github.com/saumon/mondai.
- Même direction artistique que l'application (identité Hanko) : mêmes couleurs, mêmes polices, logo-sceau 問題, filigrane, idéogrammes flottants et mêmes animations.
- Une maquette animée de l'application intégrée à la page, avec un contenu fictif (vote 賛, remontée dans le Top, tampon 受理), à la place d'une démo en ligne.
- Un sous-ensemble de police Yuji Syuku propre à la landing, qui contient 問題 et les idéogrammes Lean (改善, 現場, 行灯, 見える化, 宝).
- Le seul lien sortant est le dépôt GitHub. La page ne mentionne pas l'instance de production, qui est privée.

Hors périmètre :
- le choix de la licence du dépôt, qui sera traité séparément (la page ne se présente pas comme « open source » au sens juridique tant qu'il n'est pas fait) ;
- une version anglaise ;
- une démo en ligne ou un formulaire de contact ;
- toute modification de l'application Rails.

## Capabilities

### New Capabilities
- `landing-page` : la page de présentation publique et statique de Mondai (contenu, direction artistique, maquette animée, contraintes d'hébergement, d'accessibilité et de performance, publication par GitHub Pages).

### Modified Capabilities
_Aucune : l'application Rails et ses exigences ne changent pas._

## Impact

- Nouveau dossier `docs/` : HTML, CSS, JS natif, polices woff2 et licences OFL, aucune étape de build.
- Les tokens et les keyframes de `app/assets/stylesheets/base.css` sont copiés dans `docs/`. Cette copie devra être tenue à jour à la main si l'identité de l'application évolue.
- Réglages du dépôt GitHub : rendre le dépôt public et activer Pages sur `dev` et `/docs`. L'utilisateur s'en charge, ce n'est pas du code.
- `README.md` : ajout d'une mention de la landing page.
- Aucun effet sur l'application, son déploiement ou sa CI.
