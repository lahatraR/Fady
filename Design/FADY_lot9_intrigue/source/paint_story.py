"""Lot 9, étape 7 : la lettre du père et les objets de l'histoire.

- father_letter.png (576 x 324, le format du storyboard du lot 2) et father_letter_x2.png
  (1152 x 648, tel qu'à l'écran) : la lettre du père dépliée sur une natte, à la lumière qui
  vient d'en haut à gauche. Le papier jauni, plié en six pour tenir dans l'enveloppe ; une
  écriture penchée à l'encre bleue, illisible mais vraisemblable (la phrase « Ne vends jamais la
  terre des ancêtres » soulignée deux fois) ; la vieille photo glissée dedans, aux bords
  dentelés : le visage du père, enfin (son portrait du lot 1, father_old_photo, passé au
  sépia) ; et l'enveloppe ouverte, dessous. Le tiers droit reste libre : c'est là que le jeu
  pose la transcription.
- icon_father_letter.png (32 x 32 : le dessin 16 x 16 agrandi deux fois) : l'enveloppe usée,
  sur le bouton « Relire la lettre » du journal.
- land_plan.png (16 x 16) : le plan de terrain froissé, tombé de la poche de l'homme de main ;
  land_plan_card.png (440 x 260 : le dessin 220 x 130 agrandi deux fois) : son gros plan, une
  carte au format du lot 7. Les rizières en parcelles, la rivière, la piste ; au crayon rouge,
  deux parcelles hachurées, une croix sur la pierre de limite, un grand cercle. Les mots écrits
  dessus sont posés par le jeu (lisibles) : voir LAND_PLAN_NOTES.
- raider_rope.png et digging_tool.png (16 x 16) : la corde des pilleurs et leur angady (la
  bêche à long manche) abandonnée, deux indices sur la berge de la rivière. Ils reprennent les
  couleurs du campement des pilleurs (world/sites/props : raider_ropes, raider_tools).

Couleurs de la palette du lot 1, contour d'encre, lumière en haut à gauche.

Usage : python paint_story.py <dossier de sortie> [--preview <dossier des aperçus>]
"""
import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
DESIGN = HERE.parents[1]
sys.path.insert(0, str(DESIGN / "FADY_lot1_bible" / "source"))
from pal28 import P, SHADE  # noqa: E402

PHOTO = DESIGN / "FADY_lot1_bible" / "portraits" / "father_old_photo" / "father_old_photo_portrait_neutral.png"
W, H = 576, 324
SHADOW = (0x2A, 0x1A, 0x14, 89)

INK = {"k": "encre", "o": "creme", "w": "blanc", "x": "taxi", "h": "paille", "b": "bois", "p": "peau1",
       "j": "jean", "n": "nuit", "f": "fady", "l": "laterite", "e": "terre", "s": "gris", "c": "cendre",
       "t": "tole", "a": "jaune", "u": "eau", "y": "ciel"}

# L'enveloppe, usée : le coin du haut déchiré (on l'a ouverte), le pli du milieu, le nom écrit à
# l'encre bleue, le bas jauni.
ENVELOPE = [
    "................",
    "................",
    "................",
    ".kkkkkkkkkk.kkk.",
    ".kwwoooooook.kok",
    ".kwoooooooooxkok",
    ".kwoooooooooooxk",
    ".kwoojjjojjooxok",
    ".kwooooojoojooxk",
    ".koooojjjjoooxok",
    ".koxoooooooooxok",
    ".kxooooooooooxxk",
    ".kxxxxxxxxxxxxhk",
    ".kkkkkkkkkkkkkkk",
    "................",
    "................",
]

# Le plan de terrain froissé, par terre : le papier en facettes (les plis attrapent la lumière
# à gauche), des traits bleus de plan et une croix rouge.
LAND_PLAN = [
    "................",
    "................",
    "................",
    "....kkk..kkk....",
    "..kkwwwkkwowkk..",
    ".kwwjwwowwoowok.",
    ".kwwjjjjwosowxk.",
    "..kwwjwowjsfxok.",
    ".kwswjwwjfofxxk.",
    ".kwwsjjjjoosxok.",
    "..kwwsowwjoxxk..",
    "..kkxwwosjxxxk..",
    "....kkkkkkkkk...",
    "..qqqqqqqqqqqq..",
    "................",
    "................",
]

# La corde des pilleurs : un rouleau de corde neuve, ses brins torsadés, un bout qui traîne.
RAIDER_ROPE = [
    "................",
    "................",
    "................",
    "................",
    "....kkkkkkk.....",
    "..kkxhxhxhxkk...",
    ".kxhxhhhhhxhxk..",
    ".khxkkbbbkkxhk..",
    ".kxhkbppbbkhxk..",
    ".khxhkkkkkhxhk..",
    "..kxhxhxhxhxkk..",
    "..qkkkkkkkkkhk..",
    "...qqqqqqqqkxkk.",
    "............khxk",
    "............qkk.",
    "................",
]

# L'angady abandonnée : la bêche à long manche, la lame encore pleine de terre rouge.
DIGGING_TOOL = [
    "..............kk",
    ".............khk",
    "............khbk",
    "...........khbk.",
    "..........khbk..",
    ".........khbk...",
    "........khbk....",
    ".......khbk.....",
    "....kkkhbk......",
    "...ksscbk.......",
    "..ksscctk.......",
    ".ksscctek.......",
    ".kscctelk.......",
    ".kkcteelk.......",
    "..qkkkkkq.......",
    "....qqqq........",
]

GRIDS = {"enveloppe": ENVELOPE, "plan": LAND_PLAN, "corde": RAIDER_ROPE, "angady": DIGGING_TOOL}

# Où le jeu écrit les mots du plan, sur la carte de 440 x 260 (coin haut gauche de chaque texte) :
# le titre tapé à la machine, puis les deux notes au crayon rouge.
LAND_PLAN_NOTES = {"title": (26, 12), "stone": (64, 172), "circle": (312, 162)}


def rgb(name: str) -> tuple:
    c = P[name].lstrip("#")
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


def col(name: str, alpha: int = 255) -> tuple:
    return rgb(name) + (alpha,)


def grid(rows) -> Image.Image:
    """Un dessin en lettres (voir INK) ; « q » est l'ombre au sol, à demi transparente."""
    image = Image.new("RGBA", (len(rows[0]), len(rows)), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, letter in enumerate(row):
            if letter == "q":
                image.putpixel((x, y), SHADOW)
            elif letter != ".":
                image.putpixel((x, y), col(INK[letter]))
    return image


def outline(image: Image.Image, name: str = "encre") -> Image.Image:
    """Un contour d'un pixel autour de ce qui est opaque."""
    out = image.copy()
    src = image.load()
    dst = out.load()
    w, h = image.size
    for y in range(h):
        for x in range(w):
            if src[x, y][3] == 255:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] == 255:
                    dst[x, y] = col(name)
                    break
    return out


def drop_shadow(canvas: Image.Image, shape: Image.Image, at: tuple, offset=(2, 3)) -> None:
    """L'ombre portée d'un objet posé à plat (la lumière vient d'en haut à gauche) : sous lui,
    chaque couleur prend son ombre de la palette (SHADE), sans mélange hors palette."""
    names = {rgb(name): name for name in P}
    dst = canvas.load()
    src = shape.load()
    for y in range(shape.height):
        for x in range(shape.width):
            if src[x, y][3] == 0:
                continue
            cx, cy = at[0] + offset[0] + x, at[1] + offset[1] + y
            if 0 <= cx < canvas.width and 0 <= cy < canvas.height:
                name = names.get(dst[cx, cy][:3])
                if name is not None:
                    dst[cx, cy] = col(SHADE.get(name, name))


BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def dither(x: int, y: int, amount: float) -> bool:
    """Vrai pour une part « amount » des pixels, en trame régulière (pas de bruit)."""
    return (BAYER[y % 4][x % 4] + 0.5) / 16.0 < amount


# --- La natte -----------------------------------------------------------------------------------

def mat() -> Image.Image:
    """Une natte tressée, plus claire en haut à gauche (la lumière d'une fenêtre)."""
    zones = [("bois", "paille", "taxi"), ("peau1", "bois", "paille"), ("encre", "peau1", "bois")]
    image = Image.new("RGBA", (W, H))
    px = image.load()
    for y in range(H):
        for x in range(W):
            light = (x / W) * 0.62 + (y / H) * 0.5
            level = light * 2.0
            zone = int(level)
            if zone < 2 and dither(x, y, level - zone):
                zone += 1
            gap, base, bright = zones[min(zone, 2)]
            bx, by = x // 6, y // 6
            if (bx + by) % 2 == 0:  # brins couchés
                tone = (bright, base, base)[y % 3] if x % 6 != 5 else gap
            else:  # brins debout
                tone = (bright, base, base)[x % 3] if y % 6 != 5 else gap
            px[x, y] = col(tone)
    return image


# --- La lettre ----------------------------------------------------------------------------------

LETTER_BOX = (64, 12, 318, 310)
CREASES_Y = (111, 211)
CREASE_X = 191


def paper(box, rng: random.Random) -> Image.Image:
    """Le papier jauni, plié en six : chaque pli fait une ligne sombre et une ligne claire."""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    sheet = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = sheet.load()
    for y in range(h):
        for x in range(w):
            edge = min(x, y, w - 1 - x, h - 1 - y)
            # les bords mordus par le temps : un pixel ou deux en moins, çà et là
            if edge == 0 and rng.random() < 0.18:
                continue
            tone = "creme"
            aged = 2.2 + 1.6 * math.sin(x * 0.21 + y * 0.13) + rng.random() * 1.2
            if edge < aged:
                tone = "taxi"
            else:
                gx = x0 + x
                left = gx < CREASE_X
                panel = 0 if y0 + y < CREASES_Y[0] else (1 if y0 + y < CREASES_Y[1] else 2)
                # les volets tournés vers la lumière s'éclairent, les autres se voilent
                if left and panel != 1 and dither(x, y, 0.22 - y / h * 0.12):
                    tone = "blanc"
                elif not left and panel == 1 and dither(x, y, 0.09):
                    tone = "taxi"
            px[x, y] = col(tone)
    draw = ImageDraw.Draw(sheet)
    for cy in CREASES_Y:
        draw.line((2, cy - y0, w - 3, cy - y0), fill=col("taxi"))
        draw.line((2, cy - y0 + 1, w - 3, cy - y0 + 1), fill=col("blanc"))
    draw.line((CREASE_X - x0, 2, CREASE_X - x0, h - 3), fill=col("taxi"))
    draw.line((CREASE_X - x0 + 1, 2, CREASE_X - x0 + 1, h - 3), fill=col("blanc"))
    # une auréole d'eau, ancienne, et des piqûres du temps
    for i in range(0, 360, 4):
        t = math.radians(i)
        if (i // 4) % 5 != 0:
            sheet.putpixel((round(200 + 20 * math.cos(t)), round(40 + 12 * math.sin(t))), col("taxi"))
    for _ in range(26):
        sx, sy = rng.randrange(6, w - 6), rng.randrange(6, h - 6)
        sheet.putpixel((sx, sy), col("paille" if rng.random() < 0.5 else "taxi"))
    return sheet


def scrawl(draw: ImageDraw.ImageDraw, x: float, base: int, length: int, rng: random.Random,
           ink: str = "jean", height: float = 3.0) -> None:
    """Un mot à la main : des boucles penchées, des hampes et des jambages au hasard."""
    omega = 2 * math.pi / rng.uniform(3.0, 3.6)
    phase = rng.uniform(0, 2 * math.pi)
    rises = {rng.randrange(0, max(1, length)) for _ in range(rng.randrange(0, 3))}
    falls = {rng.randrange(0, max(1, length)) for _ in range(rng.randrange(0, 2))}
    last = None
    s = 0.0
    while s <= length:
        bump = 0.0
        for r in rises:
            bump -= 4.2 * max(0.0, 1 - abs(s - r) / 1.6)
        for f in falls:
            bump += 3.6 * max(0.0, 1 - abs(s - f) / 1.6)
        yy = base - height / 2 - height / 2 * math.cos(omega * s + phase) + bump
        xx = x + s + 0.9 * math.sin(omega * s + phase) + (base - yy) * 0.35
        point = (round(xx), round(yy))
        if last is not None and point != last:
            draw.line((last, point), fill=col(ink))
        last = point
        s += 0.35
    # l'encre appuie un peu au début du mot
    draw.point((round(x + 0.5), base - 1), fill=col("nuit"))


def handwriting(draw: ImageDraw.ImageDraw, rng: random.Random) -> None:
    """La lettre : la date, « Mon fils », quatre paragraphes, la phrase soulignée, la signature."""
    left, right = LETTER_BOX[0] + 16, LETTER_BOX[2] - 14
    step = 14

    def line(base: int, start: int, end: int) -> None:
        x = start
        while x < end - 6:
            length = min(rng.randrange(7, 30), end - x)
            scrawl(draw, x, base, length, rng, height=3.6)
            x += length + rng.randrange(4, 7)

    base = LETTER_BOX[1] + 24
    line(base, right - 54, right)  # le lieu et la date
    base += step + 4
    scrawl(draw, left, base, 34, rng)  # « Mon fils, »
    base += step + 3
    for lines, indent in ((3, 14), (4, 14), (3, 14)):
        for i in range(lines):
            end = right if i < lines - 1 else right - rng.randrange(40, 110)
            line(base, left + (indent if i == 0 else 0), end)
            base += step
        base += 8
    # « Ne vends jamais la terre des ancêtres. » : soulignée deux fois, d'un trait appuyé
    start, end = left + 14, left + 150
    line(base, start, end)
    for under in (3, 5):
        draw.line((start - 1, base + under, end - 4, base + under - (1 if under == 5 else 0)), fill=col("jean"))
    base += step + 8
    line(base, left + 78, left + 150)  # « Ton père, qui pense à toi »
    base += step + 2
    scrawl(draw, left + 96, base + 2, 44, rng, height=5.0)  # la signature, plus grande
    draw.line((left + 92, base + 6, left + 150, base + 4), fill=col("jean"))
    draw.line((left + 150, base + 4, left + 156, base + 1), fill=col("jean"))


# --- La photo -------------------------------------------------------------------------------------

SEPIA = ["encre", "peau1", "peau2", "bois", "peau3", "paille", "taxi", "creme"]


def sepia_photo() -> Image.Image:
    """Le portrait du père, passé au sépia, avec la bordure dentelée des vieux tirages."""
    face = Image.open(PHOTO).convert("RGBA")
    fw, fh = face.size
    border, bottom = 5, 11
    w, h = fw + 2 * border, fh + border + bottom
    photo = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = photo.load()
    src = face.load()
    lums = [rgb(name) for name in SEPIA]
    lums = [0.3 * r + 0.59 * g + 0.11 * b for r, g, b in lums]
    for y in range(h):
        for x in range(w):
            on_edge = x == 0 or y == 0 or x == w - 1 or y == h - 1
            # le bord dentelé : un pixel sur deux manque, tout autour
            if on_edge and (x + y) % 2 == 1:
                continue
            fx, fy = x - border, y - border
            if 0 <= fx < fw and 0 <= fy < fh:
                r, g, b, a = src[fx, fy]
                if a < 128:
                    # le fond du studio : plus clair en haut à gauche, en trame douce
                    lum = 46 + (215 - (fx + fy) * 0.55) * 0.78
                    low = max(i for i in range(len(SEPIA)) if lums[i] <= lum or i == 0)
                    high = min(low + 1, len(SEPIA) - 1)
                    part = 0.0 if high == low else (lum - lums[low]) / (lums[high] - lums[low])
                    px[x, y] = col(SEPIA[high] if dither(x, y, part) else SEPIA[low])
                    continue
                lum = 46 + (0.3 * r + 0.59 * g + 0.11 * b) * 0.78  # les noirs ont pâli
                index = min(range(len(SEPIA)), key=lambda i: abs(lums[i] - lum))
                px[x, y] = col(SEPIA[index])
            else:
                px[x, y] = col("taxi" if dither(x, y, 0.08) else "creme")
    # une cassure en travers du coin, du temps où elle était pliée dans un portefeuille
    draw = ImageDraw.Draw(photo)
    draw.line((border, border + 22, border + 22, border), fill=col("creme"))
    draw.line((border + 1, border + 22, border + 22, border + 1), fill=col("taxi"))
    return photo


# --- L'enveloppe ouverte, sous la lettre -----------------------------------------------------

def open_envelope() -> Image.Image:
    w, h = 116, 70
    env = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw = ImageDraw.Draw(env)
    draw.rectangle((0, 18, w - 1, h - 1), fill=col("taxi"))
    draw.rectangle((0, 18, w - 1, 21), fill=col("creme"))
    # le rabat ouvert, vers le haut, déchiré au bord
    draw.polygon(((0, 19), (w // 2, 0), (w - 1, 19)), fill=col("creme"))
    for x in range(8, w - 8, 3):
        env.putpixel((x, 19 - abs(x - w // 2) * 19 // (w // 2) + 1), col("taxi"))
    # les plis du dos
    draw.line((0, h - 1, w // 2 - 6, 40), fill=col("paille"))
    draw.line((w - 1, h - 1, w // 2 + 6, 40), fill=col("paille"))
    rng = random.Random(11)
    scrawl(draw, 8, 50, 46, rng, height=3.6)
    return outline(env)


# --- Les images ----------------------------------------------------------------------------------

def father_letter(rng: random.Random) -> Image.Image:
    canvas = mat()
    envelope = open_envelope()
    env_at = (4, 214)
    drop_shadow(canvas, envelope, env_at)
    canvas.alpha_composite(envelope, env_at)
    sheet = outline(paper(LETTER_BOX, rng), "bois")
    sheet_at = (LETTER_BOX[0] - 1, LETTER_BOX[1] - 1)
    framed = Image.new("RGBA", (sheet.width + 2, sheet.height + 2), (0, 0, 0, 0))
    framed.alpha_composite(sheet, (1, 1))
    framed = outline(framed, "bois")
    drop_shadow(canvas, framed, sheet_at)
    canvas.alpha_composite(framed, sheet_at)
    handwriting(ImageDraw.Draw(canvas), rng)
    photo = outline(sepia_photo(), "bois")
    photo_at = (262, 172)
    drop_shadow(canvas, photo, photo_at, (3, 4))
    canvas.alpha_composite(photo, photo_at)
    return canvas


def land_plan_card(rng: random.Random) -> Image.Image:
    """Le plan froissé en gros plan : 220 x 130, agrandi deux fois. En haut, la place du titre ;
    sous la grille des rizières et à côté du cercle, celle des deux notes (LAND_PLAN_NOTES)."""
    w, h = 220, 130
    card = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = card.load()
    seeds = [(rng.randrange(0, w), rng.randrange(0, h)) for _ in range(24)]
    tones = []
    for sx, sy in seeds:
        lit = 1.0 - (sx / w * 0.5 + sy / h * 0.5) + rng.uniform(-0.3, 0.3)
        tones.append("blanc" if lit > 0.5 else "creme")
    margin = 3
    for y in range(h):
        for x in range(w):
            wobble = 1.5 * math.sin(x * 0.19) + 1.5 * math.cos(y * 0.23)
            if min(x, y, w - 1 - x, h - 1 - y) < margin + wobble:
                continue
            dists = sorted((((x - sx) ** 2 + (y - sy) ** 2), i) for i, (sx, sy) in enumerate(seeds))
            near, second = dists[0], dists[1]
            tone = tones[near[1]]
            # les plis : là où deux facettes se touchent ; l'ombre du pli, du côté loin de la lumière
            gap = math.sqrt(second[0]) - math.sqrt(near[0])
            if gap < 1.0:
                tone = "taxi"
            elif gap < 2.2 and tone == "creme" and dither(x, y, 0.5):
                tone = "taxi"
            px[x, y] = col(tone)
    draw = ImageDraw.Draw(card)
    blue = col("jean")
    # la rivière, en bas : une bande d'eau entre deux rives tracées
    for x in range(6, w - 6):
        y = 112 + round(4 * math.sin(x * 0.05))
        draw.line((x, y - 2, x, y + 2), fill=col("eau"))
        card.putpixel((x, y - 3), blue)
        card.putpixel((x, y + 3), blue)
    # la piste, en pointillé, de la rive jusqu'aux terres du cercle
    for i in range(0, 26, 3):
        draw.line((150 - i // 4, 104 - i, 150 - i // 4, 103 - i), fill=blue)
    # les parcelles des rizières, en grille un peu tordue
    xs = [16, 47, 78, 109, 140]
    ys = [26, 46, 66, 84]
    for x in xs:
        draw.line((x, ys[0], x + 2, ys[-1]), fill=blue)
    for j, y in enumerate(ys):
        draw.line((xs[0], y, xs[-1] + 2, y + (1 if j % 2 else 0)), fill=blue)
    # les deux parcelles au crayon rouge (Bezaka, Hanta), et la croix sur la pierre entre elles
    red = col("fady")
    for (cx0, cy0, cx1, cy1) in ((50, 49, 76, 64), (81, 49, 107, 64)):
        for k in range(0, (cx1 - cx0) + (cy1 - cy0), 4):
            a = (cx0 + min(k, cx1 - cx0), cy0 + max(0, k - (cx1 - cx0)))
            b = (cx0 + max(0, k - (cy1 - cy0)), cy0 + min(k, cy1 - cy0))
            draw.line((a, b), fill=red)
    draw.line((73, 50, 84, 62), fill=red, width=2)
    draw.line((84, 50, 73, 62), fill=red, width=2)
    # le grand cercle, tracé vite, autour des terres de la famille (le tombeau sur la colline)
    points = []
    for i in range(0, 385, 5):
        t = math.radians(i - 100)
        points.append((round(180 + 29 * math.cos(t) + (i / 385) * 4), round(50 + 30 * math.sin(t))))
    draw.line(points, fill=red)
    draw.rectangle((174, 42, 186, 50), outline=blue)
    draw.line((172, 42, 180, 36, 188, 42), fill=blue)
    draw.line((166, 60, 194, 58), fill=blue)
    return outline(card)


def icon(rows) -> Image.Image:
    return grid(rows).resize((32, 32), Image.NEAREST)


def check() -> None:
    allowed = {rgb(k) for k in P}
    for name, rows in GRIDS.items():
        assert len(rows) == 16, name
        for y, row in enumerate(rows):
            assert len(row) == 16, (name, y, row)
            assert all(letter in ".q" or letter in INK for letter in row), (name, y, row)


def palette_ok(image: Image.Image) -> bool:
    allowed = {rgb(k) for k in P} | {SHADOW[:3]}
    return all(a == 0 or (r, g, b) in allowed for r, g, b, a in image.getdata())


def main() -> None:
    args = sys.argv[1:]
    if not args:
        sys.exit(__doc__)
    out = Path(args[0])
    out.mkdir(parents=True, exist_ok=True)
    check()
    rng = random.Random(1987)
    letter = father_letter(rng)
    plan_card = land_plan_card(random.Random(31))
    images = {
        "father_letter": letter,
        "father_letter_x2": letter.resize((W * 2, H * 2), Image.NEAREST),
        "icon_father_letter": icon(ENVELOPE),
        "land_plan": grid(LAND_PLAN),
        "land_plan_card": plan_card.resize((440, 260), Image.NEAREST),
        "raider_rope": grid(RAIDER_ROPE),
        "digging_tool": grid(DIGGING_TOOL),
    }
    for name, image in images.items():
        assert palette_ok(image), f"{name} : couleur hors palette"
        image.save(out / f"{name}.png")
    if "--preview" in args:
        folder = Path(args[args.index("--preview") + 1])
        zoom = 8
        small = [images[k] for k in ("land_plan", "raider_rope", "digging_tool")] + [grid(ENVELOPE)]
        sheet = Image.new("RGBA", (len(small) * 20 * zoom, 16 * zoom), col("riz"))
        for i, image in enumerate(small):
            sheet.alpha_composite(image.resize((16 * zoom, 16 * zoom), Image.NEAREST), (i * 20 * zoom, 0))
        sheet.save(folder / "_apercu_objets_histoire.png")
    print(len(images), "dessins")


if __name__ == "__main__":
    main()
