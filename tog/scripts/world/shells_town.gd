extends "res://scripts/world/zone_isometrique.gd"

const EPIS_DE_BLE := preload("res://assets/world/shells_town/isometrique/epis_de_ble.png")
const ESPACEMENT_BLE := Vector2(46, 52)
const RAYONS_OMBRES := {
	"sapin.png": 44.0,
	"pin_maritime.png": 55.0,
	"pin_parasol.png": 46.0,
	"feuillu_cotier.png": 46.0,
	"arbuste_vert.png": 43.0,
	"arbuste_fleuri.png": 46.0,
}

func _preparer_decors() -> void:
	var decor := $Paysage/DecorShellsTown
	var terrain: Node2D = decor.get_node("Terrain")
	_poser_ombres_vegetation(terrain, decor.get_node("Nature"))
	_planter_ble(terrain)
	super._preparer_decors()

func _poser_ombres_vegetation(terrain: Node2D, nature: Node2D) -> void:
	var degrade := Gradient.new()
	degrade.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	degrade.colors = PackedColorArray([
		Color(0.13, 0.14, 0.09, 0.48), Color(0.13, 0.14, 0.09, 0.29), Color(0.13, 0.14, 0.09, 0.0),
	])
	var texture_ombre := GradientTexture2D.new()
	texture_ombre.gradient = degrade
	texture_ombre.fill = GradientTexture2D.FILL_RADIAL
	texture_ombre.fill_from = Vector2(0.5, 0.5)
	texture_ombre.fill_to = Vector2(1.0, 0.5)
	var contour := PackedVector2Array([Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)])
	var uv := PackedVector2Array([Vector2.ZERO, Vector2(64, 0), Vector2(64, 64), Vector2(0, 64)])
	var couche := Node2D.new()
	couche.name = &"OmbresVegetation"
	couche.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	terrain.add_child(couche)
	# Les ombres suivent le plan du sol, sous les murs et les sprites redressés.
	terrain.move_child(couche, terrain.get_node("Murets").get_index())
	for groupe in [terrain.get_node("Bosquets"), nature]:
		for enfant in groupe.get_children():
			var plante := enfant as Sprite2D
			if plante == null or plante.texture == null:
				continue
			var rayon: float = RAYONS_OMBRES.get(plante.texture.resource_path.get_file(), 0.0)
			if rayon == 0.0:
				continue
			var ombre := Polygon2D.new()
			ombre.name = plante.name
			ombre.polygon = contour
			ombre.uv = uv
			ombre.texture = texture_ombre
			ombre.position = terrain.to_local(plante.global_position)
			ombre.scale = plante.scale * rayon
			couche.add_child(ombre)

func _planter_ble(terrain: Node2D) -> void:
	var plantations := Node2D.new()
	plantations.name = &"Plantations"
	terrain.add_child(plantations)
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 39607
	for champ in terrain.get_node("Surfaces").get_children():
		if not champ.get_meta(&"ble", false):
			continue
		var surface := champ as Polygon2D
		var contour := surface.transform * surface.polygon
		var cadre := Rect2(contour[0], Vector2.ZERO)
		for sommet in contour:
			cadre = cadre.expand(sommet)
		var dimensions := Vector2i((cadre.size / ESPACEMENT_BLE).ceil())
		for rang in dimensions.y:
			for colonne in dimensions.x:
				var centre := cadre.position + (Vector2(colonne, rang) + Vector2(0.5, 0.5)) * ESPACEMENT_BLE
				centre.x += 12.0 * (rang % 2) + hasard.randf_range(-6.0, 6.0)
				centre.y += hasard.randf_range(-5.0, 5.0)
				var marge := Vector2(14.0, 14.0)
				if not Geometry2D.is_point_in_polygon(centre - marge, contour) \
						or not Geometry2D.is_point_in_polygon(centre + marge, contour):
					continue
				var epi := Sprite2D.new()
				epi.texture = EPIS_DE_BLE
				epi.hframes = 2
				epi.vframes = 2
				epi.frame = hasard.randi_range(0, 3)
				epi.flip_h = hasard.randf() < 0.5
				epi.position = centre
				epi.offset.y = -65.0
				epi.scale = Vector2.ONE * hasard.randf_range(0.35, 0.49)
				epi.self_modulate = Color.WHITE.darkened(hasard.randf_range(0.0, 0.12))
				plantations.add_child(epi)
