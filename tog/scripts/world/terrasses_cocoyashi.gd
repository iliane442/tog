@tool
extends Node2D

const PIERRE := preload("res://assets/world/syrup_village/tuiles/calcaire.png")
const PAVES := preload("res://assets/world/syrup_village/tuiles/paves.png")
const COTE_CASE := 64.0
const PAS_MARCHE := 8
const TERRASSES := [
	[Rect2i(14, 26, 13, 9), 44.0, [
		[Rect2i(22, 34, 2, 2), Vector2.DOWN], [Rect2i(26, 28, 2, 2), Vector2.RIGHT]]],
	[Rect2i(30, 23, 14, 9), 40.0, [
		[Rect2i(34, 31, 2, 2), Vector2.DOWN], [Rect2i(43, 25, 2, 2), Vector2.RIGHT]]],
	[Rect2i(28, 8, 11, 8), 36.0, [
		[Rect2i(31, 15, 2, 2), Vector2.DOWN], [Rect2i(38, 10, 2, 2), Vector2.RIGHT]]],
	[Rect2i(61, 5, 14, 9), 56.0, [
		[Rect2i(66, 13, 2, 2), Vector2.DOWN], [Rect2i(74, 9, 2, 2), Vector2.RIGHT]]],
	[Rect2i(84, 5, 11, 10), 44.0, [
		[Rect2i(84, 13, 2, 2), Vector2.DOWN], [Rect2i(94, 10, 2, 2), Vector2.RIGHT]]],
]

var _dessus: Array[TileMapLayer] = []
@onready var _sol: TileMapLayer = $"../Sol"

func _ready() -> void:
	_sol.changed.connect(_reconstruire)
	_reconstruire()

func est_muret(cellule: Vector2i) -> bool:
	for terrasse: Array in TERRASSES:
		var cadre: Rect2i = terrasse[0]
		if cadre.has_point(cellule):
			return not cadre.grow(-1).has_point(cellule) and not _est_escalier(cellule, terrasse[2])
		for escalier: Array in terrasse[2]:
			if cellule in _joues(escalier[0], escalier[1]):
				return true
	return false

func hauteur(cellule: Vector2) -> float:
	for terrasse: Array in TERRASSES:
		for escalier: Array in terrasse[2]:
			var cadre := Rect2(escalier[0])
			if cadre.has_point(cellule):
				var axe: Vector2 = escalier[1]
				var fraction := (cadre.end - cellule).dot(axe) / cadre.size.dot(axe)
				return terrasse[1] * fraction
		if Rect2(terrasse[0]).has_point(cellule):
			return terrasse[1]
	return 0.0

func cellule_depuis_clic(affichee: Vector2) -> Vector2:
	var selection := affichee
	var elevation := 0.0
	for terrasse: Array in TERRASSES:
		var haut: float = terrasse[1]
		var candidat := affichee + Vector2.ONE * (haut / COTE_CASE)
		if haut > elevation and is_equal_approx(hauteur(candidat), haut):
			selection = candidat
			elevation = haut
		for escalier: Array in terrasse[2]:
			var cadre := Rect2(escalier[0])
			var axe: Vector2 = escalier[1]
			var longueur := cadre.size.dot(axe)
			var pente := haut / (COTE_CASE * longueur)
			var levee := (cadre.end - affichee).dot(axe) * pente / (1.0 + pente)
			candidat = affichee + Vector2.ONE * levee
			if levee * COTE_CASE > elevation and cadre.has_point(candidat):
				selection = candidat
				elevation = levee * COTE_CASE
	return selection

func _est_escalier(cellule: Vector2i, escaliers: Array) -> bool:
	for escalier: Array in escaliers:
		var cadre: Rect2i = escalier[0]
		if cadre.has_point(cellule):
			return true
	return false

func _joues(cadre: Rect2i, axe: Vector2) -> Array[Vector2i]:
	var sortie := Vector2i(axe)
	var cote := Vector2i(sortie.y, sortie.x)
	var pied := cadre.position + (cadre.size - Vector2i.ONE) * sortie
	return [pied - cote, pied + cote * cadre.size]

func _palier_haut(cellule: Vector2i, escaliers: Array) -> bool:
	for escalier: Array in escaliers:
		var cadre: Rect2i = escalier[0]
		var axe := Vector2i(escalier[1])
		var palier := Rect2i(cadre.position - axe, cadre.size - axe)
		if palier.has_point(cellule):
			return true
	return false

func _reconstruire() -> void:
	if _sol.tile_set == null:
		return
	for couche in _dessus:
		couche.clear()
	for i in TERRASSES.size():
		var terrasse: Array = TERRASSES[i]
		var cadre: Rect2i = terrasse[0]
		if i >= _dessus.size():
			var nouvelle := TileMapLayer.new()
			nouvelle.collision_enabled = false
			nouvelle.navigation_enabled = false
			nouvelle.position.y = -terrasse[1]
			nouvelle.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_dessus.append(nouvelle)
			add_child(nouvelle)
		var couche := _dessus[i]
		couche.tile_set = _sol.tile_set
		for y in range(cadre.position.y, cadre.end.y):
			for x in range(cadre.position.x, cadre.end.x):
				var cellule := Vector2i(x, y)
				var donnees := _sol.get_cell_tile_data(cellule)
				if not _est_escalier(cellule, terrasse[2]) and donnees != null and donnees.get_custom_data("praticable"):
					var pave := not cadre.grow(-1).has_point(cellule) or _palier_haut(cellule, terrasse[2])
					var atlas := Vector2i(2, 0) if pave else _sol.get_cell_atlas_coords(cellule)
					couche.set_cell(cellule, 0, atlas)
	queue_redraw()

func _draw() -> void:
	for terrasse: Array in TERRASSES:
		var cadre: Rect2i = terrasse[0]
		var haut: float = terrasse[1]
		var escaliers: Array = terrasse[2]
		for x in range(cadre.position.x, cadre.end.x):
			var cellule := Vector2i(x, cadre.end.y - 1)
			if not _est_escalier(cellule, escaliers):
				_facade(_sommet(Vector2(x, cadre.end.y)), _sommet(Vector2(x + 1, cadre.end.y)),
					haut, Color("#bdad91"))
		for y in range(cadre.position.y, cadre.end.y):
			var cellule := Vector2i(cadre.end.x - 1, y)
			if not _est_escalier(cellule, escaliers):
				_facade(_sommet(Vector2(cadre.end.x, y + 1)), _sommet(Vector2(cadre.end.x, y)),
					haut, Color("#a49b88"))
		for escalier: Array in escaliers:
			_marches(Rect2(escalier[0]), escalier[1], haut)
			for cellule in _joues(escalier[0], escalier[1]):
				_chevet(Vector2(cellule), haut * 0.48)

func _sommet(cellule: Vector2) -> Vector2:
	# Les coins utilisent le même repère que les losanges du TileMap.
	return Vector2(1.0 + cellule.x - cellule.y, (cellule.x + cellule.y) * 0.5) * COTE_CASE

func _facade(a: Vector2, b: Vector2, haut: float, teinte: Color) -> void:
	var levee := Vector2.UP * haut
	var contour := PackedVector2Array([a + levee, b + levee, b, a])
	var uv := PackedVector2Array([Vector2.ZERO, Vector2(0.73, 0), Vector2(0.73, 0.55), Vector2(0, 0.55)])
	var sombre := teinte.darkened(0.40)
	draw_polygon(contour, PackedColorArray([teinte, teinte, sombre, sombre]), uv, PIERRE)
	draw_line(a + levee, b + levee, Color("#ded2b6"), 2.0)
	draw_line(a, b, Color("#4b4d34"), 2.0)

func _chevet(pied: Vector2, haut: float) -> void:
	var a := _sommet(pied)
	var b := _sommet(pied + Vector2.RIGHT)
	var c := _sommet(pied + Vector2.ONE)
	var d := _sommet(pied + Vector2.DOWN)
	_facade(b, c, haut, Color("#a49b88"))
	_facade(c, d, haut, Color("#bdad91"))
	var levee := Vector2.UP * haut
	var uv := PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN])
	draw_polygon(PackedVector2Array([a + levee, b + levee, c + levee, d + levee]),
		PackedColorArray([Color("#cec0a3")]), uv, PIERRE)

func _marches(cadre: Rect2, axe: Vector2, haut: float) -> void:
	var largeur := Vector2(0, cadre.size.y) if axe.x > 0 else Vector2(cadre.size.x, 0)
	var pied := cadre.position + axe * cadre.size.dot(axe)
	var avance := axe * 0.48
	var seuil := PackedVector2Array([_sommet(pied), _sommet(pied + largeur),
		_sommet(pied + largeur + avance), _sommet(pied + avance)])
	var uv_palier := PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN])
	draw_polygon(seuil, PackedColorArray([Color("#cec0a3")]), uv_palier, PAVES)
	var pas := axe * cadre.size.dot(axe) / float(PAS_MARCHE)
	var descente := haut / float(PAS_MARCHE)
	for i in PAS_MARCHE:
		var debut := cadre.position + pas * i
		var a := _sommet(debut)
		var b := _sommet(debut + largeur)
		var c := _sommet(debut + largeur + pas)
		var d := _sommet(debut + pas)
		var niveau := haut - descente * i
		var decalage := Vector2.UP * niveau
		_facade(b, c, niveau, Color("#b2a488"))
		_facade(d + Vector2.UP * (niveau - descente), c + Vector2.UP * (niveau - descente),
			descente, Color("#94846c"))
		var uv := PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2(1, 0.14), Vector2(0, 0.14)])
		draw_polygon(PackedVector2Array([a + decalage, b + decalage, c + decalage, d + decalage]),
			PackedColorArray([Color("#cec0a3")]), uv, PIERRE)
		draw_line(d + decalage, c + decalage, Color("#efe1bf"), 2.0)
