# test_reseau_client_recompenses.gd — client du test des récompenses
# de combat de groupe. Deux instances tournent en parallèle avec des
# rôles passés en arguments utilisateur :
#   godot --headless tests/test_reseau_client_recompenses.tscn -- tueur
#   godot --headless tests/test_reseau_client_recompenses.tscn -- coequipier
# Le tueur porte les coups mortels via la chaîne réelle
# (recevoir_degats -> recompenser_victoire -> signaler_rencontre_vaincue) ;
# le coéquipier reçoit les relais serveur et doit toucher les
# récompenses du kill partagé, mais rien de ceux hors de son combat.
extends Node2D

const SCENE_ENNEMI := preload("res://scenes/ennemy.tscn")
const SCRIPT_CM := preload("res://scripts/combat/combat_manager.gd")
const PORT := 45917

var role := ""
var cm: Node
var echecs := 0
var _rencontres: Node2D

func _ready() -> void:
	role = " ".join(OS.get_cmdline_user_args()).strip_edges()
	if role != "tueur" and role != "coequipier":
		_echec("rôle inconnu : « %s »" % role)
		_finir()
		return
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client("127.0.0.1", PORT) != OK:
		_echec("connexion ENet impossible")
		_finir()
		return
	multiplayer.multiplayer_peer = peer
	Reseau.mode = Reseau.Mode.CLIENT
	Reseau.pseudo = "Tueur" if role == "tueur" else "Coequipier"
	# tirages déterministes : sagesse à 0 (xp_effectif identique),
	# tablette des Flots Calmes désactivée
	Personnage.caracteristiques["sagesse"] = 0
	Personnage.prochain_combat_double = false
	_construire_carte()
	if role == "tueur":
		_scenario_tueur()
	else:
		_scenario_coequipier()

func _construire_carte() -> void:
	cm = Node.new()
	cm.set_script(SCRIPT_CM)
	cm.name = "CombatManager"
	add_child(cm)
	_rencontres = Node2D.new()
	_rencontres.name = "Rencontres"
	add_child(_rencontres)

func _creer_ennemi(nom: String) -> Node:
	var ennemi: Node = SCENE_ENNEMI.instantiate()
	ennemi.name = nom
	_rencontres.add_child(ennemi)
	return ennemi

func _tuer(ennemi: Node) -> void:
	ennemi.set("pv", 1)
	ennemi.recevoir_degats(10)

# --- scénario du tueur : trois kills, dont deux hors du combat de
# --- groupe partagé (fin_combat_local au milieu)

func _scenario_tueur() -> void:
	var aucune: Array[String] = []
	var ennemi_a := _creer_ennemi("EnnemiA")
	var ennemi_b := _creer_ennemi("EnnemiB")
	var ennemi_c := _creer_ennemi("EnnemiC")
	for ennemi in [ennemi_a, ennemi_b, ennemi_c]:
		ennemi.set("quetes_a_progresser", aucune)
	# copie : le CombatManager erase() ses ennemis vaincus, la liste
	# locale ne doit pas partager la même référence
	cm.set("_ennemis", [ennemi_a, ennemi_b, ennemi_c])
	var berry_avant := int(Personnage.berry)
	await _attendre(1.5)
	Reseau.debut_combat_local("camp_test")
	await _attendre(1.5)
	_tuer(ennemi_a)
	await _attendre(3.0)
	Reseau.fin_combat_local("camp_test")
	await _attendre(1.0)
	_tuer(ennemi_b)
	await _attendre(1.0)
	_tuer(ennemi_c)
	await _attendre(2.0)
	var vaincus := int((cm.get("_recompenses") as Dictionary)["vaincus"])
	_verifier(vaincus == 3,
		"tueur : ses 3 kills sont comptés dans son récapitulatif (attendu 3, obtenu %d)" % vaincus)
	var berry_gagne := int(Personnage.berry) - berry_avant
	_verifier(berry_gagne >= 60 and berry_gagne <= 150,
		"tueur : Berry gagné sur ses 3 kills (attendu 60-150, obtenu %d)" % berry_gagne)
	_verifier(not is_instance_valid(ennemi_a) and not is_instance_valid(ennemi_b) \
		and not is_instance_valid(ennemi_c),
		"tueur : ses 3 copies sont libérées")
	_finir()

# --- scénario du coéquipier : il reçoit les relais du serveur

func _scenario_coequipier() -> void:
	var garde := _creer_ennemi("EnnemiGarde")
	var ennemi_a := _creer_ennemi("EnnemiA")
	var ennemi_b := _creer_ennemi("EnnemiB")
	var hors_combat := _creer_ennemi("EnnemiC")
	QuestManager.quetes["quete_test"] = {"titre": "Quête de test", "description": "test", "objectif": 10}
	QuestManager.quetes_actives["quete_test"] = {"etape": 0, "progression": 0, "sources": []}
	var quetes_kill: Array[String] = ["quete_test"]
	ennemi_a.set("quetes_a_progresser", quetes_kill)
	ennemi_b.set("quetes_a_progresser", quetes_kill)
	cm.set("en_combat", true)
	cm.set("_ennemis", [garde, ennemi_a, ennemi_b])
	# snapshots pris avant toute récompense : le premier kill du
	# tueur arrive vers t=3.0 de son côté (~2.5 ici, il part 0.5 s
	# plus tôt)
	var xp_avant := int(Personnage.xp)
	var niveau_avant := int(Personnage.niveau)
	var berry_avant := int(Personnage.berry)
	await _attendre(2.0)
	Reseau.debut_combat_local("camp_test")
	await _attendre(2.8)
	# kill 1 (t=3.0 côté tueur) : combat de groupe partagé, le flag
	# du serveur est actif — récompenses complètes pour le coéquipier
	var vaincus := int((cm.get("_recompenses") as Dictionary)["vaincus"])
	_verifier(vaincus == 1,
		"coéquipier : le kill du tueur est compté dans son récapitulatif (attendu 1, obtenu %d)" % vaincus)
	var xp_gagne := int(Personnage.xp) - xp_avant
	_verifier(xp_gagne == 25 or int(Personnage.niveau) > niveau_avant,
		"coéquipier : l'XP du kill lui est versée (attendu +25, obtenu %+d)" % xp_gagne)
	var berry_gagne := int(Personnage.berry) - berry_avant
	_verifier(berry_gagne >= 20 and berry_gagne <= 50,
		"coéquipier : les Berry du kill lui sont versés (attendu 20-50, obtenu %d)" % berry_gagne)
	var progression := QuestManager.progression_etape("quete_test")
	_verifier(progression == 1,
		"coéquipier : sa quête de chasse progresse (attendu 1, obtenu %d)" % progression)
	_verifier(not is_instance_valid(ennemi_a),
		"coéquipier : la copie de l'ennemi vaincu quitte son combat")
	_verifier(is_instance_valid(ennemi_b) and (cm.get("_ennemis") as Array).has(ennemi_b),
		"coéquipier : l'autre ennemi engagé reste debout")
	var berry_apres := int(Personnage.berry)
	var xp_apres := int(Personnage.xp)
	await _attendre(3.0)
	# kill 2 (t=7.0 côté tueur) : le tueur a quitté le combat de
	# groupe — pas de récompense partagée, l'ennemi part sans butin
	vaincus = int((cm.get("_recompenses") as Dictionary)["vaincus"])
	_verifier(vaincus == 1,
		"coéquipier : le kill hors combat partagé n'ajoute rien au récapitulatif (attendu 1, obtenu %d)" % vaincus)
	_verifier(int(Personnage.berry) == berry_apres and int(Personnage.xp) == xp_apres,
		"coéquipier : aucun gain pour le kill hors du combat partagé")
	_verifier(not is_instance_valid(ennemi_b),
		"coéquipier : la copie du second ennemi quitte son combat")
	await _attendre(1.0)
	# kill 3 (t=8.0 côté tueur) : ennemi non engagé — masqué sans
	# récompense, comme un spectateur de la map
	_verifier(is_instance_valid(hors_combat) and not bool(hors_combat.get("visible")) \
		and int(hors_combat.get("pv")) == 0,
		"coéquipier : l'ennemi non engagé est masqué sans être détruit")
	_finir()

# --- petits utilitaires du harnais

func _attendre(secondes: float) -> void:
	await get_tree().create_timer(secondes).timeout

func _verifier(condition: bool, message: String) -> void:
	if condition:
		print("OK : %s" % message)
	else:
		_echec(message)

func _echec(message: String) -> void:
	echecs += 1
	print("ECHEC : %s" % message)

func _finir() -> void:
	if echecs == 0:
		print("RESULT TOUT_OK (%s)" % role)
	else:
		print("RESULT ECHECS=%d (%s)" % [echecs, role])
	get_tree().quit(0 if echecs == 0 else 1)
