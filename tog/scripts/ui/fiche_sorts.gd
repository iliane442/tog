class_name FicheSorts
extends Control

signal fermeture_demandee
signal action_sort_demandee(id: String)

const BARRE_SORTS := preload("res://scripts/ui/barre_sorts.gd")
const SORTS_CLASSE := preload("res://scripts/combat/sorts_classe.gd")
const FOND_SORTS := preload("res://assets/ui/planches/catalogue_sorts.png")
const CASE_VIERGE := preload("res://assets/ui/planches/sorts_case_vierge.png")
const CASE_SELECTION := preload("res://assets/ui/planches/sorts_case_selection.png")
const BOUTON_FERMER := preload("res://assets/ui/planches/sorts_bouton_fermer.png")
const ICONE_CADENAS := preload("res://addons/pixel_ui_fantasy/icons/lock.png")
const ICONE_EQUIPE := preload("res://addons/pixel_ui_fantasy/icons/check.png")
const ICONES_SORTS := preload("res://scripts/ui/icones_sorts.gd")
const ILLUSTRATIONS_SORTS := {
	"Haki du Roi": preload("res://assets/ui/planches/fiche_haki.png"),
	"ShakuShaku": preload("res://assets/ui/planches/fiche_lames.png"),
	"Kuro Kabuto": preload("res://assets/ui/planches/fiche_kabuto.png"),
}
const LIBELLES_TYPES := {
	"attack": "Attaque",
	"heal": "Soutien",
	"defense": "Défense",
	"buff": "Renfort",
	"debuff": "Affaiblissement",
	"control": "Contrôle",
}
var _recherche: LineEdit
var _filtres: Dictionary = {}
var _zone_grille: Panel
var _defilement: ScrollContainer
var _grille: GridContainer
var _message_vide: Label
var _panneau_detail: PanelContainer
var _icone_detail: TextureRect
var _nom_detail: Label
var _metriques_detail: Label
var _stats_detail: Label
var _effet_detail: Label
var _etat_detail: Label
var _bouton_action: Button
var _bouton_retour: Button
var _bouton_fermer: TextureButton
var _barre_sorts: BARRE_SORTS
var _boutons_sorts: Dictionary = {}
var _badges_sorts: Dictionary = {}
var _etats_sorts: Dictionary = {}
var _selection: String = ""
var _filtre: String = "tous"
var _mode_compact := false
var _ouverture_detail_compacte := false
var _echelle := 1.0
var _taille_case := 54.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_construire_page()
	get_viewport().size_changed.connect(_adapter_disposition_differe)
	call_deferred("_adapter_disposition")

func _construire_page() -> void:
	var fond := TextureRect.new()
	fond.texture = FOND_SORTS
	fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fond.stretch_mode = TextureRect.STRETCH_SCALE
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)

	_zone_grille = Panel.new()
	_zone_grille.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_zone_grille.add_theme_stylebox_override(
		"panel", _stylebox(Color("#281811"), Color("#a56d2c"), 12, 3))
	add_child(_zone_grille)
	_message_vide = Label.new()
	_message_vide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_vide.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_message_vide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_message_vide.add_theme_color_override("font_color", Color("#ffe4b2"))
	_message_vide.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_zone_grille.add_child(_message_vide)

	_defilement = ScrollContainer.new()
	_defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_defilement.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_defilement.follow_focus = true
	_defilement.focus_mode = Control.FOCUS_ALL
	_defilement.position = Vector2(83, 160)
	_defilement.size = Vector2(742, 514)
	_defilement.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_defilement)

	_grille = GridContainer.new()
	_grille.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grille.add_theme_constant_override("h_separation", 4)
	_grille.add_theme_constant_override("v_separation", 4)
	_defilement.add_child(_grille)

	_construire_recherche_et_filtres()
	_construire_fiche()
	_barre_sorts = BARRE_SORTS.new()
	add_child(_barre_sorts)
	_construire_boutons_page()

func _construire_recherche_et_filtres() -> void:
	_recherche = LineEdit.new()
	_recherche.position = Vector2(145, 103)
	_recherche.size = Vector2(242, 34)
	_recherche.placeholder_text = "Rechercher un sort..."
	_recherche.clear_button_enabled = true
	_recherche.add_theme_font_size_override("font_size", 17)
	_recherche.add_theme_color_override("font_color", Color("#321d16"))
	_recherche.add_theme_color_override("font_placeholder_color", Color("#76543a"))
	_recherche.add_theme_stylebox_override(
		"normal", _stylebox(Color("#f0d7a8"), Color("#70401c"), 6, 2))
	_recherche.add_theme_stylebox_override(
		"focus", _stylebox(Color("#f7e6bf"), Color("#d8a34c"), 6, 2))
	_recherche.text_changed.connect(_sur_recherche_modifiee)
	add_child(_recherche)

	var groupe := ButtonGroup.new()
	var definitions := [
		{"id": "tous", "nom": "Tous", "rect": Rect2(411, 100, 164, 40)},
		{"id": "attaque", "nom": "Attaque", "rect": Rect2(579, 100, 166, 40)},
		{"id": "soutien", "nom": "Soutien", "rect": Rect2(749, 100, 160, 40)},
	]
	for definition: Dictionary in definitions:
		var bouton := Button.new()
		bouton.position = definition["rect"].position
		bouton.size = definition["rect"].size
		bouton.text = str(definition["nom"])
		bouton.toggle_mode = true
		bouton.button_group = groupe
		bouton.focus_mode = Control.FOCUS_ALL
		bouton.add_theme_font_size_override("font_size", 19)
		bouton.add_theme_color_override("font_color", Color("#321d16"))
		bouton.add_theme_color_override("font_hover_color", Color("#4b231b"))
		bouton.add_theme_stylebox_override(
			"normal", _stylebox(Color("#f0d7a8"), Color("#70401c"), 7, 2))
		bouton.add_theme_stylebox_override(
			"hover", _stylebox(Color("#f8e6bd"), Color("#a85a28"), 7, 2))
		bouton.add_theme_stylebox_override(
			"pressed", _stylebox(Color("#9f2d27"), Color("#f1bd56"), 7, 3))
		bouton.add_theme_color_override("font_pressed_color", Color("#fff0c9"))
		bouton.accessibility_name = "Filtrer les sorts : %s" % str(definition["nom"])
		bouton.pressed.connect(_choisir_filtre.bind(str(definition["id"])))
		_filtres[str(definition["id"])] = bouton
		add_child(bouton)
	_filtres["tous"].button_pressed = true

func _construire_fiche() -> void:
	_panneau_detail = PanelContainer.new()
	_panneau_detail.add_theme_stylebox_override(
		"panel", _stylebox(Color("#efd5a2"), Color("#85501f"), 12, 3))
	_panneau_detail.position = Vector2(860, 153)
	_panneau_detail.size = Vector2(252, 535)
	add_child(_panneau_detail)

	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 9)
	_panneau_detail.add_child(colonne)

	var entete := HBoxContainer.new()
	entete.add_theme_constant_override("separation", 10)
	_icone_detail = TextureRect.new()
	_icone_detail.custom_minimum_size = Vector2(66, 66)
	_icone_detail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icone_detail.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icone_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	entete.add_child(_icone_detail)
	_nom_detail = Label.new()
	_nom_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_nom_detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_nom_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_nom_detail.add_theme_font_size_override("font_size", 25)
	_nom_detail.add_theme_color_override("font_color", Color("#321d16"))
	entete.add_child(_nom_detail)
	colonne.add_child(entete)

	_metriques_detail = Label.new()
	_metriques_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_metriques_detail.add_theme_font_size_override("font_size", 15)
	_metriques_detail.add_theme_color_override("font_color", Color("#6a3022"))
	colonne.add_child(_metriques_detail)

	_stats_detail = Label.new()
	_stats_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stats_detail.add_theme_font_size_override("font_size", 15)
	_stats_detail.add_theme_color_override("font_color", Color("#5c3c21"))
	colonne.add_child(_stats_detail)

	var separateur := HSeparator.new()
	colonne.add_child(separateur)

	var defilement_detail := ScrollContainer.new()
	defilement_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defilement_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	defilement_detail.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	defilement_detail.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	colonne.add_child(defilement_detail)

	_effet_detail = Label.new()
	_effet_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_effet_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_effet_detail.add_theme_font_size_override("font_size", 19)
	_effet_detail.add_theme_color_override("font_color", Color("#321d16"))
	defilement_detail.add_child(_effet_detail)

	_etat_detail = Label.new()
	_etat_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_etat_detail.add_theme_font_size_override("font_size", 14)
	_etat_detail.add_theme_color_override("font_color", Color("#65452e"))
	colonne.add_child(_etat_detail)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	_bouton_action = _creer_bouton("Ajouter")
	_bouton_action.pressed.connect(_declencher_action)
	actions.add_child(_bouton_action)
	_bouton_retour = _creer_bouton("Retour")
	_bouton_retour.pressed.connect(_fermer_detail_compact)
	actions.add_child(_bouton_retour)
	colonne.add_child(actions)

func _construire_boutons_page() -> void:
	_bouton_fermer = TextureButton.new()
	_bouton_fermer.texture_normal = BOUTON_FERMER
	_bouton_fermer.texture_hover = BOUTON_FERMER
	_bouton_fermer.texture_pressed = BOUTON_FERMER
	_bouton_fermer.ignore_texture_size = true
	_bouton_fermer.position = Vector2(1072, 3)
	_bouton_fermer.size = Vector2(68, 68)
	_bouton_fermer.tooltip_text = "Fermer le carnet"
	_bouton_fermer.accessibility_name = "Fermer le carnet"
	_bouton_fermer.focus_mode = Control.FOCUS_ALL
	_bouton_fermer.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_bouton_fermer.pressed.connect(func() -> void: fermeture_demandee.emit())
	add_child(_bouton_fermer)

func actualiser_catalogue() -> void:
	_construire_etats()
	if not _etats_sorts.has(_selection):
		_selection = "" if _etats_sorts.is_empty() else str(_etats_sorts.keys()[0])
		_ouverture_detail_compacte = false
	_rebatir_grille()
	_actualiser_fiche()

func actualiser_actions() -> void:
	for id in _boutons_sorts:
		_actualiser_badge_sort(str(id))
	_actualiser_fiche()

func focus_initial() -> void:
	if is_instance_valid(_recherche):
		_recherche.grab_focus()

func adapter_disposition() -> void:
	_adapter_disposition()

func _construire_etats() -> void:
	_etats_sorts.clear()
	for id in Personnage.sorts_de_classe():
		_etats_sorts[id] = {"disponible": true, "verrou": ""}
	for verrou in Personnage.sorts_de_classe_verrouilles():
		_etats_sorts[str(verrou["id"])] = {
			"disponible": false,
			"verrou": "Débloqué au niveau %d du personnage." % int(verrou["niveau"]),
		}

func _rebatir_grille() -> void:
	var position_actuelle := _defilement.scroll_vertical
	for enfant in _grille.get_children():
		_grille.remove_child(enfant)
		enfant.queue_free()
	_boutons_sorts.clear()
	_badges_sorts.clear()
	var recherche := _normaliser(_recherche.text.strip_edges())
	for id: String in _etats_sorts:
		var sort: Dictionary = Personnage.sorts[id]
		if not _correspond_filtre(sort):
			continue
		if not recherche.is_empty() and not _normaliser(str(sort.get("nom", ""))).contains(recherche):
			continue
		_ajouter_case_sort(id)
	_message_vide.visible = _boutons_sorts.is_empty()
	_message_vide.text = "Aucun sort de classe disponible." if _etats_sorts.is_empty() else "Aucun sort trouvé."
	_adapter_grille()
	if not _selection.is_empty() and _boutons_sorts.has(_selection):
		(_boutons_sorts[_selection] as TextureButton).button_pressed = true
	call_deferred("_restaurer_position_defilement", position_actuelle)

func _ajouter_case_sort(id: String) -> void:
	var sort: Dictionary = Personnage.sorts[id]
	var bouton := TextureButton.new()
	bouton.texture_normal = CASE_VIERGE
	bouton.texture_hover = CASE_SELECTION
	bouton.texture_pressed = CASE_SELECTION
	bouton.texture_focused = CASE_SELECTION
	bouton.texture_disabled = CASE_VIERGE
	bouton.ignore_texture_size = true
	bouton.stretch_mode = TextureButton.STRETCH_SCALE
	bouton.toggle_mode = true
	bouton.focus_mode = Control.FOCUS_ALL
	bouton.custom_minimum_size = Vector2(_taille_case, _taille_case)
	bouton.tooltip_text = str(sort.get("nom", "Sort"))
	bouton.accessibility_name = str(sort.get("nom", "Sort"))
	bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bouton.pressed.connect(_selectionner_sort.bind(id))
	bouton.focus_entered.connect(_focaliser_sort.bind(id))

	var icone := TextureRect.new()
	icone.position = Vector2(_taille_case * 0.14, _taille_case * 0.14)
	icone.size = Vector2.ONE * _taille_case * 0.72
	icone.texture = ICONES_SORTS.pour_sort(id, str(sort.get("type", "")))
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if bool(_etats_sorts[id]["disponible"]):
		bouton.set_drag_forwarding(_glisser_sort.bind(bouton, id, icone.texture), Callable(), Callable())
	else:
		icone.modulate = Color(0.58, 0.58, 0.58, 1.0)
	bouton.add_child(icone)

	var badge := TextureRect.new()
	badge.position = Vector2(_taille_case - 19, 2)
	badge.size = Vector2(16, 16)
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bouton.add_child(badge)
	_grille.add_child(bouton)
	_boutons_sorts[id] = bouton
	_badges_sorts[id] = badge
	_actualiser_badge_sort(id)

func _glisser_sort(_position: Vector2, bouton: Control, id: String, texture: Texture2D) -> Variant:
	return BARRE_SORTS.commencer_glisser(bouton, id, texture)

func _actualiser_badge_sort(id: String) -> void:
	if not _badges_sorts.has(id):
		return
	var badge := _badges_sorts[id] as TextureRect
	var etat: Dictionary = _etats_sorts.get(id, {})
	if not bool(etat.get("disponible", false)):
		badge.texture = ICONE_CADENAS
		badge.modulate = Color("#ffe4a6")
	elif Personnage.sort_dans_barre(id):
		badge.texture = ICONE_EQUIPE
		badge.modulate = Color("#9df59a")
	else:
		badge.texture = null

func _actualiser_fiche() -> void:
	var sort: Dictionary = Personnage.sorts.get(_selection, {})
	var existe := not sort.is_empty()
	_icone_detail.texture = null
	_nom_detail.text = "Choisis un sort" if not existe else str(sort.get("nom", "Sort"))
	_metriques_detail.text = "" if not existe else _texte_metriques(sort)
	_stats_detail.text = "" if not existe else _texte_stats(sort)
	_effet_detail.text = "" if not existe else _description_complete(sort)
	_effet_detail.tooltip_text = str(sort.get("description", "")) if existe else ""
	_etat_detail.text = "" if not existe else _texte_etat(_selection)
	_bouton_action.disabled = not existe
	_bouton_retour.visible = _mode_compact
	_panneau_detail.visible = not _mode_compact or _ouverture_detail_compacte
	if not existe:
		_bouton_action.text = "Indisponible"
		return
	var illustration: Texture2D = ILLUSTRATIONS_SORTS.get(str(sort.get("nom", "")))
	_icone_detail.texture = illustration if illustration != null else ICONES_SORTS.pour_sort(
		_selection, str(sort.get("type", "")))
	_icone_detail.tooltip_text = str(sort.get("nom", "Sort"))
	_actualiser_action(_selection)

func _actualiser_action(id: String) -> void:
	if not Personnage.sorts.has(id):
		return
	var etat: Dictionary = _etats_sorts.get(id, {})
	var disponible := bool(etat.get("disponible", false))
	if not disponible:
		_bouton_action.text = "Verrouillé"
		_bouton_action.disabled = true
		_bouton_action.tooltip_text = str(etat.get("verrou", "Ce sort n'est pas disponible pour ce personnage."))
	else:
		var equipe := Personnage.sort_dans_barre(id)
		_bouton_action.text = "Retirer" if equipe else "Équiper"
		_bouton_action.disabled = not equipe and Personnage.barre_sorts_pleine()
		if equipe:
			_bouton_action.tooltip_text = "Retirer ce sort de la barre de combat."
		elif _bouton_action.disabled:
			_bouton_action.tooltip_text = "Glisse ce sort sur un emplacement pour remplacer un sort."
		else:
			_bouton_action.tooltip_text = "Équiper dans le premier emplacement libre."

func _texte_metriques(sort: Dictionary) -> String:
	var metriques := PackedStringArray()
	var cout_pa := maxi(int(sort.get("cout_pa", 2)), 1)
	metriques.append("PA %d" % cout_pa)
	metriques.append("Portée %d" % int(sort.get("portee", 0)))
	if int(sort.get("degats", 0)) > 0:
		metriques.append("Dégâts %d" % int(sort.get("degats", 0)))
	elif int(sort.get("degats", 0)) < 0:
		metriques.append("Soin %d PV" % absi(int(sort["degats"])))
	var recharge := int(sort.get("recharge", 0))
	if recharge > 0:
		metriques.append("Recharge %d t" % recharge)
	return "  ·  ".join(metriques)

func _texte_stats(sort: Dictionary) -> String:
	var stats := PackedStringArray()
	var type := str(sort.get("type", "")).to_lower()
	var stat_puissance := Personnage.stat_booster_sort(sort)
	if not stat_puissance.is_empty():
		var effet := "Soin" if type in ["heal", "healing"] else "Dégâts"
		stats.append("%s · %s %+d" % [stat_puissance, effet, roundi(Personnage.bonus_sort_actuel(sort))])
	if type in ["attack", "debuff", "control"]:
		stats.append("Précision · Chances de toucher")
	if SORTS_CLASSE.SORTS_BOUCLIER.has(str(sort.get("id", ""))):
		stats.append("Vitalité · Puissance du bouclier")
	for effet: Dictionary in sort.get("effets", []):
		if int(effet.get("id", 0)) == 12:
			stats.append("Vitalité · Régénération sur soi")
			break
	return "Effets fixes" if stats.is_empty() else "À améliorer\n" + "\n".join(stats)

func _texte_etat(id: String) -> String:
	var etat: Dictionary = _etats_sorts.get(id, {})
	if not bool(etat.get("disponible", false)):
		return str(etat.get("verrou", "Sort du catalogue, indisponible pour ce personnage."))
	if Personnage.sort_dans_barre(id):
		return "Équipé dans la barre de combat."
	return "Disponible · non équipé."

func _description_complete(sort: Dictionary) -> String:
	var texte := str(sort.get("description", "Aucune description disponible.")).strip_edges()
	var details := PackedStringArray()
	details.append("Type : %s" % _libelle_type(str(sort.get("type", ""))))
	details.append("PA : %d" % maxi(int(sort.get("cout_pa", 2)), 1))
	details.append("Portée : %d" % int(sort.get("portee", 0)))
	if int(sort.get("degats", 0)) > 0:
		details.append("Dégâts : %d" % int(sort.get("degats", 0)))
	if int(sort.get("recharge", 0)) > 0:
		details.append("Recharge : %d tour(s)" % int(sort.get("recharge", 0)))
	var effets: Array = sort.get("effets", [])
	for effet: Variant in effets:
		if not effet is Dictionary:
			continue
		var id_etat := int(effet.get("id", 0))
		var donnees_etat: Dictionary = Personnage.etats.get(id_etat, {})
		var nom_etat := str(donnees_etat.get("nom", "État %d" % id_etat))
		var duree := int(effet.get("duree", 0))
		var chance_brute := float(effet.get("chance", 1.0))
		var chance := roundi(chance_brute * 100.0 if chance_brute <= 1.0 else chance_brute)
		var texte_effet := "%s · %d%%" % [nom_etat, chance]
		if duree > 0:
			texte_effet += " · %d tour(s)" % duree
		details.append(texte_effet)
	return "%s\n\n%s" % [texte, "\n".join(details)]

func _libelle_type(type: String) -> String:
	return str(LIBELLES_TYPES.get(type.to_lower(), "Soutien"))

func _correspond_filtre(sort: Dictionary) -> bool:
	var est_attaque := str(sort.get("type", "")).to_lower() == "attack"
	if _filtre == "attaque":
		return est_attaque
	if _filtre == "soutien":
		return not est_attaque
	return true

func _normaliser(texte: String) -> String:
	return texte.to_lower().replace("é", "e").replace("è", "e").replace("ê", "e") \
		.replace("à", "a").replace("â", "a").replace("î", "i").replace("ï", "i") \
		.replace("ô", "o").replace("ù", "u").replace("û", "u").replace("ç", "c")

func _sur_recherche_modifiee(_texte: String) -> void:
	_rebatir_grille()

func _choisir_filtre(filtre: String) -> void:
	_filtre = filtre
	_rebatir_grille()

func _focaliser_sort(id: String) -> void:
	_selection = id
	_actualiser_fiche()

func _selectionner_sort(id: String) -> void:
	_selection = id
	_ouverture_detail_compacte = _mode_compact
	for cle in _boutons_sorts:
		(_boutons_sorts[cle] as TextureButton).button_pressed = str(cle) == id
	_actualiser_fiche()

func _declencher_action() -> void:
	var etat: Dictionary = _etats_sorts.get(_selection, {})
	if bool(etat.get("disponible", false)):
		action_sort_demandee.emit(_selection)

func _fermer_detail_compact() -> void:
	_ouverture_detail_compacte = false
	_panneau_detail.hide()
	var bouton := _boutons_sorts.get(_selection) as TextureButton
	if bouton != null:
		bouton.grab_focus()

func _adapter_disposition_differe() -> void:
	call_deferred("adapter_disposition")

func _adapter_disposition() -> void:
	_echelle = maxf(absf(get_global_transform_with_canvas().get_scale().x), 0.01)
	_mode_compact = _echelle < 0.74
	_taille_case = maxf(54.0, 44.0 / _echelle)
	var taille_case_barre := clampf(_taille_case, 54.0, 95.0)
	var hauteur_barre := taille_case_barre + 44.0
	var barre_y := 688.0 - hauteur_barre
	_barre_sorts.adapter_taille_cases(taille_case_barre)
	_barre_sorts.position = Vector2(77, barre_y)
	_barre_sorts.size = Vector2(1035, hauteur_barre)
	var hauteur_champ := 40.0
	var grille_y := 153.0
	var grille_rect := Rect2(77, grille_y, 779, barre_y - grille_y + 4)
	if _mode_compact:
		hauteur_champ = maxf(40.0, 44.0 / _echelle)
		_recherche.position = Vector2(30, 100)
		_recherche.size = Vector2(330, hauteur_champ)
		_recherche.placeholder_text = "Rechercher..."
		var positions := [370.0, 593.0, 816.0]
		for index in range(3):
			var bouton_filtre := _filtres[["tous", "attaque", "soutien"][index]] as Button
			bouton_filtre.position = Vector2(positions[index], 100)
			bouton_filtre.size = Vector2(216, hauteur_champ)
		grille_y = 100.0 + hauteur_champ + 10.0
		grille_rect = Rect2(77, grille_y, 1035, barre_y - grille_y + 4)
	else:
		_recherche.position = Vector2(145, 103)
		_recherche.size = Vector2(242, 34)
		_recherche.placeholder_text = "Rechercher un sort..."
		var positions := [
			Rect2(411, 100, 164, 40),
			Rect2(579, 100, 166, 40),
			Rect2(749, 100, 160, 40),
		]
		for index in range(3):
			var bouton_filtre := _filtres[["tous", "attaque", "soutien"][index]] as Button
			bouton_filtre.position = positions[index].position
			bouton_filtre.size = positions[index].size
	_zone_grille.position = Vector2(grille_rect.position.x, 153)
	_zone_grille.size = Vector2(grille_rect.size.x, grille_rect.end.y - 153)
	_defilement.position = grille_rect.position + Vector2(7, 6)
	_defilement.size = grille_rect.size - Vector2(18, 19)
	_bouton_retour.visible = _mode_compact
	if _mode_compact:
		_panneau_detail.position = Vector2(96, grille_y + 4)
		_panneau_detail.size = Vector2(996, barre_y - grille_y - 9)
		_panneau_detail.visible = _ouverture_detail_compacte
		var taille_icone := maxf(66.0, 56.0 / _echelle)
		_icone_detail.custom_minimum_size = Vector2.ONE * taille_icone
		var hauteur_action := maxf(36.0, 44.0 / _echelle)
		for bouton_action in [_bouton_action, _bouton_retour]:
			bouton_action.custom_minimum_size.y = hauteur_action
	else:
		_panneau_detail.position = Vector2(860, 153)
		_panneau_detail.size = Vector2(252, barre_y - 153 + 4)
		_panneau_detail.visible = true
		_icone_detail.custom_minimum_size = Vector2(66, 66)
		for bouton_action in [_bouton_action, _bouton_retour]:
			bouton_action.custom_minimum_size.y = 36
	var taille_fermer := 68.0
	if _mode_compact:
		taille_fermer = maxf(68.0, 48.0 / _echelle)
	_bouton_fermer.size = Vector2.ONE * taille_fermer
	_bouton_fermer.position = Vector2(1152.0 - taille_fermer - 8.0, 4)
	var multiplicateur_police := 1.0
	if _mode_compact:
		multiplicateur_police = minf(2.2, 0.74 / _echelle)
	_recherche.add_theme_font_size_override("font_size", roundi(17 * multiplicateur_police))
	for cle in _filtres:
		var bouton := _filtres[cle] as Button
		bouton.add_theme_font_size_override("font_size", roundi(19 * multiplicateur_police))
	_nom_detail.add_theme_font_size_override("font_size", roundi(25 * multiplicateur_police))
	_metriques_detail.add_theme_font_size_override("font_size", roundi(15 * multiplicateur_police))
	_stats_detail.add_theme_font_size_override("font_size", roundi(15 * multiplicateur_police))
	_effet_detail.add_theme_font_size_override("font_size", roundi(19 * multiplicateur_police))
	_etat_detail.add_theme_font_size_override("font_size", roundi(14 * multiplicateur_police))
	for bouton_action in [_bouton_action, _bouton_retour]:
		bouton_action.add_theme_font_size_override("font_size", roundi(14 * multiplicateur_police))
	_adapter_grille()

func _adapter_grille() -> void:
	if _grille == null or _defilement == null:
		return
	var largeur_case := _taille_case + 4.0
	_grille.columns = maxi(floori((_defilement.size.x + 4.0) / largeur_case), 1)
	for enfant in _grille.get_children():
		var bouton := enfant as TextureButton
		bouton.custom_minimum_size = Vector2.ONE * _taille_case
		for index in range(bouton.get_child_count()):
			var enfant_bouton := bouton.get_child(index)
			var texture := enfant_bouton as TextureRect
			if texture == null:
				continue
			if index == 1:
				texture.position = Vector2(_taille_case - 19, 2)
				texture.size = Vector2(16, 16)
			else:
				texture.position = Vector2(_taille_case * 0.14, _taille_case * 0.14)
				texture.size = Vector2.ONE * _taille_case * 0.72

func _restaurer_position_defilement(position: int) -> void:
	if is_instance_valid(_defilement):
		_defilement.scroll_vertical = position

func _creer_bouton(texte: String) -> Button:
	var bouton := Button.new()
	bouton.text = texte
	bouton.custom_minimum_size = Vector2(0, 36)
	bouton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bouton.focus_mode = Control.FOCUS_ALL
	bouton.add_theme_font_size_override("font_size", 14)
	bouton.add_theme_color_override("font_color", Color("#fff1d2"))
	bouton.add_theme_stylebox_override(
		"normal", _stylebox(Color("#713027"), Color("#d1a153"), 7, 2))
	bouton.add_theme_stylebox_override(
		"hover", _stylebox(Color("#914534"), Color("#f0d28e"), 7, 2))
	bouton.add_theme_stylebox_override(
		"pressed", _stylebox(Color("#4b1e20"), Color("#d1a153"), 7, 2))
	bouton.add_theme_stylebox_override(
		"disabled", _stylebox(Color("#60483b"), Color("#7d674f"), 7, 2))
	bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return bouton

func _stylebox(fond: Color, bordure: Color, rayon: int, largeur_bordure: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.border_color = bordure
	style.border_width_left = largeur_bordure
	style.border_width_top = largeur_bordure
	style.border_width_right = largeur_bordure
	style.border_width_bottom = largeur_bordure
	style.corner_radius_top_left = rayon
	style.corner_radius_top_right = rayon
	style.corner_radius_bottom_left = rayon
	style.corner_radius_bottom_right = rayon
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style
