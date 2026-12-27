#!/usr/bin/env bash
# =============================================================================
#  harden.sh - Durcissement des VM Linux AtlasLog (Debian 13 "Trixie")
#  Projet integrateur - Securite des infrastructures et Cloud - Mundiapolis
#  Auteur : Marwane Ouahid (Membre 2 - Systemes & donnees) - GRP01
#
#  Usage   : sudo bash harden.sh          (depuis le compte admin prenom.nom)
#  Journal : /var/log/harden-atlaslog.log
#  Backup  : /root/harden-backup-<date>/  (copie des fichiers modifies)
#
#  Referentiels : suggestions Lynis 3.1.4 + CIS Debian Linux Benchmark (Level 1)
#  Le script est idempotent : il peut etre relance sans effet de bord.
# =============================================================================
set -euo pipefail

LOG=/var/log/harden-atlaslog.log
BACKUP=/root/harden-backup-$(date +%Y%m%d-%H%M%S)
SSH_GROUP=sshusers

[[ $EUID -eq 0 ]] || { echo "Erreur : lancer avec sudo."; exit 1; }
ADMIN=${SUDO_USER:-}
[[ -n "$ADMIN" && "$ADMIN" != root ]] || { echo "Erreur : lancer via sudo depuis le compte admin prenom.nom (pas root directement)."; exit 1; }

exec > >(tee -a "$LOG") 2>&1
mkdir -p "$BACKUP"

step()   { echo; echo "=== [$(date +%T)] $* ==="; }
backup() { for f in "$@"; do [[ -e "$f" ]] && cp -a --parents "$f" "$BACKUP" || true; done; }
set_logindefs() { # set_logindefs CLE VALEUR (une seule ligne active, commentaires intacts)
  sed -i -E "/^[[:space:]]*$1[[:space:]]/d" /etc/login.defs
  printf '%s\t%s\n' "$1" "$2" >> /etc/login.defs
}

echo "Durcissement AtlasLog - $(hostname) - $(date '+%F %T') - admin : $ADMIN"

# -----------------------------------------------------------------------------
step "0. Verification de securite : cle SSH de l'admin"
# -----------------------------------------------------------------------------
AK="$(getent passwd "$ADMIN" | cut -d: -f6)/.ssh/authorized_keys"
if [[ -s "$AK" ]]; then
  PASSAUTH=no
  echo "OK : cle SSH trouvee ($AK) -> l'authentification par mot de passe sera desactivee."
else
  PASSAUTH=yes
  echo "ATTENTION : aucune cle SSH dans $AK -> mot de passe SSH CONSERVE pour ne pas perdre l'acces."
  echo "            Installer la cle puis relancer le script."
fi

# -----------------------------------------------------------------------------
step "1. Paquets de securite"
# -----------------------------------------------------------------------------
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -y -q --no-install-recommends \
  libpam-tmpdir libpam-pwquality cracklib-runtime needrestart fail2ban python3-systemd \
  debsums apt-show-versions unattended-upgrades auditd sysstat acct \
  rkhunter aide aide-common
mkdir -p /etc/needrestart/conf.d
echo "\$nrconf{restart} = 'a';" > /etc/needrestart/conf.d/50-atlaslog.conf

# -----------------------------------------------------------------------------
step "2. SSH : cles uniquement, root interdit, groupe restreint, banniere"
# -----------------------------------------------------------------------------
backup /etc/ssh/sshd_config /etc/ssh/sshd_config.d
groupadd -f "$SSH_GROUP"
usermod -aG "$SSH_GROUP" "$ADMIN"
cat > /etc/ssh/sshd_config.d/10-atlaslog.conf <<EOF
# Durcissement SSH AtlasLog (harden.sh) - prioritaire sur sshd_config
PermitRootLogin no
PasswordAuthentication $PASSAUTH
KbdInteractiveAuthentication no
PubkeyAuthentication yes
PermitEmptyPasswords no
AllowGroups $SSH_GROUP
MaxAuthTries 3
MaxSessions 2
LoginGraceTime 30
ClientAliveInterval 300
ClientAliveCountMax 2
TCPKeepAlive no
X11Forwarding no
AllowTcpForwarding no
AllowAgentForwarding no
LogLevel VERBOSE
Banner /etc/issue.net
EOF
chmod 600 /etc/ssh/sshd_config /etc/ssh/sshd_config.d/10-atlaslog.conf

# -----------------------------------------------------------------------------
step "3. Bannieres legales"
# -----------------------------------------------------------------------------
backup /etc/issue /etc/issue.net /etc/motd
cat > /etc/issue.net <<'EOF'
###################################################################
#  AtlasLog - Systeme prive / Private system                      #
#  Acces reserve aux personnes autorisees. Toute activite est     #
#  journalisee et surveillee (all activity is monitored and       #
#  recorded). Unauthorized access or use is prohibited and        #
#  subject to legal prosecution under applicable law.             #
###################################################################
EOF
cp /etc/issue.net /etc/issue
: > /etc/motd
chmod 644 /etc/issue /etc/issue.net

if ! sshd -t; then
  echo "ERREUR : configuration SSH invalide -> retrait du fichier, SSH inchange."
  rm -f /etc/ssh/sshd_config.d/10-atlaslog.conf
  exit 1
fi
systemctl reload ssh
echo "SSH recharge (configuration validee par sshd -t)."

# -----------------------------------------------------------------------------
step "4. sudo : restreint au groupe sudo, commandes journalisees"
# -----------------------------------------------------------------------------
backup /etc/sudoers.d
cat > /etc/sudoers.d/10-atlaslog <<'EOF'
# Durcissement sudo AtlasLog (harden.sh)
Defaults use_pty
Defaults logfile="/var/log/sudo.log"
Defaults passwd_tries=3
Defaults timestamp_timeout=5
EOF
chmod 440 /etc/sudoers.d/10-atlaslog
chmod 750 /etc/sudoers.d
visudo -c
echo "Membres du groupe sudo : $(getent group sudo | cut -d: -f4)"

# -----------------------------------------------------------------------------
step "5. Politique de mots de passe, umask, expiration de session"
# -----------------------------------------------------------------------------
backup /etc/login.defs /etc/security/pwquality.conf /etc/profile
set_logindefs PASS_MAX_DAYS 90
set_logindefs PASS_MIN_DAYS 1
set_logindefs PASS_WARN_AGE 14
set_logindefs UMASK 027
set_logindefs SHA_CRYPT_MIN_ROUNDS 5000
set_logindefs SHA_CRYPT_MAX_ROUNDS 10000
for u in $(awk -F: '$3>=1000 && $3<60000 {print $1}' /etc/passwd); do
  chage --maxdays 90 --mindays 1 --warndays 14 "$u"
  chmod 750 "$(getent passwd "$u" | cut -d: -f6)" 2>/dev/null || true
done
cat > /etc/security/pwquality.conf <<'EOF'
# Politique AtlasLog : 12 caracteres minimum, 3 classes de caracteres
minlen = 12
minclass = 3
maxrepeat = 3
dictcheck = 1
enforce_for_root
EOF
grep -q "umask 027" /etc/profile || echo "umask 027" >> /etc/profile
cat > /etc/profile.d/99-atlaslog.sh <<'EOF'
# AtlasLog : umask restrictif + deconnexion apres 15 min d'inactivite
umask 027
if [ "${TMOUT:-}" != "900" ]; then TMOUT=900; readonly TMOUT; export TMOUT; fi
EOF

# -----------------------------------------------------------------------------
step "6. Noyau (sysctl)"
# -----------------------------------------------------------------------------
cat > /etc/sysctl.d/99-atlaslog.conf <<'EOF'
# Durcissement noyau AtlasLog (valeurs attendues par Lynis KRNL-6000 / CIS 3.x)
dev.tty.ldisc_autoload = 0
fs.protected_fifos = 2
kernel.kptr_restrict = 2
kernel.sysrq = 0
kernel.unprivileged_bpf_disabled = 1
kernel.yama.ptrace_scope = 1
net.core.bpf_jit_harden = 2
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.default.send_redirects = 0
net.ipv4.conf.all.log_martians = 1
net.ipv4.conf.default.log_martians = 1
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv6.conf.all.accept_redirects = 0
net.ipv6.conf.default.accept_redirects = 0
# kernel.modules_disabled = 1 volontairement NON applique (bloquerait le chargement
# de modules legitimes apres le demarrage) -> ecart justifie dans le rapport.
EOF
sysctl --system > /dev/null
echo "Parametres sysctl appliques."

# -----------------------------------------------------------------------------
step "7. Modules noyau inutiles (stockage amovible, protocoles, systemes de fichiers)"
# -----------------------------------------------------------------------------
: > /etc/modprobe.d/atlaslog-blacklist.conf
for m in usb-storage firewire-core firewire-ohci dccp sctp rds tipc cramfs freevxfs hfs hfsplus jffs2 udf; do
  printf 'blacklist %s\ninstall %s /bin/false\n' "$m" "$m" >> /etc/modprobe.d/atlaslog-blacklist.conf
done
echo "Modules bloques : usb-storage firewire dccp sctp rds tipc cramfs freevxfs hfs hfsplus jffs2 udf"

# -----------------------------------------------------------------------------
step "8. Options de montage (nodev, nosuid, noexec)"
# -----------------------------------------------------------------------------
backup /etc/fstab
harden_mount() { # harden_mount POINT_DE_MONTAGE OPTIONS
  local mp=$1 opts=$2
  awk -v m="$mp" '$1 !~ /^#/ && $2==m' /etc/fstab | grep -q . || { echo "  $mp : absent de fstab, ignore"; return; }
  awk -v m="$mp" -v o="$opts" 'BEGIN{OFS="\t"}
    $1 !~ /^#/ && $2==m { n=split(o,a,","); for(i=1;i<=n;i++) if ($4 !~ "(^|,)"a[i]"(,|$)") $4=$4","a[i] }
    {print}' /etc/fstab > /etc/fstab.new && mv /etc/fstab.new /etc/fstab
  mount -o remount "$mp" && echo "  $mp : $opts"
}
harden_mount /tmp  nodev,nosuid,noexec
harden_mount /home nodev,nosuid
harden_mount /var  nodev,nosuid
harden_mount /boot nodev,nosuid,noexec
if ! awk '$1 !~ /^#/ && $2=="/dev/shm"' /etc/fstab | grep -q .; then
  printf 'tmpfs\t/dev/shm\ttmpfs\tdefaults,nodev,nosuid,noexec\t0\t0\n' >> /etc/fstab
fi
mount -o remount,nodev,nosuid,noexec /dev/shm && echo "  /dev/shm : nodev,nosuid,noexec"
chmod 644 /etc/fstab
systemctl daemon-reload
findmnt --verify --tab-file /etc/fstab || true

# -----------------------------------------------------------------------------
step "9. Services : desactivation des services inutiles"
# -----------------------------------------------------------------------------
# vgauth : service d'authentification invite VMware (API vSphere) - inutile ici
systemctl disable --now vgauth.service 2>/dev/null && echo "  vgauth desactive" || true
# systemd-networkd : doublon de ifupdown (le reseau est gere par /etc/network/interfaces)
if ! ls /etc/systemd/network/*.network >/dev/null 2>&1; then
  systemctl disable --now systemd-networkd.service systemd-networkd.socket 2>/dev/null && echo "  systemd-networkd desactive (doublon ifupdown)" || true
fi

# -----------------------------------------------------------------------------
step "10. Journalisation et audit (auditd, sysstat, comptabilite des processus)"
# -----------------------------------------------------------------------------
cat > /etc/audit/rules.d/50-atlaslog.rules <<'EOF'
## Regles d'audit AtlasLog (harden.sh)
-w /etc/passwd -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/group -p wa -k identity
-w /etc/gshadow -p wa -k identity
-w /etc/sudoers -p wa -k sudoers
-w /etc/sudoers.d/ -p wa -k sudoers
-w /etc/ssh/sshd_config -p wa -k sshd
-w /etc/ssh/sshd_config.d/ -p wa -k sshd
-w /var/log/sudo.log -p wa -k sudolog
## Toute commande executee en root par un utilisateur humain (sudo inclus)
-a always,exit -F arch=b64 -S execve -F euid=0 -F auid>=1000 -F auid!=unset -k privileged_exec
EOF
systemctl enable --now auditd
augenrules --load > /dev/null 2>&1 || true
sed -i 's/^ENABLED=.*/ENABLED="true"/' /etc/default/sysstat 2>/dev/null || true
systemctl enable --now sysstat acct 2>/dev/null || true
echo "auditd, sysstat et acct actifs."

# -----------------------------------------------------------------------------
step "11. fail2ban (protection SSH contre le brute force)"
# -----------------------------------------------------------------------------
cat > /etc/fail2ban/jail.local <<'EOF'
[DEFAULT]
backend  = systemd
bantime  = 15m
findtime = 10m
# 6 essais : laisse passer le scenario de test SIEM "5 echecs puis 1 succes"
maxretry = 6
ignoreip = 127.0.0.1/8 ::1

[sshd]
enabled = true
EOF
systemctl enable fail2ban
systemctl restart fail2ban
echo "fail2ban actif (jail sshd)."

# -----------------------------------------------------------------------------
step "12. Permissions de fichiers sensibles"
# -----------------------------------------------------------------------------
chmod 600 /etc/crontab
chmod 700 /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.weekly /etc/cron.monthly
if [[ -d /etc/postgresql ]]; then
  # Specifique atl-db : fichiers de configuration PostgreSQL non lisibles par tous (Lynis DBS-1828)
  chown postgres:postgres /etc/postgresql/*/main/*.conf
  chmod 640 /etc/postgresql/*/main/*.conf
  echo "  Configuration PostgreSQL : 640 postgres:postgres"
fi

# -----------------------------------------------------------------------------
step "13. Mises a jour de securite automatiques"
# -----------------------------------------------------------------------------
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF
systemctl enable --now unattended-upgrades
echo "unattended-upgrades actif."

# -----------------------------------------------------------------------------
step "14. Mot de passe GRUB (optionnel)"
# -----------------------------------------------------------------------------
read -rp "Proteger GRUB par mot de passe ? (bloque l'astuce init=/bin/bash) [o/N] " REP < /dev/tty || REP=n
if [[ "${REP,,}" == o* ]]; then
  read -rsp "Mot de passe GRUB : " G1 < /dev/tty; echo
  read -rsp "Confirmer         : " G2 < /dev/tty; echo
  if [[ -n "$G1" && "$G1" == "$G2" ]]; then
    backup /etc/grub.d
    HASH=$(printf '%s\n%s\n' "$G1" "$G1" | grub-mkpasswd-pbkdf2 | awk '/grub.pbkdf2/{print $NF}')
    cat > /etc/grub.d/01_atlaslog_password <<EOF
#!/bin/sh
cat <<'EOT'
set superusers="$ADMIN"
password_pbkdf2 $ADMIN $HASH
EOT
EOF
    chmod 755 /etc/grub.d/01_atlaslog_password
    # Demarrage normal sans mot de passe ; seule l'edition / le menu avance en demande un
    sed -i '/^CLASS="--class gnu-linux --class gnu --class os"$/ s/"$/ --unrestricted"/' /etc/grub.d/10_linux
    update-grub 2>/dev/null
    if grep -q -- "--unrestricted" /boot/grub/grub.cfg; then
      echo "GRUB protege (superuser : $ADMIN). Demarrage normal sans mot de passe."
    else
      echo "ERREUR : --unrestricted absent -> annulation pour ne pas bloquer le demarrage."
      rm -f /etc/grub.d/01_atlaslog_password; update-grub 2>/dev/null
    fi
  else
    echo "Mots de passe differents ou vides -> GRUB non modifie."
  fi
  unset G1 G2
else
  echo "GRUB non modifie."
fi

# -----------------------------------------------------------------------------
step "15. Outils d'integrite et anti-rootkit (peut prendre quelques minutes)"
# -----------------------------------------------------------------------------
rkhunter --propupd -q || true
echo "rkhunter : base de reference creee."
echo "AIDE : initialisation de la base d'integrite..."
aideinit -y -f > /dev/null 2>&1 && echo "AIDE : base initialisee." || echo "AIDE : a initialiser manuellement (aideinit -y -f)."

# -----------------------------------------------------------------------------
step "TERMINE"
# -----------------------------------------------------------------------------
echo "Sauvegarde des fichiers d'origine : $BACKUP"
echo "Journal complet                   : $LOG"
echo
echo ">>> NE FERMEZ PAS cette session SSH : ouvrez un 2e terminal et testez"
echo ">>> la connexion par cle AVANT de vous deconnecter."
echo ">>> Puis lancez l'audit 'apres' : sudo lynis audit system --quick"
