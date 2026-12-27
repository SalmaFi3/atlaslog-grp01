# Journal de bord — AtlasLog GRP01

Consigne succinctement les **décisions**, les **incidents** et le **temps passé** (cahier §5.2).
Une ligne par séance de travail et par membre. Les entrées les plus récentes vont en haut.

| Date | Membre | Partie | Type | Description | Temps |
|---|---|---|---|---|---|
| 2026-12-27 | Salma Filahi | Systèmes (P2) | Réalisation | Dossier `partie2-systemes/atl-siem-GRP01/` ajouté : configurations SSH, sudo, noyau et auditd du durcissement réalisé les 20 et 21/12. | — |
| 2026-12-27 | Aymen Karkouri Idrissi | Identité | Réalisation | `atl-dc-GRP01` : politique de mots de passe, LmCompatibilityLevel=5 et SMBv1 vérifiés, comptes renommés, `svc-web` désactivé, rejeu Kerberoasting en échec, PingCastle (global 50), preuves DNS, pare-feu et Wazuh. Exports et README de la partie 5 (PR #17). | — |
| 2026-12-27 | Salma Filahi | Virtualisation (P4) | Décision | Mise à jour de VMware du poste 4 abandonnée : accès au téléchargement sur le portail Broadcom non obtenu. Écart de socle à faire valider par l'enseignant. | — |
| 2026-12-27 | Salma Filahi | SIEM (P1) | Réalisation | Dossier `siem/` rempli : configuration du manager Wazuh (clés masquées), règle de corrélation 100100, pare-feu, règles anti-boucle et source NTP d'`atl-siem-GRP01` (PR #12). Temps indiqué pour l'ensemble du travail sur le SIEM. | ~1 jour |
| 2026-12-27 | Salma Filahi | Transverse | Décision | README : Mohamed Chraibi responsable de la partie 4 depuis le 27/12 (PR #13) ; classe corrigée en 3ACI INFO. | — |
| 2026-12-27 | Salma Filahi | Transverse | Incident | PR #11, #12 et #13 fusionnées sans relecture, les autres membres n'étant pas joignables. Relecture a posteriori à demander à Mohamed (#11, #13) et à Marwane (#12). | — |
| 2026-12-27 | Salma Filahi | Virtualisation (P4) | Test | Challenge Volatility 3 (2.28.2) sur un dump d'`atl-siem-GRP01` : processus témoin `temoin-GRP01` retrouvé (PID 2890, même heure que sur la VM), historique bash et connexions extraits, empreinte SHA-256 inchangée. Noyau 6.8.0-149 utilisé le temps du dump (symboles introuvables pour le 155), puis retiré. Les deux instantanés avec mémoire sont supprimés. | ~1 h 45 |
| 2026-12-27 | Salma Filahi | Virtualisation (P4) | Incident | Après l'instantané pris VM allumée, coupure SSH et redémarrage d'`atl-siem-GRP01` sans arrêt propre vers 14:01 UTC. Lien possible, non établi. VM contrôlée : disque et paquets sains, 4 services actifs. | inclus |
| 2026-12-27 | Salma Filahi | SIEM (P1) | Test | Synchronisation NTP du SIEM sur le contrôleur de domaine `10.100.0.34` confirmée à 14:04 UTC. | inclus |
| 2026-12-27 | Salma Filahi | Virtualisation (P4) | Réalisation | Poste 4 : inventaire des VM relevé, `atl-siem-GRP01` ramenée de 11 à 3 instantanés après sauvegarde vérifiée (SHA-256, 131 fichiers, 0 différence), noms mis en conformité, ancien dossier vide retiré, VM contrôlée (7 services actifs). Registre et inventaire complétés. | ~1 h 30 |
| 2026-12-27 | Salma Filahi | Virtualisation (P4) | Incident | `atl-siem-GRP01` repartie par erreur de l'instantané du 21/12 ; retour à `03-siem-complet-GRP01`, aucune perte constatée (détail ci-dessous). | inclus |
| 2026-12-27 | Salma Filahi | Virtualisation (P4) | Décision | Mise à jour de VMware du poste 4 (17.6.1 vers 26H2) reportée : écart de socle ouvert, noté dans l'onglet Hyperviseurs. | — |
| 2026-12-26 | Aymen Karkouri Idrissi | Identité | Réalisation | `atl-dc-GRP01` : NTP sur pool.ntp.org, fuseau UTC, WireGuard en démarrage automatique, règle anti-boucle Tailscale, Root CA GRP01 importée. | — |
| 2026-12-26 | Salma Filahi | Cloud (P6) | Réalisation | Dossier `partie6-cloud-azure/` rempli : exports JSON du portail (stockage, VNet, NSG, Log Analytics, alerte, Key Vault) et attributions de rôles, identifiants masqués ; synthèse des exigences, résumé Prowler avant/après, analyse du moindre privilège (PR #8 approuvée par Mohamed ; PR #9 fusionnée sans relecture, relecture demandée). | ~1 h 30 |
| 2026-12-26 | Salma Filahi | Transverse | Réalisation | README complété : membres, comptes GitHub, rôles et VM, sections Nommage, Accès de l'enseignant et Fin de projet (PR #5). Scan gitleaks 8.30.1 sur tout l'historique, toutes branches : 9 commits, aucune fuite. | ~1 h |
| 2026-12-26 | Salma Filahi | Transverse | Incident | Commit de la PR #5 enregistré avec un auteur non nominatif, et PR fusionnée avant relecture. Historique de `main` réécrit (contenu identique), membres invités à resynchroniser ; relecture demandée après coup. | inclus |
| 2026-12-26 | Salma Filahi | Transverse | Décision | Lignes d'Aymen (21/12) et de Marwane (26/12) replacées dans le tableau, texte inchangé. | — |
| 2026-12-26 | Mohamed Chraibi | Réseau & VPN (P1, P4) | Réalisation | Bastion `atl-vpn-GRP01` : hub WireGuard dans Tailscale (MTU 1200, règle anti-boucle), PKI reconstruite (Root CA hors ligne, Issuing CA `pathlen:0`), Suricata (5 règles, 2 faux positifs supprimés), nftables deny-by-default, SSH par clé uniquement, agent Wazuh connecté. Tests 3B validés (ping, SSH, HTTPS, chiffrement, refus, détection). Matrice de flux v1.4 et inventaire des VM à jour. | X h XX |
| 2026-12-26 | Marwane Ouahid | Systèmes et données (P2, P3) | Incident | Push direct sur main (bd0b529) contraire a la regle 2, corrige par la PR partie2/rangement-livrables-membre2 (rangement P1/P2/P3). Demo correlation SSH : exception temporaire 18:42:29-19:03:49 UTC (compte test.correlation, PC 10.100.0.65 uniquement, ignoreip fail2ban en memoire), etat initial retabli. Chrony pointe sur le DC 10.100.0.34. | ~3 h |
| 2026-12-21 | Aymen Karkouri Idrissi | Identité | Réalisation | DC renommé `atl-dc-GRP01` et agent Wazuh connecté au SIEM. Entra ID : comptes et groupes `grp01-admins`, `grp01-cloud`, `grp01-audit` créés, Security defaults (MFA) vérifiés. Scan gitleaks 8.30.1 du dépôt : aucune fuite (« no leaks found »). | — |
| 2026-12-13 | Salma Filahi | Transverse | Incident | `git` non reconnu après l'installation par winget : PATH non rechargé dans la session ouverte avant l'installation. Nouvelle session PowerShell, en utilisateur standard. | 0 h 10 |
| 2026-12-13 | Salma Filahi | Transverse | Décision | Création du dépôt Git privé `atlaslog-grp01` sur GitHub Free (compte personnel, 2FA). Revue croisée par pull request, appliquée par convention d'équipe. | 0 h 30 |

**Types :** Décision · Incident · Réalisation · Test · Revue

## Incidents (détail)

Pour chaque incident important : cause, impact, correction, preuve.

| Date | Membre | Incident | Cause | Correction | Preuve |
|---|---|---|---|---|---|
| 2026-12-27 | Salma Filahi | `atl-siem-GRP01` repartie de l'instantané `01-dump-volatility-GRP01` (état du 21/12, alertes des 22 et 26/12 absentes) | Non établie ; probable « Go To » pendant le renommage des instantanés, vers 11:50 | Retour à `03-siem-complet-GRP01` le 27/12 de 12:00 à 12:03 UTC ; contrôle : 7 services actifs, règles anti-boucle présentes, alertes du 26/12 retrouvées | Captures 12-inc01 et 09-11g (rapport du Membre 4) |
| 2026-12-26 | Salma Filahi | Auteur non nominatif sur un commit de `main` (PR #5) | Branche fusionnée avant que la correction de l'auteur soit poussée | Réécriture de `main` (commit refait au nom de Salma, 3 fusions rejouées, contenu vérifié identique), resynchronisation de chaque copie | `git log` : commit `8c19c76` au nom de Salma, `main` à `1e773e1` |
