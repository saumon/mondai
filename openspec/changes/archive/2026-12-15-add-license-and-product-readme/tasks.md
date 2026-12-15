# Tasks

## 1. CI verte

- [x] 1.1 Retirer `gem "image_processing"` du `Gemfile` et lancer `bundle install` ; vérifier que `Gemfile.lock` ne contient plus `image_processing` et que `bin/rails test` passe
- [x] 1.2 Dans `config/ci.rb`, passer l'étape d'audit des gems à `bin/bundler-audit check --update` ; vérifier que `bin/ci` télécharge les avis récents et passe, et qu'en remettant temporairement `image_processing` 1.14.0 l'audit local échoue (puis le retirer de nouveau)
- [x] 1.3 Mettre à jour la section *Tests et contrôles qualité* du README si la commande d'audit y est décrite ; vérifier que la description correspond à `config/ci.rb`

## 2. Licence

- [x] 2.1 Créer `LICENSE` à partir du `LICENSE` de `saumon/lockswap` (`gh api repos/saumon/lockswap/contents/LICENSE`) ; vérifier avec `cmp` que le fichier est identique octet pour octet à celui de lockswap

## 3. Déploiement

- [x] 3.1 Créer `docs/deployment.md` avec les éléments propres à l'instance de l'auteur, repris de la section *Déploiement* actuelle du README (Nginx Proxy Manager, TLS, `proxy.ssl: false`, registre local, première installation, `/saumon-deploy`, vérification locale de l'image) ; vérifier que chaque fait correspond à `config/deploy.yml`, `.kamal/secrets` et `config/environments/production.rb`

## 4. README

- [x] 4.1 Prendre la capture `docs/images/top.png` (Top avec les seeds de développement, environ 1 200 px de large) avec un script Selenium jetable du scratchpad ; vérifier visuellement qu'elle ne montre que des données de démonstration
- [x] 4.2 Réécrire `README.md` selon le plan de `design.md` (en-tête centré, accroche, badges, liens rapides, capture, Pourquoi Mondai, Fonctionnalités, Démarrage rapide, Construit avec l'IA, Pile technique, Langue et fuseau horaire, Tests et contrôles qualité, Déploiement générique avec renvoi vers `docs/deployment.md`, Landing page, Licence avec l'e-mail de contact) ; vérifier chaque fait dans le code (versions, commandes, comptes de démo, chemins) et que chaque lien et ancre fonctionne dans l'aperçu Markdown de GitHub (`gh api markdown` ou relecture après push)
- [x] 4.3 Vérifier que chaque badge correspond à la source indiquée dans `design.md`, et que le badge CI ne sera publié qu'avec une CI verte

## 5. Landing page

- [x] 5.1 Dans `docs/index.html`, ajouter à la section « Chez vous » le paragraphe sur la licence (usage non commercial gratuit, licence commerciale pour les entreprises sur demande, lien `mailto:gregoire.baudrimont@gmail.com`), ajouter la licence au pied de page et renommer `id="open-source"` en `id="chez-vous"` ; vérifier dans Chrome headless que les liens sortants ne mènent qu'au dépôt ou à l'adresse e-mail, que « open source » n'apparaît plus, que le nouveau lien fait au moins 44 px de haut avec un focus visible, et qu'aucun débordement n'apparaît entre 360 et 1 920 px

## 6. Skill `saumon-finish`

- [x] 6.1 Mettre à jour `.claude/skills/saumon-finish/SKILL.md` : nouveau plan du README, règle de rédaction « orienté produit mais factuel », table « Où écrire quoi » complétée (Fonctionnalités, Construit avec l'IA, Licence, Landing page, `docs/deployment.md`), règle des badges adossée à leurs sources ; vérifier à la relecture que les étapes de vérification, de commit et de push n'ont pas changé, et que le nouveau README respecte chaque règle du skill

## 7. Intégration

- [x] 7.1 Lancer `bin/ci` et vérifier qu'il passe

## Workflow follow-up

- Après le push, vérifier que la CI GitHub est verte sur `dev`, que le badge CI s'affiche en « passing » et que la landing en ligne mentionne la licence.
- Archiver le change une fois ces vérifications faites.
