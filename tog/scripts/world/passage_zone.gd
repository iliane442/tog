extends Area2D

const CLIC_EXPLORATION := preload("res://scripts/world/clic_exploration.gd")

@export_file("*.tscn") var destination: String
@export var arrivee: StringName
@export var zone_clic := Rect2()

func _ready() -> void:
	add_to_group("entites_minicarte")
	set_process_unhandled_input(zone_clic.has_area())
	if not zone_clic.has_area():
		body_entered.connect(_traverser)

func _unhandled_input(evenement: InputEvent) -> void:
	if not (evenement is InputEventMouseButton and evenement.pressed and evenement.button_index == MOUSE_BUTTON_LEFT):
		return
	if not zone_clic.has_point(CLIC_EXPLORATION.souris_locale(self, self)):
		return
	if _approcher():
		get_viewport().set_input_as_handled()

func _approcher() -> bool:
	var joueur := get_tree().get_first_node_in_group("player")
	if joueur == null:
		return false
	joueur.rejoindre_interaction(global_position, _traverser.bind(joueur))
	return true

func installer_repere_voyage(carte: Node) -> void:
	var etiquette := get_node_or_null("Etiquette") as Label
	var point := zone_clic.get_center() if zone_clic.has_area() else Vector2.ZERO
	carte.ajouter_repere_voyage(self, point, _libelle(), _approcher)
	if etiquette != null:
		etiquette.hide()

func _traverser(corps: Node2D) -> void:
	if corps.is_in_group("player"):
		# franchir un passage fait avancer les quêtes d'exploration en cours
		QuestManager.progresser_type("exploration", "passage:" + str(name))
		get_tree().current_scene.rejoindre_zone(destination, arrivee)

func repere_minicarte() -> Dictionary:
	return {"categorie": "voyages", "nom": _libelle(), "role": "Passage"}

func _libelle() -> String:
	var etiquette := get_node_or_null("Etiquette") as Label
	return etiquette.text if etiquette != null else "Vers " + destination.get_file().get_basename().capitalize()
