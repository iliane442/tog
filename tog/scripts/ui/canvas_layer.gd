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

func ouvrir(quest_id: String, pnj: Node2D) -> void:
	pnj_actuel = pnj
	quest_id_actuel = quest_id
	_rappel_choix = Callable()
	_libelle_choix = ""
	var quest = QuestManager.get_quest(quest_id)
	_afficher(quest.titre, quest.description)

func ouvrir_texte(titre: String, description: String) -> void:
	pnj_actuel = null
	quest_id_actuel = ""
	_rappel_choix = Callable()
	_libelle_choix = ""
	_afficher(titre, description)

func ouvrir_choix(titre: String, description: String, libelle_bouton: String, rappel: Callable,
		libelle_secondaire := "", rappel_secondaire := Callable()) -> void:
	pnj_actuel = null
	quest_id_actuel = ""
	_rappel_choix = rappel
	_libelle_choix = libelle_bouton
	_afficher(titre, description)
	_rappel_secondaire = rappel_secondaire
	_btn_secondaire.text = libelle_secondaire
	_btn_secondaire.visible = rappel_secondaire.is_valid()

# dialogue de choix entre plusieurs quêtes alternatives proposées par un PNJ
func ouvrir_choix_quetes(ids: Array, pnj: Node2D) -> void:
	pnj_actuel = pnj
	quest_id_actuel = ""
	var textes: Array = []
	for id in ids:
		var q := QuestManager.get_quest(str(id))
		textes.append("• %s — %s" % [q.get("titre", ""), q.get("description", "")])
	_rappel_choix = _accepter_quete.bind(str(ids[0]))
	_libelle_choix = str(QuestManager.get_quest(str(ids[0])).get("titre", "Accepter"))
	if ids.size() > 1:
		_rappel_secondaire = _accepter_quete.bind(str(ids[1]))
	else:
		_rappel_secondaire = Callable()
	_afficher(pnj.nom_affiche, "Choisis ta voie :\n\n" + "\n\n".join(textes))
	_btn_secondaire.text = str(QuestManager.get_quest(str(ids[1])).get("titre", "")) if ids.size() > 1 else ""
	_btn_secondaire.visible = _rappel_secondaire.is_valid()

# accepte une quête depuis un dialogue de choix (fermeture comprise)
func _accepter_quete(id: String) -> void:
	QuestManager.accepter_quete(id)
	if QuestManager.nombre_etapes(id) > 1:
		QuestManager.progresser(id, "acceptation")
	fermer()

func _afficher(titre: String, description: String) -> void:
	_btn_secondaire.hide()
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
	texte.text = titre + "\n\n" + description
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
			# une quête multi-étapes compte son acceptation comme une étape
			if QuestManager.nombre_etapes(quest_id_actuel) > 1:
				QuestManager.progresser(quest_id_actuel, "acceptation")
		fermer()
		return
	var rappel := _rappel_choix
	# fermer AVANT d'exécuter : le changement de zone refuse les pauses
	fermer()
	rappel.call()

func _on_refuser() -> void:
	fermer()

func _on_secondaire() -> void:
	var rappel := _rappel_secondaire
	fermer()
	rappel.call()

func fermer() -> void:
	panel.visible = false
	get_tree().paused = false
