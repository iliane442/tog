# capitaine_ferry.gd — PNJ capitaine de la navette entre deux îles
extends Node2D

const CLIC_EXPLORATION := preload("res://scripts/world/clic_exploration.gd")

# Dimension de la zone cliquable autour du PNJ (englobe le sprite)
@export var largeur_zone_clic: float = 128.0
@export var hauteur_zone_clic: float = 160.0

@export var nom_affiche: String
@export_multiline var paroles: String
# scène de destination (@export_file génère le sélecteur dans l'éditeur)
@export_file("*.tscn") var destination: String
# nom du Marker2D d'arrivée sous Arrivees dans la scène cible
@export var arrivee: StringName
@export var libelle_traversee: String = "Prendre le bateau"

@onready var area: Area2D = $Area2D
@onready var sprite: Sprite2D = $Sprite2D

const shader_surlignage := preload("res://assets/shaders/surlignage.gdshader")

var player_near: bool = false
# vrai quand on a cliqué sur le PNJ depuis loin : dialogue dès l'arrivée
var interaction_en_attente := false

func _ready() -> void:
	add_to_group("entites_minicarte")
	var mat := ShaderMaterial.new()
	mat.shader = shader_surlignage
	mat.set_shader_parameter("surligne", false)
	sprite.material = mat
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	var survol := _clic_sur_pnj(get_global_mouse_position())
	if sprite.material.get_shader_parameter("surligne") != survol:
		sprite.material.set_shader_parameter("surligne", survol)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = true
		if interaction_en_attente:
			interaction_en_attente = false
			ouvrir_dialogue()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_near = false
		interaction_en_attente = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _clic_sur_pnj(get_global_mouse_position()) and _approcher_dialogue():
			get_viewport().set_input_as_handled()

func _approcher_dialogue() -> bool:
	var joueur := get_tree().get_first_node_in_group("player")
	if joueur != null and joueur.has_method("rejoindre_interaction"):
		joueur.rejoindre_interaction(global_position, ouvrir_dialogue)
		return true
	if player_near:
		ouvrir_dialogue()
		return true
	# Le joueur ouvre le dialogue en entrant dans la zone du capitaine.
	interaction_en_attente = true
	return false

func installer_repere_voyage(carte: Node) -> void:
	var nom := get_node_or_null("Nom") as Label
	var point := Vector2(0, -hauteur_zone_clic + 20.0)
	if nom != null:
		point = nom.position + Vector2(nom.size.x * 0.5, -3.0)
	var repere: Button = carte.ajouter_repere_voyage(self, point, "Navigation", _approcher_dialogue)
	repere.tooltip_text = nom_affiche + " · " + libelle_traversee

func _clic_sur_pnj(point: Vector2) -> bool:
	var zone := Rect2(
		Vector2(-largeur_zone_clic / 2.0, -hauteur_zone_clic + 20.0),
		Vector2(largeur_zone_clic, hauteur_zone_clic)
	)
	return zone.has_point(CLIC_EXPLORATION.point_local(self, self, point))

func ouvrir_dialogue() -> void:
	var scene := get_tree().current_scene
	var dialogue := scene.get_node("DialogueUI")
	if not Personnage.perso_cree:
		return
	var texte := paroles
	if scene.scene_file_path == Personnage.PORT_NAVIRE_DEFAUT and Personnage.escale_navire.is_empty():
		texte += "\n\nCorbin t’a laissé les clés de la Lanterne. La chaloupe t’y emmènera."
	var quai := scene.get_node_or_null("EscaleNavires")
	dialogue.ouvrir_choix(nom_affiche, texte, "Navigation", Navires.ouvrir_navigation.bind("quai"),
		"Prendre la chaloupe", quai.approcher if quai != null else _embarquer)

func _embarquer() -> void:
	Navires.embarquer()

func repere_minicarte() -> Dictionary:
	return {"categorie": "voyages", "nom": nom_affiche, "role": libelle_traversee}
