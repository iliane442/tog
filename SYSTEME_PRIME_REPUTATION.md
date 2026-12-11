# Système de Prime & Réputation

## Les trois jauges

| Jauge | Visibilité | Description |
|---|---|---|
| **Prime** (berry) | Publique | Notoriété du joueur. Augmente avec les actes de piraterie. Paliers → titres équipables. |
| **Hostilité Marine** | Publique | Ce que la Marine pense du joueur. Attaque à vue si élevée + recherché. |
| **Hostilité Gouvernement Mondial** | Cachée | Le Cipher Pol s'intéresse au joueur seulement après des découvertes sur le Siècle Oublié. |

> La prime et l'hostilité sont liées mais distinctes : un corsaire peut avoir une grosse prime sans être chassé par la Marine.

---

## 1. Prime (publique)

### Augmentation
| Action | Prime |
|---|---|
| Tuer un marine | +50 000 à +500 000 selon rang |
| Refuser d'aider un habitant (quête refusée) | +10 000 |
| Libérer une île non affiliée au GM (ex: Cocoyashi) | +100 000 à +1 000 000 |
| Poser un emblème sur île contrôlée par le GM | +500 000 à +5 000 000 |
| Vaincre un boss notable | + selon boss |
| Voler des documents Cipher Pol | +200 000 |

### Diminution
| Action | Prime |
|---|---|
| Défaite (mort) | -20% de la prime |
| Quête "être bien vu de la Marine" | -100 000 à -1 000 000 |
| Quête "réduire sa prime" (payer rançon) | -20% à -50% |
| Aider des villageois (entraînement, dons) | -10 000 à -50 000 |

> La prime peut retomber à **0** (minimum).

### Paliers → titres équipables (visuel uniquement)

| Palier | Prime | Titre débloqué |
|---|---|---|
| 0 | 0 | **Citoyen** |
| 1 | 1 000 000 | **Matelot** |
| 2 | 5 000 000 | **Corsaire** |
| 3 | 20 000 000 | **Capitaine** |
| 4 | 50 000 000 | **Vice-Amiral des libres** |
| 5 | 100 000 000 | **Grand Corsaire** |
| 6 | 500 000 000 | **Empereur** |

> Les titres sont **purement visuels** : aucun bonus, juste l'affichage à côté du nom. Un seul titre équipé à la fois.

### Conséquences de la prime
- **Recherché** (prime > 0 + hostilité Marine > seuil) : gardes vous attaquent à vue dans les villes Marine
- **Attaques sur le bateau** : si prime > 100M et recherché, des navires de la Marine/Chasseurs de primes vous attaquent en mer
- **Niveau des ennemis** : le niveau des ennemis s'adapte à la prime. Si la prime est incohérente avec le niveau du joueur (prime élevée, niveau faible), des ennemis **plus puissants** apparaissent pour équilibrer.

---

## 2. Hostilité Marine (publique)

| Action | Hostilité Marine |
|---|---|
| Payer le visa à Loguetown | -20 |
| Aider à reconstruire Loguetown | -10 |
| Aider Coby à Shells Town | -15 |
| Forcer le passage à Loguetown | +40 |
| Tuer des marines | +30 par marine |
| Poser emblème sur île GM | +25 |
| Se faire arrêter (défaite vs Marine) | -30 (réduction) |

**Seuils :**
- 0-20 : Neutre
- 21-50 : Surveillé (gardes vous regardent)
- 51-100 : Hostile (attaque à vue dans les villes Marine si prime > 0)
- 100+ : Ennemi public (attaques systématiques, pas d'accès aux services Marine)

---

## 3. Hostilité Gouvernement Mondial (cachée)

Le GM ne s'intéresse au joueur qu'à partir d'un certain seuil de **découvertes sur le Siècle Oublié**.

### Découvertes (compteur caché)
| Action | Découvertes |
|---|---|
| Déchiffrer un ponéglyphe | +1 |
| Lire un document Cipher Pol volé | +1 |
| Poser symbole sur l'échafaud de Roger | +2 |
| Poser emblème sur île contrôlée GM | +2 |

**Seuil d'intérêt du GM : 3 découvertes**

### Hostilité GM
| Action | Hostilité GM |
|---|---|
| Poser emblème sur île contrôlée GM | +30 |
| Libérer île non affiliée GM | 0 (mais prime augmente) |
| Voler bordereaux Mistral | +15 |
| Poser symbole échafaud | +25 |
| Être vaincu par un agent Cipher Pol | -10 |

**Seuils :**
- 0-20 : Ignoré
- 21-50 : Surveillé (Mistral vous observe)
- 51-100 : Cible prioritaire (agents Cipher Pol vous traquent, attaques sur le bateau)
- 100+ : Ennemi n°1 du GM (boss Cipher Pol, Buster Call potentiel)

---

## 4. Titres équipables (visuel uniquement)

- Un seul titre équipé à la fois
- Les titres se débloquent par **paliers de prime** OU par **quêtes spécifiques**
- Aucun bonus : le titre s'affiche juste à côté du nom du personnage

### Titres par quêtes (exemples)
| Quête | Titre gagné |
|---|---|
| Libérer 5 îles | **Libérateur** |
| Déchiffrer 3 ponéglyphes | **Érudit** |
| Aider 10 villageois | **Protecteur** |
| Vaincre 10 boss | **Chasseur de légendes** |
| Payer 1M de rançon | **Racheté** |

---

## 4b. Loyauté des îles (jauge propre à chaque île)

- Chaque île a sa propre valeur de loyauté (-100 à +100), indépendante des autres jauges
- Augmente : libération de l'île, aide aux villageois, entraînement, dons de ressources
- Diminue : impôts élevés, droit de passage élevé, abandon de quêtes sur l'île
- Conséquences : commerces ouverts/fermés, prix, quêtes disponibles, défense du village
- **Les habitants ne fuient jamais l'île**, quelle que soit la loyauté

### Gestion d'une île possédée

Une île devient **possédée** quand sa **loyauté envers le joueur est suffisante** (seuil à définir, ex: > 60). On ne peut **pas acheter** une île. Une **zone libre** qui fait confiance au joueur peut être récupérée — **sauf Orange Town**, qui reste une zone libre permanente non récupérable. On peut posséder **plusieurs îles**, mais une seule **capitale**.

> Si le joueur tente de diriger une île avec une loyauté insuffisante, celle-ci se **soulève** (révolte des habitants, perte de la possession, loyauté reset à 0).

> Libérer un oppresseur augmente la loyauté et la prime, mais ne transfère pas automatiquement la possession.

| Paramètre | Effet |
|---|---|
| **Impôts** (0%-50%) | Prélevés par un **intendant PNJ** (non corruptible, mais attaquable). + Berry pour le joueur, - loyauté si > 30% |
| **Droit de passage** | Taxe payée par le **joueur uniquement** pour aller sur l'île (ne concerne pas les PNJ/non-joueurs). + Berry, - loyauté |
| **Dons de ressources** | + loyauté des habitants. **Ne réduit pas la prime** |
| **Défense** (entraîner villageois) | + défense de l'île. + hostilité GM si île proche du GM |
| **Bâtiments** | Construction d'ateliers, marchés, écoles, etc. sur l'île (voir ci-dessous) |

### Le joueur = boss du donjon de son île

- Le joueur est le **boss du donjon** de chaque île possédée
- Le donjon peut être **attaqué par d'autres joueurs ou la Marine** pour affaiblir la réputation du joueur
- Si le donjon tombe : loyauté de l'île -30, prime du défenseur -20%, réputation du possesseur affaiblie

### Attaque de la Marine sur une île

- Déclenchée manuellement par un **admin**
- Si l'île est possédée : combat de défense du donjon contre la Marine
- Si victoire Marine : île reprise, loyauté reset à 0, joueur perd la possession

### Bâtiments constructibles

| Bâtiment | Effet |
|---|---|
| **Atelier** | Permet de fabriquer/réparer sur l'île, réduction prix métiers |
| **Marché** | +5% de revenus impôts, commerçants PNJ plus nombreux |
| **École** | + loyauté, + découvertes Siècle Oublié (hostilité GM +) |
| **Fort** | + défense du donjon, - hostilité Marine si île proche Marine |
| **Port amélioré** | Navires plus rapides au départ, réduction droit de passage pour le joueur |
| **Hôpital** | Soins gratuits pour habitants, + loyauté |

---

## 5. Quêtes de réputation (à ajouter)

| ID | Quête | Effet |
|---|---|---|
| `rep_marine_bien_vu` | Être bien vu de la Marine (aider Coby, payer visa, quêtes Loguetown) | Hostilité Marine -30, prime -100 000 |
| `rep_reduire_prime` | Payer une rançon à la Marine | Prime -30%, hostilité Marine -20 |
| `rep_liberateur` | Libérer 5 îles | Titre "Libérateur", prime +500 000 |
| `rep_erudit` | Déchiffrer 3 ponéglyphes | Titre "Érudit", découvertes +3 |
| `rep_protecteur` | Aider 10 villageois | Titre "Protecteur", loyauté îles +10 |

---

## 6. Résumé des interactions

```
Prime élevée + Hostilité Marine élevée = recherché, attaques à vue
Prime élevée seule = corsaire (pas chassé par Marine seule)
Hostilité GM élevée (après 3 découvertes) = Cipher Pol traque
Emblème sur île GM = hostilité GM + Marine + prime
Libérer île non-GM = prime seule augmente
Défaite = prime -20%, hostilité Marine -30 si marine, hostilité GM -10 si Cipher Pol
Prime peut retomber à 0
Niveau ennemis scale sur la prime (prime incohérente avec niveau → ennemis plus forts)
Titres = visuel uniquement, équipables, débloqués par paliers ou quêtes
Loyauté des îles = jauge propre par île, indépendante
```
