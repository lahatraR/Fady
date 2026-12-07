"""Lot 10d (suite) : la case de l'ombiasy et la maison de l'ancien, vues du dehors.

Usage : python -B paint_homes.py <dossier de sortie> [<dossier characters du jeu>]

Même projection que la maison de famille (paint_village.py) : un point (x, profondeur d,
hauteur h) tombe à l'écran en (x, base - d - h) ; le soleil vient d'en haut à gauche.

- La case de l'ombiasy vit à l'écart, à l'orée de la forêt : de vieilles planches debout, un
  toit de tôle à deux pans, rapiécé, des pierres posées dessus contre le vent, un appentis où
  sèche le bois. Au-dessus de la porte, des cornes de zébu ; au bord du toit, des herbes qui
  sèchent. Par la porte entrouverte, la lueur du feu.
- La maison de l'ancien est au village : posée sur de courts pilotis, le pignon tourné vers la
  cour, une varangue sous le pignon, des murs passés à la chaux, des volets verts.

Chaque dessin vient avec son empreinte au sol et la place de sa porte (homes.json) : le jeu y
pose le seuil qu'on franchit pour entrer.
"""
import json
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from paint_village import SOUFFLE, TOLE_CLAIR, TOLE_OMBRE, Sheet, columns, preview  # noqa: E402
from fady_paint import (  # noqa: E402  (paint_village a mis la palette du lot 10 sur le chemin)
    BOIS, CENDRE, CIEL, CREME, EAU_CLAIRE, EAU_PROFONDE, ENCRE, FADY, GRIS, HERBE, HERBE_OMBRE,
    HUMUS, LAT_OMBRE, LAT_POUSSIERE, LATERITE, LITIERE, MAGENTA, MOUSSE, NUIT, OCRE, PAILLE, TERRE,
    TERRE_OMBRE, TOLE,
)

OUT_DEFAULT = os.path.join(HERE, "..", "houses")


def line(s, a, b, color, mask=None):
    """Un trait d'un pixel de a à b (seulement dans le masque s'il est donné)."""
    n = int(max(abs(b[0] - a[0]), abs(b[1] - a[1]))) + 1
    for t in np.linspace(0.0, 1.0, n):
        x = int(round(a[0] + (b[0] - a[0]) * t))
        y = int(round(a[1] + (b[1] - a[1]) * t))
        if mask is None or (0 <= y < s.h and 0 <= x < s.w and mask[y, x]):
            s.put(x, y, color)


def ground_shadow(s, right, top, bottom, reach):
    """L'ombre portée au sol vers la droite, le bord tramé (comme la maison de famille)."""
    shadow = s.poly([(right - 2, top), (right + reach - 4, top), (right + reach, top + 6),
                     (right + reach, bottom + 1), (right - 2, bottom + 1)])
    s.under(shadow, NUIT, SOUFFLE)
    ys, xs = np.mgrid[0:s.h, 0:s.w]
    border = shadow & ~(np.roll(shadow, -2, axis=1) & np.roll(shadow, 2, axis=0))
    s.a[border & ((xs + ys) % 2 == 1) & (s.a[:, :, 3] == SOUFFLE)] = 0


def stone(s, x, y, w=4):
    """Une pierre posée sur la tôle : claire dessus, sombre dessous, cernée."""
    s.rect(x, y, x + w - 1, y + 2, CENDRE)
    s.rect(x + 1, y, x + w - 2, y, GRIS)
    s.rect(x, y + 2, x + w - 1, y + 2, TOLE)
    for xx in range(x - 1, x + w + 1):
        s.put(xx, y + 3, ENCRE)
    s.put(x - 1, y + 1, ENCRE)
    s.put(x + w, y + 1, ENCRE)
    for xx in range(x, x + w):
        s.put(xx, y - 1, ENCRE)


def herbs(s, x, y, rng):
    """Un bouquet d'herbes qui sèche, pendu par une ficelle."""
    s.put(x + 1, y, PAILLE)
    colors = (MOUSSE, HERBE, LITIERE, HERBE_OMBRE, PAILLE)
    for dy in range(1, 6):
        for dx in range(0, 3):
            if dy == 1 and dx != 1:
                continue
            if dy == 5 and dx == 1:
                continue
            s.put(x + dx, y + dy, colors[int(rng.integers(0, len(colors)))])
    s.put(x + 1, y + 1, BOIS)


# --- La case de l'ombiasy ------------------------------------------------------------------------

def ombiasy_house():
    """La case de l'ombiasy. Renvoie (dessin, empreinte au sol, porte) en pixels natifs ; la porte
    est le décalage de son milieu par rapport au milieu du bas de l'image."""
    body = 52           # le corps de la case
    depth = 16          # sa profondeur au sol
    plinth = 2          # un petit soubassement de terre et de pierres
    eave = 29           # la hauteur du bas du toit (la porte est à la taille d'un homme)
    rise = 9            # le faîtage, au-dessus du bas du toit
    oh = 2              # le toit déborde
    shed_w, shed_d = 15, 12      # l'appentis du bois, à droite
    shed_hi, shed_lo = 20, 14
    pad = 12
    plan_w = body + shed_w
    w = plan_w + 2 * (oh + pad)
    h = depth + oh + eave + 4
    s = Sheet(w, h)
    base = h - 1
    x0 = pad + oh
    x1 = x0 + body - 1
    sx1 = x0 + plan_w - 1
    rng = np.random.default_rng(31)

    def row(d, hh):
        return base - d - hh

    lx, rx = x0 - oh, x1 + oh
    ridge_y = row(depth // 2, eave + rise)
    eave_y = row(-oh, eave)

    # Le pan de derrière : une mince bande au-dessus du faîtage.
    s.rect(lx, row(depth + oh, eave), rx, ridge_y, TOLE_OMBRE)

    # Le mur : de vieilles planches debout, de largeurs inégales, quelques-unes rongées en bas.
    wall_top = row(0, eave)
    wall_bottom = row(0, plinth)
    x = x0
    k = 0
    while x <= x1:
        pw = int(rng.integers(3, 6))
        color = (BOIS, LITIERE, HUMUS, BOIS, LITIERE)[k % 5]
        s.rect(x, wall_top, min(x + pw - 1, x1), wall_bottom, color)
        s.rect(x, wall_top, x, wall_bottom, ENCRE if k % 2 else HUMUS)  # le joint
        if pw > 3:
            s.rect(x + 1, wall_top, x + 1, wall_bottom, LITIERE if color != LITIERE else PAILLE)
        if rng.random() < 0.35:  # le bas de la planche, rongé
            s.rect(x + 1, wall_bottom - int(rng.integers(1, 3)), min(x + pw - 1, x1), wall_bottom, HUMUS)
        x += pw
        k += 1
    # Le soubassement : de la terre battue et quelques pierres.
    s.rect(x0, row(0, plinth - 1), sx1, base, HUMUS)
    for xx in range(x0 + 1, sx1, 5):
        s.put(xx + int(rng.integers(0, 3)), base - int(rng.integers(0, 2)), CENDRE)
    s.rect(x0, base, sx1, base, ENCRE)

    # La porte entrouverte : des planches, un linteau, et la lueur du feu dans l'entrebâillement.
    door_x0, door_x1 = x0 + 9, x0 + 18
    door_top = row(0, plinth + 22)
    s.rect(door_x0 - 2, door_top - 2, door_x1 + 2, door_top - 1, BOIS)          # le linteau
    s.rect(door_x0 - 2, door_top - 2, door_x1 + 2, door_top - 2, LITIERE)
    s.rect(door_x0, door_top, door_x1, wall_bottom, NUIT)
    s.rect(door_x0, door_top, door_x1 - 3, wall_bottom, BOIS)                   # le battant
    for xx in (door_x0 + 2, door_x0 + 5):
        s.rect(xx, door_top + 1, xx, wall_bottom, LITIERE)
    s.rect(door_x0, door_top + 5, door_x1 - 3, door_top + 5, HUMUS)             # les traverses
    s.rect(door_x0, wall_bottom - 5, door_x1 - 3, wall_bottom - 5, HUMUS)
    s.rect(door_x1 - 2, door_top, door_x1, wall_bottom, ENCRE)                  # l'entrebâillement
    s.put(door_x1 - 1, wall_bottom - 1, OCRE)
    s.put(door_x1 - 1, wall_bottom - 2, LAT_OMBRE)
    s.put(door_x1 - 2, wall_bottom - 1, LAT_OMBRE)
    s.put(door_x1 - 1, wall_bottom - 3, FADY)
    s.rect(door_x0 - 1, base - 1, door_x1 + 1, base, GRIS)                       # la pierre du seuil
    s.rect(door_x0 - 1, base - 1, door_x1 + 1, base - 1, CREME)

    # Les cornes de zébu au-dessus de la porte, un tissu rouge noué entre elles.
    hx = (door_x0 + door_x1) // 2
    hy = door_top - 5
    for side in (-1, 1):
        for i, (dx, dy) in enumerate(((1, 0), (2, 0), (3, 0), (4, -1), (5, -1), (6, -2), (7, -3), (7, -4))):
            s.put(hx + side * dx, hy + dy, CREME if i < 6 else GRIS)
            if i < 5:
                s.put(hx + side * dx, hy + dy + 1, GRIS)
        s.put(hx + side * 7, hy - 5, ENCRE)
    s.rect(hx - 1, hy - 1, hx + 1, hy + 2, FADY)
    s.put(hx, hy + 3, FADY)
    s.put(hx, hy, MAGENTA)

    # La petite fenêtre : un volet relevé, tenu par un bâton ; dedans, le noir et une lueur.
    wx0, wx1 = x0 + 31, x0 + 39
    wy0, wy1 = row(0, plinth + 19), row(0, plinth + 12)
    s.rect(wx0 - 1, wy0 - 1, wx1 + 1, wy1 + 1, BOIS)
    s.rect(wx0, wy0, wx1, wy1, NUIT)
    s.pane(wx0, wy0, wx1, wy1)
    s.put(wx0 + 2, wy1, LAT_OMBRE)
    s.rect(wx0 - 1, wy0 - 4, wx1 + 1, wy0 - 2, LITIERE)                         # le volet relevé
    s.rect(wx0 - 1, wy0 - 4, wx1 + 1, wy0 - 4, PAILLE)
    line(s, (wx1, wy0 - 2), (wx1 - 3, wy1 + 1), PAILLE)                         # le bâton

    # L'appentis du bois : ouvert devant, les bûches empilées, l'ombre dedans.
    s.rect(x1 + 1, row(0, shed_hi), sx1, base - 1, ENCRE)
    s.rect(x1 + 1, row(0, shed_lo), sx1, row(0, 10), HUMUS)
    for ly in range(row(0, 9), base - 1, 3):
        shift = 1 if (ly // 3) % 2 else 0
        for lxx in range(x1 + 2 + shift, sx1 - 2, 3):
            s.put(lxx, ly, LITIERE)
            s.put(lxx + 1, ly, PAILLE if (lxx + ly) % 4 else OCRE)
            s.put(lxx, ly + 1, BOIS)
            s.put(lxx + 1, ly + 1, LITIERE)
    s.rect(sx1, row(0, shed_lo), sx1, base - 1, BOIS)                          # le poteau
    s.rect(sx1 - 1, row(0, shed_lo), sx1 - 1, base - 1, LITIERE)

    # Le toit de l'appentis : il descend vers la droite.
    a = (x1 - 1, row(-oh, shed_hi))
    b = (sx1 + oh + 1, row(-oh, shed_lo))
    c = (sx1 + oh + 1, row(shed_d, shed_lo))
    d_ = (x1 - 1, row(shed_d, shed_hi))
    shed = s.poly([a, b, c, d_])
    s.fill(shed, TOLE)
    for dd in range(-oh, shed_d + 1):
        k = (dd + oh) % 3
        if k == 1:
            continue
        line(s, (x1 - 1, row(dd, shed_hi)), (sx1 + oh, row(dd, shed_lo)),
             TOLE_CLAIR if k == 0 else TOLE_OMBRE, shed)
    for xx in columns(shed):
        if rng.random() < 0.3:
            ys = np.nonzero(shed[:, xx])[0]
            yy = int(ys.max()) - int(rng.integers(1, 4))
            s.put(int(xx), yy, LAT_OMBRE)
    line(s, (a[0], a[1] - 1), (b[0], b[1] - 1), TOLE_CLAIR)
    line(s, a, b, ENCRE)

    # Le toit de la case : un pan de tôle, des nervures debout, un faîtage. Le bord affaissé au
    # milieu (la case est vieille).
    sag = lambda xx: 1 if lx + (rx - lx) // 3 <= xx <= rx - (rx - lx) // 3 else 0  # noqa: E731
    front = np.zeros((h, w), bool)
    for xx in range(lx, rx + 1):
        front[ridge_y:eave_y + sag(xx) + 1, xx] = True
    s.fill(front, TOLE)
    for xx in range(lx, rx + 1):
        k = (xx - lx) % 4
        if k == 0:
            s.a[front[:, xx], xx, :3] = TOLE_CLAIR
        elif k == 3:
            s.a[front[:, xx], xx, :3] = TOLE_OMBRE
    # Une feuille plus neuve, posée sur l'ancienne (un rapiéçage).
    patch = front.copy()
    patch[:, :lx + 21] = False
    patch[:, lx + 33:] = False
    patch[ridge_y + 9:, :] = False
    for xx in columns(patch):
        k = (xx - lx) % 4
        s.a[patch[:, xx], xx, :3] = CIEL if k == 0 else (TOLE if k == 3 else TOLE_CLAIR)
    for xx in range(lx + 21, lx + 33):
        s.put(xx, ridge_y + 9, TOLE_OMBRE)
    s.put(lx + 20, ridge_y + 4, TOLE_OMBRE)
    # La rouille : des coulures sous les rangées de clous, plus fortes près du bord.
    for nail_y in (ridge_y + 3, ridge_y + 10):
        for xx in range(lx + 2, rx - 1, 6):
            if patch[nail_y, xx]:
                continue
            s.put(xx, nail_y, ENCRE)
            run = int(rng.integers(1, 5))
            for dy in range(1, run + 1):
                if front[nail_y + dy, xx]:
                    s.put(xx, nail_y + dy, LAT_OMBRE if dy < run else LAT_POUSSIERE)
    for cx, cy in ((lx + 6, eave_y - 4), (rx - 9, eave_y - 3), (lx + 40, eave_y - 5)):
        for dx, dy in ((0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (1, 2), (2, -1)):
            if front[cy + dy, cx + dx]:
                s.put(cx + dx, cy + dy, LAT_OMBRE if (dx + dy) % 2 else LATERITE)
    # Le faîtage, le bord gauche qui prend la lumière, le bord du bas.
    s.rect(lx, ridge_y - 1, rx, ridge_y - 1, CIEL)
    s.rect(lx, ridge_y, rx, ridge_y, TOLE_CLAIR)
    s.rect(lx, ridge_y, lx, eave_y, CIEL)
    for xx in range(lx, rx + 1):
        s.put(xx, eave_y + sag(xx) - 1, TOLE_CLAIR)
        s.put(xx, eave_y + sag(xx), ENCRE)
    # Les pierres contre le vent : sur le toit, et une sur l'appentis.
    for px, py in ((lx + 5, ridge_y + 2), (lx + 24, ridge_y + 1), (rx - 12, ridge_y + 3), (lx + 14, eave_y - 6)):
        stone(s, px, py, 4 if px % 2 else 5)
    stone(s, x1 + 6, row(shed_d // 2, shed_hi) + 2, 4)

    # Les herbes qui sèchent sous le bord du toit.
    for hxx in (x0 + 2, x0 + 22, x0 + 26, x0 + 41):
        herbs(s, hxx, eave_y + 1 + sag(hxx), rng)

    s.outline(ENCRE)

    # Une jarre de terre près de la porte, sur son ombre.
    jx, jy = x0 + 2, base
    s.rect(jx, jy - 5, jx + 4, jy - 1, LATERITE)
    s.rect(jx + 1, jy - 6, jx + 3, jy - 6, LATERITE)
    s.rect(jx, jy - 5, jx, jy - 2, TERRE)
    s.rect(jx + 4, jy - 5, jx + 4, jy - 1, LAT_OMBRE)
    s.rect(jx + 1, jy - 7, jx + 3, jy - 7, ENCRE)
    s.put(jx + 1, jy - 4, OCRE)

    ground_shadow(s, sx1 + oh + 1, row(depth + 2, 0), base, pad - 2)
    # Le jeu pose le dessin par le pixel du milieu de son bord du bas (PixelArt.feet_of).
    door = (door_x0 + door_x1 + 1) / 2.0 - w // 2
    return s, (plan_w, depth), door


# --- La maison de l'ancien -----------------------------------------------------------------------

def elder_house():
    """La maison de l'ancien : pignon sur la cour, pilotis, varangue sous le pignon. Renvoie
    (dessin, empreinte au sol, porte) en pixels natifs."""
    body = 62           # la largeur de la maison
    oh = 3              # le toit déborde sur les côtés
    steps = 4           # les marches, devant (profondeur)
    porch = 6           # la varangue, entre le pignon et le mur
    depth = 22          # la maison, du pignon au mur du fond
    stilts = 6          # la hauteur du plancher (les pilotis)
    eave = 30           # le bas du toit
    rise = 19           # le faîtage au-dessus du bas du toit
    pad = 13
    w = body + 2 * (oh + pad)
    front_d = steps                 # le pignon, au bord de la varangue
    wall_d = steps + porch          # le mur de la porte, en retrait
    back_d = steps + depth
    roof_front, roof_back = front_d - 2, back_d + 2
    h = roof_back + eave + rise + 3
    s = Sheet(w, h)
    base = h - 1
    x0 = pad + oh
    x1 = x0 + body - 1
    mid = x0 + body // 2
    lx, rx = x0 - oh, x1 + oh

    def row(d, hh):
        return base - d - hh

    # Sous la maison, entre les pilotis : l'ombre, le bois rangé.
    s.rect(x0, row(front_d, stilts - 1), x1, row(front_d, 0), ENCRE)
    s.rect(x0, row(front_d, 1), x1, row(front_d, 0), HUMUS)
    for lxx in range(x0 + 4, x0 + 16, 3):
        s.put(lxx, row(front_d, 2), PAILLE)
        s.put(lxx + 1, row(front_d, 2), LITIERE)
    for px in (x0, x0 + 20, x1 - 20, x1 - 1):
        s.rect(px, row(front_d, stilts - 1), px + 1, row(front_d, 0), BOIS)
        s.put(px, row(front_d, stilts - 1), PAILLE)

    # Le plancher de la varangue, vu d'en haut, et son bord qui prend la lumière.
    for d in range(front_d, wall_d):
        s.rect(x0, row(d, stilts), x1, row(d, stilts), TERRE_OMBRE if d % 2 else PAILLE)
    s.rect(x0, row(front_d, stilts), x1, row(front_d, stilts), CREME)
    s.rect(x0, row(front_d, stilts - 1), x1, row(front_d, stilts - 1), BOIS)

    # Le mur de la porte, passé à la chaux, dans l'ombre de la varangue.
    wall_top, wall_bottom = row(wall_d, eave), row(wall_d, stilts + 1)
    for y in range(wall_top, wall_bottom + 1):
        k = (wall_bottom - y) % 3
        s.rect(x0, y, x1, y, GRIS if k == 0 else CREME)
    shade_rows = 6
    for y in range(wall_top, wall_bottom + 1):
        if y < wall_bottom - 12:
            for xx in range(x0, x1 + 1):
                c = tuple(int(v) for v in s.a[y, xx, :3])
                s.put(xx, y, {CREME: GRIS, GRIS: CENDRE}.get(c, c))
    del shade_rows
    # La porte ouverte : le noir de la pièce, un battant replié, la lueur de la lampe.
    dx0, dx1 = mid - 5, mid + 4
    door_top = row(wall_d, stilts + 17)
    s.rect(dx0 - 1, door_top - 1, dx1 + 1, wall_bottom, BOIS)
    s.rect(dx0, door_top, dx1, wall_bottom, NUIT)
    s.rect(dx0, door_top, dx0 + 2, wall_bottom, LITIERE)
    s.rect(dx0 + 1, door_top + 1, dx0 + 1, wall_bottom, BOIS)
    s.put(dx1 - 2, wall_bottom, OCRE)
    s.put(dx1 - 3, wall_bottom, LAT_OMBRE)
    s.put(dx1 - 1, wall_bottom, LAT_OMBRE)
    # Deux fenêtres aux volets verts.
    for cx in (mid - 18, mid + 18):
        wx0, wx1 = cx - 3, cx + 3
        wy0, wy1 = row(wall_d, stilts + 15), row(wall_d, stilts + 7)
        s.rect(wx0 - 1, wy0 - 1, wx1 + 1, wy1 + 1, BOIS)
        s.rect(wx0, wy0, wx1, wy1, NUIT)
        s.pane(wx0, wy0, wx1, wy1)
        s.rect(wx0, wy0, wx1, wy0, EAU_PROFONDE)
        s.put(wx1 - 1, wy0 + 2, EAU_CLAIRE)
        s.rect(cx, wy0, cx, wy1, BOIS)
        for side in (-1, 1):
            sx0 = wx0 - 4 if side < 0 else wx1 + 2
            s.rect(sx0, wy0 - 1, sx0 + 2, wy1 + 1, MOUSSE)
            for yy in range(wy0, wy1 + 1, 2):
                s.rect(sx0, yy, sx0 + 2, yy, HERBE_OMBRE)
            s.rect(sx0, wy0 - 1, sx0 + 2, wy0 - 1, HERBE)

    # Un banc contre le mur, à gauche de la porte ; le bâton de l'ancien contre un poteau.
    bx0, bx1 = x0 + 4, x0 + 15
    s.rect(bx0, row(wall_d - 2, stilts + 4), bx1, row(wall_d - 2, stilts + 4), PAILLE)
    s.rect(bx0, row(wall_d - 2, stilts + 3), bx1, row(wall_d - 2, stilts + 3), BOIS)
    for px in (bx0 + 1, bx1 - 1):
        s.rect(px, row(wall_d - 2, stilts + 2), px, row(wall_d - 2, stilts + 1), BOIS)

    # Les poteaux de la varangue (du plancher au bas du toit), la balustrade ouverte devant les
    # marches.
    gap = (mid - 8, mid + 7)
    rail_top, rail_mid = row(front_d, stilts + 8), row(front_d, stilts + 4)
    for xx in range(x0, x1 + 1):
        if gap[0] <= xx <= gap[1]:
            continue
        s.put(xx, rail_top, PAILLE)
        s.put(xx, rail_top + 1, BOIS)
        s.put(xx, rail_mid, BOIS)
        if (xx - x0) % 3 == 1:
            s.rect(xx, rail_top + 2, xx, row(front_d, stilts) - 1, BOIS)
    for px in (x0, gap[0] - 1, gap[1] + 1, x1 - 1):
        s.rect(px, row(front_d, eave), px, row(front_d, stilts) - 1, PAILLE)
        s.rect(px + 1, row(front_d, eave), px + 1, row(front_d, stilts) - 1, BOIS)
    stick = gap[1] + 3
    line(s, (stick, row(front_d, stilts) - 1), (stick + 2, row(front_d, stilts + 15)), LITIERE)
    s.put(stick + 2, row(front_d, stilts + 16), BOIS)
    s.put(stick + 3, row(front_d, stilts + 16), BOIS)

    # Les marches : deux marches de bois, du sol au plancher.
    for i in (1, 0):
        top_h = 2 * (i + 1)
        df = 2 * i
        s.rect(gap[0] + 1, row(df, top_h - 1), gap[1] - 1, row(df, 0), BOIS)
        for d in range(df, df + 2):
            s.rect(gap[0] + 1, row(d, top_h), gap[1] - 1, row(d, top_h), PAILLE if d == df else TERRE_OMBRE)
        s.rect(gap[0] + 1, row(df, top_h), gap[1] - 1, row(df, top_h), CREME)

    # Le pignon : des planches debout passées à la chaux, une poutre au pied, un losange d'aération.
    ped_top = lambda xx: row(front_d, eave + rise * (1.0 - abs(xx - mid) / (mid - lx)))  # noqa: E731
    pediment = np.zeros((h, w), bool)
    for xx in range(x0, x1 + 1):
        pediment[int(np.ceil(ped_top(xx))):row(front_d, eave) + 1, xx] = True
    s.fill(pediment, CREME)
    for xx in columns(pediment):
        if (xx - x0) % 3 == 0:
            s.a[pediment[:, xx], xx, :3] = GRIS
    s.rect(x0, row(front_d, eave), x1, row(front_d, eave), BOIS)
    s.rect(x0, row(front_d, eave) - 1, x1, row(front_d, eave) - 1, LITIERE)
    vy = row(front_d, eave + 9)
    for dy, half in ((-3, 0), (-2, 1), (-1, 2), (0, 2), (1, 1), (2, 0)):
        s.rect(mid - half - 1, vy + dy, mid + half, vy + dy, NUIT)
    s.put(mid - 1, vy - 4, BOIS)
    s.put(mid, vy - 4, BOIS)
    s.put(mid - 1, vy + 3, BOIS)
    s.put(mid, vy + 3, BOIS)

    # Le toit : deux pans de tôle qui partent en arrière. Le pan gauche au soleil, le pan droit à
    # l'ombre ; les nervures descendent du faîtage vers le bord.
    fl, fr = (lx, row(roof_front, eave)), (rx + 1, row(roof_front, eave))
    ft = (mid, row(roof_front, eave + rise))
    bt = (mid, row(roof_back, eave + rise))
    bl, br = (lx, row(roof_back, eave)), (rx + 1, row(roof_back, eave))
    left = s.poly([fl, ft, bt, bl])
    right = s.poly([ft, fr, br, bt])
    s.fill(left, TOLE_CLAIR)
    s.fill(right, TOLE_OMBRE)
    for d in range(roof_front, roof_back + 1):
        k = (d - roof_front) % 3
        if k == 1:
            continue
        line(s, (mid, row(d, eave + rise)), (lx, row(d, eave)), CIEL if k == 0 else TOLE, left)
        line(s, (mid, row(d, eave + rise)), (rx, row(d, eave)), TOLE if k == 0 else NUIT, right)
    rng = np.random.default_rng(12)
    for _ in range(9):
        d = int(rng.integers(roof_front + 2, roof_back - 2))
        t = float(rng.uniform(0.5, 0.95))
        for side, mask in ((-1, left), (1, right)):
            x = int(round(mid + side * t * (mid - lx)))
            y = int(round(row(d, eave + rise * (1 - t))))
            for dy in range(0, 3):
                if 0 <= y + dy < h and mask[y + dy, x]:
                    s.put(x, y + dy, LAT_OMBRE if dy < 2 else LAT_POUSSIERE)
    # Le faîtage, et les planches de rive qui bordent le pignon.
    line(s, ft, bt, CIEL)
    line(s, (ft[0] + 1, ft[1]), (bt[0] + 1, bt[1]), TOLE)
    line(s, fl, ft, PAILLE)
    line(s, (fl[0], fl[1] + 1), (ft[0], ft[1] + 1), BOIS)
    line(s, (ft[0] + 1, ft[1]), fr, BOIS)
    line(s, (ft[0] + 1, ft[1] + 1), (fr[0], fr[1] + 1), ENCRE)
    line(s, fl, bl, CIEL)

    s.outline(ENCRE)
    ground_shadow(s, rx + 1, row(back_d + 2, 0), base, pad - 2)
    door = (dx0 + dx1 + 1) / 2.0 - w // 2
    return s, (body, back_d), door


def yard():
    """Le petit sol battu devant la case de l'ombiasy, et le sentier qui rejoint le chemin de la
    forêt. Posé à plat sous tout le reste (comme les nattes de la cour). La case est posée sur
    sa ligne ANCRE (pixels natifs depuis le haut)."""
    w, h = 112, 72
    s = Sheet(w, h)
    rng = np.random.default_rng(5)
    ys, xs = np.mgrid[0:h, 0:w]
    noise = rng.random((h, w))
    ground = ((xs - 56) / 52.0) ** 2 + ((ys - 22) / 15.0) ** 2 < 1.0 + (noise - 0.5) * 0.25
    # Le sentier descend de la porte en tournant un peu vers la gauche (il laisse la ruche à
    # sa droite), jusqu'au chemin de la forêt.
    path = np.zeros((h, w), bool)
    for y in range(26, h):
        cx = 44 - 8.0 * (y - 26) / (h - 27) + 1.5 * np.sin((y - 26) / 6.0)
        half = 2.6 + 0.8 * np.sin(y / 3.0)
        path[y, int(cx - half):int(cx + half) + 1] = True
    area = ground | path
    s.fill(area, HUMUS)
    s.fill(area & (noise < 0.18), LITIERE)
    s.fill(area & (noise > 0.93), BOIS)
    # Le bord tramé : la terre se mêle à l'herbe de la forêt.
    pad = np.pad(area, 1, constant_values=False)
    edge = area & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    s.a[edge & ((xs + ys) % 2 == 0)] = 0
    # Quelques feuilles mortes et deux pierres plates.
    for _ in range(26):
        x, y = int(rng.integers(6, w - 6)), int(rng.integers(8, h - 2))
        if area[y, x]:
            s.put(x, y, (OCRE, PAILLE, LAT_OMBRE)[int(rng.integers(0, 3))])
    for x, y in ((40, 30), (44, 44)):
        s.rect(x, y, x + 3, y + 1, GRIS)
        s.rect(x, y + 1, x + 3, y + 1, CENDRE)
    return s, 24


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else OUT_DEFAULT
    characters = sys.argv[2] if len(sys.argv) > 2 else None
    os.makedirs(out, exist_ok=True)
    homes = {}
    for name, painter in (("prop_ombiasy_house", ombiasy_house), ("prop_elder_house", elder_house)):
        sheet, footprint, door = painter()
        sheet.save(os.path.join(out, name + ".png"))
        homes[name] = {"footprint": list(footprint), "size": [sheet.w, sheet.h], "door_x": door}
        preview(sheet, os.path.join(out, "_apercu_" + name[5:] + ".png"), characters)
    sheet, anchor = yard()
    sheet.save(os.path.join(out, "ground_ombiasy_yard.png"))
    homes["ground_ombiasy_yard"] = {"size": [sheet.w, sheet.h], "house_line": anchor}
    with open(os.path.join(out, "homes.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(homes, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print("ok", homes)


if __name__ == "__main__":
    main()
