extends CanvasLayer

const ChoixDirect := preload("res://scripts/ui/choix_direct.gd")

signal menu_ouvert
signal menu_ferme

var section_actuelle: String = ""
# répartition en cours, pas encore validée (cle -> points en attente)
var points_en_attente: Dictionary = {}
var _tween_fenetre: Tween
var _catalogue_wiki: Array = []
var _wiki_a_actualiser := true
var _prochaine_maj_hotel_ms := 0
const MARITIME := preload("res://scripts/world/navigation_maritime.gd")
const SORTS_CLASSE := preload("res://scripts/combat/sorts_classe.gd")
# plafond d'ouverture groupée ("Tout ouvrir") : évite de générer des milliers
# de lignes de butin d'un coup, ce qui faisait crash le jeu
const LOT_OUVERTURE_MAX := 1000

const FICHE_MENU := preload("res://themes/fiche_menu.tres")
const TAILLE_MENU := Vector2(1380, 840)
const TAILLE_CARNET := Vector2(768, 1024)
const TAILLE_CATALOGUE := Vector2(1152, 768)
const LARGEUR_NAVIGATION_FICHE := 1180.0
const HAUTEUR_NAVIGATION_FICHE := 56.0
const LIBELLES_DETAILS := {
	"personnage": "Apparence et navire",
	"sorts": "Barre et maîtrise",
	"metiers": "Vue d’ensemble de l’atelier",
}
const TAILLE_CASE_EQUIP := Vector2(58, 58)
const ESPACEMENT_CASE_EQUIP := 8.0
const SECTIONS := [
	{"id": "personnage", "nom": "Personnage"},
	{"id": "sorts", "nom": "Sorts"},
	{"id": "quetes", "nom": "Quêtes"},
	{"id": "inventaire", "nom": "Inventaire"},
	{"id": "wiki", "nom": "Wiki"},
	{"id": "metiers", "nom": "Métiers"},
	{"id": "hotel", "nom": "Hôtel des ventes"},
	{"id": "equipage", "nom": "Équipage"},
	{"id": "reputation", "nom": "Réputation"},
]
const EMPLACEMENTS_GAUCHE: Array[String] = ["tête", "corps", "cape", "main", "ceinture", "pantalon"]
const EMPLACEMENTS_DROIT: Array[String] = ["visage", "cou", "arme", "arme2", "anneau1", "anneau2", "pieds"]
const FONDS := {
	"personnage": preload("res://assets/ui/planches/carnet.jpg"),
	"inventaire": preload("res://assets/ui/planches/sac.jpg"),
	"sorts": preload("res://assets/ui/planches/sorts.jpg"),
}
const FOND_AUTRES := preload("res://assets/ui/fond_menu_pirate.png")
# Coordonnées du bouton illustré dans chaque planche de 1380 × 840.
const FERMETURES := {
	"personnage": Rect2(1212, 12, 98, 108),
	"inventaire": Rect2(1242, 76, 81, 63),
	"sorts": Rect2(1282, 39, 55, 53),
}
const ILLUSTRATIONS_SORTS := {
	"Haki du Roi": preload("res://assets/ui/planches/fiche_haki.png"),
	"ShakuShaku": preload("res://assets/ui/planches/fiche_lames.png"),
	"Kuro Kabuto": preload("res://assets/ui/planches/fiche_kabuto.png"),
}
var _grille_sale := true
var _sorts_sales := true
var _xp_fruit_affichee := -1
var _boutons_sorts: Dictionary = {}
var _boutons_pouvoirs_fruit: Dictionary = {}
var _prochaine_maj_pouvoirs_ms := 0
var _barre_apercu: PanelContainer
var _mise_a_jour_sac_prevue := false
var _mode_inventaire_compact := false
var _visuel_portrait_charge := ""
var _race_apparences_chargee := ""
var _tweens_cases: Dictionary = {}
var _cache_icones_objets: Dictionary = {}
var _type_sac: Variant = null
var _types_presents: Array[String] = []
var _boutons_categories: Dictionary[String, Button] = {}
var _onglets_sections: Dictionary[String, Button] = {}
@onready var navigation_sections: HBoxContainer = $Fenetre/NavigationSections
@onready var categories_sac: HFlowContainer = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/CategoriesSac
@onready var bouton_toutes_categories: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/CategoriesSac/Tous
@onready var case_portables: CheckBox = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/ReglagesSac/CasePortables
@onready var effacer_emplacement: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/ReglagesSac/EffacerEmplacement
@onready var champ_recherche_sac: LineEdit = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/ChampRechercheSac
@onready var tri_nom: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/ReglagesSac/TriSac/ParNom
@onready var tri_rarete: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/ReglagesSac/TriSac/ParRarete
# ordre d'affichage du sac : par nom (défaut) ou par rareté décroissante
var _tri_par_rarete := false
@onready var btn_manger_fruit: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/ActionsItem/BtnMangerFruit
@onready var btn_barre_objets: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/ActionsItem/BtnBarreObjets
@onready var btn_vendre: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/ActionsItem/BtnVendre
var _bouton_details_section: Button
var _vue_details := false
@onready var fiche_personnage: FichePersonnage = $Fenetre/FichePersonnage
@onready var fiche_sorts: FicheSorts = $Fenetre/FicheSorts
@onready var fiche_metiers: FicheMetiers = $Fenetre/FicheMetiers
@onready var retour_accueil: Button = $Fenetre/RetourAccueil
var filtre_portables := false
# clic sur un emplacement du paperdoll : la grille ne montre plus
# que ce qui peut prendre cette place ("" = pas de filtre)
var filtre_emplacement := ""
var _fruit_wiki_visible := false
var _niveau_sorts := -1
@onready var info_ventes_joueurs: Label = $Fenetre/Corps/ContenuHotel/ZoneHotel/PanneauAchats/MargesAchats/ColonneAchats/InfoVentesJoueurs
@onready var liste_ventes_joueurs: VBoxContainer = $Fenetre/Corps/ContenuHotel/ZoneHotel/PanneauAchats/MargesAchats/ColonneAchats/DefilementVentesJoueurs/ListeVentesJoueurs
const LIBELLES_TYPES_INVENTAIRE := {
	"": "Sans type",
	"accessoire": "Accessoires",
	"arme": "Armes",
	"armure": "Armures",
	"coffre": "Coffres",
	"consumable": "Consommables",
	"fruit_demon": "Fruits du démon",
	"outil": "Outils",
	"ressource": "Ressources",
}

const AIDE_STATS := {
	"vitalite": "Vitalité : +5 points de vie par point.",
	"sagesse": "Sagesse : augmente l’expérience gagnée jusqu’à +75 %, avec des gains décroissants.",
	"force": "Force : +1 dégât par point pour une attaque à 2 PA. Le bonus suit le coût du sort.",
	"intelligence": "Intelligence : +1 point de soin par point. Sur une entrave offensive, +0,5 dégât par point pour 2 PA, selon le coût du sort.",
	"chance": "Précision : augmente les chances de toucher jusqu’à +13 points de pourcentage, avec des gains décroissants.",
	"agilite": "Vitesse : améliore l’esquive, l’initiative et la fuite. Augmente aussi les chances de gagner un PM par tour. Chaque point apporte moins que le précédent.",
	"defense": "Défense : chaque point absorbe une part croissante des dégâts reçus (dégâts x 100 / (100 + défense)) — 100 points réduisent tout coup de moitié.",
}

@onready var monnaie: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/EnteteSac/Monnaie
@onready var nombre_objets: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/EnteteSac/NombreObjets
@onready var btn_utiliser: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/ActionsItem/BtnUtiliser
const SCENE_CASE_INVENTAIRE := preload("res://scenes/case_inventaire.tscn")
const SCENE_CASE_EQUIPEMENT := preload("res://scenes/case_equipement.tscn")

@onready var fenetre: Panel = $Fenetre
@onready var titre: Label = $Fenetre/Entete/Titre
@onready var grille: GridContainer = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/DefilementInventaire/Grille
@onready var defilement_inventaire: ScrollContainer = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/DefilementInventaire
@onready var label_vide: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac/ColonneSac/Vide
@onready var liste_quetes: VBoxContainer = $Fenetre/Corps/ContenuQuetes/DefilementQuetes/ListeQuetes
@onready var label_aucune_quete: Label = $Fenetre/Corps/ContenuQuetes/Aucune
@onready var liste_sorts: VBoxContainer = $Fenetre/Corps/ContenuSorts/DefilementSorts/ListeSorts
@onready var contenu_sorts: VBoxContainer = $Fenetre/Corps/ContenuSorts
@onready var label_nom: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/CarteIdentite/IdentiteRow/Identite/Nom
@onready var ligne_apparence: HBoxContainer = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/CarteIdentite/IdentiteRow/Identite/LigneApparence
@onready var option_apparence: ChoixDirect = ligne_apparence.get_node("OptionApparence")
@onready var portrait_identite: TextureRect = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/CarteIdentite/IdentiteRow/PortraitCadre/Portrait
@onready var portrait_identite_defaut: Texture2D = portrait_identite.texture
@onready var label_race_classe: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/CarteIdentite/IdentiteRow/Identite/RaceClasse
@onready var label_niveau: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/CarteIdentite/IdentiteRow/Identite/Niveau
@onready var label_navire: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/CarteIdentite/IdentiteRow/Identite/Navire
@onready var label_xp: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/ResumeRapide/XP
@onready var label_vie: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/ResumeRapide/Vie
@onready var label_argent: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/ResumeRapide/Argent
@onready var label_points: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/ResumeRapide/Points
@onready var btn_valider: Button = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/ActionsStats/BtnValider
@onready var btn_reinitialiser: Button = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/ActionsStats/BtnReinitialiser
@onready var outils_dev: HFlowContainer = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/OutilsDev
@onready var grille_stats: VBoxContainer = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid
@onready var valeur_vie_max: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsDerivees/VieMax/VieMax/Valeur
@onready var valeur_attaque: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsDerivees/Attaque/Attaque/Valeur
@onready var valeur_defense: Label = $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsDerivees/Defense/Defense/Valeur
@onready var lignes_stats: Dictionary = {
	"vitalite": {"valeur": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatVitalite/Ligne/Valeur, "ajouter": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatVitalite/Ligne/Ajouter},
	"sagesse": {"valeur": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatSagesse/Ligne/Valeur, "ajouter": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatSagesse/Ligne/Ajouter},
	"force": {"valeur": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatForce/Ligne/Valeur, "ajouter": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatForce/Ligne/Ajouter},
	"intelligence": {"valeur": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatIntelligence/Ligne/Valeur, "ajouter": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatIntelligence/Ligne/Ajouter},
	"chance": {"valeur": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatChance/Ligne/Valeur, "ajouter": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatChance/Ligne/Ajouter},
	"agilite": {"valeur": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatAgilite/Ligne/Valeur, "ajouter": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatAgilite/Ligne/Ajouter},
	"defense": {"valeur": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatDefense/Ligne/Valeur, "ajouter": $Fenetre/Corps/ContenuPersonnage/DefilementPersonnage/ColonnePersonnage/StatsGrid/StatDefense/Ligne/Ajouter},
}
@onready var icone_detail: TextureRect = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/EnteteDetail/IconeItem
@onready var nom_detail: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/EnteteDetail/IdentiteItem/NomItem
@onready var type_detail: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/EnteteDetail/IdentiteItem/TypeRareteItem
@onready var description_detail: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/DefilementDetails/InfosItem/DescriptionItem
@onready var stats_detail: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/DefilementDetails/InfosItem/StatsItem
@onready var prix_detail: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/DefilementDetails/InfosItem/PrixItem
@onready var compteur_wiki: Label = $Fenetre/Corps/ContenuWiki/CompteurWiki
@onready var champ_recherche: LineEdit = $Fenetre/Corps/ContenuWiki/ChampRechercheWiki
@onready var option_type_wiki: ChoixDirect = $Fenetre/Corps/ContenuWiki/LigneFiltreWiki/OptionTypeWiki
@onready var btn_donner_item_wiki: Button = $Fenetre/Corps/ContenuWiki/ZoneWiki/DetailWiki/MargesWiki/ColonneWiki/BtnDonnerItemWiki
@onready var liste_wiki: ItemList = $Fenetre/Corps/ContenuWiki/ZoneWiki/ListeWiki
@onready var icone_wiki: TextureRect = $Fenetre/Corps/ContenuWiki/ZoneWiki/DetailWiki/MargesWiki/ColonneWiki/IconeWiki
@onready var nom_wiki: Label = $Fenetre/Corps/ContenuWiki/ZoneWiki/DetailWiki/MargesWiki/ColonneWiki/NomWiki
@onready var type_wiki: Label = $Fenetre/Corps/ContenuWiki/ZoneWiki/DetailWiki/MargesWiki/ColonneWiki/TypeWiki
@onready var description_wiki: Label = $Fenetre/Corps/ContenuWiki/ZoneWiki/DetailWiki/MargesWiki/ColonneWiki/DescriptionWiki
@onready var stats_wiki: Label = $Fenetre/Corps/ContenuWiki/ZoneWiki/DetailWiki/MargesWiki/ColonneWiki/StatsWiki
@onready var prix_wiki: Label = $Fenetre/Corps/ContenuWiki/ZoneWiki/DetailWiki/MargesWiki/ColonneWiki/PrixWiki
@onready var nom_metier: Label = $Fenetre/Corps/ContenuMetiers/ZoneMetiers/PanneauMetier/MargesMetier/ColonneMetier/NomMetier
@onready var desc_metier: Label = $Fenetre/Corps/ContenuMetiers/ZoneMetiers/PanneauMetier/MargesMetier/ColonneMetier/DescMetier
@onready var xp_metier: Label = $Fenetre/Corps/ContenuMetiers/ZoneMetiers/PanneauMetier/MargesMetier/ColonneMetier/XpMetier
@onready var titre_recettes: Label = $Fenetre/Corps/ContenuMetiers/ZoneMetiers/PanneauMetier/MargesMetier/ColonneMetier/TitreRecettes
@onready var liste_recettes: VBoxContainer = $Fenetre/Corps/ContenuMetiers/ZoneMetiers/PanneauMetier/MargesMetier/ColonneMetier/DefilementRecettes/ListeRecettes
@onready var btn_equiper: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/ActionsItem/BtnEquip
@onready var btn_auto_equipement: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette/ColonnePersonnage/BtnAutoEquipement
@onready var btn_ouvrir_coffre: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/ActionsItem/BtnOuvrirCoffre
@onready var btn_ouvrir_tous: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/ActionsItem/BtnOuvrirTous
@onready var btn_navire: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem/MargesDetail/ColonneDetail/ActionsItem/BtnNavire
@onready var slots_navire: VBoxContainer = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette/ColonnePersonnage/SlotsNavire
@onready var bonus_navire: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette/ColonnePersonnage/BonusNavire
@onready var titre_navire_col: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette/ColonnePersonnage/TitreNavire
@onready var btn_vue_equipement: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette/ColonnePersonnage/BasculeColonne/BtnVueEquipement
@onready var btn_vue_navire: Button = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette/ColonnePersonnage/BasculeColonne/BtnVueNavire
# vue courante de la colonne de gauche de l'inventaire : équipement
# ou navire, jamais les deux à la fois
var _vue_navire := false
# bouton de la colonne NAVIRE, rempli à la première ouverture
var _boutons_navire: Dictionary = {}
@onready var panneau_personnage_inventaire: PanelContainer = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette
@onready var panneau_sac: PanelContainer = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSac
@onready var panneau_detail: PanelContainer = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/DetailItem
@onready var zone_inventaire: HBoxContainer = $Fenetre/Corps/ContenuInventaire/ZoneInventaire
@onready var zone_inventaire_compacte: ScrollContainer = $Fenetre/Corps/ContenuInventaire/ZoneInventaireCompacte
@onready var colonne_compacte: VBoxContainer = $Fenetre/Corps/ContenuInventaire/ZoneInventaireCompacte/ColonneCompacte
@onready var silhouette: Control = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette/ColonnePersonnage/Silhouette
@onready var portrait_equipement: TextureRect = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette/ColonnePersonnage/Silhouette/PortraitEquipement
@onready var nom_niveau_inventaire: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette/ColonnePersonnage/ResumePersonnage/NomNiveau
@onready var resume_stats_inventaire: Label = $Fenetre/Corps/ContenuInventaire/ZoneInventaire/PanneauSilhouette/ColonnePersonnage/ResumePersonnage/ResumeStats
@onready var argent_hotel: Label = $Fenetre/Corps/ContenuHotel/ArgentHotel
@onready var info_achats_hotel: Label = $Fenetre/Corps/ContenuHotel/ZoneHotel/PanneauAchats/MargesAchats/ColonneAchats/InfoAchats
@onready var liste_achats_hotel: VBoxContainer = $Fenetre/Corps/ContenuHotel/ZoneHotel/PanneauAchats/MargesAchats/ColonneAchats/DefilementAchats/ListeAchats
@onready var liste_ventes_hotel: VBoxContainer = $Fenetre/Corps/ContenuHotel/ZoneHotel/PanneauVentes/MargesVentes/ColonneVentes/DefilementVentes/ListeVentes
@onready var champ_objet_hotel: ChoixDirect = $Fenetre/Corps/ContenuHotel/ZoneHotel/PanneauVentes/MargesVentes/ColonneVentes/RangeeObjet/ChampObjet
@onready var nb_quantite_hotel: SpinBox = $Fenetre/Corps/ContenuHotel/ZoneHotel/PanneauVentes/MargesVentes/ColonneVentes/RangeeMise/NbQuantite
@onready var nb_prix_hotel: SpinBox = $Fenetre/Corps/ContenuHotel/ZoneHotel/PanneauVentes/MargesVentes/ColonneVentes/RangeePrix/NbPrix
@onready var btn_mettre_hotel: Button = $Fenetre/Corps/ContenuHotel/ZoneHotel/PanneauVentes/MargesVentes/ColonneVentes/RangeeMise/BtnMettre
@onready var info_mise_hotel: Label = $Fenetre/Corps/ContenuHotel/ZoneHotel/PanneauVentes/MargesVentes/ColonneVentes/InfoMise
@onready var info_equipage: Label = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/InfoEquipage
@onready var forme_creation_equipage: HBoxContainer = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeCreationEquipage
@onready var champ_nom_equipage: LineEdit = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeCreationEquipage/ChampNomEquipage
@onready var btn_fonder_equipage: Button = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeCreationEquipage/BtnFonder
@onready var titre_membres: Label = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/TitreMembres
@onready var liste_membres: VBoxContainer = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/ListeMembres
@onready var btn_dissoudre: Button = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/BtnDissoudre
@onready var forme_ajout_membre: HBoxContainer = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeAjoutMembre
@onready var champ_nom_membre: LineEdit = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeAjoutMembre/ChampNomMembre
@onready var btn_ajouter_membre: Button = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeAjoutMembre/BtnAjouterMembre
@onready var btn_quitter_equipage: Button = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/BtnQuitter
@onready var forme_description: HBoxContainer = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeDescription
@onready var champ_description: LineEdit = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeDescription/ChampDescription
@onready var btn_modifier_description: Button = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeDescription/BtnModifierDescription
@onready var info_caisse: Label = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/InfoCaisse
@onready var forme_caisse: HBoxContainer = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeCaisse
@onready var nb_caisse: SpinBox = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeCaisse/NbCaisse
@onready var btn_deposer: Button = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeCaisse/BtnDeposer
@onready var btn_retirer_caisse: Button = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauEquipage/MargesEquipage/DefilementEquipage/ColonneEquipage/FormeCaisse/BtnRetirerCaisse
@onready var colonne_equipage: VBoxContainer = info_caisse.get_parent()
@onready var titre_caisse: Label = colonne_equipage.get_node("TitreCaisse")
@onready var forme_virement: HBoxContainer = colonne_equipage.get_node("FormeVirement")
@onready var choix_destinataire: ChoixDirect = forme_virement.get_node("Destinataire")
@onready var montant_virement: SpinBox = forme_virement.get_node("Montant")
@onready var btn_virement: Button = forme_virement.get_node("Envoyer")
@onready var titre_galions: Label = colonne_equipage.get_node("TitreGalions")
@onready var info_galions: Label = colonne_equipage.get_node("InfoGalions")
@onready var forme_galions: HBoxContainer = colonne_equipage.get_node("FormeGalions")
@onready var quantite_galions: SpinBox = forme_galions.get_node("Quantite")
@onready var btn_acheter_galions: Button = forme_galions.get_node("Acheter")
var _choix_modele_galion: ChoixDirect
var _liste_galions: VBoxContainer
@onready var titre_journal: Label = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauFlotte/MargesFlotte/ColonneFlotte/TitreJournal
@onready var liste_journal: VBoxContainer = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauFlotte/MargesFlotte/ColonneFlotte/DefilementJournal/ListeJournal
@onready var info_flotte: Label = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauFlotte/MargesFlotte/ColonneFlotte/InfoFlotte
@onready var btn_rompre_flotte: Button = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauFlotte/MargesFlotte/ColonneFlotte/BtnRompreFlotte
@onready var liste_alliances: VBoxContainer = $Fenetre/Corps/ContenuEquipage/ZoneEquipage/PanneauFlotte/MargesFlotte/ColonneFlotte/DefilementAlliances/ListeAlliances

# positions des emplacements sur le visuel du personnage (paperdoll)
var emplacements_ui := {}
var detail_id_courant := ""

const TEXTES_EMPLACEMENTS := {
	"arme": "Arme",
	"arme2": "Arme secondaire",
	"corps": "Manteau",
	"tête": "Chapeau",
	"visage": "Visage",
	"cou": "Cou",
	"main": "Gants",
	"cape": "Cape",
	"ceinture": "Ceinture",
	"pantalon": "Pantalon",
	"pieds": "Chaussures",
	"anneau1": "Anneau 1",
	"anneau2": "Anneau 2",
}
const LABELS_COURTS_EMPLACEMENTS := {
	"ceinture": "Ceint.",
	"arme2": "Arme 2",
	"pieds": "Chauss.",
}
const NOMS_NODES_EMPLACEMENTS := {
	"arme": "EquipementArme",
	"arme2": "EquipementArme2",
	"corps": "EquipementCorps",
	"tête": "EquipementTete",
	"visage": "EquipementVisage",
	"cou": "EquipementCou",
	"main": "EquipementMain",
	"cape": "EquipementCape",
	"ceinture": "EquipementCeinture",
	"pantalon": "EquipementPantalon",
	"pieds": "EquipementPieds",
	"anneau1": "EquipementAnneau1",
	"anneau2": "EquipementAnneau2",
}
const POSITIONS_REPLI_EMPLACEMENTS := {
	"tête": Vector2(14, 70),
	"visage": Vector2(298, 70),
	"cou": Vector2(298, 146),
	"corps": Vector2(14, 146),
	"cape": Vector2(14, 222),
	"ceinture": Vector2(16, 402),
	"pantalon": Vector2(108, 402),
	"pieds": Vector2(200, 402),
	"main": Vector2(14, 298),
	"arme": Vector2(298, 222),
	"arme2": Vector2(200, 298),
	"anneau1": Vector2(298, 298),
	"anneau2": Vector2(292, 402),
}
const ICONES_EMPLACEMENTS := {
	"arme": preload("res://addons/pixel_ui_fantasy/icons/sword.png"),
	"arme2": preload("res://addons/pixel_ui_fantasy/icons/sword.png"),
	"corps": preload("res://addons/pixel_ui_fantasy/icons/shield.png"),
	"tête": preload("res://addons/pixel_ui_fantasy/icons/helmet.png"),
	"visage": preload("res://addons/pixel_ui_fantasy/icons/scroll.png"),
	"cou": preload("res://addons/pixel_ui_fantasy/icons/gem.png"),
	"main": preload("res://addons/pixel_ui_fantasy/icons/key.png"),
	"cape": preload("res://addons/pixel_ui_fantasy/icons/quest.png"),
	"ceinture": preload("res://addons/pixel_ui_fantasy/icons/chest.png"),
	"pantalon": preload("res://addons/pixel_ui_fantasy/icons/cross.png"),
	"pieds": preload("res://addons/pixel_ui_fantasy/icons/arrow_right.png"),
	"anneau1": preload("res://addons/pixel_ui_fantasy/icons/coin.png"),
	"anneau2": preload("res://addons/pixel_ui_fantasy/icons/coin.png"),
}
@onready var contenus := {
	"personnage": $Fenetre/Corps/ContenuPersonnage,
	"sorts": $Fenetre/Corps/ContenuSorts,
	"quetes": $Fenetre/Corps/ContenuQuetes,
	"inventaire": $Fenetre/Corps/ContenuInventaire,
	"wiki": $Fenetre/Corps/ContenuWiki,
	"metiers": $Fenetre/Corps/ContenuMetiers,
	"hotel": $Fenetre/Corps/ContenuHotel,
	"equipage": $Fenetre/Corps/ContenuEquipage,
	"reputation": null,  # construit dynamiquement dans _ready
}
@onready var noms_sections := {
	"personnage": "Personnage",
	"sorts": "Sorts",
	"quetes": "Quêtes",
	"inventaire": "Inventaire",
	"wiki": "Wiki",
	"metiers": "Métiers",
	"hotel": "Hôtel des ventes",
	"equipage": "Équipage",
	"reputation": "Réputation",
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	fenetre.visible = false
	set_process(false)
	_ajuster_fenetre()
	get_viewport().size_changed.connect(_ajuster_fenetre)
	$Fenetre/FermerPlanche.pressed.connect(fermer)
	fiche_personnage.fermeture_demandee.connect(fermer)
	fiche_personnage.ajout_stat_demande.connect(_on_augmenter_stat)
	fiche_personnage.stat_gui_input.connect(_on_stat_bouton_input)
	fiche_personnage.validation_demandee.connect(_on_valider_points)
	fiche_personnage.reinitialisation_demandee.connect(_on_reinitialiser_points)
	fiche_sorts.fermeture_demandee.connect(fermer)
	fiche_sorts.action_sort_demandee.connect(_basculer_sort_barre)
	fiche_sorts.pouvoir_fruit_demande.connect(_on_utiliser_pouvoir_fruit)
	fiche_metiers.fermeture_demandee.connect(fermer)
	bouton_toutes_categories.pressed.connect(_choisir_type_sac.bind(null))
	effacer_emplacement.pressed.connect(_effacer_filtre_emplacement)
	tri_nom.pressed.connect(_on_tri_sac_choisi.bind(false))
	tri_rarete.pressed.connect(_on_tri_sac_choisi.bind(true))
	option_apparence.item_selected.connect(_sur_apparence_choisie)
	case_portables.toggled.connect(_on_portables_toggle)
	champ_recherche_sac.text_changed.connect(_on_recherche_sac)

	btn_utiliser.pressed.connect(_on_bouton_utiliser)
	btn_manger_fruit.pressed.connect(_on_bouton_manger_fruit)
	btn_barre_objets.pressed.connect(_on_bouton_barre_objets)
	btn_vendre.pressed.connect(_on_bouton_vendre)
	retour_accueil.pressed.connect(_confirmer_retour_accueil)
	_creer_emplacements()
	silhouette.resized.connect(_positionner_emplacements)
	call_deferred("_positionner_emplacements")
	_construire_section_reputation()
	_construire_navigation_sections()
	btn_equiper.pressed.connect(_on_bouton_equiper)
	btn_auto_equipement.pressed.connect(_on_auto_equipement)
	btn_ouvrir_coffre.pressed.connect(_on_bouton_ouvrir_coffre)
	btn_ouvrir_tous.pressed.connect(_on_bouton_ouvrir_tous)
	btn_navire.pressed.connect(_on_bouton_navire)
	btn_vue_equipement.toggled.connect(_basculer_vue_equipement)
	btn_vue_navire.toggled.connect(_basculer_vue_navire)
	_appliquer_vue_colonne()
	_construire_onglets_metiers()
	_construire_onglets_sorts()
	$Fenetre/Entete/Fermer.pressed.connect(fermer)
	btn_valider.pressed.connect(_on_valider_points)
	btn_reinitialiser.pressed.connect(_on_reinitialiser_points)
	outils_dev.visible = OS.is_debug_build()
	outils_dev.get_node("BtnEffacerPerso").pressed.connect(_on_effacer_perso)
	outils_dev.get_node("BtnBerry").pressed.connect(_on_debug_berry)
	outils_dev.get_node("BtnDebugNiveau").pressed.connect(_on_debug_niveau_200)
	for cle: String in lignes_stats:
		var ligne_stat: Dictionary = lignes_stats[cle]
		var bouton_ajouter: Button = ligne_stat["ajouter"] as Button
		bouton_ajouter.pressed.connect(_on_augmenter_stat.bind(cle))
		bouton_ajouter.gui_input.connect(_on_stat_bouton_input.bind(cle))
		var aide := str(AIDE_STATS.get(cle, "")) + "\nClic droit : choisir le nombre de points."
		bouton_ajouter.tooltip_text = aide
		fiche_personnage.definir_aide_stat(cle, aide)
	champ_recherche.text_changed.connect(func(_t): maj_wiki())
	liste_wiki.item_selected.connect(_selectionner_objet_wiki)
	option_type_wiki.item_selected.connect(func(_i): maj_wiki())
	btn_donner_item_wiki.pressed.connect(_on_donner_item_wiki)
	Inventaire.inventaire_modifie.connect(_sur_inventaire_modifie)
	QuestManager.quete_acceptee.connect(maj_quetes)
	QuestManager.quete_progressee.connect(maj_quetes)
	QuestManager.quete_etape_changee.connect(maj_quetes)
	QuestManager.quete_abandonnee.connect(maj_quetes)
	QuestManager.quete_terminee.connect(maj_quetes)
	Personnage.caracteristiques_modifiees.connect(_sur_personnage_modifie)
	Personnage.barre_sorts_modifiee.connect(_sur_barre_modifiee)
	HotelVentes.hdv_modifie.connect(_on_hotel_modifie)
	champ_objet_hotel.item_selected.connect(_maj_forme_hotel)
	btn_mettre_hotel.pressed.connect(_on_mettre_en_vente)
	btn_fonder_equipage.pressed.connect(_on_fonder_equipage)
	btn_dissoudre.pressed.connect(_on_dissoudre_equipage)
	btn_ajouter_membre.pressed.connect(_on_ajouter_membre)
	btn_quitter_equipage.pressed.connect(_on_quitter_equipage)
	btn_rompre_flotte.pressed.connect(_on_rompre_flotte)
	btn_modifier_description.pressed.connect(_on_modifier_description)
	btn_deposer.pressed.connect(_on_deposer_caisse)
	btn_retirer_caisse.pressed.connect(_on_retirer_caisse)
	btn_virement.pressed.connect(_on_virement)
	choix_destinataire.item_selected.connect(func(index: int): btn_virement.disabled = index <= 0)
	btn_acheter_galions.pressed.connect(_on_acheter_galions)
	_choix_modele_galion = _choix_galions()
	forme_galions.add_child(_choix_modele_galion)
	forme_galions.move_child(_choix_modele_galion, 0)
	_liste_galions = VBoxContainer.new()
	_liste_galions.add_theme_constant_override("separation", 7)
	colonne_equipage.add_child(_liste_galions)
	colonne_equipage.move_child(_liste_galions, forme_galions.get_index() + 1)
	quantite_galions.value_changed.connect(func(_valeur: float): _actualiser_prix_galions())
	Equipages.equipage_modifie.connect(_on_equipage_modifie)

func _ajuster_fenetre() -> void:
	var taille_ecran := get_viewport().get_visible_rect().size
	var taille_fenetre := TAILLE_MENU
	var fiche := _affiche_fiche_illustree()
	var hauteur_navigation := HAUTEUR_NAVIGATION_FICHE if fiche else 0.0
	if fiche:
		taille_fenetre = TAILLE_CARNET if section_actuelle == "personnage" else TAILLE_CATALOGUE
	var largeur := maxf(taille_fenetre.x, LARGEUR_NAVIGATION_FICHE) if fiche else taille_fenetre.x
	var hauteur := taille_fenetre.y + hauteur_navigation
	var facteur := minf(1.0, minf(taille_ecran.x / largeur, taille_ecran.y / hauteur) * 0.96)
	fenetre.offset_left = -taille_fenetre.x * 0.5
	fenetre.offset_right = taille_fenetre.x * 0.5
	fenetre.offset_top = (hauteur_navigation - taille_fenetre.y) * 0.5
	fenetre.offset_bottom = hauteur * 0.5
	fenetre.pivot_offset = Vector2(-fenetre.offset_left, -fenetre.offset_top)
	fenetre.scale = Vector2.ONE * facteur
	_adapter_inventaire(facteur < 0.82)
	_adapter_navigation(fiche, taille_fenetre.x)


func _construire_navigation_sections() -> void:
	var groupe := ButtonGroup.new()
	for section: Dictionary in SECTIONS:
		var id: String = section["id"]
		var onglet := Button.new()
		onglet.text = str(section["nom"])
		onglet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		onglet.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		onglet.add_theme_font_size_override("font_size", 16)
		onglet.toggle_mode = true
		onglet.button_group = groupe
		onglet.pressed.connect(ouvrir.bind(id))
		navigation_sections.add_child(onglet)
		_onglets_sections[id] = onglet
	_bouton_details_section = Button.new()
	_bouton_details_section.add_theme_font_size_override("font_size", 16)
	_bouton_details_section.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_bouton_details_section.pressed.connect(_basculer_details_section)
	_bouton_details_section.hide()
	navigation_sections.add_child(_bouton_details_section)


func _adapter_navigation(fiche: bool, largeur_fenetre: float) -> void:
	navigation_sections.position = Vector2((largeur_fenetre - LARGEUR_NAVIGATION_FICHE) * 0.5,
		-HAUTEUR_NAVIGATION_FICHE) if fiche else Vector2(55, 166)
	navigation_sections.size = Vector2(LARGEUR_NAVIGATION_FICHE, 44) if fiche else Vector2(1270, 48)
	if not _onglets_sections.has(section_actuelle):
		return
	_onglets_sections[section_actuelle].button_pressed = true
	_bouton_details_section.visible = LIBELLES_DETAILS.has(section_actuelle)
	_bouton_details_section.text = "Fiche illustrée" if _vue_details else LIBELLES_DETAILS.get(section_actuelle, "")


func _affiche_fiche_illustree() -> bool:
	return LIBELLES_DETAILS.has(section_actuelle) and not _vue_details


func _basculer_details_section() -> void:
	_vue_details = not _vue_details
	_ajuster_fenetre()
	maj_section()
	_bouton_details_section.grab_focus()


func _adapter_inventaire(compact: bool) -> void:
	if compact == _mode_inventaire_compact:
		return
	_mode_inventaire_compact = compact
	var parent_cible: Node = colonne_compacte if compact else zone_inventaire
	var panneaux: Array[Control] = [panneau_personnage_inventaire, panneau_sac, panneau_detail]
	for index in panneaux.size():
		var panneau: Control = panneaux[index]
		if panneau.get_parent() != parent_cible:
			panneau.reparent(parent_cible)
		parent_cible.move_child(panneau, index)
	if compact:
		panneau_personnage_inventaire.custom_minimum_size = Vector2(0, 500)
		panneau_sac.custom_minimum_size = Vector2(0, 360)
		panneau_detail.custom_minimum_size = Vector2(0, 260)
	else:
		panneau_personnage_inventaire.custom_minimum_size = Vector2(320, 0)
		panneau_sac.custom_minimum_size = Vector2(500, 0)
		panneau_detail.custom_minimum_size = Vector2(380, 0)
	zone_inventaire.visible = not compact
	zone_inventaire_compacte.visible = compact
	call_deferred("_positionner_emplacements")



# construit la page Réputation dynamiquement (même style FICHE_MENU que les autres)
var _rep_labels := {}

func _construire_section_reputation() -> void:
	var corps: Control = $Fenetre/Corps
	var panneau := PanelContainer.new()
	panneau.name = "ContenuReputation"
	panneau.add_theme_stylebox_override("panel", FICHE_MENU)
	panneau.visible = false
	panneau.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panneau.size_flags_vertical = Control.SIZE_EXPAND_FILL
	corps.add_child(panneau)
	corps.move_child(panneau, corps.get_child_count() - 1)
	contenus["reputation"] = panneau


	var defilement := ScrollContainer.new()
	defilement.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defilement.size_flags_vertical = Control.SIZE_EXPAND_FILL
	defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panneau.add_child(defilement)
	var colonne := VBoxContainer.new()
	colonne.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colonne.add_theme_constant_override("separation", 8)
	defilement.add_child(colonne)

	_rep_labels["prime"] = _ajouter_ligne_reputation(colonne, "Prime")
	_rep_labels["palier"] = _ajouter_ligne_reputation(colonne, "Palier")
	_rep_labels["titre"] = _ajouter_ligne_reputation(colonne, "Titre équipé")
	_rep_labels["marine"] = _ajouter_ligne_reputation(colonne, "Hostilité Marine")
	_rep_labels["recherche"] = _ajouter_ligne_reputation(colonne, "Statut")

	# titres débloqués
	var titre_titres := Label.new()
	titre_titres.text = "Titres débloqués"
	titre_titres.add_theme_font_size_override("font_size", 24)
	titre_titres.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colonne.add_child(titre_titres)
	_rep_labels["titres"] = _ajouter_ligne_reputation(colonne, "")

	# îles possédées
	var titre_iles := Label.new()
	titre_iles.text = "Îles possédées"
	titre_iles.add_theme_font_size_override("font_size", 24)
	titre_iles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colonne.add_child(titre_iles)
	_rep_labels["iles"] = _ajouter_ligne_reputation(colonne, "")

	# loyauté de toutes les îles (même à 0)
	var titre_loyaute := Label.new()
	titre_loyaute.text = "Loyauté des îles"
	titre_loyaute.add_theme_font_size_override("font_size", 24)
	titre_loyaute.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colonne.add_child(titre_loyaute)
	_rep_labels["loyaute"] = _ajouter_ligne_reputation(colonne, "")

	Reputation.prime_changee.connect(_maj_reputation.unbind(1))
	Reputation.titre_debloque.connect(_maj_reputation.unbind(1))
	Reputation.titre_equipe_change.connect(_maj_reputation.unbind(1))
	Reputation.hostilite_changee.connect(_maj_reputation.unbind(2))
	Reputation.ile_possedee.connect(_maj_reputation.unbind(1))
	Reputation.ile_perdue.connect(_maj_reputation.unbind(1))
	Reputation.loyaute_changee.connect(_maj_reputation.unbind(2))

func _ajouter_ligne_reputation(parent: VBoxContainer, libelle: String) -> Label:
	var label := Label.new()
	label.text = "%s :" % libelle if libelle != "" else ""
	label.add_theme_font_size_override("font_size", 20)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _maj_reputation() -> void:
	if not contenus.has("reputation") or contenus["reputation"] == null:
		return
	_rep_labels["prime"].text = "Prime : %s berry" % _formater_nombre(Reputation.prime)
	_rep_labels["palier"].text = "Palier : %s" % Reputation.titre_palier_actuel()
	_rep_labels["titre"].text = "Titre équipé : %s" % Reputation.titre_equipe
	var statut := "Recherché !" if Reputation.est_recherche() else "Non recherché"
	if Reputation.prime == 0:
		statut = "Aucune prime"
	_rep_labels["recherche"].text = "Statut : %s" % statut
	_rep_labels["marine"].text = "Hostilité Marine : %d" % Reputation.hostilite_marine
	_rep_labels["titres"].text = ", ".join(Reputation.titres_debloques)
	var lignes_iles: Array = []
	for ile in Reputation.iles_possedees:
		var loyaute: int = Reputation.loyaute_de(ile)
		var capital := " (capitale)" if ile == Reputation.capitale else ""
		lignes_iles.append("%s%s — loyauté %d" % [ile, capital, loyaute])
	_rep_labels["iles"].text = "\n".join(lignes_iles) if not lignes_iles.is_empty() else "Aucune île possédée"
	# loyauté de toutes les îles connues, même à 0
	var lignes_loyaute: Array = []
	for port in MARITIME.PORTS.values():
		var nom_ile: String = port["nom"]
		var loyaute_ile: int = Reputation.loyaute_de(nom_ile)
		var possedee := " (possédée)" if nom_ile in Reputation.iles_possedees else ""
		lignes_loyaute.append("%s%s — %d" % [nom_ile, possedee, loyaute_ile])
	_rep_labels["loyaute"].text = "\n".join(lignes_loyaute)

func _process(_delta: float) -> void:
	# referme la fenêtre si un dialogue met le jeu en pause
	if get_tree().paused and fenetre.visible:
		fermer()
	elif section_actuelle == "hotel" and Time.get_ticks_msec() >= _prochaine_maj_hotel_ms:
		_maj_delai_hotel()
	elif section_actuelle == "sorts" and Time.get_ticks_msec() >= _prochaine_maj_pouvoirs_ms:
		_prochaine_maj_pouvoirs_ms = Time.get_ticks_msec() + 250
		if fiche_sorts.visible:
			fiche_sorts.actualiser_action_selection()
		else:
			for id: String in _boutons_pouvoirs_fruit:
				_maj_bouton_pouvoir_fruit(id, _boutons_pouvoirs_fruit[id])

func _input(event: InputEvent) -> void:
	if not fenetre.visible or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE or (event.keycode == KEY_M and not get_viewport().gui_get_focus_owner() is LineEdit):
		fermer()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if fenetre.visible:
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE, KEY_M] and not get_tree().paused:
		ouvrir()
		get_viewport().set_input_as_handled()

func _confirmer_retour_accueil() -> void:
	var combat := get_tree().current_scene.get_node_or_null("CombatManager")
	if combat != null and combat.en_combat:
		return
	var dialogue := ConfirmationDialog.new()
	dialogue.title = "Retour à l’accueil"
	dialogue.dialog_text = "Ta prochaine partie commencera à Fushia."
	dialogue.ok_button_text = "Revenir à l’accueil"
	dialogue.cancel_button_text = "Continuer la partie"
	dialogue.confirmed.connect(func(): Reseau.revenir_accueil())
	dialogue.visibility_changed.connect(func():
		if not dialogue.visible:
			dialogue.queue_free())
	add_child(dialogue)
	dialogue.popup_centered()

func ouvrir(section: String = "") -> void:
	if get_tree().paused:
		return
	if section != "" and not contenus.has(section):
		return
	if fenetre.visible and section == section_actuelle:
		return
	if section != "":
		_vue_details = false
		section_actuelle = section
	elif section_actuelle == "":
		section_actuelle = "personnage"
	_ajuster_fenetre()
	var etait_fermee := not fenetre.visible
	var combat := get_tree().current_scene.get_node_or_null("CombatManager")
	retour_accueil.disabled = combat != null and combat.en_combat
	fenetre.visible = true
	if etait_fermee:
		set_process(true)
		$FondModal.show()
		menu_ouvert.emit()
		fenetre.modulate.a = 0.65
		_tween_fenetre = create_tween()
		_tween_fenetre.tween_property(fenetre, "modulate:a", 1.0, 0.10)
	maj_section()
	if fiche_sorts.visible:
		fiche_sorts.focus_initial()
	else:
		_onglets_sections[section_actuelle].grab_focus()

func fermer() -> void:
	# les points non validés sont abandonnés à la fermeture
	points_en_attente = {}
	if not fenetre.visible:
		return
	if _tween_fenetre != null and _tween_fenetre.is_running():
		_tween_fenetre.kill()
	get_viewport().gui_release_focus()
	fenetre.hide()
	_vue_details = false
	$FondModal.hide()
	set_process(false)
	menu_ferme.emit()

func maj_section() -> void:
	var illustre := FONDS.has(section_actuelle)
	var fiche_illustree := _affiche_fiche_illustree()
	$Fenetre/FondIllustration.texture = FONDS.get(section_actuelle, FOND_AUTRES)
	$Fenetre/FondIllustration.visible = not fiche_illustree
	$Fenetre/Entete.visible = not illustre and not fiche_illustree
	$Fenetre/EmblemePirate.visible = not illustre and not fiche_illustree
	$Fenetre/Corps.visible = not fiche_illustree
	retour_accueil.visible = not fiche_illustree
	fiche_personnage.visible = fiche_illustree and section_actuelle == "personnage"
	fiche_sorts.visible = fiche_illustree and section_actuelle == "sorts"
	fiche_metiers.visible = fiche_illustree and section_actuelle == "metiers"
	var fermer_planche: Button = $Fenetre/FermerPlanche
	fermer_planche.visible = illustre and not fiche_illustree
	if illustre:
		var rect: Rect2 = FERMETURES[section_actuelle]
		fermer_planche.position = rect.position
		fermer_planche.size = rect.size
	var est_inventaire := section_actuelle == "inventaire"
	zone_inventaire.visible = est_inventaire and not _mode_inventaire_compact
	zone_inventaire_compacte.visible = est_inventaire and _mode_inventaire_compact
	for section in contenus:
		contenus[section].visible = section == section_actuelle
	titre.text = noms_sections[section_actuelle]
	# filtre d'emplacement actif : l'onglet le dit
	if section_actuelle == "inventaire" and filtre_emplacement != "":
		titre.text += " — %s seulement" % _libelle_emplacement_filtre(filtre_emplacement)
	match section_actuelle:
		"personnage":
			maj_personnage()
		"sorts":
			if fiche_sorts.visible:
				fiche_sorts.adapter_disposition()
				fiche_sorts.actualiser_catalogue()
			elif _sorts_sales or _niveau_sorts != Personnage.niveau or _xp_fruit_affichee != Personnage.fruit_xp:
				maj_sorts()
		"quetes":
			maj_quetes()
		"reputation":
			_maj_reputation()
		"inventaire":
			maj_equipement()
			maj_panneau_navire()
			if _grille_sale:
				maj_grille()
		"wiki":
			if _wiki_a_actualiser:
				maj_wiki()
		"metiers":
			if fiche_metiers.visible:
				fiche_metiers.ouvrir(_icone_objet)
			else:
				maj_metiers()
		"hotel":
			maj_hotel()
		"equipage":
			maj_equipage()

func maj_personnage() -> void:
	var en_attente := _total_points_en_attente()
	var restants := maxi(Personnage.points_statistique - en_attente, 0)
	label_nom.text = Personnage.nom
	_maj_apparence_personnage()
	label_race_classe.text = "Race : %s | Classe : %s" % [Personnage.nom_race(), Personnage.nom_classe()]
	label_niveau.text = "Niveau %d" % Personnage.niveau
	label_xp.text = "Expérience : %d / %d" % [Personnage.xp, Personnage.xp_prochain_niveau()]
	_maj_resume_navire()
	var vie_max_affichee: int = Personnage.vie_max + Personnage.PV_PAR_VITALITE * int(points_en_attente.get("vitalite", 0))
	label_vie.text = "Vie : %d / %d" % [Personnage.vie, vie_max_affichee]
	label_argent.text = "Berry : %d" % Personnage.berry
	label_points.text = "Points à répartir : %d" % restants
	if en_attente > 0:
		label_points.text += "  (non validés : %d)" % en_attente
	btn_valider.disabled = en_attente == 0
	btn_reinitialiser.disabled = en_attente == 0
	valeur_vie_max.text = str(vie_max_affichee)
	# l'attaque suit la force du personnage : base + contribution de
	# la Force (points validés, puis points posés en prévisualisation)
	valeur_attaque.text = str(Personnage.attaque_effective() + int(points_en_attente.get("force", 0)))
	# la défense en attente se prévisualise comme la vie (points posés,
	# pas encore validés)
	valeur_defense.text = str(int(Personnage.defense) + int(points_en_attente.get("defense", 0)))
	for cle: String in Personnage.caracteristiques:
		var ligne_stat: Dictionary = lignes_stats[cle]
		var valeur_stat: Label = ligne_stat["valeur"] as Label
		var bouton_ajouter: Button = ligne_stat["ajouter"] as Button
		valeur_stat.text = str(int(Personnage.caracteristiques[cle]) + int(points_en_attente.get(cle, 0)))
		bouton_ajouter.disabled = restants <= 0
	if fiche_personnage.visible:
		fiche_personnage.actualiser(points_en_attente, portrait_identite.texture)

# résumé du navire sous l'identité : pièces installées emplacement
# par emplacement, puis solidité et résistance avec leurs bonus
func _maj_resume_navire() -> void:
	if label_navire == null:
		return
	var stats := Personnage.stats_bateau()
	var fiche := Personnage.NAVIRES.fiche(Personnage.modele_bateau())
	label_navire.text = "%s\n+%d PV · +%d DEF · +%d%% vitesse (%d solidité · %d%% tempête)" % [
		fiche["nom"],
		int(stats["solidite"]) / Personnage.SOLIDITE_PAR_PV, int(stats["solidite"]) / 200,
		roundi(float(stats["tempete"])), int(stats["solidite"]), int(stats["tempete"]),
	]

func _sur_personnage_modifie() -> void:
	if not fenetre.visible:
		return
	if section_actuelle == "personnage":
		maj_personnage()
	elif section_actuelle == "inventaire":
		_maj_resume_personnage()
		_maj_monnaie_et_compteur()
		maj_panneau_navire()
		if detail_id_courant != "":
			var details_inventaire := Inventaire.details_objet(detail_id_courant)
			_maj_bouton_equiper(details_inventaire, detail_id_courant)
			_maj_bouton_navire(details_inventaire, detail_id_courant)
	elif section_actuelle == "sorts" and fiche_sorts.visible:
		fiche_sorts.actualiser_catalogue()
	elif section_actuelle == "equipage" and not Equipages.mon_equipage.is_empty():
		_actualiser_solde_equipage()

func _maj_resume_personnage() -> void:
	_maj_portrait_equipement()
	nom_niveau_inventaire.text = "%s · Niv. %d" % [Personnage.nom, Personnage.niveau]
	resume_stats_inventaire.text = "PV %d/%d · ATQ %d · DEF %d\n%s Berry" % [
		Personnage.vie, Personnage.vie_max, Personnage.attaque_effective(), Personnage.defense,
		_formater_nombre(Personnage.berry),
	]

func _sur_apparence_choisie(index: int) -> void:
	Personnage.choisir_apparence(str(option_apparence.get_item_metadata(index)))
	_maj_apparence_personnage()

func _maj_apparence_personnage() -> void:
	if _race_apparences_chargee != Personnage.race_id:
		_race_apparences_chargee = Personnage.race_id
		var catalogue := Personnage.apparences_race(Personnage.race_id)
		option_apparence.clear()
		for id: String in catalogue:
			option_apparence.add_item(catalogue[id]["nom"])
			option_apparence.set_item_metadata(option_apparence.item_count - 1, id)
	ligne_apparence.visible = option_apparence.item_count > 0
	if not ligne_apparence.visible:
		portrait_identite.texture = portrait_identite_defaut
		return
	var choix := Personnage.normaliser_apparence(Personnage.race_id, Personnage.apparence)
	for index in option_apparence.item_count:
		if option_apparence.get_item_metadata(index) == choix:
			option_apparence.select(index)
			break
	_maj_portrait_equipement()
	portrait_identite.texture = portrait_equipement.texture

func _maj_portrait_equipement() -> void:
	var dossier := Personnage.prefixe_visuel(Personnage.race_id, Personnage.sexe, Personnage.apparence)
	if dossier == _visuel_portrait_charge:
		return
	var portrait := Personnage.portrait_visuel(dossier)
	if portrait == null:
		portrait = Personnage.portrait_visuel("humain_pirate")
	portrait_equipement.texture = portrait
	_visuel_portrait_charge = dossier

# rang de tri d'un objet par rareté : suit l'ordre réel des paliers
# (commun < peu commun < rare < épique < légendaire < mythique), les
# ids de rareté de la base n'étant pas numériquement croissants
const PALIERS_RARETE_TRI := [1, 5, 2, 3, 4, 6]

func _rang_rarete(id: String) -> int:
	var id_rarete := int(Inventaire.details_objet(id).get("id_rarete", 1))
	var rang := PALIERS_RARETE_TRI.find(id_rarete)
	return rang if rang >= 0 else PALIERS_RARETE_TRI.size()

# l'utilisateur choisit l'ordre du sac : par nom ou par rareté
func _on_tri_sac_choisi(par_rarete: bool) -> void:
	if _tri_par_rarete == par_rarete:
		return
	_tri_par_rarete = par_rarete
	defilement_inventaire.scroll_vertical = 0
	maj_grille()

# libellé affiché d'un emplacement de filtre : paperdoll ou navire
const LIBELLES_EMPLACEMENTS_NAVIRE := {
	"planche": "Planches", "gouvernail": "Gouvernails", "mat": "Mâts",
	"coque": "Coques", "proue": "Figures de proue", "mat2": "Mâts", "coque2": "Coques",
}

func _libelle_emplacement_filtre(emplacement: String) -> String:
	if LIBELLES_EMPLACEMENTS_NAVIRE.has(emplacement):
		return LIBELLES_EMPLACEMENTS_NAVIRE[emplacement]
	return str(TEXTES_EMPLACEMENTS.get(emplacement, emplacement))

func _maj_monnaie_et_compteur() -> void:
	monnaie.text = "%s Berry" % _formater_nombre(Personnage.berry)
	var total := 0
	for quantite: Variant in Inventaire.objets.values():
		total += int(quantite)
	nombre_objets.text = "%d objets" % total

func _formater_nombre(nombre: int) -> String:
	var texte := str(maxi(nombre, 0))
	var resultat := ""
	for index in texte.length():
		if index > 0 and (texte.length() - index) % 3 == 0:
			resultat += " "
		resultat += texte.substr(index, 1)
	return resultat

func _total_points_en_attente() -> int:
	var total := 0
	for cle in points_en_attente:
		total += int(points_en_attente[cle])
	return total

func _on_augmenter_stat(cle: String) -> void:
	if _total_points_en_attente() >= Personnage.points_statistique:
		return
	points_en_attente[cle] = int(points_en_attente.get(cle, 0)) + 1
	maj_personnage()

# clic droit sur le « + » d'une stat : ouvrir la saisie d'un nombre
# précis de points (le clic gauche garde son +1)
func _on_stat_bouton_input(evenement: InputEvent, cle: String) -> void:
	if evenement is InputEventMouseButton and evenement.pressed \
			and evenement.button_index == MOUSE_BUTTON_RIGHT:
		var restants := maxi(Personnage.points_statistique - _total_points_en_attente(), 0)
		if restants > 0:
			_ouvrir_saisie_points(cle, restants)

# fenêtre de choix du nombre : le maximum restant est prérempli —
# après une montée de 55 niveaux, 55 points se posent d'un coup
func _ouvrir_saisie_points(cle: String, restants: int) -> void:
	var fenetre := AcceptDialog.new()
	fenetre.title = "Répartir des points"
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 10)
	var question := Label.new()
	question.text = "Combien de points en %s ?" % str(LIBELLES_EFFETS.get(cle, cle))
	colonne.add_child(question)
	var saisie := SpinBox.new()
	saisie.min_value = 1
	saisie.max_value = restants
	saisie.value = restants
	saisie.custom_minimum_size = Vector2(64, 38)
	colonne.add_child(saisie)
	fenetre.add_child(colonne)
	fenetre.ok_button_text = "Ajouter"
	fenetre.confirmed.connect(func() -> void:
		var montant := clampi(int(roundi(saisie.value)), 1, restants)
		var en_attente := maxi(Personnage.points_statistique - _total_points_en_attente(), 0)
		points_en_attente[cle] = int(points_en_attente.get(cle, 0)) + mini(montant, en_attente)
		maj_personnage())
	add_child(fenetre)
	fenetre.popup_centered()
	saisie.get_line_edit().select_all()
	saisie.get_line_edit().grab_focus()
	fenetre.visibility_changed.connect(func() -> void:
		if not fenetre.visible:
			fenetre.queue_free())

func _on_valider_points() -> void:
	if _total_points_en_attente() == 0:
		return
	var repartition := points_en_attente
	points_en_attente = {}
	Personnage.appliquer_points(repartition)

func _on_reinitialiser_points() -> void:
	points_en_attente = {}
	maj_personnage()

# debug : efface le personnage et rouvre sa création à Fushia
func _on_effacer_perso() -> void:
	if not Personnage.supprimer_perso():
		Reseau.afficher_erreur_effacement("Impossible de réinitialiser le personnage.")

# debug : mène le perso au niveau 200 (montées de niveau normales :
# points, vie, sorts débloqués inclus)
func _on_debug_niveau_200() -> void:
	Personnage.monter_niveau(200)
	maj_personnage()

const TAILLE_CASE_SORT := Vector2(56, 56)
const ICONES_SORTS := preload("res://scripts/ui/icones_sorts.gd")

# --- sous-onglets des sorts : classe d'un côté, fruit du démon de l'autre ---
var _vue_sorts := "classe"
var _rangee_onglets_sorts: HBoxContainer
var _btn_onglet_sorts_classe: Button
var _btn_onglet_sorts_fruit: Button

func maj_sorts() -> void:
	_sorts_sales = false
	_niveau_sorts = Personnage.niveau
	_xp_fruit_affichee = Personnage.fruit_xp
	_boutons_sorts.clear()
	_boutons_pouvoirs_fruit.clear()
	for enfant in liste_sorts.get_children():
		liste_sorts.remove_child(enfant)
		enfant.queue_free()
	_construire_barre_sorts()
	_maj_onglets_sorts()
	var ids_classe: Array[String] = Personnage.sorts_de_classe()
	# sorts disponibles hors classe (pouvoirs du fruit mangé débloqués
	# par leur niveau d'utilisation)
	var ids_fruit: Array[String] = []
	for id_sort in Personnage.sorts_disponibles():
		if not ids_classe.has(id_sort):
			ids_fruit.append(id_sort)
	# les pouvoirs de menu (Greffe de Vie) vivent ici, pas sur la barre :
	# l'onglet du fruit est leur seul point d'entrée
	for id_pouvoir in Personnage.pouvoirs_fruit_menu():
		if not ids_fruit.has(id_pouvoir):
			ids_fruit.append(id_pouvoir)
	var verrous_classe := Personnage.sorts_de_classe_verrouilles()
	var verrous_fruit := Personnage.sorts_fruit_verrouilles()
	# la vue « fruit » ne se tient qu'avec un fruit dans l'estomac :
	# sans lui, l'onglet n'existe pas et la classe occupe tout
	var vue_fruit := _vue_sorts == "fruit" and Personnage.fruit_id != ""
	if vue_fruit:
		_construire_fiche_fruit(ids_fruit, verrous_fruit)
		if ids_fruit.is_empty() and verrous_fruit.is_empty():
			var vide_fruit := Label.new()
			vide_fruit.text = "Aucun pouvoir n'est encore débloqué."
			liste_sorts.add_child(vide_fruit)
			return
		_ajouter_titre_section_sorts("Pouvoirs du fruit du démon")
		for id_fruit in ids_fruit:
			_construire_carte_sort(id_fruit, "", Personnage.POUVOIRS_FRUIT_MENU.has(id_fruit))
		for verrou in verrous_fruit:
			_construire_carte_sort(verrou["id"], "Débloqué au niveau %d du fruit du démon." % int(verrou["niveau"]), Personnage.POUVOIRS_FRUIT_MENU.has(str(verrou["id"])))
		return
	if ids_classe.is_empty() and verrous_classe.is_empty():
		var vide := Label.new()
		vide.text = "Aucun sort n'est disponible pour le moment."
		liste_sorts.add_child(vide)
		return
	_ajouter_titre_section_sorts("Sorts de classe")
	for id_classe in ids_classe:
		if Personnage.sorts.has(id_classe):
			_construire_carte_sort(id_classe)
	for verrou in verrous_classe:
		_construire_carte_sort(verrou["id"], "Débloqué au niveau %d du personnage." % int(verrou["niveau"]))

func _ajouter_titre_section_sorts(texte: String) -> void:
	var titre_section := Label.new()
	titre_section.text = texte
	titre_section.theme_type_variation = "Ribbon"
	titre_section.add_theme_font_size_override("font_size", 24)
	liste_sorts.add_child(titre_section)

# fiche du fruit mangé, en tête de son onglet : nom, niveau, expérience
# vers le prochain palier et pouvoirs débloqués
func _construire_fiche_fruit(ids_fruit: Array[String], verrous_fruit: Array[Dictionary]) -> void:
	var encadre := PanelContainer.new()
	encadre.add_theme_stylebox_override("panel", FICHE_MENU)
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 6)
	var titre := Label.new()
	titre.text = Personnage.nom_fruit()
	titre.add_theme_font_size_override("font_size", 22)
	colonne.add_child(titre)
	var niveau := Personnage.niveau_fruit()
	var prochain := -1
	for verrou in verrous_fruit:
		var niveau_verrou := int(verrou.get("niveau", 0))
		if prochain < 0 or niveau_verrou < prochain:
			prochain = niveau_verrou
	var texte_infos := "Niveau du fruit : %d   •   Pouvoirs débloqués : %d / %d" % [
		niveau, ids_fruit.size(), ids_fruit.size() + verrous_fruit.size()]
	if prochain >= 0:
		texte_infos += "   •   prochain pouvoir au niveau %d du fruit" % prochain
	var infos := Label.new()
	infos.text = texte_infos
	colonne.add_child(infos)
	var texte_xp := Label.new()
	if prochain >= 0:
		var seuil_suivant := Personnage.seuil_xp_fruit(prochain)
		texte_xp.text = "Maîtrise · %d / %d XP" % [Personnage.fruit_xp, seuil_suivant]
		colonne.add_child(texte_xp)
		var barre := ProgressBar.new()
		barre.max_value = seuil_suivant
		barre.value = Personnage.fruit_xp
		barre.show_percentage = false
		colonne.add_child(barre)
		var aide := Label.new()
		aide.text = "Victoire contre des ennemis · +4 XP si un pouvoir a eu un effet, +6 XP avec deux pouvoirs différents."
		aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		colonne.add_child(aide)
	else:
		texte_xp.text = "Maîtrise maximale"
		colonne.add_child(texte_xp)
	if prochain >= 0 and Personnage.peut_tester_maitrise_fruit():
		var bouton_max := Button.new()
		bouton_max.text = "Développement · Tester l’éveil"
		bouton_max.pressed.connect(_monter_fruit_niveau_max)
		colonne.add_child(bouton_max)
	encadre.add_child(colonne)
	liste_sorts.add_child(encadre)

# bouton de la fiche du fruit : tous ses pouvoirs débloqués d'un coup,
# la fiche se reconstruit sur-le-champ
func _monter_fruit_niveau_max() -> void:
	Personnage.monter_fruit_niveau_max()
	maj_sorts()

# la rangée de sous-onglets des sorts : classe d'un côté, pouvoirs du
# fruit mangé de l'autre ; elle n'apparaît qu'avec un fruit dans
# l'estomac, sinon la liste de classe occupe tout l'onglet
func _construire_onglets_sorts() -> void:
	_rangee_onglets_sorts = HBoxContainer.new()
	_rangee_onglets_sorts.add_theme_constant_override("separation", 8)
	_btn_onglet_sorts_classe = Button.new()
	_btn_onglet_sorts_classe.text = "Sorts de classe"
	_btn_onglet_sorts_classe.toggle_mode = true
	_btn_onglet_sorts_classe.button_pressed = true
	_btn_onglet_sorts_classe.pressed.connect(_sur_onglet_sorts.bind("classe"))
	_btn_onglet_sorts_fruit = Button.new()
	_btn_onglet_sorts_fruit.text = "Fruit du démon"
	_btn_onglet_sorts_fruit.toggle_mode = true
	_btn_onglet_sorts_fruit.pressed.connect(_sur_onglet_sorts.bind("fruit"))
	_rangee_onglets_sorts.add_child(_btn_onglet_sorts_classe)
	_rangee_onglets_sorts.add_child(_btn_onglet_sorts_fruit)
	contenu_sorts.add_child(_rangee_onglets_sorts)
	contenu_sorts.move_child(_rangee_onglets_sorts, 0)

func _sur_onglet_sorts(vue: String) -> void:
	_vue_sorts = vue
	maj_sorts()

func _maj_onglets_sorts() -> void:
	if _rangee_onglets_sorts == null:
		return
	var a_fruit := Personnage.fruit_id != ""
	_rangee_onglets_sorts.visible = a_fruit
	if not a_fruit:
		_vue_sorts = "classe"
	_btn_onglet_sorts_classe.button_pressed = _vue_sorts == "classe"
	_btn_onglet_sorts_fruit.button_pressed = _vue_sorts == "fruit"

# barre de sorts : un bouton par emplacement ; les emplacements vides
# sont grisés, cliquer un sort placé le retire de la barre
func _construire_barre_sorts() -> void:
	var encadre := PanelContainer.new()
	encadre.add_theme_stylebox_override("panel", FICHE_MENU)
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 8)
	var titre_barre := Label.new()
	titre_barre.text = "Barre de sorts - %d / %d" % [
		Personnage.barre_sorts.size(), Personnage.TAILLE_BARRE_SORTS]
	titre_barre.add_theme_font_size_override("font_size", 22)
	colonne.add_child(titre_barre)
	var slots := HBoxContainer.new()
	slots.add_theme_constant_override("separation", 8)
	for i in Personnage.TAILLE_BARRE_SORTS:
		var id: String = Personnage.barre_sorts[i] if i < Personnage.barre_sorts.size() else ""
		var bouton := Button.new()
		bouton.custom_minimum_size = TAILLE_CASE_SORT
		if id != "" and Personnage.sorts.has(id):
			var sort: Dictionary = Personnage.sorts[id]
			bouton.icon = ICONES_SORTS.pour_sort(id, str(sort.get("type", "")))
			bouton.expand_icon = true
			bouton.tooltip_text = "%s\nCliquez pour retirer de la barre." % sort.get("nom", "Sort")
			bouton.pressed.connect(_on_retirer_sort_barre.bind(id))
		else:
			bouton.disabled = true
		slots.add_child(bouton)
	colonne.add_child(slots)
	encadre.add_child(colonne)
	liste_sorts.add_child(encadre)
	liste_sorts.move_child(encadre, 0)
	_barre_apercu = encadre

func _sur_barre_modifiee() -> void:
	if not fenetre.visible or section_actuelle != "sorts" or fiche_sorts.visible:
		_sorts_sales = true
		if fenetre.visible and fiche_sorts.visible:
			fiche_sorts.actualiser_actions()
		return
	if is_instance_valid(_barre_apercu):
		liste_sorts.remove_child(_barre_apercu)
		_barre_apercu.queue_free()
	var disponibles := Personnage.sorts_disponibles()
	for id: String in disponibles:
		if not _boutons_sorts.has(id):
			maj_sorts()
			return
	_construire_barre_sorts()
	for id: String in _boutons_sorts:
		_maj_action_sort(id, _boutons_sorts[id])

func _maj_action_sort(id: String, bouton: Button) -> void:
	var equipe := Personnage.sort_dans_barre(id)
	bouton.text = "Retirer de la barre" if equipe else "Ajouter à la barre"
	bouton.disabled = not equipe and Personnage.barre_sorts_pleine()
	bouton.accessibility_name = "%s — %s" % [Personnage.sorts[id]["nom"], bouton.text]

# carte d'un sort de la classe : nom, icône, infos, description et
# bouton de placement dans la barre de combat
func _construire_carte_sort(id: String, texte_verrou: String = "", hors_combat := false) -> void:
	if not Personnage.sorts.has(id):
		return
	var sort: Dictionary = Personnage.sorts[id]
	var encadre := PanelContainer.new()
	encadre.add_theme_stylebox_override("panel", FICHE_MENU)
	var boite := VBoxContainer.new()
	var entete := HBoxContainer.new()
	entete.add_theme_constant_override("separation", 10)
	var icone := TextureRect.new()
	var illustration: Texture2D = ILLUSTRATIONS_SORTS.get(sort.get("nom", ""))
	icone.texture = illustration if illustration != null else ICONES_SORTS.pour_sort(id, str(sort.get("type", "")))
	icone.custom_minimum_size = Vector2(128, 72) if illustration else Vector2(40, 40)
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var nom := Label.new()
	nom.text = str(sort.get("nom", "Sort"))
	nom.add_theme_font_size_override("font_size", 26)
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var btn_barre := Button.new()
	if hors_combat and texte_verrou.is_empty():
		_boutons_pouvoirs_fruit[id] = btn_barre
		btn_barre.pressed.connect(_on_utiliser_pouvoir_fruit.bind(id))
		_maj_bouton_pouvoir_fruit(id, btn_barre)
	elif texte_verrou.is_empty():
		_boutons_sorts[id] = btn_barre
		_maj_action_sort(id, btn_barre)
		btn_barre.pressed.connect(_basculer_sort_barre.bind(id))
	else:
		btn_barre.text = "Verrouillé"
		btn_barre.tooltip_text = texte_verrou
		btn_barre.disabled = true
		icone.modulate = Color(0.6, 0.6, 0.6)
	entete.add_child(icone)
	entete.add_child(nom)
	entete.add_child(btn_barre)
	var infos := Label.new()
	var texte_infos := ""
	if hors_combat:
		var pouvoir: Dictionary = Personnage.EFFETS_POUVOIRS_FRUIT.get(id, {})
		texte_infos = "Hors combat · Repos de %d min" % int(pouvoir.get("repos", 5))
	else:
		var portee := int(sort.get("portee", 0))
		var ciblage := str(sort.get("ciblage_fiche", "Portée %d" % portee if portee > 0 else "Sur soi"))
		var recharge := int(sort.get("recharge", 0))
		var texte_recharge := "Recharge %d tours" % recharge if recharge > 1 else "Sans recharge"
		texte_infos = "%s · %d PA · %s" % [ciblage, int(sort.get("cout_pa", 2)), texte_recharge]
		var degats := int(sort.get("degats", 0))
		if sort.has("degats_fiche"):
			texte_infos += " · Dégâts %s" % sort["degats_fiche"]
		elif degats > 0:
			texte_infos += " · Dégâts de base %d" % degats
		elif degats < 0:
			texte_infos += " · Soin de base %d PV" % absi(degats)
		if degats != 0 and str(sort.get("forme", "")) in ["croix", "barre", "losange", "ligne"]:
			var libelle := "Dégâts" if degats > 0 else "Soin"
			texte_infos += " · %s à %d %% sur les cibles secondaires" % [libelle, roundi(SORTS_CLASSE.PUISSANCE_SECONDAIRE * 100.0)]
		var stat_boost := Personnage.stat_booster_sort(sort)
		if not stat_boost.is_empty():
			texte_infos += " · %s +%d" % [stat_boost, roundi(Personnage.bonus_sort_actuel(sort))]
	infos.text = texte_infos
	infos.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var description := Label.new()
	var texte_description: String = str(sort.get("description", ""))
	if hors_combat:
		var pouvoir: Dictionary = Personnage.EFFETS_POUVOIRS_FRUIT.get(id, {})
		var bonus: Dictionary = pouvoir.get("buff", {})
		if not bonus.is_empty():
			var libelles: Array[String] = []
			for cle in bonus:
				libelles.append("+%d %s" % [int(bonus[cle]), LIBELLES_EFFETS.get(cle, cle)])
			texte_description += "\n%s pendant %d min." % [", ".join(libelles), int(pouvoir["duree"])]
	var effets: Array = sort.get("effets", [])
	var secondaires: Array = sort.get("effets_secondaires", effets)
	if effets != secondaires:
		texte_description += "\nCible principale · " + _texte_effets_sort(effets)
		texte_description += "\nCibles secondaires · " + _texte_effets_sort(secondaires)
	elif not effets.is_empty():
		texte_description += "\nEffets · " + _texte_effets_sort(effets)
	description.text = texte_description if texte_verrou.is_empty() else texte_description + "\n" + texte_verrou
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	boite.add_child(entete)
	boite.add_child(infos)
	boite.add_child(description)
	encadre.add_child(boite)
	liste_sorts.add_child(encadre)

func _maj_bouton_pouvoir_fruit(id: String, bouton: Button) -> void:
	var repos := Personnage.recharge_restante_pouvoir_fruit(id)
	bouton.tooltip_text = ""
	bouton.disabled = repos > 0 or Personnage._est_en_combat()
	if repos >= 60:
		bouton.text = "Repos · %d min" % ceili(repos / 60.0)
	elif repos > 0:
		bouton.text = "Repos · %d s" % repos
	elif bouton.disabled:
		bouton.text = "Disponible hors combat"
	else:
		bouton.text = "Utiliser"
		if id == "250":
			bouton.tooltip_text = "Le prochain clic sur la carte désigne le patient."

func _texte_effets_sort(effets: Array) -> String:
	var libelles: Array[String] = []
	for effet: Dictionary in effets:
		var id := int(effet["id"])
		var etat: Dictionary = Personnage.etats.get(id, {})
		var texte := "%s %d %%" % [etat.get("nom", "État %d" % id), roundi(float(effet["chance"]) * 100.0)]
		var valeur := float(effet["valeur"])
		var duree := maxi(int(effet["duree"]), 1)
		match id:
			2, 3:
				texte += " (%d dégâts par tour)" % roundi(valeur)
			5:
				texte += " (−%d PM)" % maxi(roundi(valeur), 1)
			8, 9:
				libelles.append(texte + " (%d case(s))" % int(valeur))
				continue
			12:
				texte += " (%d %% des PV max par tour)" % roundi(valeur * 100.0)
			6, 11, 13, 14, 15, 16, 17:
				texte += " (%d %%)" % roundi(valeur * 100.0)
		libelles.append(texte + " · %d tour%s" % [duree, "s" if duree > 1 else ""])
	return ", ".join(libelles) if not libelles.is_empty() else "Aucun état"

func _basculer_sort_barre(id: String) -> void:
	if Personnage.sort_dans_barre(id):
		Personnage.retirer_sort_barre(id)
	else:
		Personnage.ajouter_sort_barre(id)

func _on_retirer_sort_barre(id: String) -> void:
	Personnage.retirer_sort_barre(id)

# un pouvoir du fruit (hors barre, hors combat) se lance ici : on
# arme le ciblage puis on referme le menu, le patient se désigne d'un
# clic sur la carte
func _on_utiliser_pouvoir_fruit(id: String) -> void:
	var joueur := get_tree().current_scene.find_child("player", true, false) if get_tree().current_scene != null else null
	if joueur == null or not joueur.has_method("utiliser_pouvoir_fruit_menu"):
		return
	joueur.call("utiliser_pouvoir_fruit_menu", id)
	fermer()

func maj_quetes(_quest_id: String = "") -> void:
	if not fenetre.visible or section_actuelle != "quetes":
		return
	for enfant in liste_quetes.get_children():
		enfant.queue_free()
	# toutes les quêtes en cours s'affichent, y compris celles dont
	# l'objectif est atteint et qui attendent d'être rendues au PNJ
	var visibles: Array = []
	for id in QuestManager.quetes_actives:
		visibles.append(id)
	label_aucune_quete.visible = visibles.is_empty()
	(liste_quetes.get_parent() as ScrollContainer).visible = not visibles.is_empty()
	for id in visibles:
		var quest: Dictionary = QuestManager.get_quest(id)
		var encadre := PanelContainer.new()
		encadre.add_theme_stylebox_override("panel", FICHE_MENU)
		var boite := VBoxContainer.new()
		var titre_quete := Label.new()
		titre_quete.text = quest.titre
		titre_quete.add_theme_font_size_override("font_size", 24)
		boite.add_child(titre_quete)
		var ile := QuestManager.ile_de(id)
		if ile != "":
			var label_ile := Label.new()
			label_ile.text = "Île : %s" % ile
			label_ile.add_theme_font_size_override("font_size", 20)
			label_ile.add_theme_color_override("font_color", Color("#8ddce3"))
			boite.add_child(label_ile)
		var description := Label.new()
		description.text = quest.description
		description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var progression := Label.new()
		if QuestManager.est_prete(id):
			progression.text = "Prête à être validée !"
		elif QuestManager.nombre_etapes(id) > 1:
			var etape: int = QuestManager.etape_actuelle(id)
			progression.text = "Étape %d/%d : %s" % [etape + 1, QuestManager.nombre_etapes(id), QuestManager.texte_etape(id)]
		else:
			progression.text = "Progression : %d / %d" % [QuestManager.progression_etape(id), QuestManager.objectif_etape(id)]
		var btn_terminer := Button.new()
		btn_terminer.text = "Dév. · Terminer"
		btn_terminer.visible = OS.is_debug_build()
		btn_terminer.pressed.connect(_on_terminer_quete.bind(id))
		var btn_abandonner := Button.new()
		btn_abandonner.text = "Abandonner"
		btn_abandonner.pressed.connect(_on_abandonner_quete.bind(id))
		boite.add_child(description)
		boite.add_child(progression)
		var actions := HBoxContainer.new()
		actions.alignment = BoxContainer.ALIGNMENT_END
		actions.add_child(btn_terminer)
		actions.add_child(btn_abandonner)
		boite.add_child(actions)
		encadre.add_child(boite)
		liste_quetes.add_child(encadre)

func _on_terminer_quete(id: String) -> void:
	QuestManager.terminer_quete(id)

func _on_abandonner_quete(id: String) -> void:
	QuestManager.abandonner_quete(id)

func _libelle_type_inventaire(type_item: String) -> String:
	return LIBELLES_TYPES_INVENTAIRE.get(type_item, type_item.capitalize())

func _maj_categories_sac(ids: Array) -> void:
	var types: Array[String] = []
	for id: String in ids:
		var type_objet := str(Inventaire.details_objet(id).get("type", ""))
		if not types.has(type_objet):
			types.append(type_objet)
	types.sort_custom(func(a: String, b: String) -> bool:
		return _libelle_type_inventaire(a).naturalnocasecmp_to(_libelle_type_inventaire(b)) < 0)
	if _types_presents != types:
		_types_presents = types
		for bouton: Button in _boutons_categories.values():
			categories_sac.remove_child(bouton)
			bouton.queue_free()
		_boutons_categories.clear()
		for type_objet: String in types:
			var bouton := Button.new()
			bouton.text = _libelle_type_inventaire(type_objet)
			bouton.custom_minimum_size.y = 30.0
			bouton.add_theme_font_size_override("font_size", 15)
			bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			bouton.toggle_mode = true
			bouton.button_group = bouton_toutes_categories.button_group
			bouton.pressed.connect(_choisir_type_sac.bind(type_objet))
			categories_sac.add_child(bouton)
			_boutons_categories[type_objet] = bouton
		if _type_sac != null and not _boutons_categories.has(_type_sac):
			_type_sac = null

	var par_emplacement := not filtre_emplacement.is_empty()
	var bouton_actif := bouton_toutes_categories if _type_sac == null else _boutons_categories[_type_sac]
	bouton_actif.button_pressed = not par_emplacement
	case_portables.disabled = par_emplacement
	effacer_emplacement.visible = par_emplacement
	if par_emplacement:
		effacer_emplacement.text = "%s ×" % _libelle_emplacement_filtre(filtre_emplacement)


func _choisir_type_sac(type_objet: Variant) -> void:
	if _type_sac == type_objet and filtre_emplacement.is_empty():
		return
	_type_sac = type_objet
	filtre_emplacement = ""
	defilement_inventaire.scroll_vertical = 0
	maj_grille()


func _effacer_filtre_emplacement() -> void:
	filtre_emplacement = ""
	defilement_inventaire.scroll_vertical = 0
	maj_grille()
	var bouton_actif := bouton_toutes_categories if _type_sac == null else _boutons_categories[_type_sac]
	bouton_actif.grab_focus()


func _on_portables_toggle(coche: bool) -> void:
	filtre_portables = coche
	defilement_inventaire.scroll_vertical = 0
	maj_grille()

# frappe dans la recherche du sac : la grille suit immédiatement
func _on_recherche_sac(_texte: String) -> void:
	defilement_inventaire.scroll_vertical = 0
	maj_grille()

# true si l'objet est un équipement dont le niveau minimum est atteint
# (restriction de classe ignorée : une autre classe peut le mettre en arme2)
func _est_portable(id: String) -> bool:
	var details := Inventaire.details_objet(id)
	if Personnage.emplacement_equipement(str(details.get("type", "")), str(details.get("sous_type", ""))) == "":
		return false
	return int(details.get("niveau_min", 1)) <= Personnage.niveau

func _sur_inventaire_modifie() -> void:
	_grille_sale = true
	_wiki_a_actualiser = true
	if fenetre.visible and section_actuelle == "wiki":
		maj_wiki()
	if fenetre.visible and section_actuelle == "inventaire" and not _mise_a_jour_sac_prevue:
		_mise_a_jour_sac_prevue = true
		_rafraichir_sac.call_deferred()

func _rafraichir_sac() -> void:
	_mise_a_jour_sac_prevue = false
	if fenetre.visible and section_actuelle == "inventaire" and _grille_sale:
		maj_grille()
		maj_equipement()

func _objet_visible(id: String, filtre_nom: String) -> bool:
	if filtre_nom != "" and not Inventaire.nom_objet(id).to_lower().contains(filtre_nom):
		return false
	# filtre par emplacement (clic sur le paperdoll) : il prime sur la
	# catégorie et les portables, seuls les objets de cette place restent
	if filtre_emplacement != "":
		return _objet_pour_emplacement(id, filtre_emplacement)
	if filtre_portables and not _est_portable(id):
		return false
	return _type_sac == null or Inventaire.details_objet(id).get("type", "") == _type_sac

# l'objet peut-il prendre la place visée ? les catégories « arme » et
# « anneau » couvrent leurs deux emplacements (principal/secondaire,
# anneau1/anneau2) ; un emplacement de navire n'accepte que sa pièce
func _objet_pour_emplacement(id: String, emplacement: String) -> bool:
	if LIBELLES_EMPLACEMENTS_NAVIRE.has(emplacement):
		return Personnage.emplacement_navire(id) == emplacement.trim_suffix("2")
	if Personnage.emplacement_navire(id) != "":
		return false
	var details := Inventaire.details_objet(id)
	var cible := Personnage.emplacement_equipement(str(details.get("type", "")), str(details.get("sous_type", "")))
	if cible == "":
		return false
	if emplacement == "arme" or emplacement == "arme2":
		return cible == "arme"
	if emplacement == "anneau1" or emplacement == "anneau2":
		return cible == "anneau"
	return cible == emplacement

func maj_grille() -> void:
	_grille_sale = false
	var ids: Array = Inventaire.objets.keys()
	var filtre_nom := champ_recherche_sac.text.strip_edges().to_lower()
	_maj_categories_sac(ids)
	if _tri_par_rarete:
		# la plus haute rareté d'abord, égalité départagée par le nom
		ids.sort_custom(func(id_a: String, id_b: String) -> bool:
			var rang_a := _rang_rarete(id_a)
			var rang_b := _rang_rarete(id_b)
			if rang_a != rang_b:
				return rang_a > rang_b
			return Inventaire.nom_objet(id_a).naturalnocasecmp_to(Inventaire.nom_objet(id_b)) < 0)
	else:
		ids.sort_custom(func(id_a: String, id_b: String) -> bool:
			return Inventaire.nom_objet(id_a).naturalnocasecmp_to(Inventaire.nom_objet(id_b)) < 0)
	var cases_existantes: Dictionary = {}
	for enfant in grille.get_children():
		var id_existant := str(enfant.get_meta("item_id", ""))
		if id_existant != "":
			cases_existantes[id_existant] = enfant
	for id: String in ids:
		if not _objet_visible(id, filtre_nom):
			continue
		var details := Inventaire.details_objet(id)
		var quantite_objet: int = int(Inventaire.objets[id])
		var slot := cases_existantes.get(id) as PanelContainer
		if slot == null:
			slot = SCENE_CASE_INVENTAIRE.instantiate() as PanelContainer
			if slot == null:
				push_warning("Impossible de charger la case d'inventaire.")
				continue
			slot.theme_type_variation = _variation_rarete(int(details.get("id_rarete", 1)))
			slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			slot.focus_mode = Control.FOCUS_ALL
			slot.gui_input.connect(_on_slot_clique.bind(id, slot))
			slot.mouse_entered.connect(_animer_case.bind(slot, true))
			slot.mouse_exited.connect(_animer_case.bind(slot, false))
			grille.add_child(slot)
		else:
			cases_existantes.erase(id)
		grille.move_child(slot, grille.get_child_count() - 1)
		_maj_case_inventaire(slot, id, details, quantite_objet)
	for id_supprime in cases_existantes:
		var case_supprimee: Control = cases_existantes[id_supprime]
		grille.remove_child(case_supprimee)
		case_supprimee.queue_free()
	var grille_vide := grille.get_child_count() == 0
	defilement_inventaire.visible = not grille_vide
	label_vide.visible = grille_vide
	if filtre_nom != "" or filtre_emplacement != "":
		label_vide.text = "Aucun objet ne correspond aux filtres."
	elif filtre_portables:
		label_vide.text = "Aucun équipement portable à ton niveau."
	elif _type_sac != null:
		label_vide.text = "Aucun objet dans cette catégorie."
	else:
		label_vide.text = "Inventaire vide"
	_maj_monnaie_et_compteur()
	var detail_disponible := false
	if detail_id_courant != "" and Inventaire.objets.has(detail_id_courant):
		detail_disponible = _objet_visible(detail_id_courant, filtre_nom)
	if detail_id_courant != "" and Personnage.est_equipe(detail_id_courant) != "":
		detail_disponible = true
	if detail_disponible:
		maj_detail_item(detail_id_courant)
	else:
		maj_detail_aucun()

func _maj_case_inventaire(slot: PanelContainer, id: String, details: Dictionary, quantite_objet: int) -> void:
	slot.set_meta("item_id", id)
	slot.theme_type_variation = _variation_rarete(int(details.get("id_rarete", 1)))
	slot.accessibility_name = "%s ×%d" % [Inventaire.nom_objet(id), quantite_objet]
	slot.tooltip_text = "%s x%d\n%s" % [Inventaire.nom_objet(id), quantite_objet, str(details.get("description", ""))]
	var icone: TextureRect = slot.get_node("Boite/Icone")
	var nouvelle_icone := _icone_objet(details)
	if icone.texture != nouvelle_icone:
		icone.texture = nouvelle_icone
	var quantite: Label = slot.get_node("Boite/Quantite")
	quantite.text = "x%d" % quantite_objet
	var selection := slot.get_node("Boite/Selection") as Panel
	selection.visible = id == detail_id_courant

func _on_slot_clique(evenement: InputEvent, id: String, slot: PanelContainer) -> void:
	if _activation_case(evenement):
		maj_detail_item(id)
		_maj_selection_grille(id, true)
		_animer_case(slot, true)

func _maj_selection_grille(id: String, animer := false) -> void:
	for enfant in grille.get_children():
		var slot := enfant as PanelContainer
		var selection := slot.get_node("Boite/Selection") as Panel
		var est_selectionne := str(slot.get_meta("item_id", "")) == id and id != ""
		selection.visible = est_selectionne
		if est_selectionne and animer:
			selection.modulate.a = 0.0
			var tween := selection.create_tween()
			tween.tween_property(selection, "modulate:a", 1.0, 0.12)

func _animer_case(slot: PanelContainer, survol: bool) -> void:
	var cle := slot.get_instance_id()
	var precedent := _tweens_cases.get(cle) as Tween
	if precedent != null and precedent.is_running():
		precedent.kill()
	var couleur := Color(1.0, 0.93, 0.78, 1.0) if survol else Color.WHITE
	var tween := slot.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(slot, "modulate", couleur, 0.09)
	_tweens_cases[cle] = tween
	tween.finished.connect(_oublier_tween_case.bind(cle, tween))

func _oublier_tween_case(cle: int, tween: Tween) -> void:
	if _tweens_cases.get(cle) == tween:
		_tweens_cases.erase(cle)

func _activation_case(evenement: InputEvent) -> bool:
	return evenement.is_action_pressed("ui_accept") or (evenement is InputEventMouseButton and evenement.pressed and evenement.button_index == MOUSE_BUTTON_LEFT)

func maj_detail_item(id: String) -> void:
	detail_id_courant = id
	_maj_selection_grille(id)
	var details := Inventaire.details_objet(id)
	icone_detail.texture = _icone_objet(details)
	nom_detail.text = Inventaire.nom_objet(id)
	nom_detail.add_theme_color_override("font_color", (details["couleur_rarete"] as Color).darkened(0.48))
	var type_texte: String = details.get("type", "").capitalize()
	if details.get("sous_type", "") != "":
		type_texte += " | %s" % details["sous_type"].capitalize()
	if details.get("rarete", "") != "":
		type_texte += "\n%s" % details["rarete"]
	type_detail.text = type_texte
	type_detail.add_theme_color_override("font_color", (details["couleur_rarete"] as Color).darkened(0.48))
	description_detail.text = details.get("description", "")
	var texte_stats := _texte_stats(details)
	stats_detail.text = texte_stats
	stats_detail.visible = texte_stats != ""
	prix_detail.text = "Prix : %s Berry" % _formater_nombre(int(details.get("prix", 0)))
	_maj_bouton_equiper(details, id)
	_maj_bouton_utiliser(details)
	_maj_bouton_barre_objets(details)
	_maj_bouton_vendre(details)
	_maj_bouton_navire(details, id)

func maj_detail_aucun() -> void:
	detail_id_courant = ""
	_maj_selection_grille("")
	icone_detail.texture = null
	nom_detail.text = "Aucun objet sélectionné"
	nom_detail.remove_theme_color_override("font_color")
	type_detail.text = ""
	description_detail.text = "Cliquez sur un objet de l'inventaire pour voir ses détails."
	stats_detail.text = ""
	stats_detail.visible = false
	prix_detail.text = ""
	btn_equiper.visible = false
	btn_utiliser.hide()
	btn_manger_fruit.hide()
	btn_barre_objets.hide()
	btn_vendre.hide()
	btn_ouvrir_coffre.visible = false
	btn_ouvrir_tous.visible = false
	btn_navire.visible = false

# construit le paperdoll : portrait du personnage au centre, un slot
# cliquable par emplacement positionné sur le corps
func _creer_emplacements() -> void:
	for emplacement in TEXTES_EMPLACEMENTS:
		var nom_noeud: String = str(NOMS_NODES_EMPLACEMENTS[str(emplacement)])
		var slot: PanelContainer = silhouette.get_node_or_null(nom_noeud) as PanelContainer
		if slot == null:
			slot = SCENE_CASE_EQUIPEMENT.instantiate() as PanelContainer
			if slot == null:
				push_warning("Impossible de charger la case d'équipement : %s." % str(emplacement))
				continue
			slot.name = nom_noeud
			slot.position = POSITIONS_REPLI_EMPLACEMENTS[str(emplacement)]
			silhouette.add_child(slot)
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slot.focus_mode = Control.FOCUS_ALL
		slot.accessibility_name = TEXTES_EMPLACEMENTS[emplacement]
		slot.gui_input.connect(_on_emplacement_clique.bind(emplacement))
		var icone: TextureRect = slot.get_node("Contenu/Icone")
		var libelle: Label = slot.get_node("Contenu/Libelle")
		libelle.text = LABELS_COURTS_EMPLACEMENTS.get(emplacement, TEXTES_EMPLACEMENTS[emplacement])
		emplacements_ui[emplacement] = {"slot": slot, "icone": icone}

func _positionner_emplacements() -> void:
	if silhouette.size.x <= 0.0 or silhouette.size.y <= 0.0:
		return
	var nombre_rangees := maxi(EMPLACEMENTS_GAUCHE.size(), EMPLACEMENTS_DROIT.size())
	var hauteur_slots := TAILLE_CASE_EQUIP.y * nombre_rangees + ESPACEMENT_CASE_EQUIP * (nombre_rangees - 1)
	var debut_y := maxf((silhouette.size.y - hauteur_slots) * 0.5, 4.0)
	for index in EMPLACEMENTS_GAUCHE.size():
		_positionner_emplacement(EMPLACEMENTS_GAUCHE[index], 8.0, debut_y + index * (TAILLE_CASE_EQUIP.y + ESPACEMENT_CASE_EQUIP))
	for index in EMPLACEMENTS_DROIT.size():
		var x_droite := maxf(silhouette.size.x - TAILLE_CASE_EQUIP.x - 8.0, 8.0)
		_positionner_emplacement(EMPLACEMENTS_DROIT[index], x_droite, debut_y + index * (TAILLE_CASE_EQUIP.y + ESPACEMENT_CASE_EQUIP))
	var taille_portrait := Vector2(148, 148)
	portrait_equipement.position = Vector2((silhouette.size.x - taille_portrait.x) * 0.5, (silhouette.size.y - taille_portrait.y) * 0.5 - 8.0)
	portrait_equipement.size = taille_portrait

func _positionner_emplacement(emplacement: String, x: float, y: float) -> void:
	if not emplacements_ui.has(emplacement):
		return
	var slot: PanelContainer = emplacements_ui[emplacement]["slot"]
	slot.custom_minimum_size = TAILLE_CASE_EQUIP
	slot.position = Vector2(x, y)
	slot.size = TAILLE_CASE_EQUIP

# met à jour le bouton Équiper/Déséquiper selon l'objet affiché dans le détail
func _maj_bouton_equiper(details: Dictionary, id: String) -> void:
	var est_coffre := str(details.get("type", "")) == "coffre"
	btn_ouvrir_coffre.visible = est_coffre
	var nb_coffres := int(Inventaire.objets.get(id, 0))
	btn_ouvrir_tous.visible = est_coffre and nb_coffres >= 2
	if btn_ouvrir_tous.visible:
		btn_ouvrir_tous.text = "Tout ouvrir (x%d)" % mini(nb_coffres, LOT_OUVERTURE_MAX)
	var est_fruit := str(details.get("type", "")) == "fruit_demon"
	btn_manger_fruit.visible = est_fruit
	if est_fruit:
		if Personnage._est_en_combat():
			btn_manger_fruit.text = "Disponible hors combat"
			btn_manger_fruit.disabled = true
		elif Personnage.fruit_id != "":
			btn_manger_fruit.text = "Fruit déjà mangé"
			btn_manger_fruit.disabled = true
		else:
			btn_manger_fruit.text = "Manger le fruit"
			btn_manger_fruit.disabled = false
	var equipable := Personnage.emplacement_equipement(str(details.get("type", "")), str(details.get("sous_type", ""))) != ""
	btn_equiper.visible = equipable
	if not equipable:
		return
	var emplacement_equipe: String = Personnage.est_equipe(id)
	btn_equiper.text = "Déséquiper" if emplacement_equipe != "" else "Équiper"
	var niveau_suffisant := int(details.get("niveau_min", 1)) <= Personnage.niveau
	btn_equiper.disabled = emplacement_equipe == "" and not niveau_suffisant

# équipe d'un coup le meilleur objet atteignable de chaque emplacement
# puis rafraîchit silhouette, grille et détail
func _on_auto_equipement() -> void:
	var changements := Personnage.equiper_les_meilleurs()
	if changements > 0:
		avertir("%d emplacement(s) optimisé(s)." % changements)
	else:
		avertir("Équipement déjà au mieux de ton inventaire.")
	maj_grille()
	maj_equipement()
	_maj_resume_personnage()
	maj_detail_aucun()

func _on_bouton_equiper() -> void:
	if detail_id_courant == "":
		return
	var emplacement_equipe: String = Personnage.est_equipe(detail_id_courant)
	if emplacement_equipe != "":
		Personnage.desequiper(emplacement_equipe)
	else:
		Personnage.equiper(detail_id_courant)
	maj_equipement()
	maj_detail_item(detail_id_courant)

func _maj_bouton_utiliser(details: Dictionary) -> void:
	if btn_utiliser == null:
		return
	var consommable := str(details.get("type", "")) == "consumable"
	btn_utiliser.visible = consommable
	if not consommable:
		return
	var effets: Dictionary = details.get("effets", {})
	btn_utiliser.text = "Réattribuer les points" if bool(effets.get(Personnage.EFFET_REATTRIBUTION, false)) else "Utiliser"
	btn_utiliser.disabled = effets.is_empty()

# met à jour le bouton de la barre d'objets selon l'objet affiché :
# visible pour les consommables, il place ou retire l'objet de la barre
func _maj_bouton_barre_objets(details: Dictionary) -> void:
	if btn_barre_objets == null:
		return
	var consommable := str(details.get("type", "")) == "consumable"
	btn_barre_objets.visible = consommable
	if not consommable:
		return
	if detail_id_courant != "" and Personnage.objet_dans_barre(detail_id_courant):
		btn_barre_objets.text = "Retirer de la barre d'objets"
		btn_barre_objets.disabled = false
	else:
		btn_barre_objets.text = "Placer dans la barre d'objets"
		btn_barre_objets.disabled = Personnage.barre_objets_pleine()

# vente directe d'une unité à la moitié du prix de base
func _maj_bouton_vendre(details: Dictionary) -> void:
	var possedes := int(Inventaire.objets.get(detail_id_courant, 0))
	var demi_prix := int(details.get("prix", 0)) / 2
	btn_vendre.visible = possedes > 0 and demi_prix >= 1
	if btn_vendre.visible:
		btn_vendre.text = "Vendre · %d Berry" % demi_prix
		btn_vendre.tooltip_text = "Vend une unité, moitié du prix de base."

func _on_bouton_vendre() -> void:
	if detail_id_courant == "":
		return
	var details := Inventaire.details_objet(detail_id_courant)
	var restants := int(Inventaire.objets.get(detail_id_courant, 0))
	var demi_prix := int(details.get("prix", 0)) / 2
	if restants <= 0 or demi_prix < 1:
		return
	var nom := Inventaire.nom_objet(detail_id_courant)
	Inventaire.retirer_objet(detail_id_courant, 1)
	Personnage.ajouter_berry(demi_prix)
	if restants == 1:
		Personnage.filtrer_barre_objets()
		maj_detail_aucun()
	else:
		maj_detail_item(detail_id_courant)
	prix_detail.text = "+%d Berry — %s vendu." % [demi_prix, nom]

# place le consommable sélectionné dans la barre d'objets du HUD (ou
# le retire s'il y figure déjà) ; la barre se gère ensuite au clic et
# aux touches 1-0 comme celle des sorts
func _on_bouton_barre_objets() -> void:
	if detail_id_courant == "":
		return
	var id := detail_id_courant
	if Personnage.objet_dans_barre(id):
		Personnage.retirer_objet_barre(id)
	else:
		if not Personnage.ajouter_objet_barre(id):
			avertir("La barre d'objets est pleine (%d emplacements)." % [
				Personnage.TAILLE_BARRE_OBJETS])
			return
	maj_detail_item(id)

# utilise le consommable sélectionné dans le détail : applique ses effets
# (points de vie restaurés, bonus temporaires) et le retire de
# l'inventaire
func _on_bouton_utiliser() -> void:
	if detail_id_courant == "":
		return
	var id := detail_id_courant
	var effets: Dictionary = Inventaire.details_objet(id).get("effets", {})
	if bool(effets.get(Personnage.EFFET_REATTRIBUTION, false)):
		_confirmer_reattribution(id)
		return
	_utiliser_consommable(id)

func _confirmer_reattribution(id: String) -> void:
	var points := Personnage.points_recuperables()
	if points == 0:
		avertir("Tu n’as aucun point investi à récupérer.")
		return
	var dialogue := ConfirmationDialog.new()
	dialogue.title = "Réattribuer tes points"
	var unite := "point" if points == 1 else "points"
	dialogue.dialog_text = (
		"Utiliser un parchemin pour récupérer %d %s de caractéristique à redistribuer ?" % [points, unite]
	)
	dialogue.ok_button_text = "Utiliser le parchemin"
	dialogue.cancel_button_text = "Annuler"
	dialogue.confirmed.connect(func(): _utiliser_consommable.call_deferred(id))
	dialogue.visibility_changed.connect(func() -> void:
		if not dialogue.visible:
			dialogue.queue_free())
	add_child(dialogue)
	dialogue.popup_centered()

func _utiliser_consommable(id: String) -> void:
	var nom := Inventaire.nom_objet(id)
	var details := Inventaire.details_objet(id)
	var effets: Dictionary = details.get("effets", {})
	var soin := int(effets.get("heal", 0))
	var points_avant := Personnage.points_statistique
	var message := Personnage.utiliser_objet(id)
	maj_grille()
	if detail_id_courant == id:
		if Inventaire.objets.has(id):
			maj_detail_item(id)
		else:
			maj_detail_aucun()
	if message != "":
		avertir(message)
		return
	var info := AcceptDialog.new()
	info.title = "%s consommé !" % nom
	var texte := "Ses bonus sont actifs temporairement."
	if bool(effets.get(Personnage.EFFET_REATTRIBUTION, false)):
		points_en_attente.clear()
		maj_personnage()
		var points_rendus := Personnage.points_statistique - points_avant
		var unite := "point" if points_rendus == 1 else "points"
		texte = "%d %s à redistribuer dans l’onglet Personnage." % [points_rendus, unite]
	elif soin > 0:
		texte = "Tu récupères %d points de vie." % soin
	elif effets.has(Personnage.EFFET_DOUBLE_COMBAT):
		texte = "La tablette s'est brisée en une bénédiction : prochain combat gagné, XP et Berry doublés !"
	# carte au trésor : la croix est plantée, la chasse commence
	if str(details.get("sous_type", "")) == "carte_tresor":
		texte = "Une croix marque un trésor sur la carte du monde. File la déterrer !"
	info.dialog_text = texte
	add_child(info)
	info.popup_centered()
	info.visibility_changed.connect(func() -> void:
		if not info.visible:
			info.queue_free())

# mange le fruit du démon sélectionné dans le détail — action définitive
# (un seul fruit par personnage), d'où l'écran de confirmation ; les
# pouvoirs débloqués apparaissent dans la barre et l'onglet Sorts
func _on_bouton_manger_fruit() -> void:
	if detail_id_courant == "" or Personnage.fruit_id != "":
		return
	var details := Inventaire.details_objet(detail_id_courant)
	if str(details.get("type", "")) != "fruit_demon":
		return
	var id_fruit := detail_id_courant
	var dialogue := ConfirmationDialog.new()
	dialogue.title = "Manger le fruit"
	dialogue.dialog_text = "Manger %s est définitif. Un personnage peut manger un seul fruit.\n\nTu retrouveras ses premiers pouvoirs et ses paliers de maîtrise dans l’onglet Sorts." % Inventaire.nom_objet(id_fruit)
	dialogue.ok_button_text = "Manger"
	dialogue.cancel_button_text = "Attendre"
	dialogue.confirmed.connect(_confirmer_manger_fruit.bind(id_fruit))
	add_child(dialogue)
	dialogue.popup_centered()
	dialogue.visibility_changed.connect(func() -> void:
		if not dialogue.visible:
			dialogue.queue_free())

func _confirmer_manger_fruit(id_fruit: String) -> void:
	var message := Personnage.manger_fruit(id_fruit)
	if message != "":
		avertir(message)
		return
	maj_grille()
	maj_detail_aucun()
	maj_sorts()
	var info := AcceptDialog.new()
	info.title = "Fruit mangé !"
	info.dialog_text = "Tes premiers pouvoirs sont disponibles dans l’onglet Sorts. Les suivants se débloquent avec la maîtrise."
	add_child(info)
	info.popup_centered()
	info.visibility_changed.connect(func() -> void:
		if not info.visible:
			info.queue_free())

# petite fenêtre d'information bloquante
func avertir(texte: String) -> void:
	var info := AcceptDialog.new()
	info.title = "Attention"
	info.dialog_text = texte
	add_child(info)
	info.popup_centered()
	info.visibility_changed.connect(func() -> void:
		if not info.visible:
			info.queue_free())


func _on_bouton_ouvrir_coffre() -> void:
	if detail_id_courant == "":
		return
	var details := Inventaire.details_objet(detail_id_courant)
	if str(details.get("type", "")) != "coffre":
		return
	var rarete := Coffres.rarete_depuis_sous_type(str(details.get("sous_type", "")))
	if rarete == 0:
		return
	# état temporaire dans Coffres : même logique que les coffres de la carte
	var id_coffre := "inventaire_%s_%d" % [detail_id_courant, randi()]
	var contenu := Coffres.ouvrir(id_coffre, rarete)
	Inventaire.retirer_objet(detail_id_courant, 1)
	var ui := get_tree().get_first_node_in_group("coffres_ui")
	if ui != null:
		fermer()
		ui.ouvrir_contenu("Coffre %s" % str(details.get("sous_type", "commun")).to_lower(), id_coffre, contenu, rarete)

# ouvre d'un coup tous les exemplaires du coffre sélectionné : ils sont
# consommés, le loot de chaque coffre est tiré et regroupé dans la fenêtre
func _on_bouton_ouvrir_tous() -> void:
	if detail_id_courant == "":
		return
	var details := Inventaire.details_objet(detail_id_courant)
	if str(details.get("type", "")) != "coffre":
		return
	var rarete := Coffres.rarete_depuis_sous_type(str(details.get("sous_type", "")))
	if rarete == 0:
		return
	var nombre := int(Inventaire.objets.get(detail_id_courant, 0))
	if nombre < 2:
		return
	# plafond d'ouverture groupée : au-delà, la fenêtre de butin créerait
	# trop de lignes d'un coup et ferait ramer voire crash le jeu
	var lot := mini(nombre, LOT_OUVERTURE_MAX)
	# état temporaire unique : une section pour tout le lot
	var id_coffre := "inventaire_%s_%d" % [detail_id_courant, randi()]
	var contenu := Coffres.ouvrir_lot(id_coffre, rarete, lot)
	Inventaire.retirer_objet(detail_id_courant, lot)
	var ui := get_tree().get_first_node_in_group("coffres_ui")
	if ui != null:
		fermer()
		ui.ouvrir_contenu(
			"Coffres %s (x%d)" % [str(details.get("sous_type", "commun")).to_lower(), lot],
			id_coffre, contenu, rarete)

# debug : crédite un million de Berry pour tester la boutique
func _on_debug_berry() -> void:
	Personnage.ajouter_berry(1_000_000)

func _on_emplacement_clique(evenement: InputEvent, emplacement: String) -> void:
	if not _activation_case(evenement):
		return
	# un clic filtre la grille sur ce qui peut prendre cette place,
	# un second clic la lève ; le papier équipé s'affiche toujours
	if filtre_emplacement == emplacement:
		filtre_emplacement = ""
	else:
		filtre_emplacement = emplacement
	maj_grille()
	var id: String = Personnage.equipement.get(emplacement, "")
	if id != "":
		maj_detail_item(id)

# rafraîchit les emplacements du paperdoll (icône, cadre de rareté, tooltip)
func maj_equipement() -> void:
	for emplacement in emplacements_ui:
		var id: String = Personnage.equipement.get(emplacement, "")
		var infos: Dictionary = emplacements_ui[emplacement]
		var slot: PanelContainer = infos["slot"]
		var icone: TextureRect = infos["icone"]
		if id == "":
			slot.theme_type_variation = ""
			icone.texture = ICONES_EMPLACEMENTS[emplacement] as Texture2D
			slot.tooltip_text = TEXTES_EMPLACEMENTS[emplacement]
		else:
			var details := Inventaire.details_objet(id)
			slot.theme_type_variation = _variation_rarete(int(details.get("id_rarete", 1)))
			icone.texture = _icone_objet(details)
			slot.tooltip_text = "%s\n(%s)" % [Inventaire.nom_objet(id), TEXTES_EMPLACEMENTS[emplacement]]
	_maj_resume_personnage()
	_maj_monnaie_et_compteur()

# libellés français des effets stockés dans effects_json
const LIBELLES_EFFETS := {
	"attack": "Attaque", "defense": "Défense", "speed": "Vitesse d’exploration", "heal": "Soin",
	"vie": "Vie", "health": "Vie", "vitalite": "Vitalité", "sagesse": "Sagesse",
	"force": "Force", "intelligence": "Intelligence", "chance": "Précision",
	"agilite": "Vitesse",
}

func _texte_stats(details: Dictionary) -> String:
	var lignes: Array[String] = []
	var effets: Dictionary = details.get("effets", {})
	for cle in effets:
		var libelle: String = LIBELLES_EFFETS.get(cle, str(cle).capitalize())
		lignes.append("%s : %+d" % [libelle, int(effets[cle])])
	if int(details.get("niveau_min", 1)) > 1:
		lignes.append("Niveau requis : %d" % details["niveau_min"])
	return "\n".join(PackedStringArray(lignes))

# cadre de slot coloré selon la rareté (variations du thème parchemin)
func _variation_rarete(id_rarete: int) -> String:
	match id_rarete:
		2:
			return "RareSlot"
		3:
			return "EpicSlot"
		4, 6:
			return "LegendarySlot"
		5:
			return "UncommonSlot"
		_:
			return "CommonSlot"

# icône de l'objet : icone_path de la base si le fichier existe,
# sinon une icône par défaut selon le type de l'objet
const ICONE_DEFAUT := "res://addons/pixel_ui_fantasy/icons/chest.png"
const ICONES_PAR_TYPE := {
	"arme": "res://addons/pixel_ui_fantasy/icons/sword.png",
	"armure": "res://addons/pixel_ui_fantasy/icons/shield.png",
	"accessoire": "res://addons/pixel_ui_fantasy/icons/gem.png",
	"consumable": "res://addons/pixel_ui_fantasy/icons/potion_red.png",
	"ressource": "res://addons/pixel_ui_fantasy/icons/scroll.png",
}

func _icone_objet(details: Dictionary) -> Texture2D:
	var chemin: String = details.get("chemin_icone", "")
	if chemin == "" or not ResourceLoader.exists(chemin):
		chemin = ICONES_PAR_TYPE.get(details.get("type", "").to_lower(), ICONE_DEFAUT)
	if _cache_icones_objets.has(chemin):
		return _cache_icones_objets[chemin] as Texture2D
	var icone := load(chemin) as Texture2D
	if icone != null:
		_cache_icones_objets[chemin] = icone
	return icone

# --- Wiki des objets : liste complete, details seulement si deja rencontres ---

const ICONE_CADENAS := "res://addons/pixel_ui_fantasy/icons/lock.png"

# types proposés par le filtre du wiki ; "" = tous les types
const ID_ENCYCLOPEDIE_FRUITS := "950"

# l'encyclopédie des fruits du démon est-elle dans l'inventaire ?
func _encyclopedie_fruits_possedee() -> bool:
	return Inventaire.objets.has(ID_ENCYCLOPEDIE_FRUITS)

var types_wiki: Array = [""]
# objet affiché dans la fiche du wiki (cible du bouton debug "Donner x5")
var id_wiki_courant := ""

# remplit le filtre de types avec les types réellement présents en base
func _selectionner_objet_wiki(index: int) -> void:
	maj_detail_wiki(str(liste_wiki.get_item_metadata(index)))

func _peupler_types_wiki() -> void:
	option_type_wiki.clear()
	types_wiki = [""]
	option_type_wiki.add_item("Tous")
	var exclure_fruits := "" if _encyclopedie_fruits_possedee() else " AND type != 'fruit_demon'"
	for ligne in BaseDonnees.lire(
		"SELECT DISTINCT type FROM items WHERE is_active = 1" + exclure_fruits + " ORDER BY type;"):
		var type_item := str(ligne["type"])
		types_wiki.append(type_item)
		option_type_wiki.add_item(_libelle_type_inventaire(type_item))
	option_type_wiki.select(0)

func maj_wiki() -> void:
	var montrer_fruits := _encyclopedie_fruits_possedee()
	if _catalogue_wiki.is_empty() or montrer_fruits != _fruit_wiki_visible:
		var ancien_type: String = str(types_wiki[option_type_wiki.selected]) if option_type_wiki.selected >= 0 else ""
		_fruit_wiki_visible = montrer_fruits
		_peupler_types_wiki()
		option_type_wiki.select(maxi(0, types_wiki.find(ancien_type)))
		_catalogue_wiki = BaseDonnees.lire("SELECT id, name, type FROM items WHERE is_active = 1 ORDER BY id;").duplicate()
	_wiki_a_actualiser = false
	liste_wiki.clear()
	var type_choisi := str(types_wiki[option_type_wiki.selected]) if option_type_wiki.selected >= 0 else ""
	var filtre := champ_recherche.text.strip_edges().to_lower()
	var connus := 0
	var affiches := 0
	var index_actuel := -1
	for ligne: Dictionary in _catalogue_wiki:
		var est_fruit := str(ligne["type"]) == "fruit_demon"
		if est_fruit and not montrer_fruits:
			continue
		var nom_item := str(ligne["name"])
		if type_choisi != "" and type_choisi != str(ligne["type"]):
			continue
		if not filtre.is_empty() and not nom_item.to_lower().contains(filtre):
			continue
		var id := str(ligne["id"])
		var index := liste_wiki.add_item(nom_item)
		liste_wiki.set_item_metadata(index, id)
		if id == id_wiki_courant:
			index_actuel = index
		# ressources et fruits révélés : jamais de cadenas sur elles
		var est_ressource := str(ligne["type"]) == "ressource"
		if Inventaire.est_connu(id) or est_fruit or est_ressource:
			connus += 1
		else:
			liste_wiki.set_item_icon(index, preload(ICONE_CADENAS))
		affiches += 1
	var prefixe := ""
	if type_choisi != "":
		prefixe = "Type : %s | " % type_choisi.capitalize()
	if filtre == "":
		compteur_wiki.text = prefixe + "Objets découverts : %d / %d" % [connus, affiches]
	elif affiches > 0:
		compteur_wiki.text = prefixe + "Recherche : %d objet(s) | %d découvert(s)" % [affiches, connus]
	else:
		compteur_wiki.text = prefixe + "Aucun objet ne correspond à « %s »" % filtre
	if index_actuel >= 0:
		liste_wiki.select(index_actuel)
		_selectionner_objet_wiki(index_actuel)
	else:
		maj_detail_aucun_wiki()

func maj_detail_wiki(id: String) -> void:
	id_wiki_courant = id
	nom_wiki.text = Inventaire.nom_objet(id)
	nom_wiki.remove_theme_color_override("font_color")
	type_wiki.remove_theme_color_override("font_color")
	var details := Inventaire.details_objet(id)
	var est_fruit := str(details.get("type", "")) == "fruit_demon"
	btn_donner_item_wiki.visible = Personnage.peut_tester_maitrise_fruit() if est_fruit else OS.is_debug_build()
	# l'encyclopédie des fruits du démon révèle leur fiche sans rencontre
	var fruit_revele := est_fruit and _encyclopedie_fruits_possedee()
	# les ressources sont des repères de terrain : leur fiche est
	# publique dès le départ
	var ressource_revelee := str(details.get("type", "")) == "ressource"
	if not Inventaire.est_connu(id) and not fruit_revele and not ressource_revelee:
		icone_wiki.texture = load(ICONE_CADENAS)
		type_wiki.text = ""
		description_wiki.text = "Objet non encore rencontré. Ses caractéristiques apparaîtront quand vous le trouverez."
		stats_wiki.text = ""
		prix_wiki.text = ""
		return
	icone_wiki.texture = _icone_objet(details)
	nom_wiki.add_theme_color_override("font_color", (details["couleur_rarete"] as Color).darkened(0.48))
	var type_texte: String = details.get("type", "").capitalize()
	if details.get("sous_type", "") != "":
		type_texte += " | %s" % details["sous_type"].capitalize()
	if details.get("rarete", "") != "":
		type_texte += "\n%s" % details["rarete"]
	type_wiki.text = type_texte
	type_wiki.add_theme_color_override("font_color", (details["couleur_rarete"] as Color).darkened(0.48))
	description_wiki.text = details.get("description", "")
	var texte_stats := _texte_stats(details)
	# l'encyclopédie dresse aussi la liste des pouvoirs du fruit
	if fruit_revele:
		var pouvoirs := _pouvoirs_fruit(id)
		if not pouvoirs.is_empty():
			var texte_pouvoirs := "Pouvoirs : %s" % " ; ".join(pouvoirs)
			texte_stats = (texte_pouvoirs + "\n" + texte_stats) if texte_stats != "" else texte_pouvoirs
	stats_wiki.text = texte_stats
	stats_wiki.visible = texte_stats != ""
	# pour une ressource, la fiche dit où la récupérer : points de
	# récolte des zones et ennemis qui la laisse tomber
	if ressource_revelee:
		var sources := _sources_ressource(id)
		if sources != "":
			var texte_sources := "Récupération : %s" % sources
			stats_wiki.text = (texte_stats + "\n" + texte_sources) if texte_stats != "" else texte_sources
			stats_wiki.show()
	prix_wiki.text = "Prix : %d Berry" % int(details.get("prix", 0))

# --- sources des ressources (wiki) ---

# scènes qui portent des points de récolte : leurs nœuds « point_fushia »
# avec une propriété `objet` non vide donnent des ressources
const SCENES_RECOLTE := [
	"res://scenes/fushia_decors.tscn",
	"res://scenes/alabasta.tscn",
	"res://scenes/baratie.tscn",
	"res://scenes/coco_village.tscn",
	"res://scenes/drum.tscn",
	"res://scenes/ile_celeste.tscn",
	"res://scenes/little_garden.tscn",
	"res://scenes/loguetown.tscn",
	"res://scenes/mont_corvo.tscn",
	"res://scenes/orange_town.tscn",
	"res://scenes/reverse_mountain.tscn",
	"res://scenes/shells_town.tscn",
	"res://scenes/syrup_village.tscn",
	"res://scenes/whisky_peak.tscn",
	"res://scenes/zou.tscn",
]

# id d'item -> [nom de zone] : rempli une fois au premier wiki ouvert
static var _recoltes_par_item: Dictionary = {}

# nom lisible d'une scène de récolte ("mont_corvo" → "Mont Corvo") :
# underscores en espaces, première lettre capitale
func _nom_zone_recolte(chemin_scene: String) -> String:
	var base := chemin_scene.get_file().get_basename()
	base = base.replace("_decors", "").replace("_", " ")
	return base.capitalize()

# relit les scènes de récolte une fois par session : pour chaque
# nœud porteur d'un objet, la zone offre cet id
func _recenser_recoltes() -> void:
	if not _recoltes_par_item.is_empty():
		return
	for chemin in SCENES_RECOLTE:
		if not ResourceLoader.exists(chemin):
			continue
		var scene := load(chemin) as PackedScene
		if scene == null:
			continue
		var zone := _nom_zone_recolte(chemin)
		var etat := scene.get_state()
		for index_noeud in range(etat.get_node_count()):
			for index_propriete in range(etat.get_node_property_count(index_noeud)):
				if etat.get_node_property_name(index_noeud, index_propriete) != &"objet":
					continue
				var id_objet := str(etat.get_node_property_value(index_noeud, index_propriete))
				if not id_objet.is_valid_int() or id_objet == "":
					break
				if not _recoltes_par_item.has(id_objet):
					_recoltes_par_item[id_objet] = []
				var zones: Array = _recoltes_par_item[id_objet]
				if not zones.has(zone):
					zones.append(zone)

# phrase « où récupérer » d'une ressource : zones de récolte et
# ennemis qui la laissent tomber ; "" si rien de connu
func _sources_ressource(id: String) -> String:
	var fragments: Array[String] = []
	_recenser_recoltes()
	var zones: Array = _recoltes_par_item.get(id, [])
	if not zones.is_empty():
		zones.sort()
		fragments.append("récolte à %s" % " ; ".join(PackedStringArray(zones)))
	if BaseDonnees.disponible and id.is_valid_int():
		var butins: Array[String] = []
		for ligne in BaseDonnees.lire(
			"SELECT DISTINCT entity_name FROM drop_rates WHERE item_id = %d AND is_active = 1;" % int(id)):
			butins.append(str(ligne["entity_name"]))
		if not butins.is_empty():
			butins.sort()
			fragments.append("butin de : %s" % " ; ".join(butins))
	return " | ".join(fragments)

func _pouvoirs_fruit(id_fruit: String) -> Array[String]:
	var pouvoirs: Array[String] = []
	if not BaseDonnees.disponible or not id_fruit.is_valid_int():
		return pouvoirs
	for ligne in BaseDonnees.lire(
		"SELECT skill_id FROM fruit_skills WHERE fruit_item_id = %d ORDER BY unlock_level, skill_id;" % id_fruit.to_int()):
		var id := str(ligne["skill_id"])
		var sort: Dictionary = Personnage.sorts.get(id, {})
		if sort.is_empty():
			continue
		var details := "hors combat" if Personnage.POUVOIRS_FRUIT_MENU.has(id) else "%d PA" % int(sort["cout_pa"])
		pouvoirs.append("%s (%s)" % [sort["nom"], details])
	return pouvoirs

func maj_detail_aucun_wiki() -> void:
	icone_wiki.texture = null
	nom_wiki.text = "Sélectionnez un objet"
	nom_wiki.remove_theme_color_override("font_color")
	type_wiki.text = ""
	description_wiki.text = ""
	stats_wiki.text = ""
	prix_wiki.text = ""
	id_wiki_courant = ""
	btn_donner_item_wiki.visible = false

# debug : ajoute 5 exemplaires de l'objet affiché dans la fiche du wiki
func _on_donner_item_wiki() -> void:
	if OS.is_debug_build() and id_wiki_courant != "":
		var id := id_wiki_courant
		if Inventaire.details_objet(id).get("type", "") == "fruit_demon" and not Personnage.peut_tester_maitrise_fruit():
			return
		if id in [MARITIME.ITEM_TROIS_AIGUILLES, MARITIME.ITEM_CADRE]:
			var destinations: Array[String] = []
			destinations.assign(MARITIME.PORTS.keys().slice(0, 3 if id == MARITIME.ITEM_TROIS_AIGUILLES else 4))
			id = MARITIME.fusion(destinations)
		Inventaire.ajouter_objet(id, 5)
		description_wiki.text = "Debug : %s x5 ajouté à l'inventaire" % Inventaire.nom_objet(id)

# --- Métiers et artisanat ---

var metier_affiche := ""

# seul le métier du personnage est affiché dans l'onglet
func maj_metiers() -> void:
	if not Personnage.metiers.is_empty():
		metier_affiche = str(Personnage.metiers.keys()[0])
	else:
		metier_affiche = ""
	if metier_affiche != "":
		afficher_metier(metier_affiche)
		return
	nom_metier.text = "Aucun métier"
	desc_metier.text = "Un métier unique est accordé à la création du personnage."
	xp_metier.text = ""
	titre_recettes.visible = false
	for enfant in liste_recettes.get_children():
		enfant.queue_free()
	if liste_ameliorations != null:
		for enfant in liste_ameliorations.get_children():
			enfant.queue_free()

func afficher_metier(id_profession: String) -> void:
	metier_affiche = id_profession
	var infos: Dictionary = Personnage.professions().get(id_profession, {})
	nom_metier.text = str(infos.get("nom", "-"))
	desc_metier.text = str(infos.get("description", ""))
	if not Personnage.a_portee_atelier(id_profession):
		desc_metier.text += "\n\nPour fabriquer ou améliorer des objets, rejoins un établi de ton métier à bord ou à Loguetown."
	if not Personnage.a_metier(id_profession):
		xp_metier.text = "Métier non choisi - un seul métier est accordé à la création du personnage."
		titre_recettes.visible = false
		for enfant in liste_recettes.get_children():
			enfant.queue_free()
		for enfant in liste_ameliorations.get_children():
			enfant.queue_free()
		return
	titre_recettes.visible = true
	var donnees: Dictionary = Personnage.metiers[id_profession]
	xp_metier.text = "Niveau %d - %d / %d XP" % [
		Personnage.niveau_metier(id_profession),
		int(donnees["xp"]),
		Personnage.xp_prochain_niveau_metier(id_profession),
	]
	# l'atelier affiche la vue choisie : recettes de craft ou établi
	# d'amélioration des objets de la spécialité du métier
	if _onglet_metiers == "ameliorations":
		titre_recettes.text = "Améliorations (+20%% par niveau, max %d)" % Personnage.AMELIORATION_MAX
		liste_recettes.visible = false
		liste_ameliorations.visible = true
		_construire_ameliorations()
	else:
		titre_recettes.text = _titre_recettes_initial
		liste_recettes.visible = true
		liste_ameliorations.visible = false
		_construire_recettes(id_profession)

# --- onglets de l'atelier du métier : Recettes et Améliorations ---

var _onglet_metiers := "recettes"
var _titre_recettes_initial := "Recettes"
var _btn_onglet_recettes: Button
var _btn_onglet_ameliorations: Button
var liste_ameliorations: VBoxContainer

# construit une fois la rangée d'onglets (entre l'XP du métier et le
# titre) et la colonne des améliorations, jumelle de la liste des
# recettes dans le même défilement
func _construire_onglets_metiers() -> void:
	var colonne := xp_metier.get_parent()
	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 8)
	_titre_recettes_initial = titre_recettes.text
	_btn_onglet_recettes = Button.new()
	_btn_onglet_recettes.text = "Recettes"
	_btn_onglet_recettes.toggle_mode = true
	_btn_onglet_recettes.button_pressed = true
	_btn_onglet_recettes.pressed.connect(_sur_onglet_metiers.bind("recettes"))
	_btn_onglet_ameliorations = Button.new()
	_btn_onglet_ameliorations.text = "Améliorations"
	_btn_onglet_ameliorations.toggle_mode = true
	_btn_onglet_ameliorations.pressed.connect(_sur_onglet_metiers.bind("ameliorations"))
	rangee.add_child(_btn_onglet_recettes)
	rangee.add_child(_btn_onglet_ameliorations)
	colonne.add_child(rangee)
	# la rangée s'installe juste au-dessus du titre (entre l'XP du
	# métier et « Recettes »)
	colonne.move_child(rangee, titre_recettes.get_index())
	liste_ameliorations = VBoxContainer.new()
	liste_ameliorations.add_theme_constant_override("separation", 10)
	liste_recettes.get_parent().add_child(liste_ameliorations)
	liste_ameliorations.visible = false

func _sur_onglet_metiers(onglet: String) -> void:
	_onglet_metiers = onglet
	if _btn_onglet_recettes != null:
		_btn_onglet_recettes.button_pressed = onglet == "recettes"
	if _btn_onglet_ameliorations != null:
		_btn_onglet_ameliorations.button_pressed = onglet == "ameliorations"
	if metier_affiche != "":
		afficher_metier(metier_affiche)

# l'établi d'amélioration : chaque objet possédé relevant de la
# spécialité du métier, son niveau, le coût du prochain cran et le
# bouton qui engage la retouche
func _construire_ameliorations() -> void:
	for enfant in liste_ameliorations.get_children():
		enfant.queue_free()
	var possedes: Array = []
	for id_objet in Inventaire.objets:
		if int(Inventaire.objets[id_objet]) > 0 and Personnage.objet_ameliorable(str(id_objet)):
			possedes.append(str(id_objet))
	possedes.sort_custom(func(a, b): return Inventaire.nom_objet(str(a)).to_lower() < Inventaire.nom_objet(str(b)).to_lower())
	var a_l_atelier := Personnage.a_portee_atelier(Personnage.metier_perso())
	if possedes.is_empty():
		var vide := Label.new()
		vide.text = "Aucun objet de ta spécialité dans ton sac : fabrique-en ou améliore ce que tu possèdes déjà."
		vide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		liste_ameliorations.add_child(vide)
		return
	for id_objet in possedes:
		var niveau: int = Personnage.niveau_amelioration(id_objet)
		var cout: Dictionary = Personnage.cout_amelioration(id_objet) if niveau < Personnage.AMELIORATION_MAX else {}
		var complet := true
		var fragments: Array[String] = []
		for id_ressource in cout:
			var possede := int(Inventaire.objets.get(str(id_ressource), 0))
			if possede < int(cout[id_ressource]):
				complet = false
			fragments.append("%s %d/%d" % [Inventaire.nom_objet(str(id_ressource)), possede, int(cout[id_ressource])])
		var encadre := PanelContainer.new()
		encadre.add_theme_stylebox_override("panel", FICHE_MENU)
		var boite := VBoxContainer.new()
		boite.add_theme_constant_override("separation", 4)
		var entete := HBoxContainer.new()
		var nom := Label.new()
		nom.text = "%s · Niv. %d/%d" % [Inventaire.nom_objet(id_objet), niveau, Personnage.AMELIORATION_MAX]
		nom.add_theme_font_size_override("font_size", 20)
		nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var btn := Button.new()
		if niveau >= Personnage.AMELIORATION_MAX:
			btn.text = "Au sommet"
			btn.disabled = true
		else:
			btn.text = "Améliorer"
			btn.disabled = not complet or not a_l_atelier
			if not a_l_atelier:
				btn.tooltip_text = "Approche-toi de l’établi de la Lanterne."
			btn.pressed.connect(_on_ameliorer.bind(id_objet))
		entete.add_child(nom)
		entete.add_child(btn)
		var ligne_bonus := Label.new()
		ligne_bonus.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ligne_bonus.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if niveau >= Personnage.AMELIORATION_MAX:
			ligne_bonus.text = "Bonus : +%d %% (statut maximum de l'art)." % roundi((Personnage.facteur_amelioration(id_objet) - 1.0) * 100.0)
		else:
			ligne_bonus.text = "Bonus actuel : +%d %%  ·  Après amélioration : +%d %%" % [
				roundi((Personnage.facteur_amelioration(id_objet) - 1.0) * 100.0),
				roundi((Personnage.facteur_amelioration(id_objet) - 1.0) * 100.0 + Personnage.AMELIORATION_BONUS * 100.0),
			]
		boite.add_child(entete)
		boite.add_child(ligne_bonus)
		if not fragments.is_empty():
			var ligne_cout := Label.new()
			ligne_cout.text = "Coût : " + ", ".join(PackedStringArray(fragments))
			if not complet:
				ligne_cout.add_theme_color_override("font_color", Color(0.55, 0.11, 0.10))
			boite.add_child(ligne_cout)
		encadre.add_child(boite)
		liste_ameliorations.add_child(encadre)

func _on_ameliorer(id_objet: String) -> void:
	var message := Personnage.ameliorer_objet(id_objet)
	if message != "":
		avertir(message)
	_construire_ameliorations()
	maj_grille()
	if detail_id_courant == id_objet:
		maj_detail_item(id_objet)

func _construire_recettes(id_profession: String) -> void:
	for enfant in liste_recettes.get_children():
		enfant.queue_free()
	var recettes := Personnage.recettes(id_profession)
	if recettes.is_empty():
		var vide := Label.new()
		vide.text = "Aucune recette pour ce métier."
		liste_recettes.add_child(vide)
		return
	for r in recettes:
		var encadre := PanelContainer.new()
		encadre.add_theme_stylebox_override("panel", FICHE_MENU)
		var boite := VBoxContainer.new()
		boite.add_theme_constant_override("separation", 4)
		var entete := HBoxContainer.new()
		var nom := Label.new()
		nom.text = str(r["nom"])
		nom.add_theme_font_size_override("font_size", 22)
		nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var btn := Button.new()
		btn.text = "Fabriquer"
		var id_recette := str(r["id"])
		btn.tooltip_text = Personnage.verifier_recette(id_recette) if Personnage.a_portee_recette(id_recette) else (
			"Rejoins un établi de ton métier ou la salle de navigation." if id_recette.begins_with("navigation/")
			else "Approche-toi de l’établi de ton métier.")
		btn.disabled = btn.tooltip_text != ""
		btn.pressed.connect(_on_fabriquer.bind(id_recette))
		entete.add_child(nom)
		entete.add_child(btn)
		var fragments: Array[String] = []
		var complet := true
		for ing in r["ingredients"]:
			var possede := int(Inventaire.objets.get(ing["id"], 0))
			if possede < int(ing["quantite"]):
				complet = false
			fragments.append("%s %d/%d" % [Inventaire.nom_objet(ing["id"]), possede, int(ing["quantite"])])
		var ligne_ing := Label.new()
		ligne_ing.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ligne_ing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if fragments.is_empty():
			ligne_ing.text = "Ingrédients : aucun"
		else:
			ligne_ing.text = "Ingrédients : " + ", ".join(PackedStringArray(fragments))
		if not complet:
			ligne_ing.add_theme_color_override("font_color", Color(0.55, 0.11, 0.10))
		var infos := Label.new()
		infos.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		infos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		infos.text = "Niveau %d requis - Coût %d Berry - +%d XP - %d s" % [
			int(r["niveau_requis"]), int(r["cout_berry"]), int(r["xp"]), int(r["temps"]),
		]
		boite.add_child(entete)
		boite.add_child(ligne_ing)
		boite.add_child(infos)
		encadre.add_child(boite)
		liste_recettes.add_child(encadre)

func _on_fabriquer(id_recette: String) -> void:
	Personnage.artisaner(id_recette)
	maj_metiers()

# --- Navire ---

# bouton d'installation d'une pièce de navire : visible sur les
# pièces possédées, il échange avec la pièce déjà en place
func _maj_bouton_navire(details: Dictionary, id: String) -> void:
	var emplacement := Personnage.emplacement_installation_navire(id)
	var pieces := Personnage.equipement_navire()
	btn_navire.visible = emplacement != ""
	if emplacement == "":
		return
	if Personnage.piece_navire_installee(id):
		btn_navire.text = "Retirer du navire"
		btn_navire.disabled = false
	elif int(Inventaire.objets.get(id, 0)) > 0:
		btn_navire.text = "Installer sur le navire"
		# niveau requis, comme pour l'équipement porté
		btn_navire.disabled = int(details.get("niveau_min", 1)) > Personnage.niveau
		if btn_navire.disabled:
			btn_navire.tooltip_text = "Niveau %d requis." % int(details.get("niveau_min", 1))
		else:
			var ancienne := str(pieces.get(emplacement, ""))
			btn_navire.tooltip_text = "Prend la place de %s." % (
				Inventaire.nom_objet(ancienne) if ancienne != "" else "l'emplacement vide")
	if not Personnage.peut_equiper_navire():
		btn_navire.disabled = true
		btn_navire.tooltip_text = "Approche-toi du poste d’équipement de ton navire."

func ouvrir_equipement_navire() -> void:
	ouvrir("inventaire")
	btn_vue_navire.set_pressed_no_signal(true)
	_basculer_vue_navire(true)

# installe ou retire la pièce de navire sélectionnée : la sortie
# d'une pièce la renvoie à l'inventaire
func _on_bouton_navire() -> void:
	if detail_id_courant == "":
		return
	var emplacement := Personnage.emplacement_navire(detail_id_courant)
	if emplacement == "":
		return
	if Personnage.piece_navire_installee(detail_id_courant):
		var nom_piece := Inventaire.nom_objet(detail_id_courant)
		emplacement = str(Personnage.equipement_navire().find_key(detail_id_courant))
		if Personnage.retirer_piece_navire(emplacement):
			prix_detail.text = "%s rejoint l’inventaire." % nom_piece
	else:
		var nom_piece := Inventaire.nom_objet(detail_id_courant)
		if Personnage.installer_piece_navire(detail_id_courant) == "":
			if int(Inventaire.details_objet(detail_id_courant).get("niveau_min", 1)) > Personnage.niveau:
				prix_detail.text = "Niveau %d requis pour installer %s." % [
					int(Inventaire.details_objet(detail_id_courant).get("niveau_min", 1)), nom_piece]
			return
		prix_detail.text = "%s installé sur le navire." % nom_piece
	maj_grille()
	maj_panneau_navire()
	maj_detail_item(detail_id_courant)

# colonne NAVIRE de l'inventaire : un bouton par emplacement ; cliqué,
# il ouvre la fiche de la pièce installée (à droite, avec son bouton
# « Retirer du navire »)
func maj_panneau_navire() -> void:
	var pieces := Personnage.equipement_navire()
	if _boutons_navire.is_empty():
		for emplacement in Personnage.EMPLACEMENTS_NAVIRE.values() + ["mat2", "coque2"]:
			var bouton := Button.new()
			bouton.custom_minimum_size = Vector2(0, 52)
			bouton.expand_icon = true
			bouton.pressed.connect(_sur_slot_navire.bind(str(emplacement)))
			slots_navire.add_child(bouton)
			_boutons_navire[str(emplacement)] = bouton
	for emplacement in _boutons_navire:
		var bouton: Button = _boutons_navire[emplacement]
		bouton.visible = pieces.has(emplacement)
		var id_piece := str(pieces.get(emplacement, ""))
		var nom_slot := str({"mat2": "Mât supplémentaire", "coque2": "Coque supplémentaire"}.get(emplacement, emplacement))
		if id_piece == "":
			bouton.text = "%s\n· vide ·" % nom_slot
			bouton.icon = null
			bouton.disabled = false
			bouton.tooltip_text = "Emplacement libre : clic pour filtrer le sac sur les pièces de cette place."
			continue
		var details := Inventaire.details_objet(id_piece)
		bouton.text = "%s\n%s" % [nom_slot, Inventaire.nom_objet(id_piece)]
		bouton.icon = _icone_objet(details)
		bouton.disabled = false
		bouton.tooltip_text = "%s\nClic pour filtrer le sac sur cette place et examiner la pièce." % str(details.get("description", ""))
	var stats := Personnage.stats_bateau()
	if int(stats["solidite"]) <= 0 and float(stats["tempete"]) <= 0.0:
		bonus_navire.text = "Aucune pièce installée."
	else:
		bonus_navire.text = "%d solidité · %d%% tempête\n+%d PV · +%d DEF · +%d%% vitesse" % [
			int(stats["solidite"]), int(stats["tempete"]),
			int(stats["solidite"]) / Personnage.SOLIDITE_PAR_PV, int(stats["solidite"]) / 200,
			roundi(float(stats["tempete"]))]

# affiche en détail la pièce installée sur un emplacement du navire ;
# un clic filtre la grille sur les pièces de cette place, un second
# clic la lève - le même geste que sur le paperdoll d'équipement
func _sur_slot_navire(emplacement: String) -> void:
	if filtre_emplacement == emplacement:
		filtre_emplacement = ""
	else:
		filtre_emplacement = emplacement
	maj_grille()
	var id_piece := str(Personnage.equipement_navire().get(emplacement, ""))
	if id_piece != "":
		maj_detail_item(id_piece)

# la colonne de gauche de l'inventaire montre l'équipement OU le
# navire, jamais les deux en même temps : deux boutons couplés
# tiennent l'état
func _basculer_vue_equipement(vue_active: bool) -> void:
	btn_vue_navire.set_pressed_no_signal(not vue_active)
	_basculer_vue_navire(not vue_active)

func _basculer_vue_navire(vue_active: bool) -> void:
	btn_vue_equipement.set_pressed_no_signal(not vue_active)
	_vue_navire = vue_active
	# le filtre d'emplacement appartient à la vue quittée (équipement
	# ou navire) : on le lève pour retrouver le sac complet
	filtre_emplacement = ""
	maj_grille()
	_appliquer_vue_colonne()
	maj_panneau_navire()

func _appliquer_vue_colonne() -> void:
	btn_auto_equipement.visible = not _vue_navire
	silhouette.visible = not _vue_navire
	titre_navire_col.visible = _vue_navire
	slots_navire.visible = _vue_navire
	bonus_navire.visible = _vue_navire

# --- Hôtel des ventes ---

# ids d'objets de la liste déroulante de mise en vente
var ids_ventes_hotel: Array[String] = []

func _on_hotel_modifie() -> void:
	if fenetre.visible and section_actuelle == "hotel":
		maj_hotel()

func maj_hotel() -> void:
	argent_hotel.text = "Berry : %d" % Personnage.berry
	_maj_delai_hotel()
	if not HotelVentes.dernier_message.is_empty():
		info_mise_hotel.text = HotelVentes.dernier_message
		HotelVentes.dernier_message = ""
	_construire_achats_hotel()
	_construire_ventes_joueurs_hotel()
	_construire_ventes_hotel()
	_remplir_forme_hotel()

func _maj_delai_hotel() -> void:
	info_achats_hotel.text = "Prochain réapprovisionnement des vendeurs dans %d s" % HotelVentes.secondes_avant_remplissage()
	_prochaine_maj_hotel_ms = Time.get_ticks_msec() + 1000

func _construire_achats_hotel() -> void:
	for enfant in liste_achats_hotel.get_children():
		enfant.queue_free()
	if HotelVentes.offres.is_empty():
		var vide := Label.new()
		vide.text = "Aucune offre pour l'instant."
		liste_achats_hotel.add_child(vide)
		return
	for i in HotelVentes.offres.size():
		var offre: Dictionary = HotelVentes.offres[i]
		var details := Inventaire.details_objet(str(offre["item"]))
		var encadre := PanelContainer.new()
		encadre.add_theme_stylebox_override("panel", FICHE_MENU)
		encadre.theme_type_variation = _variation_rarete(int(details.get("id_rarete", 1)))
		# nom sur sa propre ligne (retour automatique si long) puis
		# prix et bouton dessous : rien ne déborde du panneau
		var colonne := VBoxContainer.new()
		colonne.add_theme_constant_override("separation", 6)
		var ligne_nom := HBoxContainer.new()
		ligne_nom.add_theme_constant_override("separation", 12)
		var icone := TextureRect.new()
		icone.texture = _icone_objet(details)
		icone.custom_minimum_size = Vector2(32, 32)
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var nom := Label.new()
		nom.text = Inventaire.nom_objet(str(offre["item"]))
		nom.add_theme_color_override("font_color", (details["couleur_rarete"] as Color).darkened(0.48))
		nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nom.add_theme_font_size_override("font_size", 22)
		ligne_nom.add_child(icone)
		ligne_nom.add_child(nom)
		var ligne_action := HBoxContainer.new()
		ligne_action.add_theme_constant_override("separation", 12)
		var prix := Label.new()
		prix.text = "x%d - %d Berry" % [int(offre["quantite"]), int(offre["prix"])]
		prix.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prix.add_theme_font_size_override("font_size", 20)
		var btn := Button.new()
		btn.text = "Acheter"
		btn.disabled = Personnage.berry < int(offre["prix"]) * int(offre["quantite"])
		btn.pressed.connect(_on_acheter_hotel.bind(i))
		ligne_action.add_child(prix)
		ligne_action.add_child(btn)
		colonne.add_child(ligne_nom)
		colonne.add_child(ligne_action)
		encadre.add_child(colonne)
		liste_achats_hotel.add_child(encadre)

# mises en vente des autres joueurs (HDV partagé en ligne)
func _construire_ventes_joueurs_hotel() -> void:
	for enfant in liste_ventes_joueurs.get_children():
		enfant.queue_free()
	var mises := HotelVentes.ventes_joueurs()
	if mises.is_empty():
		info_ventes_joueurs.visible = true
		info_ventes_joueurs.text = ("Aucune mise en vente d'autre joueur pour l'instant."
			if HotelVentes.en_ligne else "Hors ligne : les ventes des joueurs arrivent en ligne.")
		return
	info_ventes_joueurs.visible = false
	for i in mises.size():
		var mise: Dictionary = mises[i]
		var details := Inventaire.details_objet(str(mise.get("item", "")))
		var encadre := PanelContainer.new()
		encadre.add_theme_stylebox_override("panel", FICHE_MENU)
		encadre.theme_type_variation = _variation_rarete(int(details.get("id_rarete", 1)))
		var colonne := VBoxContainer.new()
		colonne.add_theme_constant_override("separation", 6)
		var ligne_nom := HBoxContainer.new()
		ligne_nom.add_theme_constant_override("separation", 12)
		var icone := TextureRect.new()
		icone.texture = _icone_objet(details)
		icone.custom_minimum_size = Vector2(32, 32)
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var nom := Label.new()
		nom.text = Inventaire.nom_objet(str(mise.get("item", "")))
		nom.add_theme_color_override("font_color", (details["couleur_rarete"] as Color).darkened(0.48))
		nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nom.add_theme_font_size_override("font_size", 22)
		ligne_nom.add_child(icone)
		ligne_nom.add_child(nom)
		var ligne_action := HBoxContainer.new()
		ligne_action.add_theme_constant_override("separation", 12)
		var total := int(mise.get("prix_unite", 0)) * int(mise.get("quantite", 0))
		var prix := Label.new()
		prix.text = "x%d à %d Berry/u - %d Berry - %s" % [
			int(mise.get("quantite", 0)), int(mise.get("prix_unite", 0)),
			total, str(mise.get("vendeur", "?"))]
		prix.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prix.add_theme_font_size_override("font_size", 20)
		var btn := Button.new()
		btn.text = "Acheter"
		btn.disabled = Personnage.berry < total
		btn.pressed.connect(_on_acheter_joueur_hotel.bind(i))
		ligne_action.add_child(prix)
		ligne_action.add_child(btn)
		colonne.add_child(ligne_nom)
		colonne.add_child(ligne_action)
		encadre.add_child(colonne)
		liste_ventes_joueurs.add_child(encadre)

func _on_acheter_joueur_hotel(index: int) -> void:
	var erreur := HotelVentes.acheter_joueur(index)
	if erreur != "":
		info_mise_hotel.text = erreur
		info_mise_hotel.add_theme_color_override("font_color", Color(0.85, 0.3, 0.3))
		return
	info_mise_hotel.text = "Achat envoyé au serveur..."
	info_mise_hotel.add_theme_color_override("font_color", Color(0.4, 0.7, 0.35))
	maj_hotel()

func _construire_ventes_hotel() -> void:
	for enfant in liste_ventes_hotel.get_children():
		enfant.queue_free()
	if HotelVentes.ventes.is_empty():
		var vide := Label.new()
		vide.text = "Aucune mise en vente. Vos objets en vente attendent ici leurs acheteurs."
		liste_ventes_hotel.add_child(vide)
		return
	for i in HotelVentes.ventes.size():
		var mise: Dictionary = HotelVentes.ventes[i]
		var details := Inventaire.details_objet(str(mise["item"]))
		var encadre := PanelContainer.new()
		encadre.add_theme_stylebox_override("panel", FICHE_MENU)
		encadre.theme_type_variation = _variation_rarete(int(details.get("id_rarete", 1)))
		# idem que les offres : nom seul sur sa ligne, détails et bouton dessous
		var colonne := VBoxContainer.new()
		colonne.add_theme_constant_override("separation", 6)
		var nom := Label.new()
		nom.text = Inventaire.nom_objet(str(mise["item"]))
		nom.add_theme_color_override("font_color", (details["couleur_rarete"] as Color).darkened(0.48))
		nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nom.add_theme_font_size_override("font_size", 22)
		var total := int(mise["prix_unite"]) * int(mise["quantite"])
		var ligne_action := HBoxContainer.new()
		ligne_action.add_theme_constant_override("separation", 12)
		var prix := Label.new()
		prix.text = "x%d à %d Berry/u - %d Berry" % [int(mise["quantite"]), int(mise["prix_unite"]), total]
		prix.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prix.add_theme_font_size_override("font_size", 20)
		var btn := Button.new()
		btn.text = "Retirer"
		btn.pressed.connect(_on_retirer_hotel.bind(i))
		ligne_action.add_child(prix)
		ligne_action.add_child(btn)
		colonne.add_child(nom)
		colonne.add_child(ligne_action)
		encadre.add_child(colonne)
		liste_ventes_hotel.add_child(encadre)

# Affiche les objets du sac qui peuvent être mis en vente.
func _remplir_forme_hotel() -> void:
	champ_objet_hotel.clear()
	ids_ventes_hotel.clear()
	for id in Inventaire.objets:
		ids_ventes_hotel.append(str(id))
		champ_objet_hotel.add_item("%s (x%d)" % [Inventaire.nom_objet(str(id)), int(Inventaire.objets[id])])
	btn_mettre_hotel.disabled = ids_ventes_hotel.is_empty()
	if ids_ventes_hotel.is_empty():
		champ_objet_hotel.add_item("Inventaire vide")
		champ_objet_hotel.select(0)
		nb_quantite_hotel.max_value = 1
		nb_quantite_hotel.value = 1
		nb_prix_hotel.value = 1
		return
	champ_objet_hotel.select(0)
	_maj_forme_hotel(0)

# adapte les bornes du formulaire à l'objet sélectionné
func _maj_forme_hotel(index: int) -> void:
	btn_mettre_hotel.disabled = index < 0 or index >= ids_ventes_hotel.size()
	if btn_mettre_hotel.disabled:
		return
	var id := ids_ventes_hotel[index]
	nb_quantite_hotel.max_value = maxi(int(Inventaire.objets.get(id, 1)), 1)
	nb_quantite_hotel.value = mini(int(nb_quantite_hotel.value), int(nb_quantite_hotel.max_value))
	nb_prix_hotel.value = int(Inventaire.details_objet(id).get("prix", 1))

func _on_acheter_hotel(index: int) -> void:
	HotelVentes.acheter(index)

func _on_retirer_hotel(index: int) -> void:
	HotelVentes.retirer(index)

func _on_mettre_en_vente() -> void:
	var index := champ_objet_hotel.selected
	if index < 0 or index >= ids_ventes_hotel.size():
		return
	var id := ids_ventes_hotel[index]
	var erreur := HotelVentes.mettre_en_vente(
		id, int(nb_quantite_hotel.value), int(nb_prix_hotel.value))
	if erreur != "":
		info_mise_hotel.text = erreur
		info_mise_hotel.add_theme_color_override("font_color", Color(0.55, 0.11, 0.10))
	else:
		info_mise_hotel.text = "Mise en vente créée."
		info_mise_hotel.add_theme_color_override("font_color", Color(0.17, 0.34, 0.13))

# --- Équipages (guildes de joueurs), alliances et flotte ---

func _on_equipage_modifie() -> void:
	if fenetre.visible and section_actuelle == "equipage":
		maj_equipage()

func maj_equipage() -> void:
	var equipe := not Equipages.mon_equipage.is_empty()
	var capitaine := Equipages.suis_capitaine()
	var gerant := Equipages.puis_je_gerer()
	var autres := Equipages.autres_equipages() if equipe else []
	forme_creation_equipage.visible = not equipe
	btn_dissoudre.visible = capitaine
	btn_quitter_equipage.visible = equipe and not capitaine
	titre_membres.visible = equipe
	forme_ajout_membre.visible = gerant and Equipages.places_libres() > 0
	forme_description.visible = gerant
	titre_caisse.visible = equipe
	info_caisse.visible = equipe
	forme_caisse.visible = equipe
	forme_virement.visible = gerant
	titre_galions.visible = equipe
	info_galions.visible = equipe
	forme_galions.visible = gerant
	btn_retirer_caisse.visible = gerant
	titre_journal.visible = equipe
	if equipe:
		titre_membres.text = "Membres (%d / %d)" % [
			Equipages.nb_membres(), Equipages.MEMBRES_MAX]
		info_equipage.text = "« %s » - Niveau %d - Capitaine : %s" % [
			Equipages.mon_equipage["nom"], int(Equipages.mon_equipage["niveau"]),
			Equipages.mon_equipage["capitaine"]]
		var description := str(Equipages.mon_equipage.get("description", ""))
		if description != "":
			info_equipage.text += "\n" + description
		if not capitaine:
			info_equipage.text += "\nVotre rang : %s." % Equipages.mon_equipage["mon_rang"]
			if not gerant:
				info_equipage.text += " Seul le capitaine ou le vice-capitaine gère l'équipage."
		if gerant and champ_description.text.is_empty():
			champ_description.text = description
		_actualiser_solde_equipage()
		var galions := int(Equipages.mon_equipage.get("galions", 0))
		info_galions.text = "%d / %d galions · %s Berry l’unité" % [
			galions, Equipages.GALIONS_MAX, _formater_nombre(Equipages.PRIX_GALION)]
		quantite_galions.max_value = maxi(1, Equipages.GALIONS_MAX - galions)
		quantite_galions.editable = galions < Equipages.GALIONS_MAX
		_actualiser_prix_galions()
		if gerant:
			_construire_destinataires(autres)
	else:
		info_equipage.text = "Fondez votre équipage : jusqu'à %d joueurs, capitaine compris." % Equipages.MEMBRES_MAX
		champ_description.text = ""
	if not Equipages.dernier_message.is_empty():
		info_equipage.text += "\n" + Equipages.dernier_message
		Equipages.dernier_message = ""
	_construire_membres()
	_construire_galions()
	_construire_alliances(autres)
	_construire_journal()

func _construire_membres() -> void:
	for enfant in liste_membres.get_children():
		liste_membres.remove_child(enfant)
		enfant.queue_free()
	if Equipages.mon_equipage.is_empty():
		return
	var capitaine := Equipages.suis_capitaine()
	var gerant := Equipages.puis_je_gerer()
	var membres := Equipages.liste_membres()
	var encadre_capitaine := PanelContainer.new()
	encadre_capitaine.add_theme_stylebox_override("panel", FICHE_MENU)
	var boite_capitaine := HBoxContainer.new()
	boite_capitaine.add_theme_constant_override("separation", 12)
	var nom_capitaine := Label.new()
	nom_capitaine.text = "%s - Capitaine" % Equipages.mon_equipage["capitaine"]
	nom_capitaine.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom_capitaine.add_theme_font_size_override("font_size", 22)
	boite_capitaine.add_child(nom_capitaine)
	encadre_capitaine.add_child(boite_capitaine)
	liste_membres.add_child(encadre_capitaine)
	if membres.is_empty():
		var vide := Label.new()
		vide.text = "Aucun autre membre pour l'instant."
		liste_membres.add_child(vide)
		return
	for ligne in membres:
		var nom_membre := str(ligne["nom_joueur"])
		var rang := str(ligne["rang"])
		var encadre := PanelContainer.new()
		encadre.add_theme_stylebox_override("panel", FICHE_MENU)
		var boite := HBoxContainer.new()
		boite.add_theme_constant_override("separation", 12)
		var nom := Label.new()
		nom.text = nom_membre if rang == Equipages.RANG_MATELOT else "%s - %s" % [nom_membre, rang.capitalize()]
		nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nom.add_theme_font_size_override("font_size", 22)
		boite.add_child(nom)
		if capitaine and rang == Equipages.RANG_MATELOT:
			var btn_vice := Button.new()
			btn_vice.text = "Nommer vice"
			btn_vice.tooltip_text = "Délègue la gestion de l'équipage à ce membre."
			btn_vice.pressed.connect(_on_nommer_vice.bind(nom_membre))
			boite.add_child(btn_vice)
		if gerant:
			var btn := Button.new()
			btn.text = "Virer"
			btn.pressed.connect(_on_virer_membre.bind(nom_membre))
			boite.add_child(btn)
		encadre.add_child(boite)
		liste_membres.add_child(encadre)

func _construire_destinataires(autres: Array) -> void:
	var selection := choix_destinataire.get_selected_id()
	choix_destinataire.clear()
	choix_destinataire.add_item("Équipage destinataire", 0)
	var nouvel_index := 0
	for equipe in autres:
		var id := int(equipe["id"])
		choix_destinataire.add_item(str(equipe["nom"]), id)
		if id == selection:
			nouvel_index = choix_destinataire.item_count - 1
	choix_destinataire.select(nouvel_index)
	btn_virement.disabled = nouvel_index == 0

func _actualiser_solde_equipage() -> void:
	info_caisse.text = "%s Berry en caisse · %s Berry en bourse" % [
		_formater_nombre(int(Equipages.mon_equipage["caisse"])), _formater_nombre(Personnage.berry)]

func _actualiser_prix_galions() -> void:
	var galions := int(Equipages.mon_equipage.get("galions", 0))
	var prix := int(quantite_galions.value) * Equipages.PRIX_GALION
	btn_acheter_galions.text = "Acheter · %s Berry" % _formater_nombre(prix)
	btn_acheter_galions.disabled = galions >= Equipages.GALIONS_MAX or int(Equipages.mon_equipage.get("caisse", 0)) < prix

func _choix_galions() -> ChoixDirect:
	var choix := ChoixDirect.new()
	choix.hauteur_liste = 82.0
	choix.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for modele: String in Personnage.NAVIRES.GALIONS:
		var fiche := Personnage.NAVIRES.fiche(modele)
		choix.add_item(str(fiche["nom"]))
		choix.set_item_metadata(choix.item_count - 1, modele)
		choix.set_item_tooltip(choix.item_count - 1, str(fiche["usage"]))
	return choix

func _construire_galions() -> void:
	for ancien in _liste_galions.get_children():
		_liste_galions.remove_child(ancien)
		ancien.queue_free()
	var flotte := Equipages.liste_galions()
	if flotte.is_empty():
		return
	var capitaine := Equipages.suis_capitaine()
	var membres := [Equipages.mon_equipage["capitaine"]]
	for membre: Dictionary in Equipages.liste_membres():
		membres.append(str(membre["nom_joueur"]))
	for galion: Dictionary in flotte:
		var modele := str(galion["modele"])
		var id := int(galion["id"])
		var pilote := str(galion["pilote"])
		var rang := HBoxContainer.new()
		_liste_galions.add_child(rang)
		if modele.is_empty() and capitaine:
			var choix := _choix_galions()
			rang.add_child(choix)
			_action_diplomatie(rang, "Spécialiser", func():
				_retour_equipage(Equipages.choisir_galion(id, str(choix.get_selected_metadata())), "Galion spécialisé."))
			continue
		var titre := Label.new()
		titre.text = "Galion à spécialiser" if modele.is_empty() else str(Personnage.NAVIRES.fiche(modele)["nom"])
		titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rang.add_child(titre)
		if not capitaine or modele.is_empty():
			titre.text += " · " + pilote if not pilote.is_empty() else ""
			continue
		var choix := ChoixDirect.new()
		choix.hauteur_liste = 82.0
		choix.custom_minimum_size.x = 132
		choix.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rang.add_child(choix)
		choix.add_item("Sans pilote")
		choix.set_item_metadata(0, "")
		for membre: String in membres:
			choix.add_item(membre)
			choix.set_item_metadata(choix.item_count - 1, membre)
			if pilote == membre:
				choix.select(choix.item_count - 1)
		_action_diplomatie(rang, "Attribuer", func():
			_retour_equipage(Equipages.assigner_galion(id, str(choix.get_selected_metadata())), "Attribution mise à jour."))

func _construire_alliances(autres: Array) -> void:
	for enfant in liste_alliances.get_children():
		liste_alliances.remove_child(enfant)
		enfant.queue_free()
	var flotte := Equipages.ma_flotte()
	var gerant := Equipages.puis_je_gerer()
	btn_rompre_flotte.visible = not flotte.is_empty() and gerant
	if Equipages.mon_equipage.is_empty():
		info_flotte.text = "Fondez un équipage pour établir des relations diplomatiques."
		return
	var allies := {}
	for allie: Dictionary in Equipages.membres_de_ma_flotte():
		allies[int(allie["id"])] = true
	if flotte.is_empty():
		info_flotte.text = "Aucune alliance en cours."
	else:
		info_flotte.text = "Alliance « %s » · %d équipages" % [flotte["nom"], allies.size()]
	if autres.is_empty():
		info_flotte.text += "\nAucun autre équipage répertorié."
		return
	for equipe in autres:
		var id_cible := int(equipe["id"])
		var allie := allies.has(id_cible)
		var relation := str(equipe.get("etat", ""))
		var notre_demande := int(equipe.get("initiateur", 0)) == int(Equipages.mon_equipage["id"])
		var cadre := PanelContainer.new()
		cadre.add_theme_stylebox_override("panel", FICHE_MENU)
		var colonne := VBoxContainer.new()
		cadre.add_child(colonne)
		liste_alliances.add_child(cadre)
		var nom := Label.new()
		nom.text = str(equipe["nom"])
		nom.add_theme_font_size_override("font_size", 21)
		nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		colonne.add_child(nom)
		var details := Label.new()
		details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.text = "Niv. %d · %d membres · Capitaine %s" % [
			int(equipe["niveau"]), int(equipe.get("membres", 1)), str(equipe["capitaine"])]
		colonne.add_child(details)
		var statut := Label.new()
		var couleur := Color("#54432b")
		if allie:
			statut.text = "Allié"
			couleur = Color("#315b36")
		elif relation == "guerre":
			statut.text = "En guerre"
			couleur = Color("#852b23")
		elif relation == "proposition":
			statut.text = "Alliance proposée" if notre_demande else "Proposition reçue"
		else:
			statut.text = "Neutre"
		statut.add_theme_color_override("font_color", couleur)
		colonne.add_child(statut)
		if not gerant or allie:
			continue
		var actions := HBoxContainer.new()
		colonne.add_child(actions)
		match relation:
			"guerre":
				if notre_demande:
					_action_diplomatie(actions, "Lever la guerre", _on_lever_guerre.bind(id_cible))
			"proposition":
				if not notre_demande:
					_action_diplomatie(actions, "Accepter", _on_repondre_alliance.bind(id_cible, true))
				var libelle := "Annuler la demande" if notre_demande else "Refuser"
				_action_diplomatie(actions, libelle, _on_repondre_alliance.bind(id_cible, false))
			_:
				_action_diplomatie(actions, "Proposer une alliance", _on_proposer_alliance.bind(id_cible))
				_action_diplomatie(actions, "Déclarer la guerre", _on_declarer_guerre.bind(id_cible))

func _action_diplomatie(conteneur: HBoxContainer, libelle: String, action: Callable) -> void:
	var bouton := Button.new()
	bouton.text = libelle
	bouton.pressed.connect(action)
	conteneur.add_child(bouton)

func _construire_journal() -> void:
	for enfant in liste_journal.get_children():
		liste_journal.remove_child(enfant)
		enfant.queue_free()
	if Equipages.mon_equipage.is_empty():
		return
	var entrees := Equipages.liste_journal()
	if entrees.is_empty():
		var vide := Label.new()
		vide.text = "Le journal de bord est vide."
		liste_journal.add_child(vide)
		return
	for entree in entrees:
		var ligne := Label.new()
		ligne.text = "[%s] %s" % [str(entree["heure"]), str(entree["message"])]
		ligne.add_theme_font_size_override("font_size", 16)
		ligne.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		liste_journal.add_child(ligne)

func _on_fonder_equipage() -> void:
	var erreur := Equipages.creer(champ_nom_equipage.text)
	if erreur != "":
		info_equipage.text = erreur
		return
	champ_nom_equipage.text = ""

func _on_dissoudre_equipage() -> void:
	Equipages.dissoudre()

func _on_quitter_equipage() -> void:
	Equipages.quitter()

func _on_ajouter_membre() -> void:
	var erreur := Equipages.ajouter_membre(champ_nom_membre.text)
	if erreur != "":
		info_equipage.text = erreur
		return
	champ_nom_membre.text = ""

func _on_virer_membre(nom_membre: String) -> void:
	var erreur := Equipages.virer(nom_membre)
	if erreur != "":
		info_equipage.text = erreur

func _on_nommer_vice(nom_membre: String) -> void:
	var erreur := Equipages.nommer_vice(nom_membre)
	if erreur != "":
		info_equipage.text = erreur

func _on_modifier_description() -> void:
	var erreur := Equipages.changer_description(champ_description.text)
	if erreur != "":
		info_equipage.text = erreur

func _on_deposer_caisse() -> void:
	_retour_equipage(Equipages.deposer_berry(int(nb_caisse.value)), "Dépôt enregistré.")

func _on_retirer_caisse() -> void:
	_retour_equipage(Equipages.retirer_berry(int(nb_caisse.value)), "Retrait enregistré.")

func _on_virement() -> void:
	_retour_equipage(Equipages.virer_berry(choix_destinataire.get_selected_id(), int(montant_virement.value)), "Virement envoyé.")

func _on_acheter_galions() -> void:
	_retour_equipage(Equipages.acheter_galions(int(quantite_galions.value), str(_choix_modele_galion.get_selected_metadata())), "Flotte mise à jour.")

func _on_proposer_alliance(id_equipage: int) -> void:
	_retour_equipage(Equipages.proposer_alliance(id_equipage), "Alliance conclue.")

func _on_repondre_alliance(id_equipage: int, accepter: bool) -> void:
	_retour_equipage(Equipages.repondre_alliance(id_equipage, accepter))

func _on_declarer_guerre(id_equipage: int) -> void:
	_retour_equipage(Equipages.declarer_guerre(id_equipage), "Guerre déclarée.")

func _on_lever_guerre(id_equipage: int) -> void:
	_retour_equipage(Equipages.lever_guerre(id_equipage), "Déclaration de guerre levée.")

func _on_rompre_flotte() -> void:
	_retour_equipage(Equipages.rompre_alliance(), "Alliance quittée.")

func _retour_equipage(erreur: String, succes: String = "") -> void:
	if not erreur.is_empty():
		Equipages.message_serveur(erreur)
	elif not Equipages.en_ligne and not succes.is_empty():
		Equipages.message_serveur(succes)
