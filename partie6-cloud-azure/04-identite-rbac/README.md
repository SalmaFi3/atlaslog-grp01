# Identités et rôles Azure — GRP01

À compléter avec l'export des attributions de rôles du groupe de ressources (portail → `rg-atlaslog-grp01` → Contrôle d'accès (IAM) → Attributions de rôles → Télécharger), après masquage des adresses e-mail et des ID d'objet.

Principes appliqués :
- Comptes nominatifs `prenom.nom`, MFA (Authenticator) sur chaque compte, paramètres de sécurité par défaut activés.
- Compte quotidien `salma.filahi` : **Contributeur limité à `rg-atlaslog-grp01`**, ne peut pas attribuer de rôles.
- Compte d'administration séparé `adm.salma.filahi` : Propriétaire avec **condition** interdisant d'attribuer les rôles Propriétaire, Administrateur de l'accès utilisateur et Administrateur RBAC.
- Accès aux données du coffre par rôles RBAC dédiés ; élévations temporaires retirées après usage.

La partie Active Directory et les groupes Entra `grp01-*` sont documentés dans `partie5-identite/` (Membre 3).
