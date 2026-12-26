# AtlasLog — Projet intégrateur GRP01

Projet intégrateur du module **Sécurité des infrastructures et Cloud** (2ACI INFO, 2026-2027).
Sécurisation de l'infrastructure hybride de la PME fictive AtlasLog : VM sur les postes des membres + compte cloud Microsoft Azure.

> **Dépôt privé.** Il contient les configurations, les scripts et la documentation du groupe (cahier des charges §5.2).

## Membres et rôles

| Membre | Rôle | Parties |
|---|---|---|
| Membre 1 — _Prénom Nom_ | _à compléter_ | _à compléter_ |
| Membre 2 — Marwane OUAHID | Systèmes et données |P2 Durcissement Linux, P3 Protection des données – VM atl-web-GRP01 (10.100.0.66) et atl-db-GRP01 (10.100.0.67) |
| Membre 3 — _Prénom Nom_ | _à compléter_ | _à compléter_ |
| Membre 4 — Salma Filahi | Cloud, SIEM et audit | Partie 6 (Azure), SIEM (challenge P1), synthèse des livrables |

## Arborescence

| Dossier | Contenu |
|---|---|
| `partie1-reseau-vpn/` | Mini-PKI, WireGuard, Suricata (règles commentées), pare-feu, matrice de flux |
| `partie2-systemes/` | Durcissement Linux, `sshd_config` commenté, rapports Lynis |
| `partie3-donnees/` | LUKS, bcrypt, sauvegardes 3-2-1 (scripts, procédures) |
| `partie4-virtualisation/` | Inventaire des VM, politique de snapshots, analyse Volatility 3 |
| `partie5-identite/` | GPO AD, tiering, exports PingCastle / BloodHound, IAM cloud |
| `partie6-cloud-azure/` | Configurations Azure (stockage, VNet/NSG, journalisation, Key Vault), exports Prowler |
| `siem/` | Collecte centralisée des journaux, règles de corrélation |
| `docs/` | Dossier d'architecture, rapport d'audit, checklist de nommage |
| `JOURNAL-DE-BORD.md` | Décisions, incidents, temps passé |

## Règles de collaboration (obligatoires)

1. **Contribution nominative** : chaque membre travaille avec **son propre compte GitHub** (2FA activée) et commite sous son nom.
2. **Aucun push direct sur `main`.** Toute modification passe par une **branche** puis une **pull request**.
3. **Revue croisée** : une pull request n'est fusionnée qu'après **approbation par un autre membre** que son auteur (cahier §5.2).
   _GitHub Free ne permet pas d'imposer cette règle techniquement sur un dépôt privé : elle est appliquée par l'équipe, et les PR approuvées servent de preuve._
4. **Aucun secret dans le dépôt** (cahier §9.3) : ni mot de passe, ni clé privée, ni jeton, ni clé d'accès Azure, ni code de récupération.
   - Les secrets cloud sont dans **Azure Key Vault**.
   - Les secrets locaux sont dans un gestionnaire de mots de passe ou un fichier chiffré **hors dépôt**.
   - Le `.gitignore` bloque les extensions sensibles, et un scan **gitleaks** est exécuté avant chaque jalon.
5. **Captures** : masquer avant tout dépôt les adresses e-mail personnelles, identifiants d'abonnement complets, adresses IP publiques personnelles et jetons.
6. **Journal de bord** : chaque membre ajoute une ligne à chaque séance de travail (décision, incident, temps passé).

## Circuit de travail

```text
git switch main && git pull           # se mettre à jour
git switch -c partie6/nsg-restrictif  # créer une branche
# ... modifications ...
git add .
git commit -m "P6 : NSG sans SSH/RDP depuis Internet"
git push -u origin partie6/nsg-restrictif
# puis ouvrir une pull request sur github.com et demander la relecture d'un autre membre
```

Nom de branche : `partieN/sujet-court` (ex. `partie2/ssh-cles-uniquement`, `siem/correlation-ssh`).
