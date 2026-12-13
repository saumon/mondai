# localization Specification

## Purpose

Définit la langue et le fuseau horaire dans lesquels Mondai s'adresse à ses utilisateurs : l'application est entièrement en français et affiche les heures à l'heure de Paris.

## Requirements

### Requirement: Français comme unique langue
L'application SHALL utiliser le français comme langue par défaut et comme seule langue disponible.

#### Scenario: Langue par défaut
- **WHEN** un visiteur affiche une page sans indiquer de langue
- **THEN** la page est rendue en français et la balise `html` porte l'attribut `lang="fr"`

#### Scenario: Langue non disponible demandée
- **WHEN** une langue autre que le français est demandée
- **THEN** l'application n'active pas cette langue et continue de répondre en français

### Requirement: Messages du framework traduits
Les messages produits par le framework (erreurs de validation, noms des jours et des mois, formats de date et de nombre) MUST être affichés en français.

#### Scenario: Message de validation
- **WHEN** une donnée obligatoire est absente lors d'une validation
- **THEN** le message d'erreur est rédigé en français

#### Scenario: Date affichée
- **WHEN** une date est formatée pour l'affichage avec le format long
- **THEN** le nom du mois apparaît en français

### Requirement: Textes de l'interface externalisés
Tout texte affiché par l'interface SHALL provenir des fichiers de traduction, et non être écrit en dur dans les vues.

#### Scenario: Clé de traduction manquante
- **WHEN** une vue utilise une clé de traduction absente des fichiers de traduction
- **THEN** la suite de tests échoue en signalant la clé manquante

### Requirement: Fuseau horaire Europe/Paris
L'application SHALL présenter les dates et heures dans le fuseau `Europe/Paris`, tout en les stockant en UTC.

#### Scenario: Affichage d'un horodatage
- **WHEN** un horodatage enregistré à 12:00 UTC en hiver est affiché
- **THEN** il apparaît comme 13:00, heure de Paris

#### Scenario: Stockage
- **WHEN** un horodatage est enregistré en base
- **THEN** sa valeur stockée est exprimée en UTC
