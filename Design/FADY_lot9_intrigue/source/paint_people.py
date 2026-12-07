"""Lot 9 : les personnages qui manquent au chapitre 1, avec leurs animations.

Chaque personnage est décrit comme ceux du lot 1 (gabarit, peau, cheveux, haut, bas,
chaussures, accessoires : Design/FADY_lot1_bible/source/characters.py), puis animé par le
moteur du lot 3 (Design/FADY_lot3_animations/source/anim.py) : les mêmes douze animations
(immobile, marcher, courir, parler, s'asseoir sur une chaise ou une natte, attendre, téléphone,
saluer, rire, pleurer, somnoler), dans les quatre directions. Même format que le lot 3 :
cases de 32 x 32, ancre (16, 29), gauche = miroir de droite.

Pour chaque personnage, dans <sortie>/<clé>/ :
- <clé>_atlas.png : toutes ses animations, 8 colonnes de 32 px ;
- <clé>_animations.json : images, cadence, boucle, lignes de l'atlas et position des mains.

Usage : python paint_people.py <dossier de sortie> [--preview <dossier des aperçus>]
"""
import json
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
DESIGN = HERE.parents[1]
sys.path.insert(0, str(DESIGN / "FADY_lot1_bible" / "source"))
sys.path.insert(0, str(DESIGN / "FADY_lot3_animations" / "source"))
import anim  # noqa: E402
import render  # noqa: E402

COLUMNS = 8

PEOPLE = {
    # Nenitoa Lalao venue de Tana vendre au marché du village : sa blouse jaune, un pagne
    # (lambahoany) magenta et jaune, des sandales. Son téléphone et son sac de ville restent à
    # Tana. Ses portraits sont ceux du lot 1 (aunt_lalao).
    "aunt_lalao_village": dict(name="Nenitoa Lalao, au marché du village", age="adult", build="regular",
                               skin="peau3", hair="straight", top=("blouse", "jaune"),
                               bottom=("wrap", "magenta", "jaune"), shoes=("sandals",)),
}


def build(key: str, spec: dict, out: Path) -> Image.Image:
    folder = out / key
    folder.mkdir(parents=True, exist_ok=True)
    meta = dict(character=key, name=spec["name"], cell=[32, 32], anchor=[16, 29], display_scale=2,
                animations={})
    rows = []
    for name, fn, fps, loop, label in anim.ANIMS:
        hands = {}
        first = len(rows)
        for d in anim.DIRS:
            frames = anim.frames(spec, fn, d)
            rows.append([grid for grid, _ in frames])
            hands[d] = [anchors for _, anchors in frames]
        meta["animations"][name] = dict(label=label, fps=fps, loop=loop, frames=len(rows[-1]),
                                        rows={d: first + i for i, d in enumerate(anim.DIRS)}, hands=hands)
    atlas = Image.new("RGBA", (COLUMNS * 32, len(rows) * 32))
    for j, row in enumerate(rows):
        for i, grid in enumerate(row):
            atlas.alpha_composite(render.grid_to_img(grid), (i * 32, j * 32))
    atlas.save(folder / f"{key}_atlas.png")
    with open(folder / f"{key}_animations.json", "w", encoding="utf-8") as file:
        json.dump(meta, file, ensure_ascii=False)
    return atlas


def main() -> None:
    args = sys.argv[1:]
    out = Path(args[0])
    previews = Path(args[args.index("--preview") + 1]) if "--preview" in args else None
    for key, spec in PEOPLE.items():
        atlas = build(key, spec, out)
        if previews is not None:
            atlas.resize((atlas.width * 3, atlas.height * 3), Image.NEAREST).save(previews / f"_apercu_{key}.png")
        print(key, atlas.height // 32, "lignes")


if __name__ == "__main__":
    main()
