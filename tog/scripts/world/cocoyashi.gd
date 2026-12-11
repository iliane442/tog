extends "res://scripts/world/zone_isometrique.gd"

const CLIC_EXPLORATION := preload("res://scripts/world/clic_exploration.gd")

@onready var _terrain := $TerrainZone

func _enter_tree() -> void:
	var arrivee_par_defaut: Vector2 = $player.position
	super._enter_tree()
	var sol: TileMapLayer = $ground
	if sol.get_cell_source_id(sol.local_to_map($player.position)) == -1:
		$player.position = arrivee_par_defaut

func _ready() -> void:
	super._ready()
	$player.sol_depuis_clic = _terrain.position_depuis_clic
	child_entered_tree.connect(_positionner_croix, CONNECT_DEFERRED)
	var mini_carte := $CarteFushia/PanneauCarte/Marges/Colonne/Carte
	mini_carte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mini_carte.dimensions_monde = _terrain.cadre_minicarte().size
	mini_carte.position_vers_plan = _terrain.position_sur_minicarte

func _position_affichee(point: Vector2) -> Vector2:
	return _terrain.position_affichee(point)

func _positionner_croix(noeud: Node) -> void:
	var croix := noeud as Area2D
	if is_instance_valid(croix) and croix.is_in_group("croix_tresor"):
		croix.position = _position_affichee(croix.position)

func _redresser_sprite(sprite: Sprite2D) -> void:
	super._redresser_sprite(sprite)
	sprite.global_position = _position_affichee(sprite.global_position)

func _placer_acteur(acteur: Node2D) -> void:
	super._placer_acteur(acteur)
	var affichee := _position_affichee(acteur.global_position)
	var decalage := affichee - acteur.global_position
	if decalage.is_zero_approx():
		if not acteur.has_meta(CLIC_EXPLORATION.DECALAGE):
			return
		acteur.remove_meta(CLIC_EXPLORATION.DECALAGE)
	else:
		acteur.set_meta(CLIC_EXPLORATION.DECALAGE, decalage)
	var pose := acteur.transform
	pose.origin = (acteur.get_parent() as Node2D).to_local(affichee)
	acteur.force_update_transform()
	RenderingServer.canvas_item_set_transform(acteur.get_canvas_item(), pose)

func _retablir_acteurs() -> void:
	var acteurs := _acteurs.keys()
	super._retablir_acteurs()
	for acteur: Node2D in acteurs:
		if is_instance_valid(acteur) and acteur.has_meta(CLIC_EXPLORATION.DECALAGE):
			acteur.remove_meta(CLIC_EXPLORATION.DECALAGE)
			RenderingServer.canvas_item_set_transform(acteur.get_canvas_item(), acteur.transform)
