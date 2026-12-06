"""Lot 8a : petite boîte à outils pour dessiner des effets et des icônes en pixel art.

Une image est un tableau numpy (hauteur, largeur, 4) en RGBA. On pose des pixels entiers, sans
flou ni anticrénelage. La transparence ne prend que quelques valeurs (OPAQUE, VOILE, SOUFFLE) :
un effet qui s'efface se dessine surtout en tramage (un pixel sur deux), comme au lot 10.
"""
import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

# --- La palette du lot 1 (palette_28) et les couleurs déjà ajoutées (lot 10) ----------------------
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
BLANC = (244, 240, 230)
GRIS = (207, 200, 186)
PAILLE = (201, 163, 94)
BOIS = (107, 66, 38)
SOUS_BOIS = (16, 44, 36)
HERBE = (96, 146, 62)
TERRE_OMBRE = (160, 122, 80)
LAT_CLAIR = (188, 116, 80)
LAT_POUSSIERE = (166, 92, 64)
LAT_OMBRE = (132, 70, 48)
EAU_CLAIRE = (100, 182, 186)
BOIS_CLAIR = (160, 122, 80)

# --- Les couleurs ajoutées par ce lot (listées dans le LISEZMOI) -------------------------------------
OR_PALE = (248, 208, 128)   # l'ocre éclairé : le cœur d'une lueur (hasina, offrande)
FADY_SOMBRE = (128, 28, 44)  # l'ombre du rouge fady : le contour d'un fady brisé, le fond d'une jauge
NEW_COLORS = {"or_pale": OR_PALE, "fady_sombre": FADY_SOMBRE}

# Les transparences permises.
OPAQUE = 255
VOILE = 176     # une brume, une lueur
SOUFFLE = 96    # presque rien : le bord d'une lueur


def blank(w: int, h: int) -> np.ndarray:
    return np.zeros((h, w, 4), np.uint8)


def put(img: np.ndarray, x: int, y: int, color: tuple, alpha: int = OPAQUE) -> None:
    h, w = img.shape[:2]
    if 0 <= x < w and 0 <= y < h:
        img[y, x] = (*color, alpha)


def put_under(img: np.ndarray, x: int, y: int, color: tuple, alpha: int = OPAQUE) -> None:
    """Pose un pixel seulement là où il n'y a rien encore (dessiner « derrière »)."""
    h, w = img.shape[:2]
    if 0 <= x < w and 0 <= y < h and img[y, x, 3] == 0:
        img[y, x] = (*color, alpha)


def fill(img: np.ndarray, mask: np.ndarray, color: tuple, alpha: int = OPAQUE) -> None:
    img[mask] = (*color, alpha)


def ellipse_mask(w: int, h: int, cx: float, cy: float, rx: float, ry: float) -> np.ndarray:
    """Un disque (aplati : ry < rx pour un cercle posé au sol, vu en 3/4)."""
    ys, xs = np.mgrid[0:h, 0:w]
    rx, ry = max(rx, 0.5), max(ry, 0.5)
    return ((xs + 0.5 - cx) / rx) ** 2 + ((ys + 0.5 - cy) / ry) ** 2 <= 1.0


def ring_mask(w: int, h: int, cx: float, cy: float, rx: float, ry: float, width: float = 1.0) -> np.ndarray:
    """Un anneau d'un pixel (ou plus) : le disque moins son intérieur."""
    outer = ellipse_mask(w, h, cx, cy, rx, ry)
    inner = ellipse_mask(w, h, cx, cy, rx - width, ry - width * ry / max(rx, 0.5))
    return outer & ~inner


def polygon_mask(w: int, h: int, points: list) -> np.ndarray:
    im = Image.new("L", (w, h), 0)
    if len(points) >= 3:
        ImageDraw.Draw(im).polygon([(float(x), float(y)) for x, y in points], fill=255)
    return np.array(im) > 0


def line_points(p0: tuple, p1: tuple) -> list:
    """Les pixels d'un trait d'un pixel, sans coins doublés (pixel perfect)."""
    (x0, y0), (x1, y1) = p0, p1
    n = max(abs(round(x1) - round(x0)), abs(round(y1) - round(y0)), 1)
    pts = []
    for i in range(n + 1):
        p = (round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n))
        if not pts or pts[-1] != p:
            pts.append(p)
    clean = [pts[0]]
    for i in range(1, len(pts) - 1):
        a, b = clean[-1], pts[i + 1]
        if abs(a[0] - b[0]) == 1 and abs(a[1] - b[1]) == 1:
            continue
        clean.append(pts[i])
    if len(pts) > 1:
        clean.append(pts[-1])
    return clean


def draw_line(img: np.ndarray, p0: tuple, p1: tuple, color: tuple, alpha: int = OPAQUE) -> None:
    for x, y in line_points(p0, p1):
        put(img, x, y, color, alpha)


def checker(w: int, h: int, phase: int = 0) -> np.ndarray:
    ys, xs = np.mgrid[0:h, 0:w]
    return (xs + ys + phase) % 2 == 0


def sparse(w: int, h: int, phase: int = 0) -> np.ndarray:
    """Un pixel sur quatre : le dernier souffle d'un effet qui s'efface."""
    ys, xs = np.mgrid[0:h, 0:w]
    return ((xs + phase) % 2 == 0) & ((ys + phase // 2) % 2 == 0)


def outline(img: np.ndarray, color: tuple = ENCRE, alpha: int = OPAQUE, diagonal: bool = False) -> np.ndarray:
    """Un contour d'un pixel autour de tout ce qui est opaque (dessiné dehors seulement)."""
    solid = img[:, :, 3] >= 200
    ring = np.zeros_like(solid)
    ring[1:] |= solid[:-1]
    ring[:-1] |= solid[1:]
    ring[:, 1:] |= solid[:, :-1]
    ring[:, :-1] |= solid[:, 1:]
    if diagonal:
        ring[1:, 1:] |= solid[:-1, :-1]
        ring[:-1, :-1] |= solid[1:, 1:]
        ring[1:, :-1] |= solid[:-1, 1:]
        ring[:-1, 1:] |= solid[1:, :-1]
    ring &= img[:, :, 3] == 0
    out = img.copy()
    out[ring] = (*color, alpha)
    return out


def mirrored(img: np.ndarray) -> np.ndarray:
    return img[:, ::-1].copy()


def doubled(img: np.ndarray, k: int = 2) -> np.ndarray:
    """Agrandi k fois au plus proche (les interfaces sont livrées × 2, comme au lot 7)."""
    return img.repeat(k, axis=0).repeat(k, axis=1)


def paste(dst: np.ndarray, src: np.ndarray, x: int, y: int) -> None:
    """Pose src sur dst (les pixels opaques de src recouvrent dst)."""
    h, w = src.shape[:2]
    H, W = dst.shape[:2]
    for j in range(h):
        for i in range(w):
            if src[j, i, 3] and 0 <= x + i < W and 0 <= y + j < H:
                dst[y + j, x + i] = src[j, i]


# --- Les planches ----------------------------------------------------------------------------------

def strip(frames: list) -> np.ndarray:
    """Les images côte à côte, sur une ligne."""
    h, w = frames[0].shape[:2]
    out = np.zeros((h, w * len(frames), 4), np.uint8)
    for i, f in enumerate(frames):
        out[:, i * w:(i + 1) * w] = f
    return out


def save(img: np.ndarray, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(img, "RGBA").save(path)


def on_background(img: np.ndarray, color: tuple) -> Image.Image:
    bg = Image.new("RGBA", (img.shape[1], img.shape[0]), (*color, 255))
    bg.alpha_composite(Image.fromarray(img, "RGBA"))
    return bg


def write_json(data: dict, path: Path) -> None:
    path.write_text(json.dumps(data, indent=1, ensure_ascii=False), encoding="utf-8")


def angle_point(cx: float, cy: float, angle_deg: float, rx: float, ry: float) -> tuple:
    a = math.radians(angle_deg)
    return (cx + math.cos(a) * rx, cy + math.sin(a) * ry)
