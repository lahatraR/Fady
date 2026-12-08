# Crédits

## Sons (prototype)

Bruitages provisoires, à remplacer par les créations de musiciens et d'ingénieurs du son
malgaches pour la version finale (GDD, section 13).

| Pack | Auteur | Licence | Sons utilisés (game/audio/kenney/) |
|---|---|---|---|
| [Impact Sounds](https://kenney.nl/assets/impact-sounds) | Kenney (www.kenney.nl) | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | `footstep_grass_000` à `004`, `impactBell_heavy_000`, `impactBell_heavy_001` |
| [Interface Sounds](https://kenney.nl/assets/interface-sounds) | Kenney (www.kenney.nl) | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | `pluck_001`, `bong_001`, `open_001`, `close_001`, `click_002`, `scratch_001` |
| [RPG Audio](https://kenney.nl/assets/rpg-audio) | Kenney (www.kenney.nl) | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | `handleCoins`, `handleCoins2`, `bookOpen`, `bookClose`, `handleSmallLeather`, `dropLeather`, `cloth1` |

La licence CC0 n'oblige pas à créditer l'auteur ; on le fait par respect pour son travail.
`impactBell_heavy_000`, `impactBell_heavy_001`, `pluck_001` et `bong_001` ne sont plus
joués : les sons générés ci-dessous les remplacent. On les garde pour pouvoir comparer.

## Musique et bruitages signature (prototype)

Composés et synthétisés par programme, sans aucun échantillon ni mélodie existante, avec
`tools/music/generate_music.py` (Python : numpy, scipy, soundfile). Relancer le script
redonne la même musique. Ils appartiennent au projet.

| Fichiers | Rôle |
|---|---|
| `game/audio/music/day_*.ogg` | Thème du jour : corde pincée et flûte, en 3 humeurs (paix, malaise, colère) |
| `game/audio/music/night_*.ogg` | Thème de la nuit : piano et scintillements, en 3 humeurs |
| `game/audio/music/tale.ogg` | Le conte (écran titre et histoire) : corde pincée lente, esprit valiha |
| `game/audio/generated/fady_gong.ogg` | Fady brisé |
| `game/audio/generated/clue_chime.ogg` | Indice relevé |
| `game/audio/generated/world_swell.ogg` | Le monde change de palier de tody |
| `game/audio/generated/whistle_*.ogg` | Le joueur siffle (touche F) : 3 petites phrases sur Fa et Si bémol |
| `game/audio/generated/bird_*.ogg` | Chants d'oiseaux, joués au hasard autour du héros le jour |
| `game/audio/generated/splash_*.ogg` | Un pas dans l'eau (la rivière) |
| `game/audio/generated/voice_*.ogg` | Les petites voix des habitants : une syllabe chantée (a, é, o), rejouée sur Fa et Si bémol |
| `game/audio/generated/{swing,hit}_*.ogg`, `hurt.ogg`, `dodge.ogg`, `guard.ogg`, `parry.ogg` | Le combat : le bâton qui fend l'air, le coup qui porte, le héros touché, l'esquive, la garde, la parade parfaite (avec une clochette en Fa) |
| `game/audio/generated/boar_*.ogg` | La voix du lambo (sanglier sauvage) : grognement, souffle avant la charge, cri de douleur, cri de fuite |
| `game/audio/ambience/day.ogg` | Ambiance du jour : le vent dans les feuilles |
| `game/audio/ambience/night.ogg` | Ambiance de la nuit : grillons et grenouilles |
| `game/audio/ambience/river.ogg` | La rivière, entendue de plus en plus fort en s'approchant |

Comme les bruitages Kenney, ils seront remplacés par les créations de musiciens malgaches
pour la version finale (GDD, section 13).

## Images (prototype)

Prototypes de direction artistique générés avec Claude (dossier `Design/`), utilisés comme
images provisoires. L'art final sera réalisé par des artistes humains (GDD, section 13), et
l'usage d'IA sera déclaré sur Steam comme l'exige la plateforme.

| Dossier du jeu | Lot de `Design/` | Contenu |
|---|---|---|
| `game/characters/` | Lot 3 (animations) | La famille et le héros : planches d'animation et leurs JSON |
| `game/characters/*/*_portrait_*.png`, `ombiasy/`, `grocer/`, `*_down.png` | Lot 1 (bible) | Les visages de chacun en six expressions (neutre, joie, tristesse, colère, surprise, gêne) pour le dialogue et l'arbre « La famille », les photos de Dadabe et du père, l'ombiasy et l'épicier (dessins fixes), le héros et le grand-oncle de face |
| `game/animals/` | Lot 4 (foules) | Zébus, poules, canards, chat, oiseaux, chien |
| `game/art/places/highlands/` | Lot 5 (lieux) | Les hautes terres, de jour et de nuit (écran titre) |
| `game/art/places/props/` | Lot 5 (lieux) | Le village : maison de famille, grenier, puits, cuisine, nattes, banc, épicerie, tombeau, ravinala (ramenés à leur taille native) |
| `game/art/ground/tile_*.png` | Lot 5 (lieux) | Les sols du village : herbe, cour en terre battue, chemin, rizière |
| `game/ui/fady/` | Lot 7 (interface) | Boutons, panneaux, icônes, Conteur, logo, argent, cartes |
| `game/art/storyboard/` | Lot 2 (storyboard) | Les illustrations du prologue : l'appel, l'avion, les funérailles, le lendemain |
| `game/characters/crowd/` | Lot 4 (foules) | Les passants du prologue, assemblés pièce par pièce (voyageurs, citadins, ouvriers, villageois, gens en deuil, anciens, jeunes, enfants) |
| `game/characters/pairs/` | Lot 3 (animations) | Les gestes à deux des retrouvailles : visage entre les mains, poignée de main, accolade |
| `game/vehicles/` | Lot 4 (foules) | Taxi-brousse, taxi, taxi-be, moto, scooter, vélo, pousse-pousse, camion, bâché, charrette à zébus |
| `game/art/places/{airport,tana_street,bus_station,road,village,east_coast}/` | Lot 5 (lieux) | Les lieux du prologue, de jour et de nuit, et les paysages de la route |
| `game/art/map/` | Lot 6 (carte) | La carte de Madagascar : régions, routes nationales, villes, petit taxi-brousse |
| `game/foes/` | Lot 8b (adversaires) | Les adversaires du chapitre 1 : le sanglier sauvage (le lambo), l'angatra, les lolo, le kalanoro, les pilleurs de tombeaux (au bâton, à la fronde), le lalomena, le songomby et sa seconde phase ; leurs planches d'animation et leurs fiches, avec leurs zones de combat ; leurs projectiles (`foes/projectiles/`) |
| `game/world/sites/` | Lot 8b (adversaires) | Les lieux de combat : la clairière du bois sacré et la berge de la rivière (fond, milieu, premier plan, lucioles de nuit), et leurs décors à part (`props/` : buissons, rochers, troncs, hautes herbes, roseaux, outils et cordes des pilleurs) |
| `game/art/offerings/` | Lot 8b (adversaires) | Les offrandes (miel, riz dans une feuille, bananes, canne à sucre, bonbons, eau, tissu blanc, pièces, betsabetsa, toaka gasy) |
| `game/art/offerings/carried_*.png` | Lot 9 (intrigue et quêtes) | Les objets portés au-dessus de la tête (les offrandes et le miel, en 12 × 12) ; dessinés par programme (`Design/FADY_lot9_intrigue/source/`) |
| `game/characters/aunt_lalao_village/` | Lot 9 (intrigue et quêtes) | Nenitoa Lalao au marché du village (blouse jaune, pagne magenta et jaune, sandales), avec les douze animations du lot 3 ; dessinée par programme (`Design/FADY_lot9_intrigue/source/paint_people.py`) |
| `game/art/offerings/carried_lalao_basket.png`, `game/art/places/props/prop_lalao_{basket,stall}.png`, `game/art/icons/icon_lalao_basket.png` | Lot 9 (intrigue et quêtes) | Le panier de Nenitoa Lalao (porté, posé, en icône) et son étal sur la natte du village ; dessinés par programme (`Design/FADY_lot9_intrigue/source/paint_market.py`) |
| `game/characters/buyer/`, `game/characters/{henchman,zebu_thief}/`, `game/art/places/props/prop_folding_chair.png` | Lot 9 (intrigue et quêtes) | L'acheteur de terres, Andriamatoa Rakotobe (ses animations, ses gestes, ses sept visages, sa chaise pliante) ; les visages de l'homme de main et du voleur de zébus ; dessinés par programme (`Design/FADY_lot9_intrigue/source/`) |
| `game/foes/henchman/`, `game/foes/zebu_thief/` | Lot 9 (intrigue et quêtes) | L'homme de main et le voleur de zébus, adversaires au format du lot 8b (planches, fiches, zones de coup) ; dessinés par programme à partir des personnages du lot 1 et du moteur du lot 3 (`Design/FADY_lot9_intrigue/source/paint_foes.py`) |
| `game/characters/{rabe,bezaka,hanta,fanja,kiady}/` | Lot 9 (intrigue et quêtes) | Les habitants des quêtes du village (le vieux bouvier, les deux voisins, la mère et son fils couché), leurs animations et leurs six visages ; dessinés par programme (`Design/FADY_lot9_intrigue/source/paint_people.py`, `paint_portraits.py`) |
| `game/art/places/props/prop_{boundary_stone,shoe_prints,zebu_tracks,zebu_post}.png`, `game/art/offerings/carried_healing_herbs.png`, `game/art/icons/icon_{healing_herbs,zebu_rope}.png` | Lot 9 (intrigue et quêtes) | Les objets des quêtes du village : la pierre de limite, les traces de chaussures et de sabots, le poteau du parc, les plantes de l'ombiasy, la corde du zébu ; dessinés par programme (`Design/FADY_lot9_intrigue/source/paint_props.py`) |
| `game/characters/miantra/`, `game/art/places/props/prop_{low_bench,survey_stone}.png`, `game/art/icons/icon_miantra_phone.png` | Lot 9 (intrigue et quêtes) | Miantra Vahantrasoa, l'amie d'enfance du héros : ses animations (avec « travailler sur l'ordinateur », assise), son sac d'ordinateur, ses six visages ; son petit banc, les vieilles pierres de limite, son téléphone ; dessinés par programme (`Design/FADY_lot9_intrigue/source/`) |
| `game/vehicles/buyer_car_move.png` | Lot 9 (intrigue et quêtes) | La voiture de l'acheteur : le vieux taxi du lot 4 repeint en bleu nuit, propre et neuf (sans fumée) ; repeinte par programme (`Design/FADY_lot9_intrigue/source/paint_car.py`) |
| `game/art/story/father_letter.png`, `game/art/icons/icon_father_letter.png`, `game/art/objects/{land_plan,raider_rope,digging_tool}.png`, `game/ui/fady/cards/land_plan_card.png` | Lot 9 (intrigue et quêtes) | La lettre du père dépliée sur une natte, avec la vieille photo (au format du storyboard du lot 2, à partir du portrait `father_old_photo` du lot 1 passé au sépia) ; l'enveloppe usée ; le plan de terrain froissé et son gros plan (format du lot 7) ; la corde et l'angady des pilleurs ; dessinés par programme (`Design/FADY_lot9_intrigue/source/paint_story.py`) |
| `game/characters/hero_*/hero_*_moves.json`, `*_moves_atlas.png` | Lot 10c (mouvements) | Le héros dans ses quatre tenues : la marche et la course en 8 images, la respiration, le regard autour de lui, le départ et l'arrêt ; les cheveux, le sac et le lamba qui suivent le corps ; dessinés par programme à partir des planches du lot 3 (`Design/FADY_lot10c_mouvements/source/`) |
| `game/characters/hero_*/hero_*_combat.json`, `*_combat_atlas.png`, `*_attack_atlas.png` | Lot 8a (combat) | Le héros en combat, dans ses quatre tenues : en garde, course, trois coups de bâton, esquive, parade, recul, évanouissement, se relever, offrande, kabary ; dessinés par programme à partir des planches du lot 3 (`Design/FADY_lot8a_combat/source/`) |
| `game/art/effects/` | Lot 8a (combat) | Les effets du combat : l'éclat d'un coup et d'une parade, la poussière, la lumière du hasina, les ondes du kabary, l'offrande acceptée, l'esprit apaisé (brume et papillons), le fady brisé, les ombres du tody, les graines du sikidy, les étoiles d'un étourdi, les traînées du bâton ; dessinés par programme (`Design/FADY_lot8a_combat/source/`) |
| `game/ui/fady/combat/` | Lot 8a (combat) | L'interface du combat : les perles de souffle, les jauges en bois sculpté, la barre de boss et sa plaque, les pictos des fady (normaux et brisés), la touche du clavier, la souris, les objets (repas, plantes, bâtons, lamba, sandales), les sortes d'adversaires ; dessinés par programme |
| `game/art/maps/ch1/` | Lot 10 (paysages), lot 10d | La carte peinte du chapitre 1 (village, cour, rizière, rivière et gué, forêt, bois sacré ; la route, les sentiers et la cour redessinés au lot 10d), le masque de l'eau pour le courant animé, la liste des plantes ; dessinées pixel par pixel par programme (`Design/FADY_lot10_paysages/source/`) |
| `game/art/ambiance/` | Lot 10 (paysages) | Le halo des lumières de la nuit, les feuilles qui tombent, la vapeur des marmites |
| `game/art/objects/vegetation/` | Lot 10 (paysages) | La végétation : grands arbres et arbres moyens de la forêt humide, manguiers, buissons (fleuris, à baies), fougères, herbes hautes, bambous, bananier, jeune arbre, rocher moussu |
| `game/art/places/props/prop_family_house.png` | Lot 10d (le village en volume) | La maison de famille redessinée en volume : toit de tôle à quatre pans, varangue, volets, soubassement, ombre portée ; dessinée pixel par pixel par programme (`Design/FADY_lot10d_village/source/`) |
| `game/art/places/props/prop_{ombiasy_house,elder_house,grocery,brick_house,granary,outdoor_kitchen,well,tomb_on_hill}.png`, `ground_ombiasy_yard.png` | Lot 10d (le village en volume) | La case de l'ombiasy et son sol battu, la maison de l'ancien, l'épicerie, la maison en briques, le grenier sur pilotis, la cuisine dehors, le puits, le tombeau ; dessinés par programme (`Design/FADY_lot10d_village/source/`) |
| `game/world/interiors/` | Lot 10d (le village en volume) | L'intérieur de la case de l'ombiasy (foyer, sikidy, herbes, cornes) et de la maison de l'ancien (lit, coffre, table, coin des ancêtres) ; dessinés par programme |

La carte de Madagascar (lot 6) est dessinée d'après les données de
[Natural Earth](https://www.naturalearthdata.com) (domaine public) : *Made with Natural Earth*.
La limite entre Vatovavy et Fitovinany (régions séparées en 2021) est tracée à la main,
de façon approximative.

## Polices

| Police | Auteurs | Licence | Fichiers (game/ui/fady/fonts/) |
|---|---|---|---|
| [Alegreya Sans](https://github.com/huertatipografica/Alegreya-Sans) (le texte) | The Alegreya Sans Project Authors (Huerta Tipográfica) | [SIL Open Font License 1.1](https://openfontlicense.org) (texte complet : `OFL.txt`) | `AlegreyaSans-*.ttf` |
| [Alegreya SC](https://github.com/huertatipografica/Alegreya) (les titres) | The Alegreya Project Authors (Huerta Tipográfica) | [SIL Open Font License 1.1](https://openfontlicense.org) (texte complet : `OFL_Alegreya.txt`) | `AlegreyaSC-*.ttf` |

La licence OFL permet l'usage commercial et l'intégration dans un jeu, à condition de garder
le fichier de licence avec les polices et de ne pas vendre les polices seules.
