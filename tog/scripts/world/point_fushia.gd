extends Node2D

const CLIC_EXPLORATION := preload("res://scripts/world/clic_exploration.gd")

@export var titre: String
@export_multiline var description: String
@export var quete: String
@export var objet: String
@export var quantite := 1
@export var retour_secondes := 45.0
@export var interlocuteur := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var etiquette: Label = $Etiquette

var _disponible := true

func _ready() -> void:
	if objet != "" or quete != "":
		add_to_group("entites_minicarte")
	var action := "Lire · "
	if objet != "":
		action = "Récolter · "
	elif interlocuteur:
		action = "Parler à "
	etiquette.text = action + titre
	etiquette.hide()

func repere_minicarte() -> Dictionary:
	if not _disponible:
		return {}
	# un point lié à une quête en cours est l'endroit où aller (sauf si
	# la quête est déjà prête à être rendue ailleurs)
	if quete != "" and QuestManager.quetes_actives.has(quete) \
			and not QuestManager.est_prete(quete) and QuestManager.quetes.has(quete):
		var role := "Parler · " if interlocuteur else "Quête · "
		return {"categorie": "objectif", "nom": titre,
			"role": role + str(QuestManager.quetes[quete]["titre"])}
	if objet == "":
		return {}
	return {"categorie": "ressources", "nom": titre, "role": "À récolter"}

func _process(_delta: float) -> void:
	etiquette.visible = _disponible and _survole()

func _survole() -> bool:
	return sprite.get_rect().grow(8.0).has_point(CLIC_EXPLORATION.souris_locale(sprite, self))

func _unhandled_input(event: InputEvent) -> void:
	if not _disponible or not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if not _survole() or get_tree().current_scene.get_node("CombatManager").en_combat:
		return
	var joueur := get_tree().get_first_node_in_group("player")
	if joueur != null:
		joueur.rejoindre_interaction(global_position, _interagir)
		get_viewport().set_input_as_handled()

func _interagir() -> void:
	if not _disponible:
		return
	if objet == "":
		if quete != "" and QuestManager.quetes_actives.has(quete) and QuestManager.quetes.has(quete) \
				and str(QuestManager.quetes[quete].get("type", "")) == "choix" \
				and int(QuestManager.quetes[quete].get("etape_choix", -1)) == QuestManager.etape_actuelle(quete) \
				and QuestManager.choix_fait(quete) == "":
			_ouvrir_choix_quete(quete)
			return
		if quete != "":
			QuestManager.progresser(quete, str(name))
		get_tree().current_scene.get_node("DialogueUI").ouvrir_texte(titre, description)
		return
	_disponible = false
	sprite.modulate.a = 0.38
	etiquette.hide()
	Inventaire.ajouter_objet(objet, quantite)
	if quete != "":
		QuestManager.progresser(quete)
	get_tree().current_scene.afficher_info_fushia("+%d %s" % [quantite, Inventaire.nom_objet(objet)])
	await get_tree().create_timer(retour_secondes, false).timeout
	_disponible = true
	sprite.modulate.a = 1.0

# quête de type "choix" : deux branches proposées, chacune avec sa conséquence
func _ouvrir_choix_quete(id_quete: String) -> void:
	var branches: Array = QuestManager.quetes[id_quete].get("choix", {}).keys()
	var libelles := {
		"poser_symbole": "Poser ton symbole",
		"poser_emblement": "Poser ton emblème",
		"ne_rien_faire": "Ne rien faire",
		"payer": "Payer le visa",
		"forcer": "Forcer le passage",
	}
	var b1 := str(branches[0]) if branches.size() > 0 else ""
	var b2 := str(branches[1]) if branches.size() > 1 else ""
	get_tree().current_scene.get_node("DialogueUI").ouvrir_choix(
		titre, description,
		str(libelles.get(b1, b1)), QuestManager.choisir.bind(id_quete, b1),
		str(libelles.get(b2, b2)) if b2 != "" else "",
		QuestManager.choisir.bind(id_quete, b2) if b2 != "" else Callable())
