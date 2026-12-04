# FADY — Lot 1 : la bible des personnages

Prototypes pixel art. Ils sont faits pour servir d'images provisoires dans le jeu et pour être relus. L'art final sera repris par des artistes.

## Règles communes

| Élément | Valeur |
|---|---|
| Sprites | 32 × 32 px, affichés ×2 dans le jeu, filtre de texture « Nearest » |
| Ancrage | aux pieds, pixel (16, 29) |
| Ombre | déjà dessinée sous les pieds (lignes 29–30), encre à 35 % d'opacité |
| Directions | `down`, `left`, `right`, `up` — `left` est le miroir exact de `right` |
| Portraits | 96 × 96 px, affichés ×2 dans les dialogues |
| Palette | 12 couleurs maîtresses + 16 ajoutées (voir `palette_28.md`) |
| Formats | PNG transparent + SVG source (un rectangle par série de pixels, `shape-rendering="crispEdges"`) |
| Animations | aucune dans ce lot : elles arrivent au lot 3 (famille) et au lot 4 (foules). Chaque fichier ici est l'image « immobile » de référence. |

## Dossiers

- `characters/<clé>/<clé>_<direction>.png|svg` — personnages principaux, en entier.
- `portraits/<clé>/<clé>_portrait_<expression>.png` — expressions : `neutral`, `joy`, `sadness`, `anger`, `surprise`, `embarrassment`.
- `modular/<gabarit>/<famille>/…` — les pièces qui s'empilent (voir plus bas).
- `passersby/passerby_NN_<direction>.png|svg` + `passersby.json` — les 30 passants et la fiche de chacun.
- `source/` — les scripts Python qui génèrent tout (`python3 build_lot1.py`, Pillow requis).

## Personnages principaux

| Clé | Personnage |
|---|---|
| hero_m_abroad / hero_m_local | Le héros, tenue de là-bas / tenue d'ici |
| hero_f_abroad / hero_f_local | L'héroïne, tenue de là-bas / tenue d'ici |
| grandma_soa | Bebe Soa, la grand-mère (78 ans) |
| uncle_haja | Dadatoa Haja, l'oncle aîné |
| aunt_voahangy | Nenitoa Voahangy |
| aunt_lalao | Nenitoa Lalao |
| brother_mamy | Mamy, le grand frère |
| sister_nirina | Nirina, avec Ony dans le dos |
| niece_kanto / nephew_tsiry | Kanto (9 ans) / Tsiry (6 ans) |
| cousin_toky / cousin_fara | Toky (25 ans) / Fara (17 ans) |
| great_uncle | Le grand-oncle |
| father / mother | Le père / la mère |
| ombiasy, fokontany_chief, teacher, pastor, grocer | Figures du village |

Portraits seuls : `grandpa_ranaivo_photo` (Dadabe, photo sépia — jamais montré mort), `father_old_photo`, `baby_ony` (6 expressions), et les cinq figures du village (neutre).

## Système modulaire

Gabarits : `adult_slim`, `adult_regular`, `adult_broad`, `teen`, `child` (9 ans), `kid` (6 ans), `elder`. Une pièce ne va que sur son gabarit.

Ordre d'empilement, du fond vers l'avant :

1. `acc_*_back` (sac à dos, bébé et valise vus de profil : derrière le corps)
2. `body_<gabarit>_skin1..4` (peau, visage, ombre comprise)
3. `bottom_*`
4. `shoes_*` (pas de fichier pour pieds nus : le corps a déjà ses pieds)
5. `top_*`
6. `acc_*` (lamba, sacs, tablier, collier… et objets en main)
7. `hair_*`
8. chapeaux, casquette, lunettes, moustache (dans `acc_*`)

Chaque pièce porte son propre contour, seulement là où elle dépasse du corps nu, pour que l'empilement donne une silhouette propre.

**Recoloration.** Les hauts, les bas et le foulard sont livrés en rampe grise : `#F4F0E6` (lumière), `#CFC8BA` (base), `#8E8A80` (ombre). Un shader de remplacement de couleurs (3 entrées → 3 sorties prises dans la palette) suffit pour les décliner. Le jean garde ses couleurs.

## À valider par la relecture culturelle

- La forme du satroka (`acc_satroka`).
- Les tenues de deuil : sombres, avec lamba blanc.
- Les tenues du pasteur et de l'ombiasy.
- La façon de porter le bébé dans le lamba.
- Les coiffures selon les régions.
- Liens que j'ai déduits : Fara fille de Voahangy, Toky fils de Lalao. Tsiry dessiné en garçon.
- Prénoms à trouver : le grand-oncle, le mari de Nirina.
