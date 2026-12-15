# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Lien unique vers le dépôt GitHub`
- TO: `### Requirement: Liens sortants limités au dépôt et au contact`

## MODIFIED Requirements

### Requirement: Liens sortants limités au dépôt et au contact
Les liens sortants de la landing page SHALL mener uniquement au dépôt https://github.com/saumon/mondai ou à l'adresse e-mail de demande de licence commerciale, gregoire.baudrimont@gmail.com. La page MUST ne contenir aucun lien vers une instance de Mondai en service ni mentionner son adresse.

#### Scenario: Appel à l'action
- **WHEN** un visiteur active un appel à l'action de la page
- **THEN** il est mené vers https://github.com/saumon/mondai

#### Scenario: Liens sortants autorisés
- **WHEN** on examine les liens de la landing page qui sortent de la page
- **THEN** chacun mène soit à https://github.com/saumon/mondai, soit à `mailto:gregoire.baudrimont@gmail.com`

#### Scenario: Aucune instance en service
- **WHEN** on examine le contenu de la landing page
- **THEN** elle ne contient aucun lien vers une instance de Mondai en service et ne mentionne l'adresse d'aucune instance

## ADDED Requirements

### Requirement: Mention de la licence
La landing page SHALL indiquer que Mondai est distribué sous la licence PolyForm Noncommercial 1.0.0, que l'usage non commercial est gratuit et que les entreprises obtiennent une licence commerciale sur demande par e-mail. La page MUST ne jamais présenter Mondai comme un logiciel open source.

#### Scenario: Section auto-hébergement
- **WHEN** un visiteur lit la section sur l'hébergement de Mondai
- **THEN** il apprend que l'usage non commercial (particuliers, associations, établissements d'enseignement, administrations) est gratuit, et qu'une entreprise doit demander une licence commerciale par e-mail, avec un lien vers l'adresse de contact

#### Scenario: Pied de page
- **WHEN** un visiteur lit le pied de page
- **THEN** il y trouve le nom de la licence, PolyForm Noncommercial 1.0.0

#### Scenario: Pas d'« open source »
- **WHEN** on examine le texte de la landing page
- **THEN** l'expression « open source » n'y figure pas
