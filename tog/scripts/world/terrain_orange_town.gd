@tool
extends "res://scripts/world/terrain_zone.gd"

const PROJECTION := preload("res://scripts/world/zone_isometrique.gd").PROJECTION
const ECHELLE := 3.2
const ORIGINE := Vector2(-2624, 2880)
const FORMAT_PLAN := Vector2(1642, 958)
const MARGE_MER := Vector2(768, 640)
const TAILLE_MONDE := Vector2(10240, 10240)
const ALTITUDE := preload("res://scripts/world/altitude_orange_town.gd")
const VOISINES := [
	Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0),
	Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
]

# Dallage, sentiers et variations d'herbe dans le repère du relief.
const SURFACES := [
	# Planches du ferry et escalier vers la place.
	[145, 821, 179, 798, 228, 781, 271, 755, 306, 731, 332, 717, 360, 717,
		377, 677, 504, 681, 501, 721, 476, 737, 435, 743, 389, 769, 334, 790,
		280, 821, 238, 849, 179, 842, 145, 837],
	# Place, ruelles basses et départ du sentier de la côte.
	[351, 429, 478, 398, 552, 399, 575, 416, 630, 414, 671, 413, 711, 396,
		768, 383, 836, 361, 892, 379, 934, 402, 977, 421, 1019, 440, 1112, 449,
		1152, 476, 1104, 507, 1053, 532, 1065, 561, 1024, 606, 987, 641, 988, 701,
		947, 721, 873, 731, 793, 727, 706, 747, 645, 742, 611, 723, 549, 749,
		514, 733, 478, 709, 394, 698, 346, 654, 305, 631, 248, 609, 196, 577,
		169, 542, 192, 513, 255, 498, 285, 437],
	# Escalier de la place et petite rue derrière les maisons.
	[387, 279, 468, 248, 530, 254, 563, 279, 602, 264, 659, 248, 744, 262,
		806, 320, 879, 354, 883, 398, 813, 420, 759, 400, 716, 400, 665, 420,
		640, 448, 600, 444, 575, 393, 550, 346, 526, 331, 495, 327, 455, 315, 403, 326],
	# Chemin courbe et escalier du promontoire.
	[1034, 517, 1101, 476, 1146, 455, 1196, 415, 1192, 382, 1169, 351,
		1125, 328, 1153, 298, 1186, 269, 1198, 226, 1253, 231, 1260, 281,
		1233, 315, 1209, 347, 1232, 383, 1241, 423, 1227, 445, 1170, 480,
		1130, 491, 1094, 520, 1055, 548],
	# Esplanade du chapiteau, à l'intérieur des clôtures.
	[1061, 202, 1111, 174, 1148, 144, 1201, 134, 1268, 104, 1391, 109,
		1482, 145, 1549, 176, 1569, 213, 1520, 240, 1450, 249, 1376, 251,
		1324, 254, 1274, 270, 1221, 282, 1162, 269, 1128, 244, 1082, 232],
	# Voie du verger entre les deux terrasses.
	[1033, 524, 1068, 521, 1091, 540, 1113, 561, 1137, 587, 1153, 622,
		1140, 650, 1146, 678, 1126, 714, 1141, 743, 1147, 776, 1123, 821,
		1090, 829, 1056, 808, 1066, 769, 1058, 730, 1072, 691, 1090, 652,
		1090, 623, 1074, 599, 1045, 576, 1016, 568],
	# Portion accessible du verger entre les murets.
	[1104, 584, 1142, 581, 1183, 563, 1230, 552, 1345, 520, 1447, 515,
		1490, 533, 1496, 569, 1477, 598, 1406, 616, 1357, 623, 1305, 619,
		1253, 636, 1206, 656, 1151, 666, 1116, 648],
	[1106, 740, 1148, 740, 1184, 739, 1220, 716, 1272, 702, 1314, 693,
		1370, 668, 1405, 674, 1474, 648, 1510, 664, 1532, 697, 1501, 720,
		1466, 744, 1416, 764, 1337, 776, 1265, 798, 1191, 811, 1121, 800],
	# Marches du bas et sable sec de la crique.
	[1019, 749, 1057, 738, 1105, 756, 1142, 789, 1144, 821, 1119, 844,
		1073, 848, 1043, 868, 1012, 886, 986, 863, 942, 852, 905, 845,
		849, 850, 804, 859, 786, 848, 806, 828, 858, 808, 927, 799,
		973, 797, 1010, 790, 1039, 806, 1059, 803],
	# Ruelle entre la place, les maisons de l'ouest et la rue haute.
	[226, 346, 256, 332, 296, 342, 329, 344, 366, 320, 389, 288, 413, 284,
		434, 302, 405, 324, 388, 359, 379, 399, 381, 430, 352, 462, 321, 477,
		300, 461, 326, 436, 341, 401, 337, 381, 318, 368, 266, 360, 232, 367],
]

# Emprises des ouvrages dessinés par le relief.
const OBSTACLES := [
	# Caisse du quai, fanal et poteaux.
	[183, 802, 206, 789, 230, 798, 229, 815, 207, 824, 184, 820],
	[326, 714, 351, 704, 374, 704, 369, 725, 344, 739, 326, 733],
]

var _inverse := PROJECTION.affine_inverse()
var altitude := ALTITUDE.new()

func dimensions_monde() -> Vector2:
	return TAILLE_MONDE

func repere_plan() -> Transform2D:
	return _inverse * Transform2D(0.0, Vector2.ONE * ECHELLE, 0.0, ORIGINE)

func monde_depuis_plan(point: Vector2) -> Vector2:
	return _inverse * (ORIGINE + point * ECHELLE)

func position_sur_carte(position_monde: Vector2) -> Vector2:
	return (PROJECTION * position_monde - ORIGINE) / ECHELLE

func position_affichee(position_monde: Vector2) -> Vector2:
	return monde_depuis_plan(altitude.projection(position_sur_carte(position_monde)))

func position_depuis_clic(position_monde: Vector2) -> Vector2:
	return monde_depuis_plan(altitude.point_au_sol(position_sur_carte(position_monde)))

func preparer(sol: TileMapLayer, falaises: TileMapLayer, paysage: Node2D) -> void:
	var relief := $Relief
	var obstacles := _convertir_contours(OBSTACLES)
	obstacles.append_array(relief.emprises_murets())
	var pieds_decors: Dictionary[Vector2i, bool] = {}
	var decors := paysage.get_node("DecorsOrangeTown") as Node2D
	for sprite: Sprite2D in decors.get_children():
		if not sprite.has_meta(&"emprise"):
			continue
		var largeur := sprite.get_rect().size.x * sprite.scale.x / ECHELLE
		var emprise: Vector2 = sprite.get_meta(&"emprise")
		emprise *= largeur
		var pied := position_sur_carte(decors.transform * sprite.position)
		# Un tronc étroit peut se trouver entre deux centres de cases.
		var centre_emprise := pied - Vector2(0, emprise.y * 0.5)
		pieds_decors[sol.local_to_map(monde_depuis_plan(centre_emprise))] = true
		obstacles.append(PackedVector2Array([pied - Vector2(0, emprise.y),
			pied + Vector2(emprise.x, -emprise.y * 0.5), pied,
			pied + Vector2(-emprise.x, -emprise.y * 0.5)]))
	apercu = relief.creer_apercu(SURFACES, obstacles)
	var terrain_bati: Array[PackedVector2Array] = [relief.points(relief.ILE), relief.points(relief.PLANCHES)]
	for palier: Array in relief.PALIERS:
		var marches := PackedVector2Array([palier[0], palier[1], palier[3], palier[2]])
		terrain_bati.append(marches)
	var cases_libres: Dictionary[Vector2i, bool] = {}
	var domaine := Rect2(monde_depuis_plan(Vector2.ZERO), Vector2.ZERO)
	for coin in [Vector2(FORMAT_PLAN.x, 0), FORMAT_PLAN, Vector2(0, FORMAT_PLAN.y)]:
		domaine = domaine.expand(monde_depuis_plan(coin))
	var debut := sol.local_to_map(domaine.position)
	var fin := sol.local_to_map(domaine.end)
	for y in range(debut.y, fin.y + 1):
		for x in range(debut.x, fin.x + 1):
			var case_sol := Vector2i(x, y)
			var point := position_sur_carte(sol.map_to_local(case_sol))
			if not pieds_decors.has(case_sol) and _dans_un_contour(point, terrain_bati) \
					and not _dans_un_contour(point, obstacles):
				cases_libres[case_sol] = true
	sol.clear()
	falaises.clear()
	for case_sol in cases_libres:
		sol.set_cell(case_sol, 0, Vector2i.ZERO)
		for direction: Vector2i in VOISINES:
			var voisine := case_sol + direction
			if not cases_libres.has(voisine):
				falaises.set_cell(voisine, 0, Vector2i.ZERO)

func _convertir_contours(coordonnees: Array) -> Array[PackedVector2Array]:
	var contours: Array[PackedVector2Array] = []
	for ligne: Array in coordonnees:
		var contour := PackedVector2Array()
		for index in range(0, ligne.size(), 2):
			contour.append(Vector2(ligne[index], ligne[index + 1]))
		contours.append(contour)
	return contours

func _dans_un_contour(point: Vector2, contours: Array[PackedVector2Array]) -> bool:
	for contour in contours:
		if Geometry2D.is_point_in_polygon(point, contour):
			return true
	return false

func _draw() -> void:
	# Le nœud Relief dessine les surfaces. Ce nœud prépare la grille de marche.
	pass

