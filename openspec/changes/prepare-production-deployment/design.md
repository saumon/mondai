# Design

## Context

Voir proposal.md pour la motivation. État actuel : `config/deploy.yml` est le modèle généré par Rails 8.1 (IP `192.168.0.1`, `proxy` commenté, registre `localhost:5555`, secret `RAILS_MASTER_KEY` lu dans `config/master.key`). Les credentials sont dans un seul `config/credentials.yml.enc`, sans fichier par environnement. Le serveur `mondai` (`192.168.1.32`) est sur le réseau local ; le TLS est terminé en amont par Nginx Proxy Manager pour `mondai.saumon.cc`. Kamal est en version 2.12.

```
Navigateur --https--> Nginx Proxy Manager --http:80--> kamal-proxy --> Rails (Thruster/Puma)
                                                          host: mondai.saumon.cc
                                  GET /up (HTTP, interne) -----^
```

## Goals / Non-Goals

**Goals:**
- Un `kamal deploy` fonctionnel vers `mondai`, sans secret dans le dépôt.
- Un skill `/saumon-deploy` correct pour Mondai, utilisable après un `kamal setup` fait une fois à la main.

**Non-Goals:**
- Gérer Nginx Proxy Manager, le DNS ou les certificats.
- Sauvegardes SQLite, multi-serveurs, préproduction.

## Decisions

- **`proxy.ssl: false`, `proxy.host: mondai.saumon.cc`.** Let's Encrypt est impossible (serveur non exposé) et inutile (TLS en amont). Avec `ssl: false`, kamal-proxy transmet `X-Forwarded-For` et `X-Forwarded-Proto`. Le `host` limite le routage à ce nom : un accès par IP n'atteint pas l'application. Alternative écartée : `ssl: true`, qui échouerait au défi ACME.
- **`assume_ssl` et `force_ssl` activés, `/up` exclu de la redirection.** Le healthcheck de Kamal passe en HTTP ; sans exclusion il recevrait un 301 et tout déploiement échouerait. Alternative : ne pas activer `force_ssl` et s'en remettre à Nginx Proxy Manager ; écartée, car cookies sécurisés et HSTS sont voulus.
- **Registre `localhost:5555` conservé.** Registre local de Kamal via tunnel SSH : aucun compte externe pour un serveur unique. Alternative : GHCR ou Docker Hub, plus de secrets pour aucun gain ici.
- **Utilisateur SSH `root`** (défaut de Kamal), donc pas de section `ssh.user`. Les clés SSH ne sont pas gérées par ce changement.
- **Hôte des mails** : `mondai.saumon.cc` avec le protocole `https`.
- **Premier déploiement avec `kamal setup`, hors skill.** Il installe Docker et démarre le proxy sur un serveur vierge. Le skill l'interdit volontairement pour les déploiements courants et le README documente cette étape. Alternative : l'autoriser dans le skill, écartée pour garder un skill sans effet sur la configuration du serveur.
- **Corrections du skill.** Service `mondai` dans le filtre de logs ; prérequis réduits à `config/master.key`, Docker et le secret `RAILS_MASTER_KEY` ; domaine lu dans `proxy.host` de `config/deploy.yml` ; contrôle sur `https://<domaine>/up` ; toute mention de l'autre projet, de `CLAUDE_CODE_OAUTH_TOKEN`, du fichier de clé de production et du mot de passe SMTP supprimée. Le skill est committé pour que l'arbre propre qu'il exige soit atteignable.

## Risks / Trade-offs

- [Clé SSH root non autorisée sur `mondai`] → tâche explicite avec test `ssh root@192.168.1.32 true`, avant tout `kamal setup`.
- [Données SQLite perdues si le volume est supprimé] → `bin/kamal remove` et `setup` restent interdits dans le skill ; sauvegardes hors périmètre, à traiter plus tard.
- [`force_ssl` mal combiné au proxy] → vérification de `/up` en HTTP interne puis du domaine en HTTPS dès le premier déploiement.
- [Nginx Proxy Manager qui ne transmet pas l'en-tête Host d'origine] → `assume_ssl` rend Rails indépendant de `X-Forwarded-Proto`, mais le routage de kamal-proxy dépend de `Host`. À vérifier au premier déploiement.

## Migration Plan

1. Autoriser la clé SSH sur `root@mondai`.
2. Appliquer la configuration, committer, puis `bin/kamal setup` une fois.
3. Déploiements suivants avec `/saumon-deploy`.
4. Retour arrière : `bin/kamal rollback <version>` proposé par le skill après un échec constaté.
