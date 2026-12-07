"""Lot 9, étape 1 : les objets portés, en petit, pour les montrer au-dessus de la tête du héros.

Le héros ne porte qu'un objet à la fois (Player.carried_item) : une offrande du lot 8b ou le
miel de la ruche. Chacun est redessiné ici en 12 x 12 (affiché x2 dans le jeu, comme les
personnages), avec un contour d'encre, pour rester lisible au-dessus d'un personnage. Les
couleurs sont celles des icônes du lot 8b (offering_*.png) et du miel du bandeau
(icon_honey.png : le pot de terre). Lumière en haut à gauche.

Usage : python paint_carried.py <dossier de sortie> [--preview <dossier des aperçus>]
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
DESIGN = HERE.parents[1]
sys.path.insert(0, str(DESIGN / "FADY_lot1_bible" / "source"))
from pal28 import P  # noqa: E402

SIZE = 12
# Une lettre par couleur de la palette (lot 1).
INK = {
    "k": "encre", "y": "jaune", "o": "ocre", "r": "terre", "R": "laterite", "b": "bois",
    "g": "foret", "l": "riz", "c": "creme", "x": "taxi", "w": "blanc", "s": "gris",
    "t": "eau", "p": "ciel", "e": "cendre", "m": "eucalyptus", "d": "paille", "f": "fady",
}

ITEMS = {
    # Un régime de bananes, la tige en haut à gauche.
    "banana": [
        "............",
        ".kk.........",
        "kggk........",
        ".kgkkkk.....",
        "..kyyyykk...",
        "..kyyykyykk.",
        "...kyyykyyyk",
        "...kkyyykyok",
        "....kkyyyook",
        ".....kkkyook",
        "........kkk.",
        "............",
    ],
    # Du riz dans une feuille de bananier, pliée en losange.
    "rice_leaf": [
        "............",
        ".....kk.....",
        "....kwck....",
        "...kwccck...",
        "..kcccccxk..",
        ".kggggggggk.",
        ".kllllllgk..",
        "..klllllgk..",
        "...kllllk...",
        "....kllk....",
        ".....kk.....",
        "............",
    ],
    # Trois cannes à sucre, avec leurs nœuds.
    "sugarcane": [
        "....kk......",
        "...kmmkk....",
        "...kmmkmk...",
        ".kkkddkmmk..",
        ".kmmkmmkmmk.",
        ".kmmkmmkddk.",
        ".kddkddkmmk.",
        ".kmmkmmkmmk.",
        ".kmmkmmkmmk.",
        ".kmmkmmkddk.",
        ".kmmkmmkmmk.",
        ".kkkkkkkkkk.",
    ],
    # Des bonbons dans leur papier (rouge, jaune, bleu).
    "sweets": [
        ".f.kk.f.....",
        "ffkwfkff....",
        "ffkffkff....",
        ".f.kk.f.....",
        ".....y.kk.y.",
        "....yykwykyy",
        "....yykyykyy",
        ".....y.kk.y.",
        "..p.kk.p....",
        ".ppkwpkpp...",
        ".ppkppkpp...",
        "..p.kk.p....",
    ],
    # Une calebasse d'eau, bouchée.
    "water": [
        "............",
        ".....kk.....",
        "....kbbk....",
        "....kbbk....",
        "...kkkkkk...",
        "..kpttttk...",
        ".kpttttttk..",
        ".ktttttttk..",
        ".ktttttttk..",
        "..ktttttk...",
        "...kkkkk....",
        "............",
    ],
    # Un tissu blanc plié.
    "white_cloth": [
        "............",
        "............",
        "..kkkkkkkk..",
        ".kwwwwwwwwk.",
        ".kwwwwwwwsk.",
        ".ksssssssk..",
        ".kwwwwwwwwk.",
        ".kwwwwwwwsk.",
        ".ksssssssk..",
        "..kkkkkkk...",
        "............",
        "............",
    ],
    # Une pile de pièces : le dessus, puis la tranche de chaque pièce.
    "coins": [
        "............",
        "............",
        "............",
        "..kkkkkkkk..",
        ".kwwwwssssk.",
        ".kwwsssssek.",
        ".kseeeeeeek.",
        ".kkkkkkkkkk.",
        ".kseeeeeeek.",
        ".kkkkkkkkkk.",
        ".kseeeeeeek.",
        "..kkkkkkkk..",
    ],
    # Du betsabetsa dans une calebasse coupée, avec une paille.
    "betsabetsa": [
        "............",
        ".........k..",
        "........klk.",
        "..kkkkkklk..",
        ".kyoooookok.",
        ".kooooooook.",
        ".kbkkkkkkbk.",
        ".kbbbbbbbbk.",
        "..kbbbbbbk..",
        "..kbbbbbbk..",
        "...kkkkkk...",
        "............",
    ],
    # Une bouteille de toaka gasy, bouchée de bois.
    "toaka_gasy": [
        "............",
        "....kkkk....",
        "....kbbk....",
        "....kkkk....",
        "....kwck....",
        "...kwccxk...",
        "..kwccccxk..",
        "..kwccccxk..",
        "..kcccccxk..",
        "..kcccccxk..",
        "...kkkkkk...",
        "............",
    ],
    # Le miel de la ruche, dans un pot de terre fermé d'un tissu.
    "honey": [
        "............",
        "...kkkkkk...",
        "..kwwcccck..",
        "..kkkkkkkk..",
        ".korrrrrrrk.",
        "korrrrrrrryk",
        "krrrrrrrrrok",
        "krrrrrrrrrok",
        "krrrrrrrrRk.",
        ".kRrrrrrRRk.",
        "..kkkkkkkk..",
        "............",
    ],
}


def paint(rows: list[str]) -> Image.Image:
    image = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, letter in enumerate(row[:SIZE]):
            if letter != ".":
                image.putpixel((x, y), Image.new("RGB", (1, 1), P[INK[letter]]).getpixel((0, 0)) + (255,))
    return image


def check(name: str, rows: list[str]) -> None:
    assert len(rows) == SIZE, (name, len(rows))
    for y, row in enumerate(rows):
        assert len(row) == SIZE, (name, y, row, len(row))
        for letter in row:
            assert letter == "." or letter in INK, (name, y, letter)


def preview(images: dict[str, Image.Image], out: Path) -> None:
    """Les objets agrandis, puis portés au-dessus du héros (tenue de là-bas, de face)."""
    zoom = 8
    hero = Image.open(DESIGN / "FADY_lot1_bible" / "characters" / "hero_m_abroad"
                      / "hero_m_abroad_down.png").convert("RGBA")
    cell = 34
    sheet = Image.new("RGBA", (len(images) * cell * zoom // 2, (SIZE + 4 + 46) * zoom // 2),
                      P["taxi"])
    draw = ImageDraw.Draw(sheet)
    for i, (name, image) in enumerate(images.items()):
        x = i * cell * zoom // 2
        sheet.alpha_composite(image.resize((SIZE * zoom // 2 * 2, SIZE * zoom // 2 * 2),
                                           Image.NEAREST).resize((SIZE * zoom // 2, SIZE * zoom // 2),
                                                                 Image.NEAREST), (x + 8, 4))
        scene = Image.new("RGBA", (32, 46), (0, 0, 0, 0))
        scene.alpha_composite(hero, (0, 14))
        top = next(r for r in range(32) if any(hero.getpixel((c, r))[3] > 128 for c in range(11, 21)))
        scene.alpha_composite(image, (10, 14 + top - 2 - SIZE))
        sheet.alpha_composite(scene.resize((32 * zoom // 2, 46 * zoom // 2), Image.NEAREST),
                              (x, (SIZE + 4) * zoom // 2))
        draw.text((x + 8, sheet.height - 14), name, fill=P["encre"])
    sheet.save(out / "_apercu_objets_portes.png")


def main() -> None:
    args = sys.argv[1:]
    out = Path(args[0])
    out.mkdir(parents=True, exist_ok=True)
    images = {}
    for name, rows in ITEMS.items():
        check(name, rows)
        images[name] = paint(rows)
        images[name].save(out / f"carried_{name}.png")
    if "--preview" in args:
        preview(images, Path(args[args.index("--preview") + 1]))
    print(len(images), "objets")


if __name__ == "__main__":
    main()
