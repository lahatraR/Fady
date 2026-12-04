import sys, os, json, shutil, math
sys.path.insert(0, '/home/claude/fady/lot1'); sys.path.insert(0, '/home/claude/fady/lot2')
from PIL import Image, ImageDraw, ImageFont
import scenes_a as A, scenes_b as B
from pal28 import P, hx

OUT = '/home/claude/fady/lot2/out'; shutil.rmtree(OUT, ignore_errors=True); os.makedirs(f'{OUT}/storyboard')
SLUG = {'0': 'call', '1': 'plane', '2': 'airport_ivato', '3': 'antananarivo', '4': 'bus_station', '5': 'road_rn2', '6': 'village_arrival', '7': 'vigil', '8': 'next_day'}
COL = {'walk': 'ocre', 'run': 'ocre', 'vehicle': 'ciel'}
LETTERS = 'ABCDEFGHIJ'


def annotate(img, ann, s=2):
    im = img.resize((img.size[0] * s, img.size[1] * s), Image.NEAREST).convert('RGBA')
    ov = Image.new('RGBA', im.size); d = ImageDraw.Draw(ov)
    try: f = ImageFont.truetype('/usr/share/fonts/opentype/inter/Inter-Bold.otf', 14)
    except Exception: f = ImageFont.load_default()
    for i, z in enumerate(ann['zones']):
        x, y, w, h = [v * s for v in z['rect']]
        d.rectangle((x, y, x + w, y + h), fill=hx('creme') + (40,))
        for xx in range(int(x), int(x + w), 12): d.line([(xx, y), (min(xx + 6, x + w), y)], fill=hx('creme') + (255,), width=2); d.line([(xx, y + h), (min(xx + 6, x + w), y + h)], fill=hx('creme') + (255,), width=2)
        for yy in range(int(y), int(y + h), 12): d.line([(x, yy), (x, min(yy + 6, y + h))], fill=hx('creme') + (255,), width=2); d.line([(x + w, yy), (x + w, min(yy + 6, y + h))], fill=hx('creme') + (255,), width=2)
        d.rectangle((x + 2, y + 2, x + 20, y + 20), fill=hx('creme') + (255,)); d.text((x + 6, y + 3), LETTERS[i], fill=hx('encre') + (255,), font=f)
    for p in ann['paths']:
        pts = [(a * s, b * s) for a, b in p['points']]; k = COL.get(p['kind'], 'ocre')
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            if p['kind'] == 'run':
                L = math.hypot(x1 - x0, y1 - y0); n = max(1, int(L / 14))
                for j in range(n):
                    if j % 2 == 0:
                        t0, t1 = j / n, (j + 1) / n
                        d.line([(x0 + (x1 - x0) * t0, y0 + (y1 - y0) * t0), (x0 + (x1 - x0) * t1, y0 + (y1 - y0) * t1)], fill=hx(k) + (255,), width=4)
            else:
                d.line([(x0, y0), (x1, y1)], fill=hx('encre') + (255,), width=6); d.line([(x0, y0), (x1, y1)], fill=hx(k) + (255,), width=3)
        (x0, y0), (x1, y1) = pts[-2], pts[-1]; a = math.atan2(y1 - y0, x1 - x0)
        tri = [(x1, y1), (x1 - 14 * math.cos(a - .5), y1 - 14 * math.sin(a - .5)), (x1 - 14 * math.cos(a + .5), y1 - 14 * math.sin(a + .5))]
        d.polygon(tri, fill=hx(k) + (255,), outline=hx('encre') + (255,))
    for i, st in enumerate(ann['stops']):
        x, y = st['x'] * s, st['y'] * s
        d.ellipse((x - 11, y - 11, x + 11, y + 11), fill=hx('fady') + (255,), outline=hx('creme') + (255,), width=2)
        t = str(i + 1); d.text((x - (4 if len(t) == 1 else 8), y - 9), t, fill=hx('creme') + (255,), font=f)
    im.alpha_composite(ov); return im


meta_all = []
for fn in (A.s0, A.s1, A.s2, A.s3, A.s4, B.s5, B.s6, B.s7, B.s8):
    img, S, m = fn()
    n = m['n']; slug = f'scene_{int(n):02d}_{SLUG[n]}'
    img.save(f'{OUT}/storyboard/{slug}.png')
    img.resize((1152, 648), Image.NEAREST).save(f'{OUT}/storyboard/{slug}_x2.png')
    annotate(img, S.ann).save(f'{OUT}/storyboard/{slug}_annotated.png')
    data = dict(scene=int(n), title=m['title'], world_size=[576, 324], display_scale=2, people=S.people, vehicles=S.vehicles,
                zones=[dict(z, letter=LETTERS[i]) for i, z in enumerate(S.ann['zones'])],
                paths=S.ann['paths'], stops=[dict(st, number=i + 1) for i, st in enumerate(S.ann['stops'])])
    json.dump(data, open(f'{OUT}/storyboard/{slug}.json', 'w'), ensure_ascii=False, indent=1)
    m.update(slug=slug, ann=data); meta_all.append(m)
    print(slug, S.people, S.vehicles)
json.dump(meta_all, open('/home/claude/fady/lot2/meta.json', 'w'), ensure_ascii=False)
