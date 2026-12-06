"""Lot 10b : les petits dessins de l'ambiance.

- light_halo.png : le halo d'une lampe ou d'un foyer, la nuit (96 x 96, en anneaux nets : une
  lumière en pixel art, pas un dégradé flou). Blanc : la couleur vient de la lumière du jeu.
- leaf_a.png, leaf_b.png : une feuille qui tombe (4 x 3).
- smoke_puff.png : une bouffée de fumée du foyer (6 x 6).

Usage : python paint_ambiance.py <dossier de sortie>
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fady_paint import CENDRE, FORET, HERBE, HERBE_SOLEIL, JAUNE, LITIERE  # noqa: E402

# Les anneaux du halo : (rayon relatif, intensité). Du centre vers le bord.
RINGS = [(0.22, 1.0), (0.45, 0.62), (0.7, 0.34), (1.0, 0.14)]
# Une frange tramée entre deux anneaux (un pixel sur deux) : le passage reste doux sans flou.
DITHER = 0.05


def halo(size: int = 96) -> Image.Image:
    c = (size - 1) / 2
    ys, xs = np.mgrid[0:size, 0:size]
    d = np.hypot(xs - c, ys - c) / (size / 2)
    out = np.zeros((size, size), float)
    checker = (xs + ys) % 2 == 0
    for i, (r, v) in enumerate(RINGS):
        inner = RINGS[i - 1][0] if i else 0.0
        ring = (d >= inner) & (d < r)
        out[ring] = v
        # Juste au-delà du bord de l'anneau : un pixel sur deux garde son intensité.
        fringe = (d >= r) & (d < r + DITHER) & checker
        nxt = RINGS[i + 1][1] if i + 1 < len(RINGS) else 0.0
        out[fringe] = np.maximum(out[fringe], (v + nxt) / 2)
    alpha = (out * 255).astype(np.uint8)
    rgba = np.zeros((size, size, 4), np.uint8)
    rgba[..., :3] = 255
    rgba[..., 3] = alpha
    return Image.fromarray(rgba, "RGBA")


def sprite(rows: list[str], colors: dict) -> Image.Image:
    h, w = len(rows), len(rows[0])
    rgba = np.zeros((h, w, 4), np.uint8)
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch != ".":
                rgba[y, x] = (*colors[ch], 255)
    return Image.fromarray(rgba, "RGBA")


def main(out: Path):
    out.mkdir(parents=True, exist_ok=True)
    halo().save(out / "light_halo.png")
    # Deux feuilles : une verte, une jaunie (la couleur exacte varie dans le jeu, en douceur).
    sprite([".hg.",
            "hgf.",
            ".f.."], {"h": HERBE_SOLEIL, "g": HERBE, "f": FORET}).save(out / "leaf_a.png")
    sprite(["..jl",
            ".jl.",
            "l..."], {"j": JAUNE, "l": LITIERE}).save(out / "leaf_b.png")
    sprite(["..cc..",
            ".cbbc.",
            "cbbbbc",
            "cbbbbc",
            ".cbbc.",
            "..cc.."], {"b": (214, 210, 200), "c": CENDRE}).save(out / "smoke_puff.png")
    # Aperçu, x 4 sur la nuit.
    preview = Image.new("RGBA", (220, 110), (28, 36, 64, 255))
    preview.alpha_composite(halo().resize((96, 96), Image.NEAREST), (6, 6))
    for i, name in enumerate(("leaf_a", "leaf_b", "smoke_puff")):
        img = Image.open(out / f"{name}.png")
        preview.alpha_composite(img.resize((img.width * 4, img.height * 4), Image.NEAREST), (120 + i * 32, 40))
    preview.resize((440, 220), Image.NEAREST).save(out / "_apercu_ambiance.png")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
