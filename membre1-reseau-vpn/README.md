# AtlasLog GRP01 — Membre 1 : Réseau & VPN

Bastion `atl-vpn-GRP01` : hub WireGuard du groupe, PKI, IDS Suricata, pare-feu nftables, segmentation de l'hyperviseur.

## Architecture

- **Topologie hub-and-spoke** : le bastion (`10.100.0.2`) est le hub WireGuard, chaque membre y relie sa passerelle.
- **Underlay Tailscale** : le FAI bloque l'UDP entrant, donc le tunnel WireGuard passe dans Tailscale (endpoint du hub `100.111.221.101:51820`). Les ACL du tailnet n'autorisent que les pairs vers le hub en UDP 51820.
- **MTU 1200** sur `wg0` (1280 de Tailscale − 80 d'en-têtes WireGuard).
- **Règle anti-boucle** : le trafic Tailscale (UDP 41641) n'a jamais le droit de sortir par `wg0`.

| Machine | Rôle | Adresse WireGuard |
|---|---|---|
| atl-vpn-GRP01 | Hub, PKI, IDS, pare-feu | 10.100.0.2 |
| atl-web-GRP01 (Membre 2) | Web + passerelle de atl-db | 10.100.0.66 (sous-réseau 10.100.0.64/27) |
| atl-dc-GRP01 (Membre 3) | Contrôleur de domaine | 10.100.0.34 |
| atl-siem-GRP01 (Membre 4) | SIEM Wazuh | 10.100.0.3 |

Interfaces du bastion : `ens33` NAT (VMnet8), `ens34` management `192.168.70.10/24` (VMnet1), `tailscale0`, `wg0`.

## Composants

| Composant | Configuration | Points clés |
|---|---|---|
| WireGuard | `configs/wireguard/` | Clé privée masquée ; les clés privées des pairs ont été supprimées du hub après déploiement |
| nftables | `configs/nftables/` | Deny-by-default en INPUT et FORWARD, journalisation `GRP01-DROP-IN` / `GRP01-DROP-FWD` |
| Suricata | `configs/suricata/` | 5 règles locales (R1 scan SYN, R2 brute force SSH, R3 exfiltration, R4 balayage ICMP, R5 accès /admin), 2 faux positifs supprimés |
| SSH | `configs/ssh/` | Clé uniquement, root interdit, `AllowUsers`, `MaxAuthTries 3` |
| PKI | `configs/pki/` | Root CA RSA 4096 hors ligne (archive chiffrée AES-256), Issuing CA RSA 3072 `pathlen:0`. Certificats publics uniquement |
| Wazuh | `configs/wazuh/` | Agent 4.14.11-1 (version bloquée) : journald + `eve.json` de Suricata |

## Documents

- `docs/AtlasLog_GRP01_Matrice_de_flux.xlsx` : matrice de flux, plan d'adressage, règles par VM, tests
- `docs/AtlasLog_GRP01_Inventaire_VM.xlsx` : inventaire des VM, hyperviseur, registre et politique des snapshots
- `captures/` : preuves classées par partie (voir `captures/LISEZMOI.txt`)

## Tests réalisés

| Test | Résultat |
|---|---|
| Ping bastion ↔ atl-web, atl-dc, atl-db, atl-siem | 0 % de perte |
| SSH bastion → atl-web (clé uniquement) | OK |
| HTTPS atl-web validé par la Root CA GRP01 | HTTP 200, TLS 1.3, HSTS, redirection 301 |
| Preuve de chiffrement | « GRP01 » lisible dans `wg0`, absent sur `tailscale0` |
| SSH atl-web → bastion | Refusé et journalisé (`GRP01-DROP-IN`, DPT=22) |
| Scans depuis Kali et depuis atl-web | Bloqués par nftables, détectés par Suricata (sid 1000001), transmis au SIEM |
| Connexion SSH par mot de passe / en root | Refusées |

## Problèmes rencontrés

1. **UDP entrant bloqué par le FAI** : redirection de port sans effet → underlay Tailscale.
2. **Boucle Tailscale ↔ WireGuard** (~23 Go envoyés vers atl-siem) → règle nftables anti-boucle sur le hub et les pairs.
3. **Paquets trop gros** (WireGuard dans Tailscale) → MTU 1200.
4. **Phrases de passe de la PKI perdues** → reconstruction complète de la PKI, secrets désormais dans un gestionnaire de mots de passe, déchiffrement de l'archive testé avant suppression.
5. **Doublon d'agent Wazuh** → ancienne entrée supprimée sur le manager.

## Sécurité du dépôt

Ce dossier ne contient **aucun secret** : pas de clé privée, pas de mot de passe ni de phrase de passe, pas de clé d'authentification Tailscale, pas de `client.keys`. Le script `export-bastion.sh` masque les clés et vérifie l'absence de secrets avant l'export.
