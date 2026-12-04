extends "res://scripts/map.gd"

const PROJECTION := Transform2D(Vector2(0.78, 0.39), Vector2(-0.78, 0.39), Vector2.ZERO)

@onready var _joueur: Node2D = $player

var _acteurs_statiques: Array[Node2D] = []
var _acteurs: Dictionary[Node2D, Dictionary] = {}
var _toits: Array[Sprite2D] = []
var _en_exploration := false
var _redresser := PROJECTION.affine_inverse()

func _enter_tree() -> void:
	# La caméra de l'arène reste pilotée par le système de combat. En
	# exploration, une seule source doit écrire la transformation du viewport.
	$player/Camera2D.enabled = false
	super._enter_tree()

func _ready() -> void:
	super._ready()
	process_priority = 100
	_preparer_decors()
	for enfant in get_children():
		if enfant == _joueur or (enfant is Node2D and enfant.has_method("repere_minicarte")):
			_acteurs_statiques.append(enfant)
	_actualiser_projection(0.0)

func _process(delta: float) -> void:
	_actualiser_projection(delta)

func _exit_tree() -> void:
	var vue := get_viewport()
	if vue != null and vue.canvas_transform.x.is_equal_approx(PROJECTION.x):
		vue.canvas_transform = Transform2D.IDENTITY

func _actualiser_projection(delta: float) -> void:
	var vue := get_viewport()
	if vue.get_camera_2d() != null:
		if _en_exploration:
			_retablir_acteurs()
			_en_exploration = false
		return
	_en_exploration = true
	var centre := vue.get_visible_rect().get_center()
	var projection := PROJECTION
	projection.origin = centre - PROJECTION * _position_affichee(_joueur.global_position)
	vue.canvas_transform = projection

	for acteur in _acteurs_statiques:
		if is_instance_valid(acteur):
			_placer_acteur(acteur)
	for acteur in $Rencontres.get_children():
		_placer_acteur(acteur)
	var distants := get_node_or_null("JoueursDistants")
	if distants != null:
		for acteur in distants.get_children():
			_placer_acteur(acteur)
	_actualiser_toits(delta)

func _position_affichee(point: Vector2) -> Vector2:
	return point

func _profondeur(point: Vector2) -> int:
	# Les diagonales x + y sont les lignes de même profondeur à l'écran.
	return floori((point.x + point.y) / 8.0)

func _preparer_decors() -> void:
	_redresser_decors($Paysage)

func _redresser_decors(racine: Node) -> void:
	for enfant in racine.get_children():
		var sprite := enfant as Sprite2D
		if sprite == null:
			_redresser_decors(enfant)
			continue
		_redresser_sprite(sprite)
		if sprite.get_meta(&"toit", false):
			_toits.append(sprite)

func _redresser_sprite(sprite: Sprite2D) -> void:
	var pose := _redresser * sprite.transform
	pose.origin = sprite.position
	sprite.transform = pose
	sprite.z_as_relative = false
	sprite.z_index = _profondeur(sprite.global_position)

func _placer_acteur(acteur: Node2D) -> void:
	if not _acteurs.has(acteur):
		var originale := acteur.transform
		var collisions: Dictionary[Node2D, Transform2D] = {}
		for enfant in acteur.get_children():
			if enfant is CollisionShape2D or enfant is Area2D:
				var collider := enfant as Node2D
				collisions[collider] = collider.transform
		_acteurs[acteur] = {
			"pose": originale, "z": acteur.z_index, "relatif": acteur.z_as_relative,
			"collisions": collisions,
		}
		var oublier := _oublier_acteur.bind(acteur)
		if not acteur.tree_exiting.is_connected(oublier):
			acteur.tree_exiting.connect(oublier, CONNECT_ONE_SHOT)
		var pose := _redresser * originale
		pose.origin = acteur.position
		acteur.transform = pose
		acteur.z_as_relative = false
		# La projection concerne le dessin. La forme reste dans le plan de jeu,
		# ainsi que les coordonnées utilisées par la navigation et les sauvegardes.
		var correction := acteur.transform.affine_inverse() * originale
		for enfant in collisions:
			enfant.transform = correction * collisions[enfant]
	acteur.z_index = _profondeur(acteur.global_position) + 1

func _oublier_acteur(acteur: Node2D) -> void:
	_acteurs.erase(acteur)

func _retablir_acteurs() -> void:
	for acteur in _acteurs:
		if not is_instance_valid(acteur):
			continue
		var original: Dictionary = _acteurs[acteur]
		var pose: Transform2D = original["pose"]
		pose.origin = acteur.position
		acteur.transform = pose
		acteur.z_index = original["z"]
		acteur.z_as_relative = original["relatif"]
		var collisions: Dictionary = original["collisions"]
		for enfant in collisions:
			if is_instance_valid(enfant):
				enfant.transform = collisions[enfant]
	_acteurs.clear()

func _actualiser_toits(delta: float) -> void:
	var buste := _position_affichee(_joueur.global_position) + _redresser * Vector2(0.0, -24.0)
	for sprite in _toits:
		var cache := sprite.z_index >= _joueur.z_index and sprite.is_pixel_opaque(sprite.to_local(buste))
		var teinte := sprite.self_modulate
		teinte.a = move_toward(teinte.a, 0.46 if cache else 1.0, delta * 4.0)
		sprite.self_modulate = teinte
