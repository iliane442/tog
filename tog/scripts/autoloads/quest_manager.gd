# quest_manager.gd — autoload
extends Node

const CHEMIN_QUETES := "user://quetes.cfg"
var chemin_quetes_actif: String = CHEMIN_QUETES
const QUETES_REVOLUTION := preload("res://scripts/world/quetes_revolution.gd")
const PARCOURS := preload("res://scripts/world/parcours_quetes.gd")
const VERSION_PARCOURS := 1
const ILES_QUETES := preload("res://scripts/world/iles_quetes.gd")
const COULEUR_HISTOIRE := Color("#8ce99a")
const COULEUR_SECONDAIRE := Color("#ffda74")
const LIBELLE_HISTOIRE := "Quêtes d’histoire"
const LIBELLE_SECONDAIRE := "Quêtes secondaires"

# Une étape est indiquée quand l'ancienne quête ne couvrait qu'une partie du parcours.
const QUETES_FUSIONNEES := {
	"c2_patrouille": {"quete": "orange_baggy", "etape": 0},
	"trm_c3_kaya": {"quete": "trm_c3_kuro", "etape": 0},
	"c3_veillee": {"quete": "trm_c3_kuro", "etape": 0},
	"trm_c3_atelier": {"quete": "c3_caches"},
	"trm_c4_baratie": {"quete": "c4_zeff"},
	"c4_rumeur": {"quete": "c4_zeff"},
	"c4_pontons": {"quete": "trm_c4_krieg", "etape": 0},
	"coco_patrouille": {"quete": "trm_c4_arlong", "etape": 0},
	"trm_c5b_comptoir": {"quete": "c6_mistral", "etape": 0},
	"trm_c5b_fourgant": {"quete": "c6_mistral", "etape": 1},
	"trm_c5b_visa": {"quete": "c6_passage_payer"},
	"c6_smoker": {"quete": "c6_passage_forcer", "etape": 1},
}

# Catalogue issu de la trame et des objectifs présents sur les cartes.
var quetes: Dictionary = {}

# quetes_actives: id -> {"etape": int, "progression": int, "sources": Array}
#   etape       : index de l'étape courante (0-based)
#   progression : progression dans l'étape courante
#   sources     : objectifs uniques déjà visités pour l'étape courante
#   etapes_reprises : étapes déjà accomplies dans une quête fusionnée
var quetes_actives: Dictionary = {}
var quetes_terminees: Dictionary = {}  # id -> true (persisté, impossible de refaire)

signal quete_acceptee(quest_id: String)
signal quete_progressee(quest_id: String)
signal quete_etape_changee(quest_id: String, nouvelle_etape: int)
signal quete_abandonnee(quest_id: String)
signal quete_terminee(quest_id: String)

func _ready() -> void:
	quetes = QUETES_REVOLUTION.DEFINITIONS.duplicate(true)
	for id in PARCOURS.DEFINITIONS:
		var parcours: Dictionary = PARCOURS.DEFINITIONS[id]
		var definition: Dictionary = quetes.get(id, {})
		if definition.is_empty():
			definition = {"titre": parcours["titre"], "categorie": parcours.get("categorie", "zone"),
				"recompense_xp": 80, "recompense_berry": 130, "recompenses_objets": []}
		var textes: Array[String] = []
		var nombres: Array[int] = []
		for etape: Dictionary in parcours["etapes"]:
			textes.append(str(etape["texte"]))
			nombres.append(int(etape.get("nombre", 1)))
		definition["etapes"] = textes
		definition["objectifs_etapes"] = nombres
		definition["description"] = ". ".join(textes) + "."
		definition["etape_choix"] = -1
		for i in parcours["etapes"].size():
			if str(parcours["etapes"][i]["action"]).begins_with("choix_"):
				definition["etape_choix"] = i
				break
		quetes[id] = definition
	charger_quetes()

# île où se déroule la quête ("" si inconnue) — affichée dans le menu
func ile_de(id: String) -> String:
	var lieu := str(PARCOURS.DEFINITIONS.get(id, {}).get("lieu", ""))
	return str(ILES_QUETES.ILE_PAR_QUETE.get(id, lieu.replace("_", " ").capitalize()))

func get_quest(id: String) -> Dictionary:
	return quetes.get(id, {})

func est_quete_histoire(id: String) -> bool:
	return get_quest(id).get("categorie") == "histoire"

func couleur_quete(id: String, fond_clair := false) -> Color:
	if est_quete_histoire(id):
		return Color("#245d35") if fond_clair else COULEUR_HISTOIRE
	return Color("#775100") if fond_clair else COULEUR_SECONDAIRE

func etape_en_cours(id: String) -> Dictionary:
	var etapes: Array = PARCOURS.DEFINITIONS.get(id, {}).get("etapes", [])
	var index := etape_actuelle(id)
	return etapes[index] if index >= 0 and index < etapes.size() else {}

func lieu_etape(id: String) -> String:
	var lieu: Variant = etape_en_cours(id).get("scene", "")
	var scenes: Array = lieu if lieu is Array else [lieu]
	var noms: Array[String] = []
	for scene: String in scenes:
		var libelle := scene.replace("_", " ").capitalize()
		if not libelle.is_empty():
			noms.append(libelle)
	return " / ".join(noms)

func lieu_correspond(etape: Dictionary, scene: String) -> bool:
	var attendu: Variant = etape.get("scene", "")
	return scene in attendu if attendu is Array else scene == attendu

func action_valide(id: String, action: String, scene: String, cible := "") -> bool:
	var etape := etape_en_cours(id)
	if etape.get("action", "") != action or not lieu_correspond(etape, scene):
		return false
	var cibles: Array = etape.get("cibles", [])
	return cibles.is_empty() or cible in cibles

func progresser_action(id: String, action: String, scene: String, cible := "", source := "") -> bool:
	if not action_valide(id, action, scene, cible):
		return false
	var avant := [etape_actuelle(id), progression_etape(id)]
	progresser(id, source)
	return avant != [etape_actuelle(id), progression_etape(id)]

func signaler_arrivee(scene: String) -> void:
	for id: String in quetes_actives.keys():
		progresser_action(id, "arrivee", scene)

func action_au_repere(id: String, action: String, scene: String, source: String, cible := "") -> String:
	if not action_valide(id, action, scene, cible):
		return ""
	var etape := etape_en_cours(id)
	if action == "paiement":
		var cout: int = etape["cout"]
		if Personnage.berry < cout:
			return "Il te faut %d Berry." % cout
		Personnage.ajouter_berry(-cout)
	elif action == "livraison":
		var objet: String = etape["objet"]
		var quantite: int = etape["quantite"]
		if int(Inventaire.objets.get(objet, 0)) < quantite:
			return "Il te faut %d × %s." % [quantite, Inventaire.nom_objet(objet)]
		Inventaire.retirer_objet(objet, quantite)
	progresser_action(id, action, scene, cible, source)
	return ""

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
	if etape >= 0 and etape < objectifs.size():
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
	if not est_disponible(id) or quetes_actives.has(id):
		return
	quetes_actives[id] = _nouvelle_progression()
	quete_acceptee.emit(id)
	sauvegarder_quetes()

# fait progresser l'étape courante ; source évite le double comptage
func progresser(id: String, source: String = "") -> void:
	if not quetes_actives.has(id) or est_prete(id):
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
		_avancer_etape(entry)
		quete_etape_changee.emit(id, int(entry["etape"]))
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
	if not quetes.has(id) or est_deja_terminee(id):
		return false
	var prerequis := str(PARCOURS.DEFINITIONS.get(id, {}).get("prerequis", ""))
	if not prerequis.is_empty() and not est_deja_terminee(prerequis):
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
func choisir(id: String, branche: String, action: String, scene: String) -> void:
	if not action.begins_with("choix_") or not action_valide(id, action, scene) or choix_fait(id) != "":
		return
	if not quetes[id].get("choix", {}).has(branche):
		return
	quetes_actives[id]["choix_fait"] = branche
	appliquer_consequence(id, branche)
	progresser_action(id, action, scene)

func _nouvelle_progression() -> Dictionary:
	return {"etape": 0, "progression": 0, "sources": [], "version": VERSION_PARCOURS}

# verse les récompenses puis déplace la quête vers les terminées
func _terminer(id: String) -> void:
	quetes_actives.erase(id)
	quetes_terminees[id] = true
	_distribuer_recompenses(id)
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
	var sauvegarde: Variant = cfg.get_value("quetes", "actives", {})
	var actives: Dictionary = sauvegarde if sauvegarde is Dictionary else {}
	for cle in actives:
		var id := str(cle)
		if not quetes.has(id):
			continue
		var val: Variant = actives[cle]
		if val is Dictionary and int(val.get("version", 0)) == VERSION_PARCOURS:
			var etape := int(val.get("etape", 0))
			if etape < nombre_etapes(id) and _compteur_sauvegarde(val) >= objectif_etape(id, etape):
				_avancer_etape(val)
			quetes_actives[id] = val
			continue
		# Les anciennes étapes utilisaient des déclencheurs différents.
		var progression := _nouvelle_progression()
		var etapes: Array = PARCOURS.DEFINITIONS[id]["etapes"]
		if etapes.size() == 1 and str(etapes[0]["action"]) in ["combat", "recolte"]:
			if val is Dictionary and int(val.get("etape", 0)) >= 1:
				progression["etape"] = 1
			else:
				progression["progression"] = clampi(_compteur_sauvegarde(val), 0, int(etapes[0]["nombre"]) - 1)
		quetes_actives[id] = progression
	var terminees = cfg.get_value("quetes", "terminees", [])
	if terminees is Array:
		for id in terminees:
			quetes_terminees[str(id)] = true
	_reprendre_quetes_fusionnees(actives)

func _compteur_sauvegarde(progression: Variant) -> int:
	if progression is Dictionary:
		return int(progression.get("progression", 0))
	return int(progression) if progression is int else 0

func _avancer_etape(progression: Dictionary) -> void:
	progression["etape"] = int(progression.get("etape", 0)) + 1
	progression["progression"] = 0
	progression["sources"] = []
	_sauter_etapes_reprises(progression)

func _reprendre_quetes_fusionnees(actives: Dictionary) -> void:
	var etapes_rendues := {}
	var modifie := false
	for ancienne: String in QUETES_FUSIONNEES:
		var terminee := quetes_terminees.erase(ancienne)
		if not terminee and not actives.has(ancienne):
			continue
		modifie = true
		var fusion: Dictionary = QUETES_FUSIONNEES[ancienne]
		var id: String = fusion["quete"]
		if est_deja_terminee(id):
			continue
		if terminee and not fusion.has("etape"):
			quetes_terminees[id] = true
			continue

		var etape: int = fusion.get("etape", 0)
		var progression: Dictionary = quetes_actives.get_or_add(id, _nouvelle_progression())
		var ancienne_progression: Variant = actives.get(ancienne, {})
		var objectif := objectif_etape(id, etape)
		var compteur := _compteur_sauvegarde(ancienne_progression)
		var sources: Array = []
		if ancienne_progression is Dictionary:
			sources = ancienne_progression.get("sources", [])
			if int(ancienne_progression.get("etape", 0)) >= 1:
				compteur = objectif
		if etape == int(progression["etape"]):
			var sources_reprises: Array = progression.get_or_add("sources", [])
			for source in sources:
				if source not in sources_reprises:
					sources_reprises.append(source)
			compteur = maxi(compteur, maxi(int(progression["progression"]), sources_reprises.size()))
			progression["progression"] = mini(compteur, objectif)
		if terminee or compteur >= objectif:
			var reprises: Array = progression.get_or_add("etapes_reprises", [])
			if etape not in reprises:
				reprises.append(etape)
		if terminee:
			var rendues: Array = etapes_rendues.get_or_add(id, [])
			if etape not in rendues:
				rendues.append(etape)

	for id in etapes_rendues:
		if etapes_rendues[id].size() == nombre_etapes(id):
			quetes_terminees[id] = true
	for id in quetes_actives.keys():
		if est_deja_terminee(id):
			quetes_actives.erase(id)
		else:
			_sauter_etapes_reprises(quetes_actives[id])
	if modifie:
		sauvegarder_quetes()

func _sauter_etapes_reprises(progression: Dictionary) -> void:
	var reprises: Array = progression.get("etapes_reprises", [])
	var etape := int(progression["etape"])
	while etape in reprises:
		etape += 1
	if etape != int(progression["etape"]):
		progression["etape"] = etape
		progression["progression"] = 0
		progression["sources"] = []
	for index in reprises.duplicate():
		if int(index) < etape:
			reprises.erase(index)
	if reprises.is_empty():
		progression.erase("etapes_reprises")
