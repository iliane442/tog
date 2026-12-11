extends "res://scripts/world/zone_isometrique.gd"

func _ready() -> void:
	super._ready()
	var mini_carte := $CarteFushia/PanneauCarte/Marges/Colonne/Carte
	mini_carte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mini_carte.dimensions_monde = $TerrainZone.CARTE.size
	mini_carte.position_vers_plan = $TerrainZone.position_sur_carte
