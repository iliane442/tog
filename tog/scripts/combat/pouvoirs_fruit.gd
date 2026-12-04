extends RefCounted

const ROOM := "110"
const ROOM_RAYON := 2
const ROOM_TOURS := 3
const ROOM_COUT_PV := 0.20
const ROOM_BONUS := 0.25
const GREFFE_FRACTION := 0.5
const GREFFE_RAYON := 96.0
const RATIO_FORCE_SEISME := {122: 1.2, 166: 1.0, 167: 1.5, 168: 2.0}

const DESCRIPTIONS_FRUITS := {
	900: "Étire le corps pour frapper, repousser et balayer les ennemis. Le caoutchouc renforce la défense et les PV max.",
	901: "Projette des flammes qui brûlent les ennemis pendant plusieurs tours. Le fruit renforce l’attaque.",
	902: "Frappe à distance avec des éclairs capables d’étourdir. Le fruit renforce l’intelligence et la vitesse d’exploration.",
	903: "Projette du givre pour geler ou ralentir les ennemis. Le fruit renforce la défense.",
	904: "Libère les griffes et le bond d’un léopard. Sa forme hybride renforce les dégâts et la protection.",
	905: "Attire les ennemis, les aveugle ou les rend vulnérables. Le fruit renforce l’attaque et les PV max.",
	906: "Dresse une salle d’opération, échange des cases et entaille les ennemis en fonction de leurs PV max.",
	907: "Projette des rayons à distance et fend les rangs ennemis. Le fruit accélère l’exploration.",
	908: "Ouvre des fissures et projette du magma qui brûle ses victimes. Le fruit augmente l’attaque et réduit la défense.",
	909: "Fait éclore des bras pour frapper ou retenir les ennemis. Le fruit renforce la Force.",
	910: "Projette du sable pour aveugler, ralentir ou attirer les ennemis. Le fruit renforce l’intelligence.",
	911: "Enveloppe le porteur d’un écran protecteur et entrave les ennemis avec des nuées de fumée.",
	912: "Déclenche des secousses qui frappent les deux camps. La Force amplifie les dégâts du séisme.",
	913: "Empoisonne les ennemis pour leur infliger des dégâts au fil des tours. Le fruit renforce l’intelligence.",
	914: "Entrave et attire les ennemis avec des fils. Les techniques les plus puissantes atteignent plusieurs cases.",
	915: "Les flammes bleues brûlent les ennemis et régénèrent le porteur. Le fruit augmente les PV max.",
}

const REGLES := {
	3: {"effets": [{"id": 8, "chance": 0.5, "duree": 1, "valeur": 1.0}],
		"description": "Un coup de poing élastique à distance."},
	5: {"description": "Un coup puissant à deux mains qui peut faire reculer la cible."},
	100: {"description": "Un poing de flammes qui peut brûler la cible."},
	101: {"forme": "croix", "recharge": 3, "secondaires": [3],
		"description": "Explose sur la case visée et les quatre cases adjacentes. La vulnérabilité s’applique au centre."},
	104: {"description": "Un épieu de glace qui peut geler un ennemi."},
	105: {"forme": "barre", "secondaires": [5],
		"description": "Glace trois cases de front. Seul l’ennemi au centre peut être gelé."},
	110: {"recharge": ROOM_TOURS, "portee": 0, "effets": [], "ciblage_fiche": "Autour du lanceur",
		"description": "Dresse un losange de rayon 2 qui protège les alliés à l’intérieur. Ils infligent 25 % de dégâts de plus et en reçoivent 25 % de moins. La salle dure 3 tours du lanceur et coûte 20 % de ses PV max."},
	111: {"degats_fiche": "30 %, puis 20 %, puis 10 % des PV max",
		"description": "Traverse jusqu’à trois cases en ligne. Les dégâts diminuent à chaque ennemi traversé et ignorent l’armure. Les survivants peuvent devenir vulnérables."},
	115: {"forme": "ligne",
		"description": "Ouvre une fissure sur trois cases en ligne. Les ennemis touchés brûlent et peuvent devenir vulnérables."},
	116: {"description": "Des bras éclosent sur la cible et peuvent l’étourdir."},
	119: {"effets": [{"id": 5, "chance": 1.0, "duree": 2, "valeur": 1.0},
			{"id": 9, "chance": 0.6, "duree": 1, "valeur": 2.0}],
		"description": "Le sable ralentit la cible et peut l’attirer vers le lanceur."},
	122: {"ciblage_fiche": "Autour du lanceur · rayon 2",
		"effets": [{"id": 8, "chance": 1.0, "duree": 1, "valeur": 2.0}],
		"description": "Frappe les cases à deux pas ou moins du lanceur. Le séisme touche les deux camps et repousse les ennemis."},
	129: {"portee": 0, "description": "Soigne le lanceur et lui applique une régénération."},
	132: {"forme": "croix", "secondaires": [],
		"description": "Écrase la case visée et ses quatre voisines. Seul l’ennemi au centre peut être étourdi."},
	135: {"forme": "losange", "recharge": 5,
		"description": "Embrase un losange de rayon 2 autour de la case visée. Chaque ennemi touché brûle pendant trois tours."},
	136: {"description": "Un arc électrique frappe et peut étourdir la cible."},
	138: {"forme": "croix", "secondaires": [],
		"description": "Fait exploser un orage sur la case visée et les quatre cases voisines. L’étourdissement s’applique au centre."},
	140: {"forme": "croix", "secondaires": [],
		"description": "Une bourrasque frappe en croix. Les grêlons peuvent geler l’ennemi au centre."},
	141: {"forme": "losange", "secondaires": [5],
		"description": "Glace un losange de rayon 2. Seul l’ennemi au centre est gelé et peut devenir vulnérable."},
	142: {"bond": true,
		"description": "Bondit jusqu’à une case libre adjacente à l’ennemi avant de le frapper. Au contact, le fauve frappe sur place."},
	144: {"description": "Prend la forme du fauve sacré et renforce ses dégâts et sa protection pendant trois tours."},
	145: {"description": "Un nuage de ténèbres peut aveugler la cible."},
	147: {"forme": "croix", "secondaires": [9],
		"description": "Frappe en croix et attire les ennemis touchés vers le lanceur. Le centre peut rendre l’ennemi vulnérable."},
	148: {"degats": 0, "effets": [], "ciblage_fiche": "Deux cases à portée",
		"description": "Échange le contenu de deux cases, murs et occupants compris. Choisis les deux cases pour effectuer l’échange."},
	149: {"degats_fiche": "35 % des PV max de la cible",
		"description": "Ignore l’armure de la cible et rend au chirurgien 30 % de ses propres PV max."},
	150: {"degats_fiche": "40 % des PV max de la cible",
		"description": "Ignore l’armure. Si l’ennemi est sous 15 % de ses PV max, la coupe l’exécute. Un survivant peut devenir vulnérable."},
	151: {"description": "Affine la précision du lanceur et peut renforcer ses dégâts."},
	152: {"forme": "croix",
		"description": "Une pluie de projectiles de lumière frappe la case visée et ses quatre voisines."},
	153: {"forme": "ligne",
		"description": "Une lame de lumière traverse jusqu’à quatre cases alignées. Le premier ennemi reçoit le coup à pleine puissance."},
	155: {"forme": "croix",
		"description": "Une bombe de magma frappe en croix et brûle ses victimes."},
	156: {"forme": "losange", "secondaires": [3],
		"description": "Une éruption brûle les ennemis dans un losange de rayon 2. Le centre peut aussi rendre l’ennemi vulnérable."},
	157: {"forme": "croix",
		"description": "Des bras éclosent sur la case visée et ses quatre voisines."},
	158: {"description": "Une fleur d’épines frappe l’ennemi et peut l’empoisonner."},
	159: {"forme": "croix", "secondaires": [9],
		"description": "Une forêt de bras frappe en croix et peut attirer les ennemis vers le lanceur. La vulnérabilité s’applique au centre."},
	161: {"forme": "barre",
		"description": "Un mur de sable frappe trois cases de front et peut ralentir ou aveugler les ennemis touchés."},
	163: {"description": "Un écran de fumée réduit les dégâts reçus de 30 % pendant trois tours."},
	165: {"description": "La fumée frappe la cible, la réduit au silence et peut l’empoisonner."},
	166: {"ciblage_fiche": "Autour du lanceur",
		"description": "Frappe les huit cases voisines et jusqu’à trois cases sur chaque axe. Les deux camps encaissent. Les ennemis peuvent être repoussés."},
	167: {"ciblage_fiche": "Cône de 3 cases",
		"description": "Frappe les deux camps en cône, sur un, trois puis cinq carreaux. Les dégâts baissent de 25 % par rang après le premier. Les ennemis sont repoussés."},
	168: {"description": "Frappe un seul ennemi au contact et peut l’étourdir."},
	169: {"description": "Un venin empoisonne la cible et peut la ralentir."},
	170: {"forme": "croix", "secondaires": [2],
		"description": "Empoisonne les ennemis en croix. Seul l’ennemi au centre peut devenir vulnérable."},
	174: {"forme": "croix", "secondaires": [],
		"description": "Les fils taillent la case visée et ses quatre voisines. Seul l’ennemi au centre peut devenir vulnérable."},
	177: {"portee": 0, "purge": [2, 3],
		"description": "Soigne le lanceur et dissipe son poison et ses brûlures. Les flammes du phénix le régénèrent ensuite."},
	250: {"description": "Restaure jusqu’à 50 % des PV max du porteur ou d’un compagnon de groupe ou d’équipage à proximité, hors combat."},
	253: {"description": "La foudre aiguise les réflexes du porteur."},
	261: {"description": "La fumée enveloppe le porteur et renforce sa protection et son agilité."},
	265: {"description": "Restaure les PV manquants du porteur hors combat."},
}

static func completer(sort: Dictionary) -> void:
	var regle: Dictionary = REGLES.get(int(sort["id"]), {})
	if regle.is_empty():
		return
	sort.merge(regle, true)
	if sort.has("forme"):
		var effets: Array = sort["effets"]
		if regle.has("secondaires"):
			var ids: Array = regle["secondaires"]
			effets = effets.filter(func(effet: Dictionary) -> bool: return ids.has(int(effet["id"])))
		sort["effets_secondaires"] = effets

static func cases_losange(centre: Vector2i, rayon: int) -> Array[Vector2i]:
	var cases: Array[Vector2i] = [centre]
	for x in range(-rayon, rayon + 1):
		for y in range(-rayon, rayon + 1):
			var distance := absi(x) + absi(y)
			if distance > 0 and distance <= rayon:
				cases.append(centre + Vector2i(x, y))
	return cases
