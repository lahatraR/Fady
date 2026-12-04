"""Exporte le kit d'interface du lot 7 (PNG ×2 + SVG natif) et les maquettes."""
import os, json, shutil
from screens import *
OUT = '/home/claude/fady/lot7/out/FADY_lot7'

def svg(im, path):
    a = np.array(im); h, w = a.shape[:2]; rects = []
    for y in range(h):
        x = 0
        while x < w:
            p = tuple(int(v) for v in a[y, x])
            if p[3] == 0: x += 1; continue
            x0 = x
            while x < w and tuple(int(v) for v in a[y, x]) == p: x += 1
            op = '' if p[3] == 255 else f' fill-opacity="{p[3] / 255:.2f}"'
            rects.append(f'<rect x="{x0}" y="{y}" width="{x - x0}" height="1" fill="#{p[0]:02X}{p[1]:02X}{p[2]:02X}"{op}/>')
    open(path, 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w * 2}" height="{h * 2}" viewBox="0 0 {w} {h}" shape-rendering="crispEdges">{"".join(rects)}</svg>')

KIT = {}   # dossier/nom -> (image native, marge 9-slice native ou None, note)
def add(folder, name, im, m=None, note=''): KIT[f'{folder}/{name}'] = (im, m, note)
add('panels', 'panel_indigo', panel_indigo(), 8, 'Menus, pause, porte-monnaie')
add('panels', 'panel_parchment', panel_parchment(), 8, 'Dialogues, famille, carte de région')
add('panels', 'panel_wood', panel_wood(), 6, 'Cadre de portrait ou de photo (centre transparent)')
add('patterns', 'carve_strip', carve_strip(), None, 'Bois sculpté, à répéter en X')
add('patterns', 'weave_tile', weave_tile(), None, 'Vannerie, à répéter en X et Y')
for st in ('normal', 'hover', 'pressed', 'disabled', 'focus'): add('buttons', f'button_{st}', button(st), 6, 'Bouton')
add('sliders', 'slider_track', slider_track(), 3, 'Rail du curseur (étirer en X)'); add('sliders', 'slider_fill', slider_fill(), 3, 'Partie remplie (étirer en X)')
for st in ('normal', 'hover', 'pressed'): add('sliders', f'slider_grabber_{st}', slider_grabber(st), None, 'Poignée')
for st in ('off', 'hover', 'on', 'on_hover'): add('checkboxes', f'checkbox_mute_{st}', checkbox(st), None, 'Case « couper » (cochée = son coupé)')
for n in ICONS: add('icons', f'icon_{n}', icon(n), None, 'Icône 12 × 12')
for n in ICONS[:11] + ['tree', 'map', 'ticket', 'phone']: add('icons', f'icon_{n}_disabled', icon(n, 'gris'), None, 'Icône, état désactivé')
add('bubbles', 'bubble_thought', bubble_thought(), 7, 'Pensée du héros (texte crème, italique)'); add('bubbles', 'bubble_thought_tail', thought_tail(), None, 'Queue de la pensée')
add('bubbles', 'bubble_speech', bubble_speech(), 6, 'Parole des habitants (texte encre)')
add('bubbles', 'bubble_speech_tail_left', speech_tail('left'), None, 'Pointe'); add('bubbles', 'bubble_speech_tail_right', speech_tail('right'), None, 'Pointe')
add('narrator', 'narrator_band', conteur_band(), None, 'Bandeau du Conteur (étirer en X ; bande sculptée par-dessus)'); add('narrator', 'narrator_mark', conteur_mark(), None, 'Signe du Conteur')
add('narrator', 'letterbox_bar', Image.new('RGBA', (8, 26), C('encre')), None, 'Bande de cinéma (étirer en X), en haut et en bas')
for st in ('found', 'unknown', 'photo', 'current'): add('family', f'portrait_frame_{st}', portrait_frame(st), 6, 'Cadre de visage (centre transparent)')
add('family', 'face_unknown', unknown_face(), None, 'Visage pas encore retrouvé'); add('family', 'nameplate', nameplate(40), 4, 'Plaque de nom')
for v, k in COINS: add('money', f'coin_{v}', coin(v, k), None, f'Pièce de {v} Ar (stylisée)')
for v, k in NOTES: add('money', f'note_{v}', note(v, k), None, f'Billet de {v} Ar (stylisé, aucun billet réel)')
add('money', 'wallet', wallet(), None, 'Porte-monnaie en vannerie')
add('cards', 'ticket_taxi_brousse', ticket_blank(210, 80), None, 'Billet vierge, le texte est posé par Godot')
add('cards', 'region_card', region_card(220, 104), None, 'Carte « arrivée dans une région » (vierge)')
add('title', 'logo_fady', logo(), None, 'Titre')
meta = {}
for key, (im, m, note) in KIT.items():
    fo, nm = key.split('/'); os.makedirs(f'{OUT}/{fo}', exist_ok=True)
    X2(im).save(f'{OUT}/{fo}/{nm}.png'); svg(im, f'{OUT}/{fo}/{nm}.svg')
    meta[key] = dict(size=[im.size[0] * 2, im.size[1] * 2], nine_slice_margin=(m * 2 if m else None), note=note)
json.dump(meta, open(f'{OUT}/ui_kit.json', 'w'), ensure_ascii=False, indent=1)
os.makedirs(f'{OUT}/mockups', exist_ok=True)
for k, fn in SCREENS.items(): fn().convert('RGB').save(f'{OUT}/mockups/screen_{k}.png')
os.makedirs(f'{OUT}/fonts', exist_ok=True)
for f in os.listdir(FD): shutil.copy(f'{FD}/{f}', f'{OUT}/fonts/{f}')
print(len(KIT))
