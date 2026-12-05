"""FADY lot 8b — pilleurs de tombeaux (pièces modulaires), mini-boss lalomena, boss songomby."""
import sys, math, random
sys.path.insert(0, '/home/claude/fady/lot8'); sys.path.insert(0, '/home/claude/fady/lot1'); sys.path.insert(0, '/home/claude/fady/lot3')
from PIL import Image, ImageDraw
import hero_combat as hc, render, anim as a3
from hero_combat import CPose, arm_to
from enemies import S, outline, with_shadow, recolor, C, sh, li

# ═════════ PILLEURS (visage couvert d'un tissu) ═════════
RAIDERS = {
    'raider_staff': dict(age='adult', build='broad', skin='peau2', hair='scarf', scarf_col='tole', top=('shirt', 'bois', 'paille'), bottom=('pants', 'tole', 'creme'),
                         shoes=('sandals', 'blanc'), acc=[]),
    'raider_sling': dict(age='adult', build='slim', skin='peau3', hair='coily', top=('tshirt', 'eucalyptus', 'creme'), bottom=('shorts', 'bois', 'creme'),
                         shoes=('barefoot', 'blanc'), acc=[]),
}
MASK = 'cendre'; MASK2 = 'tole'


def mask_face(g, cp, d, spec):
    """Tissu sur le bas du visage : on recolore la peau sous les yeux (et un nœud derrière la tête)."""
    if d == 'up':
        hd, td = cp.pose.head, cp.pose.torso; legs = cp.pose.legs[0]; drop = 4 if legs == 'sit_chair' else (8 if legs == 'sit_mat' else 0)
        y = 16 + 10 + hd[1] + td[1] + drop
        for x in range(26, 38):
            if g[y][x] not in (None, 'SHADOW', 'encre'): g[y][x] = MASK2
        return g
    skin = spec['skin']; hd, td = cp.pose.head, cp.pose.torso; legs = cp.pose.legs[0]
    drop = 4 if legs == 'sit_chair' else (8 if legs == 'sit_mat' else 0)
    y0 = 16 + 10 + hd[1] + td[1] + drop; y1 = 16 + 13 + hd[1] + td[1] + drop
    for y in range(y0, y1 + 1):
        for x in range(64):
            if g[y][x] == skin and 22 <= x <= 42: g[y][x] = MASK if y < y1 else MASK2
    return g


def sling_cord(g, info, phase, mode):
    """Fronde : deux cordelettes et une poche. mode : hang / whirl / release."""
    hand = info['hands'].get('R') or info['hands'].get('L')
    if not hand: return g
    hx_, hy_ = hand
    if mode == 'hang': end = (hx_ + 1, hy_ + 6)
    elif mode == 'whirl':
        a = phase * math.pi / 2; end = (round(hx_ + 6 * math.cos(a)), round(hy_ - 2 + 3 * math.sin(a)))
    else: end = (hx_ + 7, hy_ - 1)
    for x, y in a3.line_pts((hx_, hy_), end):
        if 0 <= x < 64 and 0 <= y < 64: g[y][x] = 'paille'
    ex, ey = end
    for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
        if 0 <= ex + dx < 64 and 0 <= ey + dy < 64: g[ey + dy][ex + dx] = 'bois'
    if mode != 'release':
        if 0 <= ex < 64 and 0 <= ey < 64: g[ey][ex] = 'cendre'
    return g


def raider_poses(kind, view):
    """Renvoie {anim: [(CPose, extra)]} ; extra = mode de fronde ou None."""
    staff = kind == 'raider_staff'
    I = hc.idle(view); R = hc.run(view); A3 = hc.attack_3(view); H = hc.hurt(view)
    out = {}
    if staff:
        out['idle'] = [(p, None) for p in I]
        out['move'] = [(p, None) for p in R]
        out['telegraph'] = [(A3[i], None) for i in (0, 1, 2, 2, 2)]
        out['attack'] = [(A3[i], None) for i in (3, 4, 5)]
        out['hurt'] = [(p, None) for p in H]
    else:
        def nostaff(p): return CPose(head=p.pose.head, torso=p.pose.torso, legs=p.pose.legs, arms=p.pose.arms, face=p.pose.face)
        out['idle'] = [(nostaff(p), 'hang') for p in I]
        out['move'] = [(nostaff(p), 'hang') for p in R]
        up = {'side': arm_to(1, -7), 'front': arm_to(1, -7), 'back': arm_to(1, -7)}[view]
        out['telegraph'] = [(CPose(legs=hc.stance(view), arms={'R': up}), 'whirl') for _ in range(5)]
        fwd = {'side': arm_to(6, 1), 'front': arm_to(1, 7), 'back': arm_to(1, -2)}[view]
        out['attack'] = [(CPose(legs=hc.stance(view), torso=(1, 0) if view == 'side' else (0, 1), arms={'R': fwd}), 'release'),
                         (CPose(legs=hc.stance(view), torso=(1, 0) if view == 'side' else (0, 1), arms={'R': fwd}), None),
                         (CPose(legs=hc.stance(view), arms={'R': arm_to(2, 5)}), 'hang')]
        out['hurt'] = [(nostaff(p), None) for p in H]
    # se rendre : tomber à genoux, mains levées ; le bâton (s'il y en a un) tombe au sol
    up2 = {'R': arm_to(2, -7), 'L': arm_to(-2, -7)} if view != 'side' else {'R': arm_to(3, -7)}
    gs = (7, -1) if view == 'side' else (1, -1)
    sur = [CPose(torso=(0, 1), head=(0, 1), arms={'R': arm_to(-2, 6)}, staff=('R', 78, .72, True) if staff else None),
           CPose(torso=(0, 3), arms={'R': arm_to(-1, 7)}, ground_staff=gs if staff else None),
           CPose(legs=('sit_chair',), arms=up2, ground_staff=gs if staff else None),
           CPose(legs=('sit_chair',), arms=up2, head=(0, 1), ground_staff=gs if staff else None),
           CPose(legs=('sit_chair',), arms=up2, ground_staff=gs if staff else None),
           CPose(legs=('sit_chair',), arms=up2, head=(0, 1), ground_staff=gs if staff else None)]
    out['surrender'] = [(p, None) for p in sur]
    lap = {'L': a3.arm_lap(), 'R': a3.arm_lap()}
    out['bound'] = [(CPose(legs=('sit_mat',), arms=lap, head=(0, h)), 'rope') for h in (1, 2)]
    flee = hc.run(view)
    out['flee'] = [(CPose(legs=p.pose.legs, torso=p.pose.torso, arms=p.pose.arms), None) for p in flee]
    return out


def rope(g, cp):
    legs = cp.pose.legs[0]; drop = 8 if legs == 'sit_mat' else 0
    y = 16 + 18 + drop + cp.pose.torso[1]
    for x in range(22, 42):
        for yy in (y, y + 2):
            if g[yy][x] not in (None, 'SHADOW'): g[yy][x] = 'paille' if (x + yy) % 3 else 'bois'
    return g


RAIDER_ANIMS = [('idle', 6, True), ('move', 14, True), ('telegraph', 10, False), ('attack', 12, False), ('hurt', 12, False), ('surrender', 8, False), ('bound', 2, True), ('flee', 14, True)]
RAIDER_BIG = {'telegraph', 'attack'}


def raider_frames(kind, d):
    spec = RAIDERS[kind]; view = hc.VIEW[d]; P = raider_poses(kind, view); out = {}
    for name, fps, loop in RAIDER_ANIMS:
        frs = []
        for i, (cp, extra) in enumerate(P[name]):
            g, info = hc.render(spec, 'right' if d == 'left' else d, cp)
            g = mask_face(g, cp, 'right' if d == 'left' else d, spec)
            if extra in ('hang', 'whirl', 'release'): g = sling_cord(g, info, i, extra)
            if extra == 'rope': g = rope(g, cp)
            if d == 'left':
                g = [row[::-1] for row in g]
                info = dict(staff=sorted((63 - x, y) for x, y in info['staff']), tip=info['tip'], hands=info['hands'])
            frs.append((g, info))
        out[name] = frs
    return out


def stone(f):
    s = S(8, 8); s.e(2, 2, 5, 5, 'encre'); s.e(3, 3, 4, 4, 'cendre'); s.px(3, 3, 'gris') if f % 2 else s.px(4, 4, 'gris'); return s.im


# ═════════ LALOMENA — mini-boss d'Atsinanana : le bœuf des eaux aux cornes rouges (64 × 64, ancre 32,58) ═════════
def lalomena(d, anim, f, phase=1):
    s = S(64, 64); col = 'profond'; dk = 'encre' if False else sh('profond'); lt = 'foret'; horn = 'fady'; spot = 'eau'
    run = anim in ('move', 'flee') or (anim == 'attack' and f < 4); tele = anim == 'telegraph'
    lower = 4 if (tele and f >= 2) or anim == 'attack' else 0
    wet = anim in ('attack2', 'telegraph2')
    if d == 'right':
        legs = [(14, 0), (19, 0), (37, 0), (42, 0)]
        if run:
            o = [3, -3, -3, 3] if f % 2 else [-3, 3, 3, -3]
            legs = [(x + q, 0) for (x, _), q in zip(legs, o)]
        for i, (x, _) in enumerate(legs):
            stamp = 2 if tele and i == 2 and f % 2 else 0
            s.r(x, 38 - stamp, x + 3, 54 - stamp, dk if i % 2 else col); s.r(x, 52 - stamp, x + 3, 54 - stamp, 'encre')
        s.e(9, 22, 49, 44, col); s.e(11, 36, 47, 44, dk); s.r(14, 24, 44, 25, lt)
        for x, y in ((18, 30), (26, 27), (34, 32), (40, 28), (22, 36)): s.e(x, y, x + 3, y + 2, spot)       # reflets d'eau sur le pelage
        hx_, hy_ = 44, 20 + lower
        s.e(hx_, hy_, hx_ + 14, hy_ + 13, lt); s.r(hx_ + 10, hy_ + 6, hx_ + 15, hy_ + 13, spot); s.px(hx_ + 13, hy_ + 9, 'encre')
        eye = 'fady' if tele and f >= 3 else 'jaune'
        s.px(hx_ + 8, hy_ + 4, eye); s.px(hx_ + 9, hy_ + 4, eye)
        g = 1 if (tele and f >= 3) or phase == 2 else 0
        s.l([(hx_ + 3, hy_ + 2), (hx_ - 3, hy_ - 5), (hx_ - 1, hy_ - 10)], horn, 3)
        s.l([(hx_ + 9, hy_ + 1), (hx_ + 13, hy_ - 7), (hx_ + 11, hy_ - 12)], horn, 3)
        if g: s.px(hx_ - 1, hy_ - 11, 'jaune'); s.px(hx_ + 11, hy_ - 13, 'jaune')
        s.l([(9, 26), (5, 34 + f % 2), (6, 42)], col, 2)
        for i in range(3): s.px(12 + i * 12, 45 + (f + i) % 2, 'ciel')                                   # gouttes qui tombent
    elif d == 'down':
        a = (f % 2) if run else 0
        for x, o in ((20, a), (40, 1 - a if run else 0)): s.r(x, 40, x + 4, 55 - o, dk); s.r(x, 53 - o, x + 4, 55 - o, 'encre')
        s.e(12, 18, 52, 46, col); s.e(16, 38, 48, 46, dk)
        hy_ = 16 + lower
        s.e(21, hy_ - 1, 43, hy_ + 25, 'encre'); s.e(22, hy_, 42, hy_ + 24, lt); s.e(25, hy_ + 15, 39, hy_ + 24, spot); s.px(28, hy_ + 9, 'jaune'); s.px(36, hy_ + 9, 'jaune'); s.px(29, hy_ + 9, 'jaune'); s.px(35, hy_ + 9, 'jaune')
        if tele and f >= 3: s.px(28, hy_ + 9, 'fady'); s.px(36, hy_ + 9, 'fady')
        s.px(29, hy_ + 21, 'encre'); s.px(35, hy_ + 21, 'encre')
        s.l([(23, hy_ + 4), (14, hy_), (10, hy_ - 7), (13, hy_ - 12)], horn, 3); s.l([(41, hy_ + 4), (50, hy_), (54, hy_ - 7), (51, hy_ - 12)], horn, 3)
        for x, y in ((16, 26), (46, 28), (20, 34)): s.e(x, y, x + 3, y + 2, spot)
    else:
        a = (f % 2) if run else 0
        for x, o in ((20, a), (40, 1 - a if run else 0)): s.r(x, 40, x + 4, 55 - o, dk)
        s.e(12, 16, 52, 48, col); s.e(20, 12, 44, 26, col); s.e(22, 14, 42, 18, lt)
        s.l([(22, 16), (14, 8), (16, 3)], horn, 3); s.l([(42, 16), (50, 8), (48, 3)], horn, 3)
        s.l([(32, 44), (32 + (2 if f % 2 else -2), 52)], dk, 2)
    im = outline(s.im)
    if anim == 'hurt' and f == 0: im = recolor(im, {col: 'eau', dk: 'foret'})
    if anim == 'flee' and f >= 3:                 # il replonge dans la rivière
        im = im.copy(); dd = ImageDraw.Draw(im); cut = 58 - (f - 3) * 12
        dd.rectangle((0, cut, 63, 63), fill=(0, 0, 0, 0))
        for x in range(6, 58, 3): dd.point((x, cut), fill=C('ciel'))
    if phase == 2: im = recolor(im, {col: 'nuit', dk: 'encre', lt: 'jean', spot: 'jacaranda'})
    return with_shadow(im, 32, 57, 20, 3)


LALOMENA = dict(size=(64, 64), anchor=(32, 58), dirs=['down', 'left', 'right', 'up'], fn=lalomena, kind='creature',
                anims=[('idle', 4, 4, True), ('move', 4, 6, True), ('telegraph', 6, 10, False), ('attack', 6, 12, False),
                       ('hurt', 3, 12, False), ('flee', 6, 8, False)],
                active={'attack': [1, 2, 3]}, reach=8,
                attacks=[('attack', 'Charge cornes basses, en ligne droite', 'telegraph : il baisse la tête, ses cornes rougissent, il frappe l’eau du sabot (0,6 s)'),
                         ('wave', 'Vague : il frappe la rivière, une vague part devant lui (projectile wave)', 'même préparation, puis un saut sur place')])


def wave(f):
    s = S(32, 16)
    h = [3, 6, 8, 6][f % 4]
    for x in range(2, 30):
        top = 13 - round(h * math.sin(math.pi * (x - 2) / 28))
        s.l([(x, top), (x, 14)], 'eau')
        s.px(x, top, 'ciel' if x % 3 else 'blanc')
    for x in range(4, 28, 5): s.px(x, 15, 'ciel')
    return outline(s.im)


# ═════════ SONGOMBY — boss de la province de Toamasina (96 × 96, ancre 48,88) ═════════
def songomby(d, anim, f, phase=1):
    """Bête des contes : corps de bœuf, tête de cheval sans cornes, grandes oreilles qui pendent sur les yeux, pelage tacheté."""
    s = S(96, 96); col = 'taxi'; dk = 'paille'; spot = 'bois'; mane = 'bois'
    if phase == 2: col, dk, spot, mane = 'cendre', 'tole', 'encre', 'encre'
    run = anim in ('move', 'flee', 'charge'); rear = anim in ('tele_stomp', 'stomp')
    gallop = [0, -2, -3, -1, 0, -1][f % 6] if run else 0
    if d == 'right':
        tilt = 0
        if anim == 'tele_stomp': tilt = min(12, f * 3)
        if anim == 'stomp': tilt = [12, 6, 0, 0][f % 4]
        legs = [(22, 0), (28, 0), (58, 0), (64, 0)]
        if run:
            o = [4, -4, -4, 4] if f % 2 else [-4, 4, 4, -4]
            legs = [(x + q, 0) for (x, _), q in zip(legs, o)]
        for i, (x, _) in enumerate(legs):
            lift = tilt if i >= 2 else 0
            paw = 3 if anim == 'tele_charge' and i == 3 and f % 2 else 0
            s.r(x + paw, 56 - lift + gallop, x + 6 + paw, 82 - lift - paw, dk if i % 2 else col); s.r(x + paw, 79 - lift - paw, x + 6 + paw, 82 - lift - paw, 'encre')
        by = 36 + gallop
        s.p([(18, by + 8), (40, by - tilt // 2), (70, by - tilt), (74, by + 18 - tilt), (60, by + 26 - tilt // 2), (20, by + 24)], col)
        s.p([(20, by + 18), (60, by + 20 - tilt // 2), (60, by + 26 - tilt // 2), (20, by + 24)], dk)
        for x, y in ((28, by + 6), (40, by + 12), (50, by + 2), (34, by + 16), (58, by + 10 - tilt // 2)): s.e(x, y, x + 5, y + 3, spot)      # taches
        # cou et tête de cheval, sans cornes
        hx_, hy_ = 72, by - 22 - tilt + (8 if anim in ('charge', 'tele_charge') else 0) + (4 if anim == 'tele_lay' and f >= 2 else 0)
        s.p([(64, by + 4 - tilt), (hx_ + 2, hy_ + 6), (hx_ + 10, hy_ + 8), (74, by + 14 - tilt)], col)
        s.p([(hx_ - 2, hy_ + 2), (hx_ + 8, hy_ - 4), (hx_ + 24, hy_ + 10), (hx_ + 24, hy_ + 21), (hx_ + 13, hy_ + 23), (hx_, hy_ + 14)], col)
        s.r(hx_ + 17, hy_ + 13, hx_ + 23, hy_ + 21, dk)
        flare = anim == 'tele_lay' and f >= 2
        s.e(hx_ + 19, hy_ + 14, hx_ + 21 + (1 if flare else 0), hy_ + 16 + (1 if flare else 0), 'encre')
        s.l([(hx_ + 14, hy_ + 20), (hx_ + 22, hy_ + 20)], 'creme')                                     # dents
        # oreilles qui pendent sur les yeux
        flop = [0, 2, 3, 1][f % 4] if run else (1 if anim == 'idle' and f % 2 else 0)
        s.p([(hx_ + 3, hy_ - 1), (hx_ + 10, hy_ - 4), (hx_ + 19, hy_ + 7 + flop), (hx_ + 16, hy_ + 11 + flop), (hx_ + 7, hy_ + 4)], dk)
        eye = 'fady' if phase == 2 else 'jaune'
        if anim in ('tele_charge', 'tele_lay', 'tele_stomp') and f >= 3: eye = 'creme'
        s.px(hx_ + 11, hy_ + 9 + flop, eye)
        for i in range(6): s.l([(hx_ - 2 + i * 2, hy_ + 1 + i * 3), (hx_ - 8 + i * 2, hy_ + 6 + i * 3)], mane, 3)    # crinière
        s.l([(18, by + 10), (10, by + 22 + f % 2), (12, by + 34)], mane, 3)
    elif d == 'down':
        a = (f % 2) if run else 0
        for x, o in ((32, a), (58, 1 - a if run else 0)): s.r(x, 62, x + 6, 84 - o, dk); s.r(x, 82 - o, x + 6, 84 - o, 'encre')
        s.e(22, 30, 74, 72, col); s.e(28, 60, 68, 72, dk)
        for x, y in ((28, 40), (64, 46), (34, 56), (60, 36)): s.e(x, y, x + 5, y + 3, spot)
        low = 8 if anim in ('charge', 'tele_charge') else 0
        hy_ = 14 + low - (10 if rear and f < 3 else 0)
        s.p([(37, hy_ + 1), (59, hy_ + 1), (61, hy_ + 18), (57, hy_ + 43), (39, hy_ + 43), (35, hy_ + 18)], 'encre')
        s.p([(38, hy_ + 2), (58, hy_ + 2), (60, hy_ + 18), (56, hy_ + 42), (40, hy_ + 42), (36, hy_ + 18)], li(col) if li(col) != col else 'gris')       # long visage de cheval
        s.l([(48, hy_ + 4), (48, hy_ + 28)], dk)
        s.p([(39, hy_ + 30), (57, hy_ + 30), (56, hy_ + 42), (40, hy_ + 42)], dk)
        s.e(41, hy_ + 33, 45, hy_ + 37, 'encre'); s.e(51, hy_ + 33, 55, hy_ + 37, 'encre'); s.l([(42, hy_ + 40), (54, hy_ + 40)], 'creme')
        flop = [0, 2, 3, 1][f % 4] if run else 0
        s.p([(38, hy_ + 3), (24, hy_ + 12 + flop), (28, hy_ + 24 + flop), (44, hy_ + 16)], dk); s.p([(58, hy_ + 3), (72, hy_ + 12 + flop), (68, hy_ + 24 + flop), (52, hy_ + 16)], dk)
        eye = 'fady' if phase == 2 else 'jaune'
        s.px(42, hy_ + 18 + flop, eye); s.px(54, hy_ + 18 + flop, eye)
        for i in range(5): s.l([(42 + i * 3, hy_ - 3), (41 + i * 3, hy_ + 8)], mane, 3)
    else:
        a = (f % 2) if run else 0
        for x, o in ((32, a), (58, 1 - a if run else 0)): s.r(x, 62, x + 6, 84 - o, dk)
        s.e(22, 28, 74, 74, col); s.e(36, 14, 60, 36, col); s.e(30, 18, 40, 30, dk); s.e(56, 18, 66, 30, dk)
        for i in range(4): s.l([(46, 20 + i * 8), (50, 22 + i * 8)], mane, 3)
        s.l([(48, 70), (48 + (3 if f % 2 else -3), 84)], mane, 3)
        for x, y in ((30, 50), (62, 44), (44, 60)): s.e(x, y, x + 5, y + 3, spot)
    if d == 'right':
        sh_im = Image.new('RGBA', s.im.size); sh_im.alpha_composite(s.im, (-7, 0)); s.im = sh_im
    im = outline(s.im)
    if anim == 'hurt' and f == 0: im = recolor(im, {col: 'creme', dk: 'taxi'})
    if anim == 'calm':                                 # apaisé : il se couche, tête basse
        im2 = Image.new('RGBA', im.size); im2.alpha_composite(im.crop((0, 0, 96, 70 + f)), (0, 26 - f)); im = im2
    if anim == 'flee' and f >= 3:
        im = Image.blend(Image.new('RGBA', im.size), im, 1) if False else im
    return with_shadow(im, 48, 86, 30, 4)


SONGOMBY = dict(size=(96, 96), anchor=(48, 88), dirs=['down', 'left', 'right', 'up'], fn=songomby, kind='creature',
                anims=[('idle', 4, 4, True), ('move', 6, 10, True), ('tele_charge', 8, 12, False), ('charge', 6, 14, True),
                       ('tele_lay', 6, 10, False), ('lay', 4, 10, False), ('tele_stomp', 6, 8, False), ('stomp', 4, 10, False),
                       ('hurt', 3, 12, False), ('calm', 4, 4, False), ('flee', 6, 14, True)],
                active={'charge': [0, 1, 2, 3, 4, 5], 'lay': [1, 2], 'stomp': [1, 2]}, reach=10)


def lay_cloud(f):
    """« Lay » : les poils qui grattent, soufflés des naseaux (32 × 32, 6 images)."""
    s = S(32, 32); rng = random.Random(4)
    pts = [(rng.random() * 6.28, rng.random()) for _ in range(40)]
    for a, r in pts:
        rr = r * (4 + f * 3); x = 16 + rr * math.cos(a); y = 16 + rr * .7 * math.sin(a)
        if f >= 4 and r > .8: continue
        s.px(x, y, 'paille' if r < .5 else ('taxi' if r < .8 else 'bois'))
        if r < .3: s.px(x + 1, y, 'paille')
    return s.im


def stomp_ring(f):
    s = S(64, 32)
    rx = [6, 14, 22, 28, 30][f]; ry = rx * .45
    for i in range(0, 360, 5 if f < 3 else 10):
        a = math.radians(i); s.px(32 + rx * math.cos(a), 18 + ry * math.sin(a), 'creme' if f < 2 else 'taxi')
        if f < 3: s.px(32 + (rx - 2) * math.cos(a), 18 + (ry - 1) * math.sin(a), 'paille')
    if f < 2:
        for x in range(26, 39, 3): s.px(x, 18 - f * 2, 'bois')
    return s.im
