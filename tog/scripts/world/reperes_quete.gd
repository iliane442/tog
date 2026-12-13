extends Node

const ENNEMI := preload("res://scenes/ennemy.tscn")
const ACTIONS := ["repere", "defi", "livraison", "paiement", "choix_repere"]

class AncreQuete extends Node2D:
	var quete: String
	var titre: String
	var objectif: String

	func repere_minicarte() -> Dictionary:
		if not visible:
			return {}
		return {"categorie": "objectif", "quete": quete, "nom": titre, "role": objectif}

var _carte: Node2D
var _scene: String
var _positions: Array[Vector2] = []
var _ancres: Array[Node2D] = []
var _rafraichissement := false

func installer(carte: Node2D) -> void:
	_carte = carte
	_scene = carte.scene_file_path.get_file().get_basename()
	QuestManager.quete_acceptee.connect(_planifier.unbind(1))
	QuestManager.quete_etape_changee.connect(_planifier.unbind(2))
	QuestManager.quete_progressee.connect(_planifier.unbind(1))
	QuestManager.quete_abandonnee.connect(_planifier.unbind(1))
	QuestManager.quete_terminee.connect(_planifier.unbind(1))
	call_deferred("_initialiser")

func _initialiser() -> void:
	var sol: TileMapLayer = _carte.get_node("ground")
	var joueur: Node2D = _carte.get_node("player")
	var depart := sol.local_to_map(sol.to_local(joueur.global_position))
	var candidats: Array[Vector2i] = sol.get_used_cells()
	candidats.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.distance_squared_to(depart) < b.distance_squared_to(depart))
	for case in candidats:
		if case.distance_squared_to(depart) < 9:
			continue
		var point := sol.to_global(sol.map_to_local(case))
		if _positions.any(func(p: Vector2) -> bool: return p.distance_squared_to(point) < 192.0 * 192.0):
			continue
		if joueur.chemin_exploration_vers_case(case).get("ok", false):
			_positions.append(point)
		if _positions.size() >= 32:
			break
	if _positions.is_empty():
		_positions.append(joueur.global_position)
	QuestManager.signaler_arrivee(_scene)
	_planifier()

func _planifier() -> void:
	if _rafraichissement:
		return
	_rafraichissement = true
	_actualiser.call_deferred()

func _actualiser() -> void:
	_rafraichissement = false
	for ancre in _ancres:
		ancre.hide()
		ancre.queue_free()
	_ancres.clear()
	if _positions.is_empty():
		return
	var position_suivante := 0
	for id: String in QuestManager.quetes_actives:
		var etape := QuestManager.etape_en_cours(id)
		var action := str(etape.get("action", ""))
		if action not in ACTIONS or not QuestManager.lieu_correspond(etape, _scene):
			continue
		if action == "paiement" and etape.has("cibles"):
			continue
		var dernier := int(etape["nombre"]) if action == "repere" else 1
		var sources: Array = QuestManager.quetes_actives[id].get("sources", [])
		for numero in range(dernier):
			var position := position_suivante
			position_suivante += 1
			if str(numero) in sources:
				continue
			var ancre := AncreQuete.new()
			ancre.quete = id
			ancre.titre = str(QuestManager.get_quest(id)["titre"])
			ancre.objectif = str(etape["texte"])
			_carte.add_child(ancre)
			ancre.add_to_group("entites_minicarte")
			_ancres.append(ancre)
			ancre.global_position = _positions[position % _positions.size()]
			var decalage := floorf(position / float(_positions.size())) * 40.0
			var titre := ancre.titre
			if dernier > 1:
				titre += " (%d/%d)" % [numero + 1, dernier]
			var bouton: Button = _carte.ajouter_repere_voyage(ancre, Vector2.ZERO, titre,
				_approcher.bind(ancre, id, action, numero, QuestManager.etape_actuelle(id)), decalage)
			for etat in ["font_color", "font_hover_color", "font_pressed_color"]:
				bouton.add_theme_color_override(etat, QuestManager.couleur_quete(id))
			bouton.tooltip_text = str(etape["texte"])

func _approcher(ancre: Node2D, id: String, action: String, numero: int, index: int) -> void:
	if _carte.get_node("CombatManager").en_combat or not Personnage.perso_cree:
		return
	_carte.get_node("player").rejoindre_interaction(ancre.global_position,
		_interagir.bind(id, action, numero, index))

func _interagir(id: String, action: String, numero: int, index: int) -> void:
	if index != QuestManager.etape_actuelle(id) or not QuestManager.action_valide(id, action, _scene):
		return
	match action:
		"defi":
			_lancer_defi(id)
		"choix_repere":
			var interface_dialogue: Node = _carte.get_node("DialogueUI")
			interface_dialogue.ouvrir_choix(str(QuestManager.get_quest(id)["titre"]), "Laisser ton emblème ?",
				"Poser l’emblème", QuestManager.choisir.bind(id, "poser_embleme", action, _scene),
				"Ne rien faire", QuestManager.choisir.bind(id, "ne_rien_faire", action, _scene), id)
		_:
			var message := QuestManager.action_au_repere(id, action, _scene, str(numero))
			if message.is_empty():
				message = "Objectif mis à jour."
			_carte.afficher_info_fushia(message)

func _lancer_defi(id: String) -> void:
	var gestionnaire: Node = _carte.get_node("CombatManager")
	if gestionnaire.en_combat:
		return
	var etape := QuestManager.etape_en_cours(id)
	var ennemi := ENNEMI.instantiate()
	var rang := QuestManager.progression_etape(id)
	ennemi.nom = str(etape["ennemi"])
	ennemi.mob_id = int(etape.get("mob", 4))
	# niveau et stats depuis le catalogue du mob : un boss de quête
	# (Don Krieg, Smoker…) garde le niveau de sa fiche, pas un niveau
	# arbitraire ; la progression n'ajoute qu'un léger bonus pour les
	# défis répétés (combats d'arène, soldats…)
	var niveau := 2 + rang
	var pv := 54 + rang * 8
	var degats := 7 + rang
	if BaseDonnees.disponible and ennemi.mob_id > 0:
		var lignes := BaseDonnees.lire(
			"SELECT level, health, attack FROM mobs WHERE id = %d AND is_active = 1;" % ennemi.mob_id)
		if not lignes.is_empty():
			var fiche: Dictionary = lignes[0]
			niveau = maxi(int(fiche.get("level", niveau)), 1)
			pv = maxi(int(fiche.get("health", pv)), 1) + rang * 8
			degats = maxi(int(fiche.get("attack", degats)), 1) + rang
	ennemi.pv_max = pv
	ennemi.degats_attaque = degats
	ennemi.niveau_personnalise = niveau
	ennemi.utiliser_nom_personnalise = true
	ennemi.rayon_patrouille = 0.0
	ennemi.attaques_par_tour = 1
	ennemi.position = _carte.get_node("player").position
	_carte.get_node("Rencontres").add_child(ennemi)
	gestionnaire.lancer_combat([ennemi])
	if gestionnaire.en_combat:
		gestionnaire.combat_termine.connect(_terminer_defi.bind(id, ennemi), CONNECT_ONE_SHOT)
	else:
		ennemi.queue_free()

# ennemi non typé : au moment où combat_termine est émis (après
# l'animation du coup fatal), l'ennemi est déjà libéré — un paramètre
# typé Node ferait échouer la conversion et la quête ne serait jamais validée
func _terminer_defi(victoire: bool, id: String, ennemi = null) -> void:
	if is_instance_valid(ennemi):
		ennemi.queue_free()
	if victoire:
		QuestManager.progresser_action(id, "defi", _scene)
