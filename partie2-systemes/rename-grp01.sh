#!/usr/bin/env bash
# =============================================================================
#  rename-grp01.sh - Remplace l'identifiant generique GRPnn par GRP01
#  Projet integrateur AtlasLog - Membre 2 - a lancer sur atl-web PUIS atl-db
#  Usage : sudo bash rename-grp01.sh
#  Liste EXPLICITE de fichiers : /etc/fstab, /etc/lvm et l'initramfs ne sont
#  PAS touches (ils referencent le nom du groupe LVM, que l'on ne renomme pas).
# =============================================================================
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Lancer avec sudo."; exit 1; }
ANCIEN=GRPnn; NOUVEAU=GRP01
H=$(hostname)
case "$H" in
  atl-web*) ROLE=web ;;
  atl-db*)  ROLE=db  ;;
  *) echo "Hostname $H non reconnu"; exit 1 ;;
esac
NOUVEAU_H="atl-$ROLE-$NOUVEAU"
BK=/root/rename-backup-$(date +%Y%m%d-%H%M%S); mkdir -p "$BK"

FICHIERS=(/etc/hosts /etc/resolv.conf /etc/mailname /etc/nftables.conf)
if [[ $ROLE == web ]]; then
  FICHIERS+=(/etc/nginx/sites-available/atlaslog /etc/atlaslog/app.env)
else
  FICHIERS+=(/root/.ssh/config /usr/local/sbin/atlaslog-backup)
fi

echo "=== $H -> $NOUVEAU_H (domaine ${NOUVEAU,,}.atlaslog.local) ==="
for f in "${FICHIERS[@]}"; do
  [[ -f "$f" ]] || continue
  if grep -qiE "$ANCIEN" "$f"; then
    cp -a --parents "$f" "$BK"
    sed -i "s/$ANCIEN/$NOUVEAU/g; s/${ANCIEN,,}/${NOUVEAU,,}/g" "$f"
    echo "  modifie : $f"
  fi
done
hostnamectl set-hostname "$NOUVEAU_H"
echo "  hostname : $(hostname)"

if [[ $ROLE == web ]]; then
  nginx -t 2>&1 | tail -1
  systemctl reload nginx
  systemctl restart atlaslog
  sleep 2
  echo "  application : HTTP $(curl -s -o /dev/null -w '%{http_code}' http://localhost/)"
  echo "  resolution  : $(getent hosts atl-db-$NOUVEAU)"
else
  # nouvelle empreinte connue pour le nom atl-web-GRP01 (sauvegarde non interactive)
  ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes backup-web true >/dev/null 2>&1 || true
  echo "  resolution  : $(getent hosts atl-web-$NOUVEAU)"
fi

echo
echo "== Occurrences restantes de $ANCIEN (hors LVM/fstab, attendu : aucune) =="
grep -rIil "$ANCIEN" /etc /usr/local/sbin /opt/atlaslog /root/.ssh 2>/dev/null \
  | grep -vE '^/etc/(lvm/|fstab|ssh/ssh_host_)' || echo "  aucune"
echo
echo "Sauvegarde des fichiers d'origine : $BK"
echo ">>> Deconnectez-vous puis reconnectez-vous pour voir le nouveau prompt."
