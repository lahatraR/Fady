"""Lot 9, étape 2 : le panier et l'étal de Nenitoa Lalao.

- carried_lalao_basket.png (12 x 12) : son panier (une sobika tressée, des bananes et des
  brèdes), porté au-dessus de la tête par le héros, comme les objets de l'étape 1 ;
- prop_lalao_basket.png : le même panier posé au bord de la route, avec son ombre ;
- icon_lalao_basket.png : le panier pour le bandeau du bas (24 x 24, comme les icônes du lot 8b) ;
- prop_lalao_stall.png : son étal sur la place, la natte du village (prop_mat.png, lot 10)
  avec ce qu'elle vend : des bananes, la sobika de brèdes, des mangues, des tomates, des
  savons, et les mofo gasy qu'elle promettait dans le prologue.

Couleurs de la palette du lot 1, lumière en haut à gauche, contour d'encre comme les objets
du lot 8b.

Usage : python paint_market.py <dossier de sortie> [--preview <dossier des aperçus>]
"""
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
DESIGN = HERE.parents[1]
GAME = DESIGN.parent / "game"
sys.path.insert(0, str(DESIGN / "FADY_lot1_bible" / "source"))
from pal28 import P  # noqa: E402

INK = {
    "k": "encre", "y": "jaune", "o": "ocre", "r": "terre", "R": "laterite", "f": "fady",
    "b": "bois", "d": "paille", "x": "taxi", "c": "creme", "w": "blanc", "s": "gris",
    "g": "foret", "l": "riz", "G": "profond",
}
SHADOW = (0x2A, 0x1A, 0x14, 89)

CARRIED_BASKET = [
    "..kk...kkk..",
    ".klgk.kyyyk.",
    "klgglkyyyyok",
    "kbbbbbbbbbbk",
    "kxdxdxdxdxdk",
    ".kdbdbdbdbk.",
    ".kxdxdxdxdk.",
    ".kdbdbdbdbk.",
    "..kxdxdxdk..",
    "..kddddddk..",
    "...kkkkkk...",
    "............",
]

GROUND_BASKET = [
    "....kk....kkk.....",
    "...klgk..kyyyk....",
    "..klgglk.kyyyyk...",
    ".klggglkkyyyyyok..",
    "kkkkkkkkkkkkkkkkk.",
    "kbbbbbbbbbbbbbbbk.",
    "kxdxdxdxdxdxdxdxk.",
    ".kdbdbdbdbdbdbdk..",
    ".kxdxdxdxdxdxdxk..",
    ".kdbdbdbdbdbdbdk..",
    "..kxdxdxdxdxdxk...",
    "..kddddddddddk....",
    "...kkkkkkkkkk.....",
]

# Ce qu'elle vend, posé sur la natte.
BANANAS = [
    "..kk.......",
    ".kgk.kkk...",
    "..kkkyyykk.",
    ".kyyykyyyyk",
    "kyyyykyyyok",
    "kyyyyyyyook",
    ".kkkkkkkkk.",
]
GREENS = [
    ".kk.kkk.kk.",
    "klgklllkglk",
    "klllglllglk",
    "kbbbbbbbbbk",
    "kxdxdxdxdxk",
    ".kdbdbdbdk.",
    ".kxdxdxdxk.",
    "..kkkkkkk..",
]
# Un tas de trois fruits ronds : A la lumière, B la couleur, C l'ombre.
HEAP = [
    "...kkk....",
    "..kABCk...",
    ".kkkCCkkk.",
    "kABCkkABCk",
    "kBCCkkBCCk",
    ".kkk..kkk.",
]
TOMATOES = [row.replace("A", "o").replace("B", "f").replace("C", "r") for row in HEAP]
MANGOES = [row.replace("A", "y").replace("B", "o").replace("C", "r") for row in HEAP]
# Des mofo gasy sur un plateau tressé.
MOFO = [
    ".kk.kk.kk.",
    "kxokxokxok",
    "kookookook",
    "kbbbbbbbbk",
    ".kkkkkkkk.",
]
SOAPS = [
    "kkkkk.",
    "kwwsk.",
    "kkkkkk",
    ".kwwsk",
    ".kkkkk",
]


def paint(rows: list[str], size: tuple[int, int] | None = None) -> Image.Image:
    width = max(len(row) for row in rows)
    image = Image.new("RGBA", size or (width, len(rows)), (0, 0, 0, 0))
    stamp(image, rows, 0, 0)
    return image


def stamp(image: Image.Image, rows: list[str], left: int, top: int) -> None:
    for y, row in enumerate(rows):
        for x, letter in enumerate(row):
            if letter != ".":
                image.putpixel((left + x, top + y), hex_rgba(P[INK[letter]]))


def hex_rgba(color: str) -> tuple[int, int, int, int]:
    color = color.lstrip("#")
    return int(color[0:2], 16), int(color[2:4], 16), int(color[4:6], 16), 255


def shadow(image: Image.Image, left: int, right: int, y: int) -> None:
    """Une ombre douce sous un objet : deux lignes d'encre transparente, la seconde plus courte."""
    for x in range(left, right):
        if image.getpixel((x, y))[3] == 0:
            image.putpixel((x, y), SHADOW)
    for x in range(left + 2, right - 2):
        if image.getpixel((x, y + 1))[3] == 0:
            image.putpixel((x, y + 1), SHADOW)


def ground_basket() -> Image.Image:
    image = Image.new("RGBA", (18, 15), (0, 0, 0, 0))
    shadow(image, 2, 16, 12)
    stamp(image, GROUND_BASKET, 0, 0)
    return image


def icon() -> Image.Image:
    """Le panier pour le bandeau du bas, comme les icônes du lot 8b (24 x 24, sans ombre)."""
    image = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    stamp(image, GROUND_BASKET, 3, 5)
    return image


def stall() -> Image.Image:
    mat = Image.open(GAME / "art" / "places" / "props" / "prop_mat.png").convert("RGBA")
    image = Image.new("RGBA", (mat.width, mat.height + 6), (0, 0, 0, 0))
    image.alpha_composite(mat, (0, 6))
    # Du fond vers l'avant : la sobika et les bananes au fond, les tomates et les savons devant.
    for rows, left, top in ((GREENS, 2, 1), (BANANAS, 14, 3), (MANGOES, 26, 4), (SOAPS, 38, 5),
                            (MOFO, 5, 15), (TOMATOES, 18, 15), (BANANAS, 30, 14)):
        width = max(len(row) for row in rows)
        shadow(image, left + 1, left + width, top + len(rows) - 1)
        stamp(image, rows, left, top)
    return image


def check() -> None:
    for name, rows in (("carried", CARRIED_BASKET), ("ground", GROUND_BASKET), ("bananas", BANANAS),
                       ("greens", GREENS), ("tomatoes", TOMATOES), ("mangoes", MANGOES), ("mofo", MOFO),
                       ("soaps", SOAPS)):
        width = len(rows[0])
        for y, row in enumerate(rows):
            assert len(row) == width, (name, y, row)
            assert all(letter == "." or letter in INK for letter in row), (name, y, row)
    assert len(CARRIED_BASKET) == 12 and len(CARRIED_BASKET[0]) == 12


def main() -> None:
    args = sys.argv[1:]
    out = Path(args[0])
    out.mkdir(parents=True, exist_ok=True)
    check()
    images = {
        "carried_lalao_basket": paint(CARRIED_BASKET),
        "prop_lalao_basket": ground_basket(),
        "prop_lalao_stall": stall(),
        "icon_lalao_basket": icon(),
    }
    for name, image in images.items():
        image.save(out / f"{name}.png")
    if "--preview" in args:
        zoom = 6
        width = sum(image.width + 4 for image in images.values())
        height = max(image.height for image in images.values())
        sheet = Image.new("RGBA", (width * zoom, height * zoom), (110, 150, 70, 255))
        x = 0
        for image in images.values():
            sheet.alpha_composite(image.resize((image.width * zoom, image.height * zoom), Image.NEAREST), (x, 0))
            x += (image.width + 4) * zoom
        sheet.save(Path(args[args.index("--preview") + 1]) / "_apercu_marche.png")
    print(len(images), "dessins")


if __name__ == "__main__":
    main()
