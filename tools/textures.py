"""Paints every Wizworld texture and interface picture. No outside art.  python3 textures.py"""
import math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'game')
rng = np.random.default_rng(7); random.seed(7)

def noise(n, cells):
    """tiling value noise, 0..1"""
    out = np.zeros((n, n)); amp = 1; tot = 0
    for c in cells:
        g = rng.random((c, c)); t = np.arange(n) / n * c; i = t.astype(int); f = t - i; f = f * f * (3 - 2 * f); j = (i + 1) % c
        a = g[np.ix_(i, i)] * (1 - f)[None] + g[np.ix_(i, j)] * f[None]
        b = g[np.ix_(j, i)] * (1 - f)[None] + g[np.ix_(j, j)] * f[None]
        out += amp * (a * (1 - f)[:, None] + b * f[:, None]); tot += amp; amp *= .6
    out /= tot; return (out - out.min()) / (out.max() - out.min())
def ramp(v, cols):
    cols = np.array(cols, float); x = np.clip(v, 0, .9999) * (len(cols) - 1); i = x.astype(int); f = (x - i)[..., None]
    return cols[i] * (1 - f) + cols[i + 1] * f
def save(a, name, alpha=None):
    a = np.clip(a, 0, 255).astype(np.uint8)
    im = Image.fromarray(a, 'RGB')
    if alpha is not None: im.putalpha(Image.fromarray((alpha * 255).astype(np.uint8)))
    im.save(f'{G}/textures/{name}.png')
N = 64; Y, X = np.mgrid[0:N, 0:N]
save(ramp(noise(N, [8, 16, 32, 64]), [(38, 58, 34), (62, 86, 44), (84, 106, 54), (118, 128, 70)]), 'grass')
save(ramp(noise(N, [4, 16, 32]), [(70, 52, 40), (98, 74, 54), (124, 98, 72)]), 'dirt')
save(ramp(noise(N, [8, 32, 64]), [(150, 134, 100), (184, 168, 128), (206, 192, 152)]), 'sand')
save(ramp(noise(N, [4, 8, 16, 64]), [(62, 64, 70), (96, 98, 102), (128, 128, 128), (152, 150, 144)]), 'rock')
save(ramp(noise(N, [4, 8, 16, 32]), [(24, 52, 66), (40, 82, 94), (66, 116, 122), (130, 170, 166)]), 'water')
b = noise(N, [16, 32]) * .5 + .5 * np.abs(np.sin(X / N * math.pi * 8 + 2 * noise(N, [4, 8])))
save(ramp(b, [(42, 30, 26), (76, 56, 44), (110, 86, 66)]), 'bark')
def leaf(name, cols, density):
    a = np.zeros((N, N), float); v = np.zeros((N, N))
    for k in range(density):
        x, y, r = random.random() * N, random.random() * N, random.uniform(2.5, 5); ang = random.random() * 3.14
        dx = (X - x + N / 2) % N - N / 2; dy = (Y - y + N / 2) % N - N / 2
        u = dx * math.cos(ang) + dy * math.sin(ang); w = -dx * math.sin(ang) + dy * math.cos(ang)
        m = (u / r) ** 2 + (w / (r * .5)) ** 2 < 1; a[m] = 1; v[m] = random.random() * .7 + .3 * (w[m] > 0)
    save(ramp(v, cols), name, a)
leaf('leaf_pine', [(18, 38, 34), (32, 62, 48), (56, 90, 60)], 170)
leaf('leaf_oak', [(40, 60, 28), (74, 96, 40), (128, 134, 58)], 150)
leaf('leaf_amber', [(94, 48, 22), (150, 84, 30), (200, 138, 54)], 150)
def blades(name, cols, n, tip=None):
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im)
    for k in range(n):
        x = random.randint(8, 56); h = random.randint(24, 58); lean = random.randint(-12, 12); c = cols[k % len(cols)]
        d.polygon([(x - 2, 63), (x + 2, 63), (x + lean, 63 - h)], fill=c + (255,))
        if tip: d.ellipse([x + lean - 2, 60 - h, x + lean + 2, 67 - h], fill=tip + (255,))
    im.save(f'{G}/textures/{name}.png')
blades('tuft', [(58, 82, 42), (84, 106, 52), (110, 124, 66)], 16)
blades('reed', [(150, 140, 78), (118, 122, 62), (176, 160, 96)], 14, (120, 84, 48))
# building materials: 64 px = 2 m
def logs():
    a = np.zeros((N, N, 3)); r = (Y % 11) / 10.; sh = np.sin(np.clip(r, 0, 1) * math.pi) ** .7
    g = noise(N, [2, 4, 32]); g = np.repeat(g[:, ::8], 8, 1) * .4 + noise(N, [32, 64]) * .6
    a = ramp(sh * .7 + g * .35, [(34, 22, 18), (88, 58, 38), (136, 94, 58), (170, 126, 80)]); a[Y % 11 == 10] = (26, 18, 16); return a
save(logs(), 'wall_wood')
def bricks(cols, bh, bw, gap, wob):
    a = np.zeros((N, N, 3)); t = noise(N, [16, 32, 64])
    for r in range(N // bh):
        off = (r % 2) * bw // 2
        for c in range(N // bw):
            v = random.random(); x0 = c * bw + off
            for yy in range(bh):
                for xx in range(bw):
                    y = r * bh + yy; x = (x0 + xx) % N; e = min(xx, bw - 1 - xx, yy, bh - 1 - yy)
                    a[y, x] = gap if e < 1 else ramp(np.array(v * .55 + t[y, x] * .45 + (.12 if yy < 3 else 0)), cols)
    return a
save(bricks([(74, 76, 84), (112, 112, 114), (150, 146, 138)], 16, 16, (44, 44, 50), 1), 'wall_stone')
save(bricks([(104, 44, 34), (146, 70, 48), (182, 104, 74)], 8, 16, (84, 76, 70), 0), 'wall_brick')
def shingle(cols):
    a = np.zeros((N, N, 3)); t = noise(N, [16, 64])
    for r in range(8):
        for c in range(8):
            v = random.random()
            for yy in range(8):
                for xx in range(8):
                    x = (c * 8 + xx + (r % 2) * 4) % N; y = r * 8 + yy
                    a[y, x] = np.array(cols[0]) * .6 if yy == 7 or xx == 0 else ramp(np.array(v * .6 + t[y, x] * .4), cols) * (.75 + yy * .05)
    return a
save(shingle([(58, 42, 38), (92, 66, 50), (124, 96, 70)]), 'roof_wood')
save(shingle([(44, 50, 66), (66, 74, 92), (94, 102, 118)]), 'roof_stone')
save(shingle([(120, 48, 34), (160, 74, 46), (190, 104, 66)]), 'roof_brick')
p = ramp(noise(N, [2, 8, 32]) * .5 + np.repeat(noise(N, [32])[:, :1], N, 1) * .5, [(84, 56, 36), (124, 86, 54), (156, 114, 74)]); p[:, X[0] % 13 == 0] = (46, 30, 22)
save(p, 'planks')
g = Image.new('RGBA', (32, 32), (0, 0, 0, 0)); d = ImageDraw.Draw(g); d.rectangle([0, 0, 31, 31], outline=(66, 42, 28), width=3); d.line([16, 0, 16, 32], fill=(66, 42, 28), width=2); d.line([0, 16, 32, 16], fill=(66, 42, 28), width=2); d.line([5, 12, 12, 5], fill=(200, 226, 236)); g.save(f'{G}/textures/window.png')
save(ramp(noise(N, [4, 16, 32]), [(172, 168, 160), (202, 198, 186), (224, 220, 206)]), 'pale')
save(ramp(noise(N, [8, 32]), [(22, 22, 28), (44, 44, 54), (72, 74, 88)]), 'iron')
save(np.full((8, 8, 3), 255), 'white')
save(ramp(noise(N, [4, 8, 16, 32]), [(60, 4, 8), (120, 10, 12), (164, 24, 18), (206, 54, 30)]), 'demon')
v = noise(N, [8, 16]) * .5 + .5 * np.abs(np.sin(X * .3 + np.sin(Y * .2)))
save(ramp(v, [(30, 0, 6), (84, 6, 14), (130, 16, 20)]), 'wing')
save(ramp(noise(N, [4, 32]), [(120, 84, 14), (196, 154, 36), (234, 206, 90)]), 'teeth')
save(ramp(noise(N, [4, 16, 64]), [(34, 26, 66), (54, 42, 96), (76, 62, 126)]), 'robe')
# flame, three frames side by side
im = Image.new('RGBA', (96, 48)); d = ImageDraw.Draw(im)
for f in range(3):
    for s, c in ((1, (214, 74, 22)), (.68, (246, 150, 40)), (.36, (255, 232, 140))):
        pts = [(16 + f * 32 + math.sin(t / 10 * math.pi) * 13 * s * side + math.sin(t * .8 + f * 2.1) * 3 * (t / 10), 47 - t * 4.6 * s) for side in (-1, 1) for t in (range(11) if side < 0 else range(10, -1, -1))]
        d.polygon(pts, fill=c + (255,))
im.save(f'{G}/textures/flame.png')
im = Image.new('RGBA', (32, 32)); d = ImageDraw.Draw(im); d.polygon([(16, 2), (19, 13), (30, 16), (19, 19), (16, 30), (13, 19), (2, 16), (13, 13)], fill=(255, 255, 255, 255)); im.save(f'{G}/textures/spark.png')

# ---------- pictures of things you carry (also shown in the world) ----------
S = 8
def item(name, fn):
    im = Image.new('RGBA', (32 * S, 32 * S)); d = ImageDraw.Draw(im); fn(d)
    im = im.resize((32, 32), Image.BOX); a = np.array(im); a[..., 3] = np.where(a[..., 3] > 110, 255, 0)
    solid = a[..., 3] > 0; pad = np.pad(solid, 1); near = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    edge = near & ~solid; a[edge] = (24, 16, 22, 255); Image.fromarray(a).save(f'{G}/textures/i_{name}.png')
def P(d, pts, c): d.polygon([(x * S, y * S) for x, y in pts], fill=c)
def E(d, x, y, rx, ry, c): d.ellipse([(x - rx) * S, (y - ry) * S, (x + rx) * S, (y + ry) * S], fill=c)
def R(d, a, b, c, e, col): d.rectangle([a * S, b * S, c * S, e * S], fill=col)
def L(d, pts, c, w): d.line([(x * S, y * S) for x, y in pts], fill=c, width=int(w * S), joint='curve')
def wood(d): P(d, [(4, 20), (22, 6), (28, 13), (10, 28)], '#7a5236'); P(d, [(4, 20), (22, 6), (24, 8), (6, 23)], '#a87a4c'); E(d, 7.5, 24, 4.2, 5, '#d2a871'); E(d, 7.5, 24, 2, 2.6, '#9a6c42')
def stone(d): P(d, [(4, 22), (8, 10), (18, 6), (28, 14), (27, 25), (12, 28)], '#7e8088'); P(d, [(8, 10), (18, 6), (28, 14), (17, 16)], '#b0b0b0'); P(d, [(4, 22), (8, 10), (17, 16), (12, 28)], '#94959a')
def fiber(d):
    for k, c in ((-7, '#b8a860'), (-3, '#92964e'), (1, '#c8b878'), (5, '#9a9a52'), (8, '#b0a45c')): L(d, [(16 + k * .3, 29), (16 + k * .5, 16), (16 + k * 1.4, 4)], c, 2.2)
    R(d, 12, 18, 20, 21, '#7a5a36')
def berry(d): L(d, [(10, 16), (17, 4), (22, 15)], '#50743a', 1.5); E(d, 10, 20, 6, 6, '#a02444'); E(d, 21, 19, 6, 6, '#c23456'); E(d, 16, 25, 5, 5, '#8a1c3c'); E(d, 19, 17, 1.6, 1.6, '#f4a4b4'); P(d, [(17, 4), (26, 3), (22, 9)], '#6c9446')
def mushroom(d): P(d, [(12, 17), (20, 17), (21, 29), (11, 29)], '#e2d4b8'); d.pieslice([3 * S, 4 * S, 29 * S, 32 * S], 180, 360, fill='#a4623c'); E(d, 11, 12, 2, 1.6, '#dca880'); E(d, 20, 10, 2.4, 1.8, '#dca880')
def glowcap(d): P(d, [(13, 17), (19, 17), (20, 29), (12, 29)], '#c8e8e0'); d.pieslice([4 * S, 5 * S, 28 * S, 31 * S], 180, 360, fill='#3cc8b4'); d.pieslice([9 * S, 8 * S, 23 * S, 26 * S], 180, 360, fill='#a0fce4')
def clay(d): P(d, [(4, 24), (7, 13), (16, 8), (26, 13), (29, 24), (18, 28)], '#a66a50'); P(d, [(7, 13), (16, 8), (26, 13), (16, 17)], '#cc9274')
def moonbell(d): L(d, [(16, 30), (15, 18), (19, 9)], '#4e7a5a', 1.8); P(d, [(12, 6), (24, 4), (28, 16), (22, 13), (18, 18), (14, 13), (8, 15)], '#9aa4f4'); P(d, [(14, 7), (22, 6), (22, 11), (16, 12)], '#d8dcff'); P(d, [(15, 23), (6, 19), (9, 26)], '#5e8c66')
def bone(d): L(d, [(9, 23), (23, 9)], '#d8ccb0', 4.4); [E(d, x, y, 3.6, 3.6, '#ece2ca') for x, y in ((7, 21), (11, 25), (21, 7), (25, 11))]
def ash(d): P(d, [(4, 27), (10, 17), (16, 12), (23, 18), (28, 27)], '#3a2c34'); P(d, [(10, 17), (16, 12), (18, 20)], '#5c4650'); E(d, 14, 21, 1.4, 1.4, '#ff5a28'); E(d, 20, 24, 1.2, 1.2, '#ff8a3a')
def torch(d): P(d, [(14, 14), (18, 14), (17, 30), (15, 30)], '#7a5236'); P(d, [(10, 13), (14, 7), (15, 1), (20, 7), (22, 13), (16, 17)], '#ee7a24'); P(d, [(13, 13), (16, 7), (19, 13), (16, 16)], '#ffe28a')
def brick(d): P(d, [(3, 15), (20, 9), (29, 14), (29, 22), (12, 28), (3, 23)], '#944630'); P(d, [(3, 15), (20, 9), (29, 14), (12, 20)], '#c47654'); P(d, [(3, 15), (12, 20), (12, 28), (3, 23)], '#ac5a3e')
def glowstone(d): stone(d); P(d, [(10, 17), (17, 11), (22, 18), (16, 23)], '#6cf4d8'); P(d, [(13, 17), (17, 13), (19, 18), (16, 20)], '#d8fff4')
def stew(d): d.pieslice([4 * S, 4 * S, 28 * S, 28 * S], 0, 180, fill='#8a5a3a'); E(d, 16, 16, 12, 4, '#b4502e'); E(d, 12, 15, 2, 1.3, '#e8b06a'); E(d, 19, 16.5, 2.2, 1.4, '#d23858'); L(d, [(12, 9), (13, 6), (11, 3)], '#e8e8e8', 1.2); L(d, [(19, 9), (20, 6), (18, 3)], '#e8e8e8', 1.2)
def bottle(c, c2):
    def f(d): P(d, [(13, 4), (19, 4), (19, 12), (26, 22), (23, 29), (9, 29), (6, 22), (13, 12)], '#c4d6dc'); P(d, [(9, 19), (23, 19), (25, 22), (22, 28), (10, 28), (7, 22)], c); P(d, [(10, 20), (14, 20), (12, 26), (9, 23)], c2); R(d, 12, 2, 20, 6, '#9a6c42')
    return f
def rope(d): d.arc([4 * S, 5 * S, 28 * S, 29 * S], 0, 360, fill='#b8965a', width=5 * S); d.arc([4 * S, 5 * S, 28 * S, 29 * S], 200, 320, fill='#d8bc82', width=2 * S); L(d, [(24, 25), (30, 30)], '#b8965a', 3)
def chair(d): L(d, [(9, 3), (11, 27)], '#7a4e30', 2.4); L(d, [(10, 18), (24, 18)], '#a87040', 3.4); L(d, [(23, 18), (24, 27)], '#7a4e30', 2.4); d.arc([2 * S, 8 * S, 31 * S, 30 * S], 30, 150, fill='#8e5c38', width=int(2.4 * S)); R(d, 9, 5, 12, 14, '#a87040')
def table(d): P(d, [(2, 12), (12, 7), (30, 10), (21, 16)], '#b07a4a'); [L(d, [(x, y), (x, y + 13)], '#74492c', 2.4) for x, y in ((4, 13), (21, 16), (28, 11))]
def pot(d): P(d, [(6, 10), (26, 10), (22, 28), (10, 28)], '#ae6446'); R(d, 4, 7, 28, 12, '#cc8462')
def potted(d): P(d, [(8, 19), (24, 19), (21, 30), (11, 30)], '#ae6446'); L(d, [(16, 19), (16, 10)], '#4e7a5a', 1.8); P(d, [(9, 4), (23, 3), (26, 13), (20, 11), (16, 15), (12, 11), (6, 13)], '#9aa4f4'); E(d, 16, 7, 3, 2, '#dce0ff')
def ward(d): R(d, 9, 8, 23, 27, '#2c2830'); R(d, 11, 11, 21, 25, '#7ae0ff'); E(d, 16, 18, 3, 4, '#f4ffff'); P(d, [(8, 9), (16, 2), (24, 9)], '#484250'); R(d, 7, 26, 25, 29, '#484250')
def chime(d): R(d, 5, 5, 27, 8, '#8e5c38'); [(L(d, [(x, 8), (x, 12)], '#b8a878', .8), L(d, [(x, 12), (x, y)], '#ece2ca', 2.6)) for x, y in ((8, 24), (14, 29), (20, 26), (25, 21))]
def rug(d): P(d, [(6, 8), (30, 12), (25, 25), (2, 21)], '#8a3040'); P(d, [(9, 11), (25, 14), (22, 22), (6, 19)], '#d2a45a'); P(d, [(12, 13), (22, 15), (20, 20), (10, 18)], '#3c4a7c')
def paint(c):
    def f(d): P(d, [(5, 12), (27, 12), (25, 29), (7, 29)], '#8c8c96'); E(d, 16, 12, 11, 4, c); P(d, [(9, 13), (13, 14), (12, 24), (10, 23)], c); d.arc([5 * S, 2 * S, 27 * S, 22 * S], 180, 360, fill='#55555e', width=S)
    return f
def toasted(d): mushroom(d); L(d, [(8, 15), (12, 9)], '#5a2e18', 1.3); L(d, [(15, 15), (18, 8)], '#5a2e18', 1.3); L(d, [(22, 15), (24, 11)], '#5a2e18', 1.3)
for n, f in dict(wood=wood, stone=stone, fiber=fiber, berry=berry, mushroom=mushroom, glowcap=glowcap, clay=clay, moonbell=moonbell, bone=bone, ash=ash, torch=torch, brick=brick, glowstone=glowstone, stew=stew, cordial=bottle('#7a6ee8', '#c0b8ff'), syrup=bottle('#38c8a8', '#b4ffe8'), rope=rope, chair=chair, table=table, pot=pot, potted=potted, ward=ward, chime=chime, rug=rug, redpaint=paint('#c03a3a'), bluepaint=paint('#4664c8'), toasted=toasted).items(): item(n, f)

# ---------- interface: navy metal, round glass buttons ----------
def glass(name, base, n=88):
    k = 4; m = n * k; y, x = np.mgrid[0:m, 0:m]; c = m / 2; r = np.hypot(x - c, y - c) / c; v = y / m; base = np.array(base, float); a = np.zeros((m, m, 4))
    rim = ramp(1 - v, [(20, 28, 50), (96, 116, 150), (206, 220, 236)]); a[..., :3] = rim
    inner = r < .84; body = base[None, None] * (.42 + .75 * v[..., None] ** 1.5) + 70 * np.clip(1 - np.hypot(x - c, y - m * .86) / (m * .42), 0, 1)[..., None]
    a[inner, :3] = body[inner]; a[(r >= .8) & (r < .86), :3] = base * .22
    gl = ((x - c) / (m * .34)) ** 2 + ((y - m * .30) / (m * .19)) ** 2 < 1; a[gl & inner, :3] = (a[..., :3] * .55 + 255 * (.62 - v[..., None] * .9) + 0)[gl & inner]
    a[..., 3] = 255 * (r < .985); Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).resize((n, n), Image.LANCZOS).save(f'{G}/ui/b_{name}.png')
for n, c in dict(blue=(52, 124, 214), gold=(226, 172, 44), green=(62, 176, 72), red=(204, 52, 48), violet=(150, 84, 208), orange=(226, 116, 40), teal=(40, 170, 164), dark=(60, 70, 92)).items(): glass(n, c)
def metal(w, h, shape, name, top=True):
    """a navy metal panel cut by shape(draw, k), with a light edge"""
    k = 3; mask = Image.new('L', (w * k, h * k)); shape(ImageDraw.Draw(mask), k); m = np.array(mask) / 255.; v = np.linspace(0, 1, h * k)[:, None] * np.ones((1, w * k))
    col = ramp(v, [(78, 96, 138), (44, 58, 96), (28, 38, 70), (20, 28, 54)])
    er = np.array(mask.filter(ImageFilter.MinFilter(3 * k - 2 if (3 * k - 2) % 2 else 3 * k - 1))) / 255.; er2 = np.array(mask.filter(ImageFilter.MinFilter(6 * k - 1 if (6 * k - 1) % 2 else 6 * k + 1))) / 255.
    rim = (m > .5) & (er < .5); col[rim] = ramp(v, [(196, 212, 236), (110, 130, 170), (60, 76, 116)])[rim]; ln = (er > .5) & (er2 < .5); col[ln] = col[ln] * .55
    a = np.dstack([col, m * 244]); Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).resize((w, h), Image.LANCZOS).save(f'{G}/ui/{name}.png')
def hump(w, h, lo, inset, up=True):
    def f(d, k):
        pts = []
        for i in range(61):
            t = i / 60; s = t * t * (3 - 2 * t); pts.append((t * inset, h - lo - (h - lo - 1) * s))
        pts += [(w - x, y) for x, y in reversed(pts)]; pts += [(w, h + 9), (0, h + 9)]
        d.polygon([(x * k, (y if up else h - y) * k) for x, y in pts], fill=255)
    return f
metal(780, 92, hump(780, 92, 20, 70), 'dock'); metal(260, 58, hump(260, 58, 8, 56, False), 'top')
def corner(d, k): d.rounded_rectangle([-40 * k, 2 * k, 236 * k, 190 * k], 44 * k, fill=255); d.polygon([(200 * k, 110 * k), (236 * k, 110 * k), (300 * k, 132 * k), (300 * k, 190 * k), (200 * k, 190 * k)], fill=255)
metal(300, 152, corner, 'corner')
metal(96, 96, lambda d, k: d.rounded_rectangle([1, 1, 95 * k, 95 * k], 22 * k, fill=255), 'panel')
def capsule(w, h, name, c0, c1):
    k = 4; im = Image.new('L', (w * k, h * k)); ImageDraw.Draw(im).rounded_rectangle([0, 0, w * k - 1, h * k - 1], h * k // 2, fill=255); m = np.array(im); v = np.linspace(0, 1, h * k)[:, None] * np.ones((1, w * k)); col = ramp(v, [c0, c1]); col[: h * k // 2] += 26
    inn = Image.new('L', (w * k, h * k)); ImageDraw.Draw(inn).rounded_rectangle([2 * k, 2 * k, w * k - 1 - 2 * k, h * k - 1 - 2 * k], h * k // 2 - 2 * k, fill=255); e = np.array(inn) < 128; col[e] = (150, 170, 204)
    Image.fromarray(np.clip(np.dstack([col, m]), 0, 255).astype(np.uint8)).resize((w, h), Image.LANCZOS).save(f'{G}/ui/{name}.png')
capsule(120, 36, 'capsule', (52, 58, 78), (14, 18, 32)); capsule(120, 36, 'capsule_hot', (96, 164, 230), (30, 74, 150)); capsule(120, 36, 'capsule_down', (34, 90, 160), (60, 130, 210))
def icon(name, fn):
    im = Image.new('RGBA', (64 * 4, 64 * 4)); d = ImageDraw.Draw(im); global S; o = S; S = 8; fn(d); S = o; sh = Image.new('RGBA', im.size, (10, 20, 50, 0)); sh.putalpha(im.getchannel('A').point(lambda v: v // 2)); base = Image.new('RGBA', im.size); base.paste(sh, (0, 10)); base.alpha_composite(im); base.resize((64, 64), Image.LANCZOS).save(f'{G}/ui/s_{name}.png')
w = '#ffffff'
icon('bonk', lambda d: (L(d, [(8, 26), (21, 10)], w, 3), E(d, 22, 8, 4, 4, w)))
icon('split', lambda d: (P(d, [(6, 14), (15, 8), (15, 27), (8, 25)], w), P(d, [(17, 8), (26, 14), (24, 25), (17, 27)], w), P(d, [(15, 2), (18, 2), (16, 7)], w)))
icon('lift', lambda d: (P(d, [(9, 9), (17, 4), (24, 9), (22, 16), (11, 16)], w), L(d, [(8, 21), (16, 24), (24, 21)], w, 2), L(d, [(11, 27), (16, 29), (21, 27)], w, 2)))
icon('mold', lambda d: (P(d, [(3, 25), (12, 11), (17, 18), (21, 14), (29, 25)], w), P(d, [(9, 8), (12, 3), (15, 8)], w)))
icon('glow', lambda d: (E(d, 16, 16, 6, 6, w), [L(d, [(16 + math.cos(a) * 9, 16 + math.sin(a) * 9), (16 + math.cos(a) * 13, 16 + math.sin(a) * 13)], w, 2) for a in [i * math.pi / 4 for i in range(8)]]))
icon('ember', lambda d: P(d, [(16, 2), (20, 10), (25, 15), (25, 23), (19, 29), (11, 29), (7, 23), (8, 16), (12, 18), (12, 9)], w))
icon('home', lambda d: (P(d, [(3, 16), (16, 4), (29, 16)], w), P(d, [(7, 17), (25, 17), (25, 28), (19, 28), (19, 21), (13, 21), (13, 28), (7, 28)], w)))
icon('gust', lambda d: (L(d, [(4, 11), (20, 11), (24, 8), (21, 5), (18, 7)], w, 2.6), L(d, [(4, 17), (27, 17)], w, 2.6), L(d, [(4, 23), (17, 23), (21, 26), (18, 29), (15, 27)], w, 2.6)))
icon('regrow', lambda d: (L(d, [(16, 29), (16, 14)], w, 2.6), P(d, [(16, 16), (5, 13), (6, 5), (14, 8)], w), P(d, [(16, 13), (27, 9), (26, 2), (18, 5)], w)))
icon('toast', lambda d: (P(d, [(4, 15), (28, 15), (24, 23), (8, 23)], w), L(d, [(11, 11), (12, 8), (10, 5)], w, 2), L(d, [(17, 11), (18, 8), (16, 5)], w, 2), L(d, [(23, 11), (24, 8), (22, 5)], w, 2), R(d, 6, 25, 26, 28, w)))
icon('unknown', lambda d: (d.arc([10 * S, 4 * S, 23 * S, 17 * S], 180, 90, fill=w, width=int(3.4 * S)), L(d, [(16.5, 16), (16.5, 20)], w, 3.4), E(d, 16.5, 26, 2.2, 2.2, w)))
icon('wall', lambda d: (P(d, [(3, 24), (12, 27), (12, 13), (3, 10)], w), P(d, [(14, 27), (29, 20), (29, 6), (14, 13)], w)))
icon('pull', lambda d: (E(d, 9, 23, 4.5, 4.5, w), L(d, [(12, 20), (23, 9)], w, 2.4), P(d, [(17, 5), (28, 4), (27, 15)], w)))
icon('roof', lambda d: (P(d, [(2, 18), (16, 6), (30, 18), (26, 20), (16, 12), (6, 20)], w), L(d, [(8, 22), (8, 28), (24, 28), (24, 22)], w, 1.6)))
icon('door', lambda d: (P(d, [(8, 4), (24, 4), (24, 29), (8, 29)], w), E(d, 20, 17, 1.6, 1.6, '#345')))
icon('window', lambda d: (R(d, 5, 5, 15, 15, w), R(d, 17, 5, 27, 15, w), R(d, 5, 17, 15, 27, w), R(d, 17, 17, 27, 27, w)))
icon('hearth', lambda d: (P(d, [(4, 6), (28, 6), (28, 28), (23, 28), (23, 13), (9, 13), (9, 28), (4, 28)], w), P(d, [(16, 15), (20, 22), (18, 28), (13, 28), (12, 22)], w)))
icon('cauldron', lambda d: (d.pieslice([5 * S, 4 * S, 27 * S, 28 * S], 0, 180, fill=w), R(d, 3, 12, 29, 15, w), E(d, 12, 8, 2, 2, w), E(d, 19, 5, 2.6, 2.6, w), L(d, [(9, 25), (7, 30)], w, 2.4), L(d, [(23, 25), (25, 30)], w, 2.4)))
icon('remove', lambda d: (L(d, [(7, 7), (25, 25)], w, 4), L(d, [(25, 7), (7, 25)], w, 4)))
icon('check', lambda d: L(d, [(6, 17), (13, 25), (27, 7)], w, 4.4))
icon('bag', lambda d: (P(d, [(6, 12), (26, 12), (28, 28), (4, 28)], w), d.arc([10 * S, 4 * S, 22 * S, 20 * S], 180, 360, fill=w, width=int(2.6 * S))))
icon('photo', lambda d: (P(d, [(3, 11), (9, 11), (12, 6), (20, 6), (23, 11), (29, 11), (29, 26), (3, 26)], w), d.ellipse([10.5 * S, 12.5 * S, 21.5 * S, 23.5 * S], fill=(0, 0, 0, 0)), d.ellipse([13 * S, 15 * S, 19 * S, 21 * S], fill=w)))
icon('book', lambda d: (P(d, [(3, 7), (15, 10), (15, 28), (3, 24)], w), P(d, [(29, 7), (17, 10), (17, 28), (29, 24)], w)))
icon('star', lambda d: P(d, [(16 + math.cos(-math.pi / 2 + i * math.pi / 5) * (13 if i % 2 == 0 else 5.6), 17 + math.sin(-math.pi / 2 + i * math.pi / 5) * (13 if i % 2 == 0 else 5.6)) for i in range(10)], w))
icon('hammer', lambda d: (L(d, [(8, 28), (19, 13)], w, 3.4), P(d, [(10, 9), (18, 3), (28, 11), (23, 17)], w)))
icon('menu', lambda d: [R(d, 6, y, 26, y + 4, w) for y in (6, 14, 22)])
icon('pen', lambda d: (P(d, [(5, 28), (7, 20), (22, 4), (28, 10), (13, 25)], w)))
icon('eraser', lambda d: (P(d, [(3, 21), (16, 6), (28, 13), (17, 28), (9, 28)], w)))
icon('text', lambda d: (R(d, 6, 5, 26, 9, w), R(d, 14, 5, 18, 28, w)))
icon('sun', lambda d: (E(d, 16, 16, 7, 7, w), [L(d, [(16 + math.cos(a) * 10, 16 + math.sin(a) * 10), (16 + math.cos(a) * 14, 16 + math.sin(a) * 14)], w, 2.4) for a in [i * math.pi / 4 for i in range(8)]]))
def moon(d): E(d, 16, 16, 11, 11, w); E(d, 21, 13, 9.5, 9.5, (0, 0, 0, 0))
icon('moon', moon)
icon('left', lambda d: P(d, [(22, 5), (22, 27), (7, 16)], w)); icon('right', lambda d: P(d, [(10, 5), (10, 27), (25, 16)], w))
# the leather notebook, open
W, H = 980, 640; im = Image.new('RGB', (W, H)); y, x = np.mgrid[0:H, 0:W]
def big(c): return np.array(Image.fromarray((noise(256, c) * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)) / 255.
a = ramp(big([8, 32, 64, 128]), [(58, 32, 22), (92, 54, 34), (116, 72, 46)]); al = Image.new('L', (W, H)); ImageDraw.Draw(al).rounded_rectangle([0, 0, W - 1, H - 1], 34, fill=255)
st = Image.new('L', (W, H)); q = ImageDraw.Draw(st)
for t in range(26, W - 26, 16): q.line([t, 11, t + 9, 11], fill=255, width=2); q.line([t, H - 12, t + 9, H - 12], fill=255, width=2)
for t in range(30, H - 30, 16): q.line([11, t, 11, t + 9], fill=255, width=2); q.line([W - 12, t, W - 12, t + 9], fill=255, width=2)
a[np.array(st) > 0] = (206, 170, 116); pg = Image.new('L', (W, H)); q = ImageDraw.Draw(pg); q.rounded_rectangle([26, 24, 488, H - 25], 10, fill=255); q.rounded_rectangle([492, 24, W - 27, H - 25], 10, fill=255)
paper = ramp(big([4, 16, 64, 128]), [(206, 184, 142), (228, 210, 170), (240, 226, 190)]); paper *= (1 - .32 * np.exp(-np.abs(x - 490) / 26.))[..., None]; e = np.minimum(np.minimum(x - 24, W - 26 - x), np.minimum(y - 22, H - 24 - y)); paper *= (1 - .2 * np.exp(-np.clip(e, 0, 99) / 12.))[..., None]; m = np.array(pg) > 0; a[m] = paper[m]
im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)); im.putalpha(al); im.save(f'{G}/ui/notebook.png')
# app icon
im = Image.new('RGBA', (256, 256)); d = ImageDraw.Draw(im); d.rounded_rectangle([8, 8, 248, 248], 54, fill='#1c2648', outline='#c4d4ec', width=5); d.ellipse([120, 34, 216, 130], fill='#e8e0b8'); d.polygon([(20, 236), (70, 120), (104, 176), (134, 134), (204, 236)], fill='#24463c'); d.line([(70, 230), (150, 84)], fill='#8a5a38', width=13); d.polygon([(150, 38), (174, 72), (156, 104), (130, 76)], fill='#6cf4d8'); im.save(f'{G}/ui/icon.png')

# ---------- the wizard: faces, staff parts, creator icons ----------
def face(name, fn, n=48):
    im = Image.new('RGBA', (32 * S, 32 * S)); fn(ImageDraw.Draw(im)); im = im.resize((n, n), Image.BOX); a = np.array(im); a[..., 3] = np.where(a[..., 3] > 120, 255, 0); Image.fromarray(a).save(f'{G}/textures/{name}.png')
K = '#1c1418'; WH = '#f2eee2'
def lash(d, pts, w=1.8): L(d, pts, K, w)
# each eye: the white and lines, then the coloured part on its own so any colour works
EYES = [
 (lambda d: (E(d, 16, 16, 11, 8, K), E(d, 16, 16.6, 9.6, 6.6, WH)), (16, 16.6, 5.2)),
 (lambda d: (E(d, 16, 16, 11, 11, K), E(d, 16, 16, 9.6, 9.6, WH)), (16, 16, 6)),
 (lambda d: (P(d, [(3, 17), (10, 10), (22, 9), (29, 14), (22, 22), (10, 22)], K), P(d, [(6, 17), (11, 12), (21, 11), (26, 15), (21, 20), (11, 20)], WH)), (17, 15.6, 4.6)),
 (lambda d: (P(d, [(4, 12), (28, 14), (24, 23), (9, 23)], K), P(d, [(7, 15), (25, 16), (22, 21), (10, 21)], WH), L(d, [(3, 12), (29, 14)], K, 3)), (16, 17.6, 3.8)),
 (lambda d: (E(d, 16, 17, 10, 9, K), E(d, 16, 17.6, 8.6, 7.6, WH), lash(d, [(6, 12), (2, 7)]), lash(d, [(10, 9), (8, 4)]), lash(d, [(16, 8), (16, 3)])), (16, 17.6, 5.6)),
 (lambda d: (d.arc([6 * S, 10 * S, 26 * S, 28 * S], 190, 350, fill=K, width=int(2.6 * S))), None),
 (lambda d: (E(d, 16, 16, 5.4, 6.6, K), E(d, 14, 13.6, 1.8, 2, WH)), None),
 (lambda d: (E(d, 16, 16, 12, 10, K), E(d, 16, 16, 10.6, 8.6, '#d8c8c0'), L(d, [(6, 21), (11, 25), (20, 25), (26, 21)], '#8a6a70', 1.4)), (16, 16, 3.4))]
for i, (f, ir) in enumerate(EYES):
    face(f'eye{i}', f)
    def iris(d, ir=ir):
        if ir: x, y, r = ir; E(d, x, y, r, r, '#ffffff'); E(d, x, y, r * .8, r * .8, '#c8c8c8'); E(d, x, y, r * .48, r * .48, K); E(d, x - r * .4, y - r * .45, r * .26, r * .26, '#ffffff')
    face(f'iris{i}', iris)
BROWS = [lambda d: P(d, [(3, 17), (14, 12), (29, 15), (28, 18), (14, 16), (4, 20)], w), lambda d: P(d, [(2, 18), (13, 9), (29, 14), (29, 20), (14, 17), (4, 23)], w), lambda d: L(d, [(4, 17), (28, 15)], w, 2), lambda d: P(d, [(3, 10), (28, 17), (29, 22), (3, 16)], w),
 lambda d: (P(d, [(2, 20), (8, 11), (24, 11), (30, 17), (24, 20), (9, 21)], w), [L(d, [(x, 14), (x + 3, 7)], w, 2) for x in (6, 12, 18, 24)]), lambda d: d.arc([4 * S, 10 * S, 28 * S, 32 * S], 200, 340, fill=w, width=int(2.4 * S))]
for i, f in enumerate(BROWS): face(f'brow{i}', f)
RD = '#8a3a3c'
MOUTHS = [lambda d: d.arc([6 * S, 2 * S, 26 * S, 21 * S], 25, 155, fill=K, width=int(2 * S)), lambda d: L(d, [(8, 16), (24, 16)], K, 2), lambda d: (d.pieslice([5 * S, 3 * S, 27 * S, 27 * S], 0, 180, fill=K), R(d, 7, 15, 25, 18, WH), E(d, 16, 24, 5, 2.4, '#b0484c')), lambda d: d.arc([7 * S, 14 * S, 25 * S, 32 * S], 205, 335, fill=K, width=int(2 * S)),
 lambda d: L(d, [(8, 17), (18, 17), (25, 12)], K, 2.2), lambda d: (E(d, 16, 16, 5, 6, K), E(d, 16, 18, 3.2, 3, RD)), lambda d: (P(d, [(6, 15), (12, 12), (16, 13.6), (20, 12), (26, 15), (16, 21)], RD), L(d, [(6, 15), (16, 16), (26, 15)], K, 1.1)), lambda d: (R(d, 6, 12, 26, 20, K), [R(d, 7.4 + i * 3, 13, 9.6 + i * 3, 19, WH) for i in range(6)])]
for i, f in enumerate(MOUTHS): face(f'mouth{i}', f)
MARKS = [lambda d: [E(d, x, y, 1.1, 1.1, '#9a5c40') for x, y in ((5, 15), (8, 18), (11, 15), (21, 15), (24, 18), (27, 15), (14, 17), (18, 17))], lambda d: (L(d, [(22, 3), (25, 28)], '#a8524c', 2), [L(d, [(21, y), (27, y - 1)], '#a8524c', 1.2) for y in (9, 15, 21)]),
 lambda d: (E(d, 5, 17, 4.5, 3.6, '#e08a80'), E(d, 27, 17, 4.5, 3.6, '#e08a80')), lambda d: E(d, 25, 22, 1.7, 1.7, '#3a2420'), lambda d: P(d, [(16, 1), (18, 6), (23, 6), (19, 9), (21, 14), (16, 11), (11, 14), (13, 9), (9, 6), (14, 6)], '#e8c050')]
for i, f in enumerate(MARKS): face(f'mark{i}', f, 64)
def feather(d): P(d, [(6, 29), (9, 14), (20, 3), (27, 3), (26, 12), (14, 24)], '#5a78a8'); P(d, [(9, 14), (20, 3), (26, 3), (12, 20)], '#8cb0d8'); L(d, [(4, 31), (26, 4)], '#e8e4d8', 1.2)
def shell(d): d.pieslice([3 * S, 4 * S, 29 * S, 34 * S], 180, 360, fill='#e8b8a0'); [L(d, [(16, 20), (16 + math.cos(a) * 12, 19 + math.sin(a) * 13)], '#b87c6c', 1.2) for a in [math.pi + i * math.pi / 6 for i in range(1, 6)]]; P(d, [(11, 19), (21, 19), (19, 25), (13, 25)], '#d89c88')
def antler(d): L(d, [(8, 30), (11, 18), (20, 10), (22, 2)], '#c8a878', 3.4); L(d, [(11, 18), (4, 10)], '#c8a878', 2.6); L(d, [(15, 14), (14, 5)], '#dcc090', 2.4); L(d, [(19, 11), (28, 8)], '#c8a878', 2.4)
def crystal(d): P(d, [(10, 30), (6, 15), (13, 3), (19, 14), (18, 30)], '#b06cf0'); P(d, [(10, 30), (6, 15), (13, 3), (12, 16)], '#dcb0ff'); P(d, [(18, 30), (20, 19), (25, 12), (28, 21), (25, 30)], '#8a48d0')
def bell(d): P(d, [(5, 25), (9, 20), (10, 10), (16, 5), (22, 10), (23, 20), (27, 25)], '#c89a34'); P(d, [(9, 20), (10, 10), (16, 5), (13, 20)], '#f0cc68'); E(d, 16, 27, 3, 2.6, '#7a5a20'); E(d, 16, 4, 2.4, 2.4, '#c89a34')
def oldkey(d): d.arc([4 * S, 3 * S, 18 * S, 17 * S], 0, 360, fill='#a8a8b4', width=3 * S); L(d, [(15, 15), (28, 28)], '#a8a8b4', 3); L(d, [(23, 23), (27, 19)], '#a8a8b4', 2.6); L(d, [(27, 27), (31, 23)], '#a8a8b4', 2.6)
def skull(d): E(d, 13, 13, 10, 9.6, '#e4d8bc'); P(d, [(18, 9), (31, 21), (14, 22)], '#e4d8bc'); E(d, 13, 13, 3.6, 3.8, '#2a2026'); L(d, [(15, 20), (29, 21)], '#2a2026', 1)
def ribbon(d): P(d, [(16, 13), (3, 5), (3, 19)], '#c83c50'); P(d, [(16, 13), (29, 5), (29, 19)], '#e05a6c'); P(d, [(14, 13), (8, 30), (13, 27), (16, 14)], '#c83c50'); P(d, [(18, 13), (24, 30), (19, 27), (16, 14)], '#e05a6c'); E(d, 16, 13, 3.4, 3.4, '#f08090')
def ring(d): d.arc([5 * S, 8 * S, 27 * S, 30 * S], 0, 360, fill='#e0b040', width=int(3.4 * S)); P(d, [(11, 7), (16, 1), (21, 7), (16, 12)], '#58e0c0')
def thorn(d): P(d, [(4, 29), (9, 16), (20, 7), (30, 3), (20, 17), (12, 28)], '#4a3440'); P(d, [(4, 29), (9, 16), (20, 7), (30, 3), (12, 20)], '#7a5868')
def eyeball(d): E(d, 16, 16, 12, 12, '#ece4d4'); E(d, 17, 16, 6.4, 6.4, '#4a9a5c'); E(d, 17, 16, 3, 3.4, '#140c10'); E(d, 14.6, 13, 1.7, 1.7, '#ffffff'); L(d, [(5, 14), (9, 15)], '#c04848', .8); L(d, [(7, 21), (11, 20)], '#c04848', .8)
def star(d): P(d, [(16 + math.cos(-math.pi / 2 + i * math.pi / 5) * (14 if i % 2 == 0 else 6), 17 + math.sin(-math.pi / 2 + i * math.pi / 5) * (14 if i % 2 == 0 else 6)) for i in range(10)], '#f4d45c'); P(d, [(16, 3), (19, 12), (16, 17), (13, 12)], '#fff4b8')
for n, f in dict(feather=feather, shell=shell, antler=antler, crystal=crystal, bell=bell, oldkey=oldkey, skull=skull, ribbon=ribbon, ring=ring, thorn=thorn, eyeball=eyeball, star=star).items(): item(n, f)
icon('c_face', lambda d: (E(d, 16, 16, 11, 13, w)))
icon('c_eyes', lambda d: (P(d, [(2, 16), (10, 8), (22, 8), (30, 16), (22, 24), (10, 24)], w), E(d, 16, 16, 5, 5, '#224')))
icon('c_mouth', lambda d: d.pieslice([4 * S, 1 * S, 28 * S, 27 * S], 0, 180, fill=w))
icon('c_hair', lambda d: (d.pieslice([5 * S, 4 * S, 27 * S, 30 * S], 180, 360, fill=w), P(d, [(5, 16), (10, 16), (8, 29), (4, 27)], w), P(d, [(27, 16), (22, 16), (24, 29), (28, 27)], w)))
icon('c_beard', lambda d: (P(d, [(5, 9), (11, 13), (21, 13), (27, 9), (24, 22), (16, 31), (8, 22)], w)))
icon('c_hat', lambda d: (P(d, [(8, 22), (17, 2), (24, 22)], w), E(d, 16, 24, 14, 4, w)))
icon('c_body', lambda d: (E(d, 16, 6, 4.6, 4.6, w), P(d, [(11, 12), (21, 12), (26, 29), (6, 29)], w)))
icon('c_brush', lambda d: (L(d, [(28, 3), (15, 17)], w, 3.6), P(d, [(11, 15), (17, 21), (11, 28), (3, 29), (6, 22)], w)))
icon('c_staff', lambda d: (L(d, [(9, 30), (19, 11)], w, 3), d.arc([14 * S, 1 * S, 27 * S, 14 * S], 0, 360, fill=w, width=int(2.4 * S))))
icon('c_parts', lambda d: (P(d, [(16, 2), (19, 11), (28, 11), (21, 17), (24, 27), (16, 21), (8, 27), (11, 17), (4, 11), (13, 11)], w)))
icon('c_energy', lambda d: P(d, [(18, 1), (6, 18), (14, 18), (11, 31), (26, 12), (17, 12)], w))
icon('c_dice', lambda d: (d.rounded_rectangle([5 * S, 5 * S, 27 * S, 27 * S], 5 * S, fill=w), [E(d, x, y, 2.3, 2.3, '#335') for x, y in ((11, 11), (21, 11), (16, 16), (11, 21), (21, 21))]))
v = noise(N, [16, 32]) * .5 + .5 * (((X + Y) % 4 < 2) * .5 + ((X - Y) % 4 < 2) * .5)
save(ramp(v, [(196, 192, 198), (228, 226, 230), (250, 250, 250)]), 'cloth')
save(ramp(noise(N, [16, 32, 64]), [(226, 214, 208), (244, 238, 234), (255, 252, 250)]), 'skin')
v = np.repeat(noise(N, [16, 32, 64])[:1], N, 0) * .75 + noise(N, [8, 16]) * .25
save(ramp(v, [(150, 146, 150), (208, 204, 206), (252, 250, 250)]), 'hair')
# ---------- JC's plants and beasts, and the second batch of recipes ----------
def blueapple(d): E(d, 12, 19, 9, 9.6, '#2450d0'); E(d, 20, 19, 9, 9.6, '#2f62ea'); E(d, 11, 15, 2.6, 3.4, '#a8c4ff'); L(d, [(16, 11), (18, 3)], '#6a4a32', 1.8); P(d, [(18, 6), (26, 2), (28, 7), (21, 10)], '#5a9a5a')
def shadowberry(d): L(d, [(10, 16), (17, 4), (22, 15)], '#7a8a5a', 1.6); P(d, [(17, 4), (27, 2), (23, 10)], '#8a9a68'); P(d, [(17, 5), (7, 4), (12, 10)], '#6c7c50'); [E(d, x, y, 5.6, 5.6, '#000000') for x, y in ((9, 19), (22, 18), (16, 25))]
def jar(c, c2):
    def f(d): d.rounded_rectangle([6 * S, 9 * S, 26 * S, 29 * S], 3 * S, fill='#c4d6dc'); d.rounded_rectangle([7.5 * S, 13 * S, 24.5 * S, 27.5 * S], 2 * S, fill=c); R(d, 9, 15, 12, 25, c2); R(d, 7, 4, 25, 10, '#a87a4c')
    return f
def bowl(c, *bits):
    def f(d):
        d.pieslice([3 * S, 3 * S, 29 * S, 29 * S], 0, 180, fill='#8a5a3a'); E(d, 16, 16, 13, 4.6, '#a87048'); E(d, 16, 16, 11, 3.5, c)
        for x, y, q in bits: E(d, x, y, 2.4, 1.6, q)
        L(d, [(12, 9), (13, 6), (11, 3)], '#e8e8e8', 1); L(d, [(19, 9), (20, 6), (18, 3)], '#e8e8e8', 1)
    return f
def skewer(d): L(d, [(4, 28), (28, 4)], '#c8a878', 1.8); [E(d, x, 32 - x, 4, 4, c) for x, c in ((9, '#c23456'), (15, '#a4623c'), (21, '#c23456'))]; E(d, 14, 16, 1.4, 1, '#dca880')
def pie(d): P(d, [(3, 20), (24, 8), (30, 18), (12, 28)], '#c88a48'); P(d, [(5, 20), (23, 10), (27, 17), (12, 25)], '#2f62ea'); [L(d, p, '#e8b46c', 1.8) for p in ([(8, 18), (17, 23)], [(14, 15), (23, 20)], [(12, 24), (18, 12)], [(19, 22), (24, 11)])]; L(d, [(24, 8), (30, 18)], '#e8b46c', 3)
def flask(c, c2, leaf):
    def f(d): bottle(c, c2)(d); P(d, [(12, 3), (20, 3), (20, 7), (12, 7)], leaf)
    return f
def glowjar(d): pot(d); [(L(d, [(x, 9), (x, y)], '#c8e8e0', 1.6), E(d, x, y, 4, 2.8, '#6cf4d8')) for x, y in ((10, 5), (17, 3), (23, 6))]
def firebowl(d): P(d, [(4, 15), (28, 15), (22, 25), (10, 25)], '#ae6446'); P(d, [(12, 25), (20, 25), (23, 30), (9, 30)], '#8a4e36'); P(d, [(8, 15), (11, 6), (15, 9), (17, 1), (21, 8), (25, 15)], '#ee7a24'); P(d, [(12, 15), (16, 7), (20, 15)], '#ffe28a')
def barrel(d): P(d, [(8, 3), (24, 3), (28, 16), (24, 30), (8, 30), (4, 16)], '#9a683e'); [L(d, [(x, 3), (x2, 16), (x, 30)], '#74492c', 1) for x, x2 in ((12, 11), (20, 21))]; [L(d, [(6, y), (26, y)], '#7c7c88', 2.2) for y in (9, 23)]
def bench(d): R(d, 2, 12, 30, 18, '#b07a4a'); R(d, 2, 17, 30, 20, '#74492c'); [L(d, [(x, 19), (x - 3, 28)], '#74492c', 2.6) for x in (9, 26)]
def stoneseat(d): P(d, [(7, 3), (25, 4), (26, 18), (6, 18)], '#94959a'); P(d, [(3, 17), (29, 17), (28, 30), (4, 30)], '#7e8088'); P(d, [(3, 17), (29, 17), (26, 21), (6, 21)], '#b0b0b0')
def statue(d): R(d, 7, 9, 12, 29, '#8c8d94'); R(d, 20, 9, 25, 29, '#7c7d86'); P(d, [(5, 3), (27, 4), (27, 10), (5, 9)], '#b0b0b0'); E(d, 16, 16, 3, 3, '#ece2ca'); R(d, 11, 21, 21, 29, '#6c6d76')
def bed(d): P(d, [(2, 14), (12, 8), (30, 18), (20, 27)], '#c8b46c'); P(d, [(9, 18), (18, 12), (30, 18), (20, 27)], '#8a3040'); P(d, [(5, 14), (12, 10), (16, 12), (9, 17)], '#f0ece0'); L(d, [(2, 9), (2, 20)], '#74492c', 2.6); L(d, [(20, 25), (20, 31)], '#74492c', 2.4)
def bluerug(d): P(d, [(6, 8), (30, 12), (25, 25), (2, 21)], '#2c4a9a'); P(d, [(9, 11), (25, 14), (22, 22), (6, 19)], '#d8d4c0'); P(d, [(12, 13), (22, 15), (20, 20), (10, 18)], '#4a78d8')
def moonlamp(d): L(d, [(9, 29), (9, 7), (14, 3), (20, 6)], '#6a6c80', 2.4); R(d, 4, 27, 14, 30, '#6a6c80'); P(d, [(17, 6), (24, 6), (29, 19), (13, 19)], '#aab0ff'); P(d, [(19, 8), (22, 8), (24, 16), (18, 16)], '#eceeff')
def torch2(c, c2):
    def f(d): torch(d); P(d, [(10, 13), (14, 7), (15, 1), (20, 7), (22, 13), (16, 17)], c); P(d, [(13, 13), (16, 7), (19, 13), (16, 16)], c2)
    return f
def perch(d): L(d, [(16, 9), (16, 30)], '#7a5236', 3); L(d, [(4, 9), (28, 8)], '#a87a4c', 3.2); L(d, [(9, 30), (23, 30)], '#7a5236', 2.6)
for n, f in dict(blueapple=blueapple, shadowberry=shadowberry, jam=jar('#a82444', '#e06a84'), broth=bowl('#a88458', (11, 15, '#dca880'), (20, 16.5, '#c89468')), skewer=skewer, moonstew=bowl('#8088e0', (12, 15, '#d8dcff'), (20, 17, '#d23858')), nightstew=bowl('#2c8c80', (12, 15, '#a0fce4'), (20, 17, '#d23858')), punch=flask('#e0a83c', '#fff0b0', '#c88cff'), pie=pie, cider=flask('#3c6cf0', '#a8c4ff', '#a87a4c'), shade=flask('#0a080e', '#3c3448', '#6c7c50'), glowjar=glowjar, firebowl=firebowl, barrel=barrel, bench=bench, stoneseat=stoneseat, statue=statue, bed=bed, bluerug=bluerug, moonlamp=moonlamp, redtorch=torch2('#d82018', '#ff8a7a'), bluetorch=torch2('#2c6cf0', '#b0dcff'), perch=perch, greenpaint=paint('#4aa03c'), blackpaint=paint('#1c1a22'), whitepaint=paint('#f4f0e4')).items(): item(n, f)
a = np.array(Image.open(f'{G}/textures/flame.png')).astype(float); v = a[..., :3].mean(-1); v = np.where(v > 200, 255, np.where(v > 140, 205, 150)); a[..., :3] = v[..., None]; Image.fromarray(a.astype(np.uint8)).save(f'{G}/textures/flame_pale.png')
v = noise(N, [8, 16, 32]); a = ramp(v, [(196, 122, 112), (226, 156, 142), (240, 178, 160)]); mud = noise(N, [4, 16, 32])[..., None]; save(np.where(mud > .7, a * .55, a), 'pighide')
v = np.repeat(noise(N, [32, 64])[:8], 8, 0) * .6 + noise(N, [8, 32]) * .25 + .15 * (Y % 16) / 16; save(ramp(v, [(38, 24, 18), (74, 48, 34), (112, 76, 52), (142, 102, 72)]), 'fur')
sw = noise(N, [4, 8]); v = .5 + .5 * np.sin(sw * 14); a = ramp(v, [(150, 150, 150), (205, 205, 205), (235, 235, 235)]); hi = noise(N, [8, 16]); save(np.where(hi[..., None] > .86, 255, a), 'goo')
im = Image.new('RGBA', (32, 32)); d = ImageDraw.Draw(im); d.ellipse([1, 1, 30, 30], fill=(214, 236, 255, 255)); [d.line([(16, 31), (x, 2)], fill=(140, 176, 224, 255)) for x in (4, 11, 21, 28)]; d.arc([1, 1, 30, 30], 0, 360, fill=(255, 255, 255, 255), width=2)
q = np.array(im); q[(X[:32, :32] * 3 + Y[:32, :32]) % 5 == 0, 3] = 0; Image.fromarray(q).save(f'{G}/textures/fwing.png')
print('ok')
im = Image.new('RGBA', (16, 16)); d = ImageDraw.Draw(im); d.ellipse([2, 4, 13, 15], fill=(215, 215, 215, 255)); d.polygon([(7, 0), (3, 7), (12, 7)], fill=(215, 215, 215, 255)); d.rectangle([5, 7, 6, 9], fill=(255, 255, 255, 255)); im.save(f'{G}/textures/drop.png')

# ---------- biomes (added last, so everything above stays exactly as it was) ----------
rng = np.random.default_rng(27); random.seed(27)
save(ramp(noise(N, [4, 8, 32]), [(140, 158, 190), (176, 191, 213), (208, 217, 230)]), 'snow')
v = noise(N, [2, 4, 16]); crack = np.abs(noise(N, [3, 6, 12]) - .5) < .012
a = ramp(v, [(96, 150, 184), (140, 188, 212), (196, 226, 238)]); a[crack] = (236, 248, 252); save(a, 'ice')
b = noise(N, [16, 32]) * .4 + .6 * np.abs(np.sin(X / N * math.pi * 6 + 1.5 * noise(N, [4, 8])))
save(ramp(b, [(48, 20, 14), (104, 48, 32), (150, 78, 52)]), 'redbark')
leaf('leaf_jungle', [(20, 58, 26), (40, 98, 36), (88, 146, 52)], 170)
save(ramp(noise(N, [4, 8, 16]), [(44, 92, 46), (70, 124, 56), (110, 152, 74)]), 'leaf_pad')
# strips: v runs from the stem (0) to the tip (1)
im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im)
for y in range(0, 64, 5):
    c = random.choice([(48, 98, 40), (70, 122, 46), (96, 140, 58)])
    for s in (-1, 1): d.polygon([(32, y), (32, y + 4), (32 + s * 31, min(63, y + 13)), (32 + s * 31, min(63, y + 11))], fill=c + (255,))
d.line([32, 0, 32, 63], fill=(116, 126, 66, 255), width=3); im.save(f'{G}/textures/frond.png')
im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im); d.rectangle([2, 0, 61, 63], fill=(46, 104, 44, 255))
for y in range(0, 64, 7): d.line([32, y, 2, min(63, y + 10)], fill=(74, 134, 58, 255), width=2); d.line([32, y, 61, min(63, y + 10)], fill=(34, 84, 38, 255), width=2)
d.line([32, 0, 32, 63], fill=(140, 172, 92, 255), width=3); im.save(f'{G}/textures/broadleaf.png')
im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im)
for k in range(22):
    x = random.randint(2, 61); h = random.randint(26, 63); c = random.choice([(74, 92, 50), (96, 110, 60), (120, 128, 76)]); d.line([(x, 0), (x + random.randint(-3, 3), h // 2), (x + random.randint(-4, 4), h)], fill=c + (255,), width=3)
im.save(f'{G}/textures/moss.png')
im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im)
for x0 in (18, 46):
    pts = [(x0 + math.sin(y / 64 * math.tau) * 6, y) for y in range(0, 66, 2)]; d.line(pts, fill=(66, 84, 34, 255), width=4)
    for i in range(0, 32, 4):
        x, y = pts[i]
        for s in (-1, 1): d.polygon([(x, y), (x + s * 13, y - 5), (x + s * 11, y + 3)], fill=random.choice([(86, 106, 40, 255), (110, 124, 50, 255)]))
im.save(f'{G}/textures/kelp.png')
def beans(col, hi, seam):
    def f(d):
        for x, y, t in ((11, 11, .5), (21, 17, -.6), (12, 23, .1)):
            pts = [(x + math.cos(a) * 6.4 * math.cos(t) - math.sin(a) * 4.4 * math.sin(t), y + math.cos(a) * 6.4 * math.sin(t) + math.sin(a) * 4.4 * math.cos(t)) for a in np.linspace(0, math.tau, 20)]
            P(d, pts, col); E(d, x - 1.6, y - 1.8, 2, 1.1, hi); L(d, [(x - 4 * math.cos(t), y - 4 * math.sin(t) + 1), (x + 4 * math.cos(t), y + 4 * math.sin(t) + 1)], seam, 1)
    return f
for n, c in (('coffeebean', ('#6a3c20', '#a06a40', '#2e1810')), ('cocoabean', ('#8c4a2c', '#c07c50', '#54281a')), ('blackbean', ('#26222e', '#6a6478', '#d8d4e0')), ('redbean', ('#9a2420', '#dc6a58', '#54100e')), ('greenbean', ('#6cac3c', '#b4e07a', '#3a6a20'))): item(n, beans(*c))

# ---------- structures (added last, for the same reason) ----------
rng = np.random.default_rng(31); random.seed(31)
def brickwork(name, cols, mortar, bh=8, bw=16, moss=.0):
    a = np.zeros((N, N, 3)); n = noise(N, [8, 32, 64]); g = noise(N, [3, 6, 16])
    for y in range(N):
        for x in range(N):
            row = y // bh; xx = (x + (row % 2) * bw // 2) % N; h = random.Random(row * 91 + xx // bw * 7).random()
            c = np.array(mortar, float) if y % bh == 0 or xx % bw == 0 else np.array(cols[int(h * len(cols))], float) * (.82 + .36 * n[y, x])
            a[y, x] = c * .45 + np.array([58, 78, 40]) * .55 if g[y, x] < moss else c
    save(a, name)
brickwork('oldbrick', [(104, 50, 42), (122, 60, 48), (90, 42, 38), (134, 72, 56)], (92, 82, 76), moss=.24)
brickwork('icebrick', [(196, 212, 230), (210, 224, 238), (184, 204, 226)], (150, 176, 206), 16, 32)
brickwork('ashlar', [(126, 124, 110), (142, 138, 122), (112, 112, 102)], (70, 72, 62), 16, 32, moss=.36)
n = noise(N, [4, 16, 64]); ck = ((X // 16 + Y // 16) % 2)[..., None]
save((np.array([150, 146, 128]) * ck + np.array([88, 104, 98]) * (1 - ck)) * (.6 + .55 * n)[..., None], 'tiles')
g = noise(N, [2, 32]) * .4 + .6 * noise(N, [32, 64]); a = ramp(g, [(84, 82, 78), (122, 116, 106), (156, 148, 134)]); a[Y % 16 == 0] = (46, 42, 40); a[(X == 20) & (Y // 16 % 2 == 0) | (X == 50) & (Y // 16 % 2 == 1)] = (52, 48, 44); save(a, 'oldplanks')
save(ramp(noise(N, [3, 6, 32]), [(84, 46, 24), (116, 68, 36), (146, 92, 52)]), 'beanskin')
save(ramp(noise(N, [4, 16]), [(158, 28, 30), (188, 38, 36), (208, 58, 46)]), 'capred')
a = ramp(noise(N, [4, 16, 64]), [(172, 160, 132), (204, 194, 166), (222, 214, 190)]); a[(X % 21 == 0)] = (150, 138, 112); al = np.ones((N, N)); al[noise(N, [5, 9]) < .16] = 0; save(a, 'sail', al)
def panes(name, col, broken):
    im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im)
    for i in range(2):
        for j in range(2):
            x, y = i * 32, j * 32
            if random.random() > broken: d.rectangle([x, y, x + 31, y + 31], fill=col); d.line([x + 5, y + 24, x + 22, y + 6], fill=tuple(min(255, c + 36) for c in col[:3]) + (255,), width=2)
            else:
                for q in range(3): d.polygon([(x + random.choice([0, 31]), y + random.randint(0, 31)), (x + random.randint(4, 27), y + random.randint(4, 27)), (x + random.randint(0, 31), y + random.choice([0, 31]))], fill=col)
    for k in (0, 31, 32, 63): d.line([k, 0, k, 63], fill=(70, 72, 74, 255), width=2); d.line([0, k, 63, k], fill=(70, 72, 74, 255), width=2)
    im.save(f'{G}/textures/{name}.png')
panes('panes', (118, 142, 148, 255), .55); panes('panesold', (96, 120, 118, 255), .15)
im = Image.new('RGBA', (N, N)); d = ImageDraw.Draw(im)
for k in range(-64, 128, 8): d.line([k, 0, k + 64, 64], fill=(120, 96, 80, 255)); d.line([k + 64, 0, k, 64], fill=(106, 88, 78, 255))
d.rectangle([0, 0, 63, 2], fill=(110, 90, 80, 255)); im.save(f'{G}/textures/chain.png')
# a schoolroom board nobody wiped, and a wall carving. The pointed hat is the only hint
im = Image.new('RGB', (128, 64), (38, 58, 50)); d = ImageDraw.Draw(im); w = (176, 188, 178)
for q in range(40): x, y = random.randint(0, 127), random.randint(0, 63); d.line([x, y, x + random.randint(6, 30), y + random.randint(-2, 2)], fill=(48, 70, 62), width=3)
d.line([(14, 50), (24, 18), (34, 50)], fill=w, width=2); d.line([8, 50, 40, 50], fill=w, width=2); d.ellipse([17, 51, 31, 61], outline=w)
for k in range(8): a = k * math.tau / 8; d.line([24 + math.cos(a) * 5, 10 + math.sin(a) * 5, 24 + math.cos(a) * 8, 10 + math.sin(a) * 8], fill=w)
for y in (14, 22, 30): d.line([(56 + i * 4, y + random.randint(-2, 2)) for i in range(13)], fill=(120, 136, 126), width=1)
d.ellipse([84, 36, 100, 52], outline=(150, 164, 152)); d.line([104, 44, 118, 44], fill=(150, 164, 152)); im.save(f'{G}/textures/chalk.png')
im = Image.fromarray(np.clip(ramp(noise(N, [4, 8, 32]), [(98, 98, 88), (126, 124, 110), (146, 142, 126)]), 0, 255).astype(np.uint8)); d = ImageDraw.Draw(im); w = (66, 66, 58); l = (170, 166, 148)
for o, c in ((1, l), (0, w)):
    d.line([(20 + o, 26 + o), (32 + o, 4 + o), (44 + o, 26 + o), (20 + o, 26 + o)], fill=c, width=2); d.line([16 + o, 26 + o, 48 + o, 26 + o], fill=c, width=2); d.line([(26 + o, 30 + o), (22 + o, 60 + o), (42 + o, 60 + o), (38 + o, 30 + o)], fill=c, width=2); d.line([52 + o, 14 + o, 52 + o, 60 + o], fill=c, width=2)
    for k in range(5): d.line([4 + o, 34 + k * 6 + o, 14 + o, 38 + k * 5 + o], fill=c)
im.save(f'{G}/textures/carving.png')
im = Image.new('RGB', (N, N), (28, 26, 30)); d = ImageDraw.Draw(im)
for k in range(12):
    a = k * math.tau / 12; b = a + math.tau / 12 - .06; c = [(190, 120, 50), (150, 60, 50), (60, 96, 130), (200, 160, 70)][k % 4]; d.polygon([(32 + math.cos(a) * 14, 30 + math.sin(a) * 14), (32 + math.cos(a) * 44, 30 + math.sin(a) * 44), (32 + math.cos(b) * 44, 30 + math.sin(b) * 44), (32 + math.cos(b) * 14, 30 + math.sin(b) * 14)], fill=c)
d.polygon([(22, 32), (32, 12), (42, 32)], fill=(96, 70, 160)); d.rectangle([18, 32, 46, 34], fill=(140, 110, 200)); d.ellipse([26, 34, 38, 44], fill=(206, 170, 130)); d.polygon([(24, 45), (40, 45), (46, 63), (18, 63)], fill=(96, 70, 160)); im.save(f'{G}/textures/stain.png')
item('sand', lambda d: (P(d, [(2, 27), (9, 15), (16, 9), (23, 15), (30, 27)], '#d8c08a'), P(d, [(9, 15), (16, 9), (18, 18), (10, 24)], '#f0dcaa'), E(d, 21, 22, 1, 1, '#a88c5c'), E(d, 14, 24, 1, 1, '#a88c5c')))
item('jar', lambda d: (R(d, 8, 9, 24, 29, '#9cc4cc'), R(d, 10, 11, 22, 27, '#d2ecf0'), R(d, 11, 12, 13, 24, '#ffffff'), R(d, 7, 4, 25, 9, '#a87a4c'), R(d, 7, 4, 25, 6, '#c89a68')))
item('trunk', lambda d: (P(d, [(3, 13), (6, 7), (26, 7), (29, 13)], '#a0683c'), R(d, 3, 13, 29, 27, '#7e4e2c'), R(d, 3, 13, 29, 15, '#3c3440'), R(d, 7, 7, 10, 27, '#4c4450'), R(d, 22, 7, 25, 27, '#4c4450'), R(d, 14, 12, 18, 18, '#d8b45a')))
def jarshelf(d):
    R(d, 2, 3, 4, 30, '#74492c'); R(d, 28, 3, 30, 30, '#74492c')
    for y in (15, 28): R(d, 2, y, 30, y + 2, '#b07a4a')
    for y in (6, 19):
        for x, c in ((6, '#c23456'), (13, '#58b070'), (20, '#d8b45a')): R(d, x, y, x + 6, y + 9, '#c4e0e6'); R(d, x + 1, y + 4, x + 5, y + 8, c); R(d, x, y - 1, x + 6, y + 1, '#8a5a34')
item('jarshelf', jarshelf)
im = Image.open(f'{G}/textures/oldplanks.png').convert('RGB').rotate(90); d = ImageDraw.Draw(im); px = im.load()
for y in range(N):
    for x in range(N):
        if (x - 32) ** 2 + (y - 14) ** 2 < 90 and (x - 37) ** 2 + (y - 12) ** 2 > 72: px[x, y] = (16, 14, 18)
im.save(f'{G}/textures/moondoor.png')
# glass you can see through, smoke, and earth that melted
im = Image.new('RGBA', (N, N), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for x, c in ((3, 235), (4, 255), (9, 225), (35, 215), (36, 235), (52, 200)): d.line([x, 6, x, 58], fill=(c, 255, 255, 255))
for y in (0, 1, 2, 61, 62, 63): d.line([0, y, 63, y], fill=(206, 232, 236, 255))
for x in range(0, 64, 4):
    for y in range(3, 61, 4): d.point([x + (y // 4 % 2) * 2, y], fill=(190, 224, 230, 255))
im.save(f'{G}/textures/jarglass.png')
im = Image.new('RGBA', (N, N), (0, 0, 0, 0)); px = im.load(); f = noise(N, [4, 8, 16])
for y in range(N):
    for x in range(N):
        r = math.hypot(x - 31.5, y - 31.5) / 31.5 + (f[y][x] - .5) * .55
        if r < .8 and (r < .52 or (x + y) % 2 == 0): v = int(118 + f[y][x] * 70 - y * .5); px[x, y] = (v, v, v + 6, 255)
im.save(f'{G}/textures/smoke.png')
im = Image.fromarray(np.clip(ramp(noise(N, [4, 8, 32]), [(18, 14, 22), (34, 26, 40), (58, 46, 66)]), 0, 255).astype(np.uint8)); px = im.load(); q = random.Random(5); dots = [(q.uniform(0, 64), q.uniform(0, 64)) for _ in range(11)]
for y in range(N): # cracks run where two plates meet
    for x in range(N):
        s = sorted(math.hypot((x - a + 32) % 64 - 32, (y - b + 32) % 64 - 32) for a, b in dots)[:2]; e = s[1] - s[0] + ((x * 7 + y * 13) % 5) * .12
        if e < 3.4: px[x, y] = (255, 214, 120) if e < .8 else (255, 128, 40) if e < 1.9 else (150, 44, 26)
im.save(f'{G}/textures/ember.png')
im = Image.new('RGBA', (N, N), (0, 0, 0, 0)); px = im.load(); f = noise(N, [4, 8, 16, 32])
for y in range(N):
    for x in range(N):
        if f[y][x] > .30 + .45 * (1 - y / 63) + .5 * max(0, abs(x - 31.5) / 31.5 - .55): v = int(14 + f[y][x] * 26); px[x, y] = (v, v - 3, v + 2, 255)
im.save(f'{G}/textures/scorch.png')
# ---------- beasts of the other lands ----------
a = np.zeros((N, N, 3)); f = noise(N, [8, 32])
for y in range(N): # scales: rows of arcs, light on the lip
    for x in range(N):
        r = y // 8; u = (x + (4 if r % 2 else 0)) % 8 - 3.5; w = y % 8; e = math.hypot(u, w - 1) / 7.0; a[y, x] = (250 - 110 * e ** 2 + (16 if .5 < e < .72 else 0) - f[y][x] * 26,) * 3
save(a, 'scales')
v = noise(N, [4, 8, 32]); w = np.abs(np.sin(X * .28 + 2.4 * noise(N, [4, 8]))) ** 6; save(ramp(np.clip(v * .75 + w * .4, 0, 1), [(122, 14, 34), (186, 34, 52), (222, 74, 78), (246, 140, 124)]), 'flesh')
v = np.repeat(noise(N, [32, 64])[:8], 8, 0) * .6 + noise(N, [8, 32]) * .25 + .15 * (Y % 16) / 16; save(ramp(v, [(150, 164, 188), (196, 208, 224), (232, 238, 246), (252, 253, 255)]), 'whitefur')
def bowl_(c, c2):
    def f(d): d.pieslice([4 * S, 4 * S, 28 * S, 28 * S], 0, 180, fill='#7a5a44'); E(d, 16, 16, 12, 4, c); E(d, 12, 15, 2.2, 1.4, c2); E(d, 19, 17, 2.6, 1.3, c2); L(d, [(12, 9), (13, 6), (12, 3)], '#e8e8f0', 1); L(d, [(19, 9), (20, 6), (19, 3)], '#e8e8f0', 1)
    return f
def fish_(c, c2, eye='#101018'):
    def f(d): P(d, [(21, 16), (30, 8), (28, 16), (30, 25)], c2); E(d, 13, 16, 11, 6.5, c); d.pieslice([2 * S, 9.5 * S, 24 * S, 22.5 * S], 20, 160, fill=c2); P(d, [(11, 10), (18, 5), (19, 11)], c2); E(d, 7, 14.5, 1.5, 1.5, eye)
    return f
def scale_(c, c2, c3):
    def f(d): P(d, [(6, 6), (16, 3), (26, 6), (28, 17), (16, 30), (4, 17)], c); P(d, [(9, 9), (16, 6), (23, 9), (24, 16), (16, 25), (8, 16)], c2); L(d, [(11, 11), (16, 9), (20, 10)], c3, 1.6)
    return f
def tooth_(c, c2): return lambda d: (P(d, [(8, 5), (24, 5), (25, 12), (17, 30), (9, 14)], c), P(d, [(11, 8), (16, 7), (16, 24), (11, 14)], c2), P(d, [(7, 3), (25, 3), (25, 8), (7, 8)], '#b08870'))
def pelt_(c, c2, c3): return lambda d: (P(d, [(3, 6), (10, 9), (22, 9), (29, 6), (26, 16), (29, 27), (21, 23), (11, 23), (3, 27), (6, 16)], c), P(d, [(9, 11), (23, 11), (22, 21), (10, 21)], c2), [L(d, [(x, 12), (x - 1, 18)], c3, 1) for x in (12, 16, 20)])
def lock_(c, c2): return lambda d: [L(d, [(16 + k * .6, 5), (16 + k * 1.2, 14), (15 + k * 1.7, 22), (17 + k * 1.3, 29)], c if k % 2 else c2, 2.4) for k in range(-5, 6)] + [R(d, 10, 4, 22, 8, '#8a5a34')]
item('fairydust', lambda d: (P(d, [(9, 12), (23, 12), (27, 26), (21, 30), (11, 30), (5, 26)], '#8a68b8'), P(d, [(10, 6), (22, 6), (20, 13), (12, 13)], '#a98ad8'), R(d, 11, 11, 21, 13, '#e8c860'), [E(d, x, y, 1.6, 1.6, c) for x, y, c in ((12, 19, '#fff0b0'), (19, 22, '#c8fff0'), (14, 25, '#ffc8f0'), (21, 17, '#ffffff'), (8, 4, '#fff0b0'), (25, 6, '#c8fff0'))]))
item('crabclaw', lambda d: (L(d, [(5, 28), (11, 20)], '#c84a2c', 5), E(d, 16, 16, 7.5, 6.5, '#f0683c'), P(d, [(12, 12), (15, 3), (24, 2), (20, 10)], '#f0683c'), P(d, [(19, 17), (28, 13), (29, 5), (22, 10)], '#d8502c'), E(d, 14, 14, 2, 1.4, '#ffb088')))
item('livingbark', lambda d: (P(d, [(7, 4), (23, 3), (26, 28), (9, 30)], '#5e4432'), P(d, [(10, 6), (15, 5), (16, 28), (12, 28)], '#8a6648'), L(d, [(20, 6), (21, 26)], '#3e2c22', 1.4), L(d, [(18, 14), (25, 9)], '#6e5038', 1.6), E(d, 26, 8, 3.6, 2.4, '#6aa84a'), E(d, 23, 12, 2.6, 1.8, '#8cc860')))
item('blackmane', lock_('#1c1a26', '#3a3750')); item('trolltooth', tooth_('#c8b888', '#e8dcb4')); item('sharktooth', lambda d: (P(d, [(4, 8), (28, 8), (18, 30)], '#dfe6ee'), P(d, [(8, 10), (16, 10), (17, 25)], '#ffffff'), P(d, [(3, 4), (29, 4), (28, 10), (16, 13), (4, 10)], '#98a4b4')))
item('purplegoo', lambda d: (P(d, [(5, 14), (12, 6), (21, 7), (28, 15), (26, 23), (22, 22), (21, 30), (18, 24), (13, 25), (11, 30), (9, 23), (5, 22)], '#8a34d0'), E(d, 13, 13, 4, 3, '#c284ff'), E(d, 21, 17, 2, 2, '#b46cf4')))
item('beanquill', lambda d: (P(d, [(5, 28), (9, 16), (20, 6), (28, 3), (24, 12), (14, 23)], '#8c2c2c'), P(d, [(9, 22), (13, 16), (22, 8), (17, 17)], '#c45a4c'), L(d, [(5, 28), (3, 30)], '#4a1c1c', 1.4)))
item('yetifur', pelt_('#c8d4e4', '#f0f5fb', '#a8b8d0')); item('lure', lambda d: (L(d, [(4, 29), (6, 14), (14, 5), (20, 10)], '#5a464c', 2.4), E(d, 21, 18, 8, 8.6, '#ffb848'), E(d, 21, 18, 5, 5.6, '#fff0b4'), L(d, [(18, 26), (17, 31)], '#ffb848', 1), L(d, [(23, 26), (25, 31)], '#ffb848', 1)))
item('fish', fish_('#8ca8c4', '#5c7c9c')); item('grilledfish', lambda d: (fish_('#c4824a', '#8a5230')(d), [L(d, [(x, 11), (x - 2, 20)], '#5c3420', 1.4) for x in (10, 14, 18)]))
item('sunscale', scale_('#d07c1c', '#ffc040', '#fff4b8')); item('stormscale', scale_('#1c4458', '#3c7c8c', '#fff080')); item('brightscale', scale_('#c84488', '#50d8d0', '#fff4a8'))
item('nectar', lambda d: (P(d, [(16, 2), (25, 17), (24, 25), (16, 30), (8, 25), (7, 17)], '#d8324c'), P(d, [(15, 8), (18, 17), (15, 25), (11, 23), (11, 17)], '#ff8c78'), E(d, 20, 23, 1.6, 1.6, '#ffd0b8')))
item('ink', lambda d: (R(d, 12, 3, 20, 9, '#a87a4c'), P(d, [(11, 8), (21, 8), (27, 18), (25, 29), (7, 29), (5, 18)], '#b4c8d4'), P(d, [(7, 17), (25, 17), (24, 28), (8, 28)], '#1c1428'), P(d, [(9, 19), (13, 19), (12, 26), (9, 26)], '#4a3868')))
item('blobjelly', lambda d: (P(d, [(4, 26), (6, 14), (14, 8), (23, 10), (28, 19), (27, 27)], '#f0a4a4'), E(d, 13, 15, 4, 2.6, '#ffd8d4'), L(d, [(11, 23), (16, 21), (21, 23)], '#b86874', 1.6)))
item('crabsoup', bowl_('#e8804c', '#f8c8a0')); item('fishstew', bowl_('#7c9c8c', '#e8f0f0')); item('hotbeans', bowl_('#b02c1c', '#5c1c1c')); item('blobjam', lambda d: (R(d, 8, 9, 24, 29, '#f0a4b4'), R(d, 10, 12, 14, 26, '#ffd8e0'), R(d, 7, 4, 25, 9, '#c84c6c')))
item('sweetnectar', bottle('#f0445c', '#ffb0a0')); item('fairytea', bottle('#b48cff', '#e8d8ff')); item('barktea', bottle('#8a5c30', '#c89c60'))
item('gillcandy', lambda d: (P(d, [(2, 10), (10, 13), (10, 20), (2, 23)], '#ff9cc4'), P(d, [(30, 10), (22, 13), (22, 20), (30, 23)], '#ff9cc4'), E(d, 16, 16.5, 8, 7.5, '#40c8d0'), L(d, [(11, 12), (15, 22)], '#d8fff8', 2), L(d, [(17, 10), (21, 20)], '#d8fff8', 2)))
item('purplepaint', lambda d: (P(d, [(6, 12), (26, 12), (24, 29), (8, 29)], '#a8a8b4'), E(d, 16, 12, 10, 4, '#a04cf0'), P(d, [(20, 13), (25, 12), (24, 23), (21, 22)], '#a04cf0'), E(d, 13, 11.5, 3, 1.2, '#d49cff')))
item('furrug', pelt_('#c8d4e4', '#f0f5fb', '#8ca0c0')); item('manerug', pelt_('#1c1a26', '#302d42', '#58547a'))
item('anglerlamp', lambda d: (R(d, 5, 27, 17, 30, '#8a5a34'), L(d, [(11, 27), (10, 10), (17, 4), (23, 9)], '#5a464c', 2), R(d, 18, 10, 28, 22, '#bcdce4'), E(d, 23, 16, 3.6, 4.4, '#ffd060')))
item('sunjar', lambda d: (R(d, 8, 9, 24, 29, '#bcd8dc'), [E(d, x, y, 3, 2, '#ffc040') for x, y in ((13, 25), (19, 22), (13, 18), (19, 14))], R(d, 7, 4, 25, 9, '#a87a4c')))
item('stormlamp', lambda d: (P(d, [(7, 30), (11, 23), (21, 23), (25, 30)], '#7e8088'), L(d, [(12, 24), (7, 14), (12, 4)], '#484854', 2), L(d, [(20, 24), (25, 14), (20, 4)], '#484854', 2), P(d, [(16, 5), (21, 13), (16, 22), (11, 13)], '#d8f0ff'), P(d, [(17, 8), (14, 14), (17, 14), (15, 19)], '#ffe860')))
# an anglerfish's light under the ice: warm steps, fading out in a ragged round
_y, _x = np.mgrid[0:64, 0:64]; _d = np.hypot(_x - 31.5, _y - 31.5) / 31.5 + (np.random.default_rng(77).random((16, 16)).repeat(4, 0).repeat(4, 1) - .5) * .16
_g = (np.floor(np.clip(1 - _d, 0, 1) ** 1.3 * 7) / 7 * 255).astype('uint8')
Image.fromarray(np.dstack([np.full((64, 64), 255, 'uint8'), (170 + _g * .33).astype('uint8'), (50 + _g * .62).astype('uint8'), (_g * .92).astype('uint8')])).save(f'{G}/textures/glim.png')

# ---------- 2026-12-27: more to brew, more spells, goblins ----------
def jar_(c, c2, top='#a87a4c', bits=()): return lambda d: (R(d, 8, 9, 24, 29, '#bcd8dc'), R(d, 9, 14, 23, 28, c), R(d, 10, 15, 13, 26, c2), R(d, 7, 4, 25, 9, top), [E(d, x, y, 1.7, 1.7, q) for x, y, q in bits])
def mug_(c, c2): return lambda d: (d.arc([19 * S, 12 * S, 31 * S, 25 * S], 0, 360, fill='#cc8462', width=int(2.4 * S)), P(d, [(5, 10), (24, 10), (22, 29), (7, 29)], '#ae6446'), E(d, 14.5, 10.5, 9.5, 3.4, c), E(d, 12, 10, 3, 1.1, c2), L(d, [(11, 6), (13, 3), (11, 1)], '#e8e8f0', 1), L(d, [(18, 6), (19, 3), (17, 1)], '#e8e8f0', 1))
def pie_(c, c2): return lambda d: (P(d, [(3, 18), (26, 9), (29, 17), (8, 28)], '#d8a058'), P(d, [(3, 18), (8, 28), (8, 22)], '#a8703a'), P(d, [(8, 22), (29, 13), (29, 17), (8, 28)], c), P(d, [(9, 24), (28, 15), (28, 16), (9, 26)], c2), P(d, [(3, 18), (26, 9), (29, 13), (8, 22)], '#ecc078'))
def paint_(c, c2): return lambda d: (P(d, [(6, 12), (26, 12), (24, 29), (8, 29)], '#a8a8b4'), E(d, 16, 12, 10, 4, c), P(d, [(20, 13), (25, 12), (24, 23), (21, 22)], c), E(d, 13, 11.5, 3, 1.2, c2))
def legs_(d, y, c='#74492c'): [L(d, [(x, y), (x, 30)], c, 2.4) for x in (6, 26)]
item('coffee', mug_('#3a2014', '#8a5a34')); item('cocoa', mug_('#6e4028', '#f0e0d0')); item('mocha', mug_('#241418', '#c49060'))
item('beansoup', bowl_('#3a3040', '#141018')); item('chili', bowl_('#c0301c', '#ffb040')); item('sunbroth', bowl_('#ffb830', '#fff4b0')); item('everything', bowl_('#c88040', '#60c060')); item('glowsoup', bowl_('#30b8a0', '#c8fff0')); item('sleepsoup', bowl_('#8088d8', '#d8dcff')); item('goostew', bowl_('#8a34d0', '#d49cff')); item('refried', bowl_('#8a5a40', '#c08860')); item('beansalad', bowl_('#58a040', '#c03828'))
item('noodles', lambda d: (bowl_('#1c1428', '#4a3868')(d), [L(d, [(x, 13), (x + 2, 16), (x - 1, 19)], '#3a2c50', 1.4) for x in (8, 12, 16, 20, 24)]))
item('greenpie', pie_('#4c9838', '#90d868')); item('fishpie', pie_('#90a8b8', '#e0ecf4')); item('tart', pie_('#3c2850', '#8060b0'))
item('chocolate', lambda d: (P(d, [(4, 12), (20, 5), (28, 18), (12, 27)], '#5a3220'), [P(d, [(x, y), (x + 6, y - 2.6), (x + 8.5, y + 1.6), (x + 2.5, y + 4.2)], '#82502f') for x, y in ((6, 12.5), (13, 9.5), (9, 18), (16, 15))]))
item('dipped', lambda d: ([(E(d, x, y, 5.4, 5.8, '#c23456'), d.pieslice([(x - 5.6) * S, (y - 2) * S, (x + 5.6) * S, (y + 7) * S], 0, 180, fill='#5a3220'), E(d, x + 1.5, y - 2.5, 1.4, 1.4, '#ffb0c0')) for x, y in ((9, 13), (22, 12), (16, 22))]))
item('cake', lambda d: (P(d, [(4, 16), (28, 16), (28, 28), (4, 28)], '#8a5636'), R(d, 4, 21, 28, 23, '#f4d8e0'), E(d, 16, 16, 12, 4, '#f8e4ec'), [L(d, [(x, 15), (x, 8)], c, 1.6) for x, c in ((10, '#6cc8f0'), (16, '#f0c040'), (22, '#f07090'))], [E(d, x, 6, 1.3, 2, '#ffd860') for x in (10, 16, 22)]))
item('trailmix', lambda d: (P(d, [(6, 12), (26, 12), (23, 29), (9, 29)], '#a07848'), E(d, 16, 12, 10, 3.6, '#6a4a2c'), [E(d, x, y, 2.4, 1.9, c) for x, y, c in ((11, 11, '#3a2014'), (16, 9, '#a05a30'), (21, 11, '#3a2014'), (17, 13, '#7a4426'))]))
item('reedroll', lambda d: ([(E(d, x, y, 6.6, 6.6, '#3c5c34'), E(d, x, y, 5, 5, '#ece8d8'), E(d, x, y, 2.4, 2.4, '#e87860')) for x, y in ((10, 12), (22, 14), (15, 23))]))
item('crabbake', lambda d: (E(d, 16, 23, 13, 5, '#8a8c94'), P(d, [(6, 20), (9, 9), (18, 5), (27, 12), (25, 21)], '#d85030'), P(d, [(10, 16), (13, 10), (19, 9), (18, 16)], '#ff9868'), [L(d, [(x, 7), (x + 3, 19)], '#6e2414', 1.2) for x in (12, 17, 22)]))
item('pudding', lambda d: (E(d, 16, 26, 13, 3.6, '#d8dce4'), P(d, [(8, 25), (10, 11), (15, 7), (22, 11), (24, 25)], '#f08c98'), P(d, [(10, 11), (15, 7), (22, 11), (20, 15), (16, 13), (12, 16)], '#d8324c'), L(d, [(12, 17), (12, 23)], '#ffd0d4', 1.4)))
item('nectartea', bottle('#e88cb0', '#ffe0ec')); item('mooncider', bottle('#6890f0', '#d0e4ff')); item('barktonic', bottle('#5e7a34', '#a8c870')); item('fairycordial', bottle('#ff8cd8', '#fff0ff')); item('sharktonic', bottle('#3878a0', '#c0f0ff')); item('quicktonic', bottle('#f0e040', '#ffffff')); item('firefly', bottle('#ffb020', '#fff8c0')); item('trollbrew', bottle('#7a5030', '#e0c080'))
item('pickles', jar_('#78a838', '#b0d868', '#7a8088', ((17, 19, '#4c7c28'), (20, 24, '#4c7c28'), (15, 25, '#4c7c28')))); item('beanjam', jar_('#b03040', '#f08088', '#e8d8b0'))
item('smokedfish', lambda d: (fish_('#a06840', '#6c4028')(d), L(d, [(10, 6), (12, 3), (10, 1)], '#c8c8d0', 1.2), L(d, [(17, 5), (19, 2)], '#c8c8d0', 1.2)))
item('candyapple', lambda d: (L(d, [(16, 10), (16, 1)], '#c89c60', 2.4), E(d, 16, 19, 11, 10.5, '#c82848'), E(d, 16, 18, 9, 8, '#e84868'), E(d, 12, 14, 2.6, 2, '#ffd0d8'), P(d, [(9, 27), (23, 27), (20, 31), (12, 31)], '#a01c38')))
item('stuffed', lambda d: (P(d, [(8, 17), (24, 17), (22, 28), (10, 28)], '#e2d4b8'), d.pieslice([3 * S, 8 * S, 29 * S, 30 * S], 180, 360, fill='#a4623c'), E(d, 16, 10, 8, 3.4, '#1c1828'), [E(d, x, y, 1.6, 1.3, '#5a5070') for x, y in ((12, 9), (17, 10), (20, 9))]))
item('platter', lambda d: (E(d, 16, 21, 14, 7, '#c8ccd8'), E(d, 16, 20, 11.5, 5, '#e8ecf4'), E(d, 12, 17, 7, 3.6, '#8ca8c4'), P(d, [(18, 17), (23, 9), (28, 13), (24, 19)], '#f0683c'), E(d, 9, 16, 1, 1, '#101018')))
item('firejar', jar_('#e85020', '#ffc040', '#5a4650', ((17, 20, '#ffe080'), (19, 25, '#ffb030')))); item('goojar', jar_('#8a34d0', '#c284ff')); item('stormjar', lambda d: (jar_('#2c4c6c', '#5c8cb0')(d), L(d, [(18, 14), (14, 20), (19, 20), (15, 27)], '#fff080', 1.6))); item('smokejar', jar_('#6c6c7c', '#b0b0c0', '#3c2850')); item('sleepjar', jar_('#7078d0', '#c8ccff', '#5e8c66', ((17, 19, '#ffffff'), (20, 23, '#e0e4ff'))))
item('growjar', lambda d: (jar_('#6c4c30', '#8a6848')(d), L(d, [(17, 24), (17, 15)], '#6cc048', 1.6), E(d, 14, 16, 3, 1.8, '#8ce068'), E(d, 20, 18, 3, 1.8, '#8ce068'))); item('inkjar', jar_('#1c1428', '#4a3868', '#282038')); item('bouncejar', jar_('#f0a4a4', '#ffdcd8', '#c84c6c', ((17, 20, '#fff0f0'),)))
item('quillball', lambda d: ([P(d, [(16 + math.cos(a - .2) * 6, 16 + math.sin(a - .2) * 6), (16 + math.cos(a) * 15, 16 + math.sin(a) * 15), (16 + math.cos(a + .2) * 6, 16 + math.sin(a + .2) * 6)], '#8c2c2c') for a in [i * math.pi / 5 for i in range(10)]], E(d, 16, 16, 8, 8, '#b8965a'), L(d, [(10, 12), (22, 20)], '#7a5a36', 1.4), L(d, [(22, 11), (11, 21)], '#7a5a36', 1.4)))
item('lantern', lambda d: (d.arc([10 * S, 1 * S, 22 * S, 13 * S], 180, 360, fill='#484250', width=int(1.6 * S)), R(d, 8, 7, 24, 10, '#5a5264'), R(d, 9, 10, 23, 26, '#bcd8dc'), d.pieslice([10 * S, 13 * S, 22 * S, 25 * S], 180, 360, fill='#3cc8b4'), R(d, 14.6, 19, 17.4, 26, '#c8e8e0'), R(d, 7, 26, 25, 29, '#5a5264')))
item('candle', lambda d: (E(d, 16, 28, 10, 2.6, '#8a6a40'), R(d, 11, 13, 21, 28, '#f0a0a8'), E(d, 16, 13, 5, 1.8, '#ffd0d0'), L(d, [(12.5, 14), (12.5, 21)], '#ffd0d0', 1.4), E(d, 16, 7, 2.6, 4.6, '#ffb030'), E(d, 16, 8.4, 1.3, 2.6, '#fff4c0')))
item('fursofa', lambda d: (P(d, [(4, 8), (28, 8), (28, 24), (4, 24)], '#c8d4e4'), P(d, [(6, 17), (26, 17), (28, 25), (4, 25)], '#f0f5fb'), R(d, 2, 13, 7, 26, '#dce6f2'), R(d, 25, 13, 30, 26, '#dce6f2'), [L(d, [(x, 26), (x, 30)], '#74492c', 2.4) for x in (5, 27)]))
item('moonbasin', lambda d: (P(d, [(12, 20), (20, 20), (22, 30), (10, 30)], '#7e8088'), P(d, [(3, 11), (29, 11), (23, 21), (9, 21)], '#94959a'), E(d, 16, 11, 13, 4, '#b0b0b8'), E(d, 16, 11, 10.5, 2.8, '#7880e8'), E(d, 19, 10.6, 3, 1, '#f0f2ff')))
item('toadstool', lambda d: (P(d, [(12, 16), (20, 16), (22, 30), (10, 30)], '#e2d4b8'), d.pieslice([2 * S, 6 * S, 30 * S, 28 * S], 180, 360, fill='#c03c30'), [E(d, x, y, 2, 1.5, '#f8ece0') for x, y in ((9, 13), (16, 9.5), (23, 13))]))
item('quillpost', lambda d: (L(d, [(16, 30), (16, 5)], '#7a5236', 4), [P(d, [(16, y), (16 + s * 12, y - 5), (16, y + 3)], '#a03c34') for y in (9, 16, 23) for s in (-1, 1)]))
item('sharkjaw', lambda d: (P(d, [(3, 6), (29, 6), (27, 27), (5, 27)], '#7a5236'), d.arc([6 * S, 8 * S, 26 * S, 27 * S], 0, 360, fill='#ece2ca', width=int(2.4 * S)), [P(d, [(16 + math.cos(a - .16) * 8, 17.5 + math.sin(a - .16) * 7.6), (16 + math.cos(a) * 4, 17.5 + math.sin(a) * 3.6), (16 + math.cos(a + .16) * 8, 17.5 + math.sin(a + .16) * 7.6)], '#ffffff') for a in [i * math.pi / 6 for i in range(12)]]))
item('fishrack', lambda d: (L(d, [(4, 30), (6, 5)], '#7a5236', 2.4), L(d, [(28, 30), (26, 5)], '#7a5236', 2.4), L(d, [(3, 7), (29, 7)], '#a87a4c', 2.4), [(E(d, x, 16, 2.6, 6, c), P(d, [(x, 21), (x - 3, 26), (x + 3, 26)], c)) for x, c in ((10, '#8ca8c4'), (16, '#7c98b4'), (22, '#8ca8c4'))]))
item('fishbowl', lambda d: (E(d, 16, 18, 13, 11.5, '#a8d4e4'), E(d, 16, 20, 11.5, 9, '#5ca8cc'), E(d, 16, 7.6, 8, 2.2, '#dcf0f4'), E(d, 15, 19, 4.6, 2.8, '#ff9840'), P(d, [(19, 19), (23, 16), (23, 22)], '#ff9840'), E(d, 12.6, 18.4, .8, .8, '#101018')))
item('brightjar', jar_('#50d8d0', '#ff90d0', '#c84488', ((17, 19, '#fff4a8'), (20, 24, '#ffa0e0')))); item('fairyjar', lambda d: (R(d, 8, 9, 24, 29, '#4c4878'), R(d, 7, 4, 25, 9, '#a98ad8'), [E(d, x, y, 1.7, 1.7, c) for x, y, c in ((12, 14, '#fff0b0'), (19, 12.5, '#ffc8f0'), (15, 20, '#c8fff0'), (21, 21, '#ffffff'), (12, 25, '#ffc8f0'), (19, 26, '#fff0b0'))]))
item('desk', lambda d: (P(d, [(1, 13), (10, 7), (31, 9), (23, 16)], '#8a5a38'), P(d, [(1, 13), (23, 16), (23, 21), (1, 18)], '#6a4028'), L(d, [(3, 18), (3, 28)], '#54301c', 2.4), L(d, [(21, 21), (21, 31)], '#54301c', 2.4), L(d, [(29, 11), (29, 25)], '#54301c', 2.4), P(d, [(10, 11), (15, 8.6), (21, 10), (16, 13)], '#f0e6cc'), R(d, 23, 6, 26, 10, '#1c1428'), L(d, [(24.5, 6), (28, 1)], '#5c94d8', 1.4)))
item('campfire', lambda d: (L(d, [(4, 29), (27, 23)], '#7a5236', 4), L(d, [(5, 23), (28, 29)], '#8e6040', 4), P(d, [(8, 23), (11, 13), (15, 3), (20, 12), (24, 23), (16, 26)], '#ee7a24'), P(d, [(12, 23), (16, 11), (20, 23), (16, 25)], '#ffe28a')))
item('hourglass', lambda d: (R(d, 6, 3, 26, 6, '#8a5a34'), R(d, 6, 26, 26, 29, '#8a5a34'), P(d, [(9, 6), (23, 6), (17, 16), (23, 26), (9, 26), (15, 16)], '#cce4ea'), P(d, [(12, 10), (20, 10), (16, 16)], '#e0b860'), P(d, [(16, 20), (22, 26), (10, 26)], '#e0b860')))
item('littletree', lambda d: (P(d, [(9, 21), (23, 21), (21, 30), (11, 30)], '#ae6446'), L(d, [(16, 21), (16, 12)], '#6e4c30', 3), E(d, 10, 11, 6, 5, '#4e8838'), E(d, 21, 10, 7, 5.4, '#62a044'), E(d, 16, 6, 6, 4.6, '#7cc058')))
item('beanpot', lambda d: (P(d, [(9, 21), (23, 21), (21, 30), (11, 30)], '#ae6446'), L(d, [(16, 21), (13, 15), (18, 9), (15, 2)], '#4e9838', 2), E(d, 10, 15, 3.6, 2, '#7cd058'), E(d, 21.5, 10, 3.6, 2, '#7cd058'), L(d, [(20, 13), (22, 19)], '#a0e070', 2.6)))
item('crate', lambda d: (P(d, [(3, 10), (22, 12), (22, 29), (3, 26)], '#a87a4c'), P(d, [(22, 12), (29, 8), (29, 24), (22, 29)], '#7a5236'), P(d, [(3, 10), (11, 6), (29, 8), (22, 12)], '#c89c68'), L(d, [(4, 12), (21, 27)], '#7a5236', 2), L(d, [(3, 18), (22, 20)], '#8a6038', 1.4)))
item('potiontable', lambda d: (P(d, [(2, 17), (12, 13), (30, 16), (21, 21)], '#b07a4a'), [L(d, [(x, y), (x, 30)], '#74492c', 2.2) for x, y in ((4, 18), (21, 21), (28, 17))], [(R(d, x - 2.4, 8, x + 2.4, 16, c), R(d, x - 1, 5, x + 1, 8, '#c4d6dc')) for x, c in ((9, '#e85a78'), (16, '#5ad0a0'), (23, '#7a8cf0'))]))
def flag_(c, c2): return lambda d: (L(d, [(6, 30), (6, 2)], '#7a5236', 2.6), P(d, [(7, 4), (28, 4), (28, 26), (22, 21), (16, 27), (7, 22)], c), P(d, [(17, 8), (20, 14), (17, 20), (14, 14)], c2))
item('banner', flag_('#a82c38', '#f0c860')); item('bluebanner', flag_('#2c58a8', '#d8e8ff'))
item('furbed', lambda d: (P(d, [(2, 18), (18, 26), (30, 18), (14, 11)], '#f0f5fb'), P(d, [(2, 18), (18, 26), (18, 30), (2, 22)], '#8a5a34'), P(d, [(18, 26), (30, 18), (30, 22), (18, 30)], '#6a4226'), P(d, [(12, 12), (18, 9), (30, 15), (28, 19)], '#7a5236'), P(d, [(15, 14), (20, 12), (27, 16), (22, 18)], '#ffffff')))
item('boneseat', lambda d: (L(d, [(8, 4), (9, 28)], '#d8ccb0', 3), L(d, [(24, 4), (23, 28)], '#d8ccb0', 3), [L(d, [(8, y), (24, y)], '#ece2ca', 2.4) for y in (6, 11)], P(d, [(7, 17), (25, 17), (28, 21), (4, 21)], '#fff6e0'), E(d, 16, 5, 4, 3.6, '#fff6e0'), E(d, 14.6, 5, 1, 1.2, '#302020'), E(d, 17.6, 5, 1, 1.2, '#302020')))
item('sunthrone', lambda d: ([L(d, [(16, 10), (16 + math.cos(a) * 14, 10 + math.sin(a) * 9)], '#ffc040', 2) for a in [math.pi + i * math.pi / 6 for i in range(7)]], P(d, [(8, 8), (24, 8), (24, 20), (8, 20)], '#d07c1c'), E(d, 16, 12, 4.6, 4.6, '#fff0a0'), P(d, [(5, 19), (27, 19), (28, 24), (4, 24)], '#ffc040'), [L(d, [(x, 24), (x, 30)], '#a05c10', 2.6) for x in (7, 25)]))
item('scarebeast', lambda d: (L(d, [(16, 30), (16, 8)], '#7a5236', 3), L(d, [(4, 17), (28, 17)], '#7a5236', 2.6), lock_('#1c1a26', '#3a3750')(d), E(d, 16, 8, 7, 6, '#2c2838'), E(d, 13, 8, 1.6, 2, '#ffd040'), E(d, 19, 8, 1.6, 2, '#ffd040')))
item('toothpost', lambda d: (P(d, [(9, 24), (23, 24), (26, 30), (6, 30)], '#7e8088'), P(d, [(10, 25), (13, 10), (19, 2), (20, 12), (22, 25)], '#e8dcb4'), P(d, [(12, 24), (14, 12), (17, 6), (16, 24)], '#fff8e0')))
item('glowpost', lambda d: (L(d, [(16, 31), (16, 14)], '#7a5236', 4), P(d, [(9, 10), (16, 2), (23, 9), (21, 17), (12, 17)], '#6cf4d8'), P(d, [(13, 9), (16, 5), (19, 9), (17, 14)], '#e0fff8')))
item('stonelamp', lambda d: (R(d, 8, 25, 24, 30, '#7e8088'), R(d, 12, 16, 20, 25, '#94959a'), R(d, 8, 8, 24, 16, '#6cf4d8'), R(d, 14, 8, 18, 16, '#7e8088'), P(d, [(4, 9), (16, 2), (28, 9)], '#b0b0b8')))
item('bonelamp', lambda d: (L(d, [(16, 30), (16, 18)], '#d8ccb0', 3), E(d, 16, 12, 9, 9, '#ece2ca'), R(d, 11, 17, 21, 22, '#d8ccb0'), E(d, 12.4, 12, 2.6, 3, '#50f0c8'), E(d, 19.6, 12, 2.6, 3, '#50f0c8'), E(d, 16, 30, 6, 1.8, '#d8ccb0')))
item('plot', lambda d: (P(d, [(2, 17), (16, 10), (30, 17), (16, 25)], '#5a3c28'), P(d, [(2, 17), (16, 25), (16, 29), (2, 21)], '#a87a4c'), P(d, [(16, 25), (30, 17), (30, 21), (16, 29)], '#7a5236'), [(L(d, [(x, y), (x, y - 7)], '#5ca040', 1.4), E(d, x - 2, y - 7, 2, 1.3, '#8cd868'), E(d, x + 2, y - 6, 2, 1.3, '#8cd868')) for x, y in ((10, 17), (17, 14.5), (22, 18), (15, 21))]))
for n, c, c2 in (('yellowpaint', '#f0d030', '#fff4a0'), ('pinkpaint', '#f07ca0', '#ffd0e0'), ('tealpaint', '#30b8b0', '#a0f4ec'), ('brownpaint', '#7a4c30', '#b07c54'), ('greypaint', '#8c8e98', '#d0d2dc'), ('orangepaint', '#f08028', '#ffc890'), ('fairypaint', '#e0c8ff', '#ffffff')): item(n, paint_(c, c2))
# spells
def A(d, x, y, r, a, b, wd): d.arc([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], a, b, fill=w, width=int(wd * S))
w = '#ffffff'; k_ = (0, 0, 0, 0)
icon('fetch', lambda d: (P(d, [(4, 15), (13, 6), (13, 11), (27, 11), (27, 19), (13, 19), (13, 24)], w), E(d, 22, 27, 2, 2, w), E(d, 28, 25, 1.6, 1.6, w), E(d, 26, 4, 1.8, 1.8, w)))
icon('stride', lambda d: (E(d, 13, 20, 6, 9, w), [E(d, x, y, 2, 2.4, w) for x, y in ((7, 9), (11, 7), (15, 7), (19, 9))], L(d, [(24, 12), (30, 12)], w, 2), L(d, [(24, 18), (30, 18)], w, 2), L(d, [(24, 24), (30, 24)], w, 2)))
icon('thorns', lambda d: (E(d, 16, 17, 7, 7, w), [P(d, [(16 + math.cos(a - .28) * 7, 17 + math.sin(a - .28) * 7), (16 + math.cos(a) * 14, 17 + math.sin(a) * 14), (16 + math.cos(a + .28) * 7, 17 + math.sin(a + .28) * 7)], w) for a in [i * math.pi / 4 for i in range(8)]]))
icon('echo', lambda d: (E(d, 7, 16, 3.4, 3.4, w), [A(d, 7, 16, r, -45, 45, 2.6) for r in (9, 15, 21)]))
icon('shell', lambda d: (A(d, 16, 17, 12, 0, 360, 3), A(d, 18, 18, 7, 90, 400, 2.8), E(d, 18, 18, 2.4, 2.4, w)))
icon('call', lambda d: (L(d, [(16, 29), (16, 18)], w, 3), L(d, [(16, 19), (7, 13), (6, 4)], w, 2.8), L(d, [(16, 19), (25, 13), (26, 4)], w, 2.8), L(d, [(8, 12), (13, 7)], w, 2.4), L(d, [(24, 12), (19, 7)], w, 2.4)))
icon('roar', lambda d: (P(d, [(3, 12), (12, 4), (14, 11), (9, 16), (14, 21), (12, 28), (3, 20)], w), [L(d, [(17, 16 + a * 4), (28, 16 + a * 9)], w, 2.6) for a in (-1, 0, 1)]))
icon('pocket', lambda d: (R(d, 4, 14, 28, 27, w), d.pieslice([4 * S, 5 * S, 28 * S, 21 * S], 180, 360, fill=w), R(d, 4, 13, 28, 14.4, k_), R(d, 14, 12, 18, 19, k_), R(d, 15, 13, 17, 17, w)))
icon('quake', lambda d: (P(d, [(2, 20), (12, 20), (16, 29), (20, 20), (30, 20), (30, 24), (22, 24), (17, 31), (15, 31), (10, 24), (2, 24)], w), P(d, [(11, 3), (21, 3), (21, 10), (25, 10), (16, 18), (7, 10), (11, 10)], w)))
icon('bounce', lambda d: (d.pieslice([5 * S, 18 * S, 27 * S, 34 * S], 180, 360, fill=w), P(d, [(16, 1), (22, 8), (18, 8), (18, 15), (14, 15), (14, 8), (10, 8)], w)))
icon('quills', lambda d: [P(d, [(4, y0), (6, y0 - 3), (28, y1), (6, y0 + 3)], w) for y0, y1 in ((7, 4), (16, 16), (25, 28))])
icon('freeze', lambda d: [(L(d, [(16, 16), (16 + math.cos(a) * 13, 16 + math.sin(a) * 13)], w, 2.4), L(d, [(16 + math.cos(a + .35) * 12, 16 + math.sin(a + .35) * 12), (16 + math.cos(a) * 8, 16 + math.sin(a) * 8), (16 + math.cos(a - .35) * 12, 16 + math.sin(a - .35) * 12)], w, 2)) for a in [i * math.pi / 3 + math.pi / 6 for i in range(6)]])
icon('vine', lambda d: (L(d, [(3, 28), (10, 20), (9, 13), (17, 13), (20, 6)], w, 2.6), P(d, [(17, 9), (24, 1), (27, 11)], w), E(d, 6, 17, 3, 2, w), E(d, 15, 19, 3.4, 2, w)))
icon('flare', lambda d: (E(d, 16, 9, 5, 5, w), L(d, [(16, 16), (16, 29)], w, 2), [L(d, [(16 + math.cos(a) * 7.5, 9 + math.sin(a) * 7.5), (16 + math.cos(a) * 12, 9 + math.sin(a) * 12)], w, 2) for a in (0, .8, 2.34, 3.14, -.8, -2.34)]))
icon('storm', lambda d: (E(d, 10, 9, 6, 5, w), E(d, 18, 7, 7, 6, w), E(d, 24, 11, 5, 4, w), P(d, [(17, 14), (10, 23), (15, 23), (12, 31), (22, 20), (17, 20), (20, 14)], w)))
icon('gills', lambda d: (E(d, 13, 17, 9, 9, w), E(d, 25, 9, 4, 4, w), E(d, 27, 20, 2.6, 2.6, w), A(d, 11, 15, 5, 180, 270, 2), [L(d, [(x, 14), (x + 2, 18), (x, 22)], k_, 1.8) for x in (12, 16)]))
icon('rush', lambda d: (P(d, [(10, 26), (13, 13), (22, 4), (24, 26)], w), L(d, [(2, 12), (9, 12)], w, 2.2), L(d, [(1, 18), (8, 18)], w, 2.2), L(d, [(2, 24), (7, 24)], w, 2.2), L(d, [(4, 29), (28, 29)], w, 2.2)))
icon('ink', lambda d: (E(d, 16, 15, 9, 8, w), E(d, 7, 20, 4, 4, w), E(d, 25, 21, 4.4, 4, w), E(d, 15, 25, 5, 4, w), E(d, 5, 9, 2, 2, w), E(d, 27, 7, 2.4, 2.4, w)))
icon('brush', lambda d: (P(d, [(20, 14), (28, 3), (30, 5), (23, 16)], w), P(d, [(18, 14), (23, 18), (16, 25), (3, 29), (9, 24), (11, 17)], w)))
icon('wind', lambda d: (P(d, [(17, 3), (28, 20), (17, 20)], w), P(d, [(14, 7), (14, 20), (5, 20)], w), P(d, [(3, 23), (29, 23), (25, 29), (8, 29)], w)))
icon('sigh', lambda d: (A(d, 16, 16, 12, 0, 360, 2.6), E(d, 11, 14, 1.8, 2, w), E(d, 21, 14, 1.8, 2, w), A(d, 16, 25, 5.5, 215, 325, 2.4), E(d, 23, 19, 1.4, 2.2, w)))
icon('wing', lambda d: (P(d, [(15, 12), (3, 5), (1, 21), (7, 17), (9, 23), (13, 19), (15, 24)], w), P(d, [(17, 12), (29, 5), (31, 21), (25, 17), (23, 23), (19, 19), (17, 24)], w)))
icon('turnsun', lambda d: (d.pieslice([8 * S, 10 * S, 24 * S, 26 * S], 180, 360, fill=w), L(d, [(3, 21), (29, 21)], w, 2.4), [L(d, [(16 + math.cos(a) * 11, 18 + math.sin(a) * 11), (16 + math.cos(a) * 15, 18 + math.sin(a) * 15)], w, 2.2) for a in (-2.7, -2.1, -1.57, -1.04, -.44)], P(d, [(10, 25), (22, 25), (16, 31)], w)))
icon('glass', lambda d: (R(d, 10, 3, 22, 7, w), P(d, [(9, 9), (23, 9), (26, 14), (26, 29), (6, 29), (6, 14)], w), R(d, 10, 14, 13, 25, k_)))
icon('seek', lambda d: (E(d, 13, 13, 10, 10, w), E(d, 13, 13, 6.6, 6.6, k_), L(d, [(20, 20), (29, 29)], w, 4), E(d, 13, 13, 2.2, 2.2, w)))
icon('mend', lambda d: P(d, [(16, 28), (4, 16), (4, 9), (9, 5), (13, 6), (16, 10), (19, 6), (23, 5), (28, 9), (28, 16)], w))
icon('dome', lambda d: (d.pieslice([3 * S, 6 * S, 29 * S, 44 * S], 180, 360, fill=w), [L(d, p, k_, 1.4) for p in ([(4, 18), (28, 18)], [(12, 7), (12, 12)], [(20, 7), (20, 12)], [(7, 12), (25, 12)], [(9, 18), (9, 25)], [(16, 12), (16, 18)], [(23, 18), (23, 25)])], P(d, [(12, 26), (12, 22), (16, 19), (20, 22), (20, 26)], k_)))
icon('stalk', lambda d: (L(d, [(14, 31), (18, 24), (13, 17), (18, 10), (16, 4)], w, 3), E(d, 8, 18, 4, 2.4, w), E(d, 24, 22, 4, 2.4, w), E(d, 23, 11, 4, 2.4, w), P(d, [(7, 6), (25, 6), (21, 2), (11, 2)], w)))
icon('flush', lambda d: (A(d, 16, 16, 13, 20, 300, 2.8), A(d, 16, 16, 8, 160, 440, 2.6), E(d, 16, 16, 3, 3, w), P(d, [(26, 2), (30, 12), (21, 9)], w)))
icon('bridge', lambda d: (A(d, 16, 26, 14, 195, 345, 3), L(d, [(1, 13), (31, 13)], w, 3), [L(d, [(x, 13), (x, 20)], w, 2) for x in (6, 11, 16, 21, 26)]))
icon('twice', lambda d: (P(d, [(4, 10), (12, 5), (19, 9), (19, 18), (11, 22), (4, 18)], w), P(d, [(22, 12), (28, 15), (28, 24), (20, 29), (12, 25), (13, 24), (21, 20)], w)))
icon('blink', lambda d: (P(d, [(20, 4), (28, 16), (20, 28), (12, 16)], w), [L(d, [(3, y), (x, y)], w, 2) for y, x in ((10, 11), (16, 8), (22, 11))]))
icon('moonstep', lambda d: (E(d, 14, 14, 10, 10, w), E(d, 18, 11, 8.6, 8.6, k_), P(d, [(24, 16), (29, 23), (26, 23), (26, 30), (22, 30), (22, 23), (19, 23)], w)))
icon('sprout', lambda d: (d.pieslice([3 * S, 5 * S, 21 * S, 23 * S], 180, 360, fill=w), R(d, 10, 14, 14, 28, w), d.pieslice([18 * S, 14 * S, 30 * S, 26 * S], 180, 360, fill=w), R(d, 22.6, 20, 25.4, 28, w), L(d, [(3, 29), (29, 29)], w, 2)))
icon('potcall', lambda d: (d.pieslice([6 * S, 9 * S, 26 * S, 31 * S], 0, 180, fill=w), R(d, 4, 17, 28, 20, w), P(d, [(16, 1), (18, 6), (23, 8), (18, 10), (16, 15), (14, 10), (9, 8), (14, 6)], w)))
icon('timber', lambda d: (P(d, [(3, 23), (24, 9), (28, 14), (7, 29)], w), E(d, 26, 11.5, 3.6, 4, w), P(d, [(4, 4), (13, 3), (15, 11), (8, 12)], w), L(d, [(12, 10), (18, 3)], w, 2)))
icon('furrow', lambda d: ([L(d, [(3, y), (9, y - 3), (16, y), (23, y - 3), (29, y)], w, 2.6) for y in (18, 23, 28)], P(d, [(16, 13), (11, 3), (21, 3)], w)))
icon('rain', lambda d: (E(d, 10, 10, 6, 5, w), E(d, 18, 8, 7, 6, w), E(d, 24, 11, 5, 4, w), [L(d, [(x, y), (x - 2, y + 6)], w, 2.2) for x, y in ((9, 18), (16, 18), (23, 18), (13, 25), (20, 25))]))
icon('sow', lambda d: (P(d, [(3, 6), (15, 3), (20, 9), (12, 15), (5, 13)], w), [E(d, x, y, 1.7, 2.3, w) for x, y in ((20, 14), (15, 19), (24, 18), (19, 23), (27, 24))], L(d, [(3, 29), (29, 29)], w, 2.4)))
icon('flat', lambda d: (R(d, 3, 20, 29, 27, w), P(d, [(5, 4), (12, 4), (8.5, 14)], w), P(d, [(20, 4), (27, 4), (23.5, 14)], w)))
icon('ridge', lambda d: P(d, [(2, 28), (6, 12), (10, 18), (14, 7), (18, 15), (23, 4), (30, 28)], w))
icon('hut', lambda d: (P(d, [(2, 15), (16, 4), (30, 15)], w), R(d, 6, 16, 26, 28, w), R(d, 13, 20, 19, 28, k_), P(d, [(25, 1), (27, 3), (25, 5), (23, 3)], w)))
icon('wheel', lambda d: ([E(d, 16 + math.cos(a) * 11, 16 + math.sin(a) * 11, 3.4, 3.4, w) for a in [i * math.pi / 4 for i in range(8)]], E(d, 16, 16, 3, 3, w)))
# goblin hide: sickly dark green scales, paler at the edges, with blotches
_r = np.random.default_rng(912); _s = np.zeros((64, 64, 3)); _y, _x = np.mgrid[0:64, 0:64]
_row = _y // 6; _cx = (_x + (_row % 2) * 4) % 8 - 3.5; _cy = _y % 6; _e = np.hypot(_cx / 4.4, (_cy - 1) / 6.0)
_base = np.array([92, 112, 62.]); _s[:] = _base; _s *= (1.18 - .62 * np.clip(_e, 0, 1) ** 2)[..., None]; _s[(_e > .86)] = np.array([44, 58, 38])
_b = np.clip(sum(np.sin((_x * a + _y * b) * 2 * np.pi / 64 + c) for a, b, c in ((1, 2, 0), (2, -1, 1.7), (3, 1, 4))) / 3, -1, 1); _s = _s * (1 + .16 * _b[..., None]) + np.array([14, 10, -6]) * np.clip(_b, 0, 1)[..., None] + _r.normal(0, 3.2, (64, 64, 1))
Image.fromarray(np.clip(_s, 0, 255).astype('uint8')).save(f'{G}/textures/goblin.png')
item('goblinscale', lambda d: (scale_('#5c7038', '#8ca050', '#c0cc80')(d), E(d, 12, 20, 2, 2, '#2c3a26'), E(d, 19, 13, 1.6, 1.6, '#2c3a26')))

# ---------- hobbies, December 27, 2026 ----------
def flower_(c, c2, mid): return lambda d: (L(d, [(16, 30), (15, 18)], '#4c7a38', 2.2), P(d, [(15, 25), (24, 20), (22, 27)], '#6a9a48'), [E(d, 16 + math.cos(a) * 6.5, 11 + math.sin(a) * 6.5, 4.6, 4.6, c if i % 2 else c2) for i, a in enumerate([q * math.pi / 3 for q in range(6)])], E(d, 16, 11, 3.6, 3.6, mid))
for n_, c_, c2_, m_ in (('red', '#c8323c', '#e05458', '#3a2028'), ('blue', '#4a68d0', '#7090ec', '#f0e0a0'), ('yellow', '#e8b828', '#f8d860', '#9a5a24'), ('white', '#dcd8d0', '#fffaf0', '#f0c040')): item(n_ + 'flower', flower_(c_, c2_, m_))
def dye_(c, c2): return lambda d: (R(d, 9, 9, 23, 28, '#c8dce0'), R(d, 10, 14, 22, 27, c), R(d, 12, 15, 14, 25, c2), P(d, [(10, 5), (22, 5), (21, 10), (11, 10)], '#8a5a34'), P(d, [(6, 17), (12, 15), (11, 22), (5, 24)], '#e8dcc0'))
for n_, c_, c2_ in (('red', '#b8283a', '#e86070'), ('blue', '#2c50b8', '#6c90f0'), ('yellow', '#d8a820', '#fce070'), ('white', '#a8d0dc', '#f0fcff'), ('green', '#3c8a3c', '#80c868'), ('purple', '#7436a8', '#b478e0'), ('orange', '#d06a20', '#f8a858'), ('black', '#242030', '#565066')): item(n_ + 'dye', dye_(c_, c2_))
def rod_(c, c2): return lambda d: (L(d, [(4, 29), (16, 14), (27, 3)], c, 2.6), L(d, [(5, 28), (10, 21)], '#5a3a28', 4), L(d, [(27, 3), (28, 21)], '#e8e4d8', 1), E(d, 28, 22, 2.6, 3, c2), E(d, 12, 20, 3.2, 3.2, '#c8a24c'))
item('rod', rod_('#a87a4c', '#d04438')); item('brightrod', rod_('#58c0c8', '#f8e060'))
def rake_(c, c2): return lambda d: (L(d, [(5, 29), (20, 11)], '#a87a4c', 3), L(d, [(12, 5), (28, 17)], c, 3.4), [L(d, [(13 + i * 4.6, 6 + i * 3.4), (17 + i * 4.4, 1.5 + i * 3.4)], c2, 2) for i in range(4)])
item('rake', rake_('#7e7c84', '#a8a6ae')); item('rainrake', rake_('#4a80c8', '#90c8f8')); item('fairyrake', rake_('#a878d8', '#f4d0ff'))
def ham_(c, c2, x): return lambda d: (L(d, [(6, 29), (18, 13)], '#a87a4c', 3.4), P(d, [(10, 9), (17, 2), (29, 13), (22, 20)], c), P(d, [(10, 9), (17, 2), (20, 5), (13, 12)], c2), x and L(d, [(25, 2), (21, 9), (26, 9), (22, 16)], x, 1.8))
item('hammer', ham_('#74727c', '#a6a4b0', None)); item('stormhammer', ham_('#505c8c', '#8c9cd8', '#fff080')); item('quakehammer', ham_('#7c6048', '#b89470', '#f08a3c'))
def wrench_(c, c2): return lambda d: (L(d, [(7, 26), (20, 12)], c, 5), L(d, [(7, 25), (19, 12)], c2, 1.8), P(d, [(16, 11), (18, 3), (22, 2), (21, 8), (25, 11), (30, 10), (29, 15), (21, 17)], c), E(d, 7, 26, 4.4, 4.4, c), E(d, 7, 26, 1.9, 1.9, '#302830'))
item('wrench', wrench_('#7a6a60', '#b8a494')); item('moonwrench', wrench_('#6a68c0', '#c8c8ff'))
item('sketchbook', lambda d: (P(d, [(5, 6), (23, 3), (27, 26), (9, 30)], '#6c4430'), P(d, [(8, 8), (22, 5.5), (25, 24), (11, 27)], '#ece0c4'), L(d, [(12, 20), (13, 13), (17, 11), (20, 14), (20, 20)], '#40343c', 1.4), E(d, 15, 15, 1, 1, '#40343c'), L(d, [(20, 28), (30, 13)], '#d8a040', 2.4)))
item('blankrune', lambda d: (E(d, 16, 17, 11, 12.5, '#70727c'), E(d, 15, 15, 9, 10, '#9a9ca4'), E(d, 12, 11, 3.4, 3, '#c4c6cc')))
item('telescope', lambda d: (L(d, [(15, 16), (8, 30)], '#7a5236', 2.2), L(d, [(17, 16), (25, 30)], '#7a5236', 2.2), L(d, [(16, 16), (16, 30)], '#8a6244', 2.2), P(d, [(3, 17), (24, 3), (29, 10), (7, 23)], '#b8863c'), P(d, [(3, 17), (24, 3), (26, 5.5), (5, 19)], '#e8c070'), P(d, [(23, 2), (26, 1), (31, 10), (28, 12)], '#8a5c28')))
def lens_(c, c2): return lambda d: (E(d, 16, 16, 12.5, 12.5, '#b8863c'), E(d, 16, 16, 10, 10, c), P(d, [(9, 13), (14, 8), (17, 8), (10, 17)], c2))
item('clearlens', lens_('#a8d4e0', '#f4ffff')); item('moonlens', lens_('#7c78d0', '#dcd8ff')); item('starlens', lens_('#2c2860', '#ffe888'))
def wax_(c, c2): return lambda d: (R(d, 11, 14, 21, 28, c), R(d, 12, 15, 14, 27, c2), L(d, [(16, 14), (16, 10)], '#302428', 1.4), P(d, [(16, 1), (20, 8), (16, 12), (12, 8)], '#f8b040'), E(d, 16, 29, 8, 2, '#8a6244'))
item('goblincandle', wax_('#5c7a3c', '#90b060')); item('growcandle', wax_('#c88cb0', '#f0c0dc')); item('starcandle', wax_('#3c3c80', '#7c80d0'))
item('musicbox', lambda d: (P(d, [(4, 14), (28, 14), (28, 28), (4, 28)], '#8a4a34'), P(d, [(4, 14), (8, 5), (30, 5), (28, 14)], '#b86a48'), R(d, 6, 17, 26, 19, '#e0b050'), L(d, [(28, 21), (31, 21), (31, 26)], '#e0b050', 1.8), E(d, 16, 23, 2, 2, '#e0b050')))
item('snowglobe', lambda d: (E(d, 16, 14, 11, 11, '#a8d0e4'), P(d, [(12, 20), (16, 8), (20, 20)], '#3c7050'), P(d, [(6, 19), (26, 19), (23, 24), (9, 24)], '#f4f8ff'), R(d, 7, 24, 25, 29, '#7c4430'), [E(d, x, y, 1, 1, '#ffffff') for x, y in ((10, 11), (21, 8), (23, 14), (13, 6))]))
item('chinacat', lambda d: (E(d, 16, 22, 8, 8, '#f0ece4'), E(d, 16, 11, 7, 6, '#fffcf4'), P(d, [(9, 8), (10, 2), (15, 6)], '#f0ece4'), P(d, [(23, 8), (22, 2), (17, 6)], '#f0ece4'), E(d, 13, 11, 1, 1.4, '#304880'), E(d, 19, 11, 1, 1.4, '#304880'), L(d, [(11, 20), (16, 23), (21, 20)], '#4a68c0', 1.6)))
item('shipbell', lambda d: (E(d, 16, 6, 3, 3, '#8a5c28'), P(d, [(11, 8), (21, 8), (23, 20), (27, 25), (5, 25), (9, 20)], '#c8963c'), P(d, [(12, 9), (15, 9), (13, 23), (8, 24)], '#f0cc78'), E(d, 16, 27, 2.6, 2.6, '#7a5020')))
item('oldclock', lambda d: (P(d, [(6, 29), (6, 10), (16, 2), (26, 10), (26, 29)], '#6c4430'), E(d, 16, 15, 7.5, 7.5, '#e8dcc0'), L(d, [(16, 15), (16, 9.5)], '#302428', 1.4), L(d, [(16, 15), (20, 17)], '#302428', 1.4), R(d, 13, 24, 19, 28, '#c8963c')))
item('woodduck', lambda d: (E(d, 15, 21, 11, 7, '#a8743c'), E(d, 22, 11, 5.5, 5.5, '#3c7048'), P(d, [(26, 10), (31, 13), (26, 14)], '#e0a030'), P(d, [(3, 15), (9, 19), (5, 23)], '#8a5a2c'), E(d, 23.5, 10, 1, 1, '#101010'), E(d, 14, 20, 6, 3, '#c8965c')))
item('teapot', lambda d: (E(d, 15, 19, 9, 8.5, '#4468b0'), L(d, [(23, 20), (28, 13), (30, 12)], '#4468b0', 3), L(d, [(7, 15), (2, 17), (3, 23), (8, 24)], '#5c84d0', 2), R(d, 10, 9, 20, 11.5, '#7ca4ec'), E(d, 15, 8, 2, 2, '#e8f0ff'), E(d, 13, 17, 3, 3, '#dce8ff')))
item('oldboot', lambda d: (P(d, [(9, 4), (20, 4), (20, 18), (28, 22), (28, 28), (8, 28)], '#6c4a34'), P(d, [(10, 5), (14, 5), (13, 25), (9, 25)], '#8c6448'), R(d, 7, 27, 29, 30, '#302420'), [L(d, [(17, y), (21, y + 1)], '#d8c8a0', 1.2) for y in (8, 12, 16)]))
item('marblehead', lambda d: (E(d, 16, 12, 7.5, 9, '#d8d8dc'), P(d, [(12, 19), (20, 19), (22, 25), (10, 25)], '#c0c0c8'), R(d, 7, 25, 25, 29, '#9a9aa4'), E(d, 14, 11, 1.2, .8, '#80808c'), E(d, 19, 11, 1.2, .8, '#80808c'), P(d, [(16, 11), (18, 15), (15.5, 15)], '#b0b0bc')))
item('shipbottle', lambda d: (E(d, 13, 17, 11, 7.5, '#a8d0c8'), R(d, 22, 14.5, 29, 19.5, '#a8d0c8'), R(d, 28, 13.5, 31, 20.5, '#a87a4c'), P(d, [(6, 19), (20, 19), (17, 23), (9, 23)], '#7a4a30'), P(d, [(12, 18), (12, 11), (18, 17)], '#fffaf0')))
def star_(d, x, y, r): P(d, [(x + math.cos(a * math.pi / 4 - math.pi / 2) * (r if a % 2 == 0 else r * .32), y + math.sin(a * math.pi / 4 - math.pi / 2) * (r if a % 2 == 0 else r * .32)) for a in range(8)], w)
icon('fishcall', lambda d: (E(d, 17, 12, 8, 4.6, w), P(d, [(10, 12), (3, 7), (3, 17)], w), E(d, 21, 11, 1.2, 1.2, k_), L(d, [(3, 25), (9, 22), (15, 25), (21, 22), (28, 25)], w, 2.4)))
icon('runeflare', lambda d: (E(d, 16, 16, 9, 11, w), L(d, [(16, 9), (16, 23)], k_, 2.2), L(d, [(16, 11), (21, 15), (16, 18)], k_, 2.2), [L(d, [(16 + math.cos(a) * 13, 16 + math.sin(a) * 13), (16 + math.cos(a) * 15.5, 16 + math.sin(a) * 15.5)], w, 2) for a in [i * math.pi / 4 for i in range(8)]]))
icon('helping', lambda d: (L(d, [(7, 28), (18, 13)], w, 3), P(d, [(12, 9), (17, 4), (27, 13), (22, 18)], w), star_(d, 7, 8, 5), star_(d, 26, 26, 5)))
icon('starfall', lambda d: (star_(d, 20, 20, 9), star_(d, 8, 22, 5), L(d, [(14, 4), (18, 12)], w, 2), L(d, [(22, 3), (23, 10)], w, 2), L(d, [(5, 10), (7, 16)], w, 2)))
icon('comet', lambda d: (E(d, 23, 9, 6, 6, w), P(d, [(18, 5), (2, 27), (26, 15)], w), L(d, [(8, 13), (3, 20)], w, 1.6)))
icon('eclipse', lambda d: (E(d, 16, 16, 12, 12, w), E(d, 17.5, 15, 9.6, 9.6, k_)))
# dueling
icon('backfire', lambda d: (d.arc([6 * S, 6 * S, 26 * S, 26 * S], 200, 90, fill=w, width=int(3.4 * S)), P(d, [(17, 20), (17, 31), (9, 25.5)], w), star_(d, 16, 15, 4.5)))
icon('fumble', lambda d: (L(d, [(7, 27), (20, 14)], w, 3.4), E(d, 23, 11, 4, 4, w), L(d, [(5, 14), (9, 17)], w, 2), L(d, [(10, 7), (13, 12)], w, 2), L(d, [(24, 20), (29, 23)], w, 2), L(d, [(18, 22), (21, 28)], w, 2)))
icon('snare', lambda d: (d.arc([4 * S, 14 * S, 28 * S, 29 * S], 0, 360, fill=w, width=int(2.8 * S)), P(d, [(8, 17), (11, 6), (14, 16)], w), P(d, [(18, 16), (21, 6), (24, 17)], w), P(d, [(13, 27), (16, 18), (19, 27)], w)))
icon('decoy', lambda d: (P(d, [(4, 13), (11, 3), (17, 13)], w), E(d, 10.5, 15, 4, 3.6, w), P(d, [(4, 29), (10.5, 17), (17, 29)], w), L(d, [(18, 13), (23, 4), (29, 13), (18, 13)], w, 1.8), L(d, [(23, 17), (18, 29), (29, 29), (23, 17)], w, 1.8)))
icon('switch', lambda d: (L(d, [(4, 11), (22, 11)], w, 3), P(d, [(20, 5), (29, 11), (20, 17)], w), L(d, [(28, 22), (10, 22)], w, 3), P(d, [(12, 16), (3, 22), (12, 28)], w)))
icon('rod', lambda d: (L(d, [(4, 28), (24, 4)], w, 2.8), L(d, [(24, 4), (26, 20)], w, 1.2), E(d, 26, 22, 2.6, 2.6, w)))
icon('sash', lambda d: (P(d, [(5, 3), (12, 3), (28, 24), (24, 29)], w), [E(d, 11 + i * 5, 9 + i * 6.4, 1.9, 1.9, k_) for i in range(3)]))
icon('sketch', lambda d: (P(d, [(4, 5), (22, 5), (22, 28), (4, 28)], w), L(d, [(8, 20), (10, 12), (15, 12), (18, 20)], k_, 1.8), L(d, [(18, 26), (29, 9)], w, 3)))

# ---------- stations, steel and photography, December 27, 2026 ----------
_st = ramp(noise(N, [4, 16, 64]) * .6 + noise(N, [32])[:, :1] * .4, [(96, 104, 122), (128, 138, 156), (160, 170, 186)])
_st[Y % 32 == 0] = (64, 70, 86); _st[Y % 32 == 1] = (186, 196, 210); _st[(X % 32 == 0)] = (68, 74, 90); _st[(X % 32 == 1) & (Y % 32 > 1)] = (176, 186, 202)
_st[((X % 32 - 5) ** 2 + (Y % 32 - 5) ** 2 < 4) | ((X % 32 - 27) ** 2 + (Y % 32 - 5) ** 2 < 4)] = (196, 206, 220); save(_st, 'wall_steel')
save(shingle([(74, 82, 100), (106, 116, 136), (142, 152, 170)]), 'roof_steel')
WD, WL, ST, SL, SD, BR = '#8a5a38', '#b8804c', '#8c98ac', '#c8d2e0', '#5c6678', '#d8a848'
item('woodbench', lambda d: (P(d, [(2, 11), (26, 11), (30, 16), (5, 16)], WL), R(d, 5, 16, 30, 19, WD), R(d, 6, 19, 9, 30, WD), R(d, 25, 19, 28, 30, WD), R(d, 7, 24, 27, 26, WD), P(d, [(10, 13), (22, 10), (23, 12)], SL), R(d, 21, 8, 26, 12, '#6c4430')))
item('stonecutter', lambda d: (R(d, 4, 17, 28, 29, '#74727a'), R(d, 2, 14, 30, 18, '#a4a2a8'), [L(d, [(4, y), (28, y)], '#54525a', 1) for y in (22, 26)], E(d, 20, 9, 7, 7, '#b0aca6'), E(d, 20, 9, 2, 2, '#54525a'), R(d, 5, 7, 12, 14, '#c0beba')))
item('hobbytable', lambda d: (P(d, [(2, 15), (30, 15), (28, 19), (4, 19)], WL), R(d, 4, 19, 7, 30, WD), R(d, 25, 19, 28, 30, WD), [R(d, 5 + i * 6, 8, 9 + i * 6, 14, c) for i, c in enumerate(('#c83c40', '#4468d0', '#e8bc3c', '#58a858'))]))
item('camerabench', lambda d: (R(d, 2, 18, 30, 21, WL), R(d, 4, 21, 14, 30, WD), R(d, 26, 21, 28, 30, WD), L(d, [(2, 4), (16, 6), (30, 4)], '#d8ccb0', 1), [(R(d, 5 + i * 9, 6, 11 + i * 9, 13, '#f0ece0'), R(d, 6 + i * 9, 7, 10 + i * 9, 11, c)) for i, c in enumerate(('#6090b0', '#70985c', '#b88858'))], R(d, 6, 13.6, 14, 18, '#6c4430'), E(d, 10, 16, 1.8, 1.8, BR)))
item('forge', lambda d: (R(d, 3, 16, 22, 30, '#92462e'), [L(d, [(3, y), (22, y)], '#5c4a42', 1) for y in (20, 25)], P(d, [(4, 11), (21, 11), (16, 5), (9, 5)], '#5c5450'), R(d, 10, 1, 15, 6, '#92462e'), P(d, [(8, 16), (12, 10), (14, 13), (17, 11), (18, 16)], '#f8a030'), P(d, [(23, 20), (31, 19), (28, 23), (28, 26), (30, 28), (22, 28), (24, 25)], ST)))
item('ironstone', lambda d: (P(d, [(5, 22), (8, 9), (18, 5), (27, 12), (28, 23), (18, 28)], '#6c6a70'), P(d, [(8, 9), (18, 5), (17, 14), (9, 17)], '#8e8c92'), E(d, 13, 19, 3.4, 2.6, '#b8683c'), E(d, 21, 15, 3, 3.4, '#c87c48'), E(d, 20, 23, 2.2, 1.6, '#b8683c'), E(d, 12, 12, 1.6, 1.4, '#d8945c')))
item('charcoal', lambda d: (P(d, [(4, 20), (16, 14), (20, 20), (8, 27)], '#2c2a30'), P(d, [(4, 20), (16, 14), (17, 16), (5, 22)], '#4c4a54'), P(d, [(12, 14), (24, 6), (29, 12), (18, 20)], '#36343c'), P(d, [(12, 14), (24, 6), (25, 8), (13, 16)], '#5c5a66'), E(d, 24, 22, 4, 3.4, '#28262c')))
item('steel', lambda d: (P(d, [(3, 21), (9, 13), (29, 13), (24, 21)], SL), P(d, [(3, 21), (24, 21), (24, 27), (3, 27)], ST), P(d, [(24, 21), (29, 13), (29, 19), (24, 27)], SD), L(d, [(10, 16), (23, 16)], '#f4f8ff', 1.4)))
def sword_(b, b2, g): return lambda d: (P(d, [(10, 19), (13, 22), (29, 6), (30, 2), (26, 3)], b), P(d, [(10, 19), (11.5, 20.5), (29, 3), (26, 3)], b2), P(d, [(6, 16), (9, 14.5), (17.5, 23), (16, 26)], BR), L(d, [(9.5, 22.5), (4.5, 27.5)], '#6c4430', 3.4), E(d, 4, 28, 2.5, 2.5, g))
item('steelsword', sword_(ST, SL, BR)); item('embersword', sword_('#e8602c', '#fcc060', '#e84830')); item('frostsword', sword_('#6cbce4', '#e0f8ff', '#70c8f0')); item('stormsword', sword_('#8470d8', '#dcd0ff', '#f4e060'))
item('steelhammer', ham_(ST, SL, None)); item('steelrake', rake_(ST, SL))
item('woodspan', lambda d: ([P(d, [(1 + i * 5, 20 - 5 * math.sin((i + .3) / 6 * math.pi)), (5 + i * 5, 20 - 5 * math.sin((i + 1) / 6 * math.pi)), (5 + i * 5, 24 - 5 * math.sin((i + 1) / 6 * math.pi)), (1 + i * 5, 24 - 5 * math.sin((i + .3) / 6 * math.pi))], WL if i % 2 else WD) for i in range(6)], A(d, 16, 30, 17, 215, 325, 1.6, ) if False else L(d, [(1, 12), (9, 9), (16, 8), (23, 9), (31, 12)], '#d8c090', 1.6), [L(d, [(x, y), (x, y + 10)], WD, 1.6) for x, y in ((2, 11), (16, 7), (30, 11))]))
item('steelspan', lambda d: (P(d, [(1, 18), (16, 13), (31, 18), (31, 21), (16, 16), (1, 21)], SL), A(d, 16, 34, 16, 205, 335, 2) if False else L(d, [(1, 29), (6, 22), (16, 18), (26, 22), (31, 29)], SD, 2.4), [L(d, [(x, y), (x, y - 8)], ST, 1.6) for x, y in ((2, 18), (9, 16), (16, 13), (23, 16), (30, 18))], L(d, [(2, 10), (16, 5), (30, 10)], ST, 1.8)))
item('swordrack', lambda d: (R(d, 5, 3, 8, 29, WD), R(d, 24, 3, 27, 29, WD), [(R(d, 7, y, 30, y + 2, SL), R(d, 1, y, 7, y + 2, '#6c4430'), R(d, 7, y - 2, 8.6, y + 4, BR)) for y in (8, 15, 22)]))
item('steellamp', lambda d: (R(d, 14.6, 12, 17.4, 28, SD), R(d, 10, 27, 22, 30, ST), R(d, 11, 4, 21, 13, '#fcd880'), L(d, [(11, 4), (11, 13)], SD, 1.6), L(d, [(21, 4), (21, 13)], SD, 1.6), P(d, [(9, 4), (23, 4), (16, 0)], ST)))
item('steelgate', lambda d: ([(L(d, [(x, 7), (x, 28)], ST, 2), P(d, [(x - 2, 8), (x + 2, 8), (x, 3)], SL)) for x in (4, 10, 16, 22, 28)], L(d, [(2, 12), (30, 12)], SD, 2.2), L(d, [(2, 24), (30, 24)], SD, 2.2)))
item('steelchair', lambda d: (L(d, [(8, 3), (8, 29)], ST, 2), L(d, [(22, 17), (24, 29)], ST, 2), P(d, [(8, 15), (20, 14), (24, 18), (9, 19)], WL), L(d, [(8, 4), (18, 3), (19, 14)], ST, 2), L(d, [(13, 4), (13, 15)], SL, 1.4)))
item('camera', lambda d: (R(d, 3, 10, 29, 26, '#6c4030'), R(d, 3, 10, 29, 12.4, WL), R(d, 3, 24, 29, 26, WL), R(d, 11, 5, 21, 10, BR), E(d, 16, 18, 7, 7, BR), E(d, 16, 18, 5, 5, '#3c5478'), E(d, 14, 16, 1.6, 1.6, '#e8f4ff'), E(d, 26, 8.4, 1.8, 1.8, '#c83c40')))
item('frame', lambda d: (R(d, 2, 4, 30, 28, WD), R(d, 4, 6, 28, 26, WL), R(d, 7, 9, 25, 23, '#90bcd8'), P(d, [(7, 23), (13, 14), (18, 20), (21, 17), (25, 23)], '#5c8850'), E(d, 21, 12, 1.8, 1.8, '#fcf0b0')))
def film_(c, c2): return lambda d: (R(d, 4, 8, 15, 27, c), R(d, 4, 13, 15, 22, c2), R(d, 3, 6, 16, 9, ST), R(d, 3, 26, 16, 29, ST), R(d, 7, 3, 12, 6, SD), R(d, 15, 11, 29, 24, '#4c3428'), [(R(d, 17 + i * 4, 12, 19 + i * 4, 14, '#d8b48c'), R(d, 17 + i * 4, 21, 19 + i * 4, 23, '#d8b48c')) for i in range(3)])
item('film', film_('#d8a030', '#c04830')); item('moonfilm', film_('#5058b0', '#d8d8ff')); item('fairyfilm', film_('#c878c8', '#ffe8a0'))
item('lensglass', lambda d: (E(d, 16, 16, 12, 12, '#98c0cc'), E(d, 15, 15, 10, 10, '#c8e8f0'), P(d, [(8, 12), (13, 7), (16, 7), (9, 16)], '#ffffff')))
def cam_(c, c2, ring=SD, more=None): return lambda d: (E(d, 16, 16, 13.5, 13.5, ring), E(d, 16, 16, 11.4, 11.4, ST), E(d, 16, 16, 9, 9, c), E(d, 16, 17, 5.4, 5.4, c2), E(d, 12, 11.5, 2.2, 2, '#ffffff'), more and more(d))
item('plainlens', cam_('#34507c', '#5c84b8')); item('tapelens', cam_('#40306c', '#7850b0', more=lambda d: [L(d, [(8, y), (24, y)], '#d050a0' if y % 2 else '#50d0d0', 1) for y in (14, 19, 22)]))
item('flashlens', cam_('#90a8c8', '#e8f4ff', '#c0c8d4', lambda d: P(d, [(16, 8), (18, 14), (24, 16), (18, 18), (16, 24), (14, 18), (8, 16), (14, 14)], '#ffffff')))
item('reellens', cam_('#94501c', '#e8a040', '#6c4430', lambda d: L(d, [(20, 8), (19, 24)], '#ffe8b0', 1))); item('fliplens', cam_('#3c88a8', '#80d0e0', '#b8c4d0', lambda d: [R(d, x, y, x + 2.6, y + 2.6, '#c0f0f8') for x, y in ((14, 14), (18, 18), (12, 20))]))
item('greenlens', cam_('#40602c', '#88a83c', '#a8a498', lambda d: [R(d, x, y, x + 3, y + 3, '#c4d068') for x, y in ((13, 13), (16, 16), (13, 19), (19, 13))])); item('instantlens', cam_('#a88c78', '#e0c8b0', '#f0ece0')); item('tinlens', cam_('#4c4844', '#a49c90', '#746858'))
item('pinklens', cam_('#b83868', '#f880b0')); item('nightlens', cam_('#1c6844', '#60e8a0', '#2c3430')); item('dreamlens', cam_('#6c40a0', '#c090f0', more=lambda d: A(d, 19, 15, 6, 0, 360, 1.4) if False else E(d, 20, 14, 3.4, 3.4, '#f0a0c8')))
item('farglass', lambda d: (P(d, [(3, 21), (20, 8), (26, 15), (8, 27)], SD), P(d, [(3, 21), (20, 8), (22, 10), (5, 23)], ST), E(d, 24, 11, 6, 6.6, BR), E(d, 24, 11, 4.4, 5, '#a8d4e8'), E(d, 22.6, 9, 1.4, 1.4, '#ffffff')))
item('softshutter', lambda d: (E(d, 16, 16, 13, 13, '#2c2430'), [P(d, [(16 + math.cos(a) * 11.5, 16 + math.sin(a) * 11.5), (16 + math.cos(a + 1.2) * 11.5, 16 + math.sin(a + 1.2) * 11.5), (16 + math.cos(a + 1.5) * 3.6, 16 + math.sin(a + 1.5) * 3.6)], '#6c5c74' if i % 2 else '#54465c') for i, a in enumerate([k * math.pi / 3 for k in range(6)])], E(d, 16, 16, 3, 3, '#c8b8d0')))
icon('flashbulb', lambda d: (E(d, 16, 13, 6.4, 6.4, w), R(d, 13, 20, 19, 25, w), R(d, 14, 26, 18, 28, w), [L(d, [(16 + math.cos(a) * 9.5, 13 + math.sin(a) * 9.5), (16 + math.cos(a) * 13, 13 + math.sin(a) * 13)], w, 2.2) for a in (-math.pi, -2.4, -math.pi / 2, -.75, 0)]))
icon('develop', lambda d: (P(d, [(3, 17), (29, 17), (26, 28), (6, 28)], w), P(d, [(9, 14), (21, 3), (28, 11), (22, 16), (10, 16)], w), P(d, [(14, 13), (21, 6.6), (24.6, 11), (20, 14.4)], k_)))
icon('stepin', lambda d: (R(d, 3, 3, 29, 29, w), R(d, 6, 6, 26, 26, k_), E(d, 16, 11, 2.8, 2.8, w), P(d, [(13, 15), (19, 15), (20, 21), (22, 31), (18, 31), (16, 24), (14, 31), (10, 31), (12, 21)], w)))
icon('thirdeye', lambda d: (P(d, [(2, 16), (9, 9), (16, 7), (23, 9), (30, 16), (23, 23), (16, 25), (9, 23)], w), E(d, 16, 16, 6.4, 6.4, k_), E(d, 16, 16, 3.6, 3.6, w), L(d, [(16, 1), (16, 4)], w, 2.4), L(d, [(6, 3), (8, 6)], w, 2.4), L(d, [(26, 3), (24, 6)], w, 2.4)))
icon('daydream', lambda d: (E(d, 11, 13, 7, 6, w), E(d, 20, 11, 8, 7, w), E(d, 24, 16, 5, 4.4, w), R(d, 9, 14, 24, 20, w), E(d, 10, 24, 2.8, 2.4, w), E(d, 6, 29, 1.7, 1.5, w), E(d, 17, 13, 3.6, 3.6, k_)))
icon('prev', lambda d: P(d, [(21, 4), (21, 28), (7, 16)], w)); icon('next', lambda d: P(d, [(11, 4), (11, 28), (25, 16)], w))

# bows and grids
def bow_(c, c2): return lambda d: (A(d, 9, 23, 19, 268, 362, 3.2) if False else L(d, [(8, 3), (17, 5), (25, 12), (28, 22), (27, 28)], c, 3.4), L(d, [(8, 3), (27, 28)], '#e8e0c8', 1.1), L(d, [(20, 7.6), (25, 13)], c2, 4), L(d, [(6, 25), (24, 9)], '#b8804c', 1.6), P(d, [(27, 6), (21.5, 8), (25, 12)], ST), P(d, [(3, 27), (6, 22), (9, 25)], '#d84c48'))
item('bow', bow_('#a06c40', '#6c4430')); item('fairybow', bow_('#b890e0', '#f8c8f0'))
def arrow_(c, c2): return lambda d: (L(d, [(6, 26), (25, 7)], '#b8804c', 2), P(d, [(30, 2), (21, 6), (26, 11)], c), P(d, [(30, 2), (21, 6), (24, 8)], c2), P(d, [(2, 24), (7, 19), (11, 21), (6, 26)], '#d84c48'), P(d, [(8, 30), (13, 25), (11, 21), (6, 26)], '#e8dcc0'))
item('arrow', arrow_(ST, SL)); item('emberarrow', arrow_('#e8602c', '#fcc060')); item('frostarrow', arrow_('#6cbce4', '#e0f8ff')); item('stormarrow', arrow_('#8470d8', '#f4e060'))
def spear_(c, c2, x=None): return lambda d: (L(d, [(3, 29), (23, 9)], '#a87a4c', 2.8), L(d, [(20, 12), (23, 9)], '#d8c090', 3.8), P(d, [(31, 1), (20, 6), (26, 12)], c), P(d, [(31, 1), (20, 6), (23, 9)], c2), x and x(d))
item('spear', spear_('#74727c', '#a6a4b0')); item('homespear', spear_('#8470d8', '#dcd0ff', lambda d: (P(d, [(18, 14), (22, 18), (17, 20)], '#a080f0'), P(d, [(15, 17), (18, 22), (13, 22)], '#8060d8')))); item('sharkspear', spear_('#e8e8e0', '#ffffff', lambda d: (P(d, [(21, 1), (18, 8), (22, 8)], '#f0f0e8'), P(d, [(31, 11), (24, 11), (24, 14)], '#d0d0c8'))))
item('glider', lambda d: (P(d, [(16, 4), (1, 17), (16, 14)], '#e08858'), P(d, [(16, 4), (31, 17), (16, 14)], '#c06840'), L(d, [(1, 17), (16, 4), (31, 17)], '#8a5a38', 1.8), L(d, [(8, 15), (12, 26)], '#d8c090', 1), L(d, [(24, 15), (20, 26)], '#d8c090', 1), L(d, [(10, 26), (22, 26)], '#8a5a38', 2.4)))
item('greedhammer', ham_('#d8a030', '#fce080', '#5c7038')); item('vinerake', rake_('#4c8a3c', '#90d070'))
item('bookshelf', lambda d: (R(d, 4, 2, 28, 30, WD), [(R(d, 6, y, 26, y + 7, '#4c3020'), [R(d, 6.6 + i * 3.2, y + (i * 7 % 3), 9.2 + i * 3.2, y + 7, c) for i, c in enumerate(cs)]) for y, cs in ((4, ('#9c3c3c', '#3c5490', '#c89c40', '#4c8050', '#7c4c90', '#d8c8a0')), (13, ('#4c8050', '#d8c8a0', '#9c3c3c', '#7c4c90', '#3c5490', '#c89c40')), (22, ('#3c5490', '#9c3c3c', '#7c4c90', '#c89c40', '#d8c8a0', '#4c8050')))]))
item('birdhouse', lambda d: (R(d, 15, 20, 17.6, 31, WD), R(d, 9, 11, 23, 22, '#d07858'), P(d, [(6, 12), (16, 2), (26, 12)], '#6c88b0'), E(d, 16, 15, 2.8, 2.8, '#201820'), L(d, [(16, 20), (20, 20)], WD, 1.6)))
item('wardrobe', lambda d: (R(d, 5, 4, 27, 28, WD), R(d, 3, 2, 29, 5, WL), R(d, 4, 27, 28, 30, WL), R(d, 7, 7, 15, 26, WL), R(d, 17, 7, 25, 26, WL), R(d, 8.6, 9, 13.4, 16, WD), R(d, 18.6, 9, 23.4, 16, WD), E(d, 14, 18, 1.2, 1.2, BR), E(d, 18, 18, 1.2, 1.2, BR)))
item('grandbed', lambda d: (R(d, 3, 2, 5, 30, WD), R(d, 27, 2, 29, 30, WD), R(d, 3, 3, 29, 6, '#6c50b0'), P(d, [(5, 6), (10, 6), (7, 15), (5, 18)], '#8468c8'), P(d, [(27, 6), (22, 6), (25, 15), (27, 18)], '#8468c8'), R(d, 5, 19, 27, 26, '#e8e8f4'), R(d, 5, 22, 27, 27, '#a8a8d0'), R(d, 8, 16, 15, 20, '#ffffff'), R(d, 17, 16, 24, 20, '#ffffff')))
item('longtable', lambda d: (P(d, [(1, 12), (27, 12), (31, 17), (4, 17)], WL), P(d, [(7, 13), (22, 13), (24, 16), (9, 16)], '#b84448'), R(d, 4, 17, 31, 19, WD), [R(d, x, 19, x + 2.6, 28, WD) for x in (5, 16, 27)], R(d, 15, 7, 17, 13, '#f0ecd8'), P(d, [(16, 3), (17.6, 6), (16, 8), (14.4, 6)], '#f8b040')))
item('throne', lambda d: (P(d, [(8, 26), (8, 6), (16, 1), (24, 6), (24, 26)], WD), R(d, 11, 9, 21, 20, '#b03848'), P(d, [(16, 2.6), (18, 5.4), (16, 8), (14, 5.4)], '#90f0ff'), R(d, 6, 18, 26, 22, WL), R(d, 6, 22, 26, 28, WD), R(d, 4, 28, 28, 31, WL), E(d, 6.6, 17, 2, 2, BR), E(d, 25.4, 17, 2, 2, BR)))

# ---------- the living world ----------
rng = np.random.default_rng(41); random.seed(41)
_y, _x = np.mgrid[0:64, 0:64]; rib = .5 + .5 * np.cos(_x / 64 * math.tau * 8); v = rib * .8 + noise(64, [8, 32]) * .2
a = ramp(v, [(44, 84, 50), (78, 130, 70), (122, 170, 96)])
for i in range(8):
    for j in range(8): a[(j * 8 + (i % 2) * 4) % 64, i * 8] = (236, 226, 190); a[(j * 8 + 1 + (i % 2) * 4) % 64, (i * 8 + 1) % 64] = (210, 196, 150)
save(a, 'cactus')
a = ramp(noise(64, [4, 16, 32]), [(196, 192, 184), (226, 224, 216), (244, 242, 236)])
for i in range(26):
    y0, x0, w0 = random.randint(0, 63), random.randint(0, 63), random.randint(4, 17)
    for k in range(w0): a[y0, (x0 + k) % 64] = (52, 46, 48)
    if w0 > 11:
        for k in range(3, w0 - 3): a[(y0 + 1) % 64, (x0 + k) % 64] = (74, 66, 66)
save(a, 'birchbark')
def small(name, n, fn):
    im = Image.new('RGBA', (n * 8, n * 8)); d = ImageDraw.Draw(im); fn(d, n * 8 / 16); a = np.array(im.resize((n, n), Image.BOX)); a[..., 3] = np.where(a[..., 3] > 110, 255, 0); Image.fromarray(a).save(f'{G}/textures/{name}.png')
def e(d, k, x, y, r, r2, c): d.ellipse([(x - r) * k, (y - r2) * k, (x + r) * k, (y + r2) * k], fill=c)
WH = (255, 255, 255, 255)
small('speck', 4, lambda d, k: e(d, k, 8, 8, 7.6, 7.6, WH))
small('fluff', 16, lambda d, k: [d.line([8 * k, 9 * k, (8 + math.cos(t) * 7) * k, (7 + math.sin(t) * 6) * k], fill=WH, width=int(k * .9)) for t in [i * math.tau / 9 for i in range(9)]] + [e(d, k, 8, 9, 2, 2, (200, 180, 140, 255))])
small('flake', 8, lambda d, k: [d.line([(8 - math.cos(t) * 7.5) * k, (8 - math.sin(t) * 7.5) * k, (8 + math.cos(t) * 7.5) * k, (8 + math.sin(t) * 7.5) * k], fill=WH, width=int(k * 2.8)) for t in (0, math.pi / 3, math.tau / 3)])
small('aleaf', 16, lambda d, k: (d.polygon([(8 * k, 1 * k), (13 * k, 6 * k), (11 * k, 12 * k), (8 * k, 15 * k), (5 * k, 12 * k), (3 * k, 6 * k)], fill=WH), d.line([8 * k, 2 * k, 8 * k, 15 * k], fill=(190, 170, 150, 255), width=int(k))))
small('abean', 16, lambda d, k: (e(d, k, 8, 5.4, 4.4, 4.2, WH), e(d, k, 8, 10.6, 4.4, 4.2, WH), e(d, k, 6.4, 5, 1.2, 1.8, (255, 255, 235, 255)), e(d, k, 11.8, 8, 1.5, 1.7, (170, 150, 140, 255))))
small('print', 16, lambda d, k: (e(d, k, 8, 5, 3.6, 4.6, WH), e(d, k, 8, 12.6, 2.8, 2.8, WH)))
small('ring', 16, lambda d, k: d.ellipse([k, k, 15 * k, 15 * k], outline=(214, 236, 248, 255), width=int(1.5 * k)))
item('cactusfruit', lambda d: (E(d, 15, 18, 8.5, 10.5, '#c8286a'), E(d, 13, 14, 3.4, 5, '#ec6a9c'), E(d, 16, 8, 5, 2.4, '#8ab050'), [E(d, a_, b_, .9, .9, '#ffe8b0') for a_, b_ in ((10, 20), (15, 23), (20, 19), (17, 14), (20, 25))]))
item('cactuswater', jar_('#e85a90', '#ffb0cc')); item('cactusjam', jar_('#c01c60', '#f06098', '#e8d078'))
def coin_(d, x, y, r): E(d, x, y, r, r * .92, '#a8701c'); E(d, x - .6, y - .8, r * .9, r * .8, '#f4c83c'); E(d, x - .6, y - .8, r * .6, r * .52, '#d89c28'); L(d, [(x - .6, y - r * .4 - .8), (x - .6, y + r * .3 - .8)], '#fff0a0', 1.3)
item('gold', lambda d: (coin_(d, 20, 20, 9), coin_(d, 12, 13, 9.5)))
item('goldpot', lambda d: ([E(d, x, y, 4.4, 3, c) for x, y, c in ((8, 11, '#d89c28'), (24, 11, '#d89c28'), (12, 8, '#f4c83c'), (20, 8, '#f0bc34'), (16, 5, '#ffe070'), (16, 11, '#f4c83c'))], E(d, 16, 20, 12.5, 9.5, '#2c2c38'), R(d, 3.4, 12, 28.6, 15, '#444456'), E(d, 10, 19, 2, 4, '#6a6a80'), R(d, 7, 27, 10, 31, '#22222c'), R(d, 22, 27, 25, 31, '#22222c')))
item('easel', lambda d: (L(d, [(16, 2), (6, 31)], '#8a5c38', 2.4), L(d, [(16, 2), (26, 31)], '#8a5c38', 2.4), R(d, 4, 7, 28, 22, '#f2ead6'), P(d, [(4, 22), (12, 13), (18, 19), (22, 15), (28, 22)], '#4c9a5a'), E(d, 22, 11, 2.4, 2.4, '#f4b83c'), R(d, 3, 22, 29, 24.4, '#b8804c')))
item('goldpaint', paint_('#e0a828', '#fff0a0'))
print('living ok')

# ---------- Hell, the Demon Castle and Ossify ----------
v = noise(N, [4, 8, 32, 64]); a = ramp(v, [(38, 26, 30), (62, 42, 44), (88, 62, 60), (116, 84, 76)]); a[np.abs(noise(N, [5, 11]) - .5) < .022] = (24, 14, 18); save(a, 'cinder')
def redwall(name, cols, mortar, bh, bw):
    a = np.zeros((N, N, 3)); n = noise(N, [8, 32, 64])
    for y in range(N):
        for x in range(N):
            r_ = y // bh; xx = (x + (r_ % 2) * bw // 2) % N; h = random.Random(r_ * 57 + xx // bw * 13).random(); ex, ey = xx % bw, y % bh
            a[y, x] = mortar if ey == 0 or ex == 0 else np.array(cols[int(h * len(cols))], float) * (.84 + .3 * n[y, x]) * (1.2 if ey == 1 else (.74 if ey == bh - 1 or ex == bw - 1 else 1))
    save(a, name)
redwall('hellbrick', [(206, 30, 24), (226, 44, 28), (184, 22, 24), (214, 36, 34)], (52, 10, 16), 8, 16)
redwall('hellstone', [(46, 36, 44), (56, 44, 52), (40, 32, 40)], (16, 10, 14), 16, 32)
v = noise(N, [4, 16, 64]); a = ramp(v, [(34, 26, 32), (50, 38, 46), (64, 50, 58)]); q = (X % 32 == 0) | (Y % 32 == 0); a[q] = (150, 26, 20); a[(X % 32 == 1) | (Y % 32 == 1)] *= 1.25; save(a, 'helltile')
v = noise(N, [8, 32, 64]); a = ramp(v, [(120, 10, 18), (156, 16, 22), (182, 24, 26)]); a[(X < 5) | (X > 58)] = (226, 164, 40); a[((X > 6) & (X < 9)) | ((X > 54) & (X < 57))] = (70, 6, 12); save(a, 'hellcarpet')
a = np.zeros((N, N, 3)); f = noise(N, [8, 32])
for y in range(N): # his scales: big pointed plates that overlap like roof tiles, light on the lip, dark in the gaps
    for x in range(N):
        best = None
        for r_ in range(y // 11 - 2, y // 11 + 2): # the lower rows lie under the upper ones
            cx = 8 + (8 if r_ % 2 else 0); dx = (x - cx + 8) % 16 - 8; dy = y - r_ * 11; lim = 17 - abs(dx) ** 1.55 * .42
            if 0 <= dy < lim: best = (dx, dy, lim); break
        if best is None: a[y, x] = (52, 6, 12); continue
        dx, dy, lim = best; e_ = lim - dy; k = .62 + .5 * dy / 17 + (.24 if 1.2 < e_ < 3 else 0) - (.42 if e_ <= 1.2 else 0) + (.14 if abs(dx) < 1.2 and dy > 5 else 0) - .16 * f[y][x]; a[y, x] = (218 * k, 30 * k, 26 * k)
save(a, 'redscale')
v = noise(N, [4, 16, 64]) * .75 + .25 * Y / N; a = ramp(v, [(232, 200, 84), (214, 172, 56), (168, 118, 36), (96, 62, 26)]); a[noise(N, [7, 21]) > .82] = (84, 54, 22); save(a, 'grosstooth')
def spiral(d, k, x, y, rx, ry, turns, c, wd):
    pts = [((x + math.cos(t) * rx * t / (turns * math.tau)) * k, (y + math.sin(t) * ry * t / (turns * math.tau)) * k) for t in np.linspace(.4, turns * math.tau, 90)]; d.line(pts, fill=c, width=int(wd * k), joint='curve')
def tyrant(d, k, ox, oy, s, red, dark, eye, tooth): # his face, flat, the way he likes to have it painted
    def p(pts): return [((ox + x * s) * k, (oy + y * s) * k) for x, y in pts]
    for m in (-1, 1): d.polygon(p([(m * 5, -8.5), (m * 9.5, -10.5), (m * 11.8, -15.5), (m * 13.6, -10), (m * 12.2, -4.6), (m * 8.6, -4)]), fill=dark)
    d.ellipse([(ox - 10.5 * s) * k, (oy - 10 * s) * k, (ox + 10.5 * s) * k, (oy + 10 * s) * k], fill=red)
    for m in (-1, 1): d.ellipse([(ox + (m * 3.9 - 2.6) * s) * k, (oy - 7.2 * s) * k, (ox + (m * 3.9 + 2.6) * s) * k, (oy + 1.6 * s) * k], fill=eye); spiral(d, k, ox + m * 3.9 * s, oy - 2.8 * s, 2.3 * s, 4 * s, 3.5, dark, .75 * s)
    d.polygon(p([(-8.6, 0), (-6.6, 3), (6.6, 3), (8.6, 0), (6.6, 6.6), (3, 8), (-3, 8), (-6.6, 6.6)]), fill=dark)
    for i in range(5): d.polygon(p([(-6 + i * 2.4, 3), (-3.6 + i * 2.4, 3), (-4.8 + i * 2.4 + (i % 2) * .5, 5.6 + (i % 3) * .6)]), fill=tooth)
def sheet_(name, w, h, fn, cut=None):
    k = 8; im = Image.new('RGBA', (w * k, h * k)); fn(ImageDraw.Draw(im), k); a = np.array(im.resize((w, h), Image.BOX)).astype(float); n_ = np.random.default_rng(5).random((h, w))[..., None]; a[..., :3] *= .86 + .2 * n_
    a[..., 3] = np.where(a[..., 3] > 120, 255, 0); Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(f'{G}/textures/{name}.png')
def banner_(d, k):
    d.polygon([(0, 0), (64 * k, 0), (64 * k, 150 * k), (54 * k, 159 * k), (43 * k, 148 * k), (32 * k, 159 * k), (20 * k, 149 * k), (9 * k, 158 * k), (0, 146 * k)], fill='#1c1218')
    for x in (3, 58): d.rectangle([x * k, 0, (x + 3) * k, 150 * k], fill='#e0a02c')
    d.rectangle([0, 6 * k, 64 * k, 10 * k], fill='#e0a02c'); tyrant(d, k, 32, 62, 1.72, '#d8281e', '#3a0c12', '#f4c83c', '#f4d870'); [d.polygon([(x * k, 100 * k), ((x + 6) * k, 100 * k), ((x + 3) * k, 118 * k)], fill='#d8281e') for x in range(11, 50, 9)]
sheet_('hellbanner', 64, 160, banner_)
def portrait_(d, k):
    d.rectangle([0, 0, 96 * k, 120 * k], fill='#b87c24'); d.rectangle([3 * k, 3 * k, 93 * k, 117 * k], fill='#f0c04c'); d.rectangle([7 * k, 7 * k, 89 * k, 113 * k], fill='#6c3c14'); d.rectangle([9 * k, 9 * k, 87 * k, 111 * k], fill='#38141c')
    for i in range(14): t = i / 14 * math.tau; d.polygon([(48 * k, 50 * k), ((48 + math.cos(t) * 90) * k, (50 + math.sin(t) * 90) * k), ((48 + math.cos(t + .22) * 90) * k, (50 + math.sin(t + .22) * 90) * k)], fill='#7a1c1c')
    d.rectangle([0, 0, 96 * k, 7 * k], fill='#e0a838'); d.rectangle([0, 113 * k, 96 * k, 120 * k], fill='#9c641c'); d.rectangle([0, 0, 7 * k, 120 * k], fill='#e0a838'); d.rectangle([89 * k, 0, 96 * k, 120 * k], fill='#9c641c')
    for m in (-1, 1): d.line([((48 + m * 16) * k, 62 * k), ((48 + m * 31) * k, 60 * k), ((48 + m * 31) * k, 92 * k)], fill='#b81e1a', width=8 * k, joint='curve'); [d.polygon([((48 + m * 31) * k, 88 * k), ((48 + m * 31 + q * 8 - 3) * k, 100 * k), ((48 + m * 31 + q * 8 + 4) * k, 98 * k)], fill='#b81e1a') for q in (-1, 0, 1)]; d.line([((48 + m * 8) * k, 74 * k), ((48 + m * 8) * k, 88 * k)], fill='#701418', width=2 * k)
    tyrant(d, k, 48, 58, 1.95, '#d8281e', '#2c0a10', '#f8e08c', '#ecc850')
sheet_('ossiportrait', 96, 120, portrait_)
item('tyranthorn', lambda d: (P(d, [(9, 20), (15, 25), (24, 21), (30, 12), (30, 2), (25, 9), (18, 14)], '#5a1018'), P(d, [(9, 20), (12, 22), (22, 16), (28, 9), (30, 2), (25, 9), (18, 14)], '#d8321e'), L(d, [(14, 20), (22, 15)], '#ffb040', 1.4), P(d, [(6, 17), (9.5, 14.5), (18, 24), (15, 27)], '#e0a02c'), L(d, [(10, 22.5), (4, 28)], '#2c1a20', 3.6), E(d, 3.8, 28.4, 2.6, 2.6, '#f4c83c')))
icon('horde', lambda d: [(P(d, [(x - 5 * s, y - 2 * s), (x - 6.4 * s, y - 8 * s), (x - 2 * s, y - 5 * s), (x + 2 * s, y - 5 * s), (x + 6.4 * s, y - 8 * s), (x + 5 * s, y - 2 * s)], w), E(d, x, y, 5.4 * s, 5 * s, w), E(d, x - 2 * s, y - 1 * s, 1.1 * s, 1.5 * s, (0, 0, 0, 0)), E(d, x + 2 * s, y - 1 * s, 1.1 * s, 1.5 * s, (0, 0, 0, 0)), P(d, [(x - 3.4 * s, y + 1.6 * s), (x + 3.4 * s, y + 1.6 * s), (x, y + 3.8 * s)], (0, 0, 0, 0))) for x, y, s in ((16, 11, 1.25), (7, 24, .95), (25, 24, .95))])
icon('ossify', lambda d: tyrant(d, 1, 16 * S, 18.5 * S, S * 1.08, w, w, (0, 0, 0, 0), w))
print('hell ok')

# the Mullet Eagle and By Your Side, 2026-12-27
_y, _x = np.mgrid[0:64, 0:64]; _row = _y // 10; _cx = (_x + (_row % 2) * 8) % 16 - 7.5; _cy = _y % 10; _r = np.random.default_rng(77)
_e = np.hypot(_cx / 8.2, (_cy - 1) / 10.5); _s = np.zeros((64, 64, 3)); _s[:] = (176, 168, 158); _s *= (1.12 - .42 * np.clip(_e, 0, 1) ** 2)[..., None]; _s[_e > .97] = (84, 76, 72); _s[(np.abs(_cx) < .6) & (_cy < 8)] *= .8
Image.fromarray(np.clip(_s + _r.normal(0, 7, (64, 64, 1)), 0, 255).astype('uint8')).save(f'{G}/textures/plume.png')
_s = np.zeros((64, 64, 3)); _s[:] = (66, 96, 150); _s += ((_x + _y) % 4 < 2)[..., None] * np.array([14, 16, 20]); _s += _r.normal(0, 9, (64, 64, 1)); _s[:, 30:32] = (40, 58, 98)
for _q in (28, 34): _s[::3, _q] = (222, 164, 72)
Image.fromarray(np.clip(_s, 0, 255).astype('uint8')).save(f'{G}/textures/denim.png')
item('proudfeather', lambda d: (P(d, [(6, 28), (9, 16), (20, 4), (28, 2), (26, 12), (15, 24)], '#5c3e2c'), P(d, [(20, 4), (28, 2), (26, 12), (21, 14)], '#f4f0e4'), L(d, [(4, 30), (24, 6)], '#d8c8a8', 1.6), L(d, [(11, 17), (15, 17)], '#3c281c', 1.2), L(d, [(12, 22), (16, 21)], '#3c281c', 1.2)))
item('mullet', lambda d: (P(d, [(7, 5), (25, 5), (27, 14), (25, 30), (21, 24), (18, 31), (14, 24), (10, 30), (5, 14)], '#8c5626'), [L(d, [(x, 7), (x + b, 25)], '#c88a44', 1.6) for x, b in ((10, -1), (14, 0), (18, 1), (22, 1))], R(d, 6, 5, 26, 9, '#d83028'), R(d, 6, 5, 26, 6.4, '#f0665c')))
item('eaglestatue', lambda d: (R(d, 7, 26, 25, 31, '#7e8088'), P(d, [(10, 26), (9, 15), (13, 9), (20, 10), (23, 17), (22, 26)], '#a8aab4'), E(d, 15, 7.5, 4.6, 4.4, '#c8cad2'), P(d, [(11, 7), (6, 9), (7, 12), (12, 10)], '#dcdee6'), R(d, 10.6, 5.6, 16, 8, '#4c4e58'), P(d, [(18, 5), (23, 10), (25, 19), (20, 15), (18, 11)], '#888a94')))
item('skytonic', jar_('#58b8f0', '#c8ecff'))
icon('party', lambda d: (E(d, 11, 11, 6.4, 6.4, w), P(d, [(12, 4), (20, 6), (24, 14), (26, 27), (22, 23), (20, 29), (16, 22), (14, 17)], w), R(d, 5, 9, 13, 12.4, k_), P(d, [(5, 12), (1, 14), (5, 16)], w), L(d, [(27, 5), (30, 2)], w, 2), L(d, [(28, 10), (31.5, 9)], w, 2)))
icon('beside', lambda d: [(E(d, x, 11, 3.6, 3.6, w), P(d, [(x - 5, 28), (x - 3.6, 16), (x + 3.6, 16), (x + 5, 28)], w), P(d, [(x - 4.4, 8.6), (x, 0.6), (x + 4.4, 8.6)], w)) for x in (9, 23)] + [L(d, [(13.4, 21), (18.6, 21)], w, 2.4)])
print('eagle ok')
# Lili, Sporetail and the Teenster, 2026-12-27
item('lilivine', lambda d: (L(d, [(6, 29), (10, 20), (8, 12), (16, 4)], '#7a8a34', 3), L(d, [(24, 29), (18, 20), (22, 11), (16, 4)], '#5c6c28', 2.6), [P(d, [(x, y), (x + a, y - 4), (x + a * 1.9, y + 1), (x + a, y + 3)], '#6cc440') for x, y, a in ((9, 17, -4), (10, 21, 4), (21, 15, 4), (19, 22, -4), (14, 7, -4))]))
item('sporesac', lambda d: (E(d, 16, 19, 10, 10, '#381848'), E(d, 14, 17, 7, 7, '#5c2478'), P(d, [(8, 11), (11, 2), (14, 9), (17, 1), (19, 9), (23, 3), (24, 12)], '#d81c28'), [E(d, x, y, 1.5, 1.5, '#e88cf4') for x, y in ((12, 17), (17, 22), (20, 16), (13, 23))]))
item('cleangel', lambda d: (E(d, 16, 19, 11, 9, '#7ccce8'), E(d, 14, 17, 8, 6, '#b4ecfa'), E(d, 12, 14.5, 3, 1.8, '#ffffff'), [E(d, x, y, 1.3, 1.3, '#ffffff') for x, y in ((20, 21), (16, 23), (22, 17))]))
item('sporejar', jar_('#5c2078', '#b04ce0', '#d82434')); item('soapjar', jar_('#7cd0ec', '#e0faff'))
item('lilytable', lambda d: (L(d, [(9, 30), (15, 20), (21, 16)], '#7a8a34', 2.4), L(d, [(23, 30), (17, 20), (11, 16)], '#5c6c28', 2.4), E(d, 16, 13, 14, 6.4, '#3c7c30'), E(d, 16, 12, 14, 6, '#58ac40'), P(d, [(16, 12), (13, 19), (20, 19)], (0, 0, 0, 0)), [L(d, [(16, 12), (x, y)], '#a4dc6c', 1) for x, y in ((4, 11), (9, 7), (16, 6), (24, 7), (28, 12))]))
icon('lilypad', lambda d: (E(d, 16, 14, 13, 8, w), P(d, [(16, 14), (12, 23), (21, 23)], k_), L(d, [(3, 26), (9, 28), (16, 26), (23, 28), (29, 26)], w, 2)))
icon('sporecloud', lambda d: (E(d, 11, 14, 7, 6.4, w), E(d, 20, 12, 8, 7.4, w), E(d, 16, 19, 8, 6, w), E(d, 12, 13, 1.8, 2.6, k_), E(d, 20, 13, 1.8, 2.6, k_), L(d, [(11, 19), (14, 21), (17, 19), (21, 21)], k_, 1.6), [E(d, x, y, 1.7, 1.7, w) for x, y in ((6, 27), (13, 29), (20, 28), (27, 25))]))
icon('clean', lambda d: (R(d, 9, 15, 22, 30, w), R(d, 13, 9, 18, 15, w), P(d, [(6, 4), (19, 3), (19, 9), (12, 9), (6, 8)], w), E(d, 5, 13, 1.8, 2.4, w), R(d, 12, 19, 19, 21, k_), R(d, 14.5, 16.5, 16.5, 24, k_), L(d, [(26, 6), (26, 14)], w, 1.8), L(d, [(22, 10), (30, 10)], w, 1.8)))
print('three ok')
# making a place your own, 2026-12-27
_y, _x = np.mgrid[0:64, 0:64]; _r = np.random.default_rng(131)
def _put(a, name, rough=5): Image.fromarray(np.clip(np.asarray(a, float) + _r.normal(0, rough, (64, 64, 1)), 0, 255).astype('uint8')).save(f'{G}/textures/{name}.png')
def _flat(bg, fn, name, rough=5):
    im = Image.new('RGB', (256, 256), bg); fn(ImageDraw.Draw(im)); _put(im.resize((64, 64), Image.BOX), name, rough)
def _all(d, fn): # drawn over the edges too, so that it repeats
    for ox in (-256, 0, 256):
        for oy in (-256, 0, 256): fn(d, ox, oy)
def _leaf(d, x, y, a, s, c):
    q = lambda u, v: (x + math.cos(a) * u - math.sin(a) * v, y + math.sin(a) * u + math.cos(a) * v)
    d.polygon([q(0, 0), q(s * .4, -s * .3), q(s, 0), q(s * .4, s * .3)], fill=c); d.line([q(0, 0), q(s * .85, 0)], fill='#2c4a34', width=3)
def _vines(d, ox, oy):
    for vx, f in ((64, 0), (192, 128)):
        pts = [(ox + vx + 26 * math.sin((yy + f) / 256 * 6.283), oy + yy) for yy in range(-10, 270, 6)]; d.line(pts, fill='#4e7a4c', width=6)
        for i, yy in enumerate(range(0, 256, 32)):
            x = ox + vx + 26 * math.sin((yy + f) / 256 * 6.283); _leaf(d, x, oy + yy, (-.5 if i % 2 else 3.64), 42, '#6f9e58' if i % 2 else '#8ab868')
        for yy in (48, 176): d.ellipse([ox + vx - 9 + 30, oy + yy - 9, ox + vx + 39, oy + yy + 9], fill='#c8604c')
_flat('#e8dcb8', lambda d: _all(d, _vines), 'paper_leaf')
def _star(d, x, y, s, c): d.polygon([(x + math.sin(i * math.pi / 5) * s * (1 if i % 2 == 0 else .42), y - math.cos(i * math.pi / 5) * s * (1 if i % 2 == 0 else .42)) for i in range(10)], fill=c)
def _stars(d, ox, oy):
    for x, y, s in ((50, 60, 26), (180, 40, 16), (130, 150, 20), (220, 190, 26), (40, 210, 14)): _star(d, ox + x, oy + y, s, '#f0cc62')
    d.ellipse([ox + 96, oy + 200, ox + 140, oy + 244], fill='#f4e8b8'); d.ellipse([ox + 110, oy + 194, ox + 150, oy + 236], fill='#26305e')
    for x, y in ((100, 90), (230, 110), (20, 130), (170, 230), (90, 20)): d.ellipse([ox + x - 4, oy + y - 4, ox + x + 4, oy + y + 4], fill='#a8b8e8')
_flat('#26305e', lambda d: _all(d, _stars), 'paper_star')
def _stripes(d):
    for i in range(4): x = i * 64; d.rectangle([x, 0, x + 31, 256], fill='#9c3a3a'); d.rectangle([x + 40, 0, x + 43, 256], fill='#c89858'); d.rectangle([x + 52, 0, x + 55, 256], fill='#c89858')
_flat('#ecdcc0', _stripes, 'paper_stripe')
def _check(d):
    for i in range(4):
        for j in range(4): x, y = i * 64, j * 64; c = '#e6e0d0' if (i + j) % 2 else '#33343e'; d.rectangle([x, y, x + 63, y + 63], fill='#777068'); d.rectangle([x + 2, y + 2, x + 61, y + 61], fill=c); d.line([(x + 6, y + 58), (x + 6, y + 6), (x + 58, y + 6)], fill='#f6f2e6' if (i + j) % 2 else '#4a4c58', width=4)
_flat('#777068', _check, 'tile_check', 4)
def _swirl(d):
    for i in range(2):
        for j in range(2):
            x, y = i * 128, j * 128; d.rectangle([x, y, x + 127, y + 127], fill='#6a4030'); d.rectangle([x + 4, y + 4, x + 123, y + 123], fill='#d8b888' if (i + j) % 2 else '#b8583c')
            pts = [(x + 64 + math.cos(t / 7) * t * .62, y + 64 + math.sin(t / 7) * t * .62) for t in range(4, 76)]; d.line(pts, fill='#b8583c' if (i + j) % 2 else '#ecd0a0', width=11)
            for cx in (0, 128):
                for cy in (0, 128): d.ellipse([x + cx - 17, y + cy - 17, x + cx + 17, y + cy + 17], fill='#3f6a72')
_flat('#6a4030', _swirl, 'tile_swirl', 4)
_h = np.zeros((64, 64, 3)); _tone = np.array([(150, 98, 58), (172, 118, 72), (128, 80, 46), (160, 108, 62)], float)
for _i in range(64):
    for _j in range(64): # blocks of three boards, turned every other time
        _bx, _by = _j // 16, _i // 16; _u, _v = (_j % 16, _i % 16) if (_bx + _by) % 2 else (_i % 16, _j % 16); _n = _u // 4; _h[_i, _j] = _tone[(_n * 7 + _bx * 3 + _by * 5) % 4] * (.62 if _u % 4 == 0 or _v == 0 else 1) * (1 + .06 * math.sin(_v * 1.3 + _n * 2))
_put(_h, 'tile_herring', 4)
def _pane(fn, name): # lead between the colors
    im = Image.new('RGB', (256, 256), '#141218'); fn(ImageDraw.Draw(im)); d = ImageDraw.Draw(im); d.rectangle([0, 0, 255, 255], outline='#141218', width=9); _put(im.resize((64, 64), Image.BOX), name, 3)
def _fan(d, cx, cy, r0, r1, n, cols, off=0.):
    for i in range(n):
        a, b = (i + off) * 6.2832 / n + .03, (i + 1 + off) * 6.2832 / n - .03; m = [a + (b - a) * t / 5 for t in range(6)]
        d.polygon([(cx + math.cos(t) * r1, cy + math.sin(t) * r1) for t in m] + [(cx + math.cos(t) * r0, cy + math.sin(t) * r0) for t in reversed(m)], fill=cols[i % len(cols)])
_pane(lambda d: (_fan(d, 128, 128, 118, 190, 8, ['#2c5cc8', '#2f8c58']), _fan(d, 128, 128, 74, 111, 12, ['#d83848', '#f0b030', '#7838b8']), _fan(d, 128, 128, 34, 67, 6, ['#f06080', '#d02840']), d.ellipse([102, 102, 154, 154], fill='#ffd860')), 'glass_rose')
_pane(lambda d: ([d.rectangle([x * 64 + 4, y * 64 + 4, x * 64 + 59, y * 64 + 59], fill=['#1c3c9c', '#2858c0', '#3c2c98', '#2048a8'][(x * 3 + y * 5) % 4]) for x in range(4) for y in range(4)], d.ellipse([56, 44, 210, 198], fill='#141218'), d.ellipse([64, 52, 202, 190], fill='#f0ecc8'), d.ellipse([104, 40, 226, 170], fill='#141218'), d.ellipse([112, 46, 220, 162], fill='#3858c8'), [_star(d, x, y, 18, '#ffe890') for x, y in ((40, 216), (214, 214), (166, 104), (30, 34))]), 'glass_moon')
_pane(lambda d: (_fan(d, 128, 256, 60, 330, 11, ['#f08028', '#58b8e0', '#f8c040', '#3888c8']), d.pieslice([72, 200, 184, 312], 180, 360, fill='#ffe060'), [d.polygon([(x, 252), (x + 32, 214), (x + 64, 252)], fill=c) for x, c in ((8, '#3c9850'), (184, '#3c9850'))]), 'glass_sun')
for _n, _c in enumerate([(255, 96, 78), (255, 206, 92), (110, 240, 130), (110, 176, 255), (244, 130, 244)]): Image.new('RGB', (4, 4), _c).save(f'{G}/textures/bulb{_n}.png')
Image.new('RGB', (4, 4), (255, 214, 128)).save(f'{G}/textures/flame_core.png')
item('fence', lambda d: ([L(d, [(x, 29), (x, 6)], '#7a5236', 4) for x in (6, 16, 26)], [P(d, [(x - 2, 6), (x, 3), (x + 2, 6)], '#c89a64') for x in (6, 16, 26)], R(d, 2, 11, 30, 14.5, '#b88856'), R(d, 2, 20, 30, 23.5, '#a87a4c')))
item('stonefence', lambda d: [R(d, x, y, x + w_, y + 6.4, c) for x, y, w_, c in ((2, 22, 9, '#8a8c92'), (12, 22, 9, '#a0a2a6'), (22, 22, 8, '#7e8088'), (5, 15, 9, '#a8aab0'), (15, 15, 11, '#8c8e94'), (3, 9, 13, '#c0c2c6'), (17, 9, 12, '#b0b2b8'))])
item('fencegate', lambda d: (R(d, 2, 4, 6, 30, '#7a5236'), R(d, 26, 4, 30, 30, '#7a5236'), [R(d, x, 9, x + 3, 27, '#b88856') for x in (8, 12.2, 16.4, 20.6)], R(d, 7, 12, 25, 15, '#a87a4c'), R(d, 7, 21, 25, 24, '#a87a4c'), E(d, 22, 18, 1.6, 1.6, '#e8c860')))
item('pathstone', lambda d: [P(d, [(x - r, y), (x - r * .4, y - r * .6), (x + r * .7, y - r * .5), (x + r, y + r * .2), (x + r * .2, y + r * .7), (x - r * .7, y + r * .5)], c) for x, y, r, c in ((9, 25, 7, '#9a9ca2'), (22, 22, 7.6, '#b4b6ba'), (10, 13, 6.6, '#aaacb2'), (22, 9, 6, '#8e9096'))])
item('hanglamp', lambda d: (L(d, [(16, 1), (16, 7)], '#5c5a66', 1.6), P(d, [(8, 12), (16, 5), (24, 12)], '#5c5a66'), R(d, 9, 12, 23, 26, '#ffcf6c'), E(d, 16, 19, 3.4, 5, '#fff4c4'), [R(d, x, 12, x + 1.6, 26, '#4a4854') for x in (9, 15.2, 21.4)], R(d, 8, 25.6, 24, 29, '#5c5a66')))
item('lightstring', lambda d: (L(d, [(1, 5), (8, 14), (16, 17), (24, 14), (31, 5)], '#4a4038', 1.6), [(R(d, x - 1.2, y, x + 1.2, y + 3, '#5c5a66'), E(d, x, y + 6, 2.9, 3.8, c)) for x, y, c in ((5, 11, '#ff604e'), (12, 16, '#ffce5c'), (20, 16, '#6ef082'), (27, 11, '#6eb0ff'))]))
item('ivycutting', lambda d: (L(d, [(16, 30), (14, 20), (18, 11), (15, 3)], '#6a4a30', 2), [P(d, [(x, y), (x + s * 4, y - 4), (x + s * 9, y - 1), (x + s * 7, y + 4), (x + s * 3, y + 4)], c) for x, y, s, c in ((14, 23, -1, '#4e9a44'), (15, 18, 1, '#68b858'), (17, 12, -1, '#5aaa4c'), (17, 8, 1, '#7ccc68'))]))
def _roll(name, tex):
    def f(d): P(d, [(5, 6), (23, 4), (27, 27), (9, 29)], '#e8e0cc'); E(d, 25, 15.5, 3.6, 11.6, '#cfc4aa'); E(d, 25, 15.5, 1.6, 7, '#7a6a54')
    item(name, f); im = Image.open(f'{G}/textures/i_{name}.png').convert('RGBA'); t = Image.open(f'{G}/textures/{tex}.png').convert('RGB').resize((32, 32), Image.BOX)
    a = np.array(im); b = np.array(t); m = (a[..., 3] > 0) & (np.abs(a[..., :3].astype(int) - (232, 224, 204)).sum(2) < 12); a[m, :3] = b[m]; Image.fromarray(a).save(f'{G}/textures/i_{name}.png')
def _slab(name, tex, top=False):
    item(name, (lambda d: P(d, [(2, 15), (16, 5), (30, 15), (16, 26)], '#e8e0cc')) if not top else (lambda d: (P(d, [(5, 30), (5, 11), (16, 2), (27, 11), (27, 30)], '#e8e0cc'))))
    a = np.array(Image.open(f'{G}/textures/i_{name}.png').convert('RGBA')); b = np.array(Image.open(f'{G}/textures/{tex}.png').convert('RGB').resize((32, 32), Image.BOX)); m = (a[..., 3] > 0) & (np.abs(a[..., :3].astype(int) - (232, 224, 204)).sum(2) < 12); a[m, :3] = b[m]; Image.fromarray(a).save(f'{G}/textures/i_{name}.png')
for _n, _t in (('leafpaper', 'paper_leaf'), ('starpaper', 'paper_star'), ('stripepaper', 'paper_stripe')): _roll(_n, _t)
for _n, _t in (('checkfloor', 'tile_check'), ('swirlfloor', 'tile_swirl'), ('herringfloor', 'tile_herring')): _slab(_n, _t)
for _n, _t in (('roseglass', 'glass_rose'), ('moonglass', 'glass_moon'), ('sunglass', 'glass_sun')): _slab(_n, _t, True)
print('yard ok')
# old places, 2026-12-27
item('mapscrap', lambda d: (P(d, [(5, 6), (19, 4), (27, 9), (24, 16), (28, 24), (17, 28), (12, 25), (4, 27), (7, 16)], '#dcc48c'), L(d, [(8, 12), (13, 15), (17, 12), (23, 13)], '#7a4e34', 1.6), L(d, [(9, 21), (14, 20), (19, 23)], '#7a4e34', 1.6), L(d, [(15, 17), (19, 21)], '#c83c30', 2), L(d, [(19, 17), (15, 21)], '#c83c30', 2)))
item('treasuremap', lambda d: (P(d, [(5, 7), (27, 5), (28, 26), (6, 28)], '#e4cc94'), P(d, [(3, 5), (6, 4), (8, 28), (4, 29)], '#b89860'), P(d, [(26, 3), (30, 4), (30, 27), (27, 28)], '#b89860'), L(d, [(9, 22), (12, 18), (11, 13), (16, 11)], '#7a4e34', 1.6), L(d, [(17, 13), (23, 20)], '#c83c30', 2.6), L(d, [(23, 13), (17, 20)], '#c83c30', 2.6)))
# finding your way, 2026-12-28
item('inkmap', lambda d: (P(d, [(4, 6), (12, 3), (20, 7), (28, 4), (28, 26), (20, 29), (12, 25), (4, 28)], '#e6d29c'), P(d, [(12, 3), (20, 7), (20, 29), (12, 25)], '#d2ba80'), P(d, [(6, 11), (13, 8), (18, 13), (15, 19), (7, 20)], '#7ea85c'), P(d, [(21, 17), (27, 14), (27, 23), (22, 25)], '#5f9cb8'), L(d, [(8, 23), (13, 21), (18, 23), (22, 12)], '#b02c22', 1.5), L(d, [(20, 9), (25, 14)], '#b02c22', 2), L(d, [(25, 9), (20, 14)], '#b02c22', 2)))
item('broom', lambda d: (L(d, [(4, 4), (20, 19)], '#a8703f', 3), P(d, [(17, 19), (20, 16), (31, 22), (30, 30), (22, 31)], '#e0b050'), [L(d, [(20, 19), q], '#a87828', 1) for q in ((30, 24), (28, 29), (24, 30))], L(d, [(17, 21), (22, 16)], '#d03030', 3)))
item('stable', lambda d: (R(d, 5, 13, 27, 28, '#8a5c3c'), [L(d, [(x, 12), (x, 29)], '#5e3c28', 2) for x in (5, 12.5, 19.5, 27)], [R(d, x, 21, x + 5, 28, '#d0a060') for x in (6.5, 13.8, 21)], P(d, [(2, 13), (6, 5), (26, 5), (30, 13)], '#b04434'), L(d, [(4, 10), (28, 10)], '#8c3028', 1)))
item('beastjar', lambda d: (R(d, 7, 10, 25, 30, '#7fc4d8'), R(d, 9, 12, 23, 28, '#c8f2ff'), R(d, 10, 13, 12, 25, '#ffffff'), R(d, 6, 4, 26, 10, '#c8743c'), R(d, 6, 4, 26, 6, '#f0a860'), E(d, 17, 22, 3.4, 2.8, '#ffb040'), [E(d, x, y, 1.5, 1.7, '#ffb040') for x, y in ((12.6, 18.4), (15.4, 16.4), (18.8, 16.4), (21.6, 18.4))])) # a paw in a jar
import subprocess, sys # gui.py redraws the buttons and glass balls on top of the old ones above, so it always goes last
subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'gui.py')], check=True)
