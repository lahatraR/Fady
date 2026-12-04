"""Scènes 5 à 8 du prologue."""
import random, math
from PIL import Image, ImageDraw
from kit import *
from scenes_a import tree_top, house, M, HERO_M, HERO_F
import characters as ch


def hills(S, y0, y1, seed, cols=('eucalyptus', 'foret', 'profond')):
    rng = random.Random(seed)
    for i, k in enumerate(cols):
        base = y0 + (y1 - y0) * (i + 1) / (len(cols) + 1)
        pts = [(0, H)]
        for x in range(0, W + 24, 24): pts.append((x, base - 14 * math.sin(x / 70 + i * 2 + seed) - rng.randint(0, 6)))
        pts.append((W, H)); S.p(pts, k)
        S.speckle((0, int(base) - 6, W, int(base) + 30), [li(k)], 60, seed + i, 2)


def brick_house(S, x, y, w=52, h=30, roof='tole', wall='terre', storey=False):
    hh = h + (16 if storey else 0)
    S.r(x, y - hh, x + w, y, wall); S.r(x + w - 4, y - hh, x + w, y, sh(wall))
    for yy in range(y - hh + 3, y, 4): S.l([(x, yy), (x + w, yy)], sh(wall))
    S.p([(x - 4, y - hh), (x + 8, y - hh - 14), (x + w - 8, y - hh - 14), (x + w + 4, y - hh)], roof)
    S.l([(x - 4, y - hh), (x + w + 4, y - hh)], sh(roof)); S.l([(x + 8, y - hh - 14), (x + w - 8, y - hh - 14)], li(roof))
    for wx in range(x + 6, x + w - 8, 14): S.r(wx, y - hh + 6, wx + 6, y - hh + 14, 'nuit'); S.r(wx - 1, y - hh + 6, wx - 1, y - hh + 14, 'bois'); S.r(wx + 7, y - hh + 6, wx + 7, y - hh + 14, 'bois')
    if storey:
        S.r(x + 2, y - 16, x + w - 2, y - 15, 'bois')
        for bx in range(x + 2, x + w - 1, 3): S.px(bx, y - 14, 'bois')
    S.r(x + w // 2 - 4, y - 13, x + w // 2 + 4, y, 'bois')


# ═════════ 5. La route ═════════
def s5():
    S = Scene('riz'); rng = random.Random(55)
    S.r(0, 0, W, 110, 'eucalyptus'); hills(S, -20, 140, 5)
    for x, y in ((250, 84), (470, 70)):  # lavaka : ravines rouges dans la colline
        S.p([(x, y), (x + 10, y - 2), (x + 16, y + 14), (x + 12, y + 30), (x + 2, y + 32), (x - 6, y + 16)], 'terre')
        S.l([(x + 4, y + 2), (x + 6, y + 28)], 'laterite'); S.l([(x + 10, y + 4), (x + 9, y + 24)], 'laterite')
    # rizières en bas
    for i, y in enumerate(range(236, H, 18)):
        S.r(0, y, W, y + 15, 'riz' if i % 2 else 'eucalyptus'); S.l([(0, y + 16), (W, y + 16)], 'terre', 2)
        for x in range(4 + (i % 2) * 5, W, 10): S.l([(x, y + 12), (x + 2, y + 4)], 'foret')
    # route en virage
    pts_top, pts_bot = [], []
    for x in range(-10, W + 12, 12):
        cy = 196 - 64 * math.sin(math.pi * (x + 10) / (W + 20)) * .8 + 20 * (x / W)
        pts_top.append((x, cy - 22)); pts_bot.append((x, cy + 22))
    S.p(pts_top + pts_bot[::-1], 'tole')
    S.l(pts_top, 'taxi', 3); S.l(pts_bot, 'taxi', 4)
    def road_y(x): return 196 - 64 * math.sin(math.pi * (x + 10) / (W + 20)) * .8 + 20 * (x / W)
    # bas-côté
    S.p([(160, road_y(160) + 24), (440, road_y(440) + 24), (440, 236), (160, 236)], 'taxi'); S.dither((160, int(road_y(300)) + 26, 440, 234), 'paille', 3)
    # village-rue en haut à droite + hotely à gauche
    for i, x in enumerate((370, 430, 492)):
        brick_house(S, x, int(road_y(x)) - 26, 48, 26, rng.choice(['tole', 'paille']), 'terre')
    brick_house(S, 40, int(road_y(40)) - 28, 70, 26, 'tole', 'creme')
    S.put(sign(22, 10, 'jaune', True), 76, int(road_y(76)) - 58)
    S.r(54, int(road_y(60)) - 24, 104, int(road_y(60)) - 20, 'bois')
    # minibus crevé, au bord de la route
    rx = 300; ry = int(road_y(rx)) + 18
    mb = minibus('blanc', 'fady', False, True, rng); S.vehicle(mb, rx, ry)
    tire = Small(10, 10); tire.e(0, 0, 9, 9, 'encre'); tire.e(3, 3, 6, 6, 'cendre'); S.put(tire.done(), rx + 40, ry + 12)
    jack = Small(6, 6); jack.r(0, 3, 5, 5, 'fady'); jack.r(2, 0, 3, 3, 'tole'); S.put(jack.done(), rx + 18, ry + 4)
    driver = dict(age='adult', build='broad', skin='peau2', hair='coily', top=('tshirt', 'cendre'), bottom=('pants', 'tole'), shoes=('sandals',), acc=[('cap', 'tole')])
    S.person(driver, rx + 30, ry + 22, 'left')
    # passagers qui attendent sur le bas-côté
    S.crowd(13, (180, 244, 430, 270) if False else (180, ry + 26, 430, 234), rng, 'city', ('down', 'left', 'right', 'up'), 13)
    S.person(dict(HERO_F, acc=[('phone',)]), 240, ry + 30, 'down')
    # étal de fruits, sacs de charbon
    S.put(stall(30, 'eau', ('jaune', 'jaune', 'ocre', 'riz')), 470, 232)
    for i, x in enumerate((508, 520, 532, 544)):
        sac = Small(10, 13); sac.r(0, 2, 9, 12, 'tole'); sac.r(1, 0, 8, 2, 'encre'); S.put(sac.done(), x, 232 + (i % 2) * 3)
    S.person(dict(random_spec(rng, 'village', 'adult'), hair='scarf'), 480, 214, 'down')
    S.person(random_spec(rng, 'village', 'adult'), 528, 216, 'left')
    # gens au hotely
    for x in (60, 76, 92): S.person(random_spec(rng, 'village', 'adult'), x, int(road_y(60)) - 14, 'down')
    # enfants qui saluent
    for x, y in ((140, 140), (156, 146), (172, 138)): S.person(random_spec(rng, 'village', 'kid'), x, y, 'down')
    # camion qui passe
    S.vehicle(truck('eau', 'paille', True), 150, int(road_y(150)) + 14)
    S.put(chicken(), 200, 150); S.put(dog(True), 450, 160)
    out = S.render(); out = glow(out, 520, 10, 180, 'ocre', .16)
    S.path('road', 'vehicle', [[0, int(road_y(0))], [150, int(road_y(150))], [300, int(road_y(300))], [450, int(road_y(450))], [W, int(road_y(W))]], 'RN2 : virages, on double en klaxonnant')
    S.zone('wait', 'wait', 170, ry + 22, 270, 236 - ry - 22, 'Tout le monde descend et attend sur le bas-côté')
    S.path('to_hotely', 'walk', [[240, ry + 30], [150, int(road_y(150)) - 4], [80, int(road_y(80)) - 16]], 'Certains montent manger au hotely')
    S.path('kids', 'run', [[156, 146], [200, int(road_y(200)) - 26], [260, int(road_y(260)) - 26]], 'Les enfants courent saluer')
    S.zone('stalls', 'sell', 456, 206, 110, 32, 'Étals : fruits, sacs de charbon')
    S.stop('flat', rx + 36, ry + 8, 'La crevaison : le chauffeur change la roue')
    S.stop('hotely', 80, int(road_y(80)) - 30, 'Hotely : riz, brochettes, bouillon')
    return out, S, dict(n='5', title='La route (RN2, vers l’Est)', hero='f', counts=f'{S.people} personnes · {S.vehicles} véhicules',
        conteur="Une crevaison, un bas-côté, des inconnus qui partagent des bananes. Le pays commençait à lui revenir.",
        beats=['Virages, Hautes Terres qui deviennent forêt (lavaka sur les collines).', 'Crevaison : tout le monde descend et attend sur le bas-côté.',
               'Étals de fruits, sacs de charbon, enfants qui saluent.', 'Halte au hotely : riz, brochettes, bouillon.', 'Plus tard : la nuit, les phares, quelqu’un chante dans le minibus.'])


# ═════════ 6. L'arrivée au village ═════════
def courtyard_base(S, rng):
    S.r(0, 0, W, 34, 'tole'); S.l([(0, 2), (W, 2)], 'taxi', 2); S.l([(0, 32), (W, 32)], 'taxi', 2)
    S.p([(110, 34), (140, 34), (250, 168), (214, 172)], 'taxi'); S.dither((120, 40, 240, 168), 'paille', 4)
    S.r(170, 140, 540, 312, 'taxi'); S.dither((170, 140, 540, 312), 'creme', 5)
    S.r(170, 136, 540, 140, 'terre'); S.r(536, 136, 540, 312, 'terre'); S.r(170, 308, 540, 312, 'terre'); S.r(170, 200, 174, 312, 'terre')
    brick_house(S, 340, 136, 120, 40, 'tole', 'terre', storey=True)
    brick_house(S, 480, 136, 50, 26, 'paille', 'terre')
    for x, y in ((40, 120), (30, 250), (560, 70)): brick_house(S, x, y, 50, 24, rng.choice(['paille', 'tole']), 'terre')
    # grenier, puits
    S.r(60, 170, 90, 200, 'bois'); S.p([(54, 170), (75, 156), (96, 170)], 'paille')
    S.e(100, 280, 124, 296, 'pierre' if False else 'cendre'); S.e(104, 282, 120, 292, 'nuit')
    tree_top(S, 214, 176, 22, 'foret', 3)


def s6():
    S = Scene('riz'); rng = random.Random(66)
    S.speckle((0, 0, W, H), ['foret', li('riz')], 400, 6, 2)
    courtyard_base(S, rng)
    S.vehicle(minibus('creme', 'ocre', False, True, rng), 80, 30)
    # cuisine extérieure
    for x in (460, 494, 520): S.put(pot(9, True), x, 292)
    for i in range(6): S.r(420 + i * 4, 296, 422 + i * 4, 304, 'bois')
    cook = lambda r: dict(random_spec(r, 'village', 'adult'), hair='scarf', acc=[('apron', 'creme')])
    for x, y in ((452, 276), (486, 270), (516, 280)): S.person(cook(rng), x, y, 'down')
    # nattes
    for x, y in ((300, 230), (360, 260)): S.put(mat(46, 20, 'paille'), x, y)
    # hommes sous l'arbre
    for x, y in ((196, 200), (212, 210), (232, 200), (222, 190)): S.person(dict(random_spec(rng, 'village', 'adult'), acc=[('lamba', 'blanc', 'gris')]), x, y, rng.choice(['right', 'left', 'down']))
    # villageois de la cour
    S.crowd(9, (290, 168, 420, 250), rng, 'village', ('down', 'left', 'right'), 14)
    S.crowd(4, (300, 270, 410, 300), rng, 'village', ('up', 'left', 'right'), 14)
    # enfants qui courent vers l'arrivant
    for x, y in ((180, 110), (196, 118), (166, 124)): S.person(random_spec(rng, 'village', rng.choice(['kid', 'child'])), x, y, 'up')
    S.put(dog(True), 200, 96); S.put(dog(False, 'peau1'), 150, 92)
    for x, y in ((260, 290), (270, 296), (520, 200)): S.put(chicken(rng.random() < .5), x, y)
    # les grandes retrouvailles
    S.person(HERO_M, 254, 166, 'right')
    S.person(M['grandma_soa'], 272, 166, 'left')
    S.person(M['brother_mamy'], 296, 180, 'left')
    S.person(M['aunt_voahangy'], 270, 186, 'up')
    S.person(M['sister_nirina'], 316, 160, 'left'); S.person(M['niece_kanto'], 330, 158, 'left'); S.person(M['nephew_tsiry'], 328, 168, 'left')
    S.person(M['uncle_haja'], 372, 150, 'left')
    S.person(M['cousin_fara'], 238, 186, 'up'); S.person(M['cousin_toky'], 234, 160, 'right')
    S.person(M['great_uncle'], 410, 190, 'left'); S.person(dict(random_spec(rng, 'village', 'elder'), acc=[('lamba', 'blanc', 'ocre'), ('cane',)]), 394, 196, 'right')
    out = S.render()
    S.path('arrive', 'walk', [[90, 50], [130, 60], [200, 120], [240, 160]], 'Dernier kilomètre à pied depuis la route')
    S.path('kids', 'run', [[300, 200], [220, 150], [180, 110]], 'Les enfants courent à sa rencontre')
    S.zone('kitchen', 'work', 420, 250, 116, 56, 'Cuisine : grandes marmites, on remue, on attise')
    S.zone('men', 'talk', 180, 178, 70, 40, 'Les hommes discutent sous l’arbre')
    S.zone('mats', 'sit', 290, 216, 130, 64, 'Nattes au sol (deuil) : on s’assoit, on reçoit')
    S.stop('r1', 264, 156, '1 · La grand-mère prend son visage dans ses mains')
    S.stop('r2', 296, 170, '2 · Le frère lui serre la main, froidement')
    S.stop('r3', 270, 178, '3 · La tante l’étreint en pleurant')
    S.stop('r4', 330, 150, '4 · Les nièces se cachent derrière Nirina, puis approchent')
    S.stop('r5', 372, 140, '5 · L’oncle rappelle les règles de la maison')
    S.stop('r6', 236, 150, '6 · Les cousins demandent ce qu’il a rapporté')
    S.stop('r7', 402, 182, '7 · Un vieux voisin raconte une histoire de Dadabe')
    return out, S, dict(n='6', title='L’arrivée au village', hero='m', counts=f'{S.people} personnes',
        conteur="« C’est le petit-fils de Ranaivo. » La phrase courut plus vite que lui jusqu’à la cour.",
        beats=['Le taxi-brousse dépose au bord de la route ; dernier kilomètre à pied.', 'Les enfants courent, les chiens aboient, les gens sortent des maisons.',
               'La cour pleine : marmites, hommes qui discutent, nattes au sol.', 'Les sept retrouvailles, numérotées sur l’image.'])


# ═════════ 7. La veillée ═════════
def s7():
    S = Scene('riz'); rng = random.Random(77)
    S.speckle((0, 0, W, H), ['foret'], 300, 7, 2)
    courtyard_base(S, rng)
    for x, y in ((250, 230), (300, 230), (350, 230), (250, 262), (300, 262), (350, 262)): S.put(mat(46, 22, 'paille'), x, y)
    # table : café, enveloppes
    t = Small(40, 18); t.r(0, 4, 39, 10, 'bois'); t.r(0, 4, 39, 5, li('bois')); t.r(3, 11, 4, 17, 'bois'); t.r(35, 11, 36, 17, 'bois')
    t.r(4, 0, 8, 5, 'tole'); [t.e(x, 2, x + 3, 5, 'blanc') for x in (12, 17)]; [t.r(x, 1, x + 4, 4, 'creme') for x in (24, 30)]
    S.put(t.done(), 450, 210)
    # lampes
    for x, y in ((210, 200), (420, 190), (300, 290), (480, 260)):
        S.r(x, y - 22, x, y, 'bois'); S.put(lantern(), x, y - 20)
    # orateur (kabary) et assemblée
    S.person(dict(M['great_uncle'], acc=[('lamba', 'blanc', 'terre')]), 300, 210, 'down')
    S.crowd(16, (236, 232, 380, 292), rng, 'night', ('up',), 11)
    # chanteuses
    sing = lambda r: dict(random_spec(r, 'night', 'adult'), hair=r.choice(['bun', 'scarf']), acc=[('lamba', 'blanc', 'gris')])
    for i, (x, y) in enumerate(((196, 240), (208, 248), (220, 238), (196, 262), (212, 268))): S.person(sing(rng), x, y, 'right')
    for sp, x, y, d in ((M['grandma_soa'], 400, 230, 'left'), (HERO_F, 410, 250, 'left'), (M['uncle_haja'], 440, 236, 'left'), (M['aunt_voahangy'], 470, 230, 'down')):
        S.person(sp, x, y, d)
    S.crowd(4, (430, 254, 520, 290), rng, 'night', ('up', 'left'), 14)
    out = S.render()
    out = tint(out, 'nuit', .55)
    for x, y in ((210, 180), (420, 170), (300, 270), (480, 240)): out = glow(out, x, y, 44, 'jaune', .32)
    out = glow(out, 400, 104, 60, 'ocre', .2)
    # vignette : la procession à l'aube, vue de loin
    v = Image.new('RGBA', (170, 96)); vd = ImageDraw.Draw(v)
    for i, k in enumerate(('jacaranda', 'magenta', 'ocre', 'jaune')): vd.rectangle((0, i * 10, 169, i * 10 + 10), fill=c(k))
    vd.polygon([(0, 96), (0, 70), (50, 52), (100, 30), (140, 40), (169, 60), (169, 96)], fill=c('foret'))
    vd.polygon([(0, 96), (0, 80), (60, 70), (110, 60), (169, 74), (169, 96)], fill=c('profond'))
    vd.rectangle((92, 24, 110, 32), fill=c('cendre')); vd.rectangle((92, 24, 110, 25), fill=c('gris'))
    for i in range(14):
        x = 30 + i * 4.5; y = 74 - i * 2.6
        vd.rectangle((int(x), int(y), int(x) + 1, int(y) + 2), fill=c('encre')); vd.point((int(x), int(y) - 1), fill=c('blanc' if i % 3 == 0 else 'encre'))
    S.overlay(outline(pad(v)), 396, 4)
    out.alpha_composite(outline(pad(v)), (396, 4))
    S.zone('assembly', 'sit', 236, 222, 150, 74, 'Assemblée sur les nattes, tournée vers l’orateur')
    S.zone('singers', 'sit', 186, 230, 44, 44, 'Chants')
    S.zone('coffee', 'work', 440, 196, 60, 30, 'Café, enveloppes de condoléances')
    S.stop('kabary', 300, 200, 'Discours (kabary) des anciens')
    S.path('serve', 'walk', [[470, 216], [430, 226], [380, 236], [330, 250]], 'On sert le café de natte en natte')
    S.stop('dawn', 480, 50, 'Vignette : à l’aube, la procession vers le tombeau, vue de loin. Puis le silence.')
    return out, S, dict(n='7', title='La veillée et les funérailles', hero='f', counts=f'{S.people} personnes',
        conteur="On chanta jusqu’à tard. Les anciens parlèrent. À l’aube, la famille monta la colline ; elle, elle regarda de loin.",
        beats=['Nuit : chants, café, lampes.', 'Discours (kabary) des anciens, enveloppes de condoléances.',
               'Vignette : la procession à l’aube, minuscule, vue de loin. Jamais de corps, jamais de rituel mis en spectacle.'])


# ═════════ 8. Le lendemain ═════════
def s8():
    S = Scene('riz'); rng = random.Random(88)
    for i, y in enumerate(range(0, H, 36)):
        top = [(x, y + 6 * math.sin(x / 60 + i)) for x in range(0, W + 20, 20)]
        S.p(top + [(W, y + 36), (0, y + 36)], 'riz' if i % 2 else 'eucalyptus')
        S.l(top, 'terre', 3)
        for x in range(6 + (i % 2) * 4, W, 9): S.l([(x, y + 26), (x + 2, y + 16)], 'foret')
    # zones abîmées : riz couché, séché
    for x0, y0, w, h in ((70, 56, 190, 64), (300, 118, 220, 76), (30, 196, 160, 56)):
        pts = []
        for k in range(14):
            a_ = k / 14 * 2 * math.pi; rr = 1 + .18 * math.sin(3 * a_ + x0) + rng.uniform(-.08, .08)
            pts.append((x0 + w / 2 + w / 2 * rr * math.cos(a_), y0 + h / 2 + h / 2 * rr * math.sin(a_)))
        S.p(pts, 'paille')
        for yy in range(y0 + 6, y0 + h - 4, 4):
            for xx in range(x0 + 8, x0 + w - 10, 7):
                if ((xx - x0 - w / 2) / (w / 2)) ** 2 + ((yy - y0 - h / 2) / (h / 2)) ** 2 < .7:
                    S.l([(xx, yy), (xx + 5, yy + 1)], 'bois' if (xx + yy) % 3 else 'peau1')
    # digue rompue, eau qui s'échappe
    S.r(252, 104, 268, 110, 'bois')
    S.p([(254, 110), (266, 110), (274, 124), (290, 140), (282, 152), (258, 150), (244, 138), (250, 122)], 'eau')
    S.l([(258, 118), (262, 136), (272, 146)], 'ciel')
    # enclos à zébus
    S.r(400, 230, 560, 312, 'terre'); S.dither((400, 230, 560, 312), 'laterite', 3)
    for x in range(400, 561, 8): S.r(x, 222, x + 1, 236, 'bois'); S.r(x, 304, x + 1, 318, 'bois')
    for y in range(230, 312, 10): S.r(398, y, 400, y + 6, 'bois'); S.r(560, y, 562, y + 6, 'bois')
    S.put(zebu(False, 'creme', lying=True), 470, 296); S.put(zebu(True, 'peau3'), 520, 270); S.put(zebu(False, 'blanc'), 430, 262)
    # gens inquiets sur les digues
    worried = [(120, 140, 'up'), (140, 146, 'up'), (170, 138, 'left'), (320, 104, 'down'), (346, 110, 'down'), (220, 190, 'up'), (240, 196, 'up'), (450, 226, 'down'), (480, 222, 'down')]
    for x, y, d in worried: S.person(random_spec(rng, 'village', rng.choice(['adult', 'adult', 'elder', 'teen'])), x, y, d)
    S.person(dict(M['hero_m_abroad'], acc=[]), 270, 176, 'up')
    S.person(M['great_uncle'], 292, 172, 'left'); S.person(M['uncle_haja'], 300, 190, 'left')
    S.person(M['niece_kanto'], 254, 186, 'up')
    S.person(M['ombiasy'], 540, 60, 'left')
    out = S.render(); out = tint(out, 'blanc', .1)
    m = Image.new('RGBA', out.size); md = ImageDraw.Draw(m)
    for y in (40, 150, 250): md.rectangle((0, y, W, y + 10), fill=c('blanc')[:3] + (40,))
    out.alpha_composite(m)
    S.path('inspect', 'walk', [[120, 140], [200, 150], [270, 176], [330, 120], [420, 150]], 'On longe les digues pour constater les dégâts')
    S.zone('damage', 'look', 300, 120, 200, 70, 'Rizière couchée, épis noircis')
    S.zone('pen', 'look', 400, 230, 160, 82, 'Enclos : un zébu couché, les autres tête basse')
    S.stop('dike', 260, 120, 'La digue rompue')
    S.stop('sick', 470, 280, 'Le zébu malade')
    S.path('ombiasy', 'walk', [[540, 60], [460, 100], [330, 150]], 'L’ombiasy arrive par le haut du chemin')
    return out, S, dict(n='8', title='Le lendemain', hero='m', counts=f'{S.people} personnes',
        conteur="Le lendemain, les rizières étaient couchées et un zébu ne se relevait plus. Quelqu’un avait brisé un fady. Le jeu commence.",
        beats=['Rizières abîmées, digue rompue.', 'Bêtes malades dans l’enclos.', 'Regards inquiets sur les digues.', 'L’ombiasy arrive : le jeu commence.'])
