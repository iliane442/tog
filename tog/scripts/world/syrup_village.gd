extends "res://scripts/world/zone_isometrique.gd"

const CLIC_EXPLORATION := preload("res://scripts/world/clic_exploration.gd")
const SOURCE_ANIMEE := preload("res://assets/shaders/source_syrup_village.gdshader")
const AILES_MOULIN := preload("res://assets/world/syrup_village/moulin_ailes.png")
const DUREE_TOUR_MOULIN := 12.0
const PISTES_NUAGES := [
	["nuage_long", Vector2(32, 132), 7.3, 125.0, 0.79],
	["nuage_rond", Vector2(515, 645), 9.2, 98.0, 0.73],
	["nuage_long", Vector2(932, 43), 6.3, 158.0, 0.70],
	["nuage_rond", Vector2(1358, 580), 8.5, 107.0, 0.68],
]

var _calque_nuages := Node2D.new()
var _calque_ombres := Node2D.new()
var _nuages: Array[Sprite2D] = []
var _ombres_nuages: Array[Sprite2D] = []
var _temps_nuages := 0.0
var _axe_moulin: Node2D

@onready var _terrain := $TerrainZone

func _ready() -> void:
	super._ready()
	$player.sol_depuis_clic = _terrain.position_depuis_clic
	var mini_carte := $CarteFushia/PanneauCarte/Marges/Colonne/Carte
	mini_carte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mini_carte.dimensions_monde = _terrain.FORMAT_PLAN
	mini_carte.position_vers_plan = _terrain.position_sur_carte
	_installer_nuages()

func _position_affichee(point: Vector2) -> Vector2:
	return _terrain.position_affichee(point)

func _placer_acteur(acteur: Node2D) -> void:
	super._placer_acteur(acteur)
	var affichee := _position_affichee(acteur.global_position)
	acteur.set_meta(CLIC_EXPLORATION.DECALAGE, affichee - acteur.global_position)
	var pose := acteur.transform
	pose.origin = (acteur.get_parent() as Node2D).to_local(affichee)
	acteur.force_update_transform()
	RenderingServer.canvas_item_set_transform(acteur.get_canvas_item(), pose)

func _retablir_acteurs() -> void:
	var acteurs := _acteurs.keys()
	super._retablir_acteurs()
	for acteur: Node2D in acteurs:
		if is_instance_valid(acteur):
			acteur.remove_meta(CLIC_EXPLORATION.DECALAGE)
			RenderingServer.canvas_item_set_transform(acteur.get_canvas_item(), acteur.transform)

func _preparer_decors() -> void:
	super._preparer_decors()
	var terrain_decors := $Paysage/DecorsSyrup
	var ombre_contact := _texture_ombre(0.52, 0.29)
	var ombre_portee := _texture_ombre(0.34, 0.20)
	for sprite: Sprite2D in terrain_decors.get_children():
		var pied := sprite.global_position
		var taille: Vector2 = sprite.get_meta(&"emprise_syrup", Vector2.ZERO)
		var plan: Vector2 = _terrain.position_sur_carte(pied)
		if sprite.get_meta(&"sur_eau", false):
			_ajouter_ombre(_position_affichee(pied), Vector2(96, 27), ombre_portee)
			continue
		sprite.global_position = _position_affichee(pied)
		if sprite.name == &"VieuxMoulin":
			_installer_ailes_moulin(sprite)
		if sprite.texture.resource_path.ends_with("/rochers.png"):
			# Enfoncer légèrement la base du rocher dans son point d'appui le plus bas.
			var hauteur: float = _terrain.hauteur(plan)
			for fraction: float in [-0.85, 0.0, 0.85]:
				var contact := plan + Vector2(taille.x * fraction, -taille.y * 0.28)
				hauteur = minf(hauteur, _terrain.hauteur(contact))
			sprite.global_position = _terrain.monde_depuis_plan(plan - Vector2(0, hauteur - 1.4))
		if sprite.name == &"SourceDeLaLisiere" or sprite.name == &"PuitsDuVillage":
			var matiere := ShaderMaterial.new()
			matiere.shader = SOURCE_ANIMEE
			matiere.set_shader_parameter("puits", sprite.name == &"PuitsDuVillage")
			sprite.material = matiere
		var largeur: float = sprite.get_rect().size.x * (PROJECTION * sprite.transform).x.length() / _terrain.ECHELLE
		var centre := plan - Vector2(0, taille.y * 0.27)
		var point_ombre := centre + Vector2(largeur * 0.25, largeur * 0.105)
		_ajouter_ombre(_terrain.monde_depuis_plan(_terrain.projeter(point_ombre)),
			Vector2(largeur * 0.93, maxf(largeur * 0.30, taille.y * 1.1)), ombre_portee)
		_ajouter_ombre(_terrain.monde_depuis_plan(_terrain.projeter(centre)),
			Vector2(taille.x * 2.45, taille.y * 1.42), ombre_contact)
	for point in get_tree().get_nodes_in_group("points_fushia"):
		if point.get_parent() != self:
			continue
		var sprite := point.get_node("Sprite2D") as Sprite2D
		var largeur := sprite.get_rect().size.x * sprite.scale.x
		_ajouter_ombre(_position_affichee(point.global_position) + _redresser * Vector2(5.0, 1.0),
			Vector2(largeur * 0.73, largeur * 0.31) / _terrain.ECHELLE, ombre_contact)

func _installer_ailes_moulin(tour: Sprite2D) -> void:
	_axe_moulin = Node2D.new()
	_axe_moulin.name = &"AxeDesAiles"
	var pivot := tour.get_rect().position + Vector2(105, 58)
	# Le rotor tourne dans le plan incliné de la façade.
	_axe_moulin.transform = Transform2D(Vector2(0.84, 0.18), Vector2.DOWN, pivot)
	tour.add_child(_axe_moulin)
	var ailes := Sprite2D.new()
	ailes.name = &"Ailes"
	ailes.texture = AILES_MOULIN
	ailes.rotation = PI / 4.0
	_axe_moulin.add_child(ailes)
	var rotation := ailes.create_tween().set_loops()
	rotation.tween_property(ailes, "rotation", ailes.rotation + TAU, DUREE_TOUR_MOULIN).from(ailes.rotation)

func _texture_ombre(coeur: float, bord: float) -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.58, 1.0])
	gradient.colors = PackedColorArray([
		Color(0.13, 0.14, 0.09, coeur), Color(0.15, 0.15, 0.12, bord), Color(0.15, 0.15, 0.12, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	return texture

func _ajouter_ombre(point: Vector2, taille: Vector2, texture: Texture2D) -> void:
	var ombre := Sprite2D.new()
	ombre.texture = texture
	ombre.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ombre.z_index = -7
	ombre.transform = _redresser.scaled_local(taille * _terrain.ECHELLE / texture.get_size())
	ombre.position = point
	add_child(ombre)

func _installer_nuages() -> void:
	_calque_nuages.name = &"Nuages"
	_calque_nuages.z_index = 2560
	_calque_nuages.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_calque_nuages)
	_calque_ombres.name = &"OmbresDesNuages"
	_calque_ombres.z_index = -4
	_calque_ombres.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_calque_ombres)
	var ombre := _texture_ombre(0.28, 0.17)
	for piste: Array in PISTES_NUAGES:
		var texture: Texture2D = load(_terrain.RACINE_ASSETS + piste[0] + ".png")
		var largeur: float = piste[3] * _terrain.ECHELLE
		var opacite: float = piste[4]
		var echelle := largeur / texture.get_width()
		_nuages.append(_sprite_nuage(_calque_nuages, texture, Vector2.ONE * echelle, Color(1, 0.99, 0.96, opacite)))
		_ombres_nuages.append(_sprite_nuage(_calque_ombres, ombre,
			Vector2(largeur * 1.3, largeur * 0.53) / ombre.get_size(),
			Color(0.68, 0.78, 0.87, opacite)))
	_actualiser_nuages(0.0)

func _sprite_nuage(calque: Node2D, texture: Texture2D, echelle: Vector2, teinte: Color) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.transform = _redresser.scaled_local(echelle)
	sprite.modulate = teinte
	calque.add_child(sprite)
	return sprite

func _process(delta: float) -> void:
	super._process(delta)
	if _axe_moulin != null:
		var tour := _axe_moulin.get_parent() as Sprite2D
		_axe_moulin.modulate.a = tour.self_modulate.a
	_calque_nuages.visible = _en_exploration
	_calque_ombres.visible = _en_exploration
	if _en_exploration:
		_actualiser_nuages(delta)

func _actualiser_nuages(delta: float) -> void:
	_temps_nuages += delta
	for i in PISTES_NUAGES.size():
		var piste: Array = PISTES_NUAGES[i]
		var depart: Vector2 = piste[1]
		var marge: float = piste[3]
		var x := wrapf(depart.x + _temps_nuages * piste[2], -marge, _terrain.FORMAT_PLAN.x + marge)
		var y := depart.y + sin(_temps_nuages * 0.21 + float(i) * 1.7) * 8.0
		var plan := Vector2(x, y)
		_nuages[i].position = _terrain.monde_depuis_plan(plan)
		_ombres_nuages[i].position = _terrain.monde_depuis_plan(_terrain.projeter(plan + Vector2(65, 36)))
