"""FADY lot 7 — maquettes d'écrans 1152 × 648 : kit pixel ×2, texte en Alegreya."""
import os
from PIL import ImageFont, ImageEnhance
from ui_kit import *

FD = '/home/claude/fady/lot7/fonts'
def F(name, size): return ImageFont.truetype(f'{FD}/{name}.ttf', size)
SANS, SANS_M, SANS_B, SANS_I = 'AlegreyaSans-Regular', 'AlegreyaSans-Medium', 'AlegreyaSans-Bold', 'AlegreyaSans-Italic'
SC_B, SC_M = 'AlegreyaSC-Bold', 'AlegreyaSC-Medium'
L5 = '/home/claude/fady/lot5/out/FADY_lot5'; L1 = '/home/claude/fady/lot1/out'; L6 = '/home/claude/fady/lot6/out'
OUT = '/home/claude/fady/lot7/out/screens'; os.makedirs(OUT, exist_ok=True)
W, H = 576, 324


def T(img, xy, text, font, size, col='creme', anchor='la', shadow=True, spacing=6):
    d = ImageDraw.Draw(img); f = F(font, size)
    if shadow: d.multiline_text((xy[0] + 2, xy[1] + 2), text, font=f, fill=C('encre'), anchor=anchor, spacing=spacing)
    d.multiline_text(xy, text, font=f, fill=C(col), anchor=anchor, spacing=spacing)


def native_bg(path, dim=0.0):
    im = Image.open(path).convert('RGBA')
    if im.size[0] == 1152: im = im.resize((576, 324), Image.NEAREST)
    if dim:
        ov = Image.new('RGBA', im.size, C('encre', int(255 * dim))); im = im.copy(); im.alpha_composite(ov)
    return im


def put_nine(base, img, x, y, w, h, m): base.alpha_composite(nine(img, w, h, m), (x, y))


def btn(base, x, y, w, state, label=None, icon_name=None):
    base.alpha_composite(nine(button(state), w, 16, 6), (x, y))
    return (x, y, w, state, label, icon_name)


def draw_btn_text(final, b, size=22, col=None):
    x, y, w, state, label, ic = b; dy = 1 if state == 'pressed' else 0
    col = col or ('gris' if state == 'disabled' else 'creme')
    tx = (x + w / 2) * 2
    if ic:
        final.alpha_composite(X2(icon(ic, col)), (int(x * 2 + 24), int((y + 1 + dy) * 2 + 2)))
        tx = (x + w / 2) * 2 + 10
    T(final, (tx, (y + 6.5 + dy) * 2), label, SANS_B, size, col, 'mm')


def carve_row(base, x, y, w):
    cs = carve_strip()
    for xx in range(x, x + w, 24): base.alpha_composite(cs.crop((0, 0, min(24, x + w - xx), 8)), (xx, y))


# ═════ 1. Écran titre ═════
def title():
    b = native_bg(f'{L5}/landscapes/highlands/highlands_preview_day.png')
    b = Image.blend(b, Image.new('RGBA', b.size, C('nuit')), .35)
    b.alpha_composite(Image.new('RGBA', (W, 110), C('encre', 120)), (0, 0))
    lg = logo(); b.alpha_composite(lg, ((W - lg.size[0]) // 2, 34))
    carve_row(b, 188, 86, 200)
    b1 = btn(b, 228, 196, 120, 'normal', 'Continuer', 'play'); b2 = btn(b, 228, 222, 120, 'hover', 'Nouvelle partie', 'seed')
    f = X2(b)
    T(f, (576, 200), 'Le retour au pays, pour un deuil', SANS_I, 24, 'creme', 'mm')
    draw_btn_text(f, b1); draw_btn_text(f, b2)
    T(f, (1136, 632), 'prototype · lot 7', SANS, 16, 'taxi', 'rs')
    return f


def title_no_save():
    b = native_bg(f'{L5}/landscapes/highlands/highlands_preview_day.png'); b = Image.blend(b, Image.new('RGBA', b.size, C('nuit')), .35)
    b.alpha_composite(Image.new('RGBA', (W, 110), C('encre', 120)), (0, 0)); lg = logo(); b.alpha_composite(lg, ((W - lg.size[0]) // 2, 34)); carve_row(b, 188, 86, 200)
    b1 = btn(b, 228, 196, 120, 'disabled', 'Continuer', 'play'); b2 = btn(b, 228, 222, 120, 'focus', 'Nouvelle partie', 'seed')
    f = X2(b); T(f, (576, 200), 'Le retour au pays, pour un deuil', SANS_I, 24, 'creme', 'mm'); draw_btn_text(f, b1); draw_btn_text(f, b2); return f


# ═════ 2. Pause + Sons ═════
def pause():
    b = native_bg(f'{L5}/locations/village/village_preview_day.png', .55)
    put_nine(b, panel_indigo(), 40, 40, 170, 244, 8); carve_row(b, 48, 48, 154)
    items = [('Reprendre', 'play', 'hover'), ('Sons', 'sound_on', 'pressed'), ('Comment jouer', 'question', 'normal'), ('Carnet', 'book', 'normal'),
             ("Retour à l'écran titre", 'home', 'normal'), ('Quitter', 'quit', 'normal')]
    bs = [btn(b, 54, 82 + i * 30, 142, st, lb, ic) for i, (lb, ic, st) in enumerate(items)]
    put_nine(b, panel_indigo(), 226, 40, 310, 244, 8); carve_row(b, 234, 48, 294)
    rows = [('Musique', 'music', .7, False), ('Ambiance', 'ambiance', .85, False), ('Bruitages', 'sfx', .6, False), ('Voix', 'voice', .4, True)]
    for i, (lb, ic, v, muted) in enumerate(rows):
        y = 96 + i * 40
        b.alpha_composite(icon(ic, 'gris' if muted else 'creme'), (244, y - 2))
        tx, tw = 330, 120
        b.alpha_composite(nine(slider_track(), tw, 6, 3), (tx, y + 1))
        if not muted or True: b.alpha_composite(nine(slider_fill(), max(6, int(tw * v)), 6, 3), (tx, y + 1))
        b.alpha_composite(slider_grabber('hover' if i == 0 else 'normal'), (tx + int(tw * v) - 4, y - 2))
        b.alpha_composite(checkbox('on' if muted else 'off'), (492, y - 1))
    f = X2(b)
    T(f, (250, 132), 'Pause', SC_B, 30, 'creme', 'mm')
    for bb in bs: draw_btn_text(f, bb, 20)
    T(f, (762, 132), 'Sons', SC_B, 30, 'creme', 'mm')
    for i, (lb, ic, v, muted) in enumerate(rows):
        y = (96 + i * 40) * 2
        T(f, (526, y + 10), lb, SANS_M, 22, 'gris' if muted else 'creme', 'lm')
        T(f, (916, y + 10), f'{int(v * 100)} %', SANS, 18, 'gris' if muted else 'taxi', 'lm')
        T(f, (1012, y - 10), 'couper', SANS, 15, 'taxi', 'mm', False)
    T(f, (1032, 520), 'Voix coupées', SANS_I, 16, 'fady', 'rm', False)
    return f


# ═════ 3. Le Conteur ═════
def conteur():
    b = native_bg(f'{L5}/locations/road/road_preview_day.png'); b.alpha_composite(letterbox(W, H, 26))
    band = nine(conteur_band(), W, 64, 2) if False else None
    z = Image.new('RGBA', (W, 66), C('encre', 252)); b.alpha_composite(z, (0, H - 66)); carve_row(b, 0, H - 66, W)
    b.alpha_composite(conteur_mark(), (24, H - 44))
    f = X2(b)
    T(f, (110, 540), 'Le Conteur', SC_M, 18, 'ocre', 'lm', False)
    T(f, (110, 586), 'Le taxi-brousse repartit sans attendre. Il restait un kilomètre à faire à pied,\net tout le village savait déjà qui arrivait.', SANS_M, 25, 'creme', 'lm', False)
    T(f, (1120, 632), '▸', SANS_B, 22, 'ocre', 'rs', False)
    return f


# ═════ 4. Bulles ═════
def bubbles():
    S = [Image.open(f'{L5}/locations/village/village_{n}.png').convert('RGBA').resize((W, H), Image.NEAREST) for n in ('bg', 'mid', 'fg')]
    b = S[0].copy(); b.alpha_composite(S[1])
    for nm, x, y in (('hero_f_abroad/hero_f_abroad_right', 268, 236), ('great_uncle/great_uncle_left', 318, 232), ('niece_kanto/niece_kanto_left', 340, 244), ('aunt_voahangy/aunt_voahangy_down', 300, 206)):
        sp = Image.open(f'{L1}/characters/{nm}.png').convert('RGBA'); b.alpha_composite(sp, (x - 16, y - 29))
    b.alpha_composite(S[2])
    # pensée de l'héroïne
    put_nine(b, bubble_thought(), 120, 150, 150, 40, 7); b.alpha_composite(thought_tail(), (250, 188))
    # parole du grand-oncle
    put_nine(b, bubble_speech(), 318, 152, 150, 34, 6); b.alpha_composite(speech_tail('left'), (322, 184))
    f = X2(b)
    T(f, (390, 340), 'Je ne reconnais rien…\net pourtant tout m’est familier.', SANS_I, 20, 'creme', 'mm', False, 2)
    T(f, (786, 338), 'C’est la petite-fille de Ranaivo !', SANS_M, 20, 'encre', 'mm', False)
    T(f, (786, 362), 'Le grand-oncle', SANS_B, 14, 'laterite', 'mm', False)
    return f


# ═════ 5. Dialogue ═════
def dialogue():
    b = native_bg(f'{L5}/locations/village/village_preview_day.png', .35)
    put_nine(b, panel_parchment(), 12, 204, 552, 112, 8)
    fr = portrait_frame('found'); b.alpha_composite(nine(panel_wood(), 104, 104, 6), (22, 160))
    por = Image.open(f'{L1}/portraits/grandma_soa/grandma_soa_portrait_joy.png').convert('RGBA')
    f = X2(b)
    f.alpha_composite(X2(por.crop((0, 0, 92, 92))), (52, 328))
    np_ = X2(nameplate(64)); f.alpha_composite(np_, (36, 528))
    T(f, (100, 538), 'Bebe Soa', SANS_B, 16, 'creme', 'mm', False)
    T(f, (268, 450), '« Tonga soa, zafiko. »', SANS_B, 26, 'encre', 'lm', False)
    T(f, (268, 498), 'Elle prend ton visage dans ses mains et ne dit plus rien pendant un long moment.\nPuis : « Tu as les mains de ton grand-père. »', SANS, 22, 'encre', 'lm', False)
    for i, (t, sel) in enumerate((('La serrer dans tes bras', True), ('Baisser les yeux', False))):
        y = 570 + i * 30
        T(f, (290, y), ('▸ ' if sel else '   ') + t, SANS_B if sel else SANS_M, 20, 'laterite' if sel else 'bois', 'lm', False)
    return f


# ═════ 6. Famille ═════
TREE = [  # clé portrait, nom, génération, x natif, état
    ('great_uncle', 'Le grand-oncle', 0, 150, 'unknown'), ('grandpa_ranaivo_photo', 'Dadabe Ranaivo', 0, 260, 'photo'), ('grandma_soa', 'Bebe Soa', 0, 340, 'found'),
    ('uncle_haja', 'Dadatoa Haja', 1, 120, 'found'), ('father_old_photo', 'Ton père', 1, 210, 'photo'), ('mother', 'Ta mère', 1, 280, 'found'),
    ('aunt_voahangy', 'Nenitoa Voahangy', 1, 380, 'found'), ('aunt_lalao', 'Nenitoa Lalao', 1, 470, 'found'),
    ('brother_mamy', 'Mamy', 2, 150, 'found'), ('sister_nirina', 'Nirina', 2, 220, 'found'), ('hero_f', 'Toi', 2, 290, 'current'),
    ('cousin_fara', 'Fara', 2, 380, 'unknown'), ('cousin_toky', 'Toky', 2, 470, 'found'),
    ('niece_kanto', 'Kanto', 3, 150, 'unknown'), ('nephew_tsiry', 'Tsiry', 3, 220, 'unknown'), ('baby_ony', 'Ony', 3, 290, 'unknown'),
]
GY = [52, 120, 188, 256]


def famille():
    b = native_bg(f'{L5}/locations/village/village_preview_day.png', .6)
    put_nine(b, panel_parchment(), 8, 8, 560, 308, 8); carve_row(b, 12, 12, 552)
    d = ImageDraw.Draw(b); pos = {k: (x, GY[g]) for k, _, g, x, _ in TREE}
    def L_(a, c_, dashed=False):
        for (x0, y0), (x1, y1) in zip([a] + [], [c_]):
            pass
    def line(pts, dashed=False):
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            n = max(abs(x1 - x0), abs(y1 - y0))
            for i in range(n + 1):
                if dashed and (i // 2) % 2: continue
                x = x0 + (x1 - x0) * i // max(1, n); y = y0 + (y1 - y0) * i // max(1, n); d.rectangle((x, y, x + 1, y + 1), fill=C('laterite'))
    def cx(k): return pos[k][0]
    # couple Dadabe — Bebe Soa, frères
    line([(cx('grandpa_ranaivo_photo') + 14, 52), (cx('grandma_soa') - 14, 52)]); line([(cx('great_uncle'), 30), (cx('great_uncle'), 22), (cx('grandpa_ranaivo_photo'), 22), (cx('grandpa_ranaivo_photo'), 30)])
    m1 = (cx('grandpa_ranaivo_photo') + cx('grandma_soa')) // 2
    line([(m1, 52), (m1, 92)]); line([(120, 92), (470, 92)]); [line([(x, 92), (x, 98)]) for x in (120, 210, 380, 470)]
    line([(224, 120), (266, 120)]); m2 = 245; line([(m2, 120), (m2, 158)]); line([(150, 158), (290, 158)]); [line([(x, 158), (x, 166)]) for x in (150, 220, 290)]
    line([(380, 154), (380, 166)], True); line([(470, 154), (470, 166)], True)
    line([(220, 222), (220, 230)]); line([(150, 230), (290, 230)]); [line([(x, 230), (x, 234)]) for x in (150, 220, 290)]
    faces = {}
    for k, nm, g, x, st in TREE:
        y = GY[g]; fr = portrait_frame(st); size = 44
        fz = nine(fr, size + 4, size + 4, 6); x0, y0 = x - (size + 4) // 2, y - (size + 4) // 2
        if st == 'unknown': b.alpha_composite(unknown_face().crop((2, 2, 46, 46)), (x0 + 2, y0 + 2))
        b.alpha_composite(fz, (x0, y0)); faces[k] = (x0 + 2, y0 + 2, st)
    f = X2(b)
    for k, nm, g, x, st in TREE:
        x0, y0, s_ = faces[k]
        if st != 'unknown':
            p = Image.open(f'{L1}/portraits/{k}/{k}_portrait_neutral.png').convert('RGBA').crop((4, 0, 92, 88))
            f.alpha_composite(p, (x0 * 2, y0 * 2))
            if k == 'father_old_photo':   # visage arraché (indice du secret de famille)
                dd = ImageDraw.Draw(f); dd.polygon([(x0 * 2 + 22, y0 * 2 + 10), (x0 * 2 + 70, y0 * 2 + 4), (x0 * 2 + 64, y0 * 2 + 50), (x0 * 2 + 30, y0 * 2 + 56)], fill=C('creme'))
                dd.line([(x0 * 2 + 22, y0 * 2 + 10), (x0 * 2 + 30, y0 * 2 + 56)], fill=C('taxi'), width=2)
        b2 = f; nmc = 'bois' if st == 'unknown' else 'encre'
        T(b2, (x * 2, (GY[g] + 26) * 2 + 10), nm if st != 'unknown' else '?', SANS_B, 15, nmc, 'mm', False)
    T(f, (60, 66), 'La famille', SC_B, 30, 'encre', 'lm', False)
    T(f, (1100, 70), '11 / 16 retrouvés', SANS_M, 18, 'laterite', 'rm', False)
    T(f, (60, 610), 'Pointillés : lien supposé, à confirmer.', SANS_I, 15, 'bois', 'lm', False)
    return f


# ═════ 7. Argent, billet, carte de région ═════
def objets():
    b = native_bg(f'{L6}/preview/full_provinces.png', .5)
    # carte « arrivée dans une région »
    rc = region_card(220, 104); b.alpha_composite(rc, (178, 20))
    for i in range(5): b.alpha_composite(icon('seed' if i < 2 else 'seed_empty'), (236 + i * 18, 98))
    # billet
    tk = ticket_blank(210, 80); b.alpha_composite(tk, (16, 168))
    # porte-monnaie
    put_nine(b, panel_indigo(), 330, 150, 222, 160, 8); carve_row(b, 338, 158, 206)
    b.alpha_composite(wallet(), (346, 190))
    for i, (v, k) in enumerate(NOTES[3:7]): b.alpha_composite(note(v, k), (394 + i * 38, 188 + (i % 2) * 6))
    for i, (v, k) in enumerate(COINS): b.alpha_composite(coin(v, k), (348 + i * 18, 232))
    f = X2(b)
    T(f, (576, 92), 'Atsinanana', SC_B, 34, 'encre', 'mm', False)
    T(f, (576, 128), 'Province de Toamasina', SANS_M, 20, 'laterite', 'mm', False)
    T(f, (576, 168), 'Fady connus', SANS_B, 16, 'bois', 'mm', False)
    T(f, (720, 206), '2 / 5', SANS_B, 20, 'laterite', 'lm', False)
    # billet
    T(f, (44, 350), 'Koperativa Lalana Mena', SC_B, 18, 'creme', 'lm', False)
    for i, (k_, v) in enumerate((('Départ', 'Antananarivo · 5 h 30'), ('Arrivée', 'Brickaville'), ('Place', '7 · au fond, côté fenêtre'), ('Toit', '1 valise, 1 carton'))):
        y = 392 + i * 28
        T(f, (122, y), k_, SANS, 15, 'bois', 'lm', False); T(f, (196, y), v, SANS_B, 18, 'encre', 'lm', False)
    T(f, (78, 470), '25 000 Ar', SANS_B, 14, 'laterite', 'mm', False)
    T(f, (882, 358), 'Porte-monnaie', SC_B, 20, 'creme', 'mm', False)
    T(f, (700, 538), '37 500 Ar', SANS_B, 30, 'jaune', 'lm', False)
    T(f, (700, 580), 'De quoi payer le retour et deux repas au hotely', SANS_I, 15, 'taxi', 'lm', False)
    return f


SCREENS = {'title': title, 'title_no_save': title_no_save, 'pause': pause, 'conteur': conteur, 'bubbles': bubbles, 'dialogue': dialogue, 'family': famille, 'items': objets}
if __name__ == '__main__':
    for k, fn in SCREENS.items(): fn().convert('RGB').save(f'{OUT}/screen_{k}.png'); print(k)
