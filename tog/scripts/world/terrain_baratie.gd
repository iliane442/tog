@tool
extends "res://scripts/world/terrain_zone.gd"

const PROJECTION := preload("res://scripts/world/zone_isometrique.gd").PROJECTION
const MER := preload("res://assets/world/shells_town/terrain/mer.png")
const BOIS := preload("res://assets/world/baratie/planches.png")

const COQUE := [
	Vector2(3.0, 9.0), Vector2(4.0, 7.88), Vector2(7.5, 7.60), Vector2(10.0, 7.05),
	Vector2(37.8, 7.05), Vector2(41.8, 7.90), Vector2(43.6, 9.00), Vector2(44.25, 10.85),
	Vector2(44.25, 14.15), Vector2(42.4, 17.35), Vector2(40.85, 18.15), Vector2(36.8, 19.25),
	Vector2(34.8, 19.97), Vector2(13.05, 19.97), Vector2(10.8, 18.02), Vector2(7.0, 17.9),
	Vector2(5.42, 16.3), Vector2(3.98, 14.95), Vector2(3.76, 11.6),
]
const PONTONS := [
	Rect2(22.97, 19.85, 2.06, 5.26),
	Rect2(4.96, 24.94, 20.09, 1.14),
	Rect2(43.9, 11.94, 8.14, 2.13),
	Rect2(42.96, 3.94, 4.97, 3.1),
]
const PASSERELLE_TERRASSE := [
	Vector2(43.05, 6.87), Vector2(46.18, 6.87), Vector2(45.63, 8.0),
	Vector2(44.35, 9.1), Vector2(44.22, 10.98), Vector2(41.95, 10.98),
	Vector2(41.95, 8.83), Vector2(43.05, 7.7),
]
const SALLES := [Rect2(10.03, 7.45, 12.82, 3.39), Rect2(25.15, 7.45, 13.95, 3.39)]
const PROFIL_TOIT := [Vector2(0, 111), Vector2(0.13, 144), Vector2(0.32, 162),
	Vector2(0.60, 166), Vector2(0.80, 153), Vector2(0.93, 134), Vector2(1, 108)]
const OR := Color("#e6b365")
const LAITON := Color("#9f6237")
const ACAJOU := Color("#713638")
const OMBRE_BOIS := Color("#4b2a25")
const EAU_CARTE := Color("#195465")
const PONT_CARTE := Color("#d5a26d")
const TOIT_CARTE := Color("#4a7263")
const CARTE := Rect2(-1250, 180, 3888, 1664)
const TAILLE_APERCU := Vector2i(486, 208)

var _inverse := PROJECTION.affine_inverse()

func position_sur_carte(position_monde: Vector2) -> Vector2:
	return PROJECTION * to_local(position_monde) - CARTE.position

func _construire_textures() -> PackedByteArray:
	var codes := super._construire_textures()
	material = null
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	if not Engine.is_editor_hint():
		_construire_apercu()
	return codes

func _construire_apercu() -> void:
	var image := Image.create_empty(TAILLE_APERCU.x, TAILLE_APERCU.y, false, Image.FORMAT_RGB8)
	var contour := PackedVector2Array(COQUE)
	var passerelle := PackedVector2Array(PASSERELLE_TERRASSE)
	for y in TAILLE_APERCU.y:
		for x in TAILLE_APERCU.x:
			var monde := _inverse * (CARTE.position + (Vector2(x, y) + Vector2(0.5, 0.5)) * 8.0)
			var point := monde / TAILLE_CASE
			var couleur := EAU_CARTE
			if Geometry2D.is_point_in_polygon(point, contour):
				couleur = PONT_CARTE
			elif Geometry2D.is_point_in_polygon(point, passerelle):
				couleur = PONT_CARTE
			for ponton: Rect2 in PONTONS:
				if ponton.has_point(point):
					couleur = PONT_CARTE
					break
			for salle: Rect2 in SALLES:
				if salle.has_point(point):
					couleur = TOIT_CARTE
					break
			image.set_pixel(x, y, couleur)
	apercu = ImageTexture.create_from_image(image)

func _draw() -> void:
	if plan.is_empty():
		return
	# On dessine en pixels écran pour donner une hauteur aux volumes.
	# La transformation inverse ramène le dessin dans le repère du terrain.
	draw_set_transform_matrix(_inverse)
	_dessiner_mer()
	_dessiner_ponton(PackedVector2Array(PASSERELLE_TERRASSE))
	_dessiner_coque()
	for ponton: Rect2 in PONTONS:
		_dessiner_ponton(_coins(ponton))
	# Les passages entre les plateformes restent à niveau et libres de rambarde.
	_rambarde(Vector2(22.97, 19.97), Vector2(22.97, 24.93))
	_rambarde(Vector2(25.03, 19.97), Vector2(25.03, 26.08))
	_rambarde(Vector2(4.96, 24.94), Vector2(22.97, 24.94))
	_rambarde(Vector2(4.96, 26.08), Vector2(25.03, 26.08))
	_rambarde(Vector2(4.96, 24.94), Vector2(4.96, 26.08))
	_rambarde(Vector2(44.25, 11.94), Vector2(52.04, 11.94))
	_rambarde(Vector2(44.25, 14.07), Vector2(52.04, 14.07))
	_rambarde(Vector2(52.04, 11.94), Vector2(52.04, 14.07))
	_rambarde(Vector2(42.96, 3.94), Vector2(47.93, 3.94))
	_rambarde(Vector2(42.96, 3.94), Vector2(42.96, 6.85))
	_rambarde(Vector2(47.93, 3.94), Vector2(47.93, 7.04))
	_rambarde(Vector2(46.18, 7.04), Vector2(47.93, 7.04))
	_rambarde(Vector2(42.96, 7.04), Vector2(41.95, 8.83))
	_rambarde(Vector2(46.18, 7.04), Vector2(45.63, 8.0))
	_rambarde(Vector2(45.63, 8.0), Vector2(44.35, 9.1))
	_dessiner_marqueterie()
	_dessiner_salles()
	for point: Vector2 in [Vector2(6.4, 9.55), Vector2(6.75, 12.35), Vector2(6.7, 14.65),
			Vector2(8.9, 16.9), Vector2(37.5, 16.85), Vector2(39.15, 15.0), Vector2(39.95, 13.05)]:
		_dessiner_table(point, point.x > 39.5)

func _ecran(point: Vector2, hauteur := 0.0) -> Vector2:
	return PROJECTION * (point * TAILLE_CASE) + Vector2.UP * hauteur

func _coins(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(rect.position.x, rect.end.y)])

func _surface(points: PackedVector2Array, couleur: Color, hauteur := 0.0, texture: Texture2D = null) -> void:
	var sommets := PackedVector2Array()
	var uv := PackedVector2Array()
	for point in points:
		sommets.append(_ecran(point, hauteur))
		if texture != null:
			uv.append(point * TAILLE_CASE / (texture.get_size() * 1.2))
	draw_polygon(sommets, PackedColorArray([couleur]), uv, texture)

func _pan(a: Vector2, b: Vector2, bas: float, haut: float, couleur: Color) -> void:
	draw_colored_polygon(PackedVector2Array([_ecran(a, haut), _ecran(b, haut), _ecran(b, bas), _ecran(a, bas)]), couleur)

func _trait(a: Vector2, b: Vector2, hauteur: float, couleur: Color, largeur: float) -> void:
	draw_line(_ecran(a, hauteur), _ecran(b, hauteur), couleur, largeur, true)

func _dessiner_mer() -> void:
	var cadre := Rect2(-3700, -2300, 8200, 6900)
	var points := _coins(cadre)
	var uv := PackedVector2Array()
	for point in points:
		uv.append(point / (MER.get_size() * 2.1))
	draw_polygon(points, PackedColorArray([Color("#8fc1c4")]), uv, MER)

func _dessiner_coque() -> void:
	var contour := PackedVector2Array(COQUE)
	for i in contour.size():
		var a := contour[i]
		var b := contour[(i + 1) % contour.size()]
		# Sur la coque, seuls les flancs tournés vers la caméra sont visibles.
		if _ecran(b).x >= _ecran(a).x:
			continue
		var rapport := absf((b - a).normalized().y)
		var couleur := ACAJOU.darkened(rapport * 0.26)
		_pan(a, b, -86.0, 0.0, couleur)
		_pan(a, b, -86.0, -72.0, couleur.darkened(0.37))
		for hauteur in [-71.0, -54.0, -38.0, -22.0]:
			_trait(a, b, hauteur, couleur.darkened(0.34), 2.0)
			_trait(a, b, hauteur - 2.0, couleur.lightened(0.10), 1.0)
		_trait(a, b, -8.0, OMBRE_BOIS, 11.0)
		_trait(a, b, -6.0, OR, 4.0)
		_trait(a, b, -64.0, LAITON, 4.0)
		var nombre := floori(a.distance_to(b) / 1.72)
		for j in nombre:
			var centre := a.lerp(b, (j + 0.5) / nombre)
			_hublot(centre, -38.0)
		_ecume(a, b, i)
	_surface(contour, Color("#efd0a3"), 0.0, BOIS)
	for i in contour.size():
		var a := contour[i]
		var b := contour[(i + 1) % contour.size()]
		_trait(a, b, 0.0, LAITON, 4.0)
		if a.x == 44.25 and b.x == 44.25:
			_rambarde(a, Vector2(44.25, 11.94))
		elif a.y == 19.97 and b.y == 19.97:
			_rambarde(a, Vector2(25.03, 19.97))
			_rambarde(Vector2(22.97, 19.97), b)
		elif i != 5 and i != 6:
			_rambarde(a, b)

func _ecume(a: Vector2, b: Vector2, indice: int) -> void:
	var pas := maxi(2, ceili(a.distance_to(b) * 5.0))
	var bord := PackedVector2Array()
	var reflet := PackedVector2Array()
	for i in range(pas + 1):
		var pied := _ecran(a.lerp(b, float(i) / pas), -86.0)
		var vague := sin(i * 1.8 + indice) * 3.5
		bord.append(pied + Vector2.DOWN * (3.0 + vague))
		reflet.append(pied + Vector2.DOWN * (14.0 - vague * 1.5))
	draw_polyline(bord, Color("#badbd5"), 3.0, true)
	draw_polyline(reflet, Color("#89c6bd68"), 1.5, true)

func _hublot(point: Vector2, hauteur: float) -> void:
	var centre := _ecran(point, hauteur)
	draw_circle(centre + Vector2(1, 2), 14.0, OMBRE_BOIS, true, -1.0, true)
	draw_circle(centre, 12.0, LAITON, true, -1.0, true)
	draw_arc(centre, 10.0, PI * 0.75, PI * 1.9, 12, OR, 2.5, true)
	draw_circle(centre, 8.0, Color("#184254"), true, -1.0, true)
	draw_arc(centre + Vector2(-1, -1), 5.5, PI, PI * 1.7, 8, Color("#5d98a0"), 2.0, true)

func _dessiner_ponton(contour: PackedVector2Array) -> void:
	for i in contour.size():
		var a := contour[i]
		var b := contour[(i + 1) % contour.size()]
		if _ecran(b).x >= _ecran(a).x:
			continue
		var nombre := maxi(1, roundi(a.distance_to(b) / 2.4))
		for j in nombre:
			var point := a.lerp(b, (j + 0.5) / nombre)
			var pied := _ecran(point, -77.0)
			draw_arc(pied, 14.0, 0.05, PI * 1.05, 14, Color("#aecdc8a8"), 2.0, true)
			draw_line(pied, _ecran(point, -10.0), OMBRE_BOIS, 14.0)
			draw_line(pied + Vector2(3, -1), _ecran(point, -10.0) + Vector2.RIGHT * 3, LAITON, 4.0)
		_pan(a, b, -18.0, 0.0, OMBRE_BOIS)
		_trait(a, b, -4.0, LAITON, 6.0)
	_surface(contour, Color("#d4bb9b"), 0.0, BOIS)

func _rambarde(a: Vector2, b: Vector2) -> void:
	var nombre := maxi(1, ceili(a.distance_to(b) / 1.28))
	for j in nombre:
		var gauche := a.lerp(b, float(j) / nombre)
		var droite := a.lerp(b, float(j + 1) / nombre)
		var corde := PackedVector2Array([_ecran(gauche, 23), _ecran(gauche.lerp(droite, 0.3), 15),
			_ecran(gauche.lerp(droite, 0.7), 15), _ecran(droite, 23)])
		draw_polyline(corde, OMBRE_BOIS, 4.5, true)
		draw_polyline(corde, Color("#d8b381"), 2.2, true)
	for j in range(nombre + 1):
		var point := a.lerp(b, float(j) / nombre)
		draw_line(_ecran(point, -1), _ecran(point, 29), OMBRE_BOIS, 10.0)
		draw_line(_ecran(point, 2), _ecran(point, 28), LAITON, 6.0)
		draw_circle(_ecran(point, 29), 4.0, OR, true, -1.0, true)

func _dessiner_salles() -> void:
	# Le passage central relie le pont au balcon derrière le restaurant.
	var seuil := Rect2(22.98, 7.30, 2.04, 3.56)
	_surface(_coins(seuil), Color("#b09069"), 0.0, BOIS)
	for i in range(1, 8):
		var y := seuil.position.y + i * 0.46
		_trait(Vector2(seuil.position.x, y), Vector2(seuil.end.x, y), 0.0, Color("#78533e"), 2.0)
	for salle: Rect2 in SALLES:
		_dessiner_salle(salle)
	var enseigne := _ecran(Vector2(24, 10.88), 157)
	_trait(Vector2(22.68, 10.81), Vector2(25.32, 10.81), 149, OMBRE_BOIS, 9.0)
	draw_rect(Rect2(enseigne - Vector2(69, 19), Vector2(138, 38)), OMBRE_BOIS)
	draw_rect(Rect2(enseigne - Vector2(66, 16), Vector2(132, 32)), OR, false, 2.0)
	draw_string(ThemeDB.fallback_font, enseigne + Vector2(-64, 7), "BARATIE",
		HORIZONTAL_ALIGNMENT_CENTER, 128, 22, Color("#ffdf9a"))

func _dessiner_marqueterie() -> void:
	var centre := Vector2(24, 14.8)
	var contour := PackedVector2Array()
	for i in range(33):
		var point := centre + Vector2.from_angle(i * TAU / 32.0) * 1.62
		contour.append(_ecran(point))
	draw_colored_polygon(contour.slice(0, 32), Color("#74412936"))
	draw_polyline(contour, Color("#6f452d"), 3.0, true)
	draw_polyline(contour, Color("#dfa96c"), 1.3, true)
	# Silhouette de poisson incrustée dans le plancher du restaurant.
	var poisson := PackedVector2Array()
	for point: Vector2 in [Vector2(-1.25, 0), Vector2(-0.80, -0.44), Vector2(-0.2, -0.58),
			Vector2(0.65, -0.22), Vector2(1.15, -0.57), Vector2(1.0, 0),
			Vector2(1.15, 0.57), Vector2(0.65, 0.22), Vector2(-0.2, 0.58), Vector2(-0.80, 0.44)]:
		poisson.append(centre + point)
	_surface(poisson, Color("#8c5338"))
	draw_circle(_ecran(centre + Vector2(-0.73, -0.02)), 3.0, Color("#efbb78"), true, -1, true)

func _dessiner_salle(salle: Rect2) -> void:
	var coins := _coins(salle)
	var face_g := coins[3]
	var face_d := coins[2]
	var ombre := Rect2(salle.position + Vector2(0.15, 0.24), salle.size + Vector2(0.14, 0.20))
	_surface(_coins(ombre), Color("#40302550"))
	_pan(coins[1], face_d, 0, 110, ACAJOU.darkened(0.29))
	_pan(face_g, face_d, 0, 110, ACAJOU)
	for hauteur in [6.0, 10.0, 35.0, 107.0]:
		_trait(face_g, face_d, hauteur, LAITON, 3.0)
		_trait(coins[1], face_d, hauteur, LAITON.darkened(0.25), 3.0)
	for j in 7:
		var a := face_g.lerp(face_d, (j + 0.08) / 7.0)
		var b := face_g.lerp(face_d, (j + 0.92) / 7.0)
		_fenetre(a, b)
		if j % 2 == 0:
			_lampe(face_g.lerp(face_d, j / 7.0), 72)
	_fenetre(coins[1].lerp(face_d, 0.12), coins[1].lerp(face_d, 0.88))
	_lampe(face_d, 72)
	var x0 := salle.position.x - 0.16
	var x1 := salle.end.x + 0.16
	var palette := [Color("#557464"), Color("#75907b"), Color("#668675"), Color("#547863"),
		Color("#436655"), Color("#33574e")]
	for i in range(PROFIL_TOIT.size() - 1):
		var arriere: Vector2 = PROFIL_TOIT[i]
		var avant: Vector2 = PROFIL_TOIT[i + 1]
		var y0 := lerpf(salle.position.y - 0.22, salle.end.y + 0.16, arriere.x)
		var y1 := lerpf(salle.position.y - 0.22, salle.end.y + 0.16, avant.x)
		var a := _ecran(Vector2(x0, y0), arriere.y)
		var b := _ecran(Vector2(x1, y0), arriere.y)
		var c := _ecran(Vector2(x1, y1), avant.y)
		var d := _ecran(Vector2(x0, y1), avant.y)
		draw_colored_polygon(PackedVector2Array([a, b, c, d]), palette[i])
		draw_colored_polygon(PackedVector2Array([b, c, _ecran(Vector2(x1, y1), 105),
			_ecran(Vector2(x1, y0), 105)]), Color("#305347"))
		draw_line(a, b, Color("#253e325e"), 1.5)
		for j in range(1, 35):
			var ratio := (j + 0.35 * (i % 2)) / 35.0
			draw_line(a.lerp(b, ratio), d.lerp(c, ratio), Color("#233f373e"), 1.0)
		for j in range(0, 8):
			var ratio := j / 7.0
			var debut := a.lerp(b, ratio)
			var fin := d.lerp(c, ratio)
			draw_line(debut, fin, OMBRE_BOIS, 6.0, true)
			draw_line(debut, fin, OR.darkened(0.09 if i < 3 else 0.23), 3.0, true)
	_trait(Vector2(x0, salle.end.y + 0.16), Vector2(x1, salle.end.y + 0.16), 108, OMBRE_BOIS, 10.0)
	_trait(Vector2(x0, salle.end.y + 0.16), Vector2(x1, salle.end.y + 0.16), 111, OR, 3.0)
	_cheminee(salle.get_center() + Vector2(2.4, -0.25))

func _fenetre(a: Vector2, b: Vector2) -> void:
	_pan(a, b, 28, 102, OMBRE_BOIS)
	_pan(a.lerp(b, 0.025), a.lerp(b, 0.975), 31, 99, LAITON)
	_pan(a.lerp(b, 0.055), a.lerp(b, 0.945), 34, 96, Color("#1c3948"))
	_pan(a.lerp(b, 0.10), a.lerp(b, 0.90), 36, 61, Color("#815043"))
	_trait(a.lerp(b, 0.07), a.lerp(b, 0.93), 94, Color("#e4a95c"), 2.0)
	_trait(a.lerp(b, 0.06), a.lerp(b, 0.94), 39, Color("#de9956"), 2.0)
	var milieu := a.lerp(b, 0.50)
	draw_line(_ecran(milieu, 34), _ecran(milieu, 95), LAITON, 3.0, true)
	for ratio in [0.29, 0.72]:
		var place := a.lerp(b, ratio)
		var lumiere := _ecran(place, 62)
		draw_circle(lumiere, 14, Color("#ffb76d1a"), true, -1, true)
		draw_circle(lumiere, 8, Color("#ffb76d48"), true, -1, true)
		draw_circle(lumiere, 3, Color("#ffe4a3"), true, -1, true)

func _lampe(point: Vector2, hauteur: float) -> void:
	var centre := _ecran(point, hauteur)
	draw_circle(centre, 12, Color("#ffd07924"), true, -1, true)
	draw_rect(Rect2(centre + Vector2(-5, -8), Vector2(10, 15)), OMBRE_BOIS)
	draw_rect(Rect2(centre + Vector2(-2, -5), Vector2(4, 8)), OR.lightened(0.24))

func _cheminee(point: Vector2) -> void:
	var pied := _ecran(point, 161)
	var haut := pied + Vector2(0, -66)
	draw_line(pied, haut, OMBRE_BOIS, 30)
	draw_line(pied + Vector2(4, 0), haut + Vector2(4, 0), LAITON, 19)
	draw_line(pied + Vector2(8, 0), haut + Vector2(8, 0), OR.darkened(0.22), 6)
	draw_ellipse(haut, 20, 9, OMBRE_BOIS, true, -1, true)
	draw_ellipse(haut + Vector2.UP * 3, 18, 8, OR, true, -1, true)
	draw_ellipse(haut + Vector2.UP * 3, 13, 5, OMBRE_BOIS, true, -1, true)

func _dessiner_table(point: Vector2, patron: bool) -> void:
	var centre := _ecran(point)
	var rayon := 26.0 if patron else 21.0
	draw_ellipse(centre + Vector2(4, 4), rayon + 6.0, 13, Color("#50342264"), true, -1, true)
	for cote in [-1, 1]:
		var tabouret := centre + Vector2(cote * (rayon + 7.0), -11 - cote * 5)
		draw_line(tabouret + Vector2.DOWN * 11, tabouret, OMBRE_BOIS, 8)
		draw_ellipse(tabouret, 10, 6, ACAJOU, true, -1, true)
	draw_line(centre, centre + Vector2.UP * 20, OMBRE_BOIS, 11)
	var plateau := centre + Vector2.UP * 24
	draw_ellipse(plateau + Vector2.DOWN * 3, rayon, rayon * 0.52, OMBRE_BOIS, true, -1, true)
	draw_ellipse(plateau, rayon, rayon * 0.50, Color("#a65d3c"), true, -1, true)
	draw_ellipse(plateau, rayon - 2, rayon * 0.46, Color("#d08754"), false, 1.5, true)
	draw_ellipse(plateau + Vector2(-9, 0), 6, 3.5, Color("#f0daae"), true, -1, true)
	draw_ellipse(plateau + Vector2(9, 1), 6, 3.5, Color("#f0daae"), true, -1, true)
	_lampe(point, 31)
