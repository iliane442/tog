#!/usr/bin/env python3
# Lanceur ToG pour les joueurs — canal TEST.
#
# Donne ce fichier à tes amis : aucune installation de git ni de Godot
# n'est nécessaire. À chaque exécution, le script :
#   1. interroge GitHub pour connaître le dernier commit poussé sur main ;
#   2. télécharge le code correspondant et le décompresse si ce commit
#      est plus récent que la version locale (mise à jour automatique
#      à chaque push sur main) ;
#   3. télécharge une fois pour toutes un binaire Godot portable ;
#   4. lance le jeu depuis les sources téléchargées.
#
# En cas de panne réseau, lance la dernière version déjà téléchargée.
#
# Prérequis : Python 3 (présent par défaut sur macOS et Linux,
# installable en 30 secondes sur Windows).

import json
import os
import platform
import shutil
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request
import zipfile
from typing import Optional

REPO = "iliane442/tog"
API_DERNIER_COMMIT = f"https://api.github.com/repos/{REPO}/commits/main"
URL_ARCHIVE = f"https://github.com/{REPO}/archive/{{sha}}.zip"

# Version du moteur requise par le projet (voir tog/project.godot).
# À bump quand le projet passe à une version majeure de Godot.
GODOT_VERSION = "4.7.2"
GODOT_ASSETS = {
    "linux": f"Godot_v{GODOT_VERSION}-stable_linux.x86_64.zip",
    "windows": f"Godot_v{GODOT_VERSION}-stable_win64.exe.zip",
    "mac": f"Godot_v{GODOT_VERSION}-stable_macos.universal.zip",
}
GODOT_URL = (
    "https://github.com/godotengine/godot/releases/download/"
    f"{GODOT_VERSION}-stable/{{asset}}"
)

DOSSIER = os.path.dirname(os.path.abspath(__file__))
DOSSIER_JEU = os.path.join(DOSSIER, "jeu")
DOSSIER_GODOT = os.path.join(DOSSIER, "godot")
FICHIER_VERSION = os.path.join(DOSSIER_JEU, "version.txt")

# Contenus du dépôt inutiles pour les joueurs : supprimés après extraction.
DOSSIERS_INUTILES = ("maquettes", "ia", "apercus")


def plateforme() -> str:
    systeme = platform.system().lower()
    if systeme == "windows":
        return "windows"
    if systeme == "darwin":
        return "mac"
    return "linux"


def dire(message: str) -> None:
    print(message, flush=True)


def requete_json(url: str):
    req = urllib.request.Request(url, headers={"User-Agent": "tog-launcher"})
    with urllib.request.urlopen(req, timeout=30) as rep:
        return json.load(rep)


def dernier_commit_main() -> str:
    return requete_json(API_DERNIER_COMMIT)["sha"]


def version_locale() -> Optional[str]:
    try:
        with open(FICHIER_VERSION, encoding="utf-8") as f:
            return f.read().strip()
    except OSError:
        return None


def telecharger(url: str, destination: str) -> None:
    req = urllib.request.Request(url, headers={"User-Agent": "tog-launcher"})
    with urllib.request.urlopen(req, timeout=120) as rep, open(destination, "wb") as f:
        total = int(rep.headers.get("Content-Length") or 0)
        fait = 0
        while True:
            bloc = rep.read(1 << 20)
            if not bloc:
                break
            f.write(bloc)
            fait += len(bloc)
            if total:
                dire(f"  {fait * 100 // total}%")


def installer(sha: str) -> None:
    os.makedirs(DOSSIER_JEU, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        zip_path = os.path.join(tmp, "src.zip")
        dire(f"  téléchargement du commit {sha[:8]} ...")
        telecharger(URL_ARCHIVE.format(sha=sha), zip_path)
        for nom in os.listdir(DOSSIER_JEU):
            chemin = os.path.join(DOSSIER_JEU, nom)
            if os.path.isdir(chemin) and not os.path.islink(chemin):
                shutil.rmtree(chemin)
            else:
                os.remove(chemin)
        with zipfile.ZipFile(zip_path) as z:
            z.extractall(DOSSIER_JEU)
    # L'archive GitHub a une seule racine ; on nettoie dedans.
    for nom in os.listdir(DOSSIER_JEU):
        racine = os.path.join(DOSSIER_JEU, nom)
        if not os.path.isdir(racine):
            continue
        for inutile in DOSSIERS_INUTILES:
            chemin = os.path.join(racine, inutile)
            if os.path.isdir(chemin):
                shutil.rmtree(chemin)
        for f in os.listdir(racine):
            if f.lower().endswith(".md"):
                os.remove(os.path.join(racine, f))
    with open(FICHIER_VERSION, "w", encoding="utf-8") as f:
        f.write(sha)


def binaire_godot() -> str:
    tag = plateforme()
    os.makedirs(DOSSIER_GODOT, exist_ok=True)
    if tag == "mac":
        candidat = os.path.join(DOSSIER_GODOT, "Godot.app", "Contents", "MacOS", "Godot")
    elif tag == "windows":
        candidat = os.path.join(DOSSIER_GODOT, f"Godot_v{GODOT_VERSION}-stable_win64.exe")
    else:
        candidat = os.path.join(DOSSIER_GODOT, f"Godot_v{GODOT_VERSION}-stable_linux.x86_64")
    if os.path.exists(candidat):
        return candidat
    asset = GODOT_ASSETS[tag]
    dire(f"  téléchargement de Godot {GODOT_VERSION} (une seule fois) ...")
    with tempfile.TemporaryDirectory() as tmp:
        zip_path = os.path.join(tmp, "godot.zip")
        telecharger(GODOT_URL.format(asset=asset), zip_path)
        with zipfile.ZipFile(zip_path) as z:
            z.extractall(DOSSIER_GODOT)
    if tag != "windows":
        os.chmod(candidat, 0o755)
    if not os.path.exists(candidat):
        raise RuntimeError("Binaire Godot introuvable après extraction.")
    return candidat


def dossier_projet() -> str:
    for racine, sous_dossiers, fichiers in os.walk(DOSSIER_JEU):
        if "project.godot" in fichiers:
            return racine
        # L'archive GitHub contient un seul dossier racine.
        sous_dossiers[:] = [d for d in sous_dossiers if d != ".git"]
    raise RuntimeError("project.godot introuvable dans le code téléchargé.")


def lancer() -> None:
    godot = binaire_godot()
    projet = dossier_projet()
    subprocess.Popen([godot, "--path", projet])


def main() -> int:
    tag = plateforme()
    try:
        sha = dernier_commit_main()
    except (urllib.error.URLError, OSError) as e:
        local = version_locale()
        if local:
            dire(f"Hors ligne ({e}) — lancement de la version locale {local[:8]}.")
            lancer()
            return 0
        print(f"ERREUR : impossible de joindre GitHub et aucune version locale : {e}", file=sys.stderr)
        return 1

    if version_locale() == sha:
        dire(f"Version {sha[:8]} déjà à jour, lancement du jeu.")
    else:
        local = version_locale()
        dire(f"Nouveau commit sur main : {sha[:8]} (local : {local[:8] if local else 'aucun'}).")
        installer(sha)
        dire(f"Version {sha[:8]} installée.")

    lancer()
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as e:
        print(f"ERREUR : {e}", file=sys.stderr)
        sys.exit(1)
