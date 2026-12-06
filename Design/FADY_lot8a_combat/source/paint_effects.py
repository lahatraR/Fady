"""Lot 8a : les effets du combat (dossier effects/).

Chaque effet est une planche (les images côte à côte), avec sa cadence et son ancre dans
effects.json. Les images sont à la taille du dessin (le jeu les affiche × 2, comme les
personnages), entre 16 x 16 et 64 x 64 pixels. Lumière en haut à gauche, comme partout.

La traînée du bâton (swing_trail) est calculée à partir des gestes du héros
(paint_hero_combat.py) : elle suit exactement le bout du bâton, image par image, dans des cases
de 64 x 64 à la même ancre que les coups (32, 45).

Usage : python paint_effects.py <dossier game/characters> <dossier de sortie>
"""
import math
import random
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import paint_hero_combat as hero  # noqa: E402
from fx_kit import *  # noqa: E402,F401,F403


# --- hit_spark : l'impact d'un coup (étoile crème et poussière), 4 images ---------------------------

def star_rays(img, cx, cy, long_ray, short_ray, core):
    """Une étoile à quatre grandes branches (crème, effilées) et quatre petites (ocre)."""
    w, h = img.shape[1], img.shape[0]
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        for k in range(1, long_ray + 1):
            x, y = cx + dx * k, cy + dy * k
            put(img, x, y, BLANC if k <= long_ray // 2 else CREME)
            # La branche est épaisse près du cœur, d'un pixel au bout.
            if k <= long_ray // 3:
                put(img, x + dy, y + dx, CREME)
                put(img, x - dy, y - dx, CREME)
    for dx, dy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
        for k in range(1, short_ray + 1):
            put(img, cx + dx * k, cy + dy * k, OCRE)
    for x in range(cx - core, cx + core + 1):
        for y in range(cy - core, cy + core + 1):
            if abs(x - cx) + abs(y - cy) <= core:
                put(img, x, y, BLANC)


def hit_spark():
    size, c = 24, 12
    frames = []
    # 1 : le choc, petit et très blanc.
    f = blank(size, size)
    star_rays(f, c, c, 4, 2, 1)
    frames.append(outline(f))
    # 2 : l'étoile s'ouvre en grand.
    f = blank(size, size)
    star_rays(f, c, c, 9, 4, 1)
    frames.append(outline(f))
    # 3 : les branches se détachent, la poussière part en rond.
    f = blank(size, size)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        for k in range(7, 11):
            put(f, c + dx * k, c + dy * k, CREME)
    for dx, dy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
        put(f, c + dx * 5, c + dy * 5, OCRE)
        put(f, c + dx * 6, c + dy * 6, OCRE)
    f = outline(f)
    # La poussière soulevée : quelques grains de terre, sans contour (ils se fondent dans le sol).
    for a in range(20, 360, 60):
        x, y = angle_point(c, c, a, 6, 4)
        put(f, round(x), round(y) + 3, LAT_CLAIR)
    frames.append(f)
    # 4 : quelques grains qui s'éteignent (sans contour : ils se fondent dans le sol).
    f = blank(size, size)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        put(f, c + dx * 11, c + dy * 11, CREME, VOILE)
    for a in range(50, 360, 60):
        x, y = angle_point(c, c, a, 8, 5)
        put(f, round(x), round(y) + 3, LAT_CLAIR, VOILE)
    frames.append(f)
    return frames, {"cell": [size, size], "anchor": [c, c], "fps": 20, "loop": False,
                    "label": "Un coup qui porte : une étoile crème, puis la poussière"}


# --- guard_spark : une parade réussie (éclat crème et ocre), 4 images --------------------------------

def guard_spark():
    size, c = 24, 12
    frames = []
    # 1 : le bâton arrête le coup : un trait blanc, bordé d'ocre.
    f = blank(size, size)
    for x in range(c - 5, c + 6):
        put(f, x, c, BLANC)
        put(f, x, c - 1, OCRE if abs(x - c) > 2 else CREME)
        put(f, x, c + 1, OCRE if abs(x - c) > 2 else CREME)
    put(f, c, c - 2, CREME)
    put(f, c, c + 2, CREME)
    frames.append(outline(f))
    # 2 : un éventail d'étincelles ocre, le cœur encore blanc.
    fan = (-162, -130, -90, -50, -18)
    f = blank(size, size)
    for x in range(c - 4, c + 5):
        put(f, x, c, BLANC if abs(x - c) < 3 else CREME)
    for a in fan:
        for x, y in line_points(angle_point(c, c, a, 3, 3), angle_point(c, c, a, 7, 6)):
            put(f, x, y, CREME if abs(x - c) + abs(y - c) < 5 else OCRE)
    frames.append(outline(f))
    # 3 : les étincelles filent vers le haut, en tirets ocre.
    f = blank(size, size)
    for a in fan:
        for x, y in line_points(angle_point(c, c, a, 7, 6), angle_point(c, c, a, 9, 8)):
            put(f, x, y, OCRE)
    put(f, c, c, CREME)
    frames.append(outline(f))
    # 4 : il n'en reste que quelques points, voilés.
    f = blank(size, size)
    for a in fan[::2]:
        x, y = angle_point(c, c, a, 11, 10)
        put(f, round(x), round(y), OCRE, VOILE)
    frames.append(f)
    return frames, {"cell": [size, size], "anchor": [c, c], "fps": 20, "loop": False,
                    "label": "Une parade : un trait blanc, un éventail d'étincelles ocre"}


# --- dust_step : la poussière d'une esquive ou d'une charge, 5 images ---------------------------------

def puff(img, cx, cy, r, light=CREME, body=LAT_CLAIR, shade=TERRE_OMBRE, alpha=OPAQUE, thin=None):
    """Une bouffée ronde : claire en haut à gauche, ombrée en bas."""
    h, w = img.shape[:2]
    disc = ellipse_mask(w, h, cx, cy, r, r * 0.8)
    if thin is not None:
        disc &= thin
    lit = disc & ellipse_mask(w, h, cx - r * 0.35, cy - r * 0.35, r * 0.6, r * 0.5)
    low = disc & ~ellipse_mask(w, h, cx, cy - 1, r, r * 0.8)
    img[disc & (img[:, :, 3] == 0)] = (*body, alpha)
    img[low] = (*shade, alpha)
    img[lit] = (*light, alpha)


def dust_step():
    w, h = 24, 16
    cx, ground = 12, 13
    # (décalage x, rayon, montée) de trois bouffées, image par image.
    steps = [
        [(-3, 1.6, 0), (0, 2.0, 0), (3, 1.6, 0)],
        [(-5, 2.4, 1), (0, 2.8, 1), (5, 2.4, 0)],
        [(-7, 2.8, 2), (0, 3.2, 2), (7, 2.8, 1)],
        [(-8, 2.8, 3), (0, 3.0, 3), (8, 2.6, 2)],
        [(-9, 2.2, 4), (1, 2.4, 4), (9, 2.0, 3)],
    ]
    frames = []
    for i, puffs in enumerate(steps):
        f = blank(w, h)
        thin = None
        if i == 3:
            thin = checker(w, h)
        elif i == 4:
            thin = sparse(w, h)
        for dx, r, rise in puffs:
            puff(f, cx + dx, ground - r * 0.6 - rise, r, thin=thin,
                 alpha=OPAQUE if i < 3 else VOILE)
        frames.append(f)
    return frames, {"cell": [w, h], "anchor": [cx, ground], "fps": 14, "loop": False,
                    "label": "La poussière d'une esquive, d'un sabot, d'une charge"}


# --- hasina_rise : la lumière ocre du hasina qui monte autour du héros, 6 images, en boucle ----------

def hasina_rise():
    w, h = 32, 48
    cx, feet = 16, 44
    n = 6
    rng = random.Random(8)
    # Les grains de lumière : une colonne x, une phase, une couleur. Ils montent d'un cran par image
    # et reviennent en bas : la boucle est sans couture.
    motes = [(cx + dx, p, col) for dx, p, col in (
        (-9, 0, OR_PALE), (-6, 3, OR_PALE), (-3, 1, CREME), (0, 4, OR_PALE), (3, 2, OR_PALE), (6, 5, CREME),
        (9, 3, OR_PALE), (-8, 5, CREME), (8, 1, CREME), (1, 0, CREME))]
    frames = []
    for i in range(n):
        f = blank(w, h)
        # Au sol, un anneau de lumière qui respire (plus large une image sur deux).
        breathe = 0.5 * (1 + math.sin(2 * math.pi * i / n))
        rx = 10 + breathe
        glow = ellipse_mask(w, h, cx, feet - 1, rx, rx * 0.36)
        inner = ellipse_mask(w, h, cx, feet - 1, rx - 3, (rx - 3) * 0.36)
        f[glow & checker(w, h, i) & ~inner] = (*OCRE, VOILE)
        f[ring_mask(w, h, cx, feet - 1, rx, rx * 0.36) & checker(w, h, i + 1)] = (*OR_PALE, OPAQUE)
        f[inner & sparse(w, h, i)] = (*OR_PALE, SOUFFLE)
        # Les grains qui montent : longs de deux pixels en bas, d'un pixel en haut.
        for x, phase, color in motes:
            k = (phase + i) % n
            y = feet - 4 - k * 6 - (x % 3)
            # Les grains s'éloignent du corps en montant, et s'éteignent en haut.
            x2 = x + (1 if x > cx else -1) * (k // 3)
            alpha = OPAQUE if k < 4 else VOILE
            put(f, x2, y, color, alpha)
            if k < 3:
                put(f, x2, y + 1, OCRE, OPAQUE)
                put(f, x2, y + 2, OCRE, SOUFFLE)
            if k == 2:
                # Une petite croix qui scintille.
                put(f, x2 - 1, y, OR_PALE, VOILE)
                put(f, x2 + 1, y, OR_PALE, VOILE)
                put(f, x2, y - 1, BLANC, OPAQUE)
        rng.random()
        frames.append(f)
    return frames, {"cell": [w, h], "anchor": [cx, feet], "fps": 10, "loop": True,
                    "label": "Le hasina : la lumière ocre qui monte autour du héros"}


# --- kabary_wave : les ondes de la parole (anneaux crème et ocre qui s'élargissent), 6 images --------

def kabary_wave():
    w, h = 48, 32
    cx, cy = 24, 16
    frames = []
    for i in range(6):
        f = blank(w, h)
        # Deux anneaux : le plus jeune en crème, l'aîné en ocre ; ils s'éteignent en s'élargissant.
        for age in (i, i - 2, i - 4):
            if age < 0:
                continue
            color = CREME if age < 2 else OCRE
            rx = 5 + age * 4
            if rx > 23:
                continue
            ring = ring_mask(w, h, cx, cy, rx, rx * 0.55, 1.0 if age > 1 else 2.0)
            if age >= 4:
                ring &= sparse(w, h, age)
            elif age >= 2:
                ring &= checker(w, h, age)
            f[ring] = (*color, OPAQUE if age < 3 else VOILE)
        frames.append(f)
    return frames, {"cell": [w, h], "anchor": [cx, cy], "fps": 10, "loop": False,
                    "label": "Le kabary : les ondes de la parole"}


# --- offering_glow : l'offrande acceptée (lueur douce, fumée légère), 6 images ----------------------

def offering_glow():
    w, h = 32, 32
    cx, base = 16, 26
    glow_size = [3, 6, 8, 8, 7, 5]
    frames = []
    for i in range(6):
        f = blank(w, h)
        r = glow_size[i]
        halo = ellipse_mask(w, h, cx, base - 2, r, r * 0.7)
        core = ellipse_mask(w, h, cx, base - 2, r * 0.5, r * 0.35)
        fade = checker(w, h, i) if i < 4 else sparse(w, h, i)
        f[halo & fade & ~core] = (*OCRE, SOUFFLE)
        f[ring_mask(w, h, cx, base - 2, r, r * 0.7) & checker(w, h, i + 1)] = (*OR_PALE, VOILE)
        f[core] = (*OR_PALE, VOILE if i < 4 else SOUFFLE)
        # Deux filets de fumée claire qui montent en ondulant, chacun de son côté.
        for side, phase in ((-1, 0.0), (1, 1.7)):
            top = min(i, 4) * 4 + 2
            for k in range(top):
                y = base - 4 - k
                x = cx + side * 3 + round(side * 0.4 * k / 3 + 1.0 * math.sin(k / 2.5 + phase + i * 0.6))
                old = k < (i - 3) * 4  # le bas du filet se dissipe à la fin
                if old:
                    continue
                color = CREME if k < top - 3 else GRIS
                put(f, x, y, color, VOILE if k % 3 else SOUFFLE)
        # Une petite étoile au sommet quand la lueur est à son plus fort.
        if i in (2, 3):
            sy = base - 14 - i
            for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
                put(f, cx + dx, sy + dy, BLANC if (dx, dy) == (0, 0) else OR_PALE)
        frames.append(f)
    return frames, {"cell": [w, h], "anchor": [cx, base], "fps": 8, "loop": False,
                    "label": "L'offrande acceptée : une lueur douce, un filet de fumée"}


# --- appease : un esprit apaisé, brume puis papillons qui s'envolent, 8 images -----------------------

def butterfly(img, x, y, open_wings, color):
    """Un papillon de nuit de 5 x 3 : le corps d'encre, deux ailes (ouvertes ou fermées)."""
    put(img, x, y, ENCRE)
    put(img, x, y + 1, ENCRE)
    if open_wings:
        for dx in (-2, -1, 1, 2):
            put(img, x + dx, y, color)
        put(img, x - 1, y + 1, color)
        put(img, x + 1, y + 1, color)
        put(img, x - 2, y - 1, BLANC)
        put(img, x + 2, y - 1, BLANC)
    else:
        put(img, x - 1, y - 1, color)
        put(img, x + 1, y - 1, color)
        put(img, x - 1, y, color)
        put(img, x + 1, y, color)


def appease():
    w, h = 48, 48
    cx, base = 24, 40
    frames = []
    # La brume : des bouffées qui gonflent, montent et s'amincissent.
    mist = [(-5, -6, 4), (3, -8, 5), (-1, -13, 4), (6, -14, 3), (-6, -16, 3)]
    # Les papillons : départ dans la brume, puis une courbe vers le haut.
    flies = [(-4, -12, -1.2, -3.2, CREME), (3, -14, 1.4, -3.6, OCRE), (0, -17, 0.2, -4.2, CREME)]
    for i in range(8):
        f = blank(w, h)
        if i < 6:
            grow = min(i, 3) * 1.0
            rise = i * 1.5
            thin = None if i < 2 else (checker(w, h, i) if i < 4 else sparse(w, h, i))
            for dx, dy, r in mist:
                m = ellipse_mask(w, h, cx + dx, base + dy - rise, r + grow, (r + grow) * 0.75)
                lit = ellipse_mask(w, h, cx + dx - 1, base + dy - rise - 1, r + grow - 1, (r + grow - 1) * 0.7)
                if thin is not None:
                    m &= thin
                    lit &= thin
                f[m & (f[:, :, 3] == 0)] = (*GRIS, VOILE)
                f[lit] = (*BLANC, VOILE)
        if i >= 3:
            t = i - 3
            for x0, y0, vx, vy, color in flies:
                x = cx + x0 + round(vx * t + math.sin(t * 1.3 + x0) * 1.5)
                y = base + y0 + round(vy * t)
                butterfly(f, x, y, (t + x0) % 2 == 0, color)
        frames.append(f)
    return frames, {"cell": [w, h], "anchor": [cx, base], "fps": 8, "loop": False,
                    "label": "Un esprit apaisé : une brume qui se dissipe, des papillons qui s'envolent"}


# --- fady_broken : un fady brisé (éclair et cercle rouge fady), 6 images -----------------------------

def bolt_points(cx, top, bottom):
    """Un éclair : de longues diagonales et de courts crochets en retour, comme un vrai éclair."""
    rel = [(1, 0), (-3, 7), (1, 8), (-2, 15), (3, 16), (-1, 24), (2, 25), (0, 33)]
    scale = (bottom - top) / 33.0
    return [(cx + dx, top + round(dy * scale)) for dx, dy in rel]


def fady_broken():
    w, h = 48, 48
    cx, base = 24, 40
    pts = bolt_points(cx, 1, base - 2)
    frames = []
    for i in range(6):
        f = blank(w, h)
        # L'éclair : blanc au cœur, rouge fady autour (images 1 à 3, il s'efface par le haut).
        if i < 3:
            start = [0, 0, len(pts) // 2][i]
            for a, b in zip(pts[start:], pts[start + 1:]):
                for x, y in line_points(a, b):
                    put(f, x, y, BLANC)
                    put_under(f, x + 1, y, FADY)
                    if i == 1:
                        put_under(f, x - 1, y, FADY)
            if i == 1:
                # Le point d'impact : un éclat blanc.
                for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, -1), (2, 0), (-2, 0)):
                    put(f, cx + dx, base - 2 + dy, BLANC)
        # Le cercle rouge au sol, qui s'élargit et se brise.
        radius = [0, 5, 10, 14, 17, 19][i]
        if radius:
            ring = ring_mask(w, h, cx, base - 1, radius, radius * 0.4, 2.0 if i < 4 else 1.0)
            if i == 4:
                ys, xs = np.mgrid[0:h, 0:w]
                ring &= ((np.degrees(np.arctan2(ys - base + 1, xs - cx)) + 360) % 40) < 26
            elif i == 5:
                ring &= sparse(w, h, 1)
            f[ring] = (*FADY, OPAQUE if i < 5 else VOILE)
        # Des éclats rouges qui sautent hors du cercle.
        if i in (3, 4):
            for a in (200, 250, 290, 340):
                x, y = angle_point(cx, base - 1, a, radius + 2 + (i - 3) * 2, (radius + 2) * 0.45 + (i - 3) * 2)
                put(f, round(x), round(y) - (i - 3) * 2, FADY)
        f = outline(f, FADY_SOMBRE) if i < 4 else f
        frames.append(f)
    return frames, {"cell": [w, h], "anchor": [cx, base], "fps": 12, "loop": False,
                    "label": "Un fady brisé : un éclair, un cercle rouge fady"}


# --- tody_shadow : la colère du monde (ombres qui rampent au sol), 6 images, en boucle, à répéter en X -

def tody_shadow():
    w, h = 64, 16
    n = 6
    frames = []
    xs = np.arange(w)
    # Trois doigts d'ombre par bande : ils s'allongent et se retirent, chacun à son rythme.
    fingers = [(9, 0.0, 7), (31, 2.1, 9), (50, 4.0, 6)]
    for i in range(n):
        f = blank(w, h)
        t = i / n
        # Le gros de l'ombre : des bosses douces, périodiques sur 64 pixels (sans couture en X).
        height = 3.5 + 1.5 * np.sin(2 * math.pi * (xs / w * 2 + t)) + 1.0 * np.sin(2 * math.pi * (xs / w * 3 - t))
        tops = [h - max(1, round(v)) for v in height]
        for x0, phase, reach in fingers:
            grow = 0.5 + 0.5 * math.sin(2 * math.pi * t + phase)
            length = round(2 + reach * grow)
            lean = round(1.5 * math.sin(2 * math.pi * t + phase + 1.0))
            for k in range(length):
                y = h - 3 - k
                x = (x0 + round(lean * k / max(length, 1))) % w
                # Large à la base, fin au bout.
                width = 4 if k < length / 3 else (2 if k < length * 2 / 3 else 1)
                for dx in range(-(width // 2), width - width // 2):
                    xx = (x + dx) % w
                    tops[xx] = min(tops[xx], y)
            # Le bout du doigt se recourbe.
            tip_y = h - 3 - length
            tx = (x0 + lean + (1 if lean >= 0 else -1)) % w
            if 0 <= tip_y < h:
                f[tip_y, tx] = (*ENCRE, VOILE)
        for x in range(w):
            for y in range(tops[x], h):
                depth = y - tops[x]
                if depth == 0:
                    f[y, x] = (*SOUS_BOIS, VOILE if (x + y + i) % 2 else SOUFFLE)
                else:
                    f[y, x] = (*ENCRE, VOILE)
        frames.append(f)
    return frames, {"cell": [w, h], "anchor": [0, h], "fps": 6, "loop": True, "tile_x": True,
                    "label": "La colère du monde : des ombres qui rampent au sol (à répéter en X)"}


# --- sikidy_reveal : des graines qui s'alignent au-dessus d'un ennemi, 8 images ----------------------

SEED_DARK = BOIS
SEED = (176, 104, 52)  # entre bois clair et latérite : la couleur des graines du lot 7 (icon_seed)


def seed(img, x, y, lit=False):
    put(img, x, y, OR_PALE if lit else SEED)
    put(img, x + 1, y, SEED if lit else SEED_DARK)


def sikidy_reveal():
    w, h = 32, 24
    cx, base = 16, 22
    # Une figure du sikidy : quatre rangs d'une ou deux graines (de haut en bas).
    figure = [2, 1, 2, 2]
    targets = []
    for r, count in enumerate(figure):
        y = 4 + r * 4
        targets += [(cx - 1, y)] if count == 1 else [(cx - 4, y), (cx + 2, y)]
    rng = random.Random(16)
    starts = [(rng.randint(2, w - 4), rng.randint(8, h - 4)) for _ in targets]
    frames = []
    for i in range(8):
        f = blank(w, h)
        t = min(i / 4.0, 1.0)
        ease = 1 - (1 - t) ** 2
        for (sx, sy), (tx, ty) in zip(starts, targets):
            x = round(sx + (tx - sx) * ease)
            y = round(sy + (ty - sy) * ease)
            seed(f, x, y, lit=i in (5, 6))
        f = outline(f)
        if i >= 5:
            # La figure brille : un anneau d'ocre tramé et une lueur légère autour des graines.
            r = 9 + (i == 6)
            glow = ellipse_mask(w, h, cx, 9.5, r, r) & sparse(w, h, i) & (f[:, :, 3] == 0)
            f[glow] = (*OR_PALE, SOUFFLE)
            if i < 7:
                f[ring_mask(w, h, cx, 9.5, r, r) & checker(w, h, i) & (f[:, :, 3] == 0)] = (*OCRE, OPAQUE)
        frames.append(f)
    return frames, {"cell": [w, h], "anchor": [cx, base], "fps": 10, "loop": False,
                    "label": "Le sikidy révèle : des graines qui s'alignent en figure"}


# --- faint_stars : le héros sonné (petits points qui tournent), 4 images, en boucle ------------------

def faint_stars():
    w, h = 24, 12
    cx, cy = 12, 6
    frames = []
    for i in range(4):
        f = blank(w, h)
        back = blank(w, h)
        for s in range(3):
            # Un tiers de tour en quatre images : trois étoiles identiques, la boucle tombe juste.
            a = 360.0 * (s / 3.0 + i / 12.0)
            x, y = angle_point(cx, cy, a, 8, 3)
            x, y = round(x), round(y)
            if math.sin(math.radians(a)) < -0.2:
                # Derrière la tête : une étoile plus petite (un point).
                put(back, x, y, CREME)
            else:
                for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
                    put(f, x + dx, y + dy, OCRE if (dx, dy) == (0, 0) else CREME)
        f = outline(f)
        back = outline(back)
        for y in range(h):
            for x in range(w):
                if f[y, x, 3] == 0 and back[y, x, 3]:
                    f[y, x] = back[y, x]
        frames.append(f)
    return frames, {"cell": [w, h], "anchor": [cx, cy], "fps": 8, "loop": True,
                    "label": "Sonné : trois petites étoiles qui tournent"}


# --- swing_trail : la traînée du bâton, une par coup et par direction --------------------------------

def crescent(cell, outer, inner, faded=False):
    """Le croissant entre la courbe du bout du bâton (outer) et une courbe plus près de la main
    (inner), en pixels opaques : le bord extérieur blanc, une bande crème pleine, puis un tramage
    crème vers la main (un voile transparent paraîtrait verdâtre sur l'herbe). faded : tout en
    tramage léger (la traînée qui s'éteint)."""
    f = blank(cell, cell)
    body = polygon_mask(cell, cell, list(outer) + list(reversed(inner)))
    mid = [(o[0] + (i[0] - o[0]) * 0.4, o[1] + (i[1] - o[1]) * 0.4) for o, i in zip(outer, inner)]
    band = polygon_mask(cell, cell, list(outer) + list(reversed(mid)))
    edge = np.zeros_like(body)
    for a, b in zip(outer, outer[1:]):
        for x, y in line_points((math.floor(a[0]), math.floor(a[1])), (math.floor(b[0]), math.floor(b[1]))):
            if 0 <= x < cell and 0 <= y < cell:
                edge[y, x] = True
    if faded:
        f[(body | edge) & sparse(cell, cell, 1)] = (*CREME, OPAQUE)
        return f
    f[body & ~band & checker(cell, cell)] = (*CREME, OPAQUE)
    f[band] = (*CREME, OPAQUE)
    f[edge] = (*BLANC, OPAQUE)
    return f


def tip_path(grip0, grip1, a0, a1, reach0, reach1, flat, inner_ratio=0.55, steps=14):
    outer, inner = [], []
    for s in range(steps + 1):
        t = s / steps
        gx = grip0[0] + (grip1[0] - grip0[0]) * t
        gy = grip0[1] + (grip1[1] - grip0[1]) * t
        a = math.radians(a0 + (a1 - a0) * t)
        r = reach0 + (reach1 - reach0) * t
        ux, uy = math.cos(a), math.sin(a) * flat
        outer.append((gx + ux * r + 0.5, gy + uy * r + 0.5))
        # Le croissant est fin au début du geste et large au bout : il « pousse » vers le bâton.
        ri = r * (1.0 - (1.0 - inner_ratio) * t)
        inner.append((gx + ux * ri + 0.5, gy + uy * ri + 0.5))
    return outer, inner


def swing_grips(lot, facing, name):
    """La main et l'angle du bâton à chaque image d'un coup (comme paint_hero_combat.swing)."""
    out = []
    for rel, reach, lunge, bend in hero.SWINGS[name]:
        d = hero.toward(facing, lunge)
        grip = lot.hand("idle", facing, 0)
        grip = hero.shifted(grip, (bend, 0) if facing == "right" else (0, bend))
        grip = hero.shifted(hero.shifted(grip, (hero.OFF, hero.OFF)), d)
        out.append((grip, hero.FACING[facing] + rel, reach))
    return out


def trail_swing(lot, facing, name):
    poses = swing_grips(lot, facing, name)
    cell = hero.BIG
    frames = [blank(cell, cell)]
    for k in range(1, len(poses)):
        (g0, a0, r0), (g1, a1, r1) = poses[k - 1], poses[k]
        if k == len(poses) - 1:
            # La fin du geste : il ne reste que la traînée du coup précédent, qui s'éteint.
            (gp, ap, rp) = poses[k - 2]
            outer, inner = tip_path(gp, g0, ap, a0, rp, r0, hero.FLAT, 0.75)
            frames.append(crescent(cell, outer, inner, faded=True))
            continue
        outer, inner = tip_path(g0, g1, a0, a1, r0, r1, hero.FLAT)
        f = crescent(cell, outer, inner)
        if k >= 2:
            # Le morceau d'avant reste un instant, tramé.
            (gp, ap, rp) = poses[k - 2]
            o2, i2 = tip_path(gp, g0, ap, a0, rp, r0, hero.FLAT, 0.7)
            old = crescent(cell, o2, i2, faded=True)
            mask = (old[:, :, 3] > 0) & (f[:, :, 3] == 0)
            f[mask] = old[mask]
        frames.append(f)
    return frames


def trail_overhead(lot, facing):
    """Le 3e coup : rien pendant que le bâton se lève, puis une traînée qui s'abat devant."""
    cell = hero.BIG
    mirrored_hand = facing == "down"
    raise_angles = {"down": [-100, -92], "right": [-80, -108], "up": [-80, -95]}[facing]
    grip_up = hero.shifted(lot.hand("wave", facing, 2, "staff", mirrored_hand), (hero.OFF, hero.OFF))
    a_up = raise_angles[1]
    tip_up = (grip_up[0] + math.cos(math.radians(a_up)) * 14, grip_up[1] + math.sin(math.radians(a_up)) * 14)
    grip = lot.hand("idle", facing, 0)
    strikes = []
    for lunge, bend, reach in ((2, 1, 20), (2, 2, 18), (1, 1, 16)):
        g = hero.shifted(grip, (0, bend) if facing != "right" else (1, bend - 1))
        g = hero.shifted(hero.shifted(g, hero.toward(facing, 2)), hero.toward(facing, lunge))
        g = hero.shifted(g, (hero.OFF, hero.OFF))
        a = hero.FACING[facing] + (24 if facing == "up" else 0)
        strikes.append((g, a, reach))
    frames = [blank(cell, cell), blank(cell, cell)]
    g1, a1, r1 = strikes[0]
    if facing == "right":
        outer, inner = tip_path(grip_up, g1, a_up, a1, 14, r1, 0.85, 0.5, 18)
    else:
        # De face et de dos, le bâton s'abat dans la profondeur : une bande presque droite.
        tip_down = (g1[0] + math.cos(math.radians(a1)) * r1 * 0.7, g1[1] + math.sin(math.radians(a1)) * r1 * 0.7)
        outer, inner = [], []
        for s in range(13):
            t = s / 12
            x = tip_up[0] + (tip_down[0] - tip_up[0]) * t
            y = tip_up[1] + (tip_down[1] - tip_up[1]) * t
            width = 0.5 + 1.5 * t
            outer.append((x + width + 0.5, y + 0.5))
            inner.append((x - width + 0.5, y + 0.5))
    frames.append(crescent(cell, outer, inner))
    # Image 4 : la traînée reste un instant, tramée.
    frames.append(crescent(cell, outer, inner, faded=True))
    frames.append(blank(cell, cell))
    frames.append(blank(cell, cell))
    return frames


def swing_trail(characters: Path):
    lot = hero.Lot3(characters, "hero_m_local")
    rows, animations = [], {}
    for name in ("attack_1", "attack_2", "attack_3"):
        drawn = {}
        for facing in ("down", "right", "up"):
            drawn[facing] = trail_overhead(lot, facing) if name == "attack_3" else trail_swing(lot, facing, name)
        drawn["left"] = [mirrored(img) for img in drawn["right"]]
        entry_rows = {}
        for facing in hero.DIRECTIONS:
            entry_rows[facing] = len(rows)
            rows.append(drawn[facing])
        fps = hero.ANIMATIONS[name][1]
        animations[name] = {"frames": len(drawn["down"]), "fps": fps, "loop": False, "rows": entry_rows}
    cell = hero.BIG
    columns = max(len(r) for r in rows)
    atlas = np.zeros((cell * len(rows), cell * columns, 4), np.uint8)
    for r, frames in enumerate(rows):
        for c, img in enumerate(frames):
            atlas[r * cell:(r + 1) * cell, c * cell:(c + 1) * cell] = img
    meta = {"cell": [cell, cell], "anchor": list(hero.BIG_ANCHOR), "animations": animations,
            "label": "La traînée du bâton : une par coup et par direction (même case que les coups du héros)"}
    return atlas, meta


# --- Tout ensemble ---------------------------------------------------------------------------------

EFFECTS = {
    "hit_spark": hit_spark,
    "guard_spark": guard_spark,
    "dust_step": dust_step,
    "hasina_rise": hasina_rise,
    "kabary_wave": kabary_wave,
    "offering_glow": offering_glow,
    "appease": appease,
    "fady_broken": fady_broken,
    "tody_shadow": tody_shadow,
    "sikidy_reveal": sikidy_reveal,
    "faint_stars": faint_stars,
}


def preview(sheets: dict, data: dict, trail_atlas: np.ndarray, out: Path, scale: int = 4):
    """Une planche lisible : chaque effet sur trois fonds (herbe, terre, nuit), × scale."""
    backgrounds = [HERBE, LAT_POUSSIERE, NUIT]
    rows = []
    for name, frames in sheets.items():
        cw, ch = data["effects"][name]["cell"]
        row = Image.new("RGBA", (cw * len(frames) * 3 + 16, ch), (60, 60, 56, 255))
        for b, color in enumerate(backgrounds):
            for i, f in enumerate(frames):
                row.alpha_composite(on_background(f, color), ((b * len(frames) + i) * cw + b * 8, 0))
        rows.append(row)
    width = max(r.width for r in rows)
    height = sum(r.height + 4 for r in rows)
    sheet = Image.new("RGBA", (width, height), (60, 60, 56, 255))
    y = 0
    for r in rows:
        sheet.alpha_composite(r, (0, y))
        y += r.height + 4
    sheet.resize((sheet.width * scale // 2, sheet.height * scale // 2), Image.NEAREST).save(out / "_planche_effets.png")
    trail = on_background(trail_atlas, HERBE)
    trail.resize((trail.width * 2, trail.height * 2), Image.NEAREST).save(out / "_planche_swing_trail.png")


def demo_with_hero(characters: Path, trail_atlas: np.ndarray, trail_meta: dict, out: Path, scale: int = 4):
    """Le héros qui frappe, avec sa traînée par-dessus (pour vérifier qu'elles tombent juste)."""
    key = "hero_m_local"
    atlas = np.array(Image.open(characters / key / f"{key}_attack_atlas.png").convert("RGBA"))
    data = hero.json.loads((characters / key / f"{key}_combat.json").read_text(encoding="utf-8"))
    cell = hero.BIG
    frames, durations = [], []
    for name in ("attack_1", "attack_2", "attack_3"):
        a = data["animations"][name]
        t = trail_meta["animations"][name]
        for c in range(a["frames"]):
            canvas = Image.new("RGBA", (cell * 4, cell), (*HERBE, 255))
            for i, facing in enumerate(hero.DIRECTIONS):
                r = a["rows"][facing]
                body = atlas[r * cell:(r + 1) * cell, c * cell:(c + 1) * cell]
                tr = t["rows"][facing]
                streak = trail_atlas[tr * cell:(tr + 1) * cell, c * cell:(c + 1) * cell]
                canvas.alpha_composite(Image.fromarray(body), (i * cell, 0))
                canvas.alpha_composite(Image.fromarray(streak), (i * cell, 0))
            frames.append(canvas.convert("RGB").resize((cell * 4 * scale, cell * scale), Image.NEAREST))
            durations.append(int(1000 / a["fps"]) + (250 if c == a["frames"] - 1 else 0))
    frames[0].save(out / "_demo_swing_trail.gif", save_all=True, append_images=frames[1:], duration=durations, loop=0)
    # Une image fixe : chaque coup, chaque direction, toutes les images (pour la relecture).
    rows = []
    for name in ("attack_1", "attack_2", "attack_3"):
        a = data["animations"][name]
        t = trail_meta["animations"][name]
        for facing in ("down", "right", "up"):
            row = Image.new("RGBA", (cell * 6, cell), (*HERBE, 255))
            for c in range(a["frames"]):
                r, tr = a["rows"][facing], t["rows"][facing]
                row.alpha_composite(Image.fromarray(atlas[r * cell:(r + 1) * cell, c * cell:(c + 1) * cell]), (c * cell, 0))
                row.alpha_composite(Image.fromarray(trail_atlas[tr * cell:(tr + 1) * cell, c * cell:(c + 1) * cell]), (c * cell, 0))
            rows.append(row)
    sheet = Image.new("RGBA", (cell * 6, cell * len(rows)), (*HERBE, 255))
    for i, row in enumerate(rows):
        sheet.alpha_composite(row, (0, i * cell))
    sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST).save(out / "_apercu_coups_et_trainees.png")


def demo_effects(sheets: dict, data: dict, out: Path, scale: int = 4):
    """Un GIF : chaque effet joué à sa cadence, sur l'herbe."""
    frames, durations = [], []
    size = 64
    for name, imgs in sheets.items():
        meta = data["effects"][name]
        repeat = 3 if meta["loop"] else 1
        cw, ch = meta["cell"]
        for k in range(len(imgs) * repeat):
            canvas = Image.new("RGBA", (size * 2, size), (*HERBE, 255))
            img = imgs[k % len(imgs)]
            if meta.get("tile_x"):
                for x in range(0, size * 2, cw):
                    canvas.alpha_composite(Image.fromarray(img), (x, size - ch))
            else:
                canvas.alpha_composite(Image.fromarray(img), (size - meta["anchor"][0], size * 3 // 4 - meta["anchor"][1] + 8))
            frames.append(canvas.convert("RGB").resize((size * 2 * scale, size * scale), Image.NEAREST))
            durations.append(int(1000 / meta["fps"]) + (300 if k == len(imgs) * repeat - 1 else 0))
    frames[0].save(out / "_demo_effets.gif", save_all=True, append_images=frames[1:], duration=durations, loop=0)


def main(characters: Path, out: Path):
    out.mkdir(parents=True, exist_ok=True)
    data = {"display_scale": 2, "effects": {}}
    sheets = {}
    for name, fn in EFFECTS.items():
        frames, meta = fn()
        sheets[name] = frames
        meta["frames"] = len(frames)
        meta["file"] = f"fx_{name}.png"
        data["effects"][name] = meta
        save(strip(frames), out / meta["file"])
        print(name, len(frames), "images", meta["cell"])
    trail_atlas, trail_meta = swing_trail(characters)
    trail_meta["file"] = "fx_swing_trail.png"
    data["swing_trail"] = trail_meta
    save(trail_atlas, out / trail_meta["file"])
    write_json(data, out / "effects.json")
    preview(sheets, data, trail_atlas, out)
    demo_effects(sheets, data, out)
    demo_with_hero(characters, trail_atlas, trail_meta, out)
    print("swing_trail", trail_atlas.shape)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
