"""Scènes 0 à 4 du prologue."""
import random, math
from PIL import Image
from kit import *
import characters as ch
import portrait as pt

M = ch.MAIN
HERO_M, HERO_F = M['hero_m_abroad'], M['hero_f_abroad']


def floor_tiles(S, box, k1, k2, step=16):
    x0, y0, x1, y1 = box; S.r(x0, y0, x1, y1, k1)
    for x in range(x0, x1, step): S.l([(x, y0), (x, y1)], k2)
    for y in range(y0, y1, step): S.l([(x0, y), (x1, y)], k2)


def tree_top(S, x, y, r, k='foret', seed=0):
    rng = random.Random(seed)
    S.e(x - r, y - r * .8 + 3, x + r, y + r * .8 + 3, sh(k)); S.e(x - r, y - r * .8, x + r, y + r * .8, k)
    for _ in range(int(r)):
        a = rng.uniform(0, 6.28); d = rng.uniform(0, r * .8)
        S.px(int(x + d * math.cos(a)), int(y + d * .7 * math.sin(a)), li(k) if math.sin(a) < 0 else sh(k))


# ═════════ 0. L'appel ═════════
def s0():
    S = Scene('bois'); rng = random.Random(0)
    for y in range(80, H, 12): S.l([(0, y), (W, y)], sh('bois'))
    for i, y in enumerate(range(80, H, 12)):
        for x in range((i * 37) % 60, W, 60): S.l([(x, y), (x, y + 12)], sh('bois'))
    S.r(0, 0, W, 79, 'jean'); S.r(0, 72, W, 79, 'nuit')
    # fenêtre : ville sous la pluie
    S.r(40, 8, 230, 66, 'tole'); S.r(44, 12, 226, 62, 'nuit')
    for i, x in enumerate(range(46, 226, 14)):
        h = 14 + (i * 7) % 26; S.r(x, 62 - h, x + 11, 62, 'jean')
        for yy in range(62 - h + 3, 60, 5):
            if (x + yy) % 3: S.px(x + 3, yy, 'jaune'); S.px(x + 7, yy, 'jaune' if (yy // 5) % 2 else 'tole')
    for _ in range(70):
        x, y = rng.randint(46, 222), rng.randint(14, 58); S.l([(x, y), (x - 2, y + 4)], 'ciel')
    S.l([(135, 12), (135, 62)], 'tole', 2); S.l([(44, 37), (226, 37)], 'tole')
    # étagère et photo de Dadabe
    S.r(360, 40, 470, 46, 'bois'); S.r(360, 46, 470, 47, 'peau1')
    ph = pt.portrait(ch.PORTRAITS_SINGLE['grandpa_ranaivo_photo']).resize((18, 18), Image.NEAREST)
    S.r(398, 18, 421, 41, 'paille'); S.r(399, 19, 420, 40, 'bois'); S.im.alpha_composite(ph, (401, 21))
    S.e(436, 28, 452, 40, 'foret'); S.r(440, 34, 448, 40, 'terre'); S.r(370, 30, 380, 40, 'creme'); S.r(382, 33, 390, 40, 'eau')
    # lit
    S.r(40, 130, 170, 236, 'peau1'); S.r(44, 134, 166, 232, 'creme'); S.r(44, 160, 166, 232, 'fady'); S.r(44, 160, 166, 162, li('fady'))
    S.r(52, 138, 100, 154, 'blanc'); S.r(108, 138, 156, 154, 'blanc')
    # armoire, bureau, lampe
    S.r(470, 70, 548, 170, 'bois'); S.r(472, 72, 546, 74, li('bois')); S.l([(509, 74), (509, 168)], 'peau1'); S.r(503, 118, 505, 122, 'paille'); S.r(513, 118, 515, 122, 'paille')
    S.r(250, 86, 340, 118, 'bois'); S.r(250, 86, 340, 88, li('bois')); S.r(262, 92, 286, 104, 'nuit'); S.r(264, 94, 284, 102, 'ciel')
    S.r(318, 80, 322, 92, 'tole'); S.e(310, 74, 330, 84, 'jaune')
    # valise ouverte + cadeaux
    S.r(250, 210, 340, 260, 'peau1'); S.r(254, 214, 336, 256, 'jean'); S.r(250, 196, 340, 210, 'nuit')
    for i, (k, x) in enumerate((('jacaranda', 258), ('fady', 278), ('riz', 298))): S.r(x, 220, x + 16, 236, k); S.l([(x, 224), (x + 16, 224)], sh(k))
    S.r(318, 218, 332, 232, 'blanc'); S.r(318, 223, 332, 225, 'eau')
    S.r(260, 240, 276, 252, 'blanc'); S.r(266, 240, 268, 252, 'fady')
    S.r(286, 240, 300, 252, 'nuit'); S.r(288, 242, 298, 250, 'tole')
    for x, y, k in ((350, 230, 'fady'), (356, 250, 'eau'), (210, 250, 'jaune')): S.put(box(k, 12, 10, 'creme'), x, y)
    S.put(box('blanc', 10, 8, 'eau'), 368, 246)
    hero = dict(HERO_M); hero['acc'] = [('phone',)]
    S.person(hero, 200, 196, 'down')
    out = S.render()
    out = tint(out, 'nuit', .32)
    out = glow(out, 320, 82, 70, 'jaune', .35); out = glow(out, 214, 186, 30, 'ciel', .55); out = glow(out, 410, 30, 26, 'ocre', .2)
    S.stop('phone', 214, 186, 'Le téléphone vibre : « Dadabe est mort. »')
    S.stop('photo', 410, 30, 'La photo de Dadabe sur l’étagère')
    S.stop('valise', 295, 232, 'La valise : vêtements, médicaments, un téléphone pour un cousin')
    S.zone('pack', 'work', 236, 190, 150, 80, 'Remplir la valise')
    S.path('loop', 'walk', [[200, 196], [470, 190], [380, 232], [295, 270], [200, 240], [200, 196]], 'Aller-retour armoire → valise → lit')
    S.path('to_photo', 'walk', [[200, 196], [300, 140], [410, 60]], 'S’approcher de la photo')
    return out, S, dict(n='0', title='L’appel', hero='m', counts='1 personne',
        conteur="Il pleuvait sur la ville, là-bas. Le téléphone vibra deux fois avant qu’il ose répondre.",
        beats=['Nuit, petit appartement à l’étranger, ville sous la pluie.', 'Le téléphone : « Dadabe est mort. »',
               'La valise de cadeaux : vêtements, médicaments, un téléphone pour un cousin.', 'La photo du grand-père sur l’étagère.'])


# ═════════ 1. L'avion ═════════
def s1():
    S = Scene('nuit'); rng = random.Random(11)
    S.r(96, 0, 480, H, 'gris'); S.r(96, 0, 112, H, 'blanc'); S.r(464, 0, 480, H, 'blanc')
    for y in range(18, H, 44): S.e(98, y, 108, y + 16, 'ciel'); S.e(468, y, 478, y + 16, 'ciel')
    S.r(270, 0, 306, H, 'taxi'); S.dither((270, 0, 306, H), 'paille', 4)
    rows = list(range(24, 290, 26)); seats = []
    for ry in rows:
        for side, xs in (('L', (126, 160, 194)), ('R', (382, 416, 450))):
            for i, sx in enumerate(xs):
                sx2 = sx if side == 'L' else sx - 6
                S.r(sx2 - 14, ry - 14, sx2 + 14, ry - 8, 'jean'); S.r(sx2 - 14, ry - 8, sx2 + 14, ry + 6, 'tole')
                S.r(sx2 - 14, ry - 14, sx2 + 14, ry - 13, 'ciel')
                seats.append((sx2, ry, side, i))
    # passagers assis (tête + buste)
    family_specs = []
    special = {}
    old = dict(M['great_uncle']); old['acc'] = []; special[(126, rows[3])] = old
    hero = dict(HERO_F); hero['acc'] = [('phone',)]; special[(194, rows[5])] = hero
    for (sx, ry, side, i) in seats:
        if (sx, ry) in special: spec = special[(sx, ry)]
        elif rng.random() < .82: spec = random_spec(rng, 'airport')
        else: continue
        spec = dict(spec); spec['acc'] = [a for a in spec.get('acc', []) if a[0] in ('phone', 'cap', 'glasses')]
        S.person(spec, sx, ry + 6, 'down', crop=22)
    # sacs et bagages dans l'allée / sous les sièges
    for x, y, k in ((168, 120, 'fady'), (440, 200, 'jacaranda'), (150, 254, 'eau')): S.put(box(k, 10, 6, 'creme'), x, y)
    # hôtesses et chariot
    att = dict(age='adult', build='slim', skin='peau3', hair='bun', top=('suit', 'jean', 'blanc'), bottom=('skirt', 'jean'), shoes=('dress_shoes',), acc=[('necklace',)])
    att2 = dict(att, skin='peau2', hair='straight')
    cart = Small(26, 30); cart.r(0, 0, 25, 25, 'gris'); cart.r(0, 0, 25, 2, 'blanc')
    for y in (6, 12, 18): cart.l([(2, y), (23, y)], 'cendre')
    cart.e(1, 25, 5, 29, 'encre'); cart.e(20, 25, 24, 29, 'encre'); cart.r(6, -1, 20, 0, 'fady')
    S.put(cart.done(), 288, 172); S.person(att, 288, 150, 'down'); S.person(att2, 288, 206, 'up')
    # mère qui berce un bébé qui pleure, debout dans l'allée
    mom = dict(age='adult', build='regular', skin='peau2', hair='scarf', scarf_col='jaune', top=('blouse', 'eau'), bottom=('wrap', 'magenta', 'jaune'), shoes=('sandals',), acc=[('baby_back', 'ocre', 'fady')])
    S.person(mom, 290, 262, 'left')
    # file pour les toilettes
    for j, y in enumerate((300, 314)):
        S.person(random_spec(rng, 'airport'), 288, y + 6, 'down')
    # hublot (vignette)
    v = Image.new('RGBA', (88, 120)); from PIL import ImageDraw as D
    vd = D.Draw(v); vd.rounded_rectangle((0, 0, 87, 119), 24, fill=c('blanc'))
    vd.rounded_rectangle((6, 6, 81, 113), 20, fill=c('eau'))
    vd.polygon([(6, 40), (30, 34), (50, 44), (81, 30), (81, 113), (6, 113)], fill=c('creme'))
    vd.polygon([(6, 48), (32, 42), (52, 50), (81, 38), (81, 113), (6, 113)], fill=c('terre'))
    for y in range(58, 100, 8): vd.line([(10, y), (60, y - 6)], fill=c('riz'), width=2)
    for x, y in ((50, 92), (58, 98), (66, 94), (62, 104), (72, 100)): vd.rectangle((x, y, x + 3, y + 2), fill=c('blanc')); vd.point((x, y + 3), fill=c('fady'))
    vd.ellipse((40, 84, 80, 112), outline=c('laterite'))
    S.overlay(outline(pad(v)), 486, 16)
    out = S.render()
    S.zone('aisle', 'flow', 270, 0, 36, H, 'Allée : un seul couloir, on se croise de profil')
    S.path('cart', 'vehicle', [[288, 20], [288, 300]], 'Chariot des hôtesses, s’arrête à chaque rang')
    S.zone('toilets', 'queue', 274, 290, 28, 34, 'File pour les toilettes')
    S.stop('baby', 290, 250, 'Bébé qui pleure, la mère le berce en marchant')
    S.stop('old_man', 126, rows[3], 'Le vieil homme collé au hublot : il rentre après 40 ans')
    S.stop('hero', 194, rows[5], 'L’héroïne, place du milieu')
    S.stop('window', 530, 76, 'Par le hublot : la côte, la terre rouge, les rizières, Tana sur ses collines')
    return out, S, dict(n='1', title='L’avion', hero='f', counts=f'{S.people} personnes',
        conteur="Douze heures de vol. Autour d’elle, des sacs trop pleins, des enfants, des retours. Par le hublot, la terre devenait rouge.",
        beats=['Cabine pleine : familles de la diaspora, étudiants, voyageurs.', 'Hôtesses et chariot dans l’allée.',
               'Un bébé qui pleure, bercé debout.', 'Le vieil homme collé au hublot.', 'Vignette : le hublot sur les Hautes Terres.'])


# ═════════ 2. Ivato ═════════
def s2():
    S = Scene('gris'); rng = random.Random(22)
    floor_tiles(S, (0, 40, W, H), 'gris', 'cendre', 24)
    S.r(0, 0, W, 40, 'blanc'); S.r(0, 36, W, 40, 'cendre')
    for x in range(20, 380, 60): S.r(x, 6, x + 40, 30, 'ciel'); S.r(x, 6, x + 40, 8, 'blanc')
    # contrôle des passeports
    for x in (30, 80, 130):
        S.r(x, 56, x + 36, 84, 'tole'); S.r(x, 56, x + 36, 60, 'creme'); S.r(x + 12, 52, x + 24, 56, 'jaune')
    for y in (110, 150, 190):
        S.l([(16, y), (160, y)], 'fady', 2)
        for x in range(16, 161, 36): S.r(x - 1, y - 6, x + 1, y + 2, 'tole')
    # tapis à bagages
    S.e(196, 110, 372, 200, 'tole'); S.e(204, 118, 364, 192, 'cendre'); S.e(222, 132, 346, 178, 'gris')
    for a in range(0, 360, 14):
        x = 284 + 84 * math.cos(math.radians(a)); y = 155 + 41 * math.sin(math.radians(a))
        S.l([(int(x), int(y)), (int(284 + 76 * math.cos(math.radians(a))), int(155 + 34 * math.sin(math.radians(a))))], 'tole')
    for i, a in enumerate(range(10, 360, 32)):
        x = 284 + 80 * math.cos(math.radians(a)); y = 155 + 38 * math.sin(math.radians(a))
        S.put(box('taxi', 10, 7, 'ocre') if i % 2 else suitcase(rng.choice(['fady', 'nuit', 'jacaranda', 'eau']), 8, 7), int(x), int(y) + 4)
    # change, cartes SIM
    S.r(392, 50, 450, 80, 'eau'); S.r(392, 50, 450, 54, 'blanc'); S.r(398, 58, 444, 70, 'ciel')
    S.put(parasol('jaune', 13), 210, 260); S.r(200, 262, 222, 272, 'jaune')
    # sortie : portes vitrées et barrières
    S.r(392, 90, 398, H, 'ciel'); S.r(392, 180, 398, 230, 'gris')
    S.l([(452, 60), (452, 176)], 'gris', 3); S.l([(452, 234), (452, H)], 'gris', 3)
    for y in range(60, H, 20): S.r(450, y, 454, y + 3, 'tole')
    S.r(456, 40, W, H, 'taxi'); S.dither((456, 40, W, H), 'paille', 3)
    # passeports : file serpentine (face vers les guichets)
    q = [(30 + i * 22, 126) for i in range(6)] + [(140 - i * 22, 168) for i in range(6)] + [(30 + i * 22, 208) for i in range(4)]
    for x, y in q: S.person(random_spec(rng, 'airport'), x, y, rng.choice(['up', 'up', 'left', 'right']))
    for x in (48, 98, 148): S.person(random_spec(rng, 'airport', 'adult'), x, 94, 'up')
    # autour du tapis
    porter = dict(age='adult', build='broad', skin='peau2', hair='coily', top=('tshirt', 'eau'), bottom=('pants', 'jean'), shoes=('sandals',), acc=[('cap', 'eau')])
    for x, y in ((206, 232), (360, 98)): S.put(luggage_cart(3, rng), x + 16, y); S.person(porter, x, y, 'right')
    S.crowd(12, (190, 96, 380, 104), rng, 'airport', ('down',), 14)
    S.crowd(9, (200, 206, 380, 230), rng, 'airport', ('up', 'left', 'right'), 16)
    # change + SIM + taxis
    S.person(random_spec(rng, 'airport'), 420, 96, 'up'); S.person(random_spec(rng, 'airport'), 436, 100, 'up')
    sim = dict(age='adult', build='slim', skin='peau3', hair='coily', top=('polo', 'jaune'), bottom=('jeans', 'jean'), shoes=('sandals',), acc=[('phone',)])
    S.person(sim, 230, 270, 'left')
    driver = lambda r: dict(random_spec(r, 'city', 'adult'), acc=[('cap', 'tole')])
    for x, y in ((420, 252), (432, 296)): S.person(driver(rng), x, y, 'left')
    # familles qui attendent derrière la barrière
    def fam(r):
        sp = random_spec(r, 'city')
        return sp
    pts = S.crowd(26, (462, 66, 556, 316), rng, 'city', ('left',), 11, specs=fam)
    for (x, y) in pts[:5]: S.put(sign(14, 9, rng.choice(['creme', 'blanc', 'jaune'])), x - 10, y - 30, z=y + 1)
    for (x, y) in pts[5:8]:
        kid = random_spec(rng, 'city', 'kid'); im = person_img(kid, 'left'); S.items.append((y + .5, x - 16, y - 29 - 14, im)); S.people += 1
    # retrouvailles : Tante Lalao + Toky + le héros
    S.person(M['aunt_lalao'], 424, 212, 'right'); S.person(M['cousin_toky'], 412, 230, 'right')
    hero = dict(HERO_M); S.person(hero, 440, 214, 'left'); S.put(suitcase('fady', 9, 10), 452, 222)
    out = S.render(); out = glow(out, 540, 200, 110, 'jaune', .18)
    S.path('queue', 'walk', [[150, 208], [20, 208], [20, 168], [150, 168], [150, 126], [20, 126], [48, 94]], 'File du contrôle des passeports')
    S.path('to_belt', 'walk', [[100, 94], [190, 100], [240, 110]], 'Vers le tapis à bagages')
    S.zone('belt', 'wait', 190, 96, 190, 140, 'On attend sa valise autour du tapis')
    S.path('exit', 'walk', [[300, 230], [380, 210], [395, 205], [440, 214]], 'Sortie par les portes vitrées')
    S.zone('greeters', 'wait', 458, 60, 116, 260, 'Familles derrière la barrière : pancartes, enfants sur les épaules')
    S.stop('change', 420, 82, 'Bureau de change')
    S.stop('sim', 222, 262, 'Vendeur de cartes SIM')
    S.stop('taxi', 426, 274, 'Chauffeurs qui proposent un taxi')
    S.stop('reunion', 430, 206, 'Retrouvailles : Tante Lalao et Toky')
    return out, S, dict(n='2', title='L’aéroport d’Ivato', hero='m', counts=f'{S.people} personnes',
        conteur="La chaleur d’abord. Puis le bruit. Puis, derrière la barrière, une voix qui criait son prénom.",
        beats=['File au contrôle des passeports.', 'Tapis à bagages : cartons scotchés, valises énormes, porteurs.',
               'Change, cartes SIM, chauffeurs de taxi.', 'Derrière la barrière, les familles : pancartes, enfants sur les épaules.',
               'Retrouvailles bruyantes et tendres avec Tante Lalao et Toky.'])


# ═════════ 3. Antananarivo ═════════
def car_top(body='taxi'):
    s = Small(22, 36); s.r(0, 0, 21, 35, sh(body)); s.r(2, 6, 19, 29, body); s.r(3, 7, 18, 12, 'ciel'); s.r(3, 25, 18, 28, 'tole')
    s.r(0, 0, 2, 2, 'jaune'); s.r(19, 0, 21, 2, 'jaune'); return s.done()


def house(S, x, y, w, h, wall, roof='tole', balcony=True, seed=0):
    S.r(x, y - h, x + w, y, wall); S.r(x, y - h, x + w, y - h + 2, li(wall))
    S.p([(x - 3, y - h), (x + w // 2, y - h - 12), (x + w + 3, y - h)], roof); S.l([(x - 3, y - h), (x + w + 3, y - h)], sh(roof))
    for wx in range(x + 4, x + w - 6, 10):
        S.r(wx, y - h + 6, wx + 5, y - h + 13, 'nuit'); S.r(wx - 1, y - h + 6, wx - 1, y - h + 13, 'bois')
    if balcony: S.r(x + 2, y - h + 15, x + w - 2, y - h + 16, 'bois'); [S.px(bx, y - h + 17, 'bois') for bx in range(x + 2, x + w - 1, 3)]
    S.r(x + w // 2 - 3, y - 10, x + w // 2 + 3, y, 'bois')


def s3():
    S = Scene('gris'); rng = random.Random(33)
    # colline, maisons colorées
    S.r(0, 0, W, 120, 'eucalyptus'); S.speckle((0, 0, W, 120), ['foret', 'riz'], 300, 3)
    walls = ['ocre', 'terre', 'creme', 'eau', 'jacaranda', 'blanc', 'riz', 'taxi']
    for row, (yy, hh, ww) in enumerate(((34, 18, 26), (66, 24, 32), (112, 34, 40))):
        x = -10 + row * 9
        while x < W:
            house(S, x, yy, ww, hh, rng.choice(walls), rng.choice(['tole', 'terre', 'tole']), row == 2, row)
            x += ww + rng.randint(4, 12)
    for x in (140, 410): tree_top(S, x, 100, 14, 'jacaranda', x)
    # trottoirs, routes
    S.r(0, 120, W, 150, 'gris'); S.r(0, 150, W, 236, 'tole'); S.r(0, 236, W, 250, 'gris')
    S.r(250, 120, 320, 150, 'tole'); S.r(250, 236, 320, H, 'tole')
    for x in range(256, 316, 8): S.r(x, 140, x + 4, 150, 'blanc'); S.r(x, 236, x + 4, 246, 'blanc')
    S.l([(0, 193), (W, 193)], 'cendre')
    # poteaux et fils
    poles = [(40, 132), (210, 132), (360, 132), (530, 132)]
    for x, y in poles: S.r(x, y - 40, x + 2, y, 'bois'); S.r(x - 6, y - 40, x + 8, y - 38, 'bois')
    for (x0, y0), (x1, y1) in zip(poles, poles[1:]):
        for k in range(4):
            mid = ((x0 + x1) // 2, y0 - 30 + 6 + k * 3)
            S.l([(x0 - 5 + k * 4, y0 - 39), mid, (x1 - 5 + k * 4, y1 - 39)], 'encre')
    # marché (bas)
    S.r(0, 250, 250, H, 'taxi'); S.r(320, 250, W, H, 'taxi'); S.dither((0, 250, 250, H), 'paille', 4); S.dither((320, 250, W, H), 'paille', 4)
    for x, k in ((20, 'blanc'), (70, 'jaune'), (120, 'blanc'), (170, 'fady'), (360, 'jaune'), (410, 'blanc'), (460, 'eau'), (510, 'jaune')):
        S.put(stall(36, rng.choice(['magenta', 'foret', 'eau', 'fady'])), x + 18, 300)
        S.put(parasol(k, 15), x + 18, 290, z=301)
    # trafic : voie du haut vers la gauche, voie du bas vers la droite
    lane_up = [car('taxi', flip=True), bus('ocre', True), car('taxi', flip=True), moto(flip=True), truck('fady', 'foret', True), car('blanc', flip=True), bike(True), car('taxi', flip=True)]
    x = 10
    for v in lane_up: S.vehicle(v, x + v.size[0] // 2, 190); x += v.size[0] + rng.randint(2, 8)
    lane_dn = [car('taxi'), moto(), bus('blanc'), handcart(), car('taxi'), moto(col='eau'), car('jean'), bike(), car('taxi'), moto(col='jaune')]
    x = 20
    for v in lane_dn:
        if 240 < x < 330: x = 334
        S.vehicle(v, x + v.size[0] // 2, 232); x += v.size[0] + rng.randint(2, 6)
    for (x, y) in ((262, 118), (296, 290)): S.vehicle(car_top(rng.choice(['taxi', 'blanc'])), x, y)
    # policier au carrefour (uniforme générique)
    cop = dict(age='adult', build='regular', skin='peau2', hair='coily', top=('shirt', 'ciel'), bottom=('pants', 'nuit'), shoes=('dress_shoes',), acc=[('cap', 'nuit')])
    S.r(276, 182, 296, 186, 'blanc'); S.person(cop, 286, 196, 'left')
    # piétons qui passent entre les voitures
    for x, y, d in ((130, 214, 'down'), (220, 176, 'up'), (390, 210, 'down'), (470, 170, 'up'), (60, 210, 'down')):
        S.person(random_spec(rng, 'city'), x, y, d)
    S.crowd(14, (0, 128, W, 146), rng, 'city', ('left', 'right'), 16)
    S.crowd(36, (6, 252, 570, 322), rng, 'city', ('left', 'right', 'down', 'up'), 11)
    # vignette : le soir chez Tante Lalao
    v = Scene('bois'); v.im = Image.new('RGBA', (150, 100), c('peau1')); v.d = ImageDraw.Draw(v.im)
    v.r(0, 0, 150, 30, 'eau'); v.r(110, 6, 140, 26, 'nuit'); v.r(112, 8, 138, 24, 'ciel')
    v.r(30, 54, 110, 74, 'bois'); v.r(30, 54, 110, 56, li('bois'))
    for x in (40, 60, 80, 100): v.e(x - 4, 58, x + 4, 64, 'blanc'); v.e(x - 2, 59, x + 2, 62, 'creme')
    for (sp, x, y, d) in ((M['aunt_lalao'], 40, 52, 'down'), (M['cousin_toky'], 70, 50, 'down'), (M['cousin_fara'], 100, 52, 'down'), (HERO_M, 70, 96, 'up')):
        v.person(sp, x, y, d)
    vi = glow(v.render(), 125, 16, 30, 'ciel', .5)
    S.overlay(outline(pad(vi)), 418, 4)
    out = S.render()
    S.path('lane_w', 'vehicle', [[W, 190], [0, 190]], 'Voie vers l’ouest (bouchon)')
    S.path('lane_e', 'vehicle', [[0, 232], [W, 232]], 'Voie vers l’est')
    S.zone('crossing', 'flow', 250, 150, 70, 86, 'Carrefour : le policier fait passer une voie après l’autre')
    S.path('peds', 'walk', [[130, 250], [130, 214], [140, 150]], 'Piétons qui se faufilent entre les voitures')
    S.zone('sidewalk', 'flow', 0, 122, W, 28, 'Trottoir : on marche, on s’arrête, on parle')
    S.zone('market', 'sell', 0, 250, W, 74, 'Marché d’Analakely : parasols, étals, friperie')
    S.stop('cop', 286, 186, 'Le policier au carrefour')
    S.stop('evening', 495, 54, 'Vignette : le soir chez Tante Lalao, la télé allumée')
    return out, S, dict(n='3', title='Antananarivo', hero='m', counts=f'{S.people} personnes · {S.vehicles} véhicules',
        conteur="La ville ne l’attendait pas. Elle klaxonnait, vendait, montait et descendait ses escaliers, comme chaque jour.",
        beats=['Embouteillage : taxis beiges, taxi-be bondés, camion, motos, vélos, charrette à bras.', 'Le policier au carrefour, les piétons entre les voitures.',
               'Maisons colorées sur la colline, jacarandas, fils électriques emmêlés.', 'Le marché d’Analakely.',
               'Vignette : le soir chez la tante. Elle corrige doucement un geste du héros (premier fady).'])


# ═════════ 4. Gare routière ═════════
def s4():
    S = Scene('cendre'); rng = random.Random(44)
    S.dither((0, 0, W, H), 'tole', 4); S.speckle((0, 60, W, H), ['terre', 'taxi', 'tole'], 160, 5)
    for x, y, w in ((60, 280, 30), (330, 170, 40), (480, 300, 26)): S.e(x, y, x + w, y + 8, 'eau'); S.e(x + 4, y + 1, x + w - 8, y + 3, 'ciel')
    # guichets des coopératives (sans nom)
    for i, (x, k) in enumerate(((20, 'ocre'), (110, 'fady'), (200, 'eau'), (290, 'foret'), (380, 'jacaranda'), (470, 'jaune'))):
        S.r(x, 16, x + 74, 54, 'blanc'); S.r(x, 10, x + 74, 22, k); S.r(x + 2, 12, x + 72, 13, li(k))
        S.r(x + 10, 30, x + 40, 46, 'nuit'); S.r(x + 12, 32, x + 38, 44, 'tole'); S.r(x + 50, 28, x + 66, 54, 'bois')
        S.l([(x, 54), (x + 74, 54)], 'cendre')
    # minibus en rangées
    rows = [(138, 6, False), (214, 4, True), (294, 3, False)]
    roof_people = []
    for y, n, fl in rows:
        x = 40 if not fl else 90
        for i in range(n):
            mb = minibus(rng.choice(['blanc', 'creme', 'ciel', 'taxi']), rng.choice(['eau', 'fady', 'ocre', 'foret']), fl, True, rng)
            S.vehicle(mb, x + 31, y); x += 78 + (0 if fl else 10)
            if i in (1, 3) and y == 138: roof_people.append((x - 78 + 31, y - 28))
    # chargeurs debout sur le toit
    loader = dict(age='adult', build='broad', skin='peau2', hair='shaved', top=('tank', 'cendre'), bottom=('shorts', 'tole'), shoes=('barefoot',))
    for x, y in roof_people: S.items.append((y + 100, x - 16, y - 29, person_img(loader, 'down'))); S.people += 1
    # file aux guichets
    for x0 in (40, 130, 220, 310):
        for j in range(3): S.person(random_spec(rng, 'city', 'adult'), x0 + 14, 70 + j * 11, 'up')
    # rabatteurs
    rab = lambda r: dict(random_spec(r, 'city', 'adult'), acc=[('cap', r.choice(['jaune', 'fady', 'tole']))])
    for x, y in ((150, 158), (300, 236), (470, 158), (250, 314)): S.person(rab(rng), x, y, rng.choice(['left', 'right', 'down']))
    # vendeurs aux fenêtres
    vend = lambda r: dict(random_spec(r, 'village', 'adult'), hair='scarf', acc=[('sobika',)])
    for x, y in ((90, 150), (226, 228), (390, 150), (160, 310)): S.person(vend(rng), x, y, 'up')
    S.crowd(14, (10, 162, 566, 186), rng, 'city', ('left', 'right', 'down', 'up'), 18)
    S.crowd(6, (330, 240, 566, 266), rng, 'city', ('left', 'right', 'up'), 18)
    for x, y in ((520, 238), (530, 244), (60, 300)): S.put(chicken(rng.random() < .5), x, y)
    S.put(box('creme', 22, 8, 'ocre'), 540, 300); S.put(mat(20, 10, 'magenta'), 520, 304)
    hero = dict(HERO_F); hero['acc'] = [('backpack', 'ocre')]; S.person(hero, 340, 176, 'up')
    S.person(M['cousin_toky'], 356, 178, 'left')
    out = S.render()
    out = tint(out, 'jacaranda', .12); out = glow(out, 520, 20, 160, 'ocre', .22)
    S.zone('tickets', 'queue', 20, 58, 340, 40, 'Files aux guichets des coopératives')
    S.zone('boarding', 'wait', 10, 160, 556, 30, 'Allée : on attend que le minibus soit plein')
    S.path('board', 'walk', [[340, 176], [300, 166], [240, 146]], 'Monter dans le minibus')
    S.path('vendors', 'walk', [[90, 150], [170, 150], [250, 150], [390, 150]], 'Vendeurs qui longent les fenêtres')
    S.path('depart', 'vehicle', [[60, 138], [-40, 138]], 'Départ quand c’est plein')
    S.stop('roof', 109, 104, 'On charge les toits : valises, matelas, riz, poules, un vélo')
    S.stop('rabatteur', 150, 146, 'Les rabatteurs crient les destinations')
    return out, S, dict(n='4', title='La gare routière, à l’aube', hero='f', counts=f'{S.people} personnes · {S.vehicles} minibus',
        conteur="Ici, on ne part pas à l’heure. On part quand c’est plein.",
        beats=['Rabatteurs, guichets des coopératives (noms inventés).', 'Dizaines de minibus, toits chargés.',
               'Vendeurs aux fenêtres : mofo gasy, bananes, eau, cacahuètes.', 'On attend que le taxi-brousse soit plein, puis on se serre.'])
