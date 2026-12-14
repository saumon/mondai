# Spec Delta

## MODIFIED Requirements

### Requirement: Confidentialité des votes
L'application MUST ne jamais révéler à un utilisateur qui a voté sur un problème, ni le sens du vote d'un autre utilisateur.

#### Scenario: Votants non affichés
- **WHEN** un utilisateur consulte un problème ayant reçu des votes
- **THEN** la page ne contient l'adresse e-mail d'aucun votant, ne montre que les totaux, et le pseudo d'un votant n'y apparaît que sur les commentaires qu'il a lui-même publiés dans le fil, sans aucune indication de son vote
