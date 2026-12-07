# Lot 10 — Paysages vivants (10a : la carte peinte et sa végétation ; 10b : la lumière et la vie)

Dessiné en interne, pixel par pixel, par les scripts de `source/` (pas de bruit aléatoire
plaqué : des grappes de pixels, des rampes de couleurs décalées en teinte, la lumière
toujours en haut à gauche). Tout se régénère à l'identique (graines fixes).

## Ce qui change dans le jeu

- **Le sol du chapitre 1** n'est plus fait de rectangles répétés : c'est une seule image
  peinte de 800 × 500 pixels (affichée × 2, 1600 × 1000 dans le jeu). La cour, les chemins
  de latérite, la rizière en terrasses, la rivière et ses berges, le gué, la forêt et le bois
  sacré se fondent les uns dans les autres, sans bord droit.
- **L'eau bouge** : un shader (`game/world/effects/ground_water.gdshader`) fait descendre de
  petits reflets pixel par pixel, seulement sur l'eau (le masque `ch1_water_mask.png`).
- **La zone de la rivière** suit exactement le tracé peint (un polygone au lieu d'un rectangle) :
  le son de l'eau et la détection restent justes.
- **187 plantes** posées par `place_vegetation.py` : rien sur les chemins, l'eau, la cour, la
  rizière ; rien devant les personnages, les objets à observer et les passages (un grand arbre
  n'est jamais planté juste au sud de ce qu'il cacherait sous son feuillage) ; une forêt plus
  dense sur les bords de la carte (elle cadre l'image), plus claire le long du sentier ; le cœur
  du bois sacré reste une clairière ; le village reste ouvert.
- **Les grands arbres s'effacent** (45 % d'opacité, en douceur) quand le héros passe derrière :
  on ne le perd jamais de vue.
- Les arbres et fougères déjà posés (village, forêt, bois sacré, gardien) sont redessinés.
- **Lot 10d** : la route du village, les sentiers, le sentier de la forêt et la cour sont
  redessinés dans `paint_ch1_ground.py` (voir `Design/FADY_lot10d_village/LISEZMOI.md`). Les
  tracés du lot 10a y sont gardés (`YARD_10A`, `PATH_10A`, `TRAIL_10A`) : `place_vegetation.py`
  pose les plantes d'après eux, pour que la végétation ne bouge pas, puis retire celles qui
  tombent sur les nouveaux chemins.

## Fichiers

| Fichier | Rôle |
|---|---|
| `avant_apres_jeu.png` | Le village, la forêt et le bois sacré dans le jeu, avant et après |
| `map/ch1_ground_day.png` | Le sol peint, de jour (natif 800 × 500) |
| `map/ch1_ground_day_x2.png` | Le même, × 2, pour regarder |
| `map/ch1_water_mask.png` | Le masque de l'eau (blanc = eau), lu par le shader du courant |
| `map/ch1_layout.json` | Le tracé de la rivière (polygone, en pixels du jeu) et les tons ajoutés |
| `map/ch1_vegetation.json` | La liste des plantes : dessin, position, empreinte, vent, transparence |
| `vegetation/*.png` | Les 18 plantes (taille native, affichées × 2) |
| `vegetation/_planche_vegetation_x3.png` | La planche de toutes les plantes, × 3, pour regarder |
| `source/fady_paint.py` | La boîte à outils : palette, rampes, toile, formes, courbes |
| `source/paint_ch1_ground.py` | Peint le sol, le masque de l'eau, le tracé de la rivière |
| `source/paint_vegetation.py` | Dessine les plantes et la planche |
| `source/place_vegetation.py` | Pose les plantes sur la carte |

Pour tout refaire (depuis `source/`) :

```
python paint_ch1_ground.py ../map
python paint_vegetation.py ../vegetation
python place_vegetation.py ../map
```

## Les 14 tons ajoutés à la palette (à valider)

La palette de la bible n'avait pas assez de verts et de bruns intermédiaires pour peindre un
sol sans aplats. Ces tons s'intercalent entre ceux de la bible, sans en changer l'esprit :

| Nom | Couleur | Où |
|---|---|---|
| sous_bois | `#102C24` (16, 44, 36) | le plus sombre de la forêt, sous les grands arbres ; les ombres portées |
| herbe_ombre | `#24563C` (36, 86, 60) | entre « profond » et « forêt » |
| mousse | `#3E7842` (62, 120, 66) | la mousse du bois sacré |
| herbe | `#60923E` (96, 146, 62) | le vert du sol du village, plus calme que « riz » |
| herbe_soleil | `#BCCC64` (188, 204, 100) | le haut des touffes au soleil |
| terre_ombre | `#A07A50` (160, 122, 80) | l'ombre sur la terre battue |
| lat_clair | `#BC7450` (188, 116, 80) | la latérite usée, au soleil |
| lat_poussiere | `#A65C40` (166, 92, 64) | le chemin de latérite, poussiéreux : plus doux que « terre rouge », pour que le chemin ne crie pas dans l'herbe |
| lat_ombre | `#844630` (132, 70, 48) | le bord du chemin, entre la latérite et l'herbe |
| eau_profonde | `#1E5470` (30, 84, 112) | le milieu de la rivière |
| eau_claire | `#64B6BA` (100, 182, 186) | les reflets, le bord peu profond |
| sable_mouille | `#96744C` (150, 116, 76) | le sable au bord de l'eau |
| humus | `#4A3E28` (74, 62, 40) | la terre sombre de la forêt |
| litiere | `#7A623A` (122, 98, 58) | les feuilles mortes |

## 10b : la lumière et la vie

- **Les lumières de la nuit** (`game/world/effects/night_lights.gd`) : les foyers de la cuisine
  dehors (qui vacillent doucement), la porte de la maison, la lampe de l'épicerie, la porte de la
  maison en briques. Elles s'allument un peu dès l'heure dorée, brillent en pleine nuit, et
  s'éteignent au matin. Le halo est dessiné en anneaux nets (`ambiance/light_halo.png`) : une
  lumière en pixel art, pas un dégradé flou.
- **Les ombres des nuages** (`game/world/effects/cloud_shadows.gdshader`) : elles passent
  lentement sur toute la carte, de jour, sur la grille du pixel art (un cœur net et une frange
  tramée) ; elles s'effacent avec le soir.
- **Les feuilles qui tombent** dans la forêt de l'Est : rares et lentes (une ou deux à l'écran),
  vertes ou jaunies (`ambiance/leaf_a.png`, `leaf_b.png`).
- **La vapeur des marmites** de la cuisine dehors (`ambiance/smoke_puff.png`).
- L'horloge du monde dit maintenant « combien il fait nuit » (`WorldClock.darkness()`), d'après
  la teinte du monde : tout ce qui suit l'heure s'en sert.

| Fichier | Rôle |
|---|---|
| `ambiance/light_halo.png` | Le halo d'une lumière (96 × 96, blanc : la couleur vient du jeu) |
| `ambiance/leaf_a.png`, `leaf_b.png` | Une feuille verte, une feuille jaunie (4 × 3) |
| `ambiance/smoke_puff.png` | Une bouffée de vapeur (6 × 6) |
| `ambiance/_apercu_ambiance.png` | Les quatre dessins, × 4, sur la nuit |
| `source/paint_ambiance.py` | Les dessine (`python paint_ambiance.py ../ambiance`) |

Aucune couleur ajoutée.

### La suite de 10b (priorité 4 de `docs/plan_amelioration.md`)

- **Les heures du jour par tables de couleurs.** L'horloge passe par cinq moments (jour, heure
  dorée, crépuscule, nuit, aube). Chacun a une teinte du monde (la lumière qui baisse) et, sauf
  le jour, une table de couleurs appliquée à tout l'écran (`game/world/effects/world_mood.gdshader`,
  le même shader que la colère des ancêtres, qui garde son gris cendre et ses bords sombres).
  Les tables sont calculées par `source/paint_hours.py`, couleur par couleur, avec des règles
  écrites en clair : l'or ajouté dans les lumières de l'heure dorée (les verts restent verts),
  le rose du chaud et le vert-bleu du froid au crépuscule, la rampe de lune de la nuit tirée de
  la palette (nuit, tôle, ciel), la lampe qui reste chaude dans le bleu, le lilas et la brume de
  l'aube. Les teintes du monde sont lues dans `game/world/world_clock.gd` (une seule source).
- **Les fenêtres éclairées** des quatre maisons qui en ont (lampe jaune ; feu orange chez
  l'ombiasy) : `source/paint_night_windows.py` repeint chaque maison avec les scripts du lot 10d
  pour connaître ses carreaux (`Sheet.pane`), sans rien changer à son dessin, et allume ses
  vitres. Le jeu les pose sur la maison et les allume avec le soir (`NightLights`).
- **La vie** (`source/paint_life.py`) : un oiseau (un drongo) et une roussette (fanihy) en vol,
  un poisson qui saute, le linge qui sèche sur sa corde (4 images, du calme au plus fort du
  vent). Les herbes qui s'écartent devant le héros et les ronds dans l'eau sont faits en code
  (le shader du vent, les ronds des pas du héros) : pas de dessin à fournir.

| Fichier | Rôle |
|---|---|
| `ambiance/hours_lut.png` | Les 4 tables : heure dorée, crépuscule, nuit, aube (256 × 64) |
| `ambiance/_apercu_heures.png` | Toute la carte à chaque moment, et les tables × 2 |
| `ambiance/night_*.png` | Les fenêtres allumées de chaque maison (taille de la maison) |
| `ambiance/_apercu_fenetres.png` | Chaque maison de jour, puis de nuit avec ses fenêtres, × 3 |
| `ambiance/bird.png`, `fanihy.png` | L'oiseau (3 × 7 × 5) et la roussette (3 × 11 × 6) en vol |
| `ambiance/fish.png` | Le poisson qui saute (3 × 6 × 5) |
| `ambiance/laundry_line.png` | Le linge sur sa corde (4 × 46 × 28) |
| `ambiance/_apercu_vie.png` | Le linge, l'oiseau, la roussette, le poisson, × 4 |
| `source/carte_jour.png` | Une capture du jeu de jour, sans interface : la base des aperçus des heures |

Pour tout refaire (depuis `source/`) :

```
python paint_hours.py ../ambiance
python paint_night_windows.py ../ambiance
python paint_life.py ../ambiance
```

Dans le jeu, `hours_lut.png`, `bird.png`, `fanihy.png`, `fish.png` et `laundry_line.png` vont
dans `game/art/ambiance/`, les `night_*.png` dans `game/art/places/props/`, à côté des maisons.

Aucune couleur ajoutée à la palette (les rampes des tables partent de ses couleurs).

## Pas encore fait (suite du lot 10)

- **10c** : fait le 7 décembre 2026, voir `Design/FADY_lot10c_mouvements/` (la marche du
  héros en 8 images, la respiration, le regard au repos, le départ et l'arrêt).
