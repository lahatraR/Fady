# Lot 8a — Le héros en combat (première partie : les planches du héros)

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
- La traînée des coups (le croissant crème) reste dessinée par le jeu : elle suit la direction
  visée à la souris, au degré près.

## À faire relire

- Le bâton de bouvier comme arme du héros (déjà dans la liste de la conception, section 9).
- Le geste du kabary (main levée) et celui de l'offrande (à deux mains, en s'inclinant).

## Pas encore fait (suite du lot 8a)

- Les effets en images (impact, parade, poussière, hasina, kabary, offrande acceptée, esprit
  apaisé, fady brisé, ombres du tody, graines du sikidy, étoiles) : aujourd'hui, les effets du
  combat sont dessinés par le code (`world/effects/`), ce qui suffit pour jouer.
- L'interface du combat (souffles, jauges en bois sculpté, barre de boss, pictos des fady
  actifs, icônes des objets).
