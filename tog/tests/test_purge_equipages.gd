# test_purge_equipages.gd — vérifie sur une base serveur isolée que :
# - les équipages sans personnage vivant sont dissous au démarrage ;
# - un capitaine disparu laisse sa place au premier membre vivant ;
# - les lignes de membres fantômes partent ;
# - les équipages vivants sont conservés ;
# - l'effacement unique de TOUS les équipages ne se joue qu'une fois
#   (marqueur en base) et nettoie toutes les tables liées.
extends Node2D

var echecs := 0

func _ready() -> void:
	await get_tree().process_frame
	var comptes := "user://test_comptes_purge.db"
	DirAccess.open("user://").remove("test_comptes_purge.db")
	DirAccess.open("user://").remove("mmo_equipages.db")
	Equipages.basculer_serveur(comptes)
	_verifier(Equipages.disponible, "la base serveur des équipages est ouverte")
	if not Equipages.disponible:
		_finir()
		return

	# deux personnages vivants : Alice et Bob
	Equipages._ecrire("CREATE TABLE IF NOT EXISTS comptes.mmo_persos"
		+ " (compte_id INTEGER PRIMARY KEY, donnees TEXT NOT NULL);")
	for compte in [{"id": 1, "nom": "Alice"}, {"id": 2, "nom": "Bob"}]:
		Equipages._ecrire("INSERT INTO comptes.mmo_persos (compte_id, donnees)"
			+ " VALUES (%d, '%s');" % [int(compte["id"]),
			Equipages._echapper(JSON.stringify({"nom": str(compte["nom"])}))])

	# fixtures : capitaine mort sans survivant / capitaine mort avec
	# une survivante / capitaine vivant seul / capitaine vivante avec
	# un membre fantôme
	var id_fantome := _creer_equipage_test("Fantome", "Mort", [["Morty", "matelot"]])
	var id_orphelin := _creer_equipage_test("Orphelin", "Mort",
		[["Zombie", "vice-capitaine"], ["Alice", "matelot"]])
	_creer_equipage_test("Vivant", "Bob", [])
	_creer_equipage_test("MembreFantome", "Alice", [["Zombie2", "matelot"]])

	# --- purge des équipages sans joueurs
	var dissous := Equipages.purger_equipages_sans_joueurs()
	_verifier(dissous == 1, "un seul équipage dissous : celui sans aucun survivant (obtenu %d)" % dissous)
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages WHERE nom = 'Fantome';") == 0,
		"l'équipage sans survivant est dissous")
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages_journal WHERE equipage_id = %d;" % id_fantome) == 0,
		"le journal de l'équipage dissous est effacé")
	var orphelin := Equipages._lire("SELECT capitaine FROM equipages WHERE nom = 'Orphelin';")
	_verifier(not orphelin.is_empty() and str(orphelin[0]["capitaine"]) == "Alice",
		"le capitaine disparu laisse sa place à Alice, pas au vice-capitaine mort")
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages_membres WHERE equipage_id = %d;" % id_orphelin) == 0,
		"la survivante devient capitaine, sa ligne de membre part")
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages_journal WHERE equipage_id = %d AND message LIKE '%%Alice%%';" % id_orphelin) == 1,
		"la succession est journalée")
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages WHERE nom = 'Vivant';") == 1,
		"l'équipage du capitaine vivant seul est conservé")
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages WHERE nom = 'MembreFantome';") == 1,
		"l'équipage de la capitaine vivante est conservé")
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages_membres WHERE nom_joueur IN ('Zombie', 'Zombie2', 'Morty');") == 0,
		"toutes les lignes de membres fantômes sont supprimées")
	# un second passage ne change rien (les morts sont déjà partis)
	_verifier(Equipages.purger_equipages_sans_joueurs() == 0,
		"un second passage ne dissout rien : la base est saine")

	# --- effacement unique de tous les équipages
	var purges := Equipages.effacer_tous_les_equipages()
	_verifier(purges == 3, "l'effacement unique supprime les 3 équipages restants (obtenu %d)" % purges)
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages;") == 0,
		"plus aucun équipage après l'effacement")
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages_membres;") == 0,
		"plus aucun membre après l'effacement")
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages_journal;") == 0,
		"plus aucun journal après l'effacement")
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages_diplomatie;") == 0,
		"plus aucune diplomatie après l'effacement")
	Equipages._ecrire("INSERT INTO equipages (nom, capitaine) VALUES ('Nouveau', 'Alice');")
	_verifier(Equipages.effacer_tous_les_equipages() == 0,
		"le second appel d'effacement ne supprime rien : le marqueur tient")
	_verifier(_total("SELECT COUNT(*) AS total FROM equipages WHERE nom = 'Nouveau';") == 1,
		"un équipage créé après l'effacement survit aux redémarrages")
	_finir()

func _creer_equipage_test(nom: String, capitaine: String, membres: Array) -> int:
	Equipages._ecrire("INSERT INTO equipages (nom, capitaine) VALUES ('%s', '%s');" % [
		Equipages._echapper(nom), Equipages._echapper(capitaine)])
	var id := int(Equipages._lire(
		"SELECT id FROM equipages WHERE nom = '%s';" % Equipages._echapper(nom))[0]["id"])
	for entree in membres:
		Equipages._ecrire("INSERT INTO equipages_membres (equipage_id, nom_joueur, rang)"
			+ " VALUES (%d, '%s', '%s');" % [id,
			Equipages._echapper(str(entree[0])), Equipages._echapper(str(entree[1]))])
	Equipages._ecrire("INSERT INTO equipages_journal (equipage_id, message) VALUES (%d, 'fondation');" % id)
	return id

func _total(requete: String) -> int:
	var lignes := Equipages._lire(requete)
	if lignes.is_empty():
		return -1
	return int(lignes[0]["total"])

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
