"""Exporte les adversaires du lot 8b : planches, atlas, JSON (active_frames, hitbox, hurtbox), SpriteFrames .tres, projectiles."""
import sys, os, json
sys.path.insert(0, '/home/claude/fady/lot8'); sys.path.insert(0, '/home/claude/fady/lot1')
import numpy as np
from PIL import Image
import enemies as E, enemies2 as E2, render
from build_fx_ui import svg

OUT = '/home/claude/fady/lot8/out/FADY_lot8b/foes'


def bbox_alpha(im):
    a = np.array(im)[..., 3] == 255; ys, xs = np.where(a)
    if not len(xs): return None
    return [int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())]


def rel(b, ax, ay, pad=0): return [b[0] - pad - ax, b[1] - pad - ay, b[2] - b[0] + 1 + 2 * pad, b[3] - b[1] + 1 + 2 * pad]


def forward(b, d, reach):
    x0, y0, x1, y1 = b; w, h = x1 - x0, y1 - y0
    if d == 'right': return [x1 - 6, y0 + h // 4, x1 + reach, y1 - h // 6]
    if d == 'left': return [x0 - reach, y0 + h // 4, x0 + 6, y1 - h // 6]
    if d == 'down': return [x0 + w // 5, y1 - 8, x1 - w // 5, y1 + reach]
    return [x0 + w // 5, y0 - reach, x1 - w // 5, y0 + 8]


def tres(meta, atlas_paths):
    subs, anims, n = [], [], 0
    ids = {k: f'{i + 1}_atlas' for i, k in enumerate(atlas_paths)}
    for aname, a in meta['animations'].items():
        cw, ch_ = a['cell']; tex = ids[a['atlas']]
        for d, row in a['rows'].items():
            frs = []
            for f in range(a['frames']):
                n += 1; sid = f'AtlasTexture_{n}'
                subs.append(f'[sub_resource type="AtlasTexture" id="{sid}"]\natlas = ExtResource("{tex}")\nregion = Rect2({f * cw}, {row * ch_}, {cw}, {ch_})\n')
                frs.append(f'{{"duration": 1.0, "texture": SubResource("{sid}")}}')
            anims.append('{\n"frames": [' + ', '.join(frs) + f'],\n"loop": {"true" if a["loop"] else "false"},\n"name": &"{aname}_{d}",\n"speed": {float(a["fps"])}\n}}')
    ext = ''.join(f'[ext_resource type="Texture2D" path="{p}" id="{ids[k]}"]\n' for k, p in atlas_paths.items())
    return f'[gd_resource type="SpriteFrames" load_steps={n + 1 + len(ids)} format=3]\n\n{ext}\n' + '\n'.join(subs) + '\n[resource]\nanimations = [' + ', '.join(anims) + ']\n'


def save_sheet(rows, cw, ch_, path):
    W = max(len(r) for r in rows); o = Image.new('RGBA', (W * cw, len(rows) * ch_))
    for j, r in enumerate(rows):
        for i, im in enumerate(r): o.alpha_composite(im, (i * cw, j * ch_))
    o.save(path + '.png'); svg(o, path + '.svg'); return o


SUMMARY = {}


def export_creature(key, C, label, phase=None, suffix=''):
    d_ = f'{OUT}/{key}'; os.makedirs(d_, exist_ok=True)
    cw, ch_ = C['size']; ax, ay = C['anchor']
    meta = dict(name=key + suffix, label=label, kind=C['kind'], cell=[cw, ch_], anchor=[ax, ay], directions=C['dirs'],
                note='Rectangles [x, y, largeur, hauteur] relatifs à l’ancre, en pixels natifs.', animations={})
    atlas_rows = []
    for name, n, fps, loop in C['anims']:
        rows, hurt, hit = [], {}, {}
        for d in C['dirs']:
            dd = 'right' if d == 'left' else d
            fr = [C['fn'](dd, name, f) if phase is None else C['fn'](dd, name, f, phase) for f in range(n)]
            if d == 'left': fr = [im.transpose(Image.FLIP_LEFT_RIGHT) for im in fr]
            rows.append(fr)
            bs = [b for b in (bbox_alpha(im) for im in fr) if b]
            ub = [min(b[0] for b in bs), min(b[1] for b in bs), max(b[2] for b in bs), max(b[3] for b in bs)] if bs else [ax, ay, ax, ay]
            hurt[d] = rel(ub, ax, ay, -1)
            if name in C['active']:
                act = [bbox_alpha(fr[i]) for i in C['active'][name] if i < len(fr)]
                act = [b for b in act if b]
                if act:
                    u = [min(b[0] for b in act), min(b[1] for b in act), max(b[2] for b in act), max(b[3] for b in act)]
                    if key == 'songomby' and name == 'stomp': hit[d] = [-30, -12, 60, 24]
                    else: hit[d] = rel(forward(u, d, C['reach']), ax, ay)
        save_sheet(rows, cw, ch_, f'{d_}/{key}{suffix}_{name}')
        r0 = len(atlas_rows); atlas_rows += rows
        A = dict(fps=fps, loop=loop, frames=n, cell=[cw, ch_], anchor=[ax, ay], atlas='main', rows={d: r0 + i for i, d in enumerate(C['dirs'])}, hurtbox=hurt)
        if name in C['active']: A['active_frames'] = C['active'][name]; A['hitbox'] = hit
        meta['animations'][name] = A
    save_sheet(atlas_rows, cw, ch_, f'{d_}/{key}{suffix}_atlas')
    json.dump(meta, open(f'{d_}/{key}{suffix}.json', 'w'), ensure_ascii=False)
    open(f'{d_}/{key}{suffix}.tres', 'w').write(tres(meta, {'main': f'res://foes/{key}/{key}{suffix}_atlas.png'}))
    SUMMARY[key + suffix] = {n: {k: v for k, v in a.items() if k in ('fps', 'loop', 'frames', 'active_frames', 'hitbox', 'hurtbox')} for n, a in meta['animations'].items()}
    SUMMARY[key + suffix]['_cell'] = [cw, ch_]; SUMMARY[key + suffix]['_anchor'] = [ax, ay]; SUMMARY[key + suffix]['_dirs'] = C['dirs']
    print(key + suffix, flush=True)


def export_raider(kind, label):
    d_ = f'{OUT}/{kind}'; os.makedirs(d_, exist_ok=True)
    meta = dict(name=kind, label=label, kind='human', directions=['down', 'left', 'right', 'up'], note='Rectangles relatifs à l’ancre.', animations={})
    small, big = [], []
    per = {d: E2.raider_frames(kind, d) for d in ('down', 'left', 'right', 'up')}
    for name, fps, loop in E2.RAIDER_ANIMS:
        isbig = name in E2.RAIDER_BIG; rows, hurt, hit = [], {}, {}
        for d in ('down', 'left', 'right', 'up'):
            frs = per[d][name]; gs = [g for g, i in frs]
            if not isbig: gs = [[row[16:48] for row in g[16:48]] for g in gs]
            ims = [render.grid_to_img(g) for g in gs]; rows.append(ims)
            ax, ay = (32, 45) if isbig else (16, 29)
            bs = [b for b in (bbox_alpha(im) for im in ims) if b]
            ub = [min(b[0] for b in bs), min(b[1] for b in bs), max(b[2] for b in bs), max(b[3] for b in bs)]
            hurt[d] = rel(ub, ax, ay, -1)
            if name == 'attack':
                if kind == 'raider_staff':
                    sp = [tuple(p) for i in (0, 1) for p in frs[i][1]['staff']]
                    xs = [p[0] for p in sp]; ys = [p[1] for p in sp]
                    hit[d] = rel([min(xs), min(ys), max(xs), max(ys)], 32, 45, 2)
                else:
                    h = frs[0][1]['hands']; hp = h.get('R') or h.get('L'); hit[d] = {'projectile_spawn': [hp[0] - 32, hp[1] - 45]}
        cw = 64 if isbig else 32
        save_sheet(rows, cw, cw, f'{d_}/{kind}_{name}')
        tgt = big if isbig else small; r0 = len(tgt); tgt += rows
        A = dict(fps=fps, loop=loop, frames=len(rows[0]), cell=[cw, cw], anchor=[32, 45] if isbig else [16, 29], atlas='attack' if isbig else 'main',
                 rows={d: r0 + i for i, d in enumerate(('down', 'left', 'right', 'up'))}, hurtbox=hurt)
        if name == 'attack': A['active_frames'] = [0, 1] if kind == 'raider_staff' else [0]; A['hitbox'] = hit
        meta['animations'][name] = A
    save_sheet(small, 32, 32, f'{d_}/{kind}_atlas'); save_sheet(big, 64, 64, f'{d_}/{kind}_attack_atlas')
    json.dump(meta, open(f'{d_}/{kind}.json', 'w'), ensure_ascii=False)
    open(f'{d_}/{kind}.tres', 'w').write(tres(meta, {'main': f'res://foes/{kind}/{kind}_atlas.png', 'attack': f'res://foes/{kind}/{kind}_attack_atlas.png'}))
    SUMMARY[kind] = {n: {k: v for k, v in a.items() if k in ('fps', 'loop', 'frames', 'active_frames', 'hitbox', 'hurtbox', 'cell')} for n, a in meta['animations'].items()}
    print(kind, flush=True)


export_creature('angatra', E.ANGATRA, 'Angatra, esprit errant')
export_creature('lolo', E.LOLO, 'Lolo, petites lueurs')
export_creature('kalanoro', E.KALANORO, 'Kalanoro, petit être de la forêt')
export_creature('wild_boar', E.BOAR, 'Sanglier sauvage')
export_raider('raider_staff', 'Pilleur de tombeaux, au bâton')
export_raider('raider_sling', 'Pilleur de tombeaux, à la fronde')
export_creature('lalomena', E2.LALOMENA, 'Lalomena, mini-boss d’Atsinanana')
export_creature('songomby', E2.SONGOMBY, 'Songomby, boss de la province de Toamasina', phase=1)
export_creature('songomby', E2.SONGOMBY, 'Songomby, seconde phase (tody haut)', phase=2, suffix='_phase2')

# projectiles
pd = f'{OUT}/projectiles'; os.makedirs(pd, exist_ok=True); PJ = {}
for name, fn, n, size, fps, who in (('cold_mist', E.cold_mist, 4, 16, 10, 'angatra'), ('seed', E.seed_proj, 2, 8, 12, 'kalanoro'), ('stone', E2.stone, 2, 8, 12, 'raider_sling'),
                                    ('river_wave', E2.wave, 4, None, 8, 'lalomena'), ('lay_cloud', E2.lay_cloud, 6, 32, 10, 'songomby'), ('stomp_ring', E2.stomp_ring, 5, None, 12, 'songomby')):
    frs = [fn(i) for i in range(n)]; w, h = frs[0].size
    sh_ = Image.new('RGBA', (w * n, h))
    for i, f in enumerate(frs): sh_.alpha_composite(f, (i * w, 0))
    sh_.save(f'{pd}/{name}.png'); svg(sh_, f'{pd}/{name}.svg')
    b = bbox_alpha(frs[min(1, n - 1)])
    PJ[name] = dict(size=[w, h], frames=n, fps=fps, anchor=[w // 2, h // 2], hitbox=rel(b, w // 2, h // 2) if b else None, from_=who)
json.dump(PJ, open(f'{pd}/projectiles.json', 'w'), ensure_ascii=False, indent=1)
json.dump(SUMMARY, open('/home/claude/fady/lot8/summary_8b.json', 'w'), ensure_ascii=False)
print('ok')
