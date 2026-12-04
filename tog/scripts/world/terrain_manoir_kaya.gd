@tool
extends "res://scripts/world/terrain_zone.gd"

const PROJECTION := preload("res://scripts/world/zone_isometrique.gd").PROJECTION
const DALLES := preload("res://assets/world/syrup_village/tuiles/paves.png")
const BOIS := preload("res://assets/world/syrup_village/tuiles/bois.png")
const PIERRE := preload("res://assets/world/syrup_village/tuiles/calcaire.png")
const FOND := Color("#171923")
const LAITON := Color("#d3a365")

func _construire_textures() -> PackedByteArray:
	var codes := super._construire_textures()
	material = null
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	return codes

func _libre(x: int, y: int) -> bool:
	return y >= 0 and y < plan.size() and x >= 0 and x < plan[y].length() and plan[y][x] == "="

func _coins(cadre: Rect2) -> PackedVector2Array:
	return PackedVector2Array([cadre.position, Vector2(cadre.end.x, cadre.position.y),
		cadre.end, Vector2(cadre.position.x, cadre.end.y)])

func _draw() -> void:
	if plan.is_empty():
		return
	draw_rect(Rect2(-4800, -4800, 11200, 11200), FOND)
	for y in plan.size():
		for x in plan[y].length():
			if _libre(x, y):
				_dessiner_tuile(x, y)
	_tapis(Rect2(591, 250, 356, 436), Color("#5e6455"), true)
	_tapis(Rect2(689, 714, 158, 571), Color("#536b66"), false)
	_tapis(Rect2(689, 1305, 158, 263), Color("#7d514d"), false)
	draw_set_transform_matrix(PROJECTION.affine_inverse())
	_ombres_du_mobilier()
	for y in plan.size():
		for x in plan[y].length():
			if _libre(x, y):
				_dessiner_bords(x, y)

func _dessiner_tuile(x: int, y: int) -> void:
	var origine := Vector2(x, y) * TAILLE_CASE
	var cadre := Rect2(origine, Vector2.ONE * TAILLE_CASE)
	var contour := _coins(cadre)
	var uv := PackedVector2Array()
	var salon := y < 11
	for point in contour:
		uv.append(point / (158.0 if salon else 233.0))
	var teinte := Color("#cfad87") if salon else Color("#aea9a0")
	if not salon and (x + y) % 2 == 0:
		teinte = teinte.lightened(0.10)
	draw_polygon(contour, PackedColorArray([teinte]), uv, BOIS if salon else DALLES)
	if not salon:
		draw_rect(cadre, Color("#40372c38"), false, 1.0)

func _tapis(cadre: Rect2, teinte: Color, ornement: bool) -> void:
	draw_rect(cadre.grow(3.0), Color("#29232981"))
	draw_rect(cadre, teinte)
	draw_rect(cadre.grow(-6.0), LAITON.darkened(0.25), false, 3.0)
	draw_rect(cadre.grow(-13.0), teinte.lightened(0.22), false, 1.5)
	if ornement:
		var centre := cadre.get_center()
		for rayon in [62.0, 47.0]:
			var losange := PackedVector2Array([centre + Vector2.UP * rayon,
				centre + Vector2.RIGHT * rayon, centre + Vector2.DOWN * rayon,
				centre + Vector2.LEFT * rayon, centre + Vector2.UP * rayon])
			draw_polyline(losange, LAITON.darkened(0.20), 2.2, true)
		draw_circle(centre, 8.0, LAITON.darkened(0.20))

func _ombres_du_mobilier() -> void:
	for meuble in get_node("../Paysage").get_children():
		var sprite := meuble as Sprite2D
		if sprite == null:
			continue
		var centre := PROJECTION * sprite.position + Vector2(9, -5)
		var largeur := sprite.get_rect().size.x * PROJECTION.basis_xform(sprite.transform.x).length()
		var rayons := Vector2(largeur * 0.6, largeur * 0.20)
		for i in 16:
			var a := centre + Vector2.from_angle(float(i) * TAU / 16.0) * rayons
			var b := centre + Vector2.from_angle(float(i + 1) * TAU / 16.0) * rayons
			draw_polygon(PackedVector2Array([centre, a, b]),
				PackedColorArray([Color("#21171b83"), Color.TRANSPARENT, Color.TRANSPARENT]))

func _dessiner_bords(x: int, y: int) -> void:
	var carre := Rect2(Vector2(x, y) * TAILLE_CASE, Vector2.ONE * TAILLE_CASE)
	var coins := PROJECTION * _coins(carre)
	var hauteur := 120.0 if y >= 11 else 151.0
	if not _libre(x, y - 1):
		_mur(coins[0], coins[1], coins[3] - coins[0], x, hauteur, Color("#dabfa0"), x % 4 == 2)
	if not _libre(x - 1, y):
		_mur(coins[0], coins[3], coins[1] - coins[0], y, hauteur, Color("#a99b97"), y % 4 == 1)
	if not _libre(x + 1, y):
		_coupe(coins[1], coins[2])
	if not _libre(x, y + 1):
		_coupe(coins[3], coins[2])

func _mur(a: Vector2, b: Vector2, vers_piece: Vector2, indice: int,
		hauteur: float, teinte: Color, eclaire: bool) -> void:
	var haut := Vector2.UP * hauteur
	var u := float(indice) * 0.41
	draw_polygon(PackedVector2Array([a, b, b + vers_piece, a + vers_piece]),
		PackedColorArray([Color("#21171b72"), Color("#21171b72"), Color.TRANSPARENT, Color.TRANSPARENT]))
	draw_polygon(PackedVector2Array([a, b, b + haut, a + haut]),
		PackedColorArray([teinte.darkened(0.28), teinte.darkened(0.28), teinte, teinte]),
		PackedVector2Array([Vector2(u, 1), Vector2(u + 0.41, 1), Vector2(u + 0.41, 0), Vector2(u, 0)]), PIERRE)
	var lambris := Vector2.UP * (hauteur * 0.34)
	var bois := Color("#654539").lerp(teinte, 0.19)
	draw_polygon(PackedVector2Array([a, b, b + lambris, a + lambris]),
		PackedColorArray([bois.darkened(0.35), bois.darkened(0.35), bois, bois]))
	draw_line(a + lambris, b + lambris, bois.lightened(0.21), 3.5, true)
	draw_line(a + haut, b + haut, teinte.darkened(0.22), 6.0, true)
	draw_line(a + haut - Vector2.UP * 4.0, b + haut - Vector2.UP * 4.0, teinte.lightened(0.12), 2.0, true)
	if eclaire:
		_applique(a.lerp(b, 0.5) + haut * 0.63)

func _applique(centre: Vector2) -> void:
	for rayon in [30.0, 23.0, 15.0]:
		draw_circle(centre, rayon, Color(1.0, 0.61, 0.25, 0.075), true, -1.0, true)
	draw_line(centre + Vector2.DOWN * 12.0, centre, Color("#926941"), 4.0, true)
	draw_circle(centre, 4.0, Color("#efb469"))
	draw_circle(centre + Vector2.UP * 2.0, 2.3, Color("#fff1b8"))

func _coupe(a: Vector2, b: Vector2) -> void:
	var bas := Vector2.DOWN * 12.0
	draw_colored_polygon(PackedVector2Array([a, b, b + bas, a + bas]), Color("#453533"))
	draw_line(a, b, Color("#9b7c63"), 2.5, true)
