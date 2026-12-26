# Identités et rôles Azure — GRP01

Source : `attributions-roles.csv`, export du portail (`rg-atlaslog-grp01` → Contrôle d'accès (IAM) → Attributions de rôles → Télécharger), le 26/12/2026.
Masqués : ID d'abonnement, domaine du tenant, compte Microsoft personnel. Les ID d'objet et d'attribution ont été retirés. Les ID de rôles intégrés (publics) sont conservés.

## Attributions de rôles

| Identité | Type | Rôle | Portée | Condition / usage |
|---|---|---|---|---|
| Salma Filahi (compte Microsoft personnel) | Utilisateur | Propriétaire | Abonnement | Compte propriétaire de l'abonnement étudiant, **réservé aux opérations d'abonnement**, jamais au travail quotidien |
| ADM-salma-filahi grp01 (`adm.salma.filahi`) | Utilisateur | Propriétaire | Abonnement | **Condition** : ne peut ni attribuer ni retirer les rôles Propriétaire, Administrateur de l'accès utilisateur et Administrateur RBAC (pas d'escalade de privilèges) |
| Salma Filahi - grp01 (`salma.filahi`) | Utilisateur | Contributeur | `rg-atlaslog-grp01` | Compte quotidien : gère les ressources du projet, **ne peut pas attribuer de rôles** |
| Salma Filahi - grp01 (`salma.filahi`) | Utilisateur | Lecteur | Abonnement | Lecture seule pour l'audit Prowler (S5, S7) |
| Aymen Idrissi (`aymen.idrissi`) | Utilisateur | Lecteur | `rg-atlaslog-grp01` | Consultation des ressources |
| Aymen Idrissi (`aymen.idrissi`) | Utilisateur | Administrateur RBAC | `rg-atlaslog-grp01` | **Condition** : peut seulement attribuer ou retirer Lecteur et Lecteur Log Analytics, à des utilisateurs ou des groupes |
| grp01-audit | Groupe | Lecteur | `rg-atlaslog-grp01` | Accès en lecture pour les auditeurs, géré par appartenance au groupe |

Les rôles donnés aux identités managées (stockage, flow logs) sont attribués sur des portées plus étroites (coffre, conteneur) et n'apparaissent pas dans cet export du groupe de ressources.

## Moindre privilège : ce que montre l'export

- **Comptes séparés** : propriétaire, administration et usage quotidien sont trois comptes distincts. Le compte quotidien n'a que Contributeur sur le groupe de ressources du projet.
- **Pas d'escalade** : les deux délégations d'administration des rôles (ADM et Aymen) sont **conditionnées** et ne permettent pas d'obtenir un rôle plus élevé.
- **Portée minimale** : aucun membre du groupe n'a de rôle d'écriture à l'échelle de l'abonnement, à part les deux comptes Propriétaire.
- **Comptes nominatifs** au format `prenom.nom`, MFA (Authenticator) sur chaque compte, paramètres de sécurité par défaut activés.

## Points d'attention

- Le compte Microsoft personnel est Propriétaire sans condition : c'est inévitable pour un abonnement Azure for Students. Il est protégé par la vérification en deux étapes du compte Microsoft et n'est utilisé que pour les opérations d'abonnement.
- Retirer les attributions d'Aymen et du groupe `grp01-audit` à la fin du projet.

La partie Active Directory et les groupes Entra `grp01-*` sont documentés dans `partie5-identite/` (Membre 3).
