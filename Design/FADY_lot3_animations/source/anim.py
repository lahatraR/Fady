"""FADY lot 3 — animations par poses, sur les sprites composites du lot 1.
Principe : on reconstruit les bras selon la pose (couleurs prélevées sur le sprite d'origine),
on décale tête / torse / jambes par régions, puis on recalcule le contour et l'ombre."""
import sys, math
sys.path.insert(0, '/home/claude/fady/lot1')
import sprite
from sprite import N, LAYERS

HAND_ITEMS = {'phone', 'cane', 'staff', 'jerrycan', 'suitcase', 'market_bag', 'umbrella', 'book'}


def blank(): return [[None] * N for _ in range(N)]


_RAW = {}
def raw(spec, d):
    key = (repr(spec), d)
    if key not in _RAW: _RAW[key] = _raw(spec, d)
    g, G, sh_ = _RAW[key]
    return [row[:] for row in g], G, sh_


def _raw(spec, d):
    spec = dict(spec); spec['acc'] = [a for a in spec.get('acc', []) if a[0] not in HAND_ITEMS]
    res = sprite.build(spec, d)
    g = blank()
    for k in LAYERS:
        for y in range(N):
            for x in range(N):
                v = res[k].g[y][x]
                if v: g[y][x] = v
    return g, res['_geo'], res['shadow'].g


def get(g, x, y): return g[y][x] if 0 <= x < N and 0 <= y < N else None
def put(g, x, y, v):
    if 0 <= x < N and 0 <= y < N and v: g[y][x] = v


def line_pts(p0, p1):
    (x0, y0), (x1, y1) = p0, p1; pts = []
    n = max(abs(x1 - x0), abs(y1 - y0), 1)
    for i in range(n + 1):
        pts.append((round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n)))
    return pts


def poly_pts(path):
    out = []
    for a, b in zip(path, path[1:]):
        for p in line_pts(a, b):
            if not out or out[-1] != p: out.append(p)
    return out


class Pose:
    def __init__(s, **k):
        s.head = k.get('head', (0, 0)); s.torso = k.get('torso', (0, 0))
        s.legs = k.get('legs', ('stand', 0))          # ('stand',0) ('lift', side, n) ('stride', k, lift) ('sit_chair',) ('sit_mat',)
                                                      # ('feet', A, B[, sway]) : lot 10c, voir compose
        s.arms = k.get('arms', {})                    # {'L': fn(G,S)->path, 'R': ...} absent = repos
        s.face = k.get('face', {})                    # mouth: open|smile ; eyes: closed|happy ; tear: 0/1/2
        s.props = k.get('props', [])                  # [('phone', 'R')]
        # Ajouts du lot 10c (absents : le dessin du lot 3, au pixel près)
        s.follow = k.get('follow', None)              # (dx, dy) : le décalage des cheveux qui pendent, du sac, du lamba
        s.look = k.get('look', None)                  # (dx, dy) : les yeux (et de face, le visage) tournés
        s.head_view = k.get('head_view', None)        # 'down' | 'right' | 'left' : la tête vue d'une autre direction


# ───────── lot 10c : ce qui suit le corps, le regard ─────────
# Les pièces qui suivent le corps avec une image de retard : les cheveux qui pendent sous la
# tête (tresses), le sac à dos (sauf ses bretelles, devant), le bas du lamba.
FOLLOWERS = {'backpack', 'lamba'}
# Les bas qui restent d'une pièce quand on marche : seuls les pieds dépassent dessous.
SKIRTS = {'wrap', 'long_skirt'}
FEET_ROW = 27                                         # les pieds et les chaussures : lignes 27 et 28

_LAYERS_INFO = {}
def layers_info(spec, d):
    """Pour chaque pixel du dessin debout : (calque du dessus, vrai s'il suit le corps, ce qu'il cache)."""
    key = (repr(spec), d)
    if key in _LAYERS_INFO: return _LAYERS_INFO[key]
    spec = dict(spec); spec['acc'] = [a for a in spec.get('acc', []) if a[0] not in HAND_ITEMS]
    res = sprite.build(spec, d)
    G = res['_geo']; dd = 'right' if d == 'left' else d
    tt, tb, lt = G['tt'], G['tb'], G['lt']
    acc_px = {}
    for a in spec['acc']:
        if a[0] not in FOLLOWERS: continue
        col = a[1] if len(a) > 1 else 'blanc'; col2 = a[2] if len(a) > 2 else 'ocre'
        for lname, l in sprite.acc(sprite.body_geo(G['age'], spec.get('build', 'regular'), dd), a[0], col, col2,
                                   skin=spec.get('skin', 'peau3')).items():
            lg = l.mirror().g if d == 'left' else l.g
            for y in range(N):
                for x in range(N):
                    if lg[y][x]: acc_px[(x, y, lname)] = a[0]
    if dd == 'right':
        ax = 15 + (1 if G['age'] == 'elder' else 0)
        arm_cols = {ax, ax + 1} if d == 'right' else {N - 1 - ax, N - 2 - ax}
    else:
        arm_cols = {G['x0'] - 2, G['x0'] - 1, G['x1'] + 1, G['x1'] + 2}

    def follows(k, x, y):
        if y < tt or y >= lt or (x in arm_cols and tt < y <= tb + 1): return False
        kind = acc_px.get((x, y, k))
        if k == 'hair': return True
        if kind == 'backpack': return k == 'back' or (k == 'over' and dd == 'up')
        if kind == 'lamba': return y >= tt + 3
        return False

    top, mask, under = blank(), blank(), blank()
    for y in range(N):
        for x in range(N):
            stack = [k for k in LAYERS if res[k].g[y][x]]
            if not stack: continue
            top[y][x] = stack[-1]
            mask[y][x] = follows(stack[-1], x, y)
            for k in reversed(stack):
                if not follows(k, x, y): under[y][x] = res[k].g[y][x]; break
    _LAYERS_INFO[key] = (top, mask, under)
    return _LAYERS_INFO[key]


def _look(g, G, spec, dd, dx, dy):
    """Le regard : de face, le visage glisse d'un pixel (dx) et les yeux montent ou descendent
    (dy) ; de profil, seul l'œil bouge."""
    top = layers_info(spec, dd)[0]
    y0, y1 = G['eye'] - 1, G['hy1']
    x0, x1 = (G['hx0'] + 1, G['hx1'] - 1) if dd == 'down' else (G['hx0'] + 3, G['hx1'] + 1)
    face = [(x, y) for y in range(y0, y1 + 1) for x in range(x0, x1 + 1) if top[y][x] == 'body']
    skin = spec.get('skin', 'peau3')
    eyes = [(x, y) for (x, y) in face if g[y][x] == 'encre' and G['eye'] <= y <= G['eye'] + 1]
    if dd == 'down' and dx:
        src = {(x, y): g[y][x] for (x, y) in face}
        for (x, y) in face: g[y][x] = src.get((x - dx, y), skin)
        eyes = [(x + dx, y) for (x, y) in eyes]
    if dy or (dd != 'down' and dx):
        ex, ey = (0 if dd == 'down' else dx), dy
        for (x, y) in eyes: g[y][x] = skin
        for (x, y) in eyes: put(g, x + ex, y + ey, 'encre')
    return g


def compose(spec, d, pose):
    """Renvoie (grille 32×32 avec contour + ombre, ancres des mains)."""
    flip = d == 'left'
    dd = 'right' if flip else d
    g0, G, shadow = raw(spec, dd)
    tt, tb, lt = G['tt'], G['tb'], G['lt']
    off = 1 if (G['age'] == 'elder' and dd == 'right') else 0
    side = dd == 'right'
    if pose.head_view:
        # lot 10c : il tourne la tête (la tête vue d'une autre direction, sur le même corps)
        gh = raw(spec, pose.head_view)[0]
        for y in range(tt): g0[y] = gh[y][:]
    # ── 1. prélever les bras puis les effacer
    arms = {}
    g = [row[:] for row in g0]
    if not side:
        x0, x1 = G['x0'], G['x1']
        arms['L'] = dict(S=(x0 - 2, tt + 1), cols=[(get(g0, x0 - 2, y), get(g0, x0 - 1, y)) for y in range(tt + 1, tb + 2)], nb=1)
        arms['R'] = dict(S=(x1 + 1, tt + 1), cols=[(get(g0, x1 + 1, y), get(g0, x1 + 2, y)) for y in range(tt + 1, tb + 2)], nb=1)
        for y in range(tt + 1, tb + 2):
            for x in (x0 - 2, x0 - 1, x1 + 1, x1 + 2): g[y][x] = None
    else:
        ax = 15 + off
        arms['R'] = dict(S=(ax, tt + 1), cols=[(get(g0, ax, y), get(g0, ax + 1, y)) for y in range(tt + 1, tb + 2)], nb=1)
        sx0 = G['sx0'] + off
        for y in range(tt + 1, tb + 1):
            fill = get(g0, ax + 2, y) or get(g0, ax - 1, y)
            g[y][ax] = fill; g[y][ax + 1] = get(g0, ax + 2, y) or fill
        for x in (ax, ax + 1): g[tb + 1][x] = get(g0, 14 + off, tb + 1) if x == ax else get(g0, ax + 2, tb + 1)
    if pose.look and not pose.head_view:
        g = _look(g, G, spec, dd, *pose.look)
    # ── 2. régions
    out = blank()
    hd, td = pose.head, pose.torso
    legs = pose.legs
    sit = legs[0] in ('sit_chair', 'sit_mat')
    drop = 4 if legs[0] == 'sit_chair' else (8 if legs[0] == 'sit_mat' else 0)
    # jambes d'abord (derrière le torse)
    if legs[0] == 'feet':
        # lot 10c : chaque jambe a son pied, décalé de dx (la hanche ne bouge pas, le pied si) et
        # levé de lift (le bas de la jambe remonte). A : la jambe x >= 16 (de profil, la plus proche,
        # dessinée devant) ; B : x < 16. Sous un pagne, seuls les pieds bougent ; le pagne reste
        # d'une pièce, son bas penche de sway pixels.
        A, B = legs[1], legs[2]
        sway = legs[3] if len(legs) > 3 else 0
        skirt = (spec.get('bottom') or ('',))[0] in SKIRTS
        hem = FEET_ROW - 1
        cloth = []
        for which, (dx, lift) in (('B', B), ('A', A)):
            for y in range(lt, N):
                for x in range(N):
                    v = g[y][x]
                    if not v or (x >= 16 + off) != (which == 'A'): continue
                    if skirt and y < FEET_ROW:
                        cloth.append((x, y, v)); continue
                    t = (y - lt) / max(1, (28 - lt))
                    nx = x + round(dx * t)
                    ny = y - (lift if (skirt or y >= lt + 2) else 0)
                    put(out, nx, ny, v)
                    # de profil, le pied de derrière a lui aussi sa pointe : la semelle avance d'un pixel
                    if side and which == 'B' and y == 28 and x == 15 + off and not skirt:
                        put(out, nx + 1, ny, v)
        for x, y, v in cloth:
            t = (y - lt) / max(1, hem - lt)
            put(out, x + round(sway * t * t), y, v)
    elif legs[0] in ('stand', 'lift', 'stride'):
        order = sorted([(x, y) for y in range(lt, N) for x in range(N) if g[y][x]], key=lambda p: (0 if (side and p[0] <= 15) else 1))
        for x, y in order:
            v = g[y][x]; nx, ny = x + td[0] * 0, y
            if legs[0] == 'lift':
                which, n = legs[1], legs[2]
                if ((which == 'L' and x < 16) or (which == 'R' and x >= 16)) and y >= lt + 2: ny = y - n
            elif legs[0] == 'stride':
                k, lift = legs[1], legs[2]
                t = (y - lt) / max(1, (28 - lt))
                if x >= 16: nx = x + round(k * t); ny = y - (lift if k > 0 and y >= lt + 2 else 0)
                else: nx = x - round(k * t); ny = y - (lift if k < 0 and y >= lt + 2 else 0)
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
            top = [get(g, x, lt + 1) for x in range(13, 19)]
            pc = get(g, 17, lt + 2) or get(g, 16, lt + 2) or top[3]
            shoe = [get(g, x, 28) for x in range(16, 20)]; shoe_t = [get(g, x, 27) for x in range(16, 19)]
            for y in range(lt + drop - 1, lt + drop + 2):
                for x in range(13, 22): put(out, x, y, pc)
            for y in range(lt + drop + 2, 27):
                for x in range(19, 22): put(out, x, y, pc if y < 26 else (get(g, 17, 26) or pc))
            for i, x in enumerate(range(19, 22)): put(out, x, 27, shoe_t[i] or pc)
            for i, x in enumerate(range(19, 23)): put(out, x, 28, shoe[i] or pc)
    elif legs[0] == 'sit_mat':
        pc = get(g, 14, lt + 2) or get(g, 13, lt + 1)
        pc2 = get(g, 17, lt + 2) or pc
        foot = get(g, 14, 28) or get(g, 13, 28)
        y0 = lt + drop - 1
        if not side:
            for y in range(y0, min(N - 3, y0 + 3) + 1):
                for x in range(8, 24): put(out, x, y, pc if x < 16 else pc2)
            put(out, 12, y0 + 1, foot); put(out, 13, y0 + 1, foot); put(out, 18, y0 + 2, foot); put(out, 19, y0 + 2, foot)
        else:
            for y in range(y0, y0 + 3):
                for x in range(12, 23): put(out, x, y, pc)
            for x in range(18, 21): put(out, x, y0 - 1, pc)
            put(out, 21, y0 + 2, foot); put(out, 22, y0 + 2, foot)
    # torse et tête
    if pose.follow is None:
        for y in range(N):
            if y >= lt: break
            for x in range(N):
                v = g[y][x]
                if not v: continue
                if y < tt: put(out, x + hd[0] + td[0], y + hd[1] + td[1] + drop, v)
                else: put(out, x + td[0], y + td[1] + drop, v)
    else:
        # lot 10c : ce qui suit le corps (tresses, sac, bas du lamba) est posé à part, décalé de
        # pose.follow ; à sa place reste ce qu'il cachait. Le sac de profil passe derrière le corps.
        top, mask, under = layers_info(spec, dd)
        fdx, fdy = pose.follow
        behind, before = [], []
        for y in range(tt, lt):
            for x in range(N):
                if g[y][x] and mask[y][x]: (behind if top[y][x] == 'back' else before).append((x, y, g[y][x]))
        for x, y, v in behind: put(out, x + fdx, y + fdy + drop, v)
        for y in range(N):
            if y >= lt: break
            for x in range(N):
                v = g[y][x]
                if v and y >= tt and mask[y][x]: v = under[y][x]
                if not v: continue
                if y < tt: put(out, x + hd[0] + td[0], y + hd[1] + td[1] + drop, v)
                else: put(out, x + td[0], y + td[1] + drop, v)
        for x, y, v in before: put(out, x + fdx, y + fdy + drop, v)
    if legs[0] == 'feet' and td[1] < 0:
        # lot 10c : le corps monte, les jambes s'allongent d'autant (pas de jour sous la ceinture)
        for y in range(lt + td[1], lt):
            for x in range(N):
                if not out[y][x] and out[lt][x]: out[y][x] = out[lt][x]
    # le bas du torse qui dépasse dans la région jambes (jupe longue) est gardé par les jambes
    # ── 3. bras
    anchors = {}
    for key in ('L', 'R') if not side else ('R',):
        a = arms.get(key)
        if not a: continue
        Sx, Sy = a['S'][0] + td[0], a['S'][1] + td[1] + drop
        fn = pose.arms.get(key)
        Lr = len(a['cols'])
        if fn is None: path = [(Sx, Sy), (Sx, Sy + Lr - 1)]
        else: path = fn(G, (Sx, Sy), Lr, key, side, hd, td, drop)
        pts = poly_pts(path)
        # rééchantillonner les couleurs le long du bras
        n = len(pts)
        for i, (px, py) in enumerate(pts):
            ci = min(Lr - 1, round(i * (Lr - 1) / max(1, n - 1)))
            c_out, c_in = a['cols'][ci]
            if i == n - 1: c_out, c_in = a['cols'][-1]
            nxt = pts[min(i + 1, n - 1)]; prv = pts[max(i - 1, 0)]
            horiz = abs(nxt[0] - prv[0]) > abs(nxt[1] - prv[1])
            if key == 'L': put(out, px, py, c_out); put(out, px + (0 if horiz else 1), py + (1 if horiz else 0), c_in)
            else: put(out, px + (0 if horiz else 1), py + (1 if horiz else 0), c_in); put(out, px, py, c_out)
        anchors[key] = list(pts[-1])
    # ── 4. visage
    if dd == 'down' and pose.face:
        e = G['eye'] + hd[1] + td[1] + drop; ex0, ex1 = G['hx0'] + 2 + hd[0] + td[0], G['hx1'] - 2 + hd[0] + td[0]
        skin = get(g0, 16, G['eye'] + 1) or get(g0, 15, G['eye'] + 2)
        my = min(G['hy1'] - 1, G['eye'] + 3) + hd[1] + td[1] + drop
        f = pose.face
        if f.get('eyes') in ('closed', 'happy'):
            for ex in (ex0, ex1):
                put(out, ex, e, skin); put(out, ex, e + 1, skin)
                if f['eyes'] == 'closed': put(out, ex - 1 if ex == ex0 else ex, e + 1, 'encre'); put(out, ex if ex == ex0 else ex + 1, e + 1, 'encre')
                else: put(out, ex - 1, e + 1, 'encre'); put(out, ex, e, 'encre'); put(out, ex + 1, e + 1, 'encre')
        if f.get('mouth') == 'open':
            put(out, 15 + hd[0] + td[0], my, 'encre'); put(out, 16 + hd[0] + td[0], my, 'encre'); put(out, 15 + hd[0] + td[0], my - 1, 'laterite') if False else None
        if f.get('mouth') == 'smile':
            put(out, 14 + hd[0] + td[0], my - 1, 'encre'); put(out, 15 + hd[0] + td[0], my, 'encre'); put(out, 16 + hd[0] + td[0], my, 'encre'); put(out, 17 + hd[0] + td[0], my - 1, 'encre')
        if f.get('tear'):
            t = f['tear']; put(out, ex0, e + 1 + t, 'ciel'); put(out, ex1, e + t, 'ciel')
    if dd == 'right' and pose.face:
        e = G['eye'] + hd[1] + td[1] + drop; ex = G['hx1'] - 2 + off + hd[0] + td[0]
        skin = get(g0, G['hx1'] - 3 + off, G['eye'] + 2)
        f = pose.face
        if f.get('eyes') in ('closed', 'happy'):
            put(out, ex, e, skin); put(out, ex, e + 1, 'encre'); put(out, ex + 1, e + 1, 'encre') if f['eyes'] == 'closed' else put(out, ex - 1, e + 1, 'encre')
        if f.get('mouth') in ('open', 'smile'):
            my = min(G['hy1'] - 1, G['eye'] + 3) + hd[1] + td[1] + drop
            put(out, G['hx1'] - 1 + off + hd[0] + td[0], my, 'encre'); put(out, G['hx1'] + off + hd[0] + td[0], my, 'encre')
        if f.get('tear'): put(out, ex, e + 1 + f['tear'], 'ciel')
    # ── 5. accessoires de pose (téléphone à l'oreille)
    for kind, which in pose.props:
        if kind == 'phone' and which in anchors:
            hx_, hy_ = anchors[which]
            for dx in (0, 1):
                for dy in (-2, -1, 0): put(out, hx_ + dx + (1 if not side else 0), hy_ + dy, 'nuit')
            put(out, hx_ + (1 if not side else 0), hy_ - 2, 'ciel')
    # ── 6. contour + ombre
    full = out
    res = blank()
    for y in range(N):
        for x in range(N):
            if shadow[y][x] and not sit: res[y][x] = 'SHADOW'
    if sit:
        for x in range(9, 23): res[29][x] = 'SHADOW'
    for y in range(N):
        for x in range(N):
            if full[y][x]: continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < N and 0 <= yy < N and full[yy][xx]:
                    res[y][x] = 'encre'; break
    for y in range(N):
        for x in range(N):
            if full[y][x]: res[y][x] = full[y][x]
    if flip:
        res = [row[::-1] for row in res]
        anchors = {('L' if k == 'R' else 'R'): [N - 1 - v[0], v[1]] for k, v in anchors.items()}
    return res, anchors


# ───────── chemins de bras (renvoient une polyligne absolue) ─────────
def arm_down(dx=0):
    def f(G, S, L, k, side, hd, td, drop): return [S, (S[0], S[1] + L - 3), (S[0] + dx, S[1] + L - 1)]
    return f

def arm_swing(s):
    def f(G, S, L, k, side, hd, td, drop): return [S, (S[0] + s, S[1] + L - 1)]
    return f

def arm_run(phase):
    def f(G, S, L, k, side, hd, td, drop):
        if side: return [S, (S[0] - 2 * phase, S[1] + 3), (S[0] + 2 * phase, S[1] + 5)]
        sg = -1 if k == 'L' else 1
        return [S, (S[0], S[1] + 3), (S[0] + sg * phase, S[1] + 2 + (2 if phase > 0 else 0))]
    return f

def arm_wave(w):
    def f(G, S, L, k, side, hd, td, drop):
        sg = -1 if k == 'L' else 1
        if side: return [S, (S[0] + 3, S[1] - 1), (S[0] + 5 + w, S[1] - L + 3)]
        return [S, (S[0] + sg, S[1] - 1), (S[0] + sg * (2 + w), S[1] - L + 2)]
    return f

def arm_to_ear():
    def f(G, S, L, k, side, hd, td, drop):
        ey = G['eye'] + 1 + hd[1] + td[1] + drop
        if side:
            off = 1 if G['age'] == 'elder' else 0
            ex = G['hx0'] + 3 + off + hd[0] + td[0]; return [S, (S[0] + 2, S[1] + 2), (S[0] + 1, ey + 3), (ex, ey + 1)]
        ex = G['hx1'] + hd[0] + td[0] if k == 'R' else G['hx0'] - 1 + hd[0] + td[0]
        return [S, (S[0] + (1 if k == 'R' else -1), S[1] + 3), (ex, ey)]
    return f

def arm_gesture(level, reach):
    def f(G, S, L, k, side, hd, td, drop):
        sg = 1 if k == 'L' else -1
        if side: return [S, (S[0], S[1] + 4), (S[0] + reach, S[1] + 4 - level)]
        return [S, (S[0], S[1] + 4), (S[0] + sg * reach, S[1] + 4 - level)]
    return f

def arm_face(dx=0):
    def f(G, S, L, k, side, hd, td, drop):
        ey = G['eye'] + 1 + hd[1] + td[1] + drop
        if side: return [S, (S[0] + 3, S[1] + 3), (G['hx1'] - 2 + hd[0] + td[0], ey + 1)]
        tx = (G['hx0'] + 2 if k == 'L' else G['hx1'] - 2) + hd[0] + td[0] + dx
        return [S, (S[0] + (-1 if k == 'L' else 1), S[1] + 3), (tx, ey + 1)]
    return f

def arm_cross(y_off):
    def f(G, S, L, k, side, hd, td, drop):
        if side: return [S, (S[0], S[1] + 3), (S[0] + 3, S[1] + 3 + y_off)]
        sg = 1 if k == 'L' else -1
        return [S, (S[0], S[1] + 3), (S[0] + sg * 6, S[1] + 3 + y_off)]
    return f

def arm_lap():
    def f(G, S, L, k, side, hd, td, drop):
        if side: return [S, (S[0], S[1] + 4), (S[0] + 3, S[1] + 6)]
        sg = 1 if k == 'L' else -1
        return [S, (S[0], S[1] + 5), (S[0] + sg * 3, S[1] + 6)]
    return f

def arm_forward(dx, dy):
    def f(G, S, L, k, side, hd, td, drop): return [S, (S[0] + 1, S[1] + 2), (S[0] + dx, S[1] + dy)]
    return f


# ───────── animations ─────────
def A_idle():
    return [Pose(), Pose(), Pose(torso=(0, 1)), Pose(torso=(0, 1))]

def A_walk(side):
    if side:
        ks = [(3, 0), (1, 1), (-1, 0), (-3, 0), (-1, 1), (1, 0)]
        sw = [-2, -1, 1, 2, 1, -1]
        return [Pose(legs=('stride', k, l), torso=(0, -l), arms={'R': arm_swing(s)}) for (k, l), s in zip(ks, sw)]
    seq = [('L', 1, 0), ('L', 0, 1), ('stand', 0, 0), ('R', 1, 0), ('R', 0, 1), ('stand', 0, 0)]
    out = []
    for i, (w, n, b) in enumerate(seq):
        legs = ('lift', w, n) if w != 'stand' else ('stand', 0)
        dx = 1 if w == 'L' else (-1 if w == 'R' else 0)
        out.append(Pose(legs=legs, torso=(0, b), arms={'L': arm_down(-dx), 'R': arm_down(-dx)}))
    return out

def A_run(side):
    if side:
        ks = [(4, 1), (2, 2), (-1, 0), (-4, 1), (-2, 2), (1, 0)]
        ph = [1, 1, 0, -1, -1, 0]
        return [Pose(legs=('stride', k, l), torso=(1, -l), arms={'R': arm_run(p)}) for (k, l), p in zip(ks, ph)]
    seq = [('L', 2, -1), ('L', 1, 0), ('stand', 0, 1), ('R', 2, -1), ('R', 1, 0), ('stand', 0, 1)]
    out = []
    for w, n, b in seq:
        legs = ('lift', w, n) if w != 'stand' else ('stand', 0)
        out.append(Pose(legs=legs, torso=(0, b), arms={'L': arm_run(1 if w == 'R' else 0), 'R': arm_run(1 if w == 'L' else 0)}))
    return out

def A_talk():
    seq = [(3, 3, 'L', 'open'), (2, 4, 'L', None), (0, 0, None, 'open'), (3, 3, 'R', None), (4, 4, 'R', 'open'), (0, 0, None, None)]
    out = []
    for lv, rc, who, m in seq:
        arms = {}
        if who: arms[who] = arm_gesture(lv, rc)
        out.append(Pose(arms=arms, head=(0, 0 if m else 1) if False else (0, 0), torso=(0, 0), face={'mouth': m} if m else {}))
    return out

def A_sit(kind):
    legs = ('sit_chair',) if kind == 'chair' else ('sit_mat',)
    lap = {'L': arm_lap(), 'R': arm_lap()}
    return [Pose(legs=legs, arms=lap), Pose(legs=legs, arms=lap), Pose(legs=legs, arms=lap, torso=(0, 1)), Pose(legs=legs, arms=lap, torso=(0, 1))]

def A_queue():
    cr = {'L': arm_cross(0), 'R': arm_cross(1)}
    return [Pose(arms=cr), Pose(arms=cr, torso=(1, 0)), Pose(arms=cr, torso=(1, 0), legs=('lift', 'R', 1)),
            Pose(arms=cr, torso=(1, 0)), Pose(arms=cr), Pose(arms=cr, head=(-1, 0))]

def A_phone():
    return [Pose(arms={'R': arm_to_ear()}, props=[('phone', 'R')], face=f, head=h) for f, h in
            (({}, (0, 0)), ({'mouth': 'open'}, (0, 0)), ({}, (0, 1)), ({'mouth': 'open'}, (0, 1)), ({}, (0, 0)), ({'mouth': 'open'}, (0, 0)))]

def A_wave():
    return [Pose(arms={'R': arm_wave(w)}, face={'mouth': 'smile'}) for w in (0, 1, 2, 1, 0, -1)]

def A_laugh():
    return [Pose(head=(0, h), torso=(0, t), face={'eyes': 'happy', 'mouth': 'open'}, arms={'L': arm_down(0), 'R': arm_down(0)}) for h, t in ((0, 0), (0, 1), (0, 0), (0, 1), (-1, 0), (0, 1))]

def A_cry():
    return [Pose(arms={'L': arm_face(), 'R': arm_face()}, torso=(0, t), head=(0, 1), face={'tear': tr}) for t, tr in ((0, 1), (1, 2), (0, 1), (1, 2), (0, 1), (1, 2))]

def A_sleep():
    lap = {'L': arm_lap(), 'R': arm_lap()}
    return [Pose(legs=('sit_chair',), arms=lap, head=(0, h), face={'eyes': 'closed'}) for h in (1, 1, 2, 2)]

def A_peekaboo():
    return [Pose(arms={'L': arm_face(), 'R': arm_face()}), Pose(arms={'L': arm_face(), 'R': arm_face()}),
            Pose(arms={'L': arm_wave(1), 'R': arm_wave(1)}, face={'mouth': 'smile', 'eyes': 'happy'}), Pose(arms={'L': arm_wave(2), 'R': arm_wave(2)}, face={'mouth': 'open', 'eyes': 'happy'})]

# à deux (profil droit ; l'autre acteur est en profil gauche)
def A_hug():
    return [Pose(arms={'R': arm_forward(4, 3)}), Pose(arms={'R': arm_forward(6, 2)}), Pose(arms={'R': arm_forward(8, 2)}, torso=(1, 0)), Pose(arms={'R': arm_forward(8, 2)}, torso=(1, 1))]

def A_handshake():
    return [Pose(arms={'R': arm_forward(5, 5)}), Pose(arms={'R': arm_forward(6, 4)}), Pose(arms={'R': arm_forward(6, 5)}), Pose(arms={'R': arm_forward(6, 4)}), Pose(arms={'R': arm_forward(6, 5)}), Pose(arms={'R': arm_forward(5, 5)})]

def A_face_hold():
    return [Pose(arms={'R': arm_forward(5, -1)}), Pose(arms={'R': arm_forward(7, -3)}), Pose(arms={'R': arm_forward(7, -3)}, head=(0, 1)), Pose(arms={'R': arm_forward(7, -3)})]

def A_be_held():
    return [Pose(), Pose(face={'eyes': 'closed'}), Pose(face={'eyes': 'closed'}, head=(0, 1)), Pose(face={'eyes': 'closed'})]


ANIMS = [
    # nom, (fonction face/dos, fonction profil), fps, boucle, libellé
    ('idle', lambda s: A_idle(), 4, True, 'Immobile (respiration)'),
    ('walk', A_walk, 10, True, 'Marcher'),
    ('run', A_run, 14, True, 'Courir'),
    ('talk', lambda s: A_talk(), 8, True, 'Parler avec les mains'),
    ('sit_chair', lambda s: A_sit('chair'), 3, True, 'Assis : chaise ou banc'),
    ('sit_mat', lambda s: A_sit('mat'), 3, True, 'Assis sur la natte'),
    ('queue', lambda s: A_queue(), 6, True, 'Faire la queue, impatient'),
    ('phone', lambda s: A_phone(), 6, True, 'Téléphoner'),
    ('wave', lambda s: A_wave(), 10, True, 'Saluer de la main'),
    ('laugh', lambda s: A_laugh(), 10, True, 'Rire'),
    ('cry', lambda s: A_cry(), 6, True, 'Pleurer'),
    ('sleep_sit', lambda s: A_sleep(), 2, True, 'Dormir assis'),
]
KID_ANIMS = [('peekaboo', lambda s: A_peekaboo(), 4, True, 'Faire coucou')]
PAIRS = [
    ('hug', A_hug, A_hug, 6, False, 'S’étreindre', 14),
    ('handshake', A_handshake, A_handshake, 8, False, 'Se serrer la main', 16),
    ('face_hold', A_face_hold, A_be_held, 4, False, 'Poser les mains sur le visage', 14),
]
DIRS = ['down', 'left', 'right', 'up']


def frames(spec, anim_fn, d):
    side = d in ('left', 'right')
    poses = anim_fn(side)
    return [compose(spec, d, p) for p in poses]
