"""Lot 9 : les objets de l'histoire.

- prop_folding_chair.png : la chaise pliante de l'acheteur, qu'il déplie dans la cour pour
  s'asseoir (étape 6). Vue de face, 22 x 15 : un cadre de métal, le dossier et l'assise en toile bleue,
  les pieds croisés. Il s'y assoit avec l'animation « sit_chair », la chaise posée juste derrière
  lui : son corps cache l'assise, le haut du dossier dépasse derrière ses épaules, les montants
  et les pieds de chaque côté.

Les objets des quêtes du village (étape 4) :
- prop_boundary_stone.png : la pierre de limite entre deux rizières, un peu de mousse, et la
  terre rouge fraîchement retournée à son pied (on l'a déplacée) ;
- prop_shoe_prints.png : deux traces de chaussures de ville à crampons, dans la boue (posées au
  sol, sans ombre) ;
- prop_zebu_tracks.png : des traces de sabots, et à côté celles de pieds nus (au sol) ;
- prop_zebu_post.png : le poteau du parc à zébus, sa corde nouée ;
- carried_healing_herbs.png : les plantes de l'ombiasy, un bouquet de feuilles noué, porté
  au-dessus de la tête (12 x 12, comme à l'étape 1) ;
- icon_healing_herbs.png, icon_zebu_rope.png : les plantes et la corde du zébu dans le bandeau
  du bas (24 x 24 : le dessin 12 x 12 agrandi deux fois).

Ceux de la quête de Miantra (étape 5) :
- prop_low_bench.png : son petit banc de bois, à côté de l'épicerie (elle s'assoit à un bout) ;
- prop_survey_stone.png : une vieille pierre de limite, l'herbe repoussée à son pied ;
- icon_miantra_phone.png : son téléphone, sa carte à l'écran, dans le bandeau du bas (24 x 24).

Couleurs de la palette du lot 1, lumière en haut à gauche, contour d'encre comme les objets du
lot 8b.

Usage : python paint_props.py <dossier de sortie> [--preview <dossier des aperçus>]
"""
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
DESIGN = HERE.parents[1]
sys.path.insert(0, str(DESIGN / "FADY_lot1_bible" / "source"))
from pal28 import P  # noqa: E402

INK = {"k": "encre", "s": "gris", "c": "cendre", "t": "tole", "j": "jean", "n": "nuit", "w": "blanc",
       "b": "bois", "m": "peau2", "p": "peau1", "l": "laterite", "e": "terre", "h": "paille", "x": "taxi",
       "v": "eucalyptus", "r": "riz", "g": "foret", "f": "profond", "u": "eau", "y": "ciel", "a": "jaune"}
## Les traces au sol se fondent un peu dans l'herbe.
PRINT_ALPHA = 170
SHADOW = (0x2A, 0x1A, 0x14, 89)

# Le dossier en toile, l'assise, puis les pieds en X ; le métal brille à gauche (la lumière).
# Aux proportions des personnages assis (« sit_chair ») : posée juste derrière lui, le haut du
# dossier arrive à son cou, l'assise à ses hanches, les pieds à côté de ses jambes.
FOLDING_CHAIR = [
    ".kkkkkkkkkkkkkkkkkk.",
    ".ksjjjjjjjjjjjjjjck.",
    ".ksjjjjjjjjjjjjjjck.",
    ".ksnnnnnnnnnnnnnnck.",
    ".kkkkkkkkkkkkkkkkkk.",
    "..ks............ck..",
    "..ks............ck..",
    "..ks............ck..",
    "kkkkkkkkkkkkkkkkkkkk",
    "kwjjjjjjjjjjjjjjjjnk",
    "kkkkkkkkkkkkkkkkkkkk",
    ".ksk............kck.",
    "..kskkkkkkkkkkkksk..",
    ".kck............ksk.",
]


# La pierre dressée (lumière à gauche), la mousse, la terre retournée à son pied.
BOUNDARY_STONE = [
    "....kkkk....",
    "...kssssk...",
    "..ksssscck..",
    "..ksvsccck..",
    "..kssccctk..",
    "..ksscccck..",
    "..kssccctk..",
    "..ksvccctk..",
    "..ksscccttk.",
    "..ksccccttk.",
    ".eeksccttkee",
    "eleekkkkkeel",
    ".eelleeelle.",
    "..eeelleee..",
]

# Deux semelles de ville, leurs crampons.
SHOE_PRINTS = [
    ".ppp.........",
    "pbpbp........",
    "ppppp...ppp..",
    "pbpbp..pbpbp.",
    "ppppp..ppppp.",
    ".ppp...pbpbp.",
    ".pbp...ppppp.",
    ".ppp....ppp..",
    "........pbp..",
    "........ppp..",
]

# Les sabots fendus du zébu, et des pieds nus à côté.
ZEBU_TRACKS = [
    "pp.pp...........pp.pp.",
    "p...p...........p...p.",
    "......................",
    ".........pp.pp........",
    ".........p...p........",
    "..pp..................",
    ".pppp.......pp........",
    ".ppp.......pppp.......",
    ".pp........ppp........",
    "...........pp.........",
]

# Le poteau du parc : le bois coupé net en haut, la corde nouée qui pend.
ZEBU_POST = [
    "..kkkkk...",
    ".kxxxxxk..",
    ".kbbbbmk..",
    ".kbbbbmk..",
    ".kbpbbmk..",
    "khhhhhhhk.",
    "kxhxhxhhhk",
    ".khhhhhkhk",
    ".kbbbbmkhk",
    ".kbbbbmkhk",
    ".kbbbbmkkk",
    ".kbbpbmk..",
    ".kbbbbmk..",
    ".kbbbbmk..",
    ".kbbbbmk..",
    ".kbbbbmk..",
    "..kkkkk...",
]

# Les plantes de l'ombiasy : un bouquet de feuilles, noué d'un brin de paille.
CARRIED_HERBS = [
    "..kk..kk....",
    ".krgkkrgk...",
    ".krggkgfgkk.",
    "kkrgfkgffrgk",
    "krggfgfggfgk",
    ".kgfgfgfgfk.",
    "..kfgfgffk..",
    "...khhhhk...",
    "....kbmk....",
    "....kbmk....",
    "...kbkkbk...",
    "...kk..kk...",
]

# La corde du zébu, roulée.
ROPE = [
    "...kkkkk....",
    "..khhhhhk...",
    ".khxkkkxhk..",
    "khxk...khhk.",
    "khk.kkk.khk.",
    "khk.khk.khk.",
    "khk.kxk.khk.",
    "khhk.k.khbk.",
    ".khhkkkhbk..",
    "..khhhhbk.hk",
    "...kkkkk.khk",
    "..........k.",
]


# Étape 5. Le petit banc de Miantra, à côté de l'épicerie : une planche sur deux pieds, bas comme
# les bancs du village. Elle s'assoit à un bout ; l'autre dépasse à côté d'elle.
LOW_BENCH = [
    "kkkkkkkkkkkkkkkkkkkkkkkkkk",
    "khhhhhhhhhhhhhhhhhhhhhhhbk",
    "kbbbbbbbbbbbbbbbbbbbbbbbmk",
    "kkkkkkkkkkkkkkkkkkkkkkkkkk",
    ".kbk..................kmk.",
    ".kmk..................kmk.",
    ".kkk..................kkk.",
]

# Une vieille pierre de limite, que Miantra fait relever : la même pierre dressée, mais l'herbe
# a repoussé à son pied (personne ne l'a déplacée).
SURVEY_STONE = [
    "....kkkk....",
    "...kssssk...",
    "..ksssscck..",
    "..ksvsccck..",
    "..kssccctk..",
    "..ksvvcctk..",
    "..kssccctk..",
    "..ksscccttk.",
    ".rksccccttkr",
    "rgrkkkkkkkgr",
    ".rgrrggrrgr.",
]

# Le téléphone de Miantra, dans le bandeau du bas : sur l'écran, sa carte (les parcelles vertes,
# la rivière, un repère jaune).
PHONE = [
    "..kkkkkkkk..",
    "..knnnnnnk..",
    "..knrrugnk..",
    "..knrgurnk..",
    "..kngaurnk..",
    "..knrruggk..",
    "..kngrrunk..",
    "..knrgrunk..",
    "..knnnnnnk..",
    "..knntnnnk..",
    "..kkkkkkkk..",
    "............",
]


def hex_rgba(color: str):
    color = color.lstrip("#")
    return int(color[0:2], 16), int(color[2:4], 16), int(color[4:6], 16), 255


def stamp(image: Image.Image, rows, left: int, top: int, alpha: int = 255) -> None:
    for y, row in enumerate(rows):
        for x, letter in enumerate(row):
            if letter != ".":
                r, g, b, _ = hex_rgba(P[INK[letter]])
                image.putpixel((left + x, top + y), (r, g, b, alpha))


def drawing(rows, alpha: int = 255, shadow_rows: int = 0) -> Image.Image:
    """Le dessin avec une marge d'un pixel ; une ombre sous lui (shadow_rows lignes) s'il est debout."""
    width, height = len(rows[0]), len(rows)
    image = Image.new("RGBA", (width + 2, height + 1 + shadow_rows), (0, 0, 0, 0))
    for i in range(shadow_rows):
        for x in range(1 + i * 2, width + 1 - i * 2):
            image.putpixel((x, height - 1 + i), SHADOW)
    stamp(image, rows, 1, 0, alpha)
    return image


def icon(rows) -> Image.Image:
    """Un dessin de 12 x 12 agrandi deux fois : l'icône du bandeau du bas (24 x 24)."""
    image = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    stamp(image, rows, 0, 0)
    return image.resize((24, 24), Image.NEAREST)


def folding_chair() -> Image.Image:
    width, height = len(FOLDING_CHAIR[0]), len(FOLDING_CHAIR)
    image = Image.new("RGBA", (width + 2, height + 1), (0, 0, 0, 0))
    # son ombre sous les pieds (une seule ligne : elle est derrière lui, un peu plus haut que ses
    # pieds, comme ce qui est au fond en vue de trois quarts)
    for x in range(2, width):
        image.putpixel((x, height), SHADOW)
    stamp(image, FOLDING_CHAIR, 1, 0)
    return image


GRIDS = {"chaise": FOLDING_CHAIR, "pierre": BOUNDARY_STONE, "chaussures": SHOE_PRINTS, "sabots": ZEBU_TRACKS,
         "poteau": ZEBU_POST, "plantes": CARRIED_HERBS, "corde": ROPE, "banc": LOW_BENCH,
         "pierre relevée": SURVEY_STONE, "téléphone": PHONE}


def check() -> None:
    for name, rows in GRIDS.items():
        width = len(rows[0])
        for y, row in enumerate(rows):
            assert len(row) == width, (name, y, row)
            assert all(letter == "." or letter in INK for letter in row), (name, y, row)
    assert len(CARRIED_HERBS) == 12 and len(CARRIED_HERBS[0]) == 12
    assert len(ROPE) == 12 and len(ROPE[0]) == 12
    assert len(PHONE) == 12 and len(PHONE[0]) == 12


def main() -> None:
    args = sys.argv[1:]
    out = Path(args[0])
    out.mkdir(parents=True, exist_ok=True)
    check()
    carried = Image.new("RGBA", (12, 12), (0, 0, 0, 0))
    stamp(carried, CARRIED_HERBS, 0, 0)
    images = {
        "prop_folding_chair": folding_chair(),
        "prop_boundary_stone": drawing(BOUNDARY_STONE),
        "prop_shoe_prints": drawing(SHOE_PRINTS, PRINT_ALPHA),
        "prop_zebu_tracks": drawing(ZEBU_TRACKS, PRINT_ALPHA),
        "prop_zebu_post": drawing(ZEBU_POST, shadow_rows=2),
        "carried_healing_herbs": carried,
        "icon_healing_herbs": icon(CARRIED_HERBS),
        "icon_zebu_rope": icon(ROPE),
        "prop_low_bench": drawing(LOW_BENCH, shadow_rows=1),
        "prop_survey_stone": drawing(SURVEY_STONE),
        "icon_miantra_phone": icon(PHONE),
    }
    for name, image in images.items():
        image.save(out / f"{name}.png")
    if "--preview" in args:
        zoom = 8
        sheet = Image.new("RGBA", (sum(i.width + 4 for i in images.values()) * zoom, max(i.height for i in images.values()) * zoom),
                          (110, 150, 70, 255))
        x = 0
        for image in images.values():
            sheet.alpha_composite(image.resize((image.width * zoom, image.height * zoom), Image.NEAREST), (x, 0))
            x += (image.width + 4) * zoom
        sheet.save(Path(args[args.index("--preview") + 1]) / "_apercu_objets.png")
    print(len(images), "dessins")


if __name__ == "__main__":
    main()
