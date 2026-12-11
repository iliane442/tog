extends Node

var echecs := 0

func _ready() -> void:
	# Le jeu fournit le catalogue, les personnages de test restent en mémoire.
	Reseau._db_mmo = SQLite.new()
	Reseau._db_mmo.path = ":memory:"
	if not BaseDonnees.disponible or not Reseau._db_mmo.open_db():
		_verifier(false, "catalogue et base MMO de test accessibles")
		get_tree().quit(1)
		return
	Reseau.creer_tables_mmo()
	Reseau._sql("INSERT INTO mmo_comptes (id, pseudo, sel, hash, iterations) VALUES (1, 'Test', '', '', 1);")
	Reseau._ecrire_perso_serveur(1, JSON.stringify({
		"nom": "Navigateur", "niveau": 10, "xp": 180, "points_statistique": 0,
		"points_depenses": {"force": 7}, "sac": {"1": 2}, "fruit": "900",
	}))

	Reseau._reprendre_fruits_manges()
	var historique := Reseau._lire("SELECT * FROM mmo_fruits_manges WHERE item_id = 900;")
	_verifier(historique.size() == 1 and historique[0]["personnage"] == "Navigateur"
		and historique[0]["mange_le"] == null, "ancienne consommation reprise sans inventer sa date")

	_demander("don", "don", {"objet": 1, "quantite": 3})
	Reseau._traiter_modifications_admin()
	Reseau._traiter_modifications_admin()
	_verifier(int(_perso()["sac"]["1"]) == 5, "don ajouté une seule fois à la pile existante")
	_demander("unique-mange", "don", {"objet": 900, "quantite": 1})
	_demander("unique-libre", "don", {"objet": 901, "quantite": 1})
	_demander("unique-deja-donne", "don", {"objet": 901, "quantite": 1})
	Reseau._traiter_modifications_admin()
	_verifier(_refusee("unique-mange") and _refusee("unique-deja-donne")
		and int(_perso()["sac"]["901"]) == 1, "le don respecte l’unicité des fruits")

	Reseau._sessions[7] = {"pseudo": "Test"}
	_demander("niveau", "niveau", {"niveau": 10})
	Reseau._traiter_modifications_admin()
	_verifier(int(_perso()["points_statistique"]) == 0, "une modification attend la fin de la session")
	Reseau._sessions.erase(7)
	Reseau._traiter_modifications_admin(1)
	_verifier(int(_perso()["points_statistique"]) == 38 and int(_perso()["points_depenses"]["force"]) == 7,
		"le niveau existant répare les points manquants sans effacer les investissements")

	var sauvegarde := Reseau._perso_du_serveur(1)
	var perso := _perso()
	perso["niveau"] = 12
	_demander("json", "json_niveau", {
		"version_json": sauvegarde.sha256_text(), "donnees": JSON.stringify(perso),
	})
	Reseau._traiter_modifications_admin(1)
	_verifier(int(_perso()["niveau"]) == 12 and int(_perso()["points_statistique"]) == 48,
		"le changement de niveau dans le JSON recalcule aussi les points")
	_demander("json-obsolete", "json_niveau", {
		"version_json": sauvegarde.sha256_text(), "donnees": JSON.stringify(perso),
	})
	_demander("niveau-bas", "niveau", {"niveau": 1})
	Reseau._traiter_modifications_admin(1)
	perso = _perso()
	_verifier(_refusee("json-obsolete") and int(perso["niveau"]) == 1 and int(perso["xp"]) == 99
		and perso["points_depenses"].is_empty() and int(perso["points_statistique"]) == 0,
		"une baisse conserve un budget cohérent et le JSON obsolète est refusé")

	_demander("destination-invalide", "deplacement", {"scene": "accueil"})
	_demander("destination", "deplacement", {"scene": "loguetown"})
	Reseau._traiter_modifications_admin()
	Reseau.position_memorisee = _perso()["position"]
	_verifier(_refusee("destination-invalide") and Reseau.scene_de_reprise() == "res://scenes/loguetown.tscn"
		and not Reseau.position_memorisee.has("x"), "déplacement vers le point d’apparition de la destination")

	Reseau._sql("DELETE FROM mmo_persos WHERE compte_id = 1;")
	_verifier(Reseau._uniques_attribues().has("900"), "effacer le personnage ne rend pas un fruit mangé disponible")
	print("RESULT ", "TOUT_OK" if echecs == 0 else "ECHECS=%d" % echecs)
	get_tree().quit(0 if echecs == 0 else 1)

func _perso() -> Dictionary:
	return JSON.parse_string(Reseau._perso_du_serveur(1))

func _demander(id: String, action: String, params: Dictionary) -> void:
	Reseau._db_mmo.query_with_bindings(
		"INSERT INTO mmo_admin_modifications (id, compte_id, action, parametres) VALUES (?, 1, ?, ?);",
		[id, action, JSON.stringify(params)])

func _refusee(id: String) -> bool:
	var lignes := Reseau._lire("SELECT erreur FROM mmo_admin_modifications WHERE id = '%s';" % id)
	return not lignes.is_empty() and lignes[0]["erreur"] != null and str(lignes[0]["erreur"]) != ""

func _verifier(condition: bool, texte: String) -> void:
	print("OK : " if condition else "ECHEC : ", texte)
	if not condition:
		echecs += 1
