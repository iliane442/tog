# pnj.gd — sur le nœud racine CharacterBody2D ou Node2D du PNJ
extends Node2D

const CLIC_EXPLORATION := preload("res://scripts/world/clic_exploration.gd")

# Dimension de la zone cliquable autour du PNJ (englobe le sprite)
@export var largeur_zone_clic: float = 128.0
@export var hauteur_zone_clic: float = 160.0

# chaîne des quêtes proposées par ce PNJ, dans l'ordre ; la première non
# terminée et non déjà en cours est proposée à chaque dialogue
@export var chain_quetes: Array[String] = ["1"]
@export var nom_affiche: String
@export_multiline var paroles: String

@onready var area: Area2D = $Area2D
@onready var sprite: Sprite2D = $Sprite2D

const shader_surlignage := preload("res://assets/shaders/surlignage.gdshader")

signal dialogue_opened(quest_id: String, pnj: Node2D)

var player_near: bool = false
# vrai quand on a cliqué sur le PNJ depuis loin : dialogue dès l'arrivée
var interaction_en_attente := false

func _ready() -> void:
	add_to_group("entites_minicarte")
	var mat := ShaderMaterial.new()
	mat.shader = shader_surlignage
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
		if not _clic_sur_pnj(get_global_mouse_position()):
			return
		var joueur := get_tree().get_first_node_in_group("player")
		if joueur != null and joueur.has_method("rejoindre_interaction"):
			joueur.rejoindre_interaction(global_position, ouvrir_dialogue)
			get_viewport().set_input_as_handled()
			return
		if player_near:
			ouvrir_dialogue()
			# le clic n'envoie pas le joueur ailleurs
			get_viewport().set_input_as_handled()
		else:
			# le clic propage au joueur (il marche vers le PNJ),
			# dialogue dès qu'il entre dans la zone
			interaction_en_attente = true

func _clic_sur_pnj(point: Vector2) -> bool:
	var zone := Rect2(
		Vector2(-largeur_zone_clic / 2.0, -hauteur_zone_clic + 20.0),
		Vector2(largeur_zone_clic, hauteur_zone_clic)
	)
	return zone.has_point(CLIC_EXPLORATION.point_local(self, self, point))

# Détermine la quête à proposer : la première de la chaîne qui n'est ni déjà
# en cours ni terminée (y compris lors d'une session précédente).
# Renvoie "" quand il n'y a plus de quête à proposer.
func quest_suivante() -> String:
	var proposables := quetes_proposables()
	return str(proposables[0]) if not proposables.is_empty() else ""

# Toutes les quêtes de la chaîne encore proposables (non faites, disponibles) :
# plusieurs quêtes alternatives = le dialogue offre un vrai choix.
func quetes_proposables() -> Array:
	var liste: Array = []
	for id_quete in chain_quetes:
		if not QuestManager.quetes.has(id_quete):
			continue
		if QuestManager.quetes_actives.has(id_quete) or QuestManager.est_deja_terminee(id_quete):
			continue
		if not QuestManager.est_disponible(id_quete):
			continue
		liste.append(id_quete)
	return liste

# Première quête de la chaîne en cours chez ce PNJ. Renvoie "" sinon.
func quete_en_cours() -> String:
	for id_quete in chain_quetes:
		if QuestManager.quetes_actives.has(id_quete):
			return id_quete
	return ""

# Première quête de la chaîne dont l'objectif est atteint : c'est à ce
# PNJ que le joueur doit la rendre pour la valider. Renvoie "" sinon.
func quete_a_valider() -> String:
	for id_quete in chain_quetes:
		if QuestManager.est_prete(id_quete):
			return id_quete
	return ""

func repere_minicarte() -> Dictionary:
	var nom := nom_affiche if not nom_affiche.is_empty() else str(name)
	var quete := quest_suivante()
	if not quete.is_empty():
		return {"categorie": "quetes", "nom": nom, "role": str(QuestManager.quetes[quete]["titre"])}
	var a_valider := quete_a_valider()
	if not a_valider.is_empty():
		return {"categorie": "validation", "nom": nom,
			"role": "À valider · " + str(QuestManager.quetes[a_valider]["titre"])}
	return {"categorie": "pnj", "nom": nom, "role": "Dialogue"}

func ouvrir_dialogue() -> void:
	# une quête active à son étape de choix et sans choix tranché ouvre le dialogue de choix
	for id_quete in chain_quetes:
		if QuestManager.quetes_actives.has(id_quete) and not QuestManager.est_prete(id_quete) \
				and QuestManager.quetes.has(id_quete):
			var choix: Dictionary = QuestManager.quetes[id_quete].get("choix", {})
			if not choix.is_empty() and int(QuestManager.quetes[id_quete].get("etape_choix", -1)) == QuestManager.etape_actuelle(id_quete) \
					and QuestManager.choix_fait(id_quete) == "":
				_ouvrir_choix_quete(id_quete)
				return
	# parler à ce PNJ fait avancer les quêtes de sa chaîne encore actives
	for id_quete in chain_quetes:
		if QuestManager.quetes_actives.has(id_quete) and not QuestManager.est_prete(id_quete):
			QuestManager.progresser(id_quete, "pnj:" + str(name))
	# une quête prête à être rendue passe avant toute nouvelle proposition
	var a_valider := quete_a_valider()
	if a_valider != "":
		dialogue_opened.emit(a_valider, self)
		return
	var proposables := quetes_proposables()
	if proposables.size() > 1:
		# plusieurs quêtes alternatives : vrai dialogue de choix
		get_tree().current_scene.get_node("DialogueUI").ouvrir_choix_quetes(proposables, self)
	elif proposables.size() == 1:
		dialogue_opened.emit(str(proposables[0]), self)
	elif paroles != "":
		get_tree().current_scene.get_node("DialogueUI").ouvrir_texte(nom_affiche, paroles)

# quête avec branches de choix : deux options proposées, chacune avec sa conséquence
func _ouvrir_choix_quete(id_quete: String) -> void:
	var branches: Array = QuestManager.quetes[id_quete].get("choix", {}).keys()
	var libelles := {
		"justice": "Conseiller la justice",
		"vengeance": "Conseiller la vengeance",
		"poser_symbole": "Poser ton symbole",
		"poser_emblement": "Poser ton emblème",
		"ne_rien_faire": "Ne rien faire",
		"payer": "Payer le visa",
		"forcer": "Forcer le passage",
	}
	var b1 := str(branches[0]) if branches.size() > 0 else ""
	var b2 := str(branches[1]) if branches.size() > 1 else ""
	var quest: Dictionary = QuestManager.quetes[id_quete]
	get_tree().current_scene.get_node("DialogueUI").ouvrir_choix(
		str(quest.get("titre", nom_affiche)), str(quest.get("description", "")),
		str(libelles.get(b1, b1)), QuestManager.choisir.bind(id_quete, b1),
		str(libelles.get(b2, b2)) if b2 != "" else "",
		QuestManager.choisir.bind(id_quete, b2) if b2 != "" else Callable())
