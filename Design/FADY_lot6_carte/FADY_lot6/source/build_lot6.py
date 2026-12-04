"""Exporte le lot 6 : carte de Madagascar."""
import os, json, math
from mapgen import *
OUT = '/home/claude/fady/lot6/out/FADY_lot6'
def mk(p): os.makedirs(p, exist_ok=True); return p
X2 = lambda im: im.resize((im.size[0] * 2, im.size[1] * 2), Image.NEAREST)

def svg(im, path):
    a = np.array(im); h, w = a.shape[:2]; rects = []
    for y in range(h):
        x = 0
        while x < w:
            p = tuple(a[y, x])
            if p[3] == 0: x += 1; continue
            x0 = x
            while x < w and tuple(a[y, x]) == p: x += 1
            rects.append(f'<rect x="{x0}" y="{y}" width="{x - x0}" height="1" fill="#{p[0]:02X}{p[1]:02X}{p[2]:02X}"/>')
    open(path, 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w * 2}" height="{h * 2}" viewBox="0 0 {w} {h}" shape-rendering="crispEdges">{"".join(rects)}</svg>')

R = load_regions(); META = {'source': 'Natural Earth 10m admin-1, rivières et lacs (domaine public)', 'sizes': {}}
pmap = {n: i for i, n in enumerate(PROV.values())}; PG = np.array([0] + [pmap[R[n]['prov']] + 1 for n in ORDER])
SETS = {}
for k, tag in ((1, 'map'), (2, 'map_zoom')):
    pj = Proj(k); d = mk(f'{OUT}/{tag}'); S = pj.W * 2
    base, idx, land, h = base_map(R, pj); pts = label_points(R, pj, idx)
    L = {}
    L['base'] = base
    L['regions_borders'] = borders(idx, pj, np.arange(24), 'encre', 1)
    L['provinces_borders'] = borders(idx, pj, PG, 'fady', k)
    L['provinces_names'] = province_labels(R, pj, idx)
    L['roads'], paths = roads_layer(pj)
    L['cities_dots'], _, _ = cities_layer(pj)
    pre = number_boxes(pts) if k == 1 else ()
    names, badges, regl, cpos = place_all(R, pj, idx, pts, paths, 1 if k == 1 else 3, with_regions=(k == 2), with_roads=(k == 2), pre=pre)
    L['cities_names'] = names
    if k == 1: L['regions_numbers'] = region_numbers(R, pj, pts); L['regions_legend'] = legend(R, pj)
    else: L['regions_names'] = regl; L['roads_numbers'] = badges
    for nm, im in L.items():
        X2(im).save(f'{d}/{tag}_{nm}.png')
        if nm != 'base' or k == 1: svg(im, f'{d}/{tag}_{nm}.svg')
    # états des régions
    sd = mk(f'{d}/region_states'); st = {}
    for i, n in enumerate(ORDER):
        U, Dd, N, (x0, y0) = state_overlays(idx, pj, i, pts[n]); sl = SLUG(n)
        for s_, im in (('unknown', U), ('discovered', Dd), ('named', N)): X2(im).save(f'{sd}/{tag}_{sl}_{s_}.png')
        st[n] = dict(slug=sl, province=R[n]['prov'], offset=[x0 * 2, y0 * 2], size=[U.size[0] * 2, U.size[1] * 2], label=[pts[n][0] * 2, pts[n][1] * 2], approx=R[n].get('approx', False))
    # taxi-brousse
    td = mk(f'{d}/taxi_brousse')
    for f in (0, 1):
        ic = taxi_icon(k, f); X2(ic).save(f'{td}/{tag}_taxi_brousse_right_{f}.png'); X2(ic.transpose(Image.FLIP_LEFT_RIGHT)).save(f'{td}/{tag}_taxi_brousse_left_{f}.png')
    META['sizes'][tag] = dict(size=[S, pj.H * 2], native=[pj.W, pj.H], layers=list(L), regions=st,
                              roads={n: [[x * 2, y * 2] for x, y in p] for n, p in paths.items()},
                              cities={c: dict(xy=[x * 2, y * 2], rank=r) for c, (x, y, r) in cpos.items()},
                              projection=dict(lon0=46.85, px_per_deg_lat=pj.sy * 2, px_per_deg_lon=pj.sx * 2, x_center=S / 2, y_at_lat_minus_11_9=10 * k * 2))
    SETS[tag] = (pj, L, idx, pts, paths)
    print(tag, flush=True)
json.dump(META, open(f'{OUT}/map_data.json', 'w'), ensure_ascii=False, indent=1)

# ─── aperçus et démo ───
pv = mk('/home/claude/fady/lot6/out/preview')
def stack(L, names):
    o = L['base'].copy()
    for n in names: o.alpha_composite(L[n])
    return o
pj, L, idx, pts, paths = SETS['map']
X2(stack(L, ['roads', 'regions_borders', 'provinces_borders', 'cities_dots', 'regions_numbers', 'regions_legend', 'cities_names'])).save(f'{pv}/full_regions.png')
X2(stack(L, ['roads', 'provinces_borders', 'cities_dots', 'provinces_names'])).save(f'{pv}/full_provinces.png')
pz, LZ, idxz, ptsz, pathsz = SETS['map_zoom']
z = stack(LZ, ['roads', 'regions_borders', 'provinces_borders', 'cities_dots', 'regions_names', 'cities_names', 'roads_numbers'])
z.crop((400, 170, 976, 494)).resize((1152, 648), Image.NEAREST).save(f'{pv}/zoom_center.png')
# démo : le taxi-brousse sur la RN2, Atsinanana se dévoile à l'arrivée
STATE = {n: 'unknown' for n in ORDER}; STATE.update({'Analamanga': 'named', 'Itasy': 'discovered', 'Vakinankaratra': 'discovered', 'Alaotra-Mangoro': 'discovered'})
OV = {n: state_overlays(idx, pj, i, pts[n]) for i, n in enumerate(ORDER)}
def frame_bg(state):
    o = L['base'].copy(); o.alpha_composite(L['roads'])
    for n in ORDER:
        U, Dd, N, off = OV[n]; o.alpha_composite({'unknown': U, 'discovered': Dd, 'named': N}[state[n]], off)
    for n in ('regions_borders', 'provinces_borders', 'cities_dots', 'cities_names'): o.alpha_composite(L[n])
    return o
route = paths['RN2']; segs = [(route[i], route[i + 1]) for i in range(len(route) - 1)]; tot = sum(math.dist(a, b) for a, b in segs)
frames = []; bgA = frame_bg(STATE); st2 = dict(STATE); st2['Atsinanana'] = 'discovered'; bgB = frame_bg(st2)
N_ = 48
for f in range(N_ + 12):
    t = min(f, N_) / N_ * tot; acc = 0
    for a, b in segs:
        L_ = math.dist(a, b)
        if acc + L_ >= t: u = (t - acc) / L_; x, y = a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u; break
        acc += L_
    else: x, y = route[-1]
    idx_at = idx[int(y), int(x)]; arrived = ORDER[idx_at - 1] == 'Atsinanana' if idx_at else False
    o = (bgB if arrived or f >= N_ else bgA).copy()
    ic = taxi_icon(1, f % 2); o.alpha_composite(ic, (int(x) - 6, int(y) - 9))
    frames.append(o.crop((150, 80, 438, 242)))
fr = [X2(X2(f)).convert('RGB') for f in frames]
pal = fr[-1].quantize(colors=255, method=Image.MEDIANCUT); q = [f.quantize(palette=pal, dither=Image.NONE) for f in fr]
q[0].save(f'{pv}/taxi_rn2.gif', save_all=True, append_images=q[1:], duration=[120] * N_ + [1000] + [120] * 11, loop=0)
q[0].save(f'{OUT}/demo_taxi_rn2.gif', save_all=True, append_images=q[1:], duration=[120] * N_ + [1000] + [120] * 11, loop=0)
# planche des 3 états (Analamanga, Atsinanana, Haute Matsiatra) sur la carte zoom
sh_ = Image.new('RGBA', (1152, 648), C('creme'))
for j, n in enumerate(('Atsinanana', 'Haute Matsiatra')):
    i = ORDER.index(n); U, Dd, N, off = state_overlays(idxz, pz, i, ptsz[n])
    for c_, ov in enumerate((U, Dd, N)):
        o = LZ['base'].copy(); o.alpha_composite(LZ['roads']); o.alpha_composite(ov, off); o.alpha_composite(LZ['regions_borders'])
        cx, cy = ptsz[n]; box = (cx - 64, cy - 54, cx + 64, cy + 54)
        sh_.alpha_composite(X2(o.crop(box)) if False else o.crop(box).resize((352, 297), Image.NEAREST), (16 + c_ * 384, 16 + j * 316))
sh_.convert('RGB').save(f'{pv}/states.png')
print('done')
