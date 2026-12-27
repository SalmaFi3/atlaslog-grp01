# Politiques Zero Trust - GRP01 (challenge P1)

Ces politiques décrivent la cible. La colonne « en place » indique ce qui est déjà appliqué.

| Critère | 1. Admin vers contrôleur de domaine | 2. Développeur vers base de données | 3. Utilisateur vers stockage cloud |
|---|---|---|---|
| Qui | Compte adm-prenom.nom uniquement | Développeur nommé, compte personnel | Utilisateur Entra ID d'un groupe autorisé |
| Quoi | Administration de atl-dc-GRP01 | Base de l'application sur atl-db, droits minimaux | Lecture des documents nécessaires |
| Depuis où | Réseau privé WireGuard | Réseau privé WireGuard | Portail ou API en HTTPS |
| Quel appareil | Poste d'administration du groupe | Poste du groupe | Poste du groupe |
| Quel état | Agent de supervision actif, poste à jour | Poste à jour, antivirus actif | MFA validé, poste à jour |
| En place | Compte adm séparé, réseau WireGuard | Non vérifié | MFA (Security defaults) |

Principe : refus par défaut, moindre privilège, accès journalisé.
Limite : le contrôle de l'état du poste n'est pas automatisé.
