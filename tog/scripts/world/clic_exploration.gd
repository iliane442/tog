extends RefCounted

const DECALAGE := &"decalage_altitude"

static func point_local(element: CanvasItem, acteur: Node2D, point: Vector2) -> Vector2:
	var decalage: Vector2 = acteur.get_meta(DECALAGE, Vector2.ZERO)
	return element.get_global_transform().affine_inverse() * (point - decalage)

static func souris_locale(element: CanvasItem, acteur: Node2D) -> Vector2:
	return point_local(element, acteur, element.get_global_mouse_position())
