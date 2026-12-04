"""FADY lot 4 — véhicules génériques (aucune marque), 4 directions, roues animées, rebond, fumée."""
import sys, math
sys.path.insert(0, '/home/claude/fady/lot2'); sys.path.insert(0, '/home/claude/fady/lot1'); sys.path.insert(0, '/home/claude/fady/lot3'); sys.path.insert(0, '/home/claude/fady/lot4')
from PIL import Image, ImageDraw
from kit import c, sh, li, outline, pad
import anim4, render
import animals as AN

PASS = dict(age='adult', build='regular', skin='peau2', hair='coily', top=('tshirt', 'eau'), bottom=('pants', 'tole'), shoes=('sandals',))
PASS2 = dict(age='adult', build='slim', skin='peau3', hair='scarf', scarf_col='magenta', top=('blouse', 'jaune'), bottom=('wrap', 'foret', 'ocre'), shoes=('sandals',))


class C_:
    def __init__(s, w, h): s.im = Image.new('RGBA', (w, h)); s.d = ImageDraw.Draw(s.im)
    def r(s, x0, y0, x1, y1, k): s.d.rectangle((x0, y0, x1, y1), fill=c(k))
    def e(s, x0, y0, x1, y1, k): s.d.ellipse((x0, y0, x1, y1), fill=c(k))
    def p(s, pts, k): s.d.polygon(pts, fill=c(k))
    def l(s, pts, k, w=1): s.d.line(pts, fill=c(k), width=w)
    def px(s, x, y, k): s.d.point((x, y), fill=c(k))


def wheel(cv, cx, cy, r, f):
    cv.e(cx - r, cy - r, cx + r, cy + r, 'encre'); cv.e(cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2, 'tole') if r >= 4 else None
    a = f * math.pi / 2
    cv.px(round(cx + (r - 1) * math.cos(a)), round(cy + (r - 1) * math.sin(a)), 'gris')
    cv.px(cx, cy, 'cendre')


def smoke(img, x, y, f, flip_dir=-1):
    d = ImageDraw.Draw(img)
    if f == 3: return
    for i in range(f + 1):
        r = 1 + i; xx = x + flip_dir * (2 + i * 4); yy = y - i * 2
        d.ellipse((xx - r, yy - r, xx + r, yy + r), fill=c('gris' if i < 2 else 'cendre')[:3] + (200 - i * 50,))


def person(spec, d, pose):
    fin, _ = anim4.compose_layers(spec, d, pose)
    return render.grid_to_img(anim4.stack(fin))


SIT = anim4.Pose(legs=('sit_chair',), arms={'L': anim4.arm_forward(4, 3), 'R': anim4.arm_forward(4, 3)})
SIT_LAP = anim4.Pose(legs=('sit_chair',), arms={'L': anim4.arm_lap(), 'R': anim4.arm_lap()})


def no_shadow(img):
    import numpy as np
    a = np.array(img); m = (a[..., 3] > 0) & (a[..., 3] < 255); a[m] = 0
    return Image.fromarray(a, 'RGBA')


# ───────── profils (vers la droite) ─────────
def side_car(cv, L, H, body, f, bounce):
    b = -bounce
    wheel(cv, 9, H - 5, 4, f); wheel(cv, L - 10, H - 5, 4, f)
    cv.r(2, 12 + b, L - 2, H - 6 + b, sh(body)); cv.r(2, 12 + b, L - 2, 14 + b, body)
    cv.r(10, 4 + b, L - 13, 12 + b, body); cv.r(10, 4 + b, L - 13, 5 + b, li(body))
    cv.r(12, 7 + b, L - 15, 11 + b, 'tole'); cv.r(13, 7 + b, 15, 8 + b, 'ciel'); cv.l([(L // 2 - 1, 7 + b), (L // 2 - 1, 11 + b)], body)
    cv.r(L - 4, 14 + b, L - 2, 16 + b, 'jaune'); cv.r(2, 14 + b, 3, 16 + b, 'fady')
    cv.l([(5, 17 + b), (L - 6, 17 + b)], sh(sh(body)))
    return (1, H - 9)  # pot d'échappement


def side_minibus(cv, L, H, body, f, bounce, load=True, stripe='eau'):
    b = -bounce
    wheel(cv, 11, H - 5, 4, f); wheel(cv, L - 13, H - 5, 4, f)
    cv.r(2, 12 + b, L - 2, H - 7 + b, sh(body)); cv.r(2, 12 + b, L - 2, 13 + b, body)
    cv.r(4, 15 + b, L - 9, 21 + b, 'tole')
    for x in range(10, L - 9, 9): cv.l([(x, 15 + b), (x, 21 + b)], sh(body))
    for x in range(7, L - 12, 9): cv.e(x, 16 + b, x + 3, 19 + b, 'peau2')
    cv.r(L - 8, 14 + b, L - 2, 21 + b, 'ciel'); cv.r(2, 23 + b, L - 2, 24 + b, stripe); cv.r(L - 3, 25 + b, L - 2, 27 + b, 'jaune')
    cv.r(4, 8 + b, L - 9, 12 + b, body); cv.r(4, 8 + b, L - 9, 8 + b, li(body))
    if load:
        cv.l([(4, 7 + b), (L - 9, 7 + b)], 'bois')
        x = 5
        for k, w, h in (('fady', 6, 4), ('paille', 8, 5), ('eau', 5, 3), ('creme', 10, 3), ('jaune', 4, 4), ('magenta', 7, 5), ('tole', 6, 4), ('taxi', 7, 4)):
            if x + w > L - 10: break
            cv.r(x, 7 - h + b, x + w - 1, 6 + b, k); cv.px(x, 7 - h + b, li(k)); x += w
        cv.l([(8, 1 + b), (12, 1 + b)], 'tole'); cv.e(6, 0 + b, 9, 3 + b, 'encre'); cv.e(12, 0 + b, 15, 3 + b, 'encre')
    return (1, H - 10)


def side_pickup(cv, L, H, body, f, bounce, tarp='eau'):
    b = -bounce
    wheel(cv, 12, H - 5, 4, f); wheel(cv, L - 12, H - 5, 4, f)
    cv.r(2, 18 + b, L - 2, H - 7 + b, sh(body))
    cv.r(L - 20, 10 + b, L - 2, H - 7 + b, body); cv.r(L - 20, 10 + b, L - 2, 11 + b, li(body)); cv.r(L - 11, 12 + b, L - 4, 17 + b, 'ciel')
    cv.p([(2, 18 + b), (2, 8 + b), (8, 3 + b), (L - 26, 3 + b), (L - 21, 8 + b), (L - 21, 18 + b)], tarp)
    for x in range(8, L - 22, 8): cv.l([(x, 4 + b), (x, 18 + b)], sh(tarp))
    cv.l([(2, 9 + b), (L - 21, 9 + b)], li(tarp)); cv.r(L - 3, 19 + b, L - 2, 21 + b, 'jaune')
    return (1, H - 10)


def side_bus(cv, L, H, body, f, bounce):
    b = -bounce
    for x in (12, L - 15): wheel(cv, x, H - 5, 4, f)
    cv.r(2, 6 + b, L - 2, H - 7 + b, sh(body)); cv.r(2, 6 + b, L - 2, 9 + b, body)
    cv.r(4, 11 + b, L - 7, 20 + b, 'tole')
    for x in range(10, L - 7, 8):
        cv.l([(x, 11 + b), (x, 20 + b)], sh(body)); cv.e(x - 6, 12 + b, x - 3, 15 + b, ('peau2', 'peau3', 'peau1')[x % 3]); cv.r(x - 6, 15 + b, x - 3, 17 + b, ('fady', 'jaune', 'eau', 'blanc')[x % 4])
    cv.r(L - 6, 10 + b, L - 2, 20 + b, 'ciel'); cv.r(2, 22 + b, L - 2, 23 + b, 'blanc'); cv.r(L - 3, 24 + b, L - 2, 26 + b, 'jaune')
    cv.r(36, 12 + b, 42, H - 8 + b, 'nuit')
    return (1, H - 10)


def side_truck(cv, L, H, body, f, bounce, cargo='foret'):
    b = -bounce
    for x in (10, 30, L - 13): wheel(cv, x, H - 5, 4, f)
    cv.r(2, 6 + b, L - 21, H - 8 + b, cargo); cv.r(2, 6 + b, L - 21, 8 + b, li(cargo))
    for x in range(8, L - 21, 8): cv.l([(x, 9 + b), (x, H - 9 + b)], sh(cargo))
    cv.r(L - 20, 12 + b, L - 2, H - 8 + b, body); cv.r(L - 20, 12 + b, L - 2, 13 + b, li(body)); cv.r(L - 10, 14 + b, L - 4, 20 + b, 'ciel')
    cv.r(L - 3, 22 + b, L - 2, 24 + b, 'jaune')
    return (L - 22, 4 + b)


def side_twowheel(cv, L, H, f, kind, body):
    r = 3 if kind != 'scooter' else 3
    wheel(cv, 4, H - 4, r, f); wheel(cv, L - 5, H - 4, r, f)
    if kind == 'bike':
        cv.l([(4, H - 4), (9, H - 9), (L - 5, H - 4)], body, 2); cv.l([(9, H - 9), (L - 6, H - 10)], body); cv.l([(L - 6, H - 10), (L - 5, H - 4)], body)
        cv.r(7, H - 11, 10, H - 10, 'encre'); cv.r(L - 7, H - 13, L - 5, H - 12, 'tole')
        return None
    if kind == 'moto':
        cv.r(5, H - 9, L - 6, H - 5, body); cv.r(8, H - 11, 14, H - 9, 'encre'); cv.r(L - 7, H - 13, L - 5, H - 9, 'tole'); cv.r(L - 4, H - 10, L - 3, H - 9, 'jaune')
        cv.r(1, H - 6, 4, H - 5, 'cendre')
    else:
        cv.r(4, H - 8, L - 5, H - 5, body); cv.p([(L - 8, H - 8), (L - 6, H - 13), (L - 4, H - 13), (L - 5, H - 6)], body); cv.r(6, H - 10, 12, H - 8, 'encre')
        cv.r(L - 4, H - 12, L - 3, H - 11, 'jaune')
    return (1, H - 6)


def plane_side(cv, L, H, f, bounce):
    b = -bounce
    for x in (40, 44, 120): wheel(cv, x, H - 4, 3, f)
    cv.l([(42, H - 8), (42, H - 14)], 'cendre', 2); cv.l([(120, H - 8), (120, H - 14)], 'cendre', 2)
    cv.p([(6, 8 + b), (22, 8 + b), (34, 26 + b), (12, 26 + b)], 'blanc'); cv.l([(6, 8 + b), (12, 26 + b)], 'eau', 2)
    cv.e(14, 22 + b, L - 4, 44 + b, 'blanc'); cv.r(24, 22 + b, L - 20, 44 + b, 'blanc')
    cv.r(14, 38 + b, L - 10, 44 + b, 'gris'); cv.r(22, 34 + b, L - 14, 35 + b, 'eau')
    for x in range(30, L - 30, 6): cv.r(x, 27 + b, x + 2, 30 + b, 'tole')
    cv.p([(L - 18, 26 + b), (L - 8, 28 + b), (L - 6, 32 + b), (L - 18, 32 + b)], 'tole')
    cv.p([(60, 38 + b), (120, 38 + b), (100, 46 + b), (70, 46 + b)], 'gris')
    cv.e(78, 44 + b, 100, 52 + b, 'cendre'); cv.e(80, 45 + b, 86, 51 + b, 'encre')
    cv.px(46, 20 + b, 'fady' if f % 2 == 0 else 'gris'); cv.r(46, 21 + b, 47, 22 + b, 'cendre')
    return None


# ───────── vues de face / de dos ─────────
def front_box(cv, W, H, body, f, bounce, back=False, roof_load=False, tall=False, tarp=None, windows_people=False):
    b = -bounce; x0, x1 = 3, W - 4
    cv.r(x0, H - 9, x0 + 3, H - 2, 'encre'); cv.r(x1 - 3, H - 9, x1, H - 2, 'encre')
    if f % 2: cv.px(x0 + 1, H - 6, 'tole'); cv.px(x1 - 1, H - 6, 'tole')
    top = 4 if not tall else 2
    cv.r(x0, top + 8 + b, x1, H - 6 + b, sh(body)); cv.r(x0 + 2, top + b, x1 - 2, top + 9 + b, tarp or body); cv.r(x0 + 2, top + b, x1 - 2, top + 1 + b, li(tarp or body))
    if roof_load:
        for i, k in enumerate(('fady', 'paille', 'eau', 'creme', 'magenta')):
            cv.r(x0 + 3 + i * (W - 10) // 5, top - 4 + b, x0 + 2 + (i + 1) * (W - 10) // 5, top - 1 + b, k)
    wy = top + 10 + b
    if back:
        cv.r(x0 + 4, wy, x1 - 4, wy + 6, 'tole'); cv.r(x0 + 1, H - 12 + b, x0 + 3, H - 10 + b, 'fady'); cv.r(x1 - 3, H - 12 + b, x1 - 1, H - 10 + b, 'fady')
    else:
        cv.r(x0 + 3, wy, x1 - 3, wy + 7, 'ciel'); cv.l([(x0 + 4, wy + 1), (x0 + 7, wy + 1)], 'blanc')
        if windows_people:
            for x in range(x0 + 5, x1 - 4, 5): cv.e(x, wy + 3, x + 3, wy + 6, 'peau2')
        cv.r(x0 + 1, H - 12 + b, x0 + 4, H - 10 + b, 'jaune'); cv.r(x1 - 4, H - 12 + b, x1 - 1, H - 10 + b, 'jaune')
        cv.r(W // 2 - 4, H - 11 + b, W // 2 + 3, H - 9 + b, sh(sh(body)))
    cv.r(x0, H - 8 + b, x1, H - 7 + b, 'cendre')


VEH = {
    # nom: (case w, h, couleur, libellé)
    'taxi': (56, 34, 'taxi', 'Vieux taxi beige'),
    'taxi_be': (96, 46, 'ocre', 'Taxi-be (bus de ville bondé)'),
    'taxi_brousse': (76, 48, 'blanc', 'Taxi-brousse (minibus chargé)'),
    'covered_pickup': (72, 44, 'creme', 'Camionnette bâchée chargée'),
    'truck': (92, 46, 'fady', 'Camion de marchandises'),
    'moto': (36, 40, 'fady', 'Moto (avec conducteur)'),
    'scooter': (36, 40, 'eau', 'Scooter (avec conductrice)'),
    'bicycle': (36, 40, 'tole', 'Vélo (avec cycliste)'),
    'pousse_pousse': (72, 44, 'fady', 'Pousse-pousse'),
    'handcart': (64, 40, 'bois', 'Charrette à bras'),
    'zebu_cart': (112, 48, 'bois', 'Charrette à zébus'),
    'pirogue': (72, 36, 'bois', 'Pirogue'),
    'plane': (192, 72, 'blanc', 'Avion au sol (roulage)'),
}
FPS = {'pousse_pousse': 8, 'handcart': 8, 'zebu_cart': 6, 'pirogue': 4, 'plane': 6}


def vframe(name, d, f):
    W, H, body, _ = VEH[name]
    flip = d == 'left'; dd = 'right' if flip else d
    bounce = 1 if f in (1, 3) else 0
    img = Image.new('RGBA', (W, H))
    def place(im, x, y): img.alpha_composite(im, (x, y))
    if dd == 'right':
        if name in ('taxi', 'taxi_be', 'taxi_brousse', 'covered_pickup', 'truck'):
            L = {'taxi': 46, 'taxi_be': 82, 'taxi_brousse': 64, 'covered_pickup': 58, 'truck': 78}[name]
            Hh = {'taxi': 28, 'taxi_be': 38, 'taxi_brousse': 40, 'covered_pickup': 36, 'truck': 40}[name]
            cv = C_(L, Hh)
            ex = {'taxi': side_car, 'taxi_be': side_bus, 'taxi_brousse': side_minibus, 'covered_pickup': side_pickup, 'truck': side_truck}[name](cv, L, Hh, body, f, bounce)
            v = outline(pad(cv.im)); ox, oy = W - L - 4, H - Hh - 3
            place(v, ox, oy)
            if ex: smoke(img, ox + ex[0], oy + ex[1], f, -1 if name != 'truck' else 0)
        elif name in ('moto', 'scooter', 'bicycle'):
            cv = C_(24, 16); ex = side_twowheel(cv, 24, 16, f, {'moto': 'moto', 'scooter': 'scooter', 'bicycle': 'bike'}[name], body)
            rider = person(PASS if name != 'scooter' else PASS2, 'right', SIT)
            place(rider, 4, H - 33 - (3 if name == 'bicycle' else 4) - bounce)
            v = outline(pad(cv.im)); place(v, 6, H - 19)
            if ex: smoke(img, 6 + ex[0], H - 19 + ex[1], f, -1)
        elif name == 'pousse_pousse':
            cv = C_(40, 30)
            wheel(cv, 14, 23, 6, f); cv.r(6, 12, 24, 18, 'fady'); cv.r(6, 4, 22, 6, 'tole'); cv.l([(7, 6), (7, 12)], 'tole'); cv.l([(21, 6), (21, 12)], 'tole')
            cv.l([(22, 16), (39, 18)], 'bois', 2)
            pas = person(PASS2, 'right', SIT_LAP)
            place(pas, 6, H - 38); place(outline(pad(cv.im)), 4, H - 33)
            puller = person(PASS, 'right', anim4.anim.A_walk(True)[f % 6])
            place(puller, 38, H - 32)
        elif name == 'handcart':
            cv = C_(34, 20); wheel(cv, 16, 15, 4, f); cv.r(0, 8, 28, 12, 'bois'); cv.l([(28, 10), (33, 6)], 'bois', 2)
            for i, k in enumerate(('paille', 'creme', 'paille', 'taxi')): cv.r(2 + i * 6, 2, 7 + i * 6, 8, k)
            pusher = person(PASS, 'right', anim4._push(True)[f % 6])
            place(outline(pad(cv.im)), 18, H - 24); place(pusher, 2, H - 32)
        elif name == 'zebu_cart':
            cart = C_(40, 26); wheel(cart, 16, 19, 6, f); cart.r(0, 8, 30, 14, 'bois'); cart.r(0, 8, 30, 9, 'paille'); cart.l([(30, 12), (39, 10)], 'bois', 2)
            for i, k in enumerate(('taxi', 'paille', 'taxi')): cart.r(2 + i * 8, 3, 9 + i * 8, 8, k)
            drv = person(PASS, 'right', SIT_LAP)
            place(drv, 10, H - 42); place(outline(pad(cart.im)), 4, H - 30)
            z = AN.frame('zebu', 'right', f, 'pull', 'taxi'); place(z, 46, H - 41)
        elif name == 'pirogue':
            cv = C_(52, 12); cv.p([(0, 2), (51, 2), (46, 10), (6, 10)], 'bois'); cv.l([(1, 2), (50, 2)], li('bois')); cv.l([(6, 9), (46, 9)], 'peau1')
            pad_ = anim4.Pose(legs=('sit_mat',), arms={'R': anim4.arm_forward(4 + (f % 2) * 2, 6)})
            pd = person(PASS, 'right', pad_)
            place(pd, 22, H - 41)
            place(outline(pad(cv.im)), 10, H - 16)
            dr = ImageDraw.Draw(img); px = 38 + (f % 2) * 2
            dr.line([(px, H - 24), (px - 4 + f % 2 * 6, H - 6)], fill=c('bois'), width=1)
            for i, x in enumerate(range(4, W - 4, 8)): dr.line([(x + f % 2 * 2, H - 3), (x + 4 + f % 2 * 2, H - 3)], fill=c('ciel'))
        elif name == 'plane':
            cv = C_(170, 62); plane_side(cv, 170, 62, f, bounce); place(outline(pad(cv.im)), 10, H - 65)
    else:
        back = dd == 'up'
        if name in ('taxi', 'taxi_be', 'taxi_brousse', 'covered_pickup', 'truck'):
            Wf, Hf = {'taxi': (28, 28), 'taxi_be': (38, 40), 'taxi_brousse': (34, 38), 'covered_pickup': (32, 34), 'truck': (38, 40)}[name]
            cv = C_(Wf, Hf)
            front_box(cv, Wf, Hf, body if name != 'truck' else ('fady' if not back else 'foret'), f, bounce, back, roof_load=(name == 'taxi_brousse'),
                      tall=name in ('taxi_be', 'truck'), tarp=('eau' if name == 'covered_pickup' and back else None), windows_people=name == 'taxi_be')
            place(outline(pad(cv.im)), (W - Wf) // 2 - 1, H - Hf - 3)
            if back: smoke(img, (W - Wf) // 2 + 4, H - 8, f, -1)
        elif name in ('moto', 'scooter', 'bicycle'):
            cv = C_(10, 16); cv.r(3, 4, 6, 15, 'encre'); cv.r(2, 2, 7, 6, body); cv.r(0, 2, 9, 2, 'tole')
            if not back: cv.r(3, 7, 6, 8, 'jaune')
            else: cv.r(3, 7, 6, 8, 'fady')
            rider = person(PASS if name != 'scooter' else PASS2, dd, SIT)
            place(rider, (W - 32) // 2, H - 36 - bounce); place(outline(pad(cv.im)), (W - 12) // 2, H - 19)
        elif name == 'pousse_pousse':
            cart = C_(30, 26); cart.r(2, 4, 27, 6, 'tole'); cart.r(4, 12, 25, 19, 'fady'); cart.r(0, 14, 3, 25, 'encre'); cart.r(26, 14, 29, 25, 'encre')
            pas = person(PASS2, dd, SIT_LAP); pul = person(PASS, dd, anim4.anim.A_walk(False)[f % 6])
            if back:
                place(pul, (W - 32) // 2, H - 44); place(pas, (W - 32) // 2, H - 40); place(outline(pad(cart.im)), (W - 32) // 2, H - 30)
            else:
                place(outline(pad(cart.im)), (W - 32) // 2, H - 36); place(pas, (W - 32) // 2, H - 44); place(pul, (W - 32) // 2, H - 32)
        elif name == 'handcart':
            cart = C_(22, 22); cart.r(1, 6, 20, 16, 'bois'); cart.r(3, 2, 18, 8, 'paille'); cart.r(9, 16, 12, 21, 'encre')
            pus = person(PASS, dd, anim4._push(False)[f % 6])
            if back: place(outline(pad(cart.im)), (W - 24) // 2, H - 34); place(pus, (W - 32) // 2, H - 32)
            else: place(pus, (W - 32) // 2, H - 36); place(outline(pad(cart.im)), (W - 24) // 2, H - 26)
        elif name == 'zebu_cart':
            cart = C_(34, 24); cart.r(2, 6, 31, 16, 'bois'); cart.r(4, 2, 29, 8, 'paille'); cart.r(0, 12, 3, 23, 'encre'); cart.r(30, 12, 33, 23, 'encre')
            z = AN.frame('zebu', dd, f, 'pull', 'taxi'); drv = person(PASS, dd, SIT_LAP)
            if back: place(z, (W - 48) // 2, H - 48); place(drv, (W - 32) // 2, H - 44); place(outline(pad(cart.im)), (W - 36) // 2, H - 28)
            else: place(outline(pad(cart.im)), (W - 36) // 2, H - 44); place(drv, (W - 32) // 2, H - 50); place(z, (W - 48) // 2, H - 40)
        elif name == 'pirogue':
            cv = C_(12, 30); cv.e(0, 0, 11, 29, 'bois'); cv.e(3, 3, 8, 26, 'peau1')
            pd = person(PASS, dd, anim4.Pose(legs=('sit_mat',), arms={'L': anim4.arm_forward(3, 6 - f % 2 * 3), 'R': anim4.arm_forward(3, 6 - (1 - f % 2) * 3)}))
            dr = ImageDraw.Draw(img)
            for y in range(H - 30, H - 2, 6): dr.line([(W // 2 - 12 + f % 2, y), (W // 2 - 8 + f % 2, y)], fill=c('ciel')); dr.line([(W // 2 + 8 - f % 2, y + 3), (W // 2 + 12 - f % 2, y + 3)], fill=c('ciel'))
            place(outline(pad(cv.im)), (W - 14) // 2, H - 33); place(pd, (W - 32) // 2, H - 40)
        elif name == 'plane':
            cv = C_(150, 56)
            cv.p([(0, 30), (60, 24), (90, 24), (149, 30), (149, 33), (90, 30), (60, 30), (0, 33)], 'gris')
            cv.e(56, 8, 94, 46, 'blanc'); cv.r(56, 36, 94, 46, 'gris')
            if not back: cv.r(66, 18, 84, 24, 'tole'); cv.r(68, 19, 72, 21, 'ciel')
            else: cv.p([(72, 0), (78, 0), (78, 12), (72, 12)], 'blanc'); cv.r(73, 2, 77, 9, 'eau')
            for x in (30, 112): cv.e(x, 30, x + 10, 40, 'cendre'); cv.e(x + 2, 32, x + 8, 38, 'encre')
            for x in (66, 80): cv.r(x, 46, x + 3, 55, 'encre')
            cv.px(75, 6, 'fady' if f % 2 == 0 else 'gris')
            place(outline(pad(cv.im)), (W - 152) // 2, H - 60)
    return img.transpose(Image.FLIP_LEFT_RIGHT) if flip else img
