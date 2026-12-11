# test_unicite_lot.gd — vérifie sur un état isolé (répertoire utilisateur
# mis de côté par le lanceur) que :
# - les tirages d'un même lot (ouvrir_lot, bouton « Ouvrir tous ») ne
#   sortent jamais deux fois le même objet unique (fruit du démon, lame
#   mythique), même à probabilité 1 avec plus de coffres que d'objets ;
# - un objet unique resté dans un coffre non ramassé ne ressort pas dans
#   le tirage d'un autre coffre.
extends Node2D

var echecs := 0

func _ready() -> void:
	await get_tree().process_frame
	if not BaseDonnees.disponible:
		_verifier(false, "la base des items est ouverte")
		_finir()
		return
	# uniques tirés à coup sûr à chaque coffre légendaire
	Coffres.proba_fruit = 1.0
	Coffres.proba_lame = 1.0

	var fruits := _ids("SELECT id FROM items WHERE type = 'fruit_demon' AND is_active = 1;")
	var lames := _ids(
		"SELECT id FROM items WHERE type = 'arme' AND rarity_id = 6 AND is_active = 1;")
	_verifier(fruits.size() > 1 and lames.size() > 1,
		"la base connaît plusieurs fruits (%d) et lames (%d) uniques" % [fruits.size(), lames.size()])

	# 30 coffres légendaires ouverts d'un coup : davantage que les fruits
	# et les lames disponibles — sans exclusion intra-lot, le principe des
	# tiroirs force un doublon
	var lot := Coffres.ouvrir_lot("coffre_test_lot", 4, 30)
	var fruits_tires := _occurrences(lot, fruits)
	var lames_tirees := _occurrences(lot, lames)
	_verifier(not lot.is_empty(), "le lot contient du butin (%d prises)" % lot.size())
	_verifier(fruits_tires.size() > 0, "des fruits du démon sont sortis du lot")
	_verifier(lames_tirees.size() > 0, "des lames uniques sont sorties du lot")
	_verifier(fruits_tires.values().max() == 1,
		"aucun fruit du démon en double dans le lot (%d fruits distincts)" % fruits_tires.size())
	_verifier(lames_tirees.values().max() == 1,
		"aucune lame unique en double dans le lot (%d lames distinctes)" % lames_tirees.size())

	# les uniques du premier lot dorment toujours dans leur coffre : le
	# tirage d'un second lot ne doit en ressortir aucun
	var lot2 := Coffres.ouvrir_lot("coffre_test_lot2", 4, 5)
	_verifier(_occurrences(lot2, fruits).is_empty() and _occurrences(lot2, lames).is_empty(),
		"aucun objet unique du premier coffre ne ressort dans le second")
	_finir()

# ids actifs renvoyés par la requête, sous forme de dictionnaire id -> vrai
func _ids(requete: String) -> Dictionary:
	var ids := {}
	for ligne in BaseDonnees.lire(requete):
		ids[str(ligne["id"])] = true
	return ids

# occurrences des prises du lot dont l'id figure dans le dictionnaire :
# {id: nombre de fois sorti dans le lot}
func _occurrences(contenu: Array, ids: Dictionary) -> Dictionary:
	var vus := {}
	for prise in contenu:
		var id := str((prise as Dictionary).get("id", ""))
		if ids.has(id):
			vus[id] = int(vus.get(id, 0)) + 1
	return vus

func _verifier(condition: bool, message: String) -> void:
	if condition:
		print("OK : %s" % message)
	else:
		echecs += 1
		print("ECHEC : %s" % message)

func _finir() -> void:
	if echecs == 0:
		print("RESULT TOUT_OK")
	else:
		print("RESULT ECHECS=%d" % echecs)
	get_tree().quit(0 if echecs == 0 else 1)
