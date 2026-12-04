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
| `game/animals/` | Lot 4 (foules) | Zébus, poules, oiseaux, chien |
| `game/art/places/highlands/` | Lot 5 (lieux) | Les hautes terres, de jour et de nuit (écran titre) |
| `game/ui/fady/` | Lot 7 (interface) | Boutons, panneaux, icônes, Conteur, logo, argent, cartes |

## Polices

| Police | Auteurs | Licence | Fichiers (game/ui/fady/fonts/) |
|---|---|---|---|
| [Alegreya Sans](https://github.com/huertatipografica/Alegreya-Sans) (le texte) | The Alegreya Sans Project Authors (Huerta Tipográfica) | [SIL Open Font License 1.1](https://openfontlicense.org) (texte complet : `OFL.txt`) | `AlegreyaSans-*.ttf` |
| [Alegreya SC](https://github.com/huertatipografica/Alegreya) (les titres) | The Alegreya Project Authors (Huerta Tipográfica) | [SIL Open Font License 1.1](https://openfontlicense.org) (texte complet : `OFL_Alegreya.txt`) | `AlegreyaSC-*.ttf` |

La licence OFL permet l'usage commercial et l'intégration dans un jeu, à condition de garder
le fichier de licence avec les polices et de ne pas vendre les polices seules.
