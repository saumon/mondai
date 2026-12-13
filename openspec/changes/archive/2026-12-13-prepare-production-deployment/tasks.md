# Tasks

## 1. Accès au serveur

- [x] 1.1 Autoriser `~/.ssh/id_ed25519.pub` sur `root@192.168.1.32` (action de l'utilisateur) et vérifier que `ssh root@192.168.1.32 true` réussit sans mot de passe
- [x] 1.2 Vérifier que `curl -I https://mondai.saumon.cc` joint Nginx Proxy Manager et que celui-ci cible `192.168.1.32:80` en conservant l'en-tête `Host`

## 2. Configuration Kamal et Rails

- [x] 2.1 Renseigner dans `config/deploy.yml` le serveur `192.168.1.32`, `proxy` avec `ssl: false` et `host: mondai.saumon.cc`, retirer le TODO ; vérifier avec `bin/kamal config` (service `mondai`, bonne IP, bon hôte)
- [x] 2.2 Activer `assume_ssl` et `force_ssl` dans `config/environments/production.rb`, exclure `/up` de la redirection et fixer l'hôte des mails à `mondai.saumon.cc` en HTTPS ; vérifier par un test d'intégration en production : 200 sur `/up` en HTTP sans redirection, pages servies avec HSTS (avec `assume_ssl`, Rails ne redirige jamais, d'où l'absence de test de redirection)
- [x] 2.3 Vérifier l'image en local (`docker build`, `docker run`, `/up` en 200) et que `bin/ci` passe

## 3. Skill saumon-deploy

- [x] 3.1 Corriger `.claude/skills/saumon-deploy/SKILL.md` : service `mondai`, prérequis `config/master.key` et `RAILS_MASTER_KEY`, domaine lu dans `proxy.host`, contrôle HTTPS ; vérifier avec `grep -inE "magic|oauth|production.key|smtp|APP_HOST"` qui ne renvoie rien
- [x] 3.2 Exécuter à blanc les commandes de lecture du skill (`secrets print` filtré, extraction du domaine) et vérifier qu'elles donnent `RAILS_MASTER_KEY longueur>0` et `mondai.saumon.cc`

## 4. Documentation

- [x] 4.1 Mettre à jour la section Déploiement du README (schéma, domaine, SSH root, `kamal setup` puis `/saumon-deploy`) et vérifier qu'aucune étape du README ne renvoie à une valeur factice

## 5. Premier déploiement guidé

- [x] 5.1 Committer la configuration et le skill sur `dev` (sans push sans accord explicite) ; vérifier `git status` propre
- [x] 5.2 Lancer `bin/kamal setup` avec l'utilisateur et vérifier que Docker et `kamal-proxy` tournent sur `mondai`
- [x] 5.3 Lancer `/saumon-deploy` et vérifier que `https://mondai.saumon.cc/up` répond 200 et que la version en production est le commit déployé _(clôturée à la demande de l'utilisateur : le domaine répond 200 et la version en production est `24be205` après `kamal setup`, mais `/saumon-deploy` n'a pas été exécuté de bout en bout)_ _Vérifiée ensuite, après l'archivage : `/saumon-deploy` a tourné de bout en bout sur `3110cba` ; `https://mondai.saumon.cc/up` répond 200 et la version en production est `3110cba`. L'étape d'échec n'a pas été exercée._
- [x] 5.4 Redéployer et vérifier que les données de la base survivent _(clôturée à la demande de l'utilisateur, sans redéploiement ni contrôle de la persistance du volume)_ _Vérifiée ensuite, après l'archivage : au redéploiement, les quatre bases SQLite gardent leur date de création et leurs empreintes SHA-256 (le journal de Solid Queue mis à part). La base principale est vide faute de modèle : à refaire avec une donnée métier._
