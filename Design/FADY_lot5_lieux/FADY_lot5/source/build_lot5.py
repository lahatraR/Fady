"""Exporte le lot 5 : lieux, paysages, tuiles, accessoires, variantes."""
import os, sys, json
sys.path.insert(0, '/home/claude/fady/lot5')
from l5kit import *
from locations import LOCATIONS, preview
from landscapes import LANDSCAPES

OUT = '/home/claude/fady/lot5/out/FADY_lot5'
X2 = lambda im: im.resize((im.size[0] * 2, im.size[1] * 2), Image.NEAREST)
META = {'locations': {}, 'landscapes': {}, 'tiles': {}, 'props': {}}


def svg(im, path, scale=2):
    a = np.array(im); h, w = a.shape[:2]; rects = []
    for y in range(h):
        x = 0
        while x < w:
            px_ = tuple(a[y, x]);
            if px_[3] == 0: x += 1; continue
            x0 = x
            while x < w and tuple(a[y, x]) == px_: x += 1
            op = '' if px_[3] == 255 else f' fill-opacity="{px_[3] / 255:.2f}"'
            rects.append(f'<rect x="{x0}" y="{y}" width="{x - x0}" height="1" fill="#{px_[0]:02X}{px_[1]:02X}{px_[2]:02X}"{op}/>')
    open(path, 'w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w * scale}" height="{h * scale}" viewBox="0 0 {w} {h}" shape-rendering="crispEdges">{"".join(rects)}</svg>')


def mk(p): os.makedirs(p, exist_ok=True); return p


def night_layers(L, lights):
    out = [recolor_img(l, night) for l in L]
    g = glow_at(Image.new('RGBA', (W, H)), lights, 26, 'jaune', .5)
    return out, g


def save_layers(d, key, tag, L, with_svg=False):
    for nm, im in zip(('bg', 'mid', 'fg'), L):
        X2(im).save(f'{d}/{key}{tag}_{nm}.png')
        if with_svg: svg(im, f'{d}/{key}{tag}_{nm}.svg')


props_all = {}
# ─── lieux ───
for fn in LOCATIONS:
    S, crowd, tiles, meta = fn(); k = meta['key']; d = mk(f'{OUT}/locations/{k}')
    L = S.layers(); save_layers(d, k, '', L, True)
    X2(preview(S, crowd)).save(f'{d}/{k}_preview_day.png')
    NL, g = night_layers(L, S.lights)
    save_layers(d, k, '_night', NL); X2(g).save(f'{d}/{k}_night_lights.png')
    nc = NL[0].copy(); [nc.alpha_composite(recolor_img(im, night), (ox, oy)) for z, ox, oy, im in sorted(crowd, key=lambda t: t[0])]
    nc.alpha_composite(NL[1]); nc.alpha_composite(NL[2]); nc.alpha_composite(g); X2(vignette(nc, 'nuit', .5)).save(f'{d}/{k}_preview_night.png')
    td = mk(f'{OUT}/tiles')
    for tn, t in tiles.items():
        nm = f'tile_{tn}' if tn != 'paddy' else 'tile_paddy'
        if nm in META['tiles']: META['tiles'][nm]['used_in'].append(k); continue
        t.save(f'{td}/{nm}.png'); svg(t, f'{td}/{nm}.svg', 2)
        chk = Image.new('RGBA', (128, 128)); [chk.alpha_composite(t, (x, y)) for x in range(0, 128, 32) for y in range(0, 128, 32)]
        X2(chk).save(f'{td}/{nm}_check4x4.png')
        META['tiles'][nm] = {'size': '32x32', 'used_in': [k]}
    for pn, im in S.props.items(): props_all.setdefault(pn, (im, set()))[1].add(k)
    META['locations'][k] = {'name': meta['name'], 'note': meta['note'], 'size': '1152x648 (576x324 ×2)', 'layers': ['bg', 'mid', 'fg'],
                            'variants': ['day', 'night'], 'props': sorted(S.props), 'tiles': sorted(tiles), 'lights': S.lights}
    print('loc', k, flush=True)

# ─── paysages ───
RAIN = rain_frames(4, 3); MIST = mist_frames(8, ((150, 26), (200, 30), (250, 24)))
od = mk(f'{OUT}/overlays')
for i, f in enumerate(RAIN): X2(f).save(f'{od}/rain_overlay_{i}.png')
for i, f in enumerate(MIST): X2(f).save(f'{od}/mist_overlay_{i}.png')
for fn in LANDSCAPES:
    S, meta = fn(); k = meta['key']; d = mk(f'{OUT}/landscapes/{k}')
    L = S.layers(); save_layers(d, k, '_day', L, True)
    comp = lambda LL, extra=None: (lambda o: ([o.alpha_composite(x) for x in LL[1:] + ([extra] if extra else [])], o)[1])(LL[0].copy())
    day = comp(list(L)); X2(day).save(f'{d}/{k}_preview_day.png')
    NL, g = night_layers(L, S.lights); save_layers(d, k, '_night', NL)
    if S.lights: X2(g).save(f'{d}/{k}_night_lights.png')
    nt = vignette(comp(NL, g if S.lights else None), 'nuit', .55); X2(nt).save(f'{d}/{k}_preview_night.png')
    RL = [recolor_img(l, rainy) for l in L]; save_layers(d, k, '_rain', RL)
    rbase = comp(RL); rfr = []
    for f in RAIN: o = rbase.copy(); o.alpha_composite(f); rfr.append(o)
    X2(rfr[0]).save(f'{d}/{k}_preview_rain.png'); save_gif(rfr, f'{d}/{k}_rain.gif', 110, 2)
    AL = [recolor_img(l, anger) for l in L]; save_layers(d, k, '_anger', AL)
    ang = vignette(comp(AL), 'encre', .45); X2(ang).save(f'{d}/{k}_preview_anger.png')
    extra = []
    if meta['extra'] == 'mist':
        mf = []
        for f in MIST: o = L[0].copy(); o.alpha_composite(L[1]); o.alpha_composite(f); o.alpha_composite(L[2]); mf.append(o)
        X2(mf[0]).save(f'{d}/{k}_preview_mist.png'); save_gif(mf, f'{d}/{k}_morning_mist.gif', 160, 2); extra.append('morning_mist')
    if meta['extra'] == 'heat':
        hf = heat_frames(day, 150, 6, 1)
        X2(hf[0]).save(f'{d}/{k}_preview_heat.png'); save_gif(hf, f'{d}/{k}_heat_haze.gif', 110, 2); extra.append('heat_haze')
    for pn, im in S.props.items(): props_all.setdefault(pn, (im, set()))[1].add(k)
    META['landscapes'][k] = {'name': meta['name'], 'note': meta['note'], 'size': '1152x648 (576x324 ×2)', 'layers': ['bg', 'mid', 'fg'],
                             'variants': ['day', 'night', 'rain', 'anger'] + extra, 'props': sorted(S.props)}
    print('land', k, flush=True)

# ─── accessoires ───
pd = mk(f'{OUT}/props')
for pn, (im, used) in sorted(props_all.items()):
    bb = im.getbbox(); im = im.crop(bb) if bb else im
    X2(im).save(f'{pd}/prop_{pn}.png'); svg(im, f'{pd}/prop_{pn}.svg', 2)
    META['props'][pn] = {'size_native': f'{im.size[0]}x{im.size[1]}', 'anchor': f'({im.size[0] // 2}, {im.size[1] - 1})', 'used_in': sorted(used)}
json.dump(META, open(f'{OUT}/lot5_meta.json', 'w'), ensure_ascii=False, indent=1)
print('props', len(META['props']), 'tiles', len(META['tiles']))
