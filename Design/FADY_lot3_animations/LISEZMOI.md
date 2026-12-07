# FADY — Lot 3 : animations du héros et de la famille

## Règles communes

- Cases de 32 × 32 px, affichées ×2 dans le jeu, filtre « Nearest ».
- Ancrage aux pieds en (16, 29) sur toutes les images, y compris assis.
- Ombre déjà dessinée sous le personnage.
- Une planche par animation : 4 lignes, dans l'ordre face (`down`), profil gauche (`left`), profil droit (`right`), dos (`up`) ; une colonne par image. Le profil gauche est le miroir exact du profil droit.

## Animations

| Nom | Animation | Images | Images/s | Boucle |
|---|---|---|---|---|
| `idle` | Immobile (respiration) | 4 | 4 | oui |
| `walk` | Marcher | 6 | 10 | oui |
| `run` | Courir | 6 | 14 | oui |
| `talk` | Parler avec les mains | 6 | 8 | oui |
| `sit_chair` | Assis : chaise ou banc | 4 | 3 | oui |
| `sit_mat` | Assis sur la natte | 4 | 3 | oui |
| `queue` | Faire la queue, impatient | 6 | 6 | oui |
| `phone` | Téléphoner | 6 | 6 | oui |
| `wave` | Saluer de la main | 6 | 10 | oui |
| `laugh` | Rire | 6 | 10 | oui |
| `cry` | Pleurer | 6 | 6 | oui |
| `sleep_sit` | Dormir assis | 4 | 2 | oui |
| `peekaboo` | Faire coucou | 4 | 4 | oui |

`peekaboo` existe seulement pour Kanto et Tsiry.

### À deux (`pairs/`)

| Nom | Animation | Images | Images/s | Boucle |
|---|---|---|---|---|
| `hug` | S'étreindre | 4 | 6 | non |
| `handshake` | Se serrer la main | 6 | 8 | non |
| `face_hold` | Poser les mains sur le visage (l'autre ferme les yeux) | 4 | 4 | non |

Chaque paire est livrée trois fois : l'aperçu `<a>__<b>_<anim>.png` (cases de 64 × 32), puis une planche pour chaque acteur (`_actor_a`, `_actor_b`). L'acteur A regarde à droite, l'acteur B à gauche, et B se place 14 à 16 px à droite de A (`b_offset_px` dans `pairs.json`).

## Fichiers par personnage (`characters/<clé>/`)

| Fichier | Contenu |
|---|---|
| `<clé>_<anim>.png` + `.svg` | La planche d'une animation |
| `<clé>_atlas.png` | Toutes les animations, 8 colonnes de 32 px ; les lignes sont données dans le JSON |
| `<clé>_animations.json` | Pour chaque animation : images, cadence, boucle, ligne de l'atlas par direction, et position des mains (`L`, `R`) à chaque image |
| `<clé>.tres` | Ressource SpriteFrames pour Godot 4. Animations nommées `walk_down`, `walk_left`… Elle pointe vers `res://characters/<clé>/<clé>_atlas.png` : copie le dossier à cet endroit, ou corrige le chemin en tête du fichier. |

## Ce qui est à part, exprès

- **Les objets tenus en main** (téléphone, canne, valise, panier, livre, parapluie) ne sont pas dessinés dans les planches. On les place en sprite séparé sur l'ancre de la main donnée dans le JSON. Exception : le téléphone de l'animation `phone`, dessiné à l'oreille.
- **Les chaises, bancs et nattes** sont des décors (lot 5). Pour `sit_chair`, le siège se pose sous le personnage, à 4 px au-dessus de l'ancre.
- **Porter, travailler, les animaux, les foules** : lot 4.

## Limites

Les animations sont construites par poses, à partir des sprites du lot 1 : bras redessinés, tête, torse et jambes décalés. C'est lisible et cohérent pour un prototype, mais un animateur reprendra le mouvement (rebonds, chevauchements, anticipation).

## Ajouté au moteur par le lot 10c

Le lot 10c (`Design/FADY_lot10c_mouvements/`) a étendu `source/anim.py` pour les mouvements du
héros, sans rien changer aux planches de ce lot (elles ressortent identiques, pixel pour
pixel) : une jambe par pied (`legs=('feet', A, B[, balancement])`), ce qui suit le corps avec
une image de retard (`Pose.follow` : cheveux, sac à dos, bas du lamba) et le regard
(`Pose.look`, `Pose.head_view`).
