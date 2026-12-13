# Spec Delta

## ADDED Requirements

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
