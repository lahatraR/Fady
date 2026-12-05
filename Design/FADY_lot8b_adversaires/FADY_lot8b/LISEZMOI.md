# FADY — Lot 8b : adversaires du chapitre 1 (forêt de l'Est, Atsinanana)

## Règles communes

- Comme au lot 8a : pixel art natif, à afficher ×2, filtre « Nearest ». Palette 28, **aucune couleur ajoutée.** Ombre douce dessinée sous chaque adversaire.
- `left` est le miroir exact de `right`. Ce qui flotte ou vole (angatra, lolo) n'a que `left` et `right`.
- Pour chaque adversaire (`foes/<nom>/`) :
  - une planche par animation (PNG + SVG), une ligne par direction ;
  - un atlas ;
  - un JSON : cadence, boucle, case, ancre, lignes, `hurtbox` par direction, et pour les attaques `active_frames` + `hitbox` ;
  - un SpriteFrames `.tres` (animations `<animation>_<direction>`).
- Rectangles `[x, y, largeur, hauteur]` relatifs à l'ancre. Pour les créatures dessinées à la main, la hitbox est la zone devant le corps sur les images actives, étendue de la portée de l'attaque. Ajustez-la en jeu si besoin.

**Lisibilité.** Chaque attaque a une préparation visible d'au moins 0,4 s (animation `telegraph`, ou `tele_*` pour le boss) :
- l'angatra se gonfle et ses yeux passent du bleu au jaune ;
- les lolo grossissent et tournoient ;
- le kalanoro se ramasse, le bras armé ;
- le sanglier gratte le sol ;
- le pilleur lève le bâton ou fait tourner la fronde ;
- le lalomena baisse la tête, ses cornes rougissent et il frappe l'eau du sabot ;
- le songomby gratte le sol, gonfle les naseaux ou se cabre.

## 1. Les adversaires

### Angatra — esprit errant (esprit)

Case 32 × 48, ancre (16, 45), directions : left, right. Fin du combat : **`appeased`, il se dissipe en brume (à jouer avec l’effet `appease` du lot 8a)**.

| Animation | Images | Images/s | Boucle | Images actives | Hitbox (right) |
|---|---|---|---|---|---|
| `idle` | 4 | 6 | oui | — | — |
| `move` | 4 | 8 | oui | — | — |
| `telegraph` | 6 | 10 | non | — | — |
| `attack` | 4 | 10 | non | 1, 2 | [4, -29, 17, 21] |
| `hurt` | 3 | 12 | non | — | — |
| `appeased` | 8 | 8 | non | — | — |

Silhouette de brume pâle aux bords tramés, sans contour, avec des yeux qui luisent doucement. Rien de gore. Son attaque est un souffle de brume froide (projectile `cold_mist`).

### Lolo — petites lueurs (esprit)

Case 16 × 16, ancre (8, 14), directions : left, right. Fin du combat : **`appeased`, elles deviennent des papillons de nuit**.

| Animation | Images | Images/s | Boucle | Images actives | Hitbox (right) |
|---|---|---|---|---|---|
| `idle` | 4 | 10 | oui | — | — |
| `move` | 4 | 12 | oui | — | — |
| `telegraph` | 4 | 10 | non | — | — |
| `attack` | 3 | 14 | non | 0, 1, 2 | [-3, -10, 11, 6] |
| `hurt` | 2 | 12 | non | — | — |
| `appeased` | 6 | 8 | non | — | — |

Elles volent en groupe : instanciez-en 3 à 6 avec un décalage de phase.

### Kalanoro — petit être de la forêt (créature)

Case 32 × 32, ancre (16, 29), directions : down, left, right, up. Fin du combat : **`flee`, il plonge dans un buisson**.

| Animation | Images | Images/s | Boucle | Images actives | Hitbox (right) |
|---|---|---|---|---|---|
| `idle` | 4 | 6 | oui | — | — |
| `move` | 6 | 12 | oui | — | — |
| `telegraph` | 5 | 10 | non | — | — |
| `attack` | 3 | 12 | non | 1 | [1, -17, 13, 15] |
| `hurt` | 3 | 12 | non | — | — |
| `flee` | 6 | 12 | non | — | — |
| `hide` | 4 | 8 | non | — | — |
| `steal` | 4 | 10 | non | — | — |

Cheveux très longs jusqu'aux pieds, pieds tournés vers l'arrière (le talon devant), pagne de feuilles. En plus du tableau : `hide` (il se ramasse pour se cacher dans `prop_bush`) et `steal` (il chipe un objet). Il jette des graines (projectile `seed`). **On ne le frappe jamais** : on le déjoue ou on le fait fuir.

### Sanglier sauvage (créature)

Case 32 × 32, ancre (16, 29), directions : down, left, right, up. Fin du combat : **`flee`, queue dressée, blessé dans son orgueil**.

| Animation | Images | Images/s | Boucle | Images actives | Hitbox (right) |
|---|---|---|---|---|---|
| `idle` | 4 | 4 | oui | — | — |
| `move` | 4 | 8 | oui | — | — |
| `telegraph` | 6 | 12 | non | — | — |
| `attack` | 4 | 14 | oui | 0, 1, 2, 3 | [9, -15, 11, 12] |
| `hurt` | 3 | 12 | non | — | — |
| `flee` | 6 | 14 | oui | — | — |

### Pilleur au bâton (humain)

Cases de 32 × 32, ancre (16, 29). `telegraph` et `attack` sont en 64 × 64, ancre (32, 45), comme les attaques du héros. 4 directions. Fin du combat : **`surrender` (à genoux, mains levées, bâton au sol), puis `bound` (assis, ligoté) ou `flee` (il s’enfuit)**.

| Animation | Images | Images/s | Boucle | Images actives | Hitbox (right) |
|---|---|---|---|---|---|
| `idle` | 4 | 6 | oui | — | — |
| `move` | 6 | 14 | oui | — | — |
| `telegraph` | 5 | 10 | non | — | — |
| `attack` | 3 | 12 | non | 0, 1 | [0, -13, 21, 17] |
| `hurt` | 3 | 12 | non | — | — |
| `surrender` | 6 | 8 | non | — | — |
| `bound` | 2 | 2 | oui | — | — |
| `flee` | 6 | 14 | oui | — | — |

### Pilleur à la fronde (humain)

Cases de 32 × 32, ancre (16, 29). `telegraph` et `attack` sont en 64 × 64, ancre (32, 45), comme les attaques du héros. 4 directions. Fin du combat : **comme le pilleur au bâton**.

| Animation | Images | Images/s | Boucle | Images actives | Hitbox (right) |
|---|---|---|---|---|---|
| `idle` | 4 | 6 | oui | — | — |
| `move` | 6 | 14 | oui | — | — |
| `telegraph` | 5 | 10 | non | — | — |
| `attack` | 3 | 12 | non | 0 | {'projectile_spawn': [6, -13]} |
| `hurt` | 3 | 12 | non | — | — |
| `surrender` | 6 | 8 | non | — | — |
| `bound` | 2 | 2 | oui | — | — |
| `flee` | 6 | 14 | oui | — | — |

Les pilleurs sont montés avec les pièces modulaires des lots 1 et 4. Le bas du visage est couvert d'un tissu gris. Leurs vêtements sont ordinaires : ils ne représentent aucune région ni aucun groupe. La fronde tire une pierre (projectile `stone`) ; le point de départ est dans `hitbox.<dir>.projectile_spawn`.

## 2. Le mini-boss d'Atsinanana : le lalomena

Le « bœuf des eaux » aux cornes rouges, tiré des contes. Il sort de la rivière, sur la berge de nuit. Case 64 × 64, ancre (32, 58), 4 directions. **Fin du combat : il replonge dans la rivière (`flee`).**

Ses deux attaques ont la même préparation (`telegraph`) :
- `attack` : une charge, cornes basses, en ligne droite ;
- la vague : il frappe la rivière et une vague part devant lui (projectile `river_wave`).

### Lalomena — détail

Case 64 × 64, ancre (32, 58), directions : down, left, right, up. Fin du combat : **`flee`, il replonge**.

| Animation | Images | Images/s | Boucle | Images actives | Hitbox (right) |
|---|---|---|---|---|---|
| `idle` | 4 | 4 | oui | — | — |
| `move` | 4 | 6 | oui | — | — |
| `telegraph` | 6 | 10 | non | — | — |
| `attack` | 6 | 12 | non | 1, 2, 3 | [22, -36, 15, 27] |
| `hurt` | 3 | 12 | non | — | — |
| `flee` | 6 | 8 | non | — | — |

## 3. Le boss de la province de Toamasina : le songomby

Une bête des contes : corps de bœuf, tête de cheval sans cornes, grandes oreilles qui lui tombent sur les yeux, pelage tacheté. Case 96 × 96, ancre (48, 88), 4 directions.

Trois attaques, chacune avec sa préparation :

| Attaque | Préparation | Coup | Projectile |
|---|---|---|---|
| Charge | `tele_charge` (8 images à 12 i/s, 0,67 s) : il gratte le sol, tête basse | `charge` | — |
| Lay (poils qui grattent) | `tele_lay` (6 images à 10 i/s, 0,6 s) : les naseaux se gonflent | `lay` | `lay_cloud` |
| Piétinement | `tele_stomp` (6 images à 8 i/s, 0,75 s) : il se cabre | `stomp` | `stomp_ring` (onde au sol) |

**Seconde phase** (quand le tody est haut) : `songomby_phase2`. Ce sont les mêmes animations, en gris et indigo, avec les yeux rouge fady. **Fin du combat :** `calm` (il se couche, tête basse : apaisé) ou `flee` (mis en fuite). Il n'est jamais tué.

### Songomby — détail (phase 1 ; la phase 2 a les mêmes valeurs)

Case 96 × 96, ancre (48, 88), directions : down, left, right, up. Fin du combat : **`calm` ou `flee`**.

| Animation | Images | Images/s | Boucle | Images actives | Hitbox (right) |
|---|---|---|---|---|---|
| `idle` | 4 | 4 | oui | — | — |
| `move` | 6 | 10 | oui | — | — |
| `tele_charge` | 8 | 12 | non | — | — |
| `charge` | 6 | 14 | oui | 0, 1, 2, 3, 4, 5 | [35, -57, 17, 42] |
| `tele_lay` | 6 | 10 | non | — | — |
| `lay` | 4 | 10 | non | 1, 2 | [35, -61, 17, 45] |
| `tele_stomp` | 6 | 8 | non | — | — |
| `stomp` | 4 | 10 | non | 1, 2 | [-30, -12, 60, 24] |
| `hurt` | 3 | 12 | non | — | — |
| `calm` | 4 | 4 | non | — | — |
| `flee` | 6 | 14 | oui | — | — |

## 4. Projectiles (`foes/projectiles/`)

| Projectile | Taille | Images | Images/s | Lancé par |
|---|---|---|---|---|
| `cold_mist` | 16 × 16 | 4 | 10 | angatra |
| `seed` | 8 × 8 | 2 | 12 | kalanoro |
| `stone` | 8 × 8 | 2 | 12 | raider_sling |
| `river_wave` | 32 × 16 | 4 | 8 | lalomena |
| `lay_cloud` | 32 × 32 | 6 | 10 | songomby |
| `stomp_ring` | 64 × 32 | 5 | 12 | songomby |

## 5. Les lieux de combat (`sites/`)

Scènes-modèles de 1152 × 648 en 3 calques (`bg`, `mid`, `fg`), en jour, nuit et « monde en colère ». Les SVG sont fournis pour le jour. La nuit a un calque de lueurs (`_night_lights`, lucioles).

- **Clairière du bois sacré** (`sacred_grove`) : Clairière ronde, grand arbre ancien et offrandes à son pied. Buissons (cachettes du kalanoro), rocher, tronc couché, hautes herbes. Les feuillages du premier plan passent devant les combattants.
- **Berge de la rivière** (`riverbank`) : Rivière en diagonale, berge de sable, pirogue amarrée, roseaux. Outils et cordes laissés par les pilleurs. Pensée pour la nuit (lucioles, lune), livrée aussi de jour et en « monde en colère ».

**Il n'y a aucun tombeau dans ces deux lieux.** On ne se bat jamais sur un tombeau.

## 6. Décors à part (`props/`)

| Décor | Taille | Images | Images/s | Usage |
|---|---|---|---|---|
| `prop_bush` | 30 × 22 | 4 | 6 | Buisson qui remue (cachette du kalanoro) |
| `prop_tall_grass` | 26 × 18 | 4 | 4 | Hautes herbes qui ondulent |
| `prop_reeds` | 22 × 26 | 4 | 4 | Roseaux de la berge |
| `prop_rock_small` | 16 × 11 | 1 | — | Petit rocher |
| `prop_rock_big` | 32 × 20 | 1 | — | Gros rocher moussu |
| `prop_log_fallen` | 54 × 16 | 1 | — | Tronc couché |
| `prop_raider_ropes` | 24 × 16 | 1 | — | Cordes des pilleurs |
| `prop_raider_tools` | 42 × 20 | 1 | — | Outils des pilleurs : bêche, sac, lampe |
| `prop_offerings_tree_foot` | 36 × 18 | 1 | — | Offrandes au pied d’un arbre |

## 7. Offrandes (`offerings/`, icônes 24 × 24 livrées)

| Icône | Offrande |
|---|---|
| `offering_honey` | Miel (tantely) |
| `offering_rice_leaf` | Riz dans une feuille de bananier |
| `offering_coins` | Pièces |
| `offering_water` | Eau |
| `offering_banana` | Bananes |
| `offering_toaka_gasy` | Rhum local (toaka gasy) |
| `offering_betsabetsa` | Betsabetsa, boisson de canne de la côte Est (à vérifier) |
| `offering_sweets` | Bonbons, sucreries |
| `offering_white_cloth` | Tissu blanc |
| `offering_sugarcane` | Canne à sucre |

### Offrandes par peuple : proposition, à faire relire

**Mes sources disent peu de choses sur les offrandes propres à chaque peuple.** Ce que je sais de façon sûre :
- le toaka gasy est versé lors des famadihana sur les Hautes Terres ;
- chez les Sakalava Anjoaty, on amène des zébus pour honorer les ancêtres.

Je ne dessine pas de sacrifice de zébu : c'est un rituel réel. Le reste du tableau, ce sont des hypothèses. **À valider par vos relecteurs, peuple par peuple.**

| Peuple | Région principale | Offrandes proposées | Certitude |
|---|---|---|---|
| Merina | Analamanga, Itasy, Vakinankaratra | toaka gasy, miel, bonbons, tissu blanc | toaka gasy : sûr (famadihana) ; le reste à vérifier |
| Betsileo | Haute Matsiatra, Amoron’i Mania | toaka gasy, miel, riz | à vérifier |
| Betsimisaraka | Atsinanana, Analanjirofo | betsabetsa, toaka gasy, riz, bananes | à vérifier (betsabetsa : boisson de canne de la côte Est) |
| Sakalava | Boeny, Melaky, Menabe | miel, toaka gasy, tissu blanc ; zébus (non dessinés) | zébus : sûr (Anjoaty) ; le reste à vérifier |
| Antakarana | Diana | miel, toaka gasy, tissu blanc | à vérifier |
| Tsimihety | Sofia | toaka gasy, riz | à vérifier |
| Sihanaka | Alaotra-Mangoro | riz, eau, toaka gasy | à vérifier |
| Bezanozano | Alaotra-Mangoro | riz, toaka gasy | à vérifier |
| Antaimoro, Antaifasy, Antaisaka, Antambahoaka | Vatovavy, Fitovinany, Atsimo-Atsinanana | riz, miel, canne à sucre | à vérifier |
| Antanosy | Anosy | miel, toaka gasy | à vérifier |
| Antandroy, Mahafaly | Androy, Atsimo-Andrefana | toaka gasy ; zébus (non dessinés) | à vérifier |
| Bara | Ihorombe | toaka gasy ; zébus (non dessinés) | à vérifier |
| Vezo, Mikea | Atsimo-Andrefana, Menabe | ? | je ne sais pas : à compléter |

## 8. Mini-boss par région et boss par province : proposition de liste

Les principes :
- un boss par province : une bête des contes ;
- un mini-boss par région : une créature des contes attestée là, un esprit du lieu qu'on apaise, ou un chef de pilleurs humain ;
- **jamais** les razana, les vazimba, l'ombiasy ni les animaux sacrés (indri ou babakoto, crocodiles des lacs sacrés) : ce sont des fady, pas des ennemis ;
- jamais de créature liée aux corps des morts (le fanany par exemple) ni de créature gore (le kinoly).

**Je n'ai pas assez de sources pour attribuer une créature à chaque région.** Voici ce que je peux justifier. Les « à définir » sont à remplir avec vos relecteurs.

| Province | Boss proposé | Régions → mini-boss proposé |
|---|---|---|
| **Toamasina** | **Songomby** (dessiné). Les sources le placent surtout dans l’Ouest et les forêts : à confirmer pour l’Est | **Atsinanana → lalomena** (dessiné) · Alaotra-Mangoro → esprits des eaux du lac (zazavavindrano, à apaiser ; à vérifier) · Analanjirofo → à définir |
| Toliara | à définir (le songomby y serait plus à sa place si l’on change celui de Toamasina) | Anosy → le « tretretretre » décrit par Flacourt près de Fort-Dauphin (à vérifier) · Menabe, Atsimo-Andrefana, Androy → à définir |
| Mahajanga | à définir | Boeny, Sofia, Betsiboka, Melaky → à définir |
| Antsiranana | à définir | Diana, Sava → à définir (pas les crocodiles sacrés d’Anivorano) |
| Fianarantsoa | à définir | Haute Matsiatra, Amoron’i Mania, Vatovavy, Fitovinany, Ihorombe, Atsimo-Atsinanana → à définir |
| Antananarivo | à définir (pas les vazimba) | Analamanga, Itasy, Vakinankaratra, Bongolava → à définir |

Autres créatures des contes qu'on pourrait placer, une fois la région vérifiée : le tokantongotra (« pied unique »), le tompondrano (serpent des eaux), le mangarsahoc (âne sauvage).

## 9. Rendu de contrôle
`demo_8b.gif` : dans la clairière, l'héroïne esquive la charge du sanglier, le frappe et le met en fuite. Puis elle pare le souffle d'un angatra, lui tend une offrande, et l'angatra se dissipe en papillons.

## 10. Limites et points culturels

- Les adversaires sont dessinés par code, image par image. Ils sont lisibles, mais moins fins que le héros. Le songomby de face est le plus simplifié.
- Les hitbox des créatures sont calculées, pas tracées à la main : vérifiez-les en jeu.
- Les .tres n'ont pas été testés dans Godot.
- **Angatra et lolo** : ce sont des esprits égarés qu'on aide à trouver le repos. Ils ne sont jamais liés aux tombeaux ni à la famille.
- **Kalanoro** : il est vénéré par certains guérisseurs. Il reste farceur ; on ne le frappe jamais.
- **Grand arbre du bois sacré** : il porte des offrandes à son pied, mais pas de tissu noué au tronc. Je ne sais pas si ce serait juste. À vérifier.
- **Sikidy** (effet du lot 8a) : la figure a la vraie forme (4 rangs de 1 ou 2 graines), sans sens divinatoire.