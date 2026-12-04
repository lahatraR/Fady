from PIL import Image
import numpy as np
from pal28 import P, hx

SHADOW_RGBA = (42, 26, 20, 90)


def grid_to_img(g, scale=1):
    h, w = len(g), len(g[0]); a = np.zeros((h, w, 4), np.uint8)
    for y in range(h):
        for x in range(w):
            v = g[y][x]
            if v == 'SHADOW': a[y, x] = SHADOW_RGBA
            elif v: a[y, x] = list(hx(v)) + [255]
    im = Image.fromarray(a, 'RGBA')
    return im.resize((w * scale, h * scale), Image.NEAREST) if scale > 1 else im


def grid_to_svg(g, name):
    h, w = len(g), len(g[0]); rects = []
    for y in range(h):
        x = 0
        while x < w:
            v = g[y][x]
            if not v: x += 1; continue
            x0 = x
            while x < w and g[y][x] == v: x += 1
            if v == 'SHADOW':
                rects.append(f'<rect x="{x0}" y="{y}" width="{x-x0}" height="1" fill="{P["encre"]}" fill-opacity=".35"/>')
            else:
                rects.append(f'<rect x="{x0}" y="{y}" width="{x-x0}" height="1" fill="{P[v]}"/>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" shape-rendering="crispEdges">'
            f'<g id="{name}">{"".join(rects)}</g></svg>')
