"""FADY lot 8b — lieux de combat (scènes-modèles 3 calques) et décors à part."""
import sys, random, math
sys.path.insert(0, '/home/claude/fady/lot5'); sys.path.insert(0, '/home/claude/fady/lot2')
from l5kit import *
from kit import Small, c as kc, sh as ksh, li as kli


def bush(frame=0, k='foret'):
    """Buisson (cachette du kalanoro) : 4 images, il remue."""
    o = Small(28, 20); dx = [0, 1, -1, 0][frame]
    for i, (x, y, r) in enumerate(((6, 8, 6), (14, 5, 7), (21, 9, 6), (12, 11, 7))):
        o.e(x - r + (dx if i % 2 else -dx), y - r + 2, x + r + (dx if i % 2 else -dx), y + r + 2, k if i != 3 else ksh(k) if ksh(k) != k else 'profond')
    for x, y in ((8, 6), (15, 3), (20, 7), (11, 10)): o.px(x + dx, y, 'riz')
    if frame in (1, 2): o.px(4, 2, 'riz'); o.px(24, 3, 'riz')
    return o.done()


def tall_grass(frame=0):
    o = Small(24, 16); sw = [0, 1, 0, -1][frame]
    for i, x in enumerate(range(1, 23, 2)):
        h = 9 + (i * 5) % 6; o.l([(x, 15), (x + sw + (1 if i % 3 == 0 else 0), 15 - h)], 'riz' if i % 2 else 'eucalyptus')
    return o.done()


def rock(big=False):
    w, h = (30, 18) if big else (14, 9)
    o = Small(w, h); o.e(0, 1, w - 1, h - 1, 'cendre'); o.e(1, 0, w - 4, h - 4, 'gris'); o.px(w // 3, 2, 'blanc')
    if big: o.l([(8, 9), (14, 13)], 'tole'); o.e(18, 10, 26, 16, 'foret')
    return o.done()


def log_fallen():
    o = Small(52, 14); o.r(2, 3, 49, 11, 'bois'); o.l([(2, 4), (49, 4)], 'paille'); o.l([(2, 11), (49, 11)], ksh('bois'))
    o.e(46, 3, 51, 11, 'paille'); o.e(47, 5, 50, 9, 'bois'); [o.px(x, 7, ksh('bois')) for x in range(6, 44, 5)]
    o.e(14, 0, 22, 5, 'foret'); o.e(32, 1, 38, 5, 'riz'); return o.done()


def reeds(frame=0):
    o = Small(20, 24); sw = [0, 1, 0, -1][frame]
    for i, x in enumerate(range(2, 19, 3)):
        o.l([(x, 23), (x + sw, 6 + i % 3 * 2)], 'eucalyptus'); o.r(x + sw - 1, 4 + i % 3 * 2, x + sw, 8 + i % 3 * 2, 'bois')
    return o.done()


def raider_ropes():
    o = Small(22, 14)
    for r in (7, 5, 3): o.e(11 - r - 2, 7 - r * .6, 11 + r + 2, 7 + r * .6, 'paille'); o.e(11 - r, 7 - r * .6 + 1, 11 + r, 7 + r * .6 - 1, 'bois' if r == 3 else 'paille')
    o.l([(18, 7), (21, 12)], 'paille'); return o.done()


def raider_tools():
    """Outils des pilleurs : bêche (angady) couchée, sac de jute, lampe à pétrole éteinte."""
    o = Small(40, 18)
    o.l([(2, 14), (26, 6)], 'bois', 2); o.p([(26, 3), (33, 2), (34, 9), (27, 10)], 'cendre'); o.l([(27, 4), (33, 3)], 'gris')
    o.e(28, 10, 39, 17, 'paille'); o.l([(30, 12), (37, 12)], 'bois'); o.r(32, 9, 35, 11, 'bois')
    o.r(4, 2, 9, 8, 'tole'); o.r(5, 3, 8, 6, 'gris'); o.l([(5, 1), (8, 1)], 'tole')
    return o.done()


def offerings_tree_foot():
    """Offrandes au pied d'un arbre : sur une feuille de bananier, un pot de miel, du riz, des pièces, un bol d'eau (neutre, sans rituel)."""
    o = Small(34, 16)
    o.p([(1, 10), (16, 4), (33, 8), (20, 15)], 'riz'); o.l([(1, 10), (33, 8)], 'foret')
    o.r(6, 3, 11, 10, 'ocre'); o.r(6, 3, 11, 4, 'jaune'); o.r(5, 1, 12, 3, 'bois')
    o.e(14, 6, 21, 11, 'creme'); o.px(16, 8, 'blanc'); o.px(18, 9, 'blanc')
    for x, y in ((24, 6), (27, 8), (25, 9)): o.e(x, y, x + 3, y + 2, 'gris')
    o.e(28, 3, 33, 7, 'bois'); o.e(29, 4, 32, 6, 'eau')
    return o.done()


PROPS = {'bush': ([bush(i) for i in range(4)], 6, True, 'Buisson qui remue (cachette du kalanoro)'),
         'tall_grass': ([tall_grass(i) for i in range(4)], 4, True, 'Hautes herbes qui ondulent'),
         'reeds': ([reeds(i) for i in range(4)], 4, True, 'Roseaux de la berge'),
         'rock_small': ([rock(False)], 0, False, 'Petit rocher'), 'rock_big': ([rock(True)], 0, False, 'Gros rocher moussu'),
         'log_fallen': ([log_fallen()], 0, False, 'Tronc couché'),
         'raider_ropes': ([raider_ropes()], 0, False, 'Cordes des pilleurs'), 'raider_tools': ([raider_tools()], 0, False, 'Outils des pilleurs : bêche, sac, lampe'),
         'offerings_tree_foot': ([offerings_tree_foot()], 0, False, 'Offrandes au pied d’un arbre')}


def sacred_tree():
    """Grand arbre ancien du bois sacré (vu en 3/4) : tronc large, racines, ramure étalée."""
    o = Small(120, 110)
    o.p([(48, 108), (52, 60), (68, 60), (74, 108)], 'bois'); o.p([(30, 108), (48, 96), (52, 108)], 'bois'); o.p([(74, 98), (94, 108), (70, 108)], 'bois')
    for x in (55, 61, 66): o.l([(x, 62), (x - 1, 104)], ksh('bois'))
    o.l([(52, 62), (54, 106)], 'paille')
    for i, (x, y, r) in enumerate(((60, 30, 34), (30, 40, 24), (92, 40, 24), (46, 18, 22), (78, 16, 22), (60, 50, 26))):
        o.e(x - r, y - r * .7, x + r, y + r * .7, 'profond' if i % 2 else 'foret')
    rng = random.Random(3)
    for _ in range(90): x, y = rng.randint(10, 110), rng.randint(2, 70); o.px(x, y, 'riz' if y < 30 else 'eucalyptus')
    return o.done()


def grove():
    rng = random.Random(81); S = Scene3('foret'); b = S.bg
    b.speckle((0, 0, W, H), ['profond', 'eucalyptus'], 900, 2)
    b.e(110, 90, 470, 322, 'eucalyptus'); b.e(124, 100, 456, 316, 'riz')
    for _ in range(700):
        x, y = rng.randint(130, 450), rng.randint(105, 312)
        if ((x - 290) / 160) ** 2 + ((y - 208) / 104) ** 2 < 1: b.px(x, y, rng.choice(['eucalyptus', 'eucalyptus', 'paille', 'bois', 'foret']))
    for i in range(70):                                   # couronne de la forêt autour de la clairière
        a = rng.random() * 6.283; rx, ry_ = 230 + rng.randint(0, 80), 150 + rng.randint(0, 50)
        x, y = 290 + rx * math.cos(a), 208 + ry_ * math.sin(a); r = rng.randint(16, 30)
        b.e(x - r, y - r * .75, x + r, y + r * .75, rng.choice(['profond', 'foret', 'profond']))
        b.px(x - r // 3, y - r // 3, 'eucalyptus')
    m = S.mid
    S.prop('sacred_tree', sacred_tree(), 'mid', 290, 150)
    S.prop('offerings_tree_foot', offerings_tree_foot(), 'mid', 290, 156)
    for x, y in ((150, 230), (430, 210), (200, 290)): S.prop('bush', bush(rng.randint(0, 3)), 'mid', x, y)
    S.prop('rock_big', rock(True), 'mid', 400, 280); S.prop('rock_small', rock(False), 'mid', 180, 170); S.prop('log_fallen', log_fallen(), 'mid', 230, 250)
    for x, y in ((130, 160), (460, 260), (360, 300)): S.prop('tall_grass', tall_grass(rng.randint(0, 3)), 'mid', x, y)
    f = S.fg
    for x, y, s_ in ((-30, -10, 1.6), (500, -20, 1.7), (-20, 230, 1.4), (520, 220, 1.5), (220, -50, 1.3)):
        f.im.alpha_composite(tree('mango', s_, x), (x, y))
    for x in range(0, W, 24): f.e(x - 8, -14, x + 20, 12, 'profond')
    S.lights = [(290, 150)]
    meta = dict(key='sacred_grove', name='Clairière du bois sacré', note='Clairière ronde, grand arbre ancien et offrandes à son pied. Buissons (cachettes du kalanoro), rocher, tronc couché, hautes herbes. Les feuillages du premier plan passent devant les combattants.')
    return S, meta


def riverbank():
    rng = random.Random(82); S = Scene3('riz'); b = S.bg
    b.speckle((0, 0, W, H), ['foret', 'eucalyptus'], 600, 3)
    b.r(0, 0, W, 60, 'foret')
    def ry(x): return 150 + 40 * math.sin(x / 120) + x * .1
    top = [(x, ry(x) - 30) for x in range(-10, W + 20, 12)]; bot = [(x, ry(x) + 34) for x in range(-10, W + 20, 12)]
    b.p(top + bot[::-1], 'eau')
    for _ in range(140):
        x = rng.randint(0, W); y = ry(x) + rng.randint(-26, 30); b.l([(x, y), (x + rng.randint(3, 8), y)], 'ciel' if rng.random() < .6 else 'profond')
    b.l(top, 'taxi', 4); b.l(bot, 'taxi', 6)
    b.p([(x, ry(x) + 37) for x in range(-10, W + 20, 12)] + [(W + 10, H), (-10, H)], 'taxi')
    for _ in range(500):
        x = rng.randint(0, W); y = rng.randint(int(ry(x)) + 40, H); b.px(x, y, rng.choice(['paille', 'creme', 'bois']))
    for i in range(46):                                   # forêt sur la rive d'en face
        x = rng.randint(-20, W + 20); top_y = ry(x) - 34; y = rng.randint(-10, int(max(0, top_y - 10))); r = rng.randint(14, 28)
        b.e(x - r, y - r * .75, x + r, y + r * .75, rng.choice(['profond', 'foret', 'foret']))
    m = S.mid
    S.prop('pirogue', pirogue_p(), 'mid', 140, int(ry(140)) + 30)
    S.prop('rock_big', rock(True), 'mid', 380, int(ry(380)) + 40); S.prop('rock_small', rock(False), 'mid', 470, int(ry(470)) - 34)
    for x in (40, 230, 330, 520): S.prop('reeds', reeds(rng.randint(0, 3)), 'mid', x, int(ry(x)) + 38)
    for x in (90, 300, 500): S.prop('reeds', reeds(rng.randint(0, 3)), 'mid', x, int(ry(x)) - 28)
    S.prop('raider_tools', raider_tools(), 'mid', 260, 300); S.prop('raider_ropes', raider_ropes(), 'mid', 300, 290)
    S.prop('log_fallen', log_fallen(), 'mid', 450, 290); S.prop('bush', bush(1), 'mid', 60, 290)
    f = S.fg
    for x, y, k in ((-20, -40, 'ravinala'), (480, -30, 'ravinala'), (520, 210, 'palm')): f.im.alpha_composite(tree(k, 1.4, x), (x, y))
    for x in range(10, W, 70): f.im.alpha_composite(reeds((x // 20) % 4), (x - 4, 302))
    S.lights = [(140, int(ry(140)) + 20), (300, 296)]
    meta = dict(key='riverbank', name='Berge de la rivière', note='Rivière en diagonale, berge de sable, pirogue amarrée, roseaux. Outils et cordes laissés par les pilleurs. Pensée pour la nuit (lucioles, lune), livrée aussi de jour et en « monde en colère ».')
    return S, meta


SITES = [grove, riverbank]
