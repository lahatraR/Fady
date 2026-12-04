"""FADY — moteur de personnages pixel art 32×32, modulaire.
Chaque pièce est un calque 32×32 ; les calques s'empilent dans l'ordre LAYERS.
Ancrage aux pieds : (16, 29). Vues : down (face), right (profil), up (dos) ; left = miroir de right.
Lumière en haut à gauche. Contour encre sur la silhouette extérieure seulement."""
from pal28 import P, SHADE, LIGHT, hx

N = 32
LAYERS = ['back', 'body', 'bottom', 'shoes', 'top', 'over', 'hair', 'head', 'hand']


def sh(c): return SHADE.get(c, c)
def li(c): return LIGHT.get(c, c)


class L:
    def __init__(s): s.g = [[None] * N for _ in range(N)]
    def px(s, x, y, c):
        if 0 <= x < N and 0 <= y < N and c: s.g[y][x] = c
    def rect(s, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1): s.px(x, y, c)
    def get(s, x, y): return s.g[y][x] if 0 <= x < N and 0 <= y < N else None
    def shade_box(s, x0, y0, x1, y1, c, right=True, bottom=True, light=True):
        s.rect(x0, y0, x1, y1, c)
        if right: s.rect(x1, y0, x1, y1, sh(c))
        if bottom: s.rect(x0, y1, x1, y1, sh(c))
        if light: s.px(x0, y0, li(c))
    def mirror(s):
        o = L(); o.g = [row[::-1] for row in s.g]; return o


# ───────── gabarits de corps ─────────
AGES = {
    #        tête: haut, hauteur, largeur ; torse haut, bas ; jambes haut
    'adult': dict(hy0=4, hh=10, hw=10, tt=14, tb=21, lt=22),
    'teen':  dict(hy0=6, hh=9, hw=10, tt=15, tb=21, lt=22),
    'child': dict(hy0=10, hh=9, hw=10, tt=19, tb=23, lt=24),
    'kid':   dict(hy0=12, hh=8, hw=8, tt=20, tb=23, lt=24),
    'elder': dict(hy0=5, hh=10, hw=10, tt=15, tb=21, lt=22),
}
BUILDS = {'slim': 8, 'regular': 10, 'broad': 12}


def body_geo(age, build, dir):
    a = dict(AGES[age]); a['age'] = age; a['dir'] = dir
    tw = BUILDS[build] if age in ('adult', 'elder', 'teen') else 8
    if age == 'teen': tw = min(tw, 10)
    a['tw'] = tw
    a['hy1'] = a['hy0'] + a['hh'] - 1
    a['hx0'] = 16 - a['hw'] // 2; a['hx1'] = a['hx0'] + a['hw'] - 1
    a['x0'] = 16 - tw // 2; a['x1'] = a['x0'] + tw - 1
    a['lw'] = 4 if tw >= 12 else 3
    a['eye'] = a['hy0'] + (5 if a['hh'] >= 9 else 4)
    a['stoop'] = (age == 'elder' and build != 'upright')
    # profil : torse plus étroit
    if dir == 'right':
        sw = 6 if tw <= 10 else 8
        a['sx0'] = 16 - sw // 2; a['sx1'] = a['sx0'] + sw - 1
    return a


def body(G, skin, feet=True):
    """Peau : tête, cou, bras, mains, jambes, pieds. Dessin de la face incluse."""
    l = L(); d = G['dir']; hx0, hx1, hy0, hy1 = G['hx0'], G['hx1'], G['hy0'], G['hy1']
    tt, tb, lt = G['tt'], G['tb'], G['lt']; S = sh(skin)
    off = 1 if (G['age'] == 'elder' and d == 'right') else 0
    # tête arrondie
    l.rect(hx0 + off, hy0, hx1 + off, hy1, skin)
    for (x, y) in ((hx0, hy0), (hx1, hy0), (hx0, hy1), (hx1, hy1)): l.g[y][x + off] = None
    l.rect(hx1 + off, hy0 + 1, hx1 + off, hy1 - 1, S); l.rect(hx0 + 1 + off, hy1, hx1 - 1 + off, hy1, S)
    l.px(hx0 + 1 + off, hy0, li(skin))
    # cou
    l.rect(14 + off // 1, hy1 + 1, 17, tt, S)
    if d in ('down', 'up'):
        x0, x1 = G['x0'], G['x1']
        # bras + mains
        l.rect(x0 - 2, tt + 1, x0 - 1, tb, skin); l.rect(x1 + 1, tt + 1, x1 + 2, tb, S)
        l.rect(x0 - 2, tb + 1, x0 - 1, tb + 1, skin); l.rect(x1 + 1, tb + 1, x1 + 2, tb + 1, S)
        # torse (peau nue, couvert ensuite)
        l.rect(x0, tt + 1, x1, tb, skin); l.rect(x0 + 1, tt, x1 - 1, tt, skin)
        lw = G['lw']
        l.rect(16 - lw, lt, 15 + lw, lt, skin)
        l.rect(16 - lw, lt + 1, 14, 26, skin); l.rect(17, lt + 1, 15 + lw, 26, S)
        if feet:
            l.rect(16 - lw, 27, 14, 27, skin); l.rect(17, 27, 15 + lw, 27, S)
            l.rect(15 - lw, 28, 14, 28, skin); l.rect(17, 28, 16 + lw, 28, S)
        if d == 'down':
            e = G['eye']; ex0, ex1 = hx0 + 2, hx1 - 2
            l.rect(ex0, e, ex0, e + 1, 'encre'); l.rect(ex1, e, ex1, e + 1, 'encre')
            if skin in ('peau1', 'peau2'): l.px(ex0, e, 'gris' if skin == 'peau1' else 'taxi'); l.px(ex1, e, 'gris' if skin == 'peau1' else 'taxi')
            my = min(hy1 - 1, e + 3)
            l.rect(15, my, 16, my, sh(S) if skin in ('peau3', 'peau4') else 'laterite')
            l.px(hx0 - 1, e + 1, skin); l.px(hx1 + 1, e + 1, S)
    else:  # profil droit
        sx0, sx1 = G['sx0'] + off, G['sx1'] + off
        l.rect(sx0, tt + 1, sx1, tb, skin); l.rect(sx0 + 1, tt, sx1 - 1, tt, skin)
        lw = G['lw']
        l.rect(13, lt, 18, lt, skin)
        l.rect(13, lt + 1, 15, 26, S); l.rect(16, lt + 1, 18, 26, skin)
        if feet:
            l.rect(13, 27, 15, 27, S); l.rect(16, 27, 18, 27, skin)
            l.rect(13, 28, 16, 28, S); l.rect(16, 28, 19, 28, skin)
        # bras (devant le torse)
        l.rect(15 + off, tt + 1, 16 + off, tb, S); l.rect(15 + off, tb + 1, 16 + off, tb + 1, skin)
        e = G['eye']
        l.rect(hx1 - 2 + off, e, hx1 - 2 + off, e + 1, 'encre')
        if skin in ('peau1', 'peau2'): l.px(hx1 - 2 + off, e, 'gris' if skin == 'peau1' else 'taxi')
        l.px(hx1 + 1 + off, e + 1, skin); l.px(hx1 + 1 + off, e + 2, S)
        l.px(hx1 - 1 + off, min(hy1 - 1, e + 3), 'laterite' if skin != 'peau1' else 'encre')
        l.px(hx0 + 3 + off, e + 1, S)  # oreille
    return l

# ───────── coiffures ─────────
HAIR_STYLES = ['coily', 'afro', 'braids', 'bun', 'straight', 'shaved', 'white', 'scarf', 'graying', 'white_bun']


def hair(G, style, col='peau1', col2='magenta'):
    l = L(); d = G['dir']; hx0, hx1, hy0, hy1 = G['hx0'], G['hx1'], G['hy0'], G['hy1']
    off = 1 if (G['age'] == 'elder' and d == 'right') else 0
    hx0 += off; hx1 += off
    if style in ('white', 'white_bun'): col = 'gris'
    if style == 'shaved':
        c = 'peau1' if col == 'peau1' else col
        if d == 'down': l.rect(hx0 + 1, hy0, hx1 - 1, hy0, c); [l.px(x, hy0 + 1, c) for x in range(hx0 + 1, hx1, 2)]
        elif d == 'up': l.rect(hx0 + 1, hy0, hx1 - 1, hy0 + 4, c)
        else: l.rect(hx0 + 1, hy0, hx1 - 2, hy0, c); l.rect(hx0, hy0 + 1, hx0 + 2, hy0 + 4, c)
        return l
    if style == 'scarf':
        f = col2; F = sh(f)
        if d == 'down':
            l.rect(hx0, hy0 - 2, hx1, hy0 + 2, f); l.px(hx0, hy0 - 2, None); l.px(hx1, hy0 - 2, None)
            l.rect(hx0 - 1, hy0, hx0 - 1, hy0 + 3, f); l.rect(hx1 + 1, hy0, hx1 + 1, hy0 + 3, F)
            l.rect(hx0 + 1, hy0 + 2, hx1 - 1, hy0 + 2, F)
            for x in range(hx0 + 1, hx1, 3): l.px(x, hy0, 'creme' if f != 'creme' else 'ocre')
            l.rect(hx1 - 1, hy0 - 4, hx1, hy0 - 3, f); l.px(hx1, hy0 - 3, F)
        else:
            x1 = hx1 - 2 if d == 'right' else hx1
            l.rect(hx0, hy0 - 2, x1, hy0 + 2, f); l.px(hx0, hy0 - 2, None)
            l.rect(hx0 - 1, hy0, hx0 + 1, hy0 + 6, F if d == 'right' else f)
            if d == 'up': l.rect(hx0, hy0, hx1, hy1 - 2, f); l.rect(hx1, hy0, hx1, hy1 - 2, F)
            for x in range(hx0 + 1, x1, 3): l.px(x, hy0, 'creme' if f != 'creme' else 'ocre')
            l.rect(hx0 - 2, hy0 - 2, hx0 - 1, hy0 - 1, f)
        return l
    H, Hs, Hl = col, sh(col), li(col)
    if d == 'down':
        top = hy0 - (2 if style == 'afro' else 1)
        ext = 2 if style == 'afro' else 0
        l.rect(hx0 - ext, top, hx1 + ext, hy0 + 2, H)
        l.px(hx0 - ext, top, None); l.px(hx1 + ext, top, None)
        if style == 'afro':
            l.rect(hx0 - 2, hy0 + 3, hx0 - 1, hy0 + 5, H); l.rect(hx1 + 1, hy0 + 3, hx1 + 2, hy0 + 5, Hs)
            l.rect(hx0 - 1, top - 1, hx1 + 1, top - 1, H)
        l.px(hx0, hy0 + 3, H); l.px(hx1, hy0 + 3, Hs)
        l.rect(hx1 + ext, top + 1, hx1 + ext, hy0 + 2, Hs)
        if style in ('coily', 'afro', 'graying', 'braids'):
            for x in range(hx0 + 1 - ext, hx1 + ext, 3): l.px(x, top + 1, Hl)
            for x in range(hx0 + 2 - ext, hx1 + ext, 4): l.px(x, top, Hl)
        if style == 'graying':
            for x in (hx0, hx0 + 1, hx1, hx1 - 1): l.px(x, hy0 + 2, 'gris')
            l.px(hx0 + 3, top + 1, 'gris'); l.px(hx1 - 2, top, 'gris')
        if style == 'straight':
            l.rect(hx0 - 1, hy0, hx0 - 1, hy1 + 3, H); l.rect(hx1 + 1, hy0, hx1 + 1, hy1 + 3, Hs)
            l.rect(hx0, hy0 + 3, hx0, hy1 + 3, H); l.rect(hx1, hy0 + 3, hx1, hy1 + 3, Hs)
            l.rect(hx0 + 2, hy0 + 2, hx0 + 4, hy0 + 2, H); l.px(hx0 + 3, hy0, Hl); l.px(hx0 + 4, hy0, Hl)
        if style == 'braids':
            for x in (hx0 - 1, hx1 + 1):
                l.rect(x, hy0 + 1, x, hy1 + 4, H if x < 16 else Hs)
                for y in range(hy0 + 2, hy1 + 4, 2): l.px(x, y, Hl)
                l.px(x, hy1 + 5, 'ocre')
            l.rect(15, top, 16, hy0 + 1, Hs) if False else None
        if style in ('bun', 'white_bun'):
            l.rect(14, top - 2, 17, top - 1, H); l.rect(15, top - 3, 16, top - 3, H); l.rect(17, top - 2, 17, top - 1, Hs); l.px(15, top - 3, Hl)
            l.rect(hx0 + 1, hy0 + 2, hx1 - 1, hy0 + 2, None)
    elif d == 'up':
        ext = 2 if style == 'afro' else 0
        top = hy0 - (2 if style == 'afro' else 1)
        l.rect(hx0 - ext, top, hx1 + ext, hy1 - 2, H); l.px(hx0 - ext, top, None); l.px(hx1 + ext, top, None)
        l.rect(hx1 + ext, top + 1, hx1 + ext, hy1 - 2, Hs)
        for y in range(top + 1, hy1 - 2, 2):
            for x in range(hx0 + (y % 4 == 1) * 2, hx1 + 1, 4): l.px(x, y, Hl)
        if style == 'straight':
            l.rect(hx0 - 1, hy0, hx1 + 1, hy1 + 3, H); l.rect(hx1 + 1, hy0, hx1 + 1, hy1 + 3, Hs)
        if style == 'braids':
            for x in range(hx0, hx1 + 1, 2):
                l.rect(x, hy1 - 2, x, hy1 + 4, H); l.px(x, hy1 + 5, 'ocre')
        if style in ('bun', 'white_bun'):
            l.rect(14, hy0 - 2, 17, hy0 + 1, H); l.rect(17, hy0 - 2, 17, hy0 + 1, Hs); l.px(14, hy0 - 2, Hl)
        if style == 'graying':
            for x in range(hx0, hx1 + 1, 3): l.px(x, hy1 - 2, 'gris')
    else:  # profil droit
        ext = 2 if style == 'afro' else 0
        top = hy0 - (2 if style == 'afro' else 1)
        l.rect(hx0 - ext, top, hx1 - 1, hy0 + 1, H); l.px(hx0 - ext, top, None); l.px(hx1 - 1, top, None)
        l.rect(hx0 - ext, hy0 + 2, hx0 + 2, hy1 - (1 if style != 'straight' else -3), H)
        l.rect(hx0 + 3, hy0 + 2, hx1 - 4, hy0 + 2, H)
        l.rect(hx0 - ext, hy0 + 2, hx0 - ext, hy1 - 1, Hs)
        if style in ('coily', 'afro', 'graying', 'braids'):
            for x in range(hx0 + 1 - ext, hx1 - 1, 3): l.px(x, top + 1, Hl)
        if style == 'graying':
            for y in range(hy0 + 2, hy0 + 6): l.px(hx0 + 2, y, 'gris')
        if style == 'braids':
            l.rect(hx0 - 1, hy0 + 2, hx0 - 1, hy1 + 5, Hs)
            for y in range(hy0 + 3, hy1 + 5, 2): l.px(hx0 - 1, y, Hl)
            l.px(hx0 - 1, hy1 + 6, 'ocre')
        if style in ('bun', 'white_bun'):
            l.rect(hx0 - 2, hy0 - 2, hx0 + 1, hy0 + 1, H); l.px(hx0 - 2, hy0 - 2, Hl); l.rect(hx0 - 2, hy0 + 1, hx0 + 1, hy0 + 1, Hs)
        if style == 'straight':
            l.rect(hx0 - 1, hy0 + 1, hx0 + 2, hy1 + 3, H); l.rect(hx0 - 1, hy0 + 1, hx0 - 1, hy1 + 3, Hs)
    return l

# ───────── hauts ─────────
TOPS = ['tshirt', 'shirt', 'polo', 'tank', 'jacket', 'sweater', 'blouse', 'dress', 'tunic', 'suit']


def top(G, kind, col, col2=None, pattern='plain'):
    l = L(); d = G['dir']; tt, tb = G['tt'], G['tb']
    off = 1 if (G['age'] == 'elder' and d == 'right') else 0
    C, S = col, sh(col)
    long_ = kind in ('shirt', 'jacket', 'sweater', 'tunic', 'suit')
    sleeves = kind not in ('tank',)
    bottom_ = tb + (4 if kind == 'tunic' else 0)
    if d in ('down', 'up'):
        x0, x1 = G['x0'], G['x1']
        l.rect(x0, tt + 1, x1, bottom_, C); l.rect(x0 + 1, tt, x1 - 1, tt, C)
        if kind == 'tunic': l.rect(x0 - 1, tb + 1, x1 + 1, bottom_, C)
        l.rect(x1 - (1 if kind != 'tunic' else 0), tt + 1, x1 + (1 if kind == 'tunic' else 0), bottom_, S)
        if d == 'down':
            if kind in ('tshirt', 'tank', 'blouse', 'dress', 'sweater', 'polo', 'tunic'):
                l.rect(14, tt, 17, tt, None)  # encolure
            if kind == 'blouse': l.px(15, tt + 1, None); l.px(16, tt + 1, None)
            if kind in ('shirt', 'polo', 'suit'):
                l.px(14, tt, 'blanc' if kind == 'suit' else li(C)); l.px(17, tt, 'blanc' if kind == 'suit' else li(C))
                l.rect(15, tt, 16, tt, None)
            if kind == 'shirt':
                for y in range(tt + 2, tb + 1, 2): l.px(16, y, S)
            if kind in ('jacket', 'suit'):
                inner = col2 or 'blanc'
                l.rect(15, tt, 16, tb - 1, inner); l.rect(15, tt, 16, tt, None)
                if kind == 'suit': l.rect(15, tt + 1, 16, tt + 1, 'blanc'); l.rect(15, tt + 2, 16, tb - 2, col2 or 'blanc')
        if sleeves:
            if long_:
                l.rect(x0 - 2, tt + 1, x0 - 1, tb, C); l.rect(x1 + 1, tt + 1, x1 + 2, tb, S)
            else:
                l.rect(x0 - 2, tt + 1, x0 - 1, tt + 2, C); l.rect(x1 + 1, tt + 1, x1 + 2, tt + 2, S)
        if kind == 'sweater': l.rect(x0, tb, x1, tb, S)
    else:
        sx0, sx1 = G['sx0'] + off, G['sx1'] + off
        l.rect(sx0, tt + 1, sx1, bottom_, C); l.rect(sx0 + 1, tt, sx1 - 1, tt, C)
        if kind == 'tunic': l.rect(sx0 - 1, tb + 1, sx1 + 1, bottom_, C)
        l.rect(sx0, tt + 1, sx0, bottom_, S)
        if kind in ('shirt', 'polo', 'suit'): l.px(sx1, tt, 'blanc' if kind == 'suit' else li(C))
        if kind in ('jacket', 'suit'): l.rect(sx1, tt + 1, sx1, tb - 1, col2 or 'blanc')
        if sleeves:
            if long_: l.rect(15 + off, tt + 1, 16 + off, tb, S if kind != 'suit' else S)
            else: l.rect(15 + off, tt + 1, 16 + off, tt + 2, S)
    if pattern == 'stripes' and col2:
        for y in range(tt + 2, bottom_ + 1, 2):
            for x in range(N):
                if l.g[y][x] in (C, S): l.g[y][x] = col2 if l.g[y][x] == C else sh(col2)
    if pattern == 'print' and col2:
        for y in range(tt + 1, bottom_ + 1):
            for x in range(N):
                if l.g[y][x] == C and (x + 2 * y) % 4 == 0: l.g[y][x] = col2
    return l

# ───────── bas ─────────
BOTTOMS = ['pants', 'jeans', 'shorts', 'skirt', 'long_skirt', 'wrap']


def bottom(G, kind, col, col2=None):
    l = L(); d = G['dir']; lt = G['lt']; C, S = col, sh(col)
    if kind == 'jeans': C, S = 'jean', 'nuit'
    lw = G['lw']
    if d in ('down', 'up'):
        L0, R1 = 16 - lw, 15 + lw
        if kind in ('pants', 'jeans'):
            l.rect(L0, lt, R1, lt, C); l.rect(L0, lt + 1, 14, 26, C); l.rect(17, lt + 1, R1, 26, S)
            if kind == 'jeans': l.px(L0 + 1, lt + 2, 'tole'); l.px(L0 + 1, lt + 4, 'tole')
        elif kind == 'shorts':
            l.rect(L0, lt, R1, lt + 1, C); l.rect(17, lt + 1, R1, lt + 1, S); l.rect(L0, lt + 2, 14, lt + 2, C); l.rect(17, lt + 2, R1, lt + 2, S)
        elif kind == 'skirt':
            l.rect(L0, lt - 1, R1, lt, C); l.rect(L0 - 1, lt + 1, R1 + 1, lt + 2, C); l.rect(R1, lt - 1, R1 + 1, lt + 2, S)
            l.rect(L0 - 1, lt + 2, R1 + 1, lt + 2, S)
        else:  # long_skirt / wrap (pagne, lambahoany)
            for i, y in enumerate(range(lt - 1, 27)):
                w = min(1 + i // 2, 2)
                l.rect(L0 - w + 1, y, R1 + w - 1, y, C); l.px(R1 + w - 1, y, S)
            if col2:
                l.rect(L0 - 1, 25, R1 + 1, 25, col2); l.rect(L0 - 1, lt + 1, R1 + 1, lt + 1, col2) if kind == 'wrap' else None
            if kind == 'wrap':
                for y in range(lt + 2, 25, 2): l.px(R1 - 1, y, S)
    else:
        if kind in ('pants', 'jeans'):
            l.rect(13, lt, 18, lt, C); l.rect(13, lt + 1, 15, 26, S); l.rect(16, lt + 1, 18, 26, C)
        elif kind == 'shorts':
            l.rect(13, lt, 18, lt + 2, C); l.rect(13, lt + 1, 15, lt + 2, S)
        elif kind == 'skirt':
            l.rect(12, lt - 1, 19, lt + 2, C); l.rect(12, lt - 1, 12, lt + 2, S); l.rect(12, lt + 2, 19, lt + 2, S)
        else:
            for i, y in enumerate(range(lt - 1, 27)):
                w = min(1 + i // 2, 2)
                l.rect(13 - w + 1, y, 18 + w - 1, y, C); l.px(13 - w + 1, y, S)
            if col2:
                l.rect(12, 25, 19, 25, col2)
                if kind == 'wrap': l.rect(12, lt + 1, 19, lt + 1, col2)
    return l

# ───────── chaussures ─────────
SHOES = ['barefoot', 'sandals', 'sneakers', 'dress_shoes']


def shoes(G, kind, col='blanc'):
    l = L(); d = G['dir']; lw = G['lw']
    if kind == 'barefoot': return l
    if d in ('down', 'up'):
        segs = ((15 - lw, 14), (17, 16 + lw))
        for i, (a, b) in enumerate(segs):
            if kind == 'sandals':
                l.rect(a, 28, b, 28, 'bois'); l.px((a + b) // 2 + (0 if i else 1), 27, 'ocre')
            elif kind == 'sneakers':
                l.rect(a + (1 if i == 0 else 0), 27, b - (1 if i else 0), 27, col); l.rect(a, 28, b, 28, 'gris')
                l.px(a + 1 if i == 0 else b - 1, 27, 'eau' if col == 'blanc' else 'blanc')
            else:
                l.rect(a + (1 if i == 0 else 0), 27, b - (1 if i else 0), 28, 'nuit'); l.px(a + 1, 27, 'tole')
    else:
        for (a0, a1, b0, b1, dark) in ((13, 15, 13, 16, True), (16, 18, 16, 19, False)):
            if kind == 'sandals':
                l.rect(b0, 28, b1, 28, 'bois'); l.px(a0 + 1, 27, 'ocre')
            elif kind == 'sneakers':
                l.rect(a0, 27, a1, 27, sh(col) if dark else col); l.rect(b0, 28, b1, 28, 'gris')
                if not dark: l.px(b1 - 1, 27, 'eau' if col == 'blanc' else 'blanc')
            else:
                l.rect(a0, 27, a1, 27, 'nuit'); l.rect(b0, 28, b1, 28, 'nuit'); l.px(b1 - 1, 27, 'tole') if not dark else None
    return l

# ───────── accessoires ─────────
ACCESSORIES = ['lamba', 'straw_hat', 'satroka', 'cap', 'backpack', 'sobika', 'baby_back', 'umbrella', 'phone',
               'jerrycan', 'suitcase', 'market_bag', 'cane', 'staff', 'glasses', 'mustache', 'necklace', 'apron', 'book', 'seed_pouch']


def acc(G, kind, col='blanc', col2='ocre', skin='peau2'):
    """Renvoie {calque: L}."""
    d = G['dir']; tt, tb, lt = G['tt'], G['tb'], G['lt']
    hx0, hx1, hy0, hy1 = G['hx0'], G['hx1'], G['hy0'], G['hy1']
    off = 1 if (G['age'] == 'elder' and d == 'right') else 0
    out = {}
    def lay(name):
        if name not in out: out[name] = L()
        return out[name]
    if d == 'right': x0, x1 = G['sx0'] + off, G['sx1'] + off
    else: x0, x1 = G['x0'], G['x1']
    if kind == 'lamba':
        l = lay('over'); C, S = col, sh(col)
        if d == 'down':
            # posé sur les deux épaules, ouvert devant ; un pan tombe sur le bras gauche
            l.rect(x0 - 2, tt, x0 + 1, tb + 1, C); l.rect(x1 - 1, tt, x1 + 2, tb - 1, S)
            l.rect(x0 + 1, tt, x0 + 2, tt, C); l.rect(x1 - 2, tt, x1 - 1, tt, S)
            l.rect(x0 + 1, tt + 1, x0 + 1, tb + 1, S)
            l.rect(x0 - 2, tb + 1, x0 + 1, tb + 1, col2); l.rect(x1 - 1, tb - 1, x1 + 2, tb - 1, col2)
            l.px(x0 - 1, tt + 3, S); l.px(x0, tt + 6, S)
        elif d == 'up':
            l.rect(x0 - 2, tt, x1 + 2, tb + 2, C); l.rect(x1 + 1, tt, x1 + 2, tb + 2, S)
            for y in range(tt + 2, tb + 2, 3): l.px(x0 + 2, y, S); l.px(x1 - 2, y + 1, S)
            l.rect(x0 - 2, tb + 2, x1 + 2, tb + 2, col2)
        else:
            l.rect(x0 - 1, tt, x1, tt + 2, C); l.rect(x0 - 2, tt + 2, x0, tb + 2, S)
            l.rect(x0 - 2, tb + 2, x0, tb + 2, col2)
            l.rect(15 + off, tt + 1, 16 + off, tb - 1, C); l.rect(16 + off, tt + 1, 16 + off, tb - 1, S)
            l.rect(15 + off, tb - 1, 16 + off, tb - 1, col2)
    elif kind in ('straw_hat', 'satroka'):
        l = lay('head'); C = 'paille'; S = sh(C)
        if kind == 'straw_hat':
            l.rect(hx0 + 2 + off, hy0 - 3, hx1 - 2 + off, hy0, C); l.rect(hx0 + 2 + off, hy0, hx1 - 2 + off, hy0, col2 if col2 != 'ocre' else 'laterite')
            l.rect(hx0 - 2 + off, hy0 + 1, hx1 + 2 + off, hy0 + 1, C); l.rect(hx1 - 2 + off, hy0 - 3, hx1 - 2 + off, hy0 - 1, S)
            l.rect(hx0 - 2 + off, hy0 + 1, hx0 - 1 + off, hy0 + 1, S if d == 'right' else C)
            if d == 'up': l.rect(hx0 - 2, hy0 + 1, hx1 + 2, hy0 + 2, C)
            l.px(hx0 + 3 + off, hy0 - 3, li(C))
        else:  # satroka (forme à valider)
            l.rect(hx0 + 2 + off, hy0 - 4, hx1 - 2 + off, hy0, C); l.px(hx0 + 2 + off, hy0 - 4, None); l.px(hx1 - 2 + off, hy0 - 4, None)
            l.rect(hx0 + 2 + off, hy0 - 1, hx1 - 2 + off, hy0 - 1, 'nuit')
            l.rect(hx0 - 1 + off, hy0 + 1, hx1 + 1 + off, hy0 + 1, C); l.rect(hx1 - 2 + off, hy0 - 3, hx1 - 2 + off, hy0, S)
            l.px(hx0 + 3 + off, hy0 - 4, li(C))
    elif kind == 'cap':
        l = lay('head'); C, S = col, sh(col)
        if d == 'down':
            l.rect(hx0, hy0 - 1, hx1, hy0 + 1, C); l.px(hx0, hy0 - 1, None); l.px(hx1, hy0 - 1, None)
            l.rect(hx0 + 1, hy0 + 2, hx1 - 1, hy0 + 2, S); l.rect(hx1, hy0, hx1, hy0 + 1, S)
        elif d == 'up':
            l.rect(hx0, hy0 - 1, hx1, hy0 + 2, C); l.px(15, hy0 + 2, None); l.px(16, hy0 + 2, None)
        else:
            l.rect(hx0, hy0 - 1, hx1 - 1, hy0 + 1, C); l.px(hx0, hy0 - 1, None)
            l.rect(hx1 - 1, hy0 + 2, hx1 + 3, hy0 + 2, S)
    elif kind == 'backpack':
        C, S = col, sh(col)
        if d == 'down':
            l = lay('over'); l.rect(x0, tt + 1, x0, tt + 6, S); l.rect(x1, tt + 1, x1, tt + 6, S)
        elif d == 'up':
            l = lay('over'); l.rect(x0 + 1, tt + 1, x1 - 1, tb, C); l.rect(x1 - 1, tt + 1, x1 - 1, tb, S)
            l.rect(x0 + 2, tt + 4, x1 - 2, tt + 4, S); l.px(x0 + 1, tt + 1, li(C))
        else:
            l = lay('back'); l.rect(x0 - 4, tt + 1, x0 - 1, tt + 7, C); l.rect(x0 - 4, tt + 7, x0 - 1, tt + 7, S)
            l.px(x0 - 4, tt + 1, li(C)); lay('over').rect(x0 + 1, tt + 1, x0 + 1, tt + 5, S)
    elif kind == 'sobika':
        l = lay('head'); C = 'paille'
        l.rect(hx0 + off, hy0 - 4, hx1 + off, hy0 - 1, C); l.rect(hx0 + off, hy0 - 1, hx1 + off, hy0 - 1, 'bois')
        for x in range(hx0 + off, hx1 + 1 + off, 2): l.px(x, hy0 - 3, 'taxi'); l.px(x + 1, hy0 - 2, 'taxi')
        fr = ['ocre', 'riz', 'fady', 'jaune', 'riz', 'ocre', 'fady', 'riz', 'jaune', 'ocre']
        for i, x in enumerate(range(hx0 + 1 + off, hx1 + off)): l.px(x, hy0 - 5, fr[i % len(fr)])
    elif kind == 'baby_back':
        C, S = col, sh(col)
        if d == 'down':
            l = lay('over')
            for i in range(tb - tt):
                y = tt + 1 + i; x = x1 - i * (x1 - x0) // (tb - tt)
                l.rect(x - 1, y, x + 1, y, C)
            b = lay('back'); b.rect(x0 - 3, tt - 3, x0, tt, skin); b.rect(x0 - 3, tt - 4, x0, tt - 3, 'peau1'); b.px(x0 - 2, tt - 1, 'encre')
        elif d == 'up':
            l = lay('over'); l.rect(x0, tt + 1, x1, tb - 1, C); l.rect(x1, tt + 1, x1, tb - 1, S)
            l.rect(x0 + 1, tt + 3, x1 - 1, tt + 3, col2)
            l.rect(14, tt - 3, 17, tt, skin); l.rect(14, tt - 4, 17, tt - 3, 'peau1')
        else:
            b = lay('back'); b.rect(x0 - 4, tt + 1, x0 - 1, tb - 1, C); b.rect(x0 - 4, tt + 1, x0 - 4, tb - 1, S)
            b.rect(x0 - 4, tt + 3, x0 - 1, tt + 3, col2)
            b.rect(x0 - 3, tt - 3, x0, tt, skin); b.rect(x0 - 3, tt - 4, x0 - 1, tt - 3, 'peau1'); b.px(x0, tt - 2, 'encre')
            lay('over').rect(x0, tt + 1, x1, tt + 1, C)
    elif kind == 'umbrella':
        l = lay('hand'); C = col; S = sh(col)
        cx = 16 + off
        hand_x = (x1 + 2) if d != 'right' else 16 + off
        l.rect(cx - 3, hy0 - 8, cx + 3, hy0 - 8, C)
        l.rect(cx - 5, hy0 - 7, cx + 5, hy0 - 7, C)
        l.rect(cx - 6, hy0 - 6, cx + 6, hy0 - 5, C)
        l.rect(cx + 2, hy0 - 7, cx + 5, hy0 - 5, S); l.px(cx - 2, hy0 - 8, li(C))
        for x in range(cx - 6, cx + 7, 3): l.px(x, hy0 - 4, S)
        l.px(cx, hy0 - 9, 'encre')
        # manche : du centre de l'ombrelle jusqu'à la main
        y0, y1 = hy0 - 4, G['tb'] + 1
        for i, y in enumerate(range(y0, y1 + 1)):
            x = round(cx + (hand_x - cx) * i / max(1, (y1 - y0)))
            if not (hx0 <= x <= hx1 and hy0 <= y <= hy1): l.px(x, y, 'bois')
    elif kind == 'phone':
        l = lay('hand')
        if d == 'down': l.rect(x1 + 1, tb - 1, x1 + 2, tb + 1, 'nuit'); l.px(x1 + 1, tb - 1, 'ciel')
        elif d == 'right': l.rect(17 + off, tb - 1, 18 + off, tb + 1, 'nuit'); l.px(18 + off, tb - 1, 'ciel')
    elif kind == 'jerrycan':
        l = lay('hand'); C = 'jaune'
        if d in ('down', 'up'): bx = x1 + 1
        else: bx = 15 + off
        l.rect(bx, tb + 1, bx + 3, tb + 5, C); l.rect(bx + 3, tb + 1, bx + 3, tb + 5, 'ocre'); l.rect(bx, tb + 5, bx + 3, tb + 5, 'ocre')
        l.px(bx + 1, tb, 'fady'); l.px(bx, tb + 1, 'creme')
    elif kind == 'suitcase':
        C, S = col, sh(col)
        if d in ('down', 'up'):
            l = lay('hand'); bx = x1 + 3
            l.rect(bx, lt, bx + 5, 27, C); l.rect(bx + 5, lt, bx + 5, 27, S); l.rect(bx, 27, bx + 5, 27, S)
            l.rect(bx + 1, lt + 2, bx + 4, lt + 2, S); l.rect(bx, tb + 1, bx, lt - 1, 'tole'); l.px(bx, lt, 'tole')
            l.px(bx + 1, 28, 'encre'); l.px(bx + 4, 28, 'encre')
        else:
            l = lay('back'); bx = x0 - 7
            l.rect(bx, lt, bx + 5, 27, C); l.rect(bx, lt, bx, 27, S); l.rect(bx, 27, bx + 5, 27, S)
            for i in range(lt - tb - 1):
                l.px(bx + 5 + i, lt - 1 - i, 'tole')
            l.px(bx + 1, 28, 'encre'); l.px(bx + 4, 28, 'encre')
    elif kind == 'market_bag':
        l = lay('hand'); C = 'paille'
        bx = x0 - 5 if d != 'right' else 13 + off
        if d == 'right': l = lay('back')
        l.rect(bx, tb + 2, bx + 3, tb + 5, C); l.rect(bx, tb + 5, bx + 3, tb + 5, 'bois')
        l.px(bx + 1, tb + 1, 'bois'); l.px(bx + 2, tb + 1, 'bois'); l.px(bx + 1, tb + 3, 'taxi'); l.px(bx + 3, tb + 3, 'taxi')
        l.px(bx + 1, tb + 2, 'riz'); l.px(bx + 2, tb + 2, 'fady')
    elif kind in ('cane', 'staff'):
        l = lay('hand')
        cx = (x1 + 3) if d != 'right' else 18 + off
        y0 = (hy0 + 1) if kind == 'staff' else tb + 1
        l.rect(cx, y0, cx, 28, 'bois')
        if kind == 'staff': l.rect(cx - 1, y0 - 1, cx + 1, y0, 'laterite')
        else: l.px(cx - 1, y0, 'bois')
    elif kind == 'glasses' and d != 'up':
        l = lay('head'); e = G['eye']
        if d == 'down':
            for ex in (hx0 + 2, hx1 - 2):
                l.px(ex - 1, e, 'encre'); l.px(ex + 1, e, 'encre'); l.px(ex, e - 1, 'encre')
            l.rect(15, e, 16, e, 'encre')
        else:
            ex = hx1 - 2 + off; l.px(ex - 1, e, 'encre'); l.px(ex + 1, e, 'encre'); l.px(ex, e - 1, 'encre'); l.rect(hx0 + 3 + off, e, ex - 2, e, 'encre')
    elif kind == 'mustache' and d != 'up':
        l = lay('head'); my = min(hy1 - 1, G['eye'] + 3)
        if d == 'down': l.rect(14, my - 1, 17, my - 1, col)
        else: l.rect(hx1 - 1 + off, my - 1, hx1 + off, my - 1, col)
    elif kind == 'necklace' and d == 'down':
        l = lay('over')
        for i, x in enumerate(range(13, 19)): l.px(x, tt + 1 + (1 if 14 <= x <= 17 else 0), ('ocre', 'creme')[i % 2])
    elif kind == 'apron':
        l = lay('over'); C, S = col, sh(col)
        if d == 'down': l.rect(x0 + 1, tt + 3, x1 - 1, lt + 2, C); l.rect(x1 - 1, tt + 3, x1 - 1, lt + 2, S); l.px(x0 + 1, tt + 3, li(C))
        elif d == 'right': l.rect(x1, tt + 3, x1 + 1, lt + 2, C)
    elif kind == 'book':
        l = lay('hand')
        if d == 'down': l.rect(x0 - 3, tb - 3, x0 - 1, tb + 1, col); l.rect(x0 - 3, tb - 3, x0 - 3, tb + 1, sh(col)); l.px(x0 - 1, tb - 3, 'creme')
        elif d == 'right': l.rect(17 + off, tb - 2, 19 + off, tb + 1, col); l.px(19 + off, tb - 2, 'creme')
    elif kind == 'seed_pouch':
        l = lay('over')
        if d == 'down': l.rect(x0, lt - 2, x0 + 2, lt, 'paille'); l.px(x0 + 1, lt - 1, 'bois')
        elif d == 'right': l.rect(x1 - 1, lt - 2, x1 + 1, lt, 'paille')
    return out

# ───────── composition ─────────

def silhouette_outline(layer_grids, base_mask):
    """Contour encre autour de la silhouette totale, appliqué au calque qui la touche."""
    full = [[None] * N for _ in range(N)]
    for g in layer_grids:
        for y in range(N):
            for x in range(N):
                if g[y][x]: full[y][x] = g[y][x]
    out = [[None] * N for _ in range(N)]
    for y in range(N):
        for x in range(N):
            if full[y][x]: continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < N and 0 <= yy < N and full[yy][xx]:
                    out[y][x] = 'encre'; break
    return out


def shadow_layer(G):
    l = L(); w = {'adult': 6, 'elder': 6, 'teen': 5, 'child': 5, 'kid': 4}[G['age']]
    for x in range(16 - w, 16 + w):
        dx = (x + .5 - 16) / w
        if abs(dx) <= 1: l.px(x, 29, 'SHADOW')
    for x in range(16 - w + 2, 16 + w - 2): l.px(x, 30, 'SHADOW')
    return l


def build(spec, dir):
    """spec : dict(age, build, skin, hair, hair_col, scarf_col, top=(kind,col,col2,pattern), bottom=(kind,col,col2), shoes=(kind,col), acc=[(kind,col,col2),...])
    Renvoie dict calque -> grille, + 'outline', 'shadow'."""
    flip = dir == 'left'
    d = 'right' if flip else dir
    G = body_geo(spec.get('age', 'adult'), spec.get('build', 'regular'), d)
    if spec.get('upright'): G['age'] = 'adult' if spec.get('age') == 'elder' else G['age']
    layers = {k: L() for k in LAYERS}
    skin = spec.get('skin', 'peau3')
    layers['body'] = body(G, skin)
    if spec.get('bottom'): layers['bottom'] = bottom(G, *spec['bottom'])
    if spec.get('shoes'): layers['shoes'] = shoes(G, *spec['shoes'])
    if spec.get('top'): layers['top'] = top(G, *spec['top'])
    if spec.get('hair'): layers['hair'] = hair(G, spec['hair'], spec.get('hair_col', 'peau1'), spec.get('scarf_col', 'magenta'))
    for a in spec.get('acc', []):
        kind = a[0]; col = a[1] if len(a) > 1 else 'blanc'; col2 = a[2] if len(a) > 2 else 'ocre'
        for lname, l in acc(G, kind, col, col2, skin=spec.get('baby_skin', skin)).items():
            base = layers[lname]
            for y in range(N):
                for x in range(N):
                    if l.g[y][x] == 'ERASE': base.g[y][x] = None
                    elif l.g[y][x]: base.g[y][x] = l.g[y][x]
    # contour par pièce : seulement hors de la silhouette du corps nu (les pièces s'empilent dans le moteur)
    bm = layers['body'].g
    res = {}
    for k in LAYERS:
        res[k] = layers[k]
        ol = L(); g = layers[k].g
        for y in range(N):
            for x in range(N):
                if g[y][x] or (k != 'body' and bm[y][x]): continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < N and 0 <= yy < N and g[yy][xx] and g[yy][xx] != 'SHADOW':
                        ol.g[y][x] = 'encre'; break
        res[k + '_ol'] = ol
    res['shadow'] = shadow_layer(G)
    res['_geo'] = G
    if flip:
        res = {k: (v.mirror() if isinstance(v, L) else v) for k, v in res.items()}
    return res


def piece(res, k):
    """Calque exportable : pièce + son contour."""
    g = [[None] * N for _ in range(N)]
    for src in (res[k + '_ol'].g, res[k].g):
        for y in range(N):
            for x in range(N):
                if src[y][x]: g[y][x] = src[y][x]
    return g


def flatten(res, with_shadow=True, only=None):
    g = [[None] * N for _ in range(N)]
    stack = (['shadow'] if with_shadow else [])
    for k in LAYERS:
        if only and k not in only: continue
        stack += [k + '_ol', k]
    for k in stack:
        for y in range(N):
            for x in range(N):
                v = res[k].g[y][x]
                if v: g[y][x] = v
    return g
