extends RefCounted

# Correspondance id de quête -> île où elle se déroule, d'après la
# trame (TRAME_REVOLUTION.md). Sert à indiquer au joueur, dans le menu
# des quêtes, sur quelle île il doit se rendre.

const ILE_PAR_QUETE := {
	# Fushia (chapitre 0)
	"fushia_pont_roux": "Fushia",
	"fushia_provisions_dadan": "Fushia",
	"fushia_reperes": "Fushia",
	"fushia_bois": "Fushia",
	"fushia_nasses": "Fushia",
	"fushia_guet": "Fushia",
	"fushia_fanal": "Fushia",
	"rev_c0_bar": "Fushia",
	"rev_c0_fanal": "Fushia",
	"rev_c0_cellule": "Fushia",
	"chasse_loups": "Fushia",
	# Île Corail (chapitre 0b)
	"rev_c0b_taxe": "Île Corail",
	"rev_c0b_journal": "Île Corail",
	"rev_c0b_cellule": "Île Corail",
	"rev_c0b_collecteur": "Île Corail",
	# Shells Town (chapitre 1)
	"shells_patrouille": "Shells Town",
	"shells_morgan": "Shells Town",
	"shells_panneaux": "Shells Town",
	"shells_ravitaillement": "Shells Town",
	"rev_c1_registres": "Shells Town",
	"trm_c1_conseiller": "Shells Town",
	# Île Brume (chapitre 1b)
	"rev_c1b_phare": "Île Brume",
	"rev_c1b_convoi": "Île Brume",
	"rev_c1b_contact": "Île Brume",
	"rev_c1b_patrouille": "Île Brume",
	# Orange Town (chapitre 2)
	"orange_vivres": "Orange Town",
	"orange_patrouille": "Orange Town",
	"orange_baggy": "Orange Town",
	"trm_c2_chien": "Orange Town",
	"rev_c2_cellule": "Orange Town",
	"trm_c2_nami": "Orange Town",
	# Île des Cerisiers (chapitre 2b)
	"rev_c2b_instituteur": "Île des Cerisiers",
	"rev_c2b_cahiers": "Île des Cerisiers",
	"rev_c2b_milice": "Île des Cerisiers",
	"rev_c2b_serment": "Île des Cerisiers",
	# Village de Sirop (chapitre 3)
	"syrup_panneaux": "Village de Sirop",
	"syrup_herbes": "Village de Sirop",
	"syrup_guet": "Village de Sirop",
	"trm_c3_kaya": "Village de Sirop",
	"trm_c3_atelier": "Village de Sirop",
	"trm_c3_kuro": "Village de Sirop",
	"trm_c3_argent": "Village de Sirop",
	# Île du Crochet (chapitre 3b)
	"rev_c3b_village": "Île du Crochet",
	"rev_c3b_prime": "Île du Crochet",
	"rev_c3b_volontaires": "Île du Crochet",
	"rev_c3b_capitaine": "Île du Crochet",
	# Baratie (chapitre 4)
	"baratie_galopins": "Baratie",
	"baratie_epices": "Baratie",
	"trm_c4_baratie": "Baratie",
	"trm_c4_mihawk": "Baratie",
	"trm_c4_krieg": "Baratie",
	# Village Coco (chapitre 5)
	"coco_panneaux": "Village Coco",
	"coco_mandarines": "Village Coco",
	"coco_patrouille": "Village Coco",
	"trm_c4_bouteille": "Village Coco",
	"trm_c4_arlong": "Village Coco",
	"trm_c4_compteuse": "Village Coco",
	"trm_c4_sel": "Village Coco",
	# Tequila Wolf (chapitre 5b)
	"rev_c5b_pont": "Tequila Wolf",
	"rev_c5b_revolte": "Tequila Wolf",
	"rev_c5b_gardien": "Tequila Wolf",
	"rev_c5b_fuite": "Tequila Wolf",
	# Loguetown (chapitre 6)
	"logue_panneaux": "Loguetown",
	"logue_vivres": "Loguetown",
	"logue_filous": "Loguetown",
	"trm_c5b_registre": "Loguetown",
	"trm_c5b_comptoir": "Loguetown",
	"trm_c5b_fourgant": "Loguetown",
	"trm_c5b_visa": "Loguetown",
	# Reverse Mountain (chapitre 7)
	"reverse_balises": "Reverse Mountain",
	"reverse_lignes": "Reverse Mountain",
	"trm_c6_courant": "Reverse Mountain",
	"trm_c6_remorqueurs": "Reverse Mountain",
	"trm_c6_pilote": "Reverse Mountain",
	"trm_c6_logpose": "Reverse Mountain",
	# Whisky Peak (chapitre 8)
	"whisky_panneaux": "Whisky Peak",
	"whisky_rhum": "Whisky Peak",
	"whisky_chasseurs": "Whisky Peak",
	"trm_wp_fete": "Whisky Peak",
	"trm_wp_disparus": "Whisky Peak",
	"trm_wp_vermouth": "Whisky Peak",
	"trm_wp_toast": "Whisky Peak",
	# Little Garden (chapitre 9)
	"lg_petroglyphes": "Little Garden",
	"lg_baies": "Little Garden",
	"trm_lg_duel": "Little Garden",
	"trm_lg_ramasseurs": "Little Garden",
	"trm_lg_depot": "Little Garden",
	"trm_lg_gardien": "Little Garden",
	"trm_lg_toast": "Little Garden",
	# Drum (chapitre 10)
	"drum_panneaux": "Drum",
	"drum_plantes": "Drum",
	"trm_drum_retour": "Drum",
	"trm_drum_ours": "Drum",
	"trm_drum_wapol": "Drum",
	"trm_drum_pavillon": "Drum",
	# Alabasta (chapitre 11)
	"alab_panneaux": "Alabasta",
	"alab_outres": "Alabasta",
	"trm_c6_releve": "Alabasta",
	"trm_c6_pillards": "Alabasta",
	"trm_c6_gds": "Alabasta",
	"trm_c6_inscription": "Alabasta",
	# Zou (chapitre 19)
	"zou_panneaux": "Zou",
	"zou_baies": "Zou",
	"trm_c7_deblais": "Zou",
	"trm_c7_traqueurs": "Zou",
	"trm_c7_margol": "Zou",
	"trm_c7_pierre": "Zou",
}
