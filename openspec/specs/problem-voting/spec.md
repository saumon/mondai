# problem-voting Specification

## Purpose

Permet aux salariés connectés de soutenir ou de contester les problèmes signalés par leurs collègues, afin de faire ressortir ceux qui concernent le plus de monde, sans jamais exposer qui a voté quoi.

## Requirements

### Requirement: Vote sur un problème
L'application SHALL permettre à un utilisateur connecté de voter +1 ou −1 sur un problème publié par un autre utilisateur, par `PUT /problems/:id/vote`. Un utilisateur MUST avoir au plus un vote par problème.

#### Scenario: Premier vote
- **WHEN** un utilisateur connecté envoie un vote +1 sur le problème d'un autre utilisateur
- **THEN** son vote est enregistré et le score du problème augmente de 1

#### Scenario: Vote négatif
- **WHEN** un utilisateur connecté envoie un vote −1 sur le problème d'un autre utilisateur
- **THEN** son vote est enregistré et le score du problème diminue de 1

#### Scenario: Un seul vote par personne
- **WHEN** un utilisateur qui a déjà voté +1 envoie de nouveau un vote +1 sur le même problème
- **THEN** il n'a toujours qu'un seul vote sur ce problème et le score ne change pas

#### Scenario: Valeur invalide
- **WHEN** un utilisateur envoie un vote dont la valeur n'est ni +1 ni −1
- **THEN** aucun vote n'est enregistré ni modifié

#### Scenario: Visiteur non connecté
- **WHEN** un visiteur non connecté envoie un vote
- **THEN** l'application le redirige vers `/session/new` sans enregistrer de vote

### Requirement: Changement et annulation du vote
L'application SHALL permettre à un utilisateur de remplacer son vote par la valeur opposée, et de l'annuler par `DELETE /problems/:id/vote`.

#### Scenario: Changement d'avis
- **WHEN** un utilisateur qui a voté +1 envoie un vote −1 sur le même problème
- **THEN** son vote devient −1 et le score du problème diminue de 2

#### Scenario: Annulation
- **WHEN** un utilisateur qui a voté annule son vote
- **THEN** son vote est supprimé et le score du problème revient à sa valeur sans ce vote

#### Scenario: Annulation sans vote
- **WHEN** un utilisateur qui n'a pas voté demande l'annulation de son vote
- **THEN** rien ne change et aucune erreur n'est affichée

### Requirement: Pas de vote sur son propre problème
L'application SHALL refuser qu'un utilisateur vote sur un problème qu'il a publié, qu'il soit signé ou anonyme. Un problème MUST donc démarrer avec un score de 0.

#### Scenario: Tentative sur son propre problème
- **WHEN** l'auteur d'un problème envoie un vote sur ce problème
- **THEN** aucun vote n'est enregistré et le score reste inchangé

#### Scenario: Boutons absents
- **WHEN** l'auteur consulte son propre problème
- **THEN** les boutons de vote ne lui sont pas proposés

#### Scenario: Nouveau problème
- **WHEN** un problème vient d'être publié
- **THEN** son score est 0, avec 0 vote pour et 0 vote contre

### Requirement: Score et décompte affichés
L'application SHALL afficher pour chaque problème son score (nombre de votes +1 moins nombre de votes −1) ainsi que le nombre de votes pour et le nombre de votes contre, et MUST indiquer à l'utilisateur connecté le vote qu'il a lui-même émis.

#### Scenario: Décompte
- **WHEN** un problème a reçu 15 votes +1 et 3 votes −1
- **THEN** il affiche un score de 12, avec 15 votes pour et 3 contre

#### Scenario: Mon vote mis en évidence
- **WHEN** un utilisateur qui a voté +1 sur un problème consulte la liste ou le détail
- **THEN** le bouton +1 de ce problème est mis en évidence pour lui

### Requirement: Confidentialité des votes
L'application MUST ne jamais révéler à un utilisateur qui a voté sur un problème, ni le sens du vote d'un autre utilisateur.

#### Scenario: Votants non affichés
- **WHEN** un utilisateur consulte un problème ayant reçu des votes
- **THEN** la page ne contient l'adresse e-mail d'aucun votant, ne montre que les totaux, et le pseudo d'un votant n'y apparaît que sur les commentaires qu'il a lui-même publiés dans le fil, sans aucune indication de son vote

### Requirement: Vote sans rechargement de page
Lorsque le navigateur le permet, un vote, un changement de vote ou une annulation SHALL mettre à jour le problème concerné (boutons, score, nombres de votes pour et contre) sans recharger la page ni changer la position de lecture, et MUST afficher un message de confirmation en français, annoncé aux technologies d'assistance puis masqué automatiquement. Sans JavaScript, le vote MUST continuer de fonctionner par rechargement de la page.

#### Scenario: Vote pour
- **WHEN** un utilisateur connecté vote +1 sur un problème depuis la liste
- **THEN** la page n'est pas rechargée, le bouton 賛 de ce problème est mis en évidence, son score et ses décomptes sont mis à jour, et le message « Sceau apposé : vous soutenez ce problème. » s'affiche

#### Scenario: Vote contre
- **WHEN** un utilisateur connecté vote −1 sur un problème
- **THEN** le problème est mis à jour sans rechargement et le message « Contestation enregistrée. » s'affiche

#### Scenario: Annulation
- **WHEN** un utilisateur annule son vote en cliquant de nouveau sur le bouton mis en évidence
- **THEN** le problème est mis à jour sans rechargement et le message « Vote retiré. » s'affiche

#### Scenario: Vote refusé
- **WHEN** un utilisateur tente de voter sur son propre problème ou envoie une valeur invalide
- **THEN** rien n'est enregistré, le problème reste inchangé et un message d'erreur en français s'affiche

#### Scenario: Sans JavaScript
- **WHEN** un utilisateur vote alors que JavaScript est désactivé
- **THEN** son vote est enregistré et il revient sur la page d'où il a voté, à jour
