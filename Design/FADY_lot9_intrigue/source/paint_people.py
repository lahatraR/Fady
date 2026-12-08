"""Lot 9 : les personnages qui manquent au chapitre 1, avec leurs animations.

Chaque personnage est décrit comme ceux du lot 1 (gabarit, peau, cheveux, haut, bas,
chaussures, accessoires : Design/FADY_lot1_bible/source/characters.py), puis animé par le
moteur du lot 3 (Design/FADY_lot3_animations/source/anim.py) : les mêmes douze animations
(immobile, marcher, courir, parler, s'asseoir sur une chaise ou une natte, attendre, téléphone,
saluer, rire, pleurer, somnoler), dans les quatre directions. Même format que le lot 3 :
cases de 32 x 32, ancre (16, 29), gauche = miroir de droite.

Un personnage peut avoir en plus ses propres gestes (EXTRA : l'acheteur montre de la main,
montre un papier ; Kiady est couché ; Miantra travaille sur son ordinateur), un accessoire que
le lot 1 n'avait pas (le sac d'ordinateur de Miantra, acc_lot9) et ses retouches, posées sur chaque image (TOUCH : sa montre, ses chaussures
qui brillent). Les retouches sont faites sur le profil droit, puis le profil gauche en est le
miroir exact.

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
import sprite  # noqa: E402
from anim import Pose  # noqa: E402
from pal28 import SHADE  # noqa: E402

COLUMNS = 8
N = 32

PEOPLE = {
    # Nenitoa Lalao venue de Tana vendre au marché du village : sa blouse jaune, un pagne
    # (lambahoany) magenta et jaune, des sandales. Son téléphone et son sac de ville restent à
    # Tana. Ses portraits sont ceux du lot 1 (aunt_lalao).
    "aunt_lalao_village": dict(name="Nenitoa Lalao, au marché du village", age="adult", build="regular",
                               skin="peau3", hair="straight", top=("blouse", "jaune"),
                               bottom=("wrap", "magenta", "jaune"), shoes=("sandals",)),
    # Andriamatoa Rakotobe, l'acheteur de terres : la cinquantaine, toujours poli. Un costume
    # léger couleur sable sur une chemise blanche repassée, une montre dorée, et des chaussures
    # de ville sombres qui brillent (au village, on va souvent pieds nus).
    "buyer": dict(name="Andriamatoa Rakotobe, l'acheteur", age="adult", build="regular", skin="peau2",
                  hair="graying", top=("suit", "taxi", "blanc"), bottom=("pants", "taxi"),
                  shoes=("dress_shoes",)),
    # Les habitants du village (étape 4), qui confient les quêtes du village.
    # Ingahy Rabe, le vieux bouvier : une chemise grise usée, un short, pieds nus, son lamba
    # couleur paille, son satroka et son bâton de bouvier.
    "rabe": dict(name="Ingahy Rabe, le bouvier", age="elder", build="slim", skin="peau2", hair="white",
                 top=("shirt", "tole"), bottom=("shorts", "bois"), shoes=("barefoot",),
                 acc=[("lamba", "paille", "laterite"), ("satroka",), ("staff",)]),
    # Ingahy Bezaka, qui cultive la rizière du haut : costaud, un débardeur ocre, un short, pieds
    # nus (on entre dans la rizière pieds nus), un chapeau de paille.
    "bezaka": dict(name="Ingahy Bezaka, riziculteur", age="adult", build="broad", skin="peau1", hair="coily",
                   top=("tank", "ocre"), bottom=("shorts", "tole"), shoes=("barefoot",), acc=[("straw_hat",)]),
    # Ramatoa Hanta, sa voisine, la rizière d'à côté : un foulard paille, une blouse latérite,
    # un pagne bleu et crème, pieds nus.
    "hanta": dict(name="Ramatoa Hanta, sa voisine", age="adult", build="regular", skin="peau3", hair="scarf",
                  scarf_col="paille", top=("blouse", "laterite"), bottom=("wrap", "eau", "creme"), shoes=("barefoot",)),
    # Ramatoa Fanja, la mère de Kiady : mince, un chignon, une blouse jacaranda, un pagne crème,
    # un lamba blanc sur les épaules (elle a veillé son fils toute la nuit).
    "fanja": dict(name="Ramatoa Fanja, la mère de Kiady", age="adult", build="slim", skin="peau4", hair="bun",
                  top=("blouse", "jacaranda"), bottom=("wrap", "creme", "jacaranda"), shoes=("barefoot",),
                  acc=[("lamba", "blanc", "jacaranda")]),
    # Kiady, son fils (7 ans) : un tee-shirt jaune, un short en jean, pieds nus. Malade, il est
    # couché sur une natte (« lie ») ; guéri, il joue comme les autres enfants.
    "kiady": dict(name="Kiady, le fils de Ramatoa Fanja", age="kid", skin="peau4", hair="coily",
                  top=("tshirt", "jaune"), bottom=("shorts", "jean"), shoes=("barefoot",)),
    # Miantra Vahantrasoa (étape 5), l'amie d'enfance du héros, développeuse d'applications :
    # ses tresses (randrana), un tee-shirt bleu ciel, une jupe portefeuille en lambahoany vert
    # bordé de jaune, des sandales, et son sac d'ordinateur en bandoulière.
    "miantra": dict(name="Miantra Vahantrasoa", age="adult", build="slim", skin="peau3", hair="braids",
                    top=("tshirt", "ciel"), bottom=("wrap", "foret", "jaune"), shoes=("sandals",),
                    acc=[("laptop_bag", "tole", "nuit")]),
}


# ───────── un accessoire de plus : le sac d'ordinateur ─────────
_acc_lot1 = sprite.acc


def acc_lot9(G, kind, col="blanc", col2="ocre", skin="peau2"):
    """Les accessoires du lot 1, et le sac d'ordinateur de Miantra (« laptop_bag ») : une sacoche
    plate de couleur col, portée en bandoulière (la sangle col2) de l'épaule à la hanche.

    La sacoche reste sous la taille, hors des colonnes des bras : le moteur du lot 3 prélève les
    bras dans ces colonnes, la sacoche les suivrait."""
    if kind != "laptop_bag":
        return _acc_lot1(G, kind, col, col2, skin=skin)
    d = G["dir"]
    tt, tb = G["tt"], G["tb"]
    C, S = col, SHADE.get(col, col)
    over = sprite.L()
    out = {"over": over}
    if d == "down":
        x0, x1 = G["x0"], G["x1"]
        # la sangle, de l'épaule droite (à gauche de l'image) à la hanche gauche
        for i in range(tb - tt + 2):
            over.px(x0 + 1 + i * (x1 - x0 - 1) // (tb - tt + 1), tt + 1 + i, col2)
        over.rect(x1 - 3, tb + 2, x1 + 1, tb + 5, C)
        over.rect(x1 - 3, tb + 2, x1 + 1, tb + 2, S)
        over.rect(x1 + 1, tb + 3, x1 + 1, tb + 5, S)
        over.px(x1 - 1, tb + 3, "ocre")
    elif d == "up":
        x0, x1 = G["x0"], G["x1"]
        for i in range(tb - tt + 2):
            over.px(x1 - 1 - i * (x1 - x0 - 1) // (tb - tt + 1), tt + 1 + i, col2)
        over.rect(x0 - 1, tb + 2, x0 + 3, tb + 5, C)
        over.rect(x0 + 3, tb + 2, x0 + 3, tb + 5, S)
    else:
        # de profil : la sangle descend de l'épaule vers l'arrière, la sacoche est sur la hanche,
        # derrière (le calque « back », sous le corps)
        sx0 = G["sx0"]
        for i in range(tb - tt):
            over.px(sx0 + 2 - i // 3, tt + 1 + i, col2)
        back = sprite.L()
        out["back"] = back
        back.rect(sx0 - 3, tb, sx0, tb + 4, C)
        back.rect(sx0 - 3, tb, sx0 - 3, tb + 4, S)
        back.rect(sx0 - 3, tb + 4, sx0, tb + 4, S)
        back.px(sx0 - 1, tb + 1, "ocre")
    return out


sprite.acc = acc_lot9


# ───────── les gestes en plus ─────────
def arm_point(level, reach):
    """Le bras tendu vers l'extérieur, la main à hauteur de poitrine : il montre (les terres)."""
    def f(G, S, L, k, side, hd, td, drop):
        if side:
            return [S, (S[0] + 2, S[1] + 3), (S[0] + reach, S[1] + 4 - level)]
        sg = -1 if k == "L" else 1
        return [S, (S[0] + sg, S[1] + 3), (S[0] + sg * reach, S[1] + 4 - level)]
    return f


def arm_hold(dy):
    """Les mains devant la poitrine, qui tiennent un papier."""
    def f(G, S, L, k, side, hd, td, drop):
        if side:
            return [S, (S[0] + 1, S[1] + 3), (S[0] + 5, S[1] + 4 + dy)]
        sg = 1 if k == "L" else -1
        return [S, (S[0], S[1] + 3), (S[0] + sg * 3, S[1] + 5 + dy)]
    return f


def A_point(side):
    """Il parle en montrant de la main, lentement, la bouche qui s'ouvre et se ferme."""
    seq = [(3, 6, None), (4, 7, "open"), (4, 7, None), (5, 7, "open"), (4, 7, None), (3, 6, "smile")]
    return [Pose(arms={"R": arm_point(level, reach)}, face={"mouth": mouth} if mouth else {})
            for level, reach, mouth in seq]


def A_show_paper(side):
    """Il tient un papier devant lui, le tapote, le montre."""
    hold = [0, 0, -1, 0]
    if side:
        return [Pose(arms={"R": arm_hold(dy)}, props=[("paper", "R")]) for dy in hold]
    return [Pose(arms={"L": arm_hold(dy), "R": arm_hold(dy)}, props=[("paper", "LR")]) for dy in hold]


def A_lie(side):
    """Couché sur sa natte, fiévreux : les yeux fermés, puis la bouche qui s'ouvre et la tête
    qui bouge (un sommeil agité). L'image est tournée ensuite (props « lie »)."""
    return [Pose(face={"eyes": "closed"}, props=[("lie", None)]),
            Pose(head=(0, 1), face={"eyes": "closed", "mouth": "open"}, props=[("lie", None)])]


def arm_type(lift):
    """Les mains sur le clavier de l'ordinateur posé sur les genoux ; lift : la main se lève
    d'un pixel (elle tape)."""
    def f(G, S, L, k, side, hd, td, drop):
        if side:
            return [S, (S[0], S[1] + 3), (S[0] + 4, S[1] + 5 - lift)]
        sg = 1 if k == "L" else -1
        return [S, (S[0], S[1] + 5), (S[0] + sg * 3, S[1] + 6 - lift)]
    return f


def A_laptop(side):
    """Assise, elle travaille sur son ordinateur : la tête penchée vers l'écran, les mains qui
    tapent l'une après l'autre, puis un petit sourire (ça marche). L'ordinateur est dessiné par
    frame() (props « laptop »)."""
    seq = [(1, 0, None), (0, 1, None), (1, 0, None), (0, 1, None), (0, 0, "smile"), (0, 0, None)]
    return [Pose(legs=("sit_chair",), head=(0, 1), arms={"L": arm_type(left), "R": arm_type(right)},
                 face={"mouth": mouth} if mouth else {}, props=[("laptop", None)])
            for left, right, mouth in seq]


EXTRA = {
    "miantra": [
        ("laptop", A_laptop, 6, True, "Travailler sur l'ordinateur, assise"),
    ],
    "buyer": [
        ("point", A_point, 6, True, "Parler en montrant de la main"),
        ("show_paper", A_show_paper, 4, True, "Montrer un papier"),
    ],
    "kiady": [
        ("lie", A_lie, 2, True, "Couché, fiévreux (sommeil agité)"),
    ],
}


# ───────── les retouches ─────────
def put(g, x, y, value):
    if 0 <= x < N and 0 <= y < N:
        g[y][x] = value


def draw_paper(g, anchors, which, d):
    """Une feuille blanche (5 x 6) tenue par la main, avec des lignes d'écriture et son contour."""
    if which == "LR" and "L" in anchors and "R" in anchors:
        cx = (anchors["L"][0] + anchors["R"][0]) // 2
        top = min(anchors["L"][1], anchors["R"][1]) - 4
        left = cx - 2
    elif which in anchors:
        hx, hy = anchors[which]
        left, top = hx, hy - 4
    else:
        return
    if d == "up":
        # de dos, la feuille est cachée par son corps
        return
    for y in range(top - 1, top + 7):
        for x in range(left - 1, left + 6):
            put(g, x, y, "encre")
    for y in range(top, top + 6):
        for x in range(left, left + 5):
            put(g, x, y, "blanc" if x > left or y > top else "gris")
    for y in (top + 1, top + 3):
        for x in range(left + 1, left + 4):
            put(g, x, y, "cendre")


def draw_laptop(g, anchors, d):
    """L'ordinateur de Miantra sur ses genoux, ouvert.

    De face, on voit le dos de l'écran (gris ardoise, un reflet, un petit logo) qui cache ses
    mains ; de profil, le clavier sous ses mains et l'écran levé au bout, sa face allumée
    tournée vers elle ; de dos, son corps le cache. Un contour d'encre là où il dépasse de son
    corps."""
    cells = {}
    if d == "down" and "L" in anchors and "R" in anchors:
        left, right = min(anchors["L"][0], anchors["R"][0]) - 1, max(anchors["L"][0], anchors["R"][0]) + 1
        bottom = max(anchors["L"][1], anchors["R"][1])
        for y in range(bottom - 5, bottom + 1):
            for x in range(left, right + 1):
                cells[(x, y)] = "tole"
        for x in range(left, right + 1):
            cells[(x, bottom - 5)] = "cendre"
            cells[(x, bottom + 1)] = "gris"
        for y in range(bottom - 5, bottom + 1):
            cells[(left, y)] = "cendre"
        cells[((left + right) // 2, bottom - 3)] = "gris"
    elif d == "right" and "R" in anchors:
        hx, hy = anchors["R"]
        # le clavier, posé sur ses cuisses, sous ses doigts
        for x in range(hx - 2, hx + 4):
            cells[(x, hy + 1)] = "gris"
            cells[(x, hy + 2)] = "tole"
        # l'écran, levé au bout du clavier et un peu penché en arrière
        for y in range(hy - 4, hy + 2):
            lean = 1 if y < hy - 1 else 0
            cells[(hx + 4 + lean, y)] = "blanc"
            cells[(hx + 5 + lean, y)] = "tole"
    else:
        return
    for (x, y), color in cells.items():
        put(g, x, y, color)
    for (x, y) in cells:
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if (nx, ny) not in cells and 0 <= nx < N and 0 <= ny < N and g[ny][nx] in (None, "SHADOW"):
                g[ny][nx] = "encre"


def buyer_touch(g, anchors, d):
    # ses chaussures qui brillent : le reflet (tôle) devient un éclat blanc
    for y in range(24, N):
        for x in range(N):
            if g[y][x] == "tole":
                g[y][x] = "blanc"
    # sa montre dorée, au poignet du bras qu'on voit
    hand = anchors.get("L" if d in ("down", "up") else "R")
    if hand is not None:
        x, y = hand[0], hand[1] - 1
        if g[y][x] not in (None, "SHADOW", "encre"):
            g[y][x] = "jaune"


TOUCH = {"buyer": buyer_touch}


def lie_down(g):
    """Couché sur le dos, la tête à gauche : l'image de face tournée d'un quart de tour, posée au
    bas de la case (la natte est dessinée à part, sous lui), avec une ombre sous le corps."""
    body = [[None if v in (None, "SHADOW") else v for v in row] for row in g]
    # quart de tour : la tête (en haut) passe à gauche, les pieds (en bas) à droite
    turned = [[body[x][N - 1 - y] for x in range(N)] for y in range(N)]
    cells = [(x, y) for y in range(N) for x in range(N) if turned[y][x] is not None]
    x0, x1 = min(x for x, _ in cells), max(x for x, _ in cells)
    y1 = max(y for _, y in cells)
    dx, dy = 16 - (x0 + x1 + 1) // 2, 28 - y1
    out = [[None] * N for _ in range(N)]
    for x, y in cells:
        if 0 <= x + dx < N and 0 <= y + dy < N:
            out[y + dy][x + dx] = turned[y][x]
    for x in range(x0 + dx + 1, x1 + dx):
        if out[29][x] is None:
            out[29][x] = "SHADOW"
    return out


def frame(key: str, spec: dict, pose: Pose, d: str):
    """Une image : (grille 32 x 32, ancres des mains). Gauche = miroir exact de droite."""
    if any(kind == "lie" for kind, _ in pose.props):
        # Couché : la même image dans les quatre directions (il ne regarde nulle part).
        grid, _ = anim.compose(spec, "down", pose)
        return lie_down(grid), {}
    dd = "right" if d == "left" else d
    grid, anchors = anim.compose(spec, dd, pose)
    for kind, which in pose.props:
        if kind == "paper":
            draw_paper(grid, anchors, which, dd)
        elif kind == "laptop":
            draw_laptop(grid, anchors, dd)
    if key in TOUCH:
        TOUCH[key](grid, anchors, dd)
    if d == "left":
        grid = [row[::-1] for row in grid]
        anchors = {("L" if k == "R" else "R"): [N - 1 - v[0], v[1]] for k, v in anchors.items()}
    return grid, anchors


def frames(key: str, spec: dict, fn, d: str):
    return [frame(key, spec, pose, d) for pose in fn(d in ("left", "right"))]


def build(key: str, spec: dict, out: Path) -> Image.Image:
    folder = out / key
    folder.mkdir(parents=True, exist_ok=True)
    meta = dict(character=key, name=spec["name"], cell=[32, 32], anchor=[16, 29], display_scale=2,
                animations={})
    rows = []
    for name, fn, fps, loop, label in list(anim.ANIMS) + EXTRA.get(key, []):
        hands = {}
        first = len(rows)
        for d in anim.DIRS:
            images = frames(key, spec, fn, d)
            rows.append([grid for grid, _ in images])
            hands[d] = [anchors for _, anchors in images]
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
    only = args[args.index("--only") + 1].split(",") if "--only" in args else list(PEOPLE)
    for key in only:
        atlas = build(key, PEOPLE[key], out)
        if previews is not None:
            atlas.resize((atlas.width * 3, atlas.height * 3), Image.NEAREST).save(previews / f"_apercu_{key}.png")
        print(key, atlas.height // 32, "lignes")


if __name__ == "__main__":
    main()
