#!/usr/bin/env bash
# =============================================================================
#  firewall-grp01.sh - Pare-feu nftables deny-by-default des VM du Membre 2
#  Projet integrateur AtlasLog - GRP01 - Matrice de flux v1.3 (Membre 1)
#
#  Usage : sudo bash firewall-grp01.sh        (sur atl-web OU atl-db)
#  - detecte le role de la VM d'apres son hostname (atl-web* / atl-db*)
#  - applique les regles en ENTREE de l'onglet "Regles par VM" de la matrice
#  - restreint sshd (AllowUsers) comme demande par F20 / F21
#  - FILET DE SECURITE : retour arriere automatique apres 120 s si la
#    nouvelle configuration n'est pas confirmee (pas de perte d'acces SSH)
# =============================================================================
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Lancer avec sudo."; exit 1; }

ADMIN=${SUDO_USER:-marwane.ouahid}
H=$(hostname)
case "$H" in
  atl-web*) ROLE=web ;;
  atl-db*)  ROLE=db  ;;
  *) echo "Hostname $H non reconnu (attendu atl-web-... ou atl-db-...)"; exit 1 ;;
esac

PROJET=10.100.0.0/24      # reseau du projet (toutes les VM)
BASTION=10.100.0.2        # atl-vpn (F02)
HOTE_M2=10.100.0.65       # PC du Membre 2, carte host-only (F21)
WEB=10.100.0.66
DB=10.100.0.67

# --- Regles d'ENTREE propres a chaque VM (onglet "Regles par VM") ------------
if [[ $ROLE == web ]]; then
  REGLES_ROLE="
    ip saddr $PROJET tcp dport { 80, 443 } counter accept comment \"F04 HTTP/HTTPS application\"
    ip saddr { $BASTION, $HOTE_M2, $DB } tcp dport 22 counter accept comment \"F02 F20 F21 SSH / SFTP svc-backup\""
  SSH_ALLOW="AllowUsers $ADMIN@$HOTE_M2 $ADMIN@$BASTION svc-backup@$DB"
  # atl-web = passerelle WireGuard du poste 2 : flux de la matrice qui la TRAVERSENT
  REGLES_FORWARD="
    ct state established,related accept
    ct state invalid drop
    iifname \"wg0\" oifname \"ens36\" ip saddr $BASTION ip daddr $DB tcp dport 22 counter accept comment \"F02 bastion -> atl-db SSH\"
    iifname \"ens36\" oifname \"wg0\" ip saddr $DB ip daddr 10.100.0.3 tcp dport { 1514, 1515 } counter accept comment \"F06 atl-db -> SIEM Wazuh\"
    iifname \"ens36\" oifname \"wg0\" ip saddr $DB ip daddr 10.100.0.3 udp dport 514 counter accept comment \"F07 atl-db -> SIEM syslog\"
    iifname \"ens36\" oifname \"wg0\" ip saddr $DB ip daddr 10.100.0.34 meta l4proto { tcp, udp } th dport 53 counter accept comment \"F09 atl-db -> DNS atl-dc\"
    iifname \"ens36\" oifname \"wg0\" ip saddr $DB ip daddr 10.100.0.34 udp dport 123 counter accept comment \"F10 atl-db -> NTP atl-dc\"
    ip saddr $PROJET ip daddr $PROJET icmp type echo-request limit rate 5/second counter accept comment \"F16 ping a travers le tunnel\""
  # Tailscale ne doit jamais etre route dans le tunnel WireGuard qu'il transporte (incident du 22/12)
  REGLES_OUTPUT="
    oifname \"wg0\" udp sport 41641 counter drop comment \"Anti-boucle Tailscale dans WireGuard\""
else
  REGLES_FORWARD=""
  REGLES_OUTPUT=""
  REGLES_ROLE="
    ip saddr $WEB tcp dport 5432 counter accept comment \"F05 PostgreSQL depuis atl-web uniquement\"
    ip saddr { $BASTION, $HOTE_M2 } tcp dport 22 counter accept comment \"F02 F21 SSH administration\""
  SSH_ALLOW="AllowUsers $ADMIN@$HOTE_M2 $ADMIN@$BASTION"
fi

TMP=$(mktemp /tmp/grp01-nft.XXXXXX)
cat > "$TMP" <<EOF
#!/usr/sbin/nft -f
# Pare-feu AtlasLog GRP01 - $H - matrice de flux v1.3 - deny-by-default
# (table dediee : les tables de fail2ban ne sont pas touchees)
table inet grp01_filter
delete table inet grp01_filter

table inet grp01_filter {
  chain input {
    type filter hook input priority filter; policy drop;

    ct state established,related accept comment "Reponses aux connexions sortantes"
    ct state invalid drop
    iif "lo" accept

    iifname "ens33" udp sport 67 udp dport 68 accept comment "DHCP du NAT VMware (mises a jour apt, F17)"
    icmpv6 type { nd-neighbor-solicit, nd-neighbor-advert, nd-router-advert } accept comment "IPv6 voisinage"
$REGLES_ROLE
    ip saddr $PROJET icmp type echo-request limit rate 5/second counter accept comment "F16 ping limite"

    meta pkttype { broadcast, multicast } counter drop comment "Bruit LAN ignore sans journalisation"
    limit rate 10/minute log prefix "GRP01-DROP-IN " level info
    counter comment "F99 tout le reste : refuse"
  }

  chain forward {
    type filter hook forward priority filter; policy drop;
$REGLES_FORWARD
    limit rate 10/minute log prefix "GRP01-DROP-FWD " level info
    counter comment "F99 tout autre flux route : refuse"
  }

  chain output {
    type filter hook output priority filter; policy accept;
$REGLES_OUTPUT
  }
}
EOF

echo "=== $H : role $ROLE ==="
apt-get install -y -q nftables > /dev/null
nft -c -f "$TMP" || { echo "ERREUR de syntaxe nftables : rien n'a ete applique."; exit 1; }

# --- Filet de securite : retour arriere automatique dans 120 s ---------------
SSHD_FILE=/etc/ssh/sshd_config.d/15-allowusers-grp01.conf
systemctl stop grp01-fw-rollback.timer 2>/dev/null || true
systemd-run --quiet --unit=grp01-fw-rollback --on-active=120 /bin/sh -c \
  "nft delete table inet grp01_filter; rm -f $SSHD_FILE; systemctl reload ssh"
echo ">>> Retour arriere automatique programme dans 120 s."

# --- Application -------------------------------------------------------------
nft -f "$TMP"
printf '# GRP01 - matrice de flux v1.3 (F02 F20 F21) - lue avant les blocs Match\n%s\n' "$SSH_ALLOW" > "$SSHD_FILE"
chmod 600 "$SSHD_FILE"
sshd -t && systemctl reload ssh
systemctl restart fail2ban 2>/dev/null || true
echo "Pare-feu et restriction sshd appliques."
echo
echo ">>> OUVREZ UN 2e TERMINAL et testez : ssh web hostname / ssh db hostname"
read -r -t 110 -p ">>> Tapez OUI si la connexion fonctionne (sinon retour arriere auto) : " REP < /dev/tty || REP=""

if [[ "${REP^^}" == "OUI" ]]; then
  systemctl stop grp01-fw-rollback.timer 2>/dev/null || true
  install -m 755 "$TMP" /etc/nftables.conf
  systemctl enable --now nftables > /dev/null 2>&1
  rm -f "$TMP"
  echo "CONFIRME : configuration rendue persistante (/etc/nftables.conf, nftables.service)."
  echo
  nft list table inet grp01_filter
  echo
  grep -h AllowUsers "$SSHD_FILE"
else
  echo "Non confirme : le retour arriere automatique va restaurer l'etat precedent."
fi
