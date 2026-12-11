extends "res://scripts/world/zone_isometrique.gd"

const SEUIL := Rect2i(14, 13, 4, 1)

@onready var _gardes: Array[Node2D] = [$Rencontres/GardeOuest, $Rencontres/GardeEst]

var _porte_ouverte := false

func _enter_tree() -> void:
	super._enter_tree()
	var sol: TileMapLayer = $ground
	var joueur: Node2D = $player
	var case_joueur := sol.local_to_map(sol.to_local(joueur.position))
	if sol.get_cell_source_id(case_joueur) == -1:
		joueur.position = $Arrivees/DepuisShellsTown.position
		case_joueur = sol.local_to_map(sol.to_local(joueur.position))
	# Une reprise de partie au-delà de la grille doit laisser la sortie accessible.
	_porte_ouverte = case_joueur.y <= SEUIL.position.y
	_actualiser_grille()

func _ready() -> void:
	super._ready()
	set_physics_process(not _porte_ouverte)

func _physics_process(_delta: float) -> void:
	if $CombatManager.en_combat:
		return
	for garde in _gardes:
		# La visibilité tient aussi compte des victoires reçues du serveur.
		if is_instance_valid(garde) and garde.visible and int(garde.get("pv")) > 0:
			return
	_porte_ouverte = true
	_actualiser_grille()
	$player._preparer_navigation()
	set_physics_process(false)
	afficher_info_fushia("La garnison est vaincue. La grille de Morgan s’ouvre.")

func _actualiser_grille() -> void:
	$Paysage/GrilleDesOfficiers.visible = not _porte_ouverte
	for x in range(SEUIL.position.x, SEUIL.end.x):
		var cellule := Vector2i(x, SEUIL.position.y)
		if _porte_ouverte:
			$cliffs.erase_cell(cellule)
			$ground.set_cell(cellule, 0, Vector2i.ZERO)
		else:
			$ground.erase_cell(cellule)
			$cliffs.set_cell(cellule, 0, Vector2i.ZERO)
