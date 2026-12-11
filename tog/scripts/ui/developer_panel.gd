extends Control

const ChoixDirect := preload("res://scripts/ui/choix_direct.gd")

var _outil: Node
var _etat: Label
var _onglets: TabContainer
var _niveau_cible: SpinBox
var _xp_montant: SpinBox
var _berry_montant: SpinBox
var _classe_test: ChoixDirect
var _race_test: ChoixDirect
var _statistique: ChoixDirect
var _stats_resume: Label
var _objets: ChoixDirect
var _objets_recherche: LineEdit
var _quantite_objet: SpinBox
var _objets_catalogue: Array[Dictionary] = []
var _quetes: ChoixDirect
var _sorts: ChoixDirect
var _sorts_resume: Label
var _sorts_catalogue: Array[Dictionary] = []
var _cible_effet: ChoixDirect
var _ennemis: ItemList
var _drop_ennemis: ChoixDirect
var _drop_graine: SpinBox
var _drop_resultat: Label
var _carte_etat: Label
var _carte_ile: ChoixDirect
var _carte_x: SpinBox
var _carte_y: SpinBox
var _combat_etat: Label
var _combat_pv_test: SpinBox
var _combat_pa_test: SpinBox
var _combat_pm_test: SpinBox
var _etats_combat: Label
var _journal_vue: TextEdit
var _journal_recherche: LineEdit
var _temps_rafraichissement := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_outil = get_node("/root/DeveloperTools")
	_construire()
	_outil.journal_modifie.connect(_actualiser_journal)
	_outil.session_modifiee.connect(_sur_session_modifiee)
	_actualiser_journal()

func _construire() -> void:
	var panneau := PanelContainer.new()
	panneau.set_anchors_preset(Control.PRESET_CENTER)
	panneau.offset_left = -500
	panneau.offset_top = -340
	panneau.offset_right = 500
	panneau.offset_bottom = 340
	add_child(panneau)
	var marge := MarginContainer.new()
	marge.add_theme_constant_override("margin_left", 16)
	marge.add_theme_constant_override("margin_top", 12)
	marge.add_theme_constant_override("margin_right", 16)
	marge.add_theme_constant_override("margin_bottom", 12)
	panneau.add_child(marge)
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 8)
	marge.add_child(colonne)
	var entete := HBoxContainer.new()
	colonne.add_child(entete)
	var titre := Label.new()
	titre.text = "MODE DÉVELOPPEUR · F6"
	titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titre.add_theme_font_size_override("font_size", 22)
	entete.add_child(titre)
	var fermer := Button.new()
	fermer.text = "Fermer"
	fermer.pressed.connect(hide)
	entete.add_child(fermer)
	_etat = Label.new()
	_etat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	colonne.add_child(_etat)
	_onglets = TabContainer.new()
	_onglets.size_flags_vertical = Control.SIZE_EXPAND_FILL
	colonne.add_child(_onglets)
	_construire_personnage()
	_construire_inventaire()
	_construire_quetes()
	_construire_sorts()
	_construire_carte()
	_construire_combat()
	_construire_drops()
	_construire_journal()
	set_process(false)

func _process(delta: float) -> void:
	if not visible:
		return
	_temps_rafraichissement += delta
	if _temps_rafraichissement < 0.5:
		return
	_temps_rafraichissement = 0.0
	_actualiser_combat()
	_actualiser_carte()

func _page(nom: String) -> VBoxContainer:
	var page := VBoxContainer.new()
	page.name = nom
	page.add_theme_constant_override("separation", 10)
	_onglets.add_child(page)
	return page

func _ligne(parent: Control, texte: String) -> HBoxContainer:
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 8)
	parent.add_child(ligne)
	if texte != "":
		var etiquette := Label.new()
		etiquette.text = texte
		etiquette.custom_minimum_size.x = 150
		ligne.add_child(etiquette)
	return ligne

func _spin(minimum: float, maximum: float, valeur: float, increment: float = 1.0) -> SpinBox:
	var champ := SpinBox.new()
	champ.min_value = minimum
	champ.max_value = maximum
	champ.value = valeur
	champ.step = increment
	champ.custom_minimum_size.x = 145
	return champ

func _bouton(parent: Control, texte: String, action: Callable) -> Button:
	var bouton := Button.new()
	bouton.text = texte
	bouton.pressed.connect(action)
	parent.add_child(bouton)
	return bouton

func _construire_personnage() -> void:
	var defilement := ScrollContainer.new()
	defilement.name = "Personnage"
	defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	defilement.follow_focus = true
	_onglets.add_child(defilement)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 10)
	defilement.add_child(page)
	var aide := Label.new()
	aide.text = "Les commandes suivent les systèmes normaux. Le profil actif est isolé jusqu'à la réinitialisation de la session."
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(aide)
	var ligne_race := _ligne(page, "Race de test")
	_race_test = _creer_choix_identite(Personnage.races, Personnage.race_id)
	ligne_race.add_child(_race_test)
	_bouton(ligne_race, "Changer temporairement", _changer_race)
	var ligne_classe := _ligne(page, "Classe de test")
	_classe_test = _creer_choix_identite(Personnage.classes, Personnage.classe_id)
	ligne_classe.add_child(_classe_test)
	_bouton(ligne_classe, "Changer temporairement", _changer_classe)
	var aide_identite := Label.new()
	aide_identite.text = "La race change les bonus et ajuste l’apparence. La classe actualise les statistiques, les sorts et le métier. Ces commandes s’utilisent hors combat."
	aide_identite.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(aide_identite)
	var ligne_niveau := _ligne(page, "Niveau cible")
	_niveau_cible = _spin(1, 9999, maxi(Personnage.niveau, 200))
	_niveau_cible.tooltip_text = "Les niveaux ne sont pas plafonnés."
	ligne_niveau.add_child(_niveau_cible)
	_bouton(ligne_niveau, "Monter au niveau", _monter_niveau)
	var ligne_paliers := _ligne(page, "Tests rapides")
	for niveau_test in [99, 100, 199, 200]:
		_bouton(ligne_paliers, str(niveau_test), _niveau_preset.bind(niveau_test))
	var ligne_xp := _ligne(page, "XP à ajouter")
	_xp_montant = _spin(1, 1000000000, 1000, 100)
	ligne_xp.add_child(_xp_montant)
	_bouton(ligne_xp, "Gagner XP", _ajouter_xp)
	var ligne_berry := _ligne(page, "Berry à ajouter")
	_berry_montant = _spin(1, 1000000000, 1000000, 1000)
	ligne_berry.add_child(_berry_montant)
	_bouton(ligne_berry, "Ajouter Berry", _ajouter_berry)
	_bouton(page, "Restaurer tous les PV", _soigner)
	var ligne_stat := _ligne(page, "Statistique")
	_statistique = ChoixDirect.new()
	_statistique.boutons = true
	_statistique.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for cle in Personnage.caracteristiques.keys():
		_statistique.add_item(str(cle).capitalize())
		_statistique.set_item_metadata(_statistique.item_count - 1, str(cle))
	ligne_stat.add_child(_statistique)
	_bouton(ligne_stat, "Ajouter 1 point", _ajouter_point)
	_stats_resume = Label.new()
	_stats_resume.name = "StatistiquesPersonnage"
	_stats_resume.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_stats_resume)
	Personnage.caracteristiques_modifiees.connect(_actualiser_resume_personnage)
	_actualiser_resume_personnage()

func _creer_choix_identite(catalogue: Dictionary, id_actuel: String) -> ChoixDirect:
	var choix := ChoixDirect.new()
	choix.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ids := catalogue.keys()
	ids.sort_custom(func(a, b): return str(catalogue[a]["nom"]).naturalnocasecmp_to(str(catalogue[b]["nom"])) < 0)
	for id in ids:
		choix.add_item(str(catalogue[id]["nom"]))
		choix.set_item_metadata(choix.item_count - 1, str(id))
	_selectionner_identite(choix, id_actuel)
	return choix

func _selectionner_identite(choix: ChoixDirect, id_actuel: String) -> void:
	for index in choix.item_count:
		if str(choix.get_item_metadata(index)) == id_actuel:
			choix.select(index)
			return
	choix.select(-1)

func _actualiser_resume_personnage() -> void:
	if _stats_resume != null:
		_stats_resume.text = _resume_personnage()

func _resume_personnage() -> String:
	var stats := Personnage.caracteristiques
	var metier: Dictionary = Personnage.professions().get(Personnage.metier_perso(), {})
	return "Race %s · Classe %s · Métier %s\nNiveau %d · XP %d / %d\nPV %d / %d · Berry %d\nPoints à répartir : %d\nCaractéristiques : %s" % [
		Personnage.nom_race(), Personnage.nom_classe(), str(metier.get("nom", "aucun")),
		Personnage.niveau, Personnage.xp, Personnage.xp_prochain_niveau(),
		Personnage.vie, Personnage.vie_max, Personnage.berry,
		Personnage.points_statistique, str(stats),
	]

func _monter_niveau() -> void:
	_outil.call("monter_niveau", int(_niveau_cible.value))

func _niveau_preset(niveau_test: int) -> void:
	_niveau_cible.value = niveau_test
	_monter_niveau()

func _ajouter_xp() -> void:
	_outil.call("ajouter_xp", int(_xp_montant.value))

func _ajouter_berry() -> void:
	_outil.call("ajouter_berry", int(_berry_montant.value))

func _soigner() -> void:
	_outil.call("soigner_completement")

func _changer_race() -> void:
	if _race_test.selected < 0:
		return
	var id_race := str(_race_test.get_selected_metadata())
	if not bool(_outil.call("changer_race_test", id_race)):
		_selectionner_identite(_race_test, Personnage.race_id)

func _changer_classe() -> void:
	if _classe_test.selected < 0:
		return
	var id_classe := str(_classe_test.get_selected_metadata())
	if not bool(_outil.call("changer_classe_test", id_classe)):
		_selectionner_identite(_classe_test, Personnage.classe_id)

func _ajouter_point() -> void:
	if _statistique.item_count == 0 or _statistique.selected < 0:
		return
	_outil.call("ajouter_point_statistique", str(_statistique.get_item_metadata(_statistique.selected)))

func _construire_inventaire() -> void:
	var page := _page("Inventaire")
	var aide := Label.new()
	aide.text = "Recherche le catalogue actif de la base du jeu. Ajouts et retraits restent dans le profil temporaire."
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(aide)
	_objets_recherche = LineEdit.new()
	_objets_recherche.placeholder_text = "Rechercher un objet par nom ou identifiant"
	page.add_child(_objets_recherche)
	_objets = ChoixDirect.new()
	page.add_child(_objets)
	var ligne := _ligne(page, "Quantité")
	_quantite_objet = _spin(1, 999999, 1)
	ligne.add_child(_quantite_objet)
	_bouton(ligne, "Ajouter", _ajouter_objet)
	_bouton(ligne, "Retirer", _retirer_objet)
	_bouton(page, "Équiper automatiquement les meilleurs objets", func() -> void: _outil.call("equiper_meilleurs_objets"))
	_objets_recherche.text_changed.connect(_filtrer_objets)
	_charger_objets()

func _charger_objets() -> void:
	_objets_catalogue.clear()
	if BaseDonnees.disponible:
		for ligne in BaseDonnees.lire("SELECT id, name FROM items WHERE is_active = 1 ORDER BY name;"):
			_objets_catalogue.append({"id": str(ligne.get("id", "")), "name": str(ligne.get("name", ""))})
	_filtrer_objets(_objets_recherche.text)

func _filtrer_objets(recherche: String) -> void:
	_objets.clear()
	var terme := recherche.strip_edges().to_lower()
	for item in _objets_catalogue:
		var id := str(item["id"])
		var nom := str(item["name"])
		if terme != "" and not nom.to_lower().contains(terme) and not id.contains(terme):
			continue
		var index := _objets.item_count
		_objets.add_item("%s · #%s" % [nom, id])
		_objets.set_item_metadata(index, id)
	if _objets.item_count > 0:
		_objets.select(0)

func _id_objet_selectionne() -> String:
	if _objets.item_count == 0 or _objets.selected < 0:
		return ""
	return str(_objets.get_item_metadata(_objets.selected))

func _ajouter_objet() -> void:
	_outil.call("modifier_objet", _id_objet_selectionne(), int(_quantite_objet.value), true)

func _retirer_objet() -> void:
	_outil.call("modifier_objet", _id_objet_selectionne(), int(_quantite_objet.value), false)

func _construire_quetes() -> void:
	var page := _page("Quêtes")
	var aide := Label.new()
	aide.text = "Les actions appellent le gestionnaire de quêtes du jeu et ses récompenses. Tout est limité au profil temporaire."
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(aide)
	_quetes = ChoixDirect.new()
	page.add_child(_quetes)
	var ligne := _ligne(page, "")
	_bouton(ligne, "Accepter", func() -> void: _traiter_quete("accepter"))
	_bouton(ligne, "Terminer et recevoir les récompenses", func() -> void: _traiter_quete("terminer"))
	_bouton(ligne, "Abandonner", func() -> void: _traiter_quete("abandonner"))
	_charger_quetes()

func _charger_quetes() -> void:
	_quetes.clear()
	var ids: Array = QuestManager.quetes.keys()
	ids.sort()
	for id in ids:
		var definition: Dictionary = QuestManager.quetes[id]
		_quetes.add_item("%s · %s" % [str(definition.get("titre", id)), str(id)])
		_quetes.set_item_metadata(_quetes.item_count - 1, str(id))
	if _quetes.item_count > 0:
		_quetes.select(0)

func _traiter_quete(action: String) -> void:
	if _quetes.item_count == 0 or _quetes.selected < 0:
		return
	_outil.call("traiter_quete", str(_quetes.get_item_metadata(_quetes.selected)), action)

func _construire_sorts() -> void:
	var page := _page("Sorts et états")
	var aide := Label.new()
	aide.text = "Catalogue filtré sur les sorts réellement disponibles pour ce personnage. L'ajout passe par sa barre de sorts."
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(aide)
	_sorts = ChoixDirect.new()
	page.add_child(_sorts)
	_sorts.item_selected.connect(func(_index: int) -> void: _actualiser_sort())
	_sorts_resume = Label.new()
	_sorts_resume.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_sorts_resume)
	var ligne := _ligne(page, "")
	_bouton(ligne, "Actualiser", _charger_sorts)
	_bouton(ligne, "Ajouter à la barre", _ajouter_sort)
	_cible_effet = ChoixDirect.new()
	page.add_child(_cible_effet)
	var ligne_effet := _ligne(page, "Cible en combat")
	_bouton(ligne_effet, "Actualiser les cibles", _charger_cibles_effets)
	_bouton(ligne_effet, "Appliquer les effets du sort", _appliquer_effets_sort)
	_charger_sorts()
	_charger_cibles_effets()
	_actualiser_sort()

func _charger_sorts() -> void:
	_sorts.clear()
	_sorts_catalogue.clear()
	if not BaseDonnees.disponible:
		_sorts.add_item("Base de données indisponible")
		return
	var disponibles := Personnage.sorts_disponibles()
	for sort in BaseDonnees.lire(
			"SELECT id, name, description, base_damage, base_cooldown, range FROM skills ORDER BY name;"):
		var id := str(sort.get("id", ""))
		if not disponibles.has(id):
			continue
		_sorts_catalogue.append(sort)
		_sorts.add_item("%s · #%s" % [str(sort.get("name", id)), id])
		_sorts.set_item_metadata(_sorts.item_count - 1, id)
	if _sorts.item_count > 0:
		_sorts.select(0)

func _actualiser_sort() -> void:
	if _sorts_resume == null or _sorts.item_count == 0 or _sorts.selected < 0:
		return
	var id := str(_sorts.get_item_metadata(_sorts.selected))
	for sort in _sorts_catalogue:
		if str(sort.get("id", "")) == id:
			_sorts_resume.text = "%s\n%s\nDégâts de base : %s · Recharge : %s · Portée : %s" % [
				str(sort.get("name", id)), str(sort.get("description", "")),
				str(sort.get("base_damage", 0)), str(sort.get("base_cooldown", 0)),
				str(sort.get("range", 0)),
			]
			return
	_sorts_resume.text = "Aucun sort sélectionné."

func _ajouter_sort() -> void:
	if _sorts.item_count == 0 or _sorts.selected < 0:
		return
	_outil.call("ajouter_sort_barre", str(_sorts.get_item_metadata(_sorts.selected)))

func _charger_cibles_effets() -> void:
	var ancien_id := 0
	var anciennes_cibles: Array = _outil.call("cibles_combat_test")
	if _cible_effet.selected >= 0 and _cible_effet.selected < anciennes_cibles.size():
		ancien_id = int(anciennes_cibles[_cible_effet.selected].get_instance_id())
	_cible_effet.clear()
	var cibles: Array = _outil.call("cibles_combat_test")
	for index in cibles.size():
		var cible: Node = cibles[index]
		var nom := str(cible.get("nom")) if cible.get("nom") != null else str(cible.name)
		_cible_effet.add_item(nom)
		_cible_effet.set_item_metadata(index, index)
		if ancien_id != 0 and cible.get_instance_id() == ancien_id:
			_cible_effet.select(index)
	if _cible_effet.item_count == 0:
		_cible_effet.add_item("Aucune cible (combat requis)")
	elif _cible_effet.selected < 0:
		_cible_effet.select(0)

func _appliquer_effets_sort() -> void:
	if _sorts.item_count == 0 or _sorts.selected < 0 \
			or _cible_effet.item_count == 0 or _cible_effet.selected < 0:
		return
	_outil.call(
		"appliquer_effets_sort_test",
		str(_sorts.get_item_metadata(_sorts.selected)),
		int(_cible_effet.get_item_metadata(_cible_effet.selected)))

func _construire_carte() -> void:
	var page := _page("Carte")
	_carte_etat = Label.new()
	_carte_etat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_carte_etat)
	_bouton(page, "Actualiser position et scène", _actualiser_carte)
	_carte_ile = ChoixDirect.new()
	page.add_child(_carte_ile)
	var scenes: Array[Dictionary] = _outil.call("scenes_carte_test")
	for index in scenes.size():
		_carte_ile.add_item(str(scenes[index].get("nom", "Carte")))
		_carte_ile.set_item_metadata(index, str(scenes[index].get("chemin", "")))
		var scene := get_tree().current_scene
		if scene != null and scene.scene_file_path == str(scenes[index].get("chemin", "")):
			_carte_ile.select(index)
	var ligne_iles := _ligne(page, "")
	_bouton(ligne_iles, "Téléporter au point de départ de l'île", _teleporter_ile)
	var case_actuelle: Vector2i = _outil.call("case_joueur_test")
	var ligne_case := _ligne(page, "Case de destination")
	_carte_x = _spin(-10000, 10000, case_actuelle.x)
	_carte_y = _spin(-10000, 10000, case_actuelle.y)
	_carte_x.tooltip_text = "Coordonnée horizontale de la grille"
	_carte_y.tooltip_text = "Coordonnée verticale de la grille"
	ligne_case.add_child(_carte_x)
	ligne_case.add_child(_carte_y)
	var ligne_actions := _ligne(page, "")
	_bouton(ligne_actions, "Tracer le chemin", _previsualiser_chemin)
	_bouton(ligne_actions, "Téléporter vers cette case", _teleporter_case)
	var aide := Label.new()
	aide.text = "Le chemin utilise la navigation réelle. La téléportation valide une case praticable et recharge la scène via son mécanisme de transition normal ; elle reste dans la session temporaire."
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(aide)
	_actualiser_carte()

func _actualiser_carte() -> void:
	_carte_etat.text = str(_outil.call("position_joueur"))

func _previsualiser_chemin() -> void:
	var resultat: Dictionary = _outil.call(
		"previsualiser_chemin_test", int(_carte_x.value), int(_carte_y.value))
	if bool(resultat.get("ok", false)):
		_carte_etat.text = "Chemin praticable : %d case(s)." % resultat.get("cases", []).size()
	else:
		_carte_etat.text = str(resultat.get("raison", "Impossible de calculer le chemin. Consulte le journal."))

func _teleporter_case() -> void:
	if bool(_outil.call("teleporter_case_test", int(_carte_x.value), int(_carte_y.value))):
		_carte_etat.text = "Téléportation en cours vers la case %d, %d." % [
			int(_carte_x.value), int(_carte_y.value)]

func _teleporter_ile() -> void:
	if _carte_ile.selected < 0:
		_carte_etat.text = "Aucune scène de carte sélectionnée."
		return
	var chemin := str(_carte_ile.get_item_metadata(_carte_ile.selected))
	if bool(_outil.call("teleporter_ile_test", chemin)):
		_carte_etat.text = "Téléportation en cours vers %s." % _carte_ile.get_item_text(_carte_ile.selected)

func _construire_combat() -> void:
	var page := _page("Combat")
	var aide := Label.new()
	aide.text = "Les combats démarrent et se terminent via CombatManager. Les ennemis doivent déjà être présents sur la carte."
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(aide)
	_ennemis = ItemList.new()
	_ennemis.select_mode = ItemList.SELECT_MULTI
	_ennemis.custom_minimum_size.y = 150
	page.add_child(_ennemis)
	var ligne := _ligne(page, "")
	_bouton(ligne, "Actualiser les ennemis", _charger_ennemis)
	_bouton(ligne, "Démarrer contre la sélection", _lancer_combat)
	_bouton(ligne, "Quitter sans victoire", _confirmer_quitter_combat)
	_bouton(ligne, "Terminer le tour du joueur", func() -> void:
		_outil.call("terminer_tour_test"))
	var scene := get_tree().current_scene
	var joueur := scene.find_child("player", true, false) if scene != null else null
	var vie_max := Personnage.vie_max
	var pa_max := int(joueur.get("pa_max")) if joueur != null else 6
	var pm_max := int(joueur.get("pm_max")) if joueur != null else 3
	var ligne_ressources := _ligne(page, "PV / PA / PM temporaires")
	_combat_pv_test = _spin(1, maxi(vie_max, 1), maxi(Personnage.vie, 1))
	_combat_pa_test = _spin(0, pa_max, int(joueur.get("_pa")) if joueur != null else 0)
	_combat_pm_test = _spin(0, pm_max, int(joueur.get("_pm")) if joueur != null else 0)
	for champ in [_combat_pv_test, _combat_pa_test, _combat_pm_test]:
		champ.custom_minimum_size.x = 95
		ligne_ressources.add_child(champ)
	_bouton(ligne_ressources, "Appliquer", _appliquer_ressources_combat)
	_bouton(ligne_ressources, "Tout remplir", _remplir_ressources_combat)
	var ligne_visu := _ligne(page, "")
	_bouton(ligne_visu, "Visualiser la portée de déplacement", func() -> void:
		_outil.call("visualiser_deplacement_test"))
	_bouton(ligne_visu, "Effacer l'aperçu", func() -> void:
		_outil.call("effacer_visualisation_test"))
	_bouton(page, "Tester la ligne de vue vers le premier ennemi sélectionné", _tester_ligne_vue)
	_combat_etat = Label.new()
	_combat_etat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_combat_etat)
	_etats_combat = Label.new()
	_etats_combat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_etats_combat)
	_charger_ennemis()
	_actualiser_combat()

func _charger_ennemis() -> void:
	_ennemis.clear()
	var liste: Array = _outil.call("ennemis_presents")
	for index in liste.size():
		var ennemi: Node = liste[index]
		_ennemis.add_item("%s · niveau %d · PV %d/%d" % [
			str(ennemi.get("nom")), int(ennemi.get("niveau_personnalise")),
			int(ennemi.get("pv")), int(ennemi.get("pv_max")),
		])
		_ennemis.set_item_metadata(index, index)
	if liste.is_empty():
		_ennemis.add_item("Aucun ennemi actif dans cette scène")

func _lancer_combat() -> void:
	var selection: Array[int] = []
	for index in _ennemis.get_selected_items():
		selection.append(int(_ennemis.get_item_metadata(index)))
	_outil.call("lancer_combat_test", selection)
	_actualiser_combat()

func _tester_ligne_vue() -> void:
	var selection := _ennemis.get_selected_items()
	if selection.is_empty():
		_combat_etat.text = "Sélectionne un ennemi dans la liste."
		return
	var libre: bool = _outil.call(
		"diagnostiquer_ligne_vue_test",
		int(_ennemis.get_item_metadata(selection[0])))
	_combat_etat.text = "Ligne de vue libre." if libre else "Ligne de vue bloquée ou test impossible."

func _appliquer_ressources_combat() -> void:
	var applique: bool = _outil.call(
		"definir_ressources_combat_test",
		int(_combat_pv_test.value), int(_combat_pa_test.value), int(_combat_pm_test.value))
	if applique:
		_actualiser_combat()

func _remplir_ressources_combat() -> void:
	_combat_pv_test.value = _combat_pv_test.max_value
	_combat_pa_test.value = _combat_pa_test.max_value
	_combat_pm_test.value = _combat_pm_test.max_value
	_appliquer_ressources_combat()

func _quitter_combat() -> void:
	_outil.call("quitter_combat_test")
	_actualiser_combat()
	_charger_cibles_effets()

func _confirmer_quitter_combat() -> void:
	var dialogue := ConfirmationDialog.new()
	dialogue.title = "Quitter le combat"
	dialogue.dialog_text = "Le combat sera interrompu sans victoire ni récompense. Continuer ?"
	dialogue.confirmed.connect(_quitter_combat)
	dialogue.visibility_changed.connect(func() -> void:
		if not dialogue.visible:
			dialogue.queue_free())
	add_child(dialogue)
	dialogue.popup_centered()

func _actualiser_combat() -> void:
	var scene := get_tree().current_scene
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	if manager == null:
		_combat_etat.text = "Aucun gestionnaire de combat dans la scène actuelle."
		return
	var actif: Node2D = manager.call("combattant_actif") as Node2D
	var joueur := scene.find_child("player", true, false)
	if joueur != null:
		_combat_pv_test.max_value = maxi(Personnage.vie_max, 1)
		_combat_pa_test.max_value = int(joueur.get("pa_max"))
		_combat_pm_test.max_value = int(joueur.get("pm_max"))
	var nom_actif := "—"
	if actif != null:
		nom_actif = Personnage.nom if actif == joueur else str(actif.get("nom"))
	var texte := "Combat actif : %s\nTour actif : %s" % [str(bool(manager.get("en_combat"))), nom_actif]
	if joueur != null and bool(manager.get("en_combat")):
		texte += "\nRessources joueur : PA %d/%d · PM %d/%d" % [
			int(joueur.get("_pa")), int(joueur.get("pa_max")),
			int(joueur.get("_pm")), int(joueur.get("pm_max")),
		]
	if bool(manager.get("en_combat")):
		for ennemi in manager.call("ennemis_actifs"):
			texte += "\n%s · niveau %d · PV %d/%d" % [
				str(ennemi.get("nom")), int(ennemi.get("niveau_personnalise")),
				int(ennemi.get("pv")), int(ennemi.get("pv_max")),
			]
	_combat_etat.text = texte
	_etats_combat.text = "États actifs : %s" % str(manager.get("_etats_actifs")) \
		if bool(manager.get("en_combat")) else "États actifs : aucun combat."
	_charger_cibles_effets()

func _construire_drops() -> void:
	var page := _page("Drops")
	var aide := Label.new()
	aide.text = "Rejoue le tirage de cet ennemi avec une graine fixe. Aucun objet, XP ou Berry n'est accordé."
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(aide)
	_drop_ennemis = ChoixDirect.new()
	page.add_child(_drop_ennemis)
	var ligne := _ligne(page, "Graine aléatoire")
	_drop_graine = _spin(0, 2147483647, 12345)
	ligne.add_child(_drop_graine)
	_bouton(ligne, "Simuler", _simuler_drop)
	_bouton(page, "Actualiser les ennemis", _charger_drop_ennemis)
	_drop_resultat = Label.new()
	_drop_resultat.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_drop_resultat)
	_charger_drop_ennemis()

func _charger_drop_ennemis() -> void:
	_drop_ennemis.clear()
	var ennemis: Array = _outil.call("ennemis_presents")
	for index in ennemis.size():
		var ennemi: Node = ennemis[index]
		_drop_ennemis.add_item("%s · niveau %d" % [
			str(ennemi.get("nom")), int(ennemi.get("niveau_personnalise")),
		])
		_drop_ennemis.set_item_metadata(index, index)
	if ennemis.is_empty():
		_drop_ennemis.add_item("Aucun ennemi actif dans cette scène")
	else:
		_drop_ennemis.select(0)

func _simuler_drop() -> void:
	if _drop_ennemis.selected < 0:
		return
	var resultat: Dictionary = _outil.call(
		"simuler_drop_test", int(_drop_ennemis.get_item_metadata(_drop_ennemis.selected)),
		int(_drop_graine.value))
	if resultat.is_empty():
		_drop_resultat.text = "Simulation impossible. Consulte le journal."
		return
	var lignes: Array[String] = [
		"%s · niveau %s · rang %s · graine %s" % [
			str(resultat.get("ennemi", "")), str(resultat.get("niveau", "")),
			str(resultat.get("rang", "")), str(resultat.get("graine", "")),
		],
	]
	var objets: Array = resultat.get("objets", [])
	if objets.is_empty():
		lignes.append("Aucun drop obtenu.")
	for objet in objets:
		var details := "%s x%d · #%s" % [
			str(objet.get("nom", "Objet inconnu")), int(objet.get("quantite", 0)),
			str(objet.get("id", "")),
		]
		if str(objet.get("type", "")) == "drop_mob":
			details += " · chance %.1f%%" % (float(objet.get("probabilite", 0.0)) * 100.0)
		else:
			details += " · équipement selon rareté/rang"
		lignes.append(details)
	_drop_resultat.text = "\n".join(lignes)

func _construire_journal() -> void:
	var page := _page("Journal")
	_journal_recherche = LineEdit.new()
	_journal_recherche.placeholder_text = "Filtrer les actions du journal"
	page.add_child(_journal_recherche)
	_journal_vue = TextEdit.new()
	_journal_vue.editable = false
	_journal_vue.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(_journal_vue)
	var ligne := _ligne(page, "")
	_bouton(ligne, "Exporter le journal de test", func() -> void: _outil.call("exporter_journal"))
	var reinitialiser := _bouton(ligne, "Annuler la session et restaurer le profil", _confirmer_reinitialisation)
	reinitialiser.tooltip_text = "Restaure la copie initiale et recharge la scène."
	_journal_recherche.text_changed.connect(_actualiser_journal)

func _confirmer_reinitialisation() -> void:
	var dialogue := ConfirmationDialog.new()
	dialogue.title = "Restaurer le profil"
	dialogue.dialog_text = "Toutes les modifications temporaires seront annulées. Le profil normal ne sera pas modifié. Continuer ?"
	dialogue.confirmed.connect(func() -> void: _outil.call("terminer_session"))
	dialogue.visibility_changed.connect(func() -> void:
		if not dialogue.visible:
			dialogue.queue_free())
	add_child(dialogue)
	dialogue.popup_centered()

func _actualiser_journal() -> void:
	if _journal_vue == null:
		return
	var lignes: Array = _outil.call("journal")
	var terme := _journal_recherche.text.strip_edges().to_lower() if _journal_recherche != null else ""
	var visibles: Array[String] = []
	for ligne in lignes:
		var texte := str(ligne)
		if terme == "" or texte.to_lower().contains(terme):
			visibles.append(texte)
	_journal_vue.text = "\n".join(visibles)
	_journal_vue.scroll_vertical = _journal_vue.get_line_count()

func _sur_session_modifiee(active: bool) -> void:
	if _etat == null:
		return
	_etat.text = "SANDBOX ACTIF · les modifications seront restaurées à la fermeture de session." \
		if active else "Aucune session temporaire active."

func _notification(what: int) -> void:
	if what != NOTIFICATION_VISIBILITY_CHANGED:
		return
	set_process(visible)
	if not is_node_ready() or _etat == null or _outil == null:
		return
	if visible:
		_selectionner_identite(_race_test, Personnage.race_id)
		_selectionner_identite(_classe_test, Personnage.classe_id)
	if not bool(_outil.get("session_active")):
		_etat.text = "Profil isolé automatiquement avant la première commande." \
			if Personnage.perso_cree else "Crée un personnage pour démarrer une session de test."
