@tool
extends "res://scripts/world/terrain_village_fushia.gd"

const BAS := 38
const TERRASSE_BOISEE := 92
const HAUTEUR_CAMP := 152
const CAMP := Rect2i(-1, 10, 9, 9)
const BOIS_DU_MOULIN := Rect2i(1, 18, 16, 12)
const VERGER := Rect2i(14, -2, 9, 9)
const SEUIL_VILLAGE := Rect2i(27, 3, 5, 6)
const CENTRE_ILE := Vector2(2336, 1328)
const RAYON_ILE := Vector2(1930, 928)
const CENTRE_ETANG := Vector2(2688, 1274)
const RAYON_ETANG := Vector2(248, 140)
const ANSE := Vector2(18, 33)
const CRIQUE := Vector2(30, 26)
const EAU_ETANG := preload("res://assets/world/alabasta/terrain/canal.png")
const SHADER_ETANG := preload("res://assets/shaders/eau_fushia.gdshader")
const CHENE := preload("res://assets/world/fushia_village/chene.png")
const VIEUX_CHENE := preload("res://assets/world/kit_cartes/nature/chene_ancien.png")
const TREMBLE := preload("res://assets/world/fushia_aventure/tremble.png")
const RONCIER := preload("res://assets/world/kit_cartes/nature/roncier.png")
const SOUCHE := preload("res://assets/world/fushia_aventure/souche.png")
const ROCHERS := preload("res://assets/world/kit_cartes/nature/rochers_moussus.png")
const FLEURS := preload("res://assets/world/skypiea/ville/fleurs.png")

const SENTIERS := [
	[Vector2(29, 5), Vector2(25, 7), Vector2(22, 12), Vector2(21, 17), Vector2(18, 20)],
	[Vector2(18, 20), Vector2(18, 22), Vector2(15, 22), Vector2(11, 24), Vector2(8, 24),
		Vector2(5, 22), Vector2(5, 16), Vector2(4, 13)],
	[Vector2(22, 12), Vector2(22, 10), Vector2(19, 8), Vector2(15, 8), Vector2(12, 10),
		Vector2(11, 14), Vector2(13, 16), Vector2(15, 17), Vector2(18, 20)],
	[Vector2(22, 10), Vector2(20, 9), Vector2(20, 4), Vector2(18, 2), Vector2(17, 0)],
	[Vector2(15, 8), Vector2(12, 7), Vector2(9, 6), Vector2(7, 4)],
	[Vector2(18, 22), Vector2(18, 27), Vector2(18, 33)],
	[Vector2(21, 17), Vector2(25, 20), Vector2(30, 26)],
]

var _rive_etang := PackedVector2Array()
var _revetements: Dictionary[int, Array] = {}
var _frondaisons: Array[Sprite2D] = []
var _joueur: Node2D

func _init() -> void:
	origine = Vector2(2368, 384)
	taille_monde = Vector2(4672, 2560)
	escaliers = [
		[Vector2(5, 16), HAUTEUR_CAMP, Vector2(5, 22), TERRASSE_BOISEE, 1.36],
		[Vector2(15, 22), TERRASSE_BOISEE, Vector2(19, 22), BAS, 1.35],
		[Vector2(20, 5), TERRASSE_BOISEE, Vector2(20, 10), BAS, 1.28],
	]
	ponts = []
	quais = []
	for indice in 40:
		var angle := TAU * indice / 40.0
		var irregularite := 1.0 + 0.075 * sin(angle * 3.0) + 0.046 * cos(angle * 5.0)
		_rive_etang.append(CENTRE_ETANG + Vector2.from_angle(angle) * RAYON_ETANG * irregularite)

func _ready() -> void:
	super._ready()
	_joueur = get_parent().get_node_or_null("player")
	set_process(not Engine.is_editor_hint() and _joueur != null)

func _process(delta: float) -> void:
	var pied := _joueur.global_position
	var buste := pied - Vector2(0, 40)
	for arbre in _frondaisons:
		var teinte := arbre.self_modulate
		var masque := arbre.global_position.y > pied.y and arbre.is_pixel_opaque(arbre.to_local(buste))
		teinte.a = move_toward(teinte.a, 0.42 if masque else 1.0, delta * 6.0)
		if not is_equal_approx(arbre.self_modulate.a, teinte.a):
			arbre.self_modulate = teinte

func _preparer_dalles() -> void:
	if not _carreaux.is_empty():
		return
	for u in range(-10, 48):
		for v in range(-10, 48):
			var cellule := Vector2i(u, v)
			var point := _projeter(Vector2(cellule), BAS)
			var distance := ((point - CENTRE_ILE) / RAYON_ILE).length()
			var bord := 1.0 + 0.035 * sin(u * 0.81 + v * 0.24) + 0.032 * cos(v * 0.91 - u * 0.24)
			if distance <= bord:
				_carreaux_ajouter(cellule)
	_ordre = _carreaux.keys()
	_ordre.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.x < b.x if a.x + a.y == b.x + b.y else a.x + a.y < b.x + b.y)
	_preparer_revetements()

func _carreaux_ajouter(cellule: Vector2i) -> void:
	var niveau := BAS
	if _sur_terrasse(CAMP, cellule):
		niveau = HAUTEUR_CAMP
	elif _sur_terrasse(BOIS_DU_MOULIN, cellule) or _sur_terrasse(VERGER, cellule):
		niveau = TERRASSE_BOISEE

	var point := Vector2(cellule)
	var surface := Surface.HERBE
	if SEUIL_VILLAGE.has_point(cellule):
		surface = Surface.PAVE
	elif point.distance_to(ANSE) < 3.6 or point.distance_to(CRIQUE) < 3.5:
		surface = Surface.PLAGE
	elif _distance_piste(point) < 1.12 or CAMP.grow(-1).has_point(cellule):
		surface = Surface.SENTIER
	_carreaux[cellule] = Vector3i(niveau, surface, Relief.VILLE if surface == Surface.PAVE else Relief.SOL)

func _distance_piste(point: Vector2) -> float:
	var distance := INF
	for sentier in SENTIERS:
		for indice in range(1, sentier.size()):
			var proche := Geometry2D.get_closest_point_to_segment(point, sentier[indice - 1], sentier[indice])
			distance = minf(distance, point.distance_to(proche))
	return distance

func _preparer_revetements() -> void:
	for niveau in [BAS, TERRASSE_BOISEE, HAUTEUR_CAMP]:
		_revetements[niveau] = []
		for indice in SENTIERS.size():
			var sentier: Array = SENTIERS[indice]
			var courbe := Curve2D.new()
			courbe.bake_interval = 20.0
			for i in sentier.size():
				var debut: Vector2 = sentier[maxi(i - 1, 0)]
				var fin: Vector2 = sentier[mini(i + 1, sentier.size() - 1)]
				var tangente := (_projeter(fin, niveau) - _projeter(debut, niveau)) * 0.18
				courbe.add_point(_projeter(sentier[i], niveau), -tangente, tangente)
			var largeur := 68.0 if indice < 2 else 53.0
			for trace in Geometry2D.offset_polyline(courbe.get_baked_points(), largeur,
					Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
				_ajouter_revetement(niveau, Surface.SENTIER, trace)
	_ajouter_clairiere(Vector2(3.9, 14), HAUTEUR_CAMP, Vector2(310, 142), Surface.SENTIER)
	_ajouter_clairiere(ANSE, BAS, Vector2(265, 150), Surface.PLAGE)
	_ajouter_clairiere(CRIQUE, BAS, Vector2(246, 145), Surface.PLAGE)

func _ajouter_clairiere(centre: Vector2, niveau: int, rayon: Vector2, surface: Surface) -> void:
	var contour := PackedVector2Array()
	var position_clairiere := _projeter(centre, niveau)
	for indice in 28:
		var angle := TAU * indice / 28.0
		var irregularite := 1.0 + 0.065 * sin(angle * 3.0) + 0.09 * cos(angle * 5.0)
		contour.append(position_clairiere + Vector2.from_angle(angle) * rayon * irregularite)
	_ajouter_revetement(niveau, surface, contour)

func _ajouter_revetement(niveau: int, surface: Surface, contour: PackedVector2Array) -> void:
	_revetements[niveau].append([_cadre_du_contour(contour), surface, contour])

func _cadre_du_contour(contour: PackedVector2Array) -> Rect2:
	var cadre := Rect2(contour[0], Vector2.ZERO)
	for point in contour:
		cadre = cadre.expand(point)
	return cadre

func _dessiner_dalle(cellule: Vector2i, dalle: Vector3i, contour: PackedVector2Array) -> void:
	if dalle.y == Surface.PAVE:
		super._dessiner_dalle(cellule, dalle, contour)
		return
	super._dessiner_dalle(cellule, Vector3i(dalle.x, Surface.HERBE, dalle.z), contour)
	var cadre := _cadre_du_contour(contour)
	for revetement in _revetements[dalle.x]:
		if not cadre.intersects(revetement[0]):
			continue
		for morceau in Geometry2D.intersect_polygons(contour, revetement[2]):
			if not Geometry2D.triangulate_polygon(morceau).is_empty():
				super._dessiner_dalle(cellule, Vector3i(dalle.x, revetement[1], dalle.z), morceau)

func _peindre_fond_carte(_carte: Image) -> void:
	pass

func _peindre_eau_carte(carte: Image) -> void:
	_peindre_carte(carte, _rive_etang, COULEUR_CANAL)

func _ecume_standard(_cellule: Vector2i) -> bool:
	return false

func _draw() -> void:
	for cellule in _ordre:
		var dalle := _carreaux[cellule]
		for cote in [1, 2]:
			_dessiner_rebord(cellule, dalle, cote)
		_dessiner_dalle(cellule, dalle, _contour_surface(cellule, dalle, PackedVector2Array()))
	for escalier in escaliers:
		_dessiner_escalier(escalier)
	var contour := _rive_etang.duplicate()
	contour.append(_rive_etang[0])
	draw_polyline(contour, Color("#6a704b"), 28.0)
	draw_polyline(contour, Color("#b3a477"), 14.0)
	draw_polyline(contour, Color("#639e81"), 6.0)

func _planter_lisiere() -> void:
	var eau := Polygon2D.new()
	eau.name = "EtangDesRoseaux"
	eau.polygon = _rive_etang
	eau.uv = _rive_etang
	eau.texture = EAU_ETANG
	eau.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var matiere := ShaderMaterial.new()
	matiere.shader = SHADER_ETANG
	matiere.set_shader_parameter("teinte", Color("#a3c7b2"))
	eau.material = matiere
	add_child(eau)
	var roseaux := Node2D.new()
	roseaux.name = "Roseaux"
	roseaux.draw.connect(_dessiner_roseaux.bind(roseaux))
	add_child(roseaux)

func _dessiner_roseaux(calque: Node2D) -> void:
	for indice in [2, 6, 12, 14, 19, 25, 30, 34, 38]:
		var rive := _rive_etang[indice].lerp(CENTRE_ETANG, 0.045)
		for brin in range(-2, 3):
			var pied := rive + Vector2(brin * 6, absi(brin) * 2)
			var haut := pied + Vector2(brin * 5, -24 - (indice + brin * brin) % 17)
			var teinte := Color("#506338").lerp(Color("#9aa84f"), posmod(indice + brin, 5) / 4.0)
			calque.draw_colored_polygon(PackedVector2Array([
				pied - Vector2(3, 0), pied + Vector2(3, 0), haut, pied.lerp(haut, 0.55) - Vector2(3, 0),
			]), teinte)
			if brin % 2 == 0:
				calque.draw_line(haut, haut + Vector2(0, -11), Color("#986035"), 5.0)

func preparer(sol: TileMapLayer, falaises: TileMapLayer, paysage: Node2D) -> void:
	_preparer_dalles()
	_planter_le_bois(paysage)
	super.preparer(sol, falaises, paysage)

func _planter_le_bois(paysage: Node2D) -> void:
	var points_reserves := PackedVector2Array()
	for racine in [get_parent(), get_parent().get_node("Rencontres"), paysage]:
		for noeud in racine.get_children():
			if noeud is Node2D and noeud.position != Vector2.ZERO:
				points_reserves.append(noeud.position)

	var arbres := PackedVector2Array()
	for cellule in _ordre:
		var dalle := _carreaux[cellule]
		if dalle.y != Surface.HERBE or CAMP.has_point(cellule) or VERGER.grow(1).has_point(cellule):
			continue
		var graine := posmod(hash(cellule), 1009)
		var decalage := Vector2(graine % 19 - 9, graine % 11 - 5)
		var point := _projeter(Vector2(cellule), dalle.x) + decalage
		var distance_etang := ((point - CENTRE_ETANG) / RAYON_ETANG).length()
		if distance_etang < 1.13 or _trop_proche(point, points_reserves, 104.0):
			continue
		var lisiere := _distance_piste(Vector2(cellule))
		var place_pour_un_arbre := lisiere > 1.9 and distance_etang > 1.36 and not _trop_proche(point, arbres, 148.0)
		if place_pour_un_arbre and graine % 3 == 0:
			var texture := CHENE
			var taille := 0.58 + (graine % 8) * 0.029
			if graine % 5 == 0:
				texture = VIEUX_CHENE
				taille *= 1.58
			elif graine % 7 == 0:
				texture = TREMBLE
			var arbre := _placer_sprite(paysage, texture, point, taille, graine)
			arbre.set_meta("emprise", Vector2(20, 16))
			arbre.modulate = Color("#d5e0bb").lerp(Color.WHITE, (graine % 13) / 12.0)
			_frondaisons.append(arbre)
			arbres.append(point)
		elif lisiere > 1.40 and graine % 4 == 1:
			var texture: Texture2D = [RONCIER, FLEURS, SOUCHE, ROCHERS][graine % 7 % 4]
			var decor := _placer_sprite(paysage, texture, point, 0.57 + (graine % 7) * 0.043, graine)
			if texture == ROCHERS:
				decor.set_meta("emprise", Vector2(18, 14))

func _trop_proche(point: Vector2, candidats: PackedVector2Array, rayon: float) -> bool:
	var rayon_carre := rayon * rayon
	for candidat in candidats:
		if point.distance_squared_to(candidat) < rayon_carre:
			return true
	return false

func _placer_sprite(paysage: Node2D, texture: Texture2D, point: Vector2, taille: float, graine: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.position = point
	sprite.offset.y = -texture.get_height() * 0.46
	sprite.scale = Vector2.ONE * taille
	sprite.flip_h = graine % 2 == 0
	paysage.add_child(sprite)
	return sprite
