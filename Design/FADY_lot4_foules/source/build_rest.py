"""Exports animaux, véhicules, objets en main."""
import sys, os, json
sys.path.insert(0, '/home/claude/fady/lot4'); sys.path.insert(0, '/home/claude/fady/lot2'); sys.path.insert(0, '/home/claude/fady/lot1')
from PIL import Image, ImageDraw
import animals as AN, vehicles as V
from kit import Small
OUT = '/home/claude/fady/lot4/out'; SHEETS = '/home/claude/fady/lot4/sheets'
os.makedirs(SHEETS, exist_ok=True)
DIRS = ['down', 'left', 'right', 'up']

# ───────── animaux ─────────
meta_an = {}
for name, (w, h, ax, ay, anims, fn, foot) in AN.ANIMALS.items():
    for col in AN.COLORWAYS[name]:
        d_ = f'{OUT}/animals/{name}'; os.makedirs(d_, exist_ok=True)
        rows = []; m = {}
        for a, n, fps, loop in anims:
            for d in DIRS:
                rows.append([AN.frame(name, d, f, a, col) for f in range(n)])
            m[a] = dict(frames=n, fps=fps, loop=loop, rows={d: len(rows) - 4 + i for i, d in enumerate(DIRS)})
            sheet = Image.new('RGBA', (n * w, 4 * h))
            for j, r in enumerate(rows[-4:]):
                for i, im in enumerate(r): sheet.alpha_composite(im, (i * w, j * h))
            sheet.save(f'{d_}/{name}_{col}_{a}.png')
        atlas = Image.new('RGBA', (max(len(r) for r in rows) * w, len(rows) * h))
        for j, r in enumerate(rows):
            for i, im in enumerate(r): atlas.alpha_composite(im, (i * w, j * h))
        atlas.save(f'{d_}/{name}_{col}_atlas.png')
        if col == AN.COLORWAYS[name][0]:
            atlas.resize((atlas.size[0] * 3, atlas.size[1] * 3), Image.NEAREST).save(f'{SHEETS}/an_{name}.png')
        meta_an[f'{name}_{col}'] = dict(cell=[w, h], anchor=[ax, ay], animations=m)
json.dump(meta_an, open(f'{OUT}/animals/animals.json', 'w'), indent=1)

# ───────── véhicules ─────────
meta_v = {}
os.makedirs(f'{OUT}/vehicles', exist_ok=True)
for name, (w, h, body, label) in V.VEH.items():
    rows = [[V.vframe(name, d, f) for f in range(4)] for d in DIRS]
    atlas = Image.new('RGBA', (4 * w, 4 * h))
    for j, r in enumerate(rows):
        for i, im in enumerate(r): atlas.alpha_composite(im, (i * w, j * h))
    atlas.save(f'{OUT}/vehicles/{name}_move.png')
    atlas.resize((atlas.size[0] * 2, atlas.size[1] * 2), Image.NEAREST).save(f'{SHEETS}/veh_{name}.png')
    meta_v[name] = dict(label=label, cell=[w, h], anchor=[w // 2, h - 3], animations=dict(move=dict(frames=4, fps=V.FPS.get(name, 8), loop=True, rows={d: i for i, d in enumerate(DIRS)})))
json.dump(meta_v, open(f'{OUT}/vehicles/vehicles.json', 'w'), ensure_ascii=False, indent=1)

# ───────── objets en main (s'accrochent à l'ancre de la main) ─────────
HELD = {}
def held(name, w, h, grip, draw):
    s = Small(w, h); draw(s); im = s.done(); HELD[name] = (im, [grip[0] + 1, grip[1] + 1])
held('phone', 4, 6, (1, 4), lambda s: (s.r(0, 0, 3, 5, 'nuit'), s.r(1, 1, 2, 2, 'ciel')))
held('cane', 3, 16, (1, 1), lambda s: (s.r(1, 0, 1, 15, 'bois'), s.r(0, 0, 2, 0, 'bois')))
held('staff', 3, 26, (1, 6), lambda s: (s.r(1, 0, 1, 25, 'bois'), s.r(0, 0, 2, 1, 'laterite')))
held('umbrella', 15, 18, (7, 15), lambda s: (s.e(0, 0, 14, 8, 'nuit'), s.r(0, 4, 14, 5, 'nuit'), s.r(7, 5, 7, 16, 'bois'), s.px(6, 16, 'bois')))
held('jerrycan', 6, 7, (3, 0), lambda s: (s.r(0, 1, 5, 6, 'jaune'), s.r(5, 1, 5, 6, 'ocre'), s.px(1, 0, 'fady')))
held('suitcase', 8, 11, (4, 0), lambda s: (s.r(0, 2, 7, 10, 'fady'), s.r(0, 2, 7, 3, 'magenta'), s.r(3, 0, 4, 1, 'encre')))
held('market_bag', 6, 6, (3, 0), lambda s: (s.r(0, 1, 5, 5, 'paille'), s.r(0, 5, 5, 5, 'bois'), s.px(1, 1, 'riz'), s.px(3, 1, 'fady'), s.px(2, 0, 'bois')))
held('book', 4, 5, (1, 2), lambda s: (s.r(0, 0, 3, 4, 'fady'), s.r(3, 0, 3, 4, 'creme')))
os.makedirs(f'{OUT}/held_items', exist_ok=True)
hm = {}
for k, (im, grip) in HELD.items():
    im.save(f'{OUT}/held_items/held_{k}.png'); hm[k] = dict(size=list(im.size), grip=grip)
json.dump(hm, open(f'{OUT}/held_items/held_items.json', 'w'), indent=1)
print('ok')
