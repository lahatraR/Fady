"""Lot 10d (suite) : les autres bâtiments du village, en volume.

Usage : python -B paint_buildings.py <dossier de sortie> [<dossier characters du jeu>]

L'épicerie, la maison en briques, le grenier sur pilotis, la cuisine dehors, le puits et le
tombeau. Même projection que la maison de famille (paint_village.py) : un point (x, profondeur
d, hauteur h) tombe à l'écran en (x, base - d - h) ; le soleil vient d'en haut à gauche, l'ombre
portée part vers la droite. Chaque dessin vient avec son empreinte au sol (buildings.json).
"""
import json
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from paint_village import TOLE_CLAIR, TOLE_OMBRE, Sheet, columns, preview  # noqa: E402
from paint_homes import ground_shadow, line  # noqa: E402
from fady_paint import (  # noqa: E402
    BLANC, BOIS, CENDRE, CIEL, CREME, EAU, EAU_CLAIRE, EAU_PROFONDE, ENCRE, FADY, GRIS, HERBE, HERBE_OMBRE,
    HUMUS, JAUNE, LAT_CLAIR, LAT_OMBRE, LAT_POUSSIERE, LATERITE, LITIERE, MAGENTA, MOUSSE, NUIT, OCRE,
    PAILLE, TERRE, TERRE_OMBRE, TOLE,
)

OUT_DEFAULT = os.path.join(HERE, "..", "houses")


class Frame:
    """Une feuille et sa projection : row(d, h) donne la ligne de l'écran."""

    def __init__(self, w, h):
        self.s = Sheet(w, h)
        self.base = h - 1

    def row(self, d, hh):
        return int(round(self.base - d - hh))


def hip_roof(f, lx, rx, d_front, d_back, eave, rise, rng, rust=3):
    """Un toit de tôle à quatre pans (comme la maison de famille) : le pan de devant, les deux
    croupes, et une mince bande du pan de derrière."""
    s = f.s
    run = (d_back - d_front) / 2.0
    run = min(run, (rx - lx) / 2.0 - 1)
    fy = f.row(d_front, eave)
    ridge_y = f.row(d_front + run - 1, eave + rise)
    by = f.row(d_back, eave)
    fl, fr = (lx, fy), (rx + 1, fy)
    rl, rr = (lx + run, ridge_y), (rx + 1 - run, ridge_y)
    bl, br = (lx, by), (rx + 1, by)
    front = s.poly([fl, fr, rr, rl])
    left = s.poly([fl, rl, bl])
    right = s.poly([fr, br, rr])
    back = s.poly([rl, rr, br, bl])
    s.fill(back, TOLE_OMBRE)
    s.fill(left, TOLE_CLAIR)
    s.fill(right, TOLE_OMBRE)
    s.fill(front, TOLE)
    for x in columns(front):
        k = (x - lx) % 4
        if k == 0:
            s.a[front[:, x], x, :3] = TOLE_CLAIR
        elif k == 3:
            s.a[front[:, x], x, :3] = TOLE_OMBRE
    for x in columns(left):
        if (x - lx) % 4 == 0:
            s.a[left[:, x], x, :3] = CIEL
    for x in columns(right):
        if (x - lx) % 4 == 3:
            s.a[right[:, x], x, :3] = NUIT
    ys = np.nonzero(front.any(axis=1))[0]
    for _ in range(rust):
        x = int(rng.integers(lx + 3, rx - 3))
        y = int(rng.integers(ys.min() + 2, ys.max() - 1)) if ys.size else fy - 2
        for dx, dy in ((0, 0), (0, 1), (1, 1), (0, 2), (0, 3)):
            if 0 <= y + dy < s.h and front[y + dy, x + dx]:
                s.put(x + dx, y + dy, LAT_OMBRE if dy < 2 else LAT_POUSSIERE)
    s.rect(int(rl[0]), ridge_y - 1, int(rr[0]) - 1, ridge_y - 1, CIEL)
    s.rect(int(rl[0]), ridge_y, int(rr[0]) - 1, ridge_y, TOLE_CLAIR)
    line(s, fl, rl, CIEL)
    line(s, (fr[0] - 1, fr[1]), (rr[0] - 1, rr[1]), TOLE)
    s.rect(lx, fy - 1, rx, fy - 1, TOLE_CLAIR)
    s.rect(lx, fy, rx, fy, ENCRE)
    s.rect(lx + 1, fy + 1, rx - 1, fy + 1, BOIS)
    return fy


def shed_roof(f, lx, rx, d_front, d_back, h_front, h_back, rng):
    """Un toit d'une seule pente qui descend vers l'avant (cuisine, auvent) : on voit son dessus."""
    s = f.s
    a, b = (lx, f.row(d_front, h_front)), (rx + 1, f.row(d_front, h_front))
    c, d = (rx + 1, f.row(d_back, h_back)), (lx, f.row(d_back, h_back))
    roof = s.poly([a, b, c, d])
    s.fill(roof, TOLE)
    for x in columns(roof):
        k = (x - lx) % 4
        if k == 0:
            s.a[roof[:, x], x, :3] = TOLE_CLAIR
        elif k == 3:
            s.a[roof[:, x], x, :3] = TOLE_OMBRE
    for _ in range(3):
        x = int(rng.integers(lx + 2, rx - 2))
        y = int(rng.integers(d[1] + 2, a[1] - 2))
        for dy in range(3):
            if roof[y + dy, x]:
                s.put(x, y + dy, LAT_OMBRE)
    s.rect(lx, d[1], rx, d[1], TOLE_OMBRE)
    s.rect(lx, a[1] - 1, rx, a[1] - 1, TOLE_CLAIR)
    s.rect(lx, a[1], rx, a[1], ENCRE)
    s.rect(lx, d[1], lx, a[1], CIEL)
    return a[1]


def window(s, x0, y0, w, h, shutter=EAU, shutter_dark=EAU_PROFONDE, frame=CREME, sill=True):
    """Une fenêtre : un cadre, deux carreaux sombres, un reflet, des volets ouverts."""
    x1, y1 = x0 + w - 1, y0 + h - 1
    s.rect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, frame)
    s.rect(x0, y0, x1, y1, NUIT)
    s.pane(x0, y0, x1, y1)
    s.rect(x0, y0, x1, y0, EAU_PROFONDE)
    s.put(x1 - 1, y0 + 2, EAU_CLAIRE)
    if w > 4:
        s.rect((x0 + x1) // 2, y0, (x0 + x1) // 2, y1, frame)
    for side in (-1, 1):
        sx0 = x0 - 4 if side < 0 else x1 + 2
        s.rect(sx0, y0 - 1, sx0 + 2, y1 + 1, shutter)
        for yy in range(y0, y1 + 1, 2):
            s.rect(sx0, yy, sx0 + 2, yy, shutter_dark)
    if sill:
        s.rect(x0 - 2, y1 + 2, x1 + 2, y1 + 2, frame)


# --- L'épicerie ----------------------------------------------------------------------------------

def grocery():
    """L'épicerie du village : une boutique de planches peintes, un grand guichet sous un auvent
    de tôle, des sachets suspendus, une enseigne peinte."""
    rng = np.random.default_rng(3)
    body, awning, depth = 50, 6, 18
    eave, rise, oh, pad = 25, 9, 2, 11
    w = body + 2 * (oh + pad)
    h = depth + oh + eave + rise + 2
    f = Frame(w, h)
    s, row = f.s, f.row
    x0, x1 = pad + oh, pad + oh + body - 1
    wall_d = awning
    # Le mur : des planches bleu-vert à l'horizontale, le soubassement de ciment.
    top, bottom = row(wall_d, eave), row(wall_d, 2)
    for y in range(top, bottom + 1):
        k = (bottom - y) % 3
        s.rect(x0, y, x1, y, EAU if k else EAU_PROFONDE)
    for _ in range(10):
        y = int(rng.integers(top + 1, bottom))
        if (bottom - y) % 3:
            x = int(rng.integers(x0 + 1, x1 - 8))
            s.rect(x, y, x + int(rng.integers(3, 8)), y, EAU_CLAIRE)
    s.rect(x0, row(wall_d, 1), x1, row(wall_d, 0), GRIS)
    s.rect(x0, row(wall_d, 0), x1, row(wall_d, 0), CENDRE)
    s.rect(x0, top, x0 + 1, bottom, CREME)
    s.rect(x1 - 1, top, x1, bottom, CREME)
    # Le guichet : le comptoir, et derrière, les étagères pleines.
    gx0, gx1 = x0 + 4, x1 - 14
    gy0, gy1 = row(wall_d, 16), row(wall_d, 7)
    s.rect(gx0 - 1, gy0 - 1, gx1 + 1, gy1 + 1, BOIS)
    s.rect(gx0, gy0, gx1, gy1, NUIT)
    goods = (JAUNE, FADY, HERBE, CREME, OCRE, EAU_CLAIRE, MAGENTA)
    for shelf_y in (gy0 + 3, gy0 + 7):
        s.rect(gx0, shelf_y + 1, gx1, shelf_y + 1, LITIERE)
        for x in range(gx0 + 1, gx1, 2):
            c = goods[int(rng.integers(0, len(goods)))]
            s.put(x, shelf_y, c)
            if rng.random() < 0.5:
                s.put(x, shelf_y - 1, c)
    for x in range(gx0 + 2, gx1 - 1, 5):  # les sachets suspendus en guirlandes
        for k in range(int(rng.integers(2, 4))):
            s.put(x, gy0 + k, goods[(x + k) % len(goods)])
    s.rect(gx0 - 1, gy1, gx1 + 1, gy1 + 1, PAILLE)  # le comptoir
    s.rect(gx0 - 1, gy1 + 2, gx1 + 1, gy1 + 2, BOIS)
    # La porte, à droite.
    dx0, dx1 = x1 - 11, x1 - 4
    s.rect(dx0 - 1, row(wall_d, 20), dx1 + 1, row(wall_d, 2), CREME)
    s.rect(dx0, row(wall_d, 19), dx1, row(wall_d, 2), BOIS)
    s.rect(dx0 + 1, row(wall_d, 18), dx1 - 1, row(wall_d, 12), LITIERE)
    s.put(dx0 + 1, row(wall_d, 9), OCRE)
    # Sous le toit, le haut du mur dans l'ombre.
    for y in range(top, top + 2):
        for x in range(x0, x1 + 1):
            c = tuple(int(v) for v in s.a[y, x, :3])
            s.put(x, y, {EAU: EAU_PROFONDE, CREME: GRIS, EAU_CLAIRE: EAU}.get(c, c))
    # Le toit de la boutique.
    hip_roof(f, x0 - oh, x1 + oh, wall_d - oh, depth + oh, eave, rise, rng)
    # Devant le guichet, sur la terre : un sac de riz, une caisse de bouteilles.
    s.rect(x0 + 1, row(2, 6), x0 + 6, row(2, 0), CREME)
    s.rect(x0 + 1, row(2, 6), x0 + 6, row(2, 6), GRIS)
    s.rect(x0 + 2, row(2, 3), x0 + 5, row(2, 3), FADY)
    s.rect(x1 - 20, row(1, 4), x1 - 13, row(1, 0), BOIS)
    for x in range(x1 - 19, x1 - 13, 2):
        s.put(x, row(1, 5), EAU_CLAIRE)
        s.put(x, row(1, 6), EAU)
    # L'auvent de tôle sur ses deux poteaux, haut et court : on voit le guichet dessous. Sur sa
    # planche de rive, l'enseigne peinte (des lettres qu'on devine) ; une lampe pendue dessous.
    for px in (x0, x1 - 1):
        s.rect(px, row(1, 20), px, row(1, 0), PAILLE)
        s.rect(px + 1, row(1, 20), px + 1, row(1, 0), BOIS)
    edge = shed_roof(f, x0 - 2, x1 + 2, 1, wall_d, 22, 25, rng)
    sx0, sx1 = x0 + 3, x1 - 3
    s.rect(sx0, edge + 1, sx1, edge + 4, CREME)
    for x in range(sx0 + 3, sx1 - 2, 3):
        s.rect(x, edge + 2, x + 1, edge + 3, FADY if (x // 3) % 5 else NUIT)
    s.rect(sx0, edge + 5, sx1, edge + 5, EAU_PROFONDE)
    lamp_x = gx0 + 6
    s.rect(lamp_x, edge + 6, lamp_x, edge + 7, ENCRE)
    s.rect(lamp_x - 1, edge + 8, lamp_x + 1, edge + 10, JAUNE)
    s.put(lamp_x, edge + 9, CREME)
    s.outline(ENCRE)
    ground_shadow(s, x1 + oh + 1, row(depth + 2, 0), f.base, pad - 2)
    return s, (body + 4, depth)


# --- La maison en briques ------------------------------------------------------------------------

def brick_wall(s, x0, x1, y0, y1, rng):
    for y in range(y0, y1 + 1):
        k = (y1 - y) % 3
        if k == 2:
            s.rect(x0, y, x1, y, LAT_OMBRE)       # le joint de mortier
            continue
        s.rect(x0, y, x1, y, TERRE)
        offset = 0 if ((y1 - y) // 3) % 2 else 3
        for x in range(x0 + offset, x1 + 1, 6):
            s.put(x, y, LAT_OMBRE)
    for _ in range((x1 - x0) * (y1 - y0) // 40):
        x, y = int(rng.integers(x0, x1)), int(rng.integers(y0, y1))
        if (y1 - y) % 3 != 2:
            s.rect(x, y, min(x + 3, x1), y, LATERITE if rng.random() < 0.6 else LAT_CLAIR)


def brick_house():
    """La maison en briques, à étage : un portique en bas, une varangue à l'étage, de hautes
    portes-fenêtres, un toit de tôle à quatre pans."""
    rng = np.random.default_rng(8)
    body, porch, depth = 61, 6, 30
    storey, eave, rise, oh, pad = 20, 38, 12, 3, 12
    w = body + 2 * (oh + pad)
    h = depth + oh + eave + rise + 2
    f = Frame(w, h)
    s, row = f.s, f.row
    x0, x1 = pad + oh, pad + oh + body - 1
    mid = x0 + body // 2
    wall_d = porch
    # Les deux étages de briques, en retrait derrière les poteaux.
    brick_wall(s, x0, x1, row(wall_d, eave), row(wall_d, 2), rng)
    s.rect(x0, row(wall_d, 1), x1, row(wall_d, 0), GRIS)
    # Le rez-de-chaussée : une porte à deux battants sous une imposte, deux fenêtres.
    dx0, dx1 = mid - 5, mid + 4
    s.rect(dx0 - 1, row(wall_d, 18), dx1 + 1, row(wall_d, 2), CREME)
    s.rect(dx0, row(wall_d, 17), dx1, row(wall_d, 2), BOIS)
    s.rect(dx0, row(wall_d, 17), dx1, row(wall_d, 15), NUIT)
    s.rect(mid - 1, row(wall_d, 14), mid - 1, row(wall_d, 2), ENCRE)
    for x in (dx0 + 2, dx1 - 2):
        s.rect(x, row(wall_d, 13), x, row(wall_d, 4), LITIERE)
    for cx in (x0 + 10, x1 - 12):
        window(s, cx, row(wall_d, 14), 5, 8, shutter=MOUSSE, shutter_dark=HERBE_OMBRE)
    # L'étage : deux hautes portes-fenêtres ouvertes sur la varangue.
    for cx in (x0 + 12, x1 - 15):
        window(s, cx, row(wall_d, storey + 15), 6, 13, shutter=MOUSSE, shutter_dark=HERBE_OMBRE, sill=False)
    # L'ombre de la varangue sur le mur du bas.
    for y in range(row(wall_d, storey), row(wall_d, storey - 3) + 1):
        for x in range(x0, x1 + 1):
            c = tuple(int(v) for v in s.a[y, x, :3])
            s.put(x, y, {TERRE: LATERITE, LAT_CLAIR: TERRE, CREME: GRIS, LATERITE: LAT_OMBRE}.get(c, c))
    # Le plancher de la varangue (vu d'en haut), sa balustrade, ses poteaux.
    for d in range(0, wall_d):
        s.rect(x0, row(d, storey), x1, row(d, storey), TERRE_OMBRE if d % 2 else PAILLE)
    s.rect(x0, row(0, storey), x1, row(0, storey), CREME)
    s.rect(x0, row(0, storey - 1), x1, row(0, storey - 2), BOIS)
    rail_top, rail_mid = row(0, storey + 7), row(0, storey + 3)
    for x in range(x0, x1 + 1):
        s.put(x, rail_top, PAILLE)
        s.put(x, rail_top + 1, BOIS)
        s.put(x, rail_mid, BOIS)
        if (x - x0) % 3 == 1:
            s.rect(x, rail_top + 2, x, row(0, storey) - 1, BOIS)
    for px in (x0, x0 + 20, x1 - 21, x1 - 1):
        s.rect(px, row(0, eave), px, row(0, 0), CREME)
        s.rect(px + 1, row(0, eave), px + 1, row(0, 0), GRIS)
        s.put(px + 2, row(0, 0), CENDRE)
    # Un linge qui sèche sur la balustrade, un pot de fleurs sur le plancher.
    for i, c in enumerate((CREME, EAU, CREME, EAU, CREME)):
        s.rect(x0 + 30 + i * 2, rail_top - 1, x0 + 31 + i * 2, rail_top + 5 - (i % 2), c)
    s.rect(x1 - 6, row(2, storey) - 2, x1 - 3, row(2, storey), LATERITE)
    for dx, dy, c in ((0, -3, MOUSSE), (1, -4, FADY), (2, -3, HERBE), (3, -4, MOUSSE), (1, -5, HERBE)):
        s.put(x1 - 6 + dx, row(2, storey) + dy, c)
    hip_roof(f, x0 - oh, x1 + oh, -oh, depth + oh, eave, rise, rng, rust=5)
    s.outline(ENCRE)
    ground_shadow(s, x1 + oh + 1, row(depth + 2, 0), f.base, pad - 2)
    return s, (body, depth)


# --- Le grenier sur pilotis ----------------------------------------------------------------------

def granary():
    """Le grenier à riz : une petite case de bambou tressé sur quatre pilotis, chacun coiffé d'un
    disque de bois contre les rats, un toit de tôle, une échelle taillée dans un tronc."""
    rng = np.random.default_rng(11)
    body, depth = 20, 12
    stilts, eave, rise, oh, pad = 9, 23, 9, 2, 7
    w = body + 2 * (oh + pad)
    h = depth + oh + eave + rise + 2
    f = Frame(w, h)
    s, row = f.s, f.row
    x0, x1 = pad + oh, pad + oh + body - 1
    # Les pilotis et leurs disques.
    for px in (x0 + 1, x1 - 2):
        s.rect(px, row(1, stilts), px + 1, row(1, 0), BOIS)
        s.put(px, row(1, stilts), LITIERE)
        s.rect(px - 2, row(1, stilts - 3), px + 3, row(1, stilts - 3), PAILLE)
        s.rect(px - 2, row(1, stilts - 4), px + 3, row(1, stilts - 4), LITIERE)
    s.rect(x0, row(1, stilts + 1), x1, row(1, stilts), BOIS)  # le plancher
    # Les murs de bambou tressé.
    top, bottom = row(1, eave), row(1, stilts + 2)
    for y in range(top, bottom + 1):
        for x in range(x0, x1 + 1):
            s.put(x, y, PAILLE if ((x // 2) + (y // 2)) % 2 else OCRE)
    for x in (x0, x1):
        s.rect(x, top, x, bottom, BOIS)
    s.rect(x0, bottom, x1, bottom, LITIERE)
    # La petite porte, et l'échelle-tronc entaillée.
    s.rect(x0 + 7, row(1, stilts + 11), x0 + 12, row(1, stilts + 2), BOIS)
    s.rect(x0 + 8, row(1, stilts + 10), x0 + 11, row(1, stilts + 3), LITIERE)
    for k in range(10):
        x = x0 + 9 + k // 4
        y = row(0, stilts + 1) + k
        s.put(x, y, LITIERE if k % 3 else ENCRE)
        s.put(x + 1, y, BOIS)
    hip_roof(f, x0 - oh, x1 + oh, 1 - oh, depth + oh, eave, rise, rng, rust=1)
    s.outline(ENCRE)
    ground_shadow(s, x1 + oh + 1, row(depth + 2, 0), f.base, pad - 1)
    return s, (body + 4, depth)


# --- La cuisine dehors ---------------------------------------------------------------------------

def outdoor_kitchen():
    """La cuisine dehors : un abri de tôle sur poteaux, un mur de planches noircies par la fumée,
    trois foyers et leurs marmites, le bois à côté."""
    rng = np.random.default_rng(17)
    body, depth = 48, 12
    back_h, front_h, pad = 22, 16, 9
    w = body + 2 * (2 + pad)
    h = depth + back_h + 4
    f = Frame(w, h)
    s, row = f.s, f.row
    x0, x1 = pad + 2, pad + 2 + body - 1
    # Le mur du fond : des planches noircies, de la suie en haut.
    top, bottom = row(depth, back_h), row(depth, 0)
    x = x0
    k = 0
    while x <= x1:
        pw = int(rng.integers(3, 6))
        s.rect(x, top, min(x + pw - 1, x1), bottom, (HUMUS, BOIS, HUMUS, LITIERE)[k % 4])
        s.rect(x, top, x, bottom, ENCRE)
        x += pw
        k += 1
    for y in range(top, top + 7):
        for xx in range(x0, x1 + 1):
            if (xx + y) % 2 == 0 or y < top + 4:
                c = tuple(int(v) for v in s.a[y, xx, :3])
                s.put(xx, y, {BOIS: HUMUS, LITIERE: BOIS, HUMUS: ENCRE}.get(c, c))
    # La terre battue sous l'abri, plus sombre.
    for d in range(0, depth):
        s.rect(x0, row(d, 0), x1, row(d, 0), TERRE_OMBRE if d % 3 else LITIERE)
    # Les trois foyers : pierres, braises, marmites noires, couvercles.
    for cx in (x0 + 9, x0 + 23, x0 + 37):
        base_y = row(4, 0)
        for dx in (-6, 4):
            s.rect(cx + dx, base_y - 2, cx + dx + 2, base_y, GRIS)
            s.put(cx + dx, base_y - 2, CREME)
        for dx, c in ((-3, FADY), (-1, OCRE), (1, JAUNE), (3, FADY), (0, OCRE), (2, FADY)):
            s.put(cx + dx, base_y - (dx % 2), c)
        s.rect(cx - 5, base_y - 9, cx + 4, base_y - 3, ENCRE)
        s.rect(cx - 4, base_y - 10, cx + 3, base_y - 2, NUIT)
        s.rect(cx - 4, base_y - 9, cx - 3, base_y - 5, TOLE)
        s.rect(cx - 3, base_y - 11, cx + 2, base_y - 11, TOLE)
        s.rect(cx - 1, base_y - 12, cx, base_y - 12, GRIS)
    # Le bois, empilé à gauche ; une jarre d'eau à droite.
    for y in range(row(9, 0) - 6, row(9, 0), 2):
        for xx in range(x0 + 1, x0 + 7, 2):
            s.put(xx, y, PAILLE)
            s.put(xx + 1, y, LITIERE)
    s.rect(x1 - 5, row(8, 7), x1 - 1, row(8, 0), LATERITE)
    s.rect(x1 - 5, row(8, 7), x1 - 5, row(8, 1), TERRE)
    # Les poteaux, et le toit d'une pente qui descend vers l'avant.
    for px in (x0, x1 - 1):
        s.rect(px, row(0, front_h), px, row(0, 0), PAILLE)
        s.rect(px + 1, row(0, front_h), px + 1, row(0, 0), BOIS)
    shed_roof(f, x0 - 2, x1 + 2, -1, depth + 1, front_h, back_h, rng)
    s.outline(ENCRE)
    ground_shadow(s, x1 + 3, row(depth + 2, 0), f.base, pad - 2)
    return s, (body, depth)


# --- Le puits ------------------------------------------------------------------------------------

def well():
    """Le puits : une margelle ronde de pierres, l'eau sombre dedans, un portique de bois avec
    sa poulie, le seau posé sur le bord."""
    w, h = 26, 30
    s = Sheet(w, h)
    base = h - 1
    cx = 12.5
    ys, xs = np.mgrid[0:h, 0:w]
    # Le cylindre de pierres (sa face avant), puis le dessus de la margelle (une ellipse).
    rim_h = 5
    top_cy = base - rim_h - 4
    outer = ((xs + 0.5 - cx) / 10.5) ** 2 + ((ys + 0.5 - top_cy) / 4.5) ** 2 < 1.0
    body = np.zeros((h, w), bool)
    for y in range(top_cy, base + 1):
        body[y] = outer[min(y, top_cy + 4)] if y > top_cy else outer[top_cy]
    body &= (np.abs(xs + 0.5 - cx) < 10.5)
    s.fill(body, GRIS)
    for y in range(top_cy, base + 1):
        for x in range(w):
            if body[y, x] and ((y - top_cy) % 3 == 2 or (x + (y // 3) * 3) % 6 == 0):
                s.put(x, y, CENDRE)
    s.fill(body & (xs > cx + 5), CENDRE)
    s.fill(outer, CREME)
    s.fill(outer & ~(np.roll(outer, -1, axis=0)), GRIS)
    inner = ((xs + 0.5 - cx) / 8.0) ** 2 + ((ys + 0.5 - top_cy) / 3.0) ** 2 < 1.0
    s.fill(inner, NUIT)
    s.fill(inner & (ys == top_cy + 1) & (xs < cx), EAU_PROFONDE)
    s.put(int(cx) + 2, top_cy + 1, EAU_CLAIRE)
    # Le portique : deux montants, la traverse, la poulie, la corde.
    for px in (2, w - 4):
        s.rect(px, 2, px + 1, top_cy + 1, BOIS)
        s.rect(px, 2, px, top_cy + 1, LITIERE)
    s.rect(1, 2, w - 2, 3, BOIS)
    s.rect(1, 2, w - 2, 2, LITIERE)
    s.rect(int(cx) - 1, 4, int(cx) + 1, 6, GRIS)
    s.put(int(cx), 5, ENCRE)
    s.rect(int(cx), 7, int(cx), top_cy, PAILLE)
    # Le seau de métal sur la margelle.
    s.rect(w - 9, top_cy - 4, w - 6, top_cy, TOLE)
    s.rect(w - 9, top_cy - 4, w - 6, top_cy - 4, CIEL)
    s.rect(w - 8, top_cy - 6, w - 7, top_cy - 6, GRIS)
    s.outline(ENCRE)
    return s, (20, 8)


# --- Le tombeau ----------------------------------------------------------------------------------

def tomb():
    """Le tombeau de la famille (fasana) : un socle de pierres taillées à deux degrés, la dalle
    blanchie dessus, la pierre de l'entrée, une pierre levée à côté, une petite offrande au pied.
    (À faire relire.)"""
    rng = np.random.default_rng(23)
    body, depth = 54, 16
    pad = 6
    w = body + 2 * pad + 4
    h = 46
    f = Frame(w, h)
    s, row = f.s, f.row
    x0, x1 = pad + 2, pad + 2 + body - 1
    # Le premier degré : la face avant (pierres taillées) et le dessus.
    lower_h, upper_h, inset = 6, 5, 4

    def stones(xa, xb, ya, yb, lit=GRIS, shade=CENDRE):
        s.rect(xa, ya, xb, yb, lit)
        for y in range(ya, yb + 1):
            if (yb - y) % 3 == 2:
                s.rect(xa, y, xb, y, shade)
            else:
                off = 0 if ((yb - y) // 3) % 2 else 4
                for x in range(xa + off, xb + 1, 8):
                    s.put(x, y, shade)
    stones(x0, x1, row(0, lower_h), row(0, 0))
    for d in range(0, depth):
        s.rect(x0, row(d, lower_h), x1, row(d, lower_h), CREME if d % 3 else GRIS)
    # Le second degré, en retrait.
    ux0, ux1 = x0 + inset, x1 - inset
    stones(ux0, ux1, row(inset, lower_h + upper_h), row(inset, lower_h), lit=CREME, shade=GRIS)
    for d in range(inset, depth - inset + 2):
        s.rect(ux0, row(d, lower_h + upper_h), ux1, row(d, lower_h + upper_h), CREME)
    s.rect(ux0, row(inset, lower_h + upper_h), ux1, row(inset, lower_h + upper_h), BLANC)
    # La pierre de l'entrée, au milieu de la face, et sa petite marche.
    ex = (x0 + x1) // 2
    s.rect(ex - 4, row(0, lower_h - 1), ex + 3, row(0, 0), CENDRE)
    s.rect(ex - 3, row(0, lower_h - 2), ex + 2, row(0, 1), TOLE)
    s.rect(ex - 5, row(-1, 0), ex + 4, row(-1, 0), GRIS)
    # La pierre levée (vatolahy) à droite, sur le dessus, un peu de lichen.
    vx = ux1 - 6
    vy = row(depth - inset - 2, lower_h + upper_h)
    s.rect(vx, vy - 18, vx + 3, vy, GRIS)
    s.rect(vx, vy - 19, vx + 2, vy - 19, GRIS)
    s.rect(vx + 3, vy - 18, vx + 3, vy, CENDRE)
    s.rect(vx, vy - 18, vx, vy - 2, CREME)
    for dy in (4, 5, 9, 13):
        s.put(vx + 1 + dy % 2, vy - dy, MOUSSE)
    # L'usure : des taches de lichen et de pluie sur les pierres.
    for _ in range(14):
        x = int(rng.integers(x0 + 1, x1 - 1))
        y = int(rng.integers(row(0, lower_h), row(0, 0)))
        s.put(x, y, MOUSSE if rng.random() < 0.5 else CENDRE)
    # Au pied, une offrande : une petite bouteille, une tasse.
    s.rect(ex + 7, row(-2, 5), ex + 8, row(-2, 0), EAU)
    s.put(ex + 7, row(-2, 6), EAU_CLAIRE)
    s.rect(ex + 10, row(-2, 2), ex + 12, row(-2, 0), CREME)
    s.outline(ENCRE)
    # Le tertre d'herbe sous le tombeau : il déborde un peu tout autour, plus sombre devant.
    ys, xs = np.mgrid[0:h, 0:w]
    mound = ((xs - (x0 + x1) / 2) / (body / 2 + 4)) ** 2 + ((ys - row(depth / 2, 0)) / (depth / 2 + 3)) ** 2 < 1.0
    s.under(mound, HERBE, 255)
    s.fill(mound & checker_mask(h, w) & (ys > row(0, 0)) & (s.a[:, :, :3] == np.array(HERBE)).all(axis=2), HERBE_OMBRE)
    return s, (body + 2, depth)


def checker_mask(h, w):
    ys, xs = np.mgrid[0:h, 0:w]
    return (xs + ys) % 2 == 0


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else OUT_DEFAULT
    characters = sys.argv[2] if len(sys.argv) > 2 else None
    os.makedirs(out, exist_ok=True)
    data = {}
    for name, painter in (("prop_grocery", grocery), ("prop_brick_house", brick_house), ("prop_granary", granary),
                          ("prop_outdoor_kitchen", outdoor_kitchen), ("prop_well", well),
                          ("prop_tomb_on_hill", tomb)):
        sheet, footprint = painter()
        sheet.save(os.path.join(out, name + ".png"))
        data[name] = {"footprint": list(footprint), "size": [sheet.w, sheet.h]}
        preview(sheet, os.path.join(out, "_apercu_" + name[5:] + ".png"), characters)
    with open(os.path.join(out, "buildings.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print("ok", data)


if __name__ == "__main__":
    main()
