"""Lot 9, étape 6 : la voiture de l'acheteur.

- buyer_car_move.png : la voiture d'Andriamatoa Rakotobe, quand il arrive au village à la fin
  du chapitre 1. C'est la forme du vieux taxi du lot 4 (vehicles/taxi_move.png : 4 directions,
  4 images, case 56 x 34, point d'ancrage 28,31), repeinte : une carrosserie bleu nuit, propre
  et brillante, au lieu du beige fatigué ; et elle ne fume pas, elle est neuve.

Le repeint suit les ombres du lot 1 : le beige (« taxi ») devient « jean », son ombre
(« paille ») devient « nuit », la ligne la plus sombre (« bois ») devient « encre », et le
reflet du toit (« crème ») devient « ciel ». Les vitres, les roues, les phares et les feux
restent ceux du taxi. Les pixels à demi transparents (la fumée du pot) sont effacés.

Usage : python paint_car.py <dossier de sortie> [--preview <dossier des aperçus>]
Le dossier de sortie reçoit buyer_car_move.png et buyer_car.json (l'entrée de
vehicles/vehicles.json).
"""
import json
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
DESIGN = HERE.parents[1]
sys.path.insert(0, str(DESIGN / "FADY_lot1_bible" / "source"))
from pal28 import P  # noqa: E402

TAXI = DESIGN / "FADY_lot4_foules" / "vehicles" / "taxi_move.png"
REPAINT = {"taxi": "jean", "paille": "nuit", "bois": "encre", "creme": "ciel"}
ENTRY = {
    "label": "Voiture de l'acheteur (bleu nuit, neuve)",
    "cell": [56, 34],
    "anchor": [28, 31],
    "animations": {
        "move": {"frames": 4, "fps": 8, "loop": True,
                 "rows": {"down": 0, "left": 1, "right": 2, "up": 3}},
    },
}


def rgb(name: str) -> tuple:
    c = P[name].lstrip("#")
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


def repaint(sheet: Image.Image) -> Image.Image:
    table = {rgb(old): rgb(new) for old, new in REPAINT.items()}
    out = sheet.convert("RGBA").copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            if a < 255:  # la fumée du pot : une voiture neuve ne fume pas
                px[x, y] = (0, 0, 0, 0)
                continue
            if (r, g, b) in table:
                px[x, y] = table[(r, g, b)] + (255,)
    return out


def check(sheet: Image.Image) -> None:
    allowed = {rgb(k) for k in P}
    for r, g, b, a in sheet.getdata():
        assert a in (0, 255), "pixel à demi transparent"
        assert a == 0 or (r, g, b) in allowed, f"couleur hors palette : {(r, g, b)}"
    for old in REPAINT:
        assert rgb(old) not in {p[:3] for p in sheet.getdata() if p[3]}, f"{old} est resté"


def preview(sheet: Image.Image, folder: Path) -> None:
    w, h = ENTRY["cell"]
    scale = 4
    board = Image.new("RGBA", (w * 4 * scale + 40, h * 4 * scale + 40), rgb("terre") + (255,))
    for row in range(4):
        for f in range(4):
            cell = sheet.crop((f * w, row * h, (f + 1) * w, (row + 1) * h))
            big = cell.resize((w * scale, h * scale), Image.NEAREST)
            board.alpha_composite(big, (20 + f * w * scale, 20 + row * h * scale))
    board.save(folder / "_apercu_buyer_car.png")


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    sheet = repaint(Image.open(TAXI))
    check(sheet)
    sheet.save(out / "buyer_car_move.png")
    (out / "buyer_car.json").write_bytes(
        (json.dumps({"buyer_car": ENTRY}, ensure_ascii=False, indent=1) + "\n").encode("utf-8"))
    if "--preview" in sys.argv:
        preview(sheet, Path(sys.argv[sys.argv.index("--preview") + 1]))
    print("buyer_car_move.png", sheet.size)


if __name__ == "__main__":
    main()
