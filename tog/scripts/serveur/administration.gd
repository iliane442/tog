extends RefCounted

const DESTINATIONS := preload("res://donnees/destinations_admin.json")
# Les entiers qui circulent dans le JSON du jeu doivent rester exacts.
const ENTIER_MAX := 9007199254740991
const NIVEAU_MAX := 90071992547409


static func _entier(valeur: Variant, defaut: int) -> int:
	if valeur is int:
		return valeur
	if valeur is float and absf(valeur) <= ENTIER_MAX and valeur == floorf(valeur):
		return int(valeur)
	if valeur is String and valeur.is_valid_int():
		return valeur.to_int()
	return defaut


static func appliquer(action: String, params: Dictionary, perso: Dictionary,
		uniques_attribues: Callable) -> Dictionary:
	match action:
		"don":
			return _donner(params, perso, uniques_attribues)
		"niveau":
			return _modifier_niveau(perso, _entier(params.get("niveau"), 0))
		"deplacement":
			var scene := str(params.get("scene", ""))
			var destinations: Variant = DESTINATIONS.data
			if not destinations is Dictionary or not destinations.has(scene) \
					or not ResourceLoader.exists("res://scenes/%s.tscn" % scene, "PackedScene"):
				return {"erreur": "Cette destination est indisponible."}
			# Sans coordonnées, la scène utilise son point d’apparition.
			perso["position"] = {"scene": scene}
			return {"message": "Déplacement vers %s enregistré." % str(destinations[scene])}
	return {"erreur": "Action inconnue."}


static func remplacer_json(params: Dictionary, perso: Dictionary, sauvegarde: String) -> Dictionary:
	if str(params.get("version_json", "")) != sauvegarde.sha256_text():
		return {"erreur": "La sauvegarde a changé. Rechargez l’éditeur JSON avant de réessayer."}
	var remplacement: Variant = JSON.parse_string(str(params.get("donnees", "")))
	if not remplacement is Dictionary:
		return {"erreur": "La sauvegarde doit être un objet JSON."}
	var niveau := _entier(remplacement.get("niveau"), 0)
	var resultat := _modifier_niveau(remplacement, niveau, _entier(perso.get("niveau"), 1))
	if not resultat.has("erreur"):
		perso.assign(remplacement)
	return resultat


static func _donner(params: Dictionary, perso: Dictionary, uniques_attribues: Callable) -> Dictionary:
	var id := _entier(params.get("objet"), 0)
	var quantite := _entier(params.get("quantite"), 0)
	if id <= 0 or quantite <= 0 or quantite > ENTIER_MAX:
		return {"erreur": "Objet ou quantité invalide."}
	var objets := BaseDonnees.lire(
		"SELECT i.name, i.type, u.item_id IS NOT NULL AS unique_item FROM items i "
		+ "LEFT JOIN unique_items u ON u.item_id = i.id WHERE i.id = %d AND i.is_active = 1;" % id)
	if objets.is_empty():
		return {"erreur": "Cet objet est introuvable dans le catalogue actif."}
	var objet: Dictionary = objets[0]
	var unique := bool(objet["unique_item"]) or str(objet["type"]) == "fruit_demon"
	if unique and (quantite != 1 or uniques_attribues.call().has(str(id))):
		return {"erreur": "Un objet unique doit être disponible et donné en un seul exemplaire."}
	var sac: Variant = perso.get("sac", {})
	if not sac is Dictionary:
		return {"erreur": "Le sac sauvegardé est illisible."}
	var cle := str(id)
	var existant := _entier(sac.get(cle, 0), -1)
	if existant < 0 or existant > ENTIER_MAX - quantite:
		return {"erreur": "La quantité actuelle ou le total du don est invalide."}
	sac[cle] = existant + quantite
	perso["sac"] = sac
	var resultat := {"message": "%d × %s ajouté au sac." % [quantite, objet["name"]]}
	if unique:
		resultat["unique"] = id
	return resultat


static func _modifier_niveau(perso: Dictionary, niveau: int, niveau_avant := 0) -> Dictionary:
	if niveau < 1 or niveau > NIVEAU_MAX:
		return {"erreur": "Le niveau doit être un entier positif valide."}
	if niveau_avant < 1:
		niveau_avant = _entier(perso.get("niveau"), 1)
	var depenses: Variant = perso.get("points_depenses", {})
	if not depenses is Dictionary:
		return {"erreur": "La répartition des caractéristiques est illisible."}
	var budget := (niveau - 1) * Personnage.POINTS_PAR_NIVEAU
	var investis := 0
	var reinitialises := false
	for cle in Personnage.caracteristiques:
		var points := _entier(depenses.get(cle, 0), -1)
		if points < 0:
			return {"erreur": "La répartition des caractéristiques est illisible."}
		if points > budget - investis:
			reinitialises = true
			break
		investis += points
	if reinitialises:
		perso["points_depenses"] = {}
		investis = 0
	perso["niveau"] = niveau
	perso["xp"] = clampi(_entier(perso.get("xp"), 0), 0, Personnage.xp_requis_au_niveau(niveau) - 1)
	perso["points_statistique"] = budget - investis
	if niveau > niveau_avant:
		var barre: Variant = perso.get("barre_sorts", [])
		if barre is Array:
			var classe := str(perso.get("classe", ""))
			var sorts_connus := Personnage.sorts_de_classe_au_niveau(classe, niveau_avant)
			for sort in Personnage.sorts_de_classe_au_niveau(classe, niveau):
				if not sorts_connus.has(sort):
					Personnage.remplir_emplacement_sort_libre(barre, sort)
			perso["barre_sorts"] = barre
	var message := "Niveau %d enregistré. %d point(s) de caractéristiques disponibles." % [niveau, budget - investis]
	if reinitialises:
		message += " Les points investis ont été réinitialisés."
	return {"message": message}
