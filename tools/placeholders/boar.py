"""Le lambo (sanglier sauvage) provisoire, en attendant le lot 8b de Claude Design.

Usage (depuis la racine du dépôt) :
    python tools/placeholders/boar.py              # écrit game/animals/boar_atlas.png
    python tools/placeholders/boar.py --game DIR   # dans un autre dossier de jeu (une copie)

Le dessin suit le format des animaux du lot 4 (voir animals/animals.json) : une case de
32 × 32 par image, une ligne par animation et par direction (down, left, right, up ; left est
le miroir de right), l'ombre déjà dessinée sous les pattes. Les animations portent les noms
demandés au lot 8b : idle, move, telegraph, attack, hurt, flee. Quand le vrai lambo arrivera,
il suffira de remplacer l'image (et l'entrée « boar » de animals.json si ses cases changent).

Le dessin est fait de formes simples (ellipses, rectangles) remplies d'une couleur de la
palette, puis cerné à l'encre d'un pixel, comme les animaux du lot 4. Un lambo de Madagascar
(Potamochoerus) a le poil roux, une crinière claire sur le dos et de petites défenses.
"""
from __future__ import annotations

import argparse
from dataclasses import dataclass, field
from pathlib import Path

from PIL import Image

REPO_ROOT = Path(__file__).resolve().parents[2]

## La palette du lot 1 (fady_palette_28.gpl) : seules ces couleurs sont utilisées.
INK = (42, 26, 20, 255)
LATERITE = (122, 46, 30, 255)
EARTH = (181, 70, 42, 255)
CREAM = (243, 230, 200, 255)
WHITE = (244, 240, 230, 255)
SKIN1 = (62, 36, 26, 255)
SKIN2 = (94, 56, 38, 255)
## L'ombre sous les pattes : l'encre, transparente (comme le lot 4).
SHADOW = (42, 26, 20, 90)

CELL = 32
## Les pieds (l'ancre) : le bas des pattes touche cette ligne.
ANCHOR = (16, 28)
DIRECTIONS = ("down", "left", "right", "up")


@dataclass
class Pose:
    """Une image du lambo : où sont ses pattes, sa tête, son corps."""
    ## Décalage (x, levée) de chaque patte : avant proche, avant loin, arrière proche, arrière loin.
    legs: tuple[tuple[int, int], ...] = ((0, 0), (0, 0), (0, 0), (0, 0))
    ## La tête baissée (pixels vers le bas) : il gratte le sol ou il charge.
    head_down: int = 0
    ## Le corps monte ou descend (la respiration, le galop).
    body_dy: int = 0
    ## Les yeux fermés (touché).
    eyes_closed: bool = False
    ## La queue dressée (il s'enfuit).
    tail_up: bool = False
    ## Recul du corps entier (touché).
    body_dx: int = 0


@dataclass
class Canvas:
    """Une case de 32 × 32 : les couleurs posées, avant le cerne d'encre."""
    pixels: dict[tuple[int, int], tuple[int, int, int, int]] = field(default_factory=dict)

    def put(self, x: int, y: int, color: tuple[int, int, int, int]) -> None:
        if 0 <= x < CELL and 0 <= y < CELL:
            self.pixels[(x, y)] = color

    def ellipse(self, cx: float, cy: float, rx: float, ry: float, color) -> None:
        for y in range(CELL):
            for x in range(CELL):
                if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1.0:
                    self.put(x, y, color)

    def rect(self, x0: int, y0: int, x1: int, y1: int, color) -> None:
        """Remplit de x0 à x1 et de y0 à y1, bornes comprises."""
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.put(x, y, color)

    def shade_below(self, y_from: int, color, among) -> None:
        """Assombrit le bas du corps : les pixels de couleur among, à partir de la ligne y_from."""
        for (x, y), c in list(self.pixels.items()):
            if y >= y_from and c == among:
                self.pixels[(x, y)] = color

    def render(self) -> Image.Image:
        """L'image finale : l'ombre, puis le dessin cerné d'un pixel d'encre."""
        image = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
        shadow = Canvas()
        shadow.ellipse(ANCHOR[0] + 0.5, ANCHOR[1] + 0.5, 10.5, 1.8, SHADOW)
        for (x, y), c in shadow.pixels.items():
            image.putpixel((x, y), c)
        for (x, y) in self.pixels:
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if (nx, ny) not in self.pixels and 0 <= nx < CELL and 0 <= ny < CELL:
                    image.putpixel((nx, ny), INK)
        for (x, y), c in self.pixels.items():
            image.putpixel((x, y), c)
        return image


def side(pose: Pose) -> Image.Image:
    """De profil, tourné vers la droite."""
    c = Canvas()
    dx, dy, hd = pose.body_dx, pose.body_dy, pose.head_down
    # Les pattes d'abord (le corps passe devant leur haut). Celles de loin, plus sombres.
    leg_x = (19, 21, 8, 10)
    for index, (x, (shift, lift)) in enumerate(zip(leg_x, pose.legs)):
        far = index % 2 == 1
        c.rect(x + shift + dx, 23 + dy, x + shift + dx + 1, 26 - lift, SKIN1 if far else LATERITE)
    # La queue : une petite touffe, tombante ou dressée.
    if pose.tail_up:
        c.rect(4 + dx, 13 + dy, 4 + dx, 17 + dy, LATERITE)
        c.put(4 + dx, 12 + dy, CREAM)
    else:
        c.rect(4 + dx, 17 + dy, 4 + dx, 21 + dy, LATERITE)
        c.put(4 + dx, 21 + dy, CREAM)
    # Le corps, massif à l'avant (les épaules plus hautes que la croupe).
    c.ellipse(13.5 + dx, 19.5 + dy, 9.0, 5.0, EARTH)
    c.ellipse(18.0 + dx, 18.5 + dy, 5.0, 5.5, EARTH)
    c.shade_below(22 + dy, LATERITE, EARTH)
    # La tête, en coin vers le groin.
    hx, hy = 24 + dx, 19 + dy + hd
    c.ellipse(hx + 0.5, hy + 0.5, 4.0, 3.5, EARTH)
    c.rect(hx + 3, hy, hx + 5, hy + 2, SKIN2)
    c.put(hx + 5, hy, SKIN1)
    c.shade_below(hy + 2, LATERITE, EARTH)
    # L'oreille, dressée.
    c.rect(hx - 2, hy - 4, hx - 1, hy - 3, LATERITE)
    c.put(hx - 2, hy - 5, LATERITE)
    # La défense, qui remonte au coin de la gueule.
    c.put(hx + 3, hy + 3, WHITE)
    c.put(hx + 4, hy + 2, WHITE)
    # L'œil.
    c.put(hx + 1, hy - 1, INK)
    if pose.eyes_closed:
        c.put(hx, hy - 1, INK)
    # La crinière claire le long du dos, en mèches.
    for x in range(7, 21):
        top = min(y for (px, y) in c.pixels if px == x + dx)
        c.put(x + dx, top, CREAM)
        if x % 3 == 0:
            c.put(x + dx, top - 1, CREAM)
    return c.render()


def front(pose: Pose) -> Image.Image:
    """De face (il vient vers nous)."""
    c = Canvas()
    dy, hd = pose.body_dy, pose.head_down
    lifts = [pose.legs[0][1], pose.legs[2][1]]
    c.rect(11, 23 + dy, 12, 26 - lifts[0], LATERITE)
    c.rect(19, 23 + dy, 20, 26 - lifts[1], LATERITE)
    # Le corps derrière la tête, plus large.
    c.ellipse(16.0, 19.0 + dy, 8.0, 5.5, EARTH)
    c.shade_below(22 + dy, LATERITE, EARTH)
    # Les oreilles.
    c.rect(9, 13 + dy, 10, 15 + dy, LATERITE)
    c.rect(21, 13 + dy, 22, 15 + dy, LATERITE)
    # La tête.
    hy = 20 + dy + hd
    c.ellipse(16.0, hy, 5.0, 4.0, EARTH)
    # Le groin et ses narines.
    c.rect(14, hy + 1, 17, hy + 3, SKIN2)
    c.put(14, hy + 2, SKIN1)
    c.put(17, hy + 2, SKIN1)
    # Les défenses.
    c.put(12, hy + 2, WHITE)
    c.put(12, hy + 1, WHITE)
    c.put(19, hy + 2, WHITE)
    c.put(19, hy + 1, WHITE)
    # Les yeux.
    for x in (13, 18):
        c.put(x, hy - 2, INK)
        if pose.eyes_closed:
            c.put(x + (1 if x == 13 else -1), hy - 2, INK)
    # La crinière, entre les oreilles.
    c.rect(15, 13 + dy, 16, 15 + dy, CREAM)
    return c.render()


def back(pose: Pose) -> Image.Image:
    """De dos (il s'éloigne)."""
    c = Canvas()
    dy = pose.body_dy
    lifts = [pose.legs[0][1], pose.legs[2][1]]
    c.rect(11, 23 + dy, 12, 26 - lifts[0], LATERITE)
    c.rect(19, 23 + dy, 20, 26 - lifts[1], LATERITE)
    c.ellipse(16.0, 19.0 + dy, 8.0, 6.0, EARTH)
    c.shade_below(22 + dy, LATERITE, EARTH)
    # Les oreilles, qui dépassent en haut.
    c.rect(9, 12 + dy, 10, 14 + dy, LATERITE)
    c.rect(21, 12 + dy, 22, 14 + dy, LATERITE)
    # La crinière, tout le long du dos.
    for y in range(13, 22):
        c.put(16 if y % 2 else 15, y + dy, CREAM)
        c.put(15 if y % 2 else 16, y + dy, CREAM)
    # La queue.
    tail_top = 17 if pose.tail_up else 22
    c.rect(16, tail_top + dy, 16, tail_top + 3 + dy, LATERITE)
    c.put(16, tail_top - 1 + dy if pose.tail_up else tail_top + 4 + dy, CREAM)
    return c.render()


## Les animations : (nom, images par seconde, boucle, poses). Pattes : (avant proche, avant
## loin, arrière proche, arrière loin), chacune (décalage x, levée).
STEP_A = ((1, 1), (-1, 0), (-1, 0), (1, 1))
STEP_B = ((-1, 0), (1, 1), (1, 1), (-1, 0))
ANIMATIONS = (
    ("idle", 3, True, (Pose(), Pose(body_dy=1))),
    ("move", 8, True, (Pose(legs=STEP_A), Pose(), Pose(legs=STEP_B), Pose())),
    # Il gratte le sol : la tête baissée, une patte avant qui racle vers l'arrière.
    ("telegraph", 10, True, (
        Pose(head_down=1, legs=((1, 1), (0, 0), (0, 0), (0, 0))),
        Pose(head_down=1, legs=((-1, 0), (0, 0), (0, 0), (0, 0))),
        Pose(head_down=1, legs=((-2, 1), (0, 0), (0, 0), (0, 0)), body_dy=1),
        Pose(head_down=1, legs=((0, 0), (0, 0), (0, 0), (0, 0))),
    )),
    # La charge : la tête basse, le galop (pattes allongées puis rassemblées).
    ("attack", 14, True, (
        Pose(head_down=2, legs=((2, 1), (2, 1), (-2, 1), (-2, 1)), body_dy=-1),
        Pose(head_down=2, legs=((0, 0), (1, 0), (0, 0), (-1, 0))),
        Pose(head_down=2, legs=((-2, 1), (-1, 1), (2, 1), (1, 1)), body_dy=1),
        Pose(head_down=2, legs=((0, 0), (-1, 0), (0, 0), (1, 0))),
    )),
    ("hurt", 8, False, (Pose(eyes_closed=True, body_dx=-1), Pose(eyes_closed=True))),
    ("flee", 12, True, (Pose(legs=STEP_A, tail_up=True), Pose(tail_up=True, body_dy=-1),
                        Pose(legs=STEP_B, tail_up=True), Pose(tail_up=True, body_dy=-1))),
)


def build_atlas() -> tuple[Image.Image, dict]:
    columns = max(len(poses) for _, _, _, poses in ANIMATIONS)
    atlas = Image.new("RGBA", (columns * CELL, len(ANIMATIONS) * len(DIRECTIONS) * CELL), (0, 0, 0, 0))
    entry: dict = {"cell": [CELL, CELL], "anchor": list(ANCHOR), "animations": {}}
    row = 0
    for name, fps, loop, poses in ANIMATIONS:
        rows = {}
        for direction in DIRECTIONS:
            for column, pose in enumerate(poses):
                if direction == "down":
                    image = front(pose)
                elif direction == "up":
                    image = back(pose)
                else:
                    image = side(pose)
                    if direction == "left":
                        image = image.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
                atlas.paste(image, (column * CELL, row * CELL))
            rows[direction] = row
            row += 1
        entry["animations"][name] = {"frames": len(poses), "fps": fps, "loop": loop, "rows": rows}
    return atlas, entry


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--game", type=Path, default=REPO_ROOT / "game", help="le dossier du jeu (game/)")
    args = parser.parse_args()
    atlas, entry = build_atlas()
    path = args.game / "animals" / "boar_atlas.png"
    atlas.save(path)
    print(f"{path} : {atlas.size[0]} × {atlas.size[1]}")
    print("Entrée « boar » pour animals.json :", entry)


if __name__ == "__main__":
    main()
