# FADY — Lot 6 : carte de Madagascar

## Source et crédits

- **Contours des régions, côtes, fleuves, lac Alaotra : Natural Earth** (1:10m, admin-1, rivers, lakes). Domaine public : aucune mention n'est obligatoire, mais tu peux écrire « Made with Natural Earth » dans les crédits.
- Les extraits utilisés sont dans `data/` (GeoJSON, Madagascar seulement).
- **Attention : Natural Earth a encore une seule région « Vatovavy-Fitovinany ».** Elle a été coupée en deux en 2021. J'ai tracé la limite entre Vatovavy et Fitovinany **à la main, de façon approximative** (entre les districts de Mananjary/Ifanadiana et de Manakara/Ikongo). Pour une limite exacte, il faut reprendre ce tracé depuis OpenStreetMap (licence ODbL : il faudra alors créditer « © les contributeurs d'OpenStreetMap »).
- **Relief** : il est stylisé. Je n'ai pas utilisé de modèle de terrain : c'est une crête centrale (Hautes Terres) avec les grands massifs (Tsaratanana, Ankaratra, Andringitra, Isalo, Ambre, Makay). La forêt humide de l'Est, les forêts sèches de l'Ouest, la forêt épineuse du Sud et les tsingy (Bemaraha, Ankarana) sont placés à la main.
- **Routes nationales** : ce sont des tracés **schématiques**, de ville-étape en ville-étape. Ce n'est pas un relevé routier.

## Deux tailles

| Dossier | Fichiers | Dessin natif | Usage |
|---|---|---|---|
| `map/` | 1152 × 648 | 576 × 324, ×2 | Carte normale |
| `map_zoom/` | 2304 × 1296 | 1152 × 648, ×2 | Version 2× pour zoomer, avec plus de détails (noms des régions, numéros des routes, villes-étapes) |

Filtre « Nearest ». Tous les calques ont la taille de la carte et se superposent à (0, 0). Les SVG sont à la taille native, affichés ×2.

## Calques, du fond vers l'avant

1. `base` : mer, île, relief, forêts, fleuves, lacs, rose des vents. Opaque.
2. `roads` : routes nationales.
3. États des régions (`region_states/`, voir plus bas).
4. `regions_borders` : contours des 23 régions (encre, 1 px).
5. `provinces_borders` : contours des 6 provinces (rouge fady).
6. `cities_dots` : villes-étapes (carré = chef-lieu de province).
7. Noms :
   - `provinces_names` : à montrer quand on est dézoomé.
   - Carte normale : `regions_numbers` + `regions_legend`. 23 noms ne tiennent pas lisiblement sur l'île en 576 × 324, alors chaque région porte un numéro et la légende est dans la mer.
   - Carte zoom : `regions_names` et `roads_numbers` (RN1, RN2, RN4, RN5, RN6, RN7, RN12, RN13, RN25, RN34, RN35, RN44).
   - `cities_names` : chefs-lieux sur la carte normale ; toutes les villes-étapes sur la carte zoom. Les étiquettes ont été placées pour ne pas se chevaucher.

Les routes sont sous les états : une région inconnue cache ses routes. Si tu veux les routes toujours visibles, mets `roads` au-dessus des états.

## Les 3 états de chaque région (`region_states/`)

- `_unknown` : **inconnue**. Parchemin tramé qui cache le relief.
- `_discovered` : **découverte**. Simple liseré clair, le terrain est visible.
- `_named` : **tous les fady nommés**. Liseré ocre et deux graines rouges, comme les graines du sikidy du prototype.

Les images sont recadrées sur la région. Leur position (`offset`, en pixels de la carte livrée) est dans `map_data.json` → `sizes.<taille>.regions`. On y trouve aussi la taille, le point d'étiquette, la province, et `approx: true` pour Vatovavy et Fitovinany.

| N° | Région | Province | Fichier |
|---|---|---|---|
| 1 | Analamanga | Antananarivo | `analamanga` |
| 2 | Bongolava | Antananarivo | `bongolava` |
| 3 | Itasy | Antananarivo | `itasy` |
| 4 | Vakinankaratra | Antananarivo | `vakinankaratra` |
| 5 | Diana | Antsiranana | `diana` |
| 6 | Sava | Antsiranana | `sava` |
| 7 | Amoron'i Mania | Fianarantsoa | `amoroni_mania` |
| 8 | Atsimo-Atsinanana | Fianarantsoa | `atsimo_atsinanana` |
| 9 | Haute Matsiatra | Fianarantsoa | `haute_matsiatra` |
| 10 | Ihorombe | Fianarantsoa | `ihorombe` |
| 11 | Vatovavy (limite approx.) | Fianarantsoa | `vatovavy` |
| 12 | Fitovinany (limite approx.) | Fianarantsoa | `fitovinany` |
| 13 | Betsiboka | Mahajanga | `betsiboka` |
| 14 | Boeny | Mahajanga | `boeny` |
| 15 | Melaky | Mahajanga | `melaky` |
| 16 | Sofia | Mahajanga | `sofia` |
| 17 | Alaotra-Mangoro | Toamasina | `alaotra_mangoro` |
| 18 | Analanjirofo | Toamasina | `analanjirofo` |
| 19 | Atsinanana | Toamasina | `atsinanana` |
| 20 | Androy | Toliara | `androy` |
| 21 | Anosy | Toliara | `anosy` |
| 22 | Atsimo-Andrefana | Toliara | `atsimo_andrefana` |
| 23 | Menabe | Toliara | `menabe` |

## Taxi-brousse (`taxi_brousse/`)

- Taxi-brousse vu de profil, toit chargé. 2 images de rebond, à jouer à 8 images/s. Versions `right` et `left` (miroir).
- Taille : 26 × 20 sur la carte normale, 52 × 40 sur la carte zoom. Ancrage : (taille/2, bas − 2), c'est-à-dire sous les roues.
- Les chemins sont dans `map_data.json` → `roads` : une polyligne par route, en pixels de la carte livrée. Fais avancer le taxi sur la polyligne, et choisis `left` ou `right` selon le sens.
- `demo_taxi_rn2.gif` : le taxi part d'Antananarivo sur la RN2. Atsinanana passe de « inconnue » à « découverte » quand il y entre.

## map_data.json

- `roads` : tracés des routes.
- `cities` : position et rang des villes.
- `regions` : position, taille et point d'étiquette de chaque région.
- `projection` : de quoi placer d'autres points depuis leurs coordonnées (équirectangulaire).

## À vérifier

- La limite entre Vatovavy et Fitovinany (voir plus haut).
- Les tracés des routes sont schématiques.
- L'orthographe des noms : je les ai écrits sans accents et en majuscules, avec une police pixel 3 × 5. Elle ne gère pas les accents, alors « Fenoarivo Atsinanana » est écrit « FENOARIVO ».