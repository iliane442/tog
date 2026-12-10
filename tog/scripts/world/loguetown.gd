extends "res://scripts/world/zone_isometrique.gd"

const PASSAGE_ATELIER := preload("res://scripts/world/passage_zone.gd")

@onready var _terrain := $TerrainZone
@onready var _sol_rues: TileMapLayer = $ground

func _enter_tree() -> void:
	_installer_portes_ateliers()
	super._enter_tree()

func _ready() -> void:
	super._ready()
	var mini_carte := $CarteFushia/PanneauCarte/Marges/Colonne/Carte
	mini_carte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mini_carte.position_vers_plan = _terrain.position_sur_minicarte

func _installer_portes_ateliers() -> void:
	for facade: Sprite2D in $Paysage/QuartiersDeLoguetown/Ateliers.get_children():
		var seuil := facade.position + _redresser * (facade.transform.basis_xform(facade.get_meta(&"seuil")))
		var porte := PASSAGE_ATELIER.new()
		var cle := str(facade.name).to_snake_case()
		porte.name = "Porte" + str(facade.name)
		# Le seuil dessiné peut être en retrait sur les marches. Le joueur
		# s'arrête côté rue, à hauteur de la façade alignée sur la grille.
		porte.position = Vector2(seuil.x, facade.position.y + 32.0)
		porte.destination = "res://scenes/atelier_%s_loguetown.tscn" % cle
		porte.arrivee = &"DepuisLaRue"
		var centre := PROJECTION * (seuil - porte.position)
		porte.zone_clic = Rect2(centre + Vector2(-51, -116), Vector2(102, 122))
		var etiquette := Label.new()
		etiquette.name = &"Etiquette"
		etiquette.text = facade.get_meta(&"enseigne")
		porte.add_child(etiquette)
		add_child(porte)
		var retour := Marker2D.new()
		retour.name = facade.name
		retour.position = porte.position
		$Arrivees.add_child(retour)

func _profondeur(point: Vector2) -> int:
	# Les nouveaux quartiers s'étendent au-delà de l'origine de l'ancienne île.
	return super._profondeur(point - _terrain.origine_monde()) + 8

func _actualiser_toits(delta: float) -> void:
	var position := _joueur.global_position
	var buste := _position_affichee(position) + _redresser * Vector2(0, -24)
	var niveau_sol := _joueur.z_index
	var niveau_joueur := niveau_sol
	for sprite in _toits:
		var masque := sprite.z_index >= niveau_sol and sprite.is_pixel_opaque(sprite.to_local(buste))
		if masque and _devant_le_batiment(position, sprite):
			# Un personnage au bord de la façade peut avoir une profondeur
			# inférieure à celle de l'angle avant, même côté rue.
			niveau_joueur = maxi(niveau_joueur, sprite.z_index + 1)
			masque = false
		var teinte := sprite.self_modulate
		teinte.a = move_toward(teinte.a, 0.46 if masque else 1.0, delta * 4.0)
		sprite.self_modulate = teinte
	_joueur.z_index = niveau_joueur

func _devant_le_batiment(position: Vector2, sprite: Sprite2D) -> bool:
	if not sprite.has_meta(&"emprise_urbaine"):
		return false
	var emprise: Rect2i = sprite.get_meta(&"emprise_urbaine")
	var appui := _sol_rues.local_to_map(_sol_rues.to_local(sprite.global_position))
	var angle := _sol_rues.map_to_local(appui + emprise.end) - Vector2(_sol_rues.tile_set.tile_size) * 0.5
	var point := _sol_rues.to_local(position)
	return point.x >= angle.x or point.y >= angle.y
