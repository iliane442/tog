extends "res://scripts/world/zone_isometrique.gd"

const PLANCHES := preload("res://assets/world/baratie/planches.png")
const PIERRE := preload("res://assets/world/orange_town/isometrique/tuiles/calcaire.png")
const LIMITE_SALLE := Rect2(64, 64, 576, 512)
const HAUTEUR_MUR := 140.0
const PORTEE_ETABLI := 82.0

@export var profession_id: int
@export var enseigne: String
@export var retour: StringName
@export var etabli: Texture2D
@export var marchand: String
@export var portrait_marchand: Texture2D
@export var fournisseur: String
@export var portrait_fournisseur: Texture2D
@export var couleur_tapis := Color("#725b4f")
@export var parquet := true

@onready var _salle: Node2D = $Salle
@onready var _poste: Marker2D = $Poste

func _enter_tree() -> void:
	$Sortie.arrivee = retour
	$Marchand.profession_id = profession_id
	$Marchand/NomMarchand.text = marchand
	$Marchand/Sprite2D.texture = portrait_marchand
	$Fournisseur.profession_id = profession_id
	$Fournisseur/NomFournisseur.text = fournisseur
	$Fournisseur/Sprite2D.texture = portrait_fournisseur
	$Paysage/Etabli.texture = etabli
	if etabli != null:
		var meuble: Sprite2D = $Paysage/Etabli
		meuble.scale = Vector2.ONE * (164.0 / etabli.get_width())
		meuble.offset.y = -etabli.get_height() * 0.46
	super._enter_tree()

func _ready() -> void:
	$CarteFushia/PanneauCarte/Marges/Colonne/Titre.text = enseigne
	var mini_carte := $CarteFushia/PanneauCarte/Marges/Colonne/Carte
	mini_carte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	super._ready()
	_salle.draw.connect(_dessiner_salle)
	_salle.queue_redraw()
	var meuble: Sprite2D = $Paysage/Etabli
	var haut := (meuble.global_position - _poste.global_position) + _redresser * Vector2(0, -160)
	ajouter_repere_voyage(_poste, haut, "Utiliser l'établi", _approcher_etabli)
	mini_carte.reperes[_poste.position] = "Établi"

func _unhandled_input(evenement: InputEvent) -> void:
	if not (evenement is InputEventMouseButton and evenement.pressed and evenement.button_index == MOUSE_BUTTON_LEFT):
		return
	var meuble: Sprite2D = $Paysage/Etabli
	if meuble.is_pixel_opaque(meuble.get_local_mouse_position()):
		_approcher_etabli()
		get_viewport().set_input_as_handled()

func a_portee_etabli_metier(id_profession: String) -> bool:
	return id_profession == str(profession_id) and _joueur.global_position.distance_to(_poste.global_position) <= PORTEE_ETABLI

func _approcher_etabli() -> void:
	_joueur.rejoindre_interaction(_poste.global_position, _utiliser_etabli)

func _utiliser_etabli() -> void:
	if a_portee_etabli_metier(Personnage.metier_perso()):
		$MenuUI.ouvrir("metiers")
	else:
		var metier := str(Personnage.professions().get(str(profession_id), {}).get("nom", "cet atelier"))
		afficher_info_fushia("Cet établi nécessite le métier %s." % metier)

func _dessiner_salle() -> void:
	var origine := LIMITE_SALLE.position
	var largeur := Vector2(LIMITE_SALLE.size.x, 0)
	var longueur := Vector2(0, LIMITE_SALLE.size.y)
	var haut := _redresser * Vector2(0, -HAUTEUR_MUR)
	_salle.draw_rect(LIMITE_SALLE.grow(4096), Color("#1b202e"))
	_salle.draw_set_transform(_redresser * Vector2(0, 25))
	_salle.draw_rect(LIMITE_SALLE.grow(3), Color("#231b21"))
	_salle.draw_set_transform(Vector2.ZERO)
	var teinte_sol := Color("#bd986f") if parquet else Color("#aea095")
	_surface(origine, largeur, longueur, teinte_sol, PLANCHES if parquet else PIERRE)
	_salle.draw_rect(LIMITE_SALLE.grow(-5), Color("#5e493a"), false, 5)
	var tapis := Rect2(280, 332, 232, 179)
	_salle.draw_rect(tapis, Color("#362b28"))
	_salle.draw_rect(tapis.grow(-3), couleur_tapis)
	_salle.draw_rect(tapis.grow(-13), Color("#cfad75"), false, 2.5)
	_salle.draw_rect(tapis.grow(-24), couleur_tapis.darkened(0.13), false, 3.5)
	var sortie := Rect2(384, LIMITE_SALLE.end.y - 5, 64, 45)
	_surface(sortie.position, Vector2(sortie.size.x, 0), Vector2(0, sortie.size.y),
		Color("#ac8e72"), PIERRE)
	for x in [388, 444]:
		_salle.draw_line(Vector2(x, sortie.position.y), Vector2(x, sortie.end.y), Color("#e8c596"), 3)
	_mur(origine, longueur, haut, Color("#98897b"))
	_mur(origine, largeur, haut, Color("#c0a789"))

func _mur(origine: Vector2, longueur: Vector2, haut: Vector2, teinte: Color) -> void:
	_surface(origine, longueur, haut, teinte, PIERRE)
	_surface(origine, longueur, haut * 0.14, Color("#684b38"))
	_surface(origine + haut * 0.91, longueur, haut * 0.09, Color("#50392e"))
	_salle.draw_line(origine + haut, origine + longueur + haut, Color("#c4a280"), 4)
	for fraction: float in [0.0, 0.49, 0.97]:
		_surface(origine + longueur * fraction, longueur.normalized() * 16, haut, Color("#765542"))
	for fraction: float in [0.23, 0.7]:
		var fenetre := origine + longueur * fraction + haut * 0.35
		var taille := longueur.normalized() * 72
		_surface(fenetre, taille, haut * 0.43, Color("#463723"))
		_surface(fenetre + taille * 0.11 + haut * 0.048, taille * 0.78, haut * 0.33, Color("#92a9ad"))
		_surface(fenetre + taille * 0.46, taille * 0.075, haut * 0.43, Color("#70523d"))
		_surface(fenetre + haut * 0.205, taille, haut * 0.035, Color("#70523d"))
		_surface(fenetre - taille * 0.08, taille * 1.16, haut * 0.036, Color("#dbb187"))

func _surface(origine: Vector2, axe_x: Vector2, axe_y: Vector2, teinte: Color,
		texture: Texture2D = null) -> void:
	var points := PackedVector2Array([origine, origine + axe_x, origine + axe_x + axe_y, origine + axe_y])
	var uv := PackedVector2Array()
	if texture != null:
		var x := Vector2(axe_x.length() / 192.0, 0)
		var y := Vector2(0, axe_y.length() / 192.0)
		uv = PackedVector2Array([Vector2.ZERO, x, x + y, y])
	_salle.draw_colored_polygon(points, teinte, uv, texture)
