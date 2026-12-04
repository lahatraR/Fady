"""FADY lot 5 — kit décors : 3 calques, tuiles sans couture, accessoires, météo."""
import sys, random, math
for p in ('/home/claude/fady/lot2', '/home/claude/fady/lot1', '/home/claude/fady/lot3', '/home/claude/fady/lot4', '/home/claude/fady'):
    sys.path.insert(0, p)
from PIL import Image, ImageDraw
import numpy as np
from kit import Small, c, sh, li, outline, pad, W, H
from pal28 import P, hx
import scene as S0   # transformations nuit / colère du prototype

TR = (0, 0, 0, 0)


class Layer:
    def __init__(s, fill=None):
        s.im = Image.new('RGBA', (W, H), c(fill) if fill else TR); s.d = ImageDraw.Draw(s.im); s.items = []
    def r(s, x0, y0, x1, y1, k): s.d.rectangle((x0, y0, x1, y1), fill=c(k))
    def e(s, x0, y0, x1, y1, k): s.d.ellipse((x0, y0, x1, y1), fill=c(k))
    def p(s, pts, k): s.d.polygon(pts, fill=c(k))
    def l(s, pts, k, w=1): s.d.line(pts, fill=c(k), width=w)
    def px(s, x, y, k): s.d.point((x, y), fill=c(k))
    def speckle(s, box, ks, n, seed=1, size=1):
        rng = random.Random(seed); x0, y0, x1, y1 = box
        for _ in range(n):
            x, y = rng.randint(x0, x1), rng.randint(y0, y1); s.r(x, y, x + size - 1, y + size - 1, rng.choice(ks))
    def dither(s, box, k, step=2):
        x0, y0, x1, y1 = box
        for y in range(y0, y1 + 1):
            for x in range(x0 + (y % 2), x1 + 1, step): s.d.point((x, y), fill=c(k))
    def put(s, img, x, y, ax=None, ay=None):
        ax = img.size[0] // 2 if ax is None else ax; ay = img.size[1] if ay is None else ay
        s.items.append((y, x - ax, y - ay, img))
    def flat(s):
        out = s.im.copy()
        for z, ox, oy, im in sorted(s.items, key=lambda t: t[0]): out.alpha_composite(im, (ox, oy))
        return out


class Scene3:
    def __init__(s, ground):
        s.bg = Layer(ground); s.mid = Layer(); s.fg = Layer(); s.lights = []; s.props = {}
    def layers(s): return s.bg.flat(), s.mid.flat(), s.fg.flat()
    def composite(s, extra=None):
        bg, mid, fg = s.layers(); out = bg.copy(); out.alpha_composite(mid)
        if extra: out.alpha_composite(extra)
        out.alpha_composite(fg); return out
    def prop(s, name, img, layer, x, y, ax=None, ay=None):
        s.props.setdefault(name, img); getattr(s, layer).put(img, x, y, ax, ay)


# ───────── variantes ─────────
_map_cache = {}
def recolor_img(img, fn):
    a = np.array(img).copy(); rgb = a[..., :3]
    flat = rgb.reshape(-1, 3); uniq, inv = np.unique(flat, axis=0, return_inverse=True)
    new = []
    for u in uniq:
        k = (fn.__name__, tuple(u))
        if k not in _map_cache:
            h = '#%02X%02X%02X' % tuple(int(v) for v in u); _map_cache[k] = hx_(fn(h))
        new.append(_map_cache[k])
    a[..., :3] = np.array(new, dtype=np.uint8)[inv.reshape(-1)].reshape(rgb.shape)
    return Image.fromarray(a, 'RGBA')


def hx_(h): h = h.lstrip('#'); return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def night(h): return S0.f_night(h)
def anger(h):
    r, g, b = hx_(S0.f_anger(h, .8)); L = .3 * r + .59 * g + .11 * b
    k = 1.35; r, g, b = [max(0, min(255, (v - 110) * k + 100)) for v in (r, g, b)]   # contraste plus dur
    return '#%02X%02X%02X' % (int(r), int(g), int(b))
def rainy(h):
    r, g, b = hx_(h); L = .3 * r + .59 * g + .11 * b
    r, g, b = [L + (v - L) * .7 for v in (r, g, b)]
    return '#%02X%02X%02X' % (int(r * .78 + 10), int(g * .8 + 12), int(b * .85 + 22))


def glow_at(img, pts, r=26, k='jaune', a=.45):
    g = Image.new('RGBA', img.size); gd = ImageDraw.Draw(g)
    for x, y in pts:
        for i in range(4):
            rr = r * (1 - i * .22); gd.ellipse((x - rr, y - rr * .75, x + rr, y + rr * .75), fill=hx(k) + (int(255 * a * (i + 1) / 6),))
    out = img.copy(); out.alpha_composite(g); return out


def vignette(img, k, strength=.6):
    a = np.array(img).astype(float); hgt, wid = a.shape[:2]
    yy, xx = np.mgrid[0:hgt, 0:wid]; d = np.sqrt(((xx - wid / 2) / (wid / 2)) ** 2 + ((yy - hgt / 2) / (hgt / 2)) ** 2)
    v = np.clip((d - .9) / .5, 0, 1)
    v = np.round(v * 3) / 3 * strength                               # paliers, façon pixel art
    col = np.array(hx(k), float)
    a[..., :3] = a[..., :3] * (1 - v[..., None]) + col * v[..., None]
    return Image.fromarray(a.astype(np.uint8), 'RGBA')


def rain_frames(n=4, seed=3, w=W, h=H):
    rng = random.Random(seed); drops = [(rng.randint(0, w), rng.randint(0, h), rng.randint(5, 9)) for _ in range(260)]
    out = []
    for f in range(n):
        im = Image.new('RGBA', (w, h)); d = ImageDraw.Draw(im)
        for x, y, L in drops:
            yy = (y + f * h // n) % h; xx = (x - f * 6) % w
            d.line([(xx, yy), (xx - 2, yy + L)], fill=hx('ciel') + (170,))
        for i in range(30):
            x, y = rng.randint(0, w), rng.randint(0, h); r = 1 + (f + i) % 3
            d.ellipse((x - r * 2, y - r, x + r * 2, y + r), outline=hx('ciel') + (110,))
        out.append(im)
    return out


def mist_frames(n=8, bands=((60, 22), (150, 28), (240, 20)), w=W, h=H):
    out = []
    for f in range(n):
        im = Image.new('RGBA', (w, h)); d = ImageDraw.Draw(im)
        for j, (y, th) in enumerate(bands):
            for x in range(-80, w + 80, 70):
                xx = x + (f * 4 + j * 23) % 70
                d.ellipse((xx - 60, y - th // 2, xx + 60, y + th // 2), fill=hx('blanc') + (85,))
                d.ellipse((xx - 36, y - th // 3, xx + 36, y + th // 3), fill=hx('blanc') + (60,))
        out.append(im)
    return out


def heat_frames(img, y0, n=6, amp=1):
    a = np.array(img); out = []
    for f in range(n):
        b = a.copy()
        for y in range(y0, a.shape[0]):
            s = int(round(amp * math.sin(y / 3 + f * math.pi / 3)))
            if s: b[y] = np.roll(a[y], s, axis=0)
        out.append(Image.fromarray(b, 'RGBA'))
    return out


def save_gif(frames, path, ms=120, scale=1):
    fr = [f.convert('RGB') for f in frames]
    if scale > 1: fr = [f.resize((f.size[0] * scale, f.size[1] * scale), Image.NEAREST) for f in fr]
    pal = fr[0].quantize(colors=255, method=Image.MEDIANCUT)
    q = [f.quantize(palette=pal, dither=Image.NONE) for f in fr]
    q[0].save(path, save_all=True, append_images=q[1:], duration=ms, loop=0, disposal=1)


# ───────── tuiles 32×32 sans couture ─────────
def tile(base, layers, seed=1, kind=None):
    rng = random.Random(seed); im = Image.new('RGBA', (32, 32), c(base)); d = ImageDraw.Draw(im)
    def P_(x, y, k):
        d.point((x % 32, y % 32), fill=c(k))
    if kind == 'tiles':      # carrelage
        for i in range(0, 32, 16): d.line([(i, 0), (i, 31)], fill=c(layers[0])); d.line([(0, i), (31, i)], fill=c(layers[0]))
        for x, y in ((3, 3), (19, 19)): P_(x, y, layers[1])
        return im
    if kind == 'bricks':     # pavés / escaliers
        for y in range(0, 32, 8):
            d.line([(0, y), (31, y)], fill=c(layers[0]))
            for x in range((y // 8 % 2) * 8, 32, 16): d.line([(x, y), (x, y + 7)], fill=c(layers[0]))
            for x in range(0, 32, 4): P_(x + (y // 8) % 3, y + 3, layers[1])
        return im
    if kind == 'stairs':
        for y in range(0, 32, 8):
            d.rectangle((0, y, 31, y + 1), fill=c(layers[0])); d.rectangle((0, y + 6, 31, y + 7), fill=c(layers[1]))
        return im
    if kind == 'paddy':
        for x in range(2, 32, 6):
            for y in range(2, 32, 8): P_(x, y + 3, layers[0]); P_(x + 1, y + 1, layers[0]); P_(x + 2, y + 3, layers[0]); P_(x + 1, y + 2, layers[0])
        for x in range(0, 32, 5): P_(x, (x * 7) % 32, layers[1])
        return im
    if kind == 'water':
        for _ in range(7):
            x, y = rng.randrange(32), rng.randrange(32)
            for i in range(4): P_(x + i, y, layers[0])
            P_(x - 1, y + 1, layers[0]); P_(x + 4, y + 1, layers[0])
        return im
    for k, n, sz in layers:
        for _ in range(n):
            x, y = rng.randrange(32), rng.randrange(32)
            for dy in range(sz):
                for dx in range(sz):
                    if rng.random() < .85: P_(x + dx, y + dy, k)
    return im


# ───────── accessoires de décor ─────────
def tree(kind, s=1.0, seed=0):
    rng = random.Random(seed)
    if kind == 'eucalyptus':
        o = Small(int(30 * s), int(62 * s)); w, h = o.im.size
        o.r(w // 2 - 1, h // 3, w // 2 + 1, h - 1, 'pierre' if False else 'gris'); o.r(w // 2, h // 3, w // 2 + 1, h - 1, 'cendre')
        for i in range(6):
            cy = int(h * (.12 + i * .07)); r = int(w * (.28 + .05 * (i % 2)))
            o.e(w // 2 - r, cy - r // 2, w // 2 + r, cy + r // 2, 'eucalyptus' if i % 2 else sh('eucalyptus'))
        return o.done()
    if kind == 'jacaranda':
        o = Small(int(46 * s), int(44 * s)); w, h = o.im.size
        o.r(w // 2 - 2, h // 2, w // 2 + 1, h - 1, 'bois')
        for i in range(7):
            a = i * 0.9; cx = w // 2 + int(w * .26 * math.cos(a)); cy = int(h * .38 + h * .16 * math.sin(a)); r = int(w * .2)
            o.e(cx - r, cy - r, cx + r, cy + r, 'jacaranda')
        o.e(w // 2 - w // 4, h // 6, w // 2 + w // 5, h // 2, li('jacaranda'))
        for _ in range(int(20 * s)): o.px(rng.randint(3, w - 4), rng.randint(3, h // 2 + 6), 'magenta')
        return o.done()
    if kind == 'mango':
        o = Small(int(44 * s), int(42 * s)); w, h = o.im.size
        o.r(w // 2 - 2, h // 2, w // 2 + 2, h - 1, 'bois'); o.e(2, 2, w - 3, int(h * .72), 'profond'); o.e(5, 3, w - 6, int(h * .62), 'foret')
        o.e(8, 5, w // 2, h // 3, 'eucalyptus')
        return o.done()
    if kind == 'ravinala':        # arbre du voyageur : éventail
        o = Small(int(40 * s), int(50 * s)); w, h = o.im.size
        o.r(w // 2 - 2, int(h * .55), w // 2 + 1, h - 1, 'cendre')
        for i in range(9):
            a = math.pi * (0.1 + 0.8 * i / 8); x2 = w // 2 + int(w * .48 * math.cos(a)) * -1; y2 = int(h * .55 - h * .5 * math.sin(a))
            o.l([(w // 2, int(h * .55)), (x2, y2)], 'foret' if i % 2 else 'riz', 3)
        return o.done()
    if kind == 'baobab':
        o = Small(int(30 * s), int(80 * s)); w, h = o.im.size; tw = int(7 * s)
        o.p([(w // 2 - tw + 2, h // 5), (w // 2 + tw - 2, h // 5), (w // 2 + tw + 1, h - 1), (w // 2 - tw - 1, h - 1)], 'taxi')
        o.p([(w // 2 + 1, h // 5), (w // 2 + tw - 2, h // 5), (w // 2 + tw + 1, h - 1), (w // 2 + 2, h - 1)], 'paille'); o.l([(w // 2 - tw + 2, h // 5), (w // 2 - tw - 1, h - 1)], 'creme')
        for i in range(5):
            a = math.pi * (0.15 + 0.7 * i / 4); o.l([(w // 2, h // 5 + 2), (w // 2 + int(13 * math.cos(a)), h // 5 - int(12 * math.sin(a)))], 'paille', 2)
        o.e(w // 2 - 13, 0, w // 2 + 13, h // 6, 'eucalyptus')
        return o.done()
    if kind == 'spiny':           # forêt épineuse : colonnes à épines
        o = Small(int(22 * s), int(54 * s)); w, h = o.im.size
        for x in (w // 2 - 5, w // 2, w // 2 + 5):
            top = rng.randint(2, h // 3)
            o.r(x - 1, top, x + 1, h - 1, 'eucalyptus')
            for y in range(top, h - 2, 3): o.px(x - 2, y, 'riz'); o.px(x + 2, y + 1, 'riz')
        return o.done()
    if kind == 'octopus':
        o = Small(int(34 * s), int(40 * s)); w, h = o.im.size
        for i in range(5):
            x = 4 + i * (w - 8) // 4; o.l([(w // 2, h - 1), (x, 4 + (i % 2) * 6)], 'eucalyptus', 2)
            for y in range(6, h - 4, 4): o.px(x + (w // 2 - x) * (y - 4) // h, y, 'riz')
        return o.done()
    if kind == 'palm':
        o = Small(int(36 * s), int(56 * s)); w, h = o.im.size
        o.l([(w // 2, h - 1), (w // 2 + 3, h // 4)], 'bois', 3)
        for i in range(7):
            a = i * 2 * math.pi / 7; o.l([(w // 2 + 3, h // 4), (w // 2 + 3 + int(16 * math.cos(a)), h // 4 + int(8 * math.sin(a)) + 3)], 'foret', 2)
        return o.done()
    if kind == 'mangrove':
        o = Small(int(36 * s), int(30 * s)); w, h = o.im.size
        for x in range(4, w - 4, 5): o.l([(x, h - 1), (w // 2, h // 2)], 'bois')
        o.e(2, 0, w - 3, h // 2 + 2, 'profond'); o.e(6, 1, w - 8, h // 3, 'foret')
        return o.done()
    if kind == 'vanilla':         # tuteur + liane de vanille
        o = Small(10, 30); o.r(4, 4, 5, 29, 'bois')
        for y in range(4, 28, 3): o.px(3 + (y // 3) % 3, y, 'foret'); o.px(6 - (y // 3) % 2, y + 1, 'riz')
        o.e(1, 0, 8, 6, 'foret')
        return o.done()
    raise ValueError(kind)


def house_brick(w=52, h=30, roof='terre', wall='terre', storey=True, door='bois', balcony=True, seed=0):
    hh = h + (16 if storey else 0); o = Small(w + 10, hh + 18)
    x, y = 5, hh + 17
    o.r(x, y - hh, x + w, y, wall); o.r(x + w - 4, y - hh, x + w, y, sh(wall))
    for yy in range(y - hh + 3, y, 4): o.l([(x, yy), (x + w, yy)], sh(wall))
    o.p([(x - 4, y - hh), (x + 8, y - hh - 14), (x + w - 8, y - hh - 14), (x + w + 4, y - hh)], roof)
    o.l([(x - 4, y - hh), (x + w + 4, y - hh)], sh(roof)); o.l([(x + 8, y - hh - 14), (x + w - 8, y - hh - 14)], li(roof))
    for wx in range(x + 6, x + w - 8, 14):
        o.r(wx, y - hh + 6, wx + 6, y - hh + 14, 'nuit'); o.r(wx - 1, y - hh + 6, wx - 1, y - hh + 14, 'bois'); o.r(wx + 7, y - hh + 6, wx + 7, y - hh + 14, 'bois')
    if storey and balcony:
        o.r(x + 2, y - 16, x + w - 2, y - 15, 'bois')
        for bx in range(x + 2, x + w - 1, 3): o.px(bx, y - 14, 'bois')
    o.r(x + w // 2 - 4, y - 13, x + w // 2 + 4, y, door)
    return o.done()


def house_city(w=40, h=30, wall='ocre', roof='tole', seed=0):
    o = Small(w + 6, h + 16); x, y = 3, h + 15
    o.r(x, y - h, x + w, y, wall); o.r(x, y - h, x + w, y - h + 2, li(wall)); o.r(x + w - 3, y - h, x + w, y, sh(wall))
    o.p([(x - 3, y - h), (x + w // 2, y - h - 12), (x + w + 3, y - h)], roof); o.l([(x - 3, y - h), (x + w + 3, y - h)], sh(roof))
    for wx in range(x + 4, x + w - 6, 10): o.r(wx, y - h + 6, wx + 5, y - h + 13, 'nuit'); o.r(wx - 1, y - h + 6, wx - 1, y - h + 13, 'bois')
    o.r(x + 2, y - h + 15, x + w - 2, y - h + 16, 'bois')
    for bx in range(x + 2, x + w - 1, 3): o.px(bx, y - h + 17, 'bois')
    o.r(x + w // 2 - 3, y - 10, x + w // 2 + 3, y, 'bois')
    return o.done()


def stilt_house(w=40):
    o = Small(w + 8, 52); x = 4
    for px_ in (x + 3, x + w // 2, x + w - 3): o.r(px_, 34, px_ + 1, 51, 'bois')
    o.r(x, 18, x + w, 34, 'paille'); o.r(x, 18, x + w, 20, li('paille'))
    for xx in range(x + 2, x + w, 4): o.l([(xx, 20), (xx, 34)], 'bois')
    o.p([(x - 4, 18), (x + w // 2, 0), (x + w + 4, 18)], 'foret'); o.l([(x - 4, 18), (x + w + 4, 18)], 'profond')
    for i in range(6): o.l([(x + 2 + i * 7, 16), (x + w // 2, 2)], 'eucalyptus')
    o.r(x + w // 2 - 3, 24, x + w // 2 + 3, 34, 'peau1'); o.l([(x + w // 2, 34), (x + w // 2 + 6, 51)], 'bois')
    return o.done()


def granary():
    o = Small(26, 40)
    for x in (4, 20): o.r(x, 26, x + 1, 39, 'bois')
    o.r(2, 14, 23, 27, 'bois'); o.r(2, 14, 23, 15, li('bois')); o.p([(0, 15), (12, 0), (25, 15)], 'paille'); o.l([(0, 15), (25, 15)], 'bois')
    for x in (3, 21): o.r(x - 2, 25, x + 4, 26, 'cendre')     # disques anti-rats
    return o.done()


def well():
    o = Small(22, 26); o.e(0, 14, 21, 25, 'cendre'); o.e(3, 16, 18, 22, 'nuit'); o.r(2, 2, 3, 19, 'bois'); o.r(18, 2, 19, 19, 'bois'); o.r(1, 1, 20, 3, 'bois')
    o.l([(11, 3), (11, 14)], 'paille'); o.r(9, 12, 13, 16, 'tole'); return o.done()


def church(w=60):
    o = Small(w + 10, 74); x = 5
    o.r(x, 40, x + w, 73, 'blanc'); o.r(x + w - 4, 40, x + w, 73, 'gris'); o.p([(x - 4, 40), (x + w // 2, 24), (x + w + 4, 40)], 'tole')
    o.r(x + w // 2 - 7, 8, x + w // 2 + 7, 42, 'blanc'); o.p([(x + w // 2 - 9, 10), (x + w // 2, 0), (x + w // 2 + 9, 10)], 'tole')
    o.r(x + w // 2 - 3, 16, x + w // 2 + 3, 24, 'nuit'); o.r(x + w // 2 - 4, 58, x + w // 2 + 4, 73, 'bois')
    for wx in (x + 8, x + w - 14): o.r(wx, 48, wx + 5, 58, 'eau')
    o.r(x + w // 2, 0, x + w // 2, 0, 'encre') ; o.l([(x + w // 2, -1), (x + w // 2, 0)], 'encre')
    return o.done()


def school(w=80):
    o = Small(w + 30, 48); x = 5
    o.r(x, 18, x + w, 47, 'creme'); o.r(x, 18, x + w, 20, li('creme')); o.r(x + w - 3, 18, x + w, 47, 'taxi')
    o.p([(x - 4, 18), (x + 8, 6), (x + w - 8, 6), (x + w + 4, 18)], 'tole')
    for wx in range(x + 6, x + w - 8, 14): o.r(wx, 26, wx + 7, 36, 'eau'); o.l([(wx + 3, 26), (wx + 3, 36)], 'blanc')
    o.r(x + w // 2 - 4, 34, x + w // 2 + 4, 47, 'bois')
    o.r(x + w + 14, 0, x + w + 14, 47, 'gris')               # mât (sans drapeau réel)
    return o.done()


def shop(w=46):
    o = Small(w + 10, 44); x = 5
    o.r(x, 12, x + w, 43, 'eau'); o.r(x, 12, x + w, 14, li('eau')); o.p([(x - 3, 12), (x + w // 2, 2), (x + w + 3, 12)], 'tole')
    o.r(x + 4, 22, x + w - 4, 36, 'nuit'); o.r(x + 2, 34, x + w - 2, 38, 'bois')
    for i, k in enumerate(('jaune', 'fady', 'riz', 'blanc', 'ocre', 'eau')): o.r(x + 6 + i * 6, 25, x + 9 + i * 6, 30, k)
    return o.done()


def goal():
    o = Small(40, 22); o.r(0, 0, 39, 1, 'blanc'); o.r(0, 0, 1, 21, 'blanc'); o.r(38, 0, 39, 21, 'blanc')
    for x in range(4, 38, 4): o.l([(x, 2), (x - 2, 12)], 'gris')
    return o.done()


def tomb_hill():
    o = Small(60, 30); o.p([(0, 29), (6, 10), (54, 10), (59, 29)], 'cendre'); o.r(6, 10, 54, 13, 'gris')
    for y in (16, 22): o.l([(3, y), (57, y)], 'tole')
    o.r(26, 18, 34, 29, 'tole'); o.r(48, 0, 52, 10, 'gris')
    return o.done()


def kitchen_fire(n=3):
    o = Small(16 * n + 8, 26)
    for i in range(n):
        x = 4 + i * 16
        for j, k in enumerate(('fady', 'ocre', 'jaune')): o.e(x + j, 18 + j, x + 12 - j, 24, k)
        o.e(x - 1, 6, x + 13, 20, 'encre'); o.e(x, 5, x + 12, 12, 'tole'); o.e(x + 2, 6, x + 10, 10, 'creme')
    for i in range(5): o.l([(2 + i * 3, 25), (8 + i * 3, 21)], 'bois')
    return o.done()


def mortar(): o = Small(12, 12); o.e(0, 0, 11, 5, 'bois'); o.r(1, 2, 10, 11, 'bois'); o.e(2, 0, 9, 4, 'peau1'); return o.done()
def chair(): o = Small(10, 14); o.r(0, 6, 9, 8, 'bois'); o.r(0, 0, 1, 13, 'bois'); o.r(8, 6, 9, 13, 'bois'); o.r(0, 0, 9, 2, 'bois'); return o.done()
def bench(w=30): o = Small(w, 10); o.r(0, 2, w - 1, 4, 'bois'); o.r(2, 4, 3, 9, 'bois'); o.r(w - 4, 4, w - 3, 9, 'bois'); return o.done()


def pole(h=56):
    o = Small(18, h); o.r(8, 0, 9, h - 1, 'bois'); o.r(1, 3, 16, 4, 'bois'); [o.r(x, 1, x, 2, 'blanc') for x in (2, 8, 15)]; return o.done()


def wires(layer, poles, sag=10, n=4):
    for (x0, y0), (x1, y1) in zip(poles, poles[1:]):
        for k in range(n):
            mid = ((x0 + x1) // 2 + k * 3 - 4, max(y0, y1) + sag - 4 + k * 3)
            layer.l([(x0 - 6 + k * 4, y0), mid, (x1 - 6 + k * 4, y1)], 'encre')


def booth(): o = Small(40, 34); o.r(0, 6, 39, 33, 'tole'); o.r(0, 6, 39, 9, 'creme'); o.r(4, 12, 35, 20, 'ciel'); o.r(14, 0, 25, 6, 'jaune'); return o.done()
def stanchion(): o = Small(4, 12); o.r(1, 2, 2, 11, 'tole'); o.r(0, 0, 3, 2, 'gris'); return o.done()
def barrier(w=60): o = Small(w, 12); o.r(0, 2, w - 1, 3, 'gris'); o.r(0, 7, w - 1, 8, 'gris'); [o.r(x, 0, x + 1, 11, 'tole') for x in range(0, w, 14)]; return o.done()
def ticket_booth(k='ocre'):
    o = Small(64, 40); o.r(0, 8, 63, 39, 'blanc'); o.r(0, 0, 63, 10, k); o.r(0, 0, 63, 1, li(k)); o.r(8, 18, 34, 32, 'nuit'); o.r(10, 20, 32, 30, 'tole'); o.r(42, 16, 56, 39, 'bois')
    return o.done()
def sign_board(k='jaune'): o = Small(22, 18); o.r(0, 0, 21, 9, k); [o.l([(3, y), (17 - y % 5, y)], 'nuit') for y in (3, 6)]; o.r(10, 10, 11, 17, 'bois'); return o.done()
def kiln():
    o = Small(40, 34); o.p([(2, 33), (6, 6), (34, 6), (38, 33)], 'terre')
    for y in range(9, 33, 4):
        o.l([(4, y), (36, y)], 'laterite')
        for x in range(6 + (y // 4 % 2) * 4, 34, 8): o.l([(x, y), (x, y + 3)], 'laterite')
    o.r(16, 26, 24, 33, 'encre'); o.e(14, 0, 22, 6, 'gris'); o.e(18, -2, 28, 4, 'cendre')
    return o.done()
def stall_p(w=40, cloth='magenta', goods=('ocre', 'riz', 'fady', 'jaune')):
    from kit import stall
    return stall(w, cloth, goods)
def parasol_p(k='jaune', r=15):
    from kit import parasol
    return parasol(k, r)
def mat_p(w=40, h=18):
    from kit import mat
    return mat(w, h)
def pirogue_p(): o = Small(48, 12); o.p([(0, 2), (47, 2), (42, 10), (5, 10)], 'bois'); o.l([(1, 2), (46, 2)], li('bois')); o.l([(5, 9), (42, 9)], 'peau1'); return o.done()
