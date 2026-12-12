extends RefCounted

const POUVOIRS_FRUIT := preload("res://scripts/combat/pouvoirs_fruit.gd")

const VOISINS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const PUISSANCE_SECONDAIRE := 0.5
# Boucliers d’absorption exprimés en part des PV max du lanceur.
const SORTS_BOUCLIER := {"247": 0.30}

# Ces règles complètent le catalogue, y compris les copies SQLite des parties existantes.
const SORTS := {
	16: {"forme": "croix",
		"description": "Déclenche une tempête en croix. Les cases adjacentes encaissent la moitié de la puissance du coup."},
	202: {"forme": "ligne", "secondaires": {},
		"description": "Transperce deux cases en ligne. Le premier ennemi prend le coup à pleine puissance et a 70 % de chances de subir 15 % de dégâts supplémentaires pendant deux tours. Le second prend un demi-coup."},
	204: {"forme": "barre", "degats": 105, "secondaires": {},
		"description": "Tranche trois cases de front. Les côtés encaissent un demi-coup. Au centre, la lame a 70 % de chances de retirer 1 PM pendant un tour."},
	206: {"forme": "croix", "secondaires": {6: {"duree": 1}},
		"description": "Éclate en croix. Réduit la précision de 35 % pendant deux tours au centre. Les voisins encaissent un demi-coup et sont aveuglés pendant un tour."},
	208: {"forme": "ricochet", "secondaires": {},
		"description": "Après l’impact, rebondit une fois à mi-puissance sur l’ennemi visible le plus proche à deux cases ou moins. Seul le premier peut devenir vulnérable."},
	210: {"forme": "barre", "secondaires": {},
		"description": "Balaye trois cases devant vous. Les côtés encaissent un demi-coup. Au centre, le coup a 80 % de chances de repousser d’une case."},
	214: {"forme": "voisins", "portee": 0, "degats": 105, "effets": {8: {"valeur": 1.0}},
		"description": "Frappe les quatre cases adjacentes à pleine puissance et repousse chaque ennemi touché d’une case."},
	217: {"forme": "cible", "portee": 3,
		"description": "Protège le lanceur ou un allié. Pendant deux tours, la cible subit 30 % de dégâts en moins et récupère 5 % de ses PV max par tour."},
	219: {"forme": "croix", "portee": 2, "secondaires": {12: {"valeur": 0.05}},
		"description": "Soigne en croix. L’allié au centre récupère 128 PV de base, et les alliés voisins 64. Pendant deux tours, ils régénèrent respectivement 10 % et 5 % de leurs PV max par tour."},
	222: {"forme": "croix", "secondaires": {6: {"duree": 1, "valeur": 0.20}},
		"description": "Frappe en croix. Au centre, réduit la précision de 38 % pendant deux tours. Les voisins encaissent un demi-coup et perdent 20 % de précision pendant un tour."},
	224: {"forme": "barre", "degats": 90,
		"description": "Embrase trois cases de front. Les côtés encaissent un demi-coup. Chaque ennemi touché subit 10 dégâts de brûlure par tour pendant deux tours."},
	227: {"forme": "croix",
		"description": "Pendant deux tours, le lanceur et les alliés adjacents gagnent 15 % de chances de coup critique et récupèrent 6 % de leurs PV max par tour."},
	228: {"forme": "croix", "degats": 40,
		"description": "Frappe en croix et réduit les ennemis touchés au silence pendant un tour. Les voisins encaissent un demi-coup."},
	233: {"forme": "ligne", "effets": {8: {"valeur": 1.0}},
		"description": "Percute deux cases en ligne et repousse chaque ennemi touché d’une case. Le deuxième ennemi encaisse un demi-coup."},
	234: {"forme": "croix", "secondaires": {11: {"valeur": 0.30}},
		"description": "Pendant deux tours, le lanceur reçoit 43 % de dégâts en moins, et les alliés adjacents 30 % de moins."},
	236: {"forme": "cible", "portee": 2,
		"description": "Renforce l’armure du lanceur ou d’un allié, qui gagne 24 % de défense pendant deux tours."},
	237: {"forme": "barre", "secondaires": {6: {"valeur": 0.20}},
		"description": "Projette des étincelles sur trois cases de front. Pendant un tour, la cible centrale perd 35 % de précision et les voisins 20 %. Les voisins encaissent un demi-coup."},
	244: {"forme": "croix", "degats": 85, "effets": {9: {"valeur": 1.0}},
		"description": "Frappe en croix et attire chaque ennemi touché d’une case vers vous. Les voisins encaissent un demi-coup."},
}

static func completer(sort: Dictionary) -> void:
	var regle: Dictionary = SORTS.get(int(sort["id"]), {})
	if regle.is_empty():
		return
	for champ in ["forme", "description", "degats", "portee"]:
		if regle.has(champ):
			sort[champ] = regle[champ]
	var effets: Array = sort["effets"]
	sort["effets"] = _ajuster_effets(effets, regle.get("effets", {}))
	sort["effets_secondaires"] = sort["effets"]
	if regle.has("secondaires"):
		sort["effets_secondaires"] = _ajuster_effets(effets, regle["secondaires"], true)

static func _ajuster_effets(effets: Array, ajustements: Dictionary, filtrer := false) -> Array:
	var resultat: Array = []
	for effet in effets:
		var id := int(effet["id"])
		if not filtrer or ajustements.has(id):
			resultat.append(effet.merged(ajustements.get(id, {}), true))
	return resultat

static func case_visable(combat: Node, origine: Vector2i, visee: Vector2i, sort: Dictionary) -> bool:
	var forme := str(sort["forme"])
	var delta := visee - origine
	var distance := absi(delta.x) + absi(delta.y)
	if distance > int(sort["portee"]) or not _case_praticable(combat, visee):
		return false
	if distance == 0 and forme in ["barre", "ligne", "ricochet"]:
		return false
	if forme == "ligne" and delta.x != 0 and delta.y != 0:
		return false
	if forme == "cible" and combat.allie_sur_case(visee) == null:
		return false
	return combat.ligne_de_vue_libre(origine, visee)

static func cases_touchees(combat: Node, origine: Vector2i, visee: Vector2i, sort: Dictionary) -> Array[Vector2i]:
	var cases: Array[Vector2i] = [visee]
	match str(sort["forme"]):
		"losange":
			cases = POUVOIRS_FRUIT.cases_losange(visee, 2)
		"croix":
			for voisin in VOISINS:
				cases.append(visee + voisin)
		"voisins":
			cases.clear()
			for voisin in VOISINS:
				cases.append(origine + voisin)
		"barre":
			var delta := visee - origine
			var lateral := Vector2i.DOWN if absi(delta.x) >= absi(delta.y) else Vector2i.RIGHT
			cases.append(visee + lateral)
			cases.append(visee - lateral)
		"ligne":
			var direction := (visee - origine).sign()
			return combat.cases_ligne(origine, direction, int(sort["portee"]))
		"ricochet":
			if combat.ennemi_sur_case(visee) != null:
				var rebond := _case_ricochet(combat, visee)
				if rebond != visee:
					cases.append(rebond)
	return cases.filter(func(case: Vector2i) -> bool: return _case_praticable(combat, case))

static func _case_praticable(combat: Node, case: Vector2i) -> bool:
	var sol: TileMapLayer = combat.sol_combat()
	return sol != null and combat.dans_zone_combat(case) and sol.get_cell_source_id(case) != -1

static func _case_ricochet(combat: Node, centre: Vector2i) -> Vector2i:
	var meilleure := centre
	var distance_min := 3
	var sol: TileMapLayer = combat.sol_combat()
	for ennemi: Node2D in combat.ennemis_actifs():
		var case := sol.local_to_map(sol.to_local(ennemi.global_position))
		var delta := case - centre
		var distance := absi(delta.x) + absi(delta.y)
		if distance == 0 or distance > 2 or distance > distance_min \
				or not combat.ligne_de_vue_libre(centre, case):
			continue
		if distance < distance_min or case < meilleure:
			meilleure = case
			distance_min = distance
	return meilleure
