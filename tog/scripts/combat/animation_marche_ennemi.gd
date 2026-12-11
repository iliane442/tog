extends RefCounted

enum Profil { BIPEDE = 1, QUADRUPEDE, CRABE, VOL, BOND, ONDULATION }

const VISUEL_JOUEUR := preload("res://scripts/visuel_joueur.gd")
const COLONNES := 9
const RANGS := 4
const POSES_PROCEDURALES := 8
const IMAGES_PAR_SECONDE := 12.0

const PROFILS := {
	"wolf": Profil.QUADRUPEDE,
	"loup_marin": Profil.QUADRUPEDE,
	"chien_du_manoir": Profil.QUADRUPEDE,
	"tigre": Profil.QUADRUPEDE,
	"sanglier": Profil.QUADRUPEDE,
	"richie": Profil.QUADRUPEDE,
	"cerf_zou": Profil.QUADRUPEDE,
	"cerf_des_hauteurs": Profil.QUADRUPEDE,
	"renne": Profil.QUADRUPEDE,
	"crocodile": Profil.QUADRUPEDE,
	"brouteur_little_garden": Profil.QUADRUPEDE,
	"ankylosaure": Profil.QUADRUPEDE,
	"crabe_geant": Profil.CRABE,
	"crabe_cotier": Profil.CRABE,
	"aigle_des_nuees": Profil.VOL,
	"aigle_du_large": Profil.VOL,
	"lapahn": Profil.BOND,
	"oiseau_des_neiges": Profil.BOND,
	"nola": Profil.ONDULATION,
}

var _sprite: Sprite2D
var _materiau: ShaderMaterial
var _planche: Texture2D
var _animation_directionnelle: VISUEL_JOUEUR
var _position_precedente: Vector2
var _direction := Vector2.DOWN
var _progression := 0.0
var _pose := -1
var _avance := false

func _init(sprite: Sprite2D, position_initiale: Vector2, silhouette: Rect2i) -> void:
	_sprite = sprite
	_materiau = sprite.material as ShaderMaterial
	_position_precedente = position_initiale
	if sprite.texture == null:
		return
	var chemin := sprite.texture.resource_path
	var base := chemin.get_basename()
	if ResourceLoader.exists(base + "_idle.png") and ResourceLoader.exists(base + "_walk.png"):
		_animation_directionnelle = VISUEL_JOUEUR.new(sprite)
		_animation_directionnelle.charger_planches(base)
		return
	_planche = _charger_planche(chemin, sprite.texture.get_size())
	if _planche == null and silhouette.has_area():
		_materiau.set_shader_parameter("profil_marche", PROFILS.get(chemin.get_file().get_basename(), Profil.BIPEDE))
		_materiau.set_shader_parameter("silhouette_marche", Vector4(
			silhouette.position.x, silhouette.position.y, silhouette.size.x, silhouette.size.y))

func actualiser(position_actuelle: Vector2, delta: float, avance: bool, en_combat: bool) -> void:
	var pas := position_actuelle - _position_precedente
	_position_precedente = position_actuelle
	if _animation_directionnelle != null:
		if avance and pas.length_squared() > 0.01:
			_animation_directionnelle.orienter(pas)
		_animation_directionnelle.animer(avance, delta * (1.5 if avance and en_combat else 1.0))
		return
	if not avance and not _avance:
		return
	if avance and pas.length_squared() > 0.01:
		_direction = _sprite.get_canvas_transform().basis_xform(pas).normalized()
	if avance != _avance:
		_avance = avance
		if _planche == null:
			_materiau.set_shader_parameter("marche_active", avance)
		elif avance and _sprite.texture != _planche:
			_sprite.texture = _planche
			_sprite.hframes = COLONNES
			_sprite.vframes = RANGS
	var poses := COLONNES if _planche != null else POSES_PROCEDURALES
	var cadence := IMAGES_PAR_SECONDE * (1.5 if en_combat else 1.0)
	_progression = fposmod(_progression + delta * cadence, float(poses)) if avance else 0.0
	var pose := int(_progression)
	if _planche != null:
		_sprite.frame_coords = Vector2i(pose, _rang_direction(_direction))
	elif avance:
		_materiau.set_shader_parameter("direction_marche", _direction)
		if _pose != pose:
			_materiau.set_shader_parameter("phase_marche", pose * TAU / POSES_PROCEDURALES)
	_pose = pose if avance else -1

static func _charger_planche(chemin: String, taille: Vector2) -> Texture2D:
	# Les planches de faune reprennent exactement le sprite statique dans leur première case.
	if not chemin.get_file().ends_with("-statique.png"):
		return null
	var creature := chemin.get_file().trim_suffix("-statique.png")
	var fichier := chemin.get_base_dir().path_join("fauna-%s-walk-v1.png" % creature)
	if not ResourceLoader.exists(fichier, "Texture2D"):
		return null
	var planche := load(fichier) as Texture2D
	if planche != null and planche.get_size() == taille * Vector2(COLONNES, RANGS):
		return planche
	return null

static func _rang_direction(direction: Vector2) -> int:
	if absf(direction.x) > absf(direction.y):
		return 3 if direction.x > 0.0 else 1
	return 2 if direction.y > 0.0 else 0
