# Proposal

## Why

Le dépôt est désormais public et sa landing page est en ligne, mais il n'a pas de licence : personne ne sait ce qu'il a le droit de faire du code. Son README décrit surtout l'installation de son auteur au lieu de présenter le produit, et la CI GitHub échoue à cause de deux failles critiques dans une gem inutilisée, ce qui empêche d'afficher un badge CI honnête.

## What Changes

- **CI verte** : retrait de la gem `image_processing` (inutilisée, deux failles critiques), et mise à jour de la base d'avis de sécurité à chaque `bin/ci`, pour que le contrôle local détecte les mêmes failles que la CI GitHub.
- **Licence** : ajout d'un fichier `LICENSE` identique à celui du dépôt `saumon/lockswap` (PolyForm Noncommercial 1.0.0, avec sa ligne `Required Notice`). L'usage non commercial est libre ; les entreprises obtiennent une licence commerciale sur demande, par e-mail à gregoire.baudrimont@gmail.com.
- **README** réécrit en français, orienté produit : en-tête centré avec le logo-sceau, accroche, badges vérifiables, liens rapides, capture d'écran, « Pourquoi Mondai », fonctionnalités, démarrage rapide, section « Construit avec l'IA » (Spec-Driven Development avec OpenSpec), pile technique, tests, déploiement générique, landing page et licence.
- **Déploiement** : les détails de l'infrastructure de l'auteur (Nginx Proxy Manager, registre local, skill `/saumon-deploy`) quittent le README pour `docs/deployment.md`.
- **Landing page** : mention de la licence, de la gratuité pour un usage non commercial et de la licence commerciale sur demande, avec un lien `mailto:`.
- **Skill `saumon-finish`** : son plan de README et ses règles de rédaction suivent le nouveau README.

Hors périmètre :
- tout changement de comportement de l'application ;
- une version anglaise du README ou de la landing ;
- un site de documentation au-delà de `docs/deployment.md`.

## Capabilities

### New Capabilities
_Aucune._

### Modified Capabilities
- `landing-page` : le lien `mailto:` de demande de licence commerciale s'ajoute au lien vers le dépôt, et la page doit mentionner la licence et ses conditions.

## Impact

- `Gemfile`, `Gemfile.lock` (retrait d'`image_processing`), `config/ci.rb` (audit avec mise à jour de la base d'avis).
- Nouveaux fichiers : `LICENSE`, `docs/deployment.md`, `docs/images/` (capture d'écran du README).
- `README.md` réécrit.
- `docs/index.html` et `docs/assets/landing.css` (mention de la licence).
- `.claude/skills/saumon-finish/SKILL.md`.
- L'adresse e-mail de contact devient publique, dans le dépôt et sur la landing.
- GitHub continuera d'afficher la licence comme « Other » : PolyForm Noncommercial n'est pas reconnue par sa détection automatique.
