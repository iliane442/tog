extends "res://scripts/world/terrain_zone.gd"

const PROJECTION := preload("res://scripts/world/zone_isometrique.gd").PROJECTION
const FORMAT_PLAN := Vector2(1440, 750)
const CENTRE_PLAN := Vector2(720, 375)
const CENTRE_MONDE := Vector2(5100, 5100)
const ECHELLE := 2.65
const HAUTEUR_MAX := 79.0
const RACINE_ASSETS := "res://assets/world/syrup_village/"

const ILE := [
	Vector2(58, 445), Vector2(81, 394), Vector2(136, 347), Vector2(157, 288),
	Vector2(221, 241), Vector2(282, 225), Vector2(342, 252), Vector2(407, 235),
	Vector2(473, 201), Vector2(566, 179), Vector2(654, 183), Vector2(726, 211),
	Vector2(793, 195), Vector2(843, 164), Vector2(932, 141), Vector2(1026, 116),
	Vector2(1119, 89), Vector2(1196, 88), Vector2(1270, 113), Vector2(1333, 153),
	Vector2(1360, 205), Vector2(1358, 262), Vector2(1339, 313), Vector2(1355, 365),
	Vector2(1328, 427), Vector2(1310, 481), Vector2(1274, 524), Vector2(1214, 553),
	Vector2(1164, 548), Vector2(1127, 516), Vector2(1089, 487), Vector2(1045, 469),
	Vector2(988, 464), Vector2(936, 461), Vector2(879, 471), Vector2(822, 486),
	Vector2(764, 515), Vector2(709, 542), Vector2(651, 556), Vector2(597, 561),
	Vector2(546, 580), Vector2(484, 609), Vector2(423, 603), Vector2(369, 612),
	Vector2(307, 582), Vector2(251, 592), Vector2(193, 583), Vector2(139, 563),
	Vector2(87, 523), Vector2(65, 484),
]
const PONTON := [Vector2(256, 545), Vector2(325, 580), Vector2(234, 625), Vector2(165, 590)]
const PLACE := [
	Vector2(302, 470), Vector2(347, 432), Vector2(382, 402), Vector2(418, 366),
	Vector2(464, 345), Vector2(542, 343), Vector2(603, 345), Vector2(666, 361),
	Vector2(735, 386), Vector2(775, 420), Vector2(748, 460), Vector2(704, 486),
	Vector2(648, 504), Vector2(596, 520), Vector2(521, 525), Vector2(478, 508),
	Vector2(428, 512), Vector2(386, 521), Vector2(345, 548), Vector2(297, 569),
	Vector2(253, 551), Vector2(265, 513),
]
const PLAGE := [
	Vector2(587, 524), Vector2(644, 525), Vector2(700, 511), Vector2(753, 483),
	Vector2(811, 462), Vector2(864, 448), Vector2(921, 445), Vector2(978, 448),
	Vector2(1038, 457), Vector2(1072, 477), Vector2(1011, 504), Vector2(866, 514),
	Vector2(760, 560), Vector2(629, 590), Vector2(577, 565),
]
const CHEMINS := [
	[18.5, [Vector2(725, 423), Vector2(784, 418), Vector2(848, 397), Vector2(920, 371),
		Vector2(955, 349), Vector2(930, 326), Vector2(904, 303), Vector2(929, 280),
		Vector2(984, 270), Vector2(1040, 262), Vector2(1096, 243), Vector2(1118, 224),
		Vector2(1100, 204), Vector2(1134, 190)]],
	[14.0, [Vector2(425, 431), Vector2(372, 410), Vector2(327, 378), Vector2(278, 377),
		Vector2(239, 387), Vector2(207, 406), Vector2(179, 405)]],
	[12.0, [Vector2(890, 383), Vector2(947, 412), Vector2(1016, 422), Vector2(1082, 409),
		Vector2(1131, 421)]],
	[12.0, [Vector2(659, 476), Vector2(705, 491), Vector2(754, 497)]],
	[12.0, [Vector2(540, 374), Vector2(559, 322), Vector2(606, 286), Vector2(652, 260),
		Vector2(722, 262), Vector2(778, 277), Vector2(827, 292), Vector2(905, 302)]],
]
const MURETS := [
	[Vector2(146, 461), Vector2(181, 478), Vector2(221, 498), Vector2(250, 504), Vector2(279, 489), Vector2(312, 473)],
	[Vector2(372, 515), Vector2(402, 530), Vector2(428, 543)],
	[Vector2(1004, 195), Vector2(1038, 212), Vector2(1072, 229)],
	[Vector2(1183, 203), Vector2(1218, 219), Vector2(1253, 202), Vector2(1284, 186)],
]

# Les positions indiquent le point d'appui visible. L'emprise remonte à partir de ce point.
# Nom, texture, pied, largeur à l'écran du plan, demi-largeur et profondeur au sol.
const DECORS := [
	[&"ManoirDeKaya", "manoir", Vector2(1150, 175), 199.0, Vector2(79, 55)],
	[&"VieuxMoulin", "moulin_tour", Vector2(245, 372), 86.0, Vector2(21, 17)],
	[&"ChantierDeMerry", "chantier", Vector2(308, 526), 94.0, Vector2(35, 29)],
	[&"TaverneDuVillage", "maison_ardoise", Vector2(409, 420), 89.0, Vector2(33, 37)],
	[&"MaisonDeLaPlace", "maison_terre", Vector2(481, 376), 76.0, Vector2(26, 27)],
	[&"PensionDeLaPlace", "maison_ardoise", Vector2(611, 369), 86.0, Vector2(31, 32)],
	[&"MaisonDeLaCrete", "maison_terre", Vector2(710, 398), 71.0, Vector2(25, 28)],
	[&"MaisonDeLaBerge", "maison_terre", Vector2(482, 527), 67.0, Vector2(25, 28)],
	[&"CabaneDePeche", "maison_terre", Vector2(583, 517), 63.0, Vector2(23, 24)],
	[&"PuitsDuVillage", "puits", Vector2(573, 441), 35.0, Vector2(13, 12)],
	[&"SourceDeLaLisiere", "source", Vector2(1176, 415), 97.0, Vector2(40, 35)],
	[&"Pommier01", "pommier", Vector2(156, 365), 53.0, Vector2(6, 6)],
	[&"Pommier02", "pommier", Vector2(193, 333), 58.0, Vector2(6, 7)],
	[&"Pommier03", "pommier", Vector2(218, 312), 48.0, Vector2(6, 6)],
	[&"Pommier04", "pommier", Vector2(279, 314), 57.0, Vector2(7, 7)],
	[&"Pommier05", "pommier", Vector2(313, 353), 50.0, Vector2(6, 7)],
	[&"Pommier06", "pommier", Vector2(336, 412), 53.0, Vector2(6, 7)],
	[&"Pommier07", "pommier", Vector2(228, 434), 61.0, Vector2(6, 7)],
	[&"Pommier08", "pommier", Vector2(192, 465), 49.0, Vector2(6, 6)],
	[&"Pommier09", "pommier", Vector2(270, 411), 45.0, Vector2(6, 6)],
	[&"CheneOuest", "chene", Vector2(118, 451), 65.0, Vector2(8, 8)],
	[&"CheneNordOuest", "chene", Vector2(386, 306), 79.0, Vector2(8, 9)],
	[&"CheneDesCretes", "chene", Vector2(520, 269), 76.0, Vector2(8, 9)],
	[&"CheneDesCretes02", "chene", Vector2(674, 224), 65.0, Vector2(7, 8)],
	[&"CheneDesCretes03", "chene", Vector2(816, 243), 70.0, Vector2(8, 8)],
	[&"CheneDesCretes04", "chene", Vector2(870, 324), 70.0, Vector2(8, 8)],
	[&"CheneDesCretes05", "chene", Vector2(1012, 322), 78.0, Vector2(8, 8)],
	[&"CheneLisiere01", "chene", Vector2(1075, 366), 70.0, Vector2(8, 8)],
	[&"CheneLisiere02", "chene", Vector2(1129, 346), 91.0, Vector2(10, 9)],
	[&"CheneLisiere03", "chene", Vector2(1176, 357), 83.0, Vector2(8, 8)],
	[&"CheneLisiere04", "chene", Vector2(1268, 353), 87.0, Vector2(9, 9)],
	[&"CheneLisiere05", "chene", Vector2(1283, 409), 73.0, Vector2(7, 8)],
	[&"CheneLisiere06", "chene", Vector2(1253, 460), 70.0, Vector2(7, 8)],
	[&"CheneLisiere07", "chene", Vector2(1174, 475), 69.0, Vector2(7, 8)],
	[&"CheneLisiere08", "chene", Vector2(1289, 291), 72.0, Vector2(8, 9)],
	[&"CheneManoir01", "chene", Vector2(1038, 171), 61.0, Vector2(7, 8)],
	[&"CheneManoir02", "chene", Vector2(1254, 176), 72.0, Vector2(8, 9)],
	[&"CheneManoir03", "chene", Vector2(1214, 230), 56.0, Vector2(7, 7)],
	[&"PommierDuJardin", "pommier", Vector2(1060, 205), 51.0, Vector2(6, 7)],
	[&"RochersOuest", "rochers", Vector2(119, 485), 36.0, Vector2(13, 12)],
	[&"RochersDuVerger", "rochers", Vector2(306, 288), 40.0, Vector2(15, 13)],
	[&"RochersDesCretes", "rochers", Vector2(597, 228), 48.0, Vector2(16, 13)],
	[&"RochersDesCretes02", "rochers", Vector2(756, 239), 36.0, Vector2(12, 12)],
	[&"RochersDeLaBaie", "rochers", Vector2(971, 451), 34.0, Vector2(12, 10)],
	[&"RochersDeLaPointe", "rochers", Vector2(1216, 510), 39.0, Vector2(14, 11)],
	[&"RochersDeLaLisiere", "rochers", Vector2(1227, 389), 37.0, Vector2(14, 12)],
	[&"CagetteDuVerger", "cagette", Vector2(263, 390), 18.0, Vector2(6, 6)],
	[&"CagetteDuChantier", "cagette", Vector2(344, 532), 19.0, Vector2(7, 6)],
	[&"LanterneDuQuai", "lanterne", Vector2(194, 580), 12.0, Vector2(3, 3)],
	[&"LanterneDuPort", "lanterne", Vector2(299, 582), 12.0, Vector2(3, 3)],
	[&"MassifDeLaPente", "buisson", Vector2(1045, 283), 34.0, Vector2(11, 6)],
	[&"MassifDuManoir", "buisson", Vector2(1197, 191), 33.0, Vector2(11, 6)],
	[&"MassifDuManoirEst", "buisson", Vector2(1241, 202), 28.0, Vector2(9, 6)],
	[&"MassifDeLaCrete01", "buisson", Vector2(388, 271), 32.0, Vector2(11, 6)],
	[&"MassifDeLaCrete02", "buisson", Vector2(453, 288), 28.0, Vector2(9, 6)],
	[&"MassifDeLaCrete03", "buisson", Vector2(530, 312), 36.0, Vector2(12, 6)],
	[&"MassifDeLaCrete04", "buisson", Vector2(620, 237), 26.0, Vector2(8, 5)],
	[&"MassifDeLaCrete05", "buisson", Vector2(703, 226), 31.0, Vector2(10, 5)],
	[&"MassifDeLaCrete06", "buisson", Vector2(784, 228), 29.0, Vector2(9, 6)],
	[&"MassifDeLaCrete07", "buisson", Vector2(836, 319), 34.0, Vector2(11, 7)],
	[&"MassifDeLaCrete08", "buisson", Vector2(980, 315), 24.0, Vector2(9, 6)],
	[&"MassifDuCap", "buisson", Vector2(100, 433), 29.0, Vector2(10, 7)],
	[&"MassifDuVerger", "buisson", Vector2(256, 463), 31.0, Vector2(10, 6)],
	[&"MassifDeLaBerge", "buisson", Vector2(477, 570), 33.0, Vector2(12, 6)],
	[&"MassifDeLaBergeEst", "buisson", Vector2(526, 548), 29.0, Vector2(9, 6)],
	[&"MassifDeLaLisiere01", "buisson", Vector2(1062, 387), 26.0, Vector2(9, 6)],
	[&"MassifDeLaLisiere02", "buisson", Vector2(1138, 376), 35.0, Vector2(12, 6)],
	[&"MassifDeLaLisiere03", "buisson", Vector2(1214, 444), 30.0, Vector2(10, 6)],
	[&"MassifDeLaLisiere04", "buisson", Vector2(1284, 444), 30.0, Vector2(10, 6)],
	[&"MassifDeLaLisiere05", "buisson", Vector2(1268, 484), 27.0, Vector2(9, 6)],
]
const FERRY := Vector2(137, 612)
const VOISINES := [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0),
	Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]

var rive := PackedVector2Array(ILE)
var ponton := PackedVector2Array(PONTON)
var _place := PackedVector2Array(PLACE)
var _plage := PackedVector2Array(PLAGE)
var _contours_decors: Array[PackedVector2Array] = []
var decors_places: Array[Array] = []
var transitions: Texture2D
var _inverse := PROJECTION.affine_inverse()

func dimensions_monde() -> Vector2:
	return Vector2(10240, 10240)

func repere_plan() -> Transform2D:
	var repere := _inverse.scaled_local(Vector2.ONE * ECHELLE)
	repere.origin = monde_depuis_plan(Vector2.ZERO)
	return repere

func monde_depuis_plan(point: Vector2) -> Vector2:
	return CENTRE_MONDE + _inverse * ((point - CENTRE_PLAN) * ECHELLE)

func position_sur_carte(position_monde: Vector2) -> Vector2:
	return CENTRE_PLAN + PROJECTION * (position_monde - CENTRE_MONDE) / ECHELLE

func position_affichee(position_monde: Vector2) -> Vector2:
	return monde_depuis_plan(projeter(position_sur_carte(position_monde)))

func position_depuis_clic(position_monde: Vector2) -> Vector2:
	var affiche := position_sur_carte(position_monde)
	var bas := affiche.y
	var haut := affiche.y + HAUTEUR_MAX
	var point := affiche
	# Les pentes sont moins raides que la verticale projetée. Le clic a un seul appui.
	for i in 16:
		point.y = (bas + haut) * 0.5
		if projeter(point).y < affiche.y:
			bas = point.y
		else:
			haut = point.y
	return monde_depuis_plan(point)

func _colline(point: Vector2, centre: Vector2, rayons: Vector2, plat: float, cote: float) -> float:
	return cote * (1.0 - smoothstep(plat, 1.0, ((point - centre) / rayons).length()))

func hauteur(point: Vector2) -> float:
	var manoir := _colline(point, Vector2(1151, 152), Vector2(282, 235), 0.41, HAUTEUR_MAX)
	var verger := _colline(point, Vector2(237, 344), Vector2(205, 198), 0.36, 41.0)
	var crete := _colline(point, Vector2(650, 200), Vector2(336, 151), 0.24, 35.0)
	return maxf(manoir, maxf(verger, crete))

func projeter(point: Vector2) -> Vector2:
	return point - Vector2(0, hauteur(point))

func _distance_bord(point: Vector2, contour: PackedVector2Array) -> float:
	var minimum := INF
	for i in contour.size():
		var proche := Geometry2D.get_closest_point_to_segment(point, contour[i], contour[(i + 1) % contour.size()])
		minimum = minf(minimum, point.distance_squared_to(proche))
	return sqrt(minimum)

func _proche_muret(point: Vector2, distance: float) -> bool:
	for muret: Array in MURETS:
		for i in muret.size() - 1:
			var proche := Geometry2D.get_closest_point_to_segment(point, muret[i], muret[i + 1])
			if point.distance_squared_to(proche) < distance * distance:
				return true
	return false

func materiaux(point: Vector2) -> Color:
	var chemin := 0.0
	for trace: Array in CHEMINS:
		var largeur: float = trace[0]
		var points: Array = trace[1]
		for i in points.size() - 1:
			var segment := Rect2(points[i], Vector2.ZERO).expand(points[i + 1]).grow(largeur + 4)
			if not segment.has_point(point):
				continue
			var proche := Geometry2D.get_closest_point_to_segment(point, points[i], points[i + 1])
			chemin = maxf(chemin, 1.0 - smoothstep(largeur - 2.0, largeur + 4.0, point.distance_to(proche)))
	return Color(chemin, float(Geometry2D.is_point_in_polygon(point, _place)),
		float(Geometry2D.is_point_in_polygon(point, _plage)))

func est_plage(point: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(point, _plage)

func pied_de_falaise(point: Vector2) -> Vector2:
	var baie := smoothstep(573.0, 653.0, point.x) * (1.0 - smoothstep(961.0, 1092.0, point.x))
	baie *= smoothstep(450.0, 488.0, point.y)
	var roche := 20.0 + 5.0 * sin(point.x * 0.036 + point.y * 0.021)
	return point + Vector2.DOWN * lerpf(roche, 3.0, baie)

func _emprise(pied: Vector2, taille: Vector2) -> PackedVector2Array:
	var centre := pied - Vector2(0, taille.y / 2.0)
	return PackedVector2Array([pied, centre + Vector2(-taille.x, 0),
		pied - Vector2(0, taille.y), centre + Vector2(taille.x, 0)])

func _placer_decors(paysage: Node2D) -> void:
	var groupe := Node2D.new()
	groupe.name = &"DecorsSyrup"
	paysage.add_child(groupe)
	for fiche: Array in DECORS:
		var pied: Vector2 = fiche[2]
		var emprise := _emprise(pied, fiche[4])
		var valide := true
		for coin in emprise:
			var sur_ile := Geometry2D.is_point_in_polygon(coin, rive) and _distance_bord(coin, rive) >= 5.0
			var sur_ponton: bool = fiche[1] == "lanterne" and Geometry2D.is_point_in_polygon(coin, ponton)
			valide = valide and (sur_ile or sur_ponton) and not _proche_muret(coin, 4.0)
		for autre in _contours_decors:
			valide = valide and Geometry2D.intersect_polygons(emprise, autre).is_empty()
		if fiche[1] in ["pommier", "chene", "buisson"]:
			var surface := materiaux(pied)
			valide = valide and surface.r < 0.15 and surface.g < 0.15 and surface.b < 0.15
		if not valide:
			push_warning("Syrup Village : appui invalide pour %s." % fiche[0])
			continue
		_contours_decors.append(emprise)
		decors_places.append(fiche)
		var sprite := _sprite(fiche[0], fiche[1], pied, fiche[3], groupe)
		sprite.set_meta(&"emprise_syrup", fiche[4])
		sprite.set_meta(&"toit", fiche[1] in ["manoir", "maison_ardoise", "maison_terre", "moulin_tour", "chantier", "chene", "pommier"])
	_sprite(&"Ferry", "ferry", FERRY, 112.0, groupe).set_meta(&"sur_eau", true)

func _sprite(nom: StringName, fichier: String, pied: Vector2, largeur: float, groupe: Node2D) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = nom
	sprite.texture = load(RACINE_ASSETS + fichier + ".png")
	sprite.scale = Vector2.ONE * largeur * ECHELLE / sprite.texture.get_width()
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0 + 1)
	sprite.position = monde_depuis_plan(pied)
	groupe.add_child(sprite)
	return sprite

func preparer(sol: TileMapLayer, falaises: TileMapLayer, paysage: Node2D) -> void:
	_placer_decors(paysage)
	apercu = _creer_apercu()
	var domaine := Rect2(monde_depuis_plan(Vector2.ZERO), Vector2.ZERO)
	for coin in [Vector2(FORMAT_PLAN.x, 0), FORMAT_PLAN, Vector2(0, FORMAT_PLAN.y)]:
		domaine = domaine.expand(monde_depuis_plan(coin))
	var debut := sol.local_to_map(domaine.position)
	var fin := sol.local_to_map(domaine.end)
	var libres: Dictionary[Vector2i, bool] = {}
	for y in range(debut.y, fin.y + 1):
		for x in range(debut.x, fin.x + 1):
			var cellule := Vector2i(x, y)
			var point := position_sur_carte(sol.map_to_local(cellule))
			if _est_praticable(point):
				libres[cellule] = true
	sol.clear()
	falaises.clear()
	for cellule in libres:
		sol.set_cell(cellule, 0, Vector2i.ZERO)
		for direction: Vector2i in VOISINES:
			var voisine := cellule + direction
			if not libres.has(voisine):
				falaises.set_cell(voisine, 0, Vector2i.ZERO)

func _est_praticable(point: Vector2) -> bool:
	if not Geometry2D.is_point_in_polygon(point, ponton):
		if not Geometry2D.is_point_in_polygon(point, rive) or _distance_bord(point, rive) < 6.0:
			return false
	if _proche_muret(point, 11.0):
		return false
	for contour in _contours_decors:
		if Geometry2D.is_point_in_polygon(point, contour) or _distance_bord(point, contour) < 7.0:
			return false
	return true

func _creer_apercu() -> Texture2D:
	var taille := Vector2i(FORMAT_PLAN / 4.0)
	var masque := Image.create_empty(taille.x, taille.y, false, Image.FORMAT_RGB8)
	var miniature := Image.create_empty(taille.x, taille.y, false, Image.FORMAT_RGB8)
	miniature.fill(Color("#296c78"))
	for y in taille.y:
		for x in taille.x:
			var point := Vector2(x, y) * 4.0
			var surface := materiaux(point)
			masque.set_pixel(x, y, surface)
			if Geometry2D.is_point_in_polygon(point, ponton):
				miniature.set_pixel(x, y, Color("#ba8960"))
			elif Geometry2D.is_point_in_polygon(point, rive):
				var teinte := Color("#82964e").lerp(Color("#bb9866"), surface.r)
				teinte = teinte.lerp(Color("#c5b194"), surface.g)
				miniature.set_pixel(x, y, teinte.lerp(Color("#e1c489"), surface.b))
	transitions = ImageTexture.create_from_image(masque)
	return ImageTexture.create_from_image(miniature)

func _draw() -> void:
	# Le relief compose la mer et le terrain dans ce même repère.
	pass
