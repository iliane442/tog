# dialogue_ui.gd — sur le CanvasLayer
extends CanvasLayer

@onready var panel: PanelContainer = $PanelContainer
@onready var texte: TextEdit = $PanelContainer/VBoxContainer/Texte
@onready var btn_accepter: Button = $PanelContainer/VBoxContainer/Accepter
@onready var btn_refuser: Button = $PanelContainer/VBoxContainer/Refuser

var pnj_actuel: Node2D
var quest_id_actuel: String
# libellé personnalisé + callback : le bouton Accepter devient un choix
# arbitraire (ex. « Prendre le bateau ») au lieu d'une quête
var _rappel_choix: Callable
var _libelle_choix: String
var _rappel_secondaire: Callable
var _btn_secondaire: Button
var _choix_quetes: OptionButton
var _titre_quete: Label
var _icones_quetes: Dictionary[bool, Texture2D]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	texte.editable = false
	panel.visible = false
	btn_accepter.pressed.connect(_on_accepter)
	btn_refuser.pressed.connect(_on_refuser)
	_btn_secondaire = Button.new()
	btn_refuser.get_parent().add_child(_btn_secondaire)
	btn_refuser.get_parent().move_child(_btn_secondaire, btn_refuser.get_index())
	_btn_secondaire.hide()
	_btn_secondaire.pressed.connect(_on_secondaire)
	_choix_quetes = OptionButton.new()
	_choix_quetes.hide()
	_choix_quetes.item_selected.connect(_afficher_quete_proposee)
	texte.get_parent().add_child(_choix_quetes)
	texte.get_parent().move_child(_choix_quetes, texte.get_index() + 1)
	_titre_quete = Label.new()
	_titre_quete.theme_type_variation = "Ribbon"
	_titre_quete.add_theme_font_size_override("font_size", 22)
	_titre_quete.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texte.get_parent().add_child(_titre_quete)
	texte.get_parent().move_child(_titre_quete, texte.get_index())
	for histoire: bool in [true, false]:
		var pastille := Image.create_empty(10, 10, false, Image.FORMAT_RGBA8)
		pastille.fill(QuestManager.COULEUR_HISTOIRE if histoire else QuestManager.COULEUR_SECONDAIRE)
		_icones_quetes[histoire] = ImageTexture.create_from_image(pastille)

func ouvrir(quest_id: String, pnj: Node2D) -> void:
	pnj_actuel = pnj
	quest_id_actuel = quest_id
	_rappel_choix = Callable()
	_libelle_choix = ""
	var quest = QuestManager.get_quest(quest_id)
	_afficher(quest.titre, quest.description, quest_id)

func ouvrir_texte(titre: String, description: String) -> void:
	pnj_actuel = null
	quest_id_actuel = ""
	_rappel_choix = Callable()
	_libelle_choix = ""
	_afficher(titre, description)

func ouvrir_choix(titre: String, description: String, libelle_bouton: String, rappel: Callable,
		libelle_secondaire := "", rappel_secondaire := Callable(), id_quete := "") -> void:
	pnj_actuel = null
	quest_id_actuel = ""
	_rappel_choix = rappel
	_libelle_choix = libelle_bouton
	_afficher(titre, description, id_quete)
	_rappel_secondaire = rappel_secondaire
	_btn_secondaire.text = libelle_secondaire
	_btn_secondaire.visible = rappel_secondaire.is_valid()

# Les PNJ peuvent proposer plus de deux quêtes dans le même dialogue.
func ouvrir_choix_quetes(ids: Array, pnj: Node2D) -> void:
	pnj_actuel = pnj
	quest_id_actuel = ""
	_rappel_choix = Callable()
	_afficher(pnj.nom_affiche, "Quêtes disponibles")
	_choix_quetes.clear()
	for histoire: bool in [true, false]:
		var groupe := ids.filter(func(id: String) -> bool: return QuestManager.est_quete_histoire(id) == histoire)
		if groupe.is_empty():
			continue
		_choix_quetes.add_separator(QuestManager.LIBELLE_HISTOIRE if histoire else QuestManager.LIBELLE_SECONDAIRE)
		for id: String in groupe:
			_choix_quetes.add_icon_item(_icones_quetes[histoire], str(QuestManager.get_quest(id)["titre"]))
			_choix_quetes.set_item_metadata(_choix_quetes.item_count - 1, id)
	_choix_quetes.select(-1)
	_choix_quetes.show()

func _afficher_quete_proposee(index: int) -> void:
	if index >= 0 and index < _choix_quetes.item_count and is_instance_valid(pnj_actuel):
		var id: Variant = _choix_quetes.get_item_metadata(index)
		if id is String:
			ouvrir(id, pnj_actuel)

func _afficher(titre: String, description: String, id_quete := "") -> void:
	_btn_secondaire.hide()
	_choix_quetes.hide()
	var a_quete := quest_id_actuel != ""
	var a_choix := _rappel_choix.is_valid()
	# une quête déjà en cours ne peut plus être acceptée : on la rend
	var a_validation := a_quete and QuestManager.quetes_actives.has(quest_id_actuel)
	btn_accepter.visible = a_quete or a_choix
	if a_choix:
		btn_accepter.text = _libelle_choix
	elif a_validation:
		btn_accepter.text = "Valider la quête"
	else:
		btn_accepter.text = "Accepter"
	btn_refuser.text = "Refuser" if btn_accepter.visible else "Fermer"
	panel.visible = true
	if a_validation:
		description += "\n\nObjectif atteint : rends cette quête à %s." % pnj_actuel.nom_affiche
	_titre_quete.visible = not id_quete.is_empty()
	if _titre_quete.visible:
		_titre_quete.text = titre
		_titre_quete.add_theme_color_override("font_color", QuestManager.couleur_quete(id_quete))
	texte.text = description if _titre_quete.visible else titre + "\n\n" + description
	get_tree().paused = true

func _unhandled_input(event: InputEvent) -> void:
	if panel.visible and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		fermer()
		get_viewport().set_input_as_handled()

func _on_accepter() -> void:
	if quest_id_actuel != "":
		if QuestManager.quetes_actives.has(quest_id_actuel):
			QuestManager.valider_quete(quest_id_actuel)
		else:
			QuestManager.accepter_quete(quest_id_actuel)
		fermer()
		return
	var rappel := _rappel_choix
	# fermer AVANT d'exécuter : le changement de zone refuse les pauses
	fermer()
	if rappel.is_valid():
		rappel.call()

func _on_refuser() -> void:
	fermer()

func _on_secondaire() -> void:
	var rappel := _rappel_secondaire
	fermer()
	if rappel.is_valid():
		rappel.call()

func fermer() -> void:
	panel.visible = false
	get_tree().paused = false
