import sys, os, json, shutil
sys.path.insert(0, '/home/claude/fady/lot1'); sys.path.insert(0, '/home/claude/fady/lot3')
from PIL import Image
import anim, characters as ch, render

OUT = '/home/claude/fady/lot3/out'; SHEETS = '/home/claude/fady/lot3/sheets'
shutil.rmtree(OUT, ignore_errors=True); shutil.rmtree(SHEETS, ignore_errors=True); os.makedirs(OUT); os.makedirs(SHEETS)
CHARS = ['hero_m_abroad', 'hero_m_local', 'hero_f_abroad', 'hero_f_local', 'grandma_soa', 'uncle_haja', 'aunt_voahangy', 'aunt_lalao',
         'brother_mamy', 'sister_nirina', 'niece_kanto', 'nephew_tsiry', 'cousin_toky', 'cousin_fara', 'great_uncle', 'father', 'mother']
KIDS = {'niece_kanto', 'nephew_tsiry'}
MAXF = 8


def sheet(rows):
    w = max(len(r) for r in rows)
    im = Image.new('RGBA', (w * 32, len(rows) * 32))
    for j, r in enumerate(rows):
        for i, g in enumerate(r): im.alpha_composite(render.grid_to_img(g), (i * 32, j * 32))
    return im


def sheet_svg(rows, name):
    g = [[None] * (32 * max(len(r) for r in rows)) for _ in range(32 * len(rows))]
    for j, r in enumerate(rows):
        for i, fr in enumerate(r):
            for y in range(32):
                for x in range(32): g[j * 32 + y][i * 32 + x] = fr[y][x]
    return render.grid_to_svg(g, name)


def tres(key, meta, path):
    subs, anims = [], []
    n = 0
    for aname, a in meta['animations'].items():
        for d, row in a['rows'].items():
            frs = []
            for f in range(a['frames']):
                n += 1; sid = f'AtlasTexture_{n}'
                subs.append(f'[sub_resource type="AtlasTexture" id="{sid}"]\natlas = ExtResource("1_atlas")\nregion = Rect2({f*32}, {row*32}, 32, 32)\n')
                frs.append(f'{{"duration": 1.0, "texture": SubResource("{sid}")}}')
            anims.append('{\n"frames": [' + ', '.join(frs) + f'],\n"loop": {"true" if a["loop"] else "false"},\n"name": &"{aname}_{d}",\n"speed": {float(a["fps"])}\n}}')
    return (f'[gd_resource type="SpriteFrames" load_steps={n + 2} format=3]\n\n'
            f'[ext_resource type="Texture2D" path="{path}" id="1_atlas"]\n\n' + '\n'.join(subs) +
            '\n[resource]\nanimations = [' + ', '.join(anims) + ']\n')


summary = {}
for key in CHARS:
    spec = ch.MAIN[key]; d_ = f'{OUT}/characters/{key}'; os.makedirs(d_, exist_ok=True)
    meta = dict(character=key, name=spec['name'], cell=[32, 32], anchor=[16, 29], display_scale=2, animations={})
    atlas_rows = []
    lst = anim.ANIMS + (anim.KID_ANIMS if key in KIDS else [])
    for name, fn, fps, loop, label in lst:
        rows = []; hands = {}
        for d in anim.DIRS:
            fr = anim.frames(spec, fn, d)
            rows.append([g for g, a in fr]); hands[d] = [a for g, a in fr]
        sheet(rows).save(f'{d_}/{key}_{name}.png')
        open(f'{d_}/{key}_{name}.svg', 'w').write(sheet_svg(rows, f'{key}_{name}'))
        r0 = len(atlas_rows)
        atlas_rows += rows
        meta['animations'][name] = dict(label=label, fps=fps, loop=loop, frames=len(rows[0]), rows={d: r0 + i for i, d in enumerate(anim.DIRS)}, hands=hands)
    atlas = sheet(atlas_rows)
    full = Image.new('RGBA', (MAXF * 32, atlas.size[1])); full.alpha_composite(atlas); full.save(f'{d_}/{key}_atlas.png')
    json.dump(meta, open(f'{d_}/{key}_animations.json', 'w'), ensure_ascii=False)
    open(f'{d_}/{key}.tres', 'w').write(tres(key, meta, f'res://characters/{key}/{key}_atlas.png'))
    # atlas ×3 pour le canvas
    full.resize((full.size[0] * 3, full.size[1] * 3), Image.NEAREST).save(f'{SHEETS}/atlas_{key}.png')
    summary[key] = {n: dict(fps=a['fps'], frames=a['frames'], rows=a['rows'], loop=a['loop'], label=a['label']) for n, a in meta['animations'].items()}
    print(key, len(atlas_rows))

# ───────── à deux ─────────
PAIR_CAST = [('hug', 'aunt_voahangy', 'hero_m_abroad'), ('hug', 'aunt_voahangy', 'hero_f_abroad'),
             ('handshake', 'brother_mamy', 'hero_m_abroad'), ('handshake', 'brother_mamy', 'hero_f_abroad'),
             ('face_hold', 'grandma_soa', 'hero_m_abroad'), ('face_hold', 'grandma_soa', 'hero_f_abroad')]
pairs_meta = []
os.makedirs(f'{OUT}/pairs', exist_ok=True)
for pname, a_key, b_key in PAIR_CAST:
    _, fa, fb, fps, loop, label, dist = next(p for p in anim.PAIRS if p[0] == pname)
    A = anim.frames(ch.MAIN[a_key], lambda s: fa(), 'right'); B = anim.frames(ch.MAIN[b_key], lambda s: fb(), 'left')
    n = len(A)
    strip = Image.new('RGBA', (n * 64, 32))
    for i in range(n):
        cell = Image.new('RGBA', (64, 32))
        cell.alpha_composite(render.grid_to_img(B[i][0]), (8 + dist, 0))
        cell.alpha_composite(render.grid_to_img(A[i][0]), (8, 0))
        strip.alpha_composite(cell, (i * 64, 0))
    base = f'{a_key}__{b_key}_{pname}'
    strip.save(f'{OUT}/pairs/{base}.png')
    sheet([[g for g, _ in A]]).save(f'{OUT}/pairs/{base}_actor_a.png'); sheet([[g for g, _ in B]]).save(f'{OUT}/pairs/{base}_actor_b.png')
    pairs_meta.append(dict(file=base, animation=pname, label=label, fps=fps, loop=loop, frames=n, actor_a=a_key, actor_b=b_key,
                           a_faces='right', b_faces='left', b_offset_px=[dist, 0], cell=[64, 32]))
    strip.resize((strip.size[0] * 3, 96), Image.NEAREST).save(f'{SHEETS}/pair_{base}.png')
json.dump(pairs_meta, open(f'{OUT}/pairs/pairs.json', 'w'), ensure_ascii=False, indent=1)
json.dump(dict(chars=summary, pairs=pairs_meta), open('/home/claude/fady/lot3/summary.json', 'w'), ensure_ascii=False)
print('pairs', len(pairs_meta))
