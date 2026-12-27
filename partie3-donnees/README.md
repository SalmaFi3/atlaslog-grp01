# Partie 3 — Protection des données (atl-db-GRP01, atl-web-GRP01)

Responsable : Membre 2 — Marwane Ouahid (`ouahidmarwane`). Aucun secret dans ce dossier : la phrase de passe LUKS, la clé de secours, la sauvegarde d'en-tête LUKS, le mot de passe restic et les secrets applicatifs sont conservés hors dépôt.

## Résultat

| Mesure | Avant | Après |
|---|---|---|
| Données de la base au repos | en clair | volume LUKS2 `aes-xts-plain64` 512 bits, dérivation `argon2id` |
| Mots de passe applicatifs | MD5 sans sel | bcrypt, coût 12, sel de 128 bits |
| Copies des données | 1 | 3 (production, dépôt local, dépôt hors VM), chiffrées par restic |
| Affichage des données sensibles | en clair | masqué (e-mail, téléphone, CIN, carte) |

## Contenu

| Fichier | Rôle |
|---|---|
| `app.py` | Application Flask : vérification bcrypt, fonctions `masquer_carte`, `masquer_cin`, `masquer_tel`, `masquer_email`. Lit `DB_PASSWORD` dans l'environnement |
| `luks/atlaslog-unlock-db` | Ouvre le volume LUKS, le monte sur `/var/lib/postgresql`, démarre PostgreSQL |
| `luks/crypttab` | Volume en `noauto` : pas d'ouverture au démarrage, la phrase n'est pas stockée sur la VM |
| `luks/postgresql-drop-in.conf` | `ConditionPathIsMountPoint` : PostgreSQL ne démarre pas sur un répertoire vide |
| `sauvegardes/atlaslog-backup` | Export de la base et de la configuration vers les deux dépôts restic |
| `sauvegardes/*.service`, `*.timer` | Sauvegarde planifiée chaque nuit à 02:00 |
| `bcrypt/atlaslog-passwd` | Réinitialisation d'un mot de passe applicatif en bcrypt (charge l'environnement puis appelle `hash_password.py`) |
| `bcrypt/hash_password.py` | Script de hachage bcrypt (coût 12) ; identifiants de la base lus dans l'environnement |

## Chiffrement LUKS2

- Keyslot 1 : clé de secours aléatoire (64 caractères), conservée hors VM.
- Keyslot 2 : phrase de passe de l'administrateur (après rotation).
- En-tête LUKS sauvegardé hors VM après chaque changement de keyslot.

Procédure en cas de perte de la phrase de passe (testée) :

1. Récupérer la clé de secours depuis le support hors VM.
2. `cryptsetup open --key-file <cle> /dev/sdb pgdata` (keyslot 1), vérifier les données.
3. `cryptsetup luksAddKey` pour une nouvelle phrase, `cryptsetup luksKillSlot` sur l'ancienne.
4. Effacer la clé de secours de la VM (`shred -u`), exporter un nouvel en-tête.

Après chaque redémarrage d'atl-db : `sudo atlaslog-unlock-db`.

## Sauvegardes 3-2-1 (restic)

| Exemplaire | Emplacement |
|---|---|
| Production | PostgreSQL sur le volume LUKS d'atl-db |
| Copie locale | `/var/backups/restic-atlaslog` (disque système d'atl-db) |
| Copie hors VM | `sftp:backup-web:/restic-atlaslog`, compte `svc-backup` sur atl-web (SFTP seul, chroot, clé de la db uniquement) |

Restauration vérifiée dans une base `atlaslog_restauration` : 50 clients, 3 utilisateurs, même empreinte de contenu que la production.

Variable nécessaire au service planifié : `RESTIC_CACHE_DIR=/var/cache/restic`.
