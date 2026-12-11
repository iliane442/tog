# reputation.gd — autoload : prime, hostilités, loyauté des îles, titres
# Voir SYSTEME_PRIME_REPUTATION.md pour le design complet.
extends Node

const CHEMIN_REPUTATION := "user://reputation.cfg"

# --- Prime (publique, en berry) ---
var prime: int = 0

# paliers de prime -> titres débloqués (visuel uniquement)
const PALIERS_TITRES := [
	{"prime": 0, "titre": "Citoyen"},
	{"prime": 1_000_000, "titre": "Matelot"},
	{"prime": 5_000_000, "titre": "Corsaire"},
	{"prime": 20_000_000, "titre": "Capitaine"},
	{"prime": 50_000_000, "titre": "Vice-Amiral des libres"},
	{"prime": 100_000_000, "titre": "Grand Corsaire"},
	{"prime": 500_000_000, "titre": "Empereur"},
]

# --- Hostilité Marine (publique, 0-100+) ---
var hostilite_marine: int = 0

# --- Hostilité Gouvernement Mondial (cachée) ---
var hostilite_gm: int = 0
var decouvertes_siecle_oublie: int = 0  # seuil d'intérêt du GM : 3
const SEUIL_INTERET_GM := 3

# --- Loyauté des îles (propre à chaque île, -100 à +100) ---
var loyaute_iles: Dictionary = {}  # nom_ile -> int

# --- Titres ---
var titres_debloques: Array = ["Citoyen"]
var titre_equipe: String = "Citoyen"

# --- Tags narratifs (ex. "pirate_tag_loguetown" = vu comme pirate à Loguetown) ---
var tags: Array = []

# --- Îles possédées ---
var iles_possedees: Array = []       # liste des noms d'îles
var capitale: String = ""            # une seule capitale

signal prime_changee(nouvelle_prime: int)
signal hostilite_changee(faction: String, valeur: int)
signal titre_debloque(titre: String)
signal titre_equipe_change(titre: String)
signal ile_possedee(ile: String)
signal ile_perdue(ile: String)
signal soulevement(ile: String)
signal loyaute_changee(ile: String, valeur: int)

func _ready() -> void:
	charger()

# ================= PRIME =================

func ajouter_prime(montant: int) -> void:
	prime = maxi(0, prime + montant)
	_verifier_paliers()
	prime_changee.emit(prime)
	sauvegarder()

func reduire_prime(montant: int) -> void:
	prime = maxi(0, prime - montant)
	prime_changee.emit(prime)
	sauvegarder()

func perte_prime_defaite() -> void:
	# défaite : -20% de la prime
	prime = int(prime * 0.8)
	prime_changee.emit(prime)
	sauvegarder()

func palier_actuel() -> int:
	var palier := 0
	for p in PALIERS_TITRES:
		if prime >= int(p["prime"]):
			palier = PALIERS_TITRES.find(p)
	return palier

func titre_palier_actuel() -> String:
	return str(PALIERS_TITRES[palier_actuel()]["titre"])

func _verifier_paliers() -> void:
	for p in PALIERS_TITRES:
		var t: String = str(p["titre"])
		if prime >= int(p["prime"]) and t not in titres_debloques:
			titres_debloques.append(t)
			titre_debloque.emit(t)

func est_recherche() -> bool:
	# recherché = prime > 0 ET hostilité marine au-dessus du seuil
	return prime > 0 and hostilite_marine >= 51

# niveau des ennemis : scale sur la prime ; si prime incohérente avec le niveau
# du joueur, les ennemis sont plus puissants
func niveau_ennemi_base() -> int:
	var niveau_joueur: int = Personnage.niveau
	var attendu := palier_actuel() * 2  # prime haute = ennemis plus forts
	return maxi(niveau_joueur, attendu)

# ================= HOSTILITÉ MARINE =================

func ajouter_hostilite_marine(montant: int) -> void:
	hostilite_marine = clampi(hostilite_marine + montant, 0, 200)
	hostilite_changee.emit("marine", hostilite_marine)
	sauvegarder()

# ================= HOSTILITÉ GM (cachée) =================

func ajouter_decouverte() -> void:
	decouvertes_siecle_oublie += 1
	sauvegarder()

func gm_s_interesse() -> bool:
	return decouvertes_siecle_oublie >= SEUIL_INTERET_GM

func ajouter_hostilite_gm(montant: int) -> void:
	if not gm_s_interesse() and hostilite_gm == 0 and montant > 0:
		pass  # le GM ne s'intéresse pas encore au joueur
	hostilite_gm = clampi(hostilite_gm + montant, 0, 200)
	hostilite_changee.emit("gm", hostilite_gm)
	sauvegarder()

# ================= LOYAUTÉ DES ÎLES =================

func loyaute_de(ile: String) -> int:
	return int(loyaute_iles.get(ile, 0))

func ajouter_loyaute(ile: String, montant: int) -> void:
	var val: int = clampi(loyaute_de(ile) + montant, -100, 100)
	loyaute_iles[ile] = val
	loyaute_changee.emit(ile, val)
	sauvegarder()

# seuil de loyauté pour posséder une île
const SEUIL_POSSESSION := 60

# tente de posséder une île ; échoue (soulèvement) si loyauté insuffisante
func tenter_posseder(ile: String) -> bool:
	if ile in iles_possedees:
		return true
	if ile == "Orange Town":
		return false  # zone libre permanente, non récupérable
	if loyaute_de(ile) < SEUIL_POSSESSION:
		soulevement.emit(ile)
		loyaute_iles[ile] = 0
		sauvegarder()
		return false
	iles_possedees.append(ile)
	if capitale == "":
		capitale = ile
	ile_possedee.emit(ile)
	sauvegarder()
	return true

func definir_capitale(ile: String) -> void:
	if ile in iles_possedees:
		capitale = ile
		sauvegarder()

func perdre_ile(ile: String) -> void:
	if ile in iles_possedees:
		iles_possedees.erase(ile)
		if capitale == ile:
			capitale = str(iles_possedees[0]) if not iles_possedees.is_empty() else ""
		ile_perdue.emit(ile)
		sauvegarder()

# ================= TITRES =================

func debloquer_titre(titre: String) -> void:
	if titre not in titres_debloques:
		titres_debloques.append(titre)
		titre_debloque.emit(titre)
		sauvegarder()

func equiper_titre(titre: String) -> void:
	if titre in titres_debloques:
		titre_equipe = titre
		titre_equipe_change.emit(titre)
		sauvegarder()

# ================= TAGS =================

func ajouter_tag(tag: String) -> void:
	if tag not in tags:
		tags.append(tag)
		sauvegarder()

func a_tag(tag: String) -> bool:
	return tag in tags

# ================= SAUVEGARDE =================

# sérialisation pour le serveur (multi) : même dictionnaire que la sauvegarde locale
func serialiser() -> Dictionary:
	return {
		"prime": prime,
		"hostilite_marine": hostilite_marine,
		"hostilite_gm": hostilite_gm,
		"decouvertes": decouvertes_siecle_oublie,
		"loyaute_iles": loyaute_iles,
		"iles_possedees": iles_possedees,
		"capitale": capitale,
		"titres_debloques": titres_debloques,
		"titre_equipe": titre_equipe,
		"tags": tags,
	}

func deserialiser(d: Variant) -> void:
	if not (d is Dictionary):
		return
	prime = int(d.get("prime", 0))
	hostilite_marine = int(d.get("hostilite_marine", 0))
	hostilite_gm = int(d.get("hostilite_gm", 0))
	decouvertes_siecle_oublie = int(d.get("decouvertes", 0))
	loyaute_iles = d.get("loyaute_iles", {})
	iles_possedees = d.get("iles_possedees", [])
	capitale = str(d.get("capitale", ""))
	titres_debloques = d.get("titres_debloques", ["Citoyen"])
	titre_equipe = str(d.get("titre_equipe", "Citoyen"))
	tags = d.get("tags", [])

func sauvegarder() -> void:
	# en multi, c'est le serveur qui fait foi (via Reseau.serialiser_perso) ;
	# la sauvegarde locale n'a de sens qu'en solo (tests)
	if Reseau.mode != Reseau.Mode.HORS_LIGNE:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("prime", "valeur", prime)
	cfg.set_value("hostilite", "marine", hostilite_marine)
	cfg.set_value("hostilite", "gm", hostilite_gm)
	cfg.set_value("gm", "decouvertes", decouvertes_siecle_oublie)
	cfg.set_value("iles", "loyaute", loyaute_iles)
	cfg.set_value("iles", "possedees", iles_possedees)
	cfg.set_value("iles", "capitale", capitale)
	cfg.set_value("titres", "debloques", titres_debloques)
	cfg.set_value("titres", "equipe", titre_equipe)
	cfg.set_value("tags", "liste", tags)
	cfg.save(CHEMIN_REPUTATION)

func charger() -> void:
	# en multi, la réputation vient du serveur (_appliquer_perso) ;
	# on ne charge le local qu'en solo
	if Reseau.mode != Reseau.Mode.HORS_LIGNE:
		return
	var cfg := ConfigFile.new()
	if cfg.load(CHEMIN_REPUTATION) != OK:
		return
	prime = int(cfg.get_value("prime", "valeur", 0))
	hostilite_marine = int(cfg.get_value("hostilite", "marine", 0))
	hostilite_gm = int(cfg.get_value("hostilite", "gm", 0))
	decouvertes_siecle_oublie = int(cfg.get_value("gm", "decouvertes", 0))
	loyaute_iles = cfg.get_value("iles", "loyaute", {})
	iles_possedees = cfg.get_value("iles", "possedees", [])
	capitale = str(cfg.get_value("iles", "capitale", ""))
	titres_debloques = cfg.get_value("titres", "debloques", ["Citoyen"])
	titre_equipe = str(cfg.get_value("titres", "equipe", "Citoyen"))
	tags = cfg.get_value("tags", "liste", [])
