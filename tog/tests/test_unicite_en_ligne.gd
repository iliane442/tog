# test_unicite_en_ligne.gd — vérifie côté serveur (base MMO isolée par
# le lanceur, qui met de côté le répertoire utilisateur) que :
# - _uniques_attribues recense les objets uniques enfermés dans les
#   coffres du monde (toutes scènes), détenus par les persos
#   sauvegardés (sac, cale, fruit mangé) et pris récemment (mmo_uniques) ;
# - le tirage d'un coffre du monde exclut ces ids : un unique pris
#   puis retiré de son coffre reste attribué (mmo_uniques couvre
#   l'attente de la première sauvegarde du perso qui le détient) ;
# - un unique encore libre reste tirable ;
# - le tirage d'unique d'un trésor légendaire (arbitré par le serveur)
#   ne sort lui aussi qu'un exemplaire encore libre ;
# - _marquer_uniques n'enregistre que les objets du registre unique.
extends Node2D

var echecs := 0

func _ready() -> void:
	await get_tree().process_frame
	if not BaseDonnees.disponible:
		_verifier(false, "la base des items est ouverte")
		_finir()
		return
	Reseau._ouvrir_base_mmo()
	Reseau.creer_tables_mmo()
	if Reseau._db_mmo == null:
		_verifier(false, "la base MMO du serveur est ouverte")
		_finir()
		return
	_verifier(true, "la base MMO du serveur est ouverte")
	# environnement vierge pour le test
	Reseau._sql("DELETE FROM mmo_uniques;")
	Reseau._sql("DELETE FROM mmo_coffres;")
	Reseau._sql("DELETE FROM mmo_persos;")
	# session factice : le serveur connaît le joueur par son pseudo
	Reseau._ouvrir_session(1, "TestUnicite")

	# cinq fruits au moins : enfermé dans un coffre / en cale / mangé /
	# en sac (les autres) / libre (le dernier) ; une seule lame libre
	var fruits := _ids_tries(
		"SELECT id FROM items WHERE type = 'fruit_demon' AND is_active = 1;")
	var lames := _ids_tries(
		"SELECT id FROM items WHERE type = 'arme' AND rarity_id = 6"
		+ " AND is_active = 1 AND is_droppable = 0;")
	if fruits.size() < 5 or lames.size() < 1:
		_verifier(false, "la base connaît cinq fruits et une lame (obtenus %d, %d)" % [
			fruits.size(), lames.size()])
		_finir()
		return
	var fruit_en_coffre := str(fruits[0])
	var fruit_en_cale := str(fruits[1])
	var fruit_mange := str(fruits[2])
	var fruit_libre := str(fruits[fruits.size() - 1])
	var lame_libre := str(lames[lames.size() - 1])

	# fixtures : un coffre d'une autre scène, un perso sauvegardé qui
	# détient tout le reste
	Reseau._sql("INSERT INTO mmo_coffres (cle, contenu) VALUES ('scene_a|coffre_1', '%s');" % JSON.stringify([
		{"id": fruit_en_coffre, "qte": 1}, {"id": "1", "qte": 3}]))
	var sac := {}
	for i in range(3, fruits.size() - 1):
		sac[str(fruits[i])] = 1
	for id_lame in lames:
		if str(id_lame) != lame_libre:
			sac[str(id_lame)] = 1
	Reseau._sql("INSERT INTO mmo_persos (compte_id, donnees) VALUES (7, '%s');" % JSON.stringify({
		"sac": sac, "cale_navire": {fruit_en_cale: 1}, "fruit": fruit_mange}))

	# --- le recensement des uniques attribués
	var attribues := Reseau._uniques_attribues()
	_verifier(attribues.has(fruit_en_coffre) and attribues.has(fruit_en_cale)
		and attribues.has(fruit_mange),
		"les fruits enfermé, en cale et mangé sont recensés")
	_verifier(not attribues.has(fruit_libre) and not attribues.has(lame_libre),
		"le fruit et la lame libres ne sont pas recensés")
	for id in sac:
		_verifier(attribues.has(str(id)), "l'unique %s détenu est recensé" % id)

	# --- le tirage ne sort que les uniques encore libres
	Coffres.proba_fruit = 1.0
	Coffres.proba_lame = 1.0
	var contenu: Array = Coffres.tirage_de_coffre(4, Reseau._uniques_attribues())
	var fruits_tires := _tires(contenu, "fruit_demon")
	var lames_tirees := _tires(contenu, "arme")
	_verifier(fruits_tires == [fruit_libre],
		"le tirage ne sort que le fruit libre (obtenus %s)" % str(fruits_tires))
	_verifier(lames_tirees == [lame_libre],
		"le tirage ne sort que la lame libre (obtenues %s)" % str(lames_tirees))

	# --- le fruit pris quitte son coffre : il reste attribué
	# (mmo_uniques couvre l'attente de la sauvegarde du perso)
	Reseau._marquer_uniques([{"id": fruit_libre, "qte": 1}], 1)
	var attribues2 := Reseau._uniques_attribues()
	_verifier(attribues2.has(fruit_libre),
		"le fruit pris reste recensé une fois son coffre vidé")

	# tous les fruits sont maintenant attribués : aucun ne doit sortir
	Coffres.proba_lame = 0.0
	var contenu2: Array = Coffres.tirage_de_coffre(4, Reseau._uniques_attribues())
	_verifier(_tires(contenu2, "fruit_demon").is_empty(),
		"aucun fruit ne sort quand ils sont tous attribués")

	# --- seul le registre unique alimente mmo_uniques
	Reseau._marquer_uniques([{"id": "1", "qte": 3}], 1)
	var marques := Reseau._lire("SELECT COUNT(*) AS total FROM mmo_uniques;")
	_verifier(not marques.is_empty() and int(marques[0]["total"]) == 1,
		"seul l'objet unique est enregistré à la prise (obtenus %s)" % str(marques))

	# --- le trésor légendaire : le tirage d'unique arbitré par le
	# serveur (à ce stade, seule la lame libre n'est pas attribuée)
	var prise_tresor: Dictionary = CartesTresor.tirage_unique_serveur(Reseau._uniques_attribues())
	_verifier(str(prise_tresor.get("id", "")) == lame_libre,
		"le trésor ne sort que l'unique encore libre (obtenu %s)" % str(prise_tresor))
	Reseau._marquer_uniques([prise_tresor], 1)
	var prise_tresor2: Dictionary = CartesTresor.tirage_unique_serveur(Reseau._uniques_attribues())
	_verifier(prise_tresor2.is_empty(),
		"le trésor ne sort plus rien quand tout est attribué (obtenu %s)" % str(prise_tresor2))
	_finir()

# ids de la requête, triés comme des entiers
func _ids_tries(requete: String) -> Array:
	var ids: Array = []
	for ligne in BaseDonnees.lire(requete):
		ids.append(int(ligne["id"]))
	ids.sort()
	return ids

# ids uniques (registre unique_items) tirés dans le contenu d'un coffre
func _tires(contenu: Array, type_item: String) -> Array:
	var tires: Array = []
	for prise in contenu:
		var id := str((prise as Dictionary).get("id", ""))
		if not id.is_valid_int():
			continue
		var lignes := BaseDonnees.lire(
			("SELECT type FROM items WHERE id = %d"
			+ " AND id IN (SELECT item_id FROM unique_items);") % id.to_int())
		if not lignes.is_empty() and str(lignes[0]["type"]) == type_item:
			tires.append(id)
	tires.sort()
	return tires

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
