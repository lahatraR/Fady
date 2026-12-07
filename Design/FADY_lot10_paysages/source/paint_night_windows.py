"""Priorité 4 : les fenêtres éclairées, la nuit.

Pour chaque maison qui a des fenêtres, un dessin de la même taille qu'elle : transparent, sauf
ses carreaux, allumés. Le jeu le pose sur la maison (Decor.night_texture) et l'allume quand le
jour baisse (NightLights). Les carreaux sont ceux que retiennent les scripts des maisons
(Design/FADY_lot10d_village/source : Sheet.pane) : on repeint la maison pour les connaître,
sans rien changer à son dessin.

Dans un carreau, chaque couleur de la vitre de jour prend sa couleur de nuit : le noir du
carreau devient la lumière, le haut sombre (sous le linteau) un ton plus chaud, le reflet un
point plus clair. Le dessin du carreau (son haut, son reflet) reste donc lisible. Les montants
et les rideaux restent tels quels, sombres devant la lumière.

Une lampe (la maison de famille, la maison de briques, l'ancien) donne une lumière jaune ; le
feu de l'ombiasy, une lumière orange.

Fichiers écrits : night_<maison>.png (taille native, affichés × 2 comme la maison) et
_apercu_fenetres.png (chaque maison de jour, et de nuit avec ses fenêtres, × 3).

Usage : python paint_night_windows.py <dossier de sortie>
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parents[1] / "FADY_lot10d_village" / "source"))
from fady_paint import EAU_CLAIRE, EAU_PROFONDE, LAT_OMBRE, NUIT  # noqa: E402
import paint_buildings  # noqa: E402
import paint_homes  # noqa: E402
import paint_village  # noqa: E402

# Ce que devient chaque couleur de la vitre, la nuit : (le noir, le haut, le reflet, la lueur).
LAMP = {NUIT: (248, 198, 108), EAU_PROFONDE: (226, 152, 62), EAU_CLAIRE: (255, 230, 164),
        LAT_OMBRE: (255, 214, 130)}
FIRE = {NUIT: (236, 142, 60), EAU_PROFONDE: (200, 104, 44), EAU_CLAIRE: (255, 204, 120),
        LAT_OMBRE: (255, 190, 96)}

HOUSES = [
    ("family_house", lambda: paint_village.family_house()[0], LAMP),
    ("brick_house", lambda: paint_buildings.brick_house()[0], LAMP),
    ("elder_house", lambda: paint_homes.elder_house()[0], LAMP),
    ("ombiasy_house", lambda: paint_homes.ombiasy_house()[0], FIRE),
]


def night_windows(sheet, colors: dict) -> np.ndarray:
    """Le dessin des carreaux allumés d'une maison : (h, w, 4), transparent ailleurs."""
    out = np.zeros_like(sheet.a)
    for x0, y0, x1, y1 in sheet.panes:
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                color = tuple(int(v) for v in sheet.a[y, x, :3])
                if color in colors:
                    out[y, x] = (*colors[color], 255)
    return out


def preview(pairs: list, path: Path, scale: int = 3) -> None:
    """Chaque maison de jour, puis de nuit (assombrie, bleuie) avec ses fenêtres."""
    gap = 8
    width = sum(day.shape[1] for day, _ in pairs) + gap * (len(pairs) + 1)
    height = max(day.shape[0] for day, _ in pairs) * 2 + gap * 3
    sheet = np.zeros((height, width, 4), np.uint8)
    sheet[..., :3] = (20, 14, 10)
    sheet[..., 3] = 255
    x = gap
    for day, glow in pairs:
        h, w = day.shape[:2]
        for row, image in ((gap, day), (gap * 2 + h, None)):
            if image is None:
                image = day.copy()
                image[..., :3] = (image[..., :3] * np.array([0.3, 0.34, 0.5])).astype(np.uint8)
                lit = glow[..., 3] > 0
                image[lit] = glow[lit]
            alpha = image[..., 3:4] / 255.0
            region = sheet[row:row + h, x:x + w, :3]
            sheet[row:row + h, x:x + w, :3] = (image[..., :3] * alpha + region * (1 - alpha)).astype(np.uint8)
        x += w + gap
    big = Image.fromarray(sheet, "RGBA").resize((width * scale, height * scale), Image.NEAREST)
    big.save(path)


def main(out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    pairs = []
    for name, paint, colors in HOUSES:
        sheet = paint()
        glow = night_windows(sheet, colors)
        Image.fromarray(glow, "RGBA").save(out / ("night_%s.png" % name))
        pairs.append((sheet.a, glow))
        print("night_%s.png" % name, "%d carreaux" % len(sheet.panes))
    preview(pairs, out / "_apercu_fenetres.png")


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else HERE.parent / "ambiance")
