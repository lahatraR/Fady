# Lot 10d — Le village redessiné en volume

Dessiné en interne, pixel par pixel, par `source/paint_village.py`. Il fait partie du plan
d'amélioration (`docs/plan_amelioration.md`, priorité 2) : des maisons qui ressemblent à des
maisons, pas à des rectangles posés sur la carte.

## Ce qui change

Les bâtiments du lot 5 n'étaient que des **façades vues de face** : un mur rectangulaire et
une bande de toit, sans profondeur. Ici, chaque bâtiment est construit **en volume**, dans la
projection des lieux du jeu (vu d'en haut et de face) :
- un point à la position x, à la profondeur d et à la hauteur h tombe à l'écran en
  (x, base − d − h) ;
- on voit la face avant (le mur, le soubassement) et les dessus (le toit, le plancher) ;
- la lumière vient toujours d'en haut à gauche : le pan gauche du toit est le plus clair, le
  pan droit le plus sombre, et l'ombre portée part vers la droite, au sol ;
- **l'empreinte au sol est donnée avec le dessin** (`houses/houses.json`). C'est elle qui
  bloque le héros dans le jeu (`Decor.footprint`), et elle colle à ce qu'on voit.

### La maison de famille (fait)

- **Le toit :** un toit de tôle à quatre pans, avec ses nervures, ses raccords en quinconce,
  quelques traces de rouille, un faîtage et des arêtiers qui prennent la lumière.
- **La varangue :** elle court sur toute la façade, avec ses poteaux, sa balustrade et son
  plancher clair. Elle s'ouvre devant la porte, où deux marches descendent dans le
  soubassement.
- **Le mur :** des planches rouges posées à l'horizontale, quelques-unes plus usées. Le haut
  du mur est dans l'ombre de l'avant-toit.
- **Les ouvertures :** quatre fenêtres aux volets bleus ouverts (rideaux à deux d'entre
  elles) et une porte à deux battants.
- **Le soubassement :** des pierres grises.
- **Ce qui raconte la maison :** un pot de fleurs près de la porte, un lamba rayé qui sèche
  sur la balustrade, un balai contre un poteau.
- **L'emprise :** 124 × 24 pixels natifs au sol (248 × 48 dans le jeu). Quand le héros passe
  derrière, la maison s'efface, comme les grands arbres.

| Fichier | Rôle |
|---|---|
| `houses/prop_family_house.png` | La maison (158 × 61, posée par le milieu de son bord du bas ; l'ombre portée est dans l'image, à droite) |
| `houses/houses.json` | L'empreinte au sol de chaque bâtiment, et les couleurs ajoutées |
| `houses/_apercu_maison_familiale.png` | La maison × 4 sur la terre de la cour, avec le héros pour l'échelle |
| `source/paint_village.py` | Les dessine (`python -B paint_village.py ../houses ../../../game/characters`) |

Dans le jeu : `game/art/places/props/prop_family_house.png` (elle remplace celle du lot 5).

## Couleurs ajoutées (à valider)

| Nom | Couleur | Rôle |
|---|---|---|
| `TOLE_CLAIR` | #768A9C | La tôle au soleil : le pan gauche du toit, les nervures |
| `TOLE_OMBRE` | #384258 | La tôle à l'ombre : le pan droit, le pan de derrière |

## À faire ensuite

Dans le même style : l'épicerie, la maison en briques, le grenier, la cuisine dehors, le puits
et le tombeau, puis les chemins et la cour.

## À faire relire

La maison de famille d'un village de la côte Est : planches peintes, varangue, tôle. Est-ce
juste pour une famille comme celle de Bebe Soa ? Un toit de falafa (feuilles de ravinala)
serait-il plus juste pour ce village ?
