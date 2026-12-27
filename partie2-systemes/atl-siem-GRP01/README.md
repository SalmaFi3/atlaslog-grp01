# Partie 2 : durcissement d'atl-siem-GRP01

Responsable : Salma Filahi (Membre 4). Ubuntu Server 24.04. Relevé du 27/12/2026. Aucun secret dans ce dossier.

## Résultat (21/12/2026)

| Indicateur | Avant | Après |
|---|---|---|
| Indice Lynis 3.0.9 (objectif : 75) | 68 | 81 |
| Services actifs | 22 | 18, puis `auditd` ajouté |
| Services activés au démarrage | 49 | 35 |
| API Wazuh (55000) | Toutes les interfaces | `127.0.0.1` seulement |

SSH et ufw étaient déjà durcis lors de l'audit « avant » : l'indice d'origine n'a pas été mesuré.

## Contenu

| Fichier | Emplacement sur la VM | Rôle |
|---|---|---|
| `00-atlaslog-hardening.conf` | `/etc/ssh/sshd_config.d/` | SSH par clé uniquement, root interdit, un seul utilisateur, bannière |
| `10-atlaslog.sudoers` | `/etc/sudoers.d/10-atlaslog` | sudo journalisé, 3 essais, délai de 5 minutes |
| `99-zz-atlaslog.conf` | `/etc/sysctl.d/` | Paramètres du noyau |
| `auditd-regles.txt` | Sortie de `auditctl -l` | Surveillance des comptes, de sudo, de SSH et de Wazuh |
| `preuves/avant/` et `preuves/apres/` | `/var/log/lynis-report.dat` et sortie d'écran | Audits Lynis du 21/12/2026 (codes de couleur retirés des `.txt`, `.dat` non modifiés) |

Le pare-feu de cette VM est dans `siem/pare-feu/`.

## Tests

| Test | Résultat |
|---|---|
| Connexion SSH par mot de passe | Refusée : `Permission denied (publickey)` |
| Connexion SSH en root | Refusée |
| `sudo` avec un compte hors du groupe `sudo` | Refusé, journalisé et signalé par Wazuh (règle 5405) |

Preuves : captures 09-08 et 10-xx, chapitre 6 du rapport du Membre 4.
