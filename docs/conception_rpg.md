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

Le contenu du chapitre 1 *(proposition à valider)* :

| Quête | Confiée par | Ce qu'il faut faire | Ce qu'elle rapporte |
|---|---|---|---|
| Ce que la forêt n'oublie pas (principale) | Bebe Soa, dès le chapitre | L'écouter ; trouver les fady de la forêt et les nommer devant l'Arbre ; revenir la voir | Une lettre du père : il n'a pas brisé le fady dont on l'accuse, quelqu'un voulait voir la famille partir |
| Le miel de l'Ancien | Toky | Prendre du miel à la ruche, l'offrir à l'Ancien | 1 hasina ; l'Ancien entre dans l'arbre |
| Le sanglier des rizières | Dadatoa Haja | Chasser le sanglier | 5 000 Ar |
| Une offrande pour Dadabe | Nenitoa Voahangy | Déposer une offrande au tombeau | 2 hasina |
| Les nuits d'Ony | Nirina | Consulter le sikidy, rassurer Nirina | Ony entre dans l'arbre |
| La confiance de Mamy | Mamy | Confirmer deux fady dans le carnet | 1 hasina |

Pour qui a passé le prologue, l'arbre se complète aussi en chemin : s'approcher de l'Ancien (près
des zébus) ou de Fara (sur la place) les fait entrer dans l'arbre ; Ony est dans les bras de
Nirina. Seule Nenitoa Lalao reste à placer au village.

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
| 10. Les Hautes Terres | Les lieux et les habitants du chapitre 2 |
| 11. Kabary et moraingy | La scène de joute, les animations du duel |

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
6. Intégrer le lot 8, puis commander le lot 9.

## 9. À faire relire par des Malgaches

- Les créatures et esprits : angatra, lolo, kalanoro, et les bêtes légendaires choisies comme boss.
- L'idée des esprits apaisés qui s'en vont en papillons (*lolo*).
- Les offrandes utilisées dans le jeu.
- Le bâton de bouvier comme arme du héros.
- Les ohabolana de la joute de kabary, et la place du moraingy (ses régions, ses règles).

## 10. Questions encore ouvertes

- ~~**Le temps**~~ : réglé à l'étape 4. Les jours et les nuits continuent, sans compte à rebours :
  le joueur se présente devant l'Arbre quand il se sent prêt.
- **Les compagnons** : Toky ou Mamy qui combattent à nos côtés, dès le chapitre 1 ou plus tard ?
  Je propose plus tard : un compagnon guidé par l'ordinateur demande beaucoup de réglages.
