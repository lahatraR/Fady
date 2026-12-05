"""FADY lot 8b — adversaires du chapitre 1 (forêt de l'Est, Atsinanana).
Dessin procédural en pixel art, palette 28. left = miroir de right ; ce qui flotte ou vole n'a que left/right."""
import sys, math, random
sys.path.insert(0, '/home/claude/fady/lot1'); sys.path.insert(0, '/home/claude/fady/lot8')
from PIL import Image, ImageDraw
import numpy as np
from pal28 import hx, SHADE, LIGHT

def C(k, a=255): return hx(k) + (a,)
def sh(k): return SHADE.get(k, k)
def li(k): return LIGHT.get(k, k)
SHADOW = (42, 26, 20, 90)


class S:
    def __init__(s, w, h): s.im = Image.new('RGBA', (w, h)); s.d = ImageDraw.Draw(s.im); s.w, s.h = w, h
    def r(s, x0, y0, x1, y1, k): s.d.rectangle((x0, y0, x1, y1), fill=C(k))
    def e(s, x0, y0, x1, y1, k): s.d.ellipse((x0, y0, x1, y1), fill=C(k))
    def p(s, pts, k): s.d.polygon(pts, fill=C(k))
    def l(s, pts, k, w=1): s.d.line(pts, fill=C(k), width=w)
    def px(s, x, y, k):
        if 0 <= x < s.w and 0 <= y < s.h: s.d.point((round(x), round(y)), fill=C(k))


def outline(im, k='encre'):
    a = np.array(im); al = a[..., 3] > 0; o = np.zeros_like(al)
    o[:, 1:] |= al[:, :-1]; o[:, :-1] |= al[:, 1:]; o[1:, :] |= al[:-1, :]; o[:-1, :] |= al[1:, :]; o &= ~al
    a[o] = C(k); return Image.fromarray(a, 'RGBA')


def with_shadow(im, cx, cy, rx, ry):
    o = Image.new('RGBA', im.size); ImageDraw.Draw(o).ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=SHADOW); o.alpha_composite(im); return o


def recolor(im, mapping):
    a = np.array(im); out = a.copy()
    for src, dst in mapping.items():
        m = (a[..., 0] == hx(src)[0]) & (a[..., 1] == hx(src)[1]) & (a[..., 2] == hx(src)[2]) & (a[..., 3] == 255)
        out[m] = C(dst)
    return Image.fromarray(out, 'RGBA')


# ═════════ ANGATRA — esprit errant, brume pâle (32 × 48, ancre 16,45, flotte : left/right) ═════════
def angatra(d, anim, f):
    s = S(32, 48); rng = random.Random(f * 7 + len(anim))
    bob = round(math.sin(f * math.pi / 2)) if anim in ('idle', 'move') else 0
    lean = {'move': 2, 'attack': 2 if f >= 1 else 0, 'hurt': -2}.get(anim, 0)
    puff = anim == 'telegraph'; grow = f if puff else 0
    fade = (f / 7) if anim == 'appeased' else 0
    top = 8 + bob - (grow // 2)
    # corps : une goutte de brume aux bords tramés (pas de contour : bords flous)
    for y in range(top, 40):
        t = (y - top) / (40 - top)
        if t < .22: half = 4.2 * math.sqrt(max(0, 1 - ((t - .11) / .11) ** 2)) + .5
        elif t < .28: half = 3
        else: half = 3 + 6 * math.sin(min(1, (t - .28) / .72 * 1.4) * math.pi * .62)
        half += grow * .4 if puff else 0
        cx = 16 + lean * t * 0 + (lean * (1 - t))
        for x in range(int(cx - half - 1), int(cx + half + 2)):
            dd = abs(x - cx) / max(1, half)
            if dd > 1.15: continue
            if fade and rng.random() < fade * 1.1: continue
            edge = dd > .8 or y > 34
            if edge and (x + y + f) % 2: continue
            k = 'blanc' if dd < .4 and (y < top + 6 or (y < top + 16 and dd < .3)) else ('gris' if dd < .8 else 'ciel')
            if y > 33 and (x + f) % 3 == 0: continue
            s.px(x, y, k)
    # bas effiloché qui ondule
    for i in range(5):
        x = 10 + i * 3 + round(math.sin(f + i)); y0 = 36 + (i % 2)
        if not fade or rng.random() > fade: s.l([(x, y0), (x + (1 if i % 2 else -1), y0 + 3 + (f + i) % 2)], 'gris')
    # yeux qui luisent doucement
    if fade < .6:
        ex = 16 + lean - 2; ey = top + 3
        glow = 'jaune' if puff and f >= 3 else 'ciel'
        if d == 'right': s.px(ex + 2, ey, glow); s.px(ex + 4, ey, glow); s.px(ex + 2, ey + 1, 'eau'); s.px(ex + 4, ey + 1, 'eau')
        if anim == 'attack' and f in (1, 2):
            for k_ in range(3): s.px(ex + 6 + k_, ey + 3, 'blanc')
        if anim == 'hurt' and f == 1: s.px(ex + 2, ey, 'blanc'); s.px(ex + 4, ey, 'blanc')
    im = s.im
    if anim == 'hurt' and f == 0: im = recolor(im, {'blanc': 'ciel', 'gris': 'eau'})
    return with_shadow(im, 16, 45, 7 - (2 if fade > .5 else 0), 1)


ANGATRA = dict(size=(32, 48), anchor=(16, 45), dirs=['left', 'right'], fn=angatra, kind='spirit',
               anims=[('idle', 4, 6, True), ('move', 4, 8, True), ('telegraph', 6, 10, False), ('attack', 4, 10, False), ('hurt', 3, 12, False), ('appeased', 8, 8, False)],
               active={'attack': [1, 2]}, reach=10)


def cold_mist(f):
    """Projectile de l'angatra : souffle de brume froide (16 × 16, 4 images en boucle)."""
    s = S(16, 16); rng = random.Random(f)
    for i in range(22):
        a = rng.random() * 6.28; r = rng.random() * (5 + f % 2)
        x = 8 + r * math.cos(a) + (f - 1.5); y = 8 + r * .7 * math.sin(a)
        s.px(x, y, 'blanc' if r < 3 else ('ciel' if i % 2 else 'gris'))
    s.px(8 + f % 2, 7, 'blanc'); s.px(9, 8, 'blanc')
    return s.im


# ═════════ LOLO — petites lueurs (16 × 16, ancre 8,14, vole : left/right) ═════════
def lolo(d, anim, f):
    s = S(16, 16)
    if anim == 'appeased' and f >= 2:          # devient papillon de nuit
        t = f - 2; x, y = 8 + t, 8 - t * 1.2; op = (t % 2) == 0
        s.px(x, y, 'encre'); s.px(x, y + 1, 'encre')
        for dx in (-2, -1, 1, 2):
            s.px(x + dx, y - (1 if abs(dx) == 2 and op else 0), 'paille' if abs(dx) == 1 else 'cendre')
            if op: s.px(x + dx, y + 1, 'cendre')
        if t < 2: s.px(x - 3, y + 2, 'jaune')
        return s.im
    bob = [0, -1, 0, 1][f % 4]
    cx, cy = 8, 7 + bob
    r = {'telegraph': 2 + f // 2, 'attack': 2, 'hurt': 2, 'appeased': 3 - f}.get(anim, 2)
    if anim == 'move' or anim == 'attack':
        L = 3 if anim == 'move' else 6
        for i in range(1, L): s.px(cx - i, cy + (i % 2 if anim == 'move' else 0), 'ocre' if i < 3 else 'terre')
    for y in range(cy - r - 2, cy + r + 3):
        for x in range(cx - r - 2, cx + r + 3):
            dd = math.dist((x, y), (cx, cy))
            if dd <= r * .6: s.px(x, y, 'creme' if anim != 'hurt' or f else 'blanc')
            elif dd <= r: s.px(x, y, 'jaune')
            elif dd <= r + 1.5 and (x + y + f) % 2 == 0: s.px(x, y, 'ocre')
    if anim == 'telegraph' and f >= 2:
        for a in range(0, 360, 90): s.px(cx + round((r + 3) * math.cos(math.radians(a + f * 20))), cy + round((r + 3) * math.sin(math.radians(a + f * 20))), 'jaune')
    s.d.ellipse((5, 13, 10, 14), fill=(42, 26, 20, 50))
    return s.im


LOLO = dict(size=(16, 16), anchor=(8, 14), dirs=['left', 'right'], fn=lolo, kind='spirit',
            anims=[('idle', 4, 10, True), ('move', 4, 12, True), ('telegraph', 4, 10, False), ('attack', 3, 14, False), ('hurt', 2, 12, False), ('appeased', 6, 8, False)],
            active={'attack': [0, 1, 2]}, reach=4)


# ═════════ KALANORO — petit être de la forêt (32 × 32, ancre 16,29, 4 directions) ═════════
def kalanoro(d, anim, f):
    """Petit être (≈ 20 px), cheveux très longs jusqu'aux pieds, pieds tournés vers l'arrière, pagne de feuilles."""
    s = S(32, 32); skin = 'peau3'; hair = 'nuit'; hair2 = 'jean'; leaf = 'riz'; leaf2 = 'foret'
    run = anim in ('move', 'flee'); crouch = 2 if anim in ('telegraph', 'hide') else 0
    hop = [0, -2, -1, 0, -2, -1][f % 6] if run else ([0, 0, -1, -1][f % 4] if anim == 'idle' else 0)
    y0 = 9 + crouch + hop                       # haut de la tête
    sway = [0, 1, 0, -1][f % 4] - (2 if run and d == 'right' else 0)
    if d == 'right':
        # cheveux derrière le corps, du sommet jusqu'aux talons
        s.p([(12, y0), (16, y0 - 1), (15, y0 + 6), (13, y0 + 10), (11 + sway, 28), (9 + sway, 28), (10, y0 + 6)], hair)
        s.l([(10, y0 + 5), (8 + sway, 27)], hair2); s.l([(12, y0 + 8), (10 + sway, 27)], hair2)
        lp = [(0, 0), (2, -1), (0, 0), (-2, -1), (0, 0), (2, -1)][f % 6] if run else (0, 0)
        for i, fx in enumerate((14 + lp[0], 17 - lp[0])):
            fy = 27 + (lp[1] if i == 0 else 0)
            s.l([(fx, y0 + 13), (fx, fy)], skin, 2)
            s.r(fx - 3, fy, fx + 1, fy + 1, skin)                 # orteils vers l'arrière, talon devant
        s.r(13, y0 + 7, 19, y0 + 13, skin)                          # torse
        s.p([(12, y0 + 11), (20, y0 + 11), (21, y0 + 15), (11, y0 + 15)], leaf); s.l([(12, y0 + 15), (20, y0 + 15)], leaf2)
        s.e(13, y0, 20, y0 + 7, skin); s.r(13, y0, 17, y0 + 2, hair)  # tête, frange
        s.px(18, y0 + 3, 'jaune'); s.px(19, y0 + 5, 'encre')
        if anim == 'attack': s.l([(17, y0 + 8), (23 - f, y0 + 2 - (2 if f == 1 else 0))], skin, 2)
        elif anim == 'telegraph': s.l([(15, y0 + 8), (11 - f % 2, y0 + 3)], skin, 2)
        elif anim == 'steal': s.l([(17, y0 + 8), (24 - abs(2 - f) * 2, y0 + 10)], skin, 2)
        else: s.l([(17, y0 + 8), (18 + (1 if run and f % 2 else 0), y0 + 13)], skin, 2)
    elif d == 'down':
        a = (f % 2) if run else 0
        s.p([(11, y0), (20, y0), (21, y0 + 6), (22 + sway, 28), (20 + sway, 28), (19, y0 + 7), (12, y0 + 7), (11 + sway, 28), (9 + sway, 28), (10, y0 + 6)], hair)   # deux mèches
        s.l([(10, y0 + 5), (9 + sway, 27)], hair2); s.l([(21, y0 + 5), (22 + sway, 27)], hair2)
        for x in (14, 17): s.l([(x, y0 + 13), (x, 27 - (a if x == 14 else 1 - a))], skin, 2); s.px(x, 28, skin)   # talons devant
        s.r(13, y0 + 7, 18, y0 + 13, skin)
        s.p([(12, y0 + 11), (19, y0 + 11), (20, y0 + 15), (11, y0 + 15)], leaf); s.l([(11, y0 + 15), (20, y0 + 15)], leaf2)
        s.e(12, y0, 19, y0 + 7, skin); s.r(12, y0, 19, y0 + 1, hair)
        s.px(14, y0 + 4, 'encre'); s.px(17, y0 + 4, 'encre'); s.px(14, y0 + 3, 'jaune'); s.px(17, y0 + 3, 'jaune'); s.px(15, y0 + 6, 'encre'); s.px(16, y0 + 6, 'encre')
        if anim in ('attack', 'telegraph'): s.l([(19, y0 + 8), (23, y0 + 2 + (f if anim == 'attack' else 0))], skin, 2)
        elif anim == 'steal': s.l([(19, y0 + 8), (21, y0 + 13)], skin, 2)
    else:
        a = (f % 2) if run else 0
        for x in (14, 17): s.l([(x, y0 + 13), (x, 27 - (a if x == 14 else 1 - a))], skin, 2); s.r(x, 28, x + 1, 29, skin)
        s.p([(11, y0 + 1), (20, y0 + 1), (22 + sway, 28), (9 + sway, 28)], hair)
        for x in (12, 15, 18): s.l([(x, y0 + 3), (x + sway, 27)], hair2)
        s.e(12, y0 - 1, 19, y0 + 5, hair)
    im = outline(s.im)
    if anim == 'hurt' and f == 0: im = recolor(im, {skin: 'blanc'})
    if anim == 'flee' and f >= 3:            # il plonge dans les buissons
        im = im.copy(); ImageDraw.Draw(im).rectangle((0, 22 - (f - 3) * 7, 31, 31), fill=(0, 0, 0, 0))
    if anim == 'hide':                       # il se ramasse, prêt à se fondre dans le buisson
        im = im.copy(); ImageDraw.Draw(im).rectangle((0, 30 - f * 3, 31, 31), fill=(0, 0, 0, 0)) if f >= 2 else None
    return with_shadow(im, 16, 29, 5, 1)


KALANORO = dict(size=(32, 32), anchor=(16, 29), dirs=['down', 'left', 'right', 'up'], fn=kalanoro, kind='creature',
                anims=[('idle', 4, 6, True), ('move', 6, 12, True), ('telegraph', 5, 10, False), ('attack', 3, 12, False), ('hurt', 3, 12, False),
                       ('flee', 6, 12, False), ('hide', 4, 8, False), ('steal', 4, 10, False)],
                active={'attack': [1]}, reach=6)


def seed_proj(f):
    s = S(8, 8); x, y = 3 + (f % 2), 3
    s.e(x - 1, y - 1, x + 2, y + 2, 'encre'); s.e(x, y, x + 1, y + 1, 'bois'); s.px(x, y, 'paille'); return s.im


# ═════════ SANGLIER SAUVAGE (32 × 32, ancre 16,29, 4 directions) ═════════
def boar(d, anim, f):
    s = S(32, 32); col = 'bois'; dk = sh('bois'); bristle = 'encre'
    charge = anim == 'attack'; scrape = anim == 'telegraph'; run = anim in ('move', 'flee') or charge
    lean = 2 if charge else 0
    if d == 'right':
        legs = [(9, 0), (12, 0), (19, 0), (22, 0)]
        if run:
            o = [2, -2, -2, 2] if f % 2 else [-2, 2, 2, -2]
            if charge: o = [3, -3, -3, 3] if f % 2 else [-3, 3, 3, -3]
            legs = [(x + q, 0) for (x, _), q in zip(legs, o)]
        for i, (x, _) in enumerate(legs):
            lift = 2 if (scrape and i == 3 and f % 2 == 0) else 0
            xx = x + (3 if scrape and i == 3 and f % 2 == 0 else 0)
            s.r(xx, 20 - lift, xx + 1, 27 - lift, dk if i % 2 else col)
        hy = 14 + (2 if scrape or charge else 0)
        s.e(6, 12, 25, 24, col); s.e(8, 18, 24, 24, dk)
        for x in range(9, 22, 2): s.l([(x, 11 + (x % 3 == 0)), (x + 1, 13)], bristle)     # crête de soies
        s.p([(21, hy - 2), (29 + lean, hy + 3), (29 + lean, hy + 6), (21, hy + 7)], col); s.r(28 + lean, hy + 3, 30 + lean, hy + 6, 'peau1')
        s.px(27 + lean, hy + 7, 'creme'); s.px(28 + lean, hy + 6, 'creme')                    # défense
        s.px(24, hy, 'encre'); s.p([(22, hy - 2), (23, hy - 5), (25, hy - 2)], dk)
        s.l([(6, 15), (4, 13 - (f % 2))], col)
        if anim == 'flee': s.l([(6, 15), (5, 10)], col, 1)                                   # queue dressée
    elif d == 'down':
        a = (f % 2) if run else 0
        for x, o in ((11, a), (19, 1 - a if run else 0)): s.r(x, 21, x + 2, 27 - o, dk)
        s.e(8, 9, 24, 25, col); s.e(10, 20, 22, 25, dk)
        hy = 10 + (3 if scrape or charge else 0)
        s.e(11, hy, 21, hy + 10, col); s.r(13, hy + 7, 19, hy + 10, 'peau1'); s.px(15, hy + 8, 'encre'); s.px(17, hy + 8, 'encre')
        s.px(12, hy + 4, 'encre'); s.px(20, hy + 4, 'encre'); s.px(12, hy + 9, 'creme'); s.px(20, hy + 9, 'creme')
        s.p([(10, hy), (12, hy - 3), (13, hy + 1)], dk); s.p([(22, hy), (20, hy - 3), (19, hy + 1)], dk)
        if scrape and f % 2 == 0: s.r(19, 26, 21, 27, dk)
    else:
        a = (f % 2) if run else 0
        for x, o in ((11, a), (19, 1 - a if run else 0)): s.r(x, 21, x + 2, 27 - o, dk)
        s.e(8, 8, 24, 25, col); s.e(10, 20, 22, 25, dk)
        for y in range(9, 22, 2): s.l([(15, y), (17, y + 1)], bristle)
        s.l([(16, 24), (16 + (1 if f % 2 else -1), 27 if anim != 'flee' else 22)], col)
    im = outline(s.im)
    if anim == 'hurt' and f == 0: im = recolor(im, {col: 'creme', dk: 'taxi'})
    return with_shadow(im, 16, 28, 9, 2)


BOAR = dict(size=(32, 32), anchor=(16, 29), dirs=['down', 'left', 'right', 'up'], fn=boar, kind='creature',
            anims=[('idle', 4, 4, True), ('move', 4, 8, True), ('telegraph', 6, 12, False), ('attack', 4, 14, True), ('hurt', 3, 12, False), ('flee', 6, 14, True)],
            active={'attack': [0, 1, 2, 3]}, reach=4)
