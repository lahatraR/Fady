"""FADY — portraits pixel art 96×96, 6 expressions. Dessin sans anticrénelage (PIL en mode L)."""
import math, random
from PIL import Image, ImageDraw
from pal28 import P, SHADE, LIGHT, hx

KEYS = list(P.keys()); IDX = {k: i + 1 for i, k in enumerate(KEYS)}
EXPRESSIONS = ['neutral', 'joy', 'sadness', 'anger', 'surprise', 'embarrassment']
EXPR_FR = {'neutral': 'neutre', 'joy': 'joie', 'sadness': 'tristesse', 'anger': 'colère', 'surprise': 'surprise', 'embarrassment': 'gêne'}
W = 96


def sh(c): return SHADE.get(c, c)
def li(c): return LIGHT.get(c, c)


class Canvas:
    def __init__(s):
        s.im = Image.new('L', (W, W), 0); s.d = ImageDraw.Draw(s.im)
    def mask(s):
        m = Image.new('L', (W, W), 0); return m, ImageDraw.Draw(m)
    def paint(s, m, c):
        """peint les pixels de m (masque L non nul) avec la couleur c"""
        s.im.paste(IDX[c], (0, 0), m.point(lambda v: 255 if v else 0))
    def ell(s, box, c): m, d = s.mask(); d.ellipse(box, fill=255); s.paint(m, c); return m
    def poly(s, pts, c): m, d = s.mask(); d.polygon(pts, fill=255); s.paint(m, c); return m
    def line(s, pts, c, w=1): s.d.line(pts, fill=IDX[c], width=w)
    def px(s, x, y, c):
        if 0 <= x < W and 0 <= y < W: s.im.putpixel((x, y), IDX[c])
    def rect(s, box, c): s.d.rectangle(box, fill=IDX[c])
    def clip_paint(s, m_shape, m_clip, c):
        a = m_shape.load(); b = m_clip.load(); m, _ = s.mask(); mm = m.load()
        for y in range(W):
            for x in range(W):
                if a[x, y] and b[x, y]: mm[x, y] = 255
        s.paint(m, c)
    def outline(s, col='encre'):
        src = s.im.copy(); a = src.load(); o = s.im.load()
        for y in range(W):
            for x in range(W):
                if a[x, y]: continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < W and 0 <= yy < W and a[xx, yy]:
                        o[x, y] = IDX[col]; break
    def to_rgba(s, remap=None):
        a = s.im.load(); out = Image.new('RGBA', (W, W), (0, 0, 0, 0)); o = out.load()
        for y in range(W):
            for x in range(W):
                v = a[x, y]
                if v:
                    k = KEYS[v - 1]
                    if remap: k = remap.get(k, k)
                    o[x, y] = hx(k) + (255,)
        return out


def AND(m1, m2):
    a = m1.load(); b = m2.load(); m = Image.new('L', (W, W), 0); mm = m.load()
    for y in range(W):
        for x in range(W):
            if a[x, y] and b[x, y]: mm[x, y] = 255
    return m


def NOT(m): return m.point(lambda v: 0 if v else 255)


def geo(age):
    if age in ('child', 'kid'):
        return dict(cx=48, cy=46, rx=22, ry=23, ey=49, my=62, eyew=5, eyeh=4, hairline=33, sh_w=30, neck=8)
    if age == 'baby':
        return dict(cx=48, cy=48, rx=25, ry=25, ey=50, my=63, eyew=5, eyeh=4, hairline=30, sh_w=26, neck=8)
    if age == 'teen':
        return dict(cx=48, cy=43, rx=20, ry=24, ey=46, my=59, eyew=4, eyeh=3, hairline=31, sh_w=34, neck=8)
    return dict(cx=48, cy=42, rx=21, ry=25, ey=45, my=59, eyew=4, eyeh=3, hairline=30, sh_w=38, neck=9)


# ───────── buste ─────────

def bust(c, g, spec):
    age = spec.get('age', 'adult')
    top = spec.get('top') or ('tshirt', 'blanc')
    kind, col = top[0], top[1]; col2 = top[2] if len(top) > 2 else None
    cx, sw = g['cx'], g['sh_w']
    if spec.get('baby_back'):
        c.ell((6, 52, 30, 76), spec.get('skin', 'peau3')); c.ell((6, 50, 30, 62), 'peau1')
        c.px(13, 66, 'encre'); c.px(20, 66, 'encre')
    top_y = 72 if age not in ('child', 'kid', 'baby') else 76
    pts = [(cx - sw - 6, 96), (cx - sw, top_y + 8), (cx - 14, top_y), (cx + 14, top_y), (cx + sw, top_y + 8), (cx + sw + 6, 96)]
    m = c.poly(pts, col)
    # ombre côté droit
    m2, d2 = c.mask(); d2.polygon([(cx + 10, top_y), (cx + sw, top_y + 8), (cx + sw + 6, 96), (cx + 18, 96)], fill=255)
    c.clip_paint(m2, m, sh(col))
    # cou
    nk = g['neck']
    c.rect((cx - nk, g['cy'] + g['ry'] - 8, cx + nk, top_y + 4), sh(spec.get('skin', 'peau3')))
    skin = spec.get('skin', 'peau3')
    if kind in ('tshirt', 'tank', 'sweater', 'tunic', 'dress', 'blouse', 'polo'):
        if kind == 'blouse': c.poly([(cx - 10, top_y - 1), (cx + 10, top_y - 1), (cx, top_y + 12)], sh(skin))
        else: c.ell((cx - 11, top_y - 6, cx + 11, top_y + 6), sh(skin))
        if kind == 'sweater': c.line([(cx - 11, top_y + 2), (cx, top_y + 7), (cx + 11, top_y + 2)], sh(col), 2)
        if kind == 'polo':
            c.poly([(cx - 11, top_y - 2), (cx - 1, top_y + 6), (cx - 9, top_y + 9)], li(col)); c.poly([(cx + 11, top_y - 2), (cx + 1, top_y + 6), (cx + 9, top_y + 9)], col)
            c.px(cx, top_y + 10, sh(col)); c.px(cx, top_y + 14, sh(col))
    elif kind in ('shirt',):
        c.ell((cx - 8, top_y - 4, cx + 8, top_y + 4), sh(skin))
        c.poly([(cx - 10, top_y - 2), (cx - 1, top_y + 7), (cx - 10, top_y + 9)], li(col) if col != 'blanc' else 'blanc')
        c.poly([(cx + 10, top_y - 2), (cx + 1, top_y + 7), (cx + 10, top_y + 9)], col)
        c.line([(cx, top_y + 7), (cx, 96)], sh(col))
        for y in range(top_y + 12, 96, 7): c.px(cx + 2, y, sh(col))
    elif kind in ('jacket', 'suit'):
        inner = col2 or 'blanc'
        c.poly([(cx - 9, top_y - 2), (cx + 9, top_y - 2), (cx + 7, 96), (cx - 7, 96)], 'blanc' if kind == 'suit' else inner)
        if kind == 'suit':
            c.ell((cx - 8, top_y - 5, cx + 8, top_y + 3), sh(skin))
            c.poly([(cx - 2, top_y + 4), (cx + 2, top_y + 4), (cx + 3, 96), (cx - 3, 96)], col2 or 'nuit')
            c.poly([(cx - 7, top_y - 2), (cx - 1, top_y + 6), (cx - 8, top_y + 6)], 'blanc'); c.poly([(cx + 7, top_y - 2), (cx + 1, top_y + 6), (cx + 8, top_y + 6)], 'gris')
        else:
            c.ell((cx - 8, top_y - 5, cx + 8, top_y + 3), sh(skin))
        c.poly([(cx - 14, top_y), (cx - 8, top_y), (cx - 3, 96), (cx - 12, 96)], li(col) if col not in ('nuit',) else 'jean')
        c.poly([(cx + 14, top_y), (cx + 8, top_y), (cx + 3, 96), (cx + 12, 96)], col)
    if spec.get('apron'):
        a = spec['apron']; c.rect((cx - 12, top_y + 12, cx + 12, 96), a); c.line([(cx + 12, top_y + 12), (cx + 12, 96)], sh(a))
        c.line([(cx - 12, top_y + 12), (cx - 14, top_y)], a, 2); c.line([(cx + 12, top_y + 12), (cx + 14, top_y)], a, 2)
    if spec.get('backpack'):
        b = spec['backpack']; c.poly([(cx - 22, top_y + 4), (cx - 17, top_y + 3), (cx - 15, 96), (cx - 20, 96)], b)
        c.poly([(cx + 22, top_y + 4), (cx + 17, top_y + 3), (cx + 15, 96), (cx + 20, 96)], sh(b))
    if spec.get('lamba'):
        L, b2 = spec['lamba']
        c.poly([(cx - sw - 6, 96), (cx - sw, top_y + 8), (cx - 14, top_y - 1), (cx - 8, top_y + 2), (cx - 16, 96)], L)
        c.poly([(cx + sw + 6, 96), (cx + sw, top_y + 8), (cx + 14, top_y - 1), (cx + 8, top_y + 2), (cx + 16, 96)], sh(L))
        c.line([(cx - 8, top_y + 3), (cx - 15, 96)], b2, 2); c.line([(cx + 8, top_y + 3), (cx + 15, 96)], b2, 2)
        c.line([(cx - 24, top_y + 8), (cx - 28, 96)], sh(L)); c.line([(cx - 34, top_y + 12), (cx - 38, 96)], sh(L))
    if spec.get('baby_back'):
        c.line([(cx + sw - 2, top_y + 6), (cx - sw + 8, 96)], spec['baby_back'], 6)
        c.line([(cx + sw - 2, top_y + 6), (cx - sw + 8, 96)], 'fady', 1)
    if spec.get('necklace'):
        for i, t in enumerate([j / 9 for j in range(10)]):
            x = cx - 12 + 24 * t; y = top_y + 1 + 9 * math.sin(math.pi * t)
            c.rect((int(x), int(y), int(x) + 1, int(y) + 1), ('ocre', 'creme', 'laterite')[i % 3])


# ───────── tête ─────────

def head(c, g, spec):
    skin = spec.get('skin', 'peau3'); cx, cy, rx, ry = g['cx'], g['cy'], g['rx'], g['ry']
    S = sh(skin)
    # oreilles
    c.ell((cx - rx - 4, g['ey'] - 4, cx - rx + 4, g['ey'] + 7), skin)
    c.ell((cx + rx - 4, g['ey'] - 4, cx + rx + 4, g['ey'] + 7), S)
    if spec.get('earrings'):
        c.rect((cx - rx - 2, g['ey'] + 7, cx - rx, g['ey'] + 10), 'ocre'); c.rect((cx + rx, g['ey'] + 7, cx + rx + 2, g['ey'] + 10), 'ocre')
    hm = c.ell((cx - rx, cy - ry, cx + rx, cy + ry), S)
    # mâchoire un peu plus étroite
    lit, d = c.mask(); d.ellipse((cx - rx - 2, cy - ry - 2, cx + rx - 4, cy + ry - 2), fill=255)
    c.clip_paint(lit, hm, skin)
    hl, d = c.mask(); d.ellipse((cx - rx + 4, cy - ry + 6, cx - 4, cy - 4), fill=255)
    c.clip_paint(hl, hm, li(skin)) if spec.get('age') in ('child', 'kid', 'baby') else None
    # joue claire
    c.ell((cx - 15, g['ey'] + 5, cx - 9, g['ey'] + 8), li(skin))
    return hm


def face(c, g, spec, expr):
    skin = spec.get('skin', 'peau3'); S = sh(skin); cx = g['cx']; ey = g['ey']; my = g['my']
    hair_c = spec.get('brow', 'peau1' if skin not in ('peau1',) else 'encre')
    big = spec.get('age') in ('child', 'kid', 'baby')
    ew, eh = g['eyew'], g['eyeh']
    old = spec.get('age') == 'elder'
    stern = spec.get('stern', False)
    eyes = [(cx - 10, ey), (cx + 9, ey)]
    # sourcils
    def brow(inner, outer, wdt=2):
        for i, (ex, _) in enumerate(eyes):
            sgn = -1 if i == 0 else 1
            xo, xi = ex + sgn * (ew + 2), ex - sgn * 2
            c.line([(xo, ey + outer), (xi, ey + inner)], hair_c, wdt)
    b = {'neutral': (-9, -8), 'joy': (-10, -9), 'sadness': (-11, -7), 'anger': (-6, -10), 'surprise': (-13, -12), 'embarrassment': (-10, -8)}[expr]
    if stern and expr == 'neutral': b = (-8, -9)
    brow(b[0], b[1], 3 if (expr == 'anger' or stern) else 2)
    # yeux
    for i, (ex, _) in enumerate(eyes):
        sgn = -1 if i == 0 else 1
        if expr == 'joy':
            c.line([(ex - ew, ey + 1), (ex - 1, ey - 2), (ex + ew - 1, ey + 1)], 'encre', 2)
            continue
        h = eh + (2 if expr == 'surprise' else 0) + (1 if big else 0)
        c.ell((ex - ew, ey - h, ex + ew - 1, ey + h - 1), 'blanc')
        ix = ex + (-2 if expr == 'embarrassment' else 0)
        iw = 1 if expr == 'surprise' else 2
        c.ell((ix - iw - 1, ey - h + 1, ix + iw, ey + h - 1), 'peau1' if skin != 'peau1' else 'encre')
        c.rect((ix - 1, ey - 1, ix, ey), 'encre')
        c.px(ix - iw, ey - h + 2, 'blanc')
        c.line([(ex - ew, ey - h), (ex + ew - 1, ey - h)], 'encre', 1)
        c.px(ex + sgn * ew if sgn > 0 else ex - ew - 1, ey - h - (0 if not big else 1), 'encre')
        if expr in ('sadness',):
            c.rect((ex - ew, ey - h, ex + ew - 1, ey - h + 1), skin); c.line([(ex - ew, ey - h + 2), (ex + ew - 1, ey - h + 2)], 'encre')
        if expr == 'anger':
            c.rect((ex - ew, ey - h, ex + ew - 1, ey - h + 1), skin); c.line([(ex - ew, ey - h + 2), (ex + ew - 1, ey - h + 1 + (1 if i == 0 else 0))], 'encre')
            c.rect((ex - ew, ey + h - 1, ex + ew - 1, ey + h - 1), skin)
    # nez
    ny = (ey + my) // 2 + 1
    c.line([(cx + 1, ey + 3), (cx + 2, ny)], S); c.rect((cx - 3, ny, cx + 2, ny + 1), S); c.px(cx - 3, ny - 1, S)
    # bouche
    lip = 'laterite' if skin != 'peau4' else 'terre'
    if expr == 'neutral':
        c.line([(cx - 5, my), (cx + 4, my)], lip, 1); c.line([(cx - 3, my + 2), (cx + 2, my + 2)], S)
        if spec.get('stern'): c.px(cx - 6, my + 1, lip); c.px(cx + 5, my + 1, lip)
    elif expr == 'joy':
        c.poly([(cx - 8, my - 2), (cx + 7, my - 2), (cx + 4, my + 5), (cx - 5, my + 5)], 'peau1')
        c.rect((cx - 6, my - 1, cx + 5, my), 'blanc'); c.line([(cx - 8, my - 2), (cx + 7, my - 2)], lip)
        c.ell((cx - 16, ey + 6, cx - 10, ey + 9), 'magenta' if skin in ('peau3', 'peau4') else li(skin))
        c.ell((cx + 9, ey + 6, cx + 15, ey + 9), 'magenta' if skin in ('peau3', 'peau4') else li(skin))
        if spec.get('cry_laugh'):
            for ex, _ in eyes: c.rect((ex - 1, ey + 3, ex, ey + 7), 'ciel'); c.px(ex - 1, ey + 3, 'blanc')
    elif expr == 'sadness':
        c.line([(cx - 6, my + 2), (cx - 3, my), (cx + 2, my), (cx + 5, my + 2)], lip)
        ex = eyes[0][0]; c.rect((ex - 2, ey + 4, ex - 1, ey + 9), 'ciel'); c.px(ex - 2, ey + 4, 'blanc'); c.rect((ex - 3, ey + 8, ex, ey + 9), 'ciel')
    elif expr == 'anger':
        c.rect((cx - 5, my - 1, cx + 4, my + 1), 'blanc'); c.line([(cx - 6, my - 2), (cx + 5, my - 2)], lip); c.line([(cx - 6, my + 2), (cx + 5, my + 2)], lip)
        c.line([(cx - 6, my - 1), (cx - 6, my + 1)], lip); c.line([(cx + 5, my - 1), (cx + 5, my + 1)], lip)
        c.line([(cx - 1, ey - 9), (cx - 1, ey - 6)], S); c.line([(cx + 1, ey - 9), (cx + 1, ey - 6)], S)
    elif expr == 'surprise':
        c.ell((cx - 4, my - 3, cx + 3, my + 5), 'peau1'); c.line([(cx - 3, my - 3), (cx + 2, my - 3)], lip)
    elif expr == 'embarrassment':
        c.line([(cx - 6, my + 1), (cx - 4, my), (cx - 2, my + 1), (cx, my), (cx + 2, my + 1), (cx + 4, my)], lip)
        for bx in (cx - 18, cx + 9):
            for k in range(3): c.line([(bx + k * 3, ey + 8), (bx + k * 3 + 2, ey + 6)], 'fady' if skin in ('peau3', 'peau4') else 'magenta')
        c.poly([(cx + 19, ey - 16), (cx + 22, ey - 10), (cx + 16, ey - 10)], 'ciel'); c.ell((cx + 16, ey - 13, cx + 22, ey - 7), 'ciel'); c.px(cx + 18, ey - 11, 'blanc')
    if old:
        for i, (ex, _) in enumerate(eyes):
            sgn = -1 if i == 0 else 1
            c.line([(ex + sgn * (ew + 2), ey + 1), (ex + sgn * (ew + 4), ey + 3)], S)
        c.line([(cx - 8, ey - 15), (cx + 7, ey - 15)], S); c.line([(cx - 6, ey - 18), (cx + 5, ey - 18)], S)
        c.line([(cx - 9, my - 6), (cx - 10, my + 1)], S); c.line([(cx + 8, my - 6), (cx + 9, my + 1)], S)
    if spec.get('mustache'):
        c.poly([(cx - 8, my - 2), (cx + 7, my - 2), (cx + 6, my - 5), (cx - 7, my - 5)], spec['mustache'])
    if spec.get('glasses'):
        for ex, _ in eyes:
            c.d.rectangle((ex - ew - 2, ey - eh - 2, ex + ew + 1, ey + eh + 1), outline=IDX['encre'])
        c.line([(cx - 10 + ew + 2, ey - 1), (cx + 9 - ew - 2, ey - 1)], 'encre')
        c.line([(cx - 10 - ew - 2, ey - 1), (cx - 21, ey - 3)], 'encre'); c.line([(cx + 9 + ew + 1, ey - 1), (cx + 20, ey - 3)], 'encre')


# ───────── cheveux ─────────

def hair_mask(g, top_extra=0):
    cx, cy, rx, ry = g['cx'], g['cy'], g['rx'], g['ry']
    m = Image.new('L', (W, W), 0); a = m.load()
    for y in range(W):
        for x in range(W):
            inside = ((x - cx) / (rx + 2)) ** 2 + ((y - cy + 1) / (ry + 2 + top_extra)) ** 2 <= 1
            hl = g['hairline'] + ((x - cx) / rx) ** 2 * 12
            side = abs(x - cx) > rx - 4 and y < g['ey'] + 1
            if inside and (y < hl or side): a[x, y] = 255
    return m


def texture(c, m, base, seed, density=.16):
    """boucles serrées : petits arcs de 2-3 pixels sur une grille irrégulière"""
    r = random.Random(seed); a = m.load()
    for gy in range(0, W, 4):
        for gx in range(0, W, 4):
            x, y = gx + r.randrange(3), gy + r.randrange(3)
            if x < W - 2 and y < W - 2 and a[x, y] and a[x + 1, y + 1]:
                hlc = li(base) if (y < 40 and r.random() < .7) else sh(base)
                c.px(x, y + 1, hlc); c.px(x + 1, y, hlc)
                if r.random() < .4: c.px(x + 2, y + 1, hlc)


def hair_back(c, g, spec):
    st = spec.get('hair'); col = spec.get('hair_col', 'peau1')
    if st in ('white', 'white_bun'): col = 'gris'
    cx = g['cx']
    if st == 'afro':
        m = c.ell((cx - g['rx'] - 9, g['cy'] - g['ry'] - 10, cx + g['rx'] + 9, g['cy'] + 8), col); texture(c, m, col, 3, .2)
    if st == 'straight':
        c.poly([(cx - g['rx'] - 3, g['cy'] - 10), (cx + g['rx'] + 3, g['cy'] - 10), (cx + g['rx'] + 8, 90), (cx - g['rx'] - 8, 90)], sh(col))
    if st == 'scarf':
        f = spec.get('scarf_col', 'magenta')
        c.poly([(cx - g['rx'] - 3, g['cy'] - 6), (cx + g['rx'] + 3, g['cy'] - 6), (cx + g['rx'] + 4, g['cy'] + 16), (cx - g['rx'] - 4, g['cy'] + 16)], sh(f))


def hair_front(c, g, spec):
    st = spec.get('hair'); col = spec.get('hair_col', 'peau1'); cx = g['cx']; rx, ry, cy = g['rx'], g['ry'], g['cy']
    if st in ('white', 'white_bun'): col = 'gris'
    if not st: return
    if st == 'scarf':
        f = spec.get('scarf_col', 'magenta')
        m, d = c.mask(); d.ellipse((cx - rx - 3, cy - ry - 5, cx + rx + 3, cy + 6), fill=255)
        cut, d2 = c.mask(); d2.rectangle((0, 0, W, g['hairline'] + 2), fill=255); d2.rectangle((0, 0, cx - rx + 2, W), fill=255); d2.rectangle((cx + rx - 2, 0, W, W), fill=255)
        mm = AND(m, cut); c.paint(mm, f)
        c.line([(cx - rx, g['hairline'] + 1), (cx + rx, g['hairline'] + 1)], sh(f), 2)
        r = random.Random(4); a = mm.load()
        for y in range(0, W, 5):
            for x in range((y // 5) % 2 * 2, W, 5):
                if a[x, y]: c.rect((x, y, x + 1, y + 1), 'creme' if f != 'creme' else 'ocre')
        c.ell((cx + rx - 10, cy - ry - 12, cx + rx + 2, cy - ry), f); c.ell((cx + rx - 2, cy - ry - 8, cx + rx + 8, cy - ry + 2), sh(f))
        return
    if st == 'shaved':
        m = hair_mask(dict(g, hairline=g['hairline'] - 3))
        c.paint(m, sh(spec.get('skin', 'peau3')) if spec.get('skin') != 'peau1' else 'encre')
        texture(c, m, 'peau1', 7, .35); return
    m = hair_mask(g, 2 if st in ('coily', 'graying', 'white', 'braids') else 1)
    c.paint(m, col)
    if st in ('coily', 'graying', 'white', 'afro'):
        texture(c, m, col, 5, .22)
    if st == 'graying':
        r = random.Random(8); a = m.load()
        for y in range(W):
            for x in range(W):
                if a[x, y] and (r.random() < .25 or (abs(x - cx) > rx - 6 and r.random() < .7)): c.px(x, y, 'gris')
    if st == 'braids':
        # raies du tressage
        lines_m, dl = c.mask()
        for k in range(-3, 4):
            dl.line([(cx + k * 6, g['hairline'] + 2 - abs(k)), (cx + k * 8, cy - ry - 1)], fill=255)
        c.clip_paint(lines_m, m, sh(col))
        for side in (-1, 1):
            for j in range(2):
                bx = cx + side * (rx + 1 + j * 5)
                for y in range(g['ey'] - 12, 92, 4):
                    c.rect((bx - 2, y, bx + 1, y + 2), col); c.rect((bx - 2, y + 3, bx + 1, y + 3), sh(col)); c.px(bx - 1, y, li(col))
                c.rect((bx - 2, 92, bx + 1, 94), 'ocre')
    if st in ('bun', 'white_bun'):
        c.ell((cx - 7, cy - ry - 11, cx + 7, cy - ry + 2), col); c.ell((cx - 5, cy - ry - 9, cx - 1, cy - ry - 5), li(col))
        lines_m, dl = c.mask()
        for k in range(-3, 4):
            dl.line([(cx + k * 7, g['hairline']), (cx + k * 3, cy - ry)], fill=255)
        c.clip_paint(lines_m, m, sh(col))
    if st == 'straight':
        c.poly([(cx - rx - 3, g['hairline'] - 6), (cx - rx - 4, 88), (cx - rx + 5, 88), (cx - rx + 6, g['ey'])], col)
        c.poly([(cx + rx + 3, g['hairline'] - 6), (cx + rx + 4, 88), (cx + rx - 5, 88), (cx + rx - 6, g['ey'])], sh(col))
        c.poly([(cx - rx + 2, g['hairline'] - 4), (cx + 6, g['hairline'] - 6), (cx - rx + 4, g['hairline'] + 10)], col)
        c.line([(cx + 4, cy - ry + 2), (cx - 4, g['hairline'] - 2)], li(col))


def hat(c, g, spec):
    cx, cy, ry = g['cx'], g['cy'], g['ry']
    if spec.get('straw_hat'):
        c.ell((cx - 40, cy - ry + 2, cx + 40, cy - ry + 16), 'paille')
        c.ell((cx - 40, cy - ry + 8, cx + 40, cy - ry + 16), 'bois') if False else None
        c.line([(cx - 38, cy - ry + 12), (cx + 38, cy - ry + 12)], sh('paille'))
        c.poly([(cx - 20, cy - ry + 8), (cx - 18, cy - ry - 14), (cx + 18, cy - ry - 14), (cx + 20, cy - ry + 8)], 'paille')
        c.rect((cx - 19, cy - ry, cx + 19, cy - ry + 4), 'laterite')
        for x in range(cx - 36, cx + 36, 5): c.px(x, cy - ry + 9, 'taxi')
        for y in range(cy - ry - 12, cy - ry, 4): c.line([(cx - 16, y), (cx + 16, y)], 'taxi')
        c.line([(cx + 17, cy - ry - 13), (cx + 19, cy - ry + 7)], sh('paille'), 2)
    if spec.get('cap'):
        col = spec['cap']
        c.ell((cx - 22, cy - ry - 3, cx + 22, cy - ry + 22), col)
        c.rect((cx - 22, cy - ry + 13, cx + 22, cy - ry + 22), 0 and col or col)
        c.ell((cx - 18, cy - ry + 14, cx + 22, cy - ry + 24), sh(col))
        c.line([(cx, cy - ry - 2), (cx, cy - ry + 13)], sh(col))


SEPIA = {k: v for k, v in [('encre', 'encre'), ('peau1', 'peau1'), ('peau2', 'bois'), ('peau3', 'paille'), ('peau4', 'taxi'),
                           ('nuit', 'peau1'), ('jean', 'bois'), ('tole', 'bois'), ('ciel', 'taxi'), ('blanc', 'creme'), ('gris', 'taxi'),
                           ('laterite', 'peau2'), ('magenta', 'bois'), ('fady', 'bois'), ('ocre', 'paille'), ('creme', 'creme'), ('taxi', 'taxi')]}


def portrait(spec, expr='neutral', seed=1):
    g = geo(spec.get('age', 'adult'))
    c = Canvas()
    hair_back(c, g, spec)
    bust(c, g, spec)
    head(c, g, spec)
    face(c, g, spec, expr)
    hair_front(c, g, spec)
    hat(c, g, spec)
    c.outline()
    return c.to_rgba(SEPIA if spec.get('sepia') else None)
