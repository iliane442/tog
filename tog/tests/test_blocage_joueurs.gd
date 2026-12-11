# test_blocage_joueurs.gd — vérifie en combat qu'on ne peut ni traverser
# un autre joueur (miroir de coéquipier) ni se placer sur sa case,
# et que le blocage par les ennemis est intact. Une vraie arène, un
# vrai joueur (player.tscn), un vrai CombatManager et un vrai ennemi.
extends Node2D

const SCENE_JOUEUR := preload("res://scenes/player.tscn")
const SCENE_ENNEMI := preload("res://scenes/ennemy.tscn")
const SCRIPT_CM := preload("res://scripts/combat/combat_manager.gd")
const SCRIPT_MIROIR := preload("res://scripts/combat/adversaire_pvp.gd")
const SCRIPT_ARENE := preload("res://scripts/combat/arene_combat.gd")

var echecs := 0

func _ready() -> void:
	await get_tree().process_frame
	var cm := Node.new()
	cm.set_script(SCRIPT_CM)
	cm.name = "CombatManager"
	add_child(cm)
	var arene: Node2D = SCRIPT_ARENE.new()
	arene.index_plan = 0
	add_child(arene)
	cm.set("_arene", arene)
	var sol: TileMapLayer = cm.sol_combat()

	var joueur: Node2D = SCENE_JOUEUR.instantiate()
	joueur.name = "player"
	add_child(joueur)
	var case_joueur := Vector2i(2, 4)
	joueur.global_position = sol.to_global(sol.map_to_local(case_joueur))
	joueur.set("_sol", sol)

	# miroir d'un coéquipier juste à droite du joueur
	var miroir: Node2D = SCRIPT_MIROIR.new()
	miroir.allie = true
	add_child(miroir)
	var case_miroir := case_joueur + Vector2i.RIGHT
	miroir.global_position = sol.to_global(sol.map_to_local(case_miroir))
	cm.set("_miroirs_groupe", {4242: miroir})

	# ennemi engagé un peu plus loin
	var ennemi: Node2D = SCENE_ENNEMI.instantiate()
	ennemi.name = "EnnemiBloc"
	add_child(ennemi)
	var case_ennemi := Vector2i(4, 5)
	ennemi.global_position = sol.to_global(sol.map_to_local(case_ennemi))
	cm.set("_ennemis", [ennemi])

	var case_libre := case_joueur + Vector2i.DOWN

	_verifier(cm.occupant_case(case_miroir) == miroir,
		"occupant_case connaît le miroir sur sa case")
	_verifier(not bool(joueur.call("_case_libre", case_miroir)),
		"la case du coéquipier n'est pas libre (pas deux joueurs sur une case)")
	_verifier(bool(joueur.call("_case_libre", case_joueur)),
		"sa propre case reste valide (le placement peut s'y arrêter)")
	_verifier(bool(joueur.call("_case_libre", case_libre)),
		"une case vide reste libre")
	_verifier(not bool(joueur.call("_case_libre", case_ennemi)),
		"la case d'un ennemi reste bloquée (comportement d'origine)")

	# portée de déplacement : les cases occupées n'y figurent pas
	var portee: Dictionary = joueur.call("_calculer_portee")
	_verifier(not portee.has(case_miroir),
		"le déplacement ne peut viser la case du coéquipier")
	_verifier(not portee.has(case_ennemi),
		"le déplacement ne peut viser la case d'un ennemi")
	_verifier(portee.has(case_libre),
		"le déplacement vise les cases vides normalement")

	# cases de placement proposées : mêmes règles
	joueur.call("_on_placement_commence")
	var cases_placement: Array = joueur.get("_cases_placement")
	_verifier(not cases_placement.has(case_miroir),
		"le placement ne propose pas la case du coéquipier")
	_verifier(not cases_placement.has(case_ennemi),
		"le placement ne propose pas la case d'un ennemi")
	_verifier(cases_placement.has(case_joueur),
		"le placement propose sa propre case (rester sur place)")

	# le clic de placement revérifie la case : un miroir arrivé après
	# le calcul de l'overlay n'y atterrit pas (case périmée refusée)
	joueur.call("_on_placement_commence")
	cases_placement = joueur.get("_cases_placement")
	cases_placement.append(case_miroir)
	joueur.set("_cases_placement", cases_placement)
	cm.set("en_placement", true)
	joueur.global_position = sol.to_global(sol.map_to_local(case_libre))
	# la souris headless pointe vers l'origine : on la amène sur la
	# case du miroir pour que le clic la vise vraiment
	get_viewport().warp_mouse(miroir.global_position)
	joueur.call("_gerer_clic_combat")
	_verifier(joueur.ma_case() == case_libre,
		"le clic de placement refuse une case devenue occupée par un coéquipier")
	_finir()

func _verifier(condition: bool, message: String) -> void:
	if condition:
		print("OK : %s" % message)
	else:
		echecs += 1
		print("ECHEC : %s" % message)

func _finir() -> void:
	if echecs == 0:
		print("RESULT TOUT_OK")
	else:
		print("RESULT ECHECS=%d" % echecs)
	get_tree().quit(0 if echecs == 0 else 1)
