# quality-gates Specification

## Purpose

Définit les contrôles automatiques (style, sécurité, tests) que tout changement de Mondai doit passer avant d'être fusionné, en local comme sur l'intégration continue.

## Requirements

### Requirement: Contrôles exécutables en local
Le projet SHALL fournir une commande unique qui exécute en local tous les contrôles qualité et qui termine en erreur si l'un d'eux échoue.

#### Scenario: Tous les contrôles passent
- **WHEN** un développeur lance la commande de contrôle local sur un dépôt sans défaut
- **THEN** chaque étape est signalée comme réussie et la commande termine avec le code 0

#### Scenario: Un contrôle échoue
- **WHEN** une étape de la commande de contrôle local échoue
- **THEN** l'étape est signalée en échec et la commande termine avec un code non nul

### Requirement: Contrôles exécutés sur l'intégration continue
Les contrôles qualité MUST s'exécuter automatiquement sur GitHub pour chaque pull request et pour chaque push sur la branche principale.

#### Scenario: Ouverture d'une pull request
- **WHEN** une pull request est ouverte ou mise à jour
- **THEN** les contrôles de style, de sécurité et de tests s'exécutent et leur résultat est rapporté sur la pull request

### Requirement: Couverture des contrôles
Les contrôles qualité SHALL couvrir le style du code Ruby, l'analyse statique de sécurité de l'application, les vulnérabilités connues des dépendances Ruby et JavaScript, et l'ensemble des tests automatisés, y compris les tests système.

#### Scenario: Dépendance vulnérable
- **WHEN** une dépendance présente une vulnérabilité publiée
- **THEN** le contrôle de sécurité des dépendances échoue

#### Scenario: Écart de style
- **WHEN** du code Ruby enfreint les règles de style du projet
- **THEN** le contrôle de style échoue

#### Scenario: Test en échec
- **WHEN** un test automatisé échoue
- **THEN** le contrôle des tests échoue

### Requirement: Mises à jour des dépendances proposées
Le projet SHALL recevoir automatiquement des propositions de mise à jour pour ses dépendances Ruby et pour les actions de l'intégration continue.

#### Scenario: Nouvelle version disponible
- **WHEN** une nouvelle version d'une dépendance suivie est publiée
- **THEN** une pull request de mise à jour est proposée automatiquement
