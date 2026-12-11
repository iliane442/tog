class_name FichePersonnage
extends Control

signal fermeture_demandee
signal ajout_stat_demande(cle: String)
signal stat_gui_input(evenement: InputEvent, cle: String)
signal validation_demandee
signal reinitialisation_demandee

const FOND_CARNET := preload("res://assets/ui/planches/carnet_personnage.png")
const BOUTON_PLUS := preload("res://assets/ui/planches/carnet_bouton_plus.png")
const BOUTON_PLUS_INACTIF := preload("res://assets/ui/planches/carnet_bouton_plus_inactif.png")
const BOUTON_FERMER := preload("res://assets/ui/planches/carnet_bouton_fermer.png")
const ICONE_VIE := preload("res://addons/pixel_ui_fantasy/icons/heart.png")
const ICONE_XP := preload("res://addons/pixel_ui_fantasy/icons/mana.png")
const ICONE_BERRY := preload("res://addons/pixel_ui_fantasy/icons/coin.png")
const ICONE_DEFENSE := preload("res://assets/items/217_bouclier_en_bois.png")

const STATS := [
	{"cle": "vitalite", "nom": "Vitalité", "couleur": Color("#c93632")},
	{"cle": "sagesse", "nom": "Sagesse", "couleur": Color("#d99b22")},
	{"cle": "force", "nom": "Force", "couleur": Color("#96502c")},
	{"cle": "intelligence", "nom": "Intelligence", "couleur": Color("#e36b34")},
	{"cle": "chance", "nom": "Chance", "couleur": Color("#55a64b")},
	{"cle": "agilite", "nom": "Agilité", "couleur": Color("#a246bc")},
	{"cle": "defense", "nom": "Défense", "couleur": Color("#4388a5")},
]
const ENCRE := Color("#321d1b")
const PAPIER := Color("#f1d6a5")
const BORDURE := Color("#70401c")

var _portrait: TextureRect
var _nom: Label
var _race_classe_niveau: Label
var _prime: Label
var _vie: ProgressBar
var _vie_texte: Label
var _xp: ProgressBar
var _xp_texte: Label
var _berry: Label
var _points: Label
var _bouton_valider: Button
var _bouton_reinitialiser: Button
var _valeurs_stats: Dictionary = {}
var _jauges_stats: Dictionary = {}
var _boutons_stats: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_construire_fiche()

func _construire_fiche() -> void:
	var fond := TextureRect.new()
	fond.texture = FOND_CARNET
	fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fond.stretch_mode = TextureRect.STRETCH_SCALE
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)

	var fermer := TextureButton.new()
	fermer.texture_normal = BOUTON_FERMER
	fermer.texture_hover = BOUTON_FERMER
	fermer.texture_pressed = BOUTON_FERMER
	fermer.ignore_texture_size = true
	fermer.position = Vector2(674, 12)
	fermer.size = Vector2(56, 56)
	fermer.tooltip_text = "Fermer le carnet"
	fermer.accessibility_name = "Fermer le carnet"
	fermer.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	fermer.pressed.connect(func() -> void: fermeture_demandee.emit())
	add_child(fermer)

	var fond_portrait := ColorRect.new()
	fond_portrait.position = Vector2(81, 140)
	fond_portrait.size = Vector2(132, 174)
	fond_portrait.color = Color("#e8cb97")
	fond_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond_portrait)

	_portrait = TextureRect.new()
	_portrait.position = Vector2(81, 140)
	_portrait.size = Vector2(132, 174)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_portrait)

	_ajouter_panneau(Rect2(237, 199, 250, 38), Color("#f4d8aa"), BORDURE, 5)
	_nom = _ajouter_label(Rect2(244, 200, 236, 36), "", 21, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)
	_nom.theme_type_variation = &"Nameplate"
	_nom.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_nom.tooltip_text = "Nom du personnage"

	_ajouter_panneau(Rect2(246, 238, 242, 29), Color("#f4d8aa"), BORDURE, 5)
	_race_classe_niveau = _ajouter_label(
		Rect2(251, 239, 232, 27), "", 15, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)

	_ajouter_panneau(Rect2(267, 276, 244, 44), Color("#ead09c"), BORDURE, 8)
	_prime = _ajouter_label(
		Rect2(271, 278, 236, 40), "", 17, Color("#4b1f26"), HORIZONTAL_ALIGNMENT_CENTER)
	_prime.tooltip_text = "Le jeu ne possède pas encore de donnée de prime."

	_ajouter_ressources()
	_ajouter_points_et_actions()
	_ajouter_stats()

func _ajouter_ressources() -> void:
	_ajouter_panneau(Rect2(59, 354, 370, 50), Color("#9d2d2b"), Color("#5e1b19"), 16)
	_ajouter_panneau(Rect2(436, 354, 135, 50), Color("#39203b"), Color("#17111e"), 15)
	_ajouter_panneau(Rect2(579, 354, 145, 50), Color("#c2591d"), Color("#713314"), 15)

	_ajouter_icone(ICONE_VIE, Rect2(70, 363, 31, 31), Color("#fff1d2"))
	_vie = _creer_jauge(Rect2(107, 363, 310, 31), Color("#df554a"), Color("#581d20"))
	_vie_texte = _ajouter_label(
		Rect2(110, 363, 304, 31), "", 15, Color("#fff1d2"), HORIZONTAL_ALIGNMENT_CENTER)

	_ajouter_icone(ICONE_XP, Rect2(444, 365, 25, 25), Color("#f1d58f"))
	_xp = _creer_jauge(Rect2(468, 363, 96, 31), Color("#d9a333"), Color("#211726"))
	_xp_texte = _ajouter_label(
		Rect2(469, 363, 94, 31), "", 13, Color("#fff1d2"), HORIZONTAL_ALIGNMENT_CENTER)

	_ajouter_icone(ICONE_BERRY, Rect2(587, 365, 25, 25), Color("#ffe4a6"))
	_berry = _ajouter_label(
		Rect2(614, 363, 104, 31), "", 14, Color("#fff1d2"), HORIZONTAL_ALIGNMENT_CENTER)

func _ajouter_points_et_actions() -> void:
	_ajouter_panneau(Rect2(121, 427, 293, 39), Color("#f2d39d"), Color("#85501f"), 6)
	_points = _ajouter_label(
		Rect2(125, 428, 285, 37), "", 17, ENCRE, HORIZONTAL_ALIGNMENT_CENTER)

	_bouton_valider = _creer_bouton_action(Rect2(461, 428, 96, 36), "Valider")
	_bouton_valider.pressed.connect(func() -> void: validation_demandee.emit())
	_bouton_reinitialiser = _creer_bouton_action(Rect2(563, 428, 111, 36), "Réinitialiser")
	_bouton_reinitialiser.pressed.connect(func() -> void: reinitialisation_demandee.emit())

func definir_aide_stat(cle: String, aide: String) -> void:
	var bouton := _boutons_stats.get(cle) as TextureButton
	if bouton != null:
		bouton.tooltip_text = aide

func _ajouter_stats() -> void:
	var top := 485.0
	var pas := 65.0
	for index in range(STATS.size()):
		var definition: Dictionary = STATS[index]
		var cle := str(definition["cle"])
		var y := top + pas * index
		var est_defense := cle == "defense"
		if est_defense:
			_ajouter_panneau(Rect2(58, y, 654, 60), Color("#f0d2a0"), BORDURE, 10)
			_ajouter_icone(ICONE_DEFENSE, Rect2(80, y + 13, 30, 34), Color.WHITE)
		else:
			_ajouter_panneau(Rect2(146, y + 10, 502, 45), PAPIER, Color("#ad7942"), 4)

		var label_x := 153.0 if not est_defense else 139.0
		var largeur_nom := 136.0 if not est_defense else 142.0
		var nom := _ajouter_label(
			Rect2(label_x, y + 9, largeur_nom, 43), str(definition["nom"]),
			16, ENCRE, HORIZONTAL_ALIGNMENT_LEFT)
		nom.tooltip_text = str(definition["nom"])

		var jauge_x := 294.0 if not est_defense else 290.0
		var jauge := _creer_jauge(
			Rect2(jauge_x, y + 21, 278, 22),
			definition["couleur"], Color("#d8b67e"))
		jauge.tooltip_text = "Comparaison avec la caractéristique la plus élevée."

		var valeur_x := 580.0 if not est_defense else 575.0
		var valeur := _ajouter_label(
			Rect2(valeur_x, y + 8, 59, 44), "0", 18, ENCRE, HORIZONTAL_ALIGNMENT_RIGHT)
		_valeurs_stats[cle] = valeur
		_jauges_stats[cle] = jauge

		var bouton_x := 649.0
		var bouton_y := y + 5.0
		var bouton := TextureButton.new()
		bouton.texture_normal = BOUTON_PLUS
		bouton.texture_hover = BOUTON_PLUS
		bouton.texture_pressed = BOUTON_PLUS
		bouton.texture_disabled = BOUTON_PLUS_INACTIF
		bouton.ignore_texture_size = true
		bouton.position = Vector2(bouton_x, bouton_y)
		bouton.size = Vector2(54, 54)
		bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		bouton.accessibility_name = "Ajouter un point en %s" % str(definition["nom"])
		bouton.tooltip_text = "Ajouter un point en %s" % str(definition["nom"])
		bouton.pressed.connect(_emettre_ajout_stat.bind(cle))
		bouton.gui_input.connect(_emettre_stat_gui_input.bind(cle))
		add_child(bouton)
		_boutons_stats[cle] = bouton

func _ajouter_icone(texture: Texture2D, rectangle: Rect2, teinte: Color) -> void:
	var icone := TextureRect.new()
	icone.texture = texture
	icone.position = rectangle.position
	icone.size = rectangle.size
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.modulate = teinte
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icone)

func _emettre_ajout_stat(cle: String) -> void:
	ajout_stat_demande.emit(cle)

func _emettre_stat_gui_input(evenement: InputEvent, cle: String) -> void:
	stat_gui_input.emit(evenement, cle)

func _creer_jauge(rectangle: Rect2, couleur_remplissage: Color, couleur_fond: Color) -> ProgressBar:
	var jauge := ProgressBar.new()
	jauge.position = rectangle.position
	jauge.size = rectangle.size
	jauge.min_value = 0
	jauge.max_value = 1
	jauge.value = 0
	jauge.show_percentage = false
	jauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jauge.add_theme_stylebox_override("background", _stylebox(couleur_fond, BORDURE, 8, 1))
	jauge.add_theme_stylebox_override("fill", _stylebox(couleur_remplissage, couleur_remplissage, 7, 0))
	add_child(jauge)
	return jauge

func _creer_bouton_action(rectangle: Rect2, texte: String) -> Button:
	var bouton := Button.new()
	bouton.position = rectangle.position
	bouton.size = rectangle.size
	bouton.text = texte
	bouton.add_theme_font_size_override("font_size", 14)
	bouton.add_theme_color_override("font_color", Color("#fff1d2"))
	bouton.add_theme_stylebox_override("normal", _stylebox(Color("#713027"), Color("#d1a153"), 7, 2))
	bouton.add_theme_stylebox_override("hover", _stylebox(Color("#914534"), Color("#f0d28e"), 7, 2))
	bouton.add_theme_stylebox_override("pressed", _stylebox(Color("#4b1e20"), Color("#d1a153"), 7, 2))
	bouton.add_theme_stylebox_override("disabled", _stylebox(Color("#60483b"), Color("#7d674f"), 7, 2))
	bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_child(bouton)
	return bouton

func _ajouter_panneau(rectangle: Rect2, fond: Color, bordure: Color, rayon: int) -> Panel:
	var panneau := Panel.new()
	panneau.position = rectangle.position
	panneau.size = rectangle.size
	panneau.add_theme_stylebox_override("panel", _stylebox(fond, bordure, rayon, 1))
	panneau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panneau)
	return panneau

func _ajouter_label(
	rectangle: Rect2,
	texte: String,
	taille: int,
	couleur: Color,
	alignement: int
) -> Label:
	var etiquette := Label.new()
	etiquette.position = rectangle.position
	etiquette.size = rectangle.size
	etiquette.text = texte
	etiquette.horizontal_alignment = alignement
	etiquette.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiquette.clip_text = true
	etiquette.add_theme_font_size_override("font_size", taille)
	etiquette.add_theme_color_override("font_color", couleur)
	etiquette.add_theme_color_override("font_outline_color", Color("#f6e2bd"))
	etiquette.add_theme_constant_override("outline_size", 1)
	etiquette.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(etiquette)
	return etiquette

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
	style.corner_radius_bottom_right = rayon
	style.corner_radius_bottom_left = rayon
	style.content_margin_left = 6
	style.content_margin_top = 2
	style.content_margin_right = 6
	style.content_margin_bottom = 2
	return style

func actualiser(points_en_attente: Dictionary, portrait: Texture2D) -> void:
	_nom.text = Personnage.nom
	_nom.tooltip_text = Personnage.nom
	_race_classe_niveau.text = "Niv. %d · %s · %s" % [
		Personnage.niveau, Personnage.nom_race(), Personnage.nom_classe(),
	]
	_prime.text = "Prime : non attribuée"
	_portrait.texture = portrait

	var vie_max := maxi(
		Personnage.vie_max + Personnage.PV_PAR_VITALITE * int(points_en_attente.get("vitalite", 0)), 1)
	_vie.max_value = vie_max
	_vie.value = clampi(Personnage.vie, 0, vie_max)
	_vie_texte.text = "Vie %d / %d" % [Personnage.vie, vie_max]
	var xp_max := maxi(Personnage.xp_prochain_niveau(), 1)
	_xp.max_value = xp_max
	_xp.value = clampi(Personnage.xp, 0, xp_max)
	_xp_texte.text = "XP %d/%d" % [Personnage.xp, xp_max]
	_berry.text = "Berry %s" % _berry_abrege(Personnage.berry)
	_berry.tooltip_text = "Berry : %d" % Personnage.berry

	var en_attente := 0
	var valeurs: Dictionary = {}
	var valeur_max := 0
	for cle in Personnage.caracteristiques:
		var valeur := int(Personnage.caracteristiques[cle]) + int(points_en_attente.get(cle, 0))
		valeurs[cle] = valeur
		valeur_max = maxi(valeur_max, valeur)
		en_attente += int(points_en_attente.get(cle, 0))
	var restants := maxi(Personnage.points_statistique - en_attente, 0)
	_points.text = "Points de capital : %d" % restants
	if en_attente > 0:
		_points.text += " · %d en attente" % en_attente
	_bouton_valider.disabled = en_attente == 0
	_bouton_reinitialiser.disabled = en_attente == 0

	for definition: Dictionary in STATS:
		var cle := str(definition["cle"])
		var valeur := int(valeurs.get(cle, 0))
		var valeur_stat: Label = _valeurs_stats[cle] as Label
		var jauge: ProgressBar = _jauges_stats[cle] as ProgressBar
		var bouton: TextureButton = _boutons_stats[cle] as TextureButton
		valeur_stat.text = str(valeur)
		jauge.max_value = maxi(valeur_max, 1)
		jauge.value = valeur
		bouton.disabled = restants <= 0

func _berry_abrege(montant: int) -> String:
	var signe := "-" if montant < 0 else ""
	var valeur := absi(montant)
	if valeur >= 1_000_000_000:
		return "%s%.1fG" % [signe, float(valeur) / 1_000_000_000.0]
	if valeur >= 1_000_000:
		return "%s%.1fM" % [signe, float(valeur) / 1_000_000.0]
	if valeur >= 10_000:
		return "%s%.1fk" % [signe, float(valeur) / 1_000.0]
	return "%s%s" % [signe, str(valeur)]
