"""FADY lot 2 — kit de scène pixel art. Monde 576×324, affiché ×2 (1152×648)."""
import sys, random, math
sys.path.insert(0, '/home/claude/fady/lot1')
from PIL import Image, ImageDraw
import numpy as np
from pal28 import P, SHADE, LIGHT, hx
import sprite, render

W, H = 576, 324


def c(k): return hx(k) + (255,)
def sh(k): return SHADE.get(k, k)
def li(k): return LIGHT.get(k, k)


def outline(img, col='encre'):
    a = np.array(img); al = a[..., 3] > 0
    o = np.zeros_like(al)
    o[:, 1:] |= al[:, :-1]; o[:, :-1] |= al[:, 1:]; o[1:, :] |= al[:-1, :]; o[:-1, :] |= al[1:, :]
    o &= ~al
    a[o] = c(col)
    return Image.fromarray(a, 'RGBA')


def pad(img, p=1):
    o = Image.new('RGBA', (img.size[0] + 2 * p, img.size[1] + 2 * p)); o.paste(img, (p, p)); return o


class Small:
    """Petite image pour un objet, dessinée puis contournée."""
    def __init__(s, w, h): s.im = Image.new('RGBA', (w, h)); s.d = ImageDraw.Draw(s.im)
    def r(s, x0, y0, x1, y1, k): s.d.rectangle((x0, y0, x1, y1), fill=c(k))
    def e(s, x0, y0, x1, y1, k): s.d.ellipse((x0, y0, x1, y1), fill=c(k))
    def p(s, pts, k): s.d.polygon(pts, fill=c(k))
    def l(s, pts, k, w=1): s.d.line(pts, fill=c(k), width=w)
    def px(s, x, y, k): s.d.point((x, y), fill=c(k))
    def done(s, ol=True): return outline(pad(s.im)) if ol else s.im


# ───────── véhicules (vue 3/4, de profil vers la droite ; mirror pour la gauche) ─────────

def car(body='taxi', length=44, flip=False, roof_load=None):
    L = length; s = Small(L, 26)
    s.e(4, 18, 12, 25, 'encre'); s.e(L - 13, 18, L - 5, 25, 'encre'); s.px(8, 21, 'cendre'); s.px(L - 9, 21, 'cendre')
    s.r(1, 11, L - 1, 21, sh(body)); s.r(1, 11, L - 1, 13, body)
    s.r(9, 3, L - 12, 11, body); s.r(9, 3, L - 12, 4, li(body))
    s.r(11, 6, L - 14, 10, 'tole'); s.r(12, 6, 14, 7, 'ciel'); s.l([(L // 2 - 1, 6), (L // 2 - 1, 10)], body)
    s.r(L - 3, 13, L - 1, 15, 'jaune'); s.r(1, 13, 2, 15, 'fady')
    s.l([(4, 16), (L - 5, 16)], sh(sh(body)))
    if roof_load:
        x = 10
        for k, w, h in roof_load:
            s.r(x, 3 - h, x + w - 1, 2, k); x += w
    im = s.done()
    return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def minibus(body='blanc', stripe='eau', flip=False, load=True, rng=None):
    L = 62; s = Small(L, 34)
    s.e(6, 26, 14, 33, 'encre'); s.e(L - 16, 26, L - 8, 33, 'encre')
    s.r(1, 10, L - 2, 29, sh(body)); s.r(1, 10, L - 2, 11, body)
    s.r(3, 13, L - 8, 19, 'tole')
    for x in range(10, L - 8, 9): s.l([(x, 13), (x, 19)], sh(body))
    s.r(L - 7, 12, L - 2, 19, 'ciel'); s.r(1, 21, L - 2, 22, stripe)
    s.r(L - 3, 23, L - 2, 25, 'jaune')
    s.r(3, 6, L - 8, 10, body); s.r(3, 6, L - 8, 6, li(body))
    if load:
        rng = rng or random.Random(1)
        s.l([(3, 5), (L - 8, 5)], 'bois')
        x = 4
        items = [('fady', 6, 4), ('paille', 8, 5), ('eau', 5, 3), ('creme', 10, 3), ('jaune', 4, 4), ('magenta', 7, 5), ('tole', 6, 4), ('taxi', 8, 4)]
        while x < L - 12:
            k, w, h = rng.choice(items); w = min(w, L - 10 - x)
            s.r(x, 5 - h, x + w - 1, 4, k); s.px(x, 5 - h, li(k)); x += w
        s.r(6, 0, 9, 1, 'bois')  # vélo / chaise sur le toit
    im = s.done()
    return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def bus(body='ocre', flip=False):
    L = 80; s = Small(L, 34)
    for x in (8, L - 18): s.e(x, 26, x + 9, 33, 'encre')
    s.r(1, 6, L - 2, 29, sh(body)); s.r(1, 6, L - 2, 9, body)
    s.r(3, 11, L - 6, 19, 'tole')
    for x in range(8, L - 6, 8):
        s.l([(x, 11), (x, 19)], sh(body))
        s.e(x - 5, 12, x - 2, 15, 'peau2')  # passagers aux fenêtres
    s.r(L - 5, 10, L - 2, 19, 'ciel'); s.r(1, 21, L - 2, 22, 'blanc')
    im = s.done(); return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def truck(body='fady', cargo='foret', flip=False):
    L = 76; s = Small(L, 36)
    for x in (6, 30, L - 16): s.e(x, 28, x + 9, 35, 'encre')
    s.r(1, 6, L - 20, 30, cargo); s.r(1, 6, L - 20, 8, li(cargo))
    for x in range(6, L - 20, 8): s.l([(x, 9), (x, 29)], sh(cargo))
    s.r(L - 19, 12, L - 2, 30, body); s.r(L - 19, 12, L - 2, 13, li(body)); s.r(L - 9, 14, L - 3, 20, 'ciel')
    im = s.done(); return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def moto(rider=None, flip=False, col='fady'):
    s = Small(20, 12)
    s.e(0, 6, 5, 11, 'encre'); s.e(14, 6, 19, 11, 'encre'); s.r(4, 5, 15, 8, col); s.r(13, 3, 15, 5, 'tole')
    im = s.done(); return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def bike(flip=False):
    s = Small(18, 12)
    s.e(0, 5, 6, 11, 'encre'); s.e(11, 5, 17, 11, 'encre'); s.e(2, 7, 4, 9, None or 'gris'); s.e(13, 7, 15, 9, 'gris')
    s.l([(3, 8), (8, 4), (14, 8)], 'tole', 2); s.l([(8, 4), (13, 3)], 'tole')
    im = s.done(); return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def handcart(load=True, flip=False):
    s = Small(34, 18)
    s.e(12, 10, 19, 17, 'encre'); s.r(0, 7, 28, 11, 'bois'); s.l([(28, 9), (33, 5)], 'bois', 2)
    if load:
        for i, k in enumerate(('paille', 'creme', 'paille', 'creme')):
            s.r(2 + i * 6, 1, 7 + i * 6, 7, k); s.l([(2 + i * 6, 4), (7 + i * 6, 4)], sh(k))
    im = s.done(); return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def zebu(flip=False, col='taxi', lying=False):
    s = Small(36, 24)
    if lying:
        s.e(2, 12, 30, 22, col); s.e(8, 8, 16, 14, sh(col)); s.e(26, 12, 34, 20, col)
        s.l([(28, 12), (26, 8)], 'creme'); s.l([(32, 12), (34, 8)], 'creme'); s.px(31, 15, 'encre')
    else:
        for x in (6, 10, 22, 26): s.r(x, 15, x + 2, 23, sh(col))
        s.e(3, 6, 29, 18, col); s.e(8, 2, 16, 9, sh(col)); s.r(4, 8, 26, 9, li(col))
        s.e(26, 6, 35, 14, col); s.l([(28, 6), (26, 1)], 'creme'); s.l([(33, 6), (35, 1)], 'creme'); s.px(32, 9, 'encre')
        s.l([(3, 9), (0, 16)], sh(col))
    im = s.done(); return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def zebu_cart(flip=False):
    z = zebu(False); cart = handcart(True, False)
    im = Image.new('RGBA', (72, 30)); im.alpha_composite(cart, (0, 10)); im.alpha_composite(z, (34, 2))
    return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def dog(flip=False, col='taxi'):
    s = Small(16, 11)
    for x in (2, 4, 10, 12): s.r(x, 6, x, 10, sh(col))
    s.r(1, 4, 12, 7, col); s.r(11, 1, 15, 5, col); s.px(14, 2, 'encre'); s.l([(1, 4), (0, 1)], col)
    im = s.done(); return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def chicken(flip=False, col='laterite'):
    s = Small(8, 8)
    s.e(0, 2, 6, 7, col); s.r(5, 0, 7, 3, col); s.px(6, 0, 'fady'); s.px(7, 2, 'ocre'); s.r(2, 7, 2, 7, 'ocre')
    im = s.done(); return im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im


def luggage_cart(items=3, rng=None):
    rng = rng or random.Random(2); s = Small(22, 20)
    s.e(1, 15, 5, 19, 'encre'); s.e(15, 15, 19, 19, 'encre'); s.r(0, 12, 20, 14, 'gris'); s.l([(20, 14), (21, 3)], 'gris')
    y = 12
    for i in range(items):
        k = rng.choice(['fady', 'tole', 'jacaranda', 'taxi', 'nuit', 'eau']); h = rng.randint(3, 5)
        if k == 'taxi': k2 = 'paille'
        s.r(1, y - h, 18, y - 1, k); s.l([(1, y - h), (18, y - h)], li(k)); y -= h
    return s.done()


def box(k='taxi', w=8, h=7, tape='ocre'):
    s = Small(w, h); s.r(0, 0, w - 1, h - 1, k); s.r(0, 0, w - 1, 1, li(k)); s.l([(w // 2, 0), (w // 2, h - 1)], tape); return s.done()


def suitcase(k='fady', w=9, h=10):
    s = Small(w, h + 2); s.r(0, 2, w - 1, h + 1, k); s.r(0, 2, w - 1, 3, li(k)); s.r(w // 2 - 1, 0, w // 2 + 1, 1, 'encre'); return s.done()


def sign(w=14, h=9, k='creme', stick=True):
    s = Small(w, h + (6 if stick else 0)); s.r(0, 0, w - 1, h - 1, k)
    for y in range(2, h - 2, 3): s.l([(2, y), (w - 3 - (y % 5), y)], 'nuit' if k != 'nuit' else 'creme')
    if stick: s.r(w // 2, h, w // 2, h + 5, 'bois')
    return s.done()


def parasol(k='jaune', r=16):
    s = Small(2 * r + 2, 2 * r + 2); s.e(0, 0, 2 * r, int(2 * r * .75), k)
    for i in range(6):
        a = i * math.pi / 3; s.l([(r, int(r * .75)), (r + r * math.cos(a), int(r * .75 + r * .75 * math.sin(a)))], sh(k))
    return s.done()


def stall(w=40, cloth='magenta', goods=('ocre', 'riz', 'fady', 'jaune')):
    s = Small(w, 16); s.r(0, 4, w - 1, 9, 'bois'); s.r(0, 4, w - 1, 5, li('bois'))
    s.r(2, 10, 3, 15, 'bois'); s.r(w - 4, 10, w - 3, 15, 'bois'); s.r(0, 6, w - 1, 11, cloth)
    for i, x in enumerate(range(2, w - 3, 4)):
        g = goods[i % len(goods)]; s.e(x, 1, x + 3, 5, g)
    return s.done()


def mat(w=40, h=18, k='paille'):
    s = Small(w, h); s.r(0, 0, w - 1, h - 1, k)
    for x in range(0, w, 4): s.l([(x, 0), (x, h - 1)], sh(k))
    for y in range(2, h, 4): s.l([(0, y), (w - 1, y)], li(k))
    return s.done()


def pot(r=7, fire=True):
    s = Small(2 * r + 6, 2 * r + 8)
    if fire:
        for i, k in enumerate(('fady', 'ocre', 'jaune')): s.e(r - 3 + i, 2 * r + 2 + i, r + 7 - i, 2 * r + 7, k)
    s.e(2, 4, 2 * r + 2, 2 * r + 4, 'encre'); s.e(3, 3, 2 * r + 1, r + 2, 'tole'); s.e(5, 4, 2 * r - 1, r, 'creme')
    return s.done()


def lantern(): s = Small(5, 7); s.r(1, 2, 3, 6, 'jaune'); s.r(0, 1, 4, 1, 'tole'); s.px(2, 0, 'tole'); return s.done()


# ───────── foule ─────────
HAIR_W = [('coily', 5), ('braids', 3), ('bun', 3), ('straight', 2), ('shaved', 2), ('scarf', 2), ('graying', 1), ('afro', 1)]
TOP_COLS = ['blanc', 'fady', 'eau', 'jaune', 'foret', 'jacaranda', 'magenta', 'tole', 'ocre', 'ciel', 'nuit', 'riz', 'creme', 'taxi', 'terre']


def wpick(rng, lst): tot = sum(w for _, w in lst); r = rng.uniform(0, tot)
def wchoice(rng, lst):
    tot = sum(w for _, w in lst); r = rng.uniform(0, tot)
    for k, w in lst:
        r -= w
        if r <= 0: return k
    return lst[-1][0]


def random_spec(rng, context='city', age=None):
    age = age or wchoice(rng, [('adult', 10), ('teen', 2), ('child', 2), ('kid', 1), ('elder', 2)])
    build = rng.choice(['slim', 'regular', 'broad']) if age == 'adult' else ('slim' if age in ('teen', 'elder') else 'regular')
    skin = rng.choice(['peau1', 'peau2', 'peau2', 'peau3', 'peau3', 'peau4'])
    hair = 'white' if (age == 'elder' and rng.random() < .6) else wchoice(rng, HAIR_W)
    fem = hair in ('braids', 'bun', 'straight', 'scarf') or rng.random() < .1
    tc = rng.choice(TOP_COLS)
    top_kind = rng.choice(['tshirt', 'tshirt', 'shirt', 'polo', 'blouse' if fem else 'shirt', 'sweater', 'jacket' if context in ('airport', 'city', 'night') else 'tank'])
    t2 = rng.choice(TOP_COLS)
    bottom = (rng.choice(['wrap', 'skirt', 'long_skirt', 'jeans']) if fem else rng.choice(['pants', 'jeans', 'shorts', 'pants']), rng.choice(['nuit', 'tole', 'bois', 'jean', 'ocre', 'magenta', 'foret']), rng.choice(['jaune', 'fady', 'ocre', 'creme']))
    if context == 'village': shoes = (rng.choice(['barefoot', 'barefoot', 'sandals']), 'blanc')
    elif context == 'airport': shoes = (rng.choice(['sneakers', 'dress_shoes', 'sandals', 'sneakers']), rng.choice(['blanc', 'gris']))
    else: shoes = (rng.choice(['sandals', 'sneakers', 'barefoot', 'dress_shoes', 'sandals']), 'blanc')
    acc = []
    if context in ('village', 'night') and age in ('adult', 'elder') and rng.random() < .35: acc.append(('lamba', rng.choice(['blanc', 'creme', 'paille']), rng.choice(['ocre', 'terre', 'gris'])))
    if age in ('adult', 'elder') and rng.random() < .15 and hair != 'scarf': acc.append(('straw_hat',))
    elif age in ('adult', 'teen') and rng.random() < .12 and hair != 'scarf': acc.append(('cap', rng.choice(TOP_COLS)))
    if age in ('adult', 'teen') and rng.random() < .18: acc.append(('phone',))
    if age == 'elder' and rng.random() < .3: acc.append(('cane',))
    return dict(age=age, build=build, skin=skin, hair=hair, scarf_col=rng.choice(['magenta', 'jaune', 'eau', 'foret', 'ocre']),
                top=(top_kind, tc, t2), bottom=bottom, shoes=shoes, acc=acc)


_cache = {}
def person_img(spec, d='down'):
    key = (repr(spec), d)
    if key not in _cache: _cache[key] = render.grid_to_img(sprite.flatten(sprite.build(spec, d)))
    return _cache[key]


# ───────── scène ─────────
class Scene:
    def __init__(s, bg='terre'):
        s.im = Image.new('RGBA', (W, H), c(bg)); s.d = ImageDraw.Draw(s.im)
        s.items = []; s.fg = []
        s.ann = dict(zones=[], paths=[], stops=[]); s.people = 0; s.vehicles = 0
    # dessin de fond
    def r(s, x0, y0, x1, y1, k): s.d.rectangle((x0, y0, x1, y1), fill=c(k))
    def e(s, x0, y0, x1, y1, k): s.d.ellipse((x0, y0, x1, y1), fill=c(k))
    def p(s, pts, k): s.d.polygon(pts, fill=c(k))
    def l(s, pts, k, w=1): s.d.line(pts, fill=c(k), width=w)
    def px(s, x, y, k): s.d.point((x, y), fill=c(k))
    def speckle(s, box, ks, n, seed=1, size=1):
        rng = random.Random(seed); x0, y0, x1, y1 = box
        for _ in range(n):
            x, y = rng.randint(x0, x1), rng.randint(y0, y1); k = rng.choice(ks)
            s.d.rectangle((x, y, x + size - 1, y + size - 1), fill=c(k))
    def dither(s, box, k, step=2):
        x0, y0, x1, y1 = box
        for y in range(y0, y1 + 1):
            for x in range(x0 + (y % 2), x1 + 1, step): s.d.point((x, y), fill=c(k))
    # objets triés en profondeur (base = y du sol)
    def put(s, img, x, y, anchor='bottom', z=None):
        if anchor == 'bottom': ox, oy = x - img.size[0] // 2, y - img.size[1]
        else: ox, oy = x, y
        s.items.append((z if z is not None else y, ox, oy, img))
    def person(s, spec, x, y, d='down', crop=None):
        im = person_img(spec, d)
        if crop: im = im.crop((0, 0, 32, crop))
        s.items.append((y, x - 16, y - 29, im)); s.people += 1
    def vehicle(s, img, x, y): s.put(img, x, y); s.vehicles += 1
    def crowd(s, n, box, rng, context='city', dirs=('down', 'left', 'right', 'up'), min_d=12, specs=None):
        x0, y0, x1, y1 = box; placed = []
        tries = 0
        while len(placed) < n and tries < n * 80:
            tries += 1
            x, y = rng.randint(x0, x1), rng.randint(y0, y1)
            if any(abs(x - a) < min_d and abs(y - b) < 7 for a, b in placed): continue
            placed.append((x, y))
            spec = specs(rng) if specs else random_spec(rng, context)
            s.person(spec, x, y, rng.choice(dirs))
        return placed
    def overlay(s, img, x=0, y=0): s.fg.append((x, y, img))
    def render(s):
        out = s.im.copy()
        for z, ox, oy, im in sorted(s.items, key=lambda t: t[0]):
            out.alpha_composite(im, (max(0, ox), max(0, oy)), (max(0, -ox), max(0, -oy)))
        for x, y, im in s.fg: out.alpha_composite(im, (x, y))
        return out
    # annotations (coordonnées monde)
    def zone(s, id, kind, x, y, w, h, label): s.ann['zones'].append(dict(id=id, kind=kind, rect=[x, y, w, h], label=label))
    def path(s, id, kind, pts, label): s.ann['paths'].append(dict(id=id, kind=kind, points=pts, label=label))
    def stop(s, id, x, y, label): s.ann['stops'].append(dict(id=id, x=x, y=y, label=label))


def tint(img, k, a):
    """voile de couleur (lumière d'aube, nuit…)"""
    o = Image.new('RGBA', img.size, hx(k) + (int(255 * a),)); out = img.copy(); out.alpha_composite(o); return out


def glow(img, x, y, r, k='jaune', a=.5):
    g = Image.new('RGBA', img.size); gd = ImageDraw.Draw(g)
    for i in range(4):
        rr = r * (1 - i * .22); gd.ellipse((x - rr, y - rr * .7, x + rr, y + rr * .7), fill=hx(k) + (int(255 * a * (i + 1) / 6),))
    out = img.copy(); out.alpha_composite(g); return out
