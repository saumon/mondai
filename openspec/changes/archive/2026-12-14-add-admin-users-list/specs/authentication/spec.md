# Spec Delta

## ADDED Requirements

### Requirement: Premier compte administrateur
L'application SHALL donner le rôle d'administrateur au compte créé lorsque aucun autre compte n'existe. Tout compte créé ensuite MUST ne pas être administrateur. Le rôle n'est jamais choisi par le visiteur au moment de l'inscription.

#### Scenario: Toute première inscription
- **WHEN** un visiteur réussit `POST /sign_up` alors qu'aucun compte n'existe
- **THEN** le compte créé est administrateur

#### Scenario: Inscriptions suivantes
- **WHEN** un visiteur réussit `POST /sign_up` alors qu'au moins un compte existe déjà
- **THEN** le compte créé n'est pas administrateur

#### Scenario: Rôle demandé dans le formulaire
- **WHEN** un visiteur soumet `POST /sign_up` en ajoutant un paramètre demandant le rôle d'administrateur, alors qu'un compte existe déjà
- **THEN** le compte créé n'est pas administrateur

#### Scenario: Inscriptions simultanées sur une base vide
- **WHEN** deux visiteurs s'inscrivent au même moment alors qu'aucun compte n'existe
- **THEN** un seul des deux comptes créés est administrateur

### Requirement: Administrateur des comptes existants
Lors de la mise en place du rôle sur une base qui contient déjà des comptes, l'application SHALL rendre administrateur le compte créé en premier, et lui seul.

#### Scenario: Base déjà peuplée
- **WHEN** le rôle d'administrateur est mis en place sur une base contenant plusieurs comptes
- **THEN** le compte le plus ancien est administrateur et aucun autre ne l'est

#### Scenario: Base vide
- **WHEN** le rôle d'administrateur est mis en place sur une base sans compte
- **THEN** aucun compte n'est créé ; le premier inscrit deviendra administrateur
