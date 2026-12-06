"""Lot 8a : l'interface du combat (dossier ui/).

Comme au lot 7 : chaque image est dessinée à la taille du dessin (une icône fait 12 x 12), puis
livrée agrandie × 2 au plus proche (24 x 24). Les cadres extensibles (9-slice) donnent leurs
marges dans ui.json (en pixels de l'image livrée).

Les icônes sont dessinées en caractères (une lettre = une couleur, voir LEGEND) : on lit le
dessin dans le code, et on le corrige pixel par pixel.

Usage : python paint_combat_ui.py <dossier de sortie>
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fx_kit import *  # noqa: E402,F401,F403

LEGEND = {
    ".": None, "K": ENCRE, "W": BLANC, "C": CREME, "G": GRIS, "A": CENDRE, "O": OCRE, "P": OR_PALE,
    "T": TERRE, "L": LATERITE, "R": FADY, "r": FADY_SOMBRE, "B": BOIS, "b": BOIS_CLAIR, "E": EAU,
    "e": EAU_CLAIRE, "N": NUIT, "F": FORET, "f": PROFOND, "H": HERBE, "Z": RIZ, "S": PAILLE,
    "D": LAT_CLAIR, "Y": TERRE_OMBRE, "M": (62, 120, 66),  # M : la mousse (lot 10)
}


def icon(rows: list) -> np.ndarray:
    h, w = len(rows), len(rows[0])
    img = blank(w, h)
    for y, row in enumerate(rows):
        assert len(row) == w, f"ligne {y} : {len(row)} au lieu de {w} ({row})"
        for x, ch in enumerate(row):
            color = LEGEND[ch]
            if color is not None:
                img[y, x] = (*color, OPAQUE)
    return img


# --- Le souffle : la vie du héros (5 à l'écran) -------------------------------------------------------

BREATH_FULL = [
    "....KKKK....",
    "..KKeeeeKK..",
    ".KeeeWWeeEK.",
    ".KeeWeeWeEK.",
    "KeeeeeeWeEEK",
    "KeWWWWWeEEEK",
    "KeeeeeeeEEEK",
    "KeWWWWWWWeEK",
    ".KEEEEEEWEK.",
    ".KEEEEWWEfK.",
    "..KKEEEEKK..",
    "....KKKK....",
]


def recolor(img: np.ndarray, mapping: dict) -> np.ndarray:
    out = img.copy()
    for src, dst in mapping.items():
        m = np.all(img[:, :, :3] == src, axis=2) & (img[:, :, 3] > 0)
        out[m, :3] = dst
    return out


def breath_icons():
    full = icon(BREATH_FULL)
    # Vide : la perle éteinte (indigo de nuit), le souffle à peine marqué.
    empty = recolor(full, {EAU_CLAIRE: NUIT, EAU: NUIT, PROFOND: NUIT, BLANC: CENDRE})
    empty[np.all(empty[:, :, :3] == CENDRE, axis=2)] = (*CENDRE, OPAQUE)
    # Le souffle qui se brise : 4 images. Une fêlure, les deux moitiés s'écartent, s'éteignent.
    frames = []
    f = full.copy()
    crack = [(7, 1), (6, 2), (6, 3), (5, 4), (6, 5), (6, 6), (5, 7), (5, 8), (6, 9), (6, 10)]
    for x, y in crack:
        f[y, x] = (*BLANC, OPAQUE)
    frames.append(f)
    left = full.copy()
    right = full.copy()
    for y in range(12):
        cut = dict(crack).get(y, 6) if y not in (0, 11) else 6
        left[y, cut:] = 0
        right[y, :cut] = 0
    f = blank(12, 12)
    paste(f, left, -1, 0)
    paste(f, right, 1, 1)
    for x, y in crack:
        put(f, x, y, ENCRE) if f[y, x, 3] == 0 else None
    frames.append(f)
    f = blank(12, 12)
    paste(f, recolor(left, {EAU_CLAIRE: EAU, BLANC: EAU_CLAIRE}), -2, 1)
    paste(f, recolor(right, {EAU_CLAIRE: EAU, BLANC: EAU_CLAIRE}), 2, 2)
    f[~checker(12, 12) & (f[:, :, 3] > 0)] = 0
    frames.append(f)
    f = empty.copy()
    for x, y in ((3, 2), (8, 1), (5, 0)):
        put(f, x, y, EAU_CLAIRE)
    frames.append(f)
    return full, empty, frames


# --- Les jauges (cadre en bois sculpté, 9-slice) ------------------------------------------------------

def carved_frame(w: int, h: int, window: tuple, studs: bool = True) -> np.ndarray:
    """Un cadre de bois : contour d'encre, bois avec un liseré clair en haut et une ombre en bas,
    des encoches sculptées, une fenêtre vide (x, y, largeur, hauteur) pour la jauge."""
    img = blank(w, h)
    img[:, :] = (*BOIS, OPAQUE)
    img[0, :] = img[-1, :] = (*ENCRE, OPAQUE)
    img[:, 0] = img[:, -1] = (*ENCRE, OPAQUE)
    img[1, 1:-1] = (*BOIS_CLAIR, OPAQUE)
    img[-2, 1:-1] = (*LATERITE, OPAQUE)
    # Les coins arrondis.
    for x, y in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        img[y, x] = 0
    for x, y in ((1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)):
        img[y, x] = (*ENCRE, OPAQUE)
    wx, wy, ww, wh = window
    # La fenêtre, bordée d'encre en haut (le creux) et de bois clair en bas (le rebord éclairé).
    img[wy - 1, wx - 1:wx + ww + 1] = (*ENCRE, OPAQUE)
    img[wy:wy + wh, wx - 1] = (*ENCRE, OPAQUE)
    img[wy:wy + wh, wx + ww] = (*ENCRE, OPAQUE)
    img[wy + wh, wx - 1:wx + ww + 1] = (*BOIS_CLAIR, OPAQUE)
    img[wy:wy + wh, wx:wx + ww] = 0
    if studs:
        # Un clou d'ocre à chaque bout.
        cy = wy + wh // 2
        for cx in (2, w - 3):
            img[cy, cx] = (*OCRE, OPAQUE)
            img[cy - 1, cx] = (*OR_PALE, OPAQUE)
    return img


def window_fill(w: int, h: int, window: tuple, light: tuple, body: tuple, shade: tuple) -> np.ndarray:
    """Le remplissage d'une jauge : seulement dans la fenêtre, éclairé en haut, ombré en bas."""
    img = blank(w, h)
    wx, wy, ww, wh = window
    img[wy:wy + wh, wx:wx + ww] = (*body, OPAQUE)
    img[wy, wx:wx + ww] = (*light, OPAQUE)
    if wh > 2:
        img[wy + wh - 1, wx:wx + ww] = (*shade, OPAQUE)
    return img


def window_back(w: int, h: int, window: tuple) -> np.ndarray:
    """Le fond de la jauge vide : le creux sombre, avec la trame de la nuit."""
    img = blank(w, h)
    wx, wy, ww, wh = window
    img[wy:wy + wh, wx:wx + ww] = (*ENCRE, OPAQUE)
    sub = checker(ww, wh)
    block = img[wy:wy + wh, wx:wx + ww]
    block[sub] = (*NUIT, OPAQUE)
    return img


def bars():
    # Les jauges fines du hasina et du tody : 24 x 8, la fenêtre fait 3 pixels de haut.
    w, h = 24, 8
    window = (4, 3, 16, 3)
    frame = carved_frame(w, h, window)
    back = window_back(w, h, window)
    hasina = window_fill(w, h, window, OR_PALE, OCRE, TERRE_OMBRE)
    tody = window_fill(w, h, window, LAT_CLAIR, LATERITE, FADY_SOMBRE)
    wrath = window_fill(w, h, window, (232, 120, 120) if False else BLANC, FADY, FADY_SOMBRE)
    wrath[window[1], window[0]:window[0] + window[2]] = (*TERRE, OPAQUE)
    # La barre du boss : plus large et plus haute, 32 x 10, fenêtre de 4 pixels.
    bw, bh = 32, 10
    bwin = (5, 3, 22, 4)
    boss_frame = carved_frame(bw, bh, bwin)
    boss_back = window_back(bw, bh, bwin)
    boss_fill = window_fill(bw, bh, bwin, LAT_CLAIR, TERRE, LATERITE)
    # La plaque du nom : bois sombre, liseré clair, quatre clous d'ocre.
    pw, ph = 24, 12
    plate = blank(pw, ph)
    plate[:, :] = (*BOIS, OPAQUE)
    plate[0, :] = plate[-1, :] = (*ENCRE, OPAQUE)
    plate[:, 0] = plate[:, -1] = (*ENCRE, OPAQUE)
    plate[1, 1:-1] = (*BOIS_CLAIR, OPAQUE)
    plate[-2, 1:-1] = (*LATERITE, OPAQUE)
    plate[2:-2, 1] = (*BOIS_CLAIR, OPAQUE)
    for x, y in ((0, 0), (pw - 1, 0), (0, ph - 1), (pw - 1, ph - 1)):
        plate[y, x] = 0
    for x, y in ((1, 1), (pw - 2, 1), (1, ph - 2), (pw - 2, ph - 2)):
        plate[y, x] = (*ENCRE, OPAQUE)
    for x, y in ((3, 3), (pw - 4, 3), (3, ph - 4), (pw - 4, ph - 4)):
        plate[y, x] = (*OCRE, OPAQUE)
    # Une frise sculptée (losanges) le long du haut et du bas, entre les clous.
    for x in range(6, pw - 6, 3):
        plate[2, x] = (*LATERITE, OPAQUE)
        plate[ph - 3, x] = (*LATERITE, OPAQUE)
    images = {
        "bar_frame": frame, "bar_back": back, "hasina_fill": hasina, "tody_fill": tody, "tody_fill_wrath": wrath,
        "boss_bar_frame": boss_frame, "boss_bar_back": boss_back, "boss_bar_fill": boss_fill, "boss_plate": plate,
    }
    # Les marges du 9-slice, en pixels du dessin (× 2 dans ui.json) : gauche, haut, droite, bas.
    margins = {
        "bar_frame": (4, 3, 4, 2), "bar_back": (4, 3, 4, 2), "hasina_fill": (4, 3, 4, 2), "tody_fill": (4, 3, 4, 2),
        "tody_fill_wrath": (4, 3, 4, 2), "boss_bar_frame": (5, 3, 5, 3), "boss_bar_back": (5, 3, 5, 3),
        "boss_bar_fill": (5, 3, 5, 3), "boss_plate": (5, 4, 5, 4),
    }
    return images, margins


# --- Les fady actifs dans le lieu : 9 pictos, normaux et « brisés » ---------------------------------

FADY_PICTOS = {
    "shoe": [  # être chaussé
        "............",
        "............",
        "..KKKK......",
        ".KbbbBK.....",
        ".KbBBBK.....",
        ".KbBBBBKKK..",
        ".KbBBKCKCBKK",
        ".KbBBBBBBBbK",
        ".KBBBBBBBBBK",
        ".KCCCCCCCCCK",
        "..KKKKKKKKK.",
        "............",
    ],
    "tomb": [  # frapper vers un tombeau : la pierre levée et le tombeau de pierre
        "............",
        "..KK........",
        ".KWGK.......",
        ".KGAK.......",
        ".KGAKKKKKK..",
        ".KGAKWGGGAK.",
        ".KGAKGGGGAK.",
        "KKKKKKKKKKKK",
        "KWGGGGGGGGAK",
        "KGGGGGGGGGAK",
        "KAAAAAAAAAAK",
        "KKKKKKKKKKKK",
    ],
    "note": [  # siffler
        "......KKK...",
        "......KWWK..",
        "......KWCWK.",
        "......KWKCK.",
        "......KWK.K.",
        "......KWK...",
        "......KWK...",
        "...KKKKWK...",
        "..KWWWWWK...",
        "..KWWWWCK...",
        "..KCWWCCK...",
        "...KKKKK....",
    ],
    "moon": [  # la nuit
        "....KKKK....",
        "..KKWWCK....",
        ".KWWCKK.....",
        ".KWCK.......",
        "KWCK........",
        "KWCK........",
        "KWCK.......K",
        "KWCCK.....KK",
        ".KWCCKKKKKCK",
        ".KWWCCCCCCK.",
        "..KKWWCCKK..",
        "....KKKK....",
    ],
    "pointing": [  # montrer du doigt
        "............",
        "............",
        "....KKKKKKK.",
        "...KDDDDDDDK",
        "..KDDDKKKKK.",
        ".KDDDDDK....",
        ".KDDKDDK....",
        ".KDDDDDK....",
        ".KDDKDDK....",
        "..KDDDDK....",
        "..KKKKKK....",
        "............",
    ],
    "zebu": [  # le zébu
        "KK........KK",
        "KCK......KCK",
        ".KCK....KCK.",
        ".KCCKKKKCCK.",
        "KBKKBbbBKKBK",
        ".KKBbbbbBKK.",
        "..KBKbbKBK..",
        "..KBbbbbBK..",
        "...KBbbBK...",
        "...KYYYYK...",
        "...KYKKYK...",
        "....KKKK....",
    ],
    "boar": [  # le sanglier
        "............",
        ".KK......KK.",
        ".KBK....KBK.",
        "..KBKKKKBK..",
        "..KBbbbbBK..",
        ".KBBKbbKBBK.",
        ".KBBBBBBBBK.",
        "KWKBYYYYBKWK",
        ".KWYKYYKYWK.",
        "..KYYYYYYK..",
        "...KKKKKK...",
        "............",
    ],
    "sacred_tree": [  # l'arbre sacré (un tissu blanc noué autour du tronc)
        "...KKKKKK...",
        "..KFFZZFFK..",
        ".KFZZFFFFFK.",
        "KFFZFFFFFFfK",
        "KFFFFFFFFffK",
        ".KFFFFFFffK.",
        "..KKKBBKKK..",
        "....KBbK....",
        "....KWWK....",
        "....KBbK....",
        "..KKBBBBKK..",
        "..KKKKKKKK..",
    ],
    "water": [  # l'eau
        ".....KK.....",
        "....KeeK....",
        "....KeEK....",
        "...KeEEEK...",
        "...KeEEEK...",
        "..KeWEEEEK..",
        "..KeWEEEEK..",
        ".KeEWEEEEfK.",
        ".KEEEEEEEfK.",
        ".KEEEEEEffK.",
        "..KEEEEffK..",
        "...KKKKKK...",
    ],
    "dig": [  # bêcher (le jour sacré) : l'angady, la bêche à long manche
        "..........KK",
        ".........KbK",
        "........KbBK",
        ".......KbBK.",
        "......KbBK..",
        ".....KbBK...",
        "..KKKbBK....",
        ".KGGKBK.....",
        "KWGGGK......",
        "KGGAK.......",
        "KGAK........",
        "KKK.........",
    ],
    "left_hand": [  # donner de la main gauche : une main tendue qui donne
        "............",
        "............",
        "............",
        "....KKK.....",
        "...KOPOK....",
        "KKKKKOKKKK..",
        "KDDDDDDDDDK.",
        ".KDDDDDDDDDK",
        "..KKKKDDDDDK",
        "......KDDDDK",
        ".......KKKK.",
        "............",
    ],
    "lemur": [  # le lémurien (varika, maki) : visage gris, grands yeux ocre
        ".KK......KK.",
        ".KAK....KAK.",
        "..KAKKKKAK..",
        ".KAGGGGGGAK.",
        ".KGOKGGKOGK.",
        ".KGOOGGOOGK.",
        ".KGGGWWGGGK.",
        "..KGWWWWGK..",
        "...KWKKWK...",
        "....KWWK....",
        ".....KK.....",
        "............",
    ],
    "word": [  # nommer les esprits : une parole
        "............",
        "..KKKKKKKK..",
        ".KWCCCCCCCK.",
        "KWCCCCCCCCCK",
        "KCCKCCKCCKCK",
        "KCCCCCCCCCCK",
        ".KCCCCCCCCK.",
        "..KKKCCKKK..",
        "....KCK.....",
        "....KK......",
        "............",
        "............",
    ],
    "turn_back": [  # se retourner en quittant un lieu sacré
        "............",
        "...KKKKK....",
        "..KCCCCCK...",
        ".KCKKKKKCK..",
        ".KCK...KCK..",
        ".KCK..KKCKK.",
        ".KCK.KCCCCCK",
        ".KCK..KCCCK.",
        ".KCK...KCK..",
        ".KCK....K...",
        ".KCK........",
        "..K.........",
    ],
    "elder": [  # interrompre un aîné : l'ancien, sa canne
        "....KKKK....",
        "...KGGGGK...",
        "...KDDDDK...",
        "...KDKDDK...",
        "...KDDDDK...",
        "....KGGK....",
        "..KKKCCKKK.K",
        ".KCCCCCCCKbK",
        ".KCCCCCCCKbK",
        ".KCCCCCCCKbK",
        ".KGGGGGGGKbK",
        ".KKKKKKKKKKK",
    ],
}

# La fêlure d'un fady brisé : une diagonale en zigzag, du haut à droite au bas à gauche.
CRACK = [(10, 0), (9, 1), (9, 2), (8, 3), (7, 4), (7, 5), (6, 6), (5, 7), (5, 8), (4, 9), (3, 10), (2, 11)]


def broken(img: np.ndarray) -> np.ndarray:
    """Le picto « brisé » : passé au rouge fady (le clair en rouge, le sombre en rouge sombre),
    traversé d'une fêlure blanche. Le contour d'encre reste le même."""
    out = img.copy()
    solid = out[:, :, 3] > 0
    ink = np.all(out[:, :, :3] == ENCRE, axis=2) & solid
    lum = out[:, :, :3].astype(float) @ np.array([0.3, 0.59, 0.11])
    out[solid & ~ink & (lum >= 120)] = (*FADY, OPAQUE)
    out[solid & ~ink & (lum < 120)] = (*FADY_SOMBRE, OPAQUE)
    for x, y in CRACK:
        if solid[y, x] and not ink[y, x]:
            out[y, x] = (*BLANC, OPAQUE)
    return out


# --- Les touches et la souris ---------------------------------------------------------------------

def key_frame() -> np.ndarray:
    """Une touche du clavier (9-slice) : le dessus crème, le flanc gris, le contour d'encre."""
    w, h = 10, 11
    img = blank(w, h)
    img[:, :] = (*CREME, OPAQUE)
    img[0, :] = img[-1, :] = (*ENCRE, OPAQUE)
    img[:, 0] = img[:, -1] = (*ENCRE, OPAQUE)
    img[-3:-1, 1:-1] = (*GRIS, OPAQUE)
    img[-3, 1:-1] = (*CENDRE, OPAQUE)
    img[1, 1:-1] = (*BLANC, OPAQUE)
    for x, y in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        img[y, x] = 0
    for x, y in ((1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)):
        img[y, x] = (*ENCRE, OPAQUE)
    return img


MOUSE = [
    "...KKKKKK...",
    "..KXXXKYYK..",
    ".KXXXXKYYYK.",
    ".KXXXXKYYYK.",
    ".KXXXXKYYYK.",
    ".KKKKKKKKKK.",
    ".KCCCCCCCCK.",
    ".KCCCCCCCGK.",
    ".KCCCCCCCGK.",
    ".KGCCCCCGGK.",
    "..KGGGGGGK..",
    "...KKKKKK...",
]


def mouse(left: bool) -> np.ndarray:
    rows = [r.replace("X", "O" if left else "C").replace("Y", "C" if left else "O") for r in MOUSE]
    return icon(rows)


# --- Les objets : soins et équipement (les offrandes sont déjà dessinées au lot 8b) -----------------

ITEMS = {
    "meal": [  # un repas : un bol de riz et des brèdes
        "............",
        "............",
        "....KKKK....",
        "...KWWCWK...",
        "..KWWCWZHK..",
        ".KKWCWZHHKK.",
        ".KTTTTTTTTK.",
        ".KDTTTTTTLK.",
        "..KTTTTTLK..",
        "...KLLLLK...",
        "....KKKK....",
        "............",
    ],
    "herbs": [  # des plantes qui soignent : une botte de feuilles nouée
        "....KK..KK..",
        "...KZZKKZHK.",
        "..KZHHKZHHK.",
        "..KHHFKHHFK.",
        "...KFKZHFK..",
        "....KKHFKK..",
        ".KKZHKFKZK..",
        "KZHHFKKHHK..",
        ".KKFKOOKK...",
        "....KOOK....",
        "....KFFK....",
        ".....KK.....",
    ],
    "staff_plain": [  # le bâton de bouvier, simple
        "..........KK",
        ".........KbK",
        "........KbBK",
        ".......KbBK.",
        "......KbBK..",
        ".....KbBK...",
        "....KbBK....",
        "...KbBK.....",
        "..KbBK......",
        ".KbBK.......",
        "KBBK........",
        "KKK.........",
    ],
    "staff_carved": [  # le bâton sculpté, à bagues d'ocre
        "..........KK",
        ".........KbK",
        "........KOOK",
        ".......KbBK.",
        "......KOOK..",
        ".....KbBK...",
        "....KOOK....",
        "...KbBK.....",
        "..KbBK......",
        ".KbBK.......",
        "KBBK........",
        "KKK.........",
    ],
    "staff_hardwood": [  # le bâton de bois dur, sombre, au pommeau rond
        ".........KKK",
        "........KbBK",
        "........KBLK",
        ".......KBLK.",
        "......KBLK..",
        ".....KBLK...",
        "....KBLK....",
        "...KBLK.....",
        "..KBLK......",
        ".KBLK.......",
        "KLLK........",
        "KKK.........",
    ],
    "lamba_white": [  # le lamba blanc, de coton
        "............",
        "..KKKKKKKK..",
        ".KWWWWWWWCK.",
        ".KWCWWWWWCK.",
        ".KWWWWWWWCK.",
        ".KWWWWWWCCK.",
        ".KWWWWWWWCK.",
        ".KWCWWWWWCK.",
        ".KGGGGGGGGK.",
        ".KGKGKGKGKK.",
        "..K.K.K.K...",
        "............",
    ],
    "lamba_striped": [  # le lamba rayé, ocre et crème
        "............",
        "..KKKKKKKK..",
        ".KCOOCCOOCK.",
        ".KCOOCCOOCK.",
        ".KCOOCCOOCK.",
        ".KCOOCCOOCK.",
        ".KCOOCCOOCK.",
        ".KCOOCCOOCK.",
        ".KYTTYYTTYK.",
        ".KCKCKCKCKK.",
        "..K.K.K.K...",
        "............",
    ],
    "lamba_indigo": [  # le lamba indigo, bordé de crème
        "............",
        "..KKKKKKKK..",
        ".KCNNNNNNCK.",
        ".KCNENNNNCK.",
        ".KCNNNNNNCK.",
        ".KCNNNNENCK.",
        ".KCNNNNNNCK.",
        ".KCNENNNNCK.",
        ".KCCCCCCCCK.",
        ".KCKCKCKCKK.",
        "..K.K.K.K...",
        "............",
    ],
    "sandals": [  # les sandales de cuir (une semelle et ses lanières croisées)
        "............",
        "....KKKK....",
        "...KYYYYK...",
        "..KBYYYYBK..",
        "..KYBYYBYK..",
        "..KYYBBYYK..",
        "..KYBYYBYK..",
        "..KBYYYYBK..",
        "..KYYYYYYK..",
        "..KYYYYYYK..",
        "...KYYYYK...",
        "....KKKK....",
    ],
    "barefoot": [  # pieds nus : une empreinte
        "...KKKKKKK..",
        "..KDKDKDKDK.",
        "...KKKKKKK..",
        "...KDDDDDK..",
        "..KDDDDDDK..",
        "..KDDDDDDK..",
        "..KDDDDDK...",
        "...KDDDDK...",
        "...KDDDDDK..",
        "...KDDDDDK..",
        "....KDDDK...",
        ".....KKK....",
    ],
}

FOE_KINDS = {
    "spirit": [  # un esprit : une petite flamme de lumière, sans visage
        "......KK....",
        ".....KCK....",
        "....KCWK....",
        "...KCWWCK...",
        "..KCWWWWCK..",
        "..KeWWWWCK..",
        ".KeCWWWCeK..",
        ".KeCCWCCeK..",
        ".KeeCCCeeK..",
        "..KeeeeeK...",
        "...KeeeK....",
        "....KKK.....",
    ],
    "creature": [  # une créature : une empreinte de patte
        "............",
        "....KKKK....",
        "...KbBBBK...",
        ".KK.KKKK.KK.",
        "KbBK....KbBK",
        "KBBK....KBBK",
        ".KK.KKKK.KK.",
        "...KbBBBK...",
        "..KbBBBBBK..",
        "..KBBBBBBK..",
        "...KBBBBK...",
        "....KKKK....",
    ],
    "human": [  # un humain : la tête et les épaules
        "............",
        "....KKKK....",
        "...KBBBBK...",
        "...KDDDDK...",
        "...KDDDDK...",
        "...KDDDDK...",
        "....KDDK....",
        "..KKKCCKKK..",
        ".KCCCCCCCCK.",
        ".KCCCCCCCCK.",
        ".KGGGGGGGGK.",
        ".KKKKKKKKKK.",
    ],
}


# --- Tout ensemble ---------------------------------------------------------------------------------

def preview(images: dict, out: Path):
    """Une planche lisible (× 2 en plus) et une maquette du HUD de combat."""
    names = list(images.keys())
    cols = 10
    cell = 72
    rows = (len(names) + cols - 1) // cols
    font = ImageFont.truetype(str(FONT), 11)
    sheet = Image.new("RGBA", (cols * cell, rows * (cell + 16)), (70, 76, 64, 255))
    draw = ImageDraw.Draw(sheet)
    for i, name in enumerate(names):
        img = images[name]
        big = Image.fromarray(img).resize((img.shape[1] * 2, img.shape[0] * 2), Image.NEAREST)
        if big.width > cell - 4:
            big = Image.fromarray(img)
        x, y = (i % cols) * cell, (i // cols) * (cell + 16)
        sheet.alpha_composite(big, (x + (cell - big.width) // 2, y + (cell - big.height) // 2))
        draw.text((x + 2, y + cell), name, fill=(243, 230, 200), font=font)
    sheet.save(out / "_planche_interface.png")


FONT = Path(__file__).resolve().parents[3] / "game" / "ui" / "fady" / "fonts" / "AlegreyaSans-Medium.ttf"


def main(out: Path):
    out.mkdir(parents=True, exist_ok=True)
    data = {"scale": 2, "images": {}}
    native = {}
    full, empty, breaking = breath_icons()
    native["breath_full"], native["breath_empty"] = full, empty
    native["breath_break"] = strip(breaking)
    data["images"]["breath_break"] = {"frames": 4, "fps": 10, "cell": [24, 24]}
    images, margins = bars()
    native.update(images)
    for name, (l, t, r, b) in margins.items():
        data["images"][name] = {"nine_slice": [l * 2, t * 2, r * 2, b * 2]}
    for name, rows in FADY_PICTOS.items():
        img = icon(rows)
        native[f"fady_{name}"] = img
        native[f"fady_{name}_broken"] = broken(img)
    native["key_frame"] = key_frame()
    data["images"]["key_frame"] = {"nine_slice": [6, 4, 6, 8]}
    native["mouse_left"], native["mouse_right"] = mouse(True), mouse(False)
    for name, rows in ITEMS.items():
        native[f"item_{name}"] = icon(rows)
    for name, rows in FOE_KINDS.items():
        native[f"foe_{name}"] = icon(rows)
    for name, img in native.items():
        save(doubled(img), out / f"{name}.png")
        entry = data["images"].setdefault(name, {})
        entry["size"] = [img.shape[1] * 2, img.shape[0] * 2]
    write_json(data, out / "ui.json")
    preview(native, out)
    print(len(native), "images")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
