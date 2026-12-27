"""The Goohawk's words, spoken by a local voice (Kokoro, Apache 2.0) and pushed through slime.
Needs a Python with kokoro, torch and scipy.  python3 voices.py [ids...]
Change a line here AND in game/scripts/beast.gd (LINES), then run this again. JC writes the final words."""
import os, sys, wave
import numpy as np
O = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'game', 'sound'); SR = 22050
LINES = dict(hello='Hello!', hello2='Hello, wizard.', apple='Blue apple?', yum='Yum!', more='More blue apple.', pretty='Pretty bird.', goo='Pretty goo.', drip="I'm dripping.", where='Where did everybody go?', whos="Who's a good wizard?",
    red='Red thing! Red thing!', dark='Dark. Dark. Dark.', tame="You're my wizard now.", gift='Found it. Found it.', stay='Okay.', come='Wait for me!',
    split='Split wood!', lift='Lift!', mold='Mold land!', glow='Glow!', ember='Ember bolt!', home='Home ward!', gust='Gust!', regrow='Re-grow!', toast='Hearth hand!')
if __name__ == '__main__':
    import torch; from kokoro import KPipeline; torch.set_num_threads(6)
    P = KPipeline(lang_code='a', repo_id='hexgrad/Kokoro-82M')
    for k, t in LINES.items():
        if sys.argv[1:] and k not in sys.argv[1:]: continue
        x = np.concatenate([r.audio.numpy() for r in P(t, voice='am_puck', speed=.7)]); a = np.abs(x) > .012
        x = x[max(0, a.argmax() - 400):len(x) - max(0, a[::-1].argmax() - 1500)]
        n = int(len(x) / 24000 / 1.36 * SR); at = np.linspace(0, len(x) - 1, n); tt = np.arange(n) / SR # a third higher, like a bird
        at = np.clip(at + 24000 * (.0016 * np.sin(2 * np.pi * 6.5 * tt) + .0004 * np.sin(2 * np.pi * 31 * tt)), 0, len(x) - 1); y = np.interp(at, np.arange(len(x)), x) # wobble, then a wet gargle
        y /= np.abs(y).max(); y = np.tanh(y * 1.8); g = y * (.72 + .28 * np.sin(2 * np.pi * 34 * tt)); d = int(.006 * SR); w = g.copy(); w[d:] += .45 * g[:-d]; w = np.concatenate([w, np.zeros(1500)])
        w = w / np.abs(w).max() * .75
        with wave.open(f'{O}/gv_{k}.wav', 'wb') as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((w * 32767).astype('<i2').tobytes())
        print(k, round(len(w) / SR, 2), flush=True)
