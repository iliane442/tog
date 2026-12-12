# boutique_marchand_ui.gd — catalogue du marchand ambulant (achat) et
# rachat des objets du joueur (vente), avec barre de recherche
# (CanvasLayer MarchandUI)
extends CanvasLayer

const MARITIME := preload("res://scripts/world/navigation_maritime.gd")
const ICONE_DEFAUT := "res://addons/pixel_ui_fantasy/icons/chest.png"
# anti-rebond de la saisie : ne reconstruit pas la liste à chaque frappe
const DELAI_RECHERCHE := 0.15
# taux de rachat du marchand : moitié du prix de base
const TAUX_RACHAT := 0.5

@onready var fenetre: PanelContainer = $Fenetre
@onready var titre: Label = $Fenetre/VBox/Titre
@onready var label_argent: Label = $Fenetre/VBox/Argent
@onready var btn_acheter: Button = $Fenetre/VBox/Onglets/BtnAcheter
@onready var btn_vendre: Button = $Fenetre/VBox/Onglets/BtnVendre
@onready var panneau_acheter: VBoxContainer = $Fenetre/VBox/PanneauAcheter
@onready var recherche: LineEdit = $Fenetre/VBox/PanneauAcheter/Recherche
@onready var compteur: Label = $Fenetre/VBox/PanneauAcheter/Compteur
@onready var liste: VBoxContainer = $Fenetre/VBox/PanneauAcheter/Defilement/Liste
@onready var panneau_vendre: VBoxContainer = $Fenetre/VBox/PanneauVendre
@onready var total_vente: Label = $Fenetre/VBox/PanneauVendre/TotalVente
@onready var liste_vente: VBoxContainer = $Fenetre/VBox/PanneauVendre/DefilementVente/ListeVente
@onready var btn_tout_vendre: Button = $Fenetre/VBox/PanneauVendre/BoutonsVendre/BtnToutVendre
@onready var popup: Label = $Fenetre/VBox/Popup
@onready var btn_fermer: Button = $Fenetre/VBox/Boutons/Fermer

var _tween_popup: Tween
var _minuteur: Timer
# catalogue complet : [{id: String, nom: String, prix: int}]
var _catalogue: Array = []
# vrai quand la boutique ne liste que les ressources de base du métier
var _mode_fournitures := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	fenetre.visible = false
	btn_fermer.pressed.connect(fermer)
	popup.modulate.a = 0.0
	_minuteur = Timer.new()
	_minuteur.one_shot = true
	_minuteur.wait_time = DELAI_RECHERCHE
	_minuteur.timeout.connect(_rafraichir)
	add_child(_minuteur)
	recherche.text_changed.connect(func(_texte: String) -> void: _minuteur.start())
	btn_acheter.toggled.connect(_on_onglet_acheter)
	btn_vendre.toggled.connect(_on_onglet_vendre)
	btn_tout_vendre.pressed.connect(_tout_vendre)

func ouvrir(nom_marchand: String = "Marchand Ambulant", profession_id: int = 0, mode_fournitures: bool = false) -> void:
	titre.text = nom_marchand
	_mode_fournitures = mode_fournitures
	_charger_catalogue(profession_id)
	fenetre.visible = true
	btn_acheter.set_pressed_no_signal(true)
	btn_vendre.set_pressed_no_signal(false)
	_afficher_achat()
	get_tree().paused = true
	recherche.grab_focus()

func fermer() -> void:
	fenetre.visible = false
	get_tree().paused = false

func _unhandled_input(event: InputEvent) -> void:
	if fenetre.visible and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		fermer()
		get_viewport().set_input_as_handled()

func _on_onglet_acheter(pressed: bool) -> void:
	if pressed:
		btn_vendre.button_pressed = false
		_afficher_achat()

func _on_onglet_vendre(pressed: bool) -> void:
	if pressed:
		btn_acheter.button_pressed = false
		_afficher_vente()

func _afficher_achat() -> void:
	panneau_acheter.visible = true
	panneau_vendre.visible = false
	_rafraichir()
	recherche.grab_focus()

func _afficher_vente() -> void:
	panneau_acheter.visible = false
	panneau_vendre.visible = true
	_rafraichir_vente()

func _charger_catalogue(profession_id: int) -> void:
	_catalogue.clear()
	var filtre := ""
	var tri := "type, base_price, id"
	if _mode_fournitures and profession_id > 0:
		# ressources de base (type 'ressource', ache tables) utilisées par les
		# crafts actifs de la profession de l'atelier
		filtre = (
			" AND type = 'ressource'"
			+ " AND id IN (SELECT ing.ingredient_id FROM item_craft_ingredients ing"
			+ " JOIN crafts c ON c.result_item_id = ing.item_id"
			+ " WHERE c.is_active = 1 AND c.profession_id = %d)" % profession_id
		)
		tri = "base_price, id"
	elif profession_id > 0:
		filtre = (
			" AND id IN (SELECT ing.ingredient_id FROM item_craft_ingredients ing"
			+ " JOIN items composant ON composant.id = ing.ingredient_id"
			+ " JOIN crafts c ON c.result_item_id = ing.item_id"
			+ " WHERE c.is_active = 1 AND c.profession_id = %d"
			+ " AND (composant.type = 'ressource'"
			+ " OR (composant.type = 'consumable' AND c.required_profession_level <= 10))"
			+ " UNION SELECT result_item_id FROM crafts"
			+ " WHERE is_active = 1 AND profession_id = %d AND required_profession_level <= 5)"
		) % [profession_id, profession_id]
		tri = "base_price, id"
	for ligne in BaseDonnees.lire(
		"SELECT id, name, base_price FROM items"
		+ " WHERE is_active = 1 AND base_price > 0" + filtre
		+ " ORDER BY " + tri + ";"):
		_catalogue.append({
			"id": str(ligne["id"]),
			"nom": str(ligne["name"]),
			"prix": int(ligne["base_price"]),
		})

	if profession_id > 0:
		return
	for port: String in MARITIME.voisins(MARITIME.identifiant(Navires.port_courant())):
		for est_eternel: bool in [false, true]:
			var id := MARITIME.eternel(port) if est_eternel else MARITIME.carte(port)
			_catalogue.push_front({"id": id, "nom": Inventaire.nom_objet(id), "prix": MARITIME.prix_article(port, est_eternel)})

func _rafraichir() -> void:
	label_argent.text = "Berry : %d" % Personnage.berry
	if panneau_acheter.visible:
		_rafraichir_achat()
	elif panneau_vendre.visible:
		_rafraichir_vente()

func _rafraichir_achat() -> void:
	for enfant in liste.get_children():
		enfant.queue_free()
	var filtre := _normaliser(recherche.text)
	var trouves := 0
	for article in _catalogue:
		if filtre != "" and not _normaliser(str(article["nom"])).contains(filtre):
			continue
		trouves += 1
		liste.add_child(_creer_ligne(article))
	if trouves == 0:
		var vide := Label.new()
		vide.text = "Aucun article ne correspond à ta recherche."
		vide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		liste.add_child(vide)
	compteur.text = "%d article(s)" % trouves

func _rafraichir_vente() -> void:
	label_argent.text = "Berry : %d" % Personnage.berry
	for enfant in liste_vente.get_children():
		enfant.queue_free()
	var ids := Inventaire.objets.keys()
	ids.sort()
	var total := 0
	var vendables := 0
	for id in ids:
		var qte: int = int(Inventaire.objets[id])
		if qte <= 0:
			continue
		var details := Inventaire.details_objet(str(id))
		var prix_unite := int(int(details.get("prix", 0)) * TAUX_RACHAT)
		if prix_unite < 1:
			continue
		vendables += 1
		total += prix_unite * qte
		liste_vente.add_child(_creer_ligne_vente(str(id), qte, prix_unite))
	if vendables == 0:
		var vide := Label.new()
		vide.text = "Aucun objet à revendre."
		vide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		liste_vente.add_child(vide)
	total_vente.text = "Total si tout est vendu : %d Berry" % total
	btn_tout_vendre.disabled = vendables == 0

# comparaison sans casse ni accents pour la recherche
func _normaliser(texte: String) -> String:
	var epure := texte.to_lower().strip_edges()
	var accents := {
		"é": "e", "è": "e", "ê": "e", "ë": "e",
		"à": "a", "â": "a", "ä": "a", "î": "i", "ï": "i",
		"ô": "o", "ö": "o", "û": "u", "ù": "u", "ü": "u",
		"ç": "c", "œ": "oe",
	}
	for accent in accents:
		epure = epure.replace(accent, accents[accent])
	return epure

func _creer_ligne(article: Dictionary) -> HBoxContainer:
	var id: String = article["id"]
	var prix: int = article["prix"]
	var details := Inventaire.details_objet(id)
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 14)
	ligne.custom_minimum_size = Vector2(0, 48)

	var icone := TextureRect.new()
	icone.custom_minimum_size = Vector2(36, 36)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.texture = _icone(details)
	ligne.add_child(icone)

	var nom := Label.new()
	nom.text = str(article["nom"])
	nom.tooltip_text = str(details["description"])
	nom.add_theme_color_override("font_color", details["couleur_rarete"])
	nom.add_theme_font_size_override("font_size", 19)
	nom.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ligne.add_child(nom)

	var prix_label := Label.new()
	prix_label.text = "%d Berry" % prix
	prix_label.add_theme_font_size_override("font_size", 19)
	prix_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ligne.add_child(prix_label)

	# quantité achetable d'un coup, plafonnée à ce que la bourse suit
	var quantite := SpinBox.new()
	quantite.min_value = 1
	quantite.max_value = maxi(1, floori(float(Personnage.berry) / float(prix)))
	quantite.value = 1
	quantite.custom_minimum_size = Vector2(84, 0)
	quantite.tooltip_text = "Quantité à acheter"
	ligne.add_child(quantite)

	var bouton := Button.new()
	bouton.text = "Acheter"
	bouton.disabled = Personnage.berry < prix
	bouton.pressed.connect(_acheter.bind(id, prix, quantite))
	quantite.value_changed.connect(func(_valeur: float) -> void:
		bouton.disabled = Personnage.berry < prix * int(quantite.value))
	ligne.add_child(bouton)
	return ligne

func _creer_ligne_vente(id: String, qte: int, prix_unite: int) -> HBoxContainer:
	var details := Inventaire.details_objet(id)
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 14)
	ligne.custom_minimum_size = Vector2(0, 48)

	var icone := TextureRect.new()
	icone.custom_minimum_size = Vector2(36, 36)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.texture = _icone(details)
	ligne.add_child(icone)

	var nom := Label.new()
	nom.text = "%s ×%d" % [Inventaire.nom_objet(id), qte]
	nom.tooltip_text = str(details["description"])
	nom.add_theme_color_override("font_color", details["couleur_rarete"])
	nom.add_theme_font_size_override("font_size", 19)
	nom.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ligne.add_child(nom)

	var prix_label := Label.new()
	prix_label.text = "%d Berry/u" % prix_unite
	prix_label.add_theme_font_size_override("font_size", 19)
	prix_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ligne.add_child(prix_label)

	# quantité vendable d'un coup, bornée par ce que tu possèdes
	var quantite := SpinBox.new()
	quantite.min_value = 1
	quantite.max_value = maxi(1, qte)
	quantite.value = maxi(1, qte)
	quantite.custom_minimum_size = Vector2(84, 0)
	quantite.tooltip_text = "Quantité à vendre"
	ligne.add_child(quantite)

	var bouton := Button.new()
	bouton.text = "Vendre"
	bouton.pressed.connect(_vendre.bind(id, prix_unite, quantite))
	ligne.add_child(bouton)
	return ligne

func _acheter(id: String, prix: int, quantite: SpinBox) -> void:
	var nombre := maxi(1, int(quantite.value))
	var total := prix * nombre
	if Personnage.berry < total:
		return
	Inventaire.ajouter_objet(id, nombre)
	Personnage.ajouter_berry(-total)
	if nombre > 1:
		_annonce("Acheté : %s ×%d (%d Berry)" % [Inventaire.nom_objet(id), nombre, total])
	else:
		_annonce("Acheté : %s" % Inventaire.nom_objet(id))
	_rafraichir()

func _vendre(id: String, prix_unite: int, quantite: SpinBox) -> void:
	var nombre := maxi(1, int(quantite.value))
	var possedes := int(Inventaire.objets.get(id, 0))
	nombre = mini(nombre, possedes)
	if nombre <= 0:
		return
	Inventaire.retirer_objet(id, nombre)
	Personnage.ajouter_berry(prix_unite * nombre)
	_annonce("Vendu : %s ×%d (+%d Berry)" % [Inventaire.nom_objet(id), nombre, prix_unite * nombre])
	_rafraichir_vente()

func _tout_vendre() -> void:
	var total := 0
	for id in Inventaire.objets.keys():
		var qte: int = int(Inventaire.objets[id])
		if qte <= 0:
			continue
		var details := Inventaire.details_objet(str(id))
		var prix_unite := int(int(details.get("prix", 0)) * TAUX_RACHAT)
		if prix_unite < 1:
			continue
		Inventaire.retirer_objet(str(id), qte)
		total += prix_unite * qte
	if total > 0:
		Personnage.ajouter_berry(total)
		_annonce("Tout vendu : +%d Berry" % total)
	_rafraichir_vente()

func _annonce(texte: String) -> void:
	popup.text = texte
	popup.modulate.a = 1.0
	if _tween_popup != null and _tween_popup.is_valid():
		_tween_popup.kill()
	_tween_popup = create_tween()
	_tween_popup.tween_interval(1.2)
	_tween_popup.tween_property(popup, "modulate:a", 0.0, 0.5)

func _icone(details: Dictionary) -> Texture2D:
	var chemin: String = details.get("chemin_icone", "")
	if chemin != "" and ResourceLoader.exists(chemin):
		return load(chemin)
	return load(ICONE_DEFAUT)
