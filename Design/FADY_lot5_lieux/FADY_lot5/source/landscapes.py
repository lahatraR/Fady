"""FADY lot 5 — six paysages, vue de profil (parallaxe), 3 calques."""
import random, math
from l5kit import *
from kit import zebu, chicken, person_img, random_spec


def ridge(L, base, amp, k, seed, step=12, freq=(60, 23)):
    rng = random.Random(seed); ph = rng.random() * 6
    pts = [(0, H)] + [(x, int(base - amp * (math.sin(x / freq[0] + ph) * .7 + math.sin(x / freq[1] + ph * 2) * .3))) for x in range(0, W + step, step)] + [(W, H)]
    L.p(pts, k); return pts


def sky(L, top='ciel', low='blanc', h=150):
    L.r(0, 0, W, h, top)
    L.r(0, h - 30, W, h, li(top)); L.r(0, h - 14, W, h, low)
    for x in range(0, W, 4): L.px(x, h - 31, li(top)); L.px(x + 2, h - 15, low)


def clouds(L, rng, n=5, y=(14, 60)):
    for _ in range(n):
        x, yy, w = rng.randint(0, W), rng.randint(*y), rng.randint(30, 70)
        L.e(x, yy, x + w, yy + 10, 'blanc'); L.e(x + 8, yy - 6, x + w // 2 + 8, yy + 6, 'blanc'); L.l([(x + 4, yy + 10), (x + w - 4, yy + 10)], 'gris')


def figures(S, n, y, rng, ctx='village', x=(40, 540)):
    for i in range(n):
        S.mid.put(person_img(random_spec(rng, ctx), rng.choice(['left', 'right'])), rng.randint(*x), y + rng.randint(-2, 2), 16, 29)


# ═════ Hautes Terres ═════
def highlands():
    rng = random.Random(21); S = Scene3(None); b = S.bg
    sky(b); clouds(b, rng)
    ridge(b, 110, 18, 'gris', 1); ridge(b, 128, 14, 'eucalyptus', 2)
    for x in range(10, W, 46): b.im.alpha_composite(tree('eucalyptus', .6, x), (x, 100 + int(6 * math.sin(x))))
    # lavaka : cicatrice d'érosion rouge sur la colline du fond
    b.p([(248, 168), (262, 146), (270, 138), (288, 134), (306, 138), (316, 150), (326, 168)], 'laterite'); b.p([(262, 168), (272, 148), (288, 142), (304, 148), (312, 168)], 'terre')
    for x in range(266, 312, 5): b.l([(288, 142), (x, 168)], 'fady')
    b.l([(262, 146), (270, 138), (288, 134), (306, 138), (316, 150)], 'eucalyptus', 2)
    m = S.mid
    # rizières en terrasses, étagées en courbes
    for i in range(7):
        y0 = 160 + i * 20; pts = [(x, y0 + int(5 * math.sin(x / 50 + i))) for x in range(-10, W + 20, 16)]
        m.p(pts + [(W + 10, H), (-10, H)], 'riz' if i % 2 else 'eucalyptus'); m.l(pts, 'terre', 2)
        for x in range(0, W, 7): m.px(x + (i * 3) % 7, pts[min(len(pts) - 1, (x + 10) // 16)][1] + 4, 'foret')
    for x, y in ((70, 172), (150, 168), (470, 180)):
        S.prop('brick_house', house_brick(54, 30, 'paille' if x == 150 else 'tole', 'terre', True), 'mid', x, y)
    S.prop('granary', granary(), 'mid', 210, 176)
    f = S.fg
    f.im.alpha_composite(tree('eucalyptus', 2.0, 5), (-6, 196)); f.im.alpha_composite(tree('eucalyptus', 1.7, 6), (520, 214))
    f.p([(0, H), (0, 300), (140, 296), (300, 310), (576, 300), (576, H)], 'terre'); f.dither((0, 304, W, H), 'laterite', 3)
    figures(S, 3, 230, rng); S.mid.put(zebu(False), 300, 214, 16, 20)
    S.lights = [(70, 160), (150, 156), (470, 168)]
    return S, dict(key='highlands', name='Hautes Terres', note='Rizières en terrasses, maisons de brique à étage, lavaka (érosion rouge), eucalyptus.', extra='mist')


# ═════ Côte Est et forêt humide ═════
def east_coast():
    rng = random.Random(22); S = Scene3(None); b = S.bg
    sky(b, 'ciel', 'blanc', 120); clouds(b, rng, 8, (10, 70))
    ridge(b, 96, 24, 'profond', 3, freq=(40, 17)); ridge(b, 118, 16, 'foret', 4, freq=(30, 13))
    for x in range(0, W, 14): b.e(x, 100 + rng.randint(-4, 8), x + 22, 124 + rng.randint(-2, 6), rng.choice(['foret', 'profond', 'eucalyptus']))
    m = S.mid
    m.r(0, 190, W, 236, 'eau'); m.l([(0, 190), (W, 190)], 'ciel')
    for _ in range(40):
        x, y = rng.randint(0, W), rng.randint(194, 232); m.l([(x, y), (x + 7, y)], 'ciel')
    m.r(0, 150, W, 190, 'riz'); m.dither((0, 150, W, 190), 'foret', 4)
    for x in (60, 250, 420): S.prop('stilt_house', stilt_house(46), 'mid', x, 196)
    for x in (140, 330, 520, 20): S.prop('ravinala', tree('ravinala', 1.2, x), 'mid', x, 184)
    S.prop('pirogue', pirogue_p(), 'mid', 300, 226); S.prop('pirogue', pirogue_p(), 'mid', 500, 214)
    m.put(person_img(random_spec(rng, 'village'), 'right'), 300, 220, 16, 29)
    f = S.fg
    f.r(0, 236, W, H, 'riz'); f.dither((0, 236, W, H), 'foret', 3)
    f.im.alpha_composite(tree('ravinala', 2.2, 1), (-20, 186)); f.im.alpha_composite(tree('palm', 2.0, 2), (480, 214))
    for x in range(0, W, 9): f.l([(x, H), (x + rng.randint(-4, 4), 300 + rng.randint(-10, 10))], 'foret', 2)
    S.lights = [(60, 170), (250, 170), (420, 170)]
    return S, dict(key='east_coast', name='Côte Est et forêt humide', note='Ravinala, cases sur pilotis, canal et pirogues, forêt dense sur les collines.', extra=None)


# ═════ Ouest ═════
def west():
    rng = random.Random(23); S = Scene3(None); b = S.bg
    sky(b, 'ciel', 'creme', 170)
    b.e(420, 110, 480, 170, 'jaune')
    ridge(b, 160, 6, 'paille', 5)
    m = S.mid
    m.r(0, 176, W, 210, 'paille'); m.dither((0, 176, W, 210), 'taxi', 3)
    for x, s in ((60, 1.0), (150, 1.25), (250, 1.1), (360, 1.35), (470, 1.0), (540, .8)):
        S.prop('baobab', tree('baobab', s, x), 'mid', x, 196)
    m.r(0, 210, W, 250, 'eau'); m.l([(0, 210), (W, 210)], 'ciel')
    for x in range(0, W, 30): m.r(x, 212 + (x // 30 % 3), x + 14, 213 + (x // 30 % 3), 'creme')
    S.prop('pirogue', pirogue_p(), 'mid', 200, 236); m.put(person_img(random_spec(rng, 'village'), 'left'), 200, 230, 16, 29)
    f = S.fg
    m.r(0, 250, W, H, 'taxi'); m.dither((0, 250, W, H), 'paille', 3)
    f.r(0, 300, W, H, 'paille'); f.dither((0, 300, W, H), 'taxi', 4)
    for x in (0, 40, 500, 530): f.im.alpha_composite(tree('mangrove', 1.6, x), (x, 226))
    for x in range(0, W, 6): f.l([(x, 302), (x + 2, 292 - (x * 7) % 8)], 'paille')
    figures(S, 2, 280, rng, x=(140, 380)); S.mid.put(zebu(True, 'creme'), 420, 282, 16, 20)
    S.lights = [(200, 220)]
    return S, dict(key='west', name='Ouest', note='Allée de baobabs, savane, fleuve et pirogue, mangrove au premier plan.', extra=None)


# ═════ Tsingy ═════
def spires(L, x0, x1, base, hmin, hmax, seed, light='blanc', mid='gris', dark='cendre', step=(10, 18)):
    r = random.Random(seed); x = x0
    while x < x1:
        w = r.randint(*step); t = base - r.randint(hmin, hmax); cx = x + w // 2 + r.randint(-2, 2)
        L.p([(x, base), (cx, t), (x + w, base)], mid); L.p([(cx, t), (x + w, base), (cx + 1, base)], dark)
        L.l([(cx - 1, t + 2), (x + 2, base)], light)
        x += w - r.randint(2, 5)


def tsingy():
    rng = random.Random(24); S = Scene3(None); b = S.bg
    sky(b, 'ciel', 'blanc', 140); clouds(b, rng, 3)
    spires(b, -6, W, 150, 8, 46, 1, 'blanc', li('gris'), 'gris', (14, 30))
    b.r(0, 150, W, 170, 'foret'); spires(b, -6, W, 186, 14, 64, 2, 'blanc', 'gris', 'cendre', (16, 34))
    m = S.mid
    m.r(0, 186, W, H, 'foret'); m.dither((0, 186, W, H), 'profond', 3)
    for x in range(0, W, 19): y = 196 + rng.randint(0, 40); m.e(x, y, x + 22, y + 12, rng.choice(['riz', 'eucalyptus', 'profond']))
    for x0, x1 in ((-6, 200), (380, W)): spires(m, x0, x1, 250, 50, 96, 3 + x0, 'blanc', 'gris', 'cendre', (16, 26))
    br = Small(200, 22); br.l([(0, 4), (100, 16), (199, 4)], 'bois', 2); br.l([(0, 0), (100, 12), (199, 0)], 'paille')
    for x in range(0, 200, 10): br.l([(x, 0), (x, 4 + int(12 * math.sin(math.pi * x / 200)))], 'paille')
    S.prop('rope_bridge', br.done(), 'mid', 290, 178)
    m.put(person_img(random_spec(rng, 'village'), 'right'), 300, 190, 16, 29)
    f = S.fg; f.r(0, 300, W, H, 'tole')
    spires(f, -10, 120, H, 90, 150, 4, li('gris'), 'gris', 'tole', (22, 34)); spires(f, 470, W + 10, H, 90, 150, 5, li('gris'), 'gris', 'tole', (22, 34))
    S.lights = []
    return S, dict(key='tsingy', name='Tsingy', note='Aiguilles de calcaire en trois profondeurs, forêt dans les failles, pont de corde.', extra=None)


# ═════ Sud ═════
def south():
    rng = random.Random(25); S = Scene3(None); b = S.bg
    sky(b, 'ciel', 'creme', 150)
    # grès de l'Isalo : massifs ruiniformes
    for x0, w, h in ((-10, 140, 80), (120, 100, 50), (300, 180, 90), (470, 120, 60)):
        top = 150 - h; b.p([(x0, 150), (x0 + 10, top + 8), (x0 + w // 3, top), (x0 + w // 2, top + 12), (x0 + w - 14, top + 2), (x0 + w, 150)], 'ocre')
        for y in range(top + 10, 150, 8): b.l([(x0 + 8, y), (x0 + w - 8, y)], 'laterite')
    m = S.mid
    m.r(0, 150, W, 236, 'paille'); m.dither((0, 150, W, 236), 'taxi', 3)
    for x in range(10, W, 36): S.prop('spiny_tree', tree('spiny', 1 + (x % 3) * .2, x), 'mid', x, 180 + (x % 4) * 6)
    for x in range(30, W, 70): S.prop('octopus_tree', tree('octopus', 1.0, x), 'mid', x, 196)
    tomb = Small(30, 16); tomb.r(0, 6, 29, 15, 'gris'); tomb.r(0, 6, 29, 7, 'blanc'); tomb.r(13, 0, 16, 6, 'cendre')
    S.prop('stone_tomb_far', tomb.done(), 'bg', 340, 152)
    f = S.fg
    f.r(0, 236, W, H, 'taxi'); f.dither((0, 236, W, H), 'laterite', 3)
    for x in (0, 520): f.im.alpha_composite(tree('spiny', 2.4, x), (x, 200))
    for i, x in enumerate((180, 230, 270, 320, 360)): S.mid.put(zebu(i % 2 == 0, ['taxi', 'creme', 'encre', 'laterite', 'creme'][i]), x, 226 + (i % 2) * 6, 16, 20)
    S.mid.put(person_img(random_spec(rng, 'village'), 'left'), 400, 232, 16, 29)
    S.lights = []
    return S, dict(key='south', name='Sud', note='Forêt épineuse (didiéracées et arbres-pieuvres), zébus, massifs de grès de l’Isalo. Tombeau au loin, petit et sobre.', extra='heat')


# ═════ Nord ═════
def north():
    rng = random.Random(26); S = Scene3(None); b = S.bg
    sky(b, 'ciel', 'blanc', 110); clouds(b, rng, 6)
    ridge(b, 70, 30, 'profond', 6, freq=(90, 30))   # Montagne d'Ambre
    for x in range(200, 380, 10): b.e(x, 44 + rng.randint(-4, 4), x + 20, 60, 'blanc')
    ridge(b, 108, 10, 'foret', 7)
    b.r(0, 120, W, 170, 'eau'); b.l([(0, 120), (W, 120)], 'ciel')
    for _ in range(50):
        x, y = rng.randint(0, W), rng.randint(124, 168); b.l([(x, y), (x + 6, y)], 'ciel')
    b.e(240, 136, 290, 150, 'foret'); b.e(250, 132, 280, 144, 'riz')   # îlot dans la baie
    m = S.mid
    m.p([(0, 170), (W, 170), (W, 220), (0, 220)], 'creme'); m.dither((0, 170, W, 186), 'blanc', 3)
    for x in (40, 110, 500): S.prop('palm', tree('palm', 1.3, x), 'mid', x, 200)
    S.prop('pirogue', pirogue_p(), 'mid', 300, 182)
    m.r(0, 220, W, H, 'foret')
    for x in range(160, 460, 16):
        for y in (250, 280): S.prop('vanilla_vine', tree('vanilla', 1, x), 'mid', x + (y // 30 % 2) * 8, y)
    S.prop('stilt_house', stilt_house(44), 'mid', 520, 250)
    f = S.fg
    f.r(0, 296, W, H, 'profond'); f.im.alpha_composite(tree('mango', 1.8, 9), (-20, 220))
    tray = Small(40, 8); tray.r(0, 4, 39, 7, 'bois'); [tray.l([(x, 2), (x + 8, 3)], 'encre') for x in range(2, 36, 6)]
    S.prop('vanilla_drying_tray', tray.done(), 'mid', 470, 290)
    figures(S, 2, 270, rng, x=(170, 440))
    S.lights = [(520, 230)]
    return S, dict(key='north', name='Nord', note='Montagne d’Ambre dans la brume, baie et îlot, plage, plantation de vanille sur tuteurs.', extra=None)


LANDSCAPES = [highlands, east_coast, west, tsingy, south, north]
