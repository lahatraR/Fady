"""Outils de peinture du lot 10 : la palette (lot 1 et tons ajoutés), les rampes de lumière,
le bruit doux, et le nettoyage des pixels isolés. Les images sont des tableaux numpy (H, W, 3).

Règles (voir docs/prompt_lot10_paysages.md) : un seul soleil en haut à gauche, des rampes avec
décalage de teinte, des grappes de pixels au lieu de bruit, aucun bord droit dans la nature.
"""
import math

import numpy as np

# --- Palette 28 (lot 1) ------------------------------------------------------------------------
ENCRE = (42, 26, 20)
LATERITE = (122, 46, 30)
TERRE = (181, 70, 42)
OCRE = (233, 162, 59)
CREME = (243, 230, 200)
RIZ = (143, 181, 72)
FORET = (46, 107, 70)
PROFOND = (20, 58, 44)
EAU = (47, 138, 154)
NUIT = (28, 36, 64)
FADY = (196, 45, 63)
CENDRE = (142, 138, 128)
PEAU1 = (62, 36, 26)
PEAU2 = (94, 56, 38)
PEAU3 = (139, 90, 60)
PEAU4 = (176, 122, 82)
BLANC = (244, 240, 230)
GRIS = (207, 200, 186)
TOLE = (79, 95, 112)
CIEL = (157, 184, 198)
PAILLE = (201, 163, 94)
BOIS = (107, 66, 38)
JEAN = (43, 58, 102)
TAXI = (216, 196, 154)
JAUNE = (232, 200, 74)
MAGENTA = (176, 58, 110)
JACARANDA = (126, 90, 168)
EUCALYPTUS = (122, 154, 134)

# --- Tons ajoutés au lot 10 (listés dans le LISEZMOI, à valider) --------------------------------
SOUS_BOIS = (16, 44, 36)        # le plus sombre de la forêt, sous les grands arbres
HERBE_OMBRE = (36, 86, 60)      # entre profond et forêt
MOUSSE = (62, 120, 66)          # la mousse du bois sacré, entre forêt et herbe
HERBE = (96, 146, 62)           # le vert du sol du village, plus calme que riz
HERBE_SOLEIL = (188, 204, 100)  # le haut des touffes au soleil
TERRE_OMBRE = (160, 122, 80)    # l'ombre sur la terre battue
LAT_CLAIR = (188, 116, 80)      # la latérite usée, au soleil
LAT_POUSSIERE = (166, 92, 64)   # le chemin de latérite, poussiéreux (plus doux que terre rouge)
LAT_OMBRE = (132, 70, 48)       # le bord du chemin, entre la latérite et l'herbe
EAU_PROFONDE = (30, 84, 112)    # le milieu de la rivière
EAU_CLAIRE = (100, 182, 186)    # les reflets, le bord peu profond
SABLE_MOUILLE = (150, 116, 76)  # le sable au bord de l'eau
HUMUS = (74, 62, 40)            # la terre sombre de la forêt
LITIERE = (122, 98, 58)         # les feuilles mortes

NEW_COLORS = {
    "sous_bois": SOUS_BOIS, "herbe_ombre": HERBE_OMBRE, "mousse": MOUSSE, "herbe": HERBE,
    "herbe_soleil": HERBE_SOLEIL, "terre_ombre": TERRE_OMBRE, "lat_clair": LAT_CLAIR,
    "lat_poussiere": LAT_POUSSIERE, "lat_ombre": LAT_OMBRE,
    "eau_profonde": EAU_PROFONDE, "eau_claire": EAU_CLAIRE, "sable_mouille": SABLE_MOUILLE,
    "humus": HUMUS, "litiere": LITIERE,
}

# Rampes, du plus sombre au plus clair : darker() et lighter() s'y déplacent d'un cran.
RAMPS = [
    [SOUS_BOIS, PROFOND, HERBE_OMBRE, FORET, MOUSSE, HERBE, RIZ, HERBE_SOLEIL],
    [SABLE_MOUILLE, TERRE_OMBRE, PAILLE, TAXI, CREME],
    [LATERITE, LAT_OMBRE, LAT_POUSSIERE, LAT_CLAIR],
    [NUIT, EAU_PROFONDE, EAU, EAU_CLAIRE, CIEL, BLANC],
    [ENCRE, PEAU1, BOIS, PEAU3],
    [PEAU1, HUMUS, LITIERE, PAILLE],
    [TOLE, CENDRE, GRIS, BLANC],
]
_DARKER: dict = {}
_LIGHTER: dict = {}
for _ramp in RAMPS:
    for _i, _c in enumerate(_ramp):
        _DARKER.setdefault(_c, _ramp[max(_i - 1, 0)])
        _LIGHTER.setdefault(_c, _ramp[min(_i + 1, len(_ramp) - 1)])
_DARKER.update({EUCALYPTUS: HERBE_OMBRE, JAUNE: OCRE, OCRE: PEAU3, MAGENTA: PEAU2, JACARANDA: JEAN})


def darker(c, steps=1):
    for _ in range(steps):
        c = _DARKER.get(tuple(c), tuple(c))
    return c


def lighter(c, steps=1):
    for _ in range(steps):
        c = _LIGHTER.get(tuple(c), tuple(c))
    return c


def code(c):
    """Une couleur en un seul entier (pour comparer vite des tableaux)."""
    return (c[0] << 16) | (c[1] << 8) | c[2]


def decode(v):
    return ((v >> 16) & 255, (v >> 8) & 255, v & 255)


# --- Bruit doux ----------------------------------------------------------------------------------
def value_noise(w, h, scale, seed):
    rng = np.random.default_rng(seed)
    gw, gh = int(w / scale) + 3, int(h / scale) + 3
    grid = rng.random((gh, gw))
    ys, xs = np.mgrid[0:h, 0:w] / scale
    x0, y0 = xs.astype(int), ys.astype(int)
    fx, fy = xs - x0, ys - y0
    sx, sy = (1 - np.cos(fx * math.pi)) / 2, (1 - np.cos(fy * math.pi)) / 2
    a, b = grid[y0, x0], grid[y0, x0 + 1]
    c, d = grid[y0 + 1, x0], grid[y0 + 1, x0 + 1]
    return (a * (1 - sx) + b * sx) * (1 - sy) + (c * (1 - sx) + d * sx) * sy


def fbm(w, h, scale, seed, octaves=3):
    total, amp, norm = np.zeros((h, w)), 1.0, 0.0
    for o in range(octaves):
        total += value_noise(w, h, max(scale / (2 ** o), 1.0), seed + o * 31) * amp
        norm += amp
        amp *= 0.5
    return total / norm


# --- Un tableau de couleurs codées (H, W) ---------------------------------------------------------
class Canvas:
    def __init__(self, w, h, fill=HERBE):
        self.w, self.h = w, h
        self.px = np.full((h, w), code(fill), dtype=np.int64)

    def fill(self, mask, c):
        self.px[mask] = code(c)

    def put(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.px[y, x] = code(c)

    def get(self, x, y):
        return decode(int(self.px[y, x]))

    def shade(self, mask, steps=1):
        """Assombrit d'un cran dans sa rampe chaque pixel du masque (les ombres portées)."""
        ys, xs = np.nonzero(mask)
        for y, x in zip(ys, xs):
            self.px[y, x] = code(darker(decode(int(self.px[y, x])), steps))

    def lighten(self, mask, steps=1):
        ys, xs = np.nonzero(mask)
        for y, x in zip(ys, xs):
            self.px[y, x] = code(lighter(decode(int(self.px[y, x])), steps))

    def clean_isolated(self, region, passes=2):
        """Pas de pixel isolé dans la région : un pixel qui a au plus un voisin de sa couleur prend
        la couleur la plus présente autour de lui (parmi les voisins de la même région)."""
        h, w = self.h, self.w
        for _ in range(passes):
            p = self.px
            pad = np.pad(p, 1, mode="edge")
            rpad = np.pad(region, 1, mode="constant", constant_values=False)
            nbs = [pad[1:-1, 2:], pad[1:-1, :-2], pad[2:, 1:-1], pad[:-2, 1:-1]]
            ins = [rpad[1:-1, 2:], rpad[1:-1, :-2], rpad[2:, 1:-1], rpad[:-2, 1:-1]]
            same = sum(((n == p) & i).astype(int) for n, i in zip(nbs, ins))
            count_in = sum(i.astype(int) for i in ins)
            lonely = region & (same <= 1) & (count_in >= 2)
            # Pour chaque voisin, combien d'autres voisins ont la même couleur que lui.
            best = np.copy(p)
            best_score = np.full(p.shape, -1)
            for a in range(4):
                score = sum(((nbs[a] == nbs[b]) & ins[b]).astype(int) for b in range(4)) * ins[a]
                better = ins[a] & (score > best_score)
                best = np.where(better, nbs[a], best)
                best_score = np.where(better, score, best_score)
            self.px = np.where(lonely, best, p)

    def to_rgb(self):
        p = self.px
        return np.dstack([(p >> 16) & 255, (p >> 8) & 255, p & 255]).astype(np.uint8)


def checker(w, h):
    ys, xs = np.mgrid[0:h, 0:w]
    return (xs + ys) % 2 == 0


def polygon_mask(w, h, points):
    """Le masque d'un polygone (points en pixels natifs), par la règle pair-impair."""
    ys, xs = np.mgrid[0:h, 0:w]
    xs = xs + 0.5
    ys = ys + 0.5
    inside = np.zeros((h, w), dtype=bool)
    n = len(points)
    for i in range(n):
        x1, y1 = points[i]
        x2, y2 = points[(i + 1) % n]
        cond = ((y1 > ys) != (y2 > ys))
        with np.errstate(divide="ignore", invalid="ignore"):
            xint = (x2 - x1) * (ys - y1) / (y2 - y1 + 1e-9) + x1
        inside ^= cond & (xs < xint)
    return inside


def bezier(points, n=240):
    """Une courbe de Bézier cubique par morceaux : [p0, c1, c2, p1, c3, c4, p2...]."""
    out = []
    for k in range(0, len(points) - 1, 3):
        p0, p1, p2, p3 = (np.array(points[k + i], dtype=float) for i in range(4))
        t = np.linspace(0, 1, n)[:, None]
        out.append(((1 - t) ** 3) * p0 + 3 * ((1 - t) ** 2) * t * p1 + 3 * (1 - t) * t * t * p2 + t ** 3 * p3)
    return np.vstack(out)


def distance_to_curve(w, h, curve, reach=40):
    """La distance de chaque pixel à la courbe (1e9 au-delà de « reach » pixels)."""
    d = np.full((h, w), 1e9)
    for k in range(0, len(curve), 8):
        chunk = curve[k:k + 8]
        x0 = int(max(chunk[:, 0].min() - reach, 0))
        x1 = int(min(chunk[:, 0].max() + reach + 1, w))
        y0 = int(max(chunk[:, 1].min() - reach, 0))
        y1 = int(min(chunk[:, 1].max() + reach + 1, h))
        if x0 >= x1 or y0 >= y1:
            continue
        ys, xs = np.mgrid[y0:y1, x0:x1].astype(float)
        dd = np.min(np.hypot(xs[None] - chunk[:, 0, None, None], ys[None] - chunk[:, 1, None, None]), axis=0)
        d[y0:y1, x0:x1] = np.minimum(d[y0:y1, x0:x1], dd)
    return d
