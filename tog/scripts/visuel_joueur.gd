extends RefCounted

const VISUEL_DEFAUT := "humain_pirate"
const COLONNES_REPOS := 4
const COLONNES_MARCHE := 6
const RANGS := 8
const FPS_REPOS := 6.0
const FPS_MARCHE := 10.0
const ECHELLE_GEANT := 2.5
# Ordre des planches : sud, ouest, est, nord, sud-est, sud-ouest, nord-est, nord-ouest.
const RANG_PAR_SECTEUR := [2, 4, 0, 5, 1, 7, 3, 6]
const ANCRE_PIEDS := 91.0 - 48.0

var _sprite: Sprite2D
var _repos: Texture2D
var _marche: Texture2D
var _rang := 0
var _phase := 0.0
var _avance := false

func _init(sprite: Sprite2D) -> void:
	_sprite = sprite

func charger(prefixe: String) -> void:
	var chemin := "res://assets/sprites/%s/%s" % [prefixe, prefixe]
	if not (ResourceLoader.exists(chemin + "_idle.png") and ResourceLoader.exists(chemin + "_walk.png")):
		prefixe = VISUEL_DEFAUT
		chemin = "res://assets/sprites/%s/%s" % [prefixe, prefixe]
	var geant := prefixe.begins_with("geant_") or prefixe.begins_with("geante_")
	charger_planches(chemin, ECHELLE_GEANT if geant else 1.0)

func charger_planches(chemin: String, echelle := 1.0) -> void:
	_repos = load(chemin + "_idle.png")
	_marche = load(chemin + "_walk.png")
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.vframes = RANGS
	_sprite.scale = Vector2.ONE * echelle
	_sprite.position = Vector2(0, -ANCRE_PIEDS * echelle)
	animer(_avance, 0.0)

func orienter(deplacement: Vector2) -> void:
	if not deplacement.is_zero_approx():
		_rang = rang_direction(_sprite.get_canvas_transform().basis_xform(deplacement))

func animer(avance: bool, delta: float) -> void:
	if avance != _avance:
		_phase = 0.0
		_avance = avance
	var feuille := _marche if avance else _repos
	var colonnes := COLONNES_MARCHE if avance else COLONNES_REPOS
	_phase = fposmod(_phase + delta * (FPS_MARCHE if avance else FPS_REPOS), float(colonnes))
	if _sprite.texture != feuille:
		_sprite.texture = feuille
		_sprite.hframes = colonnes
	_sprite.frame_coords = Vector2i(int(_phase), _rang)

static func rang_direction(direction_ecran: Vector2) -> int:
	# Une diagonale de tuile couvre environ deux fois plus de pixels en largeur.
	var angle := atan2(direction_ecran.y * 2.0, direction_ecran.x)
	var secteur := posmod(roundi(angle / (PI / 4.0)), RANGS)
	return RANG_PAR_SECTEUR[secteur]
