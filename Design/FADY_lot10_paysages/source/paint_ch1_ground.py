"""Lot 10a : le sol peint de la carte du chapitre 1 (800 x 500 pixels natifs, affichée x2).

Le sol respecte la place de tout ce qui est déjà dans le jeu (maisons, habitants, rivière, bois
sacré, passages) : les positions viennent de game/world/prototype_map.tscn, divisées par 2.

Sorties (dossier donné) :
- ch1_ground_day.png        le sol, opaque, taille native ;
- ch1_ground_day_x2.png     le même à la taille du jeu ;
- ch1_water_mask.png        blanc là où il y a de l'eau (pour l'effet du courant) ;
- ch1_layout.json           le tracé de la rivière (pour la zone d'eau du jeu), en pixels du jeu.

Usage : python paint_ch1_ground.py <dossier de sortie>
"""
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fady_paint import (  # noqa: E402
    BLANC, BOIS, CENDRE, CIEL, CREME, EAU, EAU_CLAIRE, EAU_PROFONDE, FORET, GRIS, HERBE, HERBE_OMBRE,
    HERBE_SOLEIL, HUMUS, JAUNE, LATERITE, LAT_CLAIR, LAT_OMBRE, LAT_POUSSIERE, LITIERE, MAGENTA, MOUSSE, PAILLE, PEAU1,
    PROFOND, RIZ, SABLE_MOUILLE, SOUS_BOIS, TAXI, TERRE, TERRE_OMBRE, JACARANDA, Canvas, bezier, checker,
    code, darker, decode, distance_to_curve, fbm, lighter, polygon_mask,
)

W, H = 800, 500
RNG = np.random.default_rng(2026)
ys, xs = np.mgrid[0:H, 0:W].astype(float)
CHECK = checker(W, H)
edge_n = fbm(W, H, 14, 5)
patch_n = fbm(W, H, 34, 11, octaves=3)
fine_n = fbm(W, H, 7, 17, octaves=2)

# --- Le plan ---------------------------------------------------------------------------------------
# La rivière (la zone d'eau du jeu suit ce tracé).
def river_center(y):
    return 300 + 6 * np.sin(y / 48 + 0.4) + 2.5 * np.sin(y / 17 + 1.3)


def river_half(y):
    return 15 + 1.2 * np.sin(y / 31)


r_cx = river_center(ys)
r_hw = river_half(ys) + (edge_n - 0.5) * 2.0
r_d = np.abs(xs - r_cx)
WATER = r_d < r_hw
bank_w = 3.5 + (edge_n - 0.5) * 4 + np.clip(np.sin(ys / 48 + 0.4) * (np.sign(xs - r_cx)), 0, 1) * 2.5
BANK = (r_d < r_hw + bank_w) & ~WATER
EAST = xs > r_cx

# La cour de terre battue, devant la maison de famille.
yard_v = ((xs - 108) / 102) ** 2 + ((ys - 176) / 64) ** 2
YARD = (yard_v < 1 + (edge_n - 0.5) * 0.32) & ~EAST

# La colline du tombeau.
hill_v = ((xs - 236) / 46) ** 2 + ((ys - 84) / 26) ** 2
HILL = (hill_v < 1 + (edge_n - 0.5) * 0.25) & ~EAST & ~YARD

# Les chemins de latérite : vers la rizière, et vers la berge (le passage « Descendre sur la berge »).
south = bezier([(158, 232), (154, 272), (146, 320), (166, 376)])
to_bank = bezier([(154, 296), (196, 312), (226, 352), (262, 362), (270, 362), (276, 356), (288, 348)])
lat_d = np.minimum(distance_to_curve(W, H, south), distance_to_curve(W, H, to_bank))
lat_w = 4.4 + (edge_n - 0.5) * 2.2
PATH = (lat_d < lat_w) & ~WATER & ~YARD & ~EAST
# Un sentier d'herbe usée vers le tombeau.
hill_path = bezier([(176, 118), (196, 108), (214, 98), (230, 92)])
hill_d = distance_to_curve(W, H, hill_path)
WORN = (hill_d < 2.6 + (edge_n - 0.5) * 2) & ~YARD & ~HILL & ~EAST

# La rizière : trois casiers en gradins.
PADDY = ((xs > 168 + (edge_n - 0.5) * 6 + 1.5 * np.sin(ys / 23)) & (xs < 272 + (edge_n - 0.5) * 6 + 1.5 * np.sin(ys / 19))
         & (ys > 378 + 1.5 * np.sin(xs / 21)) & (ys < 436 + 1.5 * np.sin(xs / 17)) & ~BANK & ~WATER)
paddy_rows = [378, 397, 417, 436]

# Le sentier de la forêt : du gué à la ruche, puis à l'orée du bois sacré, puis à l'autel et
# à l'Arbre gardien.
trail = bezier([(316, 342), (340, 334), (366, 318), (392, 324),
                (430, 336), (500, 372), (552, 392),
                (586, 378), (616, 338), (648, 326),
                (652, 296), (656, 258), (672, 222),
                (680, 214), (686, 210), (690, 205)])
trail_d = distance_to_curve(W, H, trail)
trail_w = 3.2 + (edge_n - 0.5) * 2
TRAIL = (trail_d < trail_w) & EAST & ~BANK & ~WATER

# Le bois sacré (le même polygone que la zone du jeu, autour de (1300, 550) / 2).
SACRED_POLY = [(-120, -195), (-40, -205), (60, -190), (130, -150), (150, -60), (145, 40), (150, 130),
               (110, 190), (20, 205), (-70, 195), (-135, 150), (-150, 60), (-140, -40), (-150, -130)]
sacred_pts = [(650 + x / 2, 275 + y / 2) for x, y in SACRED_POLY]
SACRED_CORE = polygon_mask(W, H, sacred_pts)
# Un bord naturel : le polygone grossi ou rongé selon le bruit.
from scipy.ndimage import distance_transform_edt  # noqa: E402
inside_d = distance_transform_edt(SACRED_CORE)
outside_d = distance_transform_edt(~SACRED_CORE)
signed = np.where(SACRED_CORE, inside_d, -outside_d)
sacred_level = signed + (edge_n - 0.5) * 10 + (fine_n - 0.5) * 6
SACRED = sacred_level > 0
SACRED_EDGE = SACRED & (sacred_level < 7)

FOREST = EAST & ~WATER & ~BANK
GRASS = ~EAST & ~WATER & ~BANK & ~YARD & ~PATH & ~PADDY

c = Canvas(W, H, HERBE)

# --- Le village : une herbe calme -----------------------------------------------------------------
g = GRASS | HILL | WORN
c.fill(g, HERBE)
c.fill(g & (patch_n < 0.31), MOUSSE)
c.fill(g & (patch_n > 0.74), RIZ)
# La colline : plus claire au soleil (en haut à gauche), plus sombre en bas à droite.
hill_light = HILL & (((xs - 236) / 46) * 0.6 + ((ys - 84) / 26) < -0.45)
hill_dark = HILL & (((xs - 236) / 46) * 0.6 + ((ys - 84) / 26) > 0.75)
c.fill(HILL, HERBE)
c.fill(hill_light & (fine_n > 0.4), RIZ)
c.fill(hill_dark & (fine_n > 0.35), MOUSSE)
# L'herbe usée du sentier du tombeau.
c.fill(WORN, RIZ)
c.fill(WORN & (hill_d < 1.2) & (fine_n > 0.45), PAILLE)

# --- La forêt : un sol sombre et vivant -----------------------------------------------------------
f = FOREST & ~SACRED
c.fill(f, FORET)
c.fill(f & (patch_n < 0.36), HERBE_OMBRE)
c.fill(f & (patch_n > 0.76), MOUSSE)
# Les bords de la carte, sous des arbres qu'on ne voit pas : plus sombres (ça cadre l'image).
border = np.minimum.reduce([ys, W - 1 - xs, H - 1 - ys])
frame_n = fbm(W, H, 20, 41, octaves=3)
c.fill(f & (border + frame_n * 34 < 26), HERBE_OMBRE)
c.fill(f & (border + frame_n * 26 < 13), PROFOND)
c.fill(f & (border + frame_n * 16 < 4), SOUS_BOIS)
# Sous les grands arbres : une ombre plus profonde.
for tx, ty, r in [(360, 95, 30), (525, 70, 30), (765, 115, 30), (490, 190, 18), (770, 415, 18),
                  (650, 450, 18), (410, 460, 18), (592, 260, 16), (705, 360, 16), (380, 235, 14), (450, 280, 14)]:
    v = ((xs - tx - 6) / r) ** 2 + ((ys - ty - 4) / (r * 0.55)) ** 2
    c.fill(f & (v < 1 + (fine_n - 0.5) * 0.6) & (r >= 30), HERBE_OMBRE)

# --- Le bois sacré : la mousse, plus calme, plus sombre ---------------------------------------------
c.fill(SACRED, MOUSSE)
c.fill(SACRED & (patch_n < 0.40), FORET)
c.fill(SACRED & (patch_n > 0.70), HERBE)
c.fill(SACRED_EDGE & (fine_n < 0.62), FORET)
c.fill(SACRED_EDGE & (sacred_level < 4) & (fine_n < 0.55), HERBE_OMBRE)
c.fill(SACRED_EDGE & (sacred_level < 2) & (fine_n < 0.42), PROFOND)

# --- La cour, les chemins, la rizière ------------------------------------------------------------
c.fill(YARD, TAXI)
c.fill(YARD & (patch_n < 0.28), PAILLE)
c.fill(PATH, LAT_POUSSIERE)
c.fill(PATH & (lat_d > lat_w - 1.3), LAT_OMBRE)
c.fill(PATH & (lat_d < 1.5) & (fine_n > 0.48), LAT_CLAIR)
c.fill(TRAIL, HUMUS)
c.fill(TRAIL & (trail_d < 1.3) & (fine_n > 0.5), LITIERE)
c.fill(TRAIL & SACRED, MOUSSE)  # dans le bois sacré, le sentier est un tapis de mousse
c.fill(TRAIL & SACRED & (trail_d < 1.2), FORET)

# La rizière : l'eau qui reflète le ciel, les diguettes, les rangs de jeunes plants.
c.fill(PADDY, EAU)
# Le ciel qui se reflète : quelques traits clairs, couchés.
for k in range(40):
    y, x = int(RNG.integers(380, 435)), int(RNG.integers(170, 268))
    for i in range(int(RNG.integers(3, 9))):
        if PADDY[y, x + i]:
            c.put(x + i, y, CIEL if k % 4 == 0 else EAU_CLAIRE)
for row in paddy_rows:
    wave = row + 1.5 * np.sin(xs / 19 + row) + (edge_n - 0.5) * 2
    bund = PADDY & (np.abs(ys - wave) < 1.8)
    c.fill(bund, TERRE_OMBRE)
    c.fill(bund & (ys < wave), HERBE)
inner = ((xs > 171 + (edge_n - 0.5) * 6 + 1.5 * np.sin(ys / 23)) & (xs < 269 + (edge_n - 0.5) * 6 + 1.5 * np.sin(ys / 19)))
paddy_edge = PADDY & ~inner
c.fill(paddy_edge, TERRE_OMBRE)
# Les jeunes plants, repiqués en rangs réguliers (c'est la main de l'homme : là, les lignes droites
# sont justes) : un pied sombre, une pointe claire.
for y in range(383, 434, 4):
    for x in range(173, 270, 4):
        if PADDY[y, x] and PADDY[y - 1, x] and decode(int(c.px[y, x])) in (EAU, EAU_CLAIRE, CIEL):
            c.put(x, y, HERBE)
            c.put(x, y - 1, RIZ)

# --- La rivière et ses berges ---------------------------------------------------------------------
depth = 1 - r_d / np.maximum(r_hw, 1)
c.fill(WATER, EAU)
c.fill(WATER & ((depth > 0.58) | ((depth > 0.48) & CHECK)), EAU_PROFONDE)
c.fill(WATER & (depth < 0.13), EAU_CLAIRE)
c.fill(BANK, PAILLE)
c.fill(BANK & (fine_n > 0.55), TAXI)
c.fill(BANK & (r_d < r_hw + 1.4), SABLE_MOUILLE)
c.fill(BANK & EAST & (r_d > r_hw + 3.2), HUMUS)  # côté forêt, la berge est plus sombre

# Le gué : des pierres plates pour traverser, à hauteur du chemin.
for i, (sx, sy) in enumerate([(282, 351), (290, 347), (299, 344), (308, 342), (316, 342)]):
    for dy in range(-1, 2):
        for dx in range(-2, 3):
            if abs(dx) == 2 and dy != 0:
                continue
            c.put(sx + dx, sy + dy, GRIS if (dx + dy) < 0 else CENDRE)
    c.put(sx + 2, sy + 2, EAU_PROFONDE)
    c.put(sx + 1, sy + 2, EAU_PROFONDE)
    c.put(sx - 1, sy - 1, BLANC)

# --- Les bords : ombre fine sous l'herbe, herbe qui déborde ------------------------------------------
ground = c.px.copy()
grassy = g | (FOREST & ~TRAIL)
up = np.roll(grassy, 1, axis=0)
left = np.roll(grassy, 1, axis=1)
lip = (up | left) & ~grassy & ~WATER
for y, x in zip(*np.nonzero(lip)):
    c.px[y, x] = code(darker(decode(int(ground[y, x]))))
for k in range(2600):
    y, x = int(RNG.integers(1, H - 1)), int(RNG.integers(1, W - 1))
    if (YARD[y, x] or PATH[y, x] or BANK[y, x] or TRAIL[y, x]) and (grassy[y - 1, x] or grassy[y, x - 1] or grassy[y + 1, x] or grassy[y, x + 1]):
        base = FORET if EAST[y, x] else HERBE
        c.put(x, y, base)
        if RNG.random() < 0.5:
            c.put(x, y - 1, lighter(base))

# --- Les détails en grappes ---------------------------------------------------------------------
TUFTS = [[(0, 1), (1, 0), (2, 1)], [(0, 0), (1, 1), (2, 0)], [(0, 1), (1, 0), (1, 1), (2, 0), (3, 1)],
         [(0, 0), (0, 1), (2, 0), (2, 1)]]


def tuft(x, y, region):
    shape = TUFTS[int(RNG.integers(0, len(TUFTS)))]
    if y + 2 >= H or x + 4 >= W:
        return
    base = c.get(x, y + 2)
    for dx, dy in shape:
        if region[y + dy, x + dx]:
            c.put(x + dx, y + dy, lighter(base))
    c.put(x + 1, y + 2, darker(base))


for k in range(3600):
    y, x = int(RNG.integers(2, H - 3)), int(RNG.integers(2, W - 5))
    if g[y, x]:
        tuft(x, y, g)
    elif FOREST[y, x] and not SACRED[y, x] and not TRAIL[y, x] and RNG.random() < 0.6:
        tuft(x, y, FOREST)

# Fleurs, en taches, dans le village et sur la colline.
for color, n in ((JAUNE, 14), (BLANC, 10), (MAGENTA, 6), (JACARANDA, 4)):
    for k in range(n):
        for tries in range(50):
            cx, cy = int(RNG.integers(8, 280)), int(RNG.integers(20, 480))
            if g[cy, cx]:
                break
        for i in range(int(RNG.integers(4, 9))):
            x, y = int(cx + RNG.normal(0, 3)), int(cy + RNG.normal(0, 2))
            if 1 <= x < W - 1 and 1 <= y < H - 1 and g[y, x]:
                c.put(x, y, color)
                c.put(x, y + 1, darker(c.get(x, y + 1)))

# Petites fleurs blanches dans la mousse du bois sacré, très rares.
for k in range(5):
    for tries in range(80):
        cx, cy = int(RNG.integers(570, 730)), int(RNG.integers(180, 370))
        if SACRED[cy, cx] and not SACRED_EDGE[cy, cx]:
            break
    for i in range(int(RNG.integers(3, 6))):
        x, y = int(cx + RNG.normal(0, 2.5)), int(cy + RNG.normal(0, 1.5))
        if SACRED[y, x]:
            c.put(x, y, BLANC)

# Feuilles mortes en petites grappes sur le sol de la forêt.
for k in range(900):
    y, x = int(RNG.integers(2, H - 3)), int(RNG.integers(2, W - 3))
    if FOREST[y, x] and not SACRED[y, x]:
        col = [LITIERE, HUMUS, PAILLE, BOIS][int(RNG.integers(0, 4))]
        c.put(x, y, col)
        if RNG.random() < 0.5:
            c.put(x + 1, y, darker(col))


# Fougères basses : un petit éventail de frondes, éclairé en haut à gauche.
def fern(cx, cy, size):
    for i in range(5):
        a = math.pi * (1.1 + 0.2 * i)
        for t in range(1, size):
            x = int(round(cx + math.cos(a) * t))
            y = int(round(cy + math.sin(a) * t * 0.7))
            col = MOUSSE if i < 2 else (FORET if i < 4 else HERBE_OMBRE)
            if t == size - 1:
                col = lighter(col)
            c.put(x, y, col)
    for i in range(5):
        a = math.pi * (-0.1 - 0.2 * i) + math.pi
        for t in range(1, size - 1):
            x = int(round(cx - math.cos(a) * t))
            y = int(round(cy + math.sin(a) * t * 0.5))
            c.put(x, y, MOUSSE if i < 2 else FORET)
    c.put(cx, cy, HERBE_OMBRE)
    c.put(cx + 1, cy + 1, PROFOND)


for k in range(170):
    for tries in range(40):
        x, y = int(RNG.integers(8, W - 8)), int(RNG.integers(8, H - 8))
        if FOREST[y, x] and not TRAIL[y, x] and trail_d[y, x] > 6:
            break
    fern(x, y, int(RNG.integers(3, 6)))


# Racines qui sortent du sol autour des grands arbres.
def roots(tx, ty, n, length):
    for i in range(n):
        a = RNG.uniform(-0.3, math.pi + 0.3)
        x, y = float(tx), float(ty)
        for t in range(length):
            x += math.cos(a)
            y += math.sin(a) * 0.45
            a += RNG.normal(0, 0.2)
            c.put(int(x), int(y), BOIS if t < length / 2 else PEAU1)
            c.put(int(x) + 1, int(y) + 1, darker(c.get(min(int(x) + 1, W - 1), min(int(y) + 1, H - 1))))


for tx, ty in [(360, 95), (525, 70), (765, 115)]:
    roots(tx, ty + 2, 6, 16)
roots(650, 237, 7, 18)  # l'Arbre gardien

# Cailloux, ici et là.
for k in range(160):
    y, x = int(RNG.integers(2, H - 3)), int(RNG.integers(2, W - 3))
    if WATER[y, x] or PADDY[y, x]:
        continue
    c.put(x, y, GRIS)
    c.put(x + 1, y, CENDRE)
    c.put(x, y + 1, CENDRE)
    c.put(x + 1, y + 1, darker(c.get(x + 1, min(y + 2, H - 1))))
    if FOREST[y, x] and RNG.random() < 0.6:
        c.put(x, y, MOUSSE)  # la mousse sur les pierres de la forêt

# Traces de balai dans la cour : de petits arcs clairs, peu nombreux.
for k in range(46):
    for tries in range(30):
        cx, cy = int(RNG.integers(12, 205)), int(RNG.integers(118, 236))
        if YARD[cy, cx]:
            break
    r = int(RNG.integers(5, 10))
    a0 = RNG.uniform(0.2, 1.2)
    for i in range(r // 2 + 2):
        a = a0 + i * 0.12
        x, y = int(cx + r * math.cos(a)), int(cy + r * math.sin(a) * 0.5)
        if 0 <= x < W and 0 <= y < H and YARD[y, x]:
            c.put(x, y, CREME)

# Des cailloux clairs sur la latérite.
for k in range(60):
    pts = south if RNG.random() < 0.5 else to_bank
    px, py = pts[int(RNG.integers(0, len(pts)))] + RNG.normal(0, 1.5, 2)
    x, y = int(px), int(py)
    if 0 <= x < W - 1 and 0 <= y < H - 1 and PATH[y, x] and PATH[y + 1, x + 1]:
        c.put(x, y, LAT_CLAIR)
        c.put(x + 1, y + 1, LAT_OMBRE)

# Les reflets du ciel ne sont pas peints : l'effet du courant (ground_water.gdshader) les fait
# glisser vers le sud en jeu.

# Écume là où l'eau touche le sable, par endroits.
for y, x in zip(*np.nonzero(WATER & (np.roll(BANK, 1, axis=1) | np.roll(BANK, -1, axis=1)) & (patch_n > 0.45))):
    c.put(x, y, BLANC if y % 3 else EAU_CLAIRE)

# --- Nettoyage final : pas de pixel isolé dans les grandes surfaces ----------------------------------
c.clean_isolated(GRASS & ~HILL, passes=1)


def main(out: Path):
    out.mkdir(parents=True, exist_ok=True)
    rgb = c.to_rgb()
    Image.fromarray(rgb, "RGB").save(out / "ch1_ground_day.png")
    Image.fromarray(rgb, "RGB").resize((W * 2, H * 2), Image.NEAREST).save(out / "ch1_ground_day_x2.png")
    Image.fromarray((WATER * 255).astype(np.uint8), "L").save(out / "ch1_water_mask.png")
    # Le tracé de la rivière en pixels du jeu (x2), pour la zone d'eau (le héros s'y mouille les pieds).
    left = [(round(float(river_center(y) - river_half(y)) * 2), y * 2) for y in range(0, H + 1, 10)]
    right = [(round(float(river_center(y) + river_half(y)) * 2), y * 2) for y in range(H, -1, -10)]
    layout = {
        "size": [W * 2, H * 2],
        "river_polygon": left + right,
        "new_colors": {k: list(v) for k, v in __import__("fady_paint").NEW_COLORS.items()},
    }
    (out / "ch1_layout.json").write_text(json.dumps(layout, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
