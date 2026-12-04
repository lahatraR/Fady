"""FADY lot 4 — animaux, 4 directions (down / right / up ; left = miroir de right)."""
import sys
sys.path.insert(0, '/home/claude/fady/lot2'); sys.path.insert(0, '/home/claude/fady/lot1')
from PIL import Image, ImageDraw
from kit import Small, c, sh, li, outline, pad
import numpy as np


def shadow_under(img, cx, cy, rx, ry):
    o = Image.new('RGBA', img.size); d = ImageDraw.Draw(o)
    d.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=(42, 26, 20, 90))
    o.alpha_composite(img); return o


def cell(img, w, h, ax, ay, foot):
    """place l'image dans une case w×h, pieds (foot) à l'ancre (ax, ay)."""
    out = Image.new('RGBA', (w, h)); out.alpha_composite(img, (ax - foot[0], ay - foot[1])); return out


# ───────── poule / canard ─────────
def bird_like(kind, d, f, col, anim):
    s = Small(16, 16); beak = 'ocre'
    legy = 13
    if kind == 'duck': beak = 'ocre'
    if d == 'right':
        head_low = anim == 'peck' and f in (1, 2)
        s.e(3, 6, 11, 12, col); s.e(4, 9, 10, 12, sh(col))
        if kind == 'chicken': s.p([(2, 8), (1, 3), (5, 6)], sh(col))
        else: s.p([(2, 9), (0, 7), (4, 8)], col)
        if anim == 'swim':
            s.l([(1, 12), (13, 12)], 'ciel'); s.l([(3, 13), (11, 13)], 'eau')
        else:
            l1, l2 = ((5, 8), (8, 6))[f % 2] if anim == 'walk' else (6, 8)
            s.l([(l1, 12), (l1 - (1 if anim == 'walk' and f % 2 else 0), legy)], 'ocre'); s.l([(l2, 12), (l2, legy)], 'ocre')
        hx, hy = (11, 8) if head_low else (10, 3)
        s.e(hx, hy, hx + 4, hy + 4, col)
        if kind == 'chicken': s.r(hx + 1, hy - 1, hx + 2, hy, 'fady'); s.px(hx + 3, hy + 4, 'fady')
        s.r(hx + 4, hy + 2, hx + 5 + (1 if kind == 'duck' else 0), hy + 2 + (1 if kind == 'duck' else 0), beak); s.px(hx + 3, hy + 1, 'encre')
    elif d == 'down':
        s.e(4, 6, 11, 12, col); s.e(5, 9, 10, 12, sh(col))
        head_low = anim == 'peck' and f in (1, 2)
        hy = 6 if head_low else 2
        s.e(5, hy, 10, hy + 5, col)
        if kind == 'chicken': s.r(7, hy - 1, 8, hy, 'fady'); s.px(7, hy + 5, 'fady')
        s.r(7, hy + 3, 8, hy + 4 + (1 if kind == 'duck' else 0), beak); s.px(6, hy + 2, 'encre'); s.px(9, hy + 2, 'encre')
        if anim == 'swim': s.l([(2, 12), (13, 12)], 'ciel')
        else:
            a, b = (0, 1) if (anim == 'walk' and f % 2) else (1, 0)
            s.l([(6, 12), (6, legy - a)], 'ocre'); s.l([(9, 12), (9, legy - b)], 'ocre')
    else:
        s.e(4, 5, 11, 12, col); s.e(5, 9, 10, 12, sh(col))
        if kind == 'chicken': s.p([(6, 6), (8, 1), (10, 6)], sh(col))
        s.e(6, 3, 9, 7, col)
        if kind == 'chicken': s.r(7, 2, 8, 3, 'fady')
        if anim == 'swim': s.l([(2, 12), (13, 12)], 'ciel')
        else:
            a, b = (0, 1) if (anim == 'walk' and f % 2) else (1, 0)
            s.l([(6, 12), (6, legy - a)], 'ocre'); s.l([(9, 12), (9, legy - b)], 'ocre')
    im = s.done()
    return shadow_under(im, 8, 14, 5, 1)


# ───────── chien / chat ─────────
def quad_small(kind, d, f, col, anim):
    W_, H_ = (24, 20) if kind == 'dog' else (20, 18)
    s = Small(W_, H_); S = sh(col)
    if kind == 'dog':
        if d == 'right':
            sit = anim == 'sit'
            if sit:
                s.e(3, 6, 12, 15, col); s.r(10, 8, 12, 15, col); s.r(4, 13, 9, 15, S)
                hx, hy = 10, 1
            else:
                lp = [(4, 6), (6, 4), (14, 16), (16, 14)][f % 4] if anim == 'walk' else (5, 15)
                for x in (4 + (lp[0] - 4 if anim == 'walk' else 0), 15 + (lp[1] - 15 if anim == 'walk' and False else 0)):
                    pass
                legs = [(4, 15), (6, 15), (13, 15), (15, 15)]
                if anim == 'walk':
                    sh_ = [1, -1, -1, 1] if f % 2 else [-1, 1, 1, -1]
                    legs = [(x + o, y) for (x, y), o in zip(legs, sh_)]
                for (x, y) in legs: s.r(x, 10, x + 1, y, S if x in (6, 7, 15, 16) else col)
                s.r(3, 6, 16, 11, col); s.r(3, 10, 16, 11, S); s.r(3, 6, 16, 6, li(col))
                hx, hy = 14, 1 + (1 if anim == 'bark' and f % 2 else 0)
            tail = [(3, 7), (0, 3 if f % 2 else 4)]
            s.l(tail, col, 2)
            s.r(hx, hy + 2, hx + 6, hy + 7, col); s.r(hx + 5, hy + 4, hx + 8, hy + 7, col); s.px(hx + 8, hy + 4, 'encre')
            s.r(hx + 1, hy, hx + 2, hy + 3, S); s.px(hx + 4, hy + 3, 'encre')
            if anim == 'bark' and f % 2: s.r(hx + 6, hy + 7, hx + 8, hy + 8, 'laterite')
        elif d == 'down':
            sit = anim == 'sit'
            s.e(6, 7, 17, 16 if not sit else 17, col); s.r(7, 13, 16, 16, S)
            a = 1 if (anim == 'walk' and f % 2) else 0
            s.r(8, 14, 9, 17 - a, col); s.r(14, 14, 15, 17 - (1 - a if anim == 'walk' else 0), col)
            hy = 1 + (1 if anim == 'bark' and f % 2 else 0)
            s.e(7, hy, 16, hy + 9, col); s.r(6, hy, 8, hy + 4, S); s.r(15, hy, 17, hy + 4, S)
            s.px(9, hy + 4, 'encre'); s.px(14, hy + 4, 'encre'); s.r(11, hy + 6, 12, hy + 7, 'encre')
            if anim == 'bark' and f % 2: s.r(10, hy + 8, 13, hy + 9, 'laterite')
        else:
            s.e(6, 4, 17, 15, col); s.r(7, 11, 16, 15, S)
            a = 1 if (anim == 'walk' and f % 2) else 0
            s.r(8, 14, 9, 17 - a, col); s.r(14, 14, 15, 17 - (1 - a if anim == 'walk' else 0), col)
            s.l([(12, 5), (12 + (2 if f % 2 else -2), 0)], col, 2); s.e(8, 1, 15, 7, col); s.r(7, 1, 9, 4, S); s.r(14, 1, 16, 4, S)
    else:  # chat
        if d == 'right':
            if anim == 'sit':
                s.e(4, 6, 11, 15, col); s.e(8, 1, 14, 7, col); s.p([(9, 2), (9, 0), (11, 2)], col); s.p([(12, 2), (13, 0), (14, 3)], col)
                s.px(12, 4, 'encre'); s.l([(4, 14), (1, 12 - f % 2), (2, 9)], col, 2)
            else:
                legs = [(5, 14), (7, 14), (12, 14), (14, 14)]
                if anim == 'walk':
                    o = [1, -1, -1, 1] if f % 2 else [-1, 1, 1, -1]
                    legs = [(x + q, y) for (x, y), q in zip(legs, o)]
                for x, y in legs: s.l([(x, 10), (x, y)], S)
                s.e(4, 7, 15, 12, col); s.e(12, 3, 18, 9, col); s.p([(13, 4), (13, 1), (15, 3)], col); s.p([(16, 3), (17, 1), (18, 4)], col)
                s.px(16, 6, 'encre'); s.l([(4, 9), (1, 5), (2, 2 + f % 2)], col, 2)
        elif d == 'down':
            s.e(5, 7, 14, 15, col); s.e(5, 2, 14, 10, col); s.p([(5, 4), (6, 0), (8, 3)], col); s.p([(11, 3), (13, 0), (14, 4)], col)
            s.px(8, 6, 'encre'); s.px(11, 6, 'encre'); s.px(9, 8, 'fady')
            if anim == 'walk': s.r(6 + f % 2, 14, 7 + f % 2, 16, S); s.r(12 - f % 2, 14, 13 - f % 2, 16, S)
        else:
            s.e(5, 5, 14, 15, col); s.e(6, 1, 13, 8, col); s.p([(6, 3), (7, 0), (9, 2)], col); s.p([(10, 2), (12, 0), (13, 3)], col)
            s.l([(10, 14), (12, 10 - f % 2), (11, 6)], S, 2)
    im = s.done()
    return shadow_under(im, im.size[0] // 2, im.size[1] - 3, im.size[0] // 3, 1)


# ───────── zébu ─────────
def zebu4(d, f, col, anim, yoke=False):
    s = Small(46, 38); S = sh(col); L_ = li(col)
    if d == 'right':
        legs = [(8, 0), (12, 0), (28, 0), (32, 0)]
        if anim in ('walk', 'pull'):
            o = [2, -2, -2, 2] if f % 2 else [-2, 2, 2, -2]
            o = [v if f in (1, 3) else v // 2 for v in o]
            legs = [(x + q, 0) for (x, _), q in zip(legs, o)]
        for i, (x, _) in enumerate(legs): s.r(x, 22, x + 2, 34, S if i in (1, 3) else col); s.r(x, 33, x + 2, 34, 'encre')
        s.e(5, 10, 37, 26, col); s.r(7, 12, 34, 13, L_); s.e(7, 20, 35, 26, S)
        s.e(10, 4, 20, 14, col); s.e(11, 4, 18, 8, L_)                        # bosse
        hl = anim == 'graze' and f in (1, 2, 3)
        hx, hy = (34, 22) if hl else (33, 9)
        s.e(hx, hy, hx + 10, hy + 9, col); s.r(hx + 7, hy + 4, hx + 10, hy + 9, S); s.px(hx + 6, hy + 3, 'encre')
        s.l([(hx + 2, hy + 1), (hx, hy - 5), (hx + 2, hy - 8)], 'creme', 2)
        s.l([(hx + 7, hy + 1), (hx + 9, hy - 5), (hx + 7, hy - 8)], 'creme', 2)
        s.r(33, 16, 36, 24, S)                                                  # fanon
        s.l([(5, 14), (2, 22 + (f % 2)), (3, 27)], col, 2); s.r(1, 27, 4, 29, 'peau1')
        if yoke: s.r(30, 7, 34, 10, 'bois'); s.l([(32, 10), (40, 20)], 'bois', 2)
    elif d == 'down':
        a = 1 if (anim in ('walk', 'pull') and f % 2) else 0
        for x, o in ((14, a), (28, 1 - a if anim in ('walk', 'pull') else 0)): s.r(x, 24, x + 3, 35 - o, col); s.r(x, 34 - o, x + 3, 35 - o, 'encre')
        s.e(9, 8, 36, 28, col); s.e(14, 3, 32, 13, S)
        hy = 8 + (6 if anim == 'graze' and f in (1, 2, 3) else 0)
        s.e(16, hy, 29, hy + 20, col); s.e(18, hy + 13, 27, hy + 20, L_); s.px(19, hy + 7, 'encre'); s.px(26, hy + 7, 'encre')
        s.px(21, hy + 17, 'peau1'); s.px(24, hy + 17, 'peau1')
        s.r(12, hy + 5, 16, hy + 7, S); s.r(29, hy + 5, 33, hy + 7, S)
        s.l([(17, hy + 3), (10, hy), (7, hy - 6), (9, hy - 10)], 'creme', 2); s.l([(28, hy + 3), (35, hy), (38, hy - 6), (36, hy - 10)], 'creme', 2)
        if yoke: s.r(6, hy + 2, 39, hy + 4, 'bois')
    else:
        a = 1 if (anim in ('walk', 'pull') and f % 2) else 0
        for x, o in ((14, a), (28, 1 - a if anim in ('walk', 'pull') else 0)): s.r(x, 24, x + 3, 35 - o, col); s.r(x, 34 - o, x + 3, 35 - o, 'encre')
        s.e(9, 8, 36, 30, col); s.e(15, 2, 31, 13, col); s.e(17, 3, 29, 8, L_)
        s.l([(22, 26), (22 + (2 if f % 2 else -2), 32)], S, 2)
        s.l([(16, 6), (10, 2)], 'creme', 2); s.l([(30, 6), (36, 2)], 'creme', 2)
    im = s.done()
    return shadow_under(im, 24, 36, 18, 2)


def bird_small(d, f, anim, col='cendre'):
    s = Small(16, 16)
    if anim == 'fly':
        up = f % 2 == 0; y = 8 - f * 2
        s.e(5, y, 10, y + 4, col)
        if d in ('right',): s.px(11, y + 1, 'ocre'); s.px(9, y + 1, 'encre')
        if up: s.p([(7, y + 1), (2, y - 4), (5, y + 2)], sh(col)); s.p([(8, y + 1), (13, y - 4), (10, y + 2)], sh(col))
        else: s.p([(6, y + 2), (1, y + 6), (5, y + 3)], sh(col)); s.p([(9, y + 2), (14, y + 6), (10, y + 3)], sh(col))
    else:
        hop = 1 if f % 2 else 0
        s.e(4, 7 - hop, 11, 12 - hop, col); s.e(8, 4 - hop, 13, 9 - hop, col)
        s.px(14, 6 - hop, 'ocre') if d == 'right' else s.px(10, 8 - hop, 'ocre')
        s.px(11, 6 - hop, 'encre'); s.l([(2, 9 - hop), (4, 9 - hop)], sh(col))
        s.l([(7, 12 - hop), (7, 13)], 'ocre'); s.l([(9, 12 - hop), (9, 13)], 'ocre')
    im = s.done()
    return shadow_under(im, 8, 14, 3, 1) if anim != 'fly' else im


ANIMALS = {
    # nom: (case w, h, ancre x, y, [(anim, images, i/s, boucle)], fonction(dir, frame, anim) -> image, pieds)
    'chicken': (16, 16, 8, 14, [('walk', 4, 8, True), ('peck', 4, 6, True)], lambda d, f, a, col='laterite': bird_like('chicken', d, f, col, a), (8, 14)),
    'duck': (16, 16, 8, 14, [('walk', 4, 6, True), ('swim', 4, 4, True)], lambda d, f, a, col='blanc': bird_like('duck', d, f, col, a), (8, 14)),
    'dog': (24, 24, 12, 21, [('walk', 4, 8, True), ('sit', 2, 2, True), ('bark', 4, 8, True)], lambda d, f, a, col='taxi': quad_small('dog', d, f, col, a), None),
    'cat': (24, 24, 12, 21, [('walk', 4, 8, True), ('sit', 2, 2, True)], lambda d, f, a, col='cendre': quad_small('cat', d, f, col, a), None),
    'zebu': (48, 40, 24, 37, [('walk', 4, 6, True), ('graze', 4, 3, True), ('pull', 4, 6, True)],
             lambda d, f, a, col='taxi': zebu4(d, f, col, a, yoke=(a == 'pull')), (24, 37)),
    'bird': (16, 16, 8, 14, [('idle', 2, 4, True), ('fly', 4, 10, False)], lambda d, f, a, col='cendre': bird_small(d, f, a, col), (8, 14)),
}
COLORWAYS = {'chicken': ['laterite', 'blanc', 'peau1', 'paille'], 'duck': ['blanc', 'bois'], 'dog': ['taxi', 'peau1', 'bois'],
             'cat': ['cendre', 'paille', 'peau1'], 'zebu': ['taxi', 'blanc', 'peau3', 'peau1'], 'bird': ['cendre', 'bois']}


def frame(name, d, f, a, col):
    w, h, ax, ay, anims, fn, foot = ANIMALS[name]
    dd = 'right' if d == 'left' else d
    im = fn(dd, f, a, col)
    ft = foot or (im.size[0] // 2, im.size[1] - 3)
    out = cell(im, w, h, ax, ay, (ft[0] + 1, ft[1] + 1) if foot else ft)
    return out.transpose(Image.FLIP_LEFT_RIGHT) if d == 'left' else out
