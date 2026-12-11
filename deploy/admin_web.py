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

import hashlib
import html
import json
import os
import secrets
import sqlite3
import unicodedata
import urllib.parse
from contextlib import closing
from datetime import datetime
from http.cookies import CookieError, SimpleCookie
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

# Les nombres d'une sauvegarde JSON sont lus avec la précision d'un double dans Godot.
BERRY_MAX = 2**53 - 1
LECTURE_COMPTES = """
    SELECT c.id, c.pseudo, c.admin, c.banni, c.cree_le, p.donnees, p.maj_le
    FROM mmo_comptes c LEFT JOIN mmo_persos p ON p.compte_id = c.id
"""
FILTRES = {
    "": "Tous les comptes",
    "autorises": "Comptes autorisés",
    "bannis": "Comptes bannis",
    "admins": "Administrateurs",
}
MODERATION = {
    "kick": (
        "Expulser",
        "Le serveur déconnectera le joueur s’il est en ligne. Il pourra se reconnecter si son compte est autorisé.",
    ),
    "ban": (
        "Bannir",
        "Le compte ne pourra plus se connecter. Pour couper une session en cours, utilisez aussi « Expulser ».",
    ),
    "unban": ("Débannir", "Le compte pourra de nouveau se connecter."),
}
MESSAGES = {
    "kick": "Expulsion demandée. Le serveur la traitera sous 2 secondes si le joueur est en ligne.",
    "ban": "Compte banni.",
    "unban": "Compte débanni.",
    "berry": "Solde de Berry enregistré.",
    "json": "Sauvegarde du personnage enregistrée.",
}

STYLE = """
  :root {
    color-scheme: light;
    font: 16px/1.5 system-ui, sans-serif;
    color: #152b36;
    background: #f3f6f7;
    --muted: #4a606b;
    --line: #d3dde1;
    --accent: #006260;
    --danger: #992e30;
  }
  *, *::before, *::after { box-sizing: border-box; }
  body { margin: 0; }
  h1, h2, p { margin: 0; }
  h1 { font-size: clamp(2rem, 5vw, 2.75rem); line-height: 1.13; overflow-wrap: anywhere; }
  h2 { font-size: 1.2rem; line-height: 1.3; }
  a { color: var(--accent); text-underline-offset: .2em; }
  :focus-visible { outline: 3px solid #087cba; outline-offset: 3px; }
  .wrap { width: min(100% - 2rem, 68rem); margin-inline: auto; }
  .topbar { background: #102c37; color: #fff; }
  .topbar .wrap {
    min-height: 4.25rem; display: flex; align-items: center;
    justify-content: space-between; gap: .75rem; padding-block: .6rem;
  }
  .brand { display: flex; align-items: center; gap: .65rem; font-weight: 650; }
  .brand strong {
    background: #f5d47d; color: #102c37; border-radius: .4rem;
    padding: .18rem .48rem; font-size: .9rem;
  }
  .topbar .logout { color: #fff; font-size: .875rem; padding-block: .55rem; }
  main.wrap { padding-block: clamp(1.75rem, 5vw, 3.25rem) 3rem; }
  .intro { margin-bottom: 1.65rem; }
  .subtle, .hint, .meta { color: var(--muted); }
  .subtle { margin-top: .5rem; }
  .hint, .meta { font-size: .875rem; }
  .card { background: white; border: 1px solid var(--line); border-radius: .8rem; }
  .pad { padding: clamp(1rem, 3vw, 1.5rem); }
  .search { display: grid; grid-template-columns: minmax(0, 1fr) minmax(12rem, auto) auto; gap: .8rem; align-items: end; }
  label, summary { display: block; font-size: .9rem; font-weight: 650; }
  label { margin-bottom: .35rem; }
  input, select, textarea, button { font: inherit; }
  input, select, textarea {
    width: 100%; min-width: 0; border: 1px solid #8da3ad; border-radius: .4rem;
    background: #fff; color: inherit; padding: .58rem .7rem;
  }
  textarea { min-height: 17rem; resize: vertical; font: .9rem/1.55 ui-monospace, monospace; }
  .btn {
    display: inline-flex; align-items: center; justify-content: center;
    min-height: 2.7rem; border: 1px solid #8da3ad; border-radius: .4rem;
    padding: .55rem .85rem; background: white; color: #16414a;
    text-decoration: none; font-weight: 650; cursor: pointer; text-align: center;
  }
  .btn:hover { background: #edf4f5; }
  .btn.primary { color: #fff; background: var(--accent); border-color: var(--accent); }
  .btn.primary:hover { background: #004e4c; }
  .btn.danger { color: var(--danger); border-color: #bf7979; }
  .btn.danger:hover { background: #fff1ef; }
  .btn.danger.primary { color: #fff; background: var(--danger); border-color: var(--danger); }
  .btn.danger.primary:hover { background: #7d2426; }
  .toolbar {
    display: flex; align-items: baseline; justify-content: space-between;
    flex-wrap: wrap; gap: .5rem 1rem; margin: 1.6rem 0 .65rem;
  }
  .toolbar p { font-weight: 650; }
  table { width: 100%; border-collapse: collapse; table-layout: fixed; }
  thead { background: #e8eff2; }
  th, td { padding: .85rem 1rem; text-align: left; overflow-wrap: anywhere; }
  th { color: #354f5b; font-size: .85rem; }
  th:first-child { width: 34%; border-top-left-radius: .75rem; }
  th:nth-child(2) { width: 24%; }
  th:last-child { width: 7rem; border-top-right-radius: .75rem; }
  tbody tr + tr { border-top: 1px solid var(--line); }
  tbody tr:hover { background: #f6f9fa; }
  tbody tr:last-child td:first-child { border-bottom-left-radius: .75rem; }
  tbody tr:last-child td:last-child { border-bottom-right-radius: .75rem; }
  .meta { display: block; }
  .badges { display: flex; flex-wrap: wrap; gap: .35rem; }
  .badge { padding: .13rem .5rem; border-radius: 2rem; font-size: .78rem; font-weight: 700; }
  .allowed { color: #225d48; background: #e6f4eb; }
  .banned { color: #85292b; background: #fce9e7; }
  .admin { color: #314c72; background: #eaf0fe; }
  .back { display: inline-block; margin-bottom: .85rem; font-weight: 650; }
  .intro .badges { margin-top: .85rem; }
  .columns { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.65fr); gap: 1rem; align-items: start; }
  .stack > * + * { margin-top: .8rem; }
  .notice { margin-bottom: 1rem; padding: .75rem 1rem; border-radius: .45rem; }
  .notice.success { background: #e6f4eb; color: #225d48; }
  .notice.error { background: #fce9e7; color: #85292b; }
  .facts {
    display: grid; grid-template-columns: repeat(auto-fit, minmax(7rem, 1fr));
    gap: .75rem 1rem; margin: 1rem 0 0;
  }
  dt { color: var(--muted); font-size: .85rem; }
  dd { margin: 0; font-weight: 650; overflow-wrap: anywhere; }
  .section { border-top: 1px solid var(--line); margin-top: 1.2rem; padding-top: 1rem; }
  .fields { display: flex; flex-wrap: wrap; gap: .65rem; align-items: end; }
  .fields > div { flex: 1 1 9rem; }
  details summary { display: list-item; cursor: pointer; color: var(--accent); }
  details form { margin-top: .8rem; }
  .narrow { max-width: 34rem; margin-inline: auto; }
  .actions { display: flex; flex-wrap: wrap; align-items: center; gap: .65rem; }
  .empty { text-align: center; padding-block: 2rem; }
  @media (max-width: 42rem) {
    .columns { grid-template-columns: 1fr; }
    .search { grid-template-columns: 1fr 1fr; }
    .search .query { grid-column: 1 / -1; }
    th, td { padding: .65rem .6rem; }
    th:last-child { width: 5.25rem; }
    td .btn { padding-inline: .5rem; }
  }
  @media (max-width: 34rem) {
    .search { grid-template-columns: 1fr; }
    thead { position: absolute; width: 1px; height: 1px; clip-path: inset(50%); overflow: hidden; }
    table, tbody { display: block; }
    tbody tr {
      display: grid; grid-template-columns: minmax(0, 1fr) auto;
      grid-template-areas: "player action" "status action" "saved action";
      align-items: center; padding: .75rem; gap: .35rem .65rem;
    }
    td { padding: 0; }
    td:nth-child(1) { grid-area: player; }
    td:nth-child(2) { grid-area: status; }
    td:nth-child(3) { grid-area: saved; }
    td:nth-child(3)::before { content: "Sauvegarde · "; }
    td:nth-child(4) { grid-area: action; }
  }
  @media (max-width: 22rem) {
    .topbar .wrap { flex-wrap: wrap; }
  }
"""


def db():
    conn = sqlite3.connect(DB_PATH, timeout=10)
    conn.row_factory = sqlite3.Row
    return conn


def page(titre, contenu, connecte=True):
    sortie = '<a class="logout" href="/logout">Se déconnecter</a>' if connecte else ""
    return f"""<!doctype html>
<html lang="fr"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(titre)} · Administration ToG</title>
<style>{STYLE}</style></head>
<body><header class="topbar"><div class="wrap">
<span class="brand"><strong>ToG</strong> Administration</span>{sortie}
</div></header><main class="wrap">{contenu}</main></body></html>"""


def url(chemin, **params):
    query = urllib.parse.urlencode({cle: valeur for cle, valeur in params.items() if valeur})
    return f"{chemin}?{query}" if query else chemin


def champs_caches(**champs):
    return "".join(
        f'<input type="hidden" name="{cle}" value="{html.escape(valeur)}">'
        for cle, valeur in champs.items()
    )


def avis(message, erreur=False):
    if not message:
        return ""
    style, role = ("error", "alert") if erreur else ("success", "status")
    return f'<p class="notice {style}" role="{role}">{html.escape(message)}</p>'


def lire_objet(texte):
    try:
        objet = json.loads(texte) if texte is not None else None
    except (ValueError, RecursionError):
        return None
    return objet if isinstance(objet, dict) else None


def nom_perso(perso):
    nom = perso.get("nom") if perso is not None else None
    return nom.strip() if isinstance(nom, str) else ""


def recherche_normalisee(texte):
    normalise = unicodedata.normalize("NFKD", texte.casefold())
    return "".join(c for c in normalise if not unicodedata.combining(c))


def filtre_compte(compte, etat):
    if etat == "autorises":
        return not compte["banni"]
    if etat == "bannis":
        return bool(compte["banni"])
    if etat == "admins":
        return bool(compte["admin"])
    return True


def badges(compte):
    etat, libelle = ("banned", "Banni") if compte["banni"] else ("allowed", "Autorisé")
    statut = f'<span class="badge {etat}">{libelle}</span>'
    admin = '<span class="badge admin">Admin</span>' if compte["admin"] else ""
    return f'<div class="badges">{statut}{admin}</div>'


def date_affichee(valeur):
    if not valeur:
        return "—"
    try:
        date = datetime.strptime(valeur, "%Y-%m-%d %H:%M:%S")
    except ValueError:
        return html.escape(valeur)
    return f'<time datetime="{date.isoformat()}Z">{date:%d/%m/%Y} à {date:%H:%M} UTC</time>'


def entier(valeur):
    if type(valeur) is float and valeur.is_integer():
        return int(valeur)
    return valeur if type(valeur) is int else None


def nombre_affiche(valeur):
    nombre = entier(valeur)
    return f"{nombre:,}".replace(",", "\u202f") if nombre is not None else "—"


def ligne_compte(compte, perso, filtres):
    pseudo = html.escape(compte["pseudo"])
    nom = nom_perso(perso)
    if perso is None:
        resume = "Sauvegarde illisible" if compte["donnees"] is not None else "Aucun personnage"
    else:
        niveau = entier(perso.get("niveau"))
        berry = entier(perso.get("berry", 0))
        apercu = (
            nom,
            f"Niv. {niveau}" if niveau is not None else "",
            f"{nombre_affiche(berry)} Berry" if berry is not None else "",
        )
        resume = " · ".join(partie for partie in apercu if partie) or "Personnage sauvegardé"
    detail = html.escape(url("/perso", pseudo=compte["pseudo"], **filtres))
    return f"""<tr role="row">
<td role="cell"><strong>{pseudo}</strong><span class="meta">{html.escape(resume)}</span></td>
<td role="cell">{badges(compte)}</td>
<td role="cell" class="hint">{date_affichee(compte["maj_le"])}</td>
<td role="cell"><a class="btn" href="{detail}" aria-label="Gérer {pseudo}">Gérer</a></td>
</tr>"""


def dashboard(filtres):
    q, etat = filtres["q"], filtres["etat"]
    recherche = recherche_normalisee(q)
    with closing(db()) as conn:
        comptes = sorted(
            conn.execute(LECTURE_COMPTES + "ORDER BY c.id"),
            key=lambda compte: recherche_normalisee(compte["pseudo"]),
        )
    lignes = []
    for compte in comptes:
        if not filtre_compte(compte, etat):
            continue
        perso = lire_objet(compte["donnees"])
        if any(recherche in recherche_normalisee(nom) for nom in (compte["pseudo"], nom_perso(perso))):
            lignes.append(ligne_compte(compte, perso, filtres))

    options = "".join(
        f'<option value="{cle}"{" selected" if etat == cle else ""}>{libelle}</option>'
        for cle, libelle in FILTRES.items()
    )
    reinitialiser = '<a href="/">Réinitialiser les filtres</a>' if q or etat else ""
    nombre = len(lignes)
    libelle = "comptes" if nombre != 1 else "compte"
    total = f" sur {len(comptes)}" if q or etat else ""
    if lignes:
        resultats = f"""<div class="card"><table role="table" aria-label="Comptes joueurs">
<thead role="rowgroup"><tr role="row"><th scope="col" role="columnheader">Joueur</th>
<th scope="col" role="columnheader">Accès</th><th scope="col" role="columnheader">Dernière sauvegarde</th>
<th scope="col" role="columnheader">Fiche</th></tr></thead>
<tbody role="rowgroup">{"".join(lignes)}</tbody></table></div>"""
    else:
        vide = "Aucun compte ne correspond à ces filtres." if q or etat else "Aucun compte joueur pour l’instant."
        resultats = f'<p class="card pad empty subtle">{vide}</p>'
    return page("Joueurs", f"""
<div class="intro"><h1>Joueurs</h1></div>
<form class="card pad search" action="/" method="get" role="search">
  <div class="query"><label for="q">Pseudo ou nom du personnage</label>
    <input id="q" name="q" type="search" value="{html.escape(q)}" placeholder="Rechercher un joueur"></div>
  <div><label for="etat">Statut du compte</label><select id="etat" name="etat">{options}</select></div>
  <button class="btn primary">Rechercher</button>
</form>
<div class="toolbar"><p>{nombre} {libelle}{total}</p>{reinitialiser}</div>
{resultats}""")


def version_perso(compte):
    contenu = json.dumps([compte["id"], compte["maj_le"], compte["donnees"]], ensure_ascii=False)
    return hashlib.sha256(contenu.encode()).hexdigest()


def page_perso(compte, filtres, message="", erreur="", saisie=None):
    pseudo = compte["pseudo"]
    saisie = saisie or {}
    perso = lire_objet(compte["donnees"])
    brut = compte["donnees"]
    params = {"pseudo": pseudo, **filtres}
    caches = champs_caches(**params, version=version_perso(compte))
    retour = html.escape(url("/", **filtres))
    date_creation = date_affichee(compte["cree_le"])
    date_sauvegarde = date_affichee(compte["maj_le"])
    acces = "unban" if compte["banni"] else "ban"
    bouton_acces = "btn" if compte["banni"] else "btn danger"
    lien_acces = html.escape(url("/moderation", action=acces, **params))
    lien_kick = html.escape(url("/moderation", action="kick", **params))
    if perso is None:
        resume = "Aucun personnage sauvegardé." if brut is None else "Sauvegarde illisible. Vous pouvez la corriger dans l’éditeur JSON."
        resume = f'<p class="subtle">{resume}</p>'
    else:
        identite = html.escape(nom_perso(perso) or "—")
        niveau = nombre_affiche(perso.get("niveau"))
        xp = nombre_affiche(perso.get("xp"))
        berry = perso.get("berry", 0)
        berry_entier = entier(berry)
        montant_initial = str(berry_entier if berry_entier is not None else berry)
        montant = html.escape(saisie.get("berry", montant_initial))
        resume = f"""
<dl class="facts">
  <div><dt>Nom</dt><dd>{identite}</dd></div>
  <div><dt>Niveau</dt><dd>{niveau}</dd></div>
  <div><dt>Expérience (XP)</dt><dd>{xp}</dd></div>
</dl>
<form class="section" action="/perso" method="post">
  {caches}<input type="hidden" name="action" value="berry">
  <div class="fields">
    <div><label for="berry">Solde de Berry</label>
    <input id="berry" name="berry" inputmode="numeric" pattern="[0-9]+" value="{montant}" required></div>
    <button class="btn primary">Enregistrer le solde</button>
  </div>
</form>"""
    texte = json.dumps(perso, indent=2, ensure_ascii=False) if perso is not None else brut or "{}"
    donnees = html.escape(saisie.get("donnees", texte))
    ouvert = " open" if "donnees" in saisie else ""
    return page(pseudo, f"""
<div class="intro">
  <a class="back" href="{retour}">← Liste des joueurs</a>
  <h1>{html.escape(pseudo)}</h1>
  <p class="subtle">Création du compte · {date_creation}</p>
  {badges(compte)}
</div>
{avis(erreur, True)}{avis(message)}
<div class="columns">
  <section class="card pad stack">
    <h2>Modération</h2>
    <div class="actions">
      <a class="btn danger" href="{lien_kick}">Expulser</a>
      <a class="{bouton_acces}" href="{lien_acces}">{MODERATION[acces][0]}</a>
    </div>
  </section>
  <section class="card pad">
    <h2>Personnage</h2>
    <p class="hint">Dernière sauvegarde · {date_sauvegarde}</p>
    <p class="hint subtle">Expulsez le joueur s’il est en ligne avant d’enregistrer vos changements.
      Ils s’appliqueront à sa prochaine connexion.</p>
    {resume}
    <details class="section"{ouvert}>
      <summary>Éditeur JSON</summary>
      <form class="stack" action="/perso" method="post">
        {caches}<input type="hidden" name="action" value="json">
        <div><label for="donnees">Sauvegarde complète</label>
        <textarea id="donnees" name="donnees" spellcheck="false" required>
{donnees}</textarea></div>
        <button class="btn">Enregistrer le JSON</button>
      </form>
    </details>
  </section>
</div>""")


def page_confirmation(compte, action, filtres):
    libelle, effet = MODERATION[action]
    pseudo = compte["pseudo"]
    params = {"pseudo": pseudo, **filtres}
    retour = html.escape(url("/perso", **params))
    bouton = "btn primary" if action == "unban" else "btn danger primary"
    return page(libelle, f"""
<div class="card pad narrow stack">
  <h1>{libelle} {html.escape(pseudo)} ?</h1>
  <p>{effet}</p>
  <form class="actions" action="/moderation" method="post">
    {champs_caches(action=action, **params)}
    <button class="{bouton}">Confirmer</button>
    <a class="btn" href="{retour}">Annuler</a>
  </form>
</div>""")


def page_login(erreur=""):
    return page("Connexion", f"""
<div class="card pad narrow stack">
  <h1>Connexion</h1>
  {avis(erreur, True)}
  <form class="stack" action="/login" method="post">
    <div><label for="token">Jeton d’administration</label>
    <input id="token" name="token" type="password" autocomplete="current-password" required></div>
    <button class="btn primary">Se connecter</button>
  </form>
</div>""", connecte=False)


def page_erreur(titre, message, retour="/"):
    return page(titre, f"""<div class="card pad narrow stack"><h1>{titre}</h1>
<p>{message}</p><a class="btn" href="{html.escape(retour)}">Retour aux joueurs</a></div>""")


def lire_champs(texte):
    champs = urllib.parse.parse_qs(texte, keep_blank_values=True)
    return {cle: valeurs[0] for cle, valeurs in champs.items()}


def correspond_au_jeton(valeur):
    return bool(TOKEN) and secrets.compare_digest(valeur.encode(), TOKEN.encode())


def enregistrer_perso(conn, compte, action, saisie):
    if action == "berry":
        montant = saisie["berry"].strip()
        erreur = f"Saisissez un nombre entier entre 0 et {nombre_affiche(BERRY_MAX)} Berry."
        if not montant.isascii() or not montant.isdecimal():
            return erreur
        montant = montant.lstrip("0") or "0"
        if len(montant) > len(str(BERRY_MAX)) or int(montant) > BERRY_MAX:
            return erreur
        perso = lire_objet(compte["donnees"])
        if perso is None:
            return "Le solde est modifiable après la première sauvegarde valide du personnage."
        perso["berry"] = int(montant)
    else:
        perso = lire_objet(saisie["donnees"])
        if perso is None:
            return "Le JSON est invalide. Saisissez un objet JSON entre accolades."
    try:
        donnees = json.dumps(perso, ensure_ascii=False, allow_nan=False)
        donnees.encode()
    except (ValueError, RecursionError):
        return "La sauvegarde contient des valeurs incompatibles avec le JSON du jeu."
    conn.execute(
        """INSERT INTO mmo_persos (compte_id, donnees, maj_le) VALUES (?, ?, datetime('now'))
           ON CONFLICT(compte_id) DO UPDATE SET donnees=excluded.donnees, maj_le=excluded.maj_le""",
        (compte["id"], saisie["donnees"] if action == "json" else donnees),
    )
    return ""


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def _auth(self):
        try:
            cookies = SimpleCookie(self.headers.get("Cookie", ""))
        except CookieError:
            return False
        return "token" in cookies and correspond_au_jeton(cookies["token"].value)

    def _send(self, page_html="", code=200, cookie=None, location=None):
        data = page_html.encode("utf-8", errors="backslashreplace")
        self.send_response(code)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Cache-Control", "no-store")
        if cookie:
            self.send_header("Set-Cookie", cookie)
        if location:
            self.send_header("Location", location)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        if data:
            self.wfile.write(data)

    def _redirect(self, location, cookie=None):
        return self._send(code=303, cookie=cookie, location=location)

    def _introuvable(self, filtres):
        return self._send(
            page_erreur("Compte introuvable", "Ce compte joueur n’existe plus.", url("/", **filtres)),
            404,
        )

    def _db_indisponible(self):
        return self._send(
            page_erreur("Base indisponible", "La base des joueurs est indisponible. Réessayez dans quelques instants."),
            503,
        )

    def do_GET(self):
        requete = urllib.parse.urlsplit(self.path)
        if requete.path == "/logout":
            return self._redirect("/login", "token=; Path=/; Max-Age=0; HttpOnly; SameSite=Lax")
        if requete.path == "/login" or not self._auth():
            return self._send(page_login())
        champs = lire_champs(requete.query)
        filtres = self._filtres(champs)
        try:
            if requete.path == "/":
                return self._send(dashboard(filtres))
            if requete.path in ("/perso", "/moderation"):
                pseudo = champs.get("pseudo", "")
                with closing(db()) as conn:
                    compte = conn.execute(LECTURE_COMPTES + "WHERE c.pseudo = ?", (pseudo,)).fetchone()
                if compte is None:
                    return self._introuvable(filtres)
                if requete.path == "/perso":
                    return self._send(page_perso(compte, filtres, MESSAGES.get(champs.get("avis"), "")))
                action = champs.get("action")
                acces = "unban" if compte["banni"] else "ban"
                if action not in ("kick", acces):
                    return self._redirect(url("/perso", pseudo=pseudo, **filtres))
                return self._send(page_confirmation(compte, action, filtres))
        except sqlite3.Error:
            return self._db_indisponible()
        return self._send(page_erreur("Page introuvable", "Vérifiez l’adresse de cette page."), 404)

    def do_POST(self):
        if self.path != "/login" and not self._auth():
            return self._send(page_login(), 401)
        taille = int(self.headers.get("Content-Length", 0))
        champs = lire_champs(self.rfile.read(taille).decode("utf-8"))
        if self.path == "/login":
            if correspond_au_jeton(champs.get("token", "")):
                return self._redirect("/", f"token={TOKEN}; Path=/; HttpOnly; SameSite=Lax")
            return self._send(page_login("Jeton incorrect."), 401)
        action = champs.get("action")
        pseudo = champs.get("pseudo", "")
        filtres = self._filtres(champs)
        if self.path == "/moderation" and action in MODERATION:
            return self._moderer(pseudo, action, filtres)
        if self.path == "/perso" and action in ("berry", "json"):
            return self._sauver_perso(pseudo, action, champs, filtres)
        return self._send(
            page_erreur("Action inconnue", "Revenez à la fiche du joueur pour choisir une action."),
            400,
        )

    @staticmethod
    def _filtres(champs):
        etat = champs.get("etat", "")
        return {"q": champs.get("q", "").strip(), "etat": etat if etat in FILTRES else ""}

    def _moderer(self, pseudo, action, filtres):
        try:
            with closing(db()) as conn, conn:
                conn.execute("BEGIN IMMEDIATE")
                compte = conn.execute("SELECT id FROM mmo_comptes WHERE pseudo = ?", (pseudo,)).fetchone()
                if compte is not None:
                    if action == "kick":
                        conn.execute(
                            """INSERT INTO mmo_admin_actions (action, pseudo) SELECT 'kick', ?
                               WHERE NOT EXISTS (
                                   SELECT 1 FROM mmo_admin_actions WHERE action = 'kick' AND pseudo = ?
                               )""",
                            (pseudo, pseudo),
                        )
                    else:
                        conn.execute(
                            "UPDATE mmo_comptes SET banni = ? WHERE id = ?",
                            (int(action == "ban"), compte["id"]),
                        )
        except sqlite3.Error:
            return self._db_indisponible()
        if compte is None:
            return self._introuvable(filtres)
        return self._redirect(url("/perso", pseudo=pseudo, avis=action, **filtres))

    def _sauver_perso(self, pseudo, action, champs, filtres):
        champ = "berry" if action == "berry" else "donnees"
        saisie = {champ: champs.get(champ, "")}
        erreur, code = "", 200
        try:
            with closing(db()) as conn, conn:
                conn.execute("BEGIN IMMEDIATE")
                compte = conn.execute(LECTURE_COMPTES + "WHERE c.pseudo = ?", (pseudo,)).fetchone()
                if compte is not None:
                    if champs.get("version") != version_perso(compte):
                        erreur = "La sauvegarde a changé depuis l’ouverture de la fiche. Vérifiez la version actuelle avant de réessayer."
                        code = 409
                    else:
                        erreur = enregistrer_perso(conn, compte, action, saisie)
                        code = 400 if erreur else 200
        except sqlite3.Error:
            return self._db_indisponible()
        if compte is None:
            return self._introuvable(filtres)
        if erreur:
            formulaire = saisie if code == 400 else None
            return self._send(page_perso(compte, filtres, erreur=erreur, saisie=formulaire), code)
        return self._redirect(url("/perso", pseudo=pseudo, avis=action, **filtres))


if __name__ == "__main__":
    print("Interface admin ToG sur http://%s:%d (db: %s)" % (BIND, PORT, DB_PATH))
    ThreadingHTTPServer((BIND, PORT), Handler).serve_forever()
