"""Lot 10c : des mouvements plus doux pour le héros.

Pour les quatre tenues du héros (hero_m_abroad, hero_m_local, hero_f_abroad, hero_f_local), au
format du lot 3 (cases de 32 x 32, ancre (16, 29), lignes down, left, right, up) :
- walk : la marche en 8 images (le pied qui se pose, le poids qui descend, la jambe qui passe,
  le corps qui remonte), pour chaque pied ;
- run : la course en 8 images, avec ses temps en l'air ;
- idle : la respiration en 6 images ;
- idle_look : il regarde autour de lui, en 12 images, joué de temps en temps ;
- start et stop : le poids qui part et le poids qui se pose, 2 images chacun.

Les tresses, le sac à dos et le bas du lamba suivent le corps avec une image de retard.

Les poses sont composées par le moteur du lot 3 (Design/FADY_lot3_animations/source/anim.py),
à partir des personnages du lot 1 : mêmes tenues, mêmes couleurs, même contour, même ombre.
Le lot 10c y a ajouté, sans rien changer aux dessins du lot 3 : une jambe par pied
(legs=('feet', ...)), ce qui suit le corps (follow), le regard (look, head_view).

Pour chaque tenue :
- <tenue>_moves_atlas.png : les animations, une ligne par animation et par direction ;
- <tenue>_moves.json : comme le JSON du lot 3 (images, cadence, boucle, lignes, mains), avec en
  plus, pour walk et run, stride_px : la distance au sol (pixels natifs) d'un cycle complet,
  pieds bien posés.
Gauche = miroir exact de droite, comme au lot 3.

Usage : python paint_hero_moves.py <dossier de sortie> [--preview <dossier des aperçus>]
"""
import json
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
DESIGN = HERE.parent.parent
sys.path.insert(0, str(DESIGN / "FADY_lot1_bible" / "source"))
sys.path.insert(0, str(DESIGN / "FADY_lot3_animations" / "source"))
import anim  # noqa: E402
import characters as ch  # noqa: E402
import render  # noqa: E402
from anim import Pose, arm_down, arm_run, arm_swing  # noqa: E402

KEYS = ["hero_m_abroad", "hero_m_local", "hero_f_abroad", "hero_f_local"]
DIRS = anim.DIRS
CELL = 32
COLUMNS = 12                    # la plus longue animation (idle_look)


def skirted(key: str) -> bool:
    """Vrai si la tenue a un pagne : les pas sont plus courts, le pagne reste d'une pièce."""
    return (ch.MAIN[key].get("bottom") or ("",))[0] in anim.SKIRTS


# --- La marche ------------------------------------------------------------------------------------
#
# Un pas en 4 images : le contact (le pied avant se pose, bien loin devant), la descente (le poids
# arrive sur ce pied, le corps est au plus bas), le passage (l'autre jambe passe, levée), la
# montée (le pied d'appui pousse, le corps est au plus haut). Puis la même chose avec l'autre pied.
# Le pied d'appui recule d'autant à chaque image : c'est ce qui fait la distance au sol (stride).

WALK_REACH = 4                  # de profil, le pied avant est à 4 pixels devant la hanche
WALK_REACH_SKIRT = 2            # sous un pagne, le pas est plus court
WALK_FPS = 12
BOB = [0, 1, 0, -1]             # contact, descente, passage, montée


def walk(key: str, side: bool, direction: str = "") -> list:
    skirt = skirted(key)
    poses = []
    for i in range(8):
        step, phase = divmod(i, 4)          # step 0 : A est le pied d'appui ; step 1 : B
        reach = WALK_REACH_SKIRT if skirt else WALK_REACH
        stance = reach - reach * phase / 2  # le pied d'appui recule : reach, reach/2, 0, -reach/2
        swing = -stance
        lift = [0, 1, 2, 1][phase] if not skirt else [0, 1, 1, 0][phase]
        support, moving = (stance, 0), (swing, lift)
        a, b = (support, moving) if step == 0 else (moving, support)
        if side:
            # le bras suit la jambe de l'autre côté
            arms = {"R": arm_swing(-round(a[0] / reach * 2))}
            sway = a[0] / 2 if skirt else 0
            legs = ("feet", a, b, sway)
        else:
            # de face, pas de pied devant ou derrière : la jambe qui passe se lève, l'autre porte
            a, b = (0, a[1]), (0, b[1])
            # le bras qui passe devant (celui du côté de la jambe d'appui) rentre la main
            swing_arm = [0, 1, 1, 0][phase]
            arms = {"L": arm_down(0), "R": arm_down(-swing_arm)} if step == 0 else {"L": arm_down(swing_arm), "R": arm_down(0)}
            legs = ("feet", a, b, 0)
        poses.append(Pose(legs=legs, torso=(0, BOB[phase]), arms=arms))
    return poses


def walk_stride(key: str) -> int:
    """La distance au sol d'un cycle de marche : deux pas ; à chaque pas, le pied d'appui recule
    de reach (devant) à -reach (derrière)."""
    return 4 * (WALK_REACH_SKIRT if skirted(key) else WALK_REACH)


# --- La course --------------------------------------------------------------------------------------
#
# Un pas en 4 images : le contact (le pied se pose sous le corps, le corps au plus bas), la
# poussée (le même pied, loin derrière : il pousse), l'envol (les deux pieds en l'air, le corps au
# plus haut), la descente (l'autre pied va se poser). Le pied ne touche le sol que deux images :
# entre elles, il recule de toute la longueur d'appui. En l'air, rien ne peut glisser.

RUN_FPS = 14
RUN_CONTACT = 3                 # le pied se pose à 3 pixels devant la hanche, pousse à 3 derrière
RUN_CONTACT_SKIRT = 2
# Le pied A sur les 8 images (décalage, levé) ; B fait la même chose 4 images plus tard.
RUN_A = [(3, 0), (-3, 0), (-5, 2), (-2, 3), (-4, 2), (1, 3), (4, 1), (5, 0)]
RUN_BOB = [1, 0, -1, -1]


def run(key: str, side: bool, direction: str = "") -> list:
    skirt = skirted(key)
    reach = RUN_CONTACT_SKIRT if skirt else RUN_CONTACT
    poses = []
    for i in range(8):
        phase = i % 4
        (adx, alift), (bdx, blift) = RUN_A[i], RUN_A[(i + 4) % 8]
        scale = reach / RUN_CONTACT
        a = (adx * scale, min(alift, 1) if skirt else alift)
        b = (bdx * scale, min(blift, 1) if skirt else blift)
        # les bras pliés vont et viennent à l'opposé des jambes
        arm = [-1, 0, 1, 1, 1, 0, -1, -1][i]
        if side:
            legs = ("feet", a, b, a[0] / 2 if skirt else 0)
            arms = {"R": arm_run(arm)}
            torso = (1, RUN_BOB[phase])           # penché en avant
        else:
            legs = ("feet", (0, a[1]), (0, b[1]), 0)
            arms = {"L": arm_run(1 if arm < 0 else 0), "R": arm_run(1 if arm > 0 else 0)}
            torso = (0, RUN_BOB[phase])
        poses.append(Pose(legs=legs, torso=torso, arms=arms))
    return poses


def run_stride(key: str) -> int:
    """Le pied d'appui recule de 2 x contact par image d'appui ; en l'air, le corps garde sa
    vitesse : 8 images de 2 x contact."""
    return 8 * 2 * (RUN_CONTACT_SKIRT if skirted(key) else RUN_CONTACT)


# --- La respiration ---------------------------------------------------------------------------------
#
# Lente (2 secondes) : les épaules et la tête descendent d'un pixel, restent, remontent. Le sac,
# les tresses, le lamba suivent une image plus tard : c'est le léger mouvement des vêtements.

IDLE_FPS = 3
IDLE_BOB = [0, 0, 0, 1, 1, 1]


def idle(key: str, side: bool, direction: str = "") -> list:
    return [Pose(torso=(0, dy)) for dy in IDLE_BOB]


# --- Le regard --------------------------------------------------------------------------------------
#
# 2 secondes, joué de temps en temps : de face, il regarde d'un côté, tourne la tête, cligne des
# yeux, regarde de l'autre ; de profil, il lève les yeux, se tourne vers nous, cligne ; de dos, il
# tourne la tête d'un côté puis de l'autre (on voit son profil).

LOOK_FPS = 6


def look_down() -> list:
    n, blink = Pose(), Pose(face={"eyes": "closed"})
    left, right = Pose(look=(-1, 0)), Pose(look=(1, 0))
    turned_left, turned_right = Pose(look=(-1, 0), head=(-1, 0)), Pose(look=(1, 0), head=(1, 0))
    return [n, left, turned_left, turned_left, turned_left, left, blink, right, turned_right, turned_right, right, n]


def look_side() -> list:
    n, blink = Pose(), Pose(face={"eyes": "closed"})
    up, down = Pose(look=(0, -1)), Pose(look=(0, 1))
    toward = Pose(head_view="down")
    return [n, up, up, up, n, toward, toward, toward, n, blink, down, n]


def look_up() -> list:
    n = Pose()
    half_l, half_r = Pose(head=(-1, 0)), Pose(head=(1, 0))
    prof_l, prof_r = Pose(head_view="left"), Pose(head_view="right")
    return [n, half_l, prof_l, prof_l, prof_l, half_l, n, half_r, prof_r, prof_r, half_r, n]


def idle_look(key: str, side: bool, direction: str = "") -> list:
    if side:
        return look_side()
    return look_up() if direction == "up" else look_down()


# --- Le départ et l'arrêt -----------------------------------------------------------------------------
#
# Le départ : le corps se penche et descend un peu (le poids part vers l'avant), puis la première
# jambe se lève ; la marche enchaîne sur son contact. L'arrêt : le pied avant se pose, le haut du
# corps continue sur son élan, puis les pieds se rejoignent et le corps se pose avant de respirer.

START_FPS = 14
STOP_FPS = 10


def start(key: str, side: bool, direction: str = "") -> list:
    reach = WALK_REACH_SKIRT if skirted(key) else WALK_REACH
    if side:
        return [Pose(torso=(1, 1), legs=("feet", (0, 0), (-1, 0), 0), arms={"R": arm_swing(-1)}),
                Pose(torso=(1, 0), legs=("feet", (reach / 2, 1), (-reach / 2, 0), 0), arms={"R": arm_swing(-2)})]
    return [Pose(torso=(0, 1)),
            Pose(torso=(0, 0), legs=("feet", (0, 1), (0, 0), 0), arms={"L": arm_down(1), "R": arm_down(1)})]


def stop(key: str, side: bool, direction: str = "") -> list:
    reach = WALK_REACH_SKIRT if skirted(key) else WALK_REACH
    if side:
        return [Pose(torso=(1, 1), legs=("feet", (reach - 1, 0), (-reach / 2, 1), 0), arms={"R": arm_swing(1)}),
                Pose(torso=(0, 1), legs=("feet", (1, 0), (0, 0), 0))]
    return [Pose(torso=(0, 1), legs=("feet", (0, 0), (0, 1), 0)),
            Pose(torso=(0, 1))]


# Les animations : nom, poses, images/s, boucle, libellé, distance au sol (ou None).
ANIMS = [
    ("walk", walk, WALK_FPS, True, "Marcher (8 images, un pied puis l'autre)", walk_stride),
    ("run", run, RUN_FPS, True, "Courir (8 images, avec les temps en l'air)", run_stride),
    ("idle", idle, IDLE_FPS, True, "Immobile (la respiration, les vêtements qui suivent)", None),
    ("idle_look", idle_look, LOOK_FPS, False, "Regarder autour de soi (de temps en temps)", None),
    ("start", start, START_FPS, False, "Partir (le poids qui part)", None),
    ("stop", stop, STOP_FPS, False, "S'arrêter (le poids qui se pose)", None),
]


# --- Le rendu ---------------------------------------------------------------------------------------

def follow_body(poses: list, loop: bool) -> list:
    """Ce qui suit le corps (tresses, sac, lamba) prend la place qu'avait le torse à l'image
    d'avant. Une animation jouée une fois part d'une pose debout (le torse à sa place)."""
    for i, pose in enumerate(poses):
        pose.follow = poses[i - 1].torso if (i > 0 or loop) else (0, 0)
    return poses


def frames(key: str, poses_for, direction: str, loop: bool) -> list:
    """Les images d'une animation dans une direction : [(grille, mains)]."""
    side = direction in ("left", "right")
    poses = follow_body(poses_for(key, side, direction), loop)
    return [anim.compose(ch.MAIN[key], direction, p) for p in poses]


def sheet(rows: list, columns: int) -> Image.Image:
    img = Image.new("RGBA", (CELL * columns, CELL * len(rows)))
    for j, row in enumerate(rows):
        for i, g in enumerate(row):
            img.alpha_composite(render.grid_to_img(g), (i * CELL, j * CELL))
    return img


def build(key: str, out: Path) -> dict:
    """La planche et le JSON d'une tenue."""
    meta = {"character": key, "name": ch.MAIN[key]["name"], "cell": [CELL, CELL], "anchor": [16, 29],
            "display_scale": 2, "atlases": {"moves": f"{key}_moves_atlas.png"}, "animations": {}}
    rows = []
    for name, poses_for, fps, loop, label, stride_of in ANIMS:
        r0 = len(rows)
        hands = {}
        for d in DIRS:
            images = frames(key, poses_for, d, loop)
            rows.append([g for g, _ in images])
            hands[d] = [a for _, a in images]
        entry = {"label": label, "fps": fps, "loop": loop, "frames": len(rows[-1]), "atlas": "moves",
                 "rows": {d: r0 + i for i, d in enumerate(DIRS)}, "hands": hands}
        if stride_of is not None:
            entry["stride_px"] = stride_of(key)
        meta["animations"][name] = entry
    folder = out / key
    folder.mkdir(parents=True, exist_ok=True)
    sheet(rows, COLUMNS).save(folder / f"{key}_moves_atlas.png")
    (folder / f"{key}_moves.json").write_text(json.dumps(meta, ensure_ascii=False, indent=1), encoding="utf-8")
    return meta


# --- Les aperçus --------------------------------------------------------------------------------------

GRASS = (96, 146, 62, 255)
EARTH = (176, 132, 84, 255)


def preview_sheet(key: str, out: Path, folder: Path) -> None:
    """Toutes les animations d'une tenue, × 4, sur l'herbe."""
    atlas = Image.open(folder / key / f"{key}_moves_atlas.png")
    img = Image.new("RGBA", atlas.size, GRASS)
    img.alpha_composite(atlas)
    img.resize((img.width * 4, img.height * 4), Image.NEAREST).save(out / f"_apercu_{key}.png")


# Dans le jeu : le héros va à 175 pixels du monde par seconde (87,5 pixels du dessin), et la
# marche ne dépasse pas 1,2 fois sa cadence (Player.WALK_MAX_SCALE).
GAME_SPEED = 87.5
GAME_WALK_SCALE = 1.2


def preview_gif(key: str, out: Path, folder: Path) -> None:
    """Quatre vignettes qui bougent, sur un sol à rayures : la marche et la course, le sol à la
    vitesse que donne stride_px (les pieds posés restent sur leur rayure) ; puis la marche comme
    dans le jeu (le sol à la vitesse du héros : les pieds glissent un peu)."""
    meta = json.loads((folder / key / f"{key}_moves.json").read_text(encoding="utf-8"))["animations"]
    atlas = Image.open(folder / key / f"{key}_moves_atlas.png")
    panels = [("walk", "right", 1.0, None), ("walk", "down", 1.0, None), ("run", "right", 1.0, None),
              ("walk", "right", GAME_WALK_SCALE, GAME_SPEED)]
    w, h, fps, scale = 56, 40, 50, 4
    images = []
    for tick in range(fps * 3):
        t = tick / fps
        frame = Image.new("RGBA", (w * len(panels) + 2 * (len(panels) - 1), h), (40, 30, 24, 255))
        for p, (name, d, cadence, ground) in enumerate(panels):
            a = meta[name]
            speed = ground if ground is not None else a["stride_px"] * a["fps"] / a["frames"]
            index = int(t * a["fps"] * cadence) % a["frames"]
            panel = Image.new("RGBA", (w, h), GRASS)
            travel = t * speed
            for y in range(h):
                for x in range(w):
                    # des rayures de terre tous les 6 pixels, qui défilent sous les pieds
                    u = (x + travel) if d == "right" else (y + travel)
                    if (d == "right" and y >= 31 or d == "down") and int(u) % 6 == 0:
                        panel.putpixel((x, y), EARTH)
            row = a["rows"][d]
            panel.alpha_composite(atlas.crop((index * CELL, row * CELL, (index + 1) * CELL, (row + 1) * CELL)), (12, 4))
            frame.alpha_composite(panel, (p * (w + 2), 0))
        images.append(frame.resize((frame.width * scale, frame.height * scale), Image.NEAREST).convert("RGB"))
    images[0].save(out / f"_apercu_{key}_pas.gif", save_all=True, append_images=images[1:], duration=1000 // fps, loop=0)


if __name__ == "__main__":
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE.parent / "characters"
    previews = Path(sys.argv[sys.argv.index("--preview") + 1]) if "--preview" in sys.argv else None
    for key in KEYS:
        meta = build(key, out)
        strides = {n: a["stride_px"] for n, a in meta["animations"].items() if "stride_px" in a}
        print(key, strides)
        if previews is not None:
            previews.mkdir(parents=True, exist_ok=True)
            preview_sheet(key, previews, out)
            preview_gif(key, previews, out)
