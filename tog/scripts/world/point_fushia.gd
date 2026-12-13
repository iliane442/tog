extends Node2D

const CLIC_EXPLORATION := preload("res://scripts/world/clic_exploration.gd")

@export var titre: String
@export_multiline var description: String
@export var quete: String
@export_enum("lecture", "paiement") var action_quete := "lecture"
@export var objet: String
@export var quantite := 1
@export var retour_secondes := 45.0
@export var interlocuteur := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var etiquette: Label = $Etiquette

var _disponible := true
const AUTRES_QUETES := {
	"logue_panneaux": ["c6_reconstruction"],
	"orange_vivres": ["orange_oranges"],
}

func _ids_quetes() -> Array:
	return [quete] + AUTRES_QUETES.get(quete, [])

func _scene_actuelle() -> String:
	return get_tree().current_scene.scene_file_path.get_file().get_basename()

func _ready() -> void:
	if objet != "" or quete != "":
		add_to_group("entites_minicarte")
	var action := "Lire · "
	if objet != "":
		action = "Récolter · "
	elif action_quete == "paiement":
		action = "Utiliser · "
	elif interlocuteur:
		action = "Parler à "
	etiquette.text = action + titre
	etiquette.hide()

func repere_minicarte() -> Dictionary:
	if not _disponible:
		return {}
	var action := action_quete if objet.is_empty() else "recolte"
	for id: String in _ids_quetes():
		if QuestManager.action_valide(id, action, _scene_actuelle(), str(name)) or QuestManager.action_valide(id, "choix_point", _scene_actuelle()):
			return {"categorie": "objectif", "quete": id, "nom": titre,
				"role": str(QuestManager.get_quest(id)["titre"])}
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
	var scene := _scene_actuelle()
	if objet == "":
		var dialogue := get_tree().current_scene.get_node("DialogueUI")
		if QuestManager.action_valide(quete, "choix_point", scene):
			_ouvrir_choix_quete(quete, scene)
			return
		if action_quete == "paiement":
			var message := description
			if QuestManager.action_valide(quete, "paiement", scene, str(name)):
				var refus := QuestManager.action_au_repere(quete, "paiement", scene, "", str(name))
				message = "Le visa pour Grand Line est accordé." if refus.is_empty() else refus
			elif QuestManager.est_prete(quete) or QuestManager.est_deja_terminee(quete):
				message = "Ton visa pour Grand Line est déjà accordé."
			dialogue.ouvrir_texte(titre, message)
			return
		for id: String in _ids_quetes():
			QuestManager.progresser_action(id, "lecture", scene, str(name), scene + ":" + str(name))
		dialogue.ouvrir_texte(titre, description)
		return
	_disponible = false
	sprite.modulate.a = 0.38
	etiquette.hide()
	Inventaire.ajouter_objet(objet, quantite)
	for id: String in _ids_quetes():
		QuestManager.progresser_action(id, "recolte", scene, str(name))
	get_tree().current_scene.afficher_info_fushia("+%d %s" % [quantite, Inventaire.nom_objet(objet)])
	await get_tree().create_timer(retour_secondes, false).timeout
	_disponible = true
	sprite.modulate.a = 1.0

# quête de type "choix" : deux branches proposées, chacune avec sa conséquence
func _ouvrir_choix_quete(id_quete: String, scene: String) -> void:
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
		str(libelles.get(b1, b1)), QuestManager.choisir.bind(id_quete, b1, "choix_point", scene),
		str(libelles.get(b2, b2)) if b2 != "" else "",
		QuestManager.choisir.bind(id_quete, b2, "choix_point", scene) if b2 != "" else Callable(), id_quete)
