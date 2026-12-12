extends Node

const VISA := "c6_passage_payer"
const BALISES := "reverse_balises"

var _echecs := 0

func _ready() -> void:
	# La suite n’écrit ni dans les quêtes du joueur ni dans sa réputation.
	QuestManager.chemin_quetes_actif = "user://test_quetes.cfg"
	QuestManager.quetes_actives.clear()
	QuestManager.quetes_terminees.clear()
	Personnage.perso_cree = false
	_tester_sources()
	_tester_paiement()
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
	var refus := QuestManager.action_au_repere(VISA, "paiement", "loguetown", "")
	_verifier(not refus.is_empty() and Personnage.berry == 499 and not QuestManager.est_prete(VISA),
		"le guichet refuse le paiement si les fonds sont insuffisants")
	Personnage.berry = 500
	var succes := QuestManager.action_au_repere(VISA, "paiement", "loguetown", "")
	_verifier(succes.is_empty() and Personnage.berry == 0 and QuestManager.est_prete(VISA),
		"le guichet débite exactement 500 Berry")
	QuestManager.valider_quete(VISA)
	_verifier(Personnage.berry == 0 and QuestManager.est_deja_terminee(VISA),
		"la remise de la quête ne débite rien de plus")

func _verifier(condition: bool, texte: String) -> void:
	print(("OK : " if condition else "ÉCHEC : ") + texte)
	if not condition:
		_echecs += 1
