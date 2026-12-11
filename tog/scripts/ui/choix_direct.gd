extends VBoxContainer

signal item_selected(index: int)

@export var boutons := false
@export var recherche := false
@export var hauteur_liste := 96.0
@export var libelle_recherche := "Rechercher dans la liste"

var item_count: int:
	get:
		return _options.size()
var selected: int:
	get:
		return _selection

var _options: Array[Dictionary] = []
var _selection := -1
var _rangee: HFlowContainer
var _groupe: ButtonGroup
var _boutons: Array[Button] = []
var _liste: ItemList
var _lignes: Dictionary[int, int] = {}
var _champ: LineEdit
var _aucun_resultat: Label


func _ready() -> void:
	_creer_interface()


func add_item(libelle: String, id := -1) -> void:
	_ajouter(libelle, id, null)


func add_icon_item(icone: Texture2D, libelle: String) -> void:
	_ajouter(libelle, -1, icone)


func _ajouter(libelle: String, id: int, icone: Texture2D) -> void:
	_creer_interface()
	var index := item_count
	_options.append({"texte": libelle, "id": index if id == -1 else id, "icone": icone})
	if boutons:
		var bouton := Button.new()
		bouton.text = libelle
		bouton.icon = icone
		bouton.toggle_mode = true
		bouton.button_group = _groupe
		bouton.custom_minimum_size.y = 30.0
		bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		bouton.add_theme_font_size_override("font_size", 15)
		bouton.pressed.connect(_choisir.bind(index))
		_rangee.add_child(bouton)
		_boutons.append(bouton)
	else:
		var terme := _champ.text.strip_edges().to_lower() if _champ != null else ""
		if terme.is_empty() or libelle.to_lower().contains(terme):
			_ajouter_ligne(index)
			_aucun_resultat.hide()
	if item_count == 1 and (boutons or _lignes.has(index)):
		select(0)


func clear() -> void:
	_options.clear()
	_selection = -1
	if _rangee != null:
		for bouton in _boutons:
			_rangee.remove_child(bouton)
			bouton.queue_free()
		_boutons.clear()
	if _liste != null:
		_liste.clear()
		_lignes.clear()
		_aucun_resultat.hide()
	if _champ != null:
		_champ.clear()


func select(index: int) -> void:
	_selection = index if index >= 0 and index < item_count else -1
	if boutons:
		if _selection >= 0:
			_boutons[_selection].button_pressed = true
		elif _groupe != null:
			var affiche := _groupe.get_pressed_button()
			if affiche != null:
				affiche.button_pressed = false
	elif _liste != null:
		if _lignes.has(_selection):
			_liste.select(_lignes[_selection])
		else:
			_liste.deselect_all()


func get_item_text(index: int) -> String:
	return str(_options[index]["texte"])


func set_item_metadata(index: int, valeur: Variant) -> void:
	_options[index]["metadata"] = valeur


func get_item_metadata(index: int) -> Variant:
	return _options[index].get("metadata")


func get_selected_metadata() -> Variant:
	return get_item_metadata(_selection) if _selection >= 0 else null


func get_selected_id() -> int:
	return int(_options[_selection]["id"]) if _selection >= 0 else -1


func set_item_tooltip(index: int, libelle: String) -> void:
	_options[index]["infobulle"] = libelle
	if boutons:
		_boutons[index].tooltip_text = libelle
	elif _lignes.has(index):
		_liste.set_item_tooltip(_lignes[index], libelle)


func _choisir(index: int) -> void:
	select(index)
	item_selected.emit(_selection)


func _creer_interface() -> void:
	if _rangee != null or _liste != null:
		return
	if boutons:
		_groupe = ButtonGroup.new()
		_rangee = HFlowContainer.new()
		_rangee.add_theme_constant_override("h_separation", 6)
		_rangee.add_theme_constant_override("v_separation", 4)
		add_child(_rangee)
		return

	if recherche:
		_champ = LineEdit.new()
		_champ.placeholder_text = libelle_recherche
		_champ.accessibility_name = libelle_recherche
		_champ.clear_button_enabled = true
		_champ.text_changed.connect(_filtrer)
		add_child(_champ)
	_liste = ItemList.new()
	_liste.custom_minimum_size.y = hauteur_liste
	_liste.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_liste.fixed_icon_size = Vector2i(22, 22)
	_liste.add_theme_constant_override("v_separation", 5)
	_liste.item_selected.connect(_choisir_ligne)
	add_child(_liste)
	_aucun_resultat = Label.new()
	_aucun_resultat.text = "Aucun résultat"
	_aucun_resultat.hide()
	add_child(_aucun_resultat)


func _ajouter_ligne(index: int) -> void:
	var option := _options[index]
	var ligne := _liste.add_item(str(option["texte"]), option["icone"] as Texture2D)
	_lignes[index] = ligne
	_liste.set_item_metadata(ligne, index)
	_liste.set_item_tooltip(ligne, str(option.get("infobulle", option["texte"])))


func _choisir_ligne(ligne: int) -> void:
	_choisir(int(_liste.get_item_metadata(ligne)))


func _filtrer(texte: String) -> void:
	_liste.clear()
	_lignes.clear()
	var terme := texte.strip_edges().to_lower()
	for index in item_count:
		if terme.is_empty() or get_item_text(index).to_lower().contains(terme):
			_ajouter_ligne(index)
	_aucun_resultat.visible = _lignes.is_empty()
	if _selection >= 0 and not _lignes.has(_selection):
		select(-1)
		item_selected.emit(-1)
	else:
		select(_selection)
