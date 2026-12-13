# Lanceur ToG (canal test)

## Pour les joueurs

Télécharge **`tog-launcher.exe`** (Windows) depuis la pre-release :

https://github.com/iliane442/tog/releases/download/launcher-test/tog-launcher.exe

Double-clique dessus : à chaque lancement, il récupère le dernier commit
poussé sur `main`, télécharge le jeu dans le dossier `jeu/` à côté de l'exe,
et le lance. Aucune installation de git ni de Godot requise.

Sur macOS/Linux, on peut utiliser directement le script Python :
`python3 tog-launcher.py` (Python 3, rien d'autre à installer).

## Pour le développeur

- `tog-launcher.py` : logique du launcher (suivi du commit de `main`,
  téléchargement de l'archive, nettoyage des maquettes/markdown,
  téléchargement unique du binaire Godot portable, lancement).
- Le build de l'exe est automatisé par `.github/workflows/launcher-exe.yml`
  à chaque changement de ce dossier.
