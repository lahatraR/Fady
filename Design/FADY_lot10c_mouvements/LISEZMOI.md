# Lot 10c — Les mouvements du héros

Dessiné en interne, par le script de `source/`. Il fait partie du plan d'amélioration
(`docs/plan_amelioration.md`, priorité 5) : un héros qui part, marche, s'arrête, respire et
regarde autour de lui, au lieu d'une marche en 4 images qui glisse.

Les quatre tenues du héros sont faites : `hero_m_abroad`, `hero_m_local`, `hero_f_abroad`,
`hero_f_local`. Le format est celui du lot 3 : cases de 32 × 32, ancre (16, 29), lignes
`down`, `left`, `right`, `up`. La gauche est le miroir exact de la droite.

## Les animations

| Nom | Ce qu'il fait | Images | Cadence | Boucle | `stride_px` |
|---|---|---|---|---|---|
| `walk` | Marcher : le pied se pose, le poids descend, la jambe passe, le corps remonte ; pour chaque pied | 8 | 12 | oui | 16 (8 en lamba) |
| `run` | Courir, avec les temps en l'air et le corps penché | 8 | 14 | oui | 48 (32 en lamba) |
| `idle` | Immobile : il respire, les vêtements suivent | 6 | 3 | oui | — |
| `idle_look` | Il regarde autour de lui (de temps en temps) | 12 | 6 | non | — |
| `start` | Partir : le poids qui part | 2 | 14 | non | — |
| `stop` | S'arrêter : le poids qui se pose | 2 | 10 | non | — |

**`stride_px`** est la distance parcourue au sol (en pixels natifs) pendant un cycle complet,
pieds bien posés. Le jeu en tire la vitesse « naturelle » de l'animation :
`stride_px × 2 (agrandissement) ÷ durée du cycle`. La marche va ainsi à 48 px/s dans le jeu
(24 px/s en lamba, où le pas est plus court), la course à 168 px/s (112 en lamba).

**Le regard** change selon la direction :
- de face, ses yeux vont à gauche puis à droite, la tête suit d'un pixel, il cligne ;
- de profil, il lève les yeux, tourne la tête vers nous, cligne, baisse les yeux ;
- de dos, il tourne la tête d'un côté puis de l'autre (on voit sa joue).

**Ce qui suit le corps** : les tresses, le sac à dos et le bas du lamba sont dessinés à la
position du corps de l'image d'avant (une image de retard). Le pagne et la jupe longue
bougent d'une pièce, avec un petit balancement ; sous la jupe, on ne voit que les pieds.

**Les contrôles faits par le script** : aucun saut de plus de 2 px du haut de la silhouette
d'une image à l'autre (boucles comprises), et la gauche égale le miroir de la droite.

## La vitesse et les pieds qui glissent

Le héros avance à **175 px/s**. Une marche dont les pieds ne glissent pas va à 48 px/s : pour
la caler sur 175 px/s, il faudrait la jouer près de 4 fois plus vite (environ 44 images par
seconde), ce qui ressemble à une course saccadée.

**Le choix fait** (confirmé le 7 décembre 2026) **:** la marche reste l'allure du héros. Sa
cadence suit sa vitesse, mais sans dépasser **1,2 fois** la cadence dessinée (`WALK_MAX_SCALE`
dans `player.gd`) : les pieds glissent un peu, le pas reste calme. Les aperçus `_apercu_<tenue>_pas.gif` montrent les deux
(la marche calée, et la marche à la vitesse du jeu).

**L'autre choix, écarté :** jouer la course (`run`) quand il se déplace. À 175 px/s elle va
presque à sa vitesse naturelle (168 px/s) : les pieds ne glissent plus, mais il trottine en
permanence. Ce serait un petit changement dans `player.gd` (`_walk_on`, `_walk_scale`).

## Dans le jeu

- `game/characters/hero_*/hero_*_moves.json` et `hero_*_moves_atlas.png` : une planche de plus
  par tenue. `Figure` (`world/life/figure.gd`) la fusionne aux animations du lot 3, puis celle
  du combat (lot 8a) par-dessus : `walk`, `run` et `idle` du lot 10c remplacent ceux du lot 3,
  le reste du lot 3 ne change pas.
- `Figure.natural_speed(action)` donne la vitesse naturelle d'une animation à partir de
  `stride_px`. `Figure.turn()` garde l'image en cours quand il change de direction : le pas ne
  repart pas de zéro.
- Le héros (`actors/player/player.gd`) passe par ces états : immobile → **départ** (2 images)
  → **marche** → **arrêt** (2 images) → **respiration** ; après 6 à 12 secondes sans bouger,
  il **regarde autour de lui**, puis respire de nouveau. Il ne regarde pas ailleurs quand il
  est figé (dialogue, scène). Les bruits de pas tombent quand un pied se pose (images 0 et 4).

## Fichiers

| Fichier | Contenu |
|---|---|
| `characters/<tenue>/<tenue>_moves_atlas.png` | Les 6 animations : 12 colonnes de 32 px, une ligne par animation et par direction (24 lignes) |
| `characters/<tenue>/<tenue>_moves.json` | Comme le JSON du lot 3 (images, cadence, boucle, lignes, mains), avec `"atlas": "moves"` et `stride_px` pour `walk` et `run` |
| `_apercu_<tenue>.png` | Toutes les animations, dans les 4 directions, agrandies |
| `_apercu_<tenue>_pas.gif` | La marche de profil et de face, la course (calées sur le sol), et la marche à la vitesse du jeu |
| `source/paint_hero_moves.py` | Le script qui dessine tout |

## Régénérer

```
cd Design/FADY_lot10c_mouvements/source
python -B paint_hero_moves.py ../characters --preview ..
```

Le script lit les personnages du lot 1 et le moteur d'animation du lot 3 (il les trouve par
leurs dossiers dans `Design/`). Dans le jeu, le dossier de chaque tenue va dans
`game/characters/<tenue>/`, à côté des planches du lot 3 et du lot 8a.

Aucune couleur ajoutée à la palette.

## Ce qui a été ajouté au moteur du lot 3

`Design/FADY_lot3_animations/source/anim.py` a reçu, sans rien changer à ses dessins (les 17
personnages du lot 3 ressortent identiques, pixel pour pixel) :
- **une jambe par pied** : `legs=('feet', A, B[, balancement])`, chaque pied avec son
  décalage et sa hauteur (le genou se plie, la semelle du pied loin s'allonge de profil) ;
- **ce qui suit le corps** : `Pose.follow`, le décalage des tresses, du sac et du bas du lamba ;
- **le regard** : `Pose.look` (les yeux bougent) et `Pose.head_view` (la tête prise dans une
  autre direction).

## Limites, à revoir

- Les poses sont construites à partir des sprites du lot 1, comme au lot 3 : c'est plus souple
  qu'avant, mais un animateur pourra encore reprendre les contacts et le poids.
- En lamba (`hero_f_local`), le pas est court (8 px par cycle) : la marche y glisse davantage.
- La course (`run`) est livrée mais le héros ne la joue pas hors combat : on a gardé la marche
  (voir plus haut).
