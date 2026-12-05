"""Exporte les lieux de combat (3 calques × jour/nuit/colère), les décors à part et les offrandes."""
import sys, os, json
sys.path.insert(0, '/home/claude/fady/lot8'); sys.path.insert(0, '/home/claude/fady/lot5'); sys.path.insert(0, '/home/claude/fady/lot7')
from PIL import Image
import battle_sites as BS
from l5kit import recolor_img, night, anger, glow_at, vignette
from build_fx_ui import svg
import ui8
from ui_kit import Px, X2

OUT = '/home/claude/fady/lot8/out/FADY_lot8b'
X2_ = lambda im: im.resize((im.size[0] * 2, im.size[1] * 2), Image.NEAREST)
META = {'sites': {}, 'props': {}, 'offerings': {}}
PREV = {}
for fn in BS.SITES:
    S, m = fn(); k = m['key']; d = f'{OUT}/sites/{k}'; os.makedirs(d, exist_ok=True)
    L = S.layers()
    for tag, f in (('day', None), ('night', night), ('anger', anger)):
        LL = [recolor_img(l, f) if f else l for l in L]
        for nm, im in zip(('bg', 'mid', 'fg'), LL):
            X2_(im).save(f'{d}/{k}_{tag}_{nm}.png')
            if tag == 'day': svg(im, f'{d}/{k}_{tag}_{nm}.svg', 2)
        comp = LL[0].copy(); comp.alpha_composite(LL[1]); comp.alpha_composite(LL[2])
        if tag == 'night':
            g = glow_at(Image.new('RGBA', comp.size), S.lights + ([(80, 120), (420, 90), (500, 170), (200, 60)] if k == 'riverbank' else [(150, 140), (420, 260)]), 14, 'jaune', .5)
            X2_(g).save(f'{d}/{k}_night_lights.png'); comp.alpha_composite(g); comp = vignette(comp, 'nuit', .5)
        if tag == 'anger': comp = vignette(comp, 'encre', .45)
        X2_(comp).save(f'{d}/{k}_{tag}_preview.png'); PREV[(k, tag)] = comp
    META['sites'][k] = dict(name=m['name'], note=m['note'], size='1152 × 648 (576 × 324 ×2)', layers=['bg', 'mid', 'fg'], variants=['day', 'night', 'anger'], props=sorted(S.props))
    print(k, flush=True)
pd = f'{OUT}/props'; os.makedirs(pd, exist_ok=True)
for name, (frames, fps, loop, note) in BS.PROPS.items():
    w, h = frames[0].size; sh_ = Image.new('RGBA', (w * len(frames), h))
    for i, f in enumerate(frames): sh_.alpha_composite(f, (i * w, 0))
    sh_.save(f'{pd}/prop_{name}.png'); svg(sh_, f'{pd}/prop_{name}.svg')
    META['props'][name] = dict(size=[w, h], frames=len(frames), fps=fps or None, loop=loop, anchor=[w // 2, h - 2], note=note)

# ─── offrandes (icônes 12 × 12, livrées ×2 comme au lot 7 / 8a) ───
def offering(name):
    z = Px(12, 12)
    if name == 'toaka_gasy':
        z.r(4, 3, 7, 11, 'encre'); z.r(5, 4, 6, 10, 'creme'); z.r(5, 0, 6, 3, 'encre'); z.r(5, 1, 6, 2, 'bois'); z.px(5, 7, 'blanc')
    elif name == 'betsabetsa':
        z.e(1, 3, 10, 11, 'encre'); z.e(2, 4, 9, 10, 'bois'); z.e(3, 4, 8, 7, 'ocre'); z.px(4, 5, 'jaune'); z.l([(9, 2), (11, 0)], 'riz')
    elif name == 'sweets':
        for x, y, k in ((1, 6, 'fady'), (5, 3, 'jaune'), (6, 7, 'creme'), (3, 9, 'ciel')): z.e(x, y, x + 3, y + 2, 'encre'); z.px(x + 1, y + 1, k); z.px(x + 2, y + 1, k); z.px(x - 1, y + 1, k); z.px(x + 4, y + 1, k)
    elif name == 'white_cloth':
        z.p([(1, 2), (10, 1), (11, 8), (2, 10)], 'encre'); z.p([(2, 3), (9, 2), (10, 7), (3, 9)], 'blanc'); z.l([(3, 5), (9, 4)], 'gris'); z.l([(3, 7), (9, 6)], 'gris')
    elif name == 'sugarcane':
        for x in (3, 7): z.l([(x, 11), (x + 2, 0)], 'encre', 3); z.l([(x, 11), (x + 2, 0)], 'eucalyptus'); [z.px(x + (y < 6), y, 'paille') for y in (3, 7)]
    return z.im


OFFERINGS = [('honey', 'Miel (tantely)'), ('rice_leaf', 'Riz dans une feuille de bananier'), ('coins', 'Pièces'), ('water', 'Eau'), ('banana', 'Bananes'),
             ('toaka_gasy', 'Rhum local (toaka gasy)'), ('betsabetsa', 'Betsabetsa, boisson de canne de la côte Est (à vérifier)'), ('sweets', 'Bonbons, sucreries'),
             ('white_cloth', 'Tissu blanc'), ('sugarcane', 'Canne à sucre')]
od = f'{OUT}/offerings'; os.makedirs(od, exist_ok=True)
for n, lab in OFFERINGS:
    im = ui8.item(n) if n in ('honey', 'rice_leaf', 'coins', 'water', 'banana') else offering(n)
    X2(im).save(f'{od}/offering_{n}.png'); svg(im, f'{od}/offering_{n}.svg', 2)
    META['offerings'][n] = dict(size=[24, 24], label=lab)
json.dump(META, open(f'{OUT}/sites_props_offerings.json', 'w'), ensure_ascii=False, indent=1)
# planches d'aperçu
o = Image.new('RGBA', (576 * 3, 324 * 2))
for j, k in enumerate(('sacred_grove', 'riverbank')):
    for i, t in enumerate(('day', 'night', 'anger')): o.alpha_composite(PREV[(k, t)], (i * 576, j * 324))
o.save('/home/claude/fady/lot8/out/sheets/sites.png')
print('ok')
