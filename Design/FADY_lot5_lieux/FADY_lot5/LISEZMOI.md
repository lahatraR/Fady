# FADY — Lot 5 : lieux et paysages

## Règles communes

- Pixel art dessiné en 576 × 324, livré en **1152 × 648** (×2, filtre « Nearest »). Les SVG sont à la taille native, avec un `viewBox` en 576 × 324 et une taille d'affichage ×2.
- Palette de 28 couleurs du lot 1. La nuit, la pluie et le « monde en colère » sont des recolorations de cette palette.
- Chaque scène est livrée en **3 calques** à superposer dans cet ordre :
  1. `_bg` : le fond (ciel, sol, lointains). Opaque.
  2. `_mid` : le plan du milieu (bâtiments, arbres, accessoires). Transparent. Les personnages s'insèrent ici, triés par Y.
  3. `_fg` : le premier plan (arbres, auvents, fils électriques) qui passe **devant** les personnages. Transparent.
- Parallaxe conseillée : `bg` ×0,3, `mid` ×1, `fg` ×1,4.
- Les passants des aperçus viennent du lot 4. **Ils ne sont pas dans les calques.**

## 1. Lieux (`locations/<lieu>/`)

Fichiers par lieu :
- `<lieu>_bg|mid|fg.png` et `.svg` : jour.
- `<lieu>_night_bg|mid|fg.png` : nuit.
- `<lieu>_night_lights.png` : halos des lampes, à poser en mode additif ou en alpha au-dessus de tout.
- `<lieu>_preview_day.png`, `<lieu>_preview_night.png` : aperçus avec la foule.

| Clé | Lieu | Contenu | Tuiles |
|---|---|---|---|
| `airport` | Aéroport d’Ivato | Hall d’arrivée, contrôle des passeports, tapis à bagages, sortie avec barrières. | `airport_floor`, `airport_outside` |
| `tana_street` | Antananarivo — rue en pente | Rues en pente, escaliers, maisons à balcons, poteaux aux fils emmêlés, marché ; le Rova au loin (silhouette générique). | `tana_asphalt`, `tana_market_dirt`, `tana_sidewalk`, `tana_stairs` |
| `tana_lake` | Antananarivo — lac Anosy | Le lac et ses jacarandas violets, les rizières aux portes de la ville, les briqueteries qui fument. | `brickyard`, `lake_water`, `paddy` |
| `bus_station` | Gare routière | Minibus en rangées, toits chargés, guichets des coopératives (sans nom), vendeurs. | `oil_puddle`, `station_ground` |
| `road` | La route (RN2) | Virages, village-rue, étals de fruits et de charbon, hotely. Les eucalyptus du premier plan passent devant les personnages. | `red_earth`, `road_asphalt`, `road_shoulder` |
| `village` | Le village familial | Cour, maison de famille, cuisine extérieure, grenier à riz, puits, église, école, épicerie, terrain de foot, tombeau sur la colline. | `courtyard_earth`, `grass`, `mud_path`, `paddy` |

## 2. Paysages (`landscapes/<paysage>/`)

Vue de profil, faite pour défiler pendant les trajets. Pour chaque paysage :
- 4 versions, chacune en 3 calques : `<paysage>_day_*`, `_night_*`, `_rain_*`, `_anger_*` (PNG). Les SVG sont fournis pour le jour.
- Aperçus : `_preview_day|night|rain|anger.png`, et `_rain.gif` (4 images, 110 ms).
- La pluie est un calque à part et partagé : `overlays/rain_overlay_0..3.png` (4 images, 9 i/s, en boucle), à poser au-dessus de `fg`.
- **Monde en colère** : couleurs désaturées, contraste plus dur, bords assombris. Pas de monstres ni de figures : c'est la lumière qui change.

| Clé | Paysage | Contenu | Extra |
|---|---|---|---|
| `highlands` | Hautes Terres | Rizières en terrasses, maisons de brique à étage, lavaka (érosion rouge), eucalyptus. | morning_mist |
| `east_coast` | Côte Est et forêt humide | Ravinala, cases sur pilotis, canal et pirogues, forêt dense sur les collines. | — |
| `west` | Ouest | Allée de baobabs, savane, fleuve et pirogue, mangrove au premier plan. | — |
| `tsingy` | Tsingy | Aiguilles de calcaire en trois profondeurs, forêt dans les failles, pont de corde. | — |
| `south` | Sud | Forêt épineuse (didiéracées et arbres-pieuvres), zébus, massifs de grès de l’Isalo. Tombeau au loin, petit et sobre. | heat_haze |
| `north` | Nord | Montagne d’Ambre dans la brume, baie et îlot, plage, plantation de vanille sur tuteurs. | — |

**Brume du matin (Hautes Terres)** : `overlays/mist_overlay_0..7.png`, 8 images à 6 i/s, à poser **entre `mid` et `fg`**. Aperçu : `highlands_morning_mist.gif`.

**Chaleur qui tremble (Sud)** : `south_heat_haze.gif` montre l'effet (décalage d'1 pixel par ligne, 6 images). Dans Godot, utilise `godot/heat_haze.gdshader`. **Je ne l'ai pas testé dans Godot.**

## 3. Tuiles de sol (`tiles/`)

Tuiles 32 × 32 sans couture, PNG et SVG. `_check4x4.png` montre chaque tuile répétée 4 × 4 (×2).

| Tuile | Utilisée dans |
|---|---|
| `tile_airport_floor` | airport |
| `tile_airport_outside` | airport |
| `tile_brickyard` | tana_lake |
| `tile_courtyard_earth` | village |
| `tile_grass` | village |
| `tile_lake_water` | tana_lake |
| `tile_mud_path` | village |
| `tile_oil_puddle` | bus_station |
| `tile_paddy` | tana_lake, village |
| `tile_red_earth` | road |
| `tile_road_asphalt` | road |
| `tile_road_shoulder` | road |
| `tile_station_ground` | bus_station |
| `tile_tana_asphalt` | tana_street |
| `tile_tana_market_dirt` | tana_street |
| `tile_tana_sidewalk` | tana_street |
| `tile_tana_stairs` | tana_street |

## 4. Accessoires (`props/`)

PNG ×2 et SVG natif, recadrés au plus juste. Ancrage : bas, centre (indiqué en pixels natifs).

| Accessoire | Taille native | Ancrage | Utilisé dans |
|---|---|---|---|
| `prop_balcony_house` | 56x47 | (28, 46) | tana_street |
| `prop_baobab` | 29x82 | (14, 81) | west |
| `prop_barrier_post` | 6x14 | (3, 13) | airport |
| `prop_bench` | 42x10 | (21, 9) | airport, bus_station, road, village |
| `prop_brick_house` | 65x63 | (32, 62) | highlands |
| `prop_brick_kiln` | 39x36 | (19, 35) | tana_lake |
| `prop_chair` | 12x16 | (6, 15) | village |
| `prop_charcoal_sack` | 12x15 | (6, 14) | road |
| `prop_chicken_cage` | 20x14 | (10, 13) | bus_station |
| `prop_church` | 71x76 | (35, 75) | village |
| `prop_crates` | 24x12 | (12, 11) | bus_station |
| `prop_electric_pole` | 18x58 | (9, 57) | tana_street |
| `prop_exchange_desk` | 62x34 | (31, 33) | airport |
| `prop_family_house` | 131x73 | (65, 72) | village |
| `prop_football_goal` | 42x24 | (21, 23) | village |
| `prop_fruit_stall` | 32x17 | (16, 16) | road |
| `prop_granary` | 28x42 | (14, 41) | highlands, village |
| `prop_grocery` | 55x44 | (27, 43) | village |
| `prop_hotely` | 81x43 | (40, 42) | road |
| `prop_hotely_sign` | 24x20 | (12, 19) | road |
| `prop_jacaranda` | 42x46 | (21, 45) | tana_lake |
| `prop_km_marker` | 10x16 | (5, 15) | road |
| `prop_luggage_cart` | 24x21 | (12, 20) | airport |
| `prop_market_stall` | 38x17 | (19, 16) | tana_street |
| `prop_mat` | 46x22 | (23, 21) | village |
| `prop_mortar` | 14x14 | (7, 13) | village |
| `prop_octopus_tree` | 30x38 | (15, 37) | south |
| `prop_outdoor_kitchen` | 50x23 | (25, 22) | village |
| `prop_palm` | 33x61 | (16, 60) | north |
| `prop_passport_booth` | 42x36 | (21, 35) | airport |
| `prop_pirogue` | 50x11 | (25, 10) | east_coast, north, west |
| `prop_ravinala` | 45x59 | (22, 58) | east_coast |
| `prop_roadside_house` | 59x43 | (29, 42) | road |
| `prop_rope_bridge` | 202x20 | (101, 19) | tsingy |
| `prop_school` | 101x50 | (50, 49) | village |
| `prop_spiny_tree` | 17x63 | (8, 62) | south |
| `prop_stanchion` | 6x14 | (3, 13) | airport |
| `prop_stilt_house` | 56x54 | (28, 53) | east_coast, north |
| `prop_stone_tomb_far` | 32x18 | (16, 17) | south |
| `prop_ticket_booth` | 66x42 | (33, 41) | bus_station |
| `prop_tomb_on_hill` | 62x32 | (31, 31) | village |
| `prop_vanilla_drying_tray` | 42x8 | (21, 7) | north |
| `prop_vanilla_vine` | 10x32 | (5, 31) | north |
| `prop_well` | 24x27 | (12, 26) | village |

## 5. Points culturels à vérifier

Je les signale plutôt que d'inventer :

- **Tombeau du village** : je l'ai fait sobre, en pierre grise, sans ornement, petit et loin sur la colline. La forme réelle change beaucoup d'une région à l'autre (Merina, Betsileo, Sud…). Dis-moi laquelle correspond au village de la famille.
- **Tombeau du Sud** : à peine visible au loin, sans aloalo ni cornes de zébu. Je n'ai pas voulu en faire un décor « spectaculaire ».
- **Maison en deuil** : je n'ai ajouté aucun signe distinctif. Je ne sais pas quels signes extérieurs sont justes pour la famille (tissu, chaises sorties, foule dans la cour…). À préciser.
- **Église** : simple clocher sans croix détaillée et sans confession précise (FJKM, catholique, luthérienne…). À trancher.
- **Rova** et **lac Anosy** : silhouette générique, sans reproduire le palais ni le monument aux morts.
- Guichets, enseignes et hotely : aucun nom ni marque réelle.

## 6. Sources

`source/` contient les scripts Python qui génèrent tout le lot (`build_lot5.py`).