"""Paints the glass, cards and buttons of the interface. No outside art. Run after textures.py:  python3 gui.py"""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'game', 'ui')
COL = dict(red=(214, 44, 48), orange=(236, 122, 28), gold=(240, 186, 40), green=(70, 184, 62), teal=(26, 184, 172), blue=(44, 120, 232), violet=(140, 74, 226), dark=(58, 72, 116))
def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): t = np.asarray(t)[..., None]; return np.asarray(a, float) * (1 - t) + np.asarray(b, float) * t
def out(rgb, al, name, size):
    im = Image.fromarray(np.clip(np.dstack([rgb, np.clip(al, 0, 1) * 255]), 0, 255).astype(np.uint8), 'RGBA')
    im.resize(size, Image.LANCZOS).save(f'{G}/{name}.png')
def glass(c, d, u, v, px):
    """d: 0 in the middle, 1 on the edge. u, v: -1..1. A thick drop of coloured glass in a metal ring"""
    c = np.array(c, float); rgb = mix(np.clip(c * 1.12 + 14, 0, 255), c * .34, smooth(.1, 1., d * .75 + v * -.0 + (.5 - v * .5) * .42))
    rgb = mix(rgb, np.clip(c * 1.3 + 92, 0, 255), np.exp(-((u / .62) ** 2 + ((v - .62) / .34) ** 2)) * .78)     # light caught at the bottom
    rgb = mix(rgb, c * .22, smooth(.74, .9, d) * .7)                                                            # dark where it meets the ring
    top = smooth(1.0, .86, np.hypot(u / .66, (v + .46) / .37)) * (.62 - .42 * smooth(-.85, -.1, v))
    rgb = mix(rgb, (255, 255, 255), top)
    ring = smooth(.865, .885, d); lit = np.clip(.5 - .5 * (v * .86 + u * .35), 0, 1)
    metal = mix((74, 88, 138), (236, 243, 255), lit ** 1.4); metal = mix(metal, (40, 50, 92), np.exp(-((d - .885) / .016) ** 2) * .8)
    metal = mix(metal, (255, 255, 255), np.exp(-((d - .935) / .02) ** 2) * lit * .8)
    rgb = mix(rgb, metal, ring); rgb = mix(rgb, (14, 18, 44), smooth(.968, .982, d))
    return rgb, 1 - smooth(1 - px, 1, d)
n = 640; Y, X = np.mgrid[0:n, 0:n]; U = (X + .5) / n * 2 - 1; V = (Y + .5) / n * 2 - 1
R = np.hypot(U, V); Q = (np.abs(U) ** 4.6 + np.abs(V) ** 4.6) ** (1 / 4.6)
for k, c in COL.items():
    out(*glass(c, R, U, V, .006), 'b_' + k, (160, 160)); out(*glass(c, Q, U, V, .006), 't_' + k, (160, 160))
# an empty place: pressed into the metal
rgb = mix((13, 17, 42), (36, 48, 92), smooth(-1, 1, V)); rgb = mix(rgb, (4, 6, 18), smooth(.72, .92, Q) * smooth(.6, -.9, V)); rgb = mix(rgb, (108, 130, 190), smooth(.9, .925, Q) * smooth(-.4, 1, V)); rgb = mix(rgb, (26, 34, 70), smooth(.9, .925, Q) * smooth(.4, -1, V))
out(rgb, (1 - smooth(.985, 1, Q)) * .86, 't_hole', (160, 160))
# what shines round the thing you are pointing at
for nm, D in [('glow_t', (np.abs(U) ** 4.6 + np.abs(V) ** 4.6) ** (1 / 4.6)), ('glow_b', R)]:
    a = np.exp(-((D - .74) / .055) ** 2) + .55 * np.exp(-np.clip(D - .74, 0, 9) / .085) * (D > .74); out(np.full((n, n, 3), 255.), a * (1 - smooth(.9, 1, D)), nm, (192, 192))
# long buttons: a stretched drop. The ends keep their shape, the middle stretches
def pill(name, c, lit_, w=256, h=80):
    s = 4; Y, X = np.mgrid[0:h * s, 0:w * s]; r = h * s / 2; x = np.clip(np.abs(X + .5 - w * s / 2) - (w * s / 2 - r), 0, None) / r; y = (Y + .5) / r - 1
    d = np.hypot(x, y); c = np.array(c, float); rgb = mix(np.clip(c * 1.2 + 20, 0, 255), c * .42, smooth(-1, .35, y) * .9)
    rgb = mix(rgb, np.clip(c * 1.35 + 80, 0, 255), np.exp(-((y - .62) / .3) ** 2) * (.6 if lit_ else .3)); rgb = mix(rgb, c * .2, smooth(.66, .86, d) * .6)
    rgb = mix(rgb, (255, 255, 255), smooth(.84, .72, np.hypot(x * 1.05, y * 1.05)) * smooth(.02, -.1, y) * (.42 - .34 * smooth(-.85, 0, y)))
    lit = np.clip(.5 - .5 * y, 0, 1); m = mix((78, 92, 142), (238, 244, 255), lit ** 1.3) if not lit_ else mix((150, 92, 24), (255, 240, 176), lit ** 1.2); m = mix(m, (36, 44, 84), np.exp(-((d - .845) / .03) ** 2) * .8)
    rgb = mix(rgb, m, smooth(.83, .86, d)); rgb = mix(rgb, (12, 16, 40), smooth(.945, .97, d)); out(rgb, 1 - smooth(.985, 1, d), name, (w, h))
pill('capsule', (40, 56, 106), False); pill('capsule_hot', (46, 128, 236), True); pill('capsule_down', (78, 170, 255), True); pill('p_green', (62, 176, 58), True); pill('p_red', (206, 48, 50), True); pill('p_dark', (34, 40, 66), False)
# a key, and the two mouse buttons
def draw(name, w, h, fn, s=6):
    im = Image.new('RGBA', (w * s, h * s)); fn(ImageDraw.Draw(im), s); im.resize((w, h), Image.LANCZOS).save(f'{G}/{name}.png')
def key(d, s):
    d.rounded_rectangle([0, 0, 40 * s - 1, 40 * s - 1], 10 * s, fill='#10142e'); d.rounded_rectangle([2 * s, 2 * s, 38 * s, 37 * s], 8 * s, fill='#8f9cc4'); d.rounded_rectangle([3 * s, 2 * s, 37 * s, 32 * s], 7 * s, fill='#f3f6ff'); d.rounded_rectangle([5 * s, 4 * s, 35 * s, 30 * s], 5 * s, fill='#dfe6f8')
draw('key', 40, 40, key)
for nm, side in [('mouse_l', 0), ('mouse_r', 1), ('mouse_w', 2)]:
    def m(d, s, side=side):
        d.rounded_rectangle([5 * s, 1 * s, 35 * s, 47 * s], 15 * s, fill='#10142e'); d.rounded_rectangle([7 * s, 3 * s, 33 * s, 45 * s], 13 * s, fill='#eef2ff')
        if side < 2: d.pieslice([7 * s, 3 * s, 33 * s, 33 * s], 180 if side == 0 else 270, 270 if side == 0 else 360, fill='#ff9a2e')
        d.line([(20 * s, 3 * s), (20 * s, 19 * s)], fill='#10142e', width=2 * s); d.line([(7 * s, 19 * s), (33 * s, 19 * s)], fill='#10142e', width=2 * s); d.rounded_rectangle([17 * s, 8 * s, 23 * s, 17 * s], 3 * s, fill='#ff9a2e' if side == 2 else '#7d8bb8', outline='#10142e', width=s)
    draw(nm, 40, 48, m)
# cards: gold round the edge, the colour of the school inside, a window for the picture
W, H, S = 200, 280, 4
def rr(x, y, x0, y0, x1, y1, r):
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2; qx = np.abs(x - cx) - (x1 - x0) / 2 + r; qy = np.abs(y - cy) - (y1 - y0) / 2 + r
    return np.hypot(np.clip(qx, 0, None), np.clip(qy, 0, None)) + np.minimum(np.maximum(qx, qy), 0) - r
Y, X = np.mgrid[0:H * S, 0:W * S] / S; rng = np.random.default_rng(4); grain = np.asarray(Image.fromarray((rng.random((70, 50)) * 255).astype(np.uint8)).resize((W * S, H * S), Image.BICUBIC)) / 255.
def gold(d, w, lit): e = np.abs(d + w / 2) / (w / 2); g = mix((255, 236, 158), (146, 84, 20), np.clip(e * .7 + (1 - lit) * .55, 0, 1)); return g, smooth(1.12, .95, e)
lit = 1 - (X / W * .3 + Y / H * .7)
for k, c in list(COL.items()) + [('back', (46, 52, 110))]:
    c = np.array(c, float); o = rr(X, Y, 1, 1, W - 1, H - 1, 18); rgb = mix(c * .72, c * .2, np.clip(Y / H * .8 + grain * .3, 0, 1)); al = 1 - smooth(-.6, .3, o)
    sw = .5 + .5 * np.sin(np.arctan2(Y - H / 2, X - W / 2) * 6 + np.hypot(X - W / 2, Y - H / 2) * .09); rgb = mix(rgb, c * 1.1 + 24, sw * .18)
    if k == 'back':
        r = np.hypot(X - W / 2, Y - H / 2); th = np.arctan2(Y - H / 2, X - W / 2) + math.pi / 2; star = r / (46 + 26 * np.abs(np.cos(th * 2.5 + math.pi * .25 * 0)) ** 6 + 12 * np.abs(np.cos(th * 5)) ** 10)
        rgb = mix(rgb, (150, 160, 240), smooth(1.03, .98, star) * .55); rgb = mix(rgb, (30, 32, 78), smooth(.72, .68, star) * .8); g, a = gold(r - 88, 3.5, lit); rgb = mix(rgb, g, a * .8)
    else:
        pic = rr(X, Y, 14, 40, W - 14, 172, 12); txt = rr(X, Y, 14, 184, W - 14, H - 14, 10); ban = rr(X, Y, 10, 9, W - 10, 35, 12)
        rgb = mix(rgb, mix((250, 240, 212), (222, 200, 158), Y / H * .6 + grain * .4), smooth(.4, -.4, txt)); rgb = mix(rgb, c * .28, smooth(.4, -.4, ban)); al = al * smooth(-3.4, -2.6, pic)
        for d, w in [(pic, 4), (txt, 2.4), (ban, 2.4)]: g, a = gold(d, w, lit); rgb = mix(rgb, g, a)
    g, a = gold(o + 1.5, 6.5, lit); rgb = mix(rgb, g, a); rgb = mix(rgb, (26, 16, 20), smooth(-1.9, -1.1, o)); out(rgb, al, 'card_' + k, (W, H))
