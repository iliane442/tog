extends Button

const CLIC_EXPLORATION := preload("res://scripts/world/clic_exploration.gd")
const FOND := Color("#19262e")
const FOND_SURVOL := Color("#364a51")
const BORD := Color("#e0af66")
const BORD_SURVOL := Color("#fff1b1")
const POINTE := 10.0

var _ancre: Node2D
var _point_local: Vector2
var _decalage_vertical: float

func installer(ancre: Node2D, point_local: Vector2, libelle: String, action: Callable,
		decalage_vertical: float) -> void:
	_ancre = ancre
	_point_local = point_local
	_decalage_vertical = decalage_vertical
	text = libelle
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	process_priority = 120
	add_theme_font_size_override(&"font_size", 18)
	add_theme_color_override(&"font_color", Color("#fff2d6"))
	add_theme_color_override(&"font_hover_color", Color("#fff9e9"))
	add_theme_color_override(&"font_pressed_color", Color("#fff9e9"))
	add_theme_stylebox_override(&"normal", _style(FOND, BORD))
	add_theme_stylebox_override(&"hover", _style(FOND_SURVOL, BORD_SURVOL))
	add_theme_stylebox_override(&"pressed", _style(FOND_SURVOL.darkened(0.18), BORD_SURVOL))
	size = get_combined_minimum_size()
	pressed.connect(action)
	_ancre.tree_exiting.connect(queue_free)
	_actualiser_position()

func _process(_delta: float) -> void:
	_actualiser_position()

func _actualiser_position() -> void:
	visible = _ancre.is_visible_in_tree()
	# Les cartes en relief décalent le dessin sans déplacer la collision.
	var decalage: Vector2 = _ancre.get_meta(CLIC_EXPLORATION.DECALAGE, Vector2.ZERO)
	var point := _ancre.to_global(_point_local) + decalage
	var ecran := _ancre.get_canvas_transform() * point
	position = (ecran - Vector2(size.x * 0.5, size.y + POINTE + _decalage_vertical)).round()

func _draw() -> void:
	var centre := Vector2(size.x * 0.5, size.y - 2.0)
	var bord := BORD_SURVOL if is_hovered() else BORD
	var fond := FOND_SURVOL if is_hovered() else FOND
	if _decalage_vertical > 0.0:
		var pointe := centre + Vector2(0, POINTE + 2.0)
		draw_line(pointe, pointe + Vector2.DOWN * _decalage_vertical, bord, 1.5, true)
	draw_colored_polygon(PackedVector2Array([centre - Vector2(8, 0), centre + Vector2(8, 0),
		centre + Vector2(0, POINTE + 2.0)]), bord)
	draw_colored_polygon(PackedVector2Array([centre - Vector2(5, 1), centre + Vector2(5, -1),
		centre + Vector2(0, POINTE - 1.0)]), fond)

func _style(fond: Color, bord: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.border_color = bord
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.shadow_color = Color("#10171bc4")
	style.shadow_size = 3
	style.shadow_offset = Vector2(0, 2)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 5.0
	style.content_margin_bottom = 5.0
	return style
