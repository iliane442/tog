@tool
extends Node2D

const PIERRE := preload("res://assets/world/shells_town/terrain/calcaire.png")
const PAVES := preload("res://assets/world/shells_town/terrain/paves.png")
const ECUME := preload("res://assets/shaders/ecume_fushia.gdshader")

func _ready() -> void:
	var surfaces := get_node("../Surfaces")
	var contour := _contour(surfaces.get_node("Littoral"))
	var quais: Array[PackedVector2Array] = []
	for nom in ["QuaiSud", "JeteeDeLaChaloupe", "JeteeDuFerry"]:
		var quai := _contour(surfaces.get_node(nom))
		quais.append(quai)
		var ensemble := Geometry2D.merge_polygons(contour, quai)
		if ensemble.size() != 1:
			push_error("Le quai %s doit rejoindre le littoral de Shells Town." % nom)
			return
		contour = ensemble[0]
	_construire_rive(contour, quais)

func _contour(surface: Polygon2D) -> PackedVector2Array:
	var transformation := global_transform.affine_inverse() * surface.global_transform
	return transformation.translated_local(surface.offset) * surface.polygon

func _construire_rive(contour: PackedVector2Array, quais: Array[PackedVector2Array]) -> void:
	var nombre := contour.size()
	var sens := -1.0 if Geometry2D.is_polygon_clockwise(contour) else 1.0
	var normales := PackedVector2Array()
	var maconne := PackedByteArray()
	for i in nombre:
		var cote := (contour[(i + 1) % nombre] - contour[i]).normalized()
		var normale := Vector2(cote.y, -cote.x) * sens
		normales.append(normale)
		var centre := contour[i].lerp(contour[(i + 1) % nombre], 0.5)
		var pierre := false
		for quai in quais:
			if Geometry2D.is_point_in_polygon(centre - normale * 2.0, quai):
				pierre = true
				break
		maconne.append(int(pierre))

	var pieds := PackedVector2Array()
	var sortants := PackedVector2Array()
	for i in nombre:
		var point := contour[i]
		var precedent := posmod(i - 1, nombre)
		var normale := (normales[precedent] + normales[i]).normalized()
		var sortant := normale / maxf(0.65, normale.dot(normales[i]))
		sortants.append(sortant)
		var est_quai := maconne[precedent] != 0 or maconne[i] != 0
		var hauteur := lerpf(47.0, 93.0, clampf((2250.0 - point.y) / 1800.0, 0.0, 1.0))
		hauteur += sin(point.x * 0.014 + point.y * 0.008) * 7.0
		pieds.append(point + (Vector2.ONE * 66.0 if est_quai else Vector2.ONE * hauteur + sortant * 21.0))

	var eau := Node2D.new()
	eau.name = &"EauPeuProfonde"
	add_child(eau)
	var faces := Node2D.new()
	faces.name = &"Parements"
	add_child(faces)
	var bordures := Node2D.new()
	bordures.name = &"Bordures"
	bordures.z_index = 1
	add_child(bordures)
	var ligne_eau := PackedVector2Array()
	var ligne_large := PackedVector2Array()
	var u := 0.0
	for i in nombre:
		var j := (i + 1) % nombre
		var longueur := contour[i].distance_to(contour[j])
		var lumiere := clampf(normales[i].dot(Vector2(-0.88, 0.47)), -1.0, 1.0)
		var quai := maconne[i] != 0
		var texture := PAVES if quai else PIERRE
		var haut := Color("#b4a286") if quai else Color("#aea186")
		var bas := Color("#6a6660") if quai else Color("#5d665e")
		haut = haut.lightened((lumiere + 1.0) * 0.09)
		bas = bas.lightened((lumiere + 1.0) * 0.045)
		var reflets := Color(0.30, 0.79, 0.75, 0.36 if quai else 0.46)
		_quad(eau, pieds[i], pieds[j], pieds[j] + sortants[j] * 44.0, pieds[i] + sortants[i] * 44.0,
			reflets, Color(0.30, 0.79, 0.75, 0.0))
		_quad(faces, contour[i], contour[j], pieds[j], pieds[i], haut, bas,
			texture, Vector2(u, u + longueur), 48.0 if quai else 72.0)
		var largeur := 14.0 if quai else 12.0
		var crete := Color("#e8d6a9") if quai else Color(0.81, 0.76, 0.54, 0.70)
		var interieur := crete.darkened(0.17) if quai else Color(0.50, 0.55, 0.30, 0.0)
		_quad(bordures, contour[i], contour[j], contour[j] - sortants[j] * largeur,
			contour[i] - sortants[i] * largeur, crete, interieur, texture if quai else null,
			Vector2(u, u + longueur), largeur)
		ligne_eau.append(pieds[i] + sortants[i] * 3.0)
		ligne_large.append(pieds[i] + sortants[i] * 24.0)
		u += longueur
	var matiere := ShaderMaterial.new()
	matiere.shader = ECUME
	_tracer_ecume(ligne_eau, 7.0, Color(0.66, 0.94, 0.88, 0.70), matiere)
	_tracer_ecume(ligne_large, 3.0, Color(0.66, 0.94, 0.88, 0.34), matiere)

func _quad(parent: Node2D, a: Vector2, b: Vector2, c: Vector2, d: Vector2, haut: Color, bas: Color,
		texture: Texture2D = null, u := Vector2.ZERO, v := 0.0) -> void:
	var face := Polygon2D.new()
	face.polygon = PackedVector2Array([a, b, c, d])
	face.vertex_colors = PackedColorArray([haut, haut, bas, bas])
	if texture != null:
		face.texture = texture
		face.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		face.uv = PackedVector2Array([Vector2(u.x, 0.0), Vector2(u.y, 0.0), Vector2(u.y, v), Vector2(u.x, v)])
	parent.add_child(face)

func _tracer_ecume(points: PackedVector2Array, largeur: float, couleur: Color, matiere: ShaderMaterial) -> void:
	var ligne := Line2D.new()
	ligne.points = points
	ligne.closed = true
	ligne.width = largeur
	ligne.default_color = couleur
	ligne.joint_mode = Line2D.LINE_JOINT_ROUND
	ligne.antialiased = true
	ligne.material = matiere
	add_child(ligne)
