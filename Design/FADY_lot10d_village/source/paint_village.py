"""Lot 10d : le village redessiné en vue de trois quarts (maisons à volume, toits, varangues).

Usage : python -B paint_village.py <dossier de sortie> [<dossier characters du jeu>]

Les maisons du lot 5 n'étaient que des façades : un rectangle de mur, une bande de toit. Ici,
chaque bâtiment est construit en volume, vu d'en haut et de face (la projection des lieux du
jeu) :
- un point (x, profondeur d, hauteur h) tombe à l'écran en (x, base - d - h) ;
- on voit la face avant (les murs, le soubassement) et les dessus (le toit, la varangue) ;
- le soleil vient d'en haut à gauche : le pan gauche du toit est le plus clair, le pan droit
  le plus sombre, et l'ombre portée part vers la droite ;
- l'empreinte au sol (le plan de la maison) est donnée avec le dessin : c'est elle qui bloque
  le héros dans le jeu (Decor.footprint).

Les couleurs viennent de la palette du jeu (fady_paint, lot 10), plus deux tons de tôle.
"""
import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "FADY_lot10_paysages", "source"))
from fady_paint import (  # noqa: E402
    BOIS, CENDRE, CIEL, CREME, EAU, EAU_CLAIRE, EAU_PROFONDE, ENCRE, GRIS, HERBE, HERBE_OMBRE,
    JAUNE, LATERITE, LAT_CLAIR, LAT_OMBRE, LAT_POUSSIERE, LITIERE, MAGENTA, MOUSSE, NUIT, OCRE,
    PAILLE, TERRE, TERRE_OMBRE, TOLE, polygon_mask,
)

# Deux tons ajoutés : la tôle au soleil (le pan gauche, les nervures) et la tôle à l'ombre
# (le pan droit). Les autres viennent de la palette.
TOLE_CLAIR = (118, 138, 156)
TOLE_OMBRE = (56, 66, 88)
NEW_COLORS = {"tole_clair": TOLE_CLAIR, "tole_ombre": TOLE_OMBRE}

OPAQUE = 255
SOUFFLE = 96


class Sheet:
    """Une image RGBA à dessiner pixel par pixel (coordonnées en pixels natifs)."""

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.a = np.zeros((h, w, 4), np.uint8)
        # Les carreaux des fenêtres (x0, y0, x1, y1, bornes comprises) : la nuit, ils s'allument
        # (Design/FADY_lot10_paysages/source/paint_night_windows.py dessine leur lumière).
        self.panes = []

    def put(self, x, y, color, alpha=OPAQUE):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.a[y, x] = (*color, alpha)

    def rect(self, x0, y0, x1, y1, color, alpha=OPAQUE):
        """Un rectangle plein, bornes comprises."""
        x0, x1 = max(x0, 0), min(x1, self.w - 1)
        y0, y1 = max(y0, 0), min(y1, self.h - 1)
        if x0 <= x1 and y0 <= y1:
            self.a[y0:y1 + 1, x0:x1 + 1] = (*color, alpha)

    def fill(self, mask, color, alpha=OPAQUE):
        self.a[mask] = (*color, alpha)

    def poly(self, points):
        return polygon_mask(self.w, self.h, points)

    def opaque(self):
        return self.a[:, :, 3] == OPAQUE

    def outline(self, color=ENCRE):
        """Un trait sombre sur le bord intérieur de la silhouette (elle ne grossit pas)."""
        solid = self.opaque()
        pad = np.pad(solid, 1, constant_values=False)
        edge = solid & ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
        self.fill(edge, color)

    def under(self, mask, color, alpha):
        """Peint seulement là où il n'y a encore rien (une ombre sous le dessin)."""
        empty = self.a[:, :, 3] == 0
        self.a[mask & empty] = (*color, alpha)

    def pane(self, x0, y0, x1, y1):
        """Retient un carreau de fenêtre (bornes comprises), pour l'allumer la nuit."""
        self.panes.append((x0, y0, x1, y1))

    def save(self, path):
        Image.fromarray(self.a, "RGBA").save(path)


def columns(mask):
    """Les colonnes où le masque a au moins un pixel."""
    return np.nonzero(mask.any(axis=0))[0]


# --- La maison de famille ------------------------------------------------------------------------

def family_house():
    """La grande maison de Bebe Soa : un long corps de planches rouges sur un soubassement de
    pierres, une varangue sur toute la façade (poteaux, balustrade, plancher), un toit de tôle
    à quatre pans. Renvoie (dessin, empreinte au sol en pixels natifs)."""
    body = 124          # la largeur du corps de la maison
    depth = 24          # sa profondeur vue en raccourci (le plan au sol, varangue comprise)
    veranda = 7         # la profondeur de la varangue, devant le mur
    plinth = 4          # la hauteur du soubassement (le plancher est posé dessus)
    eave = 34           # la hauteur du bas du toit
    rise = 14           # de combien le faîtage monte au-dessus du bas du toit
    overhang = 3        # le toit déborde des murs
    pad = 14            # la place de l'ombre portée (à droite), et autant à gauche
    w = body + 2 * overhang + 2 * pad
    roof_back = depth + 1
    h = roof_back + eave + 2
    s = Sheet(w, h)
    base = h - 1
    x0 = pad + overhang
    x1 = x0 + body - 1

    def row(d, hh):
        return base - d - hh

    # Le soubassement : des pierres grises, la rangée du haut éclairée, le pied sombre.
    top = row(0, plinth - 1)
    s.rect(x0, top, x1, base, GRIS)
    s.rect(x0, base, x1, base, TOLE)
    for y in range(top, base):
        offset = 0 if (y - top) % 2 == 0 else 4
        for x in range(x0 + offset, x1 + 1, 8):
            s.put(x, y, CENDRE)
        if (y - top) % 2 == 1:
            s.rect(x0, y, x1, y, CENDRE)
    for x in range(x0 + 3, x1, 11):
        s.put(x, top + 1, CIEL)

    # Le plancher de la varangue (vu d'en haut) : de longues planches claires.
    for d in range(veranda):
        y = row(d, plinth)
        s.rect(x0, y, x1, y, TERRE_OMBRE if d % 2 else PAILLE)
    s.rect(x0, row(0, plinth), x1, row(0, plinth), CREME)  # le bord du plancher accroche la lumière

    # Le mur de façade : des planches peintes en rouge, posées à l'horizontale.
    wall_bottom = row(veranda, plinth)
    wall_top = row(veranda, eave - 2)
    for y in range(wall_top, wall_bottom + 1):
        k = (wall_bottom - y) % 3
        color = LATERITE if k == 0 else (TERRE if k == 1 else LAT_CLAIR)
        s.rect(x0, y, x1, y, color)
    # Quelques planches plus usées, pour que le mur ne soit pas un motif parfait.
    rng = np.random.default_rng(7)
    for _ in range(14):
        y = int(rng.integers(wall_top + 1, wall_bottom - 1))
        if (wall_bottom - y) % 3 != 1:
            continue
        x = int(rng.integers(x0 + 2, x1 - 12))
        s.rect(x, y, x + int(rng.integers(5, 12)), y, LAT_POUSSIERE)
    # Les planches d'angle.
    s.rect(x0, wall_top, x0 + 1, wall_bottom, BOIS)
    s.rect(x1 - 1, wall_top, x1, wall_bottom, BOIS)

    # Les fenêtres : un cadre clair, deux carreaux sombres où passe un reflet, des volets ouverts.
    def window(cx, curtain=False):
        wx0, wx1 = cx - 4, cx + 5
        wy0, wy1 = wall_top + 7, wall_top + 18
        s.rect(wx0 - 1, wy0 - 1, wx1 + 1, wy1 + 1, CREME)
        s.rect(wx0, wy0, wx1, wy1, NUIT)
        s.pane(wx0, wy0, wx1, wy1)
        s.rect(wx0, wy0, wx1, wy0 + 1, EAU_PROFONDE)  # le haut du carreau, sous le linteau
        for i in range(3):
            s.put(wx0 + 1 + i, wy1 - 2 - i, EAU_PROFONDE)
        s.put(wx1 - 2, wy0 + 3, EAU_CLAIRE)
        s.put(wx1 - 3, wy0 + 4, EAU_CLAIRE)
        s.rect(cx, wy0, cx, wy1, CREME)  # le montant du milieu
        if curtain:
            s.rect(wx0, wy0, wx0 + 2, wy1, CREME)
            s.rect(wx0 + 1, wy0 + 2, wx0 + 2, wy1, PAILLE)
        for side in (-1, 1):
            sx0 = wx0 - 5 if side < 0 else wx1 + 2
            s.rect(sx0, wy0 - 1, sx0 + 3, wy1 + 1, EAU)
            s.rect(sx0, wy0 - 1, sx0 + 3, wy0 - 1, EAU_CLAIRE)
            for yy in range(wy0 + 1, wy1 + 1, 3):
                s.rect(sx0, yy, sx0 + 3, yy, EAU_PROFONDE)
            s.rect(sx0 + (3 if side < 0 else 0), wy0 - 1, sx0 + (3 if side < 0 else 0), wy1 + 1, EAU_PROFONDE)
        s.rect(wx0 - 2, wy1 + 2, wx1 + 2, wy1 + 2, CREME)  # l'appui
        s.rect(wx0 - 1, wy1 + 3, wx1 + 1, wy1 + 3, LATERITE)  # son ombre sur les planches

    for cx, curtain in ((16, False), (38, True), (86, False), (108, True)):
        window(x0 + cx, curtain)

    # La porte, au milieu : deux battants de bois, un linteau, une poignée.
    door_cx = x0 + body // 2
    dx0, dx1 = door_cx - 6, door_cx + 5
    dy0 = wall_top + 5
    s.rect(dx0 - 1, dy0 - 2, dx1 + 1, wall_bottom, CREME)
    s.rect(dx0, dy0, dx1, wall_bottom, BOIS)
    for x in range(dx0 + 1, dx1, 3):
        s.rect(x, dy0 + 1, x, wall_bottom, LITIERE)
    s.rect(door_cx - 1, dy0, door_cx - 1, wall_bottom, ENCRE)
    s.rect(dx0, dy0, dx1, dy0, ENCRE)  # l'ombre du linteau
    s.put(door_cx - 3, dy0 + 9, OCRE)
    s.put(door_cx + 1, dy0 + 9, OCRE)

    # Sous l'avant-toit, le haut du mur est dans l'ombre du toit.
    shade = np.zeros((h, w), bool)
    shade[wall_top:wall_top + 3, x0:x1 + 1] = True
    for y, x in zip(*np.nonzero(shade)):
        color = tuple(int(v) for v in s.a[y, x, :3])
        darker_of = {LAT_CLAIR: TERRE, TERRE: LATERITE, LATERITE: LAT_OMBRE, CREME: PAILLE,
                     BOIS: ENCRE, EAU: EAU_PROFONDE, EAU_CLAIRE: EAU, LAT_POUSSIERE: LATERITE}
        s.put(x, y, darker_of.get(color, color))

    # Les poteaux de la varangue et leur balustrade (ouverte devant la porte, pour les marches).
    posts = [0, 28, 48, 74, 96, 122]
    rail_top = row(0, plinth + 8)
    rail_mid = row(0, plinth + 4)
    gap = (door_cx - 9, door_cx + 8)
    for x in range(x0, x1 + 1):
        if gap[0] <= x <= gap[1]:
            continue
        s.put(x, rail_top, PAILLE)
        s.put(x, rail_top + 1, BOIS)
        s.put(x, rail_mid, BOIS)
        if (x - x0) % 4 == 2:
            s.rect(x, rail_top + 2, x, row(0, plinth) - 1, BOIS)
    for px in posts:
        x = x0 + px
        s.rect(x, row(0, eave), x, row(0, plinth) - 1, PAILLE)
        s.rect(x + 1, row(0, eave), x + 1, row(0, plinth) - 1, BOIS)
        # L'ombre du poteau sur le plancher, vers la droite.
        s.put(x + 2, row(0, plinth) - 1, TERRE_OMBRE)
        s.put(x + 3, row(0, plinth) - 2, TERRE_OMBRE)

    # Les marches devant la porte : deux marches de bois dans le soubassement.
    for k, y in enumerate((row(0, plinth - 2), row(0, 1))):
        s.rect(gap[0] + 1 - k, y, gap[1] - 1 + k, y, PAILLE)
        s.rect(gap[0] + 1 - k, y + 1, gap[1] - 1 + k, y + 1, LITIERE)

    # Ce qui raconte la maison : un pot de fleurs près de la porte, un lamba rayé qui sèche
    # sur la balustrade, un balai contre un poteau.
    pot_x = gap[0] - 6
    s.rect(pot_x, row(2, plinth) - 2, pot_x + 3, row(2, plinth), LATERITE)
    s.rect(pot_x, row(2, plinth) - 2, pot_x + 3, row(2, plinth) - 2, TERRE)
    for dx, dy, c in ((0, -3, MOUSSE), (1, -4, HERBE), (2, -5, MOUSSE), (3, -4, HERBE_OMBRE), (2, -3, HERBE),
                      (1, -6, HERBE), (-1, -4, MOUSSE), (4, -5, MOUSSE), (2, -7, JAUNE)):
        s.put(pot_x + dx, row(2, plinth) + dy, c)
    lamba_x = x0 + 80
    stripes = (JAUNE, JAUNE, MAGENTA, CREME, MAGENTA, JAUNE, JAUNE)
    for i, c in enumerate(stripes):
        s.rect(lamba_x + i * 2, rail_top - 1, lamba_x + i * 2 + 1, rail_top + 6 - (i % 2), c)
    s.rect(lamba_x, rail_top + 7, lamba_x + 13, rail_top + 7, LITIERE)
    broom = x0 + 28 + 3
    for k in range(9):
        s.put(broom + k // 4, row(0, plinth) - 2 - k * 2 - 1, BOIS if k > 2 else PAILLE)
        if k <= 2:
            s.put(broom + k // 4 + 1, row(0, plinth) - 2 - k * 2 - 1, PAILLE)

    # Le toit de tôle, à quatre pans : le pan de devant, les deux croupes, et un mince bout du
    # pan de derrière au-dessus du faîtage.
    lx, rx = x0 - overhang, x1 + overhang + 1
    run = (roof_back + 2) / 2.0
    fy = row(-2, eave) + 1
    ridge_y = row(int(run) - 2, eave + rise)
    by = row(roof_back, eave)
    fl, fr = (lx, fy), (rx, fy)
    rl, rr = (lx + run, ridge_y), (rx - run, ridge_y)
    bl, br = (lx, by), (rx, by)
    front = s.poly([fl, fr, rr, rl])
    left = s.poly([fl, rl, bl])
    right = s.poly([fr, br, rr])
    back = s.poly([rl, rr, br, bl])
    s.fill(back, TOLE_OMBRE)
    s.fill(left, TOLE_CLAIR)
    s.fill(right, TOLE_OMBRE)
    s.fill(front, TOLE)
    # Les nervures de la tôle : une colonne claire, une colonne sombre, tous les 4 pixels.
    for x in columns(front):
        k = (x - lx) % 4
        col = front[:, x]
        if k == 0:
            s.a[col, x, :3] = TOLE_CLAIR
        elif k == 3:
            s.a[col, x, :3] = TOLE_OMBRE
    for x in columns(left):
        if (x - lx) % 4 == 0:
            s.a[left[:, x], x, :3] = CIEL
    for x in columns(right):
        if (x - lx) % 4 == 3:
            s.a[right[:, x], x, :3] = NUIT
    # Les raccords des feuilles de tôle (en quinconce), et un peu de rouille.
    for y in range(ridge_y + 5, fy - 1, 7):
        for x in columns(front):
            if front[y, x] and ((x - lx) // 24 + (y // 7)) % 2 == 0:
                s.put(x, y, TOLE_OMBRE)
    for cx, cy in ((x0 + 20, fy - 5), (x0 + 71, fy - 11), (x0 + 103, fy - 4), (x0 + 47, ridge_y + 6)):
        for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1), (0, 2), (1, 3), (0, 4)):
            if front[cy + dy, cx + dx]:
                s.put(cx + dx, cy + dy, LAT_OMBRE if dy < 2 else LAT_POUSSIERE)
    # Le faîtage et les arêtiers : un couvre-joint clair qui prend la lumière.
    s.rect(int(rl[0]), ridge_y - 1, int(rr[0]), ridge_y - 1, CIEL)
    s.rect(int(rl[0]), ridge_y, int(rr[0]), ridge_y, TOLE_CLAIR)
    for t in np.linspace(0, 1, 60):
        x = int(round(fl[0] + (rl[0] - fl[0]) * t))
        y = int(round(fl[1] + (rl[1] - fl[1]) * t))
        s.put(x, y, CIEL)
        x = int(round(fr[0] - 1 + (rr[0] - fr[0]) * t))
        y = int(round(fr[1] + (rr[1] - fr[1]) * t))
        s.put(x, y, TOLE)
    # Le bord du toit : la tôle accroche la lumière, la planche de rive dessous est sombre.
    s.rect(lx, fy - 1, rx - 1, fy - 1, TOLE_CLAIR)
    s.rect(lx, fy, rx - 1, fy, ENCRE)
    s.rect(lx + 1, fy + 1, rx - 2, fy + 1, BOIS)

    s.outline(ENCRE)

    # L'ombre portée, au sol, vers la droite (le soleil est en haut à gauche) : elle couvre le
    # côté de la maison sur toute sa profondeur, son bord est tramé.
    reach = pad - 3
    shadow = s.poly([(rx - 2, row(depth + 3, 0)), (rx + reach - 4, row(depth + 3, 0)),
                     (rx + reach, row(depth - 3, 0)), (rx + reach, base + 1), (rx - 2, base + 1)])
    s.under(shadow, NUIT, SOUFFLE)
    ys, xs = np.mgrid[0:h, 0:w]
    border = shadow & ~(np.roll(shadow, -2, axis=1) & np.roll(shadow, 2, axis=0))
    s.a[border & ((xs + ys) % 2 == 1) & (s.a[:, :, 3] == SOUFFLE)] = 0
    return s, (body, depth)


# --- Les aperçus ---------------------------------------------------------------------------------

def preview(sheet, path, characters=None, scale=4):
    """Le dessin sur un sol de cour, × scale, avec un personnage pour l'échelle."""
    w, h = sheet.w + 40, sheet.h + 24
    ground = Image.new("RGBA", (w, h), (*TERRE_OMBRE, 255))
    for y in range(0, h, 7):
        for x in range((y * 5) % 11, w, 11):
            ground.putpixel((x, y), (*PAILLE, 255))
    ground.alpha_composite(Image.fromarray(sheet.a, "RGBA"), (20, 4))
    if characters:
        atlas_path = os.path.join(characters, "hero_m_local", "hero_m_local_atlas.png")
        if os.path.exists(atlas_path):
            hero = Image.open(atlas_path).convert("RGBA").crop((0, 0, 32, 32))
            ground.alpha_composite(hero, (20 + sheet.w // 2 - 16, 4 + sheet.h - 32 + 14))
    ground.resize((w * scale, h * scale), Image.NEAREST).save(path)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "houses")
    characters = sys.argv[2] if len(sys.argv) > 2 else None
    os.makedirs(out, exist_ok=True)
    footprints = {}
    house, footprint = family_house()
    house.save(os.path.join(out, "prop_family_house.png"))
    footprints["prop_family_house"] = {"footprint": list(footprint), "size": [house.w, house.h]}
    preview(house, os.path.join(out, "_apercu_maison_familiale.png"), characters)
    with open(os.path.join(out, "houses.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"footprints": footprints, "new_colors": {k: "#%02X%02X%02X" % v for k, v in NEW_COLORS.items()}},
                  f, ensure_ascii=False, indent=2)
        f.write("\n")
    print("ok", footprints)


if __name__ == "__main__":
    main()
