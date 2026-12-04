#!/bin/bash
# lanceur du test de blocage des joueurs en combat (headless, sans
# réseau). Le répertoire utilisateur réel est mis de côté pendant le
# test puis restauré.
set -u

PROJET="/Users/blanciliane/Documents/My Games/Jeu/tog/tog"
USERDIR="$HOME/Library/Application Support/Godot/app_userdata/tog"
USERDIR_SAUV="$USERDIR.test_blocage"

nettoyer() {
	if [ -d "$USERDIR_SAUV" ]; then
		rm -rf "$USERDIR"
		mv "$USERDIR_SAUV" "$USERDIR"
	fi
}
trap nettoyer EXIT

if [ -d "$USERDIR" ]; then
	mv "$USERDIR" "$USERDIR_SAUV"
fi

GODOT=$(command -v godot)
LOG=/tmp/test_blocage.log
"$GODOT" --headless --path "$PROJET" res://tests/test_blocage_joueurs.tscn > "$LOG" 2>&1
RETOUR=$?

grep -E "OK :|ECHEC|RESULT|ERROR|SCRIPT ERROR" "$LOG"

if [ "$RETOUR" -eq 0 ]; then
	echo "===== TESTS: TOUT_OK ====="
else
	echo "===== TESTS: ECHEC ====="
fi
exit "$RETOUR"
