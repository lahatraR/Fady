# Lot 10d — Le village redessiné en volume

Dessiné en interne, pixel par pixel, par les scripts de `source/`. Il fait partie du plan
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
- **l'empreinte au sol est donnée avec le dessin** (`houses/*.json`). C'est elle qui bloque le
  héros dans le jeu (`Decor.footprint`), et elle colle à ce qu'on voit.

Tous les toits sont **en tôle** (choix du 7 décembre 2026), chacun à sa façon.

### La maison de famille

- **Le toit :** un toit de tôle à quatre pans, avec ses nervures, ses raccords en quinconce,
  quelques traces de rouille, un faîtage et des arêtiers qui prennent la lumière.
- **La varangue :** elle court sur toute la façade, avec ses poteaux, sa balustrade et son
  plancher clair. Elle s'ouvre devant la porte, où deux marches descendent dans le
  soubassement.
- **Le mur :** des planches rouges posées à l'horizontale, quelques-unes plus usées. Le haut
  du mur est dans l'ombre de l'avant-toit.
- **Les ouvertures :** quatre fenêtres aux volets bleus ouverts (rideaux à deux d'entre
  elles) et une porte à deux battants.
- **Ce qui raconte la maison :** un pot de fleurs près de la porte, un lamba rayé qui sèche
  sur la balustrade, un balai contre un poteau.
- **L'emprise :** 124 × 24 pixels natifs au sol (248 × 48 dans le jeu).

### La case de l'ombiasy (on y entre)

Il vit **à l'écart du village** : de l'autre côté de la rivière, passé le pont, à l'orée de la
forêt. Un petit sentier part de sa porte et rejoint le chemin du bois sacré.
- De vieilles planches debout, un toit de tôle à deux pans **rapiécé** (une feuille plus neuve),
  rouillé, avec **des pierres posées dessus** contre le vent ; le bord du toit s'affaisse.
- Un appentis à droite, où sèche le bois.
- **Des cornes de zébu** au-dessus de la porte, un tissu rouge noué entre elles ; des herbes
  qui sèchent sous le bord du toit ; une jarre près de la porte.
- La porte est **entrouverte** : on voit la lueur du feu. La nuit, elle rougeoie.
- Un sol battu devant la case (`ground_ombiasy_yard.png`, posé à plat sous tout le reste).

**Dedans :** une pièce sombre aux planches noircies par la fumée. Le foyer (trois pierres, les
braises, la marmite), la natte où l'ombiasy lit le **sikidy** (seize figures de graines), des
herbes pendues à la poutre, les cornes et les ody, une étagère de calebasses et de pots, une
petite fenêtre sur la forêt. La lumière entre par la porte et la fenêtre.

### La maison de l'ancien (on y entre)

Au sud-ouest du village, près des zébus. **Le pignon tourné vers la cour**, sur de courts
pilotis, une varangue sous le pignon, des murs passés à la chaux, des volets verts. Un banc
sur la varangue, le bâton de l'ancien contre un poteau.

**Dedans :** des planches claires, un lambris sombre, deux fenêtres. Le lit au lamba rayé, le
coffre de famille, la natte des visiteurs, la table et sa lampe à pétrole. Dans l'angle
**nord-est**, le coin des ancêtres : une étagère avec une corne, une tasse, un tissu plié, et
le portrait d'un ancien.

### Les autres bâtiments

- **L'épicerie :** une boutique de planches bleu-vert, un grand guichet aux étagères pleines,
  des sachets suspendus, un auvent de tôle sur deux poteaux avec l'enseigne peinte sur sa
  planche, une lampe pendue dessous ; un sac de riz et une caisse de bouteilles devant.
- **La maison en briques :** à étage, un portique en bas, une varangue à l'étage, de hautes
  portes-fenêtres aux volets verts, du linge qui sèche.
- **Le grenier :** une case de bambou tressé sur quatre pilotis coiffés de **disques contre les
  rats**, une échelle taillée dans un tronc.
- **La cuisine dehors :** un abri de tôle d'une seule pente sur poteaux, un mur de planches
  noirci, trois foyers et leurs marmites, le bois empilé, une jarre.
- **Le puits :** une margelle ronde de pierres, l'eau sombre, un portique et sa poulie, un seau.
- **Le tombeau :** un socle de pierres taillées à deux degrés sur un tertre d'herbe, la dalle
  blanchie, la pierre de l'entrée, une pierre levée, une petite offrande au pied.

### Les chemins et la cour

Le sol de la carte est une seule image peinte (lot 10a,
`Design/FADY_lot10_paysages/source/paint_ch1_ground.py`) : les chemins et la cour y sont
redessinés, sans nouveau système.
- **La route du village**, où passent les charrettes à zébus : elle part de la cour, longe la
  rizière et sort de la carte par le sud. Deux ornières (le fond sombre, le bord du bas éclairé),
  de l'herbe par touffes au milieu, des traces de sabots, deux flaques dans les ornières, des
  pierres sur ses bords à la sortie de la cour. Son bord est irrégulier, mordu par l'herbe.
- **Les sentiers**, plus étroits et usés au milieu : vers le gué, vers la porte de l'ancien,
  vers l'épicerie (la terre est piétinée devant le comptoir), le long de la maison en briques.
- **Le sentier de la forêt** n'a plus ses deux coudes en V : il s'arrondit, et son bord est rongé
  par les touffes.
- **La cour** est balayée chaque matin : claire, avec des éventails de traces de balai là où
  personne ne marche. Là où l'on passe le plus (de la porte à la cuisine, au puits, à la route),
  la terre est tassée et plus sombre, avec quelques pas. Elle s'avance jusqu'au puits, où la terre
  est mouillée et une flaque reste au pied de la margelle. Les cendres des foyers devant la
  cuisine, les gouttes du toit au pied de l'avant-toit, quelques grattages de poules. Son bord
  est rongé par l'herbe, par touffes.

Les plantes déjà posées ne bougent pas : elles suivent toujours l'ancien tracé, et les nouveaux
chemins retirent seulement les 3 herbes hautes qui poussaient dessus (187 plantes).

## Les fichiers

| Fichier | Rôle |
|---|---|
| `houses/prop_*.png` | Les bâtiments, posés par le milieu de leur bord du bas (l'ombre portée est dans l'image, à droite) |
| `houses/houses.json`, `homes.json`, `buildings.json` | L'empreinte au sol de chaque bâtiment ; pour les maisons où l'on entre, la place de la porte |
| `houses/_apercu_*.png` | Chaque bâtiment × 4 sur la terre de la cour, avec le héros pour l'échelle |
| `interiors/<maison>/room_<maison>.png` | La pièce : le sol, le mur du fond et ce qui s'y appuie |
| `interiors/<maison>/prop_*.png` | Ce qui est posé au milieu de la pièce (le foyer, la table) : le jeu les trie avec les personnages |
| `interiors/interiors.json` | Le contour du sol, les meubles qui arrêtent, la natte du seuil, l'arrivée, la place de l'habitant |
| `interiors/_apercu_*.png` | Chaque pièce × 3, avec le héros et l'habitant |
| `source/paint_village.py` | La maison de famille |
| `source/paint_homes.py` | La case de l'ombiasy, la maison de l'ancien, le sol battu |
| `source/paint_interiors.py` | Les deux intérieurs |
| `source/paint_buildings.py` | L'épicerie, la maison en briques, le grenier, la cuisine, le puits, le tombeau |
| `_apercu_chemins_avant.png`, `_apercu_chemins_carte.png` | La carte entière dans le jeu, avant et après les chemins |
| `_apercu_cour.png` | La cour dans le jeu |

Chaque script se lance ainsi : `python -B paint_xxx.py ../houses ../../../game/characters`
(`../interiors` pour les intérieurs).

Dans le jeu : `game/art/places/props/` (les bâtiments) et `game/world/interiors/` (les pièces).

Les scripts retiennent aussi les carreaux des fenêtres (`Sheet.pane`) : le lot 10b s'en sert
pour les fenêtres éclairées de la nuit (`Design/FADY_lot10_paysages/source/paint_night_windows.py`).
Le dessin des bâtiments n'en change pas d'un pixel.

## Couleurs ajoutées (à valider)

| Nom | Couleur | Rôle |
|---|---|---|
| `TOLE_CLAIR` | #768A9C | La tôle au soleil : le pan gauche du toit, les nervures |
| `TOLE_OMBRE` | #384258 | La tôle à l'ombre : le pan droit, le pan de derrière |

## À faire ensuite

Le village du chapitre 1 est fini pour la priorité 2. La suite du plan : le prologue et les
missions (priorité 3).

## À faire relire

- La maison de famille d'un village de la côte Est : planches peintes, varangue, tôle. Est-ce
  juste pour une famille comme celle de Bebe Soa ?
- La case de l'ombiasy : les cornes de zébu au-dessus de la porte, les ody pendus, le sikidy
  posé sur une natte. Est-ce ainsi qu'on les montre, sans caricature ?
- Le coin des ancêtres au nord-est de la maison de l'ancien : c'est une tradition des Hautes
  Terres ; existe-t-elle sous cette forme sur la côte Est ? Que devrait-on y voir ?
- Le tombeau : un socle de pierres à deux degrés et une pierre levée. Quelle forme ont les
  tombeaux d'une famille de cette région ?
