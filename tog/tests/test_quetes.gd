extends Node

const VISA := "c6_passage_payer"
const BALISES := "reverse_balises"
const GUICHET := "GuichetDesDeparts"
const MISTRAL := "c6_mistral"

var _echecs := 0

func _ready() -> void:
	# La suite n’écrit ni dans les quêtes du joueur ni dans sa réputation.
	QuestManager.chemin_quetes_actif = "user://test_quetes.cfg"
	QuestManager.quetes_actives.clear()
	QuestManager.quetes_terminees.clear()
	Personnage.perso_cree = false
	_tester_sources()
	_tester_paiement()
	_tester_fusions()
	_tester_arlong()
	QuestManager.reinitialiser()
	print("RESULT TOUT_OK" if _echecs == 0 else "RESULT ECHECS=%d" % _echecs)
	get_tree().quit(_echecs)

func _tester_sources() -> void:
	QuestManager.accepter_quete("quete_inexistante")
	_verifier(not QuestManager.quetes_actives.has("quete_inexistante"), "quête inconnue refusée")
	QuestManager.accepter_quete(BALISES)
	_verifier(not QuestManager.progresser_action(BALISES, "dialogue", "reverse_mountain"),
		"un dialogue ne valide pas une lecture")
	_verifier(not QuestManager.progresser_action(BALISES, "lecture", "loguetown"),
		"une lecture sur une autre île ne valide pas l’objectif")
	_verifier(QuestManager.progresser_action(BALISES, "lecture", "reverse_mountain", "", "pied"),
		"une balise valide une lecture")
	_verifier(not QuestManager.progresser_action(BALISES, "lecture", "reverse_mountain", "", "pied"),
		"chaque balise compte une seule fois")

func _tester_paiement() -> void:
	Reputation.tags.erase("pirate_tag_loguetown")
	Personnage.berry = 499
	QuestManager.accepter_quete(VISA)
	var refus := QuestManager.action_au_repere(VISA, "paiement", "loguetown", "", GUICHET)
	_verifier(not refus.is_empty() and Personnage.berry == 499 and not QuestManager.est_prete(VISA),
		"le guichet refuse le paiement si les fonds sont insuffisants")
	Personnage.berry = 500
	QuestManager.action_au_repere(VISA, "paiement", "loguetown", "", "AutreGuichet")
	_verifier(Personnage.berry == 500, "seul le guichet des Départs encaisse le visa")
	var succes := QuestManager.action_au_repere(VISA, "paiement", "loguetown", "", GUICHET)
	_verifier(succes.is_empty() and Personnage.berry == 0 and QuestManager.est_prete(VISA),
		"le guichet débite exactement 500 Berry")
	QuestManager.action_au_repere(VISA, "paiement", "loguetown", "", GUICHET)
	QuestManager.valider_quete(VISA)
	_verifier(Personnage.berry == 0 and QuestManager.est_deja_terminee(VISA),
		"la remise de la quête ne débite rien de plus")

func _tester_fusions() -> void:
	for id in QuestManager.QUETES_FUSIONNEES:
		_verifier(QuestManager.get_quest(id).is_empty() and not QuestManager.est_disponible(id),
			"le doublon %s a disparu du catalogue" % id)

	var veillee := {"version": 1, "etape": 0, "progression": 2,
		"sources": ["syrup_village:LongueVueDuCap", "syrup_village:LongueVueDesCretes"]}
	var kuro := {"version": 1, "etape": 0, "progression": 1,
		"sources": ["syrup_village:LongueVueDuCap"]}
	_charger_sauvegarde({
		"c3_veillee": veillee, "trm_c3_kuro": kuro, "c4_pontons": 2,
	}, ["trm_c3_atelier", "trm_c5b_visa", "trm_c5b_fourgant"])
	_verifier(QuestManager.progression_etape("trm_c3_kuro") == 2,
		"les longues-vues communes ne sont comptées qu'une fois pendant la fusion")
	_verifier(not QuestManager.progresser_action("trm_c3_kuro", "lecture",
		"syrup_village", "", "syrup_village:LongueVueDuCap"),
		"les longues-vues déjà visitées restent mémorisées")
	QuestManager.progresser_action("trm_c3_kuro", "lecture", "syrup_village", "", "syrup_village:LongueVueDuVerger")
	_verifier(QuestManager.etape_actuelle("trm_c3_kuro") == 1, "la dernière longue-vue ouvre le combat contre Kuro")
	_verifier(QuestManager.progression_etape("trm_c4_krieg") == 2,
		"les victoires de l'ancien objectif des pontons sont conservées")
	QuestManager.progresser_action("trm_c4_krieg", "combat", "baratie")
	_verifier(QuestManager.etape_actuelle("trm_c4_krieg") == 1, "les trois défenseurs vaincus ouvrent le duel contre Krieg")
	_verifier(QuestManager.est_deja_terminee("c3_caches") and QuestManager.est_deja_terminee(VISA),
		"les caches déjà rendues et le visa déjà délivré restent validés")

	# Relire le fichier réécrit par la migration avant de faire les bordereaux.
	QuestManager.quetes_actives.clear()
	QuestManager.quetes_terminees.clear()
	QuestManager.charger_quetes()
	for i in range(3):
		QuestManager.progresser_action(MISTRAL, "lecture", "loguetown", "", str(i))
	_verifier(QuestManager.est_prete(MISTRAL), "un combat contre Mistral déjà rendu n'est pas à refaire")

	var berry_avant := Personnage.berry
	_charger_sauvegarde({}, ["trm_c5b_comptoir", "trm_c5b_fourgant"])
	_verifier(QuestManager.est_deja_terminee(MISTRAL) and not QuestManager.quetes_actives.has(MISTRAL),
		"l'enquête est déjà rendue quand les deux anciennes quêtes l'étaient")
	_verifier(Personnage.berry == berry_avant, "la fusion ne verse aucune récompense au chargement")
	_charger_sauvegarde({"trm_c4_krieg": {"version": 1, "etape": 0, "progression": 3}}, [])
	_verifier(QuestManager.etape_actuelle("trm_c4_krieg") == 1,
		"une ancienne sauvegarde avec trois victoires sur les pontons reprend au duel")

func _tester_arlong() -> void:
	_charger_sauvegarde({}, ["coco_patrouille"])
	var arlong := "trm_c4_arlong"
	_verifier(QuestManager.etape_actuelle(arlong) == 1, "la patrouille d'Arlong mène au boss")
	QuestManager.progresser_action(arlong, "combat", "salle_cartes_nami")
	QuestManager.choisir(arlong, "ne_rien_faire", "choix_repere", "coco_village")
	_verifier(QuestManager.est_prete(arlong) and not Reputation.a_tag("pirate_tag_loguetown"),
		"terminer Arlong Park sans poser d'emblème permet de demander le visa")

func _charger_sauvegarde(actives: Dictionary, terminees: Array) -> void:
	QuestManager.quetes_actives.clear()
	QuestManager.quetes_terminees.clear()
	var cfg := ConfigFile.new()
	cfg.set_value("quetes", "actives", actives)
	cfg.set_value("quetes", "terminees", terminees)
	cfg.save(QuestManager.chemin_quetes_actif)
	QuestManager.charger_quetes()

func _verifier(condition: bool, texte: String) -> void:
	print(("OK : " if condition else "ÉCHEC : ") + texte)
	if not condition:
		_echecs += 1
