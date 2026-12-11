@tool
extends "res://scripts/world/terrain_zone.gd"

const PROJECTION := preload("res://scripts/world/zone_isometrique.gd").PROJECTION
const BOIS := preload("res://assets/world/orange_town/isometrique/tuiles/bois.png")
const OMBRE := Color("#281823")
const OR := Color("#e8bf79")
const TOILE := [Color("#8d383d"), Color("#c4a688")]
const PISTE := Rect2(360, 656, 816, 320)
const SCENE := Rect2(412, 244, 712, 316)
const COULOIR := Rect2(668, 954, 200, 358)

var _inverse := PROJECTION.affine_inverse()

func _construire_textures() -> PackedByteArray:
	var codes := super._construire_textures()
	material = null
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	return codes

func _sol(x: int, y: int) -> bool:
	return y >= 0 and y < plan.size() and x >= 0 and x < plan[y].length() and plan[y][x] == "="

func _coins(cadre: Rect2) -> PackedVector2Array:
	return PackedVector2Array([cadre.position, Vector2(cadre.end.x, cadre.position.y),
		cadre.end, Vector2(cadre.position.x, cadre.end.y)])

func _draw() -> void:
	if plan.is_empty():
		return
	draw_rect(Rect2(-4800, -4800, 11200, 11200), OMBRE)
	for y in plan.size():
		for x in plan[y].length():
			if not _sol(x, y):
				continue
			var case_sol := Rect2(Vector2(x, y) * TAILLE_CASE, Vector2.ONE * TAILLE_CASE)
			var contour := _coins(case_sol)
			var uv := PackedVector2Array()
			for point in contour:
				uv.append(point / 188.0)
			var teinte := Color("#b58a78")
			if x >= 6 and x <= 17 and y < 9:
				teinte = Color("#d5a28a")
			draw_polygon(contour, PackedColorArray([teinte]), uv, BOIS)
	_tapis(COULOIR, Color("#773d47"), 3.0)
	_tapis(SCENE, Color("#723a44"), 4.0)
	_dessiner_piste()
	draw_set_transform_matrix(_inverse)
	for y in plan.size():
		for x in plan[y].length():
			if not _sol(x, y):
				continue
			var coins := PROJECTION * _coins(Rect2(Vector2(x, y) * TAILLE_CASE, Vector2.ONE * TAILLE_CASE))
			if not _sol(x, y - 1):
				_toile(coins[0], coins[1], x, 96.0 if y >= 10 else 130.0)
			if not _sol(x - 1, y):
				_toile(coins[0], coins[3], y, 80.0 if y >= 10 else 110.0)
			if not _sol(x + 1, y):
				_rebord(coins[1], coins[2])
			if not _sol(x, y + 1) and not (y == 20 and x >= 10 and x <= 13):
				_rebord(coins[3], coins[2])

func _tapis(cadre: Rect2, teinte: Color, liseret: float) -> void:
	draw_rect(cadre, Color(teinte, 0.9))
	draw_rect(cadre.grow(-8.0), OR.darkened(0.13), false, liseret)
	draw_rect(cadre.grow(-16.0), Color("#aa6460"), false, 1.5)

func _dessiner_piste() -> void:
	var bord := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 48:
		var point := PISTE.get_center() + Vector2.from_angle(float(i) * TAU / 48.0) * PISTE.size * 0.5
		bord.append(point)
		uv.append(point / 242.0)
	draw_polygon(bord, PackedColorArray([Color("#b7866f")]), uv, BOIS)
	bord.append(bord[0])
	draw_polyline(bord, Color("#4b2932"), 17.0, true)
	draw_polyline(bord, OR, 4.0, true)
	var centre := PISTE.get_center()
	for i in 12:
		var point := centre + Vector2.from_angle(float(i) * TAU / 12.0) * PISTE.size * 0.44
		draw_rect(Rect2(point - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), OR)
	for direction: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
		var bout := centre + direction * 38.0
		var cote := direction.orthogonal() * 8.0
		draw_colored_polygon(PackedVector2Array([centre, centre + direction * 13.0 + cote,
			bout, centre + direction * 13.0 - cote]), Color("#e0a567"))

func _toile(a: Vector2, b: Vector2, indice: int, hauteur: float) -> void:
	var haut := Vector2.UP * hauteur
	var couleur: Color = TOILE[indice % TOILE.size()]
	var coins := PackedVector2Array([a, b, b + haut, a + haut])
	draw_polygon(coins, PackedColorArray([couleur.darkened(0.47), couleur.darkened(0.47),
		couleur.lightened(0.13), couleur]))
	for pli in range(1, 5):
		var point := a.lerp(b, float(pli) / 5.0)
		draw_line(point, point + haut, couleur.darkened(0.35 if pli % 2 == 0 else 0.14), 1.6, true)
	draw_line(a + haut, b + haut, OR.darkened(0.20), 4.0, true)
	draw_line(a + Vector2.UP * 8.0, b + Vector2.UP * 8.0, Color("#473041"), 7.0, true)
	if indice % 2 == 0:
		var lampe := a.lerp(b, 0.52) + haut * 0.77
		draw_circle(lampe, 10.0, Color(1.0, 0.67, 0.31, 0.15), true, -1.0, true)
		draw_circle(lampe, 4.0, Color("#f0ae62"), true, -1.0, true)
		draw_circle(lampe - Vector2(1.0, 1.0), 2.0, Color("#ffe4a2"), true, -1.0, true)

func _rebord(a: Vector2, b: Vector2) -> void:
	var bas := Vector2.DOWN * 13.0
	draw_colored_polygon(PackedVector2Array([a, b, b + bas, a + bas]), Color("#5b3435"))
	draw_line(a, b, Color("#ab7757"), 2.5, true)
