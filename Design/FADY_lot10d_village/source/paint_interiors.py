"""Lot 10d (suite) : l'intérieur de la case de l'ombiasy et celui de la maison de l'ancien.

Usage : python -B paint_interiors.py <dossier de sortie> [<dossier characters du jeu>]

On entre par la porte, comme dans les RPG classiques : la pièce est vue d'en haut et de face,
le mur du fond debout, les murs des côtés et de devant réduits à leur épaisseur (un bord
sombre), la porte en bas, au milieu. Autour, le noir.

Pour chaque pièce, le script écrit :
- room_<pièce>.png : le sol, le mur du fond et tout ce qui s'y appuie (on ne passe jamais
  derrière) ;
- prop_<objet>.png : ce qui est posé au milieu de la pièce et derrière quoi on peut passer
  (le foyer, la table) : le jeu les trie en profondeur avec les personnages ;
- interiors.json : où l'on marche (le contour du sol), ce qui arrête, le seuil de sortie, où
  l'on arrive, où se tient l'habitant. Tout en pixels natifs depuis le coin haut-gauche de la
  pièce (le jeu les double).
"""
import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from paint_village import OPAQUE, Sheet  # noqa: E402
from fady_paint import (  # noqa: E402
    BOIS, CENDRE, CIEL, CREME, EAU, EAU_CLAIRE, ENCRE, FADY, FORET, GRIS, HERBE, HERBE_OMBRE,
    HUMUS, JAUNE, LAT_OMBRE, LAT_POUSSIERE, LATERITE, LITIERE, MAGENTA, MOUSSE, NUIT, OCRE, PAILLE,
    TERRE, TERRE_OMBRE, TOLE,
)

OUT_DEFAULT = os.path.join(HERE, "..", "interiors")

# Ce que devient chaque couleur du sol à la lumière (porte, fenêtre, feu) et à l'ombre.
LIGHTER = {HUMUS: LITIERE, LITIERE: PAILLE, BOIS: LITIERE, ENCRE: HUMUS, PAILLE: CREME,
           TERRE_OMBRE: PAILLE, OCRE: JAUNE, MAGENTA: FADY, FORET: MOUSSE, LAT_OMBRE: LAT_POUSSIERE}
WARMER = {HUMUS: BOIS, LITIERE: LAT_POUSSIERE, BOIS: LAT_OMBRE, ENCRE: HUMUS, PAILLE: OCRE,
          TERRE_OMBRE: OCRE}
DARKER = {LITIERE: BOIS, PAILLE: TERRE_OMBRE, BOIS: HUMUS, HUMUS: ENCRE, TERRE_OMBRE: LITIERE,
          CREME: GRIS, GRIS: CENDRE, OCRE: LAT_OMBRE, MAGENTA: LAT_OMBRE}


def color_at(s, x, y):
    return tuple(int(v) for v in s.a[y, x, :3])


def remap(s, mask, table, dither=None):
    """Change les couleurs dans le masque d'après la table (dither : un masque de trame en plus)."""
    if dither is not None:
        mask = mask & dither
    for y, x in zip(*np.nonzero(mask)):
        c = color_at(s, x, y)
        if c in table:
            s.put(x, y, table[c])


def checker(h, w, phase=0):
    ys, xs = np.mgrid[0:h, 0:w]
    return (xs + ys) % 2 == phase


def glow(s, region, center, radii, table):
    """Une lumière ronde sur le sol : pleine au milieu, tramée au bord."""
    ys, xs = np.mgrid[0:s.h, 0:s.w]
    r = ((xs - center[0]) / radii[0]) ** 2 + ((ys - center[1]) / radii[1]) ** 2
    remap(s, region & (r < 0.45), table)
    remap(s, region & (r >= 0.45) & (r < 1.0), table, checker(s.h, s.w))


def trapezoid(s, region, bottom, top, table, dither_edge=2):
    """Une nappe de lumière sur le sol, d'un segment du bas (y, x0, x1) à un segment du haut."""
    (yb, xb0, xb1), (yt, xt0, xt1) = bottom, top
    mask = s.poly([(xb0, yb + 1), (xb1 + 1, yb + 1), (xt1 + 1, yt), (xt0, yt)]) & region
    inner = s.poly([(xb0 + dither_edge, yb + 1), (xb1 + 1 - dither_edge, yb + 1),
                    (xt1 + 1 - dither_edge, yt + dither_edge * 3), (xt0 + dither_edge, yt + dither_edge * 3)]) & region
    remap(s, inner, table)
    remap(s, mask & ~inner, table, checker(s.h, s.w))


def weave_mat(s, x0, y0, x1, y1, border=(MAGENTA, FORET)):
    """Une natte de jonc tressé (tsihy), vue d'en haut, avec ses bandes de couleur."""
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            s.put(x, y, PAILLE if ((x // 2) + (y // 2)) % 2 else OCRE)
    for i, c in enumerate(border):
        s.rect(x0 + 2 + i, y0 + 2 + i, x1 - 2 - i, y0 + 2 + i, c)
        s.rect(x0 + 2 + i, y1 - 2 - i, x1 - 2 - i, y1 - 2 - i, c)
    s.rect(x0, y0, x1, y0, CREME)
    s.rect(x0, y1, x1, y1, LITIERE)
    s.rect(x1, y0, x1, y1, LITIERE)
    s.rect(x0, y1 + 1, x1 + 1, y1 + 1, ENCRE)  # l'ombre de la natte sur le sol


def herbs(s, x, top, length, rng):
    """Un bouquet d'herbes pendu à la poutre."""
    s.rect(x + 1, top, x + 1, top + length, PAILLE)
    colors = (MOUSSE, HERBE, LITIERE, HERBE_OMBRE, PAILLE, LAT_OMBRE)
    y = top + length
    for dy in range(0, 7):
        for dx in range(-1, 4):
            if abs(dx - 1) + (dy == 0) * 2 + (dy == 6) > 2:
                continue
            s.put(x + dx, y + dy, colors[int(rng.integers(0, len(colors)))])
    s.rect(x, y, x + 2, y, BOIS)


def horns(s, cx, cy, span=7):
    """Une paire de cornes de zébu (tandroka), un tissu rouge noué au milieu."""
    path = [(1, 0), (2, 0), (3, 0), (4, -1), (5, -1), (6, -2), (7, -3), (7, -4), (6, -5)][:span + 2]
    for side in (-1, 1):
        for i, (dx, dy) in enumerate(path):
            s.put(cx + side * dx, cy + dy, CREME if i < len(path) - 2 else GRIS)
            s.put(cx + side * dx, cy + dy + 1, GRIS if i < len(path) - 3 else ENCRE)
        lx, ly = path[-1]
        s.put(cx + side * lx, cy + ly - 1, ENCRE)
    s.rect(cx - 1, cy - 1, cx + 1, cy + 2, FADY)
    s.put(cx, cy, MAGENTA)
    s.put(cx, cy + 3, FADY)
    s.put(cx - 1, cy + 4, FADY)


class Room:
    """Une pièce : le mur du fond, les bords sombres, le sol, la porte en bas au milieu."""

    def __init__(self, w, h, wall_h, rim=6, door_w=24):
        self.w, self.h, self.wall_h, self.rim = w, h, wall_h, rim
        self.s = Sheet(w, h)
        self.s.rect(0, 0, w - 1, h - 1, ENCRE)
        self.door = ((w - door_w) // 2, (w + door_w) // 2 - 1)
        self.floor = np.zeros((h, w), bool)
        self.floor[wall_h:h - rim, rim:w - rim] = True
        self.wall = np.zeros((h, w), bool)
        self.wall[4:wall_h, rim:w - rim] = True
        self.blocks = []
        self.props = []

    def finish_edges(self, top_color):
        """Les bords des murs vus d'en haut, l'ombre du pied des murs, le seuil et sa natte."""
        s, w, h, r = self.s, self.w, self.h, self.rim
        s.rect(r - 1, 0, r - 1, h - r, top_color)
        s.rect(w - r, 0, w - r, h - r, top_color)
        s.rect(r - 1, 3, w - r, 3, top_color)
        s.rect(r - 1, h - r, w - r, h - r, top_color)
        # Le pied du mur du fond et des côtés : une ombre sur le sol.
        remap(s, self.floor & (np.mgrid[0:h, 0:w][0] == self.wall_h), DARKER)
        remap(s, self.floor & (np.mgrid[0:h, 0:w][0] == self.wall_h + 1), DARKER, checker(h, w))
        for x in (r, w - r - 1):
            col = np.zeros((h, w), bool)
            col[self.wall_h:h - r, x] = True
            remap(s, col, DARKER)
        # Le seuil : la porte ouverte, une natte, et le jour qui entre.
        dx0, dx1 = self.door
        s.rect(dx0, h - r, dx1, h - 1, ENCRE)
        s.rect(dx0 - 1, h - r, dx0 - 1, h - 1, top_color)
        s.rect(dx1 + 1, h - r, dx1 + 1, h - 1, top_color)
        weave_mat(s, dx0 + 2, h - r - 1, dx1 - 2, h - 3, border=(LAT_OMBRE,))
        s.rect(dx0, h - 2, dx1, h - 1, CIEL)
        s.rect(dx0, h - 1, dx1, h - 1, CREME)

    def data(self, name, arrive_dy=10, host=None):
        dx0, dx1 = self.door
        w, h, r, wall = self.w, self.h, self.rim, self.wall_h
        walk = [[r, wall + 2], [w - r, wall + 2], [w - r, h - r], [dx1 + 1, h - r], [dx1 + 1, h],
                [dx0, h], [dx0, h - r], [r, h - r]]
        return {
            "name": name,
            "size": [w, h],
            "walk": walk,
            "exit": [dx0, h - r - 1, dx1 - dx0 + 1, r + 1],
            "arrive": [(dx0 + dx1 + 1) / 2.0, h - r - arrive_dy],
            "host": host,
            "blocks": self.blocks,
            "props": self.props,
        }


def plank_wall(s, x0, y0, x1, y1, rng, colors, seam=ENCRE, min_w=4, max_w=7):
    x = x0
    k = 0
    while x <= x1:
        pw = int(rng.integers(min_w, max_w + 1))
        s.rect(x, y0, min(x + pw - 1, x1), y1, colors[k % len(colors)])
        s.rect(x, y0, x, y1, seam)
        if pw > 4:
            s.rect(x + 1, y0, x + 1, y1, LIGHTER.get(colors[k % len(colors)], colors[k % len(colors)]))
        for _ in range(2):  # les nœuds du bois
            s.put(int(x + rng.integers(2, max(pw - 1, 3))), int(rng.integers(y0 + 2, y1 - 1)), seam)
        x += pw
        k += 1


def earth_floor(s, region, rng):
    noise = rng.random((s.h, s.w))
    s.fill(region, HUMUS)
    s.fill(region & (noise < 0.12), LITIERE)
    s.fill(region & (noise > 0.92), BOIS)
    s.fill(region & (noise > 0.985), ENCRE)


# --- La case de l'ombiasy ------------------------------------------------------------------------

def hearth():
    """Le foyer (fatana) : trois pierres, la cendre, les braises, la marmite noire dessus."""
    s = Sheet(32, 22)
    # La cendre.
    ys, xs = np.mgrid[0:22, 0:32]
    ash = ((xs - 15.5) / 14.0) ** 2 + ((ys - 17) / 4.2) ** 2 < 1.0
    s.fill(ash, CENDRE)
    s.fill(ash & checker(22, 32) & (((xs - 15.5) / 14.0) ** 2 + ((ys - 17) / 4.2) ** 2 > 0.55), GRIS)
    for x, y, c in ((12, 17, FADY), (13, 18, OCRE), (17, 17, JAUNE), (18, 18, FADY), (15, 19, OCRE),
                    (20, 17, OCRE), (11, 19, LAT_OMBRE), (16, 18, FADY), (14, 16, JAUNE)):
        s.put(x, y, c)
    # Les trois pierres.
    for x, y in ((4, 15), (23, 15), (13, 18)):
        s.rect(x, y, x + 5, y + 3, CENDRE)
        s.rect(x + 1, y - 1, x + 4, y - 1, CENDRE)
        s.rect(x + 1, y - 1, x + 3, y, GRIS)
        s.rect(x, y + 3, x + 5, y + 3, TOLE)
    # La marmite : noire de suie, un reflet de lumière, le couvercle.
    s.rect(8, 6, 23, 15, ENCRE)
    s.rect(7, 8, 24, 13, ENCRE)
    s.rect(9, 7, 22, 14, NUIT)
    s.rect(9, 7, 11, 12, TOLE)
    s.put(10, 8, CIEL)
    s.rect(10, 4, 21, 6, NUIT)
    s.rect(10, 4, 21, 4, TOLE)
    s.rect(14, 2, 17, 3, ENCRE)
    s.rect(15, 2, 16, 2, TOLE)
    # La vapeur qui monte (deux traits clairs).
    for x, y in ((18, 0), (19, 1), (12, 1)):
        s.put(x, y, GRIS, 150)
    s.outline(ENCRE)
    return s


def ombiasy_room(rng):
    room = Room(224, 144, 46)
    s = room.s
    w, h, wall = room.w, room.h, room.wall_h
    # Le mur du fond : de vieilles planches, noircies en haut par la fumée du feu.
    plank_wall(s, room.rim, 4, w - room.rim - 1, wall - 1, rng, (BOIS, HUMUS, LITIERE, BOIS, HUMUS))
    smoke = np.zeros((h, w), bool)
    smoke[4:13, :] = True
    remap(s, smoke, DARKER)
    smoke2 = np.zeros((h, w), bool)
    smoke2[13:17, :] = True
    remap(s, smoke2, DARKER, checker(h, w))
    s.rect(room.rim, 10, w - room.rim - 1, 11, BOIS)          # la poutre
    s.rect(room.rim, 10, w - room.rim - 1, 10, LITIERE)
    s.rect(room.rim, 12, w - room.rim - 1, 12, ENCRE)
    # La fenêtre : la forêt dehors, et le jour qui tombe sur le sol.
    wx0, wx1, wy0, wy1 = 26, 41, 17, 29
    s.rect(wx0 - 2, wy0 - 2, wx1 + 2, wy1 + 2, BOIS)
    s.rect(wx0 - 2, wy0 - 2, wx1 + 2, wy0 - 2, LITIERE)
    s.rect(wx0, wy0, wx1, wy1, CIEL)
    s.rect(wx0, wy0 + 5, wx1, wy1, HERBE)
    for x in range(wx0, wx1 + 1):
        s.rect(x, wy0 + 3 + (x * 7) % 4, x, wy1, MOUSSE if x % 3 else FORET)
    s.rect(wx0, wy1 - 2, wx1, wy1, HERBE_OMBRE)
    s.rect(wx0, wy0, wx0 + 4, wy0, CREME)
    s.rect(wx1 + 3, wy0 - 2, wx1 + 3, wy1 + 2, ENCRE)
    # L'étagère : des calebasses, des pots, une bouteille, des racines.
    sx0, sx1, sy = 52, 98, 27
    s.rect(sx0, sy, sx1, sy + 1, LITIERE)
    s.rect(sx0, sy, sx1, sy, PAILLE)
    s.rect(sx0, sy + 2, sx1, sy + 2, ENCRE)
    for bx in (sx0 + 3, sx1 - 3):
        s.rect(bx, sy + 2, bx, sy + 6, BOIS)
    for x, kind in ((sx0 + 2, "calebasse"), (sx0 + 10, "pot"), (sx0 + 17, "bouteille"), (sx0 + 22, "calebasse"),
                    (sx0 + 31, "racines"), (sx0 + 38, "pot")):
        if kind == "calebasse":
            s.rect(x, sy - 5, x + 5, sy - 1, OCRE)
            s.rect(x + 1, sy - 6, x + 4, sy - 6, OCRE)
            s.rect(x + 2, sy - 8, x + 3, sy - 7, LITIERE)
            s.rect(x, sy - 5, x + 1, sy - 3, JAUNE)
            s.rect(x + 5, sy - 5, x + 5, sy - 1, LAT_OMBRE)
        elif kind == "pot":
            s.rect(x, sy - 4, x + 4, sy - 1, LATERITE)
            s.rect(x + 1, sy - 5, x + 3, sy - 5, TERRE)
            s.rect(x, sy - 4, x, sy - 2, TERRE)
        elif kind == "bouteille":
            s.rect(x, sy - 6, x + 2, sy - 1, EAU)
            s.rect(x + 1, sy - 8, x + 1, sy - 7, EAU)
            s.put(x, sy - 5, EAU_CLAIRE)
        else:
            for i in range(6):
                s.put(x + i, sy - 1 - (i % 3), LITIERE)
                s.put(x + i, sy - 2 - (i % 2), PAILLE)
    # Les herbes qui sèchent, pendues à la poutre.
    for i, x in enumerate(range(106, 152, 8)):
        herbs(s, x, 13, 3 + (i * 5) % 6, rng)
    # Les cornes de zébu, les ody pendus dessous, un collier de perles.
    horns(s, 168, 20)
    for x, length in ((164, 8), (172, 11)):
        s.rect(x, 23, x, 23 + length, PAILLE)
        s.rect(x - 1, 24 + length, x + 1, 27 + length, CREME)
        s.rect(x - 1, 27 + length, x + 1, 27 + length, GRIS)
        s.put(x, 28 + length, ENCRE)
    for i in range(12):
        x = 160 + i * 2
        y = 34 + int(round(3 * np.sin(i / 11 * np.pi)))
        s.put(x, y, (MAGENTA, JAUNE, CREME, FADY)[i % 4])
    # Le sol de terre battue (avant ce qui est posé dessus).
    earth_floor(s, room.floor, rng)
    # Contre le mur : la grande jarre d'eau (à gauche), les corbeilles et les nattes roulées (à
    # droite). Elles sont au pied du mur : on ne passe jamais derrière.
    jx = 12
    s.rect(jx, wall - 10, jx + 12, wall + 7, LATERITE)
    s.rect(jx + 2, wall - 12, jx + 10, wall + 8, LATERITE)
    s.rect(jx + 4, wall - 13, jx + 8, wall - 12, LAT_OMBRE)
    s.rect(jx + 1, wall - 9, jx + 3, wall + 4, TERRE)
    s.rect(jx + 11, wall - 9, jx + 12, wall + 7, LAT_OMBRE)
    s.rect(jx + 2, wall + 9, jx + 10, wall + 9, ENCRE)
    room.blocks.append([jx, wall, 14, 10])
    bx = 182
    for x, y, bw, bh in ((bx, wall - 4, 14, 12), (bx + 13, wall - 1, 11, 9)):
        s.rect(x, y, x + bw - 1, y + bh - 1, PAILLE)
        for yy in range(y, y + bh, 2):
            for xx in range(x + (yy // 2) % 2, x + bw, 2):
                s.put(xx, yy, OCRE)
        s.rect(x, y, x + bw - 1, y, CREME)
        s.rect(x, y + bh - 1, x + bw - 1, y + bh - 1, LITIERE)
        s.rect(x, y + bh, x + bw - 1, y + bh, ENCRE)
    for i in range(3):  # les nattes roulées, debout contre le mur
        x = bx + 26 + i * 3 if bx + 26 + i * 3 < w - room.rim - 1 else w - room.rim - 4
        s.rect(x, wall - 22 + i * 2, x + 2, wall + 4, PAILLE if i % 2 else OCRE)
        s.rect(x, wall - 22 + i * 2, x + 2, wall - 22 + i * 2, CREME)
    room.blocks.append([bx, wall, w - room.rim - bx, 10])

    # La natte de l'ombiasy et le sikidy : seize figures de graines, quatre par quatre.
    mx0, my0, mx1, my1 = 140, 72, 200, 106
    weave_mat(s, mx0, my0, mx1, my1)
    for col in range(4):
        for line_ in range(4):
            x = 148 + col * 6
            y = 89 + line_ * 4
            seeds = 1 + ((col * 3 + line_ * 5) % 2)
            for k in range(seeds):
                s.put(x + k * 2, y, BOIS)
                s.put(x + k * 2, y - 1, LITIERE)
    s.rect(147, 104, 171, 104, LITIERE)  # le bord du tas de graines restant
    for x, y in ((174, 100), (176, 101), (175, 102), (177, 99)):
        s.put(x, y, BOIS)
    # Les lumières : le feu (chaud), la fenêtre et la porte (le jour).
    hearth_at = (60, 100)
    glow(s, room.floor, (hearth_at[0], hearth_at[1] - 4), (28, 12), WARMER)
    trapezoid(s, room.floor, (wall + 22, 24, 44), (wall, 26, 41), LIGHTER)
    dx0, dx1 = room.door
    trapezoid(s, room.floor, (h - room.rim - 1, dx0, dx1), (h - room.rim - 34, dx0 + 6, dx1 + 10), LIGHTER)
    room.finish_edges(HUMUS)
    room.props.append({"image": "hearth", "feet": list(hearth_at), "block": [26, 8]})
    return room, hearth()


# --- La maison de l'ancien -----------------------------------------------------------------------

def table():
    """La table de l'ancien : un plateau de bois, une lampe à pétrole, une tasse."""
    s = Sheet(36, 30)
    top_y0, top_y1 = 10, 19       # le plateau vu d'en haut
    s.rect(1, top_y0, 34, top_y1, LITIERE)
    for y in range(top_y0, top_y1 + 1, 3):
        s.rect(1, y, 34, y, BOIS)
    s.rect(1, top_y0, 34, top_y0, PAILLE)
    s.rect(1, top_y1 + 1, 34, top_y1 + 2, BOIS)   # le chant du plateau
    s.rect(1, top_y1 + 2, 34, top_y1 + 2, HUMUS)
    for x in (2, 31):                               # les pieds
        s.rect(x, top_y1 + 3, x + 2, 29, BOIS)
        s.rect(x, top_y1 + 3, x, 29, LITIERE)
    s.rect(5, top_y1 + 3, 30, top_y1 + 3, ENCRE)    # l'ombre sous le plateau
    # La lampe à pétrole : le pied de métal, le verre, la flamme.
    s.rect(9, 12, 14, 15, TOLE)
    s.rect(10, 11, 13, 11, GRIS)
    s.rect(10, 4, 13, 10, EAU_CLAIRE)
    s.rect(10, 4, 10, 10, CREME)
    s.rect(11, 6, 12, 8, JAUNE)
    s.put(11, 7, CREME)
    s.rect(10, 3, 13, 3, TOLE)
    # Une tasse émaillée, un carnet.
    s.rect(22, 12, 25, 15, CREME)
    s.rect(22, 12, 25, 12, EAU)
    s.put(26, 13, CREME)
    s.rect(16, 15, 21, 17, CREME)
    s.rect(16, 17, 21, 17, GRIS)
    s.outline(ENCRE)
    return s


def elder_room(rng):
    room = Room(256, 152, 50)
    s = room.s
    w, h, wall = room.w, room.h, room.wall_h
    r = room.rim
    # Le mur : des planches claires posées à l'horizontale, un lambris sombre en bas.
    for y in range(4, 34):
        k = (y - 4) % 4
        s.rect(r, y, w - r - 1, y, (LITIERE if k == 3 else PAILLE))
    for _ in range(40):
        y = int(rng.integers(5, 33))
        if (y - 4) % 4 == 3:
            continue
        x = int(rng.integers(r + 2, w - r - 10))
        s.rect(x, y, x + int(rng.integers(3, 9)), y, TERRE_OMBRE)
    for x in range(r + 30, w - r, 44):  # les bouts des planches, décalés
        for y in range(4, 34, 4):
            s.put(x + (y * 3) % 17, y, LITIERE)
            s.put(x + (y * 3) % 17, y + 1, LITIERE)
            s.put(x + (y * 3) % 17, y + 2, LITIERE)
    plank_wall(s, r, 35, w - r - 1, wall - 1, rng, (BOIS, LITIERE, BOIS), seam=HUMUS, min_w=5, max_w=6)
    s.rect(r, 34, w - r - 1, 34, PAILLE)
    s.rect(r, 35, w - r - 1, 35, HUMUS)
    s.rect(r, 4, w - r - 1, 6, BOIS)                # la poutre du plafond
    s.rect(r, 4, w - r - 1, 4, LITIERE)
    s.rect(r, 7, w - r - 1, 7, LITIERE)
    # Deux fenêtres : le ciel, les arbres du village, un rideau noué.
    for wx0 in (38, 150):
        wx1, wy0, wy1 = wx0 + 19, 12, 29
        s.rect(wx0 - 2, wy0 - 2, wx1 + 2, wy1 + 3, BOIS)
        s.rect(wx0 - 2, wy1 + 2, wx1 + 2, wy1 + 2, PAILLE)
        s.rect(wx0, wy0, wx1, wy1, CIEL)
        s.rect(wx0 + 3, wy0 + 2, wx0 + 7, wy0 + 2, CREME)
        for x in range(wx0, wx1 + 1):
            s.rect(x, wy0 + 9 + (x * 5) % 3, x, wy1, HERBE if x % 4 else MOUSSE)
        s.rect(wx0, wy1 - 1, wx1, wy1, HERBE_OMBRE)
        s.rect((wx0 + wx1) // 2, wy0, (wx0 + wx1) // 2, wy1, BOIS)
        s.rect(wx0, (wy0 + wy1) // 2, wx1, (wy0 + wy1) // 2, BOIS)
        s.rect(wx0, wy0, wx0 + 3, wy1, CREME)       # le rideau
        s.rect(wx0 + 1, wy0 + 6, wx0 + 4, wy0 + 7, GRIS)
        s.rect(wx0 + 3, wy0 + 8, wx0 + 3, wy1, GRIS)
    # Le coin des ancêtres, au nord-est (à droite du mur du fond) : une petite étagère, une
    # corne, une tasse, le portrait d'un ancien. (À faire relire.)
    s.rect(216, 25, 246, 26, LITIERE)
    s.rect(216, 25, 246, 25, PAILLE)
    s.rect(216, 27, 246, 27, ENCRE)
    for bx in (219, 243):
        s.rect(bx, 27, bx, 31, BOIS)
    horns(s, 226, 22, span=5)
    s.rect(234, 21, 237, 24, CREME)
    s.rect(234, 21, 237, 21, EAU)
    s.rect(240, 19, 244, 24, MAGENTA)               # un tissu plié
    s.rect(240, 19, 244, 19, CREME)
    s.rect(240, 22, 244, 22, CREME)
    s.rect(223, 8, 236, 19, BOIS)                   # le portrait
    s.rect(225, 10, 234, 17, GRIS)
    s.rect(228, 11, 231, 14, CENDRE)
    s.rect(227, 15, 232, 17, CENDRE)
    s.rect(229, 12, 230, 13, CREME)
    s.rect(223, 8, 236, 8, LITIERE)
    # Le portrait de la famille, au milieu, et un lamba plié sur une patère.
    s.rect(112, 10, 130, 22, BOIS)
    s.rect(114, 12, 128, 20, CREME)
    for i, x in enumerate((116, 120, 124)):
        s.rect(x, 15 - (i % 2), x + 2, 20, CENDRE)
        s.rect(x, 14 - (i % 2), x + 2, 15 - (i % 2), GRIS)
    s.put(98, 14, BOIS)
    s.rect(95, 15, 101, 28, CREME)
    for y in range(16, 28, 3):
        s.rect(95, y, 101, y, (MAGENTA, JAUNE, FORET, MAGENTA)[(y // 3) % 4])
    s.rect(101, 15, 101, 28, GRIS)

    # Le sol : de longues planches (la maison est sur pilotis).
    for y in range(wall, h - r):
        k = (y - wall) % 5
        s.rect(r, y, w - r - 1, y, BOIS if k == 4 else (LITIERE if (y - wall) // 5 % 2 else TERRE_OMBRE))
    for y0 in range(wall, h - r, 5):
        x = r + 8 + (y0 * 13) % 37
        while x < w - r - 1:
            s.rect(x, y0, x, y0 + 3, BOIS)
            x += 52
    # Le lit, au fond à gauche : le chevet contre le mur, le drap, le lamba rayé.
    bx0, bx1, by1 = 12, 74, wall + 20
    s.rect(bx0, wall - 16, bx0 + 2, by1 + 4, BOIS)
    s.rect(bx1 - 2, wall - 16, bx1, wall - 2, BOIS)
    s.rect(bx0, wall - 16, bx1, wall - 14, BOIS)
    s.rect(bx0, wall - 16, bx1, wall - 16, LITIERE)
    s.rect(bx0 + 3, wall - 13, bx1 - 3, by1, CREME)
    s.rect(bx0 + 5, wall - 11, bx0 + 18, wall - 4, GRIS)
    s.rect(bx0 + 5, wall - 11, bx0 + 18, wall - 11, CREME)
    for y in range(wall - 2, by1 + 1):
        s.rect(bx0 + 3, y, bx1 - 1, y, (MAGENTA, MAGENTA, OCRE, CREME, OCRE)[(y - wall) % 5])
    s.rect(bx0, by1 + 1, bx1, by1 + 3, BOIS)
    s.rect(bx0, by1 + 1, bx1, by1 + 1, LITIERE)
    for x in (bx0, bx1 - 2):
        s.rect(x, by1 + 4, x + 2, by1 + 6, BOIS)
    s.rect(bx0 + 3, by1 + 4, bx1 - 3, by1 + 6, ENCRE)
    room.blocks.append([bx0, wall, bx1 - bx0 + 1, by1 + 6 - wall])
    # Le coffre de famille (vata), contre le mur.
    cx0, cx1 = 120, 146
    s.rect(cx0, wall - 4, cx1, wall + 2, PAILLE)
    s.rect(cx0, wall - 4, cx1, wall - 4, CREME)
    s.rect(cx0, wall + 3, cx1, wall + 10, BOIS)
    s.rect(cx0, wall + 3, cx1, wall + 3, LITIERE)
    for x in (cx0, cx1 - 1):
        s.rect(x, wall - 4, x + 1, wall + 10, TOLE)
    s.rect((cx0 + cx1) // 2 - 1, wall + 4, (cx0 + cx1) // 2, wall + 6, GRIS)
    s.rect(cx0, wall + 11, cx1, wall + 11, ENCRE)
    room.blocks.append([cx0, wall, cx1 - cx0 + 1, 12])
    # La natte des visiteurs, au milieu.
    weave_mat(s, 66, 100, 116, 126, border=(FORET, MAGENTA))
    # Les lumières : les deux fenêtres, la porte, la lampe.
    for wx0 in (38, 150):
        trapezoid(s, room.floor, (wall + 26, wx0 + 2, wx0 + 24), (wall, wx0, wx0 + 19), LIGHTER)
    dx0, dx1 = room.door
    trapezoid(s, room.floor, (h - r - 1, dx0, dx1), (h - r - 30, dx0 + 6, dx1 + 10), LIGHTER)
    table_at = (192, 104)
    glow(s, room.floor, (table_at[0] - 4, table_at[1] - 4), (26, 10), WARMER)
    room.finish_edges(BOIS)
    room.props.append({"image": "table", "feet": list(table_at), "block": [34, 8]})
    return room, table()


def preview(room, props, data, path, characters=None, scale=3):
    """La pièce dans son noir, avec ses objets, le héros à l'arrivée et l'habitant."""
    img = Image.new("RGBA", (room.w + 32, room.h + 32), (8, 6, 10, 255))
    img.alpha_composite(Image.fromarray(room.s.a, "RGBA"), (16, 16))
    sprites = []
    for prop, sheet in props:
        fx, fy = prop["feet"]
        sprites.append((fy, Image.fromarray(sheet.a, "RGBA"), (16 + fx - sheet.w // 2, 16 + fy - sheet.h)))
    if characters:
        def figure(name, at):
            p = os.path.join(characters, name)
            if os.path.exists(p):
                im = Image.open(p).convert("RGBA").crop((0, 0, 32, 32))
                sprites.append((at[1], im, (16 + int(at[0]) - 16, 16 + int(at[1]) - 30)))
        figure(os.path.join("hero_m_local", "hero_m_local_atlas.png"), data["arrive"])
        host_image = data.get("host_image")
        if host_image and data.get("host"):
            figure(host_image, data["host"])
    for _, im, at in sorted(sprites, key=lambda t: t[0]):
        img.alpha_composite(im, at)
    img.resize((img.width * scale, img.height * scale), Image.NEAREST).save(path)


NOTE = ("L'intérieur des maisons du lot 10d (écrit par paint_interiors.py). Coordonnées en pixels "
        "du dessin, depuis le coin haut-gauche de la pièce (le jeu les double). walk : le contour du "
        "sol ; exit : la natte du seuil (x, y, largeur, hauteur) ; arrive : où l'on arrive ; host : où "
        "se tient l'habitant ; blocks : les meubles contre les murs (x, y, largeur, hauteur) ; props : "
        "les objets posés au milieu, par leurs pieds, et la zone qui arrête (largeur, hauteur).")


def compact_json(rooms):
    """Une ligne par donnée : plus facile à relire que json.dump(indent=...)."""
    tab, nl = chr(9), chr(10)
    lines = ["{", tab + '"_note": %s,' % json.dumps(NOTE, ensure_ascii=False)]
    for i, (key, room) in enumerate(rooms.items()):
        lines.append(tab + '"%s": {' % key)
        items = list(room.items())
        for j, (name, value) in enumerate(items):
            end = "," if j < len(items) - 1 else ""
            if name == "props" and value:
                lines.append(tab * 2 + '"props": [')
                for k, prop in enumerate(value):
                    lines.append(tab * 3 + json.dumps(prop, ensure_ascii=False) + ("," if k < len(value) - 1 else ""))
                lines.append(tab * 2 + "]" + end)
            else:
                lines.append(tab * 2 + '"%s": %s%s' % (name, json.dumps(value, ensure_ascii=False), end))
        lines.append(tab + "}" + ("," if i < len(rooms) - 1 else ""))
    lines.append("}")
    return nl.join(lines) + nl


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else OUT_DEFAULT
    characters = sys.argv[2] if len(sys.argv) > 2 else None
    rng = np.random.default_rng(44)
    rooms = {}
    for key, painter, name, host, host_image in (
        ("ombiasy_house", ombiasy_room, "Chez l'ombiasy", [180, 90], os.path.join("ombiasy", "ombiasy_down.png")),
        ("elder_house", elder_room, "Chez l'Ancien", [166, 104], os.path.join("great_uncle", "great_uncle_down.png")),
    ):
        room, prop_sheet = painter(rng)
        folder = os.path.join(out, key)
        os.makedirs(folder, exist_ok=True)
        room.s.save(os.path.join(folder, "room_%s.png" % key))
        prop = room.props[0]
        prop_sheet.save(os.path.join(folder, "prop_%s.png" % prop["image"]))
        data = room.data(name, host=host)
        rooms[key] = data
        preview(room, [(prop, prop_sheet)], dict(data, host_image=host_image),
                os.path.join(out, "_apercu_%s.png" % key), characters)
    with open(os.path.join(out, "interiors.json"), "w", encoding="utf-8", newline="\n") as f:
        f.write(compact_json(rooms))
    print("ok", {k: v["size"] for k, v in rooms.items()})


if __name__ == "__main__":
    main()
