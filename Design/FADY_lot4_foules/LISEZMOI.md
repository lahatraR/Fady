# FADY — Lot 4 : foules, animaux, véhicules

## Règles communes

- Pixel art, filtre « Nearest », affichage ×2.
- Directions dans l'ordre : face (`down`), profil gauche (`left`), profil droit (`right`), dos (`up`). Le profil gauche est le miroir du profil droit.
- Ombre déjà dessinée sous chaque sprite.

## 1. Pièces modulaires animées (`modular_animated/<gabarit>/`)

Gabarits : `adult_slim`, `adult_regular`, `adult_broad`, `teen`, `child`, `kid`, `elder`. Il y a 336 atlas en tout.

- Un atlas par pièce : `<pièce>_<gabarit>_atlas.png`, en cases de 32 × 32, sur 8 colonnes.
- Les lignes sont décrites dans `<gabarit>_animations.json`. Ce sont les mêmes pour toutes les pièces d'un même gabarit, ce qui permet de les empiler et de les animer ensemble.
- Ancrage aux pieds en (16, 29).

**Ordre d'empilement**, du fond vers l'avant :

1. `acc_*_back`
2. `body_skin*` (avec l'ombre)
3. `bottom_*`
4. `shoes_*`
5. `top_*`
6. `acc_*`
7. `hair_*`
8. `props_tools`

**Couleurs.** Hauts, bas, foulard et lamba sont livrés en rampe grise. Le shader `godot/recolor.gdshader` les recolore avec 3 couleurs (lumière, base, ombre).

**Script Godot.** `godot/crowd_person.gd` assemble un passant à partir de ces pièces. **Je ne l'ai pas testé dans Godot** : vérifie-le à la première intégration.

### Animations : adultes, ados, aînés (24)

| Nom | Animation | Images | Images/s |
|---|---|---|---|
| `idle` | Immobile (respiration) | 4 | 4 |
| `walk` | Marcher | 6 | 10 |
| `run` | Courir | 6 | 14 |
| `talk` | Parler avec les mains | 6 | 8 |
| `sit_chair` | Assis : chaise ou banc | 4 | 3 |
| `sit_mat` | Assis sur la natte | 4 | 3 |
| `queue` | Faire la queue, impatient | 6 | 6 |
| `phone` | Téléphoner | 6 | 6 |
| `wave` | Saluer de la main | 6 | 10 |
| `laugh` | Rire | 6 | 10 |
| `cry` | Pleurer | 6 | 6 |
| `sleep_sit` | Dormir assis | 4 | 2 |
| `carry_head` | Porter un panier sur la tête | 6 | 10 |
| `carry_baby` | Porter un bébé dans le dos | 6 | 10 |
| `carry_suitcase` | Tirer une valise | 6 | 10 |
| `carry_sack` | Sac de riz sur l’épaule | 6 | 8 |
| `pound_rice` | Piler le riz (mortier à part) | 6 | 8 |
| `stir_pot` | Remuer une marmite (marmite à part) | 4 | 6 |
| `draw_water` | Puiser de l’eau (puits à part) | 4 | 6 |
| `dig_angady` | Bêcher avec l’angady | 4 | 6 |
| `herd` | Garder les zébus | 6 | 8 |
| `sell` | Vendre derrière un étal | 6 | 6 |
| `load_roof` | Charger un toit de minibus | 6 | 8 |
| `push_cart` | Pousser une charrette (charrette à part) | 6 | 8 |

### En plus pour les enfants (`child`, `kid`)

Les enfants ont les 12 animations communes (de `idle` à `sleep_sit` ci-dessus), sans celles des sections « porter » et « travailler ». Ils ont en plus :

| Nom | Animation | Images | Images/s |
|---|---|---|---|
| `play_ball` | Jouer au ballon | 6 | 10 |
| `hide` | Se cacher derrière un adulte (regarder dehors) | 6 | 4 |
| `peekaboo` | Faire coucou | 4 | 4 |

### Ce qui est à part, exprès

- **Les objets simples sont dans `props_tools`** : pilon, cuillère, corde, angady, bâton, sac, caisse, valise tirée, ballon.
- **Les objets tenus en main sont dans `held_items/`.** Il y a 8 objets ; chacun a un point de prise (`grip`) à poser sur l'ancre de la main donnée au lot 3.
- **Les gros objets sont des décors (lot 5)** : mortier, marmite, puits, étal, charrette à bras.

## 2. Animaux (`animals/`)

Pour chaque animal et chaque robe : un atlas, une planche par animation, et `animals.json` (case, ancre, lignes, cadence).

| Animal | Case | Ancre | Animations | Robes |
|---|---|---|---|---|
| chicken | 16 × 16 | (8, 14) | walk (4 img, 8 i/s), peck (4 img, 6 i/s) | laterite, blanc, peau1, paille |
| duck | 16 × 16 | (8, 14) | walk (4 img, 6 i/s), swim (4 img, 4 i/s) | blanc, bois |
| dog | 24 × 24 | (12, 21) | walk (4 img, 8 i/s), sit (2 img, 2 i/s), bark (4 img, 8 i/s) | taxi, peau1, bois |
| cat | 24 × 24 | (12, 21) | walk (4 img, 8 i/s), sit (2 img, 2 i/s) | cendre, paille, peau1 |
| zebu | 48 × 40 | (24, 37) | walk (4 img, 6 i/s), graze (4 img, 3 i/s), pull (4 img, 6 i/s) | taxi, blanc, peau3, peau1 |
| bird | 16 × 16 | (8, 14) | idle (2 img, 4 i/s), fly (4 img, 10 i/s) | cendre, bois |

## 3. Véhicules (`vehicles/`)

Une planche par véhicule : 4 lignes (une par direction) × 4 images. L'animation fait tourner les roues, ajoute un petit rebond et de la fumée à l'échappement. Tous les véhicules sont génériques, sans marque ni logo. Ancre au sol : milieu de la case, 3 px au-dessus du bas.

| Fichier | Véhicule | Case (px) | Images | Images/s |
|---|---|---|---|---|
| `taxi_move.png` | Vieux taxi beige | 56 × 34 | 4 | 8 |
| `taxi_be_move.png` | Taxi-be (bus de ville bondé) | 96 × 46 | 4 | 8 |
| `taxi_brousse_move.png` | Taxi-brousse (minibus chargé) | 76 × 48 | 4 | 8 |
| `covered_pickup_move.png` | Camionnette bâchée chargée | 72 × 44 | 4 | 8 |
| `truck_move.png` | Camion de marchandises | 92 × 46 | 4 | 8 |
| `moto_move.png` | Moto (avec conducteur) | 36 × 40 | 4 | 8 |
| `scooter_move.png` | Scooter (avec conductrice) | 36 × 40 | 4 | 8 |
| `bicycle_move.png` | Vélo (avec cycliste) | 36 × 40 | 4 | 8 |
| `pousse_pousse_move.png` | Pousse-pousse | 72 × 44 | 4 | 8 |
| `handcart_move.png` | Charrette à bras | 64 × 40 | 4 | 8 |
| `zebu_cart_move.png` | Charrette à zébus | 112 × 48 | 4 | 6 |
| `pirogue_move.png` | Pirogue | 72 × 36 | 4 | 4 |
| `plane_move.png` | Avion au sol (roulage) | 192 × 72 | 4 | 6 |

## 4. Démos (`demos/`)

Trois GIF de 6 secondes en boucle, en 576 × 324 (à afficher ×2), assemblés avec les pièces ci-dessus :

| Démo | Contenu |
|---|---|
| marché | 62 personnes |
| carrefour | 20 véhicules, 36 piétons |
| village | 29 villageois et leurs animaux |

Les scripts qui les produisent sont dans `source/`.

## Limites

- **Les mouvements sont construits par poses.** Ils sont lisibles et cohérents, mais un animateur reprendra le rythme.
- **Les passagers des véhicules sont suggérés** (têtes aux fenêtres). Les conducteurs des deux-roues, du pousse-pousse et des charrettes sont des personnages génériques.
- **Collisions et feux de circulation** : dans la démo du carrefour, la voie verticale est simplement arrêtée ; le reste se programme dans le jeu.
