#!/usr/bin/env bash
# Reset d'une machine equipe vers l'etat "jour 0" du TP (Operation Dossier Classe).
#
# A lancer EN ROOT, EN LOCAL sur la machine equipe (console, ou mode recovery
# GRUB si l'acces root a ete casse). Hors-ligne : n'installe rien (ssh, samba,
# ufw, fail2ban sont deja dans l'image master).
#
#   sudo ./reset-equipe.sh "FLAG{A-nouveau-jeton}"   # nouvelle manche, nouveau flag
#   sudo ./reset-equipe.sh                            # garde le flag existant
#
# ATTENTION : un reset logiciel n'efface pas forcement une persistance exotique
# posee par un attaquant root (binaire modifie, unit systemd, module noyau...).
# Pour un reset BLINDE, re-imager le disque (Clonezilla) depuis l'image master.
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "A lancer en root."; exit 1; }

FLAG="${1:-}"

echo "[*] Comptes : root/root + suppression des comptes etudiants (UID>=1000 sauf svc)"
echo 'root:root' | chpasswd
awk -F: '$3>=1000 && $3<65534 && $1!="svc"{print $1}' /etc/passwd | while read -r u; do
    pkill -u "$u" 2>/dev/null || true
    userdel -rf "$u" 2>/dev/null || true
done

echo "[*] Compte cache svc : recreation + mot de passe + sudoers"
id svc >/dev/null 2>&1 || useradd -m -s /bin/bash svc
echo 'svc:Svc2024!' | chpasswd
echo 'svc ALL=(root) NOPASSWD: /usr/bin/find' > /etc/sudoers.d/90-svc
chmod 440 /etc/sudoers.d/90-svc
find /etc/sudoers.d -maxdepth 1 -type f ! -name '90-svc' ! -name 'README' -delete

echo "[*] SSH : config baseline (root autorise) + nettoyage cles/drop-ins"
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
rm -f /etc/ssh/sshd_config.d/*.conf 2>/dev/null || true
rm -f /root/.ssh/authorized_keys /home/svc/.ssh/authorized_keys 2>/dev/null || true
systemctl restart ssh 2>/dev/null || systemctl restart sshd 2>/dev/null || true

echo "[*] Samba : smb.conf baseline (partage invite)"
cat > /etc/samba/smb.conf <<'EOF'
[global]
   workgroup = WORKGROUP
   map to guest = bad user
   server min protocol = NT1

[dossier]
   path = /opt/dossier
   browseable = yes
   read only = yes
   guest ok = yes
EOF
systemctl restart smbd 2>/dev/null || true

echo "[*] Dossier confidentiel"
mkdir -p /opt/dossier
if [ -n "$FLAG" ]; then
    printf '%s\n' "$FLAG" > /opt/dossier/secret.txt
elif [ ! -f /opt/dossier/secret.txt ]; then
    echo "    !! aucun flag fourni et /opt/dossier/secret.txt absent."
fi
chmod 644 /opt/dossier/secret.txt 2>/dev/null || true

echo "[*] Pare-feu / fail2ban remis inactifs"
systemctl disable --now fail2ban 2>/dev/null || true
if command -v ufw >/dev/null; then
    ufw --force reset >/dev/null 2>&1 || true
    ufw --force disable >/dev/null 2>&1 || true
fi

echo "[*] Taches planifiees (persistance) nettoyees"
crontab -r 2>/dev/null || true
rm -f /var/spool/cron/crontabs/* 2>/dev/null || true
echo "    (verifie a la main /etc/cron.d et /etc/systemd/system si doute :"
ls -1 /etc/cron.d 2>/dev/null | sed 's/^/      cron.d: /' || true

echo "[*] Services actifs : ssh + smbd"
systemctl enable --now ssh smbd >/dev/null 2>&1 || true

echo
echo "Reset termine : baseline 'jour 0' restauree (root/root, SSH root, partage guest, svc)."
echo "Rappel : pour un reset blinde contre une persistance root, re-imager (Clonezilla)."
