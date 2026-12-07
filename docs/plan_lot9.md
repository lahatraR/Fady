# FADY — Plan du lot 9 : l'intrigue et les quêtes

Écrit le 7 décembre 2026, après la lecture du brief (`docs/prompt_lot9_intrigue.md`), du code et
des dessins déjà livrés. Le brief était écrit pour Claude Design ; les dessins sont maintenant
faits en interne, par des scripts Python dans `Design/FADY_lot9_intrigue/source/`, avec les
outils des lots précédents. La méthode reste celle du plan d'amélioration : garder ce qui marche,
avancer étape par étape, tout revérifier après chaque étape.

Le brief demande de livrer en deux fois : **9a** (l'antagoniste, ses hommes, les personnages
de quête, les objets en main), puis, après validation, **9b** (la lettre et les objets de
l'histoire, l'équipement, le journal, les illustrations).

## 1. Ce qui existe déjà (et que le brief ne savait pas)

- **Nenitoa Lalao existe déjà** : son personnage (lot 1), ses 6 portraits, sa planche
  d'animations (lot 3), sa place dans l'arbre de la famille. Elle joue dans le prologue (elle
  accueille le héros à Ivato, puis à Tana). Il ne lui manque qu'une place au chapitre 1. Le
  lot 4 a déjà l'animation « porter un panier sur la tête » (`carry_head`), pour les foules.
- **Les pilleurs de tombeaux** (lot 8b) savent déjà se rendre, être ligotés et avouer : « un
  homme de la ville, avec des chaussures qui brillent ». Le script qui les dessine
  (`Design/FADY_lot8b_adversaires/FADY_lot8b/source/`) construit leurs poses à partir des
  personnages du lot 1 : il servira de base aux hommes de l'acheteur.
- **Les quêtes sont des données** (`game/data/quests.json`). Il y en a deux sortes : la
  principale et celles de la famille. Il n'y a pas de sorte « village ». Surtout, **seuls les
  parents parlent** (`FamilyTalk`) : l'épicier, l'ombiasy et les autres habitants ne peuvent
  ni confier une quête ni répondre.
- **L'objet porté** (une offrande, le miel) n'apparaît que dans le bandeau du bas.
- **La lettre du père**, à la fin de la quête principale, n'est qu'un texte dans le journal et
  un message. Aucune image, alors que c'est le grand moment du chapitre.
- **Pieds nus** (touche C) : seul le bruit des pas change, le héros garde ses chaussures à
  l'écran.
- **Le journal** est monté avec les pièces du lot 7 (cadres, plaques).
- **Les outils de dessin sont là** : les personnages et les portraits (lot 1), les animations
  (lots 3 et 10c), les adversaires (lot 8b), les illustrations (lot 2).

## 2. Ce qu'il ne faut pas casser

Les six quêtes du chapitre 1 et les parties sauvegardées en cours (une sauvegarde d'avant le
lot 9 doit se recharger), le prologue (Lalao à Ivato et à Tana), l'arbre de la famille, le
combat et les rencontres des lieux de combat, le jugement, les déplacements du héros (lot 10c).
Les 1263 vérifications automatiques sont relancées à chaque étape.

## 3. Les étapes

### 9a — Les personnages et les objets en main

**Étape 1 : les objets portés au-dessus de la tête.**
- Dessin : une petite version (12 × 12, affichée ×2) de chaque offrande et du miel, avec un
  contour d'encre, lisible au-dessus d'un personnage.
- Jeu : quand le héros porte un objet, il le tient au-dessus de sa tête (un léger balancement
  avec le pas). Le bandeau du bas ne change pas.
- Vérifié : l'objet apparaît et disparaît avec `carried_item` ; le kalanoro qui le chipe et
  l'angatra qui l'accepte le font bien disparaître.

**Étape 2 : Nenitoa Lalao au village.**
- Dessin : sa tenue de marchande (le pagne coloré, le panier sur la tête), à partir de son
  personnage du lot 1 et de `carry_head` (lot 4).
- Jeu : elle arrive de Tana par le taxi-brousse, le deuxième jour du chapitre, avec son
  panier. Elle s'installe près de l'épicerie, entre dans l'arbre quand on lui parle, et a ses
  répliques. **Sa quête de famille** (*proposition*) : porter son panier jusqu'à la place (avec
  l'étape 1) ; en remerciement, elle raconte ce qu'on dit à Tana : un homme de la ville achète
  des terres dans l'Est. C'est la première trace de l'acheteur au village.
- Vérifié : son arrivée, sa place, sa quête, l'arbre complet. Le prologue ne change pas.

**Étape 3 : l'acheteur et ses hommes (les dessins).**
- **L'acheteur** : sa planche (immobile, marcher, parler en montrant de la main, assis sur une
  chaise pliante, montrer un papier), et ses portraits (neutre, souriant, contrarié, et « le
  masque tombé » pour plus tard). Chemise claire repassée, veste légère, montre, et les
  chaussures qui brillent.
- **L'homme de main** et **le voleur de zébus**, adversaires au format du lot 8b : immobile,
  bouger, préparer, frapper, touché, se rendre, ligoté, fuir ; leurs zones de coup ; un portrait
  chacun pour leurs aveux (le visage couvert pour le voleur). L'homme de main frappe en deux
  temps (une poussée, puis un coup d'épaule) ; le voleur essaie d'attraper avec sa corde, qui
  fouette le sol.
- Vérifié : planches et fiches lues par le jeu, gauche = miroir de droite, pas de saut de plus
  de 2 px dans les boucles.

**Étape 4 : les habitants et les quêtes du village.**
- Jeu : une troisième sorte de quête, **« village »** (un onglet de plus dans le journal), et
  des **habitants qui parlent** comme les parents (sans entrer dans l'arbre).
- Dessin : les habitants qui manquent, avec leur planche et leurs portraits (neutre, souriant,
  triste) : un vieux bouvier, deux voisins (un homme, une femme), une mère, et son enfant
  couché sur une natte (2 images de sommeil agité).
- **Les trois quêtes** (*proposition*), qui rattachent le village à l'intrigue :
  - **Le zébu perdu** : il n'est pas perdu. Ses traces mènent à l'orée de la forêt, où le
    voleur de zébus l'a attaché. Le héros le fait fuir ou le ligote (aveu : « on me paie pour
    vider les parcs ») et ramène le zébu, qui le suit.
  - **La limite de la rizière** : deux voisins s'accusent d'avoir déplacé la pierre qui
    sépare leurs rizières. Près de la pierre, des traces de chaussures de ville. La nuit,
    l'homme de main revient la déplacer : on le surprend, on se bat. Ligoté, il avoue qu'on le
    paie pour que les voisins se fâchent. Les voisins se réconcilient.
  - **L'enfant malade** : la mère s'inquiète, l'enfant a de la fièvre. Le héros va chercher
    les plantes de l'ombiasy et les lui porte ; l'ombiasy conseille aussi le centre de santé.
    L'enfant guérit. Pas de combat, à faire relire avec soin.
- Vérifié : chaque quête jouée de bout en bout, sauvegarde et reprise au milieu, journal à
  trois onglets.

**Étape 5 : l'acheteur arrive (la fin du chapitre 1).**
- Jeu : la quête principale finie (la lettre du père), une scène courte. L'acheteur arrive en
  voiture, s'assoit sur sa chaise pliante dans la cour et parle poliment de « racheter ces
  terres fatiguées ». Le héros regarde ses chaussures, qui brillent dans la poussière rouge. Il
  repart en souriant.
- Vérifié : la scène se joue une fois, ne bloque rien, et une partie reprise après elle ne la
  rejoue pas.

**→ Validation du 9a** : captures, aperçus, et vous jouez.

### 9b — L'histoire, l'équipement, le journal, les illustrations

**Étape 6 : la lettre du père et les objets de l'histoire.**
- Dessin : l'enveloppe usée (16 × 16) ; la lettre dépliée en plein écran (une écriture
  illisible mais vraisemblable, et la vieille photo glissée dedans : le visage du père, enfin) ;
  le plan de terrain froissé de l'acheteur (objet et gros plan) ; la corde des pilleurs et un
  outil de fouille abandonné (des indices).
- Jeu : la lettre s'ouvre en plein écran quand Bebe Soa la donne. Le plan de terrain tombe de
  la poche de l'homme de main ligoté.

**Étape 7 : l'équipement porté.**
- Dessin : un lamba sur les épaules (blanc, ocre, à rayures) et des sandales, en calques posés
  sur toutes les planches des 4 tenues (marche, combat, mouvements) ; et les **pieds nus**,
  enfin visibles quand on retire ses chaussures.
- Jeu : le lamba protège un peu en combat ; on l'achète, on le reçoit ou on le trouve.
  Les sandales comptent pour les fady qui portent sur les chaussures.
- Si un calque ne se pose pas proprement sur certaines poses, elles seront listées.

**Étape 8 : le journal dessiné pour de bon.**
- Un carnet de cuir ouvert, deux pages, un onglet par sorte de quête ; des pictos 24 × 24
  (nouvelle, en cours, terminée, qui l'a confiée) ; un séparateur et un cadre pour la
  récompense.

**Étape 9 : les trois illustrations du chapitre 1** (format du lot 2).
- Le songomby apaisé qui s'éloigne dans le bois sacré, à l'aube (après sa défaite).
- Le pilleur ligoté qui avoue, la nuit, sur la berge (à son aveu).
- L'acheteur qui arrive au village (dans la scène de l'étape 5).

## 4. À valider

- **Le nom de l'acheteur.** Je propose **Andriamatoa Rakotobe** (« Monsieur Rakotobe ») : un
  nom courant, qui ne désigne personne de connu et ne rattache à aucune région. À faire
  confirmer par un relecteur malgache.
- **Les noms des habitants** (*proposition*) : le bouvier Ingahy Rabe, les voisins Ingahy
  Bezaka et Ramatoa Hanta, la mère Ramatoa Fanja et son fils Kiady.
- **Les trois quêtes du village** et **la quête de Lalao**, telles qu'elles sont décrites plus
  haut.
- **À faire relire par des Malgaches** (en plus de la liste de `docs/conception_rpg.md`) : le
  voleur de zébus (sobre, ne visant aucun groupe ni aucune région), l'enfant malade et le rôle
  de l'ombiasy et du centre de santé, la pierre de limite des rizières, les noms.

## 5. Ce qui est fait

*(mis à jour à chaque étape)*

### 7 décembre 2026 : étape 1, les objets portés au-dessus de la tête

- Les dix objets qu'on peut porter (les offrandes et le miel) sont redessinés en 12 × 12, avec
  un contour d'encre, dans les couleurs de leurs icônes (`Design/FADY_lot9_intrigue/`).
- Le héros tient l'objet au-dessus de sa tête (`CarriedSprite`). L'objet suit le haut de la
  tête, lu dans chaque image : il monte et descend avec le pas, sans jamais sauter de plus
  d'un pixel. La bulle des pensées monte d'autant.
- Les vérifications (`test_lot9`) : les dix dessins, rien les mains vides, l'objet à 2 pixels
  au-dessus de la tête, même agrandissement que le héros, la bulle relevée, l'objet qui suit
  le pas sans saut, qui disparaît quand on le donne. Des captures en jeu : immobile avec chaque
  objet, en marchant dans les quatre directions, avec une pensée.

### 7 décembre 2026 : étape 2, Nenitoa Lalao au village

- Sa tenue de marché (blouse jaune, pagne magenta et jaune, sandales), animée par le moteur du
  lot 3 (`paint_people.py`, réutilisable pour les personnages des étapes 3 et 4). Un
  villageois peut maintenant avoir un dessin à part (`Villager.model`) tout en gardant son
  visage dans les dialogues.
- Son panier (porté, posé, en icône) et son étal sur la natte du village (`paint_market.py`).
  Un objet du monde peut changer de dessin en cours de partie (`WorldObject.set_drawing`).
- La quête « Le panier de Nenitoa Lalao » (`data/quests.json`, `LalaoMarket`) : elle attend au
  bord de la route ; le héros porte son panier, elle le suit (elle l'attend s'il part trop
  loin, s'arrête s'il prend autre chose) ; il le pose sur sa natte, l'étal s'installe et elle
  s'assoit derrière. À son étal, elle raconte la rumeur de l'homme qui achète des terres, aux
  chaussures qui brillent. 2 000 Ar. Ses trois mots de tous les jours au village
  (`FAMILY_TALK`), dont la mise en garde : « ne signe rien ».
- L'étal est à l'est de la place, sur le chemin de la rivière : hors du feuillage du manguier,
  pour qu'on la voie assise derrière.
- Les vérifications (`test_lot9`, 21 de plus) : sa tenue et ses animations, son visage, le
  départ au bord de la route, la natte vide, la quête qui commence, le panier pris, elle qui
  suit, attend, s'arrête quand le panier lui revient, le panier posé, l'étal installé, elle
  assise derrière, la rumeur, la récompense, une partie reprise. Des captures en jeu à chaque
  moment.
