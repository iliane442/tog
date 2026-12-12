extends PanelContainer

const CASE_VIERGE := preload("res://assets/ui/planches/sorts_case_vierge.png")
const CASE_SELECTION := preload("res://assets/ui/planches/sorts_case_selection.png")
const ICONES_SORTS := preload("res://scripts/ui/icones_sorts.gd")

var _cases: Array[TextureButton] = []
var _icones: Array[TextureRect] = []
var _raccourcis: Array[Label] = []

func _ready() -> void:
	var cadre := StyleBoxFlat.new()
	cadre.bg_color = Color("#281811")
	cadre.border_color = Color("#a56d2c")
	cadre.set_border_width_all(3)
	cadre.set_corner_radius_all(12)
	cadre.content_margin_left = 12
	cadre.content_margin_right = 12
	cadre.content_margin_top = 5
	cadre.content_margin_bottom = 5
	add_theme_stylebox_override("panel", cadre)

	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 6)
	add_child(colonne)
	var titre := Label.new()
	titre.text = "Barre de sorts · Glisse un sort vers un emplacement"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 19)
	titre.add_theme_color_override("font_color", Color("#ffe4b2"))
	colonne.add_child(titre)
	var rangee := HBoxContainer.new()
	rangee.alignment = BoxContainer.ALIGNMENT_CENTER
	rangee.add_theme_constant_override("separation", 6)
	colonne.add_child(rangee)
	for index in Personnage.TAILLE_BARRE_SORTS:
		var bouton := TextureButton.new()
		bouton.texture_normal = CASE_VIERGE
		bouton.texture_hover = CASE_SELECTION
		bouton.texture_pressed = CASE_SELECTION
		bouton.texture_focused = CASE_SELECTION
		bouton.ignore_texture_size = true
		bouton.stretch_mode = TextureButton.STRETCH_SCALE
		bouton.custom_minimum_size = Vector2(54, 54)
		bouton.pressed.connect(_retirer_sort.bind(index))
		bouton.set_drag_forwarding(_glisser_sort.bind(index),
			_peut_deposer_sort.bind(index), _deposer_sort.bind(index))
		rangee.add_child(bouton)
		_cases.append(bouton)

		var icone := TextureRect.new()
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icone.anchor_left = 0.14
		icone.anchor_top = 0.14
		icone.anchor_right = 0.86
		icone.anchor_bottom = 0.86
		bouton.add_child(icone)
		_icones.append(icone)

		var raccourci := Label.new()
		raccourci.set_anchors_preset(Control.PRESET_FULL_RECT)
		raccourci.offset_right = -5
		raccourci.offset_bottom = -3
		raccourci.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		raccourci.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		raccourci.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		raccourci.mouse_filter = Control.MOUSE_FILTER_IGNORE
		raccourci.add_theme_font_size_override("font_size", 14)
		raccourci.add_theme_color_override("font_color", Color("#fff1cc"))
		raccourci.add_theme_color_override("font_outline_color", Color("#261810"))
		raccourci.add_theme_constant_override("outline_size", 5)
		bouton.add_child(raccourci)
		_raccourcis.append(raccourci)
	Personnage.barre_sorts_modifiee.connect(actualiser)
	Touches.touches_modifiees.connect(actualiser)
	actualiser()

func adapter_taille_cases(taille: float) -> void:
	for index in _cases.size():
		_cases[index].custom_minimum_size = Vector2.ONE * taille
		_raccourcis[index].add_theme_font_size_override("font_size", roundi(taille * 0.26))

func actualiser() -> void:
	for index in _cases.size():
		var id := Personnage.sort_dans_emplacement(index)
		var sort: Dictionary = Personnage.sorts.get(id, {})
		var touche := Touches.libelle_action("sort_%d" % (index + 1))
		var bouton := _cases[index]
		_raccourcis[index].text = touche if touche != "aucune" else ""
		if sort.is_empty():
			_icones[index].texture = null
			bouton.accessibility_name = "Emplacement %d, vide" % (index + 1)
			bouton.tooltip_text = "Emplacement %d · Touche %s\nDépose un sort ici." % [index + 1, touche]
			bouton.mouse_default_cursor_shape = Control.CURSOR_ARROW
		else:
			_icones[index].texture = ICONES_SORTS.pour_sort(id, str(sort.get("type", "")))
			bouton.accessibility_name = "%s, emplacement %d" % [sort.get("nom", "Sort"), index + 1]
			bouton.tooltip_text = "%s · Touche %s\nGlisse pour déplacer. Clique pour retirer." % [
				sort.get("nom", "Sort"), touche]
			bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

static func commencer_glisser(source: Control, id: String, texture: Texture2D) -> Dictionary:
	var apercu := TextureRect.new()
	apercu.texture = texture
	apercu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	apercu.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	apercu.size = Vector2(48, 48)
	apercu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	source.set_drag_preview(apercu)
	return {"sort_barre": id}

func _glisser_sort(_position: Vector2, index: int) -> Variant:
	var id := Personnage.sort_dans_emplacement(index)
	if id.is_empty():
		return null
	return commencer_glisser(_cases[index], id, _icones[index].texture)

func _peut_deposer_sort(_position: Vector2, donnees: Variant, index: int) -> bool:
	if not donnees is Dictionary:
		return false
	var id: Variant = donnees.get("sort_barre")
	return id is String and not id.is_empty() and id != Personnage.sort_dans_emplacement(index)

func _deposer_sort(_position: Vector2, donnees: Variant, index: int) -> void:
	Personnage.placer_sort_barre(donnees["sort_barre"], index)

func _retirer_sort(index: int) -> void:
	Personnage.retirer_sort_barre(Personnage.sort_dans_emplacement(index))
