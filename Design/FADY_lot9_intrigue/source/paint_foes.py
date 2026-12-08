"""Lot 9 : les hommes de l'acheteur, adversaires au format du lot 8b.

- henchman : l'homme de main. Costaud, casquette sombre, tee-shirt gris, jean, baskets (des
  chaussures de ville : leurs traces le trahiront près de la pierre de limite). Il frappe en deux
  temps : une poussée des deux mains, puis un coup d'épaule.
- zebu_thief : le voleur de zébus. Mince, pieds nus, un tissu bleu délavé sur le bas du visage,
  sa corde roulée à la main. Il fait tournoyer sa corde au-dessus de sa tête, puis la lance pour
  attraper : elle fouette le sol devant lui.

Les corps sont ceux du lot 1, posés par le moteur du lot 3 (Design/FADY_lot3_animations), comme
les personnages de paint_people.py. Mêmes animations que les pilleurs du lot 8b : idle, move,
telegraph, attack, hurt, surrender, bound, flee, dans les quatre directions (gauche = miroir
exact de droite).

Pour chacun, dans <sortie>/<clé>/ :
- <clé>_atlas.png : cases de 32 x 32, ancre (16, 29) ;
- <clé>_attack_atlas.png : la préparation et le coup, cases de 64 x 64, ancre (32, 45) (le coup
  déborde de la case) ;
- <clé>.json : la fiche, comme celles du lot 8b (game/foes/raider_staff/raider_staff.json) :
  pour chaque animation, la zone où il peut être touché (hurtbox) ; pour le coup, les images
  qui frappent (active_frames) et la zone frappée (hitbox). Rectangles [x, y, largeur, hauteur]
  relatifs à l'ancre, en pixels du dessin.

Usage : python paint_foes.py <dossier de sortie> [--preview <dossier des aperçus>]
"""
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
DESIGN = HERE.parents[1]
sys.path.insert(0, str(DESIGN / "FADY_lot1_bible" / "source"))
sys.path.insert(0, str(DESIGN / "FADY_lot3_animations" / "source"))
import anim  # noqa: E402
import render  # noqa: E402
from anim import Pose, arm_lap, arm_wave  # noqa: E402
from pal28 import SHADE  # noqa: E402

N, BIG = 32, 64
OFF = (BIG - N) // 2                      # la case 32 au milieu de la case 64 : (16, 29) -> (32, 45)
ANCHOR, BIG_ANCHOR = (16, 29), (32, 45)
DIRS = ["down", "left", "right", "up"]

FOES = {
    "henchman": dict(label="L'homme de main de l'acheteur",
                     spec=dict(age="adult", build="broad", skin="peau2", hair="shaved", top=("tshirt", "tole"),
                               bottom=("jeans", "jean"), shoes=("sneakers", "blanc"), acc=[("cap", "nuit")])),
    "zebu_thief": dict(label="Le voleur de zébus",
                       spec=dict(age="adult", build="slim", skin="peau3", hair="coily", top=("shirt", "eucalyptus"),
                                 bottom=("shorts", "bois"), shoes=("barefoot",))),
}
CLOTH, CLOTH_DARK = "jean", "nuit"
ROPE, ROPE_DARK = "paille", "bois"

# nom, cadence, boucle, grande case
ANIMS = [("idle", 6, True, False), ("move", 14, True, False), ("telegraph", 10, False, True),
         ("attack", 12, False, True), ("hurt", 12, False, False), ("surrender", 8, False, False),
         ("bound", 2, True, False), ("flee", 14, True, False)]
ACTIVE = {"henchman": [0, 2], "zebu_thief": [1, 2]}


# ───────── les bras ─────────
def arm_guard(dy=0):
    """Les poings devant la poitrine, prêt."""
    def f(G, S, L, k, side, hd, td, drop):
        if side:
            return [S, (S[0] + 1, S[1] + 3), (S[0] + 4, S[1] + 3 + dy)]
        sg = 1 if k == "L" else -1
        return [S, (S[0], S[1] + 3), (S[0] + sg * 2, S[1] + 4 + dy)]
    return f


def arm_back():
    """Le bras ramené en arrière, pour prendre de l'élan."""
    def f(G, S, L, k, side, hd, td, drop):
        if side:
            return [S, (S[0] - 1, S[1] + 3), (S[0] - 3, S[1] + 5)]
        sg = -1 if k == "L" else 1
        return [S, (S[0] + sg, S[1] + 3), (S[0] + sg * 2, S[1] + 6)]
    return f


def arm_push(reach):
    """Les bras tendus devant lui (de face : vers le bas de l'écran ; de dos : vers le haut)."""
    def f(G, S, L, k, side, hd, td, drop):
        if side:
            return [S, (S[0] + 2, S[1] + 2), (S[0] + reach, S[1] + 3)]
        sg = 1 if k == "L" else -1
        return [S, (S[0], S[1] + 2), (S[0] + sg, S[1] + 2 + reach)]
    return f


def arm_tuck():
    """Le bras serré contre le corps, l'épaule en avant."""
    def f(G, S, L, k, side, hd, td, drop):
        if side:
            return [S, (S[0] + 1, S[1] + 3), (S[0] + 2, S[1] + 6)]
        sg = 1 if k == "L" else -1
        return [S, (S[0], S[1] + 4), (S[0] + sg * 2, S[1] + 6)]
    return f


def arm_throw(level, reach):
    """Le bras qui lance, tendu vers l'avant (de face : le bras droit, vers le bas)."""
    def f(G, S, L, k, side, hd, td, drop):
        if side:
            return [S, (S[0] + 2, S[1] + 2), (S[0] + reach, S[1] + 4 - level)]
        sg = -1 if k == "L" else 1
        return [S, (S[0] + sg, S[1] + 2), (S[0] + sg * 2, S[1] + 2 + reach)]
    return f


def arm_raise():
    """Le bras levé au-dessus de la tête (la corde tournoie)."""
    def f(G, S, L, k, side, hd, td, drop):
        if side:
            return [S, (S[0] + 1, S[1] - 2), (S[0] + 2, S[1] - L + 2)]
        sg = -1 if k == "L" else 1
        return [S, (S[0] + sg, S[1] - 2), (S[0] + sg * 2, S[1] - L + 2)]
    return f


def hands_up():
    return {"L": arm_wave(1), "R": arm_wave(1)}


# ───────── les poses ─────────
# Chaque image : (Pose, décalage du corps vers l'avant en pixels, extra)
def poses(key: str, side: bool):
    thief = key == "zebu_thief"
    run = anim.A_run(side)
    out = {}
    hold = {"R": anim.arm_down(1)} if thief else ({"R": arm_guard()} if side else {"L": arm_guard(), "R": arm_guard()})
    hold_low = {"R": anim.arm_down(1)} if thief else ({"R": arm_guard(1)} if side else {"L": arm_guard(1), "R": arm_guard(1)})
    out["idle"] = [(Pose(arms=hold), 0, "coil"), (Pose(arms=hold), 0, "coil"),
                   (Pose(arms=hold_low, torso=(0, 1)), 0, "coil"), (Pose(arms=hold_low, torso=(0, 1)), 0, "coil")]
    out["move"] = [(p, 0, "coil") for p in run]
    if thief:
        up = {"R": arm_raise()}
        out["telegraph"] = [(Pose(arms=up, torso=(0, 0)), 0, ("whirl", i)) for i in range(5)]
        out["attack"] = [(Pose(arms={"R": arm_throw(2, 6)}), 1, ("throw", 0)),
                         (Pose(arms={"R": arm_throw(1, 7)}, torso=(1, 0) if side else (0, 1)), 2, ("throw", 1)),
                         (Pose(arms={"R": arm_throw(0, 7)}, torso=(1, 0) if side else (0, 1)), 2, ("throw", 2)),
                         (Pose(arms={"R": arm_throw(2, 5)}), 1, ("throw", 3))]
    else:
        ready = {"R": arm_push(3)} if side else {"L": arm_push(2), "R": arm_push(2)}
        push = {"R": arm_push(7)} if side else {"L": arm_push(6), "R": arm_push(6)}
        half = {"R": arm_push(4)} if side else {"L": arm_push(3), "R": arm_push(3)}
        tuck = {"R": arm_tuck()} if side else {"L": arm_tuck(), "R": arm_tuck()}
        crouch = (-1, 2) if side else (0, 2)
        out["telegraph"] = [(Pose(arms=hold, torso=(0, 1)), 0, None), (Pose(arms=ready, torso=crouch), -1, None),
                            (Pose(arms=ready, torso=crouch, head=(0, 1)), -2, None),
                            (Pose(arms=ready, torso=crouch), -2, None),
                            (Pose(arms=ready, torso=crouch, head=(0, 1)), -2, None)]
        # la poussée, puis le coup d'épaule
        out["attack"] = [(Pose(arms=push), 3, None), (Pose(arms=half), 2, None),
                         (Pose(arms=tuck, torso=(1, 1) if side else (0, 1)), 8, "dust"),
                         (Pose(arms=tuck, torso=(1, 0) if side else (0, 0)), 6, "dust"),
                         (Pose(arms=hold), 2, None)]
    out["hurt"] = [(Pose(torso=(-1, 0), head=(-1, 0), face={"eyes": "closed"}), -2, None), (Pose(torso=(-1, 1)), -2, None),
                   (Pose(arms=hold), -1, None)]
    down = {"R": anim.arm_down(0)}
    out["surrender"] = [(Pose(torso=(0, 1), head=(0, 1), arms=down), 0, None), (Pose(torso=(0, 3), arms=down), 0, None),
                        (Pose(legs=("sit_chair",), arms=hands_up()), 0, None),
                        (Pose(legs=("sit_chair",), arms=hands_up(), head=(0, 1)), 0, None),
                        (Pose(legs=("sit_chair",), arms=hands_up()), 0, None),
                        (Pose(legs=("sit_chair",), arms=hands_up(), head=(0, 1)), 0, None)]
    lap = {"L": arm_lap(), "R": arm_lap()}
    out["bound"] = [(Pose(legs=("sit_mat",), arms=lap, head=(0, h)), 0, "rope") for h in (1, 2)]
    out["flee"] = [(p, 0, "coil") for p in anim.A_run(side)]
    return out


# ───────── ce qu'on ajoute au corps ─────────
def put(g, x, y, value):
    if 0 <= y < len(g) and 0 <= x < len(g[0]):
        g[y][x] = value


def head_rows(G, pose: Pose):
    legs = pose.legs[0]
    drop = 4 if legs == "sit_chair" else (8 if legs == "sit_mat" else 0)
    dy = pose.head[1] + pose.torso[1] + drop
    dx = pose.head[0] + pose.torso[0]
    return dx, dy


def cloth_face(g, G, spec, pose: Pose, d: str):
    """Le tissu du voleur sur le bas du visage (de dos : le nœud derrière la tête)."""
    dx, dy = head_rows(G, pose)
    skin = spec["skin"]
    shade = SHADE.get(skin, skin)
    y0, y1 = G["eye"] + 2 + dy, G["hy1"] + dy
    x0, x1 = G["hx0"] - 1 + dx, G["hx1"] + 2 + dx
    if d == "up":
        for x in range(x0, x1 + 1):
            if g[y0][x] not in (None, "SHADOW", "encre"):
                g[y0][x] = CLOTH
        return
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if g[y][x] in (skin, shade, "laterite"):
                g[y][x] = CLOTH if y < y1 else CLOTH_DARK


def coil(g, anchors, d):
    """La corde roulée dans sa main : un petit anneau."""
    hand = anchors.get("R") or anchors.get("L")
    if hand is None or d == "up":
        return
    hx, hy = hand
    for x, y in ((hx, hy + 1), (hx + 1, hy + 1), (hx - 1, hy + 2), (hx + 2, hy + 2), (hx - 1, hy + 3), (hx + 2, hy + 3), (hx, hy + 4), (hx + 1, hy + 4)):
        put(g, x, y, ROPE)
    put(g, hx, hy + 4, ROPE_DARK)


def bound_rope(g, G, pose: Pose):
    """Ligoté : deux tours de corde autour du torse et des bras."""
    legs = pose.legs[0]
    drop = 8 if legs == "sit_mat" else 0
    y = G["tt"] + 4 + drop + pose.torso[1]
    for x in range(len(g[0])):
        for yy in (y, y + 2):
            if g[yy][x] not in (None, "SHADOW", "encre"):
                g[yy][x] = ROPE if (x + yy) % 3 else ROPE_DARK


def rope_points(d: str, hand, kind, i):
    """Les points de la corde, dans la grande case : qui tournoie au-dessus de la tête, ou lancée
    vers l'avant jusqu'au sol. Renvoie (points de corde, points de poussière)."""
    hx, hy = hand
    pts, dust = [], []
    if kind == "whirl":
        # une boucle qui tourne au-dessus de la main
        a = i * math.pi / 2.5
        cx, cy = hx - (1 if d == "right" else 0), hy - (10 if d == "right" else 8)
        for t in range(24):
            u = t / 24 * 2 * math.pi
            x = cx + round(7 * math.cos(u + a) * (1.0 if d != "up" else 0.9))
            y = cy + round(2.5 * math.sin(u + a))
            pts.append((x, y))
        pts += anim.line_pts((hx, hy), (cx + round(7 * math.cos(a)), cy + round(2.5 * math.sin(a))))
        return pts, dust
    # lancée : la longueur grandit, puis la corde touche le sol et revient
    reach = [12, 24, 24, 12][i]
    ground = BIG_ANCHOR[1]
    if d == "right":
        end = (hx + reach, ground - 1 if i in (1, 2) else hy + 2)
        mid = (hx + reach // 2, min(hy, end[1]) - (3 if i == 0 else 1))
    elif d == "down":
        end = (hx + 1, min(BIG - 2, ground + (10 if i in (1, 2) else 2)))
        mid = (hx + 2, (hy + end[1]) // 2)
    else:  # up : le sol devant lui, plus haut sur l'écran
        end = (hx + 1, ground - 8 - reach)
        mid = (hx + 2, (hy + end[1]) // 2)
    pts = anim.poly_pts([(hx, hy), mid, end])
    if i in (1, 2):
        ex, ey = end
        # la boucle au bout, et la poussière qu'elle soulève
        pts += [(ex + 1, ey - 1), (ex + 2, ey), (ex + 1, ey + 1)]
        for k in range(3 + i):
            dust.append((ex - 2 + k * 2, ey + (1 if k % 2 else 0) - (i - 1)))
    return pts, dust


def draw_rope(g, pts, dust):
    for k, (x, y) in enumerate(pts):
        put(g, x, y, ROPE if k % 4 else ROPE_DARK)
    for x, y in dust:
        if 0 <= y < len(g) and 0 <= x < len(g[0]) and g[y][x] is None:
            g[y][x] = "gris"


def outline_extra(g, before):
    """Un contour d'encre autour de ce qui a été ajouté (la corde), sans toucher au reste."""
    h, w = len(g), len(g[0])
    added = {(x, y) for y in range(h) for x in range(w) if g[y][x] in (ROPE, ROPE_DARK) and before[y][x] != g[y][x]}
    for x, y in added:
        for ddx, ddy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            xx, yy = x + ddx, y + ddy
            if 0 <= xx < w and 0 <= yy < h and g[yy][xx] in (None, "SHADOW"):
                g[yy][xx] = "encre"


def dust_behind(g, d: str, push: int):
    """Un peu de poussière soulevée là où étaient ses pieds."""
    ax, ay = BIG_ANCHOR
    if d == "right":
        spots = [(ax - 4, ay), (ax - 2, ay - 1), (ax, ay), (ax - 6, ay - 1)]
    elif d == "down":
        spots = [(ax - 4, ay - 1), (ax + 3, ay - 1), (ax - 2, ay - 2), (ax + 1, ay)]
    else:
        spots = [(ax - 4, ay + 1), (ax + 3, ay + 1), (ax - 1, ay + 2), (ax + 2, ay)]
    for x, y in spots[: 2 + push // 4]:
        if g[y][x] in (None, "SHADOW"):
            g[y][x] = "gris"


def shift(g, dx: int, dy: int):
    h, w = len(g), len(g[0])
    out = [[None] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            if g[y][x] and 0 <= x + dx < w and 0 <= y + dy < h:
                out[y + dy][x + dx] = g[y][x]
    return out


def forward(d: str, amount: int):
    return {"right": (amount, 0), "down": (0, amount), "up": (0, -amount)}[d]


def frame(key: str, spec: dict, pose: Pose, push: int, extra, d: str, big: bool):
    """Une image : (grille, ancres des mains, points de la corde lancée). Faite sur le profil
    droit pour la gauche, puis retournée."""
    dd = "right" if d == "left" else d
    _, G, _ = anim.raw(spec, dd)
    g, anchors = anim.compose(spec, dd, pose)
    thief = key == "zebu_thief"
    if thief:
        cloth_face(g, G, spec, pose, dd)
    if extra == "rope":
        bound_rope(g, G, pose)
    if extra == "coil" and thief:
        before = [row[:] for row in g]
        coil(g, anchors, dd)
        outline_extra(g, before)
    rope_hits = []
    if big:
        g64 = [[None] * BIG for _ in range(BIG)]
        for y in range(N):
            for x in range(N):
                g64[y + OFF][x + OFF] = g[y][x]
        g = g64
        anchors = {k: [v[0] + OFF, v[1] + OFF] for k, v in anchors.items()}
    if push:
        ddx, ddy = forward(dd, push)
        g = shift(g, ddx, ddy)
        anchors = {k: [v[0] + ddx, v[1] + ddy] for k, v in anchors.items()}
        if extra == "dust":
            dust_behind(g, dd, push)
    if isinstance(extra, tuple) and thief:
        kind, i = extra
        hand = anchors.get("R") or anchors.get("L")
        pts, dust = rope_points(dd, hand, kind, i)
        before = [row[:] for row in g]
        draw_rope(g, pts, dust)
        outline_extra(g, before)
        if kind == "throw":
            rope_hits = pts[len(pts) // 2:]
    if d == "left":
        w = len(g[0])
        g = [row[::-1] for row in g]
        anchors = {("L" if k == "R" else "R"): [w - 1 - v[0], v[1]] for k, v in anchors.items()}
        rope_hits = [(w - 1 - x, y) for x, y in rope_hits]
    return g, anchors, rope_hits


# ───────── les zones ─────────
def bbox(im: Image.Image):
    a = np.array(im)[..., 3] == 255
    ys, xs = np.where(a)
    if not len(xs):
        return None
    return [int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())]


def rel(b, ax, ay, pad=0):
    return [b[0] - pad - ax, b[1] - pad - ay, b[2] - b[0] + 1 + 2 * pad, b[3] - b[1] + 1 + 2 * pad]


def front_box(b, d, reach):
    """La bande de devant du corps, prolongée de reach pixels (comme au lot 8b)."""
    x0, y0, x1, y1 = b
    w, h = x1 - x0, y1 - y0
    if d == "right":
        return [x1 - 6, y0 + h // 4, x1 + reach, y1 - h // 6]
    if d == "left":
        return [x0 - reach, y0 + h // 4, x0 + 6, y1 - h // 6]
    if d == "down":
        return [x0 + w // 5, y1 - 8, x1 - w // 5, y1 + reach]
    return [x0 + w // 5, y0 - reach, x1 - w // 5, y0 + 8]


def union(boxes):
    boxes = [b for b in boxes if b]
    return [min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes)]


def export(key: str, foe: dict, out: Path) -> dict:
    folder = out / key
    folder.mkdir(parents=True, exist_ok=True)
    spec = foe["spec"]
    per = {d: poses(key, d in ("left", "right")) for d in DIRS}
    meta = dict(name=key, label=foe["label"], kind="human", directions=DIRS,
                note="Rectangles [x, y, largeur, hauteur] relatifs à l'ancre, en pixels natifs.", animations={})
    small, big_rows = [], []
    for name, fps, loop, big in ANIMS:
        rows, hurt, hit = [], {}, {}
        for d in DIRS:
            images, hits = [], []
            for pose, push, extra in per[d][name]:
                g, _, rope_hits = frame(key, spec, pose, push, extra, d, big)
                images.append(render.grid_to_img(g))
                hits.append(rope_hits)
            rows.append(images)
            ax, ay = BIG_ANCHOR if big else ANCHOR
            hurt[d] = rel(union([bbox(im) for im in images]), ax, ay, -1)
            if name == "attack":
                active = ACTIVE[key]
                if key == "zebu_thief":
                    pts = [p for i in active for p in hits[i]]
                    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
                    hit[d] = rel([min(xs), min(ys), max(xs), max(ys)], ax, ay, 2)
                else:
                    hit[d] = rel(front_box(union([bbox(images[i]) for i in active]), d, 6), ax, ay)
        cell = BIG if big else N
        target = big_rows if big else small
        first = len(target)
        target += rows
        entry = dict(fps=fps, loop=loop, frames=len(rows[0]), cell=[cell, cell],
                     anchor=list(BIG_ANCHOR if big else ANCHOR), atlas="attack" if big else "main",
                     rows={d: first + i for i, d in enumerate(DIRS)}, hurtbox=hurt)
        if name == "attack":
            entry["active_frames"] = ACTIVE[key]
            entry["hitbox"] = hit
        meta["animations"][name] = entry
    sheets = {}
    for suffix, rows, cell in (("atlas", small, N), ("attack_atlas", big_rows, BIG)):
        width = max(len(r) for r in rows)
        sheet = Image.new("RGBA", (width * cell, len(rows) * cell))
        for j, row in enumerate(rows):
            for i, im in enumerate(row):
                sheet.alpha_composite(im, (i * cell, j * cell))
        sheet.save(folder / f"{key}_{suffix}.png")
        sheets[suffix] = sheet
    with open(folder / f"{key}.json", "w", encoding="utf-8") as file:
        json.dump(meta, file, ensure_ascii=False)
    verify(key, meta, sheets)
    return sheets


def verify(key: str, meta: dict, sheets: dict) -> None:
    """Gauche = miroir exact de droite ; dans les boucles, ni la tête ni le corps ne sautent de
    plus de 2 pixels d'une image à l'autre (la dernière enchaîne sur la première)."""
    for name, entry in meta["animations"].items():
        sheet = sheets["attack_atlas" if entry["atlas"] == "attack" else "atlas"]
        cell = entry["cell"][0]

        def image(d, i):
            row = entry["rows"][d]
            return np.array(sheet.crop((i * cell, row * cell, (i + 1) * cell, (row + 1) * cell)))

        for i in range(entry["frames"]):
            assert (image("left", i) == image("right", i)[:, ::-1]).all(), (key, name, i, "gauche != miroir")
        if not entry["loop"]:
            continue
        for d in DIRS:
            marks = []
            for i in range(entry["frames"]):
                ys, xs = np.where(image(d, i)[..., 3] == 255)
                marks.append((int(ys.min()), float(xs.mean())))
            for i in range(entry["frames"]):
                (top0, x0), (top1, x1) = marks[i], marks[(i + 1) % entry["frames"]]
                assert abs(top1 - top0) <= 2 and abs(x1 - x0) <= 2, (key, name, d, i, marks[i], marks[(i + 1) % entry["frames"]])
    print(key, ": gauche = miroir de droite, pas de saut de plus de 2 px dans les boucles")


def main() -> None:
    args = sys.argv[1:]
    out = Path(args[0])
    previews = Path(args[args.index("--preview") + 1]) if "--preview" in args else None
    for key, foe in FOES.items():
        sheets = export(key, foe, out)
        if previews is not None:
            for suffix, sheet in sheets.items():
                back = Image.new("RGBA", sheet.size, (96, 146, 62, 255))
                back.alpha_composite(sheet)
                back.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST).save(previews / f"_apercu_{key}_{suffix}.png")
        print(key, "ok")


if __name__ == "__main__":
    main()
