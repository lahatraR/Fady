"""Lot 10, essai : un coin du village au bord de la rivière (200 x 125 pixels natifs).

Sert à juger le style des paysages avant de dessiner toute la carte. Règles suivies :
- un seul soleil, en haut à gauche ; ombres portées vers le bas à droite, ombres de contact ;
- des rampes de couleurs avec un décalage de teinte (la palette 28, et quelques tons ajoutés,
  listés dans NEW_COLORS) ;
- des grappes de pixels, pas de bruit pixel par pixel ; aucun bord droit dans la nature.

Usage : python essai_village_riviere.py <dossier Design> <dossier de sortie>
"""
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image

W, H = 200, 125
RNG = np.random.default_rng(7)

# --- Palette 28 (lot 1) ---------------------------------------------------------------------
ENCRE = (42, 26, 20)
LATERITE = (122, 46, 30)
TERRE = (181, 70, 42)
OCRE = (233, 162, 59)
CREME = (243, 230, 200)
RIZ = (143, 181, 72)
FORET = (46, 107, 70)
PROFOND = (20, 58, 44)
EAU = (47, 138, 154)
NUIT = (28, 36, 64)
FADY = (196, 45, 63)
CENDRE = (142, 138, 128)
PEAU1 = (62, 36, 26)
PEAU3 = (139, 90, 60)
BLANC = (244, 240, 230)
GRIS = (207, 200, 186)
CIEL = (157, 184, 198)
PAILLE = (201, 163, 94)
BOIS = (107, 66, 38)
TAXI = (216, 196, 154)
JAUNE = (232, 200, 74)
MAGENTA = (176, 58, 110)
EUCALYPTUS = (122, 154, 134)

# --- Tons ajoutés (à valider) : la palette 28 n'a que quatre verts et deux bleus d'eau ------
NEW_COLORS = {
    "herbe_ombre": (36, 86, 60),     # entre profond et foret
    "herbe": (96, 146, 62),          # le vert du sol, plus calme que riz
    "herbe_soleil": (188, 204, 100), # le haut des touffes au soleil
    "terre_ombre": (160, 122, 80),   # l'ombre sur la terre battue
    "lat_clair": (204, 104, 62),     # la latérite au soleil
    "eau_profonde": (30, 84, 112),   # le milieu de la rivière
    "eau_claire": (100, 182, 186),   # les reflets, le bord peu profond
    "sable_mouille": (150, 116, 76), # le sable au bord de l'eau
}
HERBE_OMBRE = NEW_COLORS["herbe_ombre"]
HERBE = NEW_COLORS["herbe"]
HERBE_SOLEIL = NEW_COLORS["herbe_soleil"]
TERRE_OMBRE = NEW_COLORS["terre_ombre"]
LAT_CLAIR = NEW_COLORS["lat_clair"]
EAU_PROF = NEW_COLORS["eau_profonde"]
EAU_CLAIRE = NEW_COLORS["eau_claire"]
SABLE_MOUILLE = NEW_COLORS["sable_mouille"]

# Rampes, du plus sombre au plus clair. darker() descend d'un cran dans la rampe.
RAMPS = [
    [PROFOND, HERBE_OMBRE, FORET, HERBE, RIZ, HERBE_SOLEIL],
    [SABLE_MOUILLE, TERRE_OMBRE, PAILLE, TAXI, CREME],
    [LATERITE, TERRE, LAT_CLAIR],
    [NUIT, EAU_PROF, EAU, EAU_CLAIRE, CIEL, BLANC],
    [ENCRE, PEAU1, BOIS, PEAU3],
    [CENDRE, GRIS, BLANC],
]
DARKER = {}
LIGHTER = {}
for ramp in RAMPS:
    for i, c in enumerate(ramp):
        DARKER.setdefault(c, ramp[max(i - 1, 0)])
        LIGHTER.setdefault(c, ramp[min(i + 1, len(ramp) - 1)])
DARKER[EUCALYPTUS] = HERBE_OMBRE
DARKER[JAUNE] = OCRE


def darker(c):
    return DARKER.get(c, c)


def lighter(c):
    return LIGHTER.get(c, c)


# --- Bruit doux (valeur, interpolation cosinus) ------------------------------------------------
def value_noise(scale, seed):
    rng = np.random.default_rng(seed)
    gw, gh = W // scale + 3, H // scale + 3
    grid = rng.random((gh, gw))
    ys, xs = np.mgrid[0:H, 0:W] / scale
    x0, y0 = xs.astype(int), ys.astype(int)
    fx, fy = xs - x0, ys - y0
    sx, sy = (1 - np.cos(fx * math.pi)) / 2, (1 - np.cos(fy * math.pi)) / 2
    a, b = grid[y0, x0], grid[y0, x0 + 1]
    c, d = grid[y0 + 1, x0], grid[y0 + 1, x0 + 1]
    return (a * (1 - sx) + b * sx) * (1 - sy) + (c * (1 - sx) + d * sx) * sy


def fbm(scale, seed, octaves=3):
    total, amp, norm = np.zeros((H, W)), 1.0, 0.0
    for o in range(octaves):
        total += value_noise(max(scale >> o, 1), seed + o * 31) * amp
        norm += amp
        amp *= 0.5
    return total / norm


# --- Le plan du terrain --------------------------------------------------------------------------
ys, xs = np.mgrid[0:H, 0:W].astype(float)
edge_noise = fbm(10, 3)

# La rivière serpente du nord au sud.
river_cx = 160 + 9 * np.sin(ys / 22 + 0.6) + 3 * np.sin(ys / 8)
river_hw = 15 + 2 * np.sin(ys / 14) + (edge_noise - 0.5) * 3
river_d = np.abs(xs - river_cx)
WATER = river_d < river_hw
SAND = (river_d < river_hw + 4 + (edge_noise - 0.5) * 4) & ~WATER
FAR_BANK = xs > river_cx  # l'autre rive : la lisière de la forêt

# La cour de terre battue, en haut à gauche, aux bords irréguliers.
yard_shape = (xs / 74) ** 2 + ((ys + 6) / 50) ** 2
YARD = yard_shape < 1 + (edge_noise - 0.5) * 0.35


# Le chemin de latérite, de la cour vers la rivière.
def bezier(p0, p1, p2, p3, n=200):
    t = np.linspace(0, 1, n)[:, None]
    return ((1 - t) ** 3) * p0 + 3 * ((1 - t) ** 2) * t * p1 + 3 * (1 - t) * t * t * p2 + t ** 3 * p3


path_pts = bezier(np.array([40, 30]), np.array([58, 104]), np.array([112, 64]), np.array([146, 96]))
path_d = np.full((H, W), 999.0)
for px, py in path_pts:
    path_d = np.minimum(path_d, np.hypot(xs - px, ys - py))
path_w = 4.2 + (edge_noise - 0.5) * 2.5
PATH = (path_d < path_w) & ~WATER & ~SAND

GRASS = ~WATER & ~SAND & ~YARD & ~PATH

# --- Le sol ----------------------------------------------------------------------------------------
img = np.zeros((H, W, 3), dtype=np.uint8)


def put(x, y, c):
    if 0 <= x < W and 0 <= y < H:
        img[y, x] = c


def get(x, y):
    return tuple(int(v) for v in img[y, x])


patch = fbm(22, 11, octaves=2)
checker = (xs.astype(int) + ys.astype(int)) % 2 == 0

# Herbe : un vert calme, des taches plus sombres et plus claires, bords tramés.
for y in range(H):
    for x in range(W):
        if not GRASS[y, x]:
            continue
        n = patch[y, x]
        forest_side = FAR_BANK[y, x]
        base = FORET if forest_side else HERBE
        if n < 0.38:
            base = darker(base)
        elif n > 0.70 and not forest_side:
            base = lighter(base)
        img[y, x] = base


def clean_isolated(region, passes=2):
    """Pas de pixel isolé : un pixel qui n'a presque aucun voisin de sa couleur prend la couleur
    la plus présente autour de lui. On garde des grappes nettes au lieu d'un bruit."""
    for _ in range(passes):
        src = img.copy()
        for y in range(1, H - 1):
            for x in range(1, W - 1):
                if not region[y, x]:
                    continue
                c = tuple(src[y, x])
                around = [tuple(src[y + dy, x + dx]) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                          if region[y + dy, x + dx]]
                if len(around) >= 2 and sum(1 for a in around if a == c) <= 1:
                    img[y, x] = max(set(around), key=around.count)


clean_isolated(GRASS)

# Terre battue : balayée (des traînées en arc), quelques taches de paille.
for y in range(H):
    for x in range(W):
        if YARD[y, x]:
            n = patch[y, x]
            img[y, x] = PAILLE if n < 0.33 else TAXI
clean_isolated(YARD)
for k in range(12):  # traces de balai : de petits arcs clairs
    cx, cy = RNG.integers(4, 66), RNG.integers(2, 40)
    r = RNG.integers(5, 9)
    a0 = RNG.uniform(0.2, 1.2)
    for i in range(r // 2 + 1):
        a = a0 + i * 0.13
        x, y = int(cx + r * math.cos(a)), int(cy + r * math.sin(a) * 0.5)
        if 0 <= x < W and 0 <= y < H and YARD[y, x]:
            img[y, x] = CREME

# Latérite : des ornières sombres et des cailloux clairs.
for y in range(H):
    for x in range(W):
        if PATH[y, x]:
            n = patch[y, x]
            c = TERRE
            if path_d[y, x] > path_w[y, x] - 1.2:
                c = LATERITE  # le bord du chemin, un peu creusé
            elif path_d[y, x] < 1.4 and n > 0.45:
                c = LAT_CLAIR  # le milieu, usé par les pieds
            img[y, x] = c
for k in range(14):
    i = RNG.integers(0, len(path_pts))
    px, py = path_pts[i] + RNG.normal(0, 1.6, 2)
    x, y = int(px), int(py)
    if 0 <= x < W - 1 and 0 <= y < H - 1 and PATH[y, x] and PATH[y + 1, x + 1]:
        img[y, x] = LAT_CLAIR
        img[y + 1, x + 1] = LATERITE

# Sable de la berge : mouillé près de l'eau.
for y in range(H):
    for x in range(W):
        if SAND[y, x]:
            wet = river_d[y, x] < river_hw[y, x] + 1.3
            img[y, x] = SABLE_MOUILLE if wet else (PAILLE if patch[y, x] < 0.5 else TAXI)

# L'eau : profonde au milieu, claire au bord.
depth_all = 1 - river_d / np.maximum(river_hw, 1)
for y in range(H):
    for x in range(W):
        if WATER[y, x]:
            dpt = depth_all[y, x]
            if dpt > 0.55 or (dpt > 0.45 and checker[y, x]):
                c = EAU_PROF
            elif dpt < 0.12:
                c = EAU_CLAIRE
            else:
                c = EAU
            img[y, x] = c


def ripples(frame):
    """Des reflets qui suivent le courant : de petits tirets clairs, plus nombreux au milieu."""
    out = []
    rng = np.random.default_rng(99)
    for k in range(70):
        y0 = rng.integers(0, H)
        off = rng.uniform(-0.8, 0.8)
        length = int(rng.integers(2, 6))
        y = (y0 + frame * 2) % H
        cx = river_cx[y, 0] + off * river_hw[y, 0]
        col = EAU_CLAIRE if rng.random() < 0.75 else CIEL
        out.append((int(cx), int(y), length, col))
    return out


# Une ligne d'écume, par endroits, là où l'eau touche le sable.
for y in range(H):
    for x in range(1, W - 1):
        if WATER[y, x] and (SAND[y, x - 1] or SAND[y, x + 1]) and patch[y, x] > 0.45:
            img[y, x] = BLANC if (y % 3) else EAU_CLAIRE

# Les bords : l'herbe déborde sur la terre et le chemin ; une ombre fine sous le bord de l'herbe
# (le soleil vient d'en haut à gauche).
ground_only = img.copy()
for y in range(1, H - 1):
    for x in range(1, W - 1):
        if not GRASS[y, x] and not WATER[y, x]:
            if GRASS[y - 1, x] or GRASS[y, x - 1]:
                img[y, x] = darker(tuple(ground_only[y, x]))
for k in range(220):  # touffes qui débordent
    y, x = RNG.integers(1, H - 2), RNG.integers(1, W - 2)
    if (YARD[y, x] or PATH[y, x] or SAND[y, x]) and (GRASS[y - 1, x] or GRASS[y, x - 1] or GRASS[y + 1, x]):
        put(x, y, HERBE if not FAR_BANK[y, x] else FORET)
        if RNG.random() < 0.5:
            put(x, y - 1, RIZ if not FAR_BANK[y, x] else HERBE)

# Touffes d'herbe : trois brins en V, clairs, avec un pied sombre.
TUFTS = [
    [(0, 1), (1, 0), (2, 1)],
    [(0, 0), (1, 1), (2, 0)],
    [(0, 1), (1, 0), (1, 1), (2, 0), (3, 1)],
    [(0, 0), (0, 1), (2, 0), (2, 1)],
]
for k in range(150):
    y, x = int(RNG.integers(2, H - 3)), int(RNG.integers(2, W - 5))
    if not GRASS[y, x]:
        continue
    shape = TUFTS[RNG.integers(0, len(TUFTS))]
    base = get(x, y + 2) if y + 2 < H else get(x, y)
    for dx, dy in shape:
        if GRASS[y + dy, x + dx]:
            put(x + dx, y + dy, lighter(base))
    put(x + 1, y + 2, darker(base))

# Fleurs, en taches : quelques grappes de jaune, de blanc, de magenta.
for color, clusters in ((JAUNE, 4), (BLANC, 3), (MAGENTA, 2)):
    for k in range(clusters):
        while True:
            cx, cy = int(RNG.integers(6, 140)), int(RNG.integers(50, H - 4))
            if GRASS[cy, cx] and not FAR_BANK[cy, cx]:
                break
        for i in range(int(RNG.integers(4, 8))):
            x, y = int(cx + RNG.normal(0, 3)), int(cy + RNG.normal(0, 2))
            if 1 <= x < W - 1 and 1 <= y < H - 1 and GRASS[y, x]:
                put(x, y, color)
                put(x, y + 1, darker(get(x, y + 1)))

# Cailloux : un point clair en haut à gauche, une ombre en bas à droite.
for k in range(18):
    y, x = int(RNG.integers(2, H - 3)), int(RNG.integers(2, W - 3))
    if GRASS[y, x] or YARD[y, x] or SAND[y, x]:
        put(x, y, GRIS)
        put(x + 1, y, CENDRE)
        put(x, y + 1, CENDRE)
        put(x + 1, y + 1, darker(get(x + 1, y + 2)) if y + 2 < H else CENDRE)

ground = img.copy()

# --- Les ombres portées et les objets ---------------------------------------------------------
shadow = np.zeros((H, W), dtype=bool)


def cast_ellipse(cx, cy, rx, ry):
    for y in range(int(cy - ry - 1), int(cy + ry + 2)):
        for x in range(int(cx - rx - 1), int(cx + rx + 2)):
            if 0 <= x < W and 0 <= y < H:
                v = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
                if v < 0.85 or (v < 1.0 and (x + y) % 2 == 0):
                    shadow[y, x] = True


sprites = []  # (pied_y, calque RGBA 200x125)


def new_layer():
    return np.zeros((H, W, 4), dtype=np.uint8)


def lput(layer, x, y, c):
    if 0 <= x < W and 0 <= y < H:
        layer[y, x, :3] = c
        layer[y, x, 3] = 255


def leaf_cluster_canopy(layer, cx, cy, rx, ry, blobs, seed, ramp):
    """Un feuillage fait de boules de feuilles, chacune éclairée en haut à gauche."""
    rng = np.random.default_rng(seed)
    pts = []
    for i in range(blobs):
        a = rng.uniform(0, 2 * math.pi)
        r = math.sqrt(rng.uniform(0, 1))
        pts.append((cx + math.cos(a) * r * (rx - 4), cy + math.sin(a) * r * (ry - 4), rng.uniform(3.6, 5.6)))
    # Les boules du bas à droite d'abord, celles du haut à gauche par-dessus.
    pts.sort(key=lambda p: -(p[0] * 0.4 + p[1]))
    mask = np.zeros((H, W), dtype=bool)
    light = np.array([-0.55, -0.7, 0.45])
    light /= np.linalg.norm(light)
    for bx, by, br in pts:
        # La lumière d'ensemble : plus sombre en bas à droite du feuillage.
        overall = ((bx - cx) / rx) * 0.35 + ((by - cy) / ry) * 0.55
        for y in range(int(by - br - 1), int(by + br + 2)):
            for x in range(int(bx - br - 1), int(bx + br + 2)):
                if not (0 <= x < W and 0 <= y < H):
                    continue
                dx, dy = (x - bx) / br, (y - by) / br
                d2 = dx * dx + dy * dy
                if d2 > 1:
                    continue
                nz = math.sqrt(1 - d2)
                lit = dx * light[0] + dy * light[1] + nz * light[2] - overall
                idx = 1 + int(np.clip((lit + 0.35) * 2.6, 0, len(ramp) - 2))
                if (x + y) % 2 == 0 and abs((lit + 0.35) * 2.6 - round((lit + 0.35) * 2.6)) < 0.12:
                    idx = max(idx - 1, 1)
                lput(layer, x, y, ramp[idx])
                mask[y, x] = True
    # Contour : sombre en bas à droite, adouci en haut à gauche.
    for y in range(H):
        for x in range(W):
            if mask[y, x]:
                continue
            down_right = (y > 0 and mask[y - 1, x]) or (x > 0 and mask[y, x - 1])
            up_left = (y < H - 1 and mask[y + 1, x]) or (x < W - 1 and mask[y, x + 1])
            if down_right:
                lput(layer, x, y, ramp[0])
            elif up_left and (x + y) % 2 == 0:
                lput(layer, x, y, ramp[1])
    return mask


TREE_RAMP = [PROFOND, HERBE_OMBRE, FORET, HERBE, RIZ, HERBE_SOLEIL]


def trunk(layer, x0, y_foot, height, width):
    for y in range(y_foot - height, y_foot + 1):
        for i in range(width):
            c = PEAU3 if i == 0 else (BOIS if i < width - 1 else PEAU1)
            if (y * 3 + i) % 7 == 0:
                c = PEAU1  # écorce
            lput(layer, x0 + i, y, c)
    # Les racines s'évasent au pied.
    lput(layer, x0 - 1, y_foot, BOIS)
    lput(layer, x0 + width, y_foot, PEAU1)
    lput(layer, x0 - 2, y_foot, PEAU1)


# Le manguier de la cour.
mango = new_layer()
trunk(mango, 86, 50, 16, 5)
leaf_cluster_canopy(mango, 89, 22, 26, 20, 26, 5, TREE_RAMP)
cast_ellipse(100, 52, 20, 7)
sprites.append((50, mango))

# Un ravinala près de la berge : un éventail de feuilles en pagaie.
rav = new_layer()
rx0, rfoot = 126, 54
for y in range(rfoot - 24, rfoot + 1):
    lput(rav, rx0, y, CENDRE if y % 3 else GRIS)
    lput(rav, rx0 + 1, y, CENDRE)
    lput(rav, rx0 + 2, y, PEAU1 if y % 4 == 0 else CENDRE)
lput(rav, rx0 - 1, rfoot, CENDRE)
lput(rav, rx0 + 3, rfoot, PEAU1)
for i in range(13):
    a = math.pi * (0.06 + 0.88 * i / 12)  # de droite à gauche, en éventail
    stem_len, leaf_len = 7, 15
    bx, by = rx0 + 1, rfoot - 24
    sx, sy = bx - math.cos(a) * stem_len, by - math.sin(a) * stem_len * 0.9
    # la tige
    for t in np.linspace(0, 1, 8):
        lput(rav, int(round(bx + (sx - bx) * t)), int(round(by + (sy - by) * t)), BOIS)
    # la feuille, une longue pagaie, éclairée à gauche
    tipx, tipy = sx - math.cos(a) * leaf_len, sy - math.sin(a) * leaf_len * 0.9
    nx, ny = -math.sin(a), math.cos(a)
    for t in np.linspace(0, 1, 18):
        w = 2.1 * math.sin(math.pi * min(t * 1.1, 1))
        cxp, cyp = sx + (tipx - sx) * t, sy + (tipy - sy) * t
        for s in np.linspace(-w, w, 5):
            x, y = int(round(cxp + nx * s)), int(round(cyp + ny * s))
            side_light = s * (1 if a < math.pi / 2 else -1)
            c = RIZ if side_light < -0.3 else (HERBE if abs(side_light) <= 0.3 else FORET)
            if i in (0, 12) and t > 0.6:
                c = PAILLE  # les vieilles feuilles du bord, déchirées et sèches
            lput(rav, x, y, c)
        lput(rav, int(round(cxp)), int(round(cyp)), HERBE_SOLEIL if t < 0.8 else HERBE)
cast_ellipse(138, 56, 14, 4)
sprites.append((rfoot, rav))


def bush(cx, cy, rx, ry, seed):
    layer = new_layer()
    leaf_cluster_canopy(layer, cx, cy, rx, ry, 9, seed, TREE_RAMP)
    cast_ellipse(cx + 5, cy + ry - 1, rx * 0.9, 3)
    sprites.append((cy + ry - 2, layer))


bush(22, 74, 10, 8, 21)
bush(190, 66, 9, 8, 22)
bush(194, 108, 10, 9, 23)
bush(70, 118, 11, 8, 24)


def reeds(cx, cy, count, seed):
    rng = np.random.default_rng(seed)
    layer = new_layer()
    for i in range(count):
        x = int(cx + rng.normal(0, 2.5))
        h = int(rng.integers(6, 12))
        base_y = int(cy + rng.normal(0, 1))
        col = [EUCALYPTUS, HERBE, PAILLE][int(rng.integers(0, 3))]
        lean = rng.choice([-1, 0, 1])
        for j in range(h):
            xx = x + (lean if j > h * 0.6 else 0)
            lput(layer, xx, base_y - j, col if j < h - 1 else lighter(col))
        lput(layer, x, base_y, HERBE_OMBRE)
    sprites.append((cy, layer))


reeds(143, 104, 12, 31)
reeds(145, 24, 9, 32)
reeds(178, 80, 9, 33)
reeds(146, 70, 7, 34)
reeds(180, 18, 8, 35)

# Ombres portées : chaque couleur de sol descend d'un cran.
for y in range(H):
    for x in range(W):
        if shadow[y, x]:
            img[y, x] = darker(tuple(ground[y, x]))


# --- Accessoire et personnages des lots 3 et 5 -----------------------------------------------
def paste_native(path, frame_rect, foot_x, foot_y, anchor, scale_down=1):
    im = Image.open(path).convert("RGBA")
    if scale_down != 1:
        im = im.resize((im.width // scale_down, im.height // scale_down), Image.NEAREST)
    if frame_rect:
        im = im.crop(frame_rect)
    layer = new_layer()
    arr = np.array(im)
    ox, oy = foot_x - anchor[0], foot_y - anchor[1]
    for y in range(arr.shape[0]):
        for x in range(arr.shape[1]):
            if arr[y, x, 3] > 0 and 0 <= ox + x < W and 0 <= oy + y < H:
                layer[oy + y, ox + x] = arr[y, x]
    sprites.append((foot_y, layer))


def main(design: Path, out: Path):
    out.mkdir(parents=True, exist_ok=True)
    chars = design / "FADY_lot3_animations" / "characters"
    paste_native(chars / "hero_m_local" / "hero_m_local_idle.png", (0, 0, 32, 32), 108, 84, (16, 29))
    paste_native(chars / "grandma_soa" / "grandma_soa_idle.png", (0, 32, 32, 64), 46, 40, (16, 29))
    paste_native(design / "FADY_lot5_lieux" / "FADY_lot5" / "props" / "prop_mortar.png", None, 30, 30, (7, 13), 2)

    frames = []
    for f in range(4):
        frame = img.copy()
        for x, y, length, col in ripples(f):
            for i in range(length):
                xx = x + i - length // 2
                if 0 <= xx < W and WATER[y, xx] and depth_all[y, xx] > 0.12:
                    frame[y, xx] = col
        rgba = np.dstack([frame, np.full((H, W), 255, dtype=np.uint8)])
        for _, layer in sorted(sprites, key=lambda s: s[0]):
            m = layer[:, :, 3] > 0
            rgba[m] = layer[m]
        frames.append(Image.fromarray(rgba, "RGBA"))

    frames[0].save(out / "essai_village_riviere_natif.png")
    big = [f.resize((W * 2, H * 2), Image.NEAREST) for f in frames]
    big[0].save(out / "essai_village_riviere_x2.png")
    view = [f.resize((W * 5, H * 5), Image.NEAREST) for f in frames]
    view[0].save(out / "essai_village_riviere_x5_apercu.png")
    view[0].convert("RGB").save(out / "essai_village_riviere.gif", save_all=True,
                                append_images=[v.convert("RGB") for v in view[1:]], duration=180, loop=0)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
