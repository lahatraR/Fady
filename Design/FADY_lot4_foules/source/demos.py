"""Démos animées : marché, carrefour, village. GIF 576×324 (affichés ×2)."""
import sys, random, math, os
for p in ('/home/claude/fady/lot4', '/home/claude/fady/lot2', '/home/claude/fady/lot1', '/home/claude/fady/lot3'): sys.path.insert(0, p)
from PIL import Image, ImageDraw
import anim4 as A, render, animals as AN, vehicles as V
from kit import Scene, random_spec, stall, parasol, mat, pot, c, sh, li, Small, chicken
from scenes_a import house, tree_top
from scenes_b import brick_house

W, H = 576, 324; T = 72; FPS = 12
ALL = {n: (f, fps) for n, f, fps, l, lab in A.CORE}
ALL.update({n: (f, fps) for n, f, fps, l, lab, _ in A.CARRY}); ALL.update({n: (f, fps) for n, f, fps, l, lab in A.WORK}); ALL.update({n: (f, fps) for n, f, fps, l, lab in A.KIDS})
CARRY_ACC = {n: acc for n, f, fps, l, lab, acc in A.CARRY}
_cache = {}


def pframe(spec, an, d, t):
    f, fps = ALL[an]
    poses = f(d in ('left', 'right'))
    i = int(t * fps / FPS) % len(poses)
    key = (repr(spec), an, d, i)
    if key not in _cache:
        sp = dict(spec); sp['acc'] = list(sp.get('acc', [])) + list(CARRY_ACC.get(an, []))
        fin, _ = A.compose_layers(sp, d, poses[i]); _cache[key] = render.grid_to_img(A.stack(fin))
    return _cache[key]


class Actor:
    def __init__(s, spec, an, d, x, y, vx=0, vy=0, kind='person', extra=None):
        s.spec, s.an, s.d, s.x, s.y, s.vx, s.vy, s.kind, s.extra = spec, an, d, x, y, vx, vy, kind, extra or {}
        s.phase = random.randint(0, 11)
    def pos(s, t):
        x = s.x + s.vx * t; y = s.y + s.vy * t
        if s.vx: x = (x + 80) % (W + 160) - 80
        if s.vy: y = (y + 60) % (H + 120) - 60
        return x, y
    def img(s, t):
        tt = t + s.phase
        if s.kind == 'person': return pframe(s.spec, s.an, s.d, tt), (16, 29)
        if s.kind == 'animal':
            name, col = s.spec
            n = next(a[1] for a in AN.ANIMALS[name][4] if a[0] == s.an); fps = next(a[2] for a in AN.ANIMALS[name][4] if a[0] == s.an)
            fi = int(tt * fps / FPS) % n
            key = ('an', name, col, s.an, s.d, fi)
            if key not in _cache: _cache[key] = AN.frame(name, s.d, fi, s.an, col)
            w_, h_, ax, ay = AN.ANIMALS[name][:4]; return _cache[key], (ax, ay)
        if s.kind == 'vehicle':
            fi = (int(tt * V.FPS.get(s.spec, 8) / FPS) % 4) if (s.vx or s.vy) else 0
            key = ('v', s.spec, s.d, fi)
            if key not in _cache: _cache[key] = V.vframe(s.spec, s.d, fi)
            w_, h_ = V.VEH[s.spec][:2]; return _cache[key], (w_ // 2, h_ - 3)
        if s.kind == 'static':
            return s.spec, s.extra['anchor']


def render_demo(bg, actors, path, fg=None):
    frames = []
    for t in range(T):
        im = bg.copy(); items = []
        for a in actors:
            x, y = a.pos(t); sp, (ax, ay) = a.img(t)
            items.append((y + a.extra.get('z', 0), int(x) - ax, int(y) - ay, sp))
        for z, ox, oy, sp in sorted(items, key=lambda q: q[0]): im.alpha_composite(sp, (ox, oy)) if ox > -200 and oy > -200 else None
        if fg: im.alpha_composite(fg)
        frames.append(im.convert('RGB'))
    pal = frames[0].quantize(colors=255, method=Image.MEDIANCUT)
    q = [f.quantize(palette=pal, dither=Image.NONE) for f in frames]
    q[0].save(path, save_all=True, append_images=q[1:], duration=int(1000 / FPS), loop=0, optimize=False, disposal=1)
    frames[0].save(path.replace('.gif', '_frame0.png'))
    return len(actors)


def static(img, x, y, ax, ay, z=0): return Actor(img, None, None, x, y, kind='static', extra=dict(anchor=(ax, ay), z=z))


# ═════════ 1. Marché ═════════
def market(path):
    rnd = random.Random(1); random.seed(1)
    S = Scene('taxi'); S.dither((0, 0, W, H), 'paille', 4); S.speckle((0, 0, W, H), ['terre', 'cendre'], 160, 3, 2)
    S.r(0, 0, W, 44, 'gris')
    for x in range(-10, W, 52): house(S, x, 44, 46, 30, rnd.choice(['ocre', 'creme', 'eau', 'jacaranda', 'terre']), 'tole', True)
    bg = S.render()
    actors = []; n_people = 0
    def P(spec, an, d, x, y, vx=0, vy=0):
        nonlocal n_people; n_people += 1; actors.append(Actor(spec, an, d, x, y, vx, vy))
    cols = ['jaune', 'blanc', 'fady', 'eau', 'jaune', 'blanc', 'riz', 'fady']
    # rangée du haut : vendeurs derrière l'étal (face au public)
    for i, x in enumerate(range(40, W, 72)):
        st = stall(40, rnd.choice(['magenta', 'foret', 'eau'])); actors.append(static(st, x, 96, 20, 15, 2))
        actors.append(static(parasol(cols[i % 8], 16), x, 84, 17, 25, 3))
        P(dict(random_spec(rnd, 'city', 'adult'), hair=rnd.choice(['scarf', 'bun', 'coily'])), 'sell', 'down', x + rnd.randint(-8, 8), 88)
    # rangée du bas : vendeurs sous l'étal, tournés vers le haut
    for i, x in enumerate(range(76, W, 72)):
        st = stall(40, rnd.choice(['magenta', 'foret', 'eau', 'fady'])); actors.append(static(st, x, 268, 20, 15, 0))
        actors.append(static(parasol(cols[(i + 3) % 8], 16), x, 276, 17, 25, -40))
        P(random_spec(rnd, 'city', 'adult'), 'sell', 'up', x + rnd.randint(-6, 6), 290)
    # clients arrêtés devant les étals
    for x in range(30, W, 50):
        P(random_spec(rnd, 'city'), rnd.choice(['talk', 'idle', 'phone', 'laugh', 'queue']), 'up', x + rnd.randint(-6, 6), 128 + rnd.randint(0, 6))
    for x in range(60, W, 64):
        P(random_spec(rnd, 'city'), rnd.choice(['talk', 'idle', 'phone', 'queue']), 'down', x + rnd.randint(-6, 6), 238 + rnd.randint(-4, 2))
    # passants dans l'allée
    for i in range(14):
        dx = rnd.choice([-1, 1]); y = rnd.randint(150, 222)
        an = rnd.choice(['walk', 'walk', 'walk', 'carry_head', 'carry_sack', 'carry_baby', 'run'])
        spec = random_spec(rnd, 'city', 'adult' if an.startswith('carry') else None)
        if an == 'carry_head': spec['hair'] = 'scarf'; spec['acc'] = []
        if an == 'carry_baby': spec['acc'] = []
        sp = 2.0 if an == 'run' else 1.0
        P(spec, an, 'right' if dx > 0 else 'left', rnd.randint(0, W), y, vx=dx * sp)
    for i in range(10):
        P(random_spec(rnd, 'city'), rnd.choice(['idle', 'talk', 'laugh', 'phone', 'queue', 'wave']), rnd.choice(['down', 'up', 'left', 'right']), rnd.randint(20, W - 20), rnd.randint(150, 222))
    # pousse une charrette
    hc = V.vframe('handcart', 'right', 0)
    P(random_spec(rnd, 'city', 'adult'), 'push_cart', 'right', 60, 205, vx=1.0)
    hcart = Small(34, 20); hcart.r(0, 8, 28, 12, 'bois'); hcart.e(12, 12, 19, 19, 'encre'); [hcart.r(2 + i * 6, 2, 7 + i * 6, 8, k) for i, k in enumerate(('jaune', 'riz', 'ocre', 'riz'))]
    actors.append(Actor(hcart.done(), None, None, 84, 205, vx=1.0, kind='static', extra=dict(anchor=(18, 20), z=0)))
    # enfants, animaux
    P(random_spec(rnd, 'city', 'kid'), 'play_ball', 'right', 470, 186); P(random_spec(rnd, 'city', 'child'), 'run', 'left', 300, 176, vx=-2)
    for x, y in ((150, 140), (162, 146), (520, 230)): actors.append(Actor(('chicken', rnd.choice(['laterite', 'blanc', 'peau1'])), 'peck', rnd.choice(['left', 'right']), x, y, kind='animal'))
    actors.append(Actor(('dog', 'taxi'), 'walk', 'left', 400, 214, vx=-0.8, kind='animal'))
    render_demo(bg, actors, path)
    return n_people


# ═════════ 2. Carrefour ═════════
def crossroads(path):
    rnd = random.Random(2); random.seed(2)
    S = Scene('gris')
    S.r(0, 0, W, 96, 'eucalyptus')
    for row, (yy, hh, ww) in enumerate(((30, 18, 30), (80, 30, 40))):
        x = -10 + row * 9
        while x < W:
            house(S, x, yy, ww, hh, rnd.choice(['ocre', 'terre', 'creme', 'eau', 'jacaranda', 'blanc']), 'tole', row == 1); x += ww + rnd.randint(4, 10)
    S.r(0, 96, W, 124, 'gris'); S.r(0, 124, W, 232, 'tole'); S.r(0, 232, W, 260, 'gris'); S.r(0, 260, W, H, 'taxi'); S.dither((0, 260, W, H), 'paille', 4)
    S.r(260, 96, 316, 124, 'tole'); S.r(260, 232, 316, 260, 'tole')
    for x in range(264, 312, 8): S.r(x, 116, x + 4, 124, 'blanc'); S.r(x, 232, x + 4, 240, 'blanc')
    S.l([(0, 178), (W, 178)], 'cendre')
    bg = S.render()
    actors = []; nv = 0; npp = 0
    lane_w = ['taxi', 'taxi_be', 'moto', 'taxi', 'covered_pickup', 'bicycle', 'taxi', 'scooter']
    x = 0
    for v in lane_w:
        w_ = V.VEH[v][0]; actors.append(Actor(v, None, 'left', x + w_ // 2, 172, vx=-1.5, kind='vehicle')); x += w_ + 14; nv += 1
    lane_e = ['taxi', 'moto', 'truck', 'pousse_pousse', 'taxi', 'bicycle', 'taxi_brousse', 'moto']
    x = 0
    for v in lane_e:
        w_ = V.VEH[v][0]; actors.append(Actor(v, None, 'right', x + w_ // 2, 228, vx=2.0, kind='vehicle')); x += w_ + 12; nv += 1
    # voie verticale : on attend au feu
    actors.append(Actor('taxi', None, 'down', 276, 118, kind='vehicle')); actors.append(Actor('moto', None, 'up', 300, 288, kind='vehicle')); actors.append(Actor('bicycle', None, 'up', 274, 300, kind='vehicle')); actors.append(Actor('scooter', None, 'down', 300, 92, kind='vehicle')); nv += 4
    cop = dict(age='adult', build='regular', skin='peau2', hair='coily', top=('shirt', 'ciel'), bottom=('pants', 'nuit'), shoes=('dress_shoes',), acc=[('cap', 'nuit')])
    actors.append(Actor(cop, 'wave', 'left', 288, 188)); npp += 1
    for i in range(10):
        dx = rnd.choice([-1, 1]); actors.append(Actor(random_spec(rnd, 'city'), 'walk', 'right' if dx > 0 else 'left', rnd.randint(0, W), rnd.randint(104, 122), vx=dx)); npp += 1
    for i in range(12):
        dx = rnd.choice([-1, 1]); an = rnd.choice(['walk', 'walk', 'carry_head', 'carry_suitcase'])
        sp = random_spec(rnd, 'city', 'adult'); sp['acc'] = [] if an.startswith('carry') else sp['acc']
        if an == 'carry_head': sp['hair'] = 'scarf'
        actors.append(Actor(sp, an, 'right' if dx > 0 else 'left', rnd.randint(0, W), rnd.randint(240, 258), vx=dx)); npp += 1
    for x in range(20, W, 46):
        actors.append(Actor(random_spec(rnd, 'city'), rnd.choice(['idle', 'talk', 'phone', 'sell', 'queue']), rnd.choice(['down', 'up', 'left', 'right']), x, rnd.randint(280, 316))); npp += 1
    render_demo(bg, actors, path)
    return npp, nv


# ═════════ 3. Village ═════════
def village(path):
    rnd = random.Random(3); random.seed(3)
    S = Scene('riz'); S.speckle((0, 0, W, H), ['foret', li('riz')], 400, 6, 2)
    S.r(170, 120, 470, 300, 'taxi'); S.dither((170, 120, 470, 300), 'creme', 5)
    brick_house(S, 300, 120, 110, 40, 'tole', 'terre', storey=True); brick_house(S, 190, 120, 60, 26, 'paille', 'terre')
    for x, y in ((40, 90), (520, 100)): brick_house(S, x, y, 50, 24, 'paille', 'terre')
    for i, y in enumerate(range(240, H, 16)):
        S.r(0, y, 150, y + 13, 'riz' if i % 2 else 'eucalyptus'); S.l([(0, y + 14), (150, y + 14)], 'terre', 2)
    S.r(490, 160, 576, 320, 'eucalyptus'); S.speckle((490, 160, 576, 320), ['riz', 'foret'], 120, 9, 2)
    S.e(120, 150, 144, 166, 'cendre'); S.e(124, 152, 140, 162, 'nuit')
    tree_top(S, 470, 120, 22, 'foret', 4)
    bg = S.render()
    actors = []; npp = 0
    def P(spec, an, d, x, y, vx=0):
        nonlocal npp; npp += 1; actors.append(Actor(spec, an, d, x, y, vx))
    vill = lambda a=None: random_spec(rnd, 'village', a)
    mortar = Small(10, 9); mortar.e(0, 0, 9, 4, 'bois'); mortar.r(1, 2, 8, 8, 'bois'); mortar.e(2, 0, 7, 3, 'peau1')
    for x in (220, 250):
        P(dict(vill('adult'), hair='scarf'), 'pound_rice', 'down', x, 200); actors.append(static(mortar.done(), x, 212, 6, 10, 1))
    for x in (400, 430):
        actors.append(static(pot(8, True), x + 14, 262, 11, 22, 1)); P(dict(vill('adult'), hair='bun'), 'stir_pot', 'right', x, 250)
    P(vill('adult'), 'draw_water', 'left', 150, 164)
    for x in (30, 70, 110): P(vill('adult'), 'dig_angady', rnd.choice(['left', 'right']), x, 270 + rnd.randint(0, 20))
    P(dict(vill('teen'), acc=[]), 'herd', 'left', 560, 200, vx=-0.6)
    for i, (x, y) in enumerate(((520, 210), (546, 230), (580, 196))):
        actors.append(Actor(('zebu', ['taxi', 'blanc', 'peau3'][i]), 'walk', 'left', x, y, vx=-0.6, kind='animal'))
    for x, y in ((520, 290), (556, 300)): actors.append(Actor(('zebu', 'peau1'), 'graze', 'left', x, y, kind='animal'))
    for x in (280, 300, 320): actors.append(static(mat(30, 14), x, 272, 15, 12, -5))
    for x in (282, 302, 322): P(vill('elder'), rnd.choice(['sit_mat', 'talk']) if False else 'sit_mat', 'down', x, 270)
    P(vill('kid'), 'play_ball', 'right', 210, 260); P(vill('child'), 'run', 'left', 260, 290, vx=-1.6); P(vill('kid'), 'run', 'left', 290, 296, vx=-1.6)
    P(vill('child'), 'peekaboo', 'down', 360, 220)
    P(dict(vill('adult'), hair='scarf', acc=[]), 'carry_head', 'right', 0, 140, vx=0.9)
    P(dict(vill('adult'), acc=[]), 'carry_baby', 'left', 500, 150, vx=-0.9)
    P(dict(vill('adult'), acc=[]), 'carry_sack', 'right', 100, 112, vx=1.0)
    P(vill('adult'), 'talk', 'right', 440, 160); P(vill('elder'), 'laugh', 'left', 456, 160)
    for x, y, an, d in ((200, 150, 'talk', 'right'), (216, 152, 'laugh', 'left'), (380, 150, 'phone', 'down'), (360, 290, 'wave', 'down'),
                        (240, 230, 'idle', 'down'), (430, 290, 'cry', 'down'), (470, 280, 'talk', 'left'), (62, 140, 'walk', 'right')):
        P(vill(), an, d, x, y, vx=(0.8 if an == 'walk' else 0))
    for x, y in ((330, 240), (346, 236), (180, 230)): actors.append(Actor(('chicken', rnd.choice(['laterite', 'blanc', 'paille'])), rnd.choice(['peck', 'walk']), rnd.choice(['left', 'right']), x, y, kind='animal'))
    actors.append(Actor(('duck', 'blanc'), 'walk', 'right', 120, 186, vx=0.5, kind='animal'))
    actors.append(Actor(('dog', 'peau1'), 'sit', 'down', 260, 150, kind='animal'))
    actors.append(Actor(('cat', 'paille'), 'sit', 'left', 312, 136, kind='animal'))
    render_demo(bg, actors, path)
    return npp


if __name__ == '__main__':
    os.makedirs('/home/claude/fady/lot4/out/demos', exist_ok=True)
    print('market', market('/home/claude/fady/lot4/out/demos/demo_market.gif'))
    print('crossroads', crossroads('/home/claude/fady/lot4/out/demos/demo_crossroads.gif'))
    print('village', village('/home/claude/fady/lot4/out/demos/demo_village.gif'))
