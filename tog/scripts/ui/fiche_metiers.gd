class_name FicheMetiers
extends Control

signal fermeture_demandee

const PLANCHE := preload("res://assets/ui/planches/metiers.png")
const PARCHEMIN := preload("res://assets/ui/parchment_panel.svg")
const CADENAS := preload("res://addons/pixel_ui_fantasy/icons/lock.png")
const ICONE_METIER := preload("res://addons/pixel_ui_fantasy/icons/scroll.png")
const ICONES_PLANCHE := {
	"blacksmith": Rect2(439, 121, 79, 80),
	"cook": Rect2(94, 369, 64, 65),
	"carpenter": Rect2(94, 565, 64, 65),
}
const ENCRE := Color("#351c12")
const BRUN := Color("#6b462f")
const OR := Color("#ba8b46")
const ROUGE := Color("#792924")
const IVOIRE := Color("#fff0cb")
const ALERTE := Color("#8c251d")
const ETABLI := "Approche-toi d’un établi de ton métier."

var _charger_icone: Callable
var _metier := ""
var _amelioration := false
var _selection := ""
var _actualisation_prevue := false
var _lignes: Dictionary = {}
var _police: Font
var _nom_metier: Label
var _niveau: Label
var _description: Label
var _contexte: Label
var _icone_metier: TextureRect
var _xp: Label
var _jauge: ProgressBar
var _onglets: HBoxContainer
var _recettes: Button
var _ameliorations: Button
var _recherche: LineEdit
var _defilement: ScrollContainer
var _liste: VBoxContainer
var _detail: VBoxContainer
var _resume: Label
var _materiaux: HFlowContainer
var _action: Button
var _etat: Label
var _retour_action: Label


func _ready() -> void:
	_police = get_theme_font("font", "Nameplate")
	var fond := TextureRect.new()
	fond.texture = PLANCHE
	fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)

	var gauche := _panneau(Rect2(77, 110, 330, 583))
	gauche.add_child(_label("Métier du personnage", 20))
	var identite := HBoxContainer.new()
	identite.add_theme_constant_override("separation", 10)
	gauche.add_child(identite)
	_icone_metier = _icone(null, 44)
	identite.add_child(_icone_metier)
	_nom_metier = _label("", 26)
	_nom_metier.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identite.add_child(_nom_metier)
	_niveau = _label("", 19, ROUGE)
	identite.add_child(_niveau)
	_description = _label("", 17, BRUN)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gauche.add_child(_description)
	gauche.add_child(HSeparator.new())
	_contexte = _label("", 17, BRUN)
	_contexte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gauche.add_child(_contexte)

	var droite := _panneau(Rect2(423, 110, 662, 585))
	var progression := HBoxContainer.new()
	progression.add_theme_constant_override("separation", 10)
	droite.add_child(progression)
	_jauge = ProgressBar.new()
	_jauge.custom_minimum_size = Vector2(100, 20)
	_jauge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_jauge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_jauge.show_percentage = false
	_jauge.add_theme_stylebox_override("background", _style(Color("#382016"), OR, 2, 2))
	_jauge.add_theme_stylebox_override("fill", _style(ROUGE, OR, 2, 1))
	progression.add_child(_jauge)
	_xp = _label("", 18)
	progression.add_child(_xp)

	_onglets = HBoxContainer.new()
	_onglets.add_theme_constant_override("separation", 6)
	droite.add_child(_onglets)
	_recettes = _bouton("Recettes")
	_recettes.toggle_mode = true
	_recettes.pressed.connect(_changer_vue.bind(false))
	_onglets.add_child(_recettes)
	_ameliorations = _bouton("Améliorations")
	_ameliorations.toggle_mode = true
	_ameliorations.pressed.connect(_changer_vue.bind(true))
	_onglets.add_child(_ameliorations)
	_recherche = LineEdit.new()
	_recherche.placeholder_text = "Rechercher…"
	_recherche.accessibility_name = "Rechercher une recette ou un objet à améliorer"
	_recherche.clear_button_enabled = true
	_recherche.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_recherche.add_theme_font_override("font", _police)
	_recherche.add_theme_color_override("font_color", ENCRE)
	_recherche.add_theme_color_override("font_placeholder_color", BRUN)
	_recherche.add_theme_color_override("caret_color", ENCRE)
	_recherche.add_theme_stylebox_override("normal", _style(Color("#fcdfaa"), BRUN, 5, 1))
	_recherche.add_theme_stylebox_override("focus", _style(Color("#ffebc1"), ROUGE, 5, 2))
	_recherche.text_changed.connect(_sur_recherche)
	_onglets.add_child(_recherche)

	_defilement = ScrollContainer.new()
	_defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_defilement.follow_focus = true
	_defilement.size_flags_vertical = Control.SIZE_EXPAND_FILL
	droite.add_child(_defilement)
	_liste = VBoxContainer.new()
	_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_liste.add_theme_constant_override("separation", 4)
	_defilement.add_child(_liste)

	droite.add_child(HSeparator.new())
	_detail = VBoxContainer.new()
	_detail.add_theme_constant_override("separation", 5)
	droite.add_child(_detail)
	_resume = _label("", 16, BRUN)
	_resume.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.add_child(_resume)
	var pied := HBoxContainer.new()
	pied.add_theme_constant_override("separation", 8)
	_detail.add_child(pied)
	_materiaux = HFlowContainer.new()
	_materiaux.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_materiaux.add_theme_constant_override("h_separation", 8)
	pied.add_child(_materiaux)
	_action = _bouton("")
	_action.custom_minimum_size = Vector2(125, 34)
	_action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_action.add_theme_stylebox_override("normal", _style(ROUGE, OR, 6, 2))
	_action.add_theme_color_override("font_color", IVOIRE)
	_action.pressed.connect(_sur_action)
	pied.add_child(_action)
	_etat = _label("", 15, ALERTE)
	_etat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.add_child(_etat)
	_retour_action = _label("", 15, ENCRE)
	_retour_action.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	droite.add_child(_retour_action)
	_message("")

	var fermeture := Button.new()
	fermeture.name = "Fermer"
	fermeture.flat = true
	fermeture.position = Vector2(1075, 12)
	fermeture.size = Vector2(57, 57)
	fermeture.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	fermeture.accessibility_name = "Fermer le menu Métiers"
	fermeture.tooltip_text = "Fermer"
	var contour := _style(Color(1, 0.8, 0.3, 0.12), IVOIRE, 27, 2)
	fermeture.add_theme_stylebox_override("hover", contour)
	fermeture.add_theme_stylebox_override("pressed", contour)
	fermeture.add_theme_stylebox_override("focus", contour)
	fermeture.pressed.connect(func(): fermeture_demandee.emit())
	add_child(fermeture)

	Inventaire.inventaire_modifie.connect(_planifier_actualisation)
	Personnage.metiers_modifies.connect(_planifier_actualisation)
	Personnage.caracteristiques_modifiees.connect(_planifier_actualisation)


func ouvrir(charger_icone: Callable) -> void:
	_charger_icone = charger_icone
	_message("")
	_actualiser()


func _planifier_actualisation() -> void:
	if not is_visible_in_tree() or _actualisation_prevue:
		return
	_actualisation_prevue = true
	_actualiser_differe.call_deferred()


func _actualiser_differe() -> void:
	_actualisation_prevue = false
	if is_visible_in_tree():
		_actualiser()


func _actualiser() -> void:
	var id := Personnage.metier_perso()
	if id != _metier:
		_metier = id
		_selection = ""
		_amelioration = false
		_recherche.text = ""
	var actif := not _metier.is_empty()
	var infos: Dictionary = Personnage.professions().get(_metier, {})
	_nom_metier.text = str(infos.get("nom", "Métier")) if actif else "Aucun métier"
	_niveau.text = "Niv. %d" % Personnage.niveau_metier(_metier) if actif else ""
	_description.text = str(infos.get("description", "")) if actif else "Ton métier est choisi à la création du personnage."
	_description.visible = not _description.text.is_empty()
	_icone_metier.texture = _image_metier(infos)
	if Personnage.a_portee_atelier(_metier):
		_contexte.text = "Établi du métier · à portée"
	elif Personnage.a_portee_poste_navire("cartes"):
		_contexte.text = "Salle de navigation · à portée"
	else:
		_contexte.text = "Établi du métier · hors de portée"
	_contexte.visible = actif
	_jauge.visible = actif
	_xp.visible = actif
	_onglets.visible = actif
	if actif:
		var xp := int(Personnage.metiers[_metier].get("xp", 0))
		var cible := Personnage.xp_prochain_niveau_metier(_metier)
		_jauge.max_value = cible
		_jauge.value = xp
		_xp.text = "%d / %d XP" % [xp, cible]
		_jauge.accessibility_name = "Expérience du métier, " + _xp.text
	_recettes.set_pressed_no_signal(not _amelioration)
	_ameliorations.set_pressed_no_signal(_amelioration)
	_construire_liste()


func _changer_vue(amelioration: bool) -> void:
	_recettes.set_pressed_no_signal(not amelioration)
	_ameliorations.set_pressed_no_signal(amelioration)
	if amelioration == _amelioration:
		return
	_amelioration = amelioration
	_selection = ""
	_recherche.text = ""
	_message("")
	_construire_liste(true)


func _sur_recherche(_texte: String) -> void:
	_message("")
	_construire_liste(true)


func _construire_liste(retour_en_haut := false) -> void:
	var scroll := 0 if retour_en_haut else _defilement.scroll_vertical
	var focus_id := ""
	for id in _lignes:
		if _lignes[id].has_focus():
			focus_id = id
			break
	_vider(_liste)
	_lignes.clear()
	var attente := ""
	if _metier.is_empty():
		attente = "Tes recettes et améliorations apparaîtront ici."
	elif _amelioration:
		for objet in Inventaire.objets:
			var id := str(objet)
			if int(Inventaire.objets[objet]) <= 0 or not Personnage.objet_ameliorable(id):
				continue
			var nom := Inventaire.nom_objet(id)
			if not _correspond(nom):
				continue
			var niveau := Personnage.niveau_amelioration(id)
			_ajouter_ligne(id, nom, id, "Niv. %d / %d" % [niveau, Personnage.AMELIORATION_MAX], niveau >= Personnage.AMELIORATION_MAX)
		attente = "Aucun objet de ta spécialité dans ton sac."
	else:
		for recette in Personnage.recettes(_metier):
			var nom := str(recette["nom"]).trim_prefix("Fabriquer ")
			if not _correspond(nom):
				continue
			var niveau := int(recette["niveau_requis"])
			_ajouter_ligne(str(recette["id"]), nom, str(recette["item_resultat"]), "Niv. %d" % niveau, niveau > Personnage.niveau_metier(_metier))
		attente = "Aucune recette pour ce métier."
	if _lignes.is_empty():
		_selection = ""
		_liste.add_child(_label("Aucun résultat." if not _recherche.text.strip_edges().is_empty() else attente, 18, BRUN))
	elif not _lignes.has(_selection):
		_selection = str(_lignes.keys()[0])
	_afficher_selection()
	_defilement.set_deferred("scroll_vertical", scroll)
	if not focus_id.is_empty() and _lignes.has(focus_id):
		var bouton := _lignes[focus_id] as Button
		bouton.grab_focus.call_deferred()


func _ajouter_ligne(id: String, nom: String, id_objet: String, niveau: String, verrouille: bool) -> void:
	var bouton := _bouton(nom)
	bouton.name = "Entree_" + id.validate_node_name()
	bouton.custom_minimum_size = Vector2(0, 40)
	bouton.alignment = HORIZONTAL_ALIGNMENT_LEFT
	bouton.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	bouton.icon = _image_objet(id_objet)
	bouton.expand_icon = true
	bouton.add_theme_constant_override("icon_max_width", 30)
	bouton.toggle_mode = true
	bouton.accessibility_name = "%s, %s%s" % [nom, niveau, ", verrouillé" if verrouille else ""]
	for etat in ["normal", "hover", "pressed", "hover_pressed"]:
		var style := bouton.get_theme_stylebox(etat).duplicate() as StyleBoxFlat
		style.content_margin_right = 125
		bouton.add_theme_stylebox_override(etat, style)
	var infos := HBoxContainer.new()
	infos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	infos.alignment = BoxContainer.ALIGNMENT_END
	if verrouille:
		infos.add_child(_icone(CADENAS, 16))
	var rang := _label(niveau, 16, ENCRE)
	rang.name = "Rang"
	infos.name = "Infos"
	infos.add_child(rang)
	bouton.add_child(infos)
	infos.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	infos.offset_left = -120
	infos.offset_right = -10
	bouton.pressed.connect(_selectionner.bind(id))
	_liste.add_child(bouton)
	_lignes[id] = bouton


func _selectionner(id: String) -> void:
	_selection = id
	_message("")
	_afficher_selection()


func _afficher_selection() -> void:
	for id in _lignes:
		var bouton := _lignes[id] as Button
		bouton.set_pressed_no_signal(id == _selection)
		var rang := bouton.get_node("Infos/Rang") as Label
		rang.add_theme_color_override("font_color", IVOIRE if id == _selection else ENCRE)
	_detail.visible = not _selection.is_empty()
	if not _detail.visible:
		return
	_vider(_materiaux)
	if _amelioration:
		_afficher_amelioration()
	else:
		_afficher_recette()


func _afficher_recette() -> void:
	var recette := Personnage.recette(_selection)
	var resume := PackedStringArray(["Niv. %d" % int(recette["niveau_requis"])])
	if int(recette["cout_berry"]) > 0:
		resume.append("%d Berry" % int(recette["cout_berry"]))
	if int(recette["xp"]) > 0:
		resume.append("+%d XP" % int(recette["xp"]))
	if int(recette["temps"]) > 0:
		resume.append("%d s" % int(recette["temps"]))
	if int(recette["quantite_resultat"]) > 1:
		resume.append("Résultat ×%d" % int(recette["quantite_resultat"]))
	_resume.text = "  ·  ".join(resume)
	for ingredient in recette["ingredients"]:
		_ajouter_materiau(str(ingredient["id"]), int(ingredient["quantite"]))
	_action.text = "Fabriquer"
	_appliquer_etat(_blocage_recette(_selection))


func _afficher_amelioration() -> void:
	var niveau := Personnage.niveau_amelioration(_selection)
	var bonus := roundi((Personnage.facteur_amelioration(_selection) - 1.0) * 100.0)
	_action.text = "Améliorer"
	if niveau >= Personnage.AMELIORATION_MAX:
		_resume.text = "Bonus +%d %% · Niveau maximum" % bonus
		_appliquer_etat("Cet objet est déjà au niveau maximum.")
		return
	_resume.text = "Bonus +%d %%  →  +%d %%" % [bonus, bonus + roundi(Personnage.AMELIORATION_BONUS * 100.0)]
	var cout := Personnage.cout_amelioration(_selection)
	var complet := true
	for id in cout:
		complet = _ajouter_materiau(str(id), int(cout[id])) and complet
	var blocage := "" if complet else "Il te manque des ressources pour ce niveau."
	_appliquer_etat(blocage if Personnage.a_portee_atelier(_metier) else ETABLI)


func _ajouter_materiau(id: String, requis: int) -> bool:
	var possede := int(Inventaire.objets.get(id, 0))
	var complet := possede >= requis
	var groupe := HBoxContainer.new()
	groupe.mouse_filter = Control.MOUSE_FILTER_PASS
	groupe.tooltip_text = Inventaire.nom_objet(id)
	groupe.accessibility_name = "%s, %d sur %d" % [groupe.tooltip_text, possede, requis]
	groupe.add_child(_icone(_image_objet(id), 26))
	groupe.add_child(_label("%d/%d" % [possede, requis], 17, ENCRE if complet else ALERTE))
	_materiaux.add_child(groupe)
	return complet


func _blocage_recette(id: String) -> String:
	if Personnage.a_portee_recette(id):
		return Personnage.verifier_recette(id)
	if id.begins_with("navigation/"):
		return "Rejoins un établi de ton métier ou la salle de navigation."
	return ETABLI


func _appliquer_etat(blocage: String) -> void:
	_etat.text = blocage
	_etat.visible = not blocage.is_empty()
	_action.disabled = _etat.visible
	_action.tooltip_text = blocage


func _sur_action() -> void:
	if _selection.is_empty():
		return
	if _amelioration:
		var raison := Personnage.ameliorer_objet(_selection)
		_message("Amélioration réussie." if raison.is_empty() else raison)
	elif Personnage.artisaner(_selection):
		_message("Fabrication réussie.")
	else:
		_message(_blocage_recette(_selection))
	_planifier_actualisation()


func _message(texte: String) -> void:
	_retour_action.text = texte
	_retour_action.visible = not texte.is_empty()


func _correspond(nom: String) -> bool:
	var filtre := _recherche.text.strip_edges().to_lower()
	return filtre.is_empty() or nom.to_lower().contains(filtre)


func _image_objet(id: String) -> Texture2D:
	return _charger_icone.call(Inventaire.details_objet(id)) as Texture2D if _charger_icone.is_valid() else null


func _image_metier(infos: Dictionary) -> Texture2D:
	var chemin := str(infos.get("icone", ""))
	if chemin.begins_with("res://") and ResourceLoader.exists(chemin, "Texture2D"):
		return load(chemin) as Texture2D
	var code := str(infos.get("code", ""))
	if ICONES_PLANCHE.has(code):
		var icone := AtlasTexture.new()
		icone.atlas = PLANCHE
		icone.region = ICONES_PLANCHE[code]
		icone.filter_clip = true
		return icone
	return ICONE_METIER


func _vider(noeud: Node) -> void:
	for enfant in noeud.get_children():
		noeud.remove_child(enfant)
		enfant.queue_free()


func _panneau(rect: Rect2) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.position = rect.position
	panel.size = rect.size
	var style := StyleBoxTexture.new()
	style.texture = PARCHEMIN
	for cote in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_texture_margin(cote, 20)
		style.set_content_margin(cote, 20)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var contenu := VBoxContainer.new()
	contenu.add_theme_constant_override("separation", 8)
	panel.add_child(contenu)
	return contenu


func _label(texte: String, taille: int, couleur := ENCRE) -> Label:
	var label := Label.new()
	label.text = texte
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", _police)
	label.add_theme_font_size_override("font_size", taille)
	label.add_theme_color_override("font_color", couleur)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _icone(texture: Texture2D, taille: int) -> TextureRect:
	var icone := TextureRect.new()
	icone.texture = texture
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.custom_minimum_size = Vector2(taille, taille)
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icone


func _bouton(texte: String) -> Button:
	var bouton := Button.new()
	bouton.text = texte
	bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bouton.add_theme_font_override("font", _police)
	bouton.add_theme_font_size_override("font_size", 18)
	for etat in ["font_color", "font_focus_color", "font_hover_color"]:
		bouton.add_theme_color_override(etat, ENCRE)
	bouton.add_theme_color_override("font_pressed_color", IVOIRE)
	bouton.add_theme_color_override("font_hover_pressed_color", IVOIRE)
	bouton.add_theme_color_override("font_disabled_color", BRUN)
	bouton.add_theme_stylebox_override("normal", _style(Color("#efd2a0"), Color("#ad7a49")))
	bouton.add_theme_stylebox_override("hover", _style(Color("#f7deb0"), OR, 6, 2))
	bouton.add_theme_stylebox_override("pressed", _style(ROUGE, OR, 6, 2))
	bouton.add_theme_stylebox_override("hover_pressed", _style(Color("#903a30"), OR, 6, 2))
	bouton.add_theme_stylebox_override("disabled", _style(Color("#e0c498"), OR))
	bouton.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, ROUGE, 6, 2))
	return bouton


func _style(fond: Color, bordure: Color, rayon := 6, epaisseur := 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.border_color = bordure
	style.set_border_width_all(epaisseur)
	style.set_corner_radius_all(rayon)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	return style
