extends CanvasLayer

signal journal_modifie
signal session_modifiee(active: bool)

const DOSSIER_SESSION := "user://developer_session"
const FICHIER_BASE_PERSO := DOSSIER_SESSION + "/base_perso.cfg"
const FICHIER_BASE_INVENTAIRE := DOSSIER_SESSION + "/base_inventaire.cfg"
const FICHIER_BASE_CONNUS := DOSSIER_SESSION + "/base_connus.cfg"
const FICHIER_BASE_QUETES := DOSSIER_SESSION + "/base_quetes.cfg"
const FICHIER_TEST_PERSO := DOSSIER_SESSION + "/test_perso.cfg"
const FICHIER_TEST_INVENTAIRE := DOSSIER_SESSION + "/test_inventaire.cfg"
const FICHIER_TEST_CONNUS := DOSSIER_SESSION + "/test_connus.cfg"
const FICHIER_TEST_QUETES := DOSSIER_SESSION + "/test_quetes.cfg"
const FENETRE_DEV := preload("res://scripts/ui/developer_panel.gd")

var session_active := false
var _progression_metiers_test: Dictionary = {}
var _journal: Array[String] = []
var _bouton: Button
var _panneau: Control

# Le panneau est ouvert aux builds debug et, en ligne, aux comptes
# dont le serveur a confirmé le rôle administrateur.
func _peut_ouvrir() -> bool:
	return OS.is_debug_build() or Personnage.est_admin

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_creer_interface()
	Reseau.authentification_resultat.connect(func(_ok: bool, _message: String) -> void:
		if _bouton != null:
			_bouton.visible = _peut_ouvrir())

func _input(event: InputEvent) -> void:
	if not _peut_ouvrir() or not (event is InputEventKey):
		return
	if event.pressed and not event.echo and event.keycode == KEY_F6:
		basculer_panneau()
		get_viewport().set_input_as_handled()

func _creer_interface() -> void:
	_bouton = Button.new()
	_bouton.name = "BoutonDeveloperTools"
	_bouton.text = "DEV · F6"
	_bouton.tooltip_text = "Ouvrir ou fermer les outils développeur (F6)"
	_bouton.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_bouton.position = Vector2(-150, 12)
	_bouton.size = Vector2(138, 42)
	_bouton.visible = _peut_ouvrir()
	_bouton.pressed.connect(basculer_panneau)
	add_child(_bouton)
	session_modifiee.connect(func(active: bool) -> void:
		_bouton.text = "DEV TEST · F6" if active else "DEV · F6")
	_panneau = FENETRE_DEV.new() as Control
	_panneau.visible = false
	add_child(_panneau)

func basculer_panneau() -> void:
	if not _peut_ouvrir() or _panneau == null:
		return
	if _panneau.visible:
		_panneau.hide()
		return
	if Personnage.en_ligne and not Personnage.est_admin:
		_journaliser("Refus : les outils développeur sont réservés aux comptes administrateur en multijoueur.")
		_panneau.show()
		return
	_panneau.show()
	if not session_active:
		commencer_session()

func _autorise() -> bool:
	if not _peut_ouvrir():
		_journaliser("Refus : commande réservée aux builds debug ou aux comptes administrateur.")
		return false
	if Personnage.en_ligne and not Personnage.est_admin:
		_journaliser("Refus : les commandes développeur sont réservées aux comptes administrateur en multijoueur.")
		return false
	if not session_active:
		_journaliser("Refus : aucune session temporaire active.")
		return false
	return true

func commencer_session() -> bool:
	if not _peut_ouvrir():
		return false
	if Personnage.en_ligne and not Personnage.est_admin:
		_journaliser("Impossible d'isoler une session multijoueur sans rôle administrateur.")
		return false
	if session_active:
		return true
	if not Personnage.perso_cree:
		_journaliser("Crée un personnage avant de lancer une session de test.")
		return false
	var dossier := ProjectSettings.globalize_path(DOSSIER_SESSION)
	if not DirAccess.dir_exists_absolute(dossier):
		var erreur := DirAccess.make_dir_recursive_absolute(dossier)
		if erreur != OK:
			_journaliser("Échec de création du profil temporaire : %s" % error_string(erreur))
			return false
	_nettoyer_fichiers_session()
	var perso_normal: String = Personnage.chemin_perso_actif
	var inventaire_normal: String = Inventaire.chemin_sauvegarde_actif
	var connus_normal: String = Inventaire.chemin_connus_actif
	var quetes_normal: String = QuestManager.chemin_quetes_actif
	var personnage_cree_avant: bool = Personnage.perso_cree
	Personnage.chemin_perso_actif = FICHIER_BASE_PERSO
	Inventaire.chemin_sauvegarde_actif = FICHIER_BASE_INVENTAIRE
	Inventaire.chemin_connus_actif = FICHIER_BASE_CONNUS
	QuestManager.chemin_quetes_actif = FICHIER_BASE_QUETES
	Personnage._ecrire_fichier_perso()
	var erreur_inventaire := Inventaire._sauver_objets()
	Inventaire._sauver_connus()
	QuestManager.sauvegarder_quetes()
	if not Personnage.perso_cree or erreur_inventaire != OK \
			or not _fichiers_existent([
				FICHIER_BASE_PERSO, FICHIER_BASE_INVENTAIRE, FICHIER_BASE_CONNUS, FICHIER_BASE_QUETES]):
		_restaurer_chemins(perso_normal, inventaire_normal, connus_normal, quetes_normal)
		Personnage.perso_cree = personnage_cree_avant
		_nettoyer_fichiers_session()
		_journaliser("Impossible de créer le profil temporaire. Aucune commande exécutée.")
		return false
	Personnage.chemin_perso_actif = FICHIER_TEST_PERSO
	Inventaire.chemin_sauvegarde_actif = FICHIER_TEST_INVENTAIRE
	Inventaire.chemin_connus_actif = FICHIER_TEST_CONNUS
	QuestManager.chemin_quetes_actif = FICHIER_TEST_QUETES
	Personnage._ecrire_fichier_perso()
	erreur_inventaire = Inventaire._sauver_objets()
	Inventaire._sauver_connus()
	QuestManager.sauvegarder_quetes()
	if not Personnage.perso_cree or erreur_inventaire != OK \
			or not _fichiers_existent([
				FICHIER_TEST_PERSO, FICHIER_TEST_INVENTAIRE, FICHIER_TEST_CONNUS, FICHIER_TEST_QUETES]):
		if not _charger_profil_base():
			_restaurer_chemins(
				FICHIER_TEST_PERSO, FICHIER_TEST_INVENTAIRE, FICHIER_TEST_CONNUS, FICHIER_TEST_QUETES)
			_journaliser("Restauration impossible ; la session reste isolée pour protéger le profil normal.")
			return false
		_nettoyer_fichiers_session()
		_journaliser("Échec d'initialisation du profil de test. Le profil normal a été conservé.")
		return false
	_progression_metiers_test.clear()
	session_active = true
	_journaliser("Session temporaire démarrée. Les sauvegardes normales restent isolées.")
	session_modifiee.emit(true)
	return true

func terminer_session() -> bool:
	if not _autorise():
		return false
	var scene := get_tree().current_scene
	var combat: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	if combat != null and bool(combat.get("en_combat")):
		combat.call("terminer_combat", false, true)
	if not _charger_profil_base():
		_restaurer_chemins(
			FICHIER_TEST_PERSO, FICHIER_TEST_INVENTAIRE, FICHIER_TEST_CONNUS, FICHIER_TEST_QUETES)
		_journaliser("Impossible de lire la copie initiale ; la session reste isolée pour protéger le profil normal.")
		return false
	_progression_metiers_test.clear()
	session_active = false
	if _panneau != null:
		_panneau.hide()
	_journaliser("Session annulée : personnage, inventaire et quêtes restaurés.")
	session_modifiee.emit(false)
	_nettoyer_fichiers_session()
	if scene != null and scene.scene_file_path != "":
		get_tree().call_deferred("reload_current_scene")
	return true

func _charger_profil_base() -> bool:
	if not _fichiers_existent([
		FICHIER_BASE_PERSO, FICHIER_BASE_INVENTAIRE, FICHIER_BASE_CONNUS, FICHIER_BASE_QUETES]):
		return false
	Inventaire.chemin_sauvegarde_actif = FICHIER_BASE_INVENTAIRE
	Inventaire.chemin_connus_actif = FICHIER_BASE_CONNUS
	Inventaire.objets.clear()
	Inventaire._cales_navire.clear()
	Inventaire.items_connus.clear()
	if not Inventaire._charger_objets():
		_journaliser("Lecture du profil temporaire d'inventaire impossible.")
		return false
	Inventaire._charger_connus()
	Inventaire.inventaire_modifie.emit()
	Personnage.chemin_perso_actif = FICHIER_BASE_PERSO
	Personnage.charger_perso()
	Personnage.caracteristiques_modifiees.emit()
	QuestManager.chemin_quetes_actif = FICHIER_BASE_QUETES
	QuestManager.quetes_actives.clear()
	QuestManager.quetes_terminees.clear()
	QuestManager.charger_quetes()
	Personnage.chemin_perso_actif = Personnage.CHEMIN_PERSO
	Inventaire.chemin_sauvegarde_actif = Inventaire.CHEMIN_SAUVEGARDE
	Inventaire.chemin_connus_actif = Inventaire.CHEMIN_CONNUS
	QuestManager.chemin_quetes_actif = QuestManager.CHEMIN_QUETES
	return true

func _fichiers_existent(chemins: Array[String]) -> bool:
	for chemin in chemins:
		if not FileAccess.file_exists(chemin):
			_journaliser("Fichier de session manquant : %s." % chemin)
			return false
	return true

func _restaurer_chemins(perso: String, inventaire: String, connus: String, quetes: String) -> void:
	Personnage.chemin_perso_actif = perso
	Inventaire.chemin_sauvegarde_actif = inventaire
	Inventaire.chemin_connus_actif = connus
	QuestManager.chemin_quetes_actif = quetes

func _nettoyer_fichiers_session() -> void:
	for chemin in [
		FICHIER_BASE_PERSO, FICHIER_BASE_INVENTAIRE, FICHIER_BASE_INVENTAIRE + ".tmp",
		FICHIER_BASE_CONNUS, FICHIER_BASE_QUETES, FICHIER_TEST_PERSO,
		FICHIER_TEST_INVENTAIRE, FICHIER_TEST_INVENTAIRE + ".tmp",
		FICHIER_TEST_CONNUS, FICHIER_TEST_QUETES,
	]:
		var chemin_absolu := ProjectSettings.globalize_path(chemin)
		if FileAccess.file_exists(chemin):
			var erreur := DirAccess.remove_absolute(chemin_absolu)
			if erreur != OK:
				push_warning("Impossible de supprimer un fichier de session temporaire : %s" % chemin)

func _journaliser(message: String) -> void:
	var horodatage := Time.get_time_string_from_system()
	_journal.append("[%s] %s" % [horodatage, message])
	if _journal.size() > 500:
		_journal.pop_front()
	journal_modifie.emit()

func journal() -> Array[String]:
	return _journal.duplicate()

func exporter_journal() -> bool:
	if not _peut_ouvrir():
		return false
	var fichier := FileAccess.open(DOSSIER_SESSION + "/journal.txt", FileAccess.WRITE)
	if fichier == null:
		_journaliser("Échec d'écriture du journal : %s" % error_string(FileAccess.get_open_error()))
		return false
	fichier.store_string("\n".join(_journal))
	_journaliser("Journal exporté dans user://developer_session/journal.txt.")
	return true

func _commande(message: String) -> void:
	_journaliser(message)

func ajouter_xp(montant: int) -> bool:
	if not _autorise():
		return false
	if montant <= 0 or montant > 1000000000:
		_journaliser("XP refusée : le montant doit être compris entre 1 et 1 000 000 000.")
		return false
	var gagne := Personnage.xp_effectif(montant)
	Personnage.gagner_xp(montant)
	_commande("XP de test : %d créditée." % gagne)
	return true

func monter_niveau(cible: int) -> bool:
	if not _autorise():
		return false
	if cible < 1 or cible > 9999:
		_journaliser("Niveau refusé : choisis une valeur entre 1 et 9 999.")
		return false
	if not Personnage.definir_niveau_test(cible):
		_journaliser("Échec du changement de niveau. Vérifie le profil de test.")
		return false
	_commande("Niveau de test réglé à %d ; XP, PV et points recalculés." % Personnage.niveau)
	return Personnage.niveau == cible

func _combat_en_cours() -> bool:
	var scene := get_tree().current_scene
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	return manager != null and bool(manager.get("en_combat"))

func changer_race_test(id_race: String) -> bool:
	if not _autorise():
		return false
	if not Personnage.races.has(id_race):
		_journaliser("Race refusée : elle ne figure pas dans les races jouables.")
		return false
	if _combat_en_cours():
		_journaliser("Changement de race refusé pendant un combat.")
		return false
	if Personnage.race_id == id_race:
		return true
	var ancienne_race := Personnage.nom_race()
	Personnage.changer_race_sans_apparence(id_race)
	_commande("Race de test : %s → %s. Apparence ajustée au catalogue." % [
		ancienne_race, Personnage.nom_race()])
	return true

func changer_classe_test(id_classe: String) -> bool:
	if not _autorise():
		return false
	if not Personnage.classes.has(id_classe):
		_journaliser("Classe refusée : identifiant absent des classes actives du jeu.")
		return false
	if _combat_en_cours():
		_journaliser("Changement de classe refusé pendant un combat.")
		return false
	if Personnage.classe_id == id_classe:
		_journaliser("Classe inchangée : %s est déjà sélectionnée." % Personnage.nom_classe())
		return true
	var ancienne_classe := Personnage.nom_classe()
	Personnage.classe_id = id_classe
	var metier_modifie := _actualiser_metier_test()
	Personnage._filtrer_barre_sorts()
	var sorts_ajoutes := 0
	for id_sort in Personnage.sorts_de_classe():
		if Personnage.remplir_emplacement_sort_libre(Personnage.barre_sorts, id_sort):
			sorts_ajoutes += 1
	Personnage.recalculer_stats(false)
	if metier_modifie:
		Personnage.metiers_modifies.emit()
	Personnage.barre_sorts_modifiee.emit()
	var metier: Dictionary = Personnage.professions().get(Personnage.metier_perso(), {})
	_commande("Classe de test : %s → %s. Métier : %s. Sorts ajoutés : %d." % [
		ancienne_classe, Personnage.nom_classe(), str(metier.get("nom", "aucun")), sorts_ajoutes])
	return true

func _actualiser_metier_test() -> bool:
	var id_metier := Personnage.metier_pour_classe(Personnage.classe_id)
	var ancien_id := Personnage.metier_perso()
	if id_metier.is_empty() or id_metier == ancien_id:
		return false
	if not ancien_id.is_empty():
		_progression_metiers_test[ancien_id] = Personnage.metiers[ancien_id]
	var progression: Dictionary = _progression_metiers_test.get(id_metier, {"niveau": 1, "xp": 0})
	Personnage.metiers = {id_metier: progression}
	return true

func soigner_completement() -> bool:
	if not _autorise():
		return false
	Personnage.soigner(Personnage.vie_max)
	_commande("PV restaurés au maximum.")
	return true

func ajouter_berry(montant: int) -> bool:
	if not _autorise():
		return false
	if montant <= 0 or Personnage.berry < 0 \
			or montant > 2147483647 - Personnage.berry:
		_journaliser("Berry refusés : montant invalide ou supérieur à la capacité de stockage.")
		return false
	Personnage.ajouter_berry(montant)
	_commande("%d Berry temporaires ajoutés." % montant)
	return true

func ajouter_point_statistique(cle: String) -> bool:
	if not _autorise():
		return false
	if not Personnage.caracteristiques.has(cle) or not Personnage.depenser_point(cle):
		_journaliser("Point refusé : statistique inconnue ou aucun point disponible.")
		return false
	_commande("1 point temporaire attribué à %s." % cle)
	return true

func ajouter_sort_barre(id: String) -> bool:
	if not _autorise():
		return false
	if not Personnage.ajouter_sort_barre(id):
		_journaliser("Sort refusé : non débloqué, déjà équipé ou barre pleine.")
		return false
	_commande("Sort %s ajouté à la barre via le système normal." % id)
	return true

func appliquer_effets_sort_test(id: String, index_cible: int) -> bool:
	if not _autorise():
		return false
	var scene := get_tree().current_scene
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	if manager == null or not bool(manager.get("en_combat")) or not id.is_valid_int() \
			or not Personnage.sorts_disponibles().has(id) or not BaseDonnees.disponible:
		_journaliser("Effet refusé : aucun combat actif ou identifiant de sort invalide.")
		return false
	var cibles := cibles_combat_test()
	if index_cible < 0 or index_cible >= cibles.size():
		_journaliser("Effet refusé : cible invalide ou absente du combat.")
		return false
	var effets: Array = []
	for effet in BaseDonnees.lire(
			"SELECT status_effect_id, chance, duration, value FROM skill_status_effects WHERE skill_id = %d;"
			% int(id)):
		effets.append({
			"id": int(effet.get("status_effect_id", 0)),
			"chance": float(effet.get("chance", 1.0)),
			"duree": int(effet.get("duration", 1)),
			"valeur": float(effet.get("value", 0.0)),
		})
	if effets.is_empty():
		_journaliser("Sort refusé : aucun effet d'état associé dans la base.")
		return false
	var appliques: Array = manager.call(
		"appliquer_effets_sort", cibles[index_cible], {"effets": effets})
	_commande("%d effet(s) appliqué(s) par les règles normales du combat." % appliques.size())
	return true

func cibles_combat_test() -> Array[Node]:
	var resultat: Array[Node] = []
	var scene := get_tree().current_scene
	if scene == null:
		return resultat
	var manager: Node = scene.get_node_or_null("CombatManager")
	if manager == null or not bool(manager.get("en_combat")):
		return resultat
	var joueur := scene.find_child("player", true, false)
	if joueur != null:
		resultat.append(joueur)
	for ennemi in manager.call("ennemis_actifs"):
		resultat.append(ennemi)
	return resultat

func equiper_meilleurs_objets() -> bool:
	if not _autorise():
		return false
	var equipes := Personnage.equiper_les_meilleurs()
	_commande("%d équipement(s) posé(s) via le système normal." % equipes)
	return true

func modifier_objet(id: String, quantite: int, ajouter: bool) -> bool:
	if not _autorise():
		return false
	if not BaseDonnees.disponible or not id.is_valid_int() or quantite <= 0 or quantite > 1000000:
		_journaliser("Objet refusé : identifiant ou quantité invalide.")
		return false
	var id_numerique := int(id)
	if id_numerique <= 0:
		_journaliser("Objet refusé : identifiant invalide.")
		return false
	id = str(id_numerique)
	var ligne := BaseDonnees.lire(
		"SELECT id FROM items WHERE id = %d AND is_active = 1 LIMIT 1;" % id_numerique)
	if ligne.is_empty():
		_journaliser("Objet refusé : aucun objet actif avec l'identifiant %s." % id)
		return false
	if ajouter:
		if int(Inventaire.objets.get(id, 0)) > 2147483647 - quantite:
			_journaliser("Ajout refusé : la quantité dépasserait la capacité de stockage.")
			return false
		Inventaire.ajouter_objet(id, quantite)
	else:
		if int(Inventaire.objets.get(id, 0)) < quantite:
			_journaliser("Retrait refusé : quantité insuffisante dans l'inventaire.")
			return false
		Inventaire.retirer_objet(id, quantite)
	_commande("%s x%d : %s." % ["Ajout" if ajouter else "Retrait", quantite, Inventaire.nom_objet(id)])
	return true

func traiter_quete(id: String, action: String) -> bool:
	if not _autorise():
		return false
	if not QuestManager.quetes.has(id) or action not in ["accepter", "terminer", "abandonner"]:
		_journaliser("Quête refusée : quête ou action inconnue.")
		return false
	if action == "accepter" and (QuestManager.quetes_terminees.has(id) or QuestManager.quetes_actives.has(id)):
		_journaliser("Quête refusée : elle est déjà terminée ou en cours.")
		return false
	if action == "abandonner" and not QuestManager.quetes_actives.has(id):
		_journaliser("Quête refusée : elle n'est pas en cours.")
		return false
	match action:
		"accepter":
			QuestManager.accepter_quete(id)
		"terminer":
			if QuestManager.quetes_terminees.has(id):
				_journaliser("Quête refusée : elle est déjà terminée.")
				return false
			if not QuestManager.quetes_actives.has(id):
				QuestManager.accepter_quete(id)
			QuestManager.terminer_quete(id)
		"abandonner":
			QuestManager.abandonner_quete(id)
	_commande("Action développeur « %s » appliquée à la quête %s." % [action, id])
	return true

func ennemis_presents() -> Array[Node]:
	var resultat: Array[Node] = []
	for entite in get_tree().get_nodes_in_group("entites_minicarte"):
		if entite != null and is_instance_valid(entite) and entite.has_method("durcir") \
				and int(entite.get("pv")) > 0:
			resultat.append(entite)
	return resultat

func lancer_combat_test(indices_ennemis: Array) -> bool:
	if not _autorise():
		return false
	var scene := get_tree().current_scene
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	var ennemis := ennemis_presents()
	if manager == null or bool(manager.get("en_combat")):
		_journaliser("Combat refusé : gestionnaire absent ou combat déjà en cours.")
		return false
	var groupe: Array[Node] = []
	for valeur in indices_ennemis:
		var index_ennemi := int(valeur)
		if index_ennemi < 0 or index_ennemi >= ennemis.size():
			_journaliser("Combat refusé : sélection d'ennemi invalide.")
			return false
		var ennemi: Node = ennemis[index_ennemi]
		if not groupe.has(ennemi):
			groupe.append(ennemi)
	if groupe.is_empty():
		_journaliser("Combat refusé : sélectionne au moins un ennemi.")
		return false
	manager.call("lancer_combat", groupe)
	var noms: PackedStringArray = []
	for ennemi in groupe:
		noms.append(str(ennemi.get("nom")))
	_commande("Combat de test lancé contre %s via le système normal." % ", ".join(noms))
	return true

func quitter_combat_test() -> bool:
	if not _autorise():
		return false
	var scene := get_tree().current_scene
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	if manager == null or not bool(manager.get("en_combat")):
		_journaliser("Aucun combat actif à quitter.")
		return false
	manager.call("terminer_combat", false, true)
	_commande("Combat de test quitté sans victoire ni récompense.")
	return true

func terminer_tour_test() -> bool:
	if not _autorise():
		return false
	var scene := get_tree().current_scene
	var joueur := scene.find_child("player", true, false) if scene != null else null
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	if joueur == null or manager == null or not bool(manager.get("en_combat")):
		_journaliser("Fin de tour refusée : aucun combat actif.")
		return false
	if bool(manager.get("en_placement")) or not bool(joueur.get("_tour_joueur")):
		_journaliser("Fin de tour refusée : ce n'est pas le tour actif du joueur.")
		return false
	manager.call("demander_fin_tour")
	_commande("Fin du tour demandée via le contrôle normal du combat.")
	return true

func definir_ressources_combat_test(pv: int, pa: int, pm: int) -> bool:
	if not _autorise():
		return false
	var scene := get_tree().current_scene
	var joueur := scene.find_child("player", true, false) if scene != null else null
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	if joueur == null or manager == null or not bool(manager.get("en_combat")) \
			or bool(manager.get("en_placement")):
		_journaliser("Réglage refusé : le combat doit être dans le déroulement des tours.")
		return false
	var pv_max := Personnage.vie_max
	var pa_max := int(joueur.get("pa_max"))
	var pm_max := int(joueur.get("pm_max"))
	if pv < 1 or pv > pv_max or pa < 0 or pa > pa_max or pm < 0 or pm > pm_max:
		_journaliser("Réglage refusé : PV/PA/PM doivent rester dans leurs limites actuelles.")
		return false
	Personnage.vie = pv
	joueur.set("_pa", pa)
	joueur.set("_pm", pm)
	manager.call("mettre_a_jour_stats", Personnage.vie, pv_max, pa, pa_max, pm, pm_max)
	joueur.call("_afficher_cases")
	_commande("Ressources temporaires réglées : PV %d/%d · PA %d/%d · PM %d/%d." % [
		pv, pv_max, pa, pa_max, pm, pm_max])
	return true

func case_joueur_test() -> Vector2i:
	var scene := get_tree().current_scene
	var joueur := scene.find_child("player", true, false) if scene != null else null
	var sol := scene.find_child("ground", true, false) as TileMapLayer if scene != null else null
	if joueur == null or sol == null:
		return Vector2i.ZERO
	return sol.local_to_map(sol.to_local((joueur as Node2D).global_position))

func scenes_carte_test() -> Array[Dictionary]:
	var resultat: Array[Dictionary] = []
	var dossier := DirAccess.open("res://scenes")
	if dossier == null:
		_journaliser("Impossible de lire les scènes du projet.")
		return resultat
	for fichier in dossier.get_files():
		if not fichier.ends_with(".tscn"):
			continue
		if fichier.get_basename() in ["map", "zone_exploration"]:
			continue
		var chemin := "res://scenes/" + fichier
		var contenu := FileAccess.get_file_as_string(chemin)
		if not contenu.contains("res://scripts/map.gd") \
				and not contenu.contains("res://scenes/zone_exploration.tscn"):
			continue
		resultat.append({
			"chemin": chemin,
			"nom": fichier.get_basename().replace("_", " ").capitalize(),
		})
	resultat.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("nom", "")) < str(b.get("nom", "")))
	return resultat

func teleporter_ile_test(chemin: String) -> bool:
	if not _autorise():
		return false
	var scene_cible_valide := false
	for entree in scenes_carte_test():
		if str(entree.get("chemin", "")) == chemin:
			scene_cible_valide = true
			break
	if not scene_cible_valide:
		_journaliser("Téléportation refusée : scène de carte inconnue.")
		return false
	var scene := get_tree().current_scene
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	if scene == null or not scene.has_method("rejoindre_zone") or manager == null:
		_journaliser("Téléportation refusée : la scène actuelle ne gère pas les transitions.")
		return false
	if get_tree().paused or bool(manager.get("en_combat")):
		_journaliser("Téléportation refusée pendant une pause ou un combat.")
		return false
	scene.call("rejoindre_zone", chemin, StringName(), Vector2.INF)
	_commande("Téléportation temporaire vers %s via son point de départ normal." % chemin.get_file())
	return true

func previsualiser_chemin_test(x: int, y: int) -> Dictionary:
	if not _autorise():
		return {}
	var scene := get_tree().current_scene
	var joueur := scene.find_child("player", true, false) if scene != null else null
	var sol := scene.find_child("ground", true, false) as TileMapLayer if scene != null else null
	var overlay := scene.find_child("Overlay", true, false) if scene != null else null
	if joueur == null or sol == null or overlay == null:
		return _echec_chemin_test("La scène doit contenir un joueur, une grille et un Overlay.")
	var resultat: Dictionary = joueur.call("chemin_exploration_vers_case", Vector2i(x, y))
	if not bool(resultat.get("ok", false)):
		return _echec_chemin_test(str(resultat.get("raison", "Destination inaccessible.")))
	var cases: Array[Vector2i] = resultat.get("cases", [])
	overlay.call("definir_sol", sol)
	overlay.call("afficher", cases)
	_commande("Chemin praticable affiché : %d case(s), destination %d, %d." % [cases.size(), x, y])
	return resultat

func teleporter_case_test(x: int, y: int) -> bool:
	if not _autorise():
		return false
	var scene := get_tree().current_scene
	var joueur := scene.find_child("player", true, false) if scene != null else null
	var sol := scene.find_child("ground", true, false) as TileMapLayer if scene != null else null
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	if joueur == null or sol == null or manager == null or not scene.has_method("rejoindre_zone"):
		_journaliser("Téléportation refusée : cette scène ne prend pas en charge les transitions sûres.")
		return false
	if get_tree().paused or bool(manager.get("en_combat")):
		_journaliser("Téléportation refusée pendant une pause ou un combat.")
		return false
	var resultat: Dictionary = joueur.call("chemin_exploration_vers_case", Vector2i(x, y))
	if not bool(resultat.get("ok", false)):
		_journaliser("Téléportation refusée : %s" % str(resultat.get("raison", "destination inaccessible.")))
		return false
	var destination_globale := sol.to_global(sol.map_to_local(Vector2i(x, y)))
	var destination: Vector2 = scene.to_local(destination_globale) \
		if scene is Node2D else destination_globale
	scene.call("rejoindre_zone", scene.scene_file_path, StringName(), destination)
	_commande("Téléportation temporaire vers la case %d, %d via la transition normale." % [x, y])
	return true

func _echec_chemin_test(raison: String) -> Dictionary:
	_journaliser("Chemin refusé : " + raison)
	return {"ok": false, "raison": raison}

func visualiser_deplacement_test() -> bool:
	if not _autorise():
		return false
	var scene := get_tree().current_scene
	var joueur := scene.find_child("player", true, false) if scene != null else null
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	var overlay := scene.find_child("Overlay", true, false) if scene != null else null
	if joueur == null or manager == null or overlay == null or not bool(manager.get("en_combat")):
		_journaliser("Portée refusée : joueur, Overlay ou combat actif introuvable.")
		return false
	var distances: Dictionary = joueur.call("_calculer_portee")
	var cases: Array[Vector2i] = []
	var case_joueur: Vector2i = joueur.call("ma_case")
	for case: Vector2i in distances.keys():
		if case != case_joueur:
			cases.append(case)
	overlay.call("afficher", cases)
	_commande("%d case(s) de déplacement affichée(s) sur la grille réelle." % cases.size())
	return true

func diagnostiquer_ligne_vue_test(index_ennemi: int) -> bool:
	if not _autorise():
		return false
	var scene := get_tree().current_scene
	var joueur := scene.find_child("player", true, false) if scene != null else null
	var manager: Node = scene.get_node_or_null("CombatManager") if scene != null else null
	var overlay := scene.find_child("Overlay", true, false) if scene != null else null
	var sol: TileMapLayer = manager.call("sol_combat") as TileMapLayer if manager != null else null
	var ennemis := ennemis_presents()
	if joueur == null or manager == null or overlay == null or sol == null \
			or not bool(manager.get("en_combat")) or index_ennemi < 0 or index_ennemi >= ennemis.size():
		_journaliser("Ligne de vue refusée : combat, cible ou grille invalide.")
		return false
	var cible: Node = ennemis[index_ennemi]
	if not manager.call("ennemis_actifs").has(cible):
		_journaliser("Ligne de vue refusée : l'ennemi sélectionné n'est pas engagé.")
		return false
	var depart: Vector2i = joueur.call("ma_case")
	var arrivee := sol.local_to_map(sol.to_local((cible as Node2D).global_position))
	var cases := _cases_ligne(depart, arrivee)
	var libre := bool(manager.call("ligne_de_vue_libre", depart, arrivee))
	overlay.call("afficher_sort", cases)
	_commande("Ligne de vue %s vers %s : %s." % [
		str(depart), str(arrivee), "libre" if libre else "bloquée"])
	return libre

func effacer_visualisation_test() -> void:
	if not _autorise():
		return
	var scene := get_tree().current_scene
	var overlay := scene.find_child("Overlay", true, false) if scene != null else null
	if overlay != null:
		overlay.call("effacer")
		_commande("Visualisation de grille effacée.")

func _cases_ligne(depart: Vector2i, arrivee: Vector2i) -> Array[Vector2i]:
	var resultat: Array[Vector2i] = []
	var x := depart.x
	var y := depart.y
	var dx := absi(arrivee.x - x)
	var dy := absi(arrivee.y - y)
	var sx := 1 if x < arrivee.x else -1
	var sy := 1 if y < arrivee.y else -1
	var erreur := dx - dy
	resultat.append(depart)
	while x != arrivee.x or y != arrivee.y:
		var double_erreur := 2 * erreur
		if double_erreur > -dy:
			erreur -= dy
			x += sx
		if double_erreur < dx:
			erreur += dx
			y += sy
		resultat.append(Vector2i(x, y))
	return resultat

func simuler_drop_test(index_ennemi: int, graine: int) -> Dictionary:
	if not _autorise():
		return {}
	if graine < 0 or graine > 2147483647:
		_journaliser("Tirage refusé : la graine doit être comprise entre 0 et 2 147 483 647.")
		return {}
	var ennemis := ennemis_presents()
	if index_ennemi < 0 or index_ennemi >= ennemis.size():
		_journaliser("Tirage refusé : sélection d'ennemi invalide.")
		return {}
	var ennemi: Node = ennemis[index_ennemi]
	if not ennemi.has_method("simuler_tirage_butin_test"):
		_journaliser("Tirage refusé : cet ennemi ne fournit pas de simulation.")
		return {}
	var resultat: Dictionary = ennemi.call("simuler_tirage_butin_test", graine)
	if resultat.is_empty():
		_journaliser("Le calcul du drop a échoué ; aucune récompense n'a été appliquée.")
		return {}
	var objets: Array = resultat.get("objets", [])
	_commande("Tirage simulé (graine %d) pour %s : %d objet(s), aucun inventaire modifié." % [
		graine, str(resultat.get("ennemi", ennemi.get("nom"))), objets.size()])
	return resultat

func position_joueur() -> String:
	var scene := get_tree().current_scene
	var joueur := scene.find_child("player", true, false) if scene != null else null
	if not joueur is Node2D:
		return "Joueur introuvable dans la scène actuelle."
	var position: Vector2 = joueur.global_position
	var case_texte := ""
	var terrain := scene.find_child("ground", true, false)
	if terrain is TileMapLayer:
		var case: Vector2i = terrain.local_to_map(terrain.to_local(position))
		case_texte = " · case %d, %d" % [case.x, case.y]
	return "%s · x %.1f, y %.1f%s" % [
		scene.scene_file_path.get_file(), position.x, position.y, case_texte]
