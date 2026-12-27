# AtlasLog — Projet intégrateur GRP01

Projet intégrateur du module **Sécurité des infrastructures et Cloud** (2ACI INFO, 2026-2027).
Sécurisation de l'infrastructure hybride de la PME fictive AtlasLog : VM sur les postes des membres + compte cloud Microsoft Azure.

> **Dépôt privé.** Il contient les configurations, les scripts et la documentation du groupe (cahier des charges §5.2).

## Membres et rôles

| Membre | Compte GitHub | Rôle | Parties | VM hébergées |
|---|---|---|---|---|
| Membre 1 — Mohamed Chraibi | `chraibimo` | Responsable réseau et VPN | Partie 1 (PKI, WireGuard, Suricata, nftables, matrice de flux) ; partie 4 (virtualisation) depuis le 27/12/2026 | `atl-vpn-GRP01` |
| Membre 2 — Marwane Ouahid | `ouahidmarwane` | Responsable systèmes et données | Parties 2 et 3 (durcissement Linux, Lynis, SSH, AppArmor, LUKS, bcrypt, sauvegardes 3-2-1) | `atl-web-GRP01`, `atl-db-GRP01` |
| Membre 3 — Aymen Karkouri Idrissi | `IdrissiAymen` | Responsable identité | Partie 5 (Active Directory durci, PingCastle, BloodHound, IAM Entra ID en moindre privilège) | `atl-dc-GRP01` |
| Membre 4 — Salma Filahi | `SalmaFi3` | Responsable cloud et audit | Partie 6 (Azure), SIEM (challenge P1), synthèse des livrables ; contribution à la partie 4 (poste 4, analyse Volatility 3) | `atl-siem-GRP01` |

La répartition des rôles est également indiquée dans le dossier d'architecture (cahier §5.1).

## Arborescence

| Dossier | Contenu |
|---|---|
| `partie1-reseau-vpn/` | Mini-PKI, WireGuard, Suricata (règles commentées), pare-feu, matrice de flux |
| `partie2-systemes/` | Durcissement Linux, `sshd_config` commenté, rapports Lynis |
| `partie3-donnees/` | LUKS, bcrypt, sauvegardes 3-2-1 (scripts, procédures) |
| `partie4-virtualisation/` | Inventaire des VM, politique de snapshots, analyse Volatility 3 |
| `partie5-identite/` | GPO AD, tiering, exports PingCastle / BloodHound, IAM cloud |
| `partie6-cloud-azure/` | Configurations Azure (stockage, VNet/NSG, journalisation, Key Vault), résumés Prowler (CSV/HTML, ID d'abonnement masqué) ; exports complets dans l'archive finale |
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
   - ⚠️ Le `.gitignore` ignore aussi, sans prévenir, tout fichier dont le **nom** contient `secret`, `password` ou `credentials` (ainsi que les `.zip`). Vérifier avec `git status` que chaque fichier attendu est bien suivi.
5. **Captures** : masquer avant tout dépôt les adresses e-mail personnelles, identifiants d'abonnement complets, adresses IP publiques personnelles et jetons.
6. **Journal de bord** : chaque membre ajoute une ligne à chaque séance de travail (décision, incident, temps passé).

## Circuit de travail

À exécuter dans PowerShell, une commande par ligne (Windows PowerShell 5.1 ne reconnaît pas `&&`) :

```powershell
git switch main                       # revenir sur la branche principale
git pull                              # se mettre à jour
git switch -c partie6/nsg-restrictif  # créer une branche
# ... modifications ...
git add .
git commit -m "P6 : NSG sans SSH/RDP depuis Internet"
git push -u origin partie6/nsg-restrictif
# puis ouvrir une pull request sur github.com et demander la relecture d'un autre membre
```

Nom de branche : `partieN/sujet-court` (ex. `partie2/ssh-cles-uniquement`, `siem/correlation-ssh`).

## Nommage (cahier §6.1)

Identifiant de groupe : **GRP01**. Toute réalisation sans cet identifiant est considérée comme non originale.

| Élément | Règle | Noms du groupe |
|---|---|---|
| VM et hostnames | `atl-<rôle>-GRP01`, hostname identique au nom de la VM et visible dans chaque capture de terminal | `atl-vpn-GRP01`, `atl-web-GRP01`, `atl-db-GRP01`, `atl-dc-GRP01`, `atl-siem-GRP01` |
| Domaine Active Directory | Contient l'identifiant du groupe | `grp01.atlaslog.local` |
| Certificats TLS | `CN=<fqdn de la VM>`, `O=Université Mundiapolis`, `OU=3ALI-SEC-2627` ; AC racine et intermédiaire avec l'identifiant du groupe | ex. `CN=atl-web-GRP01.grp01.atlaslog.local` |
| Comptes AD et systèmes | `prenom.nom` (étudiants réels) ; comptes de service `svc-…` ; comptes génériques interdits | ex. `salma.filahi` |
| Ressources cloud | Contiennent l'identifiant du groupe | ex. `rg-atlaslog-grp01`, `atlaslogdocsgrp01` |

L'annexe « checklist de nommage » du rapport d'audit donne, pour chaque élément, le nom retenu et la preuve associée.

## Accès de l'enseignant

Le dépôt étant privé, le lien seul ne suffit pas : l'enseignant est invité comme collaborateur avec le compte GitHub qu'il indique (modalités de dépôt précisées par l'enseignant, cahier §10).

## Fin de projet

Après la soutenance : retirer les collaborateurs et les applications tierces autorisées sur le dépôt, et supprimer les ressources cloud facturables (cahier §8).
