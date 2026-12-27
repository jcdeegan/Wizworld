"""Lays test pictures side by side.  python3 sheet.py folder out.png 01 02 ..."""
import sys, glob
from PIL import Image
fs = [glob.glob(f'{sys.argv[1]}/{n}*.png')[0] for n in sys.argv[3:]]; W, H = 900, 506
s = Image.new('RGB', (W * 2, H * ((len(fs) + 1) // 2)))
for i, f in enumerate(fs): s.paste(Image.open(f).convert('RGB').resize((W, H), Image.LANCZOS), (i % 2 * W, i // 2 * H))
s.save(sys.argv[2])
