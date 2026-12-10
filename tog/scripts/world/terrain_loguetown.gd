@tool
extends "res://scripts/world/terrain_zone.gd"

const SOL_URBAIN := preload("res://assets/shaders/sol_loguetown.gdshader")
const MER := preload("res://assets/world/orange_town/isometrique/tuiles/mer.png")
const ROCHE := preload("res://assets/world/orange_town/isometrique/tuiles/calcaire.png")
const PAVES := preload("res://assets/world/loguetown/sols/paves_de_rue.png")
const DALLES := preload("res://assets/world/loguetown/sols/dalles_de_trottoir.png")
const PLACE := preload("res://assets/world/orange_town/isometrique/tuiles/paves.png")
const PARC := preload("res://assets/world/orange_town/isometrique/tuiles/herbe.png")
const BOIS := preload("res://assets/world/orange_town/isometrique/tuiles/bois.png")
const CODES_VILLE := "~#rtpcqv+"
const TEINTES_CARTE := [
	Color("#25708b"), Color("#827975"), Color("#bca58b"),
	Color("#e4cbaa"), Color("#e5be8d"), Color("#b5a48a"),
	Color("#cabfb0"), Color("#647d4e"), Color("#9b633c"),
]
const CARDINALES := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

@export var origine_case := Vector2i.ZERO

var _carte_ville: Image
var _donnees_sol: Image

func origine_monde() -> Vector2:
	return Vector2(origine_case * TAILLE_CASE)

func position_sur_minicarte(point: Vector2) -> Vector2:
	return point - origine_monde()

func preparer(sol: TileMapLayer, falaises: TileMapLayer, paysage: Node2D) -> void:
	var codes := _construire_textures()
	if codes.is_empty():
		return
	var batiments := emprises_decors.duplicate()
	for sprite in paysage.find_children("*", "Sprite2D", true, false):
		if sprite.has_meta(&"emprise_urbaine"):
			var emprise: Rect2i = sprite.get_meta(&"emprise_urbaine")
			emprise.position += sol.local_to_map(sol.to_local(sprite.global_position))
			batiments.append(emprise)
	var obstacles: Dictionary[Vector2i, bool] = {}
	var domaine := Rect2i(origine_case, _dimensions)
	for emprise in batiments:
		var zone: Rect2i = domaine.intersection(emprise)
		for y in range(zone.position.y, zone.end.y):
			for x in range(zone.position.x, zone.end.x):
				var cellule := Vector2i(x, y)
				obstacles[cellule] = true
				var indice := cellule - origine_case
				if codes[_index(indice)] >= 2:
					_carte_ville.set_pixelv(indice, Color("#896b5b"))
					_donnees_sol.set_pixelv(indice, Color(codes[_index(indice)] / 8.0, 1, 0))
	sol.clear()
	falaises.clear()
	for y in _dimensions.y:
		for x in _dimensions.x:
			var indice := Vector2i(x, y)
			var cellule := origine_case + indice
			if codes[_index(indice)] >= 2 and not obstacles.has(cellule):
				sol.set_cell(cellule, 0, Vector2i.ZERO)
			elif obstacles.has(cellule) or _longe_terre(indice, codes):
				falaises.set_cell(cellule, 0, Vector2i.ZERO)
	apercu = ImageTexture.create_from_image(_carte_ville)
	(material as ShaderMaterial).set_shader_parameter("donnees", ImageTexture.create_from_image(_donnees_sol))

func _longe_terre(indice: Vector2i, codes: PackedByteArray) -> bool:
	var cadre := Rect2i(Vector2i.ZERO, _dimensions)
	for cote: Vector2i in CARDINALES:
		var voisine := indice + cote
		if cadre.has_point(voisine) and codes[_index(voisine)] >= 2:
			return true
	return false

func _construire_textures() -> PackedByteArray:
	if plan.is_empty():
		return PackedByteArray()
	_dimensions = Vector2i(plan[0].length(), plan.size())
	var codes := PackedByteArray()
	codes.resize(_dimensions.x * _dimensions.y)
	_carte_ville = Image.create_empty(_dimensions.x, _dimensions.y, false, Image.FORMAT_RGB8)
	_donnees_sol = Image.create_empty(_dimensions.x, _dimensions.y, false, Image.FORMAT_RGB8)
	for y in _dimensions.y:
		for x in _dimensions.x:
			var indice := Vector2i(x, y)
			var id := maxi(CODES_VILLE.find(plan[y][x]), 0)
			codes[_index(indice)] = id
			_donnees_sol.set_pixelv(indice, Color(id / 8.0, 0, 0))
			_carte_ville.set_pixelv(indice, TEINTES_CARTE[id])
	var sol := ShaderMaterial.new()
	sol.shader = SOL_URBAIN
	sol.set_shader_parameter("donnees", ImageTexture.create_from_image(_donnees_sol))
	sol.set_shader_parameter("origine", origine_monde())
	sol.set_shader_parameter("mer", MER)
	sol.set_shader_parameter("roche", ROCHE)
	sol.set_shader_parameter("paves", PAVES)
	sol.set_shader_parameter("dalles", DALLES)
	sol.set_shader_parameter("place", PLACE)
	sol.set_shader_parameter("parc", PARC)
	sol.set_shader_parameter("bois", BOIS)
	material = sol
	queue_redraw()
	return codes

func _draw() -> void:
	draw_rect(Rect2(origine_monde(), dimensions_monde()).grow(marge_mer), Color.WHITE)
