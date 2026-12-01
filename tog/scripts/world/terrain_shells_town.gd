extends "res://scripts/world/terrain_zone.gd"

const TAILLE_MONDE := Vector2i(4608, 3072)
const VOISINES := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const COULEUR_MER := Color("#29799d")
const COULEUR_OBSTACLE := Color("#a5886b")

@export var geometrie: NodePath

func dimensions_monde() -> Vector2:
	return Vector2(TAILLE_MONDE)

func preparer(sol: TileMapLayer, falaises: TileMapLayer, _paysage: Node2D) -> void:
	var terrain := get_node(geometrie)
	var taille := TAILLE_MONDE / TAILLE_CASE
	var carte := Image.create_empty(taille.x, taille.y, false, Image.FORMAT_RGB8)
	carte.fill(COULEUR_MER)
	var praticable := PackedByteArray()
	praticable.resize(taille.x * taille.y)

	# Les surfaces sont peintes dans leur ordre d'affichage, des terres aux chemins.
	for noeud in terrain.get_node("Surfaces").get_children():
		var surface := noeud as Polygon2D
		var couleur: Color = surface.get_meta("couleur_carte")
		_peindre_surface(carte, praticable, surface, couleur, surface.get_meta("praticable", false))
	for noeud in terrain.get_node("Obstacles").get_children():
		_peindre_surface(carte, praticable, noeud, COULEUR_OBSTACLE, false)

	sol.clear()
	falaises.clear()
	var domaine := Rect2i(Vector2i.ZERO, taille)
	for y in taille.y:
		for x in taille.x:
			var case_sol := Vector2i(x, y)
			if praticable[y * taille.x + x] != 0:
				sol.set_cell(case_sol, 0, Vector2i.ZERO)
				continue
			# Les obstacles physiques longent le sol, leur intérieur reste hors du graphe.
			for direction in VOISINES:
				var voisine: Vector2i = case_sol + direction
				if domaine.has_point(voisine) and praticable[voisine.y * taille.x + voisine.x] != 0:
					falaises.set_cell(case_sol, 0, Vector2i.ZERO)
					break
	apercu = ImageTexture.create_from_image(carte)

func _peindre_surface(carte: Image, praticable: PackedByteArray, surface: Polygon2D,
		couleur: Color, libre: bool) -> void:
	var groupe := surface.get_parent() as Node2D
	var transformation := groupe.transform * surface.transform.translated_local(surface.offset)
	var contour := transformation * surface.polygon
	if contour.is_empty():
		return
	var cadre := Rect2(contour[0], Vector2.ZERO)
	for sommet in contour:
		cadre = cadre.expand(sommet)
	var taille := carte.get_size()
	var debut := Vector2i(floor(cadre.position / TAILLE_CASE)).max(Vector2i.ZERO)
	var fin := Vector2i(ceil(cadre.end / TAILLE_CASE)).min(taille)
	for y in range(debut.y, fin.y):
		for x in range(debut.x, fin.x):
			var centre := (Vector2(x, y) + Vector2(0.5, 0.5)) * TAILLE_CASE
			if Geometry2D.is_point_in_polygon(centre, contour):
				carte.set_pixel(x, y, couleur)
				praticable[y * taille.x + x] = int(libre)
