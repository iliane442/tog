#!/bin/bash
# lanceur du test des récompenses de combat de groupe :
# un serveur + deux clients (tueur, coéquipier) headless sur ENet
# localhost. Le répertoire utilisateur réel (bases SQLite, quêtes,
# préférences) est mis de côté pendant le test puis restauré : les
# processus de test travaillent sur un répertoire vierge.
set -u

PROJET="/Users/blanciliane/Documents/My Games/Jeu/tog/tog"
USERDIR="$HOME/Library/Application Support/Godot/app_userdata/tog"
USERDIR_SAUV="$USERDIR.test_recompenses"

nettoyer() {
	for pid in $(jobs -p); do
		kill "$pid" 2>/dev/null || true
	done
	if [ -d "$USERDIR_SAUV" ]; then
		rm -rf "$USERDIR"
		mv "$USERDIR_SAUV" "$USERDIR"
	fi
}
trap nettoyer EXIT

# isole les données du joueur pendant le test
if [ -d "$USERDIR" ]; then
	mv "$USERDIR" "$USERDIR_SAUV"
fi

GODOT=$(command -v godot)
cd "$PROJET" || exit 1

"$GODOT" --headless --path "$PROJET" res://tests/test_reseau_serveur_recompenses.tscn > /tmp/test_serveur.log 2>&1 &
sleep 2

"$GODOT" --headless --path "$PROJET" res://tests/test_reseau_client_recompenses.tscn -- tueur > /tmp/test_tueur.log 2>&1 &
TUEUR_PID=$!
sleep 0.5
"$GODOT" --headless --path "$PROJET" res://tests/test_reseau_client_recompenses.tscn -- coequipier > /tmp/test_coequipier.log 2>&1 &
COEQUIPIER_PID=$!

# attente bornée : chaque client se ferme tout seul (5 s de marge)
attendre() {
	local pid=$1
	local borne=0
	while kill -0 "$pid" 2>/dev/null && [ "$borne" -lt 40 ]; do
		sleep 0.5
		borne=$((borne + 1))
	done
	if kill -0 "$pid" 2>/dev/null; then
		echo "TIMEOUT du processus $pid"
		return 1
	fi
	wait "$pid"
}

RETOUR=0
attendre "$TUEUR_PID" || RETOUR=1
attendre "$COEQUIPIER_PID" || RETOUR=1

echo "===== tueur ====="
grep -E "OK :|ECHEC|RESULT|ERROR|SCRIPT ERROR" /tmp/test_tueur.log
echo "===== coéquipier ====="
grep -E "OK :|ECHEC|RESULT|ERROR|SCRIPT ERROR" /tmp/test_coequipier.log
echo "===== serveur ====="
grep -E "SERVEUR|ERROR|SCRIPT ERROR" /tmp/test_serveur.log

if [ "$RETOUR" -eq 0 ]; then
	echo "===== TESTS: TOUT_OK ====="
else
	echo "===== TESTS: ECHEC ====="
fi
exit "$RETOUR"
