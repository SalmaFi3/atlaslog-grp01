# Partie 2 — Durcissement Linux (atl-web-GRP01, atl-db-GRP01)

Responsable : Membre 2 — Marwane Ouahid (`ouahidmarwane`). Aucun secret dans ce dossier.

## Résultat

| Indicateur | Avant | Après |
|---|---|---|
| Indice Lynis atl-web / atl-db | 63 / 63 | 88 / 89 |
| Contrôles CIS Debian niveau 1 retenus (54) | non mesuré | 54/54 sur les deux VM |
| SSH | mot de passe accepté | clés uniquement, `AllowUsers` + `AllowGroups sshusers`, `MaxAuthTries 3` |
| nginx | non confiné | profil AppArmor en mode *enforce* |

Depuis l'activation du routage IP sur atl-web (passerelle WireGuard du poste 2), le contrôle CIS « machine non routeur » est attendu en échec sur cette VM : écart justifié dans le rapport.

## Contenu

| Fichier | Rôle |
|---|---|
| `harden.sh` | Script de durcissement idempotent : SSH, sudo, pwquality + cracklib, `login.defs`, sysctl, modules bloqués, options de montage, auditd, fail2ban (6 échecs / 10 min), mises à jour automatiques, mot de passe GRUB (demandé à l'exécution, jamais écrit dans le script), AIDE, rkhunter |
| `cis-check.sh` | Contrôle de 54 points CIS niveau 1, sortie texte + CSV |
| `rename-grp01.sh` | Renommage GRPnn → GRP01 sur une liste fermée de fichiers (ne touche ni fstab, ni LVM, ni initramfs) |
| `ssh/` | Fichiers `sshd_config.d` commentés, récupérés sur les VM |
| `apparmor/usr.sbin.nginx` | Profil AppArmor de nginx (enforce) |
| `nginx/atlaslog` | Site nginx : HTTPS (TLS 1.2/1.3, HSTS), redirection 301, reverse proxy vers gunicorn |
| `preuves/avant/` | Rapports Lynis avant durcissement |
| `preuves/apres/` | Rapports Lynis et CIS après durcissement, ports et services |

## Utilisation

```bash
sudo bash harden.sh        # sur atl-web puis atl-db
sudo bash cis-check.sh     # produit cis-check-<hostname>.txt et .csv
sudo lynis audit system    # indice dans /var/log/lynis-report.dat (hardening_index)
```

## Démonstration AppArmor

La route `/export-test` du site nginx pointe volontairement vers `/srv/atlaslog/confidentiel/export-clients.csv`. Profil en *enforce* : HTTP 403 et `apparmor="DENIED"` dans le journal noyau. Route à supprimer après la soutenance.

## Remarques

- Les fichiers de preuves portent encore le suffixe `GRPnn` : produits avant l'attribution de l'identifiant de groupe, renommage appliqué ensuite (voir rapport).
- Le volume de données d'atl-db (LUKS) et les sauvegardes sont décrits dans `partie3-donnees/`.
