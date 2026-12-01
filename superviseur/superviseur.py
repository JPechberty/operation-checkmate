#!/usr/bin/env python3
"""Dashboard live du lab CTF -- statut des services par equipe.

Sonde douce (connexion TCP) sur SSH (22) et Samba (445) de chaque equipe, et
sert un petit tableau de bord. Stdlib uniquement, aucune dependance, rien sur
disque : l'etat est en memoire.

    python3 superviseur.py           # sonde reelle du lab
    python3 superviseur.py --demo    # donnees factices, aucun acces reseau
"""
import json
import os
import socket
import sys
import threading
import time
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ICI = os.path.dirname(os.path.abspath(__file__))
CONF = json.load(open(os.path.join(ICI, "config.json"), encoding="utf-8"))
DEMO = "--demo" in sys.argv
LOCK = threading.Lock()
ETAT = {}   # ip -> {"ssh", "smb", "ok", "ko"}


def maintenant():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def tcp_ouvert(ip, port, t=2):
    try:
        with socket.create_connection((ip, port), timeout=t):
            return True
    except OSError:
        return False


def boucle():
    """Sonde chaque equipe toutes les N s (simple connect TCP, ne declenche
    pas fail2ban)."""
    while True:
        for e in CONF["equipes"]:
            ssh = tcp_ouvert(e["ip"], 22)
            smb = tcp_ouvert(e["ip"], 445)
            with LOCK:
                s = ETAT.setdefault(e["ip"], {"ssh": None, "smb": None, "ok": 0, "ko": 0})
                s["ssh"], s["smb"] = ssh, smb
                if ssh and smb:
                    s["ok"] += 1
                else:
                    s["ko"] += 1
        time.sleep(CONF.get("intervalle_dispo", 15))


def etat():
    with LOCK:
        eqs = []
        for e in CONF["equipes"]:
            s = ETAT.get(e["ip"], {"ssh": None, "smb": None, "ok": 0, "ko": 0})
            tot = s["ok"] + s["ko"]
            eqs.append({
                "nom": e["nom"], "ip": e["ip"],
                "ssh_ok": s["ssh"], "smb_ok": s["smb"],
                "uptime_pct": round(100 * s["ok"] / tot, 1) if tot else None,
                "score": s["ok"] * 2 - s["ko"] * 5,
            })
    return {"generated_at": maintenant(), "equipes": eqs}


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _envoyer(self, corps, ctype):
        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(corps)))
        self.end_headers()
        self.wfile.write(corps)

    def do_GET(self):
        if self.path.startswith("/api/state"):
            self._envoyer(json.dumps(etat(), ensure_ascii=False).encode("utf-8"),
                          "application/json; charset=utf-8")
            return
        try:
            corps = open(os.path.join(ICI, "dashboard.html"), "rb").read()
        except OSError:
            self.send_error(404)
            return
        self._envoyer(corps, "text/html; charset=utf-8")


def semer_demo():
    with LOCK:
        ETAT[CONF["equipes"][0]["ip"]] = {"ssh": True, "smb": True, "ok": 40, "ko": 1}
        if len(CONF["equipes"]) > 1:
            ETAT[CONF["equipes"][1]["ip"]] = {"ssh": True, "smb": False, "ok": 33, "ko": 7}


if __name__ == "__main__":
    if DEMO:
        semer_demo()
        print("Mode demo : donnees factices, aucun sondage reseau.")
    else:
        threading.Thread(target=boucle, daemon=True).start()
        print("Sonde demarree (SSH 22 / Samba 445).")
    srv = ThreadingHTTPServer(("0.0.0.0", CONF.get("port_web", 8080)), Handler)
    print("Dashboard : http://<ip-admin>:%d/" % CONF.get("port_web", 8080))
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass
