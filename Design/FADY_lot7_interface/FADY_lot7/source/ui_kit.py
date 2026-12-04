"""FADY lot 7 — kit d'interface pixel art. Dessin natif, livré ×2."""
import sys, math
for p in ('/home/claude/fady/lot1', '/home/claude/fady/lot2', '/home/claude/fady/lot6'):
    sys.path.insert(0, p)
from PIL import Image, ImageDraw
import numpy as np
from pal28 import P, SHADE, LIGHT, hx
import font35

def C(k, a=255): return hx(k) + (a,)
def sh(k): return SHADE.get(k, k)
def li(k): return LIGHT.get(k, k)
X2 = lambda im: im.resize((im.size[0] * 2, im.size[1] * 2), Image.NEAREST)


class Px:
    def __init__(s, w, h, fill=None): s.im = Image.new('RGBA', (w, h), C(fill) if fill else (0, 0, 0, 0)); s.d = ImageDraw.Draw(s.im); s.w, s.h = w, h
    def r(s, x0, y0, x1, y1, k, a=255): s.d.rectangle((x0, y0, x1, y1), fill=C(k, a))
    def o(s, x0, y0, x1, y1, k): s.d.rectangle((x0, y0, x1, y1), outline=C(k))
    def e(s, x0, y0, x1, y1, k): s.d.ellipse((x0, y0, x1, y1), fill=C(k))
    def p(s, pts, k): s.d.polygon(pts, fill=C(k))
    def l(s, pts, k, w=1): s.d.line(pts, fill=C(k), width=w)
    def px(s, x, y, k, a=255): s.d.point((x, y), fill=C(k, a))
    def clear(s, x, y): s.d.point((x, y), fill=(0, 0, 0, 0))


def round_corners(pz, r=1):
    for x, y in ((0, 0), (pz.w - 1, 0), (0, pz.h - 1), (pz.w - 1, pz.h - 1)): pz.clear(x, y)


def diamond(pz, cx, cy, k='ocre', fill=None):
    pz.p([(cx, cy - 2), (cx + 2, cy), (cx, cy + 2), (cx - 2, cy)], k)
    if fill: pz.px(cx, cy, fill)


# ───────── panneaux (9-slice) ─────────
def panel_indigo(w=24, h=24):
    """Panneau indigo : bord encre, filet ocre, coins sculptés. Marges 9-slice : 8 px natifs (16 livrés)."""
    z = Px(w, h, 'nuit'); z.o(0, 0, w - 1, h - 1, 'encre'); z.o(2, 2, w - 3, h - 3, 'ocre'); z.o(1, 1, w - 2, h - 2, sh('nuit'))
    for cx, cy in ((4, 4), (w - 5, 4), (4, h - 5), (w - 5, h - 5)): diamond(z, cx, cy, 'ocre', 'laterite')
    round_corners(z); return z.im


def panel_parchment(w=24, h=24):
    """Panneau crème : double bord latérite, comme une feuille de carnet. Marges 9-slice : 8."""
    z = Px(w, h, 'creme'); z.o(0, 0, w - 1, h - 1, 'encre'); z.o(1, 1, w - 2, h - 2, 'laterite'); z.o(2, 2, w - 3, h - 3, 'laterite')
    z.o(4, 4, w - 5, h - 5, 'taxi')
    for cx, cy in ((4, 4), (w - 5, 4), (4, h - 5), (w - 5, h - 5)): diamond(z, cx, cy, 'laterite', 'ocre')
    round_corners(z); return z.im


def panel_wood(w=24, h=24):
    """Cadre en bois (portraits, photos). Marges 9-slice : 6."""
    z = Px(w, h, 'bois'); z.o(0, 0, w - 1, h - 1, 'encre'); z.l([(1, 1), (w - 2, 1)], 'paille'); z.l([(1, 1), (1, h - 2)], 'paille')
    z.l([(1, h - 2), (w - 2, h - 2)], sh('bois')); z.l([(w - 2, 1), (w - 2, h - 2)], sh('bois'))
    z.o(4, 4, w - 5, h - 5, 'encre'); z.o(3, 3, w - 4, h - 4, sh('bois'))
    for y in range(2, h - 2, 3): z.px(2, y, sh('bois')); z.px(w - 3, y + 1, 'paille')
    z.r(5, 5, w - 6, h - 6, 'creme', 0); z.d.rectangle((5, 5, w - 6, h - 6), fill=(0, 0, 0, 0))
    return z.im


def carve_strip():
    """Bande de bois sculpté, à répéter en X. 24 × 8 natifs (48 × 16 livrés), reprise de carve.svg."""
    z = Px(24, 8, 'laterite'); z.l([(0, 0), (23, 0)], sh('laterite')); z.l([(0, 7), (23, 7)], sh('laterite'))
    for cx in (6, 18):
        z.p([(cx - 6, 4), (cx, 1), (cx + 6, 4), (cx, 7)], sh('laterite'))
        z.l([(cx - 6, 4), (cx, 1), (cx + 6, 4)], 'ocre'); z.l([(cx - 6, 4), (cx, 7), (cx + 6, 4)], 'ocre')
        z.p([(cx - 2, 4), (cx, 2), (cx + 2, 4), (cx, 6)], 'ocre')
    return z.im


def weave_tile():
    """Vannerie, à répéter en X et Y. 16 × 8 natifs (32 × 16 livrés), reprise de weave.svg."""
    z = Px(16, 8, 'bois')
    for i, (x, top) in enumerate(((0, 'paille'), (4, sh('paille')), (8, 'paille'), (12, sh('paille')))):
        z.r(x, 0, x + 3, 7, top)
        if i % 2 == 0: z.r(x + 1, 1, x + 2, 2, 'taxi'); z.l([(x, 3), (x + 3, 3)], 'bois')
        else: z.r(x + 1, 5, x + 2, 6, 'taxi'); z.l([(x, 4), (x + 3, 4)], 'bois')
    return z.im


# ───────── boutons ─────────
def button(state='normal', w=48, h=16):
    """Marges 9-slice : 6 (12 livrés). Le texte est posé par Godot."""
    base = {'normal': 'laterite', 'hover': 'terre', 'pressed': sh('laterite'), 'disabled': 'cendre', 'focus': 'laterite'}[state]
    z = Px(w, h); dy = 1 if state == 'pressed' else 0
    if state != 'pressed': z.r(1, 2, w - 2, h - 1, 'encre')                                  # ombre portée
    z.r(0, dy, w - 1, h - 3 + dy, 'encre'); z.r(1, 1 + dy, w - 2, h - 4 + dy, base)
    top = {'normal': 'ocre', 'hover': 'jaune', 'pressed': 'laterite', 'disabled': 'gris', 'focus': 'ocre'}[state]
    z.l([(2, 1 + dy), (w - 3, 1 + dy)], top); z.l([(1, h - 4 + dy), (w - 2, h - 4 + dy)], sh(base))
    if state in ('hover', 'focus'):
        diamond(z, 5, (h - 3) // 2 + dy, 'jaune'); diamond(z, w - 6, (h - 3) // 2 + dy, 'jaune')
    if state == 'focus':
        for x in range(0, w, 2): z.px(x, h - 1, 'creme')
    for x, y in ((0, dy), (w - 1, dy), (0, h - 3 + dy), (w - 1, h - 3 + dy)): z.clear(x, y)
    return z.im


# ───────── curseur et case ─────────
def slider_track(): z = Px(12, 6); z.r(0, 0, 11, 5, 'encre'); z.r(1, 1, 10, 4, sh('nuit')); z.l([(1, 4), (10, 4)], 'nuit'); z.clear(0, 0); z.clear(11, 0); z.clear(0, 5); z.clear(11, 5); return z.im
def slider_fill(): z = Px(12, 6); z.r(0, 0, 11, 5, 'encre'); z.r(1, 1, 10, 4, 'ocre'); z.l([(1, 1), (10, 1)], 'jaune'); z.l([(1, 4), (10, 4)], 'terre'); z.clear(0, 0); z.clear(11, 0); z.clear(0, 5); z.clear(11, 5); return z.im
def slider_grabber(state='normal'):
    z = Px(8, 12); k = {'normal': 'creme', 'hover': 'jaune', 'pressed': 'ocre'}[state]
    z.p([(0, 0), (7, 0), (7, 8), (3, 11), (4, 11), (0, 8)], 'encre'); z.p([(1, 1), (6, 1), (6, 8), (4, 10), (3, 10), (1, 8)], k)
    z.l([(2, 3), (5, 3)], sh(k)); z.l([(2, 5), (5, 5)], sh(k)); return z.im


def checkbox(state='off'):
    """« Couper » : coché = son coupé (croix rouge fady)."""
    z = Px(11, 11); z.r(0, 0, 10, 10, 'encre'); z.r(1, 1, 9, 9, 'creme' if state != 'hover' else 'jaune'); z.l([(1, 1), (9, 1)], 'blanc' if state != 'hover' else 'creme')
    z.l([(1, 9), (9, 9)], 'taxi')
    if state in ('on', 'on_hover'):
        if state == 'on_hover': z.r(1, 1, 9, 9, 'jaune')
        z.l([(3, 3), (7, 7)], 'fady', 2); z.l([(7, 3), (3, 7)], 'fady', 2)
    z.clear(0, 0); z.clear(10, 0); z.clear(0, 10); z.clear(10, 10); return z.im


# ───────── icônes 12 × 12 ─────────
def icon(name, col='creme'):
    z = Px(12, 12); k = col; d = z
    if name == 'music': d.l([(4, 2), (4, 9)], k); d.l([(9, 1), (9, 8)], k); d.l([(4, 2), (9, 1)], k, 2); d.e(1, 8, 4, 10, k); d.e(6, 7, 9, 9, k)
    elif name == 'ambiance':   # vent dans les feuilles
        d.l([(1, 4), (7, 4)], k); d.l([(7, 4), (9, 2)], k); d.l([(1, 7), (9, 7)], k); d.l([(9, 7), (10, 9)], k); d.l([(3, 10), (6, 10)], k); d.px(10, 2, k)
    elif name == 'sfx':        # tambour
        d.e(2, 2, 9, 5, k); d.r(2, 4, 9, 9, k); d.e(2, 8, 9, 10, k); d.e(3, 3, 8, 4, sh('ocre') if k == 'creme' else k); d.l([(2, 5), (9, 9)], 'encre'); d.l([(9, 5), (2, 9)], 'encre'); d.l([(10, 0), (7, 3)], k)
    elif name == 'voice':      # bulle de parole
        d.r(1, 2, 10, 7, k); d.p([(3, 7), (6, 7), (3, 10)], k); d.l([(3, 4), (8, 4)], 'encre'); d.l([(3, 6), (6, 6)], 'encre')
    elif name == 'sound_on': d.p([(1, 4), (3, 4), (6, 1), (6, 10), (3, 7), (1, 7)], k); d.l([(8, 3), (9, 5), (8, 8)], k); d.l([(10, 1), (11, 5), (10, 10)], k)
    elif name == 'sound_off': d.p([(1, 4), (3, 4), (6, 1), (6, 10), (3, 7), (1, 7)], k); d.l([(8, 3), (11, 8)], 'fady', 1); d.l([(11, 3), (8, 8)], 'fady', 1)
    elif name == 'play': d.p([(3, 1), (10, 6), (3, 10)], k)
    elif name == 'book': d.r(1, 2, 5, 10, k); d.r(6, 2, 10, 10, k); d.l([(5, 2), (5, 10)], 'encre'); [d.l([(2, y), (4, y)], 'encre') for y in (4, 6)]; [d.l([(7, y), (9, y)], 'encre') for y in (4, 6, 8)]; d.r(8, 0, 9, 3, 'fady')
    elif name == 'question': d.l([(3, 3), (5, 1), (7, 1), (9, 3), (9, 4), (6, 6), (6, 7)], k, 2); d.r(5, 9, 6, 10, k)
    elif name == 'home': d.p([(0, 6), (6, 1), (11, 6)], k); d.r(2, 6, 9, 10, k); d.r(5, 7, 6, 10, 'encre')
    elif name == 'quit': d.r(2, 1, 8, 10, k); d.r(3, 2, 7, 10, 'encre'); d.p([(3, 2), (7, 4), (7, 10), (3, 10)], k if k != 'creme' else 'taxi'); d.px(6, 6, 'encre')
    elif name == 'tree':       # arbre généalogique
        d.r(4, 0, 7, 3, k); d.l([(5, 4), (5, 6)], k); d.l([(1, 6), (10, 6)], k); d.l([(1, 6), (1, 8)], k); d.l([(10, 6), (10, 8)], k); d.r(0, 8, 3, 11, k); d.r(8, 8, 11, 11, k)
    elif name == 'coin': d.e(1, 1, 10, 10, 'encre'); d.e(2, 2, 9, 9, 'ocre'); d.e(3, 3, 8, 8, 'jaune'); d.l([(5, 4), (5, 7)], 'terre'); d.l([(6, 4), (6, 7)], 'terre')
    elif name == 'map': d.p([(0, 2), (4, 1), (7, 2), (11, 1), (11, 9), (7, 10), (4, 9), (0, 10)], k); d.l([(4, 1), (4, 9)], 'taxi'); d.l([(7, 2), (7, 10)], 'taxi'); d.r(5, 4, 6, 6, 'fady')
    elif name == 'ticket': d.r(0, 3, 11, 8, k); d.l([(3, 3), (3, 8)], 'encre'); d.clear(0, 5); d.clear(11, 5); d.l([(5, 5), (9, 5)], 'encre')
    elif name == 'seed': d.e(2, 1, 9, 10, 'encre'); d.e(3, 2, 8, 9, 'fady'); d.r(4, 3, 4, 5, li('fady'))
    elif name == 'seed_empty': d.e(2, 1, 9, 10, 'encre'); d.e(3, 2, 8, 9, sh('nuit')); d.e(4, 3, 7, 8, 'nuit')
    elif name == 'close': d.l([(2, 2), (9, 9)], k, 2); d.l([(9, 2), (2, 9)], k, 2)
    elif name == 'phone': d.r(3, 0, 8, 11, 'encre'); d.r(4, 1, 7, 8, 'ciel'); d.px(5, 10, k)
    return z.im


ICONS = ['music', 'ambiance', 'sfx', 'voice', 'sound_on', 'sound_off', 'play', 'book', 'question', 'home', 'quit', 'tree', 'coin', 'map', 'ticket', 'seed', 'seed_empty', 'close', 'phone']


# ───────── bulles ─────────
def bubble_thought(w=24, h=20):
    """Pensée du héros : indigo, bord crème pointillé. Marges 9-slice : 7."""
    z = Px(w, h); z.r(2, 0, w - 3, h - 1, 'encre'); z.r(0, 2, w - 1, h - 3, 'encre'); z.r(1, 1, w - 2, h - 2, 'encre')
    z.r(2, 1, w - 3, h - 2, 'nuit'); z.r(1, 2, w - 2, h - 3, 'nuit')
    for x in range(4, w - 4, 2): z.px(x, 2, 'jean'); z.px(x + 1, h - 3, 'jean')
    for x in range(3, w - 3, 3): z.px(x, 1, 'jacaranda')
    return z.im


def thought_tail():
    """Trois petits ronds, du bas de la bulle vers la tête du héros."""
    z = Px(14, 14)
    for (x, y, r) in ((9, 1, 3), (4, 7, 2), (1, 11, 1)): z.e(x - r - 1, y - 1, x + r + 1, y + 2 * r + 1, 'encre'); z.e(x - r, y, x + r, y + 2 * r, 'nuit')
    return z.im


def bubble_speech(w=24, h=20):
    """Habitants : crème, bord latérite. Marges 9-slice : 6."""
    z = Px(w, h, 'encre'); z.r(1, 1, w - 2, h - 2, 'laterite'); z.r(2, 2, w - 3, h - 3, 'creme'); z.l([(3, h - 3), (w - 4, h - 3)], 'taxi')
    round_corners(z); z.px(1, 1, 'encre'); z.px(w - 2, 1, 'encre'); z.px(1, h - 2, 'encre'); z.px(w - 2, h - 2, 'encre'); return z.im


def speech_tail(side='left'):
    """Pointe à poser sous la bulle, recouvrant 3 px de son bord bas."""
    z = Px(12, 10); z.p([(0, 0), (11, 0), (2, 9)], 'encre'); z.p([(2, 0), (9, 0), (3, 7)], 'laterite'); z.p([(3, 0), (7, 0), (4, 4)], 'creme')
    return z.im if side == 'left' else z.im.transpose(Image.FLIP_LEFT_RIGHT)


# ───────── Conteur ─────────
def conteur_band(w=24):
    """Bandeau du Conteur, à étirer en X : encre presque opaque, bande sculptée en haut. Haut 46 natifs."""
    z = Px(w, 46); z.r(0, 0, w - 1, 45, 'encre', 235)
    z.im.alpha_composite(Image.new('RGBA', (w, 1), C('ocre')), (0, 8))
    return z.im


def conteur_mark():
    """Signe du Conteur : trois graines (ne se confond ni avec la pensée ni avec la parole)."""
    z = Px(20, 12)
    for x, y, k in ((1, 4, 'fady'), (7, 1, 'ocre'), (13, 4, 'creme')): z.e(x, y, x + 5, y + 7, 'encre'); z.e(x + 1, y + 1, x + 4, y + 6, k); z.px(x + 2, y + 2, li(k) if k != 'creme' else 'blanc')
    return z.im


# ───────── portraits ─────────
def portrait_frame(kind='found'):
    """Cadre 52 × 52 pour un visage 48 × 48 (recadré des portraits 96 du lot 1). Livré 104 × 104."""
    z = Px(52, 52); fr = {'found': 'bois', 'unknown': 'cendre', 'photo': 'bois', 'current': 'ocre'}[kind]
    z.r(0, 0, 51, 51, 'encre'); z.r(1, 1, 50, 50, fr); z.l([(1, 1), (50, 1)], li(fr)); z.l([(1, 50), (50, 50)], sh(fr)); z.r(2, 2, 49, 49, 'encre')
    z.d.rectangle((2 + 0, 2, 49, 49), fill=(0, 0, 0, 0)); z.o(1, 1, 50, 50, fr); z.o(0, 0, 51, 51, 'encre')
    if kind == 'photo':   # coins de photo
        for x, y, pts in ((2, 2, [(2, 2), (8, 2), (2, 8)]), (49, 2, [(49, 2), (43, 2), (49, 8)]), (2, 49, [(2, 49), (8, 49), (2, 43)]), (49, 49, [(49, 49), (43, 49), (49, 43)])): z.p(pts, 'creme')
    if kind == 'current':
        for cx, cy in ((0, 0), (51, 0), (0, 51), (51, 51)): z.e(cx - 3, cy - 3, cx + 3, cy + 3, 'jaune')
    return z.im


def unknown_face():
    """Visage pas encore retrouvé : silhouette et point d'interrogation."""
    z = Px(48, 48, 'nuit'); z.e(15, 8, 32, 28, sh('nuit')); z.p([(6, 47), (12, 32), (35, 32), (41, 47)], sh('nuit'))
    font35.draw(z.d, 20, 14, '?', C('cendre'), 2); return z.im


def face_crop(portrait96):
    """Recadre le visage (48 × 48) d'un portrait 96 × 96 du lot 1, sans redimensionner."""
    return portrait96.crop((24, 10, 72, 58))


def nameplate(w=40):
    z = Px(w, 10, 'encre'); z.r(1, 1, w - 2, 8, 'laterite'); z.l([(2, 1), (w - 3, 1)], 'ocre'); z.clear(0, 0); z.clear(w - 1, 0); z.clear(0, 9); z.clear(w - 1, 9); return z.im


# ───────── argent (ariary, stylisé : aucun vrai billet) ─────────
COINS = [(1, 'gris'), (2, 'gris'), (5, 'ocre'), (10, 'ocre'), (20, 'jaune'), (50, 'jaune')]
NOTES = [(100, 'cendre'), (200, 'eau'), (500, 'riz'), (1000, 'ocre'), (2000, 'jacaranda'), (5000, 'terre'), (10000, 'eucalyptus'), (20000, 'magenta')]


def coin(v, k):
    z = Px(14, 14); z.e(0, 1, 13, 13, 'encre'); z.e(0, 0, 13, 12, 'encre'); z.e(1, 1, 12, 11, k); z.e(3, 3, 10, 9, li(k) if li(k) != k else 'blanc')
    for a in range(0, 360, 45): z.px(int(6.5 + 5 * math.cos(math.radians(a))), int(6 + 5 * math.sin(math.radians(a))), sh(k))
    t = str(v); font35.draw(z.d, 7 - font35.width(t) // 2, 4, t, C('encre')); return z.im


def note(v, k):
    """Billet stylisé 48 × 24 : motif de vannerie, valeur, ARIARY. Ne reproduit aucun billet réel."""
    z = Px(48, 24, 'encre'); z.r(1, 1, 46, 22, k); z.r(3, 3, 44, 20, li(k) if li(k) != k else 'creme')
    for x in range(4, 44, 4):
        for y in range(4, 20, 4):
            if (x // 4 + y // 4) % 2: z.r(x, y, x + 1, y + 1, k)
    z.r(5, 5, 22, 18, li(k) if li(k) != k else 'creme'); z.o(5, 5, 22, 18, k)
    t = str(v if v < 1000 else f'{v // 1000}K' if v % 1000 == 0 and v >= 10000 else v)
    font35.draw(z.d, 14 - font35.width(t) // 2, 7, t, C('encre')); font35.draw(z.d, 7, 13, 'ARY', C(sh(k)))
    for i in range(3): z.e(28 + i * 5, 9, 31 + i * 5, 14, 'encre'); z.e(29 + i * 5, 10, 30 + i * 5, 13, ['fady', 'ocre', 'creme'][i])
    return z.im


def wallet():
    """Porte-monnaie en vannerie (soubique plate) : 40 × 30."""
    z = Px(40, 30); z.r(0, 6, 39, 29, 'encre'); w = weave_tile()
    for x in range(1, 39, 16): z.im.alpha_composite(w.crop((0, 0, min(16, 39 - x), 8)), (x, 7)); z.im.alpha_composite(w.crop((0, 0, min(16, 39 - x), 8)), (x, 15))
    z.r(1, 23, 38, 28, 'bois'); z.p([(0, 6), (20, 0), (39, 6)], 'encre'); z.p([(2, 6), (20, 1), (37, 6)], 'paille'); z.l([(2, 6), (37, 6)], 'bois')
    z.r(18, 4, 21, 9, 'laterite'); z.px(19, 6, 'ocre'); return z.im


# ───────── billet de taxi-brousse, carte de région ─────────
def ticket_blank(w=170, h=80):
    z = Px(w, h, 'creme'); z.o(0, 0, w - 1, h - 1, 'encre')
    for y in range(0, h, 6): z.e(-3, y, 2, y + 4, 'encre'); z.d.ellipse((-2, y + 1, 1, y + 3), fill=(0, 0, 0, 0))
    z.r(1, 1, w - 2, 13, 'laterite'); z.l([(1, 13), (w - 2, 13)], 'encre')
    for x in range(40, w - 1, 0x7fff): pass
    for y in range(2, h - 2, 3): z.px(46, y, 'laterite')                       # pointillés du talon
    for yy in (26, 40, 54, 68): z.l([(52, yy), (w - 8, yy)], 'taxi')
    for x in range(52, w - 8, 6): z.px(x, h - 4, 'taxi')
    z.r(8, 20, 36, 48, 'taxi'); z.o(8, 20, 36, 48, 'laterite')                 # tampon
    for i in range(3): z.e(12 + i * 8, 28, 17 + i * 8, 36, 'laterite')
    for x in range(1, w - 1, 2): z.px(x, h - 2, 'taxi')
    return z.im


def region_card(w=200, h=96):
    z = Px(w, h); z.im.alpha_composite(nine(panel_parchment(), w, h, 8)); cs = carve_strip()
    for x in range(3, w - 3, 24): z.im.alpha_composite(cs.crop((0, 0, min(24, w - 3 - x), 8)), (x, 3))
    z.l([(14, 62), (w - 15, 62)], 'taxi'); return z.im


def nine(img, w, h, m):
    """Étire une image 9-slice (marges m) aux dimensions w × h, en natif."""
    iw, ih = img.size; out = Image.new('RGBA', (w, h))
    xs = [(0, m, 0, m), (m, iw - m, m, w - m), (iw - m, iw, w - m, w)]; ys = [(0, m, 0, m), (m, ih - m, m, h - m), (ih - m, ih, h - m, h)]
    for sx0, sx1, dx0, dx1 in xs:
        for sy0, sy1, dy0, dy1 in ys:
            if dx1 > dx0 and dy1 > dy0: out.paste(img.crop((sx0, sy0, sx1, sy1)).resize((dx1 - dx0, dy1 - dy0), Image.NEAREST), (dx0, dy0))
    return out


def letterbox(w=576, h=324, bar=28):
    z = Px(w, h); z.r(0, 0, w - 1, bar - 1, 'encre'); z.r(0, h - bar, w - 1, h - 1, 'encre'); return z.im


def logo():
    """Titre FADY en lettres de bois sculpté, avec deux graines rouges. 120 × 44 natifs."""
    z = Px(136, 44)
    L = {'F': ['11111', '10000', '11110', '10000', '10000'], 'A': ['01110', '10001', '11111', '10001', '10001'],
         'D': ['11110', '10001', '10001', '10001', '11110'], 'Y': ['10001', '01010', '00100', '00100', '00100']}
    s = 6; x0 = 4
    for i, ch in enumerate('FADY'):
        for r, row in enumerate(L[ch]):
            for c_, v in enumerate(row):
                if v == '1':
                    x = x0 + i * 33 + c_ * s; y = 6 + r * s
                    z.r(x, y + 2, x + s, y + s + 2, 'encre'); z.r(x, y, x + s - 1, y + s - 1, 'ocre'); z.l([(x, y), (x + s - 1, y)], 'jaune'); z.l([(x, y + s - 1), (x + s - 1, y + s - 1)], 'terre')
    for cx in (62, 74):
        z.e(cx - 4, 37, cx + 4, 43, 'encre'); z.e(cx - 3, 38, cx + 3, 42, 'fady'); z.px(cx - 1, 39, li('fady'))
    return z.im
