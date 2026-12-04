extends Node2D

const TERRAIN := preload("res://scripts/world/terrain_syrup_village.gd")
const SOL := preload("res://assets/shaders/sol_syrup_village.gdshader")
const EAU := preload("res://assets/shaders/eau_orange_town.gdshader")
const ECUME := preload("res://assets/shaders/ecume_syrup_village.gdshader")
const REMOUS := preload("res://assets/shaders/ecume_fushia.gdshader")

var _terrain: TERRAIN
var _rive := PackedVector2Array()
var _calcaire: Texture2D
var _bois: Texture2D

func _ready() -> void:
	_terrain = get_parent()
	transform = _terrain.repere_plan()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_calcaire = _texture("calcaire")
	_bois = _texture("bois")
	_rive = _diviser_rive()
	_installer_mer()
	_installer_ecume()
	_installer_tuiles()
	_installer_planches()
	_installer_ouvrages()

func _texture(fichier: String) -> Texture2D:
	return load(TERRAIN.RACINE_ASSETS + "tuiles/" + fichier + ".png")

func _installer_mer() -> void:
	var mer := ColorRect.new()
	mer.name = &"MerAnimee"
	mer.z_index = -8
	mer.position = Vector2(-720, -520)
	mer.size = TERRAIN.FORMAT_PLAN - 2.0 * mer.position
	mer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var matiere := ShaderMaterial.new()
	matiere.shader = EAU
	matiere.set_shader_parameter("mer", _texture("mer"))
	matiere.set_shader_parameter("dimensions", mer.size * TERRAIN.ECHELLE)
	matiere.set_shader_parameter("origine", -mer.position * TERRAIN.ECHELLE)
	mer.material = matiere
	add_child(mer)

func _diviser_rive() -> PackedVector2Array:
	var points := PackedVector2Array()
	for indice in _terrain.rive.size():
		var a: Vector2 = _terrain.rive[indice]
		var b: Vector2 = _terrain.rive[(indice + 1) % _terrain.rive.size()]
		var nombre := ceili(a.distance_to(b) / 13.0)
		for i in nombre:
			points.append(a.lerp(b, float(i) / float(nombre)))
	return points

func _normale(i: int) -> Vector2:
	var gauche := (_rive[i] - _rive[posmod(i - 1, _rive.size())]).normalized()
	var droite := (_rive[(i + 1) % _rive.size()] - _rive[i]).normalized()
	var tangente := (gauche + droite).normalized()
	return Vector2(tangente.y, -tangente.x)

func _installer_ecume() -> void:
	var matiere := ShaderMaterial.new()
	matiere.shader = ECUME
	var sommets := PackedVector2Array()
	var uvs := PackedVector2Array()
	var triangles := PackedInt32Array()
	var longueur := 0.0
	for i in _rive.size() + 1:
		var indice := i % _rive.size()
		var point := _rive[indice]
		var normale := _normale(indice)
		var point_bas := _terrain.pied_de_falaise(point)
		var haut := _terrain.projeter(point)
		# Sur le revers, l'écume longe la silhouette et reste derrière le terrain.
		var pied := point_bas.lerp(haut, 1.0 - smoothstep(-0.65, 0.05, normale.y))
		var largeur := 25.0 if _terrain.est_plage(point) else 15.0
		if i > 0:
			longueur += point.distance_to(_rive[i - 1])
			var j := (i - 1) * 2
			triangles.append_array(PackedInt32Array([j, j + 2, j + 1, j + 1, j + 2, j + 3]))
		sommets.append(pied - normale * 2.0)
		sommets.append(pied + normale * largeur)
		uvs.append(Vector2(longueur, 0))
		uvs.append(Vector2(longueur, 1))
	var bande := _maillage(sommets, uvs, PackedColorArray(), triangles)
	bande.name = &"Ressac"
	bande.z_index = -7
	bande.material = matiere
	add_child(bande)
	_installer_remous()

func _installer_remous() -> void:
	var matiere := ShaderMaterial.new()
	matiere.shader = REMOUS
	var ferry := TERRAIN.FERRY + Vector2(0, -4)
	_remous(ferry, Vector2(58, 18), 2.8, matiere)
	_remous(ferry + Vector2(-4, 4), Vector2(64, 21), 1.4, matiere)
	var bout: Vector2 = _terrain.ponton[2]
	for bord in [1, 3]:
		for fraction in [0.20, 0.55, 0.94]:
			var appui: Vector2 = _terrain.ponton[bord].lerp(bout, fraction)
			_remous(appui + Vector2(0, 23), Vector2(9, 4.5), 1.5, matiere)

func _remous(centre: Vector2, dimensions: Vector2, largeur: float, matiere: ShaderMaterial) -> void:
	var cercle := Line2D.new()
	cercle.width = largeur
	cercle.closed = true
	cercle.default_color = Color("#d0f8e9be")
	cercle.antialiased = true
	cercle.material = matiere
	# Les remous du quai passent devant le trait sombre au pied des piles.
	cercle.z_index = 1
	for i in 28:
		var angle := float(i) * TAU / 28.0
		var rayon := 1.0 + 0.035 * sin(angle * 5.0)
		cercle.add_point(centre + Vector2.from_angle(angle) * dimensions * rayon)
	add_child(cercle)

func _installer_tuiles() -> void:
	var sommets := PackedVector2Array()
	var uvs := PackedVector2Array()
	var couleurs := PackedColorArray()
	var triangles := PackedInt32Array()
	var domaine := Rect2(_terrain.monde_depuis_plan(Vector2.ZERO), Vector2.ZERO)
	for coin in [Vector2(TERRAIN.FORMAT_PLAN.x, 0), TERRAIN.FORMAT_PLAN, Vector2(0, TERRAIN.FORMAT_PLAN.y)]:
		domaine = domaine.expand(_terrain.monde_depuis_plan(coin))
	# Chaque cellule a quatre quarts pour épouser les courbes sans casser les raccords.
	var pas := float(TERRAIN.TAILLE_CASE) / 2.0
	var debut := Vector2i((domaine.position / pas).floor())
	var fin := Vector2i((domaine.end / pas).ceil())
	for y in range(debut.y, fin.y):
		for x in range(debut.x, fin.x):
			var a := _terrain.position_sur_carte(Vector2(x, y) * pas)
			var b := _terrain.position_sur_carte(Vector2(x + 1, y) * pas)
			var c := _terrain.position_sur_carte(Vector2(x + 1, y + 1) * pas)
			var d := _terrain.position_sur_carte(Vector2(x, y + 1) * pas)
			var cellule := PackedVector2Array([a, b, c, d])
			for portion in Geometry2D.intersect_polygons(_terrain.rive, cellule):
				var tuiles := Geometry2D.triangulate_polygon(portion)
				if tuiles.is_empty():
					continue
				var index := sommets.size()
				for point in portion:
					sommets.append(_terrain.projeter(point))
					uvs.append(point / TERRAIN.FORMAT_PLAN)
					var dx: float = _terrain.hauteur(point + Vector2(7, 0)) - _terrain.hauteur(point - Vector2(7, 0))
					var dy: float = _terrain.hauteur(point + Vector2(0, 7)) - _terrain.hauteur(point - Vector2(0, 7))
					var lumiere := 1.0 + clampf((dx * 0.86 + dy * 0.61) / 15.0, -0.22, 0.17)
					couleurs.append(Color(lumiere, lumiere, lumiere))
				for indice in tuiles:
					triangles.append(index + indice)
	var rendu := _maillage(sommets, uvs, couleurs, triangles)
	rendu.name = &"TuilesIsometriques"
	rendu.z_index = 1
	var matiere := ShaderMaterial.new()
	matiere.shader = SOL
	matiere.set_shader_parameter("herbe", _texture("herbe"))
	matiere.set_shader_parameter("terre", _texture("terre"))
	matiere.set_shader_parameter("paves", _texture("paves"))
	matiere.set_shader_parameter("transitions", _terrain.transitions)
	matiere.set_shader_parameter("format_plan", TERRAIN.FORMAT_PLAN)
	rendu.material = matiere
	add_child(rendu)

func _maillage(sommets: PackedVector2Array, uvs: PackedVector2Array,
		couleurs: PackedColorArray, indices: PackedInt32Array) -> MeshInstance2D:
	var donnees := []
	donnees.resize(Mesh.ARRAY_MAX)
	donnees[Mesh.ARRAY_VERTEX] = sommets
	donnees[Mesh.ARRAY_TEX_UV] = uvs
	donnees[Mesh.ARRAY_INDEX] = indices
	if not couleurs.is_empty():
		donnees[Mesh.ARRAY_COLOR] = couleurs
	var maillage := ArrayMesh.new()
	maillage.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, donnees)
	var instance := MeshInstance2D.new()
	instance.mesh = maillage
	return instance

func _installer_planches() -> void:
	var planches := Polygon2D.new()
	planches.name = &"PlanchesDuQuai"
	planches.z_index = 2
	planches.texture = _bois
	planches.polygon = _terrain.ponton
	var uvs := PackedVector2Array()
	for point in _terrain.ponton:
		uvs.append(Vector2(point.y + 0.5 * point.x, point.y - 0.5 * point.x) * Vector2(2.1, 0.95))
	planches.uv = uvs
	add_child(planches)

func _installer_ouvrages() -> void:
	var ouvrages := Node2D.new()
	ouvrages.name = &"MuretsEtCordages"
	ouvrages.z_index = 3
	ouvrages.draw.connect(_dessiner_ouvrages.bind(ouvrages))
	add_child(ouvrages)

func _dessiner_ouvrages(ouvrages: Node2D) -> void:
	for muret: Array in TERRAIN.MURETS:
		for i in muret.size() - 1:
			_muret(ouvrages, muret[i], muret[i + 1])
	var bout: Vector2 = _terrain.ponton[2]
	for bord in [1, 3]:
		var depart: Vector2 = _terrain.ponton[bord]
		var precedent := Vector2.ZERO
		for fraction in [0.22, 0.53, 0.84, 0.98]:
			var pied := depart.lerp(bout, fraction)
			var sommet := pied - Vector2(0, 10)
			if precedent != Vector2.ZERO:
				var milieu := (precedent + sommet) * 0.5 + Vector2(0, 3.2)
				ouvrages.draw_polyline(PackedVector2Array([precedent, milieu, sommet]), Color("#61462d"), 2.2, true)
				ouvrages.draw_polyline(PackedVector2Array([precedent, milieu, sommet]),
					Color("#caa56c"), 0.8, true)
			ouvrages.draw_line(sommet, pied, Color("#654029"), 4.5)
			ouvrages.draw_line(sommet + Vector2(-1, 0), pied + Vector2(-1, 0), Color("#b6854b"), 1.45)
			ouvrages.draw_circle(sommet, 2.5, Color("#d1a96c"))
			ouvrages.draw_line(pied, pied + Vector2(4, 2), Color("#54382962"), 2.0)
			precedent = sommet

func _muret(ouvrages: Node2D, a: Vector2, b: Vector2) -> void:
	var nombre := ceili(a.distance_to(b) / 8.0)
	var cote := 7.5
	for i in nombre:
		var p := a.lerp(b, float(i) / float(nombre))
		var q := a.lerp(b, float(i + 1) / float(nombre))
		var pied_a: Vector2 = _terrain.projeter(p)
		var pied_b: Vector2 = _terrain.projeter(q)
		var haut_a := pied_a + Vector2.UP * cote
		var haut_b := pied_b + Vector2.UP * cote
		ouvrages.draw_line(pied_a + Vector2(3.0, 2.5), pied_b + Vector2(3.0, 2.5), Color("#413a2660"), 5.0)
		var lumiere := 0.80 + 0.10 * sin(p.x * 0.51 + p.y * 0.26)
		var couleur := Color("#b7ad88").lerp(Color("#ece1bb"), lumiere - 0.44)
		ouvrages.draw_colored_polygon(PackedVector2Array([haut_a, haut_b, pied_b, pied_a]), couleur)
		ouvrages.draw_line(haut_a, pied_a, Color("#776e57"), 1.05)
		ouvrages.draw_line(haut_a.lerp(pied_a, 0.63), haut_b.lerp(pied_b, 0.63), Color("#958668"), 0.95)
		ouvrages.draw_line(haut_a, haut_b, Color("#e2d5b0"), 2.5, true)

func _draw() -> void:
	if _rive.is_empty():
		return
	var distance := 0.0
	for i in _rive.size():
		var a := _rive[i]
		var b := _rive[(i + 1) % _rive.size()]
		var normale := Vector2((b - a).y, (a - b).x).normalized()
		var longueur := a.distance_to(b)
		if normale.y > -0.15 and absf(a.x - b.x) > 0.01:
			var bord_a: Vector2 = _terrain.projeter(a)
			var bord_b: Vector2 = _terrain.projeter(b)
			var bas_a: Vector2 = _terrain.pied_de_falaise(a)
			var bas_b: Vector2 = _terrain.pied_de_falaise(b)
			var plage: bool = _terrain.est_plage((a + b) / 2.0)
			var lumiere := clampf(normale.x * 0.48 + 0.42, 0.0, 1.0)
			var haut := Color("#ebdec0").lerp(Color("#b8b2a1"), lumiere)
			var bas := Color("#918f78").lerp(Color("#5d665f"), lumiere)
			if plage:
				haut = Color("#d9bf85")
				bas = Color("#b69b6b")
			var u := distance / 54.0
			var fin := (distance + longueur) / 54.0
			var uv := PackedVector2Array([Vector2(u, 0), Vector2(fin, 0),
				Vector2(fin, bord_b.distance_to(bas_b) / 46.0), Vector2(u, bord_a.distance_to(bas_a) / 46.0)])
			draw_polygon(PackedVector2Array([bord_a, bord_b, bas_b, bas_a]),
				PackedColorArray([haut, haut, bas, bas]), uv, _calcaire)
		distance += longueur
	_dessiner_pieux()

func _dessiner_pieux() -> void:
	var ponton: PackedVector2Array = _terrain.ponton
	for i in [1, 3]:
		var depart := ponton[i]
		var bout := ponton[2]
		draw_line(depart + Vector2(0, 4), bout + Vector2(0, 4), Color("#5d402c"), 9.0)
		for fraction in [0.20, 0.55, 0.94]:
			var pied := depart.lerp(bout, fraction)
			draw_line(pied + Vector2(0, 2), pied + Vector2(0, 25), Color("#62432d"), 8.0)
			draw_line(pied + Vector2(-2, 2), pied + Vector2(-2, 24), Color("#a97c4c"), 3.0)
