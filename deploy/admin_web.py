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
import hmac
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
from pathlib import Path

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
ENTIER_MAX = 2**53 - 1
NIVEAU_MAX = ENTIER_MAX // 100
DONNEES_JEU = Path(__file__).resolve().parents[1] / "tog" / "donnees"
MODIFICATIONS = {
    "don": "Don d’objet",
    "niveau": "Changement de niveau",
    "deplacement": "Déplacement",
    "json_niveau": "Sauvegarde JSON avec changement de niveau",
}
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
    "promote": (
        "Nommer administrateur",
        "Le rôle d’administrateur sera chargé à la prochaine connexion au jeu.",
    ),
    "demote": (
        "Retirer le rôle d’administrateur",
        "Le rôle de joueur sera chargé à la prochaine connexion au jeu.",
    ),
}
CHANGEMENTS_ROLE = {"promote": 1, "demote": 0}
MESSAGES = {
    "kick": "Expulsion demandée. Le serveur la traitera sous 2 secondes si le joueur est en ligne.",
    "ban": "Compte banni.",
    "unban": "Compte débanni.",
    "promote": "Compte nommé administrateur.",
    "demote": "Rôle d’administrateur retiré.",
    "berry": "Solde de Berry enregistré.",
    "json": "Sauvegarde du personnage enregistrée.",
    "demande": "Demande envoyée au serveur.",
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
  .topbar a { color: #fff; font-size: .875rem; padding-block: .55rem; }
  .topbar .wrap, .topbar nav { flex-wrap: wrap; }
  .topbar nav { display: flex; align-items: center; gap: .3rem 1rem; }
  .topbar [aria-current] { color: #f5d47d; font-weight: 700; }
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
  .profile-title { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: .75rem; }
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
  .aside { display: grid; gap: 1rem; }
  .records { list-style: none; margin: .7rem 0 0; padding: 0; }
  .records li { padding-block: .65rem; overflow-wrap: anywhere; }
  .records li + li { border-top: 1px solid var(--line); }
  .records .paired { display: grid; grid-template-columns: minmax(0, 1fr) auto; gap: .75rem; }
  .records .error-text { color: var(--danger); }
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


def page(titre, contenu, connecte=True, section="joueurs"):
    navigation = ""
    if connecte:
        joueurs = ' aria-current="true"' if section == "joueurs" else ""
        monde = ' aria-current="page"' if section == "monde" else ""
        navigation = f"""<nav aria-label="Administration">
<a href="/"{joueurs}>Joueurs</a><a href="/monde"{monde}>Monde</a>
<a href="/logout">Se déconnecter</a></nav>"""
    return f"""<!doctype html>
<html lang="fr"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(titre)} · Administration ToG</title>
<style>{STYLE}</style></head>
<body><header class="topbar"><div class="wrap">
<span class="brand"><strong>ToG</strong> Administration</span>{navigation}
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


def action_role(compte):
    return "demote" if compte["admin"] else "promote"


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


def entier_saisi(texte):
    texte = texte.strip()
    if not texte:
        return -1
    texte = texte.lstrip("0") or "0"
    if texte.isascii() and texte.isdecimal() and len(texte) <= len(str(ENTIER_MAX)):
        return int(texte)
    return -1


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


def catalogue():
    chemin = (DONNEES_JEU / "glo.db").as_uri() + "?mode=ro"
    with closing(sqlite3.connect(chemin, uri=True)) as conn:
        conn.row_factory = sqlite3.Row
        lignes = conn.execute("SELECT id, name, type, is_active FROM items")
        return {str(ligne["id"]): ligne for ligne in lignes}


def destinations():
    contenu = json.loads((DONNEES_JEU / "destinations_admin.json").read_text(encoding="utf-8"))
    return dict(sorted(contenu.items(), key=lambda entree: recherche_normalisee(entree[1])))


def table_presente(conn, nom):
    return conn.execute(
        "SELECT 1 FROM sqlite_master WHERE type='table' AND name=?", (nom,)
    ).fetchone() is not None


def historique_modifications(compte_id):
    with closing(db()) as conn:
        if not table_presente(conn, "mmo_admin_modifications"):
            return None
        return conn.execute(
            """SELECT action, traite_le, message, erreur FROM mmo_admin_modifications
               WHERE compte_id = ? ORDER BY traite_le IS NOT NULL, rowid DESC LIMIT 10""",
            (compte_id,),
        ).fetchall()


def panneau_modifications(modifications, lien):
    if not modifications:
        return ""
    lignes = []
    attente = False
    for action in modifications:
        libelle = MODIFICATIONS.get(action["action"], "Modification")
        if action["traite_le"] is None:
            etat = "En attente du serveur." if action["action"] == "deplacement" else (
                "En attente du serveur ou de la déconnexion du joueur."
            )
            classe = "meta"
            attente = True
        elif action["erreur"]:
            etat, classe = action["erreur"], "meta error-text"
        else:
            etat, classe = action["message"] or "Modification appliquée.", "meta"
        lignes.append(f'<li><strong>{libelle}</strong><span class="{classe}">{html.escape(etat)}</span></li>')
    actualiser = f'<a href="{html.escape(lien)}#actions">Actualiser</a>' if attente else ""
    return f"""<section class="card pad section" id="actions">
<div class="actions"><h2>Demandes au serveur</h2>{actualiser}</div>
<ul class="records" role="list">{"".join(lignes)}</ul></section>"""


def demande_champs(pseudo, filtres, action):
    return champs_caches(pseudo=pseudo, **filtres, action=action, demande=secrets.token_urlsafe(24))


def page_perso(compte, filtres, message="", erreur="", saisie=None, modifications=None):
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
    role = action_role(compte)
    lien_role = html.escape(url("/moderation", action=role, **params))
    outils = ""
    niveau_form = ""
    inventaire = ""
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
        lien_inventaire = html.escape(url("/inventaire", **params))
        inventaire = f'<a class="btn" href="{lien_inventaire}">Ouvrir l’inventaire</a>'
        if modifications is not None:
            scenes = destinations()
            position = perso.get("position")
            scene = str(position.get("scene", "")) if isinstance(position, dict) else ""
            lieu = html.escape(scenes.get(scene, scene or "—"))
            choix = "".join(
                f'<option value="{identifiant}">{html.escape(libelle)}</option>'
                for identifiant, libelle in scenes.items()
            )
            outils = f"""
<section class="card pad stack">
  <h2>Déplacement</h2>
  <p class="hint">Dernier lieu sauvegardé · {lieu}</p>
  <form class="stack" action="/personnage-action" method="post">
    {demande_champs(pseudo, filtres, "deplacement")}
    <div><label for="destination">Destination</label>
      <select id="destination" name="scene" required>
        <option value="">Choisir un lieu</option>{choix}
      </select>
    </div>
    <p class="hint">Le joueur sera déconnecté s’il est en ligne et arrivera au point d’apparition du lieu à sa reconnexion.</p>
    <button class="btn">Déplacer le joueur</button>
  </form>
</section>"""
            niveau_initial = entier(perso.get("niveau")) or 1
            niveau_saisi = html.escape(saisie.get("niveau", str(niveau_initial)))
            niveau_form = f"""
<form class="section" action="/personnage-action" method="post">
  {demande_champs(pseudo, filtres, "niveau")}
  <div class="fields">
    <div><label for="niveau">Niveau du personnage</label>
      <input id="niveau" name="niveau" inputmode="numeric" pattern="[0-9]+" value="{niveau_saisi}" required>
    </div>
    <button class="btn">Appliquer le niveau</button>
  </div>
  <p class="hint subtle">Le serveur recalcule les points de caractéristiques, même au même niveau.
    Une baisse réinitialise les points investis s’ils dépassent le nouveau total.</p>
</form>"""
        resume = f"""
<dl class="facts">
  <div><dt>Nom</dt><dd>{identite}</dd></div>
  <div><dt>Niveau</dt><dd>{niveau}</dd></div>
  <div><dt>Expérience (XP)</dt><dd>{xp}</dd></div>
  <div><dt>Points disponibles</dt><dd>{nombre_affiche(perso.get("points_statistique", 0))}</dd></div>
</dl>
{niveau_form}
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
    historique = panneau_modifications(modifications, url("/perso", **params))
    return page(pseudo, f"""
<div class="intro">
  <a class="back" href="{retour}">← Liste des joueurs</a>
  <div class="profile-title"><h1>{html.escape(pseudo)}</h1>{inventaire}</div>
  <p class="subtle">Création du compte · {date_creation}</p>
  {badges(compte)}
</div>
{avis(erreur, True)}{avis(message)}
<div class="columns">
  <div class="aside">
    <section class="card pad stack">
      <h2>Modération</h2>
      <div class="actions">
        <a class="btn danger" href="{lien_kick}">Expulser</a>
        <a class="{bouton_acces}" href="{lien_acces}">{MODERATION[acces][0]}</a>
      </div>
    </section>
    <section class="card pad stack">
      <h2>Rôle du compte</h2>
      <div class="actions"><a class="btn" href="{lien_role}">{MODERATION[role][0]}</a></div>
    </section>
    {outils}
  </div>
  <section class="card pad">
    <h2>Personnage</h2>
    <p class="hint">Dernière sauvegarde · {date_sauvegarde}</p>
    {resume}
    <p class="hint subtle">Le niveau s’applique après la déconnexion du joueur.
      Pour le solde de Berry et les autres modifications JSON, expulsez d’abord le joueur s’il est en ligne.</p>
    <details class="section"{ouvert}>
      <summary>Éditeur JSON</summary>
      <form class="stack" action="/perso" method="post">
        {caches}{champs_caches(action="json", demande=secrets.token_urlsafe(24))}
        <div><label for="donnees">Sauvegarde complète</label>
        <textarea id="donnees" name="donnees" spellcheck="false" required>
{donnees}</textarea></div>
        <button class="btn">Enregistrer le JSON</button>
      </form>
    </details>
  </section>
</div>{historique}""")


def nom_objet(objets, identifiant):
    objet = objets.get(str(identifiant))
    return objet["name"] if objet is not None else f"Objet {identifiant}"


def contenu_inventaire(perso, champ, titre, objets):
    donnees = perso.get(champ, {})
    if not isinstance(donnees, dict):
        return f'<h2>{titre}</h2><p class="hint">Données illisibles.</p>'
    lignes = []
    if champ == "equipement":
        entrees = ((nom_objet(objets, identifiant), emplacement.replace("_", " ").capitalize())
                   for emplacement, identifiant in donnees.items() if identifiant)
    else:
        entrees = sorted(
            ((nom_objet(objets, identifiant), nombre_affiche(quantite))
             for identifiant, quantite in donnees.items()),
            key=lambda entree: recherche_normalisee(entree[0]),
        )
    for libelle, valeur in entrees:
        lignes.append(
            f'<li class="paired"><span>{html.escape(libelle)}</span>'
            f'<strong>{html.escape(valeur)}</strong></li>'
        )
    contenu = f'<ul class="records" role="list">{"".join(lignes)}</ul>' if lignes else '<p class="hint">Vide</p>'
    return f"<h2>{titre}</h2>{contenu}"


def page_inventaire(compte, filtres, message="", erreur="", saisie=None, modifications=None):
    pseudo = compte["pseudo"]
    saisie = saisie or {}
    params = {"pseudo": pseudo, **filtres}
    retour = html.escape(url("/perso", **params))
    perso = lire_objet(compte["donnees"])
    if perso is None:
        return page("Inventaire", f"""
<a class="back" href="{retour}">← Fiche du joueur</a>
<h1>Inventaire de {html.escape(pseudo)}</h1>
<p class="subtle">Aucun inventaire sauvegardé.</p>""")
    objets = catalogue()
    sections_inventaire = (("sac", "Sac"), ("cale_navire", "Cale du navire"), ("equipement", "Équipement porté"))
    sections = "".join(
        f'<section class="card pad">{contenu_inventaire(perso, champ, titre, objets)}</section>'
        for champ, titre in sections_inventaire
    )
    don = '<p class="hint">Le serveur doit être à jour pour recevoir les dons.</p>'
    if modifications is not None:
        options = "".join(
            f'<option value="{html.escape(objet["name"])} · #{identifiant}"></option>'
            for identifiant, objet in objets.items() if objet["is_active"]
        )
        don = f"""
<form class="stack" action="/personnage-action" method="post">
  {demande_champs(pseudo, filtres, "don")}
  <div><label for="objet">Objet du catalogue</label>
    <input id="objet" name="objet" list="catalogue" placeholder="Nom ou identifiant" autocomplete="off"
      value="{html.escape(saisie.get("objet", ""))}" required>
    <datalist id="catalogue">{options}</datalist>
  </div>
  <div><label for="quantite">Quantité</label>
    <input id="quantite" name="quantite" inputmode="numeric" pattern="[0-9]+"
      value="{html.escape(saisie.get("quantite", "1"))}" required>
  </div>
  <p class="hint">Le don arrive dans le sac. Si le joueur est en ligne, il sera appliqué après sa déconnexion.</p>
  <button class="btn primary">Donner au joueur</button>
</form>"""
    lien = url("/inventaire", **params)
    return page("Inventaire", f"""
<div class="intro"><a class="back" href="{retour}">← Fiche du joueur</a>
<h1>Inventaire de {html.escape(pseudo)}</h1>
<p class="subtle">Dernière sauvegarde · {date_affichee(compte["maj_le"])}</p></div>
{avis(erreur, True)}{avis(message)}
<div class="columns">
<section class="card pad stack"><h2>Donner un objet</h2>{don}</section>
<div class="aside">{sections}</div>
</div>{panneau_modifications(modifications, lien)}""")


def page_monde():
    objets = catalogue()
    fruits = {identifiant: objet["name"] for identifiant, objet in objets.items() if objet["type"] == "fruit_demon"}
    consommateurs = {}
    with closing(db()) as conn, conn:
        conn.execute("BEGIN")
        comptes = conn.execute(LECTURE_COMPTES).fetchall()
        if table_presente(conn, "mmo_fruits_manges"):
            lignes = conn.execute(
                """SELECT f.item_id, f.compte_id, f.personnage, f.mange_le, c.pseudo
                   FROM mmo_fruits_manges f LEFT JOIN mmo_comptes c ON c.id = f.compte_id"""
            )
            for ligne in lignes:
                identifiant = str(ligne["item_id"])
                fruits.setdefault(identifiant, f"Fruit #{identifiant}")
                consommateurs.setdefault(identifiant, {})[ligne["compte_id"]] = (
                    ligne["personnage"], ligne["pseudo"], ligne["mange_le"]
                )
    for compte in comptes:
        perso = lire_objet(compte["donnees"])
        if perso is None:
            continue
        fruit = perso.get("fruit", "")
        numero = entier(fruit)
        identifiant = str(numero if numero is not None else fruit)
        if identifiant in fruits:
            consommateurs.setdefault(identifiant, {}).setdefault(
                compte["id"], (nom_perso(perso), compte["pseudo"], None)
            )
    lignes = []
    ordre = sorted(
        fruits.items(),
        key=lambda entree: (entree[0] not in consommateurs, recherche_normalisee(entree[1])),
    )
    for identifiant, nom in ordre:
        joueurs = []
        for personnage, pseudo, date in consommateurs.get(identifiant, {}).values():
            nom_joueur = html.escape(personnage or pseudo or "Personnage inconnu")
            if pseudo:
                lien = html.escape(url("/perso", pseudo=pseudo))
                compte = f' · <a href="{lien}">{html.escape(pseudo)}</a>'
            else:
                compte = ""
            quand = f" · {date_affichee(date)}" if date else ""
            joueurs.append(f'<span class="meta">{nom_joueur}{compte}{quand}</span>')
        detail = "".join(joueurs) or '<span class="meta">Aucune consommation enregistrée</span>'
        lignes.append(f'<li><strong>{html.escape(nom)}</strong>{detail}</li>')
    nombre = len(consommateurs)
    total = f"{nombre} fruit consommé" if nombre == 1 else f"{nombre} fruits consommés"
    return page("Monde", f"""
<div class="intro"><h1>Monde</h1></div>
<section class="card pad"><h2>Fruits du démon</h2>
<p class="subtle">{total} sur {len(fruits)}</p>
<ul class="records" role="list">{"".join(lignes)}</ul></section>""", section="monde")


def page_confirmation(compte, action, filtres):
    libelle, effet = MODERATION[action]
    pseudo = compte["pseudo"]
    params = {"pseudo": pseudo, **filtres}
    retour = html.escape(url("/perso", **params))
    bouton = "btn primary" if action in ("unban", "promote") else "btn danger primary"
    caches = champs_caches(action=action, **params)
    if action in CHANGEMENTS_ROLE:
        caches += champs_caches(confirmation=confirmation_role(compte["id"], action))
    return page(libelle, f"""
<div class="card pad narrow stack">
  <h1>{libelle} ?</h1>
  <p>Compte <strong>{html.escape(pseudo)}</strong></p>
  <p>{effet}</p>
  <form class="actions" action="/moderation" method="post">
    {caches}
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


def page_erreur(titre, message, retour="/", libelle_retour="Retour aux joueurs"):
    return page(titre, f"""<div class="card pad narrow stack"><h1>{titre}</h1>
<p>{message}</p><a class="btn" href="{html.escape(retour)}">{libelle_retour}</a></div>""")


def lire_champs(texte):
    champs = urllib.parse.parse_qs(texte, keep_blank_values=True)
    return {cle: valeurs[0] for cle, valeurs in champs.items()}


def correspond_au_jeton(valeur):
    return bool(TOKEN) and secrets.compare_digest(valeur.encode(), TOKEN.encode())


def confirmation_role(compte_id, action):
    # La confirmation protège le changement de rôle et le lie au compte ciblé.
    contenu = f"role:{compte_id}:{action}".encode()
    return hmac.new(TOKEN.encode(), contenu, hashlib.sha256).hexdigest()


def enregistrer_demande(conn, compte_id, action, parametres, demande):
    if len(demande) != 32 or not demande.isascii() or not all(c.isalnum() or c in "-_" for c in demande):
        return "Rechargez la fiche avant de renvoyer la demande."
    if not table_presente(conn, "mmo_admin_modifications"):
        return "Mettez le serveur de jeu à jour pour appliquer cette modification."
    conn.execute(
        """INSERT INTO mmo_admin_modifications (id, compte_id, action, parametres) VALUES (?, ?, ?, ?)
           ON CONFLICT(id) DO NOTHING""",
        (demande, compte_id, action, json.dumps(parametres, ensure_ascii=False)),
    )
    return ""


def parametres_demande(action, champs):
    if action == "niveau":
        niveau = entier_saisi(champs.get("niveau", ""))
        if not 1 <= niveau <= NIVEAU_MAX:
            return None, "Saisissez un niveau entier supérieur ou égal à 1."
        return {"niveau": niveau}, ""
    if action == "deplacement":
        scene = champs.get("scene", "")
        if scene not in destinations():
            return None, "Choisissez une destination dans la liste."
        return {"scene": scene}, ""
    texte = champs.get("objet", "").strip()
    objets = catalogue()
    identifiant = texte if texte in objets else texte.removeprefix("#")
    if " · #" in texte:
        nom, _, identifiant = texte.rpartition(" · #")
        if recherche_normalisee(nom) != recherche_normalisee(nom_objet(objets, identifiant)):
            identifiant = ""
    elif identifiant not in objets:
        identifiants = [
            cle for cle, objet in objets.items()
            if objet["is_active"] and recherche_normalisee(objet["name"]) == recherche_normalisee(texte)
        ]
        identifiant = identifiants[0] if len(identifiants) == 1 else ""
    if identifiant not in objets or not objets[identifiant]["is_active"]:
        return None, "Choisissez un objet du catalogue ou saisissez son identifiant."
    quantite = entier_saisi(champs.get("quantite", ""))
    if not 1 <= quantite <= ENTIER_MAX:
        return None, "Saisissez une quantité entière positive."
    return {"objet": int(identifiant), "quantite": quantite}, ""


def enregistrer_perso(conn, compte, action, saisie, demande):
    if action == "berry":
        montant = entier_saisi(saisie["berry"])
        if not 0 <= montant <= ENTIER_MAX:
            return f"Saisissez un nombre entier entre 0 et {nombre_affiche(ENTIER_MAX)} Berry.", None
        perso = lire_objet(compte["donnees"])
        if perso is None:
            return "Le solde est modifiable après la première sauvegarde valide du personnage.", None
        perso["berry"] = montant
    else:
        perso = lire_objet(saisie["donnees"])
        if perso is None:
            return "Le JSON est invalide. Saisissez un objet JSON entre accolades.", None
    try:
        donnees = json.dumps(perso, ensure_ascii=False, allow_nan=False)
        donnees.encode()
    except (ValueError, RecursionError):
        return "La sauvegarde contient des valeurs incompatibles avec le JSON du jeu.", None
    if action == "json" and "niveau" in perso:
        valeur = perso["niveau"]
        niveau = entier_saisi(valeur) if isinstance(valeur, str) else entier(valeur)
        if niveau is None or not 1 <= niveau <= NIVEAU_MAX:
            return "Dans le JSON, le niveau doit être un entier positif valide.", None
        precedent = lire_objet(compte["donnees"])
        niveau_avant = precedent.get("niveau", 1) if precedent is not None else None
        if isinstance(niveau_avant, str):
            niveau_avant = entier_saisi(niveau_avant)
        if precedent is not None and niveau != niveau_avant:
            parametres = {
                "version_json": hashlib.sha256(compte["donnees"].encode()).hexdigest(),
                "donnees": saisie["donnees"],
            }
            erreur = enregistrer_demande(conn, compte["id"], "json_niveau", parametres, demande)
            return erreur, "demande"
    conn.execute(
        """INSERT INTO mmo_persos (compte_id, donnees, maj_le) VALUES (?, ?, datetime('now'))
           ON CONFLICT(compte_id) DO UPDATE SET donnees=excluded.donnees, maj_le=excluded.maj_le""",
        (compte["id"], saisie["donnees"] if action == "json" else donnees),
    )
    return "", action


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
            if requete.path == "/monde":
                return self._send(page_monde())
            if requete.path in ("/perso", "/inventaire", "/moderation"):
                pseudo = champs.get("pseudo", "")
                with closing(db()) as conn:
                    compte = conn.execute(LECTURE_COMPTES + "WHERE c.pseudo = ?", (pseudo,)).fetchone()
                if compte is None:
                    return self._introuvable(filtres)
                if requete.path in ("/perso", "/inventaire"):
                    construire = page_perso if requete.path == "/perso" else page_inventaire
                    return self._send(construire(
                        compte, filtres, MESSAGES.get(champs.get("avis"), ""),
                        modifications=historique_modifications(compte["id"]),
                    ))
                action = champs.get("action")
                acces = "unban" if compte["banni"] else "ban"
                if action not in ("kick", acces, action_role(compte)):
                    return self._redirect(url("/perso", pseudo=pseudo, **filtres))
                return self._send(page_confirmation(compte, action, filtres))
        except (sqlite3.Error, OSError):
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
            return self._moderer(pseudo, action, filtres, champs.get("confirmation", ""))
        if self.path == "/perso" and action in ("berry", "json"):
            return self._sauver_perso(pseudo, action, champs, filtres)
        if self.path == "/personnage-action" and action in ("don", "niveau", "deplacement"):
            return self._demander_modification(pseudo, action, champs, filtres)
        return self._send(
            page_erreur("Action inconnue", "Revenez à la fiche du joueur pour choisir une action."),
            400,
        )

    @staticmethod
    def _filtres(champs):
        etat = champs.get("etat", "")
        return {"q": champs.get("q", "").strip(), "etat": etat if etat in FILTRES else ""}

    def _moderer(self, pseudo, action, filtres, confirmation):
        confirmation_valide = True
        try:
            with closing(db()) as conn, conn:
                conn.execute("BEGIN IMMEDIATE")
                compte = conn.execute("SELECT id FROM mmo_comptes WHERE pseudo = ?", (pseudo,)).fetchone()
                if compte is not None:
                    if action in CHANGEMENTS_ROLE:
                        signature = confirmation_role(compte["id"], action)
                        confirmation_valide = secrets.compare_digest(confirmation.encode(), signature.encode())
                        if confirmation_valide:
                            conn.execute(
                                "UPDATE mmo_comptes SET admin = ? WHERE id = ?",
                                (CHANGEMENTS_ROLE[action], compte["id"]),
                            )
                    elif action == "kick":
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
        if not confirmation_valide:
            return self._send(page_erreur(
                "Confirmation invalide",
                "Rouvrez la fiche du joueur pour confirmer le changement de rôle.",
                url("/perso", pseudo=pseudo, **filtres), "Retour à la fiche",
            ), 403)
        return self._redirect(url("/perso", pseudo=pseudo, avis=action, **filtres))

    def _sauver_perso(self, pseudo, action, champs, filtres):
        champ = "berry" if action == "berry" else "donnees"
        saisie = {champ: champs.get(champ, "")}
        erreur, code, message = "", 200, action
        try:
            with closing(db()) as conn, conn:
                conn.execute("BEGIN IMMEDIATE")
                compte = conn.execute(LECTURE_COMPTES + "WHERE c.pseudo = ?", (pseudo,)).fetchone()
                if compte is not None:
                    if champs.get("version") != version_perso(compte):
                        erreur = "La sauvegarde a changé depuis l’ouverture de la fiche. Vérifiez la version actuelle avant de réessayer."
                        code = 409
                    else:
                        erreur, message = enregistrer_perso(conn, compte, action, saisie, champs.get("demande", ""))
                        code = 400 if erreur else 200
        except sqlite3.Error:
            return self._db_indisponible()
        if compte is None:
            return self._introuvable(filtres)
        if erreur:
            formulaire = saisie if code == 400 else None
            return self._send(page_perso(
                compte, filtres, erreur=erreur, saisie=formulaire,
                modifications=historique_modifications(compte["id"]),
            ), code)
        ancre = "#actions" if message == "demande" else ""
        return self._redirect(url("/perso", pseudo=pseudo, avis=message, **filtres) + ancre)

    def _demander_modification(self, pseudo, action, champs, filtres):
        chemin = "/inventaire" if action == "don" else "/perso"
        construire = page_inventaire if action == "don" else page_perso
        try:
            parametres, erreur = parametres_demande(action, champs)
            with closing(db()) as conn, conn:
                conn.execute("BEGIN IMMEDIATE")
                compte = conn.execute(LECTURE_COMPTES + "WHERE c.pseudo = ?", (pseudo,)).fetchone()
                if compte is None:
                    return self._introuvable(filtres)
                if lire_objet(compte["donnees"]) is None:
                    erreur = "Cette action nécessite une première sauvegarde valide."
                if not erreur:
                    erreur = enregistrer_demande(conn, compte["id"], action, parametres, champs.get("demande", ""))
            if erreur:
                return self._send(construire(
                    compte, filtres, erreur=erreur, saisie=champs,
                    modifications=historique_modifications(compte["id"]),
                ), 400)
        except (sqlite3.Error, OSError):
            return self._db_indisponible()
        return self._redirect(url(chemin, pseudo=pseudo, avis="demande", **filtres) + "#actions")


if __name__ == "__main__":
    print("Interface admin ToG sur http://%s:%d (db: %s)" % (BIND, PORT, DB_PATH))
    ThreadingHTTPServer((BIND, PORT), Handler).serve_forever()
