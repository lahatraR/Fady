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

**Étape 5 : Miantra Vahantrasoa, l'amie d'enfance** *(ajoutée le 7 décembre 2026)*
- **Qui elle est** (choisi) : l'amie d'enfance du héros, restée au village de l'Est pendant
  qu'il vivait à l'étranger. Elle est **développeuse d'applications** et travaille depuis le
  village. Elle connaît les fady, la forêt et les familles : une alliée naturelle dans
  l'enquête. **Leur amour naît en jouant** : au chapitre 1, les retrouvailles, un peu de gêne,
  des souvenirs d'enfance (la rivière, le manguier) ; il grandira d'un chapitre à l'autre,
  avec des moments à deux. Elle n'entre pas dans l'arbre de la famille.
- Dessin : son personnage au format du lot 1 (*proposition* : une jeune femme, un tee-shirt,
  une jupe portefeuille en lambahoany, des sandales, un sac d'ordinateur en bandoulière), ses
  six portraits (neutre, joie, gêne, surprise, tristesse, colère), ses animations du lot 3, et
  « travailler sur l'ordinateur », assise. Son ordinateur portable.
- Jeu : elle travaille au seul endroit du village où le réseau passe (*proposition* : le banc
  près de l'épicerie) et parle comme les habitants (étape 4). **Sa quête** (*proposition*),
  « La carte de Miantra » : elle écrit une application pour dessiner les terres du village (les
  limites des rizières, les tombeaux, les lieux fady qu'il ne faut pas fouler) et aider chaque
  famille à obtenir son certificat foncier au guichet foncier de la commune : avec un papier,
  personne ne pourra prendre une terre par la ruse. Le héros porte son téléphone jusqu'aux
  pierres de limite pour relever les points. ~~Sa carte montre que la pierre de la rizière a
  bougé~~ (changé en la faisant : quand « La limite de la rizière » est finie, la pierre est
  remise à sa place, et la carte ne pourrait plus rien montrer) : **sa carte révèle qu'une
  demande de titre est affichée au guichet foncier**, sur les rizières d'en bas et la terre de
  la famille. Personne n'a rien vendu ; on a quinze jours pour s'y opposer. Cela tient quel
  que soit l'ordre des quêtes, et prépare l'arrivée de l'acheteur. La famille taquine le héros
  (Nenitoa Lalao : « Miantra demande souvent de tes nouvelles... »).
- Dans la scène de l'acheteur (étape 6), elle est là, et c'est elle qui demande à voir ses
  papiers.
- Vérifié : son dessin et ses animations, sa place, sa quête de bout en bout, la sauvegarde.

**Étape 6 : l'acheteur arrive (la fin du chapitre 1).**
- Jeu : la quête principale finie (la lettre du père), une scène courte. L'acheteur arrive en
  voiture, s'assoit sur sa chaise pliante dans la cour et parle poliment de « racheter ces
  terres fatiguées ». Le héros regarde ses chaussures, qui brillent dans la poussière rouge. Il
  repart en souriant.
- Vérifié : la scène se joue une fois, ne bloque rien, et une partie reprise après elle ne la
  rejoue pas.

**→ Validation du 9a** : captures, aperçus, et vous jouez.

### 9b — L'histoire, l'équipement, le journal, les illustrations

**Étape 7 : la lettre du père et les objets de l'histoire.**
- Dessin : l'enveloppe usée (16 × 16) ; la lettre dépliée en plein écran (une écriture
  illisible mais vraisemblable, et la vieille photo glissée dedans : le visage du père, enfin) ;
  le plan de terrain froissé de l'acheteur (objet et gros plan) ; la corde des pilleurs et un
  outil de fouille abandonné (des indices).
- Jeu : la lettre s'ouvre en plein écran quand Bebe Soa la donne. Le plan de terrain tombe de
  la poche de l'homme de main ligoté.

**Étape 8 : l'équipement porté.**
- Dessin : un lamba sur les épaules (blanc, ocre, à rayures) et des sandales, en calques posés
  sur toutes les planches des 4 tenues (marche, combat, mouvements) ; et les **pieds nus**,
  enfin visibles quand on retire ses chaussures.
- Jeu : le lamba protège un peu en combat ; on l'achète, on le reçoit ou on le trouve.
  Les sandales comptent pour les fady qui portent sur les chaussures.
- Si un calque ne se pose pas proprement sur certaines poses, elles seront listées.

**Étape 9 : le journal dessiné pour de bon.**
- Un carnet de cuir ouvert, deux pages, un onglet par sorte de quête ; des pictos 24 × 24
  (nouvelle, en cours, terminée, qui l'a confiée) ; un séparateur et un cadre pour la
  récompense.

**Étape 10 : les trois illustrations du chapitre 1** (format du lot 2).
- Le songomby apaisé qui s'éloigne dans le bois sacré, à l'aube (après sa défaite).
- Le pilleur ligoté qui avoue, la nuit, sur la berge (à son aveu).
- L'acheteur qui arrive au village (dans la scène de l'étape 6).

## 4. À valider

**Validé le 7 décembre 2026** : le nom de l'acheteur, les noms des habitants, les trois quêtes
du village et la quête de Lalao. Ajoutée le même jour : Miantra Vahantrasoa, l'amoureuse du
héros (étape 5 ; sa tenue, sa place et sa quête restent des propositions). La relecture par
des Malgaches reste à faire.

**Validé le 8 décembre 2026** : tout le 9a (étapes 1 à 6), avec la carte de Miantra (la
demande de titre au guichet foncier) et la scène de l'acheteur à la fin du chapitre 1. Le 9b
commence.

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

### 7 décembre 2026 : étape 3, l'acheteur et ses hommes (les dessins)

- Andriamatoa Rakotobe : costume léger couleur sable, chemise blanche, montre dorée, chaussures
  qui brillent ; les douze animations du lot 3, « montrer de la main » et « montrer un papier » ;
  sept visages, dont un sourire poli et « le masque tombé ». Sa chaise pliante.
- L'homme de main (poussée puis coup d'épaule) et le voleur de zébus (la corde qui tournoie
  puis fouette le sol), au format des pilleurs du lot 8b, avec leurs zones de coup et un visage
  chacun. L'outil qui avait dessiné les pilleurs n'est plus dans le dépôt : leurs corps sont ceux
  du lot 1, posés par le moteur du lot 3 (`paint_foes.py`).
- Les vérifications : par le script (gauche = miroir exact de droite, pas de saut de plus de
  2 px dans les boucles) et par le jeu (`test_lot9`, 11 de plus) : les animations et les visages
  lus, les planches d'adversaire complètes, le coup qui frappe devant lui sur deux images, les
  pieds qui ne bougent pas en passant aux cases de 64, la chaise.
- Le jeu ne les fait pas encore apparaître : l'homme de main et le voleur entrent en scène avec
  les quêtes du village (étape 4), l'acheteur à la fin du chapitre (étape 6).

### 7 décembre 2026 : étape 4, les habitants et les quêtes du village

- Cinq habitants dessinés (Ingahy Rabe, Ingahy Bezaka, Ramatoa Hanta, Ramatoa Fanja, Kiady),
  avec les douze animations du lot 3 et six visages chacun ; Kiady couché sur sa natte (deux
  images de sommeil agité). Les objets des quêtes : la pierre de limite, les traces de
  chaussures de ville, les traces du zébu, le poteau du parc, les plantes de l'ombiasy, la corde.
- Une troisième sorte de quête, « village », et sa section dans le journal. Les habitants
  parlent comme la famille (sans entrer dans l'arbre) et rappellent ce qu'il reste à faire.
- Les trois quêtes jouées de bout en bout : le zébu suivi jusqu'au ravinala, le voleur ligoté
  qui avoue, le zébu qui suit le héros et revient au parc ; la pierre examinée, Ramatoa Hanta
  et la lampe, le guet jusqu'à la nuit, l'homme de main qui avoue, la réconciliation ; les
  plantes de l'ombiasy portées à Kiady, qui s'assoit guéri. L'homme de main qui ne voit pas le
  héros repart à l'aube.
- Une partie reprise au milieu, puis après les trois quêtes, retrouve chacun à sa place (le
  zébu détaché, Ramatoa Hanta près d'Ingahy Bezaka, Kiady assis). `test_lot9` : 96
  vérifications.

### 7 décembre 2026 : étape 5, Miantra Vahantrasoa

- Son personnage : tresses, tee-shirt bleu ciel, lambahoany vert et jaune, sandales, et un sac
  d'ordinateur en bandoulière (un accessoire de plus, ajouté au moteur du lot 1 sans le
  modifier). Les douze animations du lot 3 et « travailler sur l'ordinateur », assise, dans
  les quatre directions ; six visages. Son petit banc, une vieille pierre de limite, l'icône de
  son téléphone.
- Elle travaille à côté de l'épicerie, le seul endroit où le réseau passe. Assise, elle ne se
  lève pas pour parler des mains (comme Kiady couché).
- « La carte de Miantra » jouée de bout en bout : les retrouvailles, le téléphone prêté, trois
  pierres relevées (une en avance compte aussi), le téléphone rendu quand il prend autre chose
  puis redonné, une partie reprise au milieu, la demande de titre au guichet foncier, la
  récompense. La pierre de la rizière se relève sans faire avancer « La limite de la rizière ».
- Changé en route : sa carte ne montre pas la pierre déplacée (incohérent une fois la pierre
  remise), mais une demande de titre affichée au guichet foncier.
- `test_lot9` : 127 vérifications ; les comptes des autres tests mis à jour (11 quêtes,
  21 objets du monde, 35 éléments de décor).

### 8 décembre 2026 : étape 6, l'acheteur arrive (la fin du chapitre 1)

- Sa voiture : le vieux taxi du lot 4, repeint en bleu nuit, propre et neuf (il ne fume pas).
  Sa chaise pliante redessinée aux proportions d'un personnage assis (22 × 15) : l'assise
  arrivait à ses épaules.
- La scène, une fois la lettre du père donnée : le moteur, le héros qui va seul au bord de la
  cour, la voiture qui monte la piste et se gare, l'acheteur qui déplie sa chaise et parle de
  « racheter ces terres fatiguées », les chaussures qui brillent dans la poussière rouge,
  Miantra qui quitte son banc et demande ses papiers (« J'ai des papiers pour tout », les mots
  de l'homme de main), le demi-tour, « Ne signez rien », la pensée du héros (« Ne vends jamais
  la terre des ancêtres »).
- Vérifié : la scène se joue une fois, le héros figé pendant la scène seulement (il marche
  ensuite), Miantra retournée à son banc ; une partie reprise après elle ne la rejoue pas, et
  personne n'arrive. `test_lot9` : 157 vérifications.

### 8 décembre 2026 : étape 7, la lettre du père et les objets de l'histoire

- Dessins (`paint_story.py`) : la lettre dépliée sur une natte, au format du storyboard du
  lot 2 (une écriture penchée illisible, « Ne vends jamais la terre des ancêtres » soulignée
  deux fois, la vieille photo aux bords dentelés : le visage du père, passé au sépia) ;
  l'enveloppe usée ; le plan de terrain froissé et son gros plan (une carte du lot 7) ; la
  corde et l'angady des pilleurs.
- La lettre s'ouvre en plein écran quand Bebe Soa la donne : on regarde la photo, puis la
  transcription s'écrit sur la page de droite. « Quête accomplie », puis l'acheteur, attendent
  qu'on la referme. On la relit depuis le journal (un bouton avec l'enveloppe).
- « La limite de la rizière » a une étape de plus : le papier tombé de la poche de l'homme de
  main (ligoté ou enfui), à ramasser ; son gros plan montre la pierre marquée d'une croix et
  « tout racheter ». Ingahy Bezaka le regarde avant de se réconcilier avec Ramatoa Hanta.
- Sur la berge, les pilleurs partis, leur corde et leur angady donnent deux indices au carnet.
- Vérifié : la lettre garde les touches (L ne referme pas le journal dessous), la voiture
  n'arrive pas tant qu'on lit, une partie reprise retrouve le papier près de la pierre et les
  indices sur la berge. `test_lot9` : 178 vérifications.
