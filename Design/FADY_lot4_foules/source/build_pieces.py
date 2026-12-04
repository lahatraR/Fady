import sys, os, json, time
sys.path.insert(0, '/home/claude/fady/lot4'); sys.path.insert(0, '/home/claude/fady/lot1'); sys.path.insert(0, '/home/claude/fady/lot3')
from multiprocessing import Pool
from PIL import Image
import anim4 as A, sprite, render
OUT = '/home/claude/fady/lot4/out/modular_animated'
GEOS = [('adult', 'slim'), ('adult', 'regular'), ('adult', 'broad'), ('teen', 'slim'), ('child', 'regular'), ('kid', 'regular'), ('elder', 'slim')]
DIRS = ['down', 'left', 'right', 'up']
def gname(a, b): return f'{a}_{b}' if a == 'adult' else a
def anims_for(age):
    lst = [(n, f, fps, l, lab) for n, f, fps, l, lab in A.CORE]
    if age in ('child', 'kid'): lst += A.KIDS
    else: lst += [(n, f, fps, l, lab) for n, f, fps, l, lab, _ in A.CARRY] + A.WORK
    return lst
ACC = [a for a in sprite.ACCESSORIES if a not in A.HAND_ITEMS]
def pieces():
    P = [('body', f'body_skin{i+1}', dict(skin=s), ['shadow', 'body']) for i, s in enumerate(['peau1', 'peau2', 'peau3', 'peau4'])]
    P += [('hair', f'hair_{h}', dict(skin='peau3', hair=h, scarf_col='gris'), ['hair']) for h in sprite.HAIR_STYLES]
    P += [('top', f'top_{t}', dict(top=(t, 'gris', 'blanc')), ['top']) for t in sprite.TOPS]
    P += [('bottom', f'bottom_{b}', dict(bottom=(b, 'gris', 'cendre')), ['bottom']) for b in sprite.BOTTOMS]
    P += [('shoes', f'shoes_{s}', dict(shoes=(s, 'blanc')), ['shoes']) for s in sprite.SHOES[1:]]
    for a in ACC:
        P.append(('accessory', f'acc_{a}', dict(acc=[(a, 'gris', 'ocre')]), ['over', 'hair', 'head', 'top']))
        P.append(('accessory', f'acc_{a}_back', dict(acc=[(a, 'gris', 'ocre')]), ['back']))
    P.append(('props', 'props_tools', dict(), ['hand']))
    return P
def job(args):
    (age, bd), (fam, name, extra, layers) = args
    gn = gname(age, bd); lst = anims_for(age)
    rows = []; empty = True
    for n, f, fps, l, lab in lst:
        for d in DIRS:
            row = []
            for p in f(d in ('left', 'right')):
                spec = dict(age=age, build=bd, **extra)
                if fam == 'accessory':  # le calque 'top' ne sert qu'au lamba-collier ; on ne garde que les pixels de l'accessoire
                    pass
                fin, _ = A.compose_layers(spec, d, p)
                g = [[None] * 32 for _ in range(32)]
                for k in layers:
                    if fam == 'accessory' and k == 'top': continue
                    for y in range(32):
                        for x in range(32):
                            v = fin[k][y][x]
                            if v and not (fam != 'body' and v == 'SHADOW'):
                                # contour : garder seulement s'il entoure un pixel de ce calque (déjà fait dans compose_layers)
                                g[y][x] = v
                if any(any(r) for r in g): empty = False
                row.append(g)
            rows.append(row)
    if empty: return None
    im = Image.new('RGBA', (8 * 32, len(rows) * 32))
    for j, r in enumerate(rows):
        for i, g in enumerate(r): im.alpha_composite(render.grid_to_img(g), (i * 32, j * 32))
    d_ = f'{OUT}/{gn}/{fam}'; os.makedirs(d_, exist_ok=True)
    im.save(f'{d_}/{name}_{gn}_atlas.png')
    return f'{gn}/{fam}/{name}_{gn}_atlas.png'
if __name__ == '__main__':
    t = time.time()
    tasks = [(g, p) for g in GEOS for p in pieces()]
    with Pool(2) as pool:
        res = pool.map(job, tasks, chunksize=4)
    for age, bd in GEOS:
        gn = gname(age, bd); rows = {}; r = 0
        lst = anims_for(age); meta = {}
        for n, f, fps, l, lab in lst:
            nfr = len(f(False))
            meta[n] = dict(label=lab, fps=fps, loop=l, frames=nfr, rows={d: r + i for i, d in enumerate(DIRS)}); r += 4
        json.dump(dict(template=gn, cell=[32, 32], anchor=[16, 29], columns=8, animations=meta,
                       layer_order=['acc_*_back', 'body_skin*', 'bottom_*', 'shoes_*', 'top_*', 'acc_*', 'hair_*', 'props_tools']),
                  open(f'{OUT}/{gn}/{gn}_animations.json', 'w'), ensure_ascii=False, indent=1)
    print('atlases', sum(1 for x in res if x), 'sec', round(time.time() - t))
