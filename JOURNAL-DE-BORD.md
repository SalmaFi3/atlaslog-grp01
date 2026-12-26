# Journal de bord — AtlasLog GRP01

Consigne succinctement les **décisions**, les **incidents** et le **temps passé** (cahier §5.2).
Une ligne par séance de travail et par membre. Les entrées les plus récentes vont en haut.

| Date | Membre | Partie | Type | Description | Temps |
|---|---|---|---|---|---|
| 2026-12-26 | Salma Filahi | Cloud (P6) | Réalisation | Dossier `partie6-cloud-azure/` rempli : exports JSON du portail (stockage, VNet, NSG, Log Analytics, alerte, Key Vault) et attributions de rôles, identifiants masqués ; synthèse des exigences, résumé Prowler avant/après, analyse du moindre privilège (PR #8 approuvée par Mohamed ; PR #9 fusionnée sans relecture, relecture demandée). | ~1 h 30 |
| 2026-12-26 | Salma Filahi | Transverse | Réalisation | README complété : membres, comptes GitHub, rôles et VM, sections Nommage, Accès de l'enseignant et Fin de projet (PR #5). Scan gitleaks 8.30.1 sur tout l'historique, toutes branches : 9 commits, aucune fuite. | ~1 h |
| 2026-12-26 | Salma Filahi | Transverse | Incident | Commit de la PR #5 enregistré avec un auteur non nominatif, et PR fusionnée avant relecture. Historique de `main` réécrit (contenu identique), membres invités à resynchroniser ; relecture demandée après coup. | inclus |
| 2026-12-26 | Salma Filahi | Transverse | Décision | Lignes d'Aymen (21/12) et de Marwane (26/12) replacées dans le tableau, texte inchangé. | — |
| 2026-12-26 | Mohamed Chraibi | Réseau & VPN (P1, P4) | Réalisation | Bastion `atl-vpn-GRP01` : hub WireGuard dans Tailscale (MTU 1200, règle anti-boucle), PKI reconstruite (Root CA hors ligne, Issuing CA `pathlen:0`), Suricata (5 règles, 2 faux positifs supprimés), nftables deny-by-default, SSH par clé uniquement, agent Wazuh connecté. Tests 3B validés (ping, SSH, HTTPS, chiffrement, refus, détection). Matrice de flux v1.4 et inventaire des VM à jour. | X h XX |
| 2026-12-26 | Marwane Ouahid | Systèmes et données (P2, P3) | Incident | Push direct sur main (bd0b529) contraire a la regle 2, corrige par la PR partie2/rangement-livrables-membre2 (rangement P1/P2/P3). Demo correlation SSH : exception temporaire 18:42:29-19:03:49 UTC (compte test.correlation, PC 10.100.0.65 uniquement, ignoreip fail2ban en memoire), etat initial retabli. Chrony pointe sur le DC 10.100.0.34. | ~3 h |
| 2026-12-21 | Aymen Karkouri Idrissi | Identité | Réalisation | DC renommé `atl-dc-GRP01` et agent Wazuh connecté au SIEM. Entra ID : comptes et groupes `grp01-admins`, `grp01-cloud`, `grp01-audit` créés, Security defaults (MFA) activés. Scan gitleaks du dépôt : aucune fuite. | X h XX |
| 2026-12-13 | Salma Filahi | Transverse | Incident | `git` non reconnu après l'installation par winget : PATH non rechargé dans la session ouverte avant l'installation. Nouvelle session PowerShell, en utilisateur standard. | 0 h 10 |
| 2026-12-13 | Salma Filahi | Transverse | Décision | Création du dépôt Git privé `atlaslog-grp01` sur GitHub Free (compte personnel, 2FA). Revue croisée par pull request, appliquée par convention d'équipe. | 0 h 30 |

**Types :** Décision · Incident · Réalisation · Test · Revue

## Incidents (détail)

Pour chaque incident important : cause, impact, correction, preuve.

| Date | Membre | Incident | Cause | Correction | Preuve |
|---|---|---|---|---|---|
| 2026-12-26 | Salma Filahi | Auteur non nominatif sur un commit de `main` (PR #5) | Branche fusionnée avant que la correction de l'auteur soit poussée | Réécriture de `main` (commit refait au nom de Salma, 3 fusions rejouées, contenu vérifié identique), resynchronisation de chaque copie | `git log` : commit `8c19c76` au nom de Salma, `main` à `1e773e1` |
