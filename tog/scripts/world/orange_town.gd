extends "res://scripts/world/zone_isometrique.gd"

const NUAGE_LARGE := preload("res://assets/world/orange_town/isometrique/nuage_large.png")
const NUAGE_FIN := preload("res://assets/world/orange_town/isometrique/nuage_fin.png")
const CLIC_EXPLORATION := preload("res://scripts/world/clic_exploration.gd")
const PISTES := [
	[NUAGE_LARGE, Vector2(-125, 108), 7.5, 238.0, 0.79],
	[NUAGE_FIN, Vector2(586, 38), 10.0, 162.0, 0.65],
	[NUAGE_FIN, Vector2(1055, 426), 8.0, 185.0, 0.59],
	[NUAGE_LARGE, Vector2(521, 860), 6.5, 226.0, 0.73],
]

var _couche_nuages := Node2D.new()
var _nuages: Array[Sprite2D] = []
var _ombres: Array[Sprite2D] = []
var _temps_nuages := 0.0

@onready var _terrain := $TerrainZone

func _preparer_decors() -> void:
	super._preparer_decors()
	var degrade := Gradient.new()
	degrade.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	degrade.colors = PackedColorArray([
		Color(0.14, 0.12, 0.075, 0.44), Color(0.16, 0.13, 0.08, 0.30),
		Color(0.16, 0.13, 0.08, 0.0),
	])
	var texture := GradientTexture2D.new()
	texture.gradient = degrade
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	var decor := $Paysage/DecorsOrangeTown
	for sprite: Sprite2D in decor.get_children():
		var largeur := sprite.get_rect().size.x * (PROJECTION * sprite.transform).x.length()
		var pied := sprite.global_position
		sprite.global_position = _position_affichee(pied)
		if sprite.texture.resource_path.ends_with("/roches.png"):
			var plan: Vector2 = _terrain.position_sur_carte(pied)
			var demi_largeur: float = largeur / _terrain.ECHELLE * 0.41
			var cote: float = _terrain.altitude.hauteur(plan)
			for fraction: float in [-1.0, -0.5, 0.5, 1.0]:
				cote = minf(cote, _terrain.altitude.hauteur(plan + Vector2(demi_largeur * fraction, 0)))
			sprite.global_position = _terrain.monde_depuis_plan(plan + Vector2.UP * cote)
		var ombre := Sprite2D.new()
		ombre.texture = texture
		ombre.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		ombre.z_index = -7
		ombre.transform = _redresser.scaled_local(Vector2(largeur * 0.94, largeur * 0.35) / 64.0)
		decor.add_child(ombre)
		ombre.global_position = _position_affichee(pied + _redresser * Vector2(largeur * 0.20, largeur * 0.045))

func _ready() -> void:
	super._ready()
	$player.sol_depuis_clic = _terrain.position_depuis_clic
	var mini_carte := $CarteFushia/PanneauCarte/Marges/Colonne/Carte
	mini_carte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mini_carte.dimensions_monde = _terrain.FORMAT_PLAN
	mini_carte.position_vers_plan = _terrain.position_sur_carte
	_couche_nuages.name = &"Nuages"
	_couche_nuages.z_index = 2560
	_couche_nuages.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_couche_nuages)
	for piste: Array in PISTES:
		var texture: Texture2D = piste[0]
		var echelle: float = piste[3] * _terrain.ECHELLE / texture.get_width()
		var opacite: float = piste[4]
		var ombre := _creer_nuage(texture, Vector2(echelle * 1.1, echelle * 0.88),
			Color(0.13, 0.23, 0.32, opacite * 0.22))
		_ombres.append(ombre)
		_nuages.append(_creer_nuage(texture, Vector2.ONE * echelle, Color(1.0, 0.98, 0.94, opacite)))
	_actualiser_nuages(0.0)

func _position_affichee(point: Vector2) -> Vector2:
	return _terrain.position_affichee(point)

func _placer_acteur(acteur: Node2D) -> void:
	super._placer_acteur(acteur)
	var affichee := _position_affichee(acteur.global_position)
	acteur.set_meta(CLIC_EXPLORATION.DECALAGE, affichee - acteur.global_position)
	var pose := acteur.transform
	pose.origin = (acteur.get_parent() as Node2D).to_local(affichee)
	# Le décalage d'altitude est visuel. Le corps et ses zones restent sur la grille.
	acteur.force_update_transform()
	RenderingServer.canvas_item_set_transform(acteur.get_canvas_item(), pose)

func _retablir_acteurs() -> void:
	var acteurs := _acteurs.keys()
	super._retablir_acteurs()
	for acteur: Node2D in acteurs:
		if is_instance_valid(acteur):
			acteur.remove_meta(CLIC_EXPLORATION.DECALAGE)
			RenderingServer.canvas_item_set_transform(acteur.get_canvas_item(), acteur.transform)

func _process(delta: float) -> void:
	super._process(delta)
	_couche_nuages.visible = _en_exploration
	if _en_exploration:
		_actualiser_nuages(delta)

func _creer_nuage(texture: Texture2D, taille: Vector2, couleur: Color) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.transform = _redresser.scaled_local(taille)
	sprite.modulate = couleur
	_couche_nuages.add_child(sprite)
	return sprite

func _actualiser_nuages(delta: float) -> void:
	_temps_nuages += delta
	for indice in PISTES.size():
		var piste: Array = PISTES[indice]
		var depart: Vector2 = piste[1]
		var largeur: float = piste[3]
		var x := wrapf(depart.x + _temps_nuages * float(piste[2]), -largeur, _terrain.FORMAT_PLAN.x + largeur)
		var y := depart.y + sin(_temps_nuages * 0.25 + float(indice) * 2.0) * 9.0
		_nuages[indice].position = _terrain.monde_depuis_plan(Vector2(x, y))
		_ombres[indice].position = _terrain.monde_depuis_plan(Vector2(x + 76, y + 66))
