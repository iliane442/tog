extends RefCounted

# Quêtes de la trame révolutionnaire — Acte I : East Blue
# Format identique à quetes_fushia.gd : DEFINITIONS avec titre, description,
# objectif, recompenses. Les types (collecte, combat, exploration, dialogue,
# livraison, sabotage, liberation, calque, boss) sont interprétés par quest_manager.

const DEFINITIONS := {
	# ============================================================
	# CHAPITRE 0 — Fushia
	# ============================================================
	"rev_c0_bar": {
		"titre": "Le bar de Makino",
		"description": "Servir au bar de Makino. Écoute les habitants se plaindre de la Marine et des taxes abusives. Un client laissera tomber un pamphlet révolutionnaire — le ramasser change tout.",
		"type": "dialogue",
		"objectif": 3,
		"recompense_xp": 90, "recompense_berry": 180,
		"recompenses_objets": [{"item_id": 12, "quantity": 2}],
	},
	"fushia_guet": {
		"titre": "Le guet des contrebandiers",
		"description": "Repousse trois guetteurs pirates au camp du nord. Depuis le village, prends le chemin du bois à l'ouest puis suis le sentier entre la forêt et le verger. La Marine laisse faire tant que les bandits ne gênent pas le Gouvernement.",
		"type": "combat",
		"objectif": 3,
		"recompense_xp": 150, "recompense_berry": 260,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"rev_c0_fanal": {
		"titre": "Le fanal de Corbin",
		"description": "Passe le camp du nord et rends-toi au vieux fanal, au pied du phare sur la pointe nord-est. Corbin te confiera la goélette la Lanterne et un pamphlet de l'Armée Révolutionnaire. Les ponéglyphes ne sont pas en East Blue — le premier calque est sur la Grand Line.",
		"type": "exploration",
		"objectif": 1,
		"recompense_xp": 200, "recompense_berry": 300,
		"recompenses_objets": [{"item_id": 865, "quantity": 1}],
	},
	"rev_c0_cellule": {
		"titre": "La première cellule",
		"description": "Une cellule clandestine de l'Armée Révolutionnaire existe à Fushia. Rencontre ses membres, distribue des tracts et recrute des sympathisants. La Marine découvre l'opération : il faut s'enfuir par la Grotte des Os.",
		"type": "collecte",
		"objectif": 3,
		"recompense_xp": 250, "recompense_berry": 400,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},

	# ============================================================
	# CHAPITRE 0b — Île Corail (nouvelle)
	# ============================================================
	"rev_c0b_taxe": {
		"titre": "La taxe du collecteur",
		"description": "Observe les rondes du collecteur de taxes de la Marine et de ses hommes sur l'île Corail. Note que l'argent part vers un navire de la Marine, pas vers une banque locale.",
		"type": "exploration",
		"objectif": 3,
		"recompense_xp": 180, "recompense_berry": 280,
		"recompenses_objets": [{"item_id": 865, "quantity": 1}],
	},
	"rev_c0b_journal": {
		"titre": "Le journal des pêcheurs",
		"description": "Récupère le carnet de comptes du village de Corail : prouve que la taxe a doublé en cinq ans sans raison officielle.",
		"type": "collecte",
		"objectif": 1,
		"recompense_xp": 220, "recompense_berry": 350,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"rev_c0b_cellule": {
		"titre": "La cellule de Corail",
		"description": "Rencontre les pêcheurs résistants de l'île Corail. Distribue des tracts et organise le refus collectif de payer la taxe.",
		"type": "dialogue",
		"objectif": 3,
		"recompense_xp": 260, "recompense_berry": 420,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"rev_c0b_collecteur": {
		"titre": "Le collecteur",
		"description": "Affronte le collecteur de taxes quand il vient saisir les bateaux des pêcheurs. Le vaincre et récupérer l'argent — qui sera rendu aux pêcheurs.",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 400, "recompense_berry": 650,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},

	# ============================================================
	# CHAPITRE 1 — Shells Town
	# ============================================================
	"rev_c1_registres": {
		"titre": "Les registres de Morgan",
		"description": "Infiltre la base de la Marine la nuit et vole les registres des exactions de Morgan (taxes abusives, travaux forcés). Ramène les preuves à Coby.",
		"type": "livraison",
		"objectif": 3,
		"recompense_xp": 300, "recompense_berry": 500,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c1_conseiller": {
		"titre": "Coby le réformateur",
		"description": "Coby hésite : dénoncer Morgan publiquement ou le livrer à la justice officielle ? Aide-le à choisir la voie de la justice, pas de la vengeance.",
		"type": "dialogue",
		"objectif": 1,
		"recompense_xp": 200, "recompense_berry": 320,
		"recompenses_objets": [{"item_id": 12, "quantity": 2}],
	},
	"shells_ravitaillement": {
		"titre": "La statue de la honte",
		"description": "La statue de Morgan est financée par le fer volé aux artisans. Sabote le chantier et distribue le fer volé aux pauvres. Lise organise la résistance passive.",
		"type": "sabotage",
		"objectif": 3,
		"recompense_xp": 120, "recompense_berry": 200,
		"recompenses_objets": [{"item_id": 12, "quantity": 2}],
	},
	"shells_patrouille": {
		"titre": "La patrouille de la terreur",
		"description": "Les soldats de Morgan matraquent les habitants de Shells Town. Affronte-les en guérilla urbaine — deux marins au nord de la rue du port, le sergent à l'esplanade.",
		"type": "combat",
		"objectif": 3,
		"recompense_xp": 160, "recompense_berry": 260,
		"recompenses_objets": [{"item_id": 2, "quantity": 1}],
	},
	"shells_morgan": {
		"titre": "Le tyran démasqué",
		"description": "Monte à l'esplanade et entre dans la base de la Marine. Vaincs la garnison pour ouvrir la grille, puis affronte le capitaine Morgan dans sa salle de commandement. Le livrer à la justice populaire plutôt que le tuer.",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 500, "recompense_berry": 800,
		"recompenses_objets": [{"item_id": 866, "quantity": 2}],
	},

	# ============================================================
	# CHAPITRE 1b — Île Brume (nouvelle)
	# ============================================================
	"rev_c1b_phare": {
		"titre": "Le phare dans la brume",
		"description": "Monte au phare abandonné de l'île Brume et allume le feu. Le faisceau révèle un chenal secret entre les récifs.",
		"type": "exploration",
		"objectif": 1,
		"recompense_xp": 200, "recompense_berry": 320,
		"recompenses_objets": [{"item_id": 865, "quantity": 1}],
	},
	"rev_c1b_convoi": {
		"titre": "Les contrebandiers",
		"description": "Aide les contrebandiers de l'île Brume à faire passer une cargaison de vivres vers une île voisine taxée. Évite la patrouille de la Marine.",
		"type": "livraison",
		"objectif": 1,
		"recompense_xp": 280, "recompense_berry": 450,
		"recompenses_objets": [{"item_id": 14, "quantity": 4}],
	},
	"rev_c1b_contact": {
		"titre": "Le contact révolutionnaire",
		"description": "Rencontre le chef des contrebandiers — un ancien membre de l'Armée Révolutionnaire. Il donne les coordonnées d'une cellule à Orange Town.",
		"type": "dialogue",
		"objectif": 1,
		"recompense_xp": 180, "recompense_berry": 280,
		"recompenses_objets": [{"item_id": 865, "quantity": 1}],
	},
	"rev_c1b_patrouille": {
		"titre": "La patrouille de la brume",
		"description": "Repousse une patrouille de la Marine qui tente de forcer le chenal secret de l'île Brume.",
		"type": "combat",
		"objectif": 3,
		"recompense_xp": 240, "recompense_berry": 380,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},

	# ============================================================
	# CHAPITRE 2 — Orange Town
	# ============================================================
	"trm_c2_chien": {
		"titre": "Chouchou et la boutique",
		"description": "Le chien de la boutique refuse de quitter son magasin vide. Le propriétaire a été tué par les hommes de Baggy. Protéger le chien, c'est protéger la mémoire du village.",
		"type": "dialogue",
		"objectif": 1,
		"recompense_xp": 180, "recompense_berry": 280,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"rev_c2_cellule": {
		"titre": "La cellule d'Orange Town",
		"description": "Rencontre Boodle et les résistants locaux d'Orange Town. Ils organisent des distributions clandestines de nourriture aux familles spoliées par Baggy.",
		"type": "dialogue",
		"objectif": 3,
		"recompense_xp": 260, "recompense_berry": 420,
		"recompenses_objets": [{"item_id": 12, "quantity": 3}],
	},
	"orange_baggy": {
		"titre": "Les vérités de Baggy",
		"description": "Vaincs Baggy le Clown dans son chapiteau au bout du sentier des falaises. Dans son butin, trouve un message de Roger : « Cherche les pierres qui racontent la vérité — elles sont sur la Grand Line. »",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 420, "recompense_berry": 720,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c2_nami": {
		"titre": "La voleuse qui sait",
		"description": "Nami, voleuse, a entendu parler des ponéglyphes et de la Grand Line. Elle accepte d'aider le joueur — elle déteste le Gouvernement encore plus que les pirates. Elle devient une alliée et informatrice, sans jamais monter à bord.",
		"type": "dialogue",
		"objectif": 1,
		"recompense_xp": 200, "recompense_berry": 320,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},

	# ============================================================
	# CHAPITRE 2b — Île des Cerisiers (nouvelle)
	# ============================================================
	"rev_c2b_instituteur": {
		"titre": "L'instituteur d'Ohara",
		"description": "Rencontre le vieil instituteur de l'île des Cerisiers — un ancien d'Ohara. Il raconte le Buster Call, la destruction de l'île, et pourquoi l'histoire a été effacée.",
		"type": "dialogue",
		"objectif": 1,
		"recompense_xp": 280, "recompense_berry": 450,
		"recompenses_objets": [{"item_id": 865, "quantity": 1}],
	},
	"rev_c2b_cahiers": {
		"titre": "Les cahiers interdits",
		"description": "Récupère les cahiers des élèves de l'école clandestine : ils contiennent des bribes de la véritable histoire, apprises en cachette.",
		"type": "collecte",
		"objectif": 3,
		"recompense_xp": 240, "recompense_berry": 380,
		"recompenses_objets": [{"item_id": 16, "quantity": 3}],
	},
	"rev_c2b_milice": {
		"titre": "La milice du village",
		"description": "Des soldats du Gouvernement viennent fermer l'école clandestine de l'île des Cerisiers. Repousse-les avec les habitants.",
		"type": "combat",
		"objectif": 3,
		"recompense_xp": 260, "recompense_berry": 420,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"rev_c2b_serment": {
		"titre": "Le serment des cerisiers",
		"description": "Plante un cerisier sur la place du village de l'île des Cerisiers — symbole que la connaissance survit malgré le Gouvernement.",
		"type": "exploration",
		"objectif": 1,
		"recompense_xp": 200, "recompense_berry": 320,
		"recompenses_objets": [{"item_id": 135, "quantity": 2}],
	},

	# ============================================================
	# CHAPITRE 3 — Village de Sirop
	# ============================================================
	"trm_c3_kaya": {
		"titre": "La veillée du village",
		"description": "Sur la colline de Sirop, des hommes de Kuro surveillent le manoir de Kaya. Observe leurs rondes depuis les crêtes du village, puis signale-les aux gardes.",
		"type": "exploration",
		"objectif": 3,
		"recompense_xp": 350, "recompense_berry": 560,
		"recompenses_objets": [{"item_id": 12, "quantity": 3}],
	},
	"trm_c3_atelier": {
		"titre": "Les caches de Kuro",
		"description": "Fouille les trois planques de Kuro : à la lisière est, près de la source et au vieux moulin. Tu y trouveras des plans d'assassinat et des listes de noms dénoncés au Gouvernement.",
		"type": "sabotage",
		"objectif": 3,
		"recompense_xp": 450, "recompense_berry": 720,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c3_kuro": {
		"titre": "Protéger Kaya",
		"description": "Entre dans le manoir au sommet de la colline, traverse la galerie et affronte Kuro dans le grand salon. Le vaincre pour protéger Kaya — et la livrer aux autorités du village.",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 640, "recompense_berry": 1100,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c3_argent": {
		"titre": "L'école clandestine",
		"description": "La bibliothèque secrète de Kaya contient des livres interdits sur le Siècle Oublié, recopiés par son grand-père avant le Buster Call d'Ohara. Aucun calque ici — mais la preuve que les ponéglyphes existent sur la Grand Line.",
		"type": "collecte",
		"objectif": 1,
		"recompense_xp": 520, "recompense_berry": 860,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},

	# ============================================================
	# CHAPITRE 3b — Île du Crochet (nouvelle)
	# ============================================================
	"rev_c3b_village": {
		"titre": "Le village du Crochet",
		"description": "Explore le village de l'île du Crochet. Les habitants racontent pourquoi ils ont quitté la piraterie — la plupart ont vu leurs capitaines tuer des innocents.",
		"type": "dialogue",
		"objectif": 3,
		"recompense_xp": 220, "recompense_berry": 350,
		"recompenses_objets": [{"item_id": 865, "quantity": 1}],
	},
	"rev_c3b_prime": {
		"titre": "La prime sur leur tête",
		"description": "La Marine a déclaré une prime sur les « pirates dissidents » de l'île du Crochet. Convaincs le capitaine de la garnison locale de retirer l'avis — preuves à l'appui.",
		"type": "livraison",
		"objectif": 1,
		"recompense_xp": 300, "recompense_berry": 480,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"rev_c3b_volontaires": {
		"titre": "Les volontaires",
		"description": "Certains pirates dissidents de l'île du Crochet veulent rejoindre l'Armée Révolutionnaire. Recrute-les comme éclaireurs pour la Grand Line.",
		"type": "dialogue",
		"objectif": 3,
		"recompense_xp": 260, "recompense_berry": 420,
		"recompenses_objets": [{"item_id": 865, "quantity": 1}],
	},
	"rev_c3b_capitaine": {
		"titre": "Le repaire du capitaine",
		"description": "Affronte le capitaine déchu de l'île du Crochet qui veut vendre l'île au Gouvernement. Le vaincre et prendre la carte de la route vers le Baratie.",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 420, "recompense_berry": 680,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},

	# ============================================================
	# CHAPITRE 4 — Baratie
	# ============================================================
	"trm_c4_baratie": {
		"titre": "La règle de Zeff",
		"description": "Zeff raconte pourquoi il a quitté la piraterie : il a vu des hommes mourir de faim alors qu'il avait de quoi les nourrir. « La nourriture est un droit, pas un privilège. » Johnny et Yosaku deviennent des alliés de confiance.",
		"type": "dialogue",
		"objectif": 3,
		"recompense_xp": 560, "recompense_berry": 900,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c4_mihawk": {
		"titre": "La leçon de Mihawk",
		"description": "Mihawk, le plus grand sabreur du monde, détruit la flotte de Krieg par ennui. Le duel contre lui est une défaite scénarisée — le joueur comprend que la force individuelle ne suffit pas. Il faut une armée.",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 300, "recompense_berry": 500,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c4_krieg": {
		"titre": "La flotte de Krieg",
		"description": "Repousse la flotte de Don Krieg avec l'aide des habitants du Baratie. Krieg vaincu, Gin choisit de fuir. Dans les cales, trouve un vieux coffre de pièces de Roger — mais pas de ponéglyphe.",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 600, "recompense_berry": 1000,
		"recompenses_objets": [{"item_id": 866, "quantity": 2}],
	},

	# ============================================================
	# CHAPITRE 5 — Village Coco
	# ============================================================
	"trm_c4_bouteille": {
		"titre": "Le jardin de Bellemère",
		"description": "La mère adoptive de Nami a été tuée par Arlong. Son jardin de mandariniers est un symbole de liberté. Le protéger, c'est honorer sa mémoire.",
		"type": "exploration",
		"objectif": 1,
		"recompense_xp": 480, "recompense_berry": 760,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c4_compteuse": {
		"titre": "Nezumi le corrompu",
		"description": "Le capitaine Marine Nezumi vole l'argent de Nami au nom d'un mandat bidon — en réalité il travaille pour le Gouvernement Mondial. Le vaincre révèle le lien entre la Marine locale et le régime mondial.",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 720, "recompense_berry": 1250,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c4_arlong": {
		"titre": "Arlong Park",
		"description": "Libère le village Coco en affrontant Arlong et ses hommes — Hachi, Kuroobi, Chew — puis Arlong lui-même dans la salle des cartes. Le joueur affronte Arlong avec toute la population levée contre lui : première révolte populaire.",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 950, "recompense_berry": 1600,
		"recompenses_objets": [{"item_id": 866, "quantity": 2}],
	},
	"trm_c4_sel": {
		"titre": "« Aide-moi »",
		"description": "Nami prononce enfin sa demande. Le joueur pose son drapeau révolutionnaire sur le toit d'Arlong Park. Dans les archives, trouve la preuve que la Marine savait et ne faisait rien — mais aucun calque.",
		"type": "exploration",
		"objectif": 1,
		"recompense_xp": 600, "recompense_berry": 1000,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},

	# ============================================================
	# CHAPITRE 5b — Tequila Wolf (nouvelle)
	# ============================================================
	"rev_c5b_pont": {
		"titre": "Le pont inachevé",
		"description": "Explore le chantier du pont géant de Tequila Wolf. Les esclaves murmurent que le pont mène à « nulle part » — ordonné par le Gouvernement pour occuper les prisonniers depuis 800 ans.",
		"type": "exploration",
		"objectif": 3,
		"recompense_xp": 400, "recompense_berry": 650,
		"recompenses_objets": [{"item_id": 865, "quantity": 1}],
	},
	"rev_c5b_revolte": {
		"titre": "La révolte des esclaves",
		"description": "Organise une révolte passive à Tequila Wolf : ralentir le travail, saboter les outils, distribuer la nourriture équitablement.",
		"type": "sabotage",
		"objectif": 3,
		"recompense_xp": 450, "recompense_berry": 720,
		"recompenses_objets": [{"item_id": 12, "quantity": 3}],
	},
	"rev_c5b_gardien": {
		"titre": "Le gardien de Tequila Wolf",
		"description": "Affronte le capitaine de la garnison de Tequila Wolf qui frappe les esclaves. Le vaincre et libérer les prisonniers politiques.",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 600, "recompense_berry": 1000,
		"recompenses_objets": [{"item_id": 866, "quantity": 2}],
	},
	"rev_c5b_fuite": {
		"titre": "La fuite",
		"description": "Quitte Tequila Wolf avec les esclaves libérés. Certains rejoignent l'Armée Révolutionnaire comme combattants.",
		"type": "liberation",
		"objectif": 5,
		"recompense_xp": 500, "recompense_berry": 800,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},

	# ============================================================
	# CHAPITRE 6 — Loguetown
	# ============================================================
	"trm_c5b_registre": {
		"titre": "L'échafaud de la vérité",
		"description": "Monte sur la plateforme où Roger a été exécuté et dépose un pamphlet révolutionnaire — un acte de défi public. La foule est saisie.",
		"type": "exploration",
		"objectif": 1,
		"recompense_xp": 900, "recompense_berry": 1500,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c5b_comptoir": {
		"titre": "Le marché des traîtres",
		"description": "Mistral, agent du Gouvernement, achète les témoignages des habitants pour les faire taire. Infiltre le marché et récupère les bordereaux de paiement. Mistral détient un plan de la Grand Line montrant où sont les ponéglyphes.",
		"type": "collecte",
		"objectif": 3,
		"recompense_xp": 1000, "recompense_berry": 1700,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c5b_fourgant": {
		"titre": "Smoker le incorruptible",
		"description": "Smoker poursuit le joueur à travers Loguetown — non par haine, mais par devoir. Combat de fuite impossible à gagner seul. Un homme au manteau vert intervient mystérieusement.",
		"type": "boss",
		"objectif": 1,
		"recompense_xp": 1200, "recompense_berry": 2100,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
	"trm_c5b_visa": {
		"titre": "Le départ clandestin",
		"description": "Quitte Loguetown comme un révolutionnaire en mission. Le journal de bord s'ouvre sur un nouveau cap : Reverse Mountain, où une cellule de l'Armée Révolutionnaire attend. Zéro calque en East Blue — les ponéglyphes sont sur la Grand Line.",
		"type": "exploration",
		"objectif": 1,
		"recompense_xp": 900, "recompense_berry": 1600,
		"recompenses_objets": [{"item_id": 866, "quantity": 1}],
	},
}
