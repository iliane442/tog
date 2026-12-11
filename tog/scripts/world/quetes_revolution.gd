extends RefCounted

# Quêtes de l'Acte I — East Blue (voir ACTE1_EAST_BLUE.md)
# Format : DEFINITIONS avec titre, description, type, objectif, recompenses.
# Types : dialogue, combat, collecte, exploration, livraison, sabotage, boss, lecture, choix
# Catégories : "histoire" (🔴), "annexe" (🟡), "zone" (🟢), "cachee" (🔒)

const DEFINITIONS := {
	# ============================================================
	# CHAPITRE 0 — FUSHIA
	# ============================================================

	# 🔴 Histoire
	"c0_corbin_promesse": {
		"titre": "La promesse du veilleur",
		"description": "Parle à Corbin au port de Fushia. Il offre sa goélette La Lanterne contre une promesse : revenir un jour lui conter des histoires sur le monde.",
		"type": "dialogue",
		"categorie": "histoire",
		"objectif": 3,
		"recompense_xp": 100, "recompense_berry": 200,
		"recompenses_objets": [{"item_id": 999, "quantity": 1}],
		"etapes": ["Parler à Corbin au port", "Accepter la promesse", "Recevoir les clés du quai → La Lanterne débloquée"],
	},
	"c0_depart": {
		"titre": "Cap sur Shells Town",
		"description": "Monte à bord de la Lanterne et quitte le port de Fushia pour la première fois.",
		"type": "exploration",
		"categorie": "histoire",
		"objectif": 2,
		"recompense_xp": 150, "recompense_berry": 250,
		"recompenses_objets": [],
		"etapes": ["Quitter le port de Fushia", "Cinématique de départ, Corbin rappelle la promesse"],
	},

	# 🟡 Annexe
	"c0_histoires": {
		"titre": "Premières histoires",
		"description": "Rapporte 3 histoires à Corbin : une rumeur du bar de Makino, une histoire de pêcheur, un panneau du village.",
		"type": "collecte",
		"categorie": "annexe",
		"objectif": 4,
		"recompense_xp": 200, "recompense_berry": 300,
		"recompenses_objets": [{"item_id": 865, "quantity": 1}],
		"etapes": ["Écouter une rumeur au bar de Makino", "Écouter un pêcheur au quai", "Lire un panneau du village", "Rapporter les 3 histoires à Corbin"],
	},
	"fushia_guet": {
		"titre": "Les bandits du camp du nord",
		"description": "Va au camp du nord, observe les guetteurs d'Higuma, tue-les. Constater avec un PNJ que la Marine laisse faire.",
		"type": "combat",
		"categorie": "annexe",
		"objectif": 3,
		"recompense_xp": 150, "recompense_berry": 260,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
		"etapes": ["Observer les guetteurs au camp du nord", "Tuer 3 guetteurs", "Constater avec un PNJ que la Marine laisse faire"],
	},

	# 🟢 Zone
	"fushia_bois": {
		"titre": "Bois flotté",
		"description": "Ramasse 5 morceaux de bois flotté sur les plages de Fushia.",
		"type": "collecte",
		"categorie": "zone",
		"objectif": 5,
		"recompense_xp": 60, "recompense_berry": 100,
		"recompenses_objets": [{"item_id": 100, "quantity": 5}],
	},
	"fushia_nasses": {
		"titre": "Nasses de pêche",
		"description": "Pose et relève 3 nasses de pêche.",
		"type": "collecte",
		"categorie": "zone",
		"objectif": 3,
		"recompense_xp": 90, "recompense_berry": 150,
		"recompenses_objets": [{"item_id": 101, "quantity": 3}],
	},
	"fushia_sangliers": {
		"titre": "Sangliers du mont Corvo",
		"description": "Tuer 4 sangliers sauvages sur le mont Corvo.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 4,
		"recompense_xp": 120, "recompense_berry": 200,
		"recompenses_objets": [{"item_id": 102, "quantity": 4}],
	},
	"fushia_grotte": {
		"titre": "Grotte des Os",
		"description": "Explore la grotte au nord. Tue les bêtes et le Seigneur de la Côte (rejouable).",
		"type": "boss",
		"categorie": "zone",
		"objectif": 1,
		"recompense_xp": 300, "recompense_berry": 500,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},

	# ============================================================
	# CHAPITRE 1 — SHELLS TOWN
	# ============================================================

	# 🔴 Histoire
	"c1_ravitaillement": {
		"titre": "Courses bloquées",
		"description": "Va au commerce de Shells Town : la porte est verrouillée, Morgan bloque les étrangers. Des hommes de Morgan t'attaquent dans la rue.",
		"type": "combat",
		"categorie": "histoire",
		"objectif": 3,
		"recompense_xp": 160, "recompense_berry": 260,
		"recompenses_objets": [{"item_id": 2, "quantity": 1}],
		"etapes": ["Aller au commerce → porte verrouillée", "Tuer 2 hommes de Morgan dans la rue", "Retourner au commerce → toujours bloqué"],
	},
	"c1_documents": {
		"titre": "Les rapports de la Marine",
		"description": "Infiltre la base Marine la nuit. Fouille 3 bureaux : demandes de renforts Cipher Pol, rapports sur les villageois, maintien de l'ordre. Preuve d'une surveillance renforcée en East Blue (Roger/Shanks).",
		"type": "collecte",
		"categorie": "histoire",
		"objectif": 4,
		"recompense_xp": 300, "recompense_berry": 500,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
		"etapes": ["S'infiltrer dans la base la nuit", "Fouiller 3 bureaux → 3 documents", "Lire les documents → preuve surveillance", "Rapporter à Coby"],
	},
	"shells_morgan": {
		"titre": "Le xénophobe démasqué",
		"description": "Franchis la base, monte à l'étage, ouvre la salle de commandement et vaincs le capitaine Morgan. Les commerces s'ouvrent, la base redevient une vraie Marine.",
		"type": "boss",
		"categorie": "histoire",
		"objectif": 5,
		"recompense_xp": 500, "recompense_berry": 800,
		"recompenses_objets": [{"item_id": 866, "quantity": 2}],
		"etapes": ["Franchir la porte de la base (3 gardes)", "Monter à l'étage, tuer les patrouilles", "Ouvrir la salle de commandement", "Boss : vaincre Morgan", "Retour au port → commerces rouverts"],
	},

	# 🟡 Annexe
	"c1_coby": {
		"titre": "Coby le réformateur",
		"description": "Parle à Coby dans les baraquements. Il hésite entre dénoncer Morgan ou le réformer. Choisis un conseil : justice ou vengeance.",
		"type": "dialogue",
		"categorie": "annexe",
		"objectif": 3,
		"recompense_xp": 200, "recompense_berry": 320,
		"recompenses_objets": [{"item_id": 12, "quantity": 2}],
		"etapes": ["Parler à Coby", "Choisir un conseil (dialogue)", "Coby choisit la justice → contact Marine débloqué"],
		"etape_choix": 1,
		"choix": {
			"justice": {"consequence": "coby_justice"},
			"vengeance": {"consequence": "coby_vengeance"},
		},
	},
	"shells_ravitaillement": {
		"titre": "Le fer volé",
		"description": "Sabote le chantier de la statue de Morgan (financée par le fer volé aux artisans). Récupère 4 caisses de fer et distribue-les aux pauvres avec Lise.",
		"type": "sabotage",
		"categorie": "annexe",
		"objectif": 4,
		"recompense_xp": 200, "recompense_berry": 320,
		"recompenses_objets": [{"item_id": 12, "quantity": 2}],
		"etapes": ["Aller au chantier de la statue", "Saboter 3 fondations", "Récupérer 4 caisses de fer", "Distribuer aux pauvres avec Lise"],
	},

	# 🟢 Zone
	"shells_patrouille": {
		"titre": "Guérilla urbaine",
		"description": "Tuer 3 soldats de Morgan qui matraquent les étrangers (2 marins au nord, sergent à l'esplanade).",
		"type": "combat",
		"categorie": "zone",
		"objectif": 3,
		"recompense_xp": 180, "recompense_berry": 280,
		"recompenses_objets": [{"item_id": 2, "quantity": 1}],
	},
	"shells_rats": {
		"titre": "Rats des cales",
		"description": "Tuer 5 rats dans les cales du port de Shells Town.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 5,
		"recompense_xp": 60, "recompense_berry": 100,
		"recompenses_objets": [{"item_id": 103, "quantity": 5}],
	},
	"shells_fer": {
		"titre": "Fer des épaves",
		"description": "Récupérer 4 morceaux de fer sur les épaves du port de Shells Town.",
		"type": "collecte",
		"categorie": "zone",
		"objectif": 4,
		"recompense_xp": 80, "recompense_berry": 140,
		"recompenses_objets": [{"item_id": 104, "quantity": 4}],
	},

	# ============================================================
	# CHAPITRE 2 — ORANGE TOWN
	# ============================================================

	# 🔴 Histoire
	"orange_baggy": {
		"titre": "Baggy abandonne",
		"description": "Monte au chapiteau de Baggy (tue 3 hommes en chemin), vaincs-le. Fouille son butin : un message de Roger. Baggy s'enfuit, jure de repartir de zéro et abandonne son île.",
		"type": "boss",
		"categorie": "histoire",
		"objectif": 4,
		"recompense_xp": 420, "recompense_berry": 720,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}, {"item_id": 998, "quantity": 1}],
		"etapes": ["Monter au chapiteau (tuer 3 hommes)", "Dialoguer avec Baggy", "Boss : vaincre Baggy", "Fouiller le butin → message de Roger"],
	},
	"c2_zone_libre": {
		"titre": "Orange Town libérée",
		"description": "Retourne dans la ville après la défaite de Baggy. Les habitants célèbrent. La zone devient libre.",
		"type": "exploration",
		"categorie": "histoire",
		"objectif": 2,
		"recompense_xp": 200, "recompense_berry": 320,
		"recompenses_objets": [],
		"etapes": ["Retourner dans la ville", "Confirmer la zone libre débloquée"],
	},

	# 🟡 Annexe
	"c2_chouchou": {
		"titre": "Le chien de la boutique",
		"description": "Va à la boutique de Chouchou : le chien bloque l'entrée. Parle aux voisins (propriétaire tué par Baggy). Protège le chien pendant un combat.",
		"type": "dialogue",
		"categorie": "annexe",
		"objectif": 3,
		"recompense_xp": 180, "recompense_berry": 280,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
		"etapes": ["Aller à la boutique de Chouchou", "Parler aux voisins", "Protéger le chien pendant un combat → PNJ allié"],
	},
	"c2_resistance": {
		"titre": "Les résistants d'Orange Town",
		"description": "Va à l'arrière-salle de la taverne, rencontre Boodle. Accepte d'aider à distribuer de la nourriture aux familles spoliées.",
		"type": "livraison",
		"categorie": "annexe",
		"objectif": 3,
		"recompense_xp": 260, "recompense_berry": 420,
		"recompenses_objets": [{"item_id": 12, "quantity": 3}],
		"etapes": ["Rencontrer Boodle à la taverne", "Collecter 3 sacs de nourriture", "Distribuer aux familles → réputation village +"],
	},

	# 🟢 Zone
	"c2_patrouille": {
		"titre": "Patrouille du chapiteau",
		"description": "Tuer 3 hommes de Baggy gardant l'accès au chapiteau.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 3,
		"recompense_xp": 240, "recompense_berry": 380,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"orange_oranges": {
		"titre": "Récolte d'oranges",
		"description": "Cueillir 6 oranges dans les vergers d'Orange Town.",
		"type": "collecte",
		"categorie": "zone",
		"objectif": 6,
		"recompense_xp": 80, "recompense_berry": 140,
		"recompenses_objets": [{"item_id": 105, "quantity": 6}],
	},
	"orange_rats": {
		"titre": "Rats de la boutique",
		"description": "Tuer 4 rats dans la boutique de Chouchou.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 4,
		"recompense_xp": 70, "recompense_berry": 120,
		"recompenses_objets": [{"item_id": 103, "quantity": 4}],
	},

	# ============================================================
	# CHAPITRE 3 — VILLAGE DE SIROP
	# ============================================================

	# 🔴 Histoire
	"trm_c3_kuro": {
		"titre": "Arrêter Kuro",
		"description": "Observe les rondes de Kuro depuis les crêtes, fouille ses 3 caches, puis entre dans le manoir de Kaya et vaincs Kuro dans le grand salon. Il tente de s'enfuir avec la fortune : arrête-le.",
		"type": "boss",
		"categorie": "histoire",
		"objectif": 5,
		"recompense_xp": 640, "recompense_berry": 1100,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
		"etapes": ["Observer les rondes depuis les crêtes", "Suivre un éclaireur → 1ère cache", "Fouiller source et moulin → 2 autres caches", "Entrer dans le manoir, monter à l'étage", "Boss : vaincre Kuro, l'empêcher de fuir avec la fortune"],
	},

	# 🔒 Quête cachée (débloquée depuis Loguetown via PNJ Vieil érudit)
	"c3_bibliotheque": {
		"titre": "La bibliothèque secrète",
		"description": "QUÊTE CACHÉE — Débloquée à Loguetown en parlant au Vieil érudit. Retourne au manoir de Kaya, trouve la porte dissimulée derrière la bibliothèque dans le grand salon, récupère la copie de ponéglyphe.",
		"type": "collecte",
		"categorie": "cachee",
		"objectif": 3,
		"recompense_xp": 520, "recompense_berry": 860,
		"recompenses_objets": [{"item_id": 997, "quantity": 1}],
		"etapes": ["Retourner au manoir de Kaya (salle du grand salon)", "Trouver la porte dissimulée (indice du Vieil érudit)", "Récupérer la copie de ponéglyphe → Ponéglyphe n°1"],
		"condition_deblocage": "parler_vieil_erudit_loguetown",
	},
	"c3_poneglyphe": {
		"titre": "Lecture du ponéglyphe",
		"description": "Examine le ponéglyphe. Si compréhension suffisante : déchiffrage → le monde vivait en paix autrefois (Siècle Oublié). Sinon : illisible.",
		"type": "lecture",
		"categorie": "cachee",
		"objectif": 2,
		"recompense_xp": 600, "recompense_berry": 1000,
		"recompenses_objets": [{"item_id": 996, "quantity": 1}],
		"etapes": ["Examiner le ponéglyphe (interaction)", "Si compréhension suffisante → fragment de vérité ajouté au journal"],
		"condition_deblocage": "c3_bibliotheque_terminee",
	},

	# 🟡 Annexe
	"c3_ecoles": {
		"titre": "L'argent des écoles",
		"description": "Parle à Kaya après l'arrestation de Kuro. Elle révèle que sa fortune finance des écoles clandestines. La fortune est restituée aux écoles.",
		"type": "dialogue",
		"categorie": "annexe",
		"objectif": 3,
		"recompense_xp": 300, "recompense_berry": 500,
		"recompenses_objets": [{"item_id": 12, "quantity": 3}],
		"etapes": ["Parler à Kaya après le boss Kuro", "Elle révèle les écoles clandestines", "Fortune restituée aux écoles"],
	},
	"c3_veillee": {
		"titre": "La veillée du village",
		"description": "Monte sur les crêtes du village, observe 3 positions de surveillance de Kuro avec la longue-vue, signale les rondes aux gardes.",
		"type": "exploration",
		"categorie": "annexe",
		"objectif": 3,
		"recompense_xp": 350, "recompense_berry": 560,
		"recompenses_objets": [{"item_id": 12, "quantity": 3}],
		"etapes": ["Monter sur les crêtes", "Observer 3 positions avec la longue-vue", "Signaler aux gardes du village"],
	},
	"c3_caches": {
		"titre": "Les planques de Kuro",
		"description": "Fouille les 3 caches de Kuro (lisière est, source, vieux moulin). Trouve plans d'assassinat, armes, liste de noms dénoncés au Gouvernement.",
		"type": "sabotage",
		"categorie": "annexe",
		"objectif": 4,
		"recompense_xp": 450, "recompense_berry": 720,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
		"etapes": ["Lisière est → plan d'assassinat", "Source → armes", "Vieux moulin → liste de dénonciations", "Rapporter les preuves à Kaya"],
	},

	# 🟢 Zone
	"syrup_herbes": {
		"titre": "Herbes médicinales",
		"description": "Cueillir 5 herbes dans la forêt de Sirop.",
		"type": "collecte",
		"categorie": "zone",
		"objectif": 5,
		"recompense_xp": 80, "recompense_berry": 140,
		"recompenses_objets": [{"item_id": 106, "quantity": 5}],
	},
	"syrup_guet": {
		"titre": "Maraudeurs de la nuit",
		"description": "Tuer 3 maraudeurs qui rôdent près du village de Sirop.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 3,
		"recompense_xp": 120, "recompense_berry": 200,
		"recompenses_objets": [{"item_id": 2, "quantity": 1}],
	},
	"syrup_loups": {
		"titre": "Loups des crêtes",
		"description": "Tuer 3 loups sur les crêtes de Sirop.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 3,
		"recompense_xp": 100, "recompense_berry": 180,
		"recompenses_objets": [{"item_id": 107, "quantity": 3}],
	},

	# ============================================================
	# CHAPITRE 4 — BARATIE
	# ============================================================

	# 🔴 Histoire
	"trm_c4_krieg": {
		"titre": "La revanche de Krieg",
		"description": "La flotte de Don Krieg assiège le Baratie. Parle à Zeff, défends les pontons est (4 hommes), puis vaincs Don Krieg sur l'esplanade.",
		"type": "boss",
		"categorie": "histoire",
		"objectif": 4,
		"recompense_xp": 600, "recompense_berry": 1000,
		"recompenses_objets": [{"item_id": 866, "quantity": 2}],
		"etapes": ["Arriée au Baratie → flotte de Krieg", "Parler à Zeff", "Défendre les pontons est (4 hommes)", "Boss : vaincre Don Krieg"],
	},

	# 🟡 Annexe
	"c4_zeff": {
		"titre": "La règle de Zeff",
		"description": "Parle à Zeff dans la cuisine : il raconte son passé de pirate Pied Rouge. Johnny et Yosaku veulent aider : accepte → ils deviennent alliés.",
		"type": "dialogue",
		"categorie": "annexe",
		"objectif": 3,
		"recompense_xp": 560, "recompense_berry": 900,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
		"etapes": ["Parler à Zeff dans la cuisine", "Écouter Johnny et Yosaku", "Accepter leur aide → alliés débloqués"],
	},
	"c4_rumeur": {
		"titre": "La rumeur de Krieg",
		"description": "Parle à des PNJ du port : rumeur que Don Krieg a été vaincu autrefois et revient se venger du Baratie.",
		"type": "dialogue",
		"categorie": "annexe",
		"objectif": 2,
		"recompense_xp": 150, "recompense_berry": 250,
		"recompenses_objets": [],
		"etapes": ["Parler à un PNJ du port", "Un autre PNJ confirme la rumeur"],
	},

	# 🟢 Zone
	"c4_pontons": {
		"titre": "Hommes de Krieg",
		"description": "Tuer 4 hommes de Krieg sur les pontons est du Baratie.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 4,
		"recompense_xp": 400, "recompense_berry": 650,
		"recompenses_objets": [{"item_id": 2, "quantity": 2}],
	},
	"baratie_poissons": {
		"titre": "Pêche du Baratie",
		"description": "Pêcher 5 gros poissons autour du restaurant flottant.",
		"type": "collecte",
		"categorie": "zone",
		"objectif": 5,
		"recompense_xp": 100, "recompense_berry": 180,
		"recompenses_objets": [{"item_id": 101, "quantity": 5}],
	},
	"baratie_moules": {
		"titre": "Moules des pilotis",
		"description": "Gratter 6 moules sur les pilotis du Baratie.",
		"type": "collecte",
		"categorie": "zone",
		"objectif": 6,
		"recompense_xp": 80, "recompense_berry": 140,
		"recompenses_objets": [{"item_id": 108, "quantity": 6}],
	},
	"baratie_galopins": {
		"titre": "Galopins du port",
		"description": "Tuer 3 gamins des rues qui volent les provisions du Baratie.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 3,
		"recompense_xp": 120, "recompense_berry": 200,
		"recompenses_objets": [{"item_id": 12, "quantity": 2}],
	},

	# ============================================================
	# CHAPITRE 5 — VILLAGE COCO (COCOYASHI)
	# ============================================================

	# 🔴 Histoire
	"c5_nezumi": {
		"titre": "Nezumi le corrompu",
		"description": "Des marins saisissent la caisse du village. Suis le capitaine Nezumi jusqu'à son bureau, confronte-le (mandat bidon, il vole pour le Gouvernement), puis vaincs-le.",
		"type": "boss",
		"categorie": "histoire",
		"objectif": 4,
		"recompense_xp": 720, "recompense_berry": 1250,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
		"etapes": ["Voir les marins saisir la caisse", "Suivre Nezumi jusqu'à son bureau", "Dialoguer : mandat bidon", "Boss : vaincre Nezumi → preuve corruption"],
	},
	"trm_c4_arlong": {
		"titre": "Arlong Park",
		"description": "Arlong proclame le rachat du village. Tue ses hommes, entre dans Arlong Park, vaincs Arlong. Sur le toit : CHOIX — poser ton emblème ou non. Si emblème posé : vu comme pirate à Loguetown.",
		"type": "boss",
		"categorie": "histoire",
		"objectif": 6,
		"recompense_xp": 950, "recompense_berry": 1600,
		"recompenses_objets": [{"item_id": 866, "quantity": 2}],
		"etapes": ["Voir Arlong proclamer le rachat (100M)", "Tuer Hachi, Kuroobi, Chew (mini-boss)", "Entrer dans Arlong Park, monter à la salle des cartes", "Boss : vaincre Arlong avec les villageois levés", "Monter sur le toit → CHOIX : poser emblème ou non", "Si emblème posé → conséquence pirate à Loguetown"],
		"choix": {"poser_emblement": {"consequence": "pirate_tag_loguetown"}},
	},

	# 🟡 Annexe
	"c5_entrainement": {
		"titre": "Entraîner les villageois",
		"description": "Parle à Genzo : il veut que le village se défende seul. Fournis 3 ressources OU fais 3 sparrings. Chaque villageois entraîné augmente la défense du village (0→5).",
		"type": "combat",
		"categorie": "annexe",
		"objectif": 4,
		"recompense_xp": 500, "recompense_berry": 800,
		"recompenses_objets": [{"item_id": 12, "quantity": 3}],
		"etapes": ["Parler à Genzo", "Fournir 3 ressources ou 3 sparrings", "Compteur défense village 0→5", "Terminer → défense village +, preview loyauté"],
	},
	"c5_loyaute": {
		"titre": "Qu'est-ce que la loyauté ?",
		"description": "Parle à Genzo après l'entraînement. Il explique le futur système de loyauté des îles (réputation par île).",
		"type": "dialogue",
		"categorie": "annexe",
		"objectif": 2,
		"recompense_xp": 200, "recompense_berry": 320,
		"recompenses_objets": [],
		"etapes": ["Parler à Genzo", "Il explique le système de loyauté des îles"],
	},
	"c5_jardin": {
		"titre": "Le jardin de Bellemère",
		"description": "Va au jardin de mandariniers, lis l'inscription sur la tombe de Bellemère (mentionnée, jamais rencontrée), protège le jardin d'une attaque.",
		"type": "exploration",
		"categorie": "annexe",
		"objectif": 3,
		"recompense_xp": 480, "recompense_berry": 760,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}, {"item_id": 109, "quantity": 1}],
		"etapes": ["Aller au jardin de mandariniers", "Lire l'inscription sur la tombe", "Protéger le jardin → plant de mandarinier"],
	},

	# 🟢 Zone
	"coco_mandarines": {
		"titre": "Récolte de mandarines",
		"description": "Cueillir 6 mandarines dans le jardin de Bellemère.",
		"type": "collecte",
		"categorie": "zone",
		"objectif": 6,
		"recompense_xp": 100, "recompense_berry": 180,
		"recompenses_objets": [{"item_id": 109, "quantity": 6}],
	},
	"coco_patrouille": {
		"titre": "Hommes d'Arlong",
		"description": "Tuer 4 hommes-poissons qui rackettent les habitants de Cocoyashi.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 4,
		"recompense_xp": 200, "recompense_berry": 320,
		"recompenses_objets": [{"item_id": 2, "quantity": 1}, {"item_id": 110, "quantity": 4}],
	},
	"coco_requins": {
		"titre": "Requins de la côte",
		"description": "Tuer 2 requins près du quai de Cocoyashi.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 2,
		"recompense_xp": 250, "recompense_berry": 400,
		"recompenses_objets": [{"item_id": 111, "quantity": 2}],
	},

	# ============================================================
	# CHAPITRE 6 — LOGUETOWN
	# ============================================================

	# 🔴 Histoire
	"c6_arrivee": {
		"titre": "La ville de la Marine",
		"description": "Arrive au port de Loguetown. Bâtiments Marine reconstruits, reste en ruines. Si emblème posé à Cocoyashi : les gardes reconnaissent le symbole → attaque immédiate, vu comme pirate.",
		"type": "exploration",
		"categorie": "histoire",
		"objectif": 2,
		"recompense_xp": 300, "recompense_berry": 500,
		"recompenses_objets": [],
		"etapes": ["Arriée au port → constater l'état", "Parler au capitaine du ferry → Marine contrôle Grand Line"],
		"condition_si_pirate": "attaque_gardes_entree",
	},
	"c6_passage_payer": {
		"titre": "Payer son passage",
		"description": "CHOIX 1 — Va au bureau des visas, paie 500 berry, obtiens le visa Grand Line. Indisponible si emblème posé à Cocoyashi (vu comme pirate).",
		"type": "dialogue",
		"categorie": "histoire",
		"objectif": 3,
		"recompense_xp": 200, "recompense_berry": -500,
		"recompenses_objets": [{"item_id": 995, "quantity": 1}],
		"etapes": ["Aller au bureau des visas", "Payer 500 berry", "Obtenir le visa → réputation Marine +"],
		"indisponible_si": "pirate_tag_loguetown",
	},
	"c6_passage_forcer": {
		"titre": "Forcer le passage",
		"description": "CHOIX 2 — Refuse de payer (ou attaque directe si emblème posé). Tue 5 soldats, monte au QG, combat Smoker (fuite scénarisée), fuis par les toits. Seule option si emblème posé.",
		"type": "boss",
		"categorie": "histoire",
		"objectif": 4,
		"recompense_xp": 800, "recompense_berry": 1500,
		"recompenses_objets": [],
		"etapes": ["Refuser de payer / être attaqué", "Tuer 5 soldats dans la rue", "Monter au QG → combat Smoker (fuite scénarisée)", "S'échapper par les toits → passage forcé, prime pirate si emblème"],
	},
	"c6_echafaud": {
		"titre": "Le symbole sur l'échafaud",
		"description": "Monte sur l'échafaud de Roger. CHOIX : poser ton symbole (défi au Gouvernement) ou non. Si oui : baisse avis population, hausse réputation révolutionnaire, prime du Gouvernement Mondial.",
		"type": "choix",
		"categorie": "histoire",
		"objectif": 3,
		"recompense_xp": 900, "recompense_berry": 1500,
		"recompenses_objets": [],
		"etapes": ["Monter sur l'échafaud", "CHOIX : poser symbole ou non", "Si oui → prime Gouvernement Mondial"],
		"etape_choix": 1,
		"choix": {
			"poser_symbole": {"consequence": "pirate_tag_loguetown", "prime": 1000000, "hostilite_marine": 30, "hostilite_gm": 20},
			"ne_rien_faire": {},
		},
	},
	"c6_mistral": {
		"titre": "Les bordereaux de Mistral",
		"description": "Repère Mistral (agent Cipher Pol) sur la grand-place, suis-le jusqu'au marché noir, vole 3 bordereaux de paiement. Preuve qu'il paie pour faire taire les témoins.",
		"type": "collecte",
		"categorie": "histoire",
		"objectif": 4,
		"recompense_xp": 1000, "recompense_berry": 1700,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}, {"item_id": 994, "quantity": 3}],
		"etapes": ["Repérer Mistral sur la grand-place", "Le suivre jusqu'au marché noir", "Voler 3 bordereaux (pickpocket/combat)", "Lire les bordereaux → preuve"],
	},
	"c6_smoker": {
		"titre": "Smoker le incorruptible",
		"description": "Entre dans le QG Marine, dialogue avec Smoker (il poursuit par devoir, pas par haine). Combat de fuite scénarisé impossible à gagner seul.",
		"type": "boss",
		"categorie": "histoire",
		"objectif": 3,
		"recompense_xp": 1200, "recompense_berry": 2100,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
		"etapes": ["Entrer dans le QG Marine", "Dialoguer avec Smoker", "Combat de fuite scénarisé → s'échapper"],
	},
	"c6_depart": {
		"titre": "Cap sur Grand Line",
		"description": "Retourne au port avec le visa (si payé) ou après la fuite forcée. Embarque sur la Lanterne → cinématique de départ vers Grand Line.",
		"type": "exploration",
		"categorie": "histoire",
		"objectif": 2,
		"recompense_xp": 900, "recompense_berry": 1600,
		"recompenses_objets": [],
		"etapes": ["Retourner au port", "Embarquer → cinématique départ Grand Line"],
	},

	# 🟡 Annexe
	"c6_reconstruction": {
		"titre": "Aider à reconstruire",
		"description": "Parle au maire : la ville a besoin d'aide. Livrer 6 planches de bois, 5 vivres, réparer 3 panneaux. Débloque les commerces.",
		"type": "livraison",
		"categorie": "annexe",
		"objectif": 4,
		"recompense_xp": 400, "recompense_berry": 650,
		"recompenses_objets": [{"item_id": 12, "quantity": 3}],
		"etapes": ["Parler au maire", "Livrer 6 planches de bois", "Livrer 5 vivres", "Réparer 3 panneaux → réputation ville +"],
	},
	"c6_tashigi": {
		"titre": "Donjon de Tashigi",
		"description": "Va au quartier de Tashigi, franchis 2 salles de gardes, vaincs Tashigi. Récompense : équipement Marine.",
		"type": "boss",
		"categorie": "annexe",
		"objectif": 3,
		"recompense_xp": 600, "recompense_berry": 1000,
		"recompenses_objets": [{"item_id": 200, "quantity": 1}],
		"etapes": ["Aller au quartier de Tashigi", "Franchir 2 salles de gardes", "Boss : vaincre Tashigi → équipement Marine"],
	},
	"c6_arene": {
		"titre": "Les prétendants au titre de Roger",
		"description": "Inscris-toi à l'arène sur la grand-place. Enchaîne 10 niveaux de combat PvE contre des prétendants de plus en plus forts. Récompenses croissantes.",
		"type": "boss",
		"categorie": "annexe",
		"objectif": 10,
		"recompense_xp": 1500, "recompense_berry": 3000,
		"recompenses_objets": [{"item_id": 201, "quantity": 1}],
		"etapes": ["S'inscrire à l'arène", "Niveaux 2-10 : prétendants de plus en plus forts", "Vaincre le niveau 10 → récompenses max"],
	},
	"c6_erudit": {
		"titre": "Le vieil érudit",
		"description": "Parle au Vieil érudit (PNJ random, grand-place de Loguetown). Il raconte qu'une bibliothèque secrète existe dans le manoir de Kaya à Sirop avec une copie de ponéglyphe. Débloque la quête cachée c3_bibliotheque.",
		"type": "dialogue",
		"categorie": "annexe",
		"objectif": 2,
		"recompense_xp": 150, "recompense_berry": 250,
		"recompenses_objets": [],
		"etapes": ["Parler au Vieil érudit (PNJ random grand-place)", "Quête c3_bibliotheque débloquée → retour Sirop"],
		"debloque_quete": "c3_bibliotheque",
	},

	# 🟢 Zone
	"logue_filous": {
		"titre": "Filous du quai",
		"description": "Tuer 3 filous qui volent les marchandises du quai de Loguetown.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 3,
		"recompense_xp": 150, "recompense_berry": 250,
		"recompenses_objets": [{"item_id": 2, "quantity": 1}, {"item_id": 112, "quantity": 3}],
	},
	"logue_bois": {
		"titre": "Bois des ruines",
		"description": "Récupérer 6 planches de bois dans les ruines de Loguetown.",
		"type": "collecte",
		"categorie": "zone",
		"objectif": 6,
		"recompense_xp": 100, "recompense_berry": 200,
		"recompenses_objets": [{"item_id": 100, "quantity": 6}],
	},
	"logue_fer": {
		"titre": "Fer des épaves",
		"description": "Récupérer 5 morceaux de fer sur les épaves du port de Loguetown.",
		"type": "collecte",
		"categorie": "zone",
		"objectif": 5,
		"recompense_xp": 120, "recompense_berry": 220,
		"recompenses_objets": [{"item_id": 104, "quantity": 5}],
	},
	"logue_marins": {
		"titre": "Marins déserteurs",
		"description": "Tuer 3 marins déserteurs cachés dans les ruines de Loguetown.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 3,
		"recompense_xp": 200, "recompense_berry": 350,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"logue_rats": {
		"titre": "Rats des égouts",
		"description": "Tuer 6 rats dans les égouts reconstruits de Loguetown.",
		"type": "combat",
		"categorie": "zone",
		"objectif": 6,
		"recompense_xp": 80, "recompense_berry": 140,
		"recompenses_objets": [{"item_id": 103, "quantity": 6}],
	},
}
