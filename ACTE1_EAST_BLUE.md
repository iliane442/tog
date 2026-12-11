# ACTE I — EAST BLUE
## Mémoire & Oubliés — version affinée

---

## Pitch de l'acte

Le joueur est un jeune de Fushia qui reçoit son premier bateau d'un simple veilleur de port, Corbin. Sans savoir pourquoi, il part en mer. East Blue lui révèle deux vérités : le monde est contrôlé par des hommes qui n'aiment pas ce qu'ils ne contrôlent pas (Morgan), et certaines vérités sont cachées derrière des pierres indestructibles (le ponéglyphe de Sirop). À Loguetown, il choisit comment passer le contrôle de la Marine — par la force ou par la ruse — et décide s'il ose défier ouvertement le Gouvernement.

**Aucun membre du Chapeau de Paille n'est rencontré.** Luffy n'existe que dans les rumeurs des PNJ.
**Un seul ponéglyphe en Acte I** : la copie de Sirop.
**Pas de pamphlets** : la progression Mémoire passe uniquement par la lecture de ponéglyphes.

---

## Types de quêtes

| Type | Description | Exemples |
|---|---|---|
| **🔴 Histoire** | Quêtes principales multi-étapes qui font avancer la trame. Obligatoires pour progresser. Chaque quête = 2 à 5 étapes (dialogue → collecte → combat → boss → conclusion). | Boss, ponéglyphes, choix majeurs, départ d'île |
| **🟡 Annexe** | Quêtes optionnelles multi-étapes liées à un PNJ ou un lieu. Enrichissent le lore ou donnent des bonus. 2 à 4 étapes. | Entraîner des villageois, aider à reconstruire, lire des livres |
| **🟢 Zone** | Combats contre les ennemis de la zone, récupération de ressources sur la carte, drops de mobs. Rejouables, 1 étape. | Tuer des monstres, récolter du minerai/bois/poisson, ramasser des drops |

---

## Mécaniques clés de l'acte

| Mécanique | Description |
|---|---|
| **Promesse de Corbin** | Le joueur doit revenir à Fushia lui conter des histoires. Corbin met en garde s'il ne tient pas parole. (Vérifié dans l'épilogue) |
| **Ponéglyphes** | Pierres gravées en langue ancienne. Traduisibles si le joueur a une "compréhension suffisante" (compétence Erudition ou objet dictionnaire). Non déchiffré = le joueur sait qu'une vérité existe mais pas laquelle. |
| **Compréhension suffisante** | Seuil à définir (ex: Erudition niveau 3, ou possession d'un dictionnaire ancien). |
| **Loyauté des îles** | Système de réputation par île (pas encore implémenté). Entraîner des villageois à Cocoyashi en est la première démonstration. |
| **Choix moraux** | Certaines actions ont des conséquences (symbole sur l'échafaud, forcer le passage à Loguetown, etc.) |

---

## Îles de l'Acte I

| Ordre | Île | Chapitre | Assets existants |
|---|---|---|---|
| 1 | Fushia | 0 | ✅ village + aventure (mont Corvo, Grotte des Os) |
| 2 | Shells Town | 1 | ✅ ville, port, marine, donjon Morgan |
| 3 | Orange Town | 2 | ✅ ville, chapiteau Baggy, boutique Chouchou |
| 4 | Village de Sirop | 3 | ✅ village, manoir Kaya |
| 5 | Baratie | 4 | ✅ restaurant flottant |
| 6 | Village Coco (Cocoyashi) | 5 | ✅ village, Arlong Park, donjon Arlong |
| 7 | Loguetown | 6 | ✅ ville, échafaud, ateliers, grand place |

---

# CHAPITRE 0 — FUSHIA

## Histoire

Corbin, veilleur du port de Fushia, offre au joueur sa vieille goélette **La Lanterne** en échange d'une seule promesse : revenir un jour lui conter des histoires sur le monde et ce qu'il s'y passe. Il ne raconte rien de Roger, rien du Siècle Oublié. Il met simplement en garde le joueur : s'il ne tient pas sa promesse, il le saura.

Pendant ce temps, les bandits d'Higuma rackettent le village et la Marine ferme les yeux.

### 🔴 Quêtes d'histoire

**`c0_corbin_promesse` — La promesse du veilleur** (3 étapes, 100 XP, 200 berry)
1. Parler à Corbin au port de Fushia → il offre la Lanterne contre une promesse
2. Accepter la promesse (dialogue choix : "Je reviendrai te conter des histoires" / refuser)
3. Recevoir les clés du quai → **La Lanterne** débloquée

**`c0_depart` — Cap sur Shells Town** (2 étapes, 150 XP, 250 berry)
1. Monter à bord de la Lanterne, quitter le port de Fushia
2. Corbin rappelle la promesse depuis le quai → cinématique de départ

### 🟡 Quêtes annexes

**`c0_histoires` — Premières histoires** (4 étapes, 200 XP, 300 berry)
1. Écouter 1 rumeur au bar de Makino
2. Écouter 1 histoire d'un pêcheur au quai
3. Lire 1 panneau du village
4. Rapporter les 3 histoires à Corbin → item 865 x1

**`fushia_guet` — Les bandits du camp du nord** (3 étapes, 150 XP, 260 berry)
1. Aller au camp du nord, observer les guetteurs d'Higuma
2. Tuer 3 guetteurs
3. Constater avec un PNJ que la Marine laisse faire → item 866 x1

### 🟢 Quêtes de zone

| ID | Titre | Type | Description | Obj | XP | Berry | Récompenses |
|---|---|---|---|---|---|---|---|
| `fushia_bois` | Bois flotté | collecte | Ramasser 5 morceaux de bois flotté sur les plages. | 5 | 60 | 100 | bois x5 |
| `fushia_nasses` | Nasses de pêche | collecte | Poser et relever 3 nasses → poissons. | 3 | 90 | 150 | poissons x3 |
| `fushia_sangliers` | Sangliers du mont Corvo | combat | Tuer 4 sangliers sauvages sur le mont Corvo. | 4 | 120 | 200 | viande x4, drop sanglier |
| `fushia_grotte` | Grotte des Os | combat | Tuer les bêtes de la grotte + Seigneur de la Côte (rejouable). | 1 | 300 | 500 | item 866 x1, drop boss |

## PNJ clés

| PNJ | Rôle |
|---|---|
| **Corbin** | Veilleur du port. Donne le bateau. Vérifie la promesse à l'épilogue. |
| **Makino** | Tenancière du bar. Source de rumeurs. |
| **Higuma** | Chef des bandits (combat annexe). |

---

# CHAPITRE 1 — SHELLS TOWN

## Histoire

Escales à Shells Town pour se ravitailler. Le **capitaine Morgan** règne en xénophobe : il n'aime pas ce qu'il ne contrôle pas. Tant qu'il n'est pas vaincu, **les commerces sont inaccessibles** aux étrangers. Le joueur se fait attaquer en faisant les courses sur ses ordres.

En fouillant la base, le joueur découvre des **documents de la Marine** : demandes de renforts, rapports sur les villageois, maintien de "l'ordre". Une présence renforcée du Cipher Pol, conséquence de l'ancienne présence de Roger et Shanks en East Blue — mais le joueur ne rencontre aucun agent du Cipher Pol directement.

### 🔴 Quêtes d'histoire

**`c1_ravitaillement` — Courses bloquées** (3 étapes, 160 XP, 260 berry)
1. Aller au commerce de la ville → porte verrouillée, PNJ explique que Morgan bloque les étrangers
2. Se faire attaquer par 2 hommes de Morgan dans la rue → les tuer
3. Retourner au commerce → toujours bloqué, item 2 x1

**`c1_documents` — Les rapports de la Marine** (4 étapes, 300 XP, 500 berry)
1. S'infiltrer dans la base Marine la nuit (entrée dérobée)
2. Fouiller 3 bureaux → trouver 3 documents (renforts Cipher Pol, rapports villageois, maintien de l'ordre)
3. Lire les documents → preuve surveillance renforcée en East Blue (Roger/Shanks)
4. Rapporter les preuves à Coby → item 866 x1, **preuve surveillance**

**`shells_morgan` — Le xénophobe démasqué** (5 étapes, 500 XP, 800 berry)
1. Franchir la porte de la base (combat contre 3 gardes)
2. Monter à l'étage, éviter/tuer les patrouilles
3. Ouvrir la salle de commandement (mini-jeu serrure ou clé trouvée)
4. Boss : vaincre **Morgan** dans son donjon
5. Retour au port → commerces rouverts, base redevenue Marine honnête → item 866 x2

### 🟡 Quêtes annexes

**`c1_coby` — Coby le réformateur** (3 étapes, 200 XP, 320 berry)
1. Parler à Coby dans les baraquements → il hésite entre dénoncer Morgan ou le réformer
2. Choisir un conseil (dialogue) : justice vs vengeance
3. Coby choisit la justice → devient **contact Marine** du joueur, item 12 x2

**`shells_ravitaillement` — Le fer volé** (4 étapes, 200 XP, 320 berry)
1. Aller au chantier de la statue de Morgan
2. Saboter 3 fondations de la statue
3. Récupérer le fer volé aux artisans (4 caisses)
4. Distribuer le fer aux pauvres avec Lise → item 12 x2

### 🟢 Quêtes de zone

| ID | Titre | Type | Description | Obj | XP | Berry | Récompenses |
|---|---|---|---|---|---|---|---|
| `shells_patrouille` | Guérilla urbaine | combat | Tuer 3 soldats de Morgan (2 marins au nord, sergent à l'esplanade). | 3 | 180 | 280 | item 2 x1, drop marin |
| `shells_rats` | Rats des cales | combat | Tuer 5 rats dans les cales du port. | 5 | 60 | 100 | peau de rat x5 |
| `shells_fer` | Fer des épaves | collecte | Récupérer 4 morceaux de fer sur les épaves du port. | 4 | 80 | 140 | fer x4 |

## PNJ clés

| PNJ | Rôle |
|---|---|
| **Morgan** | Capitaine xénophobe. Boss du donjon. |
| **Coby** | Marin réformateur. Contact Marine du joueur. |
| **Lise** | Artisane, résistance passive. |
| **Helmeppo** | Fils de Morgan (PNJ, pas boss). |

## Donjon

- **Donjon Morgan** (`donjon_morgan.gd`) : salle de commandement, grille à ouvrir, boss Morgan.

---

# CHAPITRE 2 — ORANGE TOWN

## Histoire

**Baggy le Clown** tient Orange Town. Le joueur libère la ville. Vaincu et abattu d'avoir perdu une deuxième fois, Baggy **repart de zéro**, prend la mer et **abandonne définitivement son île**.

Orange Town devient une **zone libre** où le joueur peut revenir librement.

### 🔴 Quêtes d'histoire

**`orange_baggy` — Baggy abandonne** (4 étapes, 420 XP, 720 berry)
1. Monter au chapiteau de Baggy (tuer 3 hommes en chemin)
2. Dialoguer avec Baggy → il se vante de contrôler la ville
3. Boss : vaincre **Baggy** dans le chapiteau
4. Fouiller son butin → **message de Roger** ("les pierres racontent la vérité, sur la Grand Line"), item 866 x1. Baggy s'enfuit, jure de repartir de zéro.

**`c2_zone_libre` — Orange Town libérée** (2 étapes, 200 XP, 320 berry)
1. Retourner dans la ville après la défaite de Baggy → habitants célèbrent
2. Confirmer la zone libre → **Orange Town débloquée** (retour libre)

### 🟡 Quêtes annexes

**`c2_chouchou` — Le chien de la boutique** (3 étapes, 180 XP, 280 berry)
1. Aller à la boutique de Chouchou → le chien bloque l'entrée, aboie
2. Parler aux voisins → propriétaire tué par les hommes de Baggy
3. Protéger le chien pendant un combat → item 866 x1, Chouchou devient PNJ allié

**`c2_resistance` — Les résistants d'Orange Town** (3 étapes, 260 XP, 420 berry)
1. Aller à l'arrière-salle de la taverne → rencontrer Boodle
2. Accepter d'aider à distribuer de la nourriture (collecte 3 sacs)
3. Distribuer aux familles spoliées → item 12 x3, réputation village +

### 🟢 Quêtes de zone

| ID | Titre | Type | Description | Obj | XP | Berry | Récompenses |
|---|---|---|---|---|---|---|---|
| `c2_patrouille` | Patrouille du chapiteau | combat | Tuer 3 hommes de Baggy gardant l'accès au chapiteau. | 3 | 240 | 380 | item 866 x1, drop pirate |
| `orange_oranges` | Récolte d'oranges | collecte | Cueillir 6 oranges dans les vergers. | 6 | 80 | 140 | oranges x6 |
| `orange_rats` | Rats de la boutique | combat | Tuer 4 rats dans la boutique de Chouchou. | 4 | 70 | 120 | peau de rat x4 |

## PNJ clés

| PNJ | Rôle |
|---|---|
| **Baggy** | Boss. Vaincu, repart de zéro, abandonne l'île. |
| **Boodle** | Résistant local, distributions clandestines. |
| **Chouchou** | Chien de la boutique. Symbole de mémoire. |

## Donjon

- **Chapiteau Baggy** (`terrain_chapiteau_baggy.gd`) : arène du boss.

---

# CHAPITRE 3 — VILLAGE DE SIROP

## Histoire

**Kuro**, le capitaine au plan de trois ans, veut assassiner Kaya pour hériter de sa fortune — fortune qui finance secrètement des **écoles pour les enfants** du village. Vaincu, Kuro **tente de s'enfuir avec l'argent**, mais le joueur l'arrête.

Dans le manoir de Kaya, une **bibliothèque secrète** cachée dans la salle du boss contient une **copie de ponéglyphe** achetée sur le marché noir. Ce ponéglyphe parle d'une **époque ancienne où le monde vivait en paix** — le Siècle Oublié. Traduisible si le joueur a une **compréhension suffisante**.

### 🔴 Quêtes d'histoire

**`trm_c3_kuro` — Arrêter Kuro** (5 étapes, 640 XP, 1100 berry)
1. Observer les rondes des hommes de Kuro depuis les crêtes
2. Suivre un éclaireur jusqu'à la lisière est → trouver 1ère cache (plan d'assassinat)
3. Fouiller la source et le vieux moulin → 2 autres caches (armes, liste de dénonciations)
4. Entrer dans le manoir de Kaya, monter à l'étage, traverser la galerie
5. Boss : vaincre **Kuro** dans le grand salon. Il tente de s'enfuir avec la fortune → le joueur l'arrête (QTE ou combat rapide) → item 866 x1

> **🔒 Quête cachée — `c3_bibliotheque` + `c3_poneglyphe`** : débloquée à Loguetown (voir chapitre 6, PNJ random "Vieil érudit"). Une fois débloquée, retour à Sirop :

**`c3_bibliotheque` — La bibliothèque secrète** (3 étapes, 520 XP, 860 berry) — *débloquée depuis Loguetown*
1. Retourner au manoir de Kaya, aller dans la salle du grand salon (après le boss Kuro)
2. Trouver une porte dissimulée derrière la bibliothèque (indice donné par le PNJ de Loguetown)
3. Récupérer la **copie de ponéglyphe** sur le pupitre → **Ponéglyphe n°1**

**`c3_poneglyphe` — Lecture du ponéglyphe** (2 étapes, 600 XP, 1000 berry)
1. Examiner le ponéglyphe (interaction)
2. Si **compréhension suffisante** : déchiffrage → révèle que le monde vivait en paix autrefois (Siècle Oublié), **fragment de vérité** ajouté au journal. Sinon : illisible, le joueur sait qu'une vérité existe.

### 🟡 Quêtes annexes

**`c3_ecoles` — L'argent des écoles** (3 étapes, 300 XP, 500 berry)
1. Parler à Kaya après l'arrestation de Kuro → elle remercie le joueur
2. Elle révèle que sa fortune finance des écoles clandestines pour enfants
3. La fortune est restituée aux écoles → item 12 x3, **écoles financées**

**`c3_veillee` — La veillée du village** (3 étapes, 350 XP, 560 berry)
1. Monter sur les crêtes du village
2. Observer 3 positions de surveillance de Kuro avec la longue-vue
3. Signaler les rondes aux gardes du village → item 12 x3

**`c3_caches` — Les planques de Kuro** (4 étapes, 450 XP, 720 berry)
1. Aller à la lisière est → fouiller la cache (plan d'assassinat)
2. Aller à la source → fouiller (armes)
3. Aller au vieux moulin → fouiller (liste de noms dénoncés au Gouvernement)
4. Rapporter les preuves à Kaya → item 866 x1, **preuves**

### 🟢 Quêtes de zone

| ID | Titre | Type | Description | Obj | XP | Berry | Récompenses |
|---|---|---|---|---|---|---|---|
| `syrup_herbes` | Herbes médicinales | collecte | Cueillir 5 herbes dans la forêt. | 5 | 80 | 140 | herbes x5 |
| `syrup_guet` | Maraudeurs de la nuit | combat | Tuer 3 maraudeurs qui rôdent près du village. | 3 | 120 | 200 | item 2 x1, drop maraudeur |
| `syrup_loups` | Loups des crêtes | combat | Tuer 3 loups sur les crêtes. | 3 | 100 | 180 | fourrure x3 |

## PNJ clés

| PNJ | Rôle |
|---|---|
| **Kaya** | Riche héritière. Finance des écoles clandestines. Propriétaire du manoir. |
| **Kuro** | Capitaine au plan de 3 ans. Boss. Tente de fuir avec la fortune. |
| **Merry** | Serviteur de Kaya (PNJ, pas membre d'équipage). |

## Donjon

- **Manoir Kaya** (`terrain_manoir_kaya.gd`) : galerie, grand salon (boss Kuro), bibliothèque secrète cachée dans la salle du boss.

## Ponéglyphe n°1

| Aspect | Détail |
|---|---|
| **Localisation** | Bibliothèque secrète du manoir de Kaya (chapitre 3) |
| **Contenu** | Le monde vivait en paix autrefois — fragment du Siècle Oublié |
| **Condition de déchiffrage** | Compréhension suffisante (Erudition niveau X ou dictionnaire ancien) |
| **Si déchiffré** | Fragment de vérité ajouté au journal. Le joueur comprend que le Gouvernement a effacé un âge d'or. |
| **Si non déchiffré** | Le joueur sait qu'une vérité est cachée mais ne sait pas laquelle. Peut revenir plus tard. |

---

# CHAPITRE 4 — BARATIE

## Histoire

Le **Baratie**, restaurant flottant tenu par **Zeff**, applique une seule règle : personne ne meurt de faim. **Don Krieg** revient pour se venger du Baratie après une défaite passée — une rumeur que les PNJ racontent. Le joueur défend le Baratie contre sa flotte.

### 🔴 Quêtes d'histoire

**`trm_c4_krieg` — La revanche de Krieg** (4 étapes, 600 XP, 1000 berry)
1. Arriver au Baratie → constat : la flotte de Don Krieg assiège le restaurant
2. Parler à Zeff → il explique sa règle ("personne ne meurt de faim ici")
3. Défendre les pontons est : vaincre 4 hommes de Krieg
4. Boss : vaincre **Don Krieg** sur l'esplanade → item 866 x2. Il fuit, humilié.

### 🟡 Quêtes annexes

**`c4_zeff` — La règle de Zeff** (3 étapes, 560 XP, 900 berry)
1. Parler à Zeff dans la cuisine → il raconte son passé de pirate Pied Rouge
2. Écouter Johnny et Yosaku sur le ponton → ils veulent aider
3. Accepter leur aide → **Johnny & Yosaku** deviennent alliés, item 866 x1

**`c4_rumeur` — La rumeur de Krieg** (2 étapes, 150 XP, 250 berry)
1. Parler à un PNJ du port → rumeur : Don Krieg a été vaincu autrefois
2. Un autre PNJ confirme qu'il revient se venger du Baratie

### 🟢 Quêtes de zone

| ID | Titre | Type | Description | Obj | XP | Berry | Récompenses |
|---|---|---|---|---|---|---|---|
| `c4_pontons` | Hommes de Krieg | combat | Tuer 4 hommes de Krieg sur les pontons est. | 4 | 400 | 650 | item 2 x2, drop pirate |
| `baratie_poissons` | Pêche du Baratie | collecte | Pêcher 5 gros poissons autour du restaurant. | 5 | 100 | 180 | poissons x5 |
| `baratie_moules` | Moules des pilotis | collecte | Gratter 6 moules sur les pilotis du Baratie. | 6 | 80 | 140 | moules x6 |
| `baratie_galopins` | Galopins du port | combat | Tuer 3 gamins des rues qui volent les provisions. | 3 | 120 | 200 | item 12 x2 |

## PNJ clés

| PNJ | Rôle |
|---|---|
| **Zeff** | Patron du Baratie. Ancien pirate "Pied Rouge". |
| **Johnny & Yosaku** | Chasseurs de primes fauchés. Alliés du joueur. |
| **Don Krieg** | Amiral de la flotte de Krieg. Boss. Revient pour se venger. |
| **Gin** | Officier de Krieg (PNJ, peut fuir ou rejoindre selon choix). |

---

# CHAPITRE 5 — VILLAGE COCO (COCOYASHI)

## Histoire

**Arlong** revient prendre le contrôle de l'île de Cocoyashi, aidé par la **Marine corrompue** (capitaine Nezumi). Le village doit être libéré. Le joueur peut **entraîner des villageois** pour qu'ils puissent se défendre seuls — première démonstration du futur système de **loyauté des îles**.

### 🔴 Quêtes d'histoire

**`c5_nezumi` — Nezumi le corrompu** (4 étapes, 720 XP, 1250 berry)
1. Arriver au village Coco → des marins saisissent la caisse du village
2. Suivre le capitaine Nezumi jusqu'à son bureau
3. Dialoguer : mandat bidon, il vole pour le Gouvernement Mondial
4. Boss : vaincre **Nezumi** → item 866 x1, **preuve corruption Marine/Arlong/Gouvernement**

**`trm_c4_arlong` — Arlong Park** (6 étapes, 950 XP, 1600 berry)
1. Voir Arlong proclamer le rachat du village (100M berry)
2. Tuer les hommes-poissons qui patrouillent (Hachi, Kuroobi, Chew en mini-boss)
3. Entrer dans Arlong Park (donjon), monter à la salle des cartes
4. Boss : vaincre **Arlong** avec les villageois levés
5. Monter sur le toit d'Arlong Park → **Choix** : poser son propre emblème OU ne rien poser
6. Si emblème posé : item 866 x2, **symbole posé**, les villageois célèbrent. Conséquence : à Loguetown, la Marine considère le joueur comme un **pirate** (voir chapitre 6). Si non posé : item 866 x1, aucune conséquence à Loguetown.

### 🟡 Quêtes annexes

**`c5_entrainement` — Entraîner les villageois** (4 étapes, 500 XP, 800 berry)
1. Parler à Genzo → il veut que le village se défende seul
2. Fournir 3 ressources (bois, nourriture) OU faire 3 sparrings contre des villageois
3. Chaque villageois entraîné augmente la défense du village (compteur 0→5)
4. Terminer → item 12 x3, **défense village +**,.preview système loyauté

**`c5_loyaute` — Qu'est-ce que la loyauté ?** (2 étapes, 200 XP, 320 berry)
1. Parler à Genzo après l'entraînement
2. Il explique le futur système de loyauté des îles (réputation par île, pas encore implémenté)

**`c5_jardin` — Le jardin de Bellemère** (3 étapes, 480 XP, 760 berry)
1. Aller au jardin de mandariniers au bord du village
2. Lire l'inscription sur la tombe (Bellemère, mentionnée — jamais rencontrée)
3. Protéger le jardin d'une attaque → item 866 x1, **plant de mandarinier**

### 🟢 Quêtes de zone

| ID | Titre | Type | Description | Obj | XP | Berry | Récompenses |
|---|---|---|---|---|---|---|---|
| `coco_mandarines` | Récolte de mandarines | collecte | Cueillir 6 mandarines dans le jardin de Bellemère. | 6 | 100 | 180 | mandarines x6 |
| `coco_patrouille` | Hommes d'Arlong | combat | Tuer 4 hommes-poissons qui rackettent les habitants. | 4 | 200 | 320 | item 2 x1, écaille x4 |
| `coco_requins` | Requins de la côte | combat | Tuer 2 requins près du quai. | 2 | 250 | 400 | peau de requin x2, drop requin |

## PNJ clés

| PNJ | Rôle |
|---|---|
| **Arlong** | Homme-poisson. Capitaine. Boss du donjon. |
| **Nezumi** | Capitaine Marine corrompu. Boss secondaire. |
| **Genzo** | Villageois, explique la loyauté des îles. |
| **Nojiko** | Villageoise. Mentionne Nami (rumeur, jamais rencontrée). |
| **Villageois** | Entraînables (mécanique de défense du village). |

## Donjon

- **Donjon Arlong Park** (`donjon_arlong.gd`) : salle des cartes, boss Arlong, toit avec symbole à poser.

---

# CHAPITRE 6 — LOGUETOWN

## Histoire

Première grande ville dirigée par la Marine. Elle **contrôle l'entrée sur Grand Line**. Ravagée par un **cyclone** (excuse scénaristique : passage de Dragon dans le lore — mais aucun membre du Chapeau de Paille n'apparaît dans le jeu). Les bâtiments de la Marine ont été reconstruits, pas le reste. La ville se reconstruit petit à petit.

**Deux choix pour passer :**
- **Attaquer la Marine** pour forcer le passage (combat, réputation Marine -, révolutionnaire +)
- **Se faire bien voir** : payer son passage + quêtes d'intérêt général (réputation Marine +, accès services)

**Quête de Roger** : poser son symbole sur l'échafaud = **vrai choix avec conséquences** (baisse avis population, hausse réputation révolutionnaire, prime du Gouvernement Mondial).

### 🔴 Quêtes d'histoire

**`c6_arrivee` — La ville de la Marine** (2 étapes, 300 XP, 500 berry)
1. Arriver au port de Loguetown → constater l'état : bâtiments Marine reconstruits, reste en ruines. **Si emblème posé à Cocoyashi** : les gardes du port reconnaissent le symbole → le joueur est immédiatement vu comme un **pirate** (attaque dès l'entrée, pas d'accès au bureau des visas)
2. Parler au capitaine du ferry → la Marine contrôle l'accès à Grand Line

**`c6_passage_payer` — Payer son passage** (3 étapes, 200 XP, -500 berry) — *Choix 1, indisponible si emblème posé à Cocoyashi*
1. Aller au bureau des visas de la Marine
2. Payer 500 berry + attendre l'approbation
3. Obtenir le **visa Grand Line** → réputation Marine +

**`c6_passage_forcer` — Forcer le passage** (4 étapes, 800 XP, 1500 berry) — *Choix 2, seule option si emblème posé à Cocoyashi*
1. Refuser de payer (ou être attaqué directement si emblème posé) → les gardes attaquent
2. Tuer 5 soldats de la Marine dans la rue
3. Monter au QG → combat contre **Smoker** (fuite scénarisée, impossible à gagner seul)
4. S'échapper par les toits → **passage forcé**, réputation Marine -, révolutionnaire +, **prime de pirate** (si emblème posé)

**`c6_echafaud` — Le symbole sur l'échafaud** (3 étapes, 900 XP, 1500 berry) — *Choix avec conséquences*
1. Monter sur l'échafaud où Roger a été exécuté
2. **Choix** : poser son symbole OU ne rien faire
3. Si symbole posé : défi au Gouvernement → baisse avis population, hausse réputation révolutionnaire, **prime du Gouvernement Mondial**

**`c6_mistral` — Les bordereaux de Mistral** (4 étapes, 1000 XP, 1700 berry)
1. Repérer Mistral (agent Cipher Pol) sur la grand-place
2. Le suivre discrètement jusqu'au marché noir
3. Voler 3 bordereaux de paiement dans sa mallette (pickpocket ou combat)
4. Lire les bordereaux → preuve qu'il paie pour faire taire les témoins → item 866 x1, **bordereaux**

**`c6_smoker` — Smoker le incorruptible** (3 étapes, 1200 XP, 2100 berry)
1. Entrer dans le QG Marine
2. Dialoguer avec Smoker → il poursuit le joueur par devoir, pas par haine
3. Combat de fuite scénarisé (impossible à gagner) → s'échapper → item 866 x1

**`c6_depart` — Cap sur Grand Line** (2 étapes, 900 XP, 1600 berry)
1. Retourner au port avec le visa OU après la fuite forcée
2. Embarquer sur la Lanterne → cinématique de départ vers Grand Line

### 🟡 Quêtes annexes

**`c6_reconstruction` — Aider à reconstruire** (4 étapes, 400 XP, 650 berry)
1. Parler au maire (PNJ) → la ville a besoin d'aide
2. Livrer 6 planches de bois (quête zone `logue_bois`)
3. Livrer 5 vivres (achat au marché)
4. Réparer 3 panneaux → item 12 x3, **réputation ville +**, déblocage commerces

**`c6_tashigi` — Donjon de Tashigi** (3 étapes, 600 XP, 1000 berry)
1. Aller au quartier de Tashigi
2. Franchir 2 salles de gardes
3. Boss : vaincre **Tashigi** → équipement Marine

**`c6_arene` — Les prétendants au titre de Roger** (10 niveaux, 1500+ XP, 3000+ berry)
1. S'inscrire à l'arène sur la grand-place
2-10. Enchaîner 10 niveaux de combat PvE contre des "prétendants" de plus en plus forts
11. Vaincre le niveau 10 → récompenses croissantes (équipement, berry, XP)

**`c6_erudit` — Le vieil érudit** (2 étapes, 150 XP, 250 berry) — *PNJ random, débloque quête cachée*
1. Parler au **Vieil érudit** (PNJ random sur la grand-place de Loguetown) → il raconte qu'une bibliothèque secrète existe dans le manoir de Kaya à Sirop, avec une copie de ponéglyphe
2. La quête **`c3_bibliotheque`** (Sirop) est débloquée → retour possible à Sirop pour trouver le ponéglyphe n°1

### 🟢 Quêtes de zone

| ID | Titre | Type | Description | Obj | XP | Berry | Récompenses |
|---|---|---|---|---|---|---|---|
| `logue_filous` | Filous du quai | combat | Tuer 3 filous qui volent les marchandises. | 3 | 150 | 250 | item 2 x1, bourse x3 |
| `logue_bois` | Bois des ruines | collecte | Récupérer 6 planches de bois dans les ruines de la ville. | 6 | 100 | 200 | bois x6 |
| `logue_fer` | Fer des épaves | collecte | Récupérer 5 morceaux de fer sur les épaves du port. | 5 | 120 | 220 | fer x5 |
| `logue_marins` | Marins déserteurs | combat | Tuer 3 marins déserteurs cachés dans les ruines. | 3 | 200 | 350 | item 866 x1, drop marin |
| `logue_rats` | Rats des égouts | combat | Tuer 6 rats dans les égouts reconstruits. | 6 | 80 | 140 | peau de rat x6 |

## PNJ clés

| PNJ | Rôle |
|---|---|
| **Smoker** | Capitaine de la Marine. Boss du QG. Combat de fuite scénarisé. |
| **Tashigi** | Officier de la Marine. Boss du donjon optionnel. |
| **Mistral** | Agent du Cipher Pol. PNJ (pas boss). Bordereaux à voler. |
| **Prétendants au titre de Roger** | PNJ de l'arène PvE (10 niveaux). |
| **Coby / Helmeppo** | Marins réformés, saluent le joueur. |
| **Vieil érudit** | PNJ random grand-place. Débloque la quête cachée bibliothèque/ponéglyphe à Sirop. |

## Donjons

| Donjon | Description |
|---|---|
| **QG Marine (Smoker)** | `terrain_loguetown.gd` + garnison. Combat de fuite scénarisé. |
| **Donjon Tashigi** | Quartier de Tashigi. Boss optionnel. |
| **Arène des prétendants** | Arène PvE 10 niveaux. Récompenses croissantes. |
| **Atelier Loguetown** | `atelier_loguetown.gd` : 10 ateliers de métier. |

---

# RÉCAPITULATIF ACTE I

## Ponéglyphes

| N° | Île | Chapitre | Contenu | Déchiffrable ? |
|---|---|---|---|---|
| 1 | Sirop | 3 | Le monde vivait en paix autrefois (Siècle Oublié) | Si compréhension suffisante |

## Boss principaux (histoire)

| Chapitre | Boss | Donjon |
|---|---|---|
| 1 | Morgan | Donjon Morgan |
| 2 | Baggy | Chapiteau Baggy |
| 3 | Kuro | Manoir Kaya |
| 4 | Don Krieg | Baratie (pontons) |
| 5 | Nezumi + Arlong | Donjon Arlong Park |
| 6 | Smoker (fuite) | QG Marine |

## Boss annexes

| Chapitre | Boss | Type |
|---|---|---|
| 5 | Nezumi | Boss histoire (chapitre 5) |
| 6 | Tashigi | Donjon optionnel |
| 6 | Arène prétendants | Arène PvE 10 niveaux |

## Choix majeurs

| Chapitre | Choix | Conséquences |
|---|---|---|
| 0 | Promettre à Corbin de revenir | Vérifié à l'épilogue |
| 3 | Déchiffrer ou non le ponéglyphe | Fragment de vérité ou ignorance |
| 5 | Entraîner les villageois ou non | Défense du village, loyauté future |
| 5 | **Poser son emblème sur Arlong Park** | Vu comme **pirate** par la Marine à Loguetown → attaque à l'arrivée, pas de visa payant, prime de pirate, passage forcé obligatoire |
| 6 | Payer ou forcer le passage | Réputation Marine vs révolutionnaire (payer indisponible si emblème posé) |
| 6 | Poser son symbole sur l'échafaud | Prime du Gouvernement, avis population, réputation |

## Fils narratifs par chapitre (avec nombre d'étapes)

| Chapitre | 🔴 Histoire (multi-étapes) | 🟡 Annexe (multi-étapes) | 🟢 Zone (1 étape, rejouable) |
|---|---|---|---|
| 0 Fushia | Promesse Corbin (3), Départ (2) | Histoires Corbin (4), Bandits Higuma (3) | Bois, nasses, sangliers, Grotte des Os |
| 1 Shells Town | Courses bloquées (3), Documents (4), Morgan (5) | Coby (3), Fer volé (4) | Soldats, rats, fer épaves |
| 2 Orange Town | Baggy (4), Zone libre (2) | Chouchou (3), Résistance (3) | Hommes Baggy, oranges, rats |
| 3 Sirop | Kuro (5) + 🔒 Bibliothèque (3) et Ponéglyphe (2) cachés | Écoles (3), Veillée (3), Caches (4) | Herbes, maraudeurs, loups |
| 4 Baratie | Don Krieg (4) | Zeff (3), Rumeur (2) | Hommes Krieg, poissons, moules, galopins |
| 5 Cocoyashi | Nezumi (4), Arlong (6, étape 5 = choix emblème) | Entraînement (4), Loyauté (2), Jardin (3) | Mandarines, hommes-poissons, requins |
| 6 Loguetown | Arrivée (2), Passage payer (3, indispo si emblème) / forcer (4), Échafaud (3), Mistral (4), Smoker (3), Départ (2) | Reconstruction (4), Tashigi (3), Arène (10 niveaux), 🔓 Vieil érudit (2) → débloque quête cachée Sirop | Filous, bois, fer, déserteurs, rats |

## Fichiers de quêtes associés

- `tog/scripts/world/quetes_revolution.gd` — définitions des quêtes (à mettre à jour avec les nouveaux IDs ci-dessus)
- `tog/scripts/world/iles_quetes.gd` — correspondance quête → île
