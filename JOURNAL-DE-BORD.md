# Journal de bord — AtlasLog GRP01

Consigne succinctement les **décisions**, les **incidents** et le **temps passé** (cahier §5.2).
Une ligne par séance de travail et par membre. Les entrées les plus récentes vont en haut.

| 2026-12-21 | Aymen Karkouri Idrissi | Identité | Réalisation | DC renommé `atl-dc-GRP01` et agent Wazuh connecté au SIEM. Entra ID : comptes et groupes `grp01-admins`, `grp01-cloud`, `grp01-audit` créés, Security defaults (MFA) activés. Scan gitleaks du dépôt : aucune fuite. | X h XX |

| Date | Membre | Partie | Type | Description | Temps |
|---|---|---|---|---|---|
| 2026-12-26 | Mohamed Chraibi | Réseau & VPN (P1, P4) | Réalisation | Bastion `atl-vpn-GRP01` : hub WireGuard dans Tailscale (MTU 1200, règle anti-boucle), PKI reconstruite (Root CA hors ligne, Issuing CA `pathlen:0`), Suricata (5 règles, 2 faux positifs supprimés), nftables deny-by-default, SSH par clé uniquement, agent Wazuh connecté. Tests 3B validés (ping, SSH, HTTPS, chiffrement, refus, détection). Matrice de flux v1.4 et inventaire des VM à jour. | X h XX |
| 2026-12-13 | Salma Filahi | Transverse | Décision | Création du dépôt Git privé `atlaslog-grp01` sur GitHub Free (compte personnel, 2FA). Revue croisée par pull request, appliquée par convention d'équipe. | 0 h 30 |

**Types :** Décision · Incident · Réalisation · Test · Revue

## Incidents (détail)

Pour chaque incident important : cause, impact, correction, preuve.

| Date | Membre | Incident | Cause | Correction | Preuve |
|---|---|---|---|---|---|
| | | | | | |
