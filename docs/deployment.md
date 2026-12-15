# Déploiement de l'instance de l'auteur

Ce document décrit l'instance de Mondai que l'auteur fait tourner sur son réseau. Pour le déploiement générique d'une instance, voir la section *Déploiement* du [README](../README.md).

## Architecture

Mondai se déploie avec [Kamal](https://kamal-deploy.org) sur un serveur unique (`mondai`, `192.168.1.32`, utilisateur SSH `root`). Les bases SQLite de production sont dans `/rails/storage`, monté sur le volume Docker `mondai_storage` : elles survivent aux redéploiements. SQLite limite le déploiement à un seul serveur. Les migrations s'appliquent au démarrage du conteneur (`bin/rails db:prepare`).

```
Navigateur --https--> Nginx Proxy Manager --http:80--> kamal-proxy --> Rails
            mondai.saumon.cc   (TLS, redirection)      (host: mondai.saumon.cc)
```

Nginx Proxy Manager termine le TLS pour `https://mondai.saumon.cc` et transmet en HTTP au port 80 du serveur. Kamal ne gère donc aucun certificat (`proxy.ssl: false` dans `config/deploy.yml`) et ne répond que pour le nom `mondai.saumon.cc` : un accès par l'adresse IP n'atteint pas l'application. En contrepartie, Rails est configuré avec `assume_ssl` et `force_ssl` (`config/environments/production.rb`), `/up` étant exclu de la redirection. Les liens absolus des mails utilisent `https://mondai.saumon.cc`.

L'image est publiée dans le registre local de Kamal (`localhost:5555`, via tunnel SSH) : aucun compte de registre n'est nécessaire.

## Secrets

Les secrets ne sont jamais écrits dans le dépôt : `.kamal/secrets` ne contient que des références (`RAILS_MASTER_KEY` est lu dans `config/master.key`, ignoré par git). Conservez `config/master.key` en lieu sûr : sans elle, les credentials chiffrés sont illisibles.

## Première installation (une seule fois)

1. Autorisez votre clé SSH sur `root@192.168.1.32` et vérifiez : `ssh root@192.168.1.32 true`.
2. Committez la configuration, puis installez Docker et le proxy sur le serveur : `bin/kamal setup` (déploie aussi la version courante).
3. Vérifiez `https://mondai.saumon.cc/up`.

## Déploiements suivants

Lancez `bin/ci`, committez, puis `/saumon-deploy` dans Claude Code. Le skill contrôle l'état local, montre les commits qui partent, demande confirmation, exécute `bin/kamal deploy` et vérifie `https://mondai.saumon.cc/up`. Sans le skill : `bin/kamal deploy`.

## Historique

La migration `AddPseudoToUsers` a supprimé tous les comptes et toutes les sessions existants lors de son déploiement, le pseudo étant devenu obligatoire.
