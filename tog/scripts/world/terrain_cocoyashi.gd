extends "res://scripts/world/terrain_zone.gd"

const TAILLE := Vector2i(104, 60)
const CADRE := Rect2i(Vector2i.ZERO, TAILLE)
const POINTS_PAR_CASE := 4
const DISTANCE_LARGE := 22.0
const DIAGONALE := 1.414214
const FORMAT_PLAN := Vector2(TAILLE.x + TAILLE.y, (TAILLE.x + TAILLE.y) * 0.5)
const ECHELLE_APERCU := 4
const CADRE_PARC := Rect2(83, 22, 78, 42)
const CENTRE_BASSIN := Vector2(63.9, 17.4)
const RAYON_BASSIN := Vector2(9.3, 5.35)
const MER := preload("res://assets/world/syrup_village/tuiles/mer.png")
const MASQUE_EAU := preload("res://assets/world/cocoyashi/tuiles/masque_eau.png")
const EAU := preload("res://assets/shaders/eau_cocoyashi.gdshader")
const CONTOUR_PARC := [
	Vector2(88, 33.5), Vector2(94, 31), Vector2(104, 31),
	Vector2(112, 28), Vector2(118, 28.5), Vector2(125.5, 32),
	Vector2(129.94, 35.42), Vector2(136.6, 38.85), Vector2(143, 42.18),
	Vector2(149.1, 45.55), Vector2(154.25, 48.15), Vector2(151.45, 51.08),
	Vector2(145.55, 55.16), Vector2(139.28, 57.3), Vector2(133.4, 56.1),
	Vector2(128.45, 52.5), Vector2(125.1, 49.9), Vector2(123, 50.2),
	Vector2(117.4, 53.35), Vector2(111.5, 52.65), Vector2(106, 48.5),
	Vector2(101.5, 45), Vector2(96, 40.5), Vector2(92, 38.2),
]

@export var dans_le_parc := false
@onready var _terrasses := $PlanDeSol/Terrasses

func dimensions_monde() -> Vector2:
	return position + Vector2(TAILLE * TAILLE_CASE)

func cadre_minicarte() -> Rect2:
	return CADRE_PARC if dans_le_parc else Rect2(Vector2.ZERO, FORMAT_PLAN)

func position_sur_minicarte(monde: Vector2) -> Vector2:
	return _sur_plan((monde - global_position) / TAILLE_CASE) - cadre_minicarte().position

func position_affichee(monde: Vector2) -> Vector2:
	var hauteur: float = _terrasses.hauteur((monde - global_position) / TAILLE_CASE)
	return monde - Vector2.ONE * hauteur

func position_depuis_clic(affichee: Vector2) -> Vector2:
	var cellule: Vector2 = _terrasses.cellule_depuis_clic((affichee - global_position) / TAILLE_CASE)
	return global_position + cellule * TAILLE_CASE

func _sur_plan(cellule: Vector2) -> Vector2:
	return Vector2(TAILLE.y + cellule.x - cellule.y, (cellule.x + cellule.y) * 0.5)

func preparer(sol: TileMapLayer, falaises: TileMapLayer, paysage: Node2D) -> void:
	var surface: TileMapLayer = $PlanDeSol/Sol
	var terrasses := $PlanDeSol/Terrasses
	# La nouvelle île est placée au-delà des coordonnées de l'ancienne carte.
	# Le contrôle de reprise de position renvoie ces sauvegardes vers le quai.
	var origine := Vector2i(position / TAILLE_CASE)
	var occupations: Dictionary[Vector2i, bool] = {}
	for cadre in emprises_decors:
		_occuper(occupations, cadre)
	for decor in paysage.get_node("DecorsCocoyashi").get_children():
		var sprite := decor as Sprite2D
		if sprite == null:
			continue
		var emprise: Rect2 = sprite.get_meta(&"emprise", Rect2())
		if not emprise.has_area():
			continue
		# L'emprise se déplace avec le pied du sprite, dans le plan de jeu.
		emprise.position += sprite.position - position
		var debut := Vector2i((emprise.position / TAILLE_CASE - Vector2(0.5, 0.5)).ceil())
		var fin := Vector2i((emprise.end / TAILLE_CASE - Vector2(0.5, 0.5)).ceil())
		_occuper(occupations, Rect2i(debut, fin - debut))
	sol.clear()
	falaises.clear()
	var miniature := Image.create_empty(int(FORMAT_PLAN.x) * ECHELLE_APERCU,
		int(FORMAT_PLAN.y) * ECHELLE_APERCU, false, Image.FORMAT_RGB8)
	miniature.fill(Color("#13687f"))
	var enceinte := PackedVector2Array(CONTOUR_PARC)
	for couche: TileMapLayer in [surface, $PlanDeSol/Pontons]:
		for cellule in couche.get_used_cells():
			if not CADRE.has_point(cellule):
				continue
			var donnees := couche.get_cell_tile_data(cellule)
			var au_parc := Geometry2D.is_point_in_polygon(_sur_plan(Vector2(cellule) + Vector2(0.5, 0.5)), enceinte)
			var muret: bool = terrasses.est_muret(cellule)
			var libre := not muret and not occupations.has(cellule)
			if donnees.get_custom_data("praticable") and au_parc == dans_le_parc and libre:
				sol.set_cell(origine + cellule, 0, Vector2i.ZERO)
			var teinte: Color = Color("#ae9d7f") if muret else donnees.get_custom_data("teinte_minicarte")
			_colorer_case(miniature, cellule, teinte)
	var depart := sol.local_to_map(get_parent().get_node("player").position)
	_retirer_les_cases_isolees(sol, depart)
	# Une bordure suffit pour les corps physiques. La navigation utilise le sol.
	for cellule in sol.get_used_cells():
		for y in range(-1, 2):
			for x in range(-1, 2):
				var voisine := cellule + Vector2i(x, y)
				if sol.get_cell_source_id(voisine) == -1:
					falaises.set_cell(voisine, 0, Vector2i.ZERO)
	var cadre := cadre_minicarte()
	apercu = ImageTexture.create_from_image(miniature.get_region(
		Rect2i(cadre.position * ECHELLE_APERCU, cadre.size * ECHELLE_APERCU)))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Le profil déborde du dernier losange. La mer ouverte en lit aussi les bords.
	var cadre_mer := surface.get_used_rect().grow(7)
	var profil := _profil_profondeur(surface, cadre_mer)
	var domaine := Rect2(position + Vector2(cadre_mer.position * TAILLE_CASE),
		Vector2(cadre_mer.size * TAILLE_CASE))
	material = _materiau_eau(true, profil, domaine)
	surface.material = _materiau_eau(false, profil, domaine)

func _materiau_eau(fond: bool, profil: Texture2D, domaine: Rect2) -> ShaderMaterial:
	var eau := ShaderMaterial.new()
	eau.shader = EAU
	eau.set_shader_parameter("texture_mer", MER)
	eau.set_shader_parameter("masque_eau", MASQUE_EAU)
	eau.set_shader_parameter("profil_marin", profil)
	eau.set_shader_parameter("origine_profondeur", domaine.position)
	eau.set_shader_parameter("taille_profondeur", domaine.size)
	eau.set_shader_parameter("centre_bassin", global_position + CENTRE_BASSIN * TAILLE_CASE)
	eau.set_shader_parameter("rayon_bassin", RAYON_BASSIN * TAILLE_CASE)
	eau.set_shader_parameter("fond_marin", fond)
	return eau

func _profil_profondeur(surface: TileMapLayer, cadre_mer: Rect2i) -> ImageTexture:
	var taille := cadre_mer.size * POINTS_PAR_CASE
	var atlas := surface.tile_set.get_source(0) as TileSetAtlasSource
	var masque := MASQUE_EAU.get_image()
	var distances := PackedFloat32Array()
	distances.resize(taille.x * taille.y)
	distances.fill(DISTANCE_LARGE)
	for cellule in surface.get_used_cells():
		var coord := surface.get_cell_atlas_coords(cellule)
		var region := atlas.get_tile_texture_region(coord)
		var origine := (cellule - cadre_mer.position) * POINTS_PAR_CASE
		for y in POINTS_PAR_CASE:
			for x in POINTS_PAR_CASE:
				var uv := (Vector2(x, y) + Vector2(0.5, 0.5)) / float(POINTS_PAR_CASE)
				var losange := Vector2(0.5 + (uv.x - uv.y) * 0.5, (uv.x + uv.y) * 0.5)
				if masque.get_pixelv(region.position + Vector2i(losange * Vector2(region.size))).r < 0.5:
					distances[(origine.y + y) * taille.x + origine.x + x] = 0.0
	# Deux balayages mesurent la distance au sol sec dans le plan de jeu,
	# y compris de part et d'autre des limites du TileMap.
	for pas: int in [1, -1]:
		var debut := Vector2i.ONE if pas == 1 else taille - Vector2i(2, 2)
		var fin := taille - Vector2i.ONE if pas == 1 else Vector2i.ZERO
		for y in range(debut.y, fin.y, pas):
			for x in range(debut.x, fin.x, pas):
				var i := y * taille.x + x
				var ligne := i - taille.x * pas
				var voisine := minf(distances[i - pas], distances[ligne]) + 1.0
				var diagonale := minf(distances[ligne - 1], distances[ligne + 1]) + DIAGONALE
				distances[i] = minf(distances[i], minf(voisine, diagonale))
	var pixels := PackedByteArray()
	pixels.resize(distances.size())
	for i in distances.size():
		pixels[i] = roundi(distances[i] / DISTANCE_LARGE * 255.0)
	return ImageTexture.create_from_image(Image.create_from_data(
		taille.x, taille.y, false, Image.FORMAT_R8, pixels))

func _occuper(occupations: Dictionary[Vector2i, bool], cadre: Rect2i) -> void:
	for y in range(cadre.position.y, cadre.end.y):
		for x in range(cadre.position.x, cadre.end.x):
			occupations[Vector2i(x, y)] = true

func _retirer_les_cases_isolees(sol: TileMapLayer, depart: Vector2i) -> void:
	if sol.get_cell_source_id(depart) == -1:
		return
	var accessibles: Dictionary[Vector2i, bool] = {depart: true}
	var file: Array[Vector2i] = [depart]
	var indice := 0
	while indice < file.size():
		var cellule := file[indice]
		indice += 1
		for direction: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			var voisine := cellule + direction
			if not accessibles.has(voisine) and sol.get_cell_source_id(voisine) != -1:
				accessibles[voisine] = true
				file.append(voisine)
	for cellule in sol.get_used_cells():
		if not accessibles.has(cellule):
			sol.erase_cell(cellule)

func _colorer_case(image: Image, cellule: Vector2i, teinte: Color) -> void:
	var centre := Vector2i(TAILLE.y + cellule.x - cellule.y, 0) * ECHELLE_APERCU
	centre.y = (cellule.x + cellule.y + 1) * (ECHELLE_APERCU / 2)
	for y in range(-2, 2):
		var rayon := 3 - absi(y * 2 + 1)
		for x in range(-rayon - 1, rayon + 1):
			image.set_pixel(centre.x + x, centre.y + y, teinte)

func _draw() -> void:
	draw_rect(Rect2(-4096, -4096, 13824, 12032), Color("#13687f"))
