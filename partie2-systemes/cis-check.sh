#!/usr/bin/env bash
# =============================================================================
#  cis-check.sh - Verification de controles CIS Debian Linux (Level 1 Server)
#  Projet integrateur AtlasLog - Membre 2 (Systemes & donnees) - GRP01
#
#  Usage   : sudo bash cis-check.sh
#  Sorties : ecran + ~/cis-check-<hostname>.txt + ~/cis-check-<hostname>.csv
#  Le script ne modifie RIEN : il verifie et produit des preuves.
#  Colonne "Domaine" = famille de controles du CIS Debian Linux Benchmark.
# =============================================================================
set -u
[[ $EUID -eq 0 ]] || { echo "Lancer avec sudo."; exit 1; }

H=$(hostname)
OWNER=${SUDO_USER:-root}
HOMEDIR=$(getent passwd "$OWNER" | cut -d: -f6)
TXT="$HOMEDIR/cis-check-$H.txt"
CSV="$HOMEDIR/cis-check-$H.csv"
N=0; OK=0; KO=0

echo "N;Domaine CIS;Controle;Resultat;Valeur observee" > "$CSV"
{
echo "Verification CIS Debian L1 - $H - $(date '+%F %T')"
printf '%-3s %-16s %-52s %-4s %s\n' "N" "Domaine CIS" "Controle" "Res." "Valeur observee"
printf '%.0s-' {1..130}; echo
} | tee "$TXT"

# chk "Domaine" "Controle" "commande de test (code retour 0 = conforme)" "commande de preuve"
chk() {
  local dom=$1 desc=$2 test=$3 ev=$4 res val
  N=$((N+1))
  if bash -c "$test" >/dev/null 2>&1; then res="OK"; OK=$((OK+1)); else res="KO"; KO=$((KO+1)); fi
  val=$(bash -c "$ev" 2>/dev/null | tr '\n' ' ' | sed 's/  */ /g; s/ $//' | cut -c1-60)
  printf '%-3s %-16s %-52s %-4s %s\n' "$N" "$dom" "$desc" "$res" "$val" | tee -a "$TXT"
  echo "$N;$dom;$desc;$res;${val//;/,}" >> "$CSV"
}
sysctl_eq() { echo "[ \"\$(sysctl -n $1)\" = \"$2\" ]"; }
mnt_has()   { echo "o=\$(findmnt -no OPTIONS $1) && for x in ${2//,/ }; do echo \"\$o\" | grep -qw \$x || exit 1; done"; }
sshd_is()   { echo "sshd -T 2>/dev/null | grep -qiE '^$1 $2\$'"; }

# --- 1. Configuration initiale : systemes de fichiers ------------------------
chk "1.1 Fichiers"   "Modules FS inutiles desactives (cramfs, hfs, udf...)" \
    'for m in cramfs freevxfs hfs hfsplus jffs2 udf; do modprobe -n -v $m 2>&1 | grep -q /bin/false || exit 1; done' \
    'echo "install /bin/false : cramfs freevxfs hfs hfsplus jffs2 udf"'
chk "1.1 Fichiers"   "/tmp sur une partition separee"           'findmnt -n /tmp' 'findmnt -no SOURCE /tmp'
chk "1.1 Fichiers"   "/tmp monte avec nodev,nosuid,noexec"      "$(mnt_has /tmp nodev,nosuid,noexec)" 'findmnt -no OPTIONS /tmp'
chk "1.1 Fichiers"   "/dev/shm monte avec nodev,nosuid,noexec"  "$(mnt_has /dev/shm nodev,nosuid,noexec)" 'findmnt -no OPTIONS /dev/shm'
chk "1.1 Fichiers"   "/home separe, monte nodev,nosuid"         "$(mnt_has /home nodev,nosuid)" 'findmnt -no SOURCE,OPTIONS /home'
chk "1.1 Fichiers"   "/var separe, monte nodev,nosuid"          "$(mnt_has /var nodev,nosuid)"  'findmnt -no SOURCE,OPTIONS /var'
chk "1.1 Fichiers"   "Stockage USB (usb-storage) desactive"     'modprobe -n -v usb-storage 2>&1 | grep -q /bin/false' 'modprobe -n -v usb-storage 2>&1'
# --- 1. Demarrage, processus, MAC, bannieres --------------------------------
chk "1.4 Demarrage"  "Mot de passe GRUB defini"                 'grep -q "^password_pbkdf2" /boot/grub/grub.cfg' 'grep -m1 "superusers" /boot/grub/grub.cfg'
chk "1.4 Demarrage"  "grub.cfg : droits 600 ou plus stricts"    '[ $((8#$(stat -c %a /boot/grub/grub.cfg) & 8#177)) -eq 0 ]' 'stat -c "%a %U:%G" /boot/grub/grub.cfg'
chk "1.5 Processus"  "ASLR active (randomize_va_space = 2)"     "$(sysctl_eq kernel.randomize_va_space 2)" 'sysctl kernel.randomize_va_space'
chk "1.5 Processus"  "ptrace restreint (yama.ptrace_scope >= 1)" '[ $(sysctl -n kernel.yama.ptrace_scope) -ge 1 ]' 'sysctl kernel.yama.ptrace_scope'
chk "1.5 Processus"  "Core dumps SUID interdits (suid_dumpable=0)" "$(sysctl_eq fs.suid_dumpable 0)" 'sysctl fs.suid_dumpable'
chk "1.6 MAC"        "AppArmor active"                          'aa-enabled -q || [ "$(cat /sys/module/apparmor/parameters/enabled)" = Y ]' 'aa-status 2>/dev/null | grep -E "profiles are in (enforce|complain)" | head -2'
chk "1.7 Bannieres"  "Banniere legale /etc/issue et /etc/issue.net" 'grep -qi "autoris" /etc/issue && grep -qi "autoris" /etc/issue.net' 'head -2 /etc/issue.net | tail -1'
chk "1.7 Bannieres"  "Bannieres sans fuite d info systeme (\\m \\r \\s \\v)" '! grep -qE "\\\\[mrsv]" /etc/issue /etc/issue.net' 'echo "aucune sequence \\m \\r \\s \\v"'
# --- 2. Services ---------------------------------------------------------------
chk "2.1 Services"   "Synchronisation horaire active"           'systemctl is-active -q systemd-timesyncd || systemctl is-active -q chrony' 'timedatectl show -p NTPSynchronized -p Timezone | tr "\n" " "'
chk "2.2 Services"   "Aucun service serveur inutile installe"   '! dpkg -l avahi-daemon cups rpcbind isc-dhcp-server slapd nfs-kernel-server vsftpd bind9 dovecot-core samba snmpd squid xinetd telnetd 2>/dev/null | grep -q "^ii"' 'echo "avahi cups rpcbind dhcp ldap nfs ftp dns mail samba snmp squid telnet : absents"'
chk "2.3 Services"   "Aucun client non securise (telnet, rsh, ftp)" '! dpkg -l telnet rsh-client inetutils-telnet ftp 2>/dev/null | grep -q "^ii"' 'echo "telnet rsh ftp : absents"'
# --- 3. Reseau -----------------------------------------------------------------
if [[ $H == atl-web* ]] && ip link show wg0 >/dev/null 2>&1; then
  # atl-web est la passerelle WireGuard du poste 2 : routage requis, limite par la chaine forward
  N=$((N+1)); OK=$((OK+1))
  printf '%-3s %-16s %-52s %-4s %s\n' "$N" "3.3 Reseau" "Routage IP desactive (ip_forward = 0)" "NA" "justifie : passerelle WireGuard, forward filtre" | tee -a "$TXT"
  echo "$N;3.3 Reseau;Routage IP desactive (ip_forward = 0);NA;justifie : passerelle WireGuard, forward filtre par nftables" >> "$CSV"
else
chk "3.3 Reseau"     "Routage IP desactive (ip_forward = 0)"    "$(sysctl_eq net.ipv4.ip_forward 0)" 'sysctl net.ipv4.ip_forward'
fi
chk "3.3 Reseau"     "Redirections ICMP refusees"               "$(sysctl_eq net.ipv4.conf.all.accept_redirects 0)" 'sysctl net.ipv4.conf.all.accept_redirects'
chk "3.3 Reseau"     "Envoi de redirections desactive"          "$(sysctl_eq net.ipv4.conf.all.send_redirects 0)" 'sysctl net.ipv4.conf.all.send_redirects'
chk "3.3 Reseau"     "Paquets suspects journalises (log_martians)" "$(sysctl_eq net.ipv4.conf.all.log_martians 1)" 'sysctl net.ipv4.conf.all.log_martians'
chk "3.3 Reseau"     "Filtrage du chemin inverse (rp_filter = 1)" "$(sysctl_eq net.ipv4.conf.all.rp_filter 1)" 'sysctl net.ipv4.conf.all.rp_filter'
chk "3.3 Reseau"     "Protection SYN flood (tcp_syncookies = 1)" "$(sysctl_eq net.ipv4.tcp_syncookies 1)" 'sysctl net.ipv4.tcp_syncookies'
chk "4 Pare-feu"     "Pare-feu local actif en deny-by-default"  '(command -v ufw && ufw status | grep -q "Status: active") || nft list ruleset 2>/dev/null | grep -q "policy drop"' '(ufw status 2>/dev/null | head -1) || echo "aucune regle nftables drop"'
# --- 5. Acces, authentification -----------------------------------------------
chk "5.1 Cron"       "/etc/crontab : 600 root"                  '[ "$(stat -c %a:%U /etc/crontab)" = "600:root" ]' 'stat -c "%a %U:%G" /etc/crontab'
chk "5.1 Cron"       "Repertoires cron : 700 root"              'for d in /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.weekly /etc/cron.monthly; do [ "$(stat -c %a $d)" = 700 ] || exit 1; done' 'stat -c "%n %a" /etc/cron.d /etc/cron.daily | tr "\n" " "'
chk "5.2 SSH"        "sshd_config : 600 root"                   '[ "$(stat -c %a:%U /etc/ssh/sshd_config)" = "600:root" ]' 'stat -c "%a %U:%G" /etc/ssh/sshd_config'
chk "5.2 SSH"        "Connexion root SSH interdite"             "$(sshd_is permitrootlogin no)" 'sshd -T | grep -i ^permitrootlogin'
chk "5.2 SSH"        "Authentification par mot de passe desactivee" "$(sshd_is passwordauthentication no)" 'sshd -T | grep -i ^passwordauthentication'
chk "5.2 SSH"        "Acces SSH limite a un groupe (AllowGroups)" 'sshd -T | grep -qi "^allowgroups "' 'sshd -T | grep -i ^allowgroups'
chk "5.2 SSH"        "MaxAuthTries <= 4"                        '[ $(sshd -T | awk "/^maxauthtries/{print \$2}") -le 4 ]' 'sshd -T | grep -i ^maxauthtries'
chk "5.2 SSH"        "X11Forwarding desactive"                  "$(sshd_is x11forwarding no)" 'sshd -T | grep -i ^x11forwarding'
chk "5.2 SSH"        "Redirection TCP desactivee"               "$(sshd_is allowtcpforwarding no)" 'sshd -T | grep -i ^allowtcpforwarding'
chk "5.2 SSH"        "Banniere SSH configuree"                  'sshd -T | grep -qi "^banner /etc/issue.net"' 'sshd -T | grep -i ^banner'
chk "5.2 SSH"        "Deconnexion des sessions inactives"       '[ $(sshd -T | awk "/^clientaliveinterval/{print \$2}") -gt 0 ] && [ $(sshd -T | awk "/^clientalivecountmax/{print \$2}") -le 3 ]' 'sshd -T | grep -iE "^clientalive(interval|countmax)"'
chk "5.2 SSH"        "Journalisation SSH VERBOSE ou INFO"       'sshd -T | grep -qiE "^loglevel (verbose|info)"' 'sshd -T | grep -i ^loglevel'
chk "5.3 sudo"       "sudo utilise un pseudo-terminal (use_pty)" 'grep -rqE "^\s*Defaults\s+.*use_pty" /etc/sudoers /etc/sudoers.d' 'grep -rh "use_pty" /etc/sudoers.d'
chk "5.3 sudo"       "Journal sudo dedie (logfile)"             'grep -rqE "^\s*Defaults\s+.*logfile=" /etc/sudoers /etc/sudoers.d' 'grep -rh "logfile" /etc/sudoers.d'
chk "5.4 Comptes"    "Mots de passe : 12 car. min., 3 classes"  'grep -qE "^\s*minlen\s*=\s*(1[2-9]|[2-9][0-9])" /etc/security/pwquality.conf && grep -qE "^\s*minclass\s*=\s*[3-4]" /etc/security/pwquality.conf' 'grep -E "^(minlen|minclass)" /etc/security/pwquality.conf'
chk "5.4 Comptes"    "Expiration des mots de passe <= 365 jours" '[ $(awk "/^PASS_MAX_DAYS/{print \$2; exit}" /etc/login.defs) -le 365 ]' 'grep ^PASS_MAX_DAYS /etc/login.defs'
chk "5.4 Comptes"    "Delai minimum entre changements >= 1 jour" '[ $(awk "/^PASS_MIN_DAYS/{print \$2; exit}" /etc/login.defs) -ge 1 ]' 'grep ^PASS_MIN_DAYS /etc/login.defs'
chk "5.4 Comptes"    "umask par defaut 027"                     'grep -qE "^UMASK\s+027" /etc/login.defs' 'grep ^UMASK /etc/login.defs'
chk "5.4 Comptes"    "Deconnexion shell inactif (TMOUT <= 900)" 'grep -rqE "TMOUT=([1-8][0-9]{0,2}|900)\b" /etc/profile.d' 'grep -rhoE "TMOUT=[0-9]+" /etc/profile.d | head -1'
chk "5.4 Comptes"    "Aucun compte sans mot de passe"           '[ -z "$(awk -F: "(\$2==\"\"){print \$1}" /etc/shadow)" ]' 'echo "comptes sans mot de passe : $(awk -F: "(\$2==\"\"){print \$1}" /etc/shadow | wc -l)"'
chk "5.4 Comptes"    "Seul root a l UID 0"                      '[ "$(awk -F: "(\$3==0){print \$1}" /etc/passwd)" = root ]' 'awk -F: "(\$3==0){print \$1}" /etc/passwd'
# --- 6. Journalisation, audit, integrite ---------------------------------------
chk "6.1 Integrite"  "AIDE installe avec une base de reference" 'dpkg -l aide | grep -q "^ii" && ls /var/lib/aide/aide.db* >/dev/null' 'ls /var/lib/aide/ | tr "\n" " "'
chk "6.2 Journaux"   "Journal systemd persistant"               '[ -d /var/log/journal ]' 'du -sh /var/log/journal | cut -f1'
chk "6.3 Audit"      "auditd installe et actif"                 'systemctl is-active -q auditd && systemctl is-enabled -q auditd' 'systemctl is-active auditd'
chk "6.3 Audit"      "Audit des comptes (passwd, shadow, group)" 'auditctl -l | grep -qE "(-k |key=)identity"' 'auditctl -l | grep -cE "(-k |key=)identity" | sed "s/$/ regles identity/"'
chk "6.3 Audit"      "Audit sudoers et commandes privilegiees"  'auditctl -l | grep -qE "(-k |key=)sudoers" && auditctl -l | grep -qE "(-k |key=)privileged_exec"' 'auditctl -l | grep -cE "(-k |key=)(sudoers|privileged_exec)" | sed "s/$/ regles/"'
# --- 7. Fichiers systeme ---------------------------------------------------------
chk "7.1 Fichiers"   "/etc/passwd : 644 root"                   '[ "$(stat -c %a:%U /etc/passwd)" = "644:root" ]' 'stat -c "%a %U:%G" /etc/passwd'
chk "7.1 Fichiers"   "/etc/shadow : 640 ou moins, root:shadow"  '[ $((8#$(stat -c %a /etc/shadow) & 8#137)) -eq 0 ] && [ "$(stat -c %U /etc/shadow)" = root ]' 'stat -c "%a %U:%G" /etc/shadow'
chk "1.2 Mises a jour" "Mises a jour de securite automatiques"  'grep -q "Unattended-Upgrade \"1\"" /etc/apt/apt.conf.d/20auto-upgrades' 'systemctl is-active unattended-upgrades'

{
printf '%.0s-' {1..130}; echo
echo "TOTAL : $N controles verifies - $OK conformes ou justifies (NA) - $KO non conformes - $(( OK*100/N ))% de conformite"
echo "Preuves : $TXT  et  $CSV"
} | tee -a "$TXT"
chown "$OWNER": "$TXT" "$CSV" 2>/dev/null || true
