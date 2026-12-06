"""Lot 8a : le héros en combat.

Dessiné à partir des planches du lot 3 (mêmes tenues, mêmes proportions, même ombre) : on y ajoute
le bâton de bouvier, tenu dans la main droite, et on plie le corps image par image (avancer, se
pencher, se ramasser, s'agenouiller). Chaque image est faite de pixels entiers, sans flou.

Pour chaque tenue (hero_m_abroad, hero_m_local, hero_f_abroad, hero_f_local) :
- <tenue>_combat_atlas.png : cases de 32 x 32, ancre (16, 29) ;
- <tenue>_attack_atlas.png : cases de 64 x 64, ancre (32, 45) (les coups débordent de la case) ;
- <tenue>_combat.json : les animations (comme le JSON du lot 3), avec les zones où le héros peut
  être touché (hurtbox) et, pour les coups, les images qui frappent et la zone frappée.
Gauche = miroir exact de droite, comme au lot 3.

Usage : python paint_hero_combat.py <dossier game/characters> <dossier de sortie>
"""
import json
import math
import sys
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image

ENCRE = (42, 26, 20)
BOIS = (107, 66, 38)
BOIS_CLAIR = (160, 122, 80)   # « terre_ombre » du lot 10 : le bois poli par la main
HERBE = (96, 146, 62)         # le fond des aperçus

KEYS = ["hero_m_abroad", "hero_m_local", "hero_f_abroad", "hero_f_local"]
DIRECTIONS = ["down", "left", "right", "up"]
SMALL, BIG = 32, 64
OFF = (BIG - SMALL) // 2      # la case 32 posée au milieu de la case 64 : ancre (16, 29) -> (32, 45)
ANCHOR, BIG_ANCHOR = (16, 29), (32, 45)

# La direction du regard, en degrés (l'écran : y vers le bas).
FACING = {"down": 90.0, "right": 0.0, "up": -90.0}
# Le bâton en garde, prêt : sa pointe vers le haut, hors du visage (angle absolu).
STANCE = {"down": -115.0, "right": -52.0, "up": -62.0}
# Le bâton qui échappe à la main (évanouissement) : il tombe vers l'extérieur, jamais devant le visage.
FALL = {"down": [-150.0, -172.0], "right": [-8.0, 12.0], "up": [-22.0, -2.0]}
# Touché : le bâton échappe un peu à la main (jamais devant le visage).
RECOIL = {"down": [20.0, 30.0, 10.0], "right": [20.0, 32.0, 12.0], "up": [-20.0, -30.0, -10.0]}
# La longueur du bâton devant la main et derrière elle (pixels du dessin).
REACH, BUTT = 15, 4

# Les lignes du corps (dans la case de 32).
WAIST = 22        # la ceinture
LEGS = 24         # le haut des jambes (on y retire des lignes pour s'agenouiller)


# --- Les planches du lot 3 ------------------------------------------------------------------------

class Lot3:
    def __init__(self, folder: Path, key: str):
        self.atlas = np.array(Image.open(folder / key / f"{key}_atlas.png").convert("RGBA"))
        self.data = json.loads((folder / key / f"{key}_animations.json").read_text(encoding="utf-8"))["animations"]
        face = self.frame("idle", "down", 0)
        colors = Counter(tuple(int(v) for v in face[y, x, :3]) for y in range(8, 13) for x in range(12, 20)
                         if face[y, x, 3])
        self.skin = colors.most_common(1)[0][0]

    def frame(self, anim: str, facing: str, i: int, mirrored: bool = False) -> np.ndarray:
        a = self.data[anim]
        row, col = a["rows"][facing], i % a["frames"]
        img = self.atlas[row * SMALL:(row + 1) * SMALL, col * SMALL:(col + 1) * SMALL].copy()
        return img[:, ::-1].copy() if mirrored else img

    def hand(self, anim: str, facing: str, i: int, which: str = "staff", mirrored: bool = False) -> tuple:
        """La main qui tient le bâton (la droite du héros) : à gauche de l'écran de face, à droite
        de dos et de profil. which="other" : l'autre main (de face et de dos)."""
        a = self.data[anim]
        hands = a["hands"][facing][i % a["frames"]]
        side = {"down": "L", "up": "R", "right": "R"}[facing]
        if which == "other":
            side = "R" if side == "L" else "L"
        if mirrored:
            side = "R" if side == "L" else "L"
        x, y = hands.get(side, next(iter(hands.values())))
        return (SMALL - 1 - x, y) if mirrored else (x, y)


# --- Le corps : petits gestes en pixels entiers ----------------------------------------------------

def moved(img: np.ndarray, dx: int, dy: int) -> np.ndarray:
    out = np.zeros_like(img)
    h, w = img.shape[:2]
    xs0, xs1 = max(0, -dx), min(w, w - dx)
    ys0, ys1 = max(0, -dy), min(h, h - dy)
    out[ys0 + dy:ys1 + dy, xs0 + dx:xs1 + dx] = img[ys0:ys1, xs0:xs1]
    return out


def leaned(img: np.ndarray, k: int) -> np.ndarray:
    """Le haut du corps penché de k pixels (vers la droite si k > 0) ; les pieds ne bougent pas."""
    if k == 0:
        return img
    out = np.zeros_like(img)
    for y in range(img.shape[0]):
        shift = round(k * max(0, WAIST - y) / (WAIST - 2)) if y < WAIST else 0
        out[y] = np.roll(img[y], shift, axis=0)
        if shift > 0:
            out[y, :shift] = 0
        elif shift < 0:
            out[y, shift:] = 0
    return out


def crouched(img: np.ndarray, n: int) -> np.ndarray:
    """Ramassé : n lignes du buste en moins, la tête descend d'autant."""
    if n == 0:
        return img
    out = img.copy()
    out[n:WAIST] = img[0:WAIST - n]
    out[:n] = 0
    return out


def knelt(img: np.ndarray, n: int) -> np.ndarray:
    """À genoux : n lignes des jambes en moins, tout le haut descend d'autant."""
    if n == 0:
        return img
    out = img.copy()
    out[n:LEGS + n] = img[0:LEGS]
    out[:n] = 0
    return out


def toward(facing: str, k: int) -> tuple:
    """k pixels dans le sens du regard."""
    return {"down": (0, k), "right": (k, 0), "up": (0, -k)}[facing]


# --- Le bâton ------------------------------------------------------------------------------------

def line(p0: tuple, p1: tuple) -> list:
    """Les pixels d'un trait d'un pixel, sans coins doublés (pixel perfect)."""
    (x0, y0), (x1, y1) = p0, p1
    n = max(abs(x1 - x0), abs(y1 - y0), 1)
    pts = []
    for i in range(n + 1):
        p = (round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n))
        if not pts or pts[-1] != p:
            pts.append(p)
    clean = [pts[0]]
    for i in range(1, len(pts) - 1):
        a, b = clean[-1], pts[i + 1]
        if abs(a[0] - b[0]) == 1 and abs(a[1] - b[1]) == 1:
            continue  # un coin en L : on garde la diagonale
        clean.append(pts[i])
    if len(pts) > 1:
        clean.append(pts[-1])
    return clean


# Vue de dessus en 3/4 : un bâton tenu à l'horizontale, pointé vers la caméra (ou vers le fond),
# paraît plus court qu'un bâton pointé sur le côté.
FLAT = 0.55


def staff_from(grip: tuple, angle: float, reach: float = REACH, butt: float = BUTT, flat: float = 1.0) -> list:
    """Le bâton tenu en grip, pointé selon angle. flat < 1 : un bâton à l'horizontale (le sol vu
    en 3/4 est écrasé en hauteur)."""
    ux, uy = math.cos(math.radians(angle)), math.sin(math.radians(angle)) * flat
    gx, gy = grip
    return line((round(gx - ux * butt), round(gy - uy * butt)), (round(gx + ux * reach), round(gy + uy * reach)))


def paint_staff(img: np.ndarray, pts: list, in_front: bool, hands: list, skin: tuple) -> np.ndarray:
    """Pose le bâton (bois clair, bout et talon plus sombres, contour d'encre) devant ou derrière
    le corps, puis les mains qui le tiennent."""
    h, w = img.shape[:2]
    core = np.zeros((h, w), bool)
    color = np.zeros((h, w, 3), np.uint8)
    for i, (x, y) in enumerate(pts):
        if 0 <= x < w and 0 <= y < h:
            core[y, x] = True
            color[y, x] = BOIS if i in (0, len(pts) - 1, len(pts) - 2) else BOIS_CLAIR
    ring = np.zeros_like(core)
    ring[1:] |= core[:-1]
    ring[:-1] |= core[1:]
    ring[:, 1:] |= core[:, :-1]
    ring[:, :-1] |= core[:, 1:]
    ring &= ~core
    out = img.copy()
    body = img[:, :, 3] > 0
    if in_front:
        out[ring] = (*ENCRE, 255)
        out[core, :3] = color[core]
        out[core, 3] = 255
    else:
        free = ~body
        out[ring & free] = (*ENCRE, 255)
        out[core & free, :3] = color[core & free]
        out[core & free, 3] = 255
    for (x, y) in hands:
        if 0 <= x < w and 0 <= y < h:
            out[y, x] = (*skin, 255)
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if 0 <= x + dx < w and 0 <= y + dy < h and not core[y + dy, x + dx] and out[y + dy, x + dx, 3] == 0:
                    out[y + dy, x + dx] = (*ENCRE, 255)
    return out


def big(img: np.ndarray) -> np.ndarray:
    """Une case de 32 au milieu d'une case de 64."""
    out = np.zeros((BIG, BIG, 4), np.uint8)
    out[OFF:OFF + SMALL, OFF:OFF + SMALL] = img
    return out


def shifted(p: tuple, d: tuple) -> tuple:
    return (p[0] + d[0], p[1] + d[1])


# --- Les animations (dessinées de face, de profil droit et de dos ; la gauche est le miroir) -----

def slung(lot: Lot3, img: np.ndarray, facing: str, dy: int = 0) -> np.ndarray:
    """Le bâton porté en travers du dos (pendant l'offrande et le kabary)."""
    if facing == "down":
        return paint_staff(img, line((6, 27 + dy), (25, 6 + dy)), False, [], lot.skin)
    if facing == "right":
        return paint_staff(img, line((7, 27 + dy), (12, 4 + dy)), False, [], lot.skin)
    return paint_staff(img, line((8, 25 + dy), (24, 7 + dy)), True, [], lot.skin)


def lying(img: np.ndarray, facing: str, lot: Lot3) -> np.ndarray:
    """Le bâton tombé au sol, à côté du héros."""
    pts = {"down": line((0, 28), (11, 30)), "right": line((18, 30), (31, 28)), "up": line((20, 30), (31, 27))}[facing]
    return paint_staff(img, pts, False, [], lot.skin)


def held(lot: Lot3, img: np.ndarray, facing: str, grip: tuple, angle: float, reach=REACH, butt=BUTT,
         in_front=None, flat=1.0) -> np.ndarray:
    front = (facing != "up") if in_front is None else in_front
    return paint_staff(img, staff_from(grip, angle, reach, butt, flat), front, [grip], lot.skin)


def combat_idle(lot, facing):
    return [held(lot, lot.frame("idle", facing, i), facing, lot.hand("idle", facing, i), STANCE[facing])
            for i in range(4)]


def combat_run(lot, facing):
    wobble = [0, 4, 8, 4, 0, -4]
    return [held(lot, lot.frame("run", facing, i), facing, lot.hand("run", facing, i), STANCE[facing] + wobble[i])
            for i in range(6)]


def dodge(lot, facing):
    frames = []
    for n, i in enumerate([1, 2, 3, 4, 5]):
        body = lot.frame("run", facing, i)
        grip = lot.hand("run", facing, i)
        lean = [1, 2, 2, 1, 0][n]
        if facing == "right":
            body = leaned(body, lean)
        else:
            body = crouched(body, min(lean, 1))
            grip = shifted(grip, (0, min(lean, 1)))
        frames.append(held(lot, body, facing, grip, STANCE[facing] - 12, reach=12))
    return frames


def guard_pose(lot, facing, i, back=0, tilt=0):
    body = lot.frame("idle", facing, i)
    hy = lot.hand("idle", facing, i)[1]
    d = toward(facing, -back)
    body = moved(body, *d)
    if facing in ("down", "up"):
        left, right = (4, hy - 1 - tilt), (27, hy - 1 + tilt)
        a, b = lot.hand("idle", facing, i), lot.hand("idle", facing, i, "other")
        grips = [shifted((a[0], hy - 1), d), shifted((b[0], hy - 1), d)]
        pts = line(shifted(left, d), shifted(right, d))
        return paint_staff(body, pts, facing == "down", grips if facing == "down" else [], lot.skin)
    # De profil : le bâton tenu debout juste devant le héros, hors de sa silhouette (visage
    # compris), pour qu'il se lise même sur une veste sombre.
    front = np.nonzero(body[max(hy - 15, 0):hy + 6, :, 3].any(axis=0))[0]
    x = (int(front.max()) + 2) if front.size else lot.hand("idle", facing, i)[0] + 4
    pts = line(shifted((x + tilt, hy - 15), d), shifted((x - tilt, hy + 5), d))
    return paint_staff(body, pts, True, [shifted((x, hy - 1), d)], lot.skin)


def guard(lot, facing):
    return [guard_pose(lot, facing, i) for i in (0, 2)]


def guard_hit(lot, facing):
    return [guard_pose(lot, facing, 0, back, tilt) for back, tilt in ((1, 1), (2, 2), (1, 0))]


def hurt(lot, facing):
    frames = []
    for (back, lean), drop in zip(((1, 1), (2, 1), (1, 0)), RECOIL[facing]):
        d = toward(facing, -back)
        body = moved(lot.frame("idle", facing, 0), *d)
        if facing == "right":
            body = leaned(body, -lean)
        grip = shifted(lot.hand("idle", facing, 0), d)
        frames.append(held(lot, body, facing, grip, STANCE[facing] + drop))
    return frames


def faint(lot, facing):
    idle = lot.frame("idle", facing, 0)
    grip = lot.hand("idle", facing, 0)
    d = toward(facing, -1)
    f0 = held(lot, leaned(moved(idle, *d), -1) if facing == "right" else moved(idle, *d), facing,
              shifted(grip, d), FALL[facing][0])
    f1 = held(lot, knelt(idle, 2), facing, shifted(grip, (0, 2)), FALL[facing][1], reach=13)
    f2 = lying(knelt(idle, 4), facing, lot)
    f3 = lying(knelt(idle, 5), facing, lot)
    f4 = lying(lot.frame("sleep_sit", facing, 0), facing, lot)
    f5 = lying(lot.frame("sleep_sit", facing, 1), facing, lot)
    return [f0, f1, f2, f3, f4, f5]


def get_up(lot, facing):
    idle = lot.frame("idle", facing, 0)
    grip = lot.hand("idle", facing, 0)
    return [
        lying(lot.frame("sleep_sit", facing, 0), facing, lot),
        lying(knelt(idle, 4), facing, lot),
        held(lot, knelt(idle, 2), facing, shifted(grip, (0, 2)), FALL[facing][0]),
        held(lot, idle, facing, grip, STANCE[facing]),
    ]


def offer(lot, facing):
    frames = []
    for i, (fwd, bow) in enumerate(((0, 0), (0, 1), (1, 1), (1, 1), (1, 1), (0, 0))):
        body = moved(crouched(lot.frame("queue", facing, i), bow), *toward(facing, fwd))
        frames.append(slung(lot, body, facing, bow))
    return frames


def kabary(lot, facing):
    return [slung(lot, lot.frame("wave", facing, i), facing) for i in range(6)]


# Les trois coups : (angle relatif au regard, longueur, avancée du corps, buste penché/ramassé).
# Un angle qui diminue = un coup droit (de la droite vers l'avant, puis vers la gauche) ; qui
# augmente = un revers. La même suite vaut pour les trois directions dessinées.
SWINGS = {
    "attack_1": [(+130, 13, -1, 0), (+25, 19, 1, 1), (-40, 17, 2, 1), (-60, 15, 1, 0)],
    "attack_2": [(-80, 14, 0, 0), (+5, 19, 1, 1), (+55, 17, 2, 1), (+70, 15, 1, 0)],
}


def swing(lot, facing, name):
    frames = []
    for rel, reach, lunge, bend in SWINGS[name]:
        d = toward(facing, lunge)
        body = lot.frame("idle", facing, 0)
        grip = lot.hand("idle", facing, 0)
        if facing == "right":
            body = leaned(body, bend)
            grip = shifted(grip, (bend, 0))
        else:
            body = crouched(body, bend)
            grip = shifted(grip, (0, bend))
        body, grip = moved(big(body), *d), shifted(shifted(grip, (OFF, OFF)), d)
        angle = FACING[facing] + rel
        # De dos, le bâton passe derrière le corps quand il pointe vers l'avant (vers le haut).
        front = facing != "up" or math.sin(math.radians(angle)) > -0.3
        frames.append(held(lot, body, facing, grip, angle, reach, BUTT, front, FLAT))
    return frames


def overhead(lot, facing):
    """Le 3e coup : le bâton levé au-dessus de la tête, puis abattu devant, le corps ramassé."""
    mirrored = facing == "down"  # de face, on lève la main droite du héros (à gauche de l'écran)
    frames = []
    raise_angles = {"down": [-100, -92], "right": [-80, -108], "up": [-80, -95]}[facing]
    for n, i in enumerate((1, 2)):
        body = big(lot.frame("wave", facing, i, mirrored))
        grip = shifted(lot.hand("wave", facing, i, "staff", mirrored), (OFF, OFF))
        front = facing == "up" or (facing == "right" and n == 0)
        frames.append(held(lot, body, facing, grip, raise_angles[n], 13 + n, 3, front))
    for lunge, bend, reach in ((2, 1, 20), (2, 2, 18), (1, 1, 16)):
        body = lot.frame("idle", facing, 0)
        grip = lot.hand("idle", facing, 0)
        body = crouched(body, bend) if facing != "right" else leaned(crouched(body, bend - 1), 1)
        grip = shifted(grip, (0, bend) if facing != "right" else (1, bend - 1))
        d = toward(facing, lunge)
        grip = shifted(shifted(grip, toward(facing, 2)), d)
        body = moved(big(body), *d)
        # De dos, le bâton abattu tout droit serait caché par le corps : on l'abat un peu à droite.
        angle = FACING[facing] + (24 if facing == "up" else 0)
        frames.append(held(lot, body, facing, shifted(grip, (OFF, OFF)), angle, reach, BUTT,
                           facing != "up", 0.7))
    body = big(lot.frame("idle", facing, 0))
    frames.append(held(lot, body, facing, shifted(lot.hand("idle", facing, 0), (OFF, OFF)), STANCE[facing]))
    return frames


# name: (fonction, images/s, boucle, case, zone touchable, libellé)
STANDING = [-7, -24, 14, 24]
ANIMATIONS = {
    "combat_idle": (combat_idle, 6, True, SMALL, STANDING, "En garde, bâton en main"),
    "combat_run": (combat_run, 14, True, SMALL, STANDING, "Courir, bâton en main"),
    "attack_1": (lambda l, f: swing(l, f, "attack_1"), 14, False, BIG, STANDING, "1er coup, balayage"),
    "attack_2": (lambda l, f: swing(l, f, "attack_2"), 14, False, BIG, STANDING, "2e coup, revers"),
    "attack_3": (overhead, 12, False, BIG, [-7, -22, 14, 22], "3e coup, de haut en bas"),
    "dodge": (dodge, 16, False, SMALL, [-6, -22, 12, 22], "Esquive : un pas rapide, le corps penché"),
    "guard": (guard, 4, True, SMALL, STANDING, "Parade, bâton en travers"),
    "guard_hit": (guard_hit, 12, False, SMALL, STANDING, "La parade encaisse un coup"),
    "hurt": (hurt, 12, False, SMALL, STANDING, "Touché, recul"),
    "faint": (faint, 8, False, SMALL, [-7, -18, 14, 18], "S'évanouir : à genoux, puis assis"),
    "get_up": (get_up, 8, False, SMALL, [-7, -20, 14, 20], "Se relever"),
    "offer": (offer, 8, False, SMALL, STANDING, "Tendre une offrande à deux mains"),
    "kabary": (kabary, 8, False, SMALL, STANDING, "Geste de parole, main levée"),
}
ACTIVE = {"attack_1": [1], "attack_2": [1], "attack_3": [2, 3]}
# La zone frappée, relative aux pieds (x, y, largeur, hauteur).
HITBOX = {"down": [-14, -10, 28, 20], "left": [-30, -22, 24, 22], "right": [6, -22, 24, 22], "up": [-14, -34, 28, 20]}


def build(lot: Lot3, key: str):
    sheets = {SMALL: [], BIG: []}
    animations = {}
    for name, (fn, fps, loop, cell, hurtbox, label) in ANIMATIONS.items():
        drawn = {f: fn(lot, f) for f in ("down", "right", "up")}
        drawn["left"] = [img[:, ::-1].copy() for img in drawn["right"]]
        rows = {}
        for facing in DIRECTIONS:
            rows[facing] = len(sheets[cell])
            sheets[cell].append(drawn[facing])
        entry = {
            "label": label, "atlas": "combat" if cell == SMALL else "attack",
            "cell": [cell, cell], "anchor": list(ANCHOR if cell == SMALL else BIG_ANCHOR),
            "fps": fps, "loop": loop, "frames": len(drawn["down"]), "rows": rows, "hurtbox": hurtbox,
        }
        if name in ACTIVE:
            entry["active_frames"] = ACTIVE[name]
            entry["hitbox"] = HITBOX
        animations[name] = entry
    atlases = {}
    for cell, rows in sheets.items():
        columns = max(len(r) for r in rows)
        atlas = np.zeros((cell * len(rows), cell * columns, 4), np.uint8)
        for r, frames in enumerate(rows):
            for c, img in enumerate(frames):
                atlas[r * cell:(r + 1) * cell, c * cell:(c + 1) * cell] = img
        atlases[cell] = atlas
    data = {
        "character": key, "cell": [SMALL, SMALL], "anchor": list(ANCHOR), "display_scale": 2,
        "atlases": {"combat": f"{key}_combat_atlas.png", "attack": f"{key}_attack_atlas.png"},
        "animations": animations,
    }
    return atlases, data


def preview(lot_atlases: dict, data: dict, out: Path, key: str, scale: int = 4):
    """Une planche lisible (fond d'herbe, × scale) et une animation GIF de tout l'enchaînement."""
    rows = []
    for name, a in data["animations"].items():
        cell = a["cell"][0]
        atlas = lot_atlases[cell]
        for facing in ("down", "right", "up"):
            r = a["rows"][facing]
            strip = [atlas[r * cell:(r + 1) * cell, c * cell:(c + 1) * cell] for c in range(a["frames"])]
            rows.append((name, cell, strip))
    width = max(sum(BIG for _ in strip) for _, _, strip in rows)
    sheet = Image.new("RGBA", (width, BIG * len(rows)), (*HERBE, 255))
    for r, (name, cell, strip) in enumerate(rows):
        for c, img in enumerate(strip):
            o = (BIG - cell) // 2
            sheet.alpha_composite(Image.fromarray(img), (c * BIG + o, r * BIG + o))
    sheet.resize((sheet.width * scale // 2, sheet.height * scale // 2), Image.NEAREST).save(out / f"_planche_{key}.png")
    # Le GIF : les quatre directions côte à côte, toutes les animations l'une après l'autre.
    frames, durations = [], []
    order = ["combat_idle", "attack_1", "attack_2", "attack_3", "combat_idle", "guard", "guard_hit", "hurt",
             "dodge", "combat_run", "faint", "get_up", "offer", "kabary"]
    for name in order:
        a = data["animations"][name]
        cell = a["cell"][0]
        atlas = lot_atlases[cell]
        repeat = 2 if a["loop"] else 1
        for k in range(a["frames"] * repeat):
            c = k % a["frames"]
            canvas = Image.new("RGBA", (BIG * 4, BIG), (*HERBE, 255))
            for i, facing in enumerate(DIRECTIONS):
                r = a["rows"][facing]
                img = atlas[r * cell:(r + 1) * cell, c * cell:(c + 1) * cell]
                o = (BIG - cell) // 2
                canvas.alpha_composite(Image.fromarray(img), (i * BIG + o, o))
            frames.append(canvas.convert("RGB").resize((BIG * 4 * scale, BIG * scale), Image.NEAREST))
            durations.append(int(1000 / a["fps"]) + (300 if (not a["loop"] and c == a["frames"] - 1) else 0))
    frames[0].save(out / f"_demo_{key}.gif", save_all=True, append_images=frames[1:], duration=durations, loop=0)


def main(characters: Path, out: Path):
    out.mkdir(parents=True, exist_ok=True)
    for key in KEYS:
        lot = Lot3(characters, key)
        atlases, data = build(lot, key)
        Image.fromarray(atlases[SMALL]).save(out / f"{key}_combat_atlas.png")
        Image.fromarray(atlases[BIG]).save(out / f"{key}_attack_atlas.png")
        (out / f"{key}_combat.json").write_text(json.dumps(data, indent=1, ensure_ascii=False), encoding="utf-8")
        preview(atlases, data, out, key)
        print(key, "ok :", {c: a.shape[:2] for c, a in atlases.items()})


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
