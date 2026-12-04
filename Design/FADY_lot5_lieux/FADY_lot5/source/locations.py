"""FADY lot 5 — scènes-modèles des lieux, en 3 calques."""
import random, math
from l5kit import *
from kit import random_spec, person_img, minibus, car, luggage_cart, box, suitcase, chicken, dog, zebu, sign, pot


def people(layer_items, n, box_, rng, ctx='city', dirs=('down', 'left', 'right', 'up'), min_d=12):
    x0, y0, x1, y1 = box_; placed = []; tries = 0
    while len(placed) < n and tries < n * 60:
        tries += 1; x, y = rng.randint(x0, x1), rng.randint(y0, y1)
        if any(abs(x - a) < min_d and abs(y - b) < 7 for a, b in placed): continue
        placed.append((x, y)); layer_items.append((y, x - 16, y - 29, person_img(random_spec(rng, ctx), rng.choice(dirs))))


def preview(sc, crowd):
    bg, mid, fg = sc.layers(); out = bg.copy()
    items = list(sc.mid.items) + crowd
    for z, ox, oy, im in sorted(items, key=lambda t: t[0]): out.alpha_composite(im, (ox, oy))
    out.alpha_composite(sc.mid.im); out.alpha_composite(fg); return out


# ═════════ Aéroport ═════════
def airport():
    rng = random.Random(1); S = Scene3('gris')
    b = S.bg
    for x in range(0, W, 24): b.l([(x, 40), (x, H)], 'cendre')
    for y in range(40, H, 24): b.l([(0, y), (W, y)], 'cendre')
    b.r(0, 0, W, 40, 'blanc'); b.r(0, 36, W, 40, 'cendre')
    for x in range(20, 400, 60): b.r(x, 6, x + 40, 30, 'ciel'); b.r(x, 6, x + 40, 8, 'blanc')
    b.r(392, 90, 398, H, 'ciel'); b.r(392, 180, 398, 230, 'gris'); b.r(456, 40, W, H, 'taxi'); b.dither((456, 40, W, H), 'paille', 3)
    b.e(196, 110, 372, 200, 'tole'); b.e(204, 118, 364, 192, 'cendre'); b.e(222, 132, 346, 178, 'gris')
    for a in range(0, 360, 14):
        x = 284 + 84 * math.cos(math.radians(a)); y = 155 + 41 * math.sin(math.radians(a))
        b.l([(int(x), int(y)), (int(284 + 76 * math.cos(math.radians(a))), int(155 + 34 * math.sin(math.radians(a))))], 'tole')
    m = S.mid
    for x in (48, 98, 148): S.prop('passport_booth', booth(), 'mid', x, 88)
    for y in (110, 150, 190):
        m.l([(16, y - 4), (160, y - 4)], 'fady', 2)
        for x in range(16, 161, 36): S.prop('stanchion', stanchion(), 'mid', x, y)
    for i, a in enumerate(range(10, 360, 32)):
        x = 284 + 80 * math.cos(math.radians(a)); y = 155 + 38 * math.sin(math.radians(a))
        m.put(box('taxi', 10, 7, 'ocre') if i % 2 else suitcase(rng.choice(['fady', 'nuit', 'jacaranda']), 8, 7), int(x), int(y) + 4)
    S.prop('luggage_cart', luggage_cart(3, rng), 'mid', 222, 236); S.prop('luggage_cart', luggage_cart(2, rng), 'mid', 376, 100)
    ch = Small(60, 32); ch.r(0, 0, 59, 31, 'eau'); ch.r(0, 0, 59, 3, 'blanc'); ch.r(6, 8, 53, 20, 'ciel'); S.prop('exchange_desk', ch.done(), 'mid', 421, 82)
    for y in (90, 260): S.prop('barrier', barrier(12), 'mid', 452, y) if False else None
    for y in range(60, H, 40): S.prop('barrier_post', stanchion(), 'mid', 452, y)
    m.l([(452, 60), (452, 176)], 'gris', 3); m.l([(452, 234), (452, H)], 'gris', 3)
    S.prop('bench', bench(40), 'mid', 220, 300); S.prop('bench', bench(40), 'mid', 320, 300)
    f = S.fg
    for x in (180, 380): f.r(x, 0, x + 8, 60, 'blanc'); f.r(x + 6, 0, x + 8, 60, 'gris')
    sb = Small(80, 14); sb.r(0, 0, 79, 13, 'nuit'); [sb.l([(6 + i * 24, 5), (20 + i * 24, 5)], 'jaune') for i in range(3)]; [sb.l([(6 + i * 24, 8), (16 + i * 24, 8)], 'creme') for i in range(3)]
    f.im.alpha_composite(sb.done(), (150, 60)); f.im.alpha_composite(sb.done(), (430, 60))
    S.lights = [(60, 20), (180, 20), (300, 20), (420, 82)]
    crowd = []; people(crowd, 14, (20, 110, 160, 210), rng, 'airport', ('up',), 20); people(crowd, 18, (190, 96, 380, 232), rng, 'airport'); people(crowd, 20, (466, 70, 566, 316), rng, 'city', ('left',), 11)
    tiles = {'airport_floor': tile('gris', ['cendre', 'blanc'], kind='tiles'), 'airport_outside': tile('taxi', [('paille', 40, 1), ('terre', 6, 2)], 3)}
    return S, crowd, tiles, dict(name='Aéroport d’Ivato', key='airport', note='Hall d’arrivée, contrôle des passeports, tapis à bagages, sortie avec barrières.')


# ═════════ Antananarivo : rue en pente et escaliers ═════════
def tana_street():
    rng = random.Random(2); S = Scene3('eucalyptus'); b = S.bg
    b.speckle((0, 0, W, H), ['foret', 'riz'], 300, 3)
    b.p([(0, 30), (120, 10), (260, 26), (400, 6), (576, 20), (576, 0), (0, 0)], 'ciel')
    rova = Small(60, 26); rova.r(10, 8, 50, 25, 'terre'); rova.p([(6, 8), (30, 0), (54, 8)], 'tole'); [rova.r(x, 2, x + 3, 8, 'terre') for x in (10, 47)]
    b.im.alpha_composite(rova.done(), (380, 4))
    walls = ['ocre', 'terre', 'creme', 'eau', 'jacaranda', 'blanc', 'riz', 'taxi']
    for row, (yy, hh, ww) in enumerate(((60, 16, 24), (96, 22, 30))):
        x = -10 + row * 9
        while x < W:
            b.im.alpha_composite(house_city(ww, hh, rng.choice(walls), rng.choice(['tole', 'terre'])), (x, yy - hh - 16)); x += ww + rng.randint(4, 10)
    # rue en pente (diagonale) + escaliers
    b.p([(0, 300), (0, 230), (300, 150), (576, 120), (576, 190), (330, 220)], 'tole')
    b.l([(0, 230), (300, 150), (576, 120)], 'gris', 3); b.l([(0, 300), (330, 220), (576, 190)], 'gris', 3)
    for i in range(10):
        y = 324 - i * 9; x0 = 340 + i * 2
        b.r(x0, y - 9, x0 + 60, y, 'gris'); b.r(x0, y - 2, x0 + 60, y, 'cendre'); b.r(x0, y - 9, x0 + 60, y - 8, 'blanc')
    b.r(410, 230, 576, 324, 'taxi'); b.dither((410, 230, 576, 324), 'paille', 4)
    m = S.mid
    for i, x in enumerate((20, 90, 160, 230)):
        y = 236 - int(x * .27)
        S.prop('balcony_house', house_city(48, 32, rng.choice(walls), 'tole'), 'mid', x + 26, y)
    for x, y in ((440, 300), (500, 300), (470, 250)):
        S.prop('market_stall', stall_p(36, rng.choice(['magenta', 'foret', 'eau'])), 'mid', x, y)
    ps = [(60, 214), (250, 164), (460, 134)]
    for x, y in ps: S.prop('electric_pole', pole(56), 'mid', x, y)
    f = S.fg
    wires(f, [(x, y - 52) for x, y in ps], sag=12)
    f.im.alpha_composite(tree('jacaranda', 1.3, 3), (-10, 250))
    for x, k in ((430, 'jaune'), (500, 'blanc')): f.im.alpha_composite(parasol_p(k, 16), (x - 17, 262))
    S.lights = [(x + 20, 80) for x in range(0, W, 60)]
    crowd = []; people(crowd, 10, (20, 200, 300, 240), rng); people(crowd, 8, (345, 240, 400, 320), rng, 'city', ('up', 'down')); people(crowd, 14, (420, 250, 570, 320), rng)
    tiles = {'tana_asphalt': tile('tole', [('cendre', 14, 2), ('nuit', 8, 1)], 4), 'tana_sidewalk': tile('gris', ['cendre', 'blanc'], kind='bricks'),
             'tana_stairs': tile('gris', ['blanc', 'cendre'], kind='stairs'), 'tana_market_dirt': tile('taxi', [('paille', 30, 1), ('terre', 8, 2)], 5)}
    return S, crowd, tiles, dict(name='Antananarivo — rue en pente', key='tana_street', note='Rues en pente, escaliers, maisons à balcons, poteaux aux fils emmêlés, marché ; le Rova au loin (silhouette générique).')


# ═════════ Antananarivo : lac Anosy, jacarandas, rizières, briqueteries ═════════
def tana_lake():
    rng = random.Random(3); S = Scene3('riz'); b = S.bg
    for i, y in enumerate(range(200, H, 16)):
        b.r(0, y, 220, y + 13, 'riz' if i % 2 else 'eucalyptus'); b.l([(0, y + 14), (220, y + 14)], 'terre', 2)
    b.e(170, 40, 500, 190, 'eau'); b.e(190, 54, 480, 176, li('eau')) if False else None
    for _ in range(40):
        x, y = rng.randint(200, 460), rng.randint(60, 170); b.l([(x, y), (x + 6, y)], 'ciel')
    b.e(316, 100, 352, 124, 'riz'); b.r(332, 92, 335, 110, 'gris')        # îlot (sans monument précis)
    b.p([(150, 0), (576, 0), (576, 40), (480, 34), (170, 40)], 'eucalyptus')
    for x in range(160, 560, 30): b.im.alpha_composite(house_city(24, 14, rng.choice(['ocre', 'creme', 'terre', 'jacaranda']), 'tole'), (x, 0))
    b.e(150, 30, 520, 200, 'gris'); b.e(166, 40, 504, 190, 'eau')
    for _ in range(50):
        x, y = rng.randint(190, 480), rng.randint(55, 175); b.l([(x, y), (x + 5, y)], 'ciel')
    b.e(316, 100, 352, 124, 'riz')
    b.r(440, 220, 576, 324, 'terre'); b.dither((440, 220, 576, 324), 'laterite', 3)
    m = S.mid
    for i in range(12):
        a = i * 2 * math.pi / 12; x = 335 + 178 * math.cos(a); y = 115 + 86 * math.sin(a)
        if y < 50: continue
        S.prop('jacaranda', tree('jacaranda', 1.0, i), 'mid', int(x), int(y) + 20)
    for x, y in ((470, 270), (530, 300), (500, 240)): S.prop('brick_kiln', kiln(), 'mid', x, y)
    f = S.fg
    f.im.alpha_composite(tree('jacaranda', 1.4, 9), (520, -6)); f.im.alpha_composite(tree('jacaranda', 1.2, 10), (-14, 120))
    S.lights = [(x, 196) for x in range(200, 480, 50)]
    crowd = []; people(crowd, 12, (180, 196, 480, 214), rng); people(crowd, 5, (20, 220, 200, 320), rng, 'village')
    tiles = {'lake_water': tile('eau', ['ciel', 'jean'], kind='water'), 'paddy': tile('riz', ['foret', 'eucalyptus'], kind='paddy'), 'brickyard': tile('terre', [('laterite', 20, 2), ('taxi', 6, 1)], 6)}
    return S, crowd, tiles, dict(name='Antananarivo — lac Anosy', key='tana_lake', note='Le lac et ses jacarandas violets, les rizières aux portes de la ville, les briqueteries qui fument.')


# ═════════ Gare routière ═════════
def bus_station():
    rng = random.Random(4); S = Scene3('cendre'); b = S.bg
    b.dither((0, 0, W, H), 'tole', 4); b.speckle((0, 60, W, H), ['terre', 'taxi', 'tole'], 160, 5)
    for x, y, w in ((60, 280, 30), (330, 170, 40), (480, 300, 26)): b.e(x, y, x + w, y + 8, 'eau'); b.e(x + 4, y + 1, x + w - 8, y + 3, 'ciel')
    m = S.mid
    for i, (x, k) in enumerate(((20, 'ocre'), (110, 'fady'), (200, 'eau'), (290, 'foret'), (380, 'jacaranda'), (470, 'jaune'))):
        S.prop(f'ticket_booth', ticket_booth(k), 'mid', x + 32, 56)
    for y, n, fl in ((138, 6, False), (214, 4, True), (294, 3, False)):
        x = 40 if not fl else 90
        for i in range(n):
            mb = minibus(rng.choice(['blanc', 'creme', 'ciel', 'taxi']), rng.choice(['eau', 'fady', 'ocre', 'foret']), fl, True, rng)
            m.put(mb, x + 31, y); x += 78 + (0 if fl else 10)
    for x, y in ((540, 300), (520, 260)): S.prop('crates', box('creme', 22, 10, 'ocre'), 'mid', x, y)
    cage = Small(18, 12); cage.r(0, 0, 17, 11, 'paille'); [cage.l([(x, 0), (x, 11)], 'bois') for x in range(0, 18, 3)]; cage.e(5, 4, 10, 9, 'laterite')
    S.prop('chicken_cage', cage.done(), 'mid', 500, 300)
    S.prop('bench', bench(36), 'mid', 520, 190)
    f = S.fg
    awn = Small(W, 10); awn.r(0, 0, W - 1, 9, 'tole'); [awn.l([(x, 0), (x + 4, 9)], 'cendre') for x in range(0, W, 12)]
    f.im.alpha_composite(awn.done(), (0, 0))
    S.lights = [(x + 32, 36) for x in (20, 110, 200, 290, 380, 470)]
    crowd = []; people(crowd, 12, (20, 66, 360, 92), rng, 'city', ('up',), 14); people(crowd, 16, (10, 162, 566, 186), rng); people(crowd, 6, (330, 240, 566, 266), rng)
    tiles = {'station_ground': tile('cendre', [('tole', 30, 2), ('terre', 8, 2), ('taxi', 10, 1)], 7), 'oil_puddle': tile('cendre', [('nuit', 6, 3), ('jacaranda', 3, 1), ('tole', 20, 1)], 8)}
    return S, crowd, tiles, dict(name='Gare routière', key='bus_station', note='Minibus en rangées, toits chargés, guichets des coopératives (sans nom), vendeurs.')


# ═════════ Route (RN2) ═════════
def road():
    rng = random.Random(5); S = Scene3('riz'); b = S.bg
    b.r(0, 0, W, 110, 'eucalyptus')
    for i, k in enumerate(('eucalyptus', 'foret', 'profond')):
        base = -20 + 160 * (i + 1) / 4; pts = [(0, H)] + [(x, base - 14 * math.sin(x / 70 + i * 2 + 5)) for x in range(0, W + 24, 24)] + [(W, H)]
        b.p(pts, k)
    for i, y in enumerate(range(236, H, 18)):
        b.r(0, y, W, y + 15, 'riz' if i % 2 else 'eucalyptus'); b.l([(0, y + 16), (W, y + 16)], 'terre', 2)
    def ry(x): return 196 - 64 * math.sin(math.pi * (x + 10) / (W + 20)) * .8 + 20 * (x / W)
    top = [(x, ry(x) - 22) for x in range(-10, W + 12, 12)]; bot = [(x, ry(x) + 22) for x in range(-10, W + 12, 12)]
    b.p(top + bot[::-1], 'tole'); b.l(top, 'taxi', 3); b.l(bot, 'taxi', 4)
    b.p([(160, ry(160) + 24), (440, ry(440) + 24), (440, 236), (160, 236)], 'taxi'); b.dither((160, int(ry(300)) + 26, 440, 234), 'paille', 3)
    m = S.mid
    for x in (370, 430, 492): S.prop('roadside_house', house_brick(48, 26, rng.choice(['tole', 'paille']), 'terre', False), 'mid', x + 29, int(ry(x)) - 24)
    ho = house_brick(70, 26, 'tole', 'creme', False); S.prop('hotely', ho, 'mid', 80, int(ry(40)) - 26)
    S.prop('hotely_sign', sign_board('jaune'), 'mid', 78, int(ry(76)) - 52)
    S.prop('fruit_stall', stall_p(30, 'eau', ('jaune', 'jaune', 'ocre', 'riz')), 'mid', 470, 232)
    sac = Small(10, 13); sac.r(0, 2, 9, 12, 'tole'); sac.r(1, 0, 8, 2, 'encre')
    for i, x in enumerate((508, 520, 532, 544)): S.prop('charcoal_sack', sac.done(), 'mid', x, 232 + (i % 2) * 3)
    km = Small(8, 14); km.r(0, 4, 7, 13, 'blanc'); km.e(0, 0, 7, 7, 'fady'); km.r(2, 8, 5, 9, 'nuit')
    S.prop('km_marker', km.done(), 'mid', 200, int(ry(200)) + 34)
    S.prop('bench', bench(30), 'mid', 80, int(ry(80)) - 12)
    f = S.fg
    for x in (0, 520): f.im.alpha_composite(tree('eucalyptus', 1.5, x), (x, 200))
    S.lights = [(80, int(ry(80)) - 40), (400, int(ry(400)) - 40), (460, int(ry(460)) - 40)]
    crowd = []; people(crowd, 12, (180, int(ry(300)) + 40, 430, 234), rng); people(crowd, 4, (50, int(ry(60)) - 20, 120, int(ry(60)) - 10), rng, 'village', ('down',))
    tiles = {'road_asphalt': tile('tole', [('cendre', 18, 2), ('nuit', 4, 1)], 9), 'road_shoulder': tile('taxi', [('paille', 30, 1), ('cendre', 6, 2)], 10), 'red_earth': tile('terre', [('laterite', 22, 2), ('taxi', 8, 1)], 11)}
    return S, crowd, tiles, dict(name='La route (RN2)', key='road', note='Virages, village-rue, étals de fruits et de charbon, hotely. Les eucalyptus du premier plan passent devant les personnages.')


# ═════════ Village familial ═════════
def village():
    rng = random.Random(6); S = Scene3('riz'); b = S.bg
    b.speckle((0, 0, W, H), ['foret', li('riz')], 400, 6, 2)
    b.p([(0, 0), (576, 0), (576, 46), (380, 30), (240, 54), (0, 40)], 'eucalyptus')
    b.r(170, 140, 470, 300, 'taxi'); b.dither((170, 140, 470, 300), 'creme', 5)
    b.r(170, 136, 470, 140, 'terre'); b.r(466, 136, 470, 300, 'terre'); b.r(170, 296, 470, 300, 'terre'); b.r(170, 200, 174, 300, 'terre')
    b.p([(110, 0), (140, 0), (250, 168), (214, 172)], 'taxi')
    b.r(486, 220, 576, 324, 'riz'); b.l([(486, 220), (576, 220)], 'blanc'); b.l([(531, 220), (531, 324)], 'blanc')
    for i, y in enumerate(range(250, H, 16)):
        b.r(0, y, 150, y + 13, 'riz' if i % 2 else 'eucalyptus'); b.l([(0, y + 14), (150, y + 14)], 'terre', 2)
    m = S.mid
    S.prop('tomb_on_hill', tomb_hill(), 'bg', 320, 46)
    S.prop('family_house', house_brick(120, 40, 'tole', 'terre', True), 'mid', 365, 140)
    S.prop('granary', granary(), 'mid', 200, 140)
    S.prop('church', church(60), 'mid', 70, 120)
    S.prop('school', school(80), 'mid', 540, 110)
    S.prop('grocery', shop(46), 'mid', 520, 196)
    S.prop('well', well(), 'mid', 130, 230)
    S.prop('outdoor_kitchen', kitchen_fire(3), 'mid', 420, 292)
    S.prop('mortar', mortar(), 'mid', 230, 214); S.prop('mortar', mortar(), 'mid', 250, 220)
    for x, y in ((290, 250), (340, 262)): S.prop('mat', mat_p(44, 20), 'mid', x, y)
    S.prop('chair', chair(), 'mid', 316, 210); S.prop('bench', bench(30), 'mid', 380, 200)
    S.prop('football_goal', goal(), 'mid', 531, 236)
    f = S.fg
    f.im.alpha_composite(tree('mango', 1.2, 1), (180, 140)); f.im.alpha_composite(tree('mango', 1.0, 2), (-10, 260)); f.im.alpha_composite(tree('eucalyptus', 1.2, 3), (548, 150))
    S.lights = [(330, 112), (365, 112), (400, 112), (520, 180), (420, 280)]
    crowd = []; people(crowd, 14, (190, 160, 460, 290), rng, 'village'); people(crowd, 6, (494, 230, 570, 316), rng, 'village')
    tiles = {'courtyard_earth': tile('taxi', [('creme', 30, 1), ('paille', 10, 2)], 12), 'grass': tile('riz', [('foret', 20, 1), (li('riz'), 14, 1)], 13),
             'paddy': tile('riz', ['foret', 'eucalyptus'], kind='paddy'), 'mud_path': tile('terre', [('laterite', 18, 2), ('taxi', 10, 1)], 14)}
    return S, crowd, tiles, dict(name='Le village familial', key='village', note='Cour, maison de famille, cuisine extérieure, grenier à riz, puits, église, école, épicerie, terrain de foot, tombeau sur la colline.')


LOCATIONS = [airport, tana_street, tana_lake, bus_station, road, village]
