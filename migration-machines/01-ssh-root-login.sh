#!/usr/bin/env bash
# Feature 01 — Connexion SSH root par mot de passe, robuste.
#
# Hier : le durcissement SSH passait par un `sed` sur /etc/ssh/sshd_config, qui
# pouvait etre court-circuite par un drop-in (ex. 50-cloud-init.conf forcant
# PasswordAuthentication no) et n'etait pas toujours recharge.
# Aujourd'hui : drop-in 00-lab.conf prioritaire (premiere valeur lue = gagnante
# pour sshd) + restart effectif.
#
#   sudo ./01-ssh-root-login.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "A lancer en root."; exit 1; }

mkdir -p /etc/ssh/sshd_config.d
cat > /etc/ssh/sshd_config.d/00-lab.conf <<'EOF'
PermitRootLogin yes
PasswordAuthentication yes
EOF
systemctl enable ssh >/dev/null 2>&1 || true
systemctl restart ssh 2>/dev/null || systemctl restart sshd 2>/dev/null || true

echo "[01] SSH root : drop-in /etc/ssh/sshd_config.d/00-lab.conf pose, service redemarre."
