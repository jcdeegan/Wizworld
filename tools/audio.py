"""Synthesizes every Wizworld sound.  python3 audio.py"""
import os, wave
import numpy as np
O = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'game', 'sound'); SR = 22050; rng = np.random.default_rng(3)
def T(s): return np.arange(int(SR * s)) / SR
def out(n, a, g=.8):
    a = np.asarray(a, float); a = a / (np.abs(a).max() + 1e-9) * g
    with wave.open(f'{O}/{n}.wav', 'wb') as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((a * 32767).astype('<i2').tobytes())
def lp(a, k):
    n = max(int(k), 1); return np.convolve(a, np.hanning(n + 2)[1:-1] / np.hanning(n + 2).sum(), 'same')
def ns(s): return rng.standard_normal(int(SR * s))
def sweep(f0, f1, s): t = T(s); f = f0 * (f1 / f0) ** (t / s); return np.sin(2 * np.pi * np.cumsum(f) / SR)
def bell(f, s, d=5): t = T(s); return sum(np.sin(2 * np.pi * f * m * t) * np.exp(-t * d * (1 + i * .8)) / (i + 1) for i, m in enumerate((1, 2.01, 3.9)))
def loop(a, s):
    n = int(SR * s); r = np.linspace(0, 1, n); a = a.copy(); a[:n] = a[:n] * np.sqrt(r) + a[-n:] * np.sqrt(1 - r); return a[:-n]
def mix(L, parts):
    a = np.zeros(int(SR * L))
    for at, p, g in parts: i = int(at * SR); q = p[:max(0, len(a) - i)]; a[i:i + len(q)] += q * g
    return a
t = T(.22); out('whack', lp(ns(.22), 9) * np.exp(-t * 30) * 2 + np.sin(2 * np.pi * 130 * t) * np.exp(-t * 26) * .5)
t = T(1.6); out('fall', lp(ns(1.6), 22) * (np.exp(-((t - 1.05) * 7) ** 2) * 2 + .25 * np.exp(-((t - .3) * 5) ** 2)) + sweep(90, 45, 1.6) * np.exp(-((t - 1.08) * 6) ** 2) * .3)
out('pick', mix(.25, [(0, sweep(420, 900, .09) * np.linspace(1, 0, len(T(.09))), 1), (.07, bell(1180, .16, 22), .5)]), .45)
t = T(.5); out('cast', (sweep(300, 1300, .5) * .5 + lp(ns(.5), 5) * .5) * np.sin(np.pi * t / .5) * np.exp(-t * 3), .5)
t = T(.7); out('ember', lp(ns(.7), 14) * np.exp(-t * 6) + sweep(220, 60, .7) * np.exp(-t * 7) * .3, .7)
t = T(.6); out('mold', lp(ns(.6), 60) * np.sin(np.pi * t / .6), .8)
t = T(.4); out('splash', lp(ns(.4), 6) * np.exp(-t * 11) + sweep(700, 180, .4) * np.exp(-t * 14) * .5, .6)
out('bubble', mix(2.4, [(rng.random() * 2.2, sweep(180 + 300 * rng.random(), 500 + 500 * rng.random(), .09) * np.hanning(len(T(.09))), rng.random()) for _ in range(60)]), .5)
out('spew', mix(.9, [(0, sweep(140, 760, .22), .6), (.16, lp(ns(.4), 8) * np.exp(-T(.4) * 9), 1.4), (.2, bell(880, .6, 7), .4)]), .7)
out('nope', mix(.6, [(0, sweep(300, 130, .28), .7), (.2, sweep(200, 90, .35) * np.exp(-T(.35) * 6), .7)]), .5)
out('learn', mix(3, [(i * .13, bell(f, 2.2, 2.6), .5) for i, f in enumerate((392, 494, 587, 784, 988, 1175))]), .6)
t = T(.35); out('wall', lp(ns(.35), 16) * np.exp(-t * 16) + sweep(160, 260, .35) * np.exp(-t * 12) * .6, .6)
out('door', mix(.7, [(0, np.sign(sweep(70, 120, .5)) * lp(ns(.5), 30) * 3 * np.hanning(len(T(.5))), 1), (.48, lp(ns(.2), 18) * np.exp(-T(.2) * 30), 1.5)]), .4)
out('teleport', mix(1.8, [(0, sweep(120, 1600, 1.2) * np.hanning(len(T(1.2))), .4), (.2, lp(ns(1.4), 4) * np.hanning(len(T(1.4))), .4), (1.0, bell(1318, .8, 6), .5)]), .6)
t = T(.3); out('hurt', sweep(190, 80, .3) * np.exp(-t * 9) + lp(ns(.3), 12) * np.exp(-t * 14), .7)
t = T(.3); out('page', lp(ns(.3), 3) * np.hanning(len(t)) * (.6 + .4 * np.sin(t * 90)), .3)
out('click', mix(.09, [(0, bell(1500, .09, 60), 1)]), .3)
t = T(.14); out('step', lp(ns(.14), 26) * np.exp(-t * 34), .4)
out('chime', mix(3.5, [(d, bell(f, 2.4, 3), .5) for d, f in ((0, 1046), (.3, 1396), (.42, 932), (1.0, 1174))]), .35)
# the demon: a slow wet breath, then something like a laugh played backwards
t = T(3.2); g = np.sign(np.sin(2 * np.pi * (46 + 5 * np.sin(t * 2.1)) * t)); out('breath', lp(g * ns(3.2), 18) * (np.sin(np.pi * t / 1.6) ** 2) * (.5 + .5 * (t < 1.6)), .7)
parts = []
for i in range(9):
    s = .15 + .012 * i; q = T(s); f = 175 - i * 9; v = sum(np.sin(2 * np.pi * f * h * q * (1 + .03 * np.sin(q * 60))) * a for h, a in ((1, 1), (2, .7), (3, .9), (5, .5), (7, .4))); parts.append((i * .2, (v + .5 * lp(ns(s), 5)) * np.linspace(0, 1, len(q)) ** 1.5, .9 - i * .06))
out('laugh', lp(np.tanh(mix(2.4, parts) * 1.6), 4), .7)
t = T(1.3); out('shriek', np.tanh((sweep(900, 240, 1.3) + sweep(937, 180, 1.3) + .8 * ns(1.3)) * 1.4) * np.exp(-t * 2.6), .5)
# beds
L = 24; t = T(L); w = lp(ns(L), 60) * (1 + .6 * np.sin(2 * np.pi * t / 8)) * 1.2; b = mix(L, [(rng.random() * 21, sum(np.pad(sweep(2200 + 900 * rng.random(), 3000 + 700 * rng.random(), .07) * np.hanning(len(T(.07))), (int(k * .11 * SR), 0))[:int(.6 * SR)] if False else np.concatenate([np.zeros(int(k * .11 * SR)), sweep(2300, 3100, .07) * np.hanning(len(T(.07))), np.zeros(int(.4 * SR) - int(k * .11 * SR))]) for k in range(3)), .05 + .06 * rng.random()) for _ in range(14)]); out('day', loop(w + b, 2), .35)
c = np.sin(2 * np.pi * 4100 * t) * (np.sin(2 * np.pi * 15 * t) > .2) * (np.sin(2 * np.pi * t / 1.7) > .1) * .012; dr = sum(np.sin(2 * np.pi * f * t + np.sin(t * r)) for f, r in ((55, .3), (55.6, .2), (82.7, .4))) * .05; out('night', loop(lp(ns(L), 110) * 1.1 + c + dr, 2), .4)
t = T(6); f = np.zeros(len(t)); 
for _ in range(70): i = int(rng.random() * (len(t) - 700)); f[i:i + 300] += ns(1)[:300] * np.exp(-np.arange(300) / 50) * rng.random()
out('fire', loop(lp(ns(6), 40) * 1.2 + f * .5, .5), .4)
# music: a slow music box with a warm, slightly bent pad under it
def pad(f, s): t = T(s); wob = 1 + .0035 * np.sin(2 * np.pi * .5 * t); ph = 2 * np.pi * np.cumsum(f * wob) / SR; return (np.sin(ph) + .5 * np.sin(ph * 1.003 + 1) + .25 * np.sin(2 * ph)) * np.sin(np.pi * np.clip(t / s, 0, 1)) ** .6
n = lambda m: 440 * 2 ** ((m - 69) / 12)
def song(name, chords, tune, box, g):
    B = 4.4; Lm = B * len(chords) * 2; ps = []
    for r in range(2):
        for i, ch in enumerate(chords): ps += [((r * len(chords) + i) * B, pad(n(m), B + 1.6), .12) for m in ch]
    for i, m in enumerate(tune * 2):
        if m: at = i * B / 4; ps += [(at, bell(n(m), 3, 1.8), box), (at + .33, bell(n(m), 2.4, 2.4), box * .35), (at + .66, bell(n(m), 2, 3), box * .15)]
    a = mix(Lm + 2, ps); a[:int(2 * SR)] += a[-int(2 * SR):]; out(name, a[:-int(2 * SR)], g)
song('music_day', [(48, 55, 64, 71), (45, 52, 60, 67), (41, 53, 60, 64), (43, 50, 59, 64)], [76, 0, 79, 83, 0, 79, 76, 0, 72, 0, 76, 0, 74, 71, 0, 0], .22, .5)
song('music_night', [(38, 45, 53, 60), (34, 46, 53, 57), (43, 50, 58, 61), (33, 45, 52, 58)], [77, 0, 0, 76, 0, 0, 69, 0, 73, 0, 0, 0, 70, 0, 64, 0], .16, .45)
# beasts
def grunt(f, s, r=.5): t = T(s); w = 1 + .12 * np.sin(2 * np.pi * 27 * t); ph = 2 * np.pi * np.cumsum(f * w * (1 - .25 * t / s)) / SR; return (np.tanh(3 * np.sin(ph)) * (.6 + .4 * np.sin(2 * np.pi * 27 * t)) + r * lp(ns(s), 8)) * np.sin(np.pi * t / s) ** .5
out('oink', lp(mix(.6, [(0, grunt(118, .2), 1), (.26, grunt(96, .28), .9)]), 5), .5)
t = T(.7); out('squeal', lp(np.tanh((sweep(520, 1150, .7) + .6 * sweep(1040, 2300, .7) + .5 * lp(ns(.7), 3)) * 1.5) * (.6 + .4 * np.sin(2 * np.pi * 34 * t)) * np.sin(np.pi * t / .7) ** .6, 2), .5)
t = T(1.9); f = 78 + 34 * np.sin(np.pi * t / 1.9); ph = 2 * np.pi * np.cumsum(f) / SR; out('roar', lp(np.tanh((sum(np.sin(ph * h) / h ** .6 for h in (1, 2, 3, 5, 7)) + 1.6 * lp(ns(1.9), 7)) * 1.2) * np.sin(np.pi * t / 1.9) ** .7, 4), .8)
t = T(1.5); f = 250 + 190 * np.sin(np.pi * t / 1.5); ph = 2 * np.pi * np.cumsum(f) / SR; out('howl', lp((np.sin(ph) + .35 * np.sin(2 * ph) + .25 * lp(ns(1.5), 6)) * np.sin(np.pi * t / 1.5), 5), .5)
out('twinkle', mix(.9, [(i * .06, bell(f, .6, 9), .4) for i, f in enumerate((2093, 2637, 2349, 3136, 3520))]), .3)
t = T(.3); out('zap', (sweep(2400, 700, .3) * .6 + bell(3000, .3, 12) * .4 + lp(ns(.3), 2) * .5) * np.exp(-t * 11), .4)
t = T(.45); out('squelch', lp(ns(.45), 14) * np.abs(np.sin(2 * np.pi * 9 * t ** .7)) * np.exp(-t * 5) * 2 + mix(.45, [(.05 * i, sweep(240 + 60 * i, 620, .07) * np.hanning(len(T(.07))), .5) for i in range(6)]), .5)
t = T(.5); out('squawk', np.tanh((np.sin(2 * np.pi * np.cumsum(880 + 260 * np.sin(2 * np.pi * 5 * t) - 300 * t) / SR) + .7 * lp(ns(.5), 2)) * 1.6) * (.5 + .5 * np.sin(2 * np.pi * 46 * t)) * np.sin(np.pi * t / .5) ** .6, .4)
t = T(.2); out('flap', lp(ns(.2), 30) * np.sin(np.pi * t / .2) ** 2, .35)
print('ok')
# beasts of the other lands
t = T(.12); out('clack', lp(ns(.12), 3) * np.exp(-t * 60) + bell(620, .12, 40) * .6, .4)
t = T(1.8); f = 150 + 90 * np.sin(np.pi * t / 1.8) ** 2 + 6 * np.sin(2 * np.pi * 5 * t); ph = 2 * np.pi * np.cumsum(f) / SR; out('bellow', lp((sum(np.sin(ph * h) / h for h in (1, 2, 3, 4)) + .9 * lp(ns(1.8), 26)) * np.sin(np.pi * t / 1.8) ** .8, 7), .55) # an elk, through a hollow log
t = T(1.5); f = 62 + 16 * np.sin(np.pi * t / 1.5); ph = 2 * np.pi * np.cumsum(f) / SR; out('growl', lp(np.tanh((np.sign(np.sin(ph)) * .7 + 1.5 * lp(ns(1.5), 9)) * (.55 + .45 * np.sin(2 * np.pi * 23 * t))) * np.sin(np.pi * t / 1.5) ** .6, 7), .7)
out('giggle', lp(mix(1.1, [(i * .115, np.sin(2 * np.pi * np.cumsum(np.linspace(760 + 60 * (i % 3), 560, len(T(.085)))) / SR) * np.hanning(len(T(.085))), 1 - i * .07) for i in range(8)]), 2), .4)
out('grunt', lp(mix(.9, [(0, grunt(64, .38, .9), 1), (.42, grunt(50, .4, .9), .8)]), 9), .75)
t = T(.22); out('squeak', np.sin(2 * np.pi * np.cumsum(700 + 520 * np.sin(np.pi * t / .22)) / SR) * np.sin(np.pi * t / .22) + .15 * lp(ns(.22), 3) * np.sin(np.pi * t / .22), .35)
t = T(.9); out('hiss', (ns(.9) - lp(ns(.9), 5)) * np.sin(np.pi * t / .9) ** .5 * (.7 + .3 * np.sin(2 * np.pi * 31 * t)), .35)
out('rattle', mix(.8, [(i * .035 + rng.random() * .01, lp(ns(.05), 4) * np.exp(-T(.05) * 90) + .3 * bell(900 + 500 * rng.random(), .05, 60), .5 + .5 * rng.random()) for i in range(20)]), .4)
t = T(.4); out('snap', lp(ns(.4), 7) * np.exp(-t * 34) * 1.6 + np.sin(2 * np.pi * 90 * t) * np.exp(-t * 18) + mix(.4, [(.07, lp(ns(.2), 4) * np.exp(-T(.2) * 40), .7)]), .85)
t = T(.8); out('shock', np.sign(np.sin(2 * np.pi * 110 * t + 3 * np.sin(2 * np.pi * 37 * t))) * (.5 + .5 * (rng.random(len(t)) > .3)) * np.exp(-t * 4.5) + (ns(.8) - lp(ns(.8), 3)) * np.exp(-t * 6) * .4, .55)
print('beasts ok')
# the cauldron, 2026-12-27
t = T(.13); out('blip', sweep(210, 760, .13) * np.sin(np.pi * t / .13) * np.exp(-t * 9), .6)
t = T(2.1); out('boil', (lp(ns(2.1), 26) * 1.5 + np.sin(2 * np.pi * np.cumsum(46 + 120 * (t / 2.1) ** 3) / SR) * .8 + sweep(130, 1500, 2.1) * .16 * (t / 2.1) ** 2) * (.15 + (t / 2.1) ** 2) * np.where(t > 1.98, np.clip((2.1 - t) / .12, 0, 1), 1), .75)
out('reveal', mix(2.6, [(0, lp(ns(.5), 7) * np.exp(-T(.5) * 8), 1.5), (0, sweep(90, 44, .8) * np.exp(-T(.8) * 5), 1.6)] + [(.05 + i * .055, bell(f, 2.0, 2.4), .5) for i, f in enumerate((523, 659, 784, 1047, 1319, 1568))] + [(.45 + i * .07, bell(2093 + 260 * (i * 5 % 7), .5, 9), .14) for i in range(12)]), .75)
out('burp', mix(.9, [(0, sweep(120, 62, .5) * (1 + .7 * np.sign(np.sin(2 * np.pi * 27 * T(.5)))) * np.sin(np.pi * T(.5) / .5), .9), (.3, lp(ns(.4), 14) * np.exp(-T(.4) * 8), .7), (.1, sweep(300, 110, .5) * np.exp(-T(.5) * 5), .4)]), .7)
# spells and goblins, 2026-12-27
t = T(.3); out('quill', (ns(.3) - lp(ns(.3), 4)) * np.exp(-t * 26) + sweep(1500, 500, .3) * np.exp(-t * 20) * .5, .4)
out('freeze', mix(1.1, [(i * .05 + rng.random() * .03, bell(1700 + 1900 * rng.random(), .5, 14), .35) for i in range(12)] + [(0, (ns(1.1) - lp(ns(1.1), 4)) * np.exp(-T(1.1) * 4), .4)]), .45)
out('shatter', mix(.9, [(rng.random() ** 2 * .35, bell(1200 + 3600 * rng.random(), .35, 18), .5) for i in range(22)] + [(0, ns(.3) * np.exp(-T(.3) * 22), 1.1)]), .5)
t = T(2.2); out('thunder', ns(2.2) * np.exp(-t * 30) * 1.3 + lp(ns(2.2), 40) * 5 * np.exp(-t * 1.7) * (.7 + .3 * np.sin(2 * np.pi * 7 * t)) + np.sin(2 * np.pi * 46 * t) * np.exp(-t * 3), .85)
t = T(1.8); out('flush', lp(ns(1.8), 6) * np.sin(np.pi * t / 1.8) ** .6 * (.6 + .4 * np.sin(2 * np.pi * (3 + 5 * t) * t)) + sweep(420, 90, 1.8) * .3 * np.sin(np.pi * t / 1.8), .5)
t = T(1.6); f = 300 - 120 * t / 1.6 + 8 * np.sin(2 * np.pi * 5 * t); out('sigh', lp(np.sin(2 * np.pi * np.cumsum(f) / SR) * .5 + lp(ns(1.6), 5) * .9, 4) * np.sin(np.pi * np.clip(t / 1.6, 0, 1) ** .6), .5)
t = T(.6); out('rush', lp(ns(.6), 5) * np.sin(np.pi * t / .6) ** 2 * 1.6 + sweep(140, 420, .6) * .4 * np.sin(np.pi * t / .6), .55)
out('grow', mix(1.3, [(i * .09, lp(ns(.12), 8) * np.hanning(len(T(.12))), 1.1) for i in range(11)] + [(0, sweep(110, 330, 1.2) * np.sin(np.pi * T(1.2) / 1.2), .5)]), .5)
t = T(5.5); out('rain', (lp(ns(5.5), 3) * .8 + (rng.random(len(t)) > .9988) * 1.2) * np.clip(t * 2, 0, 1) * np.clip((5.5 - t), 0, 1), .3)
out('cackle', lp(mix(1.2, [(i * .12, np.tanh(2.2 * np.sin(2 * np.pi * np.cumsum(np.linspace(430 + 90 * (i % 2), 300, len(T(.1)))) / SR)) * np.hanning(len(T(.1))) * (1 + .5 * np.sin(2 * np.pi * 60 * T(.1))), 1 - i * .06) for i in range(9)]), 4), .45)
print('spells ok')

# hobbies
t = T(.5); out('reel', lp((rng.random(len(t)) > .5) * 1. - .5, 2) * (np.sin(2 * np.pi * 26 * t) > .3) * .8, .3)
out('plop', lp(ns(.35), 4) * np.exp(-T(.35) * 16) * .8 + sweep(520, 180, .35) * np.exp(-T(.35) * 12), .5)
t = T(.3); out('carve', lp(ns(.3), 2) * np.sin(np.pi * t / .3) * (.6 + .4 * np.sin(2 * np.pi * 33 * t)), .3)
t = T(.5); out('scribble', lp(ns(.5), 2) * np.abs(np.sin(2 * np.pi * 7 * t)) * np.sin(np.pi * t / .5), .2)
out('star', mix(1.6, [(i * .07, bell(f, 1.2, 4), .6) for i, f in enumerate((1318, 1568, 2093, 2637))]), .4)
out('musicbox', mix(6.2, [(i * .36, bell(f, 1.6, 3.4), .6) for i, f in enumerate((784, 988, 1175, 988, 880, 1047, 1319, 1047, 784, 988, 1175, 1568, 1319, 1175, 988, 784))]), .45)
print('hobbies ok')

# stations and cameras
out('shutter', mix(.32, [(0, (ns(.06) - lp(ns(.06), 3)) * np.exp(-T(.06) * 90), 1.2), (.07, lp(ns(.12), 3) * np.exp(-T(.12) * 50) + sweep(240, 120, .12) * np.exp(-T(.12) * 45) * .5, 1.1), (.13, lp((rng.random(len(T(.16))) > .5) * 1. - .5, 2) * (np.sin(2 * np.pi * 60 * T(.16)) > 0) * .3, .8)]), .5)
out('clang', mix(1.2, [(0, bell(620, 1.1, 6), .8), (0, bell(1467, .9, 8), .56), (0, bell(2310, .6, 11), .4), (0, ns(.05) * np.exp(-T(.05) * 80), 1.2), (.24, bell(660, .8, 9), .4), (.24, bell(1560, .6, 11), .2)]), .5)
t = T(.7); out('saw', (ns(.7) - lp(ns(.7), 5)) * np.abs(np.sin(2 * np.pi * 3 * t)) ** .7 * (.6 + .4 * np.sin(2 * np.pi * 85 * t)) * np.clip((.7 - t) * 6, 0, 1), .3)
print('stations ok')

# the living world
def chirps(L_, notes): return mix(L_, [(a_, sweep(f0, f1, s_) * np.hanning(len(T(s_))), g_) for a_, f0, f1, s_, g_ in notes])
def wavout(n, a, g): out(n, a, g)
b_ = ns(9.0); wavout('rainbed', loop(lp(b_, 3) * .9 + (rng.random(len(b_)) > .9975) * lp(ns(9.0), 2) * 2.5 + lp(ns(9.0), 30) * .8, 1.5), .5)
b_ = lp(ns(11.0), 26); t = T(11.0); wavout('windbed', loop((b_ * 3 + lp(ns(11.0), 9) * .35) * (.55 + .3 * np.sin(2 * np.pi * t / 5.5) + .15 * np.sin(2 * np.pi * t / 2.2)), 1.5), .55)
t = T(5.5); wavout('rumble', (lp(ns(5.5), 90) * 5 + np.sin(2 * np.pi * 34 * t) * .4 * (.6 + .4 * np.sin(2 * np.pi * 5 * t)) + (rng.random(len(t)) > .9993) * lp(ns(5.5), 12) * 9) * np.clip(t * 1.6, 0, 1) * np.clip((5.5 - t) * .7, 0, 1), .85)
t = T(.16); wavout('crunch', lp((rng.random(len(t)) > .8) * ns(.16), 3) * np.exp(-t * 16), .45)
wavout('tweet', chirps(.9, [(.0, 3200, 4100, .09, .8), (.13, 4200, 3300, .08, .7), (.25, 3500, 4600, .11, .9), (.42, 4400, 3600, .07, .6), (.52, 4400, 3600, .07, .6), (.62, 4400, 3500, .1, .6)]), .3)
def rasp(f0, f1, s_, k=40): t_ = T(s_); return np.tanh(3 * sweep(f0, f1, s_)) * (.6 + .4 * np.sign(np.sin(2 * np.pi * k * t_))) * np.hanning(len(t_)) ** .5
wavout('caw', lp(mix(.95, [(0, rasp(760, 560, .3, 70), 1), (.45, rasp(740, 520, .36, 70), .9)]), 4), .35)
wavout('gullcry', lp(mix(1.5, [(0, rasp(1100, 1650, .22, 30), .6), (.2, rasp(1650, 1050, .42, 30), .9), (.72, rasp(1500, 1050, .3, 30), .6), (1.08, rasp(1450, 1000, .3, 30), .45)]), 4), .3)
wavout('croak', lp(mix(.7, [(0, np.sin(2 * np.pi * 210 * T(.26)) * (np.sin(2 * np.pi * 33 * T(.26)) > 0) * np.hanning(len(T(.26))), 1), (.34, np.sin(2 * np.pi * 250 * T(.24)) * (np.sin(2 * np.pi * 38 * T(.24)) > 0) * np.hanning(len(T(.24))), .9)]), 3), .4)
wavout('hoot', mix(2.1, [(0, np.sin(2 * np.pi * 330 * T(.3)) * np.hanning(len(T(.3))), .7), (.5, np.sin(2 * np.pi * 345 * T(.18)) * np.hanning(len(T(.18))), .6), (.78, sweep(350, 300, .9) * np.hanning(len(T(.9))) * (1 + .15 * np.sin(2 * np.pi * 9 * T(.9))), 1)]), .4)
wavout('quack', lp(mix(.8, [(0, rasp(420, 300, .16, 110), 1), (.24, rasp(410, 290, .15, 110), .8), (.46, rasp(400, 280, .14, 110), .6)]), 3), .35)
t = T(.9); wavout('buzz', lp(np.sign(np.sin(2 * np.pi * (195 + 12 * np.sin(2 * np.pi * 3 * t)) * t)), 6) * np.hanning(len(t)), .22)
t = T(.7); wavout('crackle', mix(.7, [(rng.random() * .6, ns(.03) * np.exp(-T(.03) * 120), .5 + rng.random()) for i in range(14)]) + lp(ns(.7), 18) * .5 * np.hanning(len(t)), .5)
print('living ok')

# Ossify, 2026-12-27
def growl_(f0, f1, s_, r=31): t_ = T(s_); w_ = 1 + .16 * np.sin(2 * np.pi * r * t_) + .08 * np.sin(2 * np.pi * 7 * t_); ph = 2 * np.pi * np.cumsum(np.linspace(f0, f1, len(t_)) * w_) / SR; return np.tanh(1.8 * (np.sin(ph) + .7 * np.sin(2 * ph + .4) + .6 * np.sin(3 * ph) + .45 * np.sin(5 * ph) + .9 * lp(ns(s_), 5)))
t = T(2.6); wavout('tyrant', growl_(120, 58, 2.6) * np.clip(t * 7, 0, 1) * np.clip((2.6 - t) * 1.3, 0, 1) + .6 * growl_(61, 34, 2.6, 19) * np.hanning(len(t)), .8)
t = T(1.1); wavout('tyrantpain', growl_(260, 90, 1.1, 43) * np.clip(t * 20, 0, 1) * np.exp(-t * 2.2), .7)
t = T(1.5); wavout('slam', sweep(110, 28, 1.5) * np.exp(-t * 4) * 1.6 + lp(ns(1.5), 26) * np.exp(-t * 7) * 3 + (rng.random(len(t)) > .997) * lp(ns(1.5), 8) * np.exp(-t * 2) * 7, .9)
t = T(3.0); wavout('flamebreath', (lp(ns(3.0), 14) * 1.6 + lp(ns(3.0), 4) * .4) * (.75 + .25 * lp(ns(3.0), 900) / .03) * np.clip(t * 4, 0, 1) * np.clip((3.0 - t) * 2.5, 0, 1), .6)
L_ = 19.2; bt = .4; parts = [] # his march: drums, a low brass line, and a bell that is out of tune
for i in range(48):
    a_ = i * bt; q = T(.5)
    if i % 4 in (0, 2) or i % 16 == 15: parts.append((a_, sweep(96, 34, .5) * np.exp(-q * 9), 1.15))
    if i % 2 == 1: parts.append((a_, lp(ns(.2), 3) * np.exp(-T(.2) * 26), .5))
    if i % 8 in (6, 7): parts.append((a_ + bt / 2, lp(ns(.2), 5) * np.exp(-T(.2) * 22), .55))
for k, (f_, n_) in enumerate(((55, 4), (55, 2), (65.4, 2), (58.3, 4), (51.9, 4), (55, 4), (82.4, 2), (77.8, 2), (73.4, 4), (69.3, 4), (55, 4), (65.4, 2), (58.3, 2), (51.9, 4), (49, 2), (51.9, 2))):
    a_ = sum(x[1] for x in ((0, 4), (0, 2), (0, 2), (0, 4), (0, 4), (0, 4), (0, 2), (0, 2), (0, 4), (0, 4), (0, 4), (0, 2), (0, 2), (0, 4), (0, 2), (0, 2))[:k]) * bt; s_ = n_ * bt; q = T(s_); v_ = sum(np.sin(2 * np.pi * f_ * m_ * q + .3 * m_) / m_ ** .8 for m_ in range(1, 9)); parts.append((a_, lp(np.tanh(v_), 5) * np.clip(q * 14, 0, 1) * np.exp(-q * .8) * np.clip((s_ - q) * 12, 0, 1), .5))
    if k % 2 == 0: parts.append((a_, bell(f_ * 8.06, 1.6, 3), .16))
b_ = mix(L_ + .4, parts); wavout('music_boss', b_[:int(L_ * SR)], .55)
print('ossify ok')

# the Mullet Eagle, 2026-12-27: a proud falling scream, and somebody's guitar
t = T(1.7); f_ = 2900 * np.exp(-t * .52) + 420 * np.exp(-t * 16) + 40 * np.sin(2 * np.pi * 31 * t); ph = 2 * np.pi * np.cumsum(f_) / SR
wavout('screech', (np.tanh(1.6 * (np.sin(ph) + .35 * np.sin(2.01 * ph) + .5 * lp(ns(1.7), 3))) * np.clip(t * 30, 0, 1) * np.exp(-t * 1.5) * np.clip((1.7 - t) * 4, 0, 1)), .42)
def pluck_(f, s, bend=0.0):
    t_ = T(s); g_ = f * (1 + bend * np.clip(t_ * 5, 0, 1) + .006 * np.sin(2 * np.pi * 5.5 * t_) * np.clip(t_ * 3 - .6, 0, 1)); p_ = 2 * np.pi * np.cumsum(g_) / SR
    return lp(np.tanh(3.2 * sum(np.sin(p_ * k + k) / k for k in (1, 2, 3, 4, 5))), 3) * np.exp(-t_ * 2.0) * np.clip(t_ * 200, 0, 1) * np.clip((s - t_) * 12, 0, 1)
wavout('twang', mix(.8, [(0, pluck_(196, .8, .12), 1), (0, pluck_(294, .7, .12), .7)]), .45)
wavout('lick', mix(2.6, [(0, pluck_(196, .22), .8), (.14, pluck_(233, .2), .8), (.28, pluck_(262, .3, .06), .9), (.52, pluck_(294, .22), .8), (.66, pluck_(349, .24), .9), (.84, pluck_(392, 1.7, .122), 1.1), (.84, pluck_(196, 1.6), .6)]), .5)
print('eagle ok')

# Lili, Sporetail and the Teenster, 2026-12-27
t = T(.45); wavout('squirt', (lp(ns(.45), 3) * (np.exp(-((t - .1) * 16) ** 2) * 1.4 + np.exp(-((t - .27) * 11) ** 2)) + .35 * sweep(500, 1500, .45) * np.exp(-((t - .12) * 14) ** 2)), .4)
t = T(.8); wavout('puff', lp(ns(.8), 11) * np.exp(-t * 5) * np.clip(t * 40, 0, 1) * 2 + sweep(170, 60, .8) * np.exp(-t * 9) * .7, .55)
t = T(1.3); g_ = np.clip(np.sin(2 * np.pi * (6.5 + 2 * t) * t), 0, 1) ** .6; wavout('wheeze', (lp(ns(1.3), 4) * .8 + np.tanh(2 * np.sin(2 * np.pi * np.cumsum(330 - 90 * t + 40 * np.sin(2 * np.pi * 27 * t)) / SR)) * .35) * g_ * np.exp(-t * 1.4), .4)
t = T(1.0); wavout('creak', lp(np.sign(np.sin(2 * np.pi * np.cumsum(38 + 34 * np.sin(2 * np.pi * .7 * t)) / SR)) * np.exp(-((SR * t) % 260) / 60), 5) * np.hanning(len(t)), .3)
def vow_(f0, f1, s, a, b):
    t_ = T(s); f = np.linspace(f0, f1, len(t_)) * (1 + .012 * np.sin(2 * np.pi * 6 * t_)); ph = 2 * np.pi * np.cumsum(f) / SR; o = np.zeros(len(t_)); m = np.linspace(0, 1, len(t_))
    for k in range(1, 16): fk = f * k; o += np.sin(ph * k) / k ** .5 * sum(np.exp(-((fk - (x * (1 - m) + y * m)) / 170) ** 2) * q for x, y, q in zip(a, b, (1, .8, .5)))
    return o * np.clip(t_ * 25, 0, 1) * np.clip((s - t_) * 12, 0, 1)
wavout('teen', mix(.95, [(0, vow_(300, 420, .28, (500, 1500, 2500), (320, 2300, 3000)), .9), (.27, vow_(430, 230, .62, (330, 2200, 2900), (350, 850, 2300)), 1)]), .4) # eww
print('three ok')
