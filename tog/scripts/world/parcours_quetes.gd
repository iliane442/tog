extends RefCounted

# Les événements et lieux désignent les interactions qui valident chaque étape.
const DEFINITIONS := {
	"c0_corbin_promesse": {
		"lieu": "village_fushia",
		"etapes": [
			{"action": "dialogue", "scene": ["village_fushia", "fushia"], "texte": "Donner sa parole à Corbin", "nombre": 1},
		],
	},
	"c0_depart": {
		"lieu": "village_fushia",
		"etapes": [
			{"action": "arrivee", "scene": "shells_town", "texte": "Débarquer à Shells Town", "nombre": 1},
		],
	},
	"c0_histoires": {
		"lieu": "village_fushia",
		"etapes": [
			{"action": "repere", "scene": "village_fushia", "texte": "Écouter les histoires de Fushia", "nombre": 3},
		],
	},
	"fushia_guet": {
		"lieu": "map",
		"etapes": [
			{"action": "repere", "scene": "fushia", "texte": "Observer le camp des guetteurs", "nombre": 1},
			{"action": "combat", "scene": "fushia", "texte": "Vaincre trois guetteurs de Fushia", "nombre": 3},
		],
	},
	"fushia_bois": {
		"lieu": "map",
		"etapes": [
			{"action": "recolte", "scene": "fushia", "texte": "Ramasser cinq morceaux de bois flotté", "nombre": 5},
		],
	},
	"fushia_nasses": {
		"lieu": "fushia",
		"etapes": [
			{"action": "recolte", "scene": "fushia", "texte": "Relever trois nasses de pêche", "nombre": 3},
		],
	},
	"fushia_sangliers": {
		"lieu": "mont_corvo",
		"etapes": [
			{"action": "combat", "scene": "mont_corvo", "texte": "Vaincre quatre sangliers du mont Corvo", "nombre": 4},
		],
	},
	"fushia_grotte": {
		"lieu": "mont_corvo",
		"etapes": [
			{"action": "combat", "scene": "donjon_corvo", "texte": "Vaincre le Gardien des Os", "nombre": 1},
		],
	},
	"c1_ravitaillement": {
		"lieu": "shells_town",
		"etapes": [
			{"action": "repere", "scene": "shells_town", "texte": "Examiner l'entrée du commerce", "nombre": 1},
			{"action": "combat", "scene": "shells_town", "texte": "Vaincre deux hommes de Morgan", "nombre": 2},
		],
	},
	"c1_documents": {
		"lieu": "shells_town",
		"etapes": [
			{"action": "repere", "scene": "donjon_morgan", "texte": "Examiner les trois bureaux de la base Marine", "nombre": 3},
		],
	},
	"shells_morgan": {
		"lieu": "shells_town",
		"etapes": [
			{"action": "combat", "scene": "donjon_morgan", "texte": "Vaincre les deux gardes de la base", "nombre": 2, "cibles": ["GardeOuest", "GardeEst"]},
			{"action": "combat", "scene": "donjon_morgan", "texte": "Vaincre le capitaine Morgan", "nombre": 1, "cibles": ["CapitaineMorgan"]},
		],
	},
	"c1_coby": {
		"lieu": "shells_town",
		"etapes": [
			{"action": "choix_pnj", "scene": "shells_town", "texte": "Conseiller Coby sur le sort de Morgan", "nombre": 1},
		],
	},
	"shells_ravitaillement": {
		"lieu": "shells_town",
		"etapes": [
			{"action": "recolte", "scene": "shells_town", "texte": "Récupérer quatre caisses de fer", "nombre": 4},
			{"action": "livraison", "scene": "shells_town", "texte": "Livrer quatre morceaux de fer à Lise", "nombre": 1, "objet": "16", "quantite": 4},
		],
	},
	"shells_patrouille": {
		"lieu": "shells_town",
		"etapes": [
			{"action": "combat", "scene": "shells_town", "texte": "Vaincre trois marins en patrouille", "nombre": 3},
		],
	},
	"shells_rats": {
		"lieu": "shells_town",
		"etapes": [
			{"action": "combat", "scene": "shells_town", "texte": "Cliquer sur le bateau des cales du port pour affronter les cinq rats en un seul combat", "nombre": 5, "ennemi": "Rat des cales", "mob": 25},
		],
	},
	"shells_fer": {
		"lieu": "shells_town",
		"etapes": [
			{"action": "livraison", "scene": "shells_town", "texte": "Remettre quatre morceaux de fer récupérés dans la zone", "nombre": 1, "objet": "16", "quantite": 4},
		],
	},
	"orange_baggy": {
		"lieu": "orange_town",
		"etapes": [
			{"action": "combat", "scene": "orange_town", "texte": "Vaincre les trois hommes du chapiteau", "nombre": 3},
			{"action": "combat", "scene": "chapiteau_baggy", "texte": "Vaincre Baggy dans son chapiteau", "nombre": 1},
		],
	},
	"c2_zone_libre": {
		"lieu": "orange_town", "prerequis": "orange_baggy",
		"etapes": [
			{"action": "arrivee", "scene": "orange_town", "texte": "Revenir à Orange Town après la défaite de Baggy", "nombre": 1},
		],
	},
	"c2_chouchou": {
		"lieu": "orange_town",
		"etapes": [
			{"action": "combat", "scene": "orange_town", "texte": "Protéger la boutique en vainquant un homme de Baggy", "nombre": 1},
		],
	},
	"c2_resistance": {
		"lieu": "orange_town",
		"etapes": [
			{"action": "livraison", "scene": "orange_town", "texte": "Remettre trois rations aux familles d'Orange Town", "nombre": 1, "objet": "14", "quantite": 3},
		],
	},
	"c2_patrouille": {
		"lieu": "orange_town",
		"etapes": [
			{"action": "combat", "scene": "orange_town", "texte": "Vaincre les trois gardiens du chapiteau", "nombre": 3},
		],
	},
	"orange_oranges": {
		"lieu": "orange_town",
		"etapes": [
			{"action": "recolte", "scene": "orange_town", "texte": "Récolter six denrées autour du verger", "nombre": 6},
		],
	},
	"orange_rats": {
		"lieu": "orange_town",
		"etapes": [
			{"action": "defi", "scene": "orange_town", "texte": "Chasser quatre nuisibles de la boutique", "nombre": 4, "ennemi": "Nuisible de la boutique", "mob": 18},
		],
	},
	"trm_c3_kuro": {
		"lieu": "syrup_village",
		"etapes": [
			{"action": "lecture", "scene": "syrup_village", "texte": "Observer les trois positions autour du village", "nombre": 3},
			{"action": "combat", "scene": "donjon_manoir_kaya", "texte": "Vaincre Kuro dans le manoir de Kaya", "nombre": 1},
		],
	},
	"c3_bibliotheque": {
		"lieu": "syrup_village", "prerequis": "c6_erudit",
		"etapes": [
			{"action": "repere", "scene": "donjon_manoir_kaya", "texte": "Examiner la bibliothèque du manoir", "nombre": 1},
		],
	},
	"c3_poneglyphe": {
		"lieu": "syrup_village", "prerequis": "c3_bibliotheque",
		"etapes": [
			{"action": "repere", "scene": "syrup_village", "texte": "Étudier la copie de ponéglyphe", "nombre": 1},
		],
	},
	"c3_ecoles": {
		"lieu": "syrup_village", "prerequis": "trm_c3_kuro",
		"etapes": [
			{"action": "dialogue", "scene": "syrup_village", "texte": "Parler à Kaya de l'argent des écoles", "nombre": 1},
		],
	},
	"c3_veillee": {
		"lieu": "syrup_village",
		"etapes": [
			{"action": "lecture", "scene": "syrup_village", "texte": "Observer trois positions depuis les crêtes", "nombre": 3},
		],
	},
	"c3_caches": {
		"lieu": "syrup_village",
		"etapes": [
			{"action": "lecture", "scene": "syrup_village", "texte": "Examiner les caches de la lisière, de la source et du moulin", "nombre": 3},
		],
	},
	"syrup_herbes": {
		"lieu": "syrup_village",
		"etapes": [
			{"action": "recolte", "scene": "syrup_village", "texte": "Cueillir cinq herbes médicinales", "nombre": 5},
		],
	},
	"syrup_guet": {
		"lieu": "syrup_village",
		"etapes": [
			{"action": "combat", "scene": "syrup_village", "texte": "Vaincre les trois maraudeurs", "nombre": 3},
		],
	},
	"syrup_loups": {
		"lieu": "syrup_village",
		"etapes": [
			{"action": "defi", "scene": "syrup_village", "texte": "Repousser trois loups sur les crêtes", "nombre": 3, "ennemi": "Loup des crêtes", "mob": 5},
		],
	},
	"trm_c4_krieg": {
		"lieu": "baratie",
		"etapes": [
			{"action": "combat", "scene": "baratie", "texte": "Défendre les pontons en gagnant quatre combats contre ses hommes", "nombre": 4},
			{"action": "defi", "scene": "baratie", "texte": "Vaincre Don Krieg sur le ponton", "nombre": 1, "ennemi": "Don Krieg", "mob": 11},
		],
	},
	"c4_zeff": {
		"lieu": "baratie",
		"etapes": [
			{"action": "lecture", "scene": "baratie", "texte": "Écouter Johnny et Yosaku à la table de Zeff", "nombre": 2},
		],
	},
	"c4_rumeur": {
		"lieu": "baratie",
		"etapes": [
			{"action": "lecture", "scene": "baratie", "texte": "Recueillir deux témoignages sur le retour de Krieg", "nombre": 2},
		],
	},
	"c4_pontons": {
		"lieu": "baratie",
		"etapes": [
			{"action": "combat", "scene": "baratie", "texte": "Vaincre quatre hommes de Krieg sur les pontons", "nombre": 4},
		],
	},
	"baratie_poissons": {
		"lieu": "baratie",
		"etapes": [
			{"action": "repere", "scene": "baratie", "texte": "Pêcher cinq poissons sur les pontons", "nombre": 5},
		],
	},
	"baratie_moules": {
		"lieu": "baratie",
		"etapes": [
			{"action": "repere", "scene": "baratie", "texte": "Ramasser six moules sur les pilotis", "nombre": 6},
		],
	},
	"baratie_galopins": {
		"lieu": "baratie",
		"etapes": [
			{"action": "combat", "scene": "baratie", "texte": "Repousser trois pillards du port", "nombre": 3},
		],
	},
	"c5_nezumi": {
		"lieu": "coco_village",
		"etapes": [
			{"action": "repere", "scene": "coco_village", "texte": "Examiner la caisse saisie par la Marine", "nombre": 1},
			{"action": "defi", "scene": "coco_village", "texte": "Vaincre Nezumi", "nombre": 1, "ennemi": "Capitaine Nezumi", "mob": 4},
		],
	},
	"trm_c4_arlong": {
		"lieu": "coco_village",
		"etapes": [
			{"action": "combat", "scene": "coco_village", "texte": "Vaincre trois hommes-poissons dans le village", "nombre": 3},
			{"action": "combat", "scene": "salle_cartes_nami", "texte": "Vaincre Arlong dans la salle des cartes", "nombre": 1},
			{"action": "choix_repere", "scene": "coco_village", "texte": "Choisir de laisser ou non son emblème", "nombre": 1},
		],
	},
	"c5_entrainement": {
		"lieu": "coco_village",
		"etapes": [
			{"action": "defi", "scene": "coco_village", "texte": "Remporter trois entraînements avec les défenseurs", "nombre": 3, "ennemi": "Défenseur de Cocoyashi", "mob": 3},
		],
	},
	"c5_loyaute": {
		"lieu": "coco_village", "prerequis": "c5_entrainement",
		"etapes": [
			{"action": "dialogue", "scene": "coco_village", "texte": "Parler à Genzo de la loyauté des îles", "nombre": 1},
		],
	},
	"c5_jardin": {
		"lieu": "coco_village",
		"etapes": [
			{"action": "repere", "scene": "coco_village", "texte": "Lire l'inscription dans le jardin de Bellemère", "nombre": 1},
			{"action": "defi", "scene": "coco_village", "texte": "Repousser le pillard qui vise le jardin", "nombre": 1, "ennemi": "Pillard du jardin", "mob": 1},
		],
	},
	"coco_mandarines": {
		"lieu": "coco_village",
		"etapes": [
			{"action": "recolte", "scene": "coco_village", "texte": "Récolter six paniers au jardin", "nombre": 6},
		],
	},
	"coco_patrouille": {
		"lieu": "coco_village",
		"etapes": [
			{"action": "combat", "scene": "coco_village", "texte": "Vaincre quatre hommes-poissons", "nombre": 4},
		],
	},
	"coco_requins": {
		"lieu": "coco_village",
		"etapes": [
			{"action": "defi", "scene": "coco_village", "texte": "Repousser deux prédateurs le long de la côte", "nombre": 2, "ennemi": "Prédateur de la côte", "mob": 5},
		],
	},
	"c6_arrivee": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "repere", "scene": "loguetown", "texte": "Examiner les avis au port de Loguetown", "nombre": 1},
		],
	},
	"c6_passage_payer": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "paiement", "scene": "loguetown", "texte": "Payer 500 Berry au guichet des Départs", "nombre": 1, "cout": 500},
		],
	},
	"c6_passage_forcer": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "defi", "scene": "loguetown", "texte": "Vaincre cinq soldats de la Marine", "nombre": 5, "ennemi": "Soldat de la Marine", "mob": 4},
			{"action": "defi", "scene": "loguetown", "texte": "Affronter Smoker pour forcer le passage", "nombre": 1, "ennemi": "Smoker", "mob": 4},
		],
	},
	"c6_echafaud": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "choix_point", "scene": "loguetown", "texte": "Choisir à la plateforme de l'Ancien", "nombre": 1},
		],
	},
	"c6_mistral": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "lecture", "scene": "loguetown", "texte": "Récupérer les trois bordereaux de paiement", "nombre": 3},
			{"action": "combat", "scene": "loguetown", "texte": "Vaincre l'agent Mistral", "nombre": 1},
		],
	},
	"c6_smoker": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "defi", "scene": "loguetown", "texte": "Remporter le duel contre Smoker", "nombre": 1, "ennemi": "Smoker", "mob": 4},
		],
	},
	"c6_depart": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "arrivee", "scene": "reverse_mountain", "texte": "Accoster à Reverse Mountain", "nombre": 1},
		],
	},
	"c6_reconstruction": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "livraison", "scene": "loguetown", "texte": "Livrer six morceaux de bois flotté", "nombre": 1, "objet": "218", "quantite": 6},
			{"action": "livraison", "scene": "loguetown", "texte": "Livrer cinq rations", "nombre": 1, "objet": "14", "quantite": 5},
			{"action": "lecture", "scene": "loguetown", "texte": "Réparer trois panneaux dans les rues", "nombre": 3},
		],
	},
	"c6_tashigi": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "defi", "scene": "loguetown", "texte": "Vaincre deux gardes de la Marine", "nombre": 2, "ennemi": "Garde du quartier", "mob": 4},
			{"action": "defi", "scene": "loguetown", "texte": "Vaincre Tashigi", "nombre": 1, "ennemi": "Tashigi", "mob": 4},
		],
	},
	"c6_arene": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "defi", "scene": "loguetown", "texte": "Remporter dix combats d'arène", "nombre": 10, "ennemi": "Prétendant au titre de Roger", "mob": 3},
		],
	},
	"c6_erudit": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "dialogue", "scene": "loguetown", "texte": "Écouter le vieil érudit sur la bibliothèque de Kaya", "nombre": 1},
		],
	},
	"logue_filous": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "combat", "scene": "loguetown", "texte": "Vaincre trois filous du quai", "nombre": 3},
		],
	},
	"logue_bois": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "livraison", "scene": "loguetown", "texte": "Rapporter six morceaux de bois flotté", "nombre": 1, "objet": "218", "quantite": 6},
		],
	},
	"logue_fer": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "livraison", "scene": "loguetown", "texte": "Rapporter cinq morceaux de fer", "nombre": 1, "objet": "16", "quantite": 5},
		],
	},
	"logue_marins": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "defi", "scene": "loguetown", "texte": "Vaincre trois marins déserteurs", "nombre": 3, "ennemi": "Marin déserteur", "mob": 4},
		],
	},
	"logue_rats": {
		"lieu": "loguetown",
		"etapes": [
			{"action": "defi", "scene": "loguetown", "texte": "Chasser six nuisibles des égouts", "nombre": 6, "ennemi": "Nuisible des égouts", "mob": 18},
		],
	},
	"trm_c6_releve": {
		"titre": "Relevés du désert", "lieu": "alabasta",
		"etapes": [
			{"action": "lecture", "scene": "alabasta", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c6_pillards": {
		"titre": "Les pillards de Baroque Works", "lieu": "alabasta",
		"etapes": [
			{"action": "combat", "scene": "alabasta", "texte": "Vaincre les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c6_gds": {
		"titre": "Défier Crocodile", "lieu": "alabasta",
		"etapes": [
			{"action": "combat", "scene": "alabasta", "texte": "Vaincre Crocodile (Mr. 0)", "nombre": 1},
		],
	},
	"trm_c6_inscription": {
		"titre": "L'inscription d'Alubarna", "lieu": "alabasta",
		"etapes": [
			{"action": "lecture", "scene": "alabasta", "texte": "Interagir avec L'inscription d'Alubarna", "nombre": 1},
		],
	},
	"alab_panneaux": {
		"titre": "Repères d'Alabasta", "lieu": "nanohana",
		"etapes": [
			{"action": "lecture", "scene": ["alabasta", "nanohana"], "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"alab_outres": {
		"titre": "Les outres du plateau", "lieu": "nanohana",
		"etapes": [
			{"action": "recolte", "scene": "alabasta", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c4_baratie": {
		"titre": "La table du patron", "lieu": "baratie",
		"etapes": [
			{"action": "lecture", "scene": "baratie", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"baratie_epices": {
		"titre": "Les épices du Baratie", "lieu": "baratie",
		"etapes": [
			{"action": "recolte", "scene": "baratie", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"coco_panneaux": {
		"titre": "Repères de Cocoyashi", "lieu": "coco_village",
		"etapes": [
			{"action": "lecture", "scene": "coco_village", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c4_bouteille": {
		"titre": "La bouteille de Bellemère", "lieu": "coco_village",
		"etapes": [
			{"action": "lecture", "scene": "coco_village", "texte": "Interagir avec La bouteille de Bellemère", "nombre": 1},
		],
	},
	"trm_c4_sel": {
		"titre": "La part du sel", "lieu": "coco_village",
		"etapes": [
			{"action": "lecture", "scene": "coco_village", "texte": "Interagir avec La part du sel", "nombre": 1},
		],
	},
	"trm_c4_compteuse": {
		"titre": "La Compteuse", "lieu": "coco_village",
		"etapes": [
			{"action": "combat", "scene": "coco_village", "texte": "Vaincre Pélagie, la Compteuse", "nombre": 1},
		],
	},
	"trm_drum_retour": {
		"titre": "Retour à Drum", "lieu": "drum",
		"etapes": [
			{"action": "lecture", "scene": "drum", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_drum_ours": {
		"titre": "La piste des Lapahns", "lieu": "drum",
		"etapes": [
			{"action": "combat", "scene": "drum", "texte": "Vaincre les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_drum_wapol": {
		"titre": "Le retour de Wapol", "lieu": "drum",
		"etapes": [
			{"action": "combat", "scene": "drum", "texte": "Vaincre Wapol", "nombre": 1},
		],
	},
	"trm_drum_pavillon": {
		"titre": "Le pavillon du docteur", "lieu": "drum",
		"etapes": [
			{"action": "lecture", "scene": "drum", "texte": "Interagir avec Le pavillon du docteur", "nombre": 1},
		],
	},
	"drum_panneaux": {
		"titre": "Repères de Drum", "lieu": "drum",
		"etapes": [
			{"action": "lecture", "scene": "drum", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"drum_plantes": {
		"titre": "Les plantes de Drum", "lieu": "drum",
		"etapes": [
			{"action": "recolte", "scene": "drum", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"fushia_reperes": {
		"titre": "Repères de Fushia", "lieu": "village_fushia",
		"etapes": [
			{"action": "lecture", "scene": ["fushia", "village_fushia"], "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"fushia_fanal": {
		"titre": "Le vieux fanal", "lieu": "village_fushia",
		"etapes": [
			{"action": "lecture", "scene": "fushia", "texte": "Interagir avec Le vieux fanal", "nombre": 1},
		],
	},
	"trm_lg_duel": {
		"titre": "Sur la piste du duel", "lieu": "little_garden",
		"etapes": [
			{"action": "lecture", "scene": "little_garden", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_lg_ramasseurs": {
		"titre": "Les ramasseurs de Baroque Works", "lieu": "little_garden",
		"etapes": [
			{"action": "combat", "scene": "little_garden", "texte": "Vaincre les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_lg_depot": {
		"titre": "Le dépôt des ramasseurs", "lieu": "little_garden",
		"etapes": [
			{"action": "lecture", "scene": "little_garden", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_lg_gardien": {
		"titre": "Défier Mr. 3", "lieu": "little_garden",
		"etapes": [
			{"action": "combat", "scene": "little_garden", "texte": "Vaincre Mr. 3", "nombre": 1},
		],
	},
	"trm_lg_toast": {
		"titre": "Le toast des géants", "lieu": "little_garden",
		"etapes": [
			{"action": "lecture", "scene": "little_garden", "texte": "Interagir avec Le toast des géants", "nombre": 1},
		],
	},
	"lg_petroglyphes": {
		"titre": "Les pétroglyphes de Little Garden", "lieu": "little_garden",
		"etapes": [
			{"action": "lecture", "scene": "little_garden", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"lg_baies": {
		"titre": "Les baies de Little Garden", "lieu": "little_garden",
		"etapes": [
			{"action": "recolte", "scene": "little_garden", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c5b_registre": {
		"titre": "Le registre du Départ", "lieu": "loguetown",
		"etapes": [
			{"action": "lecture", "scene": "loguetown", "texte": "Interagir avec les 2 cibles signalées sur la carte", "nombre": 2},
		],
	},
	"trm_c5b_comptoir": {
		"titre": "Les lots du comptoir", "lieu": "loguetown",
		"etapes": [
			{"action": "lecture", "scene": "loguetown", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c5b_visa": {
		"titre": "Le guichet des Départs", "lieu": "loguetown",
		"etapes": [
			{"action": "lecture", "scene": "loguetown", "texte": "Interagir avec Le guichet des Départs", "nombre": 1},
		],
	},
	"logue_panneaux": {
		"titre": "Repères de Loguetown", "lieu": "loguetown",
		"etapes": [
			{"action": "lecture", "scene": "loguetown", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"logue_vivres": {
		"titre": "Les vivres de Loguetown", "lieu": "loguetown",
		"etapes": [
			{"action": "recolte", "scene": "loguetown", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c5b_fourgant": {
		"titre": "L'agent du comptoir", "lieu": "loguetown",
		"etapes": [
			{"action": "combat", "scene": "loguetown", "texte": "Vaincre Agent Mistral", "nombre": 1},
		],
	},
	"fushia_provisions_dadan": {
		"titre": "Les provisions de Dadan", "lieu": "mont_corvo",
		"etapes": [
			{"action": "recolte", "scene": "mont_corvo", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"fushia_pont_roux": {
		"titre": "Le pont du Roux", "lieu": "navire_du_roux",
		"etapes": [
			{"action": "lecture", "scene": "navire_du_roux", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"orange_vivres": {
		"titre": "Vivres d'Orange Town", "lieu": "orange_town",
		"etapes": [
			{"action": "recolte", "scene": "orange_town", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c6_courant": {
		"titre": "Les marques du courant", "lieu": "reverse_mountain",
		"etapes": [
			{"action": "lecture", "scene": "reverse_mountain", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c6_remorqueurs": {
		"titre": "Les remorqueurs de la Vigie", "lieu": "reverse_mountain",
		"etapes": [
			{"action": "combat", "scene": "reverse_mountain", "texte": "Vaincre les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c6_pilote": {
		"titre": "Le pilote du chenal", "lieu": "reverse_mountain",
		"etapes": [
			{"action": "combat", "scene": "reverse_mountain", "texte": "Vaincre Pilote de la Vigie", "nombre": 1},
		],
	},
	"trm_c6_logpose": {
		"titre": "Le cap du Log Pose", "lieu": "reverse_mountain",
		"etapes": [
			{"action": "lecture", "scene": "reverse_mountain", "texte": "Interagir avec Le cap du Log Pose", "nombre": 1},
		],
	},
	"reverse_balises": {
		"titre": "Balises du chenal", "lieu": "reverse_mountain",
		"etapes": [
			{"action": "lecture", "scene": "reverse_mountain", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"reverse_lignes": {
		"titre": "Les nasses du courant", "lieu": "reverse_mountain",
		"etapes": [
			{"action": "recolte", "scene": "reverse_mountain", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"shells_panneaux": {
		"titre": "Repères de Shells Town", "lieu": "shells_town",
		"etapes": [
			{"action": "lecture", "scene": "shells_town", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"syrup_panneaux": {
		"titre": "Repères du Village de Sirop", "lieu": "syrup_village",
		"etapes": [
			{"action": "lecture", "scene": "syrup_village", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c3_kaya": {
		"titre": "Les longues-vues de Kaya", "lieu": "syrup_village",
		"etapes": [
			{"action": "lecture", "scene": "syrup_village", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c3_atelier": {
		"titre": "Les trois caches", "lieu": "syrup_village",
		"etapes": [
			{"action": "lecture", "scene": "syrup_village", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c3_argent": {
		"titre": "Le caveau du vieux Kaya", "lieu": "syrup_village",
		"etapes": [
			{"action": "lecture", "scene": "syrup_village", "texte": "Interagir avec Le caveau du vieux Kaya", "nombre": 1},
		],
	},
	"trm_wp_fete": {
		"titre": "La fête des chasseurs", "lieu": "whisky_peak",
		"etapes": [
			{"action": "lecture", "scene": "whisky_peak", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_wp_disparus": {
		"titre": "Les disparus du comptoir", "lieu": "whisky_peak",
		"etapes": [
			{"action": "lecture", "scene": "whisky_peak", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_wp_vermouth": {
		"titre": "Le chasseur explosif", "lieu": "whisky_peak",
		"etapes": [
			{"action": "combat", "scene": "whisky_peak", "texte": "Vaincre Mr. 5", "nombre": 1},
		],
	},
	"trm_wp_toast": {
		"titre": "Le toast du départ", "lieu": "whisky_peak",
		"etapes": [
			{"action": "lecture", "scene": "whisky_peak", "texte": "Interagir avec Le toast du départ", "nombre": 1},
		],
	},
	"whisky_panneaux": {
		"titre": "Repères de Whisky Peak", "lieu": "whisky_peak",
		"etapes": [
			{"action": "lecture", "scene": "whisky_peak", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"whisky_rhum": {
		"titre": "Le rhum de Whisky Peak", "lieu": "whisky_peak",
		"etapes": [
			{"action": "recolte", "scene": "whisky_peak", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"whisky_chasseurs": {
		"titre": "Les chasseurs de Whisky Peak", "lieu": "whisky_peak",
		"etapes": [
			{"action": "combat", "scene": "whisky_peak", "texte": "Vaincre les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c7_deblais": {
		"titre": "Dégager les sentiers de Zou", "lieu": "zou",
		"etapes": [
			{"action": "lecture", "scene": "zou", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c7_traqueurs": {
		"titre": "Les traqueurs des Cent Bêtes", "lieu": "zou",
		"etapes": [
			{"action": "combat", "scene": "zou", "texte": "Vaincre les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"trm_c7_margol": {
		"titre": "Défier Sheepshead", "lieu": "zou",
		"etapes": [
			{"action": "combat", "scene": "zou", "texte": "Vaincre Sheepshead", "nombre": 1},
		],
	},
	"trm_c7_pierre": {
		"titre": "La pierre rouge", "lieu": "zou",
		"etapes": [
			{"action": "lecture", "scene": "zou", "texte": "Interagir avec La pierre rouge", "nombre": 1},
		],
	},
	"zou_panneaux": {
		"titre": "Repères de Zou", "lieu": "zou",
		"etapes": [
			{"action": "lecture", "scene": "zou", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
	"zou_baies": {
		"titre": "Les baies de Zou", "lieu": "zou",
		"etapes": [
			{"action": "recolte", "scene": "zou", "texte": "Interagir avec les 3 cibles signalées sur la carte", "nombre": 3},
		],
	},
}
