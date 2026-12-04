@tool
extends RefCounted

const ALTITUDE := preload("res://scripts/world/altitude_orange_town.gd")
const PAS := ALTITUDE.MAILLE

var _sommets := PackedVector2Array()
var _uv := PackedVector2Array()
var _couleurs := PackedColorArray()
var _indices := PackedInt32Array()

func creer(contour: PackedVector2Array, altitude: ALTITUDE, teinte: Color,
		repetition: float, aspect: float) -> ArrayMesh:
	var cadre := Rect2(contour[0], Vector2.ZERO)
	for point in contour:
		cadre = cadre.expand(point)
	var debut := Vector2i((cadre.position / PAS).floor())
	var fin := Vector2i((cadre.end / PAS).ceil())
	for y in range(debut.y, fin.y):
		for x in range(debut.x, fin.x):
			var a := Vector2(x, y) * PAS
			var b := a + Vector2.RIGHT * PAS
			var c := a + Vector2.DOWN * PAS
			var d := a + Vector2.ONE * PAS
			_ajouter_triangle(contour, PackedVector2Array([a, b, c]), altitude, teinte, repetition, aspect)
			_ajouter_triangle(contour, PackedVector2Array([b, d, c]), altitude, teinte, repetition, aspect)
	var donnees := []
	donnees.resize(Mesh.ARRAY_MAX)
	donnees[Mesh.ARRAY_VERTEX] = _sommets
	donnees[Mesh.ARRAY_TEX_UV] = _uv
	donnees[Mesh.ARRAY_COLOR] = _couleurs
	donnees[Mesh.ARRAY_INDEX] = _indices
	var maillage := ArrayMesh.new()
	maillage.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, donnees)
	return maillage

func _ajouter_triangle(contour: PackedVector2Array, triangle: PackedVector2Array,
		altitude: ALTITUDE, teinte: Color, repetition: float, aspect: float) -> void:
	# Les matières partagent les mêmes triangles. Le sentier suit l'herbe jusque sur son bord.
	for portion in Geometry2D.intersect_polygons(contour, triangle):
		var indices := Geometry2D.triangulate_polygon(portion)
		if indices.is_empty():
			continue
		var base := _sommets.size()
		for point in portion:
			_sommets.append(altitude.projection(point))
			_uv.append(Vector2(point.y * aspect + point.x * 0.5,
				point.y * aspect - point.x * 0.5) / repetition)
			var pente_x := altitude.hauteur(point + Vector2(12, 0)) - altitude.hauteur(point - Vector2(12, 0))
			var pente_y := altitude.hauteur(point + Vector2(0, 12)) - altitude.hauteur(point - Vector2(0, 12))
			var lumiere := 1.0 + clampf((pente_x * 0.53 + pente_y * 0.57) / 24.0, -0.24, 0.19)
			_couleurs.append(Color(teinte.r * lumiere, teinte.g * lumiere, teinte.b * lumiere, teinte.a))
		for indice in indices:
			_indices.append(base + indice)
