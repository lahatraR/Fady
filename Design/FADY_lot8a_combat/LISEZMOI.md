# Lot 8a — Le héros, les effets et l'interface du combat

Dessiné en interne par `source/paint_hero_combat.py`, à partir des planches du lot 3 : mêmes
tenues, mêmes proportions, même ombre au sol. On y ajoute le **bâton de bouvier**, tenu dans la
main droite, et on plie le corps image par image (s'avancer, se pencher, se ramasser,
s'agenouiller). Tout est en pixels entiers, sans flou ; la gauche est le miroir exact de la
droite, comme au lot 3.

## Fichiers (`hero/`, un jeu par tenue)

Les quatre tenues : `hero_m_abroad`, `hero_m_local`, `hero_f_abroad`, `hero_f_local`.

| Fichier | Rôle |
|---|---|
| `<tenue>_combat_atlas.png` | Cases de 32 × 32, ancre (16, 29) : tout sauf les coups |
| `<tenue>_attack_atlas.png` | Cases de 64 × 64, ancre (32, 45) : les trois coups (le bâton déborde) ; le héros est exactement à la même place que dans une case de 32 |
| `<tenue>_combat.json` | Les animations, au format du lot 3, plus `atlas`, `cell`, `anchor`, `hurtbox` et, pour les coups, `active_frames` et `hitbox` |
| `_planche_<tenue>.png` | Toutes les images, de face, de profil et de dos, sur de l'herbe (× 2), pour regarder |
| `_demo_<tenue>.gif` | Tout l'enchaînement, dans les quatre directions côte à côte |

Dans le jeu, ces fichiers vont à côté de la planche du lot 3 (`game/characters/<tenue>/`) : la
figure du héros les ajoute à ses animations.

## Les animations

Lignes : down, left, right, up (left = miroir de right). Zones en pixels du dessin, relatives
aux pieds (x, y, largeur, hauteur).

| Nom | Geste | Images | Images/s | Boucle | Case |
|---|---|---|---|---|---|
| combat_idle | En garde, bâton en main, pointe vers le haut | 4 | 6 | oui | 32 |
| combat_run | Courir bâton en main | 6 | 14 | oui | 32 |
| attack_1 | 1er coup : balayage (de la droite vers l'avant) | 4 | 14 | non | 64 |
| attack_2 | 2e coup : revers | 4 | 14 | non | 64 |
| attack_3 | 3e coup : levé au-dessus de la tête, puis abattu devant, le corps ramassé | 6 | 12 | non | 64 |
| dodge | Pas rapide, le corps penché, bâton serré | 5 | 16 | non | 32 |
| guard | Parade : bâton en travers (de face et de dos), debout devant soi (de profil) | 2 | 4 | oui | 32 |
| guard_hit | La parade encaisse : petit recul, le bâton tremble | 3 | 12 | non | 32 |
| hurt | Touché : recul, le bâton échappe un peu à la main | 3 | 12 | non | 32 |
| faint | S'évanouir : à genoux, puis assis ; le bâton tombe à côté (jamais devant le visage) | 6 | 8 | non | 32 |
| get_up | Se relever, ramasser le bâton | 4 | 8 | non | 32 |
| offer | Tendre une offrande à deux mains, en s'inclinant ; bâton porté dans le dos | 6 | 8 | non | 32 |
| kabary | Geste de parole, main levée ; bâton porté dans le dos | 6 | 8 | non | 32 |

- Coups qui frappent (`active_frames`) : attack_1 → image 1 ; attack_2 → image 1 ;
  attack_3 → images 2 et 3.
- Zone frappée (`hitbox`) : down (-14, -10, 28, 20) ; right (6, -22, 24, 22) ;
  left (-30, -22, 24, 22) ; up (-14, -34, 28, 20).
- Zone touchable (`hurtbox`) : debout (-7, -24, 14, 24) ; à genoux (-7, -18, 14, 18).

Dans le jeu, la durée des coups, des esquives et des reculs reste réglée par `CombatRules` :
les cadences ci-dessus sont choisies pour tomber juste (un coup de 0,29 s = 4 images à 14/s),
et l'esquive est jouée à la vitesse qu'il faut pour durer exactement `DODGE_TIME`.

## Choix de dessin

- **Vue de dessus en 3/4** : un bâton tenu à l'horizontale et pointé vers la caméra (ou vers le
  fond) paraît plus court qu'un bâton pointé sur le côté ; les coups en tiennent compte
  (écrasement de 0,55 en hauteur). Les arcs des coups de face restent ainsi lisibles.
- **Le bâton** : bois poli (`terre_ombre` du lot 10), bout et talon plus sombres (`bois`),
  contour d'encre. Aucune couleur ajoutée.
- **Le bâton hors du combat** : loin de tout adversaire, le héros marche les mains libres ; il
  sort son bâton (en garde, course bâton en main) quand un adversaire est à moins de 240 px, et
  le garde 2,5 s après son dernier geste de combat. Le village reste paisible.
- La traînée des coups est dessinée elle aussi (voir les effets) : elle suit le bout du bâton
  image par image. Comme les coups, elle existe en quatre directions ; la zone frappée, elle,
  suit toujours la direction visée à la souris, au degré près. Un personnage sans planche de
  combat garde le croissant dessiné par le jeu.

## À faire relire

- Le bâton de bouvier comme arme du héros (déjà dans la liste de la conception, section 9).
- Le geste du kabary (main levée) et celui de l'offrande (à deux mains, en s'inclinant).

## Les effets (`effects/`)

Dessinés par `source/paint_effects.py` (boîte à outils : `source/fx_kit.py`). Chaque effet est
une planche (les images côte à côte) ; `effects.json` donne pour chacun la case, l'ancre, le
nombre d'images, la cadence et la boucle. Les images sont à la taille du dessin : le jeu les
affiche × 2, comme les personnages. Les effets qui s'effacent le font en tramage (un pixel sur
deux, puis un sur quatre), jamais en flou : un voile transparent paraîtrait verdâtre sur l'herbe.

| Effet | Ce qu'on voit | Case | Ancre | Images | Images/s | Boucle |
|---|---|---|---|---|---|---|
| `hit_spark` | Un coup qui porte : une étoile crème (quatre branches, quatre petites ocre), puis la poussière | 24 × 24 | (12, 12) | 4 | 20 | non |
| `guard_spark` | Une parade : un trait blanc bordé d'ocre, un éventail d'étincelles vers le haut | 24 × 24 | (12, 12) | 4 | 20 | non |
| `dust_step` | La poussière d'une esquive, d'un sabot, d'une charge : trois bouffées qui s'écartent | 24 × 16 | (12, 13) | 5 | 14 | non |
| `hasina_rise` | Le hasina : un anneau de lumière au sol, des grains ocre qui montent autour du héros | 32 × 48 | (16, 44) | 6 | 10 | oui |
| `kabary_wave` | Les ondes de la parole : des anneaux crème qui s'élargissent et passent à l'ocre | 48 × 32 | (24, 16) | 6 | 10 | non |
| `offering_glow` | L'offrande acceptée : une lueur douce, deux filets de fumée, une petite étoile | 32 × 32 | (16, 26) | 6 | 8 | non |
| `appease` | Un esprit apaisé : une brume qui se dissipe, puis trois papillons de nuit qui s'envolent | 48 × 48 | (24, 40) | 8 | 8 | non |
| `fady_broken` | Un fady brisé : un éclair blanc et rouge fady, un cercle rouge au sol qui s'élargit et se brise | 48 × 48 | (24, 40) | 6 | 12 | non |
| `tody_shadow` | La colère du monde : des ombres qui rampent, des doigts d'ombre qui s'allongent ; se répète en X sans couture | 64 × 16 | (0, 16) | 6 | 6 | oui |
| `sikidy_reveal` | Le sikidy révèle : huit graines qui s'alignent en une figure (quatre rangs), puis brillent | 32 × 24 | (16, 22) | 8 | 10 | non |
| `faint_stars` | Sonné : trois petites étoiles qui tournent (une tombe derrière la tête) | 24 × 12 | (12, 6) | 4 | 8 | oui |
| `swing_trail` | La traînée du bâton : une ligne par coup et par direction (12 lignes) | 64 × 64 | (32, 45) | 4 / 4 / 6 | 14 / 14 / 12 | non |

- `swing_trail` est calculée à partir des gestes du héros (`paint_hero_combat.py`) : mêmes cases
  et même ancre que `<tenue>_attack_atlas.png`, mêmes cadences ; on la pose sur le héros et elle
  tombe juste, image par image (voir `_apercu_coups_et_trainees.png`). Le bord extérieur est
  blanc, puis une bande crème pleine, puis un tramage crème vers la main ; le morceau du geste
  précédent reste une image, tramé. De dos, le jeu la passe derrière le héros.
- Aperçus : `_planche_effets.png` (chaque effet sur l'herbe, la latérite et la nuit),
  `_demo_effets.gif`, `_demo_swing_trail.gif`.

Dans le jeu (`game/art/effects/`) : `Effect.spawn(monde, position, &"hit_spark")`. Les éclats
du combat (`Impact`), les étoiles d'un étourdi (`DazedStars`), la traînée du bâton
(`SwingTrail`), l'éclair d'un fady brisé, la lueur d'une offrande (au tombeau, à l'angatra),
l'esprit apaisé, la lumière du hasina gagné et les ombres du tody (au bord de l'écran, à partir du
« Regard des ancêtres ») utilisent ces planches.

## L'interface du combat (`ui/`)

Dessinée par `source/paint_combat_ui.py`. Comme au lot 7 : dessinée à la taille du dessin (une
icône fait 12 × 12), livrée **× 2** au plus proche (24 × 24). Les icônes sont écrites en
caractères dans le script (une lettre = une couleur) : on lit le dessin dans le code et on le
corrige pixel par pixel. `ui.json` donne la taille de chaque image et les marges des 9-slice
(en pixels de l'image livrée : gauche, haut, droite, bas).

| Fichier | Rôle | Taille | 9-slice |
|---|---|---|---|
| `breath_full.png`, `breath_empty.png` | Le souffle : une perle bleu rivière marquée du vent ; éteinte, indigo de nuit | 24 × 24 | — |
| `breath_break.png` | La perle qui se brise : fêlure, deux moitiés qui s'écartent, qui s'éteignent, perle vide (4 images de 24, 10/s) | 96 × 24 | — |
| `bar_frame.png` | Le cadre de bois sculpté des jauges fines (bois clair en haut, clous d'ocre aux bouts, fenêtre vide) | 48 × 16 | 8, 6, 8, 4 |
| `bar_back.png` | Le creux de la jauge (encre tramée de nuit) | 48 × 16 | 8, 6, 8, 4 |
| `hasina_fill.png` | Le remplissage du hasina (ocre, liseré or pâle) | 48 × 16 | 8, 6, 8, 4 |
| `tody_fill.png`, `tody_fill_wrath.png` | Le remplissage du tody : latérite ; à la colère, rouge fady | 48 × 16 | 8, 6, 8, 4 |
| `boss_bar_frame.png`, `boss_bar_back.png`, `boss_bar_fill.png` | La barre d'un boss (plus haute ; remplissage terre rouge) | 64 × 20 | 10, 6, 10, 6 |
| `boss_plate.png` | La plaque du nom : bois sombre, frise sculptée, quatre clous d'ocre | 48 × 24 | 10, 8, 10, 8 |
| `fady_<picto>.png`, `fady_<picto>_broken.png` | Les pictos des fady, normaux et brisés (rouge fady, fêlure blanche) | 24 × 24 | — |
| `key_frame.png` | Une touche de clavier (dessus crème, flanc gris) | 20 × 22 | 6, 4, 6, 8 |
| `mouse_left.png`, `mouse_right.png` | La souris, bouton gauche ou droit en ocre | 24 × 24 | — |
| `item_<objet>.png` | Les objets (voir plus bas) | 24 × 24 | — |
| `foe_spirit.png`, `foe_creature.png`, `foe_human.png` | Les sortes d'adversaires, pour le carnet : une flamme de lumière sans visage, une empreinte de patte, une tête et des épaules | 24 × 24 | — |

- **Pictos des fady** : les 9 demandés (`shoe` être chaussé, `tomb` frapper vers un tombeau,
  `note` siffler, `moon` la nuit, `pointing` montrer du doigt, `zebu`, `boar`, `sacred_tree`
  l'arbre sacré avec son tissu blanc noué, `water`), plus 6 **ajoutés** pour les fady du
  catalogue qui n'en avaient pas : `dig` (bêcher : l'angady), `left_hand` (donner de la main
  gauche), `lemur` (le lémurien), `word` (nommer les esprits : une parole), `turn_back` (se
  retourner en quittant un lieu sacré), `elder` (interrompre un aîné). Chaque fady du catalogue
  a maintenant un champ `picto`.
- **Objets** : les offrandes demandées (miel, riz dans une feuille, pièces, eau) sont déjà
  dessinées au lot 8b (`game/art/offerings/`). Ajoutés ici : `meal` (un bol de riz et des
  brèdes), `herbs` (une botte de plantes qui soignent), trois bâtons (`staff_plain`,
  `staff_carved` à bagues d'ocre, `staff_hardwood` sombre au pommeau rond), trois lamba
  (`lamba_white` de coton, `lamba_striped` ocre et crème, `lamba_indigo` bordé de crème),
  `sandals` (sandales de cuir), `barefoot` (pieds nus).
- Aperçu : `_planche_interface.png`.

Dans le jeu (`game/ui/fady/combat/`) :
- la barre d'état a deux lignes : en haut les **5 perles de souffle** (une perle perdue se
  brise ; au dernier souffle, la dernière perle bat doucement), la **jauge du hasina** (pleine à
  10, le nombre à côté) et la **jauge du tody** (pleine au dernier palier, rouge fady à la
  colère) ; en bas les graines, le jour, les chaussures, l'objet porté. Les jauges glissent
  doucement vers leur nouvelle valeur ;
- sous la barre, les **fady connus** du chapitre (ceux du carnet) en pictos, leur texte au
  survol ; un fady brisé reste rouge et fêlé jusqu'à l'aube suivante ;
- la **barre du boss** (le lalomena, le songomby) en bas de l'écran, avec son nom sur la
  plaque : elle suit chaque coup, et s'efface quand le combat finit pour lui ;
- les **invites** « E : … » montrent une touche dessinée devant l'action.

## Couleurs ajoutées

| Nom | Couleur | Pourquoi |
|---|---|---|
| `or_pale` | #F8D080 (248, 208, 128) | L'ocre éclairé : le cœur d'une lueur (hasina, offrande, sikidy), le liseré de la jauge du hasina |
| `fady_sombre` | #801C2C (128, 28, 44) | L'ombre du rouge fady : le contour de l'éclair d'un fady brisé, le sombre d'un picto brisé, le bas de la jauge du tody |

## Ce qui attend son jeu

Dessiné, prêt, mais pas encore utilisé par le jeu (rien ne le déclenche aujourd'hui) :
- `kabary_wave` et `sikidy_reveal` : il n'y a pas encore de kabary en combat, ni de sikidy qui
  révèle la faiblesse d'un adversaire (lot 9 ou plus tard) ;
- les icônes souris (les touches du bas de l'écran restent du texte), les icônes d'objets
  (soins, équipement : pas encore dans le jeu) et des sortes d'adversaires (le carnet n'a pas
  encore de page pour eux) ;
- les pictos `zebu`, `boar`, `sacred_tree`, `tomb`, `moon` : aucun fady du catalogue actuel ne
  les utilise.

## À faire relire

- Le bâton de bouvier comme arme du héros (déjà dans la liste de la conception, section 9).
- Le geste du kabary (main levée) et celui de l'offrande (à deux mains, en s'inclinant).
- Le tissu blanc noué autour du tronc de l'arbre sacré (picto `sacred_tree`).
- L'angady (la bêche à long manche) pour le fady du jour sacré.
- Les trois lamba : on a évité le rouge (le lamba mena est lié aux funérailles).
- La figure du sikidy de `sikidy_reveal` est simplifiée (une seule figure de quatre rangs, pas
  une vraie lecture).
- Les esprits figurés par une petite flamme de lumière sans visage (`foe_spirit`), jamais par
  un fantôme ou un démon.
