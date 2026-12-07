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
    PROFOND, RIZ, SABLE_MOUILLE, SOUS_BOIS, TAXI, TERRE, TERRE_OMBRE, TOLE, JACARANDA, Canvas, bezier, checker,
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

from scipy.ndimage import binary_dilation, distance_transform_edt  # noqa: E402

# Des grappes de quelques pixels : les touffes, l'usure, la poussière (lot 10d).
clump_n = fbm(W, H, 3, 23, octaves=2)

# La cour de terre battue, devant la maison de famille. Son bord est rongé par l'herbe, et elle
# s'avance jusqu'au puits (lot 10d). YARD_10A garde le tracé du lot 10a : les plantes le suivent
# (place_vegetation.py), pour que la végétation déjà posée ne bouge pas.
yard_v = ((xs - 108) / 102) ** 2 + ((ys - 176) / 64) ** 2
YARD_10A = (yard_v < 1 + (edge_n - 0.5) * 0.32) & ~EAST
well_v = ((xs - 218) / 24) ** 2 + ((ys - 168) / 12) ** 2
yard_level = np.maximum(1 - yard_v, 1 - well_v) + (edge_n - 0.5) * 0.30 + (fine_n - 0.5) * 0.16
# Près du bord, l'herbe gagne par touffes : de plus en plus, à mesure qu'on s'éloigne du milieu.
YARD_GRASS = (yard_level > 0) & (yard_level < 0.16) & (clump_n + (0.16 - yard_level) * 2.2 > 0.78)
YARD = (yard_level > 0) & ~EAST & ~YARD_GRASS

# La colline du tombeau.
hill_v = ((xs - 236) / 46) ** 2 + ((ys - 84) / 26) ** 2
HILL = (hill_v < 1 + (edge_n - 0.5) * 0.25) & ~EAST & ~YARD

# Les chemins de latérite (lot 10d), de deux sortes :
# - la route du village, où passent les charrettes à zébus : elle part de la cour, longe la
#   rizière et sort de la carte par le sud ; deux ornières, de l'herbe au milieu ;
# - les sentiers, à pied : vers le gué (le passage « Descendre sur la berge »), vers la maison de
#   l'ancien, vers l'épicerie, devant la maison en briques ; étroits, usés au milieu.
road = bezier([(150, 222), (156, 246), (158, 268), (154, 296),
               (148, 326), (152, 362), (155, 398),
               (158, 432), (154, 470), (148, 504)])
to_bank = bezier([(154, 296), (196, 312), (226, 352), (262, 362), (270, 362), (276, 356), (288, 348)])
to_elder = bezier([(151, 322), (138, 348), (124, 394), (100, 404), (88, 406), (78, 405), (70, 404)])
to_shop = bezier([(156, 252), (174, 254), (194, 248), (212, 245)])
to_brick = bezier([(150, 476), (170, 488), (200, 497), (236, 499)])
road_d = distance_to_curve(W, H, road)
road_w = 8.0 + (edge_n - 0.5) * 3.0 + (fine_n - 0.5) * 1.6 + (clump_n - 0.5) * 1.4
ROAD = (road_d < road_w) & ~WATER & ~YARD & ~EAST
# Le sentier du gué est un peu plus large que les autres (c'est le chemin de tous les jours).
foot_d = np.minimum.reduce([distance_to_curve(W, H, to_bank) - 0.8, distance_to_curve(W, H, to_elder),
                            distance_to_curve(W, H, to_shop), distance_to_curve(W, H, to_brick)])
foot_w = 2.9 + (edge_n - 0.5) * 1.4 + (fine_n - 0.5) * 1.0 + (clump_n - 0.5) * 1.4
# Devant l'épicerie et devant la porte de l'ancien, la terre est usée par ceux qui attendent.
shop_v = ((xs - 229) / 19) ** 2 + ((ys - 242) / 5) ** 2
elder_v = ((xs - 70) / 10) ** 2 + ((ys - 405) / 4) ** 2
APRON = np.minimum(shop_v, elder_v) < 1 + (fine_n - 0.5) * 0.6 + (clump_n - 0.5) * 0.5
FOOT = ((foot_d < foot_w) | APRON) & ~WATER & ~YARD & ~EAST & ~ROAD
PATH = ROAD | FOOT

# Le tracé des chemins du lot 10a, que suivent les plantes (voir YARD_10A).
south_10a = bezier([(158, 232), (154, 272), (146, 320), (166, 376)])
lat_d = np.minimum(distance_to_curve(W, H, south_10a), distance_to_curve(W, H, to_bank))
PATH_10A = (lat_d < 4.4 + (edge_n - 0.5) * 2.2) & ~WATER & ~YARD_10A & ~EAST
# Un sentier d'herbe usée vers le tombeau.
hill_path = bezier([(176, 118), (196, 108), (214, 98), (230, 92)])
hill_d = distance_to_curve(W, H, hill_path)
WORN = (hill_d < 2.6 + (edge_n - 0.5) * 2) & ~YARD & ~HILL & ~EAST

# La rizière : trois casiers en gradins.
PADDY = ((xs > 168 + (edge_n - 0.5) * 6 + 1.5 * np.sin(ys / 23)) & (xs < 272 + (edge_n - 0.5) * 6 + 1.5 * np.sin(ys / 19))
         & (ys > 378 + 1.5 * np.sin(xs / 21)) & (ys < 436 + 1.5 * np.sin(xs / 17)) & ~BANK & ~WATER)
paddy_rows = [378, 397, 417, 436]

# Le sentier de la forêt : du gué à la ruche, puis à l'orée du bois sacré, puis à l'autel et
# à l'Arbre gardien. Au lot 10d, ses deux coudes sont arrondis (les points de contrôle sont
# alignés de part et d'autre de chaque jonction) et son bord est rongé par les touffes.
# TRAIL_10A et trail_d_10a gardent le tracé du lot 10a, que suivent les plantes.
trail_10a = bezier([(316, 342), (340, 334), (366, 318), (392, 324),
                    (430, 336), (500, 372), (552, 392),
                    (586, 378), (616, 338), (648, 326),
                    (652, 296), (656, 258), (672, 222),
                    (680, 214), (686, 210), (690, 205)])
trail_d_10a = distance_to_curve(W, H, trail_10a)
TRAIL_10A = (trail_d_10a < 3.2 + (edge_n - 0.5) * 2) & EAST & ~BANK & ~WATER
trail = bezier([(316, 342), (340, 334), (366, 318), (392, 324),
                (430, 336), (512, 398), (552, 392),
                (586, 387), (628, 350), (648, 326),
                (659, 312), (656, 258), (672, 222),
                (680, 214), (686, 210), (690, 205)])
trail_d = distance_to_curve(W, H, trail)
trail_w = 3.2 + (edge_n - 0.5) * 2 + (clump_n - 0.5) * 1.2
TRAIL = (trail_d < trail_w) & EAST & ~BANK & ~WATER

# Le bois sacré (le même polygone que la zone du jeu, autour de (1300, 550) / 2).
SACRED_POLY = [(-120, -195), (-40, -205), (60, -190), (130, -150), (150, -60), (145, 40), (150, 130),
               (110, 190), (20, 205), (-70, 195), (-135, 150), (-150, 60), (-140, -40), (-150, -130)]
sacred_pts = [(650 + x / 2, 275 + y / 2) for x, y in SACRED_POLY]
SACRED_CORE = polygon_mask(W, H, sacred_pts)
# Un bord naturel : le polygone grossi ou rongé selon le bruit.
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
# La cour (lot 10d). Balayée chaque matin, elle reste claire ; là où l'on marche le plus (de la
# porte à la cuisine, au puits, à la route), la terre est tassée et plus sombre, tramée sur ses
# bords pour ne pas faire de trait. Près de l'herbe, la terre est moins balayée.
c.fill(YARD, TAXI)
lanes = [bezier([(85, 118), (72, 134), (58, 150), (48, 166)]),     # la porte, la cuisine
         bezier([(85, 118), (130, 128), (180, 150), (214, 170)]),  # la porte, le puits
         bezier([(85, 118), (108, 160), (138, 200), (152, 232)]),  # la porte, la route
         bezier([(48, 172), (40, 190), (34, 208), (30, 226)])]     # la cuisine, le pilon
lane_d = np.minimum.reduce([distance_to_curve(W, H, lane) for lane in lanes])
lane_w = 5.0 + (fine_n - 0.5) * 2.4
TRODDEN = YARD & (lane_d < lane_w)
c.fill(TRODDEN & (lane_d < lane_w - 2.5) & (clump_n > 0.5), PAILLE)
c.fill(TRODDEN & CHECK & (clump_n > 0.55), PAILLE)
c.fill(YARD & (yard_level < 0.06) & CHECK, PAILLE)
c.fill(YARD & (yard_level < 0.03) & (clump_n > 0.5), TERRE_OMBRE)

# La route : la latérite poussiéreuse, plus claire par plaques où le soleil l'a séchée ; un bord
# un peu plus sombre par endroits (l'herbe le recouvre ailleurs).
yard_gap = distance_transform_edt(~YARD)  # la distance à la cour, en pixels
c.fill(ROAD, LAT_POUSSIERE)
c.fill(ROAD & (clump_n > 0.62), LAT_CLAIR)
c.fill(ROAD & (road_d > road_w - 1.0) & (clump_n < 0.45), LAT_OMBRE)
# Les deux ornières des roues, qui commencent passé l'entrée de la cour : le fond sombre, et le
# bord du bas éclairé (la lumière vient d'en haut à gauche).
rut_off = 4.3 + (fine_n - 0.5) * 0.8
RUT = ROAD & (np.abs(road_d - rut_off) < 0.6) & (yard_gap > 5)
c.fill(RUT, LAT_OMBRE)
c.fill(RUT & (clump_n > 0.66), LATERITE)
c.fill(np.roll(RUT, 1, axis=0) & ROAD & ~RUT & (clump_n > 0.40), LAT_CLAIR)
# L'herbe pousse au milieu, entre les pas des zébus ; le haut de chaque touffe prend la lumière.
MID = ROAD & (road_d < 1.4) & (clump_n > 0.60) & (yard_gap > 9)
c.fill(MID, HERBE)
c.fill(MID & ~np.roll(MID, 1, axis=0), RIZ)
# L'entrée de la cour : la latérite et la terre battue se mêlent, en trame.
c.fill(ROAD & (yard_gap <= 3) & CHECK, PAILLE)
c.fill(YARD & (road_d < road_w) & (distance_transform_edt(YARD) <= 3) & CHECK, LAT_POUSSIERE)

# Les sentiers : plus étroits, usés et clairs au milieu ; devant l'épicerie et chez l'ancien,
# la terre piétinée.
c.fill(FOOT, LAT_POUSSIERE)
c.fill(FOOT & (foot_d < 1.1) & (clump_n > 0.38), LAT_CLAIR)
c.fill(FOOT & APRON & (clump_n > 0.56), LAT_CLAIR)
c.fill(FOOT & (foot_d > foot_w - 0.9) & ~APRON & (clump_n < 0.42), LAT_OMBRE)

# L'herbe mord les bords des chemins, par petites grappes.
grass_side = binary_dilation(GRASS, iterations=1)
bite = PATH & grass_side & (clump_n > 0.55)
bite |= PATH & binary_dilation(bite, iterations=1) & (clump_n > 0.70)
c.fill(bite, HERBE)
c.fill(bite & ~np.roll(bite, 1, axis=0), RIZ)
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

# --- La cour et les chemins, de près (lot 10d) -------------------------------------------------
# Un tirage à part : les détails du lot 10a restent à leur place.
R = np.random.default_rng(1010)


def point_on(curve, y=None, t=None):
    """Un point de la courbe (le plus proche de la hauteur y, ou à la fraction t), et sa normale."""
    i = int(np.argmin(np.abs(curve[:, 1] - y))) if y is not None else int(t * (len(curve) - 1))
    i = min(max(i, 1), len(curve) - 2)
    tx, ty = curve[i + 1] - curve[i - 1]
    n = math.hypot(tx, ty) or 1.0
    return curve[i], np.array([-ty / n, tx / n])


# Les traces de balai : des éventails de trois arcs, là où personne ne marche.
for k in range(18):
    for tries in range(60):
        cx, cy = int(R.integers(14, 230)), int(R.integers(122, 228))
        if YARD[cy, cx] and yard_level[cy, cx] > 0.18 and lane_d[cy, cx] > lane_w[cy, cx] + 2:
            break
    r0 = int(R.integers(5, 9))
    a0 = R.uniform(-0.5, 2.4)
    for ring in range(3):
        rr = r0 + ring * 3
        n = int(rr * 1.2) + 3
        for i in range(n):
            a = a0 + 1.0 * i / (n - 1)
            x, y = int(round(cx + rr * math.cos(a))), int(round(cy + rr * math.sin(a) * 0.55))
            if 0 <= x < W and 0 <= y < H and YARD[y, x] and not TRODDEN[y, x] and R.random() > 0.3:
                c.put(x, y, CREME)

# Des pas sur la terre tassée : gauche, droite, en courtes suites (on ne les voit pas partout).
for lane, start, count in ((lanes[2], 0.18, 7), (lanes[1], 0.45, 6), (lanes[0], 0.25, 5), (road, 0.02, 4)):
    for i in range(count):
        p, nrm = point_on(lane, t=start + i * 0.035)
        q = p + nrm * (1.2 if i % 2 else -1.2)
        x, y = int(round(q[0])), int(round(q[1]))
        if YARD[y, x] or PATH[y, x]:
            c.put(x, y, TERRE_OMBRE if YARD[y, x] else LAT_OMBRE)
            c.put(x, y + 1, TERRE_OMBRE if YARD[y, x] else LAT_OMBRE)

# Les sabots des zébus, entre les ornières : deux petits creux côte à côte.
for k in range(10):
    p, nrm = point_on(road, t=R.uniform(0.25, 0.95))
    q = p + nrm * R.uniform(-1.6, 1.6)
    x, y = int(round(q[0])), int(round(q[1]))
    if ROAD[y, x] and ROAD[y, x + 2] and not MID[y, x]:
        c.put(x, y, LAT_OMBRE)
        c.put(x + 2, y, LAT_OMBRE)

# Les gouttes du toit de la maison de famille : une ligne de petits creux au pied de l'avant-toit.
for x in range(24, 147, 3):
    if YARD[117, x]:
        c.put(x, 117, TERRE_OMBRE)
        c.put(x + 1, 118, CREME)

# Les cendres devant la cuisine dehors : on y vide les foyers.
ash_v = ((xs - 44) / 20) ** 2 + ((ys - 169) / 3.5) ** 2
ash = YARD & (ash_v < 1)
c.fill(ash & (clump_n > 0.52), CENDRE)
c.fill(ash & (clump_n > 0.66), GRIS)
for k in range(10):
    x, y = int(R.integers(28, 62)), int(R.integers(167, 172))
    if ash[y, x]:
        c.put(x, y, PEAU1)  # un charbon

# Autour du puits, la terre est mouillée, et une flaque reste au pied de la margelle.
wet_v = ((xs - 225) / 15) ** 2 + ((ys - 168) / 6) ** 2
c.fill(YARD & (wet_v < 1) & (clump_n > 0.48), SABLE_MOUILLE)
c.fill(YARD & (wet_v < 1.3) & (wet_v >= 1) & CHECK, TERRE_OMBRE)


def puddle(cx, cy, along):
    """Une flaque, allongée dans le sens donné : l'eau, le ciel qui s'y reflète, la boue autour."""
    ax, ay = along
    for y in range(int(cy) - 5, int(cy) + 6):
        for x in range(int(cx) - 5, int(cx) + 6):
            u = (x - cx) * ax + (y - cy) * ay      # le long de la flaque
            v = -(x - cx) * ay + (y - cy) * ax     # en travers
            d = (u / 3.4) ** 2 + (v / 1.3) ** 2
            if d < 1:
                c.put(x, y, EAU)
            elif d < 1.9 and (PATH[y, x] or YARD[y, x]):
                c.put(x, y, SABLE_MOUILLE)
    c.put(int(round(cx - ax * 2)), int(round(cy - ay * 2)), EAU_CLAIRE)
    c.put(int(round(cx - ax)), int(round(cy - ay)), CIEL)


puddle(231, 171, (1.0, 0.0))
# Deux flaques dans les ornières de la route, près de la rizière.
for y_at, side in ((350, 1), (446, -1)):
    p, nrm = point_on(road, y=y_at)
    tangent = np.array([nrm[1], -nrm[0]])
    q = p + nrm * 4.3 * side
    puddle(q[0], q[1], tangent)


def stone(x, y, big):
    """Une pierre posée : le dessus au soleil, le bas dans l'ombre, son ombre sur le sol à droite."""
    shape = ([(1, 0, GRIS), (2, 0, GRIS), (0, 1, GRIS), (1, 1, GRIS), (2, 1, CENDRE), (3, 1, CENDRE),
              (0, 2, CENDRE), (1, 2, CENDRE), (2, 2, CENDRE), (3, 2, TOLE)] if big else
             [(0, 0, GRIS), (1, 0, GRIS), (2, 0, CENDRE), (0, 1, CENDRE), (1, 1, CENDRE), (2, 1, TOLE)])
    wide, tall = (4, 3) if big else (3, 2)
    for dx in range(1, wide + 1):
        c.put(x + dx, y + tall, darker(c.get(min(x + dx, W - 1), min(y + tall, H - 1))))
    c.put(x + wide, y + tall - 1, darker(c.get(min(x + wide, W - 1), y + tall - 1)))
    for dx, dy, col in shape:
        c.put(x + dx, y + dy, col)


# Des pierres au bord de la route, à la sortie de la cour, et quelques-unes au bord des sentiers
# près des maisons (on les a poussées là en dégageant le chemin).
for i in range(7):
    p, nrm = point_on(road, t=R.uniform(0.07, 0.32))
    q = p + nrm * (road_w[int(p[1]), int(p[0])] + R.uniform(-1.0, 0.5)) * (1 if R.random() < 0.5 else -1)
    stone(int(q[0]) - 1, int(q[1]) - 1, big=(i % 3 == 0))
for curve, ts in ((to_elder, (0.55, 0.78, 0.9)), (to_shop, (0.4, 0.8)), (to_bank, (0.1,))):
    for j, t in enumerate(ts):
        p, nrm = point_on(curve, t=t)
        q = p + nrm * 3.6 * (1 if j % 2 else -1)
        stone(int(q[0]) - 1, int(q[1]) - 1, big=False)

# Des grattages de poules au bord de la cour : un petit V.
for k in range(9):
    for tries in range(40):
        x, y = int(R.integers(10, 230)), int(R.integers(120, 236))
        if YARD[y, x] and yard_level[y, x] < 0.25 and not TRODDEN[y, x]:
            break
    for dx, dy in ((0, 0), (1, 1), (2, 0)):
        if YARD[y + dy, x + dx]:
            c.put(x + dx, y + dy, TERRE_OMBRE)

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
