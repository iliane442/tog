@tool
extends Node2D

const TUILES := preload("res://assets/world/orange_town/isometrique/tuiles/sols.tres")
const EAU := preload("res://assets/shaders/eau_orange_town.gdshader")
const ECUME := preload("res://assets/shaders/ecume_fushia.gdshader")
const HERBE_ECLAIREE := preload("res://assets/shaders/herbe_orange_town.gdshader")
enum { PAVES, TERRE, HERBE, CALCAIRE, BOIS, MER }

# Les coordonnées sont dans le même plan isométrique que les repères et les collisions.
const ILE := [
	79, 271, 102, 222, 141, 206, 164, 174, 207, 165, 249, 128, 293, 119,
	323, 99, 371, 97, 438, 83, 480, 68, 524, 70, 563, 60, 618, 65, 674, 79,
	718, 82, 753, 101, 800, 102, 828, 121, 866, 129, 892, 159, 903, 188,
	940, 200, 980, 201, 1013, 184, 1031, 150, 1069, 137, 1108, 118, 1167, 106,
	1199, 87, 1253, 89, 1286, 105, 1320, 94, 1395, 96, 1428, 104, 1471, 102,
	1501, 124, 1532, 134, 1566, 157, 1596, 190, 1601, 226, 1590, 248,
	1551, 270, 1517, 272, 1480, 305, 1460, 328, 1491, 345, 1514, 388,
	1517, 420, 1496, 455, 1487, 480, 1502, 510, 1535, 540, 1550, 582,
	1552, 618, 1581, 632, 1596, 657, 1576, 690, 1554, 713, 1552, 744,
	1528, 773, 1483, 792, 1455, 819, 1400, 845, 1348, 849, 1316, 871,
	1277, 873, 1239, 887, 1185, 882, 1146, 891, 1111, 882, 1062, 901,
	1029, 885, 998, 871, 958, 860, 913, 854, 862, 860, 819, 875, 776, 892,
	744, 892, 727, 870, 682, 878, 647, 868, 630, 878, 599, 881, 574, 858,
	554, 837, 518, 815, 494, 784, 464, 763, 442, 738, 412, 719, 372, 715,
	342, 721, 302, 686, 259, 672, 229, 637, 185, 621, 162, 599, 107, 577,
	99, 549, 122, 513, 105, 493, 84, 479, 82, 444, 61, 425, 76, 386,
	110, 367, 107, 338, 126, 313, 94, 295,
]
const PLAGE := [
	776, 892, 801, 854, 839, 831, 880, 811, 930, 801, 973, 808, 1013, 826,
	1048, 851, 1062, 901, 1029, 885, 998, 871, 958, 860, 913, 854, 862, 860,
	819, 875,
]
const PLANCHES := [
	144, 821, 177, 799, 224, 782, 272, 755, 306, 731, 332, 717, 374, 710,
	448, 748, 400, 764, 351, 789, 304, 811, 268, 830, 239, 851, 180, 846, 144, 838,
]
const MURS_TERRASSES := [
	[1061, 213, 1084, 231, 1124, 244, 1156, 252, 1191, 245],
	[1235, 267, 1266, 275, 1296, 287, 1337, 285, 1374, 273, 1409, 265,
		1448, 266, 1491, 253, 1527, 251, 1564, 224],
	[1153, 653, 1207, 651, 1243, 638, 1296, 626, 1339, 612, 1385, 612, 1431, 602, 1482, 587],
	[1116, 808, 1152, 816, 1187, 818, 1237, 809, 1296, 789, 1355, 788,
		1406, 775, 1453, 780, 1490, 749, 1528, 723],
	[475, 287, 502, 299, 523, 303, 541, 311],
	[587, 288, 614, 305, 644, 321, 676, 334, 713, 339],
	[921, 485, 952, 491, 982, 500, 1017, 503],
]
const PALIERS := [
	[Vector2(394, 677), Vector2(467, 713), Vector2(363, 714), Vector2(436, 750), 7],
	[Vector2(541, 311), Vector2(587, 288), Vector2(587, 414), Vector2(633, 391), 9],
	[Vector2(1191, 245), Vector2(1235, 267), Vector2(1162, 315), Vector2(1206, 337), 7],
	[Vector2(1076, 788), Vector2(1116, 808), Vector2(1054, 823), Vector2(1094, 843), 5],
]
const BORD_PONTON := [Vector2(150, 831), Vector2(196, 835), Vector2(242, 840),
	Vector2(291, 812), Vector2(335, 788), Vector2(381, 768), Vector2(426, 744)]
const BORD_FERRY := [Vector2(178, 802), Vector2(226, 785), Vector2(275, 757),
	Vector2(311, 736), Vector2(342, 722)]
const FLANCS := Color("#6c6d63")
const LISIERES := Color("#929154")

@onready var _terrain := get_parent()
var _textures: Array[Texture2D] = []

static func points(coordonnees: Array) -> PackedVector2Array:
	var contour := PackedVector2Array()
	for index in range(0, coordonnees.size(), 2):
		contour.append(Vector2(coordonnees[index], coordonnees[index + 1]))
	return contour

func emprises_murets() -> Array[PackedVector2Array]:
	var emprises: Array[PackedVector2Array] = []
	for i in MURS_TERRASSES.size():
		var mur := points(MURS_TERRASSES[i])
		var hauteur := Vector2.DOWN * _hauteur_muret(i)
		for segment in mur.size() - 1:
			var a := mur[segment]
			var b := mur[segment + 1]
			emprises.append(PackedVector2Array([a - Vector2(0, 2), b - Vector2(0, 2),
				b + hauteur, a + hauteur]))
	return emprises

func _hauteur_muret(indice: int) -> float:
	return 19.0 if indice < 4 else 13.0

func _ready() -> void:
	transform = _terrain.repere_plan()
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for id in TUILES.get_source_count():
		_textures.append((TUILES.get_source(id) as TileSetAtlasSource).texture)
	_installer_mer()
	_installer_ecume()
	_installer_herbe()
	queue_redraw()

func _installer_mer() -> void:
	var rectangle := ColorRect.new()
	rectangle.name = &"MerAnimee"
	rectangle.z_index = -1
	rectangle.position = -_terrain.MARGE_MER
	rectangle.size = _terrain.FORMAT_PLAN + _terrain.MARGE_MER * 2.0
	rectangle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var matiere := ShaderMaterial.new()
	matiere.shader = EAU
	matiere.set_shader_parameter("mer", _textures[MER])
	matiere.set_shader_parameter("dimensions", rectangle.size * _terrain.ECHELLE)
	matiere.set_shader_parameter("origine", -rectangle.position * _terrain.ECHELLE)
	rectangle.material = matiere
	add_child(rectangle)

func _uv_sol(contour: PackedVector2Array, repetition: float) -> PackedVector2Array:
	var uv := PackedVector2Array()
	for point in contour:
		uv.append(Vector2(point.y + 0.5 * point.x, point.y - 0.5 * point.x) / repetition)
	return uv

func _installer_herbe() -> void:
	var couche := Node2D.new()
	couche.name = &"Herbe"
	couche.z_index = -1
	var matiere := ShaderMaterial.new()
	matiere.shader = HERBE_ECLAIREE
	couche.material = matiere
	couche.draw.connect(_dessiner_herbe.bind(couche))
	add_child(couche)

func _dessiner_herbe(couche: Node2D) -> void:
	var rive := points(ILE)
	couche.draw_polygon(rive, PackedColorArray([Color("#e6dea9")]), _uv_sol(rive, 83.0), _textures[HERBE])
	for i in [6, 7]:
		var terrasse := points(_terrain.SURFACES[i])
		couche.draw_polygon(terrasse, PackedColorArray([Color("#ede5ad")]), _uv_sol(terrasse, 83.0), _textures[HERBE])

func _dessiner_sol(contour: PackedVector2Array, id: int, teinte: Color, repetition: float) -> void:
	if id == PAVES or id == TERRE:
		var sens := -1.0 if Geometry2D.is_polygon_clockwise(contour) else 1.0
		for i in contour.size():
			var a := contour[i]
			var b := contour[(i + 1) % contour.size()]
			var ecart := Vector2((b - a).y, (a - b).x).normalized() * 5.0 * sens
			var frange := PackedVector2Array([a, b, b + ecart, a + ecart])
			var bord := Color(teinte, 0.65)
			var fondu := Color(teinte, 0.0)
			draw_polygon(frange, PackedColorArray([bord, bord, fondu, fondu]),
				_uv_sol(frange, repetition), _textures[id])
	draw_polygon(contour, PackedColorArray([teinte]), _uv_sol(contour, repetition), _textures[id])

func _face(a: Vector2, b: Vector2, c: Vector2, d: Vector2, id: int,
		haut: Color, bas: Color, u: float, profondeur: float) -> void:
	var fin := u + a.distance_to(b) / 85.0
	var uv := PackedVector2Array([Vector2(u, 0), Vector2(fin, 0),
		Vector2(fin, profondeur / 62.0), Vector2(u, profondeur / 62.0)])
	draw_polygon(PackedVector2Array([a, b, c, d]), PackedColorArray([haut, haut, bas, bas]), uv, _textures[id])

func _profondeur_rive(point: Vector2) -> float:
	var crique := point.x >= 776 and point.x <= 1062 and point.y >= 850
	return 6.0 if crique else 27.0 + 29.0 * (0.5 + 0.5 * sin(point.x * 0.022 + point.y * 0.016))

func _pied_rive(rive: PackedVector2Array, indice: int) -> Vector2:
	var point := rive[indice]
	var precedente := (point - rive[posmod(indice - 1, rive.size())]).normalized()
	var suivante := (rive[(indice + 1) % rive.size()] - point).normalized()
	var sens := (precedente + suivante).normalized()
	var normale := Vector2(sens.y, -sens.x)
	var hauteur := _profondeur_rive(point)
	return point + Vector2.DOWN * hauteur + normale * hauteur * 0.34

func _dessiner_rive(rive: PackedVector2Array) -> void:
	var distance := 0.0
	for i in rive.size():
		var suivant := (i + 1) % rive.size()
		var a := rive[i]
		var b := rive[suivant]
		var normale := Vector2((b - a).y, (a - b).x).normalized()
		var pied_a := _pied_rive(rive, i)
		var pied_b := _pied_rive(rive, suivant)
		var couleur := Color("#eee0be").lerp(Color("#b8ac9c"), clampf(normale.x * 0.45 + 0.42, 0.0, 1.0))
		var hauteur := (_profondeur_rive(a) + _profondeur_rive(b)) / 2.0
		if normale.y > -0.17:
			var remous := normale * (28.0 if hauteur < 10.0 else 17.0)
			var turquoise := Color(0.26, 0.78, 0.75, 0.48)
			var transparent := Color(turquoise, 0.0)
			draw_polygon(PackedVector2Array([pied_a, pied_b, pied_b + remous, pied_a + remous]),
				PackedColorArray([turquoise, turquoise, transparent, transparent]))
			_face(a, b, pied_b, pied_a, CALCAIRE, couleur, FLANCS, distance, hauteur)
			var crete := Color("#e0c591") if hauteur < 10.0 else LISIERES
			draw_line(a, b, crete, 2.0, true)
		distance += a.distance_to(b) / 85.0

func _installer_ecume() -> void:
	var contour := points(ILE)
	var matiere := ShaderMaterial.new()
	matiere.shader = ECUME
	for epaisseur: float in [5.0, 2.0]:
		var ligne := Line2D.new()
		ligne.width = epaisseur
		ligne.closed = true
		ligne.default_color = Color(0.63, 0.92, 0.87, 0.66 if epaisseur == 5.0 else 0.43)
		ligne.antialiased = true
		ligne.joint_mode = Line2D.LINE_JOINT_ROUND
		ligne.z_index = -1
		ligne.material = matiere
		for i in contour.size():
			var pied := _pied_rive(contour, i)
			var normale := (pied - contour[i] - Vector2.DOWN * _profondeur_rive(contour[i])).normalized()
			ligne.add_point(pied + normale * (3.0 if epaisseur == 5.0 else 11.0))
		add_child(ligne)
	var sillage := Line2D.new()
	sillage.points = PackedVector2Array([Vector2(25, 767), Vector2(30, 784), Vector2(42, 797),
		Vector2(65, 804), Vector2(95, 804), Vector2(122, 799), Vector2(147, 788)])
	sillage.width = 3.0
	sillage.material = matiere
	sillage.default_color = Color("#b7f5e6ae")
	sillage.antialiased = true
	sillage.z_index = -1
	add_child(sillage)

func _muret(contour: PackedVector2Array, hauteur: float) -> void:
	var u := 0.0
	for i in contour.size() - 1:
		var a := contour[i]
		var b := contour[i + 1]
		var pied := Vector2.DOWN * hauteur
		_face(a, b, b + pied, a + pied, CALCAIRE, Color("#f0dec6"), FLANCS, u, hauteur)
		_face(a - Vector2(0, 2), b - Vector2(0, 2), b + Vector2(0, 3), a + Vector2(0, 3),
			CALCAIRE, Color("#fff1cc"), Color("#b5a68b"), u, 7.0)
		u += a.distance_to(b) / 85.0

func _escalier(a: Vector2, b: Vector2, c: Vector2, d: Vector2, marches: int) -> void:
	for i in marches:
		var t := float(i) / marches
		var suivant := float(i + 1) / marches
		var gauche := a.lerp(c, t)
		var droite := b.lerp(d, t)
		var bas_gauche := a.lerp(c, suivant)
		var bas_droite := b.lerp(d, suivant)
		_face(gauche, droite, bas_droite, bas_gauche, CALCAIRE, Color("#f7e3c9"),
			Color("#b2a495"), float(i % 3) * 0.26, gauche.distance_to(bas_gauche))
		draw_line(bas_gauche, bas_droite, Color("#806f5d"), 1.6, true)
		draw_line(gauche, droite, Color("#fff1d2"), 1.1, true)
	_muret(PackedVector2Array([a, c]), 8.0)
	_muret(PackedVector2Array([b, d]), 8.0)

func _poteau(point: Vector2, haut: float, bas: float, largeur: float) -> void:
	var sommet := point - Vector2(0, haut)
	var pied := point + Vector2(0, bas)
	var rayon := Vector2(largeur * 0.5, 0)
	draw_line(sommet, pied, Color("#4b3426"), largeur + 2.0)
	var forme := PackedVector2Array([sommet - rayon, sommet + rayon, pied + rayon, pied - rayon])
	var u := fposmod(point.x / 47.0, 1.0)
	var v := fposmod(point.y / 96.0, 1.0)
	var h := (haut + bas) / 75.0
	var uv := PackedVector2Array([Vector2(u, v), Vector2(u, v + 0.05),
		Vector2(u + h, v + 0.05), Vector2(u + h, v)])
	draw_polygon(forme, PackedColorArray([Color("#e9be8d"), Color("#967559"),
		Color("#604a39"), Color("#b1906b")]), uv, _textures[BOIS])
	draw_circle(sommet, largeur / 2.0, Color("#7d5837"))
	draw_circle(sommet - Vector2(0.6, 0.7), largeur * 0.43, Color("#e0ac68"))
	if haut > 0.0:
		for niveau: float in [4.0, 6.0]:
			var anneau := sommet + Vector2(0, niveau)
			draw_line(anneau - rayon, anneau + rayon, Color("#e3c18d"), 1.7, true)

func _cordages(bord: Array) -> void:
	for i in bord.size():
		var a: Vector2 = bord[i]
		_poteau(a, 16.0, 2.0, 9.0)
		if i == bord.size() - 1:
			continue
		var b: Vector2 = bord[i + 1]
		var corde := PackedVector2Array([a - Vector2(0, 10), a.lerp(b, 0.34) - Vector2(0, 4),
			a.lerp(b, 0.66) - Vector2(0, 4), b - Vector2(0, 10)])
		draw_polyline(corde, Color("#62482e"), 3.4, true)
		draw_polyline(corde, Color("#d6b384"), 1.5, true)

func _cloture(contour: PackedVector2Array) -> void:
	var rail := PackedVector2Array()
	for point in contour:
		rail.append(point - Vector2(0, 9))
	draw_polyline(rail, Color("#58412b"), 5.0, true)
	draw_polyline(rail, Color("#b28a54"), 2.0, true)
	for point in contour:
		_poteau(point, 14.0, 0.0, 6.0)

func _ponton() -> void:
	for bord: Array in [BORD_FERRY, BORD_PONTON]:
		for point: Vector2 in bord:
			var pied := point + Vector2.DOWN * 37.0
			draw_arc(pied, 9.5, 0.0, PI, 14, Color("#abe1db9e"), 2.1, true)
			_poteau(point, 0.0, 37.0, 13.0)
	for i in BORD_PONTON.size() - 1:
		var a: Vector2 = BORD_PONTON[i]
		var b: Vector2 = BORD_PONTON[i + 1]
		_face(a, b, b + Vector2.DOWN * 11.0, a + Vector2.DOWN * 11.0,
			BOIS, Color("#b88e64"), Color("#4d3628"), float(i) * 0.53, 24.0)
	_dessiner_sol(points(PLANCHES), BOIS, Color("#ffdfb4"), 67.0)
	_cordages(BORD_FERRY)
	_cordages(BORD_PONTON)

func _draw() -> void:
	if _textures.is_empty():
		return
	var rive := points(ILE)
	_dessiner_rive(rive)
	_dessiner_sol(points(PLAGE), TERRE, Color("#ffdcac"), 68.0)
	var surfaces: Array = _terrain.SURFACES
	for i in [3, 4, 5]:
		_dessiner_sol(points(surfaces[i]), TERRE, Color("#f5d4ae"), 69.0)
	for i in [1, 2, 9]:
		_dessiner_sol(points(surfaces[i]), PAVES, Color("#f2e3ca"), 81.0)
	for i in MURS_TERRASSES.size():
		var mur := points(MURS_TERRASSES[i])
		_muret(mur, _hauteur_muret(i))
		if i < 4:
			_cloture(mur)
	_ponton()
	for palier: Array in PALIERS:
		_escalier(palier[0], palier[1], palier[2], palier[3], palier[4])

func creer_apercu(surfaces: Array, obstacles: Array[PackedVector2Array]) -> Texture2D:
	var miniature := Image.create_empty(329, 192, false, Image.FORMAT_RGB8)
	miniature.fill(Color("#23757f"))
	_peindre_apercu(miniature, points(ILE), Color("#8d9857"))
	_peindre_apercu(miniature, points(PLAGE), Color("#dfba7d"))
	for i in [1, 2, 3, 4, 5, 9]:
		_peindre_apercu(miniature, points(surfaces[i]), Color("#d5be95"))
	_peindre_apercu(miniature, points(PLANCHES), Color("#b28a5b"))
	for contour in obstacles:
		_peindre_apercu(miniature, contour, Color("#a26945"))
	return ImageTexture.create_from_image(miniature)

func _peindre_apercu(image: Image, contour: PackedVector2Array, teinte: Color) -> void:
	var cadre := Rect2(contour[0], Vector2.ZERO)
	for sommet in contour:
		cadre = cadre.expand(sommet)
	var debut := Vector2i((cadre.position / 5.0).floor()).max(Vector2i.ZERO)
	var fin := Vector2i((cadre.end / 5.0).ceil()).min(image.get_size())
	for y in range(debut.y, fin.y):
		for x in range(debut.x, fin.x):
			if Geometry2D.is_point_in_polygon(Vector2(x, y) * 5.0, contour):
				image.set_pixel(x, y, teinte)
