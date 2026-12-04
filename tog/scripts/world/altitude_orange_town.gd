@tool
extends RefCounted

const MAILLE := 24.0
const HAUTEUR_MAX := 88.0
const BUTTES := [
	[Vector2(544, 153), Vector2(216, 116), 33.0],
	[Vector2(775, 157), Vector2(188, 102), 26.0],
	[Vector2(950, 266), Vector2(150, 100), 19.0],
	[Vector2(228, 409), Vector2(163, 109), 28.0],
	[Vector2(647, 791), Vector2(220, 95), 23.0],
	[Vector2(1045, 689), Vector2(110, 82), 13.0],
	[Vector2(1325, 407), Vector2(177, 108), 24.0],
	[Vector2(1338, 564), Vector2(232, 115), 31.0],
	[Vector2(1383, 709), Vector2(225, 111), 29.0],
]

var _sommets: Dictionary[Vector2i, float] = {}

func hauteur(point: Vector2) -> float:
	var position := point / MAILLE
	var case_sol := Vector2i(position.floor())
	var uv := position - Vector2(case_sol)
	if uv.x + uv.y <= 1.0:
		var origine := _sommet(case_sol)
		return origine + (_sommet(case_sol + Vector2i.RIGHT) - origine) * uv.x +				+ (_sommet(case_sol + Vector2i.DOWN) - origine) * uv.y
	var coin := _sommet(case_sol + Vector2i.ONE)
	return coin + (_sommet(case_sol + Vector2i.DOWN) - coin) * (1.0 - uv.x) +			+ (_sommet(case_sol + Vector2i.RIGHT) - coin) * (1.0 - uv.y)

func _sommet(case_sol: Vector2i) -> float:
	if not _sommets.has(case_sol):
		var point := Vector2(case_sol) * MAILLE
		var haut := 0.0
		for butte: Array in BUTTES:
			var distance: Vector2 = (point - butte[0]) / butte[1]
			var profil := maxf(0.0, 1.0 - distance.length_squared())
			haut += profil * profil * float(butte[2])
		var plateau := ((point - Vector2(1332, 153)) / Vector2(319, 172)).length()
		_sommets[case_sol] = haut + 40.0 * (1.0 - smoothstep(0.40, 1.12, plateau))
	return _sommets[case_sol]

func projection(point: Vector2) -> Vector2:
	return point + Vector2.UP * hauteur(point)

func point_au_sol(visible: Vector2) -> Vector2:
	var bas := visible.y
	var haut := bas + HAUTEUR_MAX
	# Les pentes sont assez douces pour que la projection reste croissante en y.
	for i in 12:
		var milieu := (bas + haut) * 0.5
		if projection(Vector2(visible.x, milieu)).y < visible.y:
			bas = milieu
		else:
			haut = milieu
	return Vector2(visible.x, (bas + haut) * 0.5)

func segment(a: Vector2, b: Vector2) -> PackedVector2Array:
	var divisions := PackedFloat32Array([0.0, 1.0])
	var axes_a := Vector3(a.x, a.y, a.x + a.y)
	var axes_b := Vector3(b.x, b.y, b.x + b.y)
	for axe in 3:
		var debut := axes_a[axe]
		var fin := axes_b[axe]
		if is_equal_approx(debut, fin):
			continue
		for case_sol in range(floori(minf(debut, fin) / MAILLE) + 1,
				ceili(maxf(debut, fin) / MAILLE)):
			divisions.append((case_sol * MAILLE - debut) / (fin - debut))
	divisions.sort()
	var points := PackedVector2Array()
	var precedent := -1.0
	for fraction in divisions:
		if fraction - precedent > 0.00001:
			points.append(a.lerp(b, fraction))
		precedent = fraction
	return points
