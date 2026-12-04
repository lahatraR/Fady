import os, json, shutil
from PIL import Image
import sprite, render, portrait as pt, characters as ch, passersby
from sprite import build, flatten, piece, LAYERS

OUT = '/home/claude/fady/lot1/out'
SHEETS = '/home/claude/fady/lot1/sheets'
shutil.rmtree(OUT, ignore_errors=True); shutil.rmtree(SHEETS, ignore_errors=True)
os.makedirs(OUT); os.makedirs(SHEETS)
DIRS = ['down', 'left', 'right', 'up']


def save_grid(g, path_noext, name):
    render.grid_to_img(g).save(path_noext + '.png')
    open(path_noext + '.svg', 'w').write(render.grid_to_svg(g, name))


# ───────── 1. personnages principaux ─────────
for k, spec in ch.MAIN.items():
    d = f'{OUT}/characters/{k}'; os.makedirs(d, exist_ok=True)
    for dr in DIRS:
        save_grid(flatten(build(spec, dr)), f'{d}/{k}_{dr}', f'{k}_{dr}')

# ───────── 2. portraits ─────────
for k, spec in ch.PORTRAITS.items():
    d = f'{OUT}/portraits/{k}'; os.makedirs(d, exist_ok=True)
    for e in pt.EXPRESSIONS:
        pt.portrait(spec, e).save(f'{d}/{k}_portrait_{e}.png')
for k, spec in ch.PORTRAITS_SINGLE.items():
    d = f'{OUT}/portraits/{k}'; os.makedirs(d, exist_ok=True)
    pt.portrait(spec, 'neutral').save(f'{d}/{k}_portrait_neutral.png')
    if k == 'baby_ony':
        for e in pt.EXPRESSIONS: pt.portrait(spec, e).save(f'{d}/{k}_portrait_{e}.png')

# ───────── 3. pièces modulaires ─────────
GEOS = [('adult', 'slim'), ('adult', 'regular'), ('adult', 'broad'), ('teen', 'slim'), ('child', 'regular'), ('kid', 'regular'), ('elder', 'slim')]
def geo_name(a, b): return f'{a}_{b}' if a == 'adult' else a
SKINS = ['peau1', 'peau2', 'peau3', 'peau4']
SKIN_EN = {'peau1': 'skin1', 'peau2': 'skin2', 'peau3': 'skin3', 'peau4': 'skin4'}
count = 0
for age, bd in GEOS:
    gn = geo_name(age, bd)
    for dr in DIRS:
        for s in SKINS:
            r = build(dict(age=age, build=bd, skin=s), dr)
            p = f'{OUT}/modular/{gn}/body'; os.makedirs(p, exist_ok=True)
            g = flatten(r, with_shadow=True, only=['body'])
            save_grid(g, f'{p}/body_{gn}_{SKIN_EN[s]}_{dr}', f'body_{gn}_{SKIN_EN[s]}_{dr}'); count += 1
        for st in sprite.HAIR_STYLES:
            r = build(dict(age=age, build=bd, skin='peau3', hair=st, scarf_col='gris'), dr)
            p = f'{OUT}/modular/{gn}/hair'; os.makedirs(p, exist_ok=True)
            save_grid(piece(r, 'hair'), f'{p}/hair_{st}_{gn}_{dr}', f'hair_{st}_{gn}_{dr}'); count += 1
        for t in sprite.TOPS:
            r = build(dict(age=age, build=bd, top=(t, 'gris', 'blanc')), dr)
            p = f'{OUT}/modular/{gn}/top'; os.makedirs(p, exist_ok=True)
            save_grid(piece(r, 'top'), f'{p}/top_{t}_{gn}_{dr}', f'top_{t}_{gn}_{dr}'); count += 1
        for b in sprite.BOTTOMS:
            r = build(dict(age=age, build=bd, bottom=(b, 'gris', 'cendre')), dr)
            p = f'{OUT}/modular/{gn}/bottom'; os.makedirs(p, exist_ok=True)
            save_grid(piece(r, 'bottom'), f'{p}/bottom_{b}_{gn}_{dr}', f'bottom_{b}_{gn}_{dr}'); count += 1
        for sk in sprite.SHOES[1:]:
            r = build(dict(age=age, build=bd, shoes=(sk, 'blanc')), dr)
            p = f'{OUT}/modular/{gn}/shoes'; os.makedirs(p, exist_ok=True)
            save_grid(piece(r, 'shoes'), f'{p}/shoes_{sk}_{gn}_{dr}', f'shoes_{sk}_{gn}_{dr}'); count += 1
        for a in sprite.ACCESSORIES:
            r = build(dict(age=age, build=bd, acc=[(a, 'gris', 'ocre')]), dr)
            p = f'{OUT}/modular/{gn}/accessory'; os.makedirs(p, exist_ok=True)
            bg = piece(r, 'back')
            if any(any(row) for row in bg):
                save_grid(bg, f'{p}/acc_{a}_{gn}_{dr}_back', f'acc_{a}_{gn}_{dr}_back'); count += 1
            g = [[None] * 32 for _ in range(32)]
            for lay in LAYERS:
                if lay in ('body', 'back'): continue
                pg = piece(r, lay)
                for y in range(32):
                    for x in range(32):
                        if pg[y][x]: g[y][x] = pg[y][x]
            if any(any(row) for row in g):
                save_grid(g, f'{p}/acc_{a}_{gn}_{dr}', f'acc_{a}_{gn}_{dr}'); count += 1
print('modular files', count)

# ───────── 4. passants ─────────
for i, (label, spec) in enumerate(passersby.P30):
    d = f'{OUT}/passersby'; os.makedirs(d, exist_ok=True)
    for dr in DIRS:
        save_grid(flatten(build(spec, dr)), f'{d}/passerby_{i+1:02d}_{dr}', f'passerby_{i+1:02d}_{dr}')
json.dump([{'id': f'passerby_{i+1:02d}', 'label': l, 'spec': s} for i, (l, s) in enumerate(passersby.P30)],
          open(f'{OUT}/passersby/passersby.json', 'w'), ensure_ascii=False, indent=1)

# ───────── planches pour le canvas ─────────
def spr(spec, dr, s=3): return render.grid_to_img(flatten(build(spec, dr)), s)

# lineup : face + profil ×3, cellule 216
def lineup(keys, path):
    cw = 216; im = Image.new('RGBA', (len(keys) * cw, 96), (0, 0, 0, 0))
    for i, k in enumerate(keys):
        im.alpha_composite(spr(ch.MAIN[k], 'down'), (i * cw + 8, 0)); im.alpha_composite(spr(ch.MAIN[k], 'right'), (i * cw + 112, 0))
    im.save(path)
lineup(ch.FAMILY, f'{SHEETS}/lineup_family.png'); lineup(ch.VILLAGE, f'{SHEETS}/lineup_village.png')

# portraits : une rangée par personnage, ×2
for k, spec in ch.PORTRAITS.items():
    row = Image.new('RGBA', (6 * 192, 192), (0, 0, 0, 0))
    for j, e in enumerate(pt.EXPRESSIONS):
        row.alpha_composite(pt.portrait(spec, e).resize((192, 192), Image.NEAREST), (j * 192, 0))
    row.save(f'{SHEETS}/prow_{k}.png')
singles = list(ch.PORTRAITS_SINGLE)
for part in range(2):
    ks = singles[part * 4:(part + 1) * 4]
    row = Image.new('RGBA', (4 * 192 + 3 * 96, 192), (0, 0, 0, 0))
    for j, k in enumerate(ks):
        row.alpha_composite(pt.portrait(ch.PORTRAITS_SINGLE[k]).resize((192, 192), Image.NEAREST), (j * 288, 0))
    row.save(f'{SHEETS}/psingle_{part}.png')

# arbre : planche de portraits neutres ×1 (96)
TREE = ['great_uncle', 'grandpa_ranaivo_photo', 'grandma_soa', 'uncle_haja', 'father', 'mother', 'aunt_voahangy', 'aunt_lalao',
        'brother_mamy', 'sister_nirina', 'hero_m', 'hero_f', 'cousin_fara', 'cousin_toky', 'niece_kanto', 'nephew_tsiry', 'baby_ony', 'father_old_photo']
tree = Image.new('RGBA', (len(TREE) * 96, 96), (0, 0, 0, 0))
for i, k in enumerate(TREE):
    spec = ch.PORTRAITS.get(k) or ch.PORTRAITS_SINGLE[k]
    tree.alpha_composite(pt.portrait(spec, 'neutral'), (i * 96, 0))
tree.save(f'{SHEETS}/tree_portraits.png')
json.dump(TREE, open(f'{SHEETS}/tree_order.json', 'w'))

# modulaire : bandes de cellules 112 (sprite ×3)
def strip(items, path):
    im = Image.new('RGBA', (len(items) * 112, 102), (0, 0, 0, 0))
    for i, spec in enumerate(items): im.alpha_composite(spr(spec, 'down'), (i * 112 + 8, 2))
    im.save(path)
BASE = dict(top=('tank', 'cendre'), bottom=('shorts', 'cendre'))
strip([dict(age=a, build=b, skin='peau3', **BASE) for a, b in GEOS], f'{SHEETS}/mod_bodies.png')
strip([dict(age='adult', build='regular', skin=s, hair='coily', **BASE) for s in SKINS], f'{SHEETS}/mod_skins.png')
strip([dict(age='adult', build='regular', skin='peau3', hair=h, scarf_col='magenta', **BASE) for h in sprite.HAIR_STYLES], f'{SHEETS}/mod_hair.png')
strip([dict(age='adult', build='regular', skin='peau3', hair='coily', top=(t, 'eau', 'blanc'), bottom=('pants', 'tole')) for t in sprite.TOPS], f'{SHEETS}/mod_tops.png')
strip([dict(age='adult', build='regular', skin='peau3', hair='bun', top=('tshirt', 'blanc'), bottom=(b, 'ocre', 'fady')) for b in sprite.BOTTOMS], f'{SHEETS}/mod_bottoms.png')
strip([dict(age='adult', build='regular', skin='peau3', hair='coily', top=('tshirt', 'blanc'), bottom=('shorts', 'tole'), shoes=(s, 'blanc')) for s in sprite.SHOES], f'{SHEETS}/mod_shoes.png')
ACC_COL = {'lamba': ('blanc', 'ocre'), 'cap': ('fady',), 'backpack': ('ocre',), 'baby_back': ('ocre', 'fady'), 'umbrella': ('nuit',),
           'suitcase': ('fady',), 'mustache': ('peau1',), 'apron': ('eau',), 'book': ('fady',)}
accs = [dict(age='adult', build='regular', skin='peau3', hair='coily', top=('tshirt', 'blanc'), bottom=('pants', 'tole'), shoes=('sandals',),
             acc=[(a,) + ACC_COL.get(a, ())]) for a in sprite.ACCESSORIES]
strip(accs[:10], f'{SHEETS}/mod_acc_a.png'); strip(accs[10:], f'{SHEETS}/mod_acc_b.png')
for r in range(3):
    strip([s for _, s in passersby.P30[r * 10:(r + 1) * 10]], f'{SHEETS}/passersby_{r}.png')
print('ok')
