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
  C'est le premier signe de l'acheteur (étape 6). 2 000 Ar ;
- tout se déduit de la quête, qui est sauvegardée : une partie reprise la retrouve au bord de
  la route ou à son étal.

## Étape 3 : l'acheteur et ses hommes

**Andriamatoa Rakotobe, l'acheteur** (`buyer`) : la cinquantaine, les cheveux grisonnants, un
costume léger couleur sable sur une chemise blanche, une montre dorée au poignet et des
chaussures de ville sombres qui brillent (un éclat blanc sur chaque chaussure, à chaque image).
- Ses animations : les douze du lot 3, plus « parler en montrant de la main » (`point`) et
  « montrer un papier » (`show_paper` ; de dos, la feuille est cachée par son corps). Assis, il
  prend « sit_chair », sur sa chaise pliante.
- Ses visages : les six expressions, avec un sourire poli (bouche fermée, les yeux ne sourient
  pas), et « le masque tombé » (`mask_off`) pour plus tard : le visage froid, les sourcils bas,
  un coin de la bouche relevé.
- Sa chaise pliante (`prop_folding_chair.png`, 22 × 15, redessinée à l'étape 6 aux proportions
  d'un personnage assis) : posée juste derrière lui, le dossier dépasse derrière ses épaules,
  l'assise est à ses hanches, les montants et les pieds croisés de chaque côté.

**L'homme de main** (`henchman`) et **le voleur de zébus** (`zebu_thief`), adversaires au format
des pilleurs du lot 8b : immobile, bouger, préparer, frapper, touché, se rendre, ligoté, fuir,
dans les quatre directions ; la préparation et le coup en cases de 64 × 64 ; leurs fiches avec
les zones de coup.
- L'homme de main : costaud, casquette sombre, tee-shirt gris, jean et baskets (des chaussures de
  ville : leurs traces le trahiront près de la pierre de limite). Il se ramasse, pousse des deux
  mains, puis charge de l'épaule en soulevant la poussière (deux images qui frappent).
- Le voleur : mince, pieds nus, un tissu bleu délavé sur le bas du visage, sa corde roulée à la
  main. Il fait tournoyer sa corde au-dessus de sa tête, puis la lance : elle fouette le sol
  devant lui (deux images qui frappent : la zone est celle de la corde).
- Un portrait chacun (six expressions), pour leurs aveux ; le voleur garde son tissu.
- Touché, ils ferment les yeux et reculent : le jeu les fait déjà clignoter.

Les corps sont ceux du lot 1, posés par le moteur du lot 3 (les pilleurs du lot 8b avaient été
faits avec un outil qui n'est plus dans le dépôt). `paint_foes.py` vérifie à chaque fois que la
gauche est le miroir exact de la droite, et que dans les boucles ni la tête ni le corps ne
sautent de plus de 2 pixels.

## Étape 4 : les habitants et les quêtes du village

**Les habitants**, décrits comme les personnages du lot 1 et animés par le moteur du lot 3
(les douze animations, dans les quatre directions), avec leurs six visages :

| Clé | Qui | Tenue |
|---|---|---|
| `rabe` | Ingahy Rabe, le vieux bouvier | Chemise grise, short, pieds nus, lamba paille et latérite, satroka (chapeau de paille tressée à calotte haute), bâton de bouvier |
| `bezaka` | Ingahy Bezaka, le voisin | Costaud, débardeur ocre, short, pieds nus, chapeau de paille |
| `hanta` | Ramatoa Hanta, la voisine | Foulard de paille, blouse latérite, pagne bleu et crème, pieds nus, boucles d'oreilles |
| `fanja` | Ramatoa Fanja, la mère | Chignon, blouse violette (jacaranda), pagne crème, lamba blanc, pieds nus |
| `kiady` | Kiady, son fils | Un enfant : tee-shirt jaune, short en jean, pieds nus |

Kiady a une animation de plus, **couché** (`lie`, 2 images de sommeil agité) : l'image de face
tournée d'un quart de tour, la tête à gauche, posée au bas de la case avec son ombre. La même
dans les quatre directions.

**Les objets des quêtes** (`paint_props.py`, contour d'encre comme les objets du lot 8b) :
- la pierre de limite entre deux rizières, et la terre rouge retournée à son pied (14 × 15) ;
- deux traces de chaussures de ville à crampons, dans la boue (15 × 11, au sol, sans ombre,
  un peu transparentes) ;
- des traces de sabots et, à côté, de pieds nus (24 × 11, au sol) ;
- le poteau du parc à zébus et sa corde nouée (12 × 20) ;
- les plantes de l'ombiasy, un bouquet de ravintsara et de citronnelle noué d'un brin de
  paille : posé, porté au-dessus de la tête (12 × 12) et en icône (24 × 24) ;
- la corde du zébu en icône (24 × 24) : le héros la tient à la main, rien au-dessus de sa tête.

**Dans le jeu** : une troisième sorte de quête, **« village »**, avec sa section dans le
journal. Les habitants parlent comme la famille, sans entrer dans l'arbre. Ils ont leurs mots
de tous les jours, et quand ils ont confié une quête, ils rappellent ce qu'il reste à faire.
Chaque quête place ses gens et ses objets selon l'étape où elle en est (la sauvegarde) : une
partie reprise au milieu retrouve chacun à sa place.
- **Le zébu perdu** (`world/life/zebu_theft.gd`) : Ingahy Rabe, près du parc. Les traces partent
  de la route et passent le gué ; à l'orée de la forêt, le zébu tire sur sa corde, attaché à un
  ravinala, gardé par le voleur. Ligoté, le voleur avoue (« on me paie pour vider les parcs ») ;
  ligoté ou enfui, on prend la corde : le zébu suit le héros (il l'attend s'il s'éloigne trop,
  s'arrête s'il prend autre chose). On l'attache au poteau du parc ; il y broute avec les autres.
  3 000 Ar et 1 hasina.
- **La limite de la rizière** (`world/life/boundary_dispute.gd`) : Ingahy Bezaka accuse sa
  voisine. Au pied de la pierre, des traces de chaussures de ville ; Ramatoa Hanta a vu une
  lampe, la nuit. Le jour, la pierre propose de « guetter jusqu'à la nuit » (un fondu, la nuit
  tombe). La nuit, l'homme de main vient : ligoté, il avoue qu'on le paie pour fâcher les
  voisins. Ramatoa Hanta rejoint Ingahy Bezaka ; ils se réconcilient et restent ensemble.
  3 000 Ar et 1 hasina.
- **L'enfant malade** (`world/life/sick_child.gd`) : Kiady est couché sur sa natte, près du
  lavoir. L'ombiasy donne les plantes et conseille aussi le centre de santé (« les deux
  portes »). Le héros porte le bouquet au-dessus de sa tête jusqu'à Kiady et le lui donne ; la
  quête accomplie, Kiady s'assoit sur sa natte et salue. S'il lâche le bouquet en route, il en
  trouve un autre chez l'ombiasy. Pas de combat. 2 hasina.
- L'homme de main et le voleur se battent comme les pilleurs du lot 8b. Leurs aveux passent
  dans le dialogue, avec leur visage.

## Étape 5 : Miantra Vahantrasoa, l'amie d'enfance

**Qui elle est** : l'amie d'enfance du héros, restée au village pendant qu'il vivait à
l'étranger. Elle est développeuse d'applications et travaille depuis le village, pour des
clients de Tana, de Paris, de Montréal. Leur amour naît en jouant : au chapitre 1, ce sont des
retrouvailles un peu gênées et des souvenirs d'enfance (le grand manguier, les galets de la
rivière).

**Les dessins** :
- **son personnage** (`miantra`) : ses tresses (randrana), un tee-shirt bleu ciel, une jupe
  portefeuille en lambahoany vert bordé de jaune, des sandales, et **son sac d'ordinateur en
  bandoulière** (une sacoche ardoise sur la hanche, la sangle en travers de la poitrine : un
  accessoire que le lot 1 n'avait pas, ajouté par `paint_people.py`). Les douze animations du
  lot 3, plus **« travailler sur l'ordinateur »** (`laptop`, 6 images, assise) : la tête
  penchée vers l'écran, les mains qui tapent l'une après l'autre, un petit sourire. De face,
  on voit le dos de l'écran (gris ardoise, un petit logo) ; de profil, le clavier sous ses
  mains et l'écran allumé tourné vers elle ; de dos, son corps le cache ;
- **ses six visages**, avec la sangle de son sac ;
- **son petit banc** (`prop_low_bench.png`, 28 × 9) : elle s'assoit à un bout ;
- **une vieille pierre de limite** (`prop_survey_stone.png`) : la même pierre que celle de la
  rizière, mais l'herbe a repoussé à son pied (personne ne l'a déplacée) ;
- **son téléphone** dans le bandeau du bas (`icon_miantra_phone.png`, 24 × 24), sa carte à
  l'écran (les parcelles, la rivière, un repère).

**Dans le jeu** (`world/life/miantra_map.gd`, quête « La carte de Miantra ») :
- elle travaille assise sur son banc, à côté de l'épicerie : c'est le seul endroit du village
  où le réseau passe (Toky le disait : « Ici, pas de réseau ») ; on lui parle comme aux
  habitants, elle n'entre pas dans l'arbre de la famille. Assise, elle ne se lève pas pour
  parler des mains ;
- elle dessine la carte des terres du village (les rizières, les tombeaux, les lieux fady
  qu'on ne doit pas fouler) pour que chaque famille puisse demander son **certificat foncier**
  au guichet foncier de la commune ;
- elle prête son téléphone au héros, qui le pose sur trois pierres de limite (« Relever le
  point ») : au bord de la route, au sud ; au bout de la diguette (la pierre de « La limite de
  la rizière », sans faire avancer cette quête-là) ; près du grand manguier. Le journal les
  donne dans cet ordre, mais un point relevé en avance compte aussi ;
- le téléphone se tient à la main (rien au-dessus de la tête). S'il prend autre chose, il le
  lui rend ; il suffit de lui reparler pour qu'elle le lui redonne (de même dans une partie
  reprise) ;
- il le lui rapporte : sa carte révèle qu'**une demande de titre est affichée au guichet
  foncier** : quelqu'un demande les rizières d'en bas, et la terre de la famille. Personne n'a
  rien vendu ; on a quinze jours pour s'y opposer. 1 hasina ;
- Nenitoa Lalao taquine le héros : « Miantra demande souvent de tes nouvelles... ».

## Étape 6 : l'acheteur arrive (la fin du chapitre 1)

**Les dessins** :
- **sa voiture** (`vehicles/buyer_car_move.png`, et son entrée de `vehicles.json`) : la forme
  du vieux taxi du lot 4 (4 directions, 4 images, case 56 × 34), repeinte par `paint_car.py`.
  Une carrosserie bleu nuit, propre et brillante, au lieu du beige fatigué ; elle ne fume pas,
  elle est neuve. Le repeint suit les ombres du lot 1 (beige → bleu jean, son ombre → nuit,
  la ligne la plus sombre → encre, le reflet du toit → ciel) ;
- **sa chaise pliante, redessinée** (22 × 15 au lieu de 22 × 21) : dans le jeu, l'assise
  arrivait à ses épaules. Elle est maintenant aux proportions d'un personnage assis.

**Dans le jeu** (`world/life/buyer_arrival.gd`) : la quête principale accomplie (Bebe Soa a
donné la lettre du père, et on l'a lue : étape 7), une scène courte.
- Le temps de lire « Quête accomplie », puis un bruit de moteur : le héros va seul au bord de
  la cour. La voiture monte la piste de terre rouge et se gare.
- Andriamatoa Rakotobe en descend, entre dans la cour, déplie sa chaise et s'assoit face au
  héros (son nom s'affiche : « un homme de la ville »). Il salue Bebe Soa par son nom, compatit
  aux malheurs de la famille et propose de **« racheter ces terres fatiguées »**, comptant.
- Le héros se tait : il regarde ses chaussures, qui brillent dans la poussière rouge.
- Miantra a vu la voiture : elle quitte son banc, vient à côté du héros et demande à voir ses
  papiers. « J'ai des papiers pour tout », sourit-il (les mots de l'homme de main), sans rien
  sortir. « Rien ne presse... pour l'instant. »
- Il replie sa chaise et repart ; la voiture fait demi-tour et redescend la piste. Miantra :
  « Il n'a rien montré. Ne signez rien. » Puis, un peu gênée : « Si tu as besoin de moi... tu
  sais où me trouver. » Elle retourne travailler sur son banc.
- Le héros reprend la main et pense à la lettre : « Ne vends jamais la terre des ancêtres. »
- La scène part de l'événement « quête accomplie », qui n'arrive qu'une fois dans une partie :
  elle ne se rejoue pas dans une partie reprise, et rien n'est à remettre en place
  (l'acheteur, sa chaise et sa voiture ne restent pas au village).

## Étape 7 : la lettre du père et les objets de l'histoire

**Les dessins** (`source/paint_story.py`, dossier `story/`) :
- **la lettre dépliée** (`father_letter.png`, 576 × 324, le format du storyboard du lot 2 ;
  `father_letter_x2.png`, telle qu'à l'écran) : posée sur une natte tressée, à la lumière d'une
  fenêtre en haut à gauche. Le papier jauni, plié en six pour tenir dans l'enveloppe, les bords
  mordus par le temps, une vieille auréole d'eau. Une écriture penchée à l'encre bleue,
  illisible mais vraisemblable : le lieu et la date, « Mon fils », trois paragraphes, la phrase
  **« Ne vends jamais la terre des ancêtres »** soulignée deux fois, la signature. La vieille
  photo glissée dedans, aux bords dentelés : **le visage du père, enfin** (son portrait du
  lot 1, `father_old_photo`, passé au sépia, une cassure au coin). L'enveloppe ouverte dépasse
  dessous. Le tiers droit reste libre : le jeu y pose la transcription ;
- **l'enveloppe usée** (`icon_father_letter.png`, 16 × 16 agrandi deux fois) : le coin déchiré
  à l'ouverture, le pli du milieu, le nom écrit à l'encre bleue ;
- **le plan de terrain froissé** (`land_plan.png`, 16 × 16, par terre) et **son gros plan**
  (`land_plan_card.png`, 440 × 260 : 220 × 130 agrandi deux fois, une carte au format du
  lot 7) : le papier en facettes, les rizières en parcelles, la rivière, la piste ; au crayon
  rouge, deux parcelles hachurées, une croix sur la pierre de limite entre elles, un grand
  cercle autour des terres de la famille et de son tombeau. Les mots écrits dessus sont posés
  par le jeu, lisibles : « Projet : la vallée, parcelles 12 à 31 », « la pierre : la bouger, de
  nuit », « tout racheter » ;
- **les indices des pilleurs** (16 × 16) : leur corde neuve (`raider_rope.png`, un rouleau
  torsadé, un bout qui traîne) et une **angady** abandonnée (`digging_tool.png`, la bêche à long
  manche des rizières, la lame rouge de terre), aux couleurs de leur campement sur la berge.

**Dans le jeu** :
- **La lettre en plein écran** (`ui/letter/letter_screen.gd`) : Bebe Soa sort l'enveloppe de son
  lamba (sa dernière réplique) ; la lettre s'ouvre aussitôt. On a le temps de regarder la photo,
  puis la page de droite s'écrit au rythme d'une voix calme : « Mon fils, ... Je n'ai pas brisé
  le fady dont on m'a accusé. Quelqu'un voulait nous voir partir... **Ne vends jamais la terre
  des ancêtres.** » Espace referme la lettre ; « Quête accomplie » s'affiche ensuite, puis
  l'acheteur arrive (étape 6).
- **Relire la lettre** : dans le journal, sous la quête accomplie, un bouton avec l'enveloppe.
  La lettre s'ouvre par-dessus le journal ; en la refermant, on y revient.
- **Le plan de terrain** (« La limite de la rizière ») : l'homme de main ligoté (ou enfui), un
  papier froissé tombe de sa poche. Une nouvelle étape : « Ramasse le papier ». Le ramasser
  montre le plan en gros plan (il se range seul, rien n'est bloqué). Ingahy Bezaka le regarde :
  « C'est un plan de nos rizières, tracé comme en ville. Et notre pierre, marquée d'une croix
  rouge. » Dans une partie reprise à cette étape, le papier attend près de la pierre.
- **Les indices de la berge** : les pilleurs ligotés ou enfuis, leur corde et leur angady
  restent sur la berge. Les examiner donne deux indices, que le carnet garde : la corde a été
  achetée en ville ; la lame de l'angady est rouge de la terre des tombeaux, pas de la boue des
  rizières.

## Étape 8 : l'équipement porté

**Les calques** (`source/paint_gear.py`, dossier `gear/`) : pour les 4 tenues du héros
(`hero_m_abroad`, `hero_m_local`, `hero_f_abroad`, `hero_f_local`) et pour chacune de leurs
quatre planches (la marche et les gestes du lot 3, les mouvements du lot 10c, le combat et les
coups du lot 8a), un calque par équipement, **de la taille de la planche** (mêmes cases, mêmes
ancres) :
- **un lamba sur les épaules**, en trois couleurs : **blanc** (bord ocre), **ocre** (bord terre)
  et **à rayures** (crème rayé de terre, une ligne sur trois, bord latérite). Il suit le corps
  comme celui des tenues d'ici (le bas du lamba avec une image de retard, lot 10c) ; les
  bretelles du sac passent par-dessus ;
- **des sandales** (la semelle de bois, la bride ocre) ;
- **les pieds nus**, enfin visibles quand le héros retire ses chaussures.

Comment ils sont faits : le script redessine chaque planche avec les moteurs qui l'ont faite
(lots 1, 3, 10c, 8a), une fois telle quelle, une fois avec l'équipement, et garde les pixels qui
changent. Il vérifie d'abord qu'il retrouve **au pixel près** les planches du jeu (sinon il
s'arrête).

**Les poses où un calque ne se pose pas proprement : aucune.** Un calque posé par-dessus ne peut
pas effacer : il aurait fallu effacer là où une chaussure dépasse du pied nu, ou une ombre
change. Le script le cherche sur toutes les images des 4 tenues, des 4 planches et des 5 calques,
et n'en trouve aucune (la liste est dans `gear/gear.json`, « not_clean »). Il pose aussi un
lamba et des pieds ensemble (les deux calques l'un sur l'autre) et compare au dessin des deux :
identiques partout (« combos »).

Les tenues d'ici ont déjà un lamba (crème, bord terre) et des sandales : le lamba de
l'équipement remplace le leur ; leur calque « sandales » serait vide, il n'existe pas.

Et les dessins qui vont avec : les icônes du bandeau (`icon_sandals.png`, `icon_lamba_*.png`,
12 × 12 agrandies deux fois, comme celle des chaussures) et **le lamba à rayures plié**
(`folded_lamba.png`, 16 × 16), qu'on trouve dans la cour.

**Dans le jeu** :
- **Ce qu'il porte se voit** : la figure du héros pose les calques sur ses planches au
  chargement (`Figure.dress`) ; toutes ses animations sont habillées, la marche, la course, la
  garde, les coups. Mettre ou ôter un lamba ne fait pas repartir l'animation.
- **Touche C** : les chaussures (ou les sandales) retirées, **on voit ses pieds nus**.
- **Touche V** : il passe d'un lamba à l'autre parmi les siens, puis aucun.
- **On le trouve** : le lamba à rayures, plié sous la corde à linge de la cour (« Prendre le
  lamba »). Bebe Soa, de loin : « Prends-le. Il était à ton père. »
- **On l'achète** : une fois son étal installé, Nenitoa Lalao vend **un lamba ocre (4 000 Ar)**
  et **des sandales (1 500 Ar)** (prix à régler en jouant). Ce qu'il a déjà n'est plus proposé.
- **On le reçoit** : à la fin de « Une offrande pour Dadabe », Nenitoa Voahangy donne **un lamba
  blanc** : « Quand tu monteras voir les razana, porte-le sur tes épaules. »
- **Le lamba protège un peu** : un gros coup (2 souffles : la charge du songomby ou du lalomena,
  le piétinement du songomby) n'en ôte plus qu'un ; un petit coup ôte toujours son souffle.
- **Les sandales sont des chaussures** pour les fady : là où les chaussures sont fady, il faut
  les retirer aussi (C). Le bandeau dit « Sandales » ; les traces de pas sont celles d'une
  semelle.
- Ce qu'il possède et ce qu'il porte est gardé avec la partie ; une partie d'avant le lot 9 se
  recharge sans équipement.

Une limite, de dos : le lamba ocre et le sac à dos ocre de la tenue de là-bas sont de la même
couleur, le sac se détache moins bien.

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
| `characters/buyer/` | L'acheteur : l'atlas, ses animations, ses sept visages |
| `characters/henchman/`, `characters/zebu_thief/` | Les visages de l'homme de main et du voleur |
| `foes/henchman/`, `foes/zebu_thief/` | Leurs planches (32 et 64) et leurs fiches |
| `props/prop_folding_chair.png` | La chaise pliante de l'acheteur |
| `_apercu_buyer.png`, `_apercu_portraits.png` | L'atlas de l'acheteur ; les visages des trois |
| `_apercu_henchman_*.png`, `_apercu_zebu_thief_*.png` | Les planches des deux adversaires |
| `characters/{rabe,bezaka,hanta,fanja,kiady}/` | Les habitants : l'atlas, les animations, les six visages |
| `props/prop_{boundary_stone,shoe_prints,zebu_tracks,zebu_post}.png` | La pierre de limite, les traces de chaussures, les traces du zébu, le poteau du parc |
| `props/carried_healing_herbs.png`, `props/icon_{healing_herbs,zebu_rope}.png` | Les plantes de l'ombiasy (portées, en icône) et la corde du zébu |
| `_apercu_{rabe,bezaka,hanta,fanja,kiady}.png` | L'atlas de chaque habitant, agrandi |
| `characters/miantra/` | Miantra : l'atlas (avec « travailler sur l'ordinateur »), les animations, les six visages |
| `props/prop_low_bench.png`, `props/prop_survey_stone.png`, `props/icon_miantra_phone.png` | Son petit banc, la vieille pierre de limite, son téléphone |
| `_apercu_miantra.png` | L'atlas de Miantra, agrandi |
| `_apercu_objets.png` | La chaise pliante, les objets des quêtes du village et de Miantra |
| `vehicles/buyer_car_move.png`, `vehicles/buyer_car.json` | La voiture de l'acheteur et son entrée de `vehicles.json` |
| `_apercu_buyer_car.png` | La voiture, ses 4 directions, agrandie sur la terre rouge |
| `source/paint_carried.py` | Le script des objets portés |
| `source/paint_people.py` | Le script des personnages (lot 1 + moteur du lot 3) |
| `source/paint_market.py` | Le script du panier et de l'étal |
| `source/paint_portraits.py` | Le script des visages (lot 1) |
| `source/paint_foes.py` | Le script des adversaires (format du lot 8b) |
| `source/paint_props.py` | Le script des objets de l'histoire |
| `source/paint_car.py` | Le script de la voiture (le taxi du lot 4, repeint) |
| `story/father_letter.png`, `story/father_letter_x2.png` | La lettre du père dépliée, avec la photo (576 × 324, et telle qu'à l'écran) |
| `story/icon_father_letter.png` | L'enveloppe usée, sur le bouton du journal (16 × 16 agrandi deux fois) |
| `story/land_plan.png`, `story/land_plan_card.png` | Le plan de terrain froissé (16 × 16) et son gros plan (440 × 260) |
| `story/raider_rope.png`, `story/digging_tool.png` | La corde des pilleurs et leur angady (16 × 16) |
| `_apercu_objets_histoire.png` | Le plan, la corde, l'angady et l'enveloppe, agrandis |
| `source/paint_story.py` | Le script de la lettre et des objets de l'histoire |
| `gear/<tenue>/<tenue>_<planche>_<équipement>.png` | Les calques de l'équipement (72) : planche = `atlas`, `moves_atlas`, `combat_atlas`, `attack_atlas` ; équipement = `lamba_white`, `lamba_ochre`, `lamba_striped`, `sandals`, `barefoot` |
| `gear/gear.json` | Pour chaque calque, les pixels qui changent et les images où il faudrait effacer (aucune), et les essais lamba + pieds |
| `gear/icon_sandals.png`, `gear/icon_lamba_{white,ochre,striped}.png` | Les icônes du bandeau, 24 × 24 |
| `gear/folded_lamba.png` | Le lamba à rayures plié, dans la cour (16 × 16) |
| `_apercu_equipement.png` | Les 4 tenues, sans et avec chaque équipement (de face, de profil, de dos, en marche, en garde), et les icônes |
| `source/paint_gear.py` | Le script des calques et des icônes |

Dans le jeu :
- `carried_*.png` va dans `game/art/offerings/`, à côté des offrandes du lot 8b ;
- `characters/aunt_lalao_village/` va dans `game/characters/` ;
- `prop_lalao_*.png` et les `prop_*.png` de `props/` vont dans `game/art/places/props/`,
  `carried_healing_herbs.png` dans `game/art/offerings/`, les icônes dans `game/art/icons/` ;
- les habitants et Miantra (`characters/<clé>/`) vont dans `game/characters/` ;
- `foes/<clé>/` va dans `game/foes/`, les visages avec les personnages dans `game/characters/` ;
- `vehicles/buyer_car_move.png` va dans `game/vehicles/`, et l'entrée de `buyer_car.json` à la
  fin de `game/vehicles/vehicles.json` ;
- `story/father_letter.png` va dans `game/art/story/`, `icon_father_letter.png` dans
  `game/art/icons/`, `land_plan.png`, `raider_rope.png` et `digging_tool.png` dans
  `game/art/objects/`, `land_plan_card.png` dans `game/ui/fady/cards/` ;
- `gear/<tenue>/` va dans `game/characters/<tenue>/gear/`, les icônes dans `game/art/icons/`,
  `folded_lamba.png` dans `game/art/objects/`.

## Régénérer

```
cd Design/FADY_lot9_intrigue/source
python -B paint_carried.py ../carried --preview ..
python -B paint_people.py ../characters --preview ..
python -B paint_market.py ../market --preview ..
python -B paint_portraits.py ../characters --preview ..
python -B paint_foes.py ../foes --preview ..
python -B paint_props.py ../props --preview ..
python -B paint_car.py ../vehicles --preview ..
python -B paint_story.py ../story --preview ..
python -B paint_gear.py ../../../game/characters ../gear --preview ..
```

`paint_gear.py` lit les planches du héros dans `game/characters/` (pour vérifier qu'il les
retrouve au pixel près) et se sert des moteurs des lots 1, 3, 10c et 8a.

`paint_car.py` lit le vieux taxi du lot 4 dans `Design/FADY_lot4_foules/vehicles/taxi_move.png`.

`paint_story.py` lit la vieille photo du père dans
`Design/FADY_lot1_bible/portraits/father_old_photo/father_old_photo_portrait_neutral.png`.

`paint_market.py` lit la natte du village dans `game/art/places/props/prop_mat.png`.

Aucune couleur ajoutée à la palette.
