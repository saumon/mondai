# Spec Delta

## ADDED Requirements

### Requirement: Restriction d'inscription par nom de domaine
Lorsque la restriction est active, l'application SHALL refuser `POST /sign_up` dont l'adresse e-mail n'a pas exactement pour domaine l'un des domaines autorisés (comparaison insensible à la casse, sans sous-domaines). Le refus MUST afficher une alerte générique en français qui ne révèle pas la liste des domaines. Quand la restriction est inactive, tout domaine est accepté.

#### Scenario: Domaine autorisé
- **WHEN** la restriction est active avec le domaine « exemple.fr » et un visiteur soumet un `POST /sign_up` valide avec « alice@Exemple.fr »
- **THEN** le compte est créé

#### Scenario: Domaine non autorisé
- **WHEN** la restriction est active avec le domaine « exemple.fr » et un visiteur soumet un `POST /sign_up` valide avec « alice@autre.org »
- **THEN** aucun compte n'est créé et le formulaire est affiché de nouveau avec une alerte générique qui ne cite aucun domaine autorisé

#### Scenario: Sous-domaine
- **WHEN** la restriction est active avec le domaine « exemple.fr » et un visiteur soumet un `POST /sign_up` valide avec « alice@mail.exemple.fr »
- **THEN** aucun compte n'est créé

#### Scenario: Plusieurs domaines autorisés
- **WHEN** la restriction est active avec les domaines « exemple.fr » et « exemple.org » et un visiteur s'inscrit avec « bob@exemple.org »
- **THEN** le compte est créé

#### Scenario: Restriction inactive
- **WHEN** la restriction est inactive et un visiteur s'inscrit avec « alice@autre.org »
- **THEN** le compte est créé

#### Scenario: Liste vide
- **WHEN** la restriction est active sans aucun domaine, qu'au moins un compte existe et qu'un visiteur soumet un `POST /sign_up` valide
- **THEN** aucun compte n'est créé

### Requirement: Premier compte exempté de la restriction
L'application MUST laisser le tout premier compte s'inscrire quel que soit son domaine, même si la restriction est active, afin que l'application ait toujours un premier administrateur. Ce compte est administrateur selon la règle du premier compte.

#### Scenario: Première inscription avec restriction active
- **WHEN** la restriction est active avec le domaine « exemple.fr », aucun compte n'existe et un visiteur s'inscrit avec « alice@autre.org »
- **THEN** le compte est créé et il est administrateur

### Requirement: Comptes existants non affectés par la restriction
L'activation ou la modification de la restriction MUST ne supprimer, désactiver ni déconnecter aucun compte existant, quel que soit son domaine, et ne pas l'empêcher de se connecter.

#### Scenario: Compte hors liste après activation
- **WHEN** la restriction est activée avec une liste qui exclut le domaine d'un compte existant
- **THEN** ce compte garde sa session et peut se reconnecter via `/session/new`
