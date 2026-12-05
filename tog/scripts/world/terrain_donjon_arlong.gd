@tool
extends "res://scripts/world/terrain_manoir_kaya.gd"

const EAU := preload("res://assets/world/syrup_village/tuiles/mer.png")

@export var parquet := false
@export var tapis: Array[Rect2] = []
@export var teinte_tapis := Color("#25535a")

func _draw() -> void:
	if plan.is_empty():
		return
	draw_rect(Rect2(-4800, -4800, 11200, 11200), Color("#101720"))
	for y in plan.size():
		for x in plan[y].length():
			if plan[y][x] == "=":
				_dessiner_tuile(x, y)
			elif plan[y][x] == "~":
				_dessiner_eau(x, y)
	for cadre in tapis:
		_tapis(cadre, teinte_tapis, true)
	draw_set_transform_matrix(PROJECTION.affine_inverse())
	_ombres_du_mobilier()
	for y in plan.size():
		for x in plan[y].length():
			if plan[y][x] == "=":
				_dessiner_bords(x, y)

func _libre(x: int, y: int) -> bool:
	# Les bords de la citerne forment une margelle. Le plan de navigation conserve l'eau.
	return y >= 0 and y < plan.size() and x >= 0 and x < plan[y].length() and plan[y][x] in "=~"

func _dessiner_tuile(x: int, y: int) -> void:
	var cadre := Rect2(Vector2(x, y) * TAILLE_CASE, Vector2.ONE * TAILLE_CASE)
	var contour := _coins(cadre)
	var uv := PackedVector2Array()
	for point in contour:
		uv.append(point / 196.0)
	var teinte := Color("#a28164") if parquet else Color("#768896")
	if (x + y) % 2 == 0:
		teinte = teinte.lightened(0.055)
	draw_polygon(contour, PackedColorArray([teinte]), uv, BOIS if parquet else DALLES)
	if not parquet:
		draw_rect(cadre, Color("#24394648"), false, 1.0)

func _dessiner_eau(x: int, y: int) -> void:
	var cadre := Rect2(Vector2(x, y) * TAILLE_CASE, Vector2.ONE * TAILLE_CASE)
	var contour := _coins(cadre)
	var uv := PackedVector2Array()
	for point in contour:
		uv.append(point / 182.0)
	draw_polygon(contour, PackedColorArray([Color("#394e6d")]), uv, EAU)
	var voisines: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
	for bord in voisines.size():
		var voisine := Vector2i(x, y) + voisines[bord]
		if not super._libre(voisine.x, voisine.y):
			continue
		var a := contour[bord]
		var b := contour[(bord + 1) % contour.size()]
		draw_line(a, b, Color("#45545c"), 11.0, true)
		draw_line(a, b, Color("#9ea7a1"), 3.0, true)
