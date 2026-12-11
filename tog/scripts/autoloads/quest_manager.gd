# quest_manager.gd — autoload
extends Node

const CHEMIN_QUETES := "user://quetes.cfg"
var chemin_quetes_actif: String = CHEMIN_QUETES
const QUETES_REVOLUTION := preload("res://scripts/world/quetes_revolution.gd")
const ILES_QUETES := preload("res://scripts/world/iles_quetes.gd")

# seules les quêtes de la trame révolutionnaire sont en jeu
var quetes: Dictionary = {}

# quetes_actives: id -> {"etape": int, "progression": int, "sources": Array}
#   etape       : index de l'étape courante (0-based)
#   progression : progression dans l'étape courante
#   sources     : objectifs uniques déjà visités pour l'étape courante
var quetes_actives: Dictionary = {}
var quetes_terminees: Dictionary = {}  # id -> true (persisté, impossible de refaire)

signal quete_acceptee(quest_id: String)
signal quete_progressee(quest_id: String)
signal quete_etape_changee(quest_id: String, nouvelle_etape: int)
signal quete_abandonnee(quest_id: String)
signal quete_terminee(quest_id: String)

func _ready() -> void:
	# seule la trame révolutionnaire définit les quêtes du jeu : ni la
	# base SQLite ni l'ancienne trame ne sont chargées
	quetes = QUETES_REVOLUTION.DEFINITIONS.duplicate(true)
	charger_quetes()
	_nettoyer_actives_orphelines()

# une quête en cours dans une ancienne sauvegarde mais absente de la
# trame révolutionnaire est abandonnée (ex. quêtes génériques de la base)
func _nettoyer_actives_orphelines() -> void:
	for id in quetes_actives.keys():
		if not quetes.has(id):
			quetes_actives.erase(id)

# île où se déroule la quête ("" si inconnue) — affichée dans le menu
func ile_de(id: String) -> String:
	return str(ILES_QUETES.ILE_PAR_QUETE.get(id, ""))

func get_quest(id: String) -> Dictionary:
	# une quête terminée reste lisible (pour un futur historique)
	if quetes_terminees.has(id):
		return quetes.get(id, {})
	return quetes[id]

# --- structure multi-étapes -------------------------------------------------

# nombre total d'étapes d'une quête (1 si pas de champ "etapes")
func nombre_etapes(id: String) -> int:
	if not quetes.has(id):
		return 0
	var etapes: Array = quetes[id].get("etapes", [])
	return etapes.size() if etapes.size() > 0 else 1

# objectif à atteindre pour valider l'étape courante (défaut: 1 action par étape)
func objectif_etape(id: String, etape: int = -1) -> int:
	if not quetes.has(id):
		return 0
	if etape < 0:
		etape = etape_actuelle(id)
	var objectifs: Array = quetes[id].get("objectifs_etapes", [])
	if etape < objectifs.size():
		return int(objectifs[etape])
	# quête sans "etapes" (zone) : l'objectif global est celui de l'unique étape
	if nombre_etapes(id) == 1:
		return int(quetes[id].get("objectif", 1))
	return 1

# index de l'étape en cours (0-based) ; -1 si quête non active
func etape_actuelle(id: String) -> int:
	if not quetes_actives.has(id):
		return -1
	var entry = quetes_actives[id]
	if entry is int:  # ancien format (avant multi-étapes)
		return 0
	return int(entry.get("etape", 0))

# progression dans l'étape courante
func progression_etape(id: String) -> int:
	if not quetes_actives.has(id):
		return 0
	var entry = quetes_actives[id]
	if entry is int:
		return int(entry)
	return int(entry.get("progression", 0))

# texte de l'étape courante (description lisible)
func texte_etape(id: String) -> String:
	if not quetes.has(id):
		return ""
	var etape := etape_actuelle(id)
	var etapes: Array = quetes[id].get("etapes", [])
	if etape >= 0 and etape < etapes.size():
		return str(etapes[etape])
	return ""

# toutes les étapes sont validées → la quête est prête à être rendue
func est_terminee(id: String) -> bool:
	return etape_actuelle(id) >= nombre_etapes(id)

# objectif atteint mais quête pas encore rendue au PNJ
func est_prete(id: String) -> bool:
	return est_terminee(id)

# --- gestion des quêtes -----------------------------------------------------

func accepter_quete(id: String) -> void:
	# une quête déjà terminée ne peut pas être refaite
	if quetes_terminees.has(id) or quetes_actives.has(id):
		return
	quetes_actives[id] = {"etape": 0, "progression": 0, "sources": []}
	quete_acceptee.emit(id)
	sauvegarder_quetes()

# fait progresser l'étape courante ; source évite le double comptage
func progresser(id: String, source: String = "") -> void:
	if not quetes_actives.has(id):
		return
	var entry: Variant = quetes_actives[id]
	if entry is int:
		# migration à la volée depuis l'ancien format
		entry = {"etape": 0, "progression": int(quetes_actives[id]), "sources": []}
		quetes_actives[id] = entry

	var etape: int = int(entry.get("etape", 0))
	var obj := objectif_etape(id, etape)
	var prog: int = int(entry.get("progression", 0))
	if prog >= obj:
		return  # étape déjà validée

	if source != "":
		var sources: Array = entry.get("sources", [])
		if source in sources:
			return
		sources.append(source)
		entry["sources"] = sources

	prog += 1
	entry["progression"] = prog

	if prog >= obj:
		# étape validée → passer à la suivante
		entry["progression"] = 0
		entry["sources"] = []
		entry["etape"] = etape + 1
		quete_etape_changee.emit(id, etape + 1)
	else:
		quete_progressee.emit(id)

	sauvegarder_quetes()

# termine instantanément une quête (pour le debug)
func terminer_quete(id: String) -> void:
	if quetes_actives.has(id):
		var entry: Variant = quetes_actives[id]
		if entry is int:
			entry = {"etape": 0, "progression": int(quetes_actives[id]), "sources": []}
			quetes_actives[id] = entry
		entry["etape"] = nombre_etapes(id)
		quete_progressee.emit(id)
		_terminer(id)

# une quête avec "indisponible_si" n'est proposée que si la condition n'est pas remplie
func est_disponible(id: String) -> bool:
	if not quetes.has(id):
		return false
	var cond := str(quetes[id].get("indisponible_si", ""))
	if cond == "pirate_tag_loguetown":
		return not Reputation.a_tag("pirate_tag_loguetown")
	return true

# applique la conséquence d'une branche de choix d'une quête
# (ex. poser son symbole → tag pirate + prime du Gouvernement Mondial)
func appliquer_consequence(id: String, branche: String) -> void:
	if not quetes.has(id):
		return
	var choix: Dictionary = quetes[id].get("choix", {})
	var c: Dictionary = choix.get(branche, {})
	if str(c.get("consequence", "")) != "":
		Reputation.ajouter_tag(str(c["consequence"]))
	if int(c.get("prime", 0)) != 0:
		Reputation.ajouter_prime(int(c["prime"]))
	if int(c.get("hostilite_marine", 0)) != 0:
		Reputation.ajouter_hostilite_marine(int(c["hostilite_marine"]))
	if int(c.get("hostilite_gm", 0)) != 0:
		Reputation.ajouter_hostilite_gm(int(c["hostilite_gm"]))

# branche de choix déjà tranchée pour cette quête ("" si pas encore choisie)
func choix_fait(id: String) -> String:
	if not quetes_actives.has(id):
		return ""
	var entry: Variant = quetes_actives[id]
	if entry is Dictionary:
		return str(entry.get("choix_fait", ""))
	return ""

# enregistre le choix et fait progresser la quête d'un cran
func choisir(id: String, branche: String) -> void:
	appliquer_consequence(id, branche)
	if quetes_actives.has(id) and quetes_actives[id] is Dictionary:
		quetes_actives[id]["choix_fait"] = branche
	progresser(id, "choix:" + branche)

# fait progresser d'un cran toutes les quêtes actives d'un type donné
# (ex. "dialogue" à chaque interaction PNJ, "exploration" à chaque passage de zone)
func progresser_type(type: String, source: String = "") -> void:
	for id in quetes_actives.keys():
		if quetes.has(id) and str(quetes[id].get("type", "")) == type \
				and not est_prete(id):
			progresser(id, source)

# verse les récompenses puis déplace la quête vers les terminées
func _terminer(id: String) -> void:
	_distribuer_recompenses(id)
	quetes_actives.erase(id)
	quetes_terminees[id] = true
	quete_terminee.emit(id)
	sauvegarder_quetes()

# verse les récompenses (XP, Berry, objets) de la quête terminée
func _distribuer_recompenses(id: String) -> void:
	if not quetes.has(id):
		return
	var quest: Dictionary = quetes[id]
	Personnage.gagner_xp(int(quest.get("recompense_xp", 0)))
	Personnage.ajouter_berry(int(quest.get("recompense_berry", 0)))
	for objet in quest.get("recompenses_objets", []):
		# JSON rend des flottants (1.0) : conversion en entier pour l'id
		var id_objet := int(objet.get("item_id", 0))
		if id_objet != 0:
			Inventaire.ajouter_objet(str(id_objet), int(objet.get("quantity", 1)))

func abandonner_quete(id: String) -> void:
	if quetes_actives.has(id):
		quetes_actives.erase(id)
		quete_abandonnee.emit(id)
		sauvegarder_quetes()

# vide toutes les quêtes en cours (réinitialisation debug du perso)
func reinitialiser() -> void:
	quetes_actives.clear()
	quetes_terminees.clear()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(chemin_quetes_actif))

# rend la quête au PNJ : ne fonctionne que si toutes les étapes sont faites
func valider_quete(id: String) -> void:
	if est_prete(id):
		_terminer(id)

# terminée lors d'une session précédente
func est_deja_terminee(id: String) -> bool:
	return quetes_terminees.has(id)

func sauvegarder_quetes() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("quetes", "actives", quetes_actives)
	cfg.set_value("quetes", "terminees", quetes_terminees.keys())
	cfg.save(chemin_quetes_actif)

func charger_quetes() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(chemin_quetes_actif) != OK:
		return
	var actives = cfg.get_value("quetes", "actives", {})
	if actives is Dictionary:
		for id in actives:
			var val = actives[id]
			if val is int:
				# migration ancien format : int -> structure multi-étapes
				quetes_actives[str(id)] = {"etape": 0, "progression": int(val), "sources": []}
			else:
				quetes_actives[str(id)] = val
	var terminees = cfg.get_value("quetes", "terminees", [])
	if terminees is Array:
		for id in terminees:
			quetes_terminees[str(id)] = true
