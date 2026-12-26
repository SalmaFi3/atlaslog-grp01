# partie1-reseau-vpn

Partie 1 — Réseau & VPN (Membre 1). Bastion `atl-vpn-GRP01` : hub WireGuard, mini-PKI, IDS Suricata, pare-feu nftables.
Aucun secret dans ce dossier.

## Contenu

| Dossier | Fichiers | Rôle |
|---|---|---|
| `wireguard/` | `wg0.conf.example`, `*.pub` | Configuration du hub (clé privée remplacée par `<PRIVATE_KEY>`), clés publiques du hub et des 3 pairs |
| `pki/` | `root-ca-GRP01.crt`, `issuing-ca-GRP01.crt`, `atl-web-GRP01.crt`, `atl-vpn-GRP01.crt` | Certificats publics de la mini-PKI |
| `suricata/` | `local.rules`, `threshold.config`, `suricata.yaml.extrait.txt` | 5 règles commentées, réglage des faux positifs, interfaces et `HOME_NET` |
| `pare-feu/` | `nftables.conf` | Pare-feu deny-by-default du bastion (INPUT, FORWARD, anti-boucle en OUTPUT) |
| `bastion/` | `10-grp01-durcissement.conf`, `interfaces`, `99-atlaslog.conf`, `wazuh-agent-ossec.conf.extrait.txt` | Durcissement SSH, réseau, routage IP, collecte Wazuh (journald + `eve.json`) |
| `matrice-de-flux/` | `AtlasLog_GRP01_Matrice_de_flux.xlsx` (v1.4) | Plan d'adressage, flux F01 à F22 + F99, règles par VM, tests |

## Architecture

- **Hub-and-spoke** : le bastion (`10.100.0.2`) est le hub ; atl-web (`10.100.0.66`, passerelle de atl-db `.67`), atl-dc (`10.100.0.34`) et atl-siem (`10.100.0.3`) y sont reliés.
- **Underlay Tailscale** : le FAI bloque l'UDP entrant, donc WireGuard passe dans Tailscale (endpoint du hub `100.111.221.101:51820`). ACL du tailnet : seuls les pairs vers le hub en UDP 51820.
- **MTU 1200** sur `wg0` (1280 de Tailscale − 80 d'en-têtes WireGuard).
- **Anti-boucle (F22)** : le trafic Tailscale (UDP 41641) ne sort jamais par `wg0`, sur le hub et sur les pairs.
- Interfaces du bastion : `ens33` NAT (VMnet8), `ens34` management `192.168.70.10/24` (VMnet1), `tailscale0`, `wg0`.

## Mini-PKI

- **Root CA** « AtlasLog Root CA GRP01 » : RSA 4096, 10 ans, **hors ligne** (archive chiffrée AES-256, déchiffrement testé, clé supprimée du bastion).
- **Issuing CA** « AtlasLog Issuing CA GRP01 » : RSA 3072, 5 ans, `pathlen:0`.
- Certificats serveur (395 jours, `serverAuth`, SAN DNS + IP) : atl-web (signé depuis la CSR du Membre 2, sa clé privée n'a jamais quitté atl-web) et atl-vpn.
- Les clés privées des pairs WireGuard ont été supprimées du hub après déploiement : chaque clé privée n'existe que sur sa machine.

## Suricata (IDS)

Interfaces surveillées : `wg0`, `ens33`, `ens34`. Règles locales (sid 1000001 à 1000005) :
R1 scan SYN · R2 brute force SSH · R3 exfiltration HTTP · R4 balayage ICMP · R5 accès `/admin`.
Faux positifs supprimés : R1 vers la passerelle DNS `192.168.80.2`, R1 vers le SIEM `10.100.0.3` (inscription Wazuh).

## Tests réalisés

| Test | Résultat |
|---|---|
| Ping bastion ↔ atl-web, atl-dc, atl-db, atl-siem | 0 % de perte |
| SSH bastion → atl-web | Clé uniquement, OK |
| HTTPS atl-web avec la Root CA GRP01 | HTTP 200, TLS 1.3, redirection 301, HSTS ; refus sans la racine |
| Preuve de chiffrement | « GRP01 » lisible dans `wg0`, absent sur `tailscale0` |
| SSH atl-web → bastion | Refusé et journalisé (`GRP01-DROP-IN`, DPT=22) |
| Scans depuis Kali et atl-web | Bloqués par nftables, détectés par Suricata (sid 1000001), alertes envoyées au SIEM |
| SSH par mot de passe / en root | Refusés |

Les captures d'écran sont dans le rapport (hors dépôt).

## Problèmes rencontrés

1. UDP entrant bloqué par le FAI → underlay Tailscale.
2. Boucle Tailscale ↔ WireGuard (~23 Go envoyés vers atl-siem) → règle anti-boucle F22.
3. Paquets trop gros (WireGuard dans Tailscale) → MTU 1200.
4. Phrases de passe de la PKI perdues → PKI reconstruite le 22/12/2026 ; secrets désormais dans un gestionnaire de mots de passe, déchiffrement testé avant suppression.
5. Doublon d'agent Wazuh → ancienne entrée supprimée sur le manager.
