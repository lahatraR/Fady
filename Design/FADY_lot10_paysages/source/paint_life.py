"""Priorité 4 : les petites vies du chapitre 1, dessinées image par image.

- bird.png : un oiseau en vol (un drongo, noir à reflets bleus), 3 images de 7 x 5 : ailes
  hautes, à plat (le vol plané), basses. Son ombre au sol est le même dessin, assombri.
- fanihy.png : une roussette (fanihy) au crépuscule, 3 images de 11 x 6 : la tête dorée, les
  ailes de peau sombre.
- fish.png : un poisson qui saute hors de la rivière, 3 images de 6 x 5 : il monte, il est en
  haut, il retombe. Ventre argenté, dos sombre : il se voit sur l'eau (aux couleurs de l'eau,
  il s'y perdait).
- laundry_line.png : le linge qui sèche (un lamba rayé, une chemise, un tissu bleu, une petite
  serviette) sur une corde entre deux piquets, 4 images de 46 x 28 : du calme (0) au plus fort
  du vent (3), le bas des tissus se soulève et part vers la droite.

Les tailles sont natives (le jeu les affiche × 2). Usage : python paint_life.py <dossier>
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fady_paint import (  # noqa: E402
    BLANC, BOIS, EAU, EAU_PROFONDE, ENCRE, GRIS, JAUNE, JEAN, LITIERE, MAGENTA, NUIT, OCRE,
    PAILLE, TOLE,
)


def frames(rows_list: list, colors: dict) -> Image.Image:
    """Des images côte à côte, chacune décrite par des lignes de lettres ('.' = vide)."""
    h, w = len(rows_list[0]), len(rows_list[0][0])
    rgba = np.zeros((h, w * len(rows_list), 4), np.uint8)
    for k, rows in enumerate(rows_list):
        assert len(rows) == h and all(len(r) == w for r in rows), rows
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch != ".":
                    rgba[y, k * w + x] = (*colors[ch], 255)
    return Image.fromarray(rgba, "RGBA")


BIRD = [
    ["E.....E",
     ".E...E.",
     "..ENE..",
     "...E...",
     "......."],
    [".......",
     ".......",
     "EEENEEE",
     "...E...",
     "......."],
    [".......",
     ".......",
     "..ENE..",
     ".E.E.E.",
     "E.....E"],
]

FANIHY = [
    ["W.........W",
     "WW.......WW",
     ".WW.BHB.WW.",
     "...WBBBW...",
     "....BBB....",
     ".....B....."],
    ["...........",
     "...........",
     "WWWWBHBWWWW",
     ".WW.BBB.WW.",
     "....BBB....",
     ".....B....."],
    ["...........",
     "...........",
     "....BHB....",
     "..WWBBBWW..",
     ".WW.BBB.WW.",
     "WW...B...WW"],
]

FISH = [
    ["....DS",
     "...DS.",
     "..DS..",
     ".SD...",
     "S.S..."],
    ["......",
     ".DDDD.",
     "SSSSSD",
     "S.....",
     "......"],
    ["S.S...",
     ".SD...",
     "..DS..",
     "...DS.",
     "....DS"],
]

# --- Le linge -----------------------------------------------------------------------------------

LINE_W, LINE_H = 46, 28
POLES = (1, 44)
ROPE_Y = 3
# Les tissus : (gauche, droite, longueur, couleur, ombre, rayures).
CLOTHS = [
    (5, 14, 12, MAGENTA, (132, 40, 84), OCRE),     # un lamba rayé
    (17, 25, 9, BLANC, GRIS, None),                # une chemise
    (28, 35, 10, EAU, EAU_PROFONDE, None),         # un tissu bleu
    (38, 41, 7, JAUNE, OCRE, None),                # une petite serviette
]


def rope_y(x: int) -> int:
    """La corde s'affaisse un peu au milieu (2 pixels)."""
    t = (x - POLES[0]) / (POLES[1] - POLES[0])
    return ROPE_Y + int(round(4 * t * (1 - t) * 2))


def laundry_frame(wind: int) -> np.ndarray:
    """Une image du linge : wind = 0 (calme) à 3 (le plus fort du vent)."""
    a = np.zeros((LINE_H, LINE_W, 4), np.uint8)

    def put(x, y, color, alpha=255):
        if 0 <= x < LINE_W and 0 <= y < LINE_H:
            a[y, x] = (*color, alpha)

    # L'ombre au sol, sous la corde (le soleil est en haut à gauche : elle part à droite).
    for x in range(POLES[0] + 3, POLES[1] + 2):
        if x % 2 == 0 or any(left <= x - 2 <= right for left, right, *_ in CLOTHS):
            put(x, LINE_H - 2, NUIT, 70)
    # Les piquets : du bois, un côté dans l'ombre.
    for px in POLES:
        for y in range(ROPE_Y - 1, LINE_H):
            put(px, y, BOIS)
        put(px, ROPE_Y - 2, LITIERE)
        put(px + 1, LINE_H - 1, NUIT, 90)
    # La corde.
    for x in range(POLES[0] + 1, POLES[1]):
        put(x, rope_y(x), PAILLE)
    # Les tissus : le haut tenu par la corde, le bas soulevé par le vent.
    for left, right, length, color, shade, stripes in CLOTHS:
        top = max(rope_y(left), rope_y(right)) + 1
        bottom = top + length - 1 - (1 if wind == 3 else 0)
        for y in range(top, bottom + 1):
            depth = (y - top) / max(length - 1, 1)
            shift = int(round(wind * 0.7 * depth * depth))
            for x in range(left, right + 1):
                c = color
                if stripes is not None and (y - top) % 4 == 2:
                    c = stripes
                if x == right or y == bottom:
                    c = shade
                put(x + shift, y, c)
        # Les pinces à linge.
        put(left, top - 1, LITIERE)
        put(right, top - 1, LITIERE)
    # La chemise a des manches : deux pixels de chaque côté, en haut.
    left, right = CLOTHS[1][0], CLOTHS[1][1]
    top = max(rope_y(left), rope_y(right)) + 1
    for y in (top + 1, top + 2):
        put(left - 1, y, GRIS)
        put(right + 1, y, GRIS)
    return a


def main(out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    frames(BIRD, {"E": ENCRE, "N": JEAN}).save(out / "bird.png")
    frames(FANIHY, {"W": ENCRE, "B": BOIS, "H": PAILLE}).save(out / "fanihy.png")
    frames(FISH, {"S": BLANC, "D": TOLE}).save(out / "fish.png")
    sheet = np.concatenate([laundry_frame(k) for k in range(4)], axis=1)
    Image.fromarray(sheet, "RGBA").save(out / "laundry_line.png")
    # Aperçu, × 4, sur l'herbe.
    preview = Image.new("RGBA", (200, 70), (96, 146, 62, 255))
    preview.alpha_composite(Image.open(out / "laundry_line.png"), (4, 4))
    x = 4
    for name in ("bird", "fanihy", "fish"):
        img = Image.open(out / f"{name}.png")
        preview.alpha_composite(img, (x, 40))
        x += img.width + 8
    preview.resize((800, 280), Image.NEAREST).save(out / "_apercu_vie.png")
    print("bird.png fanihy.png fish.png laundry_line.png _apercu_vie.png")


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "ambiance")
