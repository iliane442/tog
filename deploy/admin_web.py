#!/usr/bin/env python3
# Interface web d'administration du serveur ToG (hors jeu).
#
# Sert une page HTML sur le port TOG_ADMIN_PORT (8080 par défaut) qui lit
# et modifie directement mmo.db (mode WAL : l'écriture externe est sûre
# pendant que le serveur Godot tourne). Les actions « kick » sont déposées
# dans la table mmo_admin_actions, dépouillée par le serveur toutes les 2 s.
#
# Authentification : jeton lu dans TOG_ADMIN_TOKEN_FILE (généré à
# l'installation). Accès à restreindre au tailnet (ACL Tailscale) : ne pas
# exposer publiquement.
#
# Variables d'environnement :
#   TOG_ADMIN_PORT        port d'écoute (défaut 8080)
#   TOG_ADMIN_BIND        adresse d'écoute (défaut 0.0.0.0)
#   TOG_ADMIN_TOKEN_FILE  fichier contenant le jeton d'accès
#   TOG_MMO_DB            chemin de mmo.db

import html
import json
import os
import secrets
import sqlite3
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = int(os.environ.get("TOG_ADMIN_PORT", "8080"))
BIND = os.environ.get("TOG_ADMIN_BIND", "0.0.0.0")
TOKEN_FILE = os.environ.get("TOG_ADMIN_TOKEN_FILE", "/opt/tog/deploy/admin_token")
DB_PATH = os.environ.get(
    "TOG_MMO_DB",
    os.path.expanduser("~/.local/share/godot/app_userdata/tog/mmo.db"),
)

with open(TOKEN_FILE, "r", encoding="utf-8") as f:
    TOKEN = f.read().strip()

PAGE = """<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8">
<title>Admin ToG</title>
<style>
body {{ font-family: sans-serif; background: #1d2733; color: #eee; margin: 2em; }}
h1 {{ color: #ffd166; }}
table {{ border-collapse: collapse; width: 100%; }}
th, td {{ border: 1px solid #445; padding: 6px 10px; text-align: left; }}
th {{ background: #2c3a4a; }}
a {{ color: #ffd166; }}
button {{ background: #2c3a4a; color: #eee; border: 1px solid #ffd166; padding: 4px 10px; cursor: pointer; }}
button.danger {{ border-color: #e74c3c; color: #e74c3c; }}
textarea {{ width: 100%; height: 24em; font-family: monospace; background: #111; color: #eee; }}
input[type=password] {{ padding: 6px; }}
.msg {{ color: #7ee787; }}
</style></head><body>
{body}
</body></html>"""


def db():
    conn = sqlite3.connect(DB_PATH, timeout=10)
    conn.row_factory = sqlite3.Row
    return conn


def comptes():
    with db() as c:
        rows = c.execute(
            "SELECT id, pseudo, admin, banni, cree_le FROM mmo_comptes ORDER BY pseudo"
        ).fetchall()
        persos = c.execute("SELECT compte_id, donnees, maj_le FROM mmo_persos").fetchall()
    perso_par_compte = {r["compte_id"]: r for r in persos}
    out = []
    for r in rows:
        p = perso_par_compte.get(r["id"])
        resume = ""
        if p:
            try:
                d = json.loads(p["donnees"])
                resume = " niv. %s — %s Berry" % (d.get("niveau", "?"), d.get("berry", 0))
            except Exception:
                resume = " (perso illisible)"
        out.append(dict(r) | {"perso": (p["donnees"] if p else ""), "resume": resume,
                              "maj_le": (p["maj_le"] if p else "")})
    return out


def dashboard(msg=""):
    lignes = []
    for c in comptes():
        etat = "BANNI" if c["banni"] else ("admin" if c["admin"] else "")
        lignes.append(
            "<tr><td>{pseudo}</td><td>{etat}</td><td>{resume}</td>"
            "<td>créé le {cree}</td><td>maj perso {maj}</td>"
            "<td><form method=post style='display:inline'>"
            "<input type=hidden name=action value=ban><input type=hidden name=pseudo value='{pseudo}'>"
            "<button class=danger>Bannir</button></form> "
            "<form method=post style='display:inline'>"
            "<input type=hidden name=action value=unban><input type=hidden name=pseudo value='{pseudo}'>"
            "<button>Débannir</button></form> "
            "<form method=post style='display:inline'>"
            "<input type=hidden name=action value=kick><input type=hidden name=pseudo value='{pseudo}'>"
            "<button class=danger>Expulser</button></form> "
            "<a href='/perso?pseudo={pseudo}'>voir/éditer le perso</a></td></tr>".format(
                pseudo=html.escape(c["pseudo"]), etat=etat, resume=html.escape(c["resume"]),
                cree=html.escape(str(c["cree_le"])), maj=html.escape(str(c["maj_le"]))))
    body = "<h1>Administration ToG</h1>"
    if msg:
        body += "<p class=msg>%s</p>" % html.escape(msg)
    body += ("<p>%d compte(s). <a href='/logout'>Se déconnecter</a></p>"
             "<table><tr><th>Pseudo</th><th>État</th><th>Perso</th><th>Créé le</th>"
             "<th>Dernière maj</th><th>Actions</th></tr>%s</table>"
             % (len(lignes), "".join(lignes)))
    return PAGE.format(body=body)


def page_perso(pseudo, msg=""):
    with db() as c:
        r = c.execute("SELECT id FROM mmo_comptes WHERE pseudo = ?", (pseudo,)).fetchone()
        if not r:
            return PAGE.format(body="<p>Compte inconnu.</p>")
        p = c.execute("SELECT donnees FROM mmo_persos WHERE compte_id = ?", (r["id"],)).fetchone()
    donnees = p["donnees"] if p else "{}"
    try:
        pretty = json.dumps(json.loads(donnees), indent=1, ensure_ascii=False)
    except Exception:
        pretty = donnees
    body = ("<h1>Perso de %s</h1>%s"
            "<form method=post action='/perso'><input type=hidden name=pseudo value='%s'>"
            "<textarea name=donnees>%s</textarea><br>"
            "<button>Enregistrer</button> <a href='/'>Retour</a></form>"
            % (html.escape(pseudo), ("<p class=msg>%s</p>" % html.escape(msg)) if msg else "",
               html.escape(pseudo), html.escape(pretty)))
    return PAGE.format(body=body)


def page_login(erreur=""):
    body = ("<h1>Administration ToG</h1>%s"
            "<form method=post action='/login'><input type=password name=token placeholder='jeton'>"
            "<button>Connexion</button></form>"
            % ("<p style='color:#e74c3c'>Jeton incorrect.</p>" if erreur else ""))
    return PAGE.format(body=body)


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _auth(self):
        return secrets.compare_digest(self.headers.get("Cookie", ""), "token=" + TOKEN)

    def _send(self, page, code=200, cookie=None):
        data = page.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        if cookie:
            self.send_header("Set-Cookie", cookie)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path == "/login":
            return self._send(page_login())
        if self.path == "/logout":
            return self._send(page_login(), cookie="token=; Max-Age=0")
        if not self._auth():
            return self._send(page_login())
        if self.path.startswith("/perso"):
            q = urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query)
            return self._send(page_perso(q.get("pseudo", [""])[0]))
        return self._send(dashboard())

    def do_POST(self):
        if self.path == "/login":
            n = int(self.headers.get("Content-Length", 0))
            form = urllib.parse.parse_qs(self.rfile.read(n).decode())
            if secrets.compare_digest(form.get("token", [""])[0], TOKEN):
                return self._send(dashboard("Connecté."), cookie="token=" + TOKEN + "; HttpOnly")
            return self._send(page_login(erreur=1))
        if not self._auth():
            return self._send(page_login())
        n = int(self.headers.get("Content-Length", 0))
        form = urllib.parse.parse_qs(self.rfile.read(n).decode())
        pseudo = form.get("pseudo", [""])[0]
        action = form.get("action", [""])[0]
        if self.path == "/perso" and "donnees" in form:
            donnees = form["donnees"][0]
            json.loads(donnees)  # refuse un JSON invalide
            with db() as c:
                r = c.execute("SELECT id FROM mmo_comptes WHERE pseudo = ?", (pseudo,)).fetchone()
                if r:
                    c.execute(
                        "INSERT INTO mmo_persos (compte_id, donnees, maj_le) VALUES (?, ?, datetime('now')) "
                        "ON CONFLICT(compte_id) DO UPDATE SET donnees=excluded.donnees, maj_le=datetime('now')",
                        (r["id"], donnees))
            return self._send(page_perso(pseudo, "Perso enregistré."))
        msg = ""
        with db() as c:
            r = c.execute("SELECT id FROM mmo_comptes WHERE pseudo = ?", (pseudo,)).fetchone()
            if r:
                if action == "ban":
                    c.execute("UPDATE mmo_comptes SET banni = 1 WHERE id = ?", (r["id"],))
                    msg = "%s banni." % pseudo
                elif action == "unban":
                    c.execute("UPDATE mmo_comptes SET banni = 0 WHERE id = ?", (r["id"],))
                    msg = "%s débanni." % pseudo
                elif action == "kick":
                    c.execute("INSERT INTO mmo_admin_actions (action, pseudo) VALUES ('kick', ?)", (pseudo,))
                    msg = "Expulsion de %s demandée (effective sous 2 s si en ligne)." % pseudo
        return self._send(dashboard(msg))


if __name__ == "__main__":
    print("Interface admin ToG sur http://%s:%d (db: %s)" % (BIND, PORT, DB_PATH))
    ThreadingHTTPServer((BIND, PORT), Handler).serve_forever()
