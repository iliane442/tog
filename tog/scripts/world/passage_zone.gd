extends Area2D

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
	if not zone_clic.has_point(get_local_mouse_position()):
		return
	var joueur := get_tree().get_first_node_in_group("player")
	if joueur != null:
		joueur.rejoindre_interaction(global_position, _traverser.bind(joueur))
		get_viewport().set_input_as_handled()

func _traverser(corps: Node2D) -> void:
	if corps.is_in_group("player"):
		get_tree().current_scene.rejoindre_zone(destination, arrivee)

func repere_minicarte() -> Dictionary:
	var etiquette := get_node_or_null("Etiquette") as Label
	var nom := etiquette.text if etiquette != null else "Changement de zone"
	return {"categorie": "voyages", "nom": nom, "role": "Passage"}
