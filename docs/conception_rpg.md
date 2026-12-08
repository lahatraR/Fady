# FADY — Conception du RPG

*Version 1, 5 décembre 2026. Remplace la boucle roguelike du GDD (sections 5 à 8). À valider avant
d'écrire le code.*

## 1. La vision en une phrase

FADY devient un **RPG d'action en vue de dessus** : le héros revient à Madagascar pour les
funérailles de son grand-père, découvre que quelqu'un brise les fady exprès pour attirer la colère
des ancêtres sur sa famille, et remonte la piste à travers l'île. **Connaître les fady rend fort,
les ignorer rend faible** : c'est la règle de l'enquête, de l'histoire et du combat.

## 2. Ce qui reste, ce qui change

| On garde | On change |
|---|---|
| Le prologue, tel qu'il est (l'appel, Ivato, Tana, la route, le village) | Plus de « parties » qu'on recommence : une histoire continue, en chapitres |
| Les fady qu'on déduit (indices, habitants, sikidy, carnet) | Les fady du chapitre sont écrits par l'histoire, plus tirés au hasard |
| Le jugement devant l'Arbre des razana | Il devient le grand moment du chapitre : nommer les fady ouvre le dernier affrontement |
| Le village vivant, la famille, l'arbre, l'argent, le dialogue à choix | On y ajoute le combat, les quêtes, l'équipement |
| Le souffle, le hasina, le tody | Ils prennent un rôle de combat (section 4) |

## 3. La boucle de jeu

1. **Explorer** : le village, la forêt, puis d'autres régions. Les gens vivent, parlent, ont des
   quêtes.
2. **Enquêter** : observer, écouter, consulter l'ombiasy. Le carnet se remplit d'indices, de
   soupçons, de fady confirmés.
3. **Affronter** : des créatures, des esprits et des profanateurs. Ce qu'on sait des fady change le
   combat.
4. **Comprendre** : chaque chapitre se termine par une révélation sur la famille (le père, Dadabe,
   le secret de Bebe Soa) et ouvre la route vers la région suivante.

## 4. Le combat : l'action en temps réel

### Les commandes (clavier et souris ; manette plus tard)

| Action | Touches | Ce que ça fait |
|---|---|---|
| Se déplacer | ZQSD ou flèches | Comme aujourd'hui |
| Frapper | J ou clic gauche | Un coup de bâton de bouvier, enchaînable en 3 coups |
| Esquiver | Espace | Un pas rapide, invincible un court instant |
| Parer | K ou clic droit (maintenu) | Bloque les coups de face ; une parade au bon moment déséquilibre l'ennemi |
| Offrir, apaiser, parler | E | Comme « interagir » aujourd'hui : l'offrande face à un esprit |
| Kabary | F (l'ancien sifflement) | Un pouvoir de parole appris des anciens, coûte du hasina |

### Les jauges

- **Le souffle** : la vie. 5 souffles au départ (au lieu de 3), un coup en coûte 1. On en
  regagne en mangeant, en se reposant, chez l'ombiasy.
- **Le hasina** : l'énergie des pouvoirs (kabary, protections, offrandes). Il se gagne en
  respectant les fady et en aidant les gens.
- **Le tody** : la colère du monde. Briser un fady le fait monter : les ennemis frappent plus fort,
  le monde s'assombrit (le rendu « monde en colère » existe déjà). Il redescend avec des offrandes
  et des réparations.

### Les fady dans le combat

- Chaque lieu a ses fady actifs : ne pas se battre chaussé dans le bois sacré, ne pas frapper en
  direction d'un tombeau, ne pas siffler la nuit, ne pas tuer tel animal...
- Un fady brisé pendant le combat : le tody monte, l'éclair rouge actuel, et l'ennemi gagne en
  force.
- Un fady respecté au bon moment donne un avantage : un esprit qui se calme, une créature qui
  recule, un allié qui vient aider.
- **L'enquête reste indispensable** : avant certains affrontements, il faut avoir découvert les
  fady de l'ennemi (par les indices et le sikidy). Sinon, il est presque impossible à vaincre.

### Trois sortes d'adversaires

- **Les esprits (on les apaise, on ne les tue pas)** : angatra, lolo. On esquive leurs attaques et
  on les calme avec la bonne offrande ou le bon geste. Apaisés, ils s'en vont (par exemple en
  papillons : en malgache, *lolo* désigne aussi le papillon, à faire confirmer).
- **Les créatures** : kalanoro, sangliers, bêtes légendaires (boss). Elles sont mises en fuite ou
  vaincues.
- **Les humains qui profanent** : pilleurs de tombeaux, voleurs de zébus, l'homme de main de
  l'antagoniste. Ils sont mis hors de combat, puis ligotés ou en fuite : jamais de mort.

**Jamais** : les razana (les ancêtres) comme ennemis, l'ombiasy comme monstre, un vrai rituel
(funérailles, retournement des morts, possession) en spectacle.

### Les lieux de combat et les adversaires du chapitre 1 (étape 6, proposition à valider)

Les lieux du lot 8b sont montés dans la carte, à l'écart du village. On y entre par un passage
(« E : Entrer dans la clairière » à l'orée du bois sacré, « E : Descendre sur la berge » au bord de
la rivière) : un fondu au noir, et la caméra ne montre plus que le lieu. On en repart de même.
L'horloge, le HUD et les quêtes continuent ; la nuit, le lieu est teinté comme la carte et ses
lucioles s'allument.

| Lieu | Le jour | La nuit |
|---|---|---|
| Clairière du bois sacré | Le kalanoro | Un angatra et quatre lolo |
| Berge de la rivière | Deux pilleurs de tombeaux (bâton, fronde) | Le lalomena (mini-boss) |

Après le jugement réussi, le **songomby** occupe seul la clairière : c'est le dernier
affrontement du chapitre (« nommer les fady ouvre le dernier affrontement »).

Les adversaires n'existent que pendant qu'on est dans le lieu. Une rencontre menée à sa fin ne
revient plus de tout le chapitre : la sauvegarde du chapitre la retient.

| Adversaire | Comment on l'affronte | Comment ça finit | Hasina |
|---|---|---|---|
| Angatra | Le bâton le traverse. Parer son souffle de brume le calme (la garde compte 1, la parade 2 ; il lui en faut 3) | Calmé, il attend une offrande (E). Il se dissipe en brume légère. Sans offrande, il s'agite de nouveau au bout de 12 s | 2 |
| Lolo | Le bâton les traverse. Parer un élan suffit | Chacune redevient papillon de nuit | 0 |
| Kalanoro | Trop vif pour le bâton. Il lance des graines, chipe ce qu'on a en main et se cache dans un buisson (celui qui remue le plus) | Fouiller le bon buisson (E) : il rend l'objet et s'enfuit | 1 |
| Pilleurs | 5 coups chacun ; la parade déséquilibre celui au bâton ; la fronde tire de loin | À genoux, on a 7 s pour le ligoter (E) : il avoue qu'un homme de la ville les paie. Sinon il s'enfuit | 1 par pilleur ligoté |
| Lalomena | 14 coups ; de près il charge, de loin il soulève trois vagues qui ne se parent pas | Il replonge dans la rivière | 2 |
| Songomby | 24 coups ; la charge, le nuage qui gratte, le piétinement (son onde ne se pare pas). Si la région est en colère, seconde phase à mi-courage | Le monde en paix : il se calme. Sinon il s'enfuit, toujours en colère | 4 calmé, 2 enfui |

Les offrandes s'achètent à l'étal de l'épicier : des bananes (500 Ar), du riz dans une feuille de
bananier (400 Ar), des bonbons (200 Ar). Le miel de la ruche compte aussi. On n'en porte qu'une à
la fois. Le hasina « se gagne en respectant les fady et en aidant les gens » : aider une âme perdue,
empêcher un pillage rapportent ; faire fuir une bête rapporte moins que l'apaiser. Tous les
réglages sont dans `CombatRules` et `HasinaRules`.

Le lot 8a est intégré : le héros dessiné en combat, les effets (éclats, poussière, traînée du
bâton, fady brisé, offrande acceptée, esprit apaisé, lumière du hasina, ombres du tody) et
l'interface (5 perles de souffle, jauges du hasina et du tody en bois sculpté, barre du boss,
pictos des fady connus, touches dessinées dans les invites).

Pas encore fait : les fady qui changent le combat (l'ennemi plus fort quand le tody monte, un
fady respecté qui donne un avantage), à part la seconde phase du songomby ; le kabary en combat
et le sikidy qui révèle une faiblesse (leurs effets sont déjà dessinés).

### Perdre

À bout de souffle, le héros s'évanouit et se réveille chez Bebe Soa. Il perd un peu d'argent et de
hasina, et la journée avance. Il garde tout ce qu'il a appris. On ne recommence jamais le chapitre
depuis le début.

Réglages actuels (étape 4, dans `ChapterRules`) : l'évanouissement coûte un dixième de l'argent
(arrondi à la centaine) et 2 hasina, et le héros se réveille le lendemain matin. Briser un fady sans
le savoir coûte aussi un souffle.

Au jugement, s'il manque des fady, rien n'est perdu : les razana attendront, et le joueur reprend
l'enquête. L'Arbre des razana n'écoute qu'une parole par jour, pour qu'on ne puisse pas deviner les
fady en accusant au hasard encore et encore. Les fausses accusations coûtent toujours du tody.

### Les deux autres combats, plus tard

- **La joute de kabary** : un duel de paroles devant le village. On répond avec le bon ohabolana
  (proverbe), au bon moment. Pour les conflits de l'intrigue, sans violence. Il s'appuie sur le
  dialogue à choix qui existe déjà.
- **Le moraingy** : le combat traditionnel à mains nues, en duel dans un cercle de spectateurs.
  Pour un grand moment de l'histoire.

## 5. Grandir sans « monter de niveau »

Pas de points d'expérience à accumuler en tuant : on devient plus fort **en apprenant** et **en
s'équipant**.

- **Le savoir** : chaque fady confirmé, chaque proverbe appris, chaque geste enseigné par un ancien
  (une parade de Dadatoa Haja, un kabary de l'Ancien) débloque un pouvoir ou une protection.
- **L'équipement** : un bâton, un lamba (protection), des sandales ou les pieds nus (certains fady
  portent sur les chaussures), des offrandes à porter sur soi. On l'achète en ariary, on le reçoit
  en cadeau, on le trouve.
- **La famille** : retrouver et aider chacun de ses membres apporte un soutien (un soin, un objet,
  un indice, un compagnon plus tard).

## 6. L'histoire et les intrigues (proposition à valider)

### Le fil rouge

Depuis la mort de Dadabe, les malheurs s'enchaînent au village : rizières abîmées, zébus malades,
esprits agités. Ce n'est pas le hasard : **quelqu'un brise les fady exprès** pour que la famille
croie à une malédiction, abandonne la terre des ancêtres et la vende. Le héros remonte cette piste.

Ce que le prologue a déjà semé :

- **Le père**, parti il y a vingt ans : son visage est arraché de la vieille photo. Personne n'en
  parle. Pourquoi est-il parti, et quel fady a-t-il brisé ?
- **Dadabe** a demandé le héros à la fin. Qu'avait-il à lui dire ?
- **L'Ancien**, le frère de Dadabe, connaît tous les fady... et se tait sur certains.
- **Mamy** en veut au héros d'être parti : allié ou rival ?
- **Fara et Toky** : des liens de famille « supposés, à confirmer » dans l'arbre.
- **La rivière en crue** que Dadabe a traversée jeune : une histoire que le village raconte.

### Les chapitres

| Chapitre | Région | Ce qui s'y passe | Ce qu'on découvre |
|---|---|---|---|
| Prologue | Analamanga → Atsinanana | Le retour, les retrouvailles, la veillée (fait) | La famille, la photo déchirée |
| 1. La forêt de l'Est | Atsinanana | Les fady brisés au village et dans la forêt ; les premiers esprits en colère ; un premier profanateur | Les malheurs sont provoqués ; une lettre du père |
| 2. Les Hautes Terres | à choisir sur la carte | Sur la trace du père ; une joute de kabary contre un notable | Pourquoi le père est parti |
| 3. et suivants | Ouest, Sud... | Le réseau de l'antagoniste ; un duel de moraingy | Le secret de Bebe Soa, le dernier vœu de Dadabe |
| Fin | Retour au village | Le grand jugement devant l'Arbre des razana | La famille réunie |

### Les quêtes

- **Principales** : le fil rouge, chapitre par chapitre.
- **De famille** : une par parent (elles complètent l'arbre : Nenitoa Lalao, Fara, Ony, l'Ancien
  manquent aujourd'hui si l'on passe le prologue).
- **Du village** : les habitants ont leurs propres soucis (un zébu perdu, une dispute, un enfant
  malade).
- **Le journal** : un nouvel écran (dans le style du lot 7) liste les quêtes et leur avancée.

#### Ce qui est en place (étape 5)

Les quêtes sont des données (`game/data/quests.json`), comme les fady : on en ajoute une sans
toucher au code. Une quête est confiée par un parent, ou commence avec le chapitre. Chaque étape
se termine soit en parlant à quelqu'un (il dit alors les répliques de l'étape), soit quand une
condition devient vraie : le chapitre terminé, un nombre d'indices, de consultations du sikidy ou
de fady confirmés dans le carnet, un parent retrouvé, un geste (prendre le miel, l'offrir à
l'Ancien), un adversaire mis en fuite, une offrande déposée. Un fait arrivé avant que la quête
commence compte aussi.

Le journal s'ouvre avec **L** ou depuis le menu pause. Le panneau « Ton but » montre l'étape en
cours de la quête principale ; le carnet et le conseil n'y apparaissent que pendant l'enquête.

Un **repère** discret (un petit chevron ocre) montre où aller quand le but est précis : la
personne à qui parler, la porte de l'ombiasy quand il faut le consulter, l'Arbre des razana
quand on peut aller au jugement. Hors de l'écran, il attend au bord, tourné vers le but ; il
s'efface tout près (le message « E » prend le relais) et pendant les scènes. Pendant l'enquête
(explorer, relever des indices), il se tait : c'est au joueur de chercher. Le prologue a le même
panneau et le même repère dans les tableaux où l'on joue.

Le contenu du chapitre 1 *(proposition à valider)* :

| Quête | Confiée par | Ce qu'il faut faire | Ce qu'elle rapporte |
|---|---|---|---|
| Ce que la forêt n'oublie pas (principale) | Bebe Soa, dès le chapitre | L'écouter ; trouver les fady de la forêt et les nommer devant l'Arbre ; revenir la voir | Une lettre du père : il n'a pas brisé le fady dont on l'accuse, quelqu'un voulait voir la famille partir |
| Le miel de l'Ancien | Toky | Prendre du miel à la ruche, l'offrir à l'Ancien | 1 hasina ; l'Ancien entre dans l'arbre |
| Le sanglier des rizières | Dadatoa Haja | Chasser le sanglier | 5 000 Ar |
| Le panier de Nenitoa Lalao | Nenitoa Lalao | Porter son panier, du bord de la route jusqu'à sa natte | 2 000 Ar ; la rumeur de l'homme qui achète des terres |
| Une offrande pour Dadabe | Nenitoa Voahangy | Déposer une offrande au tombeau | 2 hasina |
| Les nuits d'Ony | Nirina | Consulter le sikidy, rassurer Nirina | Ony entre dans l'arbre |
| La confiance de Mamy | Mamy | Confirmer deux fady dans le carnet | 1 hasina |

Les quêtes du village (lot 9), confiées par des habitants qui ne sont pas de la famille, ont
leur section dans le journal. Chacune rattache le village à l'intrigue : quelqu'un paie des
hommes pour que les familles vendent leurs terres.

| Quête | Confiée par | Ce qu'il faut faire | Ce qu'elle rapporte |
|---|---|---|---|
| Le zébu perdu | Ingahy Rabe, le vieux bouvier | Suivre les traces au-delà du gué, chasser ou ligoter le voleur, ramener le zébu au parc | 3 000 Ar et 1 hasina ; le voleur était payé pour vider les parcs |
| La limite de la rizière | Ingahy Bezaka | Examiner la pierre, parler à Ramatoa Hanta, guetter la nuit, chasser ou ligoter l'homme de main | 3 000 Ar et 1 hasina ; les voisins se réconcilient |
| L'enfant malade | Ramatoa Fanja | Demander des plantes à l'ombiasy, les porter à Kiady | 2 hasina ; l'ombiasy conseille aussi le centre de santé |
| La carte de Miantra | Miantra Vahantrasoa, l'amie d'enfance | Relever trois pierres de limite avec son téléphone, le lui rapporter | 1 hasina ; une demande de titre sur les terres du village est affichée au guichet foncier |

**La fin du chapitre 1** (lot 9) : Bebe Soa donne la lettre du père, qui s'ouvre en plein écran
(la lettre dépliée, la vieille photo glissée dedans : le visage du père ; ce qu'elle dit s'écrit
à côté). On la relit depuis le journal. Puis une scène courte, jouée une seule fois. L'acheteur, Andriamatoa Rakotobe, arrive en voiture, s'assoit sur sa chaise pliante
dans la cour et propose poliment de « racheter ces terres fatiguées ». Le héros regarde ses
chaussures, qui brillent dans la poussière rouge ; Miantra demande à voir ses papiers. Il repart
en souriant, sans rien avoir montré.

Pour qui a passé le prologue, l'arbre se complète aussi en chemin : s'approcher de l'Ancien (près
des zébus) ou de Fara (sur la place) les fait entrer dans l'arbre ; Ony est dans les bras de
Nirina. Nenitoa Lalao, elle, arrive de Tana par le taxi-brousse : elle attend au bord de la
route, son panier à ses pieds, puis tient son étal près de la place (lot 9).

**Le chapitre en cours est sauvegardé** : Quitter puis Continuer reprend le même jour, avec le
même souffle, le même hasina, les mêmes graines, les indices et les consultations du carnet, et
l'Arbre se souvient d'avoir déjà écouté ce jour-là. Un nouveau chapitre repart de zéro.

## 7. Les lots de dessins à venir

Les lots 1 à 7 sont utilisés. Chaque nouveau lot est commandé à Claude Design par un prompt (dans
`docs/`), livré dans `Design/`, puis intégré.

| Lot | Contenu |
|---|---|
| **8. Combat** | Les animations de combat du héros, les ennemis du chapitre 1 et leur boss, les effets (coups, hasina, apaisement, fady brisé), l'interface de combat |
| 9. Intrigue et quêtes | L'antagoniste et ses hommes, les nouveaux personnages de quête, les objets et l'équipement, l'écran du journal |
| 10. Paysages vivants | La carte du chapitre 1 peinte pour de bon, l'eau, la végétation, les lieux de combat refaits, leurs entrées, les heures du jour, les lumières, la vie du décor, des mouvements plus doux pour le héros (voir la section 11) |
| 11. Les Hautes Terres | Les lieux et les habitants du chapitre 2 |
| 12. Kabary et moraingy | La scène de joute, les animations du duel |

## 8. L'ordre de travail

1. Valider ce document. *(fait)*
2. Envoyer le prompt du lot 8 à Claude Design (`docs/prompt_lot8_combat.md`). *(fait)*
3. En attendant les dessins, construire le combat avec des images provisoires : un seul ennemi dans
   la forêt, réglé jusqu'à ce qu'il soit agréable à jouer (réactivité, recul, petits effets).
   *(fait ; le sanglier du lot 8b a remplacé l'ennemi provisoire)*
4. Retirer les restes du roguelike : renommer « run », le souffle et l'évanouissement de la
   section 4, la fin du chapitre sans compte à rebours punitif. *(fait)*
5. Le journal de quêtes, la quête principale du chapitre 1, les quêtes de famille. Avec elles, la
   sauvegarde du chapitre en cours. *(fait ; voir la section 6)*
6. Intégrer le lot 8, puis commander le lot 9. *(lot 8b intégré : voir « Les lieux de combat »
   dans la section 4 ; lot 8a intégré, voir l'étape 8 ; le prompt du lot 9 est écrit)*
7. La fluidité côté jeu (section 11), sans attendre de nouveaux dessins. *(fait : image fluide,
   héros qui accélère et freine, caméra avec avance, jours de 6 minutes, messages en file)*
8. Les dessins sont désormais faits en interne (plus de Claude Design) : le lot 10a (la carte
   peinte et sa végétation) *(fait)*, puis le lot 8a (le héros en combat, les effets,
   l'interface) *(fait : voir `Design/FADY_lot8a_combat/LISEZMOI.md`)*, le lot
   10b (les lumières de la nuit, les ombres des nuages, les feuilles, la vapeur *(fait)* ; les
   heures du jour par tables de couleurs, les fenêtres éclairées, les oiseaux), le lot 9.

## 9. À faire relire par des Malgaches

- Les créatures et esprits : angatra, lolo, kalanoro, et les bêtes légendaires choisies comme boss
  (le songomby, boss du chapitre 1 ; le lalomena, la bête de la rivière, son mini-boss).
- Le kalanoro farceur qui chipe un objet et se cache dans un buisson.
- Les pilleurs de tombeaux payés par « un homme de la ville » : ne viser aucun groupe réel.
- L'idée des esprits apaisés qui s'en vont en papillons (*lolo*).
- Les offrandes utilisées dans le jeu, et celles qu'un angatra accepte (bananes, riz dans une
  feuille de bananier, bonbons, miel).
- Le bâton de bouvier comme arme du héros.
- Les ohabolana de la joute de kabary, et la place du moraingy (ses régions, ses règles).

## 10. Questions encore ouvertes

- ~~**Le temps**~~ : réglé à l'étape 4. Les jours et les nuits continuent, sans compte à rebours :
  le joueur se présente devant l'Arbre quand il se sent prêt.
- **Les compagnons** : Toky ou Mamy qui combattent à nos côtés, dès le chapitre 1 ou plus tard ?
  Je propose plus tard : un compagnon guidé par l'ordinateur demande beaucoup de réglages.

## 11. La beauté et la fluidité (proposition à valider)

But : un jeu en pixel art qui ne paraisse jamais « fait à la hâte » ni pressé. Le joueur doit
avoir envie de regarder le paysage, et le temps de le faire.

### Ce qui fait « précipité » aujourd'hui (constaté sur les captures du 6 décembre 2026)

- **Le décor.** La carte est encore celle du prototype :
  - des rectangles de tuiles posés côte à côte, aux bords droits (la cour, le chemin, la rivière) ;
  - un voile vert sur la forêt, un polygone sombre pour le bois sacré ;
  - les noms de lieux écrits sur le sol ;
  - des arbres plantés un par un sur un fond vide.

  Les dessins du lot 5 sont eux-mêmes assez plats : Claude Design les a produits par programme.
- **Le mouvement :**
  - la physique est calculée 60 fois par seconde, sans interpolation : sur un écran à 120 ou
    144 Hz, le héros et la caméra avancent par petits à-coups ;
  - le héros démarre et s'arrête net ;
  - il marche à 220 px/s, avec une marche de 6 images que le jeu accélère d'une fois et demie :
    les pieds glissent, l'allure paraît pressée.
- **Le temps.** Un jour dure 2 minutes, une nuit 1 minute, et la nuit tombe en 2 secondes. Le héros
  le dit lui-même : « La nuit tombe si vite ».
- **Les textes :**
  - un message chasse le précédent avant qu'on ait fini de le lire ;
  - l'aide des touches reste affichée en permanence sur deux lignes ;
  - les bulles se chevauchent ;
  - à l'arrivée au village, quatre textes s'affichent en même temps.

### Côté jeu, sans attendre de nouveaux dessins (étape 7)

1. **Une image fluide :**
   - l'interpolation physique de Godot, pour que le mouvement suive la fréquence de l'écran ;
   - une remise à zéro à chaque saut de position (entrée dans un lieu, chargement).
2. **Le héros :**
   - une accélération et un freinage courts (environ 0,08 s et 0,12 s) ;
   - une marche plus posée (environ 170 px/s au lieu de 220) ;
   - une animation réglée sur la vitesse, pour que les pieds ne glissent plus.
3. **La caméra :** un lissage plus doux et une légère avance dans le sens de la marche, sans
   tremblement à l'arrêt.
4. **Le temps :**
   - un jour d'environ 6 minutes et une nuit d'environ 3 minutes ;
   - une aube et un crépuscule ;
   - des passages de 20 à 30 secondes au lieu de 2.

   À valider : le jugement donne une parole par jour, donc des jours plus longs le rendent plus
   lent.
5. **Les textes :**
   - une file d'attente : un message à la fois, chacun au moins 3 secondes, puis un fondu ;
   - l'aide des touches seulement pendant les premières minutes, ensuite sur H ;
   - des bulles qui s'écartent l'une de l'autre ;
   - une arrivée au village où les messages viennent l'un après l'autre.
6. **Les menus :** une ouverture et une fermeture en fondu court partout (journal, carnet, pause,
   dialogue).
7. **Un peu de vie dans le décor actuel :**
   - l'eau qui ondule ;
   - les palmes et les herbes qui bougent au vent ;
   - des ombres de nuages qui passent.

   Ce sont des effets programmés (shaders), gardés ensuite avec le lot 10.

### Avec le lot 10 (étape 8)

*Lot 10a fait (voir `Design/FADY_lot10_paysages/LISEZMOI.md`) : un seul sol peint, le courant
animé sur l'eau, 202 plantes triées avec les personnages, les grands arbres qui s'effacent quand
le héros passe derrière. Les collisions restent celles des éléments du décor (pas de masque de
marche) : c'est plus simple, et ça suffit pour cette carte.*

- La carte reconstruite à partir du sol peint, avec :
  - les éléments du milieu triés avec les personnages ;
  - les feuillages du premier plan, qui deviennent transparents quand le héros passe dessous ;
  - les collisions lues dans le masque de marche.
- Les heures du jour par tables de couleurs (aube, jour, heure dorée, crépuscule, nuit, monde en
  colère) au lieu du voile bleu ; les lumières de la nuit en halos.
- Les animations d'ambiance semées dans la carte (oiseaux, fumée, linge, eau).
- La nouvelle marche du héros, réglée avec son `stride_px`.
