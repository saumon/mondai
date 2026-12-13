# Proposal

## Why

Mondai a une image de production et une configuration Kamal générique, mais aucune qui vise le vrai serveur : `config/deploy.yml` contient encore l'IP factice `192.168.0.1`, aucun domaine, et le skill `/saumon-deploy` a été copié d'un autre projet (« Magic Manager ») dont les prérequis n'existent pas ici. Impossible aujourd'hui de déployer, ni de le faire de façon guidée et sûre.

## What Changes

- Cibler le serveur de production `192.168.1.32` (hôte `mondai`) avec l'utilisateur SSH `root`.
- Servir l'application sur le port 80 en HTTP derrière Nginx Proxy Manager, qui termine le TLS et redirige vers `https://mondai.saumon.cc`. Kamal ne gère pas de certificat.
- Faire reconnaître à Rails qu'il est derrière un proxy TLS (`assume_ssl`, `force_ssl`), sans casser le contrôle de santé `/up`, et utiliser le domaine dans les liens des mails.
- Corriger le skill `/saumon-deploy` pour Mondai : nom du service, secrets réellement utilisés (`RAILS_MASTER_KEY` seul), lecture du domaine, contrôle HTTPS via le domaine public, suppression des références à l'autre projet.
- Mettre à jour la section Déploiement du README et décrire la procédure du premier déploiement (accès SSH, `kamal setup`, premier `/saumon-deploy`).

## Capabilities

### New Capabilities

### Modified Capabilities
- `deployment`: ajoute l'exigence d'un accès public par domaine HTTPS derrière un reverse proxy TLS externe, et celle d'un déploiement vérifié de bout en bout (version et réponse du domaine public).

## Impact

- `config/deploy.yml`, `config/environments/production.rb`, `README.md`.
- `.claude/skills/saumon-deploy/SKILL.md` (à committer, car le skill exige un arbre propre).
- `openspec/specs/deployment`.
- Serveur `mondai` : Docker installé par `kamal setup`, volume `mondai_storage`, `kamal-proxy` sur le port 80.
- Hors périmètre : configuration de Nginx Proxy Manager et du DNS (déjà faite), sauvegarde des bases SQLite, plusieurs serveurs, environnement de préproduction.
