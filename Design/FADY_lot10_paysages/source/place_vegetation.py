"""Lot 10a : où pousse la végétation de la carte du chapitre 1.

Écrit ch1_vegetation.json : la liste des plantes (dessin, position en pixels du jeu, empreinte au
sol en pixels du dessin, vent, transparence quand le héros passe derrière). Le jeu la lit
(game/world/vegetation.gd).

Règles :
- rien sur l'eau, les berges, les chemins, la cour, la rizière ;
- rien près des personnages, des objets à observer, des passages : ils restent bien visibles ;
- la forêt est plus dense sur les bords de la carte (ça cadre l'image), plus claire le long du
  sentier et au cœur du bois sacré (une clairière respectée) ;
- le village reste ouvert : quelques manguiers, des buissons fleuris, des herbes hautes.

Usage : python place_vegetation.py <dossier de sortie>
"""
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import paint_ch1_ground as G  # noqa: E402  (le plan de la carte, en pixels natifs)

RNG = np.random.default_rng(10)

# Ce qui doit rester dégagé, en pixels du jeu : (x, y, rayon).
KEEP_CLEAR = [
    (300, 300, 70), (1300, 470, 90), (470, 170, 70), (140, 760, 80), (420, 820, 60), (860, 280, 70),
    (1000, 860, 80), (780, 640, 60), (1300, 640, 70), (1110, 790, 60), (530, 640, 50), (700, 420, 50),
    (330, 560, 70), (482, 506, 50), (1380, 410, 70), (520, 730, 60), (1420, 870, 90), (1165, 785, 40),
    (548, 690, 40), (895, 305, 40), (200, 520, 60),
    # les maisons et leurs abords
    (170, 200, 150), (350, 200, 50), (90, 320, 70), (450, 320, 50), (460, 460, 70), (470, 960, 90),
    (60, 452, 40), (250, 470, 50),
    # les arbres du décor déjà posés (gardés, redessinés)
    (40, 420, 50), (545, 270, 50), (260, 930, 50), (720, 190, 90), (1050, 140, 90), (1530, 230, 90),
    (980, 380, 60), (1540, 830, 60), (1300, 900, 60), (820, 920, 60), (1185, 520, 60), (1410, 720, 60),
    (760, 470, 40), (900, 560, 40), (1080, 300, 40), (1460, 330, 40), (700, 780, 40),
    # les fougères du décor : on doit pouvoir les traverser sans buter sur une autre plante
    (680, 560, 65), (950, 700, 65), (1220, 640, 65), (1440, 460, 65), (760, 320, 65), (1560, 520, 65),
]

# Ce qui doit rester VISIBLE : un grand arbre planté juste au sud le cacherait sous son feuillage
# (les deux premières lignes de KEEP_CLEAR : personnages, objets à observer, passages).
MUST_SEE = [(x, y) for x, y, _r in KEEP_CLEAR[:21]]
# La taille de chaque dessin, en pixels du jeu (x 2).
SIZES = {p.stem: (Image.open(p).width * 2, Image.open(p).height * 2)
         for p in (Path(__file__).resolve().parent.parent / "vegetation").glob("[!_]*.png")}
# Plus haut que ça, une plante peut cacher ce qui est derrière elle.
TALL = 60
# Le cœur du bois sacré : une clairière que les feuillages ne recouvrent pas.
SACRED_CORE = G.SACRED & (G.sacred_level >= 16)

# Les plantes sont posées d'après la cour et les chemins du lot 10a (YARD_10A, PATH_10A,
# TRAIL_10A) : ainsi la végétation ne bouge pas quand on redessine les chemins. Ceux du lot 10d
# retirent seulement ce qu'ils recouvrent (voir on_new_way).
blocked_native = G.WATER | G.BANK | G.YARD_10A | G.PATH_10A | G.PADDY | G.TRAIL_10A
# Une marge autour des chemins et de l'eau (en pixels natifs).
from scipy.ndimage import binary_dilation  # noqa: E402
near_way = binary_dilation(G.PATH_10A | G.TRAIL_10A | G.WATER | G.BANK | G.PADDY, iterations=9)
near_yard = binary_dilation(G.YARD_10A, iterations=6)
# La cour et les chemins du lot 10d, avec une marge de 3 pixels natifs (une touffe peut border un
# chemin, pas pousser dessus).
new_ways = binary_dilation(G.YARD | G.PATH | G.TRAIL, iterations=3)


def free(x, y, radius_native):
    """Vrai si une plante peut pousser à ce point du jeu (x, y en pixels du jeu)."""
    nx, ny = int(x / 2), int(y / 2)
    if not (2 <= nx < G.W - 2 and 2 <= ny < G.H - 2):
        return False
    if near_way[ny, nx] or near_yard[ny, nx]:
        return False
    for kx, ky, r in KEEP_CLEAR:
        if math.hypot(x - kx, y - ky) < r:
            return False
    return True


placed = []


def hides_nothing(plant, x, y):
    """Vrai si le feuillage de cette plante (le dessin au-dessus de ses pieds) ne cache rien
    d'important ni la clairière du bois sacré."""
    w, h = SIZES[plant]
    if h < TALL:
        return True
    left, right, top, bottom = x - w / 2 - 12, x + w / 2 + 12, y - h - 12, y - 4
    if any(left <= px <= right and top <= py <= bottom for px, py in MUST_SEE):
        return False
    x0, x1 = max(int(left / 2), 0), min(int(right / 2), G.W)
    y0, y1 = max(int(top / 2), 0), min(int(bottom / 2), G.H)
    covered = SACRED_CORE[y0:y1, x0:x1]
    return covered.size == 0 or covered.mean() < 0.08


def far_from_others(x, y, spacing):
    return all(math.hypot(x - p["x"], y - p["y"]) >= max(spacing, p["_spacing"]) * 0.8 for p in placed)


def scatter(plants, count, region, spacing, footprint, sway, fade, weight=None, tries=4000):
    n = 0
    for _ in range(tries):
        if n >= count:
            break
        x = float(RNG.uniform(10, G.W * 2 - 10))
        y = float(RNG.uniform(24, G.H * 2 - 6))
        nx, ny = int(x / 2), int(y / 2)
        if not region[ny, nx] or not free(x, y, spacing):
            continue
        if weight is not None and RNG.random() > weight(nx, ny):
            continue
        if not far_from_others(x, y, spacing):
            continue
        plant = plants[int(RNG.integers(0, len(plants)))]
        if not hides_nothing(plant, x, y):
            continue
        placed.append({"plant": plant, "x": round(x), "y": round(y), "footprint": list(footprint),
                       "sway": sway, "fade": fade, "_spacing": spacing})
        n += 1


border = np.minimum.reduce([G.ys, G.W - 1 - G.xs, G.H - 1 - G.ys])
forest = G.FOREST & ~G.SACRED
sacred_ring = G.SACRED & ~binary_dilation(~G.SACRED, iterations=1) & (G.sacred_level < 16)


def forest_weight(nx, ny):
    """Plus dense sur les bords, plus clair près du sentier."""
    edge = 1.0 - min(border[ny, nx] / 90.0, 1.0)
    away = min(G.trail_d_10a[ny, nx] / 60.0, 1.0)
    return 0.25 + 0.55 * edge + 0.2 * away


# La forêt : grands arbres, arbres moyens, bambous près de l'eau, puis le sous-bois.
scatter(["tree_rainforest_big_a", "tree_rainforest_big_b"], 12, forest, 110, (12, 4), True, True, forest_weight)
scatter(["tree_rainforest_mid_a", "tree_rainforest_mid_b"], 20, forest, 80, (8, 4), True, True, forest_weight)
near_river = forest & (np.abs(G.xs - G.r_cx) < 60)
scatter(["bamboo"], 4, near_river, 70, (10, 4), True, True)
# Le bois sacré : de vieux arbres sur son pourtour, le cœur reste une clairière.
scatter(["tree_rainforest_big_a", "tree_rainforest_big_b", "tree_rainforest_mid_a"], 6, sacred_ring, 100, (12, 4), True, True)
scatter(["bush_a", "bush_b", "bush_berries"], 26, forest | sacred_ring, 44, (8, 3), True, False, forest_weight)
scatter(["sapling"], 10, forest, 40, (2, 2), True, False)
scatter(["fern_clump_a", "fern_clump_b"], 60, forest | G.SACRED, 30, (0, 0), True, False)
scatter(["tall_grass_a", "tall_grass_b"], 24, forest, 26, (0, 0), True, False)
scatter(["rock_moss"], 9, forest | G.SACRED, 60, (8, 3), False, False)

# Le village : ouvert, quelques manguiers, des buissons fleuris, des herbes hautes.
village = ~G.EAST & ~G.WATER & ~G.BANK
scatter(["tree_mango_a", "tree_mango_b"], 5, village, 150, (10, 4), True, True)
scatter(["bush_flowers", "bush_a", "bush_berries"], 10, village, 60, (8, 3), True, False)
scatter(["banana"], 3, village & (G.xs < 140), 60, (4, 3), True, False)
scatter(["tall_grass_a", "tall_grass_b"], 22, village, 34, (0, 0), True, False)


# Les clairières ouvertes après coup (lot 10d), en pixels du jeu : (x, y, rayon). On retire les
# plantes qui y poussaient, sans rien redistribuer : le reste de la carte ne bouge pas.
# - la case de l'ombiasy, à l'orée de la forêt, et son sol battu ;
# - la maison de l'ancien, au sud-ouest du village.
CLEARINGS = [(800, 545, 110), (140, 760, 105)]


def in_clearing(plant):
    return any(math.hypot(plant["x"] - x, plant["y"] - y) < r for x, y, r in CLEARINGS)


def on_new_way(plant):
    """Vrai si la plante pousse sur la cour ou un chemin redessinés au lot 10d : ses pieds, ou le
    bord de son empreinte au sol."""
    half = plant["footprint"][0]  # l'empreinte est en pixels du dessin, soit sa demi-largeur en natifs
    nx, ny = int(plant["x"] / 2), int(plant["y"] / 2)
    return any(new_ways[ny, min(max(nx + dx, 0), G.W - 1)] for dx in (-half // 2, 0, half // 2))


def main(out: Path):
    out.mkdir(parents=True, exist_ok=True)
    plants = [{k: v for k, v in p.items() if not k.startswith("_")}
              for p in sorted(placed, key=lambda p: p["y"]) if not in_clearing(p) and not on_new_way(p)]
    (out / "ch1_vegetation.json").write_text(json.dumps({"plants": plants}, indent=1), encoding="utf-8")
    counts = {}
    for p in plants:
        counts[p["plant"]] = counts.get(p["plant"], 0) + 1
    print(len(plants), "plantes :", counts)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
