"""Lot 10a : le kit de végétation (forêt humide de l'Est et village), en taille native.

Chaque plante est un PNG transparent recadré au plus juste, posé par le milieu de son bord du bas
(comme les accessoires du lot 5). Le soleil vient d'en haut à gauche ; l'ombre portée est dessinée
dessous, en demi-transparence, vers le bas à droite.

Usage : python paint_vegetation.py <dossier de sortie>
"""
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fady_paint import (  # noqa: E402
    BOIS, CENDRE, EUCALYPTUS, FADY, FORET, GRIS, HERBE, HERBE_OMBRE, HERBE_SOLEIL, JAUNE, MOUSSE,
    PAILLE, PEAU1, PEAU3, PROFOND, RIZ, SOUS_BOIS, ENCRE, BLANC, OCRE, LITIERE, darker, lighter,
)

LEAF_RAMP = [SOUS_BOIS, PROFOND, HERBE_OMBRE, FORET, MOUSSE, HERBE, RIZ, HERBE_SOLEIL]
DARK_LEAF_RAMP = [SOUS_BOIS, SOUS_BOIS, PROFOND, HERBE_OMBRE, FORET, MOUSSE, HERBE, RIZ]
SHADOW = (16, 44, 36, 110)
LIGHT = np.array([-0.55, -0.7, 0.45])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


class Sprite:
    def __init__(self, w, h, seed):
        self.w, self.h = w, h
        self.px = np.zeros((h, w, 4), dtype=np.uint8)
        self.rng = np.random.default_rng(seed)

    def put(self, x, y, c, alpha=255):
        x, y = int(x), int(y)
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[y, x, :3] = c[:3]
            self.px[y, x, 3] = alpha

    def put_if_empty(self, x, y, c, alpha=255):
        x, y = int(x), int(y)
        if 0 <= x < self.w and 0 <= y < self.h and self.px[y, x, 3] == 0:
            self.put(x, y, c, alpha)

    def shadow(self, cx, cy, rx, ry):
        """L'ombre portée au sol, vers le bas à droite, sous tout le reste."""
        for y in range(int(cy - ry - 1), int(cy + ry + 2)):
            for x in range(int(cx - rx - 1), int(cx + rx + 2)):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                    self.put_if_empty(x, y, SHADOW[:3], SHADOW[3])

    def canopy(self, cx, cy, rx, ry, blobs, rmin, rmax, ramp=LEAF_RAMP, outline=True):
        """Un feuillage en boules de feuilles, chacune éclairée en haut à gauche ; l'ensemble
        plus sombre en bas à droite. Contour sombre en bas à droite, adouci en haut à gauche."""
        pts = []
        for i in range(blobs):
            a = self.rng.uniform(0, 2 * math.pi)
            r = math.sqrt(self.rng.uniform(0, 1))
            br = self.rng.uniform(rmin, rmax)
            pts.append((cx + math.cos(a) * r * (rx - br), cy + math.sin(a) * r * (ry - br), br))
        pts.sort(key=lambda p: -(p[0] * 0.4 + p[1]))
        mask = np.zeros((self.h, self.w), dtype=bool)
        n = len(ramp)
        for bx, by, br in pts:
            overall = ((bx - cx) / rx) * 0.35 + ((by - cy) / ry) * 0.6
            for y in range(int(by - br - 1), int(by + br + 2)):
                for x in range(int(bx - br - 1), int(bx + br + 2)):
                    if not (0 <= x < self.w and 0 <= y < self.h):
                        continue
                    dx, dy = (x - bx) / br, (y - by) / br
                    d2 = dx * dx + dy * dy
                    if d2 > 1:
                        continue
                    nz = math.sqrt(1 - d2)
                    lit = dx * LIGHT[0] + dy * LIGHT[1] + nz * LIGHT[2] - overall
                    level = (lit + 0.45) * 3.0
                    idx = 1 + int(np.clip(level, 0, n - 2))
                    self.put(x, y, ramp[idx])
                    mask[y, x] = True
        # Quelques feuilles claires isolées sur le haut (des reflets), quelques trous sombres.
        ys, xs = np.nonzero(mask)
        for k in range(len(xs) // 140):
            i = int(self.rng.integers(0, len(xs)))
            x, y = xs[i], ys[i]
            if (x - cx) / rx + (y - cy) / ry < -0.4:
                self.put(x, y, ramp[-1])
                self.put(x + 1, y, ramp[-2])
        if outline:
            for y in range(self.h):
                for x in range(self.w):
                    if mask[y, x]:
                        continue
                    below_right = (y > 0 and mask[y - 1, x]) or (x > 0 and mask[y, x - 1])
                    above_left = (y < self.h - 1 and mask[y + 1, x]) or (x < self.w - 1 and mask[y, x + 1])
                    if below_right:
                        self.put(x, y, ramp[0])
        return mask

    def trunk(self, cx, top, bottom, width, flare=0, roots=0):
        """Un tronc éclairé à gauche, qui s'évase au pied (contreforts des arbres de la forêt)."""
        for y in range(top, bottom + 1):
            t = (y - top) / max(bottom - top, 1)
            w = width + flare * (t ** 3)
            x0 = int(round(cx - w / 2))
            x1 = int(round(cx + w / 2))
            for x in range(x0, x1 + 1):
                u = (x - x0) / max(x1 - x0, 1)
                c = PEAU3 if u < 0.25 else (BOIS if u < 0.7 else PEAU1)
                if (y * 7 + x * 3) % 11 == 0 and 0.2 < u < 0.85:
                    c = PEAU1  # l'écorce
                if x == x1:
                    c = ENCRE
                self.put(x, y, c)
        for i in range(roots):
            a = math.pi * (0.1 + 0.8 * (i + 0.5) / roots)
            x, y = float(cx), float(bottom)
            for t in range(int(width * 0.9)):
                x -= math.cos(a)
                y += 0.25
                self.put(x, y, BOIS if t < width / 2 else PEAU1)
                self.put(x + 1, y + 1, ENCRE)

    def save(self, path):
        # Recadré au plus juste.
        alpha = self.px[:, :, 3]
        ys, xs = np.nonzero(alpha)
        img = Image.fromarray(self.px, "RGBA").crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))
        img.save(path)
        return img


def rainforest_big(seed):
    s = Sprite(84, 96, seed)
    s.shadow(52, 90, 30, 6)
    s.trunk(40, 48, 90, 7, flare=14, roots=5)
    # quelques branches sous le feuillage
    for bx, by, ex, ey in [(40, 58, 26, 46), (41, 56, 56, 44)]:
        for t in np.linspace(0, 1, 16):
            s.put(bx + (ex - bx) * t, by + (ey - by) * t, PEAU1)
            s.put(bx + (ex - bx) * t, by + (ey - by) * t + 1, ENCRE)
    s.canopy(41, 30, 40, 29, 46, 6, 9)
    return s


def rainforest_mid(seed):
    s = Sprite(60, 72, seed)
    s.shadow(36, 67, 20, 5)
    s.trunk(28, 36, 67, 5, flare=8, roots=4)
    s.canopy(29, 22, 28, 21, 30, 5, 7)
    return s


def mango(seed):
    s = Sprite(62, 60, seed)
    s.shadow(36, 55, 24, 5)
    s.trunk(30, 34, 55, 6, flare=4, roots=2)
    s.canopy(31, 23, 30, 22, 40, 5, 7, ramp=DARK_LEAF_RAMP)
    return s


def bush(seed, w=24, h=18, flowers=None):
    s = Sprite(w + 8, h + 6, seed)
    s.shadow(w / 2 + 5, h + 1, w / 2 - 1, 3)
    mask = s.canopy(w / 2 + 2, h / 2 + 1, w / 2, h / 2, 9, 3.5, 5)
    if flowers:
        ys, xs = np.nonzero(mask)
        for k in range(len(xs) // 22):
            i = int(s.rng.integers(0, len(xs)))
            s.put(xs[i], ys[i], flowers)
            s.put(xs[i], ys[i] + 1, darker(flowers))
    return s


def fern_clump(seed):
    s = Sprite(36, 22, seed)
    s.shadow(20, 19, 12, 2.5)
    cx, cy = 17, 19
    for i in range(11):
        a = math.pi * (0.92 + 1.16 * i / 10)  # de gauche à droite, vers le haut
        length = 11 + (5 if 3 <= i <= 7 else 0) + int(s.rng.integers(-1, 2))
        for t in range(1, length):
            x = cx + math.cos(a) * t
            y = cy + math.sin(a) * t * 0.75 + (t / length) ** 2 * 3
            lit = math.cos(a) * -0.6 + 0.4
            col = HERBE if lit > 0.5 else (MOUSSE if lit > 0.1 else FORET)
            s.put(x, y, col)
            if t % 2 == 0 and t < length - 1:  # les folioles
                s.put(x + math.sin(a), y - math.cos(a) * 0.6, lighter(col) if lit > 0.3 else col)
    s.put(cx, cy, HERBE_OMBRE)
    return s


def tall_grass(seed):
    s = Sprite(16, 14, seed)
    s.shadow(9, 12, 5, 1.5)
    for i in range(7):
        x0 = 3 + i * 1.6 + s.rng.uniform(-0.5, 0.5)
        h = int(s.rng.integers(6, 12))
        lean = s.rng.uniform(-0.25, 0.25)
        col = [HERBE, RIZ, MOUSSE, EUCALYPTUS][i % 4]
        for t in range(h):
            s.put(x0 + lean * t, 12 - t, col if t < h - 2 else lighter(col))
    return s


def bamboo(seed):
    s = Sprite(34, 70, seed)
    s.shadow(20, 66, 13, 3)
    stems = [(10, 64, 6), (15, 66, 2), (20, 65, 0), (25, 64, 4)]
    for x0, foot, top in stems:
        lean = s.rng.uniform(-0.08, 0.08)
        for y in range(top + 8, foot + 1):
            x = x0 + lean * (foot - y)
            s.put(x, y, RIZ)
            s.put(x + 1, y, EUCALYPTUS)
            s.put(x + 2, y, HERBE_OMBRE)
            if (foot - y) % 9 == 0:  # les nœuds
                s.put(x, y, PAILLE)
                s.put(x + 1, y, PAILLE)
                s.put(x + 2, y, BOIS)
    # Le feuillage léger en haut, en touffes fines.
    for k in range(5):
        s.canopy(int(s.rng.integers(8, 27)), int(s.rng.integers(6, 30)), 7, 6, 4, 2.5, 3.5)
    return s


def banana(seed):
    s = Sprite(40, 44, seed)
    s.shadow(24, 40, 12, 3)
    for y in range(22, 41):  # le faux tronc
        for x in range(18, 22):
            s.put(x, y, MOUSSE if x == 18 else (HERBE_OMBRE if x < 21 else PROFOND))
    for i, a in enumerate([math.pi * 1.08, math.pi * 1.32, math.pi * 1.6, math.pi * 1.86, math.pi * 1.45]):
        length = 17 + (i % 3) * 2
        sx, sy = 20, 23
        for t in np.linspace(0, 1, 30):
            cx = sx + math.cos(a) * length * t
            cy = sy + math.sin(a) * length * t * 0.8 + (t ** 2) * 6  # la feuille retombe
            w = 4.6 * math.sin(math.pi * min(t * 1.1, 1))
            nx, ny = -math.sin(a), math.cos(a)
            for u in np.linspace(-w, w, 7):
                x, y = cx + nx * u, cy + ny * u
                col = RIZ if u * (1 if math.cos(a) < 0 else -1) < 0 else HERBE
                if t > 0.85:
                    col = HERBE_SOLEIL if u < 0 else RIZ
                if i == 4 and t > 0.55:
                    col = PAILLE if u < 0 else LITIERE  # une vieille feuille qui sèche
                s.put(x, y, col)
            s.put(cx, cy, MOUSSE)  # la nervure
    return s


def sapling(seed):
    s = Sprite(20, 26, seed)
    s.shadow(12, 23, 6, 1.5)
    for y in range(12, 24):
        s.put(9, y, BOIS)
        s.put(10, y, PEAU1)
    s.canopy(10, 9, 9, 8, 6, 3, 4.5)
    return s


def rock_moss(seed):
    s = Sprite(20, 14, seed)
    s.shadow(12, 11, 8, 2)
    for y in range(2, 12):
        for x in range(2, 18):
            v = ((x - 9.5) / 8) ** 2 + ((y - 7) / 5) ** 2
            if v <= 1:
                lit = (x - 9.5) / 8 * -0.5 + (y - 7) / 5 * -0.7
                col = GRIS if lit > 0.3 else (CENDRE if lit > -0.35 else (79, 95, 112))
                if y < 6 and (x + y) % 3 != 0 and lit > 0.0:
                    col = MOUSSE if y < 5 else HERBE_OMBRE  # la mousse sur le dessus
                s.put(x, y, col)
    return s


PLANTS = {
    "tree_rainforest_big_a": lambda: rainforest_big(1),
    "tree_rainforest_big_b": lambda: rainforest_big(2),
    "tree_rainforest_mid_a": lambda: rainforest_mid(3),
    "tree_rainforest_mid_b": lambda: rainforest_mid(4),
    "tree_mango_a": lambda: mango(5),
    "tree_mango_b": lambda: mango(6),
    "bush_a": lambda: bush(7),
    "bush_b": lambda: bush(8, 28, 20),
    "bush_flowers": lambda: bush(9, 22, 16, flowers=JAUNE),
    "bush_berries": lambda: bush(10, 20, 15, flowers=FADY),
    "fern_clump_a": lambda: fern_clump(11),
    "fern_clump_b": lambda: fern_clump(12),
    "tall_grass_a": lambda: tall_grass(13),
    "tall_grass_b": lambda: tall_grass(14),
    "bamboo": lambda: bamboo(15),
    "banana": lambda: banana(16),
    "sapling": lambda: sapling(17),
    "rock_moss": lambda: rock_moss(18),
}


def main(out: Path):
    out.mkdir(parents=True, exist_ok=True)
    sheet = []
    for name, make in PLANTS.items():
        img = make().save(out / f"{name}.png")
        sheet.append((name, img))
    # Une planche pour regarder le tout, sur le vert du sol, x4.
    pad = 6
    width = sum(i.width + pad for _, i in sheet) + pad
    height = max(i.height for _, i in sheet) + pad * 2
    board = Image.new("RGBA", (width, height), (96, 146, 62, 255))
    x = pad
    for _, img in sheet:
        board.alpha_composite(img, (x, height - pad - img.height))
        x += img.width + pad
    board.resize((width * 3, height * 3), Image.NEAREST).save(out / "_planche_vegetation_x3.png")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
