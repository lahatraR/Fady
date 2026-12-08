"""Lot 9 : les portraits des nouveaux personnages (96 x 96, comme ceux du lot 1).

Ils sont dessinés par le script du lot 1 (Design/FADY_lot1_bible/source/portrait.py), étape par
étape (cheveux, buste, tête, visage, chapeau, contour), avec ce qui leur est propre :
- l'acheteur, Andriamatoa Rakotobe : son sourire est poli, la bouche fermée (les yeux, eux, ne
  sourient pas) ; et « le masque tombé » (mask_off), pour plus tard : le visage froid, les
  sourcils bas, un coin de la bouche relevé ;
- l'homme de main : le visage dur, le crâne rasé sous une casquette sombre, un tee-shirt gris ;
- le voleur de zébus : un tissu sur le bas du visage (comme les pilleurs du lot 8b) et sa
  corde roulée en bandoulière ; ses yeux disent tout ;
- les habitants du village (étape 4), habillés comme leur personnage (le satroka d'Ingahy Rabe) ;
- Miantra Vahantrasoa (étape 5) : ses tresses, et la sangle de son sac d'ordinateur.

Six expressions chacun (neutral, joy, sadness, anger, surprise, embarrassment), dans
<sortie>/<clé>/<clé>_portrait_<expression>.png, comme le jeu les cherche (ui/dialogue/portraits.gd).

Usage : python paint_portraits.py <dossier de sortie> [--preview <dossier des aperçus>]
"""
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
DESIGN = HERE.parents[1]
sys.path.insert(0, str(DESIGN / "FADY_lot1_bible" / "source"))
import portrait as pt  # noqa: E402
from pal28 import SHADE  # noqa: E402

PORTRAITS = {
    "buyer": dict(name="Andriamatoa Rakotobe", age="adult", skin="peau2", hair="graying",
                  top=("jacket", "taxi", "blanc"), polite=True, extra=["mask_off"]),
    "henchman": dict(name="L'homme de main", age="adult", skin="peau2", hair="shaved",
                     top=("tshirt", "tole"), stern=True, cap="nuit"),
    "zebu_thief": dict(name="Le voleur de zébus", age="adult", skin="peau3", hair="coily",
                       top=("shirt", "eucalyptus"), cloth="jean", rope=True),
    # Les habitants du village (étape 4), habillés comme leur personnage.
    "rabe": dict(name="Ingahy Rabe", age="elder", skin="peau2", hair="white", top=("shirt", "tole"),
                 lamba=("paille", "laterite"), satroka=True),
    "bezaka": dict(name="Ingahy Bezaka", age="adult", skin="peau1", hair="coily", top=("tank", "ocre"),
                   straw_hat=True),
    "hanta": dict(name="Ramatoa Hanta", age="adult", skin="peau3", hair="scarf", scarf_col="paille",
                  top=("blouse", "laterite"), earrings=True),
    "fanja": dict(name="Ramatoa Fanja", age="adult", skin="peau4", hair="bun", top=("blouse", "jacaranda"),
                  lamba=("blanc", "jacaranda"), earrings=True),
    "kiady": dict(name="Kiady", age="kid", skin="peau4", hair="coily", top=("tshirt", "jaune")),
    # Miantra Vahantrasoa (étape 5) : ses tresses, son tee-shirt bleu ciel, des boucles
    # d'oreilles, et la sangle de son sac d'ordinateur en travers de la poitrine.
    "miantra": dict(name="Miantra Vahantrasoa", age="adult", skin="peau3", hair="braids", top=("tshirt", "ciel"),
                    earrings=True, strap="nuit"),
}


def sh(color: str) -> str:
    return SHADE.get(color, color)


def mouth_patch(c, g, spec) -> None:
    """Efface la bouche dessinée (on en redessine une autre par-dessus)."""
    cx, my = g["cx"], g["my"]
    c.rect((cx - 9, my - 3, cx + 8, my + 5), spec.get("skin", "peau3"))


def polite_smile(c, g, spec) -> None:
    """Un sourire poli, bouche fermée : les coins remontent, les yeux restent neutres."""
    cx, my = g["cx"], g["my"]
    lip = "laterite" if spec.get("skin") != "peau4" else "terre"
    mouth_patch(c, g, spec)
    c.line([(cx - 6, my - 1), (cx - 4, my), (cx + 3, my), (cx + 5, my - 1)], lip)
    c.line([(cx - 3, my + 2), (cx + 2, my + 2)], sh(spec.get("skin", "peau3")))


def cold_face(c, g, spec) -> None:
    """Le masque tombé : les sourcils bas et droits, les paupières lourdes, la bouche mince
    dont un seul coin remonte."""
    pt.face(c, g, spec, "anger")
    skin = spec.get("skin", "peau3")
    cx, ey, my = g["cx"], g["ey"], g["my"]
    lip = "laterite" if skin != "peau4" else "terre"
    mouth_patch(c, g, spec)
    c.line([(cx - 5, my), (cx + 3, my)], lip)
    c.line([(cx + 3, my), (cx + 6, my - 2)], lip)
    c.line([(cx - 2, my + 2), (cx + 2, my + 2)], sh(skin))
    # les joues creusées sous les pommettes
    c.line([(cx - 14, ey + 8), (cx - 11, my - 1)], sh(skin))
    c.line([(cx + 13, ey + 8), (cx + 10, my - 1)], sh(skin))


def cloth_mask(c, g, spec, head_mask) -> None:
    """Un tissu noué sur le bas du visage, du nez au menton, avec ses plis."""
    col = spec["cloth"]
    cx, cy, rx, ry, ey = g["cx"], g["cy"], g["rx"], g["ry"], g["ey"]
    top = ey + 5
    m, d = c.mask()
    d.polygon([(cx - rx - 1, top + 2), (cx, top - 1), (cx + rx + 1, top + 2), (cx + rx + 1, cy + ry + 2),
               (cx - rx - 1, cy + ry + 2)], fill=255)
    c.clip_paint(m, head_mask, col)
    shade, d2 = c.mask()
    d2.polygon([(cx + 6, top), (cx + rx + 1, top + 2), (cx + rx + 1, cy + ry + 2), (cx + 4, cy + ry + 2)], fill=255)
    c.clip_paint(shade, head_mask, sh(col))
    # l'arête du nez sous le tissu, et deux plis
    c.line([(cx + 1, top), (cx + 2, top + 5)], sh(col))
    c.line([(cx - 12, top + 9), (cx - 3, top + 12)], sh(col))
    c.line([(cx + 4, top + 13), (cx + 12, top + 10)], sh(sh(col)))


def rope_across(c, g) -> None:
    """Sa corde roulée, portée en bandoulière de l'épaule gauche à la hanche droite."""
    cx = g["cx"]
    c.line([(cx - 30, 80), (cx + 26, 96)], "paille", 5)
    for i in range(0, 56, 4):
        x = cx - 30 + i
        y = 80 + i * 16 // 56
        c.line([(x, y - 2), (x + 2, y + 2)], "bois")


def strap_across(c, g, col) -> None:
    """La sangle du sac d'ordinateur de Miantra, de l'épaule droite (à gauche de l'image) vers la
    hanche gauche, avec un liseré clair."""
    cx = g["cx"]
    c.line([(cx - 26, 74), (cx + 30, 96)], col, 4)
    c.line([(cx - 26, 72), (cx + 30, 94)], "tole", 1)


def satroka(c, g) -> None:
    """Le satroka d'Ingahy Rabe : un chapeau de paille tressée à la calotte haute et arrondie,
    un ruban sombre, un bord étroit (comme sur sa planche)."""
    cx, cy, ry = g["cx"], g["cy"], g["ry"]
    top = cy - ry
    c.ell((cx - 30, top + 4, cx + 30, top + 14), "paille")
    c.line([(cx - 28, top + 11), (cx + 28, top + 11)], sh("paille"))
    c.poly([(cx - 19, top + 8), (cx - 18, top - 14), (cx - 12, top - 19), (cx + 12, top - 19),
            (cx + 18, top - 14), (cx + 19, top + 8)], "paille")
    c.rect((cx - 19, top + 1, cx + 19, top + 5), "nuit")
    # la tresse de paille, et l'ombre à droite (la lumière vient d'en haut à gauche)
    for y in range(top - 15, top, 4):
        c.line([(cx - 16, y), (cx + 16, y)], "taxi")
    c.line([(cx + 16, top - 15), (cx + 18, top + 1)], sh("paille"), 2)


def draw(spec: dict, expr: str) -> Image.Image:
    g = pt.geo(spec.get("age", "adult"))
    c = pt.Canvas()
    pt.hair_back(c, g, spec)
    pt.bust(c, g, spec)
    if spec.get("rope"):
        rope_across(c, g)
    if spec.get("strap"):
        strap_across(c, g, spec["strap"])
    head_mask = pt.head(c, g, spec)
    if expr == "mask_off":
        cold_face(c, g, spec)
    elif expr == "joy" and spec.get("polite"):
        # ses yeux ne rient pas : le regard neutre, seulement la bouche qui sourit
        pt.face(c, g, spec, "neutral")
        polite_smile(c, g, spec)
    else:
        pt.face(c, g, spec, expr)
    if spec.get("cloth"):
        cloth_mask(c, g, spec, head_mask)
    pt.hair_front(c, g, spec)
    pt.hat(c, g, spec)
    if spec.get("satroka"):
        satroka(c, g)
    c.outline()
    return c.to_rgba()


def main() -> None:
    args = sys.argv[1:]
    out = Path(args[0])
    previews = Path(args[args.index("--preview") + 1]) if "--preview" in args else None
    rows = []
    for key, spec in PORTRAITS.items():
        folder = out / key
        folder.mkdir(parents=True, exist_ok=True)
        row = []
        for expr in pt.EXPRESSIONS + spec.get("extra", []):
            image = draw(spec, expr)
            image.save(folder / f"{key}_portrait_{expr}.png")
            row.append(image)
        rows.append(row)
        print(key, len(row), "portraits")
    if previews is not None:
        columns = max(len(row) for row in rows)
        sheet = Image.new("RGBA", (columns * 100, len(rows) * 100), (243, 230, 200, 255))
        for j, row in enumerate(rows):
            for i, image in enumerate(row):
                sheet.alpha_composite(image, (i * 100 + 2, j * 100 + 2))
        sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST).save(previews / "_apercu_portraits.png")


if __name__ == "__main__":
    main()
