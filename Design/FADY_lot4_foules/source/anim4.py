"""FADY lot 4 — animation des pièces modulaires calque par calque + porter / travailler / enfants."""
import sys
sys.path.insert(0, '/home/claude/fady/lot1'); sys.path.insert(0, '/home/claude/fady/lot3')
import sprite
from sprite import N, LAYERS
import anim
from anim import (Pose as _Pose, blank, get, put, poly_pts, arm_down, arm_swing, arm_run, arm_wave, arm_to_ear, arm_gesture,
                  arm_face, arm_cross, arm_lap, arm_forward, HAND_ITEMS)


def Pose(**k):
    p = _Pose(**k); p.bend = k.get('bend', 0); return p


def transform(g0, G, dd, pose, skin_src=None, with_face=True):
    tt, tb, lt = G['tt'], G['tb'], G['lt']
    off = 1 if (G['age'] == 'elder' and dd == 'right') else 0
    side = dd == 'right'
    arms = {}; g = [row[:] for row in g0]
    if not side:
        x0, x1 = G['x0'], G['x1']
        arms['L'] = dict(S=(x0 - 2, tt + 1), cols=[(get(g0, x0 - 2, y), get(g0, x0 - 1, y)) for y in range(tt + 1, tb + 2)])
        arms['R'] = dict(S=(x1 + 1, tt + 1), cols=[(get(g0, x1 + 1, y), get(g0, x1 + 2, y)) for y in range(tt + 1, tb + 2)])
        for y in range(tt + 1, tb + 2):
            for x in (x0 - 2, x0 - 1, x1 + 1, x1 + 2): g[y][x] = None
    else:
        ax = 15 + off
        arms['R'] = dict(S=(ax, tt + 1), cols=[(get(g0, ax, y), get(g0, ax + 1, y)) for y in range(tt + 1, tb + 2)])
        for y in range(tt + 1, tb + 1):
            fill = get(g0, ax + 2, y) or get(g0, ax - 1, y)
            g[y][ax] = fill; g[y][ax + 1] = get(g0, ax + 2, y) or fill
        g[tb + 1][ax] = get(g0, 14 + off, tb + 1); g[tb + 1][ax + 1] = get(g0, ax + 2, tb + 1)
    out = blank(); hd, td = pose.head, pose.torso; legs = pose.legs
    sit = legs[0] in ('sit_chair', 'sit_mat', 'squat')
    drop = {'sit_chair': 4, 'sit_mat': 8, 'squat': 6}.get(legs[0], 0)
    if legs[0] in ('stand', 'lift', 'stride', 'kick'):
        order = sorted([(x, y) for y in range(lt, N) for x in range(N) if g[y][x]], key=lambda p: (0 if (side and p[0] <= 15) else 1))
        for x, y in order:
            v = g[y][x]; nx, ny = x, y
            if legs[0] == 'lift':
                which, n = legs[1], legs[2]
                if ((which == 'L' and x < 16) or (which == 'R' and x >= 16)) and y >= lt + 2: ny = y - n
            elif legs[0] in ('stride', 'kick'):
                k, lift = legs[1], legs[2]
                t = (y - lt) / max(1, (28 - lt))
                if x >= 16: nx = x + round(k * t); ny = y - (lift if k > 0 and y >= lt + 2 else 0)
                else: nx = x - (round(k * t) if legs[0] == 'stride' else 0); ny = y - (lift if k < 0 and y >= lt + 2 else 0)
            put(out, nx, ny, v)
    elif legs[0] == 'sit_chair':
        if not side:
            for y in range(lt, N):
                for x in range(N):
                    v = g[y][x]
                    if not v: continue
                    if y <= lt + 1: put(out, x, y + drop, v)
                    elif y >= lt + 2 + drop: put(out, x, y, v)
        else:
            pc = get(g, 17, lt + 2) or get(g, 16, lt + 2) or get(g, 16, lt + 1)
            if pc:
                for y in range(lt + drop - 1, lt + drop + 2):
                    for x in range(13, 22): put(out, x, y, pc)
                for y in range(lt + drop + 2, 27):
                    for x in range(19, 22): put(out, x, y, pc if y < 26 else (get(g, 17, 26) or pc))
            for i, x in enumerate(range(19, 22)): put(out, x, 27, get(g, 16 + i, 27))
            for i, x in enumerate(range(19, 23)): put(out, x, 28, get(g, 16 + i, 28))
    elif legs[0] in ('sit_mat', 'squat'):
        pc = get(g, 14, lt + 2) or get(g, 13, lt + 1); pc2 = get(g, 17, lt + 2) or pc
        foot = get(g, 14, 28) or get(g, 13, 28)
        y0 = lt + drop - 1
        if not side:
            span = (8, 24) if legs[0] == 'sit_mat' else (11, 21)
            if pc or pc2:
                for y in range(y0, min(N - 3, y0 + 3) + 1):
                    for x in range(*span): put(out, x, y, pc if x < 16 else pc2)
            put(out, 12, y0 + 1, foot); put(out, 13, y0 + 1, foot); put(out, 18, y0 + 2, foot); put(out, 19, y0 + 2, foot)
        else:
            if pc:
                for y in range(y0, y0 + 3):
                    for x in range(12, 23 if legs[0] == 'sit_mat' else 20): put(out, x, y, pc)
                for x in range(18, 21): put(out, x, y0 - 1, pc)
            put(out, 21, y0 + 2, foot); put(out, 22, y0 + 2, foot)
    bend = getattr(pose, 'bend', 0)   # se pencher en avant (profil) / baisser la tête (face)
    for y in range(N):
        if y >= lt: break
        for x in range(N):
            v = g[y][x]
            if not v: continue
            bx = (bend if side and y < tt + 3 else 0)
            by = (bend if not side and y < tt else 0)
            if y < tt: put(out, x + hd[0] + td[0] + bx, y + hd[1] + td[1] + drop + by, v)
            else: put(out, x + td[0] + bx, y + td[1] + drop, v)
    anchors = {}
    for key in (('L', 'R') if not side else ('R',)):
        a = arms.get(key)
        if not a: continue
        Sx, Sy = a['S'][0] + td[0] + (bend if side else 0), a['S'][1] + td[1] + drop
        fn = pose.arms.get(key); Lr = len(a['cols'])
        path = [(Sx, Sy), (Sx, Sy + Lr - 1)] if fn is None else fn(G, (Sx, Sy), Lr, key, side, hd, td, drop)
        pts = poly_pts(path); n = len(pts)
        for i, (px, py) in enumerate(pts):
            ci = min(Lr - 1, round(i * (Lr - 1) / max(1, n - 1)))
            c_out, c_in = a['cols'][ci]
            if i == n - 1: c_out, c_in = a['cols'][-1]
            nxt = pts[min(i + 1, n - 1)]; prv = pts[max(i - 1, 0)]
            horiz = abs(nxt[0] - prv[0]) > abs(nxt[1] - prv[1])
            put(out, px + (0 if horiz else 1), py + (1 if horiz else 0), c_in); put(out, px, py, c_out)
        anchors[key] = list(pts[-1])
    if with_face and pose.face and dd in ('down', 'right'):
        src = skin_src or g0
        e = G['eye'] + hd[1] + td[1] + drop + (bend if not side else 0)
        f = pose.face
        if dd == 'down':
            ex0, ex1 = G['hx0'] + 2 + hd[0] + td[0], G['hx1'] - 2 + hd[0] + td[0]
            skin = get(src, 16, G['eye'] + 1) or get(src, 15, G['eye'] + 2)
            my = min(G['hy1'] - 1, G['eye'] + 3) + hd[1] + td[1] + drop
            if f.get('eyes') in ('closed', 'happy'):
                for ex in (ex0, ex1):
                    put(out, ex, e, skin); put(out, ex, e + 1, skin)
                    if f['eyes'] == 'closed': put(out, ex, e + 1, 'encre'); put(out, ex + (-1 if ex == ex0 else 1), e + 1, 'encre')
                    else: put(out, ex - 1, e + 1, 'encre'); put(out, ex, e, 'encre'); put(out, ex + 1, e + 1, 'encre')
            if f.get('mouth') == 'open': put(out, 15 + hd[0] + td[0], my, 'encre'); put(out, 16 + hd[0] + td[0], my, 'encre')
            if f.get('mouth') == 'smile':
                for x, y in ((14, my - 1), (15, my), (16, my), (17, my - 1)): put(out, x + hd[0] + td[0], y, 'encre')
        else:
            ex = G['hx1'] - 2 + off + hd[0] + td[0] + bend
            skin = get(src, G['hx1'] - 3 + off, G['eye'] + 2)
            if f.get('eyes') in ('closed', 'happy'): put(out, ex, e, skin); put(out, ex, e + 1, 'encre')
            if f.get('mouth') in ('open', 'smile'):
                my = min(G['hy1'] - 1, G['eye'] + 3) + hd[1] + td[1] + drop
                put(out, G['hx1'] - 1 + off + hd[0] + td[0] + bend, my, 'encre')
    return out, anchors, sit


# ───────── objets dessinés par la pose (calque 'hand') ─────────
def draw_props(out, pose, anchors, side, G, dd):
    for p in pose.props:
        kind = p[0]
        if kind == 'phone' and p[1] in anchors:
            hx_, hy_ = anchors[p[1]]
            for dx in (0, 1):
                for dy in (-2, -1, 0): put(out, hx_ + dx + (0 if side else 1), hy_ + dy, 'nuit')
            put(out, hx_ + (0 if side else 1), hy_ - 2, 'ciel')
        elif kind == 'pestle':          # pilon tenu à deux mains
            hx_, hy_ = anchors.get('R', anchors.get('L', (18, 20)))
            x = hx_ if side else 16
            for y in range(hy_ - 8, hy_ + 7): put(out, x, y, 'bois')
            put(out, x, hy_ - 8, 'paille'); put(out, x, hy_ + 6, 'paille')
        elif kind == 'spoon':
            hx_, hy_ = anchors.get('R', (20, 20))
            for i in range(6): put(out, hx_ + i, hy_ + i, 'bois')
        elif kind == 'rope':
            hx_, hy_ = anchors.get('R', (20, 20))
            for y in range(hy_, 30): put(out, hx_ + (1 if side else 0), y, 'paille')
        elif kind == 'angady':          # bêche malgache : long manche, lame étroite
            hx_, hy_ = anchors.get('R', (20, 20)); dy = p[1]
            x = hx_ + (1 if side else 0)
            for y in range(hy_ - 6 + dy, hy_ + 6 + dy): put(out, x, y, 'bois')
            for y in range(hy_ + 6 + dy, hy_ + 9 + dy): put(out, x, y, 'tole'); put(out, x + 1, y, 'cendre')
        elif kind == 'stick':
            hx_, hy_ = anchors.get('R', (20, 20)); sw = p[1]
            for i in range(10): put(out, hx_ + round(sw * i / 10), hy_ - i, 'bois')
        elif kind == 'sack':            # sac de riz sur l'épaule
            hx_, hy_ = anchors.get('R', (20, 14))
            for y in range(hy_ - 5, hy_ + 1):
                for x in range(hx_ - 4, hx_ + 2): put(out, x, y, 'taxi' if (x + y) % 5 else 'paille')
            for x in range(hx_ - 4, hx_ + 2): put(out, x, hy_ - 5, 'creme')
        elif kind == 'box_up':          # caisse levée vers un toit
            pts = [anchors[k] for k in anchors]
            cx = sum(p_[0] for p_ in pts) // len(pts); cy = min(p_[1] for p_ in pts)
            for y in range(cy - 6, cy):
                for x in range(cx - 4, cx + 4): put(out, x, y, 'taxi')
            for x in range(cx - 4, cx + 4): put(out, x, cy - 6, 'creme')
            put(out, cx, cy - 4, 'ocre'); put(out, cx, cy - 3, 'ocre')
        elif kind == 'suitcase_roll':
            hx_, hy_ = anchors.get('R', (20, 20))
            if side:
                bx = hx_ - 9
                for y in range(23, 29):
                    for x in range(bx, bx + 6): put(out, x, y, 'fady')
                for i in range(hx_ - bx - 5):
                    put(out, bx + 5 + i, 23 - i * (23 - hy_) // max(1, hx_ - bx - 5), 'tole')
            else:
                for y in range(hy_ + 1, hy_ + 8):
                    for x in range(hx_, hx_ + 5): put(out, x, y, 'fady')
        elif kind == 'offer':           # vendeur qui tend un fruit
            if 'R' in anchors:
                hx_, hy_ = anchors['R']; put(out, hx_ + 1, hy_ - 1, 'ocre'); put(out, hx_ + 1, hy_, 'jaune')
        elif kind == 'ball':
            bx, by = p[1], p[2]
            for x, y in ((bx, by), (bx + 1, by), (bx, by + 1), (bx + 1, by + 1)): put(out, x, y, 'blanc')
            put(out, bx, by, 'encre') if False else None
            put(out, bx + 1, by + 1, 'cendre')


def compose_layers(spec, d, pose):
    """Pièces animées séparément ; renvoie {calque: grille avec contour}, ancres."""
    flip = d == 'left'; dd = 'right' if flip else d
    spec = dict(spec); spec['acc'] = [a for a in spec.get('acc', []) if a[0] not in HAND_ITEMS]
    res = sprite.build(spec, dd); G = res['_geo']
    body_src = res['body'].g
    outs = {}; anchors = {}; sit = False
    for k in LAYERS:
        if k != 'body' and not any(any(r) for r in res[k].g):
            outs[k] = blank(); continue
        o, a, sit_ = transform(res[k].g, G, dd, pose, skin_src=body_src, with_face=(k == 'body'))
        outs[k] = o
        if k == 'body': anchors = a; sit = sit_
    draw_props(outs['hand'], pose, anchors, dd == 'right', G, dd)
    bm = outs['body']
    final = {}
    for k in LAYERS:
        g = outs[k]; ol = blank()
        for y in range(N):
            for x in range(N):
                if g[y][x] or (k != 'body' and bm[y][x]): continue
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = x + dx, y + dy
                    if 0 <= xx < N and 0 <= yy < N and g[yy][xx]:
                        ol[y][x] = 'encre'; break
        m = blank()
        for y in range(N):
            for x in range(N):
                m[y][x] = g[y][x] or ol[y][x]
        final[k] = m
    sh = blank()
    if sit:
        for x in range(9, 23): sh[29][x] = 'SHADOW'
    else:
        for y in range(N):
            for x in range(N):
                if res['shadow'].g[y][x]: sh[y][x] = 'SHADOW'
    final['shadow'] = sh
    if flip:
        final = {k: [row[::-1] for row in v] for k, v in final.items()}
        anchors = {('L' if k == 'R' else 'R'): [N - 1 - v[0], v[1]] for k, v in anchors.items()}
    return final, anchors


def stack(final):
    g = blank()
    for k in ['shadow'] + LAYERS:
        for y in range(N):
            for x in range(N):
                if final[k][y][x]: g[y][x] = final[k][y][x]
    return g


# ───────── nouvelles animations ─────────
def walk_with(side, arms_R=None, arms_L=None, props=None, run=False):
    base = (anim.A_run if run else anim.A_walk)(side)
    out = []
    for i, p in enumerate(base):
        a = dict(p.arms)
        if arms_R: a['R'] = arms_R(i)
        if arms_L and not side: a['L'] = arms_L(i)
        out.append(Pose(legs=p.legs, torso=p.torso, head=p.head, arms=a, props=(props(i) if props else [])))
    return out

def to_head():
    def f(G, S, L, k, side, hd, td, drop):
        top = G['hy0'] - 3 + hd[1] + td[1] + drop
        if side: return [S, (S[0] + 1, S[1] - 2), (S[0], top)]
        return [S, (S[0] + (1 if k == 'R' else -1), S[1] - 2), (S[0] + (-1 if k == 'R' else 1), top)]
    return f

def to_shoulder():
    def f(G, S, L, k, side, hd, td, drop):
        if side: return [S, (S[0] + 2, S[1] + 3), (S[0] + 1, S[1] - 1)]
        return [S, (S[0] + 1, S[1] + 3), (S[0] - 1, S[1] - 1)]
    return f

def up_high(dy):
    def f(G, S, L, k, side, hd, td, drop):
        top = G['hy0'] - 2 + dy + hd[1] + td[1] + drop
        if side: return [S, (S[0] + 2, S[1] - 2), (S[0] + 3, top)]
        cx = 16 + (-2 if k == 'L' else 2) + td[0]
        return [S, (S[0] + (-1 if k == 'L' else 1), S[1] - 2), (cx, top)]
    return f

def two_hands(dx, dy):
    def f(G, S, L, k, side, hd, td, drop):
        if side: return [S, (S[0] + 1, S[1] + 3), (S[0] + dx, S[1] + dy)]
        cx = 16 + (-1 if k == 'L' else 1) + td[0]
        return [S, (S[0], S[1] + 3), (cx, S[1] + dy)]
    return f

CARRY = [
    ('carry_head', lambda s: walk_with(s, arms_R=lambda i: to_head()), 10, True, 'Porter un panier sur la tête', [('sobika',)]),
    ('carry_baby', lambda s: walk_with(s), 10, True, 'Porter un bébé dans le dos', [('baby_back', 'ocre', 'fady')]),
    ('carry_suitcase', lambda s: walk_with(s, arms_R=lambda i: arm_down(1), props=lambda i: [('suitcase_roll',)]), 10, True, 'Tirer une valise', []),
    ('carry_sack', lambda s: walk_with(s, arms_R=lambda i: to_shoulder(), props=lambda i: [('sack',)]), 8, True, 'Sac de riz sur l’épaule', []),
]
def _pound(s):
    seq = [(-2, 0), (-5, 0), (-6, 0), (-2, 1), (1, 1), (0, 0)]
    return [Pose(arms={'L': two_hands(3, dy), 'R': two_hands(3, dy)}, torso=(0, t), props=[('pestle',)]) for dy, t in seq]
def _stir(s):
    return [Pose(arms={'R': arm_forward(4 + d, 6)}, props=[('spoon',)], bend=1) for d in (0, 1, 2, 1)]
def _draw_water(s):
    return [Pose(arms={'R': arm_forward(3, dy), 'L': arm_forward(3, dy2)}, props=[('rope',)], bend=1) for dy, dy2 in ((2, 4), (0, 3), (-1, 1), (1, 2))]
def _dig(s):
    seq = [(-3, -2, 0), (-4, -4, 0), (0, 0, 1), (3, 3, 2)]
    return [Pose(arms={'R': two_hands(3, dy), 'L': two_hands(3, dy)}, props=[('angady', a)], bend=b) for dy, a, b in seq]
def _herd(s):
    return walk_with(s, arms_R=lambda i: arm_forward(2, -2 + (i % 2)), props=lambda i: [('stick', (i % 3) - 1)])
def _sell(s):
    return [Pose(arms={'R': arm_gesture(lv, rc)}, face=f, props=pr) for lv, rc, f, pr in
            ((2, 3, {}, []), (4, 4, {'mouth': 'open'}, [('offer',)]), (4, 5, {'mouth': 'open'}, [('offer',)]), (2, 3, {}, []), (0, 0, {'mouth': 'smile'}, []), (0, 0, {}, []))]
def _load(s):
    return [Pose(arms={'R': up_high(dy), 'L': up_high(dy)}, props=[('box_up',)], torso=(0, t)) for dy, t in ((3, 1), (0, 0), (-2, 0), (-3, 0), (0, 0), (3, 1))]
def _push(s):
    return walk_with(s, arms_R=lambda i: arm_forward(6, 4), arms_L=lambda i: arm_forward(6, 4))
WORK = [
    ('pound_rice', _pound, 8, True, 'Piler le riz (mortier à part)'),
    ('stir_pot', _stir, 6, True, 'Remuer une marmite (marmite à part)'),
    ('draw_water', _draw_water, 6, True, 'Puiser de l’eau (puits à part)'),
    ('dig_angady', _dig, 6, True, 'Bêcher avec l’angady'),
    ('herd', _herd, 8, True, 'Garder les zébus'),
    ('sell', _sell, 6, True, 'Vendre derrière un étal'),
    ('load_roof', _load, 8, True, 'Charger un toit de minibus'),
    ('push_cart', _push, 8, True, 'Pousser une charrette (charrette à part)'),
]
def _kick(s):
    seq = [(0, 0, (20, 27)), (-3, 0, (20, 27)), (-2, 1, (20, 27)), (4, 1, (21, 26)), (2, 0, (25, 24)), (0, 0, (29, 22))]
    if not s: return [Pose(legs=('lift', 'R', l), props=[('ball', bx, by)]) for k, l, (bx, by) in seq]
    return [Pose(legs=('kick', k, l), arms={'R': arm_swing(-k // 2)}, props=[('ball', bx, by)]) for k, l, (bx, by) in seq]
def _hide(s):
    return [Pose(head=(h, 0)) for h in (0, 0, 2, 3, 3, 1)]
KIDS = [
    ('play_ball', _kick, 10, True, 'Jouer au ballon'),
    ('hide', _hide, 4, True, 'Se cacher derrière un adulte (regarder dehors)'),
    ('peekaboo', lambda s: anim.A_peekaboo(), 4, True, 'Faire coucou'),
]
CORE = [(n, f, fps, loop, lab) for n, f, fps, loop, lab in anim.ANIMS]
