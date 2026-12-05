extends "res://scripts/world/zone_isometrique.gd"

@export var seuil: Rect2i
@export var gardes_de_grille: Array[NodePath] = []
@export var message_ouverture: String

var _gardes: Array[Node2D] = []
var _grille_ouverte := false

func _enter_tree() -> void:
	super._enter_tree()
	var sol: TileMapLayer = $ground
	var joueur: Node2D = $player
	var cellule := sol.local_to_map(sol.to_local(joueur.position))
	if sol.get_cell_source_id(cellule) == -1:
		joueur.position = $Arrivees/DepuisArlongPark.position
		cellule = sol.local_to_map(sol.to_local(joueur.position))
	# Une sauvegarde dans la salle du boss garde le chemin du retour ouvert.
	_grille_ouverte = cellule.y <= seuil.position.y
	_actualiser_grille()

func _ready() -> void:
	super._ready()
	for chemin in gardes_de_grille:
		_gardes.append(get_node(chemin) as Node2D)
	set_physics_process(not _grille_ouverte)

func _physics_process(_delta: float) -> void:
	if $CombatManager.en_combat:
		return
	for garde in _gardes:
		# En multijoueur, une victoire d'un autre joueur peut masquer le garde.
		if is_instance_valid(garde) and garde.visible and garde.get("pv") > 0:
			return
	_grille_ouverte = true
	_actualiser_grille()
	$player._preparer_navigation()
	set_physics_process(false)
	afficher_info_fushia(message_ouverture)

func _actualiser_grille() -> void:
	$Paysage/Grille.visible = not _grille_ouverte
	for y in range(seuil.position.y, seuil.end.y):
		for x in range(seuil.position.x, seuil.end.x):
			var cellule := Vector2i(x, y)
			if _grille_ouverte:
				$cliffs.erase_cell(cellule)
				$ground.set_cell(cellule, 0, Vector2i.ZERO)
			else:
				$ground.erase_cell(cellule)
				$cliffs.set_cell(cellule, 0, Vector2i.ZERO)
