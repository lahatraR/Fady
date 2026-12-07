# Lot 9 — L'intrigue et les quêtes

Dessiné en interne, par les scripts de `source/`, avec les outils des lots précédents. Le plan
du lot, étape par étape, est dans `docs/plan_lot9.md` ; le brief d'origine dans
`docs/prompt_lot9_intrigue.md`.

## Étape 1 : les objets portés au-dessus de la tête

Le héros ne porte qu'un objet à la fois : une offrande (lot 8b) ou le miel de la ruche.
Jusqu'ici, on ne le voyait que dans le bandeau du bas. Il le tient maintenant au-dessus de sa
tête.

**Les dessins** : chaque objet redessiné en **12 × 12** (affiché ×2, comme les personnages),
avec un contour d'encre, dans les couleurs des icônes du lot 8b. Lumière en haut à gauche.

| Objet | Dessin |
|---|---|
| `honey` | Le pot de terre fermé d'un tissu (comme dans le bandeau) |
| `banana` | Un régime de bananes |
| `rice_leaf` | Du riz dans une feuille de bananier pliée |
| `sugarcane` | Trois cannes à sucre et leurs nœuds |
| `sweets` | Trois bonbons dans leur papier (rouge, jaune, bleu) |
| `water` | Une calebasse d'eau bouchée |
| `white_cloth` | Un tissu blanc plié |
| `coins` | Une pile de pièces |
| `betsabetsa` | Une calebasse coupée, avec une paille |
| `toaka_gasy` | Une bouteille bouchée de bois |

**Dans le jeu** (`world/life/carried_sprite.gd`) :
- l'objet est posé sur le héros et **suit le haut de sa tête, image par image** : il monte et
  descend avec le pas, se baisse quand le héros se baisse. Le haut de la tête se lit dans
  l'image affichée, une seule fois par image ;
- il rattrape la tête d'un pixel par image du jeu : un bâton levé au-dessus de la tête le fait
  monter en douceur, sans saut ;
- 2 pixels séparent le bas de l'objet du haut de la tête ;
- la bulle des pensées du héros monte d'autant quand il porte quelque chose ;
- le bandeau du bas ne change pas.

## Étape 2 : Nenitoa Lalao au village

Nenitoa Lalao arrive de Tana pour vendre au marché. Le taxi-brousse l'a laissée au bord de la
route, au sud du village, avec un panier trop lourd.

**Les dessins** :
- **sa tenue de marché** (`aunt_lalao_village`) : sa blouse jaune de Tana, un pagne (lambahoany)
  magenta et jaune, des sandales. Son téléphone et son sac de ville restent à Tana. Décrite
  comme les personnages du lot 1, animée par le moteur du lot 3 : les douze mêmes animations
  dans les quatre directions (immobile, marcher, s'asseoir sur une natte...). Ses portraits
  restent ceux du lot 1 ;
- **son panier**, une sobika tressée pleine de bananes et de brèdes : porté au-dessus de la
  tête (12 × 12, comme à l'étape 1), posé au bord de la route (avec son ombre) et en icône pour
  le bandeau du bas (24 × 24, comme les icônes du lot 8b) ;
- **son étal** : la natte du village (lot 10) avec ce qu'elle vend : la sobika de brèdes, des
  bananes, des mangues, des savons, des tomates, et les mofo gasy promis dans le prologue.

**Dans le jeu** (`world/life/lalao_market.gd`, quête « Le panier de Nenitoa Lalao ») :
- elle attend au bord de la route, son panier à ses pieds ; sa natte est vide, près de la place
  (à l'est, sur le chemin de la rivière, hors du feuillage du manguier) ;
- on lui parle : elle demande qu'on porte son panier. Le héros le prend (il le tient au-dessus
  de sa tête) et elle le suit ;
- s'il part trop loin (dans la forêt, une maison), elle l'attend ; s'il prend autre chose, le
  panier retourne à ses pieds et elle s'arrête ;
- il pose le panier sur la natte : l'étal s'installe, elle va s'asseoir derrière ;
- à son étal, elle le remercie (des mofo gasy) et raconte ce qu'on dit au marché de Tana :
  un homme qui achète des terres dans l'Est, poli, bien habillé, des chaussures qui brillent.
  C'est le premier signe de l'acheteur (étape 5). 2 000 Ar ;
- tout se déduit de la quête, qui est sauvegardée : une partie reprise la retrouve au bord de
  la route ou à son étal.

## Fichiers

| Fichier | Contenu |
|---|---|
| `carried/carried_<objet>.png` | Les objets portés, 12 × 12 |
| `characters/aunt_lalao_village/` | Nenitoa Lalao au marché : l'atlas (8 colonnes de 32 px) et ses animations (format du lot 3) |
| `market/carried_lalao_basket.png` | Son panier porté au-dessus de la tête, 12 × 12 |
| `market/prop_lalao_basket.png` | Son panier posé, avec son ombre |
| `market/prop_lalao_stall.png` | Son étal sur la natte |
| `market/icon_lalao_basket.png` | Son panier dans le bandeau du bas, 24 × 24 |
| `_apercu_objets_portes.png` | Les objets, seuls puis au-dessus du héros |
| `_apercu_aunt_lalao_village.png` | L'atlas de Nenitoa Lalao, agrandi |
| `_apercu_marche.png` | Le panier (porté, posé, icône) et l'étal |
| `source/paint_carried.py` | Le script des objets portés |
| `source/paint_people.py` | Le script des personnages (lot 1 + moteur du lot 3) |
| `source/paint_market.py` | Le script du panier et de l'étal |

Dans le jeu :
- `carried_*.png` va dans `game/art/offerings/`, à côté des offrandes du lot 8b ;
- `characters/aunt_lalao_village/` va dans `game/characters/` ;
- `prop_lalao_*.png` va dans `game/art/places/props/`, `icon_lalao_basket.png` dans `game/art/icons/`.

## Régénérer

```
cd Design/FADY_lot9_intrigue/source
python -B paint_carried.py ../carried --preview ..
python -B paint_people.py ../characters --preview ..
python -B paint_market.py ../market --preview ..
```

`paint_market.py` lit la natte du village dans `game/art/places/props/prop_mat.png`.

Aucune couleur ajoutée à la palette.
