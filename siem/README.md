# siem : supervision centralisée (Wazuh)

Challenge P1 (cahier §4.1) : centraliser les journaux de toutes les VM et démontrer une règle de corrélation.
Responsable : Salma Filahi (Membre 4). VM : `atl-siem-GRP01`, 10.100.0.3, Ubuntu 24.04, 2 vCPU, 2 Go.

## Contenu

| Fichier | Rôle |
|---|---|
| `wazuh/ossec.conf` | Configuration du manager 4.14.11 : réception 1514/TCP, inscription 1515/TCP avec mot de passe, intégrité des fichiers |
| `wazuh/local_rules.xml` | Règle de corrélation 100100 |
| `wazuh/api-extrait.yaml` | API Wazuh limitée à `127.0.0.1` |
| `pare-feu/ufw-regles.txt` | Refus entrant par défaut, deux flux autorisés |
| `pare-feu/before-rules-extrait.txt` | Règles anti-boucle Tailscale / WireGuard |
| `ntp/atlaslog-grp01.sources` | Source de temps : `atl-dc-GRP01` |

## Choix techniques

- **Manager seul, sans indexer ni tableau de bord** : la VM est limitée à 2 Go (§3.2). Les alertes se lisent dans `/var/ossec/logs/alerts/`.
- **Détection de vulnérabilités désactivée** : elle a saturé le disque le 18/12 et n'est pas exigée.
- **Version bloquée** par `apt-mark hold`, pour éviter une mise à jour non contrôlée.

## Collecte

| Agent | VM | Sources |
|---|---|---|
| 001 | `atl-vpn-GRP01` | journald, Suricata `eve.json`, dpkg (extrait dans `partie1-reseau-vpn/bastion/`) |
| 002 | `atl-dc-GRP01` | Journal Security de Windows (configuration de l'agent à joindre) |
| 003 | `atl-web-GRP01` | journald, nginx, auditd, dpkg |
| 004 | `atl-db-GRP01` | journald, auditd, dpkg |

Les quatre agents ont été vus actifs en même temps le 26/12/2026 à 18:36 UTC.

## Règle 100100

Elle se déclenche quand une connexion SSH réussie (règle 5715) suit au moins 5 échecs de mot de passe (règle 5760), depuis la même adresse IP, en moins de 300 secondes. Niveau 12, MITRE ATT&CK T1110 et T1078.

| Date (UTC) | Test | Résultat |
|---|---|---|
| 19/12/2026 13:51:46 | Sur `atl-siem-GRP01` | Règle 100100 déclenchée |
| 26/12/2026 19:01:30 | Sur `atl-web-GRP01`, depuis 10.100.0.65 | Règle 100100 déclenchée |

Contrôle de syntaxe : `sudo /var/ossec/bin/wazuh-analysisd -t`.

## Secrets exclus du dépôt

`authd.pass` (mot de passe d'inscription), `client.keys` (clés des agents), `sslmanager.key` et `wg0.conf` restent sur la VM.

## Preuves

Captures 09-xx, chapitre 5 du rapport du Membre 4.
