"""Lot 9, étape 8 : l'équipement porté par le héros, en calques.

Pour les 4 tenues du héros (hero_m_abroad, hero_m_local, hero_f_abroad, hero_f_local), et pour
chacune de leurs planches :
- lot 3 : <tenue>_atlas.png (immobile, marcher, s'asseoir...) ;
- lot 10c : <tenue>_moves_atlas.png (la marche en 8 images, la course, la respiration...) ;
- lot 8a : <tenue>_combat_atlas.png (cases de 32) et <tenue>_attack_atlas.png (cases de 64) ;
un calque par équipement, <tenue>/<tenue>_<planche>_<équipement>.png, de la taille de la
planche (mêmes cases, mêmes ancres) :
- lamba_white, lamba_ochre, lamba_striped : un lamba sur les épaules (blanc, ocre, à rayures) ;
- sandals : des sandales ;
- barefoot : les pieds nus.

Comment on les fait : chaque planche est redessinée par les moteurs qui l'ont faite (lots 1, 3,
10c et 8a), une fois telle quelle (on vérifie qu'on retrouve la planche livrée, au pixel près :
sinon, le script s'arrête), une fois avec l'équipement. Le calque garde les pixels qui changent.

Posé sur la planche, un calque redonne exactement le dessin avec l'équipement, sauf là où il
faudrait effacer un pixel de la planche (une chaussure plus large que le pied nu, par exemple) :
un calque posé par-dessus ne peut pas effacer. Les images où cela arrive sont listées dans
gear.json (« not_clean ») ; aujourd'hui, il n'y en a aucune. On vérifie aussi un lamba et des
pieds ensemble (les deux calques l'un sur l'autre, contre le dessin des deux) : « combos ».

Les tenues d'ici (hero_m_local, hero_f_local) ont déjà un lamba (crème, bord terre) et des
sandales : le lamba de l'équipement remplace le leur ; leur calque « sandals » serait vide, il
n'est pas écrit.

Et les dessins qui vont avec :
- icon_sandals.png, icon_lamba_white.png, icon_lamba_ochre.png, icon_lamba_striped.png :
  les icônes du bandeau (12 x 12, rendues x 2 : 24 x 24, comme icon_shoes.png) ;
- folded_lamba.png : le lamba à rayures plié, posé dans la cour (objet 16 x 16, comme les objets
  de l'étape 7).

Usage : python -B paint_gear.py <dossier game/characters> <dossier de sortie> [--preview <dossier>]
"""
import copy
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
DESIGN = HERE.parent.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(DESIGN / "FADY_lot1_bible" / "source"))
sys.path.insert(0, str(DESIGN / "FADY_lot3_animations" / "source"))
sys.path.insert(0, str(DESIGN / "FADY_lot10c_mouvements" / "source"))
sys.path.insert(0, str(DESIGN / "FADY_lot8a_combat" / "source"))
import anim  # noqa: E402
import characters as ch  # noqa: E402
import paint_hero_combat as combat  # noqa: E402
import paint_hero_moves as moves  # noqa: E402
import paint_story as story  # noqa: E402
import render  # noqa: E402
import sprite  # noqa: E402
from pal28 import LIGHT, SHADE  # noqa: E402

KEYS = ["hero_m_abroad", "hero_m_local", "hero_f_abroad", "hero_f_local"]
CELL = 32
LOT3_COLUMNS = 8

# Les lambas : (couleur, couleur du bord). « a+b » : un lamba de couleur a, à rayures b.
LAMBAS = {
    "lamba_white": ("blanc", "ocre"),
    "lamba_ochre": ("ocre", "terre"),
    "lamba_striped": ("creme+terre", "laterite"),
}
SHOES = {"sandals": ("sandals",), "barefoot": ("barefoot",)}
GEAR = list(LAMBAS) + list(SHOES)
SHEETS = ["atlas", "moves_atlas", "combat_atlas", "attack_atlas"]
STRIPE_EVERY = 3            # une rayure toutes les 3 lignes


# ───────── le lamba à rayures ─────────
_acc_lot1 = sprite.acc


def acc_gear(G, kind, col="blanc", col2="ocre", skin="peau2"):
    """Les accessoires du lot 1, et le lamba à rayures : col = « fond+rayure ». Le lamba est
    dessiné comme au lot 1, puis une ligne sur trois prend la couleur de la rayure (et son
    ombre là où le lamba est dans l'ombre)."""
    if kind != "lamba" or "+" not in col:
        return _acc_lot1(G, kind, col, col2, skin=skin)
    base, stripe = col.split("+")
    out = _acc_lot1(G, kind, base, col2, skin=skin)
    tt = G["tt"]
    for layer in out.values():
        for y in range(sprite.N):
            if (y - tt) % STRIPE_EVERY != 1:
                continue
            for x in range(sprite.N):
                v = layer.g[y][x]
                if v == base:
                    layer.g[y][x] = stripe
                elif v == SHADE[base]:
                    layer.g[y][x] = SHADE[stripe]
    return out


sprite.acc = acc_gear


def geared(key: str, gear: list) -> dict:
    """La tenue avec ces équipements (aucun : telle quelle)."""
    spec = copy.deepcopy(ch.MAIN[key])
    for item in gear:
        if item in LAMBAS:
            col, col2 = LAMBAS[item]
            others = [a for a in spec.get("acc", []) if a[0] != "lamba"]
            # le lamba d'abord : les bretelles du sac passent par-dessus
            spec["acc"] = [("lamba", col, col2)] + others
        elif item in SHOES:
            spec["shoes"] = SHOES[item]
    return spec


# ───────── les planches, redessinées ─────────

def grid_sheet(rows: list, columns: int) -> np.ndarray:
    img = Image.new("RGBA", (CELL * columns, CELL * len(rows)))
    for j, row in enumerate(rows):
        for i, g in enumerate(row):
            img.alpha_composite(render.grid_to_img(g), (i * CELL, j * CELL))
    return np.array(img)


def lot3_sheet(spec: dict) -> tuple:
    """La planche du lot 3 (build_lot3.py) et ses données (lignes, images, mains)."""
    rows, data = [], {}
    for name, fn, fps, loop, label in anim.ANIMS:
        r0 = len(rows)
        hands = {}
        for d in anim.DIRS:
            fr = anim.frames(spec, fn, d)
            rows.append([g for g, _ in fr])
            hands[d] = [a for _, a in fr]
        data[name] = dict(label=label, fps=fps, loop=loop, frames=len(rows[-1]),
                          rows={d: r0 + i for i, d in enumerate(anim.DIRS)}, hands=hands)
    return grid_sheet(rows, LOT3_COLUMNS), data


def moves_sheet(key: str, spec: dict) -> tuple:
    """La planche du lot 10c (paint_hero_moves.py) et ses lignes."""
    saved = ch.MAIN[key]
    ch.MAIN[key] = spec
    try:
        rows, data = [], {}
        for name, poses_for, fps, loop, label, stride_of in moves.ANIMS:
            r0 = len(rows)
            for d in moves.DIRS:
                rows.append([g for g, _ in moves.frames(key, poses_for, d, loop)])
            data[name] = dict(frames=len(rows[-1]), rows={d: r0 + i for i, d in enumerate(moves.DIRS)})
    finally:
        ch.MAIN[key] = saved
    return grid_sheet(rows, moves.COLUMNS), data


class Lot3Sheet(combat.Lot3):
    """Les planches du lot 3 telles que les lit le lot 8a, mais prises en mémoire."""

    def __init__(self, atlas: np.ndarray, data: dict):  # noqa: super-init-not-called
        self.atlas = atlas
        self.data = json.loads(json.dumps(data))      # les mains en listes, comme lues du JSON
        face = self.frame("idle", "down", 0)
        colors = combat.Counter(tuple(int(v) for v in face[y, x, :3]) for y in range(8, 13) for x in range(12, 20)
                                if face[y, x, 3])
        self.skin = colors.most_common(1)[0][0]


def all_sheets(key: str, gear: list) -> tuple:
    """Les quatre planches d'une tenue (avec des équipements ou pas), et où sont les animations."""
    spec = geared(key, gear)
    lot3, lot3_data = lot3_sheet(spec)
    mv, mv_data = moves_sheet(key, spec)
    atlases, cb_data = combat.build(Lot3Sheet(lot3, lot3_data), key)
    sheets = {"atlas": lot3, "moves_atlas": mv, "combat_atlas": atlases[combat.SMALL],
              "attack_atlas": atlases[combat.BIG]}
    where = {
        "atlas": (CELL, {n: (a["rows"], a["frames"]) for n, a in lot3_data.items()}),
        "moves_atlas": (CELL, {n: (a["rows"], a["frames"]) for n, a in mv_data.items()}),
        "combat_atlas": (combat.SMALL, {n: (a["rows"], a["frames"]) for n, a in cb_data["animations"].items()
                                        if a["cell"][0] == combat.SMALL}),
        "attack_atlas": (combat.BIG, {n: (a["rows"], a["frames"]) for n, a in cb_data["animations"].items()
                                      if a["cell"][0] == combat.BIG}),
    }
    return sheets, where


# ───────── les calques ─────────

def layer_of(base: np.ndarray, variant: np.ndarray) -> tuple:
    """Le calque (ce qui change) et ce qu'il faudrait effacer de la planche (un masque).
    Posé par-dessus, un pixel du calque redonne celui du dessin équipé s'il est opaque, ou si la
    planche est vide à cet endroit. Sinon (le dessin équipé est vide, ou à moitié transparent
    comme l'ombre, là où la planche ne l'est pas), il faudrait d'abord effacer la planche."""
    changed = np.any(base != variant, axis=2)
    layer = np.zeros_like(variant)
    layer[changed] = variant[changed]
    clean = (variant[:, :, 3] == 255) | (base[:, :, 3] == 0)
    return layer, changed & ~clean


def stacked(base: np.ndarray, layers: list) -> np.ndarray:
    """Les calques posés l'un après l'autre sur la planche, comme le jeu (Image.blend_rect)."""
    img = Image.fromarray(base)
    for layer in layers:
        img.alpha_composite(Image.fromarray(layer))
    return np.array(img)


def frames_with(mask: np.ndarray, cell: int, where: dict) -> list:
    """Les images (animation, direction, numéro) où le masque a des pixels."""
    out = []
    for name, (rows, count) in where.items():
        for d, r in rows.items():
            for i in range(count):
                if mask[r * cell:(r + 1) * cell, i * cell:(i + 1) * cell].any():
                    out.append(f"{name} {d} {i}")
    return out


def build_layers(characters: Path, out: Path) -> dict:
    report = {}
    shown = {}
    for key in KEYS:
        base, where = all_sheets(key, [])
        for sheet in SHEETS:
            shipped = np.array(Image.open(characters / key / f"{key}_{sheet}.png").convert("RGBA"))
            if shipped.shape != base[sheet].shape or not np.array_equal(shipped, base[sheet]):
                diff = int(np.any(shipped != base[sheet], axis=2).sum()) if shipped.shape == base[sheet].shape else -1
                raise SystemExit(f"{key} {sheet} : la planche redessinée n'est pas celle du jeu ({diff} pixels)")
        folder = out / key
        folder.mkdir(parents=True, exist_ok=True)
        report[key] = {"layers": {}, "combos": {}}
        shown[key] = {(): base, "where": where}
        layers = {}
        for gear in GEAR:
            variant, _ = all_sheets(key, [gear])
            shown[key][(gear,)] = variant
            report[key]["layers"][gear] = {}
            for sheet in SHEETS:
                layer, erase = layer_of(base[sheet], variant[sheet])
                layers[(gear, sheet)] = layer
                path = folder / f"{key}_{sheet}_{gear}.png"
                if layer[:, :, 3].any():
                    Image.fromarray(layer).save(path)
                elif path.exists():
                    path.unlink()
                cell, places = where[sheet]
                report[key]["layers"][gear][sheet] = {
                    "changed_px": int(layer[:, :, 3].astype(bool).sum()),
                    "not_clean": frames_with(erase, cell, places),
                }
        # un lamba et des pieds ensemble : les deux calques l'un sur l'autre, contre le dessin
        for lamba in LAMBAS:
            for feet in SHOES:
                both, _ = all_sheets(key, [lamba, feet])
                wrong = {}
                for sheet in SHEETS:
                    got = stacked(base[sheet], [layers[(lamba, sheet)], layers[(feet, sheet)]])
                    mask = np.any(got != both[sheet], axis=2)
                    cell, places = where[sheet]
                    wrong[sheet] = frames_with(mask, cell, places)
                report[key]["combos"][f"{lamba}+{feet}"] = wrong
        summary = {g: sum(len(r["not_clean"]) for r in s.values()) for g, s in report[key]["layers"].items()}
        combos = sum(len(v) for w in report[key]["combos"].values() for v in w.values())
        print(key, "images à effacer :", summary, "; combos faux :", combos)
    (out / "gear.json").write_text(json.dumps({"gear": GEAR, "sheets": SHEETS, "characters": report},
                                              ensure_ascii=False, indent=1), encoding="utf-8")
    return shown


# ───────── les icônes et le lamba plié ─────────

# Les lettres des dessins : celles de l'étape 7 (paint_story.INK), et pour chaque lamba sa
# couleur (C), son ombre (S), sa lumière (L), son bord (B) et sa rayure (R).
INK = dict(story.INK, r="ocre", d="peau1")

# Une sandale vue de dessus : la semelle de bois clair (sa tranche à l'ombre), la bride en V
# (entre les orteils), en terre pour qu'elle se voie sur le bois.
SANDAL = [
    "....kkkk....",
    "...kxhhbk...",
    "..kxheehbk..",
    "..kxehhebk..",
    "..kehhhhek..",
    "..kxhhhhbk..",
    "..kxhhhhbk..",
    "...kxhhbk...",
    "...kxhhbk...",
    "...khhbbk...",
    "....kkkk....",
    "............",
]

# Un lamba plié en trois : le dessus, les plis, le bord, la frange.
LAMBA_ICON = [
    "............",
    "............",
    ".kkkkkkkkkk.",
    "kLLCCCCCCCCk",
    "kLCCCCCCCCSk",
    "kSSSSSSSSSSk",
    "kCCCCCCCCCSk",
    "kSSSSSSSSSSk",
    "kBBBBBBBBBBk",
    ".kCkCkCkCkk.",
    "..k.k.k.k...",
    "............",
]

# Le même, posé dans la cour (16 x 16), avec son ombre au sol.
LAMBA_FOLDED = [
    "................",
    "................",
    "................",
    "................",
    "................",
    "...kkkkkkkkkk...",
    "..kLLCCCCCCCCk..",
    "..kLCCCCCCCCSk..",
    "..kSSSSSSSSSSk..",
    "..kCCCCCCCCCSk..",
    "..kSSSSSSSSSSk..",
    "..kBBBBBBBBBBkq.",
    "...kCkCkCkCkkqq.",
    "...qkqkqkqkqqq..",
    "....qqqqqqqqq...",
    "................",
]


def lamba_ink(gear: str) -> dict:
    col, col2 = LAMBAS[gear]
    base, stripe = (col.split("+") + [None])[:2]
    ink = dict(INK, C=base, S=SHADE[base], L=LIGHT[base], B=col2)
    if stripe:
        ink["R"] = stripe
    return ink


def draw(rows: list, ink: dict, stripes: bool = False) -> Image.Image:
    """Un dessin en lettres ; « q » est l'ombre au sol. À rayures : les lignes du fond (C, L)
    prennent la couleur de la rayure une ligne sur deux, à partir de la deuxième."""
    image = Image.new("RGBA", (len(rows[0]), len(rows)), (0, 0, 0, 0))
    painted = 0
    for y, row in enumerate(rows):
        striped = stripes and any(c in "CL" for c in row) and painted % 2 == 1
        if any(c in "CLS" for c in row):
            painted += 1
        for x, letter in enumerate(row):
            if letter == "q":
                image.putpixel((x, y), story.SHADOW)
            elif letter != ".":
                name = ink[letter]
                if striped and letter in "CL":
                    name = ink["R"]
                image.putpixel((x, y), story.col(name))
    return image


def gear_drawings() -> dict:
    images = {"icon_sandals": draw(SANDAL, INK).resize((24, 24), Image.NEAREST)}
    for gear in LAMBAS:
        ink = lamba_ink(gear)
        images[f"icon_{gear}"] = draw(LAMBA_ICON, ink, "R" in ink).resize((24, 24), Image.NEAREST)
    ink = lamba_ink("lamba_striped")
    images["folded_lamba"] = draw(LAMBA_FOLDED, ink, True)
    for name, image in images.items():
        assert story.palette_ok(image), f"{name} : couleur hors palette"
    return images


# ───────── l'aperçu ─────────
GRASS = (96, 146, 62, 255)


def preview(shown: dict, drawings: dict, out: Path, scale: int = 4) -> None:
    """Une ligne par tenue ; pour chaque équipement (et sans), le héros immobile de face, de
    profil et de dos, une image de la marche et une de la garde, sur l'herbe. En bas, les
    icônes et le lamba plié."""
    picks = [("atlas", "idle", "down", 0), ("atlas", "idle", "right", 0), ("atlas", "idle", "up", 0),
             ("moves_atlas", "walk", "right", 2), ("combat_atlas", "combat_idle", "down", 0)]
    gears = [()] + [(g,) for g in GEAR]
    gap = 8
    group = len(picks) * CELL + gap
    img = Image.new("RGBA", (group * len(gears), (CELL + 4) * len(KEYS) + 30), (40, 30, 24, 255))
    for k, key in enumerate(KEYS):
        where = shown[key]["where"]
        for g, gear in enumerate(gears):
            sheets = shown[key][gear]
            for p, (sheet, name, d, i) in enumerate(picks):
                cell, places = where[sheet]
                r = places[name][0][d]
                cellimg = sheets[sheet][r * CELL:(r + 1) * CELL, i * CELL:(i + 1) * CELL]
                tile = Image.new("RGBA", (CELL, CELL), GRASS)
                tile.alpha_composite(Image.fromarray(cellimg))
                img.paste(tile, (g * group + p * CELL, k * (CELL + 4) + 2))
    y = (CELL + 4) * len(KEYS) + 2
    x = 4
    for name, image in drawings.items():
        tile = Image.new("RGBA", (26, 26), GRASS)
        tile.alpha_composite(image, ((26 - image.width) // 2, (26 - image.height) // 2))
        img.paste(tile, (x, y))
        x += 30
    img.resize((img.width * scale, img.height * scale), Image.NEAREST).save(out / "_apercu_equipement.png")


def main() -> None:
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    characters = Path(sys.argv[1])
    out = Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    shown = build_layers(characters, out)
    drawings = gear_drawings()
    for name, image in drawings.items():
        image.save(out / f"{name}.png")
    if "--preview" in sys.argv:
        preview(shown, drawings, Path(sys.argv[sys.argv.index("--preview") + 1]))


if __name__ == "__main__":
    main()
