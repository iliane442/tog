extends Node

const NOM_OMBRE := "__OmbreAuto"
const ECHELLE_OMBRE_Y := 0.24
const DECALAGE_OMBRE := Vector2(10.0, 9.0)
const COULEUR_OMBRE := Color(0.035, 0.045, 0.075, 0.38)

func _ready() -> void:
	get_tree().scene_changed.connect(_sur_scene_changee)
	get_tree().node_added.connect(_sur_noeud_ajoute)
	call_deferred("_installer_ombres", get_tree().current_scene)

# scene_changed n'émet aucun argument : la scène courante est déjà la nouvelle
func _sur_scene_changee() -> void:
	call_deferred("_installer_ombres", get_tree().current_scene)

func _installer_ombres(scene: Node) -> void:
	if not is_instance_valid(scene) or scene.find_child("player", true, false) == null:
		return
	for noeud in scene.find_children("*", "Sprite2D", true, false):
		_ajouter_ombre(noeud as Sprite2D)

func _sur_noeud_ajoute(noeud: Node) -> void:
	if not noeud is Sprite2D:
		return
	call_deferred("_ajouter_ombre_si_monde", noeud)

func _ajouter_ombre_si_monde(noeud: Node) -> void:
	if not is_instance_valid(noeud) or not noeud is Sprite2D:
		return
	var scene := get_tree().current_scene
	if scene == null or scene.find_child("player", true, false) == null:
		return
	if noeud != scene and not scene.is_ancestor_of(noeud):
		return
	_ajouter_ombre(noeud as Sprite2D)

func _ajouter_ombre(sprite: Sprite2D) -> void:
	if not is_instance_valid(sprite) or sprite.texture == null or sprite.has_meta(NOM_OMBRE):
		return
	if _dans_canvas_layer(sprite):
		return
	var taille := sprite.texture.get_size()
	if taille.x > 2048.0 or taille.y > 2048.0 or taille.x * taille.y > 1048576.0:
		return

	var ombre := Sprite2D.new()
	ombre.name = NOM_OMBRE
	ombre.set_meta(NOM_OMBRE, true)
	ombre.texture = sprite.texture
	ombre.texture_filter = sprite.texture_filter
	ombre.centered = sprite.centered
	ombre.offset = sprite.offset
	ombre.hframes = sprite.hframes
	ombre.vframes = sprite.vframes
	ombre.frame_coords = sprite.frame_coords
	ombre.region_enabled = sprite.region_enabled
	ombre.region_rect = sprite.region_rect
	ombre.flip_h = sprite.flip_h
	ombre.flip_v = sprite.flip_v
	ombre.modulate = COULEUR_OMBRE
	ombre.scale = Vector2(1.0, ECHELLE_OMBRE_Y)
	ombre.position = Vector2(
		DECALAGE_OMBRE.x,
		sprite.get_rect().end.y * (1.0 - ECHELLE_OMBRE_Y) + DECALAGE_OMBRE.y
	)
	ombre.show_behind_parent = true
	sprite.add_child(ombre)
	sprite.move_child(ombre, 0)
	sprite.set_meta(NOM_OMBRE, true)

	var synchroniser := Callable(self, "_synchroniser_ombre").bind(sprite)
	for signal_name in ["frame_changed", "texture_changed"]:
		if sprite.has_signal(signal_name):
			sprite.connect(signal_name, synchroniser)

func _synchroniser_ombre(sprite: Sprite2D) -> void:
	if not is_instance_valid(sprite):
		return
	var ombre := sprite.get_node_or_null(NOM_OMBRE) as Sprite2D
	if ombre == null:
		return
	ombre.texture = sprite.texture
	ombre.texture_filter = sprite.texture_filter
	ombre.centered = sprite.centered
	ombre.offset = sprite.offset
	ombre.hframes = sprite.hframes
	ombre.vframes = sprite.vframes
	ombre.frame_coords = sprite.frame_coords
	ombre.region_enabled = sprite.region_enabled
	ombre.region_rect = sprite.region_rect
	ombre.flip_h = sprite.flip_h
	ombre.flip_v = sprite.flip_v
	ombre.position = Vector2(
		DECALAGE_OMBRE.x,
		sprite.get_rect().end.y * (1.0 - ECHELLE_OMBRE_Y) + DECALAGE_OMBRE.y
	)

func _dans_canvas_layer(sprite: Sprite2D) -> bool:
	var parent := sprite.get_parent()
	while parent != null:
		if parent is CanvasLayer:
			return true
		parent = parent.get_parent()
	return false
