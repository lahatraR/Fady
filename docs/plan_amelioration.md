# FADY — Plan d'amélioration (monde cohérent, gameplay précis, décors travaillés)

Écrit le 7 décembre 2026, après une lecture complète du code et des captures du jeu. Le but :
garder tout ce qui fonctionne, et corriger ce qui fait « jeu pas fini » : les collisions, le
choix de l'interaction, les décors trop géométriques, les missions.

## 1. Comment le jeu est construit (ce qu'il faut connaître avant de toucher)

| Système | Où | Comment il marche aujourd'hui |
|---|---|---|
| Déplacement du héros | `actors/player/player.gd` | Un `CharacterBody2D`, des pieds de 16 × 10 px. Il accélère en 0,09 s, freine en 0,12 s, et glisse le long des obstacles (`move_and_slide`). Les scènes le mènent sans collision (`walk_to`). |
| Collisions du décor | `world/decor.gd` | Chaque décor est un `StaticBody2D` avec un seul rectangle à sa base, « l'empreinte au sol ». Les grands arbres deviennent transparents quand le héros passe derrière. |
| Habitants, animaux | `world/life/villager.gd`, `animal.gd`, `wanderer.gd` | Une zone (`Area2D`) qui voit le héros arriver, un corps animé (`Figure`), et une promenade au hasard autour de leur place. Aucun corps physique. |
| Interactions (touche E) | `world/interactable.gd` | Une zone ronde (56 à 70 px) qui montre son message quand le héros y entre, et se signale au héros. |
| Rendu et profondeur | `World` trié par Y, `PixelArt` | Tout est posé par les pieds et trié par profondeur ; les textes passent devant (z 10), les effets aussi (z 20). |
| Missions | `systems/quest/`, `world/life/family_talk.gd`, `world/prologue/` | Le prologue est une suite de tableaux (l'appel, l'avion, Ivato, Tana, la gare, la route, l'arrivée, la veillée...). Au village, parler à un parent fait avancer le journal des quêtes. |

## 2. Les problèmes réels, et leur cause

1. **On ne parle pas au bon personnage.** Le héros ne retient qu'**un seul** objet à portée :
   le **dernier** dans lequel il est entré. Quand deux parents sont proches, E parle à celui-là,
   même s'il est derrière le héros. Pire : en sortant de la zone de l'un, le héros « oublie »
   aussi l'autre, toujours à portée. Il faut ressortir et revenir.
2. **Les messages se chevauchent.** Chaque zone affiche son « E : Parler » dès que le héros y
   entre : deux parents proches, deux messages l'un sur l'autre. Chaque habitant affiche aussi son
   nom à 70 px : dans la cour, quatre noms se superposent.
3. **On traverse les maisons.** L'empreinte au sol de la maison familiale fait 20 px de profondeur
   pour un dessin de 146 px de haut. Le héros entre dans la maison par les côtés et s'y promène,
   caché ou par-dessus selon l'endroit. Même chose pour l'épicerie, la maison en briques et le
   grenier.
4. **On traverse les habitants et les animaux, et eux traversent tout.** Ils n'ont pas de corps
   physique. Leur promenade va tout droit vers un point au hasard : à travers le puits, la
   cuisine, les arbres, les murs.
5. **Les décors sont des formes géométriques.** Les dessins du lot 5 montrent les maisons **de
   face seulement** : un rectangle de mur et une bande de toit. Il n'y a ni profondeur, ni pente
   de toit visible, ni ombre portée. Les chemins sont des traits de couleur, et la cour une tache
   beige aux bords lisses.
6. **Le prologue et les missions** fonctionnent, mais les indications manquent souvent (où
   aller, qui voir), et certaines transitions s'enchaînent sans laisser le temps de regarder. À
   vérifier tableau par tableau, en jouant.

## 3. Ce qui marche, et qu'il ne faut pas casser

Le combat (lots 8a et 8b), le moteur des fady et du tody, le carnet, le sikidy, le jugement,
le journal des quêtes, la sauvegarde du chapitre, le jour et la nuit, la carte peinte du lot 10a,
les lumières de la nuit, la fluidité de l'étape 7, et toute l'histoire du prologue. 1151
vérifications automatiques les gardent ; chaque étape ci-dessous les relance toutes.

## 4. Le plan, par priorité

### Priorité 1 : un monde solide et des interactions précises (du code, sans nouveaux dessins)

1. **Une seule interaction à la fois, la bonne.** Le héros garde la liste de tout ce qui est à
   portée et choisit : le plus proche, **en tenant compte de là où il regarde** (ce qui est devant
   lui passe avant ce qui est derrière). Le choix ne saute pas d'un personnage à l'autre pour un
   pixel. **Un seul message « E »** à l'écran : celui de l'objet choisi.
2. **Un seul nom d'habitant** : celui à qui l'on va parler, ou le plus proche.
3. **Des habitants et des animaux solides** : une petite empreinte à leurs pieds. Le héros ne
   passe plus à travers eux. Les scènes du prologue, qui mènent le héros sans collision, ne
   peuvent pas être bloquées.
4. **Des promenades qui respectent le monde** : un habitant ne choisit un point que si le chemin
   jusqu'à lui est libre (maisons, puits, arbres, autres habitants), et s'arrête s'il est gêné.
5. **Des bâtiments à leur vraie taille au sol** : chaque maison bloque tout son plan au sol, pas
   seulement le bas du mur. Quand le héros passe derrière, la maison devient transparente, comme
   les grands arbres, pour qu'on ne le perde jamais de vue.
6. **Pas de blocage aux angles** : au coin d'un obstacle, le héros est guidé de quelques pixels
   pour le contourner, au lieu de buter dessus.

### Priorité 2 : un village dessiné comme un vrai village

Redessiner, en vue de trois quarts et en pixel art :
- la maison familiale, l'épicerie, la maison en briques, le grenier, la cuisine dehors, le puits
  et le tombeau ;
- des toits avec leur pente et leur profondeur, des portes, des fenêtres et des volets, une
  varangue, un soubassement, et des ombres portées ;
- l'empreinte au sol de chaque bâtiment, dessinée en même temps que lui ;
- de vrais chemins de terre : bords irréguliers, ornières, herbe au milieu, quelques pierres
  près du village ;
- la cour en terre battue, avec des traces de pas et de balai.

### Priorité 3 : le prologue et les missions

Rejouer chaque tableau avec des captures, puis améliorer :
- les transitions (le temps de regarder avant de couper) ;
- les déclencheurs (des zones, pas des points exacts) ;
- les indications : l'objectif à l'écran et un repère discret vers la personne à voir ;
- la présentation des dialogues ;
- les gestes des personnages pendant les scènes.

### Priorité 4 : la lumière et la vie (suite du lot 10b)

Les heures du jour par tables de couleurs, les fenêtres éclairées, les oiseaux et leur ombre,
le linge qui sèche, les herbes qui s'écartent, les ronds dans l'eau.

### Priorité 5 : des mouvements plus doux (lot 10c)

La marche du héros en 8 images, la respiration au repos, le regard autour de lui, le départ et
l'arrêt.

## 5. Comment chaque étape est vérifiée

- Toutes les vérifications automatiques, relancées à chaque étape.
- De nouvelles vérifications pour les collisions :
  - pour chaque bâtiment, le héros ne peut pas entrer dans son plan au sol ;
  - les habitants ne traversent ni les murs ni le héros.
- De nouvelles vérifications pour les interactions : deux parents côte à côte, E parle à celui
  qu'on regarde, et un seul message s'affiche.
- Des captures en jeu, regardées de près, avant d'installer quoi que ce soit dans le vrai projet.

## 6. Ce qui est fait

*(mis à jour à chaque étape)*

### 7 décembre 2026 : la priorité 1, et la maison de famille

**Le choix de l'interaction**
- Le héros garde tout ce qui est à sa portée et choisit lui-même (`Player._choose_interactable`) :
  le plus proche, ce qui est devant lui passant avant ce qui est derrière. Le choix garde
  12 px d'avance, pour ne pas sauter d'une personne à l'autre.
- **Un seul message « E »** à l'écran, celui du choix.
- **Un seul nom d'habitant**, celui à qui E parlera (sinon le plus proche).
- Sortir de la portée de l'un ne fait plus oublier l'autre.

**Un monde solide**
- **Les habitants et les animaux ont des pieds solides.** Ils sont sur un calque à eux
  (« habitants », calque 2), que le héros heurte et que les zones de détection ignorent.
- **Leurs promenades** ne choisissent qu'un chemin libre, et s'arrêtent si quelque chose se met
  en travers. Ils ne traversent plus le puits, les maisons, les arbres ni le héros.
- **L'ombiasy, l'ancien et le cousin** ont aussi des pieds.
- **Les bâtiments bloquent tout leur plan au sol**, pas seulement le bas du mur.
- **Le tombeau, la pierre des esprits, la ruche et l'orée du bois sacré sont solides**, et on
  agit sur eux depuis n'importe quel côté : leur portée fait le tour de leur empreinte.

**Le rendu et le déplacement**
- **La transparence est précise** : un grand arbre ou une maison ne s'efface que si un point du
  corps du héros est vraiment caché par ses pixels.
- **Aux angles**, le héros glisse de quelques pixels pour contourner, au lieu de buter.

**Le dessin**
- La maison de famille est redessinée en volume (lot 10d, voir
  `Design/FADY_lot10d_village/LISEZMOI.md`).

**Les vérifications**
- Un nouveau test : deux parents côte à côte, la maison par les quatre côtés et par l'angle,
  Bebe Soa de face et de biais, le zébu, une promenade vers le puits, le tombeau de côté.

### 7 décembre 2026 (suite) : les maisons où l'on entre, et le village en volume

**Des maisons où l'on entre, comme dans Pokémon**
- **L'ombiasy et l'ancien vivent chez eux.** On entre en marchant dans leur porte (il faut être
  sur le seuil et pousser vers la porte : passer devant ne fait pas entrer). L'écran s'assombrit,
  on arrive dans la pièce, et on parle à l'habitant là où il vit.
- On ressort par la natte du seuil, en poussant vers le bas : on se retrouve devant la porte,
  tourné vers la cour.
- **Un seul système de déplacement.** Les intérieurs et les lieux de combat ont une base
  commune (`Place`) ; `SiteTravel` emmène le héros dans l'un ou l'autre, avec le même fondu, les
  mêmes limites de caméra et le même retour. Aucun combat ne se lance dans une maison.
- Les pièces sont décrites par un fichier (`world/interiors/interiors.json`) : le contour du sol,
  les meubles qui arrêtent, le seuil, l'arrivée, la place de l'habitant.
- La nuit, la porte de l'ombiasy rougeoie comme un feu, celle de l'ancien est éclairée.

**L'ombiasy vit à l'écart**
- Sa case est de l'autre côté de la rivière, passé le pont, à l'orée de la forêt, avec son sol
  battu et un sentier qui rejoint le chemin du bois sacré. Les textes et les quêtes le disent.
- L'ancien vit au sud-ouest du village, près des zébus.

**Le village en volume (fin de la priorité 2 pour les bâtiments)**
- L'épicerie, la maison en briques, le grenier, la cuisine dehors, le puits et le tombeau sont
  redessinés en volume, tous avec un toit de tôle, et leur empreinte au sol est donnée avec le
  dessin (lot 10d).
- Douze plantes qui poussaient devant les deux nouvelles portes sont retirées.

**Les vérifications**
- Un nouveau test (`test_homes`) : passer devant une porte n'y fait pas entrer, ni rester sur le
  seuil sans pousser ; entrer, parler à l'ancien, buter contre les murs et les meubles, ressortir
  devant la porte ; ouvrir le sikidy chez l'ombiasy ; un héros figé n'entre pas.

### 7 décembre 2026 (fin) : les chemins et la cour (fin de la priorité 2)

- **Un vrai réseau de chemins** : la route du village (ornières, herbe au milieu, flaques,
  pierres à la sortie de la cour) sort de la carte par le sud ; des sentiers mènent au gué, à la
  porte de l'ancien, à l'épicerie et devant la maison en briques. Les bords sont irréguliers,
  mordus par l'herbe.
- **Le sentier de la forêt** s'arrondit (plus de coudes en V).
- **La cour en terre battue** : traces de balai, terre tassée et pas là où l'on passe, cendres
  devant la cuisine, terre mouillée et flaque au puits, gouttes du toit, bord rongé par l'herbe.
- Tout est peint dans le sol de la carte (`paint_ch1_ground.py`), sans nouveau système ; la
  végétation garde sa place (3 herbes hautes retirées des chemins).
- **Les vérifications** (`test_art`) : la route sort par le sud, un sentier arrive à la porte de
  l'ancien, la terre est usée devant l'épicerie, la cour atteint le puits, le sentier du gué
  arrive à la rivière, aucune plante ne pousse sur un chemin.

**La priorité 2 est finie.** Prochaine étape : la priorité 3 (le prologue et les missions).

### 7 décembre 2026 (soir) : le prologue et les missions (priorité 3)

Un robot a joué tout le prologue comme un joueur (il lit chaque phrase, marche, appuie sur E,
répond), puis le début du chapitre 1, avec un journal horodaté et des captures. Le prologue se
joue jusqu'au bout sans blocage. Ce qu'il a montré, et ce qui a changé :

- **On ne savait pas quoi faire une fois le Conteur tu**, ni où aller : à Ivato, la valise ; à
  la gare routière, quel guichet, quel taxi-brousse ; à l'arrivée, qui saluer dans la foule.
  → Le prologue a maintenant son panneau **« Ton but »** (en haut à droite, comme au chapitre),
  rempli par chaque tableau où l'on joue, et un **repère** : un petit chevron ocre (dessiné en
  pixels, aux couleurs de la palette) au-dessus de ce qu'il faut voir. À l'arrivée, il montre
  le parent le plus proche qui n'a pas encore été salué ; le panneau dit combien il en reste
  (il remplace les messages « Encore N personnes à saluer »).
- **Au chapitre 1, le même repère** montre la personne à qui une étape de quête demande de
  parler, la porte de l'ombiasy quand il faut le consulter, l'Arbre des razana quand on peut
  aller au jugement. Pendant l'enquête, il se tait. Il ne passe jamais sous l'interface : un but
  caché sous la barre d'état est montré de côté, un but hors de l'écran depuis le bord.
- **Les transitions coupaient tout de suite** : un tableau fini partait au noir à l'instant, et
  le Conteur (qui met le monde en pause) parlait dès la sortie du noir. → La dernière image reste
  0,8 s avant le fondu ; le lieu vit 1 s, sorti du noir, avant que le Conteur parle. Un prologue
  passé pendant ce temps ne relance plus le tableau suivant.
- **Les bulles des habitants encombraient l'écran** (« Veloma » à chaque passant, trois saluts à
  la fois en arrivant dans la cour). → Un habitant ne dit plus au revoir à quelqu'un qui ne fait
  que passer (il faut s'être arrêté 1,5 s) ; il ne murmure pas, ni ne dit au revoir, quand une
  autre bulle parle à côté ; son salut attend que le voisin ait fini (1 s au plus, et les
  pensées du héros ne comptent pas). S'écrier devant un fady brisé passe toujours.
- **Deux choses à lire à la fois** quand on retrouve un parent : le message « Dans l'arbre de la
  famille » arrivait avec le dialogue. → Le parent entre dans l'arbre dès qu'il parle, comme
  avant, mais le message vient à la fin de la conversation.
- **Les déclencheurs** étaient déjà des zones (sorties, endroits où appuyer sur E) : rien à
  changer. Les gestes pendant les dialogues (celui qui parle parle des mains, les gestes à deux
  des retrouvailles) restent ceux du lot 3.
- **Les vérifications** : le panneau et le repère (guichet puis taxi-brousse, valise puis
  sortie, Bebe Soa, l'enquête silencieuse, le bord de l'écran, l'effacement tout près), le temps
  de regarder avant et après le fondu, les règles des bulles (pas d'au revoir au passant, le
  salut qui attend son tour). Le robot de partie (`shot_playthrough.gd`, `shot_chapter.gd`) reste
  dans le dossier de travail, pas dans le jeu. En tout, 1228 vérifications passent (18 de
  plus).

**La priorité 3 est faite.** Prochaine étape : la priorité 4 (la lumière et la vie, suite du
lot 10b).

### 7 décembre 2026 (nuit) : la lumière et la vie (priorité 4)

**Ce que montraient les captures, à chaque heure** (village, rivière, forêt ; le jour, l'heure
dorée, le crépuscule, la nuit, l'aube, la colère), et pourquoi :
- **L'heure dorée rendait les verts kaki**, le crépuscule boueux, la nuit était un voile bleu-vert
  uni qui ternissait aussi les bulles, et l'aube se voyait à peine. Cause : la lumière n'était
  qu'une seule teinte multipliée sur tout l'écran (le CanvasModulate). Multiplier du vert par de
  l'orange donne du kaki, et une teinte ne sait pas bleuir les ombres en gardant une lampe chaude.
- **Les fenêtres restaient éteintes la nuit** : le carreau peint (bleu nuit) était simplement
  assombri avec le reste. Les halos des lampes, eux, marchaient.
- **Le monde était immobile entre les personnages** : rien dans le ciel, rien sur la rivière (à
  part les ronds sous les pas du héros), les herbes hautes ignoraient le héros qui les traversait.

**Ce qu'il ne fallait pas casser** : les lampes de la nuit (des PointLight2D, qui ont besoin du
monde assombri), l'ambiance du tody (désaturation, bords sombres, couche cachée en paix), le
calcul de l'obscurité (`darkness()`, lu par les lampes et les nuages), une partie reprise la
nuit (la nuit tout de suite), le vent dans les arbres, les ronds sous les pas du héros, et les
dessins des maisons.

**Les heures du jour par tables de couleurs**
- L'horloge passe par **cinq moments** : le jour, l'heure dorée (fin d'après-midi), le
  crépuscule (début de soirée), la nuit, l'aube. La lumière est un mélange de moments qui
  change en douceur (`WorldClock.light()`).
- Chaque moment a **une teinte** (surtout la lumière qui baisse ; les lampes éclairent
  par-dessus, comme avant) et, sauf le jour, **une table de couleurs** (256 × 16, dessinée par
  `paint_hours.py`) appliquée à tout l'écran. Elle est dans le même shader que le monde en colère :
  une seule lecture de l'écran, pas de second système.
- **L'heure dorée** ajoute du chaud au lieu de multiplier (les verts restent verts) et bleuit
  les ombres. **Le crépuscule** fait virer au rose ce qui est chaud (terre, peau, bois) et au
  vert-bleu ce qui est froid (herbe, feuilles) : plus de gris boueux. **La nuit** est une lune
  bleue tirée de la palette, qui garde un peu de la couleur d'origine ; un pixel éclairé par une
  lampe ou un foyer reste chaud. **L'aube** est rose et lilas, avec un peu de brume.
- Le jour et en paix, la couche reste cachée : l'image est telle qu'elle est peinte.
- La colère garde sa désaturation et ses bords sombres, qui se lisaient déjà bien.

**Les fenêtres éclairées**
- Quatre maisons ont leurs fenêtres allumées : la maison de famille, la maison en briques et
  l'ancien (une lampe jaune), la case de l'ombiasy (un feu orange qui vacille). Ce sont des
  dessins posés sur les maisons (`Decor.night_texture`), faits à partir des carreaux que
  retiennent les scripts des maisons (le dessin des maisons ne change pas d'un pixel). La nuit ne
  les assombrit pas, et elles s'effacent avec la maison quand le héros passe derrière.
- Les lampes jaunes des portes sont un peu plus chaudes, pour ne pas faire de rond vert sur
  l'herbe.

**La vie**
- **Le linge sèche** sur une corde au sud-ouest de la cour (un lamba rayé, une chemise, un tissu
  bleu, une serviette). Il bouge au rythme du vent des arbres (4 images), et on ne passe pas à
  travers.
- **Les oiseaux et leur ombre** : de temps en temps, une petite volée traverse la carte, haut
  dans le ciel, et son ombre glisse au sol (sous les arbres). Le soir et la nuit, ce sont des
  roussettes (fanihy), sans ombre.
- **Les herbes s'écartent** : les plantes qu'on traverse (fougères, herbes hautes) se couchent
  sous les pas du héros et penchent de chaque côté de lui, puis se redressent. C'est le même
  shader que le vent, avec un second matériau.
- **Les ronds dans l'eau** : de temps en temps un rond s'ouvre sur la rivière, et parfois un
  poisson saute (ventre argenté) et retombe dans une gerbe et un grand rond. Ce sont les ronds
  déjà dessinés sous les pas du héros (`Footprints.add_ripple`) : un seul dessin pour tous.

**Les vérifications** (`test_life`) : les tables de l'écran à chaque moment, le crépuscule
avant la nuit, l'aube à la fin de la nuit, une partie reprise la nuit, les fenêtres éteintes le
jour et allumées la nuit sans être assombries ; le linge qui bouge, la volée et son ombre, les
roussettes sans ombre, les 40 touffes d'herbe qui s'écartent (pas les arbres), les ronds dans la
rivière et pas sur la berge, le poisson qui saute et retombe. `test_art` compte un élément de
décor de plus (le linge). En tout, 1252 vérifications passent.

**La priorité 4 est faite.** Prochaine étape : la priorité 5 (des mouvements plus doux,
lot 10c).

### 7 décembre 2026 (nuit, suite) : des mouvements plus doux (priorité 5)

Le lot 10c (`Design/FADY_lot10c_mouvements/`) redessine le héros en mouvement, dans ses quatre
tenues, avec le moteur d'animation du lot 3 (étendu sans rien changer à ses dessins : les 17
personnages du lot 3 ressortent identiques, pixel pour pixel).

**Ce qui était là :** une marche en 4 images, jouée à la même cadence quelle que soit la
vitesse ; un héros qui démarrait et s'arrêtait d'un coup ; un repos figé.

**Les nouvelles animations** (une planche de plus par tenue, `hero_*_moves`) :
- **la marche en 8 images** : le pied se pose, le poids descend, la jambe passe et se plie, le
  corps remonte ; les bras balancent à l'opposé des jambes ;
- **la course en 8 images**, avec ses temps en l'air ;
- **la respiration** (6 images) : la poitrine monte et descend, les vêtements suivent ;
- **le regard autour de lui** (12 images), joué après 6 à 12 secondes d'immobilité : de face
  les yeux vont d'un côté et de l'autre, de profil il tourne la tête vers nous, de dos on voit
  sa joue ;
- **le départ et l'arrêt** (2 images chacun) : le poids qui part, le poids qui se pose ;
- **ce qui suit le corps** : les cheveux, le sac à dos et le bas du lamba suivent avec une image
  de retard ; le pagne et la jupe longue bougent d'une pièce.

Aucun saut de plus de 2 px d'une image à l'autre (boucles comprises), gauche = miroir de
droite : c'est contrôlé par le script.

**Dans le jeu**
- `Figure` fusionne la nouvelle planche à celles du lot 3 et du combat. Chaque marche et chaque
  course donne sa **longueur de pas** (`stride_px`), d'où sa vitesse naturelle
  (`Figure.natural_speed`).
- Quand il change de direction en marchant, le pas continue (il ne repart plus de la première
  image).
- Le héros enchaîne départ → marche → arrêt → respiration → regard. Il ne regarde pas ailleurs
  quand il est figé (dialogue, scène, marche guidée). Les bruits de pas tombent quand un pied se
  pose.
- **Les pieds glissent encore un peu**, et c'est voulu : le héros avance à 175 px/s et une marche
  aux pieds posés va à 48 px/s. Pour la caler, il faudrait la jouer près de 4 fois plus vite,
  ce qui ressemble à une course saccadée. La cadence de la marche suit donc la vitesse sans
  dépasser 1,2 fois la cadence dessinée. L'autre choix (jouer la course, qui va à 168 px/s,
  sans glisser) a été écarté : on garde la marche (choix du 7 décembre 2026).

**Les vérifications** (`test_fx`) : les planches chargées pour les quatre tenues, le lot 3 et
le combat intacts, les vitesses naturelles, le départ puis la marche en 8 images (cadence
plafonnée), l'arrêt puis la respiration, le regard après l'immobilité et jamais quand il est
figé, la marche guidée. `test_village` et `test_art` suivent la marche en 8 images et le pas
qui continue quand il tourne. Des captures en jeu, image par image (départ, marche, arrêt, regard
de dos et de face). En tout, 1263 vérifications passent.

**La priorité 5 est faite.** Les cinq priorités du plan sont faites.
