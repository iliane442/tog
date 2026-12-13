# Rencontre scriptée du port de Shells Town : cliquer sur le bateau échoué
# invoque la meute des cales (5 rats) en un seul combat de groupe. Aucun rat
# n'est visible sur la carte avant le clic.
extends Node2D

const CLIC_EXPLORATION := preload("res://scripts/world/clic_exploration.gd")
const ENNEMI := preload("res://scenes/ennemy.tscn")

# dimension de la zone cliquable autour du bateau
@export var largeur_zone_clic: float = 140.0
@export var hauteur_zone_clic: float = 140.0
@export var mob_id := 25
@export var groupe := "meute_cales"
@export var quetes: Array[String] = ["shells_rats"]
@export var nombre := 5
@export var pv_max := 30
@export var degats := 4
@export var etiquette := "Cales du bateau"

var _rats: Array = []
var _nettoyage_connecte := false

func _ready() -> void:
	add_to_group("entites_minicarte")
	var label := get_node_or_null("Etiquette")
	if label != null:
		label.text = etiquette

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not _clic_dans_zone(get_global_mouse_position()):
			return
		var manager := _combat_manager()
		if manager != null and manager.en_combat:
			return
		var joueur := get_tree().get_first_node_in_group("player")
		if joueur != null and joueur.has_method("rejoindre_interaction"):
			joueur.rejoindre_interaction(global_position, _lancer_rencontre)
			get_viewport().set_input_as_handled()

func _clic_dans_zone(point: Vector2) -> bool:
	var zone := Rect2(
		Vector2(-largeur_zone_clic / 2.0, -hauteur_zone_clic + 20.0),
		Vector2(largeur_zone_clic, hauteur_zone_clic)
	)
	return zone.has_point(CLIC_EXPLORATION.point_local(self, self, point))

func _combat_manager() -> Node:
	var parent := get_parent()
	if parent != null and parent.get_node_or_null("CombatManager") != null:
		return parent.get_node("CombatManager")
	return get_tree().current_scene.get_node_or_null("CombatManager")

func _lancer_rencontre() -> void:
	var manager := _combat_manager()
	if manager == null or manager.en_combat or not _rats.is_empty():
		return
	var parent: Node = get_parent().get_node_or_null("Rencontres")
	if parent == null:
		parent = get_parent()
	for i in nombre:
		var rat: Node = ENNEMI.instantiate()
		rat.name = "RatDesCales%d" % (i + 1)
		rat.mob_id = mob_id
		rat.groupe = groupe
		rat.quetes_a_progresser = quetes
		rat.nom = "Rat des cales"
		rat.utiliser_nom_personnalise = true
		rat.pv_max = pv_max
		rat.degats_attaque = degats
		rat.portee_attaque = 1
		rat.niveau_personnalise = 1
		rat.rayon_patrouille = 0.0
		rat.position = global_position + Vector2(28.0 * (i - (nombre - 1) / 2.0), 10.0 * (i % 2))
		parent.add_child(rat)
		_rats.append(rat)
	if not _nettoyage_connecte:
		manager.combat_termine.connect(_nettoyer_rats)
		_nettoyage_connecte = true
	manager.lancer_combat(_rats)

func _nettoyer_rats(_victoire: bool) -> void:
	for rat in _rats:
		if is_instance_valid(rat):
			rat.queue_free()
	_rats.clear()

func repere_minicarte() -> Dictionary:
	var scene := get_tree().current_scene.scene_file_path.get_file().get_basename()
	for id in quetes:
		if QuestManager.action_valide(id, "combat", scene):
			return {"categorie": "objectif", "quete": id, "nom": etiquette,
				"role": str(QuestManager.get_quest(id)["titre"])}
	return {"categorie": "rencontres", "nom": etiquette,
		"role": "Affronter les %d rats en un seul combat" % nombre}
