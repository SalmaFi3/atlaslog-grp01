# Partie 2 — Durcissement Linux (atl-web-GRP01, atl-db-GRP01)

Responsable : Membre 2 — Marwane Ouahid (`ouahidmarwane`). Aucun secret dans ce dossier.

## Résultat

| Indicateur | Avant | Après |
|---|---|---|
| Indice Lynis atl-web / atl-db (mesure finale du 27/12/2026) | 63 / 63 | 88 / 86 |
| Contrôles CIS Debian niveau 1 retenus (54) | non mesuré | 54/54 sur les deux VM (dont 1 NA justifié sur atl-web) |
| SSH | mot de passe accepté | clés uniquement, `AllowUsers` + `AllowGroups sshusers`, `MaxAuthTries 3` |
| nginx | non confiné | profil AppArmor en mode *enforce* |

Le routage IP est activé sur atl-web (passerelle WireGuard du poste 2) : `cis-check.sh` marque ce contrôle « NA justifié », le routage étant limité par la chaîne forward de nftables aux seuls flux de la matrice.

## Contenu

| Fichier | Rôle |
|---|---|
| `harden.sh` | Script de durcissement idempotent : SSH, sudo, pwquality + cracklib, `login.defs`, sysctl, modules bloqués, options de montage, auditd, fail2ban (6 échecs / 10 min), mises à jour automatiques, mot de passe GRUB (demandé à l'exécution, jamais écrit dans le script), AIDE, rkhunter |
| `cis-check.sh` | Contrôle de 54 points CIS niveau 1 (conforme / non conforme / NA justifié), sortie texte + CSV |
| `rename-grp01.sh` | Renommage GRPnn → GRP01 sur une liste fermée de fichiers (ne touche ni fstab, ni LVM, ni initramfs) |
| `ssh/` | Fichiers `sshd_config.d` commentés, récupérés sur les VM |
| `apparmor/usr.sbin.nginx` | Profil AppArmor de nginx (enforce) |
| `nginx/atlaslog` | Site nginx : HTTPS (TLS 1.2/1.3, HSTS), redirection 301, reverse proxy vers gunicorn |
| `preuves/avant/` | Rapports Lynis avant durcissement (09/11/2026, suffixe `GRPnn`) |
| `preuves/apres/` | Rapports Lynis et CIS finaux du 27/12/2026 sous GRP01, ports (`ss -tlnp`) et services actifs |

## Utilisation

```bash
sudo bash harden.sh        # sur atl-web puis atl-db
sudo bash cis-check.sh     # produit cis-check-<hostname>.txt et .csv
sudo lynis audit system    # indice dans /var/log/lynis-report.dat (hardening_index)
```

## Démonstration AppArmor

La route `/export-test` du site nginx pointe volontairement vers `/srv/atlaslog/confidentiel/export-clients.csv`. Profil en *enforce* : HTTP 403 et `apparmor="DENIED"` dans le journal noyau. Route à supprimer après la soutenance.

## Remarques

- Les preuves « avant » portent le suffixe `GRPnn` : elles datent d'avant l'attribution de l'identifiant de groupe. Les preuves « après » ont été refaites le 27/12/2026 sous les noms GRP01.
- Le volume de données d'atl-db (LUKS) et les sauvegardes sont décrits dans `partie3-donnees/`.
