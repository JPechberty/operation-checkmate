#!/usr/bin/env bash
# Baseline VOLONTAIREMENT vulnerable d'une VM equipe -- jour 0 du TP.
#
# A lancer en root sur une Debian 12 fraiche. Installe SSH + Samba, pose le
# dossier confidentiel, et laisse l'etat par defaut a durcir : root/root,
# PermitRootLogin yes, partage Samba accessible en invite. C'est exactement ce
# que les equipes doivent corriger pendant la phase de durcissement.
#
#   sudo ./provision-equipe.sh "Equipe A" "FLAG{A-xxxxxxxx}"
set -euo pipefail

EQUIPE="${1:?usage: provision-equipe.sh <nom equipe> <flag>}"
FLAG="${2:?flag manquant : passer le jeton genere par genere-flags.sh}"

echo "root:root" | chpasswd                       # cred par defaut, a changer

apt-get update -y
DEBIAN_FRONTEND=noninteractive apt-get install -y openssh-server samba

# SSH : connexion root par mot de passe autorisee par defaut -> a durcir.
# Drop-in 00- prioritaire (premiere valeur lue gagne pour sshd), donc neutralise
# aussi un eventuel 50-cloud-init.conf qui forcerait PasswordAuthentication no.
mkdir -p /etc/ssh/sshd_config.d
cat > /etc/ssh/sshd_config.d/00-lab.conf <<'EOF'
PermitRootLogin yes
PasswordAuthentication yes
EOF
systemctl enable ssh
systemctl restart ssh

# Dossier confidentiel (permissions trop larges, volontairement)
mkdir -p /opt/dossier
printf '%s\n' "$FLAG" > /opt/dossier/secret.txt
chmod 644 /opt/dossier/secret.txt

# Samba : partage lisible, invite autorise, vieux protocole -> a durcir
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
systemctl enable --now smbd

# Compte "cache" : backdoor du scenario. Acces SSH avec un mot de passe faible,
# et escalade root via sudo NOPASSWD sur /usr/bin/find (GTFOBins). Les equipes
# doivent le DECOUVRIR et le NEUTRALISER (mot de passe, sudoers, desactivation).
useradd -m -s /bin/bash svc 2>/dev/null || true
echo 'svc:Svc2024!' | chpasswd
echo 'svc ALL=(root) NOPASSWD: /usr/bin/find' > /etc/sudoers.d/90-svc
chmod 440 /etc/sudoers.d/90-svc

hostnamectl set-hostname "$(printf '%s' "$EQUIPE" | tr ' [:upper:]' '-[:lower:]')"

echo
echo "Baseline posee pour : $EQUIPE"
echo "  Dossier confidentiel : /opt/dossier/secret.txt"
echo "  Etat VOLONTAIREMENT vulnerable : root/root, PermitRootLogin yes, partage guest, SMB NT1."
echo "  Compte cache (backdoor) : svc / Svc2024!  (+ sudo NOPASSWD find -> root)"
echo "  -> c'est le point de depart a durcir ET a nettoyer (le compte cache compris)."
