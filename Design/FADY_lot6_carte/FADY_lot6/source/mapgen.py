"""FADY lot 6 — carte de Madagascar en pixel art.
Contours : Natural Earth 10m admin-1 (domaine public). Relief : stylisé (pas de MNT)."""
import sys, json, math, random
sys.path.insert(0, '/home/claude/fady/lot1'); sys.path.insert(0, '/home/claude/fady/lot6')
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from shapely.geometry import shape, LineString, Polygon, MultiPolygon
from shapely.ops import split, unary_union
from pal28 import P, SHADE, LIGHT, hx
import font35

D = '/home/claude/fady/lot6'
def C(k, a=255): return hx(k) + (a,)
def sh(k): return SHADE.get(k, k)
def li(k): return LIGHT.get(k, k)

PROV = {'T': 'Antananarivo', 'D': 'Antsiranana', 'F': 'Fianarantsoa', 'M': 'Mahajanga', 'A': 'Toamasina', 'U': 'Toliara'}
SLUG = lambda s: s.lower().replace("'", '').replace(' ', '_').replace('-', '_')

# ───────── régions ─────────
def load_regions():
    fc = json.load(open(f'{D}/mdg_a1.json')); R = {}
    for f in fc['features']:
        p = f['properties']; g = shape(f['geometry']).buffer(0)
        R[p['name']] = dict(geom=g, prov=PROV[p['iso_3166_2'][-1]])
    # Natural Earth a encore « Vatovavy-Fitovinany » (une seule région jusqu'en 2021).
    # Séparation APPROXIMATIVE : ligne tracée à la main entre les districts de Mananjary/Ifanadiana (Vatovavy)
    # et Manakara/Ikongo (Fitovinany). À remplacer par la limite OSM.
    vf = R.pop('Vatovavy-Fitovinany'); cut = LineString([(46.6, -21.50), (47.4, -21.58), (48.0, -21.66), (48.9, -21.80)])
    parts = sorted(split(vf['geom'], cut).geoms, key=lambda g: -g.centroid.y)
    R['Vatovavy'] = dict(geom=unary_union(parts[:1]), prov='Fianarantsoa', approx=True)
    R['Fitovinany'] = dict(geom=unary_union(parts[1:]), prov='Fianarantsoa', approx=True)
    return R

ORDER = ['Analamanga', 'Bongolava', 'Itasy', 'Vakinankaratra', 'Diana', 'Sava', "Amoron'i Mania", 'Atsimo-Atsinanana', 'Haute Matsiatra',
         'Ihorombe', 'Vatovavy', 'Fitovinany', 'Betsiboka', 'Boeny', 'Melaky', 'Sofia', 'Alaotra-Mangoro', 'Analanjirofo', 'Atsinanana',
         'Androy', 'Anosy', 'Atsimo-Andrefana', 'Menabe']

# ───────── villes, routes ─────────
CITIES = {  # lon, lat ; rang 1 = chef-lieu de province
    'Antananarivo': (47.52, -18.91, 1), 'Toamasina': (49.40, -18.15, 1), 'Mahajanga': (46.32, -15.72, 1), 'Antsiranana': (49.29, -12.28, 1),
    'Fianarantsoa': (47.09, -21.45, 1), 'Toliara': (43.67, -23.35, 1),
    'Antsirabe': (47.03, -19.87, 2), 'Ambositra': (47.24, -20.53, 2), 'Ihosy': (46.12, -22.40, 2), 'Ranohira': (45.41, -22.55, 3),
    'Moramanga': (48.23, -18.95, 2), 'Brickaville': (49.07, -18.82, 3), 'Morondava': (44.28, -20.28, 2), 'Miandrivazo': (45.47, -19.52, 3),
    'Maevatanana': (46.83, -16.95, 3), 'Antsohihy': (47.99, -14.88, 2), 'Ambanja': (48.45, -13.68, 3), 'Sambava': (50.17, -14.27, 2),
    'Manakara': (48.01, -22.15, 2), 'Mananjary': (48.34, -21.23, 2), 'Farafangana': (47.83, -22.82, 3), 'Taolagnaro': (46.98, -25.03, 2),
    'Ambovombe': (46.08, -25.17, 3), 'Ambatondrazaka': (48.42, -17.83, 2), 'Fenoarivo Atsinanana': (49.41, -17.38, 3),
    'Maintirano': (44.03, -18.06, 3), 'Tsiroanomandidy': (46.05, -18.77, 3), 'Miarinarivo': (46.90, -18.96, 3),
}
# tracés SCHÉMATIQUES par étapes (pas un relevé routier)
ROADS = {
    'RN7': [(47.52, -18.91), (47.24, -19.30), (47.03, -19.87), (47.24, -20.53), (47.09, -21.45), (46.55, -21.95), (46.12, -22.40), (45.41, -22.55), (44.53, -22.91), (43.67, -23.35)],
    'RN2': [(47.52, -18.91), (47.85, -18.90), (48.23, -18.95), (48.70, -18.90), (49.07, -18.82), (49.30, -18.45), (49.40, -18.15)],
    'RN4': [(47.52, -18.91), (47.12, -18.32), (46.83, -16.95), (47.16, -16.43), (46.70, -16.00), (46.32, -15.72)],
    'RN6': [(47.16, -16.43), (47.60, -15.60), (47.99, -14.88), (48.45, -13.68), (49.10, -12.95), (49.29, -12.28)],
    'RN1': [(47.52, -18.91), (46.90, -18.96), (46.05, -18.77)],
    'RN34': [(47.03, -19.87), (46.30, -19.80), (45.47, -19.52)],
    'RN35': [(45.47, -19.52), (45.60, -20.33), (44.90, -20.40), (44.28, -20.28)],
    'RN25': [(47.09, -21.45), (47.45, -21.26), (47.95, -21.40), (48.34, -21.23)],
    'RN12': [(47.95, -21.40), (48.01, -22.15), (47.83, -22.82)],
    'RN13': [(46.12, -22.40), (46.30, -23.50), (46.10, -24.50), (46.08, -25.17), (46.98, -25.03)],
    'RN44': [(48.23, -18.95), (48.35, -18.40), (48.42, -17.83)],
    'RN5': [(49.40, -18.15), (49.41, -17.38), (49.58, -16.92)],
}
MASSIFS = [(49.0, -14.0, .45, .45, 'Tsaratanana'), (47.2, -19.35, .35, .35, 'Ankaratra'), (46.95, -22.15, .3, .4, 'Andringitra'),
           (45.3, -22.5, .35, .18, 'Isalo'), (49.15, -12.6, .22, .3, 'Ambre'), (45.2, -21.2, .35, .14, 'Makay')]
TSINGY = [(44.75, -18.7), (49.1, -12.95)]


class Proj:
    """576×324 en natif pour la carte normale (×2 → 1152×648), k=2 pour la version zoom (natif 1152×648, ×2 → 2304×1296)."""
    def __init__(s, k):
        s.k = k; s.W, s.H = 576 * k, 324 * k; s.sy = 22.1 * k; s.sx = s.sy * math.cos(math.radians(18.8))
    def __call__(s, lon, lat): return (s.W / 2 + (lon - 46.85) * s.sx, 10 * s.k + (-11.9 - lat) * s.sy)
    def inv(s, x, y): return 46.85 + (x - s.W / 2) / s.sx, -11.9 - (y - 10 * s.k) / s.sy


def polys(g): return list(g.geoms) if isinstance(g, MultiPolygon) else [g]


def raster_regions(R, pj):
    idx = Image.new('I', (pj.W, pj.H), 0); d = ImageDraw.Draw(idx)
    for i, n in enumerate(ORDER):
        for p in polys(R[n]['geom']):
            d.polygon([pj(x, y) for x, y in p.exterior.coords], fill=i + 1)
    return np.array(idx)


def spine(lat):
    pts = [(-12, 49.2), (-13, 48.9), (-14, 49.0), (-15, 48.6), (-17, 47.9), (-18.9, 47.4), (-20, 47.1), (-21.5, 47.0), (-22.3, 46.8), (-23.5, 46.3), (-24.6, 46.7), (-26, 46.7)]
    for (a, x0), (b, x1) in zip(pts, pts[1:]):
        if b <= lat <= a: return x0 + (x1 - x0) * (a - lat) / (a - b)
    return 46.7


def heightfield(pj, land):
    yy, xx = np.mgrid[0:pj.H, 0:pj.W]; lon, lat = pj.inv(xx, yy)
    sp = np.vectorize(spine)(lat[:, 0])[:, None] * np.ones((1, pj.W))
    dx = lon - sp; w = np.where(dx < 0, 1.7, .75)
    h = np.exp(-(dx / w) ** 2)
    lf = np.clip(1 - (np.abs(lat + 18.5) - 4.5) / 3, .35, 1); h *= lf
    for mx, my, r, a, _ in MASSIFS: h += a * np.exp(-(((lon - mx) / r) ** 2 + ((lat - my) / r) ** 2))
    rng = np.random.RandomState(4); n = ndimage.gaussian_filter(rng.rand(pj.H, pj.W), 3 * pj.k) - .5; h += n * .35
    dist = ndimage.distance_transform_edt(land); h *= np.clip(dist / (7 * pj.k), 0, 1)
    dry = np.maximum(np.clip(-dx / 2.4, 0, 1), np.clip((-lat - 22.6) / 1.4, 0, 1)) * np.clip((dist - 2 * pj.k) / (2 * pj.k), .3, 1)
    dry = np.where((dx > .25) & (lat > -24.3), 0, dry)
    return h * land, dry, lon, lat, dist


def base_map(R, pj, seed=1):
    rng = random.Random(seed); idx = raster_regions(R, pj); land = idx > 0
    h, dry, lon, lat, dist = heightfield(pj, land)
    sea_d = ndimage.distance_transform_edt(~land)
    img = np.zeros((pj.H, pj.W, 4), np.uint8)
    def put(mask, k): img[mask] = C(k)
    # mer
    put(~land, 'eau'); deep = (~land) & (sea_d > 60 * pj.k); put(deep & (((np.indices(land.shape).sum(0)) % 2) == 0), sh('eau'))
    put(deep & (sea_d > 110 * pj.k), sh('eau'))
    put((~land) & (sea_d <= 3 * pj.k), 'ciel'); put((~land) & (sea_d <= 1), li('ciel') if li('ciel') != 'ciel' else 'blanc')
    # bandes de relief
    b = np.digitize(h, [.14, .38, .66, 1.3])
    wet = dry < .45
    tab = {0: ('riz', 'paille'), 1: ('riz', 'taxi'), 2: ('foret', 'eucalyptus'), 3: ('terre', 'terre'), 4: ('gris', 'gris')}
    for k_, (kw, kd) in tab.items():
        put(land & (b == k_) & wet, kw); put(land & (b == k_) & ~wet, kd)
    # ombrage (lumière du nord-ouest), tramé
    gy, gx = np.gradient(ndimage.gaussian_filter(h, 1.2 * pj.k)); s = (gx + gy) * 22 * pj.k
    chk = (np.indices(land.shape).sum(0) % 2) == 0
    out = img.copy()
    for y, x in zip(*np.where(land & ((s > .35) | ((s > .15) & chk)))):
        out[y, x] = shade_px(img[y, x], -1)
    for y, x in zip(*np.where(land & ((s < -.35) | ((s < -.15) & chk)))):
        out[y, x] = shade_px(img[y, x], 1)
    img = out
    im = Image.fromarray(img, 'RGBA'); d = ImageDraw.Draw(im)
    # forêts : ceinture humide de l'Est, forêts sèches de l'Ouest, forêt épineuse du Sud
    for _ in range(int(2600 * pj.k * pj.k)):
        x, y = rng.randrange(pj.W), rng.randrange(pj.H)
        if not land[y, x]: continue
        dx = lon[y, x] - spine(lat[y, x])
        if .15 < dx < 1.3 and .08 < h[y, x] < .7 and lat[y, x] > -24.8 and dist[y, x] > 2 * pj.k:
            tuft(d, x, y, 'profond', 'foret', pj.k)
        elif lat[y, x] < -23.2 and dry[y, x] > .6 and rng.random() < .55:
            d.point((x, y), fill=C('eucalyptus')); d.point((x, y - 1), fill=C(sh('eucalyptus')))
    for cx, cy, r in ((44.6, -20.1, .45), (46.9, -16.3, .35), (44.8, -18.9, .4), (45.3, -16.1, .3)):
        for _ in range(int(140 * pj.k * pj.k)):
            a, rr = rng.random() * 6.3, r * math.sqrt(rng.random()); x, y = pj(cx + rr * math.cos(a), cy + rr * math.sin(a) * .8)
            if 0 <= int(y) < pj.H and 0 <= int(x) < pj.W and land[int(y), int(x)]: tuft(d, int(x), int(y), sh('eucalyptus'), 'eucalyptus', pj.k)
    # mangroves (côte Ouest)
    for y, x in zip(*np.where(land & (dist <= 1.5))):
        if lon[y, x] < 46.5 and -23 < lat[y, x] < -14.5 and rng.random() < .35: d.point((x, y), fill=C('profond'))
    # sommets et tsingy
    for mx, my, r, a, nm in MASSIFS:
        if a < .25: continue
        x, y = pj(mx, my); peak(d, int(x), int(y), pj.k)
    for tx, ty in TSINGY:
        x, y = pj(tx, ty)
        for i in range(5): xx = int(x) + (i - 2) * 2 * pj.k; d.line([(xx, int(y) + 2 * pj.k), (xx, int(y) - (2 + i % 2 * 2) * pj.k)], fill=C('gris'), width=1)
    # fleuves et lacs
    for f in json.load(open(f'{D}/mdg_ne_10m_rivers_lake_centerlines.json'))['features']:
        g = shape(f['geometry'])
        for ln in (g.geoms if hasattr(g, 'geoms') else [g]): d.line([pj(*c) for c in ln.coords], fill=C('eau'), width=1)
    for f in json.load(open(f'{D}/mdg_ne_10m_lakes.json'))['features']:
        for p in polys(shape(f['geometry'])): d.polygon([pj(*c) for c in p.exterior.coords], fill=C('eau'), outline=C(sh('eau')))
    x, y = pj(46.78, -19.07); d.ellipse((x - 2 * pj.k, y - 1 * pj.k, x + 2 * pj.k, y + 1 * pj.k), fill=C('eau'))   # Itasy
    # trait de côte
    a = np.array(im)
    coast = (~land) & ndimage.binary_dilation(land); a[coast] = C('encre')
    # rose des vents
    im = Image.fromarray(a, 'RGBA'); compass(ImageDraw.Draw(im), int(pj.W * .93), int(pj.H * .86), pj.k)
    return im, idx, land, h


def shade_px(rgba, direction):
    hexs = '#%02X%02X%02X' % tuple(int(v) for v in rgba[:3]); key = next((k for k, v in P.items() if v.upper() == hexs), None)
    if key is None: return rgba
    k2 = sh(key) if direction > 0 else li(key)
    return np.array(C(k2), np.uint8)


def tuft(d, x, y, dark, light, k):
    if k == 1: d.point((x, y), fill=C(dark)); d.point((x, y - 1), fill=C(light))
    else: d.rectangle((x - 1, y, x + 1, y + 1), fill=C(dark)); d.rectangle((x - 1, y - 1, x, y - 1), fill=C(light)); d.point((x, y - 2), fill=C(light))


def peak(d, x, y, k):
    s = 3 * k; d.polygon([(x - s, y + s // 2), (x, y - s), (x + s, y + s // 2)], fill=C('gris')); d.polygon([(x, y - s), (x + s, y + s // 2), (x, y + s // 2)], fill=C('cendre'))
    d.polygon([(x - k, y - s + 2 * k), (x, y - s), (x + k, y - s + 2 * k)], fill=C('blanc'))


def compass(d, x, y, k):
    r = 9 * k
    d.polygon([(x, y - r), (x + 2 * k, y), (x, y + r), (x - 2 * k, y)], fill=C('creme'), outline=C('encre'))
    d.polygon([(x - r, y), (x, y - 2 * k), (x + r, y), (x, y + 2 * k)], fill=C('creme'), outline=C('encre'))
    d.polygon([(x, y - r), (x + 2 * k, y), (x - 2 * k, y)], fill=C('fady'))
    font35.draw(d, x - 1 * k, y - r - 7 * k, 'N', C('creme'), k, C('encre'))


# ───────── calques ─────────
def borders(idx, pj, groups, col, width):
    a = np.zeros((pj.H, pj.W, 4), np.uint8); g = groups[idx]
    diff = np.zeros(idx.shape, bool)
    for dy, dx in ((0, 1), (1, 0)):
        s = np.roll(g, -1, axis=(0 if dy else 1)); m = (g != s) & (idx > 0) & (np.roll(idx, -1, axis=(0 if dy else 1)) > 0); diff |= m
    if width > 1: diff = ndimage.binary_dilation(diff, iterations=width - 1) & (idx > 0)
    a[diff] = C(col); return Image.fromarray(a, 'RGBA')


def state_overlays(idx, pj, i, label_xy, seed=0):
    """Les 3 états d'une région, recadrés : (img_unknown, img_discovered, img_named, (x0,y0))."""
    m = idx == i + 1; ys, xs = np.where(m); x0, x1, y0, y1 = xs.min() - 2, xs.max() + 3, ys.min() - 2, ys.max() + 3
    mm = m[y0:y1, x0:x1]; h, w = mm.shape; inner = mm & ~ndimage.binary_erosion(mm)
    yy, xx = np.indices(mm.shape)
    u = np.zeros((h, w, 4), np.uint8)       # inconnue : parchemin tramé, le relief est caché
    u[mm] = C('creme'); u[mm & (((xx + yy) % 2) == 0) & (((xx // 2 + yy) % 3) == 0)] = C('paille')
    u[mm & ((((xx * 7 + yy * 3) % 23) == 0))] = C('paille')
    u[inner] = C('cendre')
    dsc = np.zeros((h, w, 4), np.uint8); dsc[inner] = C('creme')      # découverte : liseré clair
    nm = np.zeros((h, w, 4), np.uint8)                                # tous les fady nommés : liseré ocre + graines
    ring = mm & ~ndimage.binary_erosion(mm, iterations=2 * pj.k); nm[ring] = C('ocre'); nm[inner] = C(sh('ocre'))
    U, Dd, N = (Image.fromarray(x, 'RGBA') for x in (u, dsc, nm))
    lx, ly = label_xy; seeds(ImageDraw.Draw(N), int(lx - x0), int(ly - y0) - 8 * pj.k, pj.k)
    return U, Dd, N, (int(x0), int(y0))


def seeds(d, x, y, k):
    for dx in (-3, 3):
        cx = x + dx * k; d.ellipse((cx - 2 * k, y - 2 * k - k // 2, cx + 2 * k, y + 2 * k), fill=C('fady'), outline=C('encre'))
        d.point((cx - k, y - k), fill=C(li('fady')))


LABEL_NUDGE = {'Analamanga': (4, 0), 'Itasy': (-6, 4), 'Bongolava': (-4, -4), 'Vakinankaratra': (0, 4), "Amoron'i Mania": (-6, 0), 'Haute Matsiatra': (-14, 0),
               'Vatovavy': (4, -2), 'Fitovinany': (2, 2), 'Atsimo-Atsinanana': (6, 0), 'Alaotra-Mangoro': (0, 0), 'Atsinanana': (6, 6), 'Analanjirofo': (6, 0),
               'Diana': (-6, 6), 'Sava': (2, 0), 'Ihorombe': (0, 0), 'Anosy': (4, 0), 'Androy': (0, 4), 'Betsiboka': (0, 0)}
SHORT = {'Atsimo-Atsinanana': ['ATSIMO-', 'ATSINANANA'], 'Atsimo-Andrefana': ['ATSIMO-', 'ANDREFANA'], 'Alaotra-Mangoro': ['ALAOTRA-', 'MANGORO'],
         "Amoron'i Mania": ["AMORON'I", 'MANIA'], 'Haute Matsiatra': ['HAUTE', 'MATSIATRA'], 'Vakinankaratra': ['VAKINAN-', 'KARATRA']}


def label_points(R, pj, idx):
    out = {}
    for i, n in enumerate(ORDER):
        m = idx == i + 1; dist = ndimage.distance_transform_edt(m)
        y, x = np.unravel_index(np.argmax(dist), dist.shape); nx, ny = LABEL_NUDGE.get(n, (0, 0))
        out[n] = (int(x + nx * pj.k), int(y + ny * pj.k))
    return out


def text_block(d, cx, cy, lines, col, s, outline):
    hgt = len(lines) * 6 * s
    for j, t in enumerate(lines): font35.draw(d, int(cx - font35.width(t, s) / 2), int(cy - hgt / 2 + j * 6 * s), t, col, s, outline)


def region_labels(R, pj, pts):
    im = Image.new('RGBA', (pj.W, pj.H)); d = ImageDraw.Draw(im)
    for n in ORDER:
        x, y = pts[n]; text_block(d, x, y, SHORT.get(n, [n.upper()]), C('creme'), 1, C('encre'))
    return im


def province_labels(R, pj, idx):
    im = Image.new('RGBA', (pj.W, pj.H)); d = ImageDraw.Draw(im); s = 2 if pj.k == 1 else 3
    pg = {}
    for i, n in enumerate(ORDER): pg.setdefault(R[n]['prov'], []).append(i + 1)
    NUD = {'Antananarivo': (0, 0), 'Toliara': (-6, -14), 'Fianarantsoa': (8, 0), 'Toamasina': (6, -6), 'Mahajanga': (-4, 4), 'Antsiranana': (-2, 0)}
    for p, ids in pg.items():
        m = np.isin(idx, ids); dist = ndimage.distance_transform_edt(m); y, x = np.unravel_index(np.argmax(dist), dist.shape)
        nx, ny = NUD[p]; text_block(d, x + nx * pj.k, y + ny * pj.k, [p.upper()], C('ocre'), s, C('encre'))
    return im


def roads_layer(pj):
    im = Image.new('RGBA', (pj.W, pj.H)); d = ImageDraw.Draw(im); paths = {}
    for nm, pts in ROADS.items():
        xy = [pj(*p) for p in pts]; paths[nm] = [(round(x, 1), round(y, 1)) for x, y in xy]
        d.line(xy, fill=C('encre'), width=3 if pj.k > 1 else 2, joint='curve'); d.line(xy, fill=C('jaune'), width=1, joint='curve')
    return im, paths


def road_numbers(pj, paths):
    im = Image.new('RGBA', (pj.W, pj.H)); d = ImageDraw.Draw(im)
    AT = {'RN7': 4, 'RN2': 3, 'RN4': 2, 'RN6': 3, 'RN1': 1, 'RN34': 1, 'RN35': 2, 'RN25': 1, 'RN12': 1, 'RN13': 2, 'RN44': 1, 'RN5': 1}
    for nm, xy in paths.items():
        x, y = xy[AT[nm]]; t = nm; w = font35.width(t) + 4
        d.rectangle((x - w // 2, y - 4, x + w // 2, y + 4), fill=C('fady'), outline=C('creme')); font35.draw(d, int(x - w // 2 + 2), int(y - 2), t, C('creme'))
    return im


def cities_layer(pj):
    dots = Image.new('RGBA', (pj.W, pj.H)); names = Image.new('RGBA', (pj.W, pj.H)); d = ImageDraw.Draw(dots); n = ImageDraw.Draw(names); pos = {}
    SIDE = {'Toamasina': 'r', 'Antsiranana': 'r', 'Mahajanga': 'l', 'Toliara': 'l', 'Morondava': 'l', 'Maintirano': 'l', 'Sambava': 'r', 'Manakara': 'r',
            'Mananjary': 'r', 'Farafangana': 'r', 'Taolagnaro': 'r', 'Brickaville': 'r', 'Fenoarivo Atsinanana': 'r', 'Ambovombe': 'l', 'Antananarivo': 'r'}
    for c_, (lon, lat, rank) in CITIES.items():
        x, y = pj(lon, lat); x, y = int(x), int(y); pos[c_] = (x, y, rank)
        r = (2 if rank == 1 else 1) * pj.k
        if rank == 1: d.rectangle((x - r, y - r, x + r, y + r), fill=C('creme'), outline=C('encre')); d.point((x, y), fill=C('fady'))
        else: d.ellipse((x - r - 1, y - r - 1, x + r + 1, y + r + 1), fill=C('encre')); d.ellipse((x - r, y - r, x + r, y + r), fill=C('creme'))
        if rank <= (2 if pj.k == 1 else 3):
            t = c_.upper().replace('FENOARIVO ATSINANANA', 'FENOARIVO'); w = font35.width(t)
            side = SIDE.get(c_, 'r' if lon > 46.9 else 'l')
            tx = x + 4 * pj.k if side == 'r' else x - 4 * pj.k - w
            font35.draw(n, tx, y - 2, t, C('blanc') if rank == 1 else C('creme'), 1, C('encre'))
    return dots, names, pos


def taxi_icon(k, frame=0):
    """Taxi-brousse vu de profil, tourné vers la droite. 2 images (rebond)."""
    w, h = 13 * k, 10 * k; im = Image.new('RGBA', (w, h)); d = ImageDraw.Draw(im); dy = 0 if frame == 0 else -k
    def R_(x0, y0, x1, y1, col): d.rectangle((x0 * k, y0 * k + dy, x1 * k + k - 1, y1 * k + k - 1 + dy), fill=C(col))
    R_(1, 3, 11, 7, 'encre'); R_(2, 4, 10, 6, 'blanc'); R_(2, 6, 10, 6, 'eau'); R_(7, 4, 9, 4, 'ciel'); R_(3, 4, 6, 4, 'ciel')
    R_(2, 1, 9, 2, 'encre'); R_(3, 1, 4, 1, 'fady'); R_(5, 1, 6, 1, 'jaune'); R_(7, 1, 8, 1, 'ocre')
    for cx in (3, 9): d.rectangle((cx * k - k, 7 * k, cx * k + k, 8 * k + k - 1), fill=C('encre'))
    return im


def region_numbers(R, pj, pts):
    """Carte normale : un numéro par région + la légende dans la mer (les noms ne tiennent pas en 576 × 324)."""
    im = Image.new('RGBA', (pj.W, pj.H)); d = ImageDraw.Draw(im)
    for i, n in enumerate(ORDER):
        x, y = pts[n]; t = str(i + 1); w = font35.width(t)
        d.rectangle((x - w // 2 - 2, y - 4, x + w // 2 + 2, y + 4), fill=C('creme'), outline=C('encre')); font35.draw(d, x - w // 2, y - 2, t, C('encre'))
    return im


def legend(R, pj):
    im = Image.new('RGBA', (pj.W, pj.H)); d = ImageDraw.Draw(im)
    cols = [['Antananarivo', 'Antsiranana', 'Mahajanga'], ['Toamasina', 'Fianarantsoa', 'Toliara']]
    for ci, provs in enumerate(cols):
        x = 14 if ci == 0 else 404; y = 14
        for p in provs:
            font35.draw(d, x, y, p.upper(), C('ocre'), 1, C('encre')); y += 9
            for i, n in enumerate(ORDER):
                if R[n]['prov'] != p: continue
                font35.draw(d, x + 2, y, f'{i + 1:>2} {n.upper()}'.replace(' 1 ', '1 ') if False else f'{i + 1} {n.upper()}', C('creme'), 1, C('encre')); y += 8
            y += 6
    return im


# ───────── étiquetage sans chevauchement ─────────
class Occ:
    def __init__(s): s.r = []
    def free(s, b, pad=1): return all(b[2] + pad < o[0] or o[2] + pad < b[0] or b[3] + pad < o[1] or o[3] + pad < b[1] for o in s.r)
    def add(s, b): s.r.append(b)


def place_all(R, pj, idx, pts, paths, min_rank, with_regions=True, with_roads=True, pre=()):
    k = pj.k; occ = Occ(); [occ.add(b) for b in pre]
    names = Image.new('RGBA', (pj.W, pj.H)); nd = ImageDraw.Draw(names)
    badges = Image.new('RGBA', (pj.W, pj.H)); bd = ImageDraw.Draw(badges)
    regl = Image.new('RGBA', (pj.W, pj.H)); rd = ImageDraw.Draw(regl)
    cpos = {}
    for c_, (lon, lat, rank) in CITIES.items():
        x, y = (int(v) for v in pj(lon, lat)); cpos[c_] = (x, y, rank); occ.add((x - 3 * k, y - 3 * k, x + 3 * k, y + 3 * k))
    # villes : on essaie droite, gauche, dessus, dessous
    for c_, (x, y, rank) in sorted(cpos.items(), key=lambda t: t[1][2]):
        if rank > min_rank: continue
        t = c_.upper().replace('FENOARIVO ATSINANANA', 'FENOARIVO'); w = font35.width(t)
        prefer_l = CITIES[c_][0] < 46.9
        cands = [(x + 4 * k, y - 2), (x - 4 * k - w, y - 2), (x - w // 2, y - 5 * k - 4), (x - w // 2, y + 4 * k)]
        if prefer_l: cands[0], cands[1] = cands[1], cands[0]
        for tx, ty in cands:
            b = (tx - 1, ty - 1, tx + w + 1, ty + 6)
            if occ.free(b) and 0 <= b[0] and b[2] < pj.W: break
        occ.add(b); font35.draw(nd, tx, ty, t, C('blanc') if rank == 1 else C('creme'), 1, C('encre'))
    # numéros de routes : au milieu d'un tronçon libre
    if with_roads:
        for nm, xy in paths.items():
            t = nm; w = font35.width(t) + 4
            segs = sorted(range(len(xy) - 1), key=lambda i: -math.dist(xy[i], xy[i + 1]))
            for i in segs:
                for f in (.5, .35, .65):
                    x = xy[i][0] + (xy[i + 1][0] - xy[i][0]) * f; y = xy[i][1] + (xy[i + 1][1] - xy[i][1]) * f
                    b = (int(x - w // 2), int(y - 4), int(x + w // 2), int(y + 4))
                    if occ.free(b): break
                else: continue
                break
            occ.add(b); bd.rectangle(b, fill=C('fady'), outline=C('creme')); font35.draw(bd, b[0] + 2, b[1] + 2, t, C('creme'))
    # noms de régions : point le plus intérieur, puis on s'écarte si ça touche
    if with_regions:
        for i, n in enumerate(ORDER):
            lines = SHORT.get(n, [n.upper()]); w = max(font35.width(t) for t in lines); hh = len(lines) * 6
            m = idx == i + 1; x0, y0 = pts[n]; best = None
            for r in range(0, 40 * k, 3):
                for a in range(0, 360, 30 if r else 360):
                    x = int(x0 + r * math.cos(math.radians(a))); y = int(y0 + r * .7 * math.sin(math.radians(a)))
                    b = (x - w // 2 - 1, y - hh // 2 - 1, x + w // 2 + 1, y + hh // 2)
                    if 0 <= b[1] and b[3] < pj.H and m[min(pj.H - 1, max(0, y)), min(pj.W - 1, max(0, x))] and occ.free(b): best = (x, y, b); break
                if best: break
            if not best:
                for r in range(0, 60 * k, 3):
                    for a in range(0, 360, 20):
                        x = int(x0 + r * math.cos(math.radians(a))); y = int(y0 + r * .7 * math.sin(math.radians(a)))
                        b = (x - w // 2 - 1, y - hh // 2 - 1, x + w // 2 + 1, y + hh // 2)
                        if occ.free(b): best = (x, y, b); break
                    if best: break
            x, y, b = best or (x0, y0, None)
            if b: occ.add(b)
            pts[n] = (x, y); text_block(rd, x, y, lines, C('creme'), 1, C('encre'))
    return names, badges, regl, cpos


def number_boxes(pts):
    out = []
    for i, n in enumerate(ORDER):
        x, y = pts[n]; w = font35.width(str(i + 1)); out.append((x - w // 2 - 2, y - 4, x + w // 2 + 2, y + 4))
    return out
