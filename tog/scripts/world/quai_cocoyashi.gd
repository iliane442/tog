@tool
extends Node2D

const PLANCHES := "Planches du quai"
const BORDURE := 13.0
const HAUTEUR_PIEU := 52.0
const BOIS_SOMBRE := Color("#4c342b")
const BOIS_CLAIR := Color("#ac7549")
const CHANVRE := Color("#d4ae77")

@export var amarres: Array[PackedVector2Array] = []:
	set(valeur):
		amarres = valeur
		queue_redraw()
@onready var _pontons: TileMapLayer = $"../Pontons"

func _ready() -> void:
	_pontons.changed.connect(queue_redraw)
	queue_redraw()

func _draw() -> void:
	if not is_instance_valid(_pontons):
		return
	var quai: Dictionary[Vector2i, bool] = {}
	for cellule in _pontons.get_used_cells():
		var donnees := _pontons.get_cell_tile_data(cellule)
		if donnees != null and donnees.get_custom_data("materiau") == PLANCHES:
			quai[cellule] = true
	for cellule in quai:
		var centre := _pontons.map_to_local(cellule)
		var pointe := centre + Vector2(0, 32)
		# La caméra voit les deux faces avant des losanges.
		if not quai.has(cellule + Vector2i.RIGHT):
			_rive(centre + Vector2(64, 0), pointe, cellule.y % 2 == 0, Color("#895637"))
		if not quai.has(cellule + Vector2i.DOWN):
			_rive(pointe, centre - Vector2(64, 0), cellule.x % 2 == 0, Color("#684631"))
	for corde in amarres:
		if corde.size() < 2:
			continue
		draw_polyline(corde, Color("#43352b"), 5.0, true)
		draw_polyline(corde, CHANVRE, 2.5, true)

func _rive(a: Vector2, b: Vector2, sur_pieu: bool, teinte: Color) -> void:
	var bas := Vector2.DOWN * BORDURE
	var eau := Vector2.DOWN * (HAUTEUR_PIEU + 5.0)
	draw_colored_polygon(PackedVector2Array([a + bas, b + bas, b + eau, a + eau]),
		Color(0.06, 0.13, 0.14, 0.17))
	if sur_pieu:
		_pieu(a.lerp(b, 0.58))
	draw_colored_polygon(PackedVector2Array([a, b, b + bas, a + bas]), teinte)
	draw_line(a + Vector2.DOWN * 2.0, b + Vector2.DOWN * 2.0, BOIS_CLAIR, 2.0, true)
	draw_line(a + bas, b + bas, BOIS_SOMBRE, 3.0, true)
	var rivet := a.lerp(b, 0.56) + Vector2.DOWN * 7.0
	draw_circle(rivet, 2.3, BOIS_SOMBRE, true, -1.0, true)

func _pieu(haut: Vector2) -> void:
	var pied := haut + Vector2.DOWN * HAUTEUR_PIEU
	var remous := PackedVector2Array()
	for i in range(9):
		var angle := PI * float(i) / 8.0
		remous.append(pied + Vector2(cos(angle) * 17.0, sin(angle) * 5.0))
	draw_polyline(remous, Color("#9ccbcb86"), 1.8, true)
	draw_line(haut, pied, BOIS_SOMBRE, 13.0)
	draw_line(haut - Vector2(3, -6), pied - Vector2(3, 5), BOIS_CLAIR, 4.0)
