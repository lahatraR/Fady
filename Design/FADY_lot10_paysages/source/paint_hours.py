"""Priorité 4 : les heures du jour par tables de couleurs.

Le jour, le monde est tel qu'il est peint. Aux autres moments, deux choses changent :
- la teinte du monde (le CanvasModulate de WorldClock) baisse la lumière : c'est elle qui fait
  la nuit, et les lampes du jeu (PointLight2D) éclairent par-dessus ;
- une table de couleurs (LUT) change les couleurs de tout l'écran (ScreenEffects, dans le même
  shader que le « monde en colère ») : l'or du soir, le rose et le violet du crépuscule, le bleu
  de lune, le lilas de l'aube. Une table sait faire ce qu'une simple teinte ne sait pas : garder
  les verts verts à l'heure dorée, laisser la lumière d'une lampe chaude au milieu de la nuit
  bleue, bleuir les ombres et réchauffer les lumières.

Fichiers écrits :
- hours_lut.png : les 4 tables (heure dorée, crépuscule, nuit, aube), l'une sous l'autre.
  Chaque table : 16 cases de 16 × 16 (256 × 16). Dans la case b, le pixel (r, g) donne la
  couleur que prend (r, g, b) ; entre deux valeurs, le shader mélange (trilinéaire).
  Le jour n'a pas de table : l'image reste telle qu'elle est peinte.
- _apercu_heures.png : toute la carte (une capture du jeu, de jour, sans interface) à chaque
  moment, passée par la teinte du monde puis par la table, comme dans le jeu (sans les lampes).

Les teintes du monde sont lues dans game/world/world_clock.gd : on ne les recopie pas ici.

Usage : python paint_hours.py <dossier de sortie> [--jeu <dossier du jeu>] [--carte <capture>]
"""
import argparse
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fady_paint import CIEL, CREME, JACARANDA, NUIT, TOLE  # noqa: E402

HERE = Path(__file__).resolve().parent
CELLS = 16
# L'ordre des tables dans l'image, comme WorldClock.Moment (sans le jour).
MOMENTS = ["GOLDEN", "DUSK", "NIGHT", "DAWN"]
NAMES = {"DAY": "jour", "GOLDEN": "heure dorée", "DUSK": "crépuscule", "NIGHT": "nuit", "DAWN": "aube"}

LUM = np.array([0.299, 0.587, 0.114])


def rgb(color) -> np.ndarray:
    return np.array(color, float) / 255.0


def lum(c: np.ndarray) -> np.ndarray:
    """La clarté perçue (l'œil voit le vert plus clair que le bleu), avec un dernier axe de 1."""
    return (c @ LUM)[..., None]


def smooth(e0: float, e1: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def saturate(c: np.ndarray, k: float) -> np.ndarray:
    """k < 1 : les couleurs pâlissent vers le gris ; k > 1 : elles s'avivent."""
    gray = lum(c)
    return gray + (c - gray) * k


def ramp(x: np.ndarray, stops: list) -> np.ndarray:
    """Une rampe de couleurs : stops = [(clarté, couleur 0-255), ...], dans l'ordre."""
    xs = [s[0] for s in stops]
    out = np.zeros(x.shape[:-1] + (3,))
    for ch in range(3):
        out[..., ch] = np.interp(x[..., 0], xs, [rgb(s[1])[ch] for s in stops])
    return out


def lamp_lit(c: np.ndarray, out: np.ndarray) -> np.ndarray:
    """La nuit, la lumière d'une lampe reste chaude dans le bleu. La teinte de la nuit bleuit tout
    ce qui n'est pas éclairé (le bleu y passe devant le rouge) : un pixel clair et nettement plus
    rouge que bleu est donc sous une lampe. Il prend la couleur d'un feu, à sa clarté (sur
    l'herbe, une lampe jaune donnerait sinon un rond vert)."""
    light = lum(c)
    lit = smooth(0.30, 0.52, light) * smooth(0.10, 0.24, c[..., 0:1] - c[..., 2:3])
    fire = ramp(light, [(0.0, (60, 30, 20)), (0.45, (206, 122, 60)), (0.75, (250, 192, 112)),
                        (1.0, (255, 238, 196))])
    lamp = c + (fire - c) * 0.5
    return out + (lamp - out) * lit


def warm(c: np.ndarray) -> np.ndarray:
    """1 pour une couleur chaude (la terre, la latérite, la peau, le bois), 0 pour une froide
    (l'herbe, les feuilles, l'eau, la tôle)."""
    return smooth(-0.02, 0.1, c[..., 0:1] - c[..., 1:2]) * smooth(-0.04, 0.06, c[..., 0:1] - c[..., 2:3])


# --- Les tables ---------------------------------------------------------------------------------
# Chaque fonction reçoit la couleur DÉJÀ passée par la teinte du monde (comme dans le jeu).

def golden(c: np.ndarray) -> np.ndarray:
    """L'heure dorée : le soleil bas. On AJOUTE du chaud dans les lumières au lieu de multiplier
    par de l'orange (qui rendait les verts kaki) ; les ombres bleuissent un peu (le ciel les
    éclaire) : le contraste chaud-froid de la fin du jour."""
    light = lum(c)
    out = c + (rgb((240, 146, 66)) - 0.45) * 0.25 * smooth(0.12, 0.8, light)
    shade = 1.0 - smooth(0.06, 0.4, light)
    out = out + (out * np.array([0.86, 0.86, 1.1]) - out) * shade * 0.8
    return saturate(out, 1.1)


def dusk(c: np.ndarray) -> np.ndarray:
    """Le crépuscule : le soleil est couché, le ciel rose et violet éclaire tout. Les couleurs
    chaudes (la terre, la peau, le bois) virent au rose, les froides (l'herbe, les feuilles) au
    vert-bleu : jamais de gris boueux (du violet posé sur du vert donne de la boue). Les ombres
    virent à l'indigo, les clairs prennent le rose du ciel."""
    light = lum(c)
    rose = c * np.array([1.08, 0.86, 0.97])
    cool = c * np.array([0.76, 0.92, 1.2])
    out = cool + (rose - cool) * warm(c)
    out = saturate(out, 0.85)
    shade = 1.0 - smooth(0.04, 0.3, light)
    out = out + (out * np.array([0.84, 0.8, 1.22]) - out) * shade * 0.7
    out = out + (rgb(JACARANDA) - 0.4) * 0.12 * (1.0 - shade)
    return out + np.array([0.06, 0.0, 0.03]) * smooth(0.3, 0.75, light)


def night(c: np.ndarray) -> np.ndarray:
    """La nuit : la lune. Chaque couleur prend la place de sa clarté sur une rampe bleue tirée de
    la palette (nuit, tôle, ciel) ; un peu plus d'un tiers de sa couleur d'origine reste (l'herbe
    reste un peu verte, la latérite un peu rouge). La lumière d'une lampe garde sa couleur."""
    light = lum(c)
    moon = ramp(light, [
        (0.0, (10, 12, 26)),
        (0.08, NUIT),
        (0.2, (38, 52, 88)),
        (0.34, TOLE),
        (0.5, CIEL),
        (0.75, (214, 226, 236)),
        (1.0, (246, 248, 252)),
    ])
    out = moon + (c - light) * 0.4
    return lamp_lit(c, out)


def dawn(c: np.ndarray) -> np.ndarray:
    """L'aube : une lumière fraîche, rose et lilas, et la brume du matin qui relève les ombres."""
    light = lum(c)
    morning = ramp(light, [
        (0.0, (34, 34, 62)),
        (0.25, (96, 96, 140)),
        (0.5, (170, 152, 184)),
        (0.75, (232, 196, 206)),
        (1.0, (255, 244, 236)),
    ])
    out = morning + (c - light) * 0.45
    out = c + (out - c) * 0.58
    # La brume : les ombres se relèvent un peu.
    mist = (rgb(JACARANDA) + rgb(CREME) * 2.0) / 3.0
    return out + (mist * 0.7 - out) * (1.0 - smooth(0.0, 0.45, light)) * 0.16


GRADES = {"GOLDEN": golden, "DUSK": dusk, "NIGHT": night, "DAWN": dawn}


# --- La table, et sa lecture comme dans le jeu --------------------------------------------------

def make_table() -> np.ndarray:
    """L'image des 4 tables : (16 × 4, 256, 3), en 0-255."""
    v = np.arange(CELLS) / (CELLS - 1)
    # grid[g, b, r] = (r, g, b)
    g, b, r = np.meshgrid(v, v, v, indexing="ij")
    grid = np.stack([r, g, b], axis=-1)
    strips = []
    for moment in MOMENTS:
        out = np.clip(GRADES[moment](grid), 0.0, 1.0)
        # (g, b, r) -> une ligne par g, les cases b côte à côte, r dans chaque case.
        strips.append(out.reshape(CELLS, CELLS * CELLS, 3))
    return np.round(np.concatenate(strips, axis=0) * 255.0).astype(np.uint8)


def apply_table(image: np.ndarray, table: np.ndarray, strip: int) -> np.ndarray:
    """Passe une image (0-1) par une table, en mélangeant les 8 voisins comme le shader."""
    lut = table[strip * CELLS:(strip + 1) * CELLS].astype(float) / 255.0
    lut = lut.reshape(CELLS, CELLS, CELLS, 3)  # [g, b, r]
    pos = np.clip(image, 0.0, 1.0) * (CELLS - 1)
    low = np.floor(pos).astype(int)
    high = np.minimum(low + 1, CELLS - 1)
    f = pos - low
    out = np.zeros_like(image)
    for dr in (0, 1):
        for dg in (0, 1):
            for db in (0, 1):
                ri = high[..., 0] if dr else low[..., 0]
                gi = high[..., 1] if dg else low[..., 1]
                bi = high[..., 2] if db else low[..., 2]
                w = ((f[..., 0] if dr else 1 - f[..., 0]) * (f[..., 1] if dg else 1 - f[..., 1])
                     * (f[..., 2] if db else 1 - f[..., 2]))
                out += lut[gi, bi, ri] * w[..., None]
    return out


def read_tints(game: Path) -> dict:
    """Les teintes du monde de chaque moment, lues dans world_clock.gd (DAY_COLOR...)."""
    text = (game / "world" / "world_clock.gd").read_text(encoding="utf-8")
    tints = {}
    for moment in ["DAY"] + MOMENTS:
        found = re.search(r"const %s_COLOR := Color\(([^)]*)\)" % moment, text)
        if found is None:
            raise SystemExit("world_clock.gd n'a pas de %s_COLOR" % moment)
        tints[moment] = np.array([float(x) for x in found.group(1).split(",")[:3]])
    return tints


def preview(out: Path, table: np.ndarray, tints: dict, capture: Path) -> None:
    base = np.asarray(Image.open(capture).convert("RGB"), float) / 255.0
    w, h = 640, 360
    pad = 22
    strip_h = CELLS * 2
    sheet = Image.new("RGB", (3 * w, 2 * (h + pad) + len(MOMENTS) * (strip_h + 4) + pad), (20, 14, 10))
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("arial.ttf", 14)
    except OSError:
        font = ImageFont.load_default()
    for i, moment in enumerate(["DAY"] + MOMENTS):
        tinted = base * tints[moment]
        graded = tinted if moment == "DAY" else apply_table(tinted, table, MOMENTS.index(moment))
        im = Image.fromarray(np.round(np.clip(graded, 0, 1) * 255).astype(np.uint8))
        im = im.resize((w, h), Image.LANCZOS)
        x, y = (i % 3) * w, (i // 3) * (h + pad)
        sheet.paste(im, (x, y + pad))
        draw.text((x + 6, y + 5), NAMES[moment], fill=CREME, font=font)
    # Les tables elles-mêmes, × 2, sous les aperçus.
    y = 2 * (h + pad) + pad
    for i, moment in enumerate(MOMENTS):
        strip = Image.fromarray(table[i * CELLS:(i + 1) * CELLS]).resize((256 * 2, strip_h), Image.NEAREST)
        sheet.paste(strip, (120, y))
        draw.text((6, y + 10), NAMES[moment], fill=CREME, font=font)
        y += strip_h + 4
    # La dernière case libre de la grille : ce que dit la planche.
    x, y = 2 * w, h + pad
    for k, line in enumerate([
        "Toute la carte, à chaque moment de la journée :",
        "la teinte du monde (WorldClock), puis la table",
        "de couleurs (ScreenEffects), comme dans le jeu.",
        "Sans les lampes : en jeu, leur lumière reste",
        "chaude au milieu de la nuit bleue.",
    ]):
        draw.text((x + 16, y + pad + 20 + k * 18), line, fill=CREME, font=font)
    sheet.save(out / "_apercu_heures.png")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("out", type=Path)
    parser.add_argument("--jeu", type=Path, default=HERE.parents[2] / "game")
    parser.add_argument("--carte", type=Path, default=HERE / "carte_jour.png")
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    table = make_table()
    Image.fromarray(table).save(args.out / "hours_lut.png")
    preview(args.out, table, read_tints(args.jeu), args.carte)
    print("hours_lut.png", table.shape[1], "x", table.shape[0], "+ _apercu_heures.png")


if __name__ == "__main__":
    main()
