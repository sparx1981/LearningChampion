"""Turns the painted source pictures into the app's art.

Usage: python3 tool/make_art.py SOURCE_DIR
SOURCE_DIR holds stadium.png, painted-penalty.png (for the ball) and the
poses run, strike, cheer, ready and dive (see-through, bright green kit).
"""
import sys
from PIL import Image, ImageDraw

src, out = sys.argv[1], 'assets/art'
# Main kit colours, in the same order as `kits` in lib/widgets.dart.
KITS = ['E53935', '1E63D6', '5BC8F5', '1F9D55', 'FFC107', '7E3FF2', '26262C', '7A1F3D']
SCALE = .5

Image.open(f'{src}/stadium.png').convert('RGB').save(f'{out}/stadium.webp', quality=82)

ball = Image.open(f'{src}/painted-penalty.png').convert('RGB').crop((366, 848, 507, 975))
mask = Image.new('L', (ball.width * 4, ball.height * 4), 0)
ImageDraw.Draw(mask).ellipse([2, 2, mask.width - 3, mask.height - 3], fill=255)
ball.putalpha(mask.resize(ball.size, Image.LANCZOS))
ball.resize((140, 140), Image.LANCZOS).save(f'{out}/ball.webp', quality=90)

for pose in ['run', 'strike', 'cheer', 'ready', 'dive']:
    im = Image.open(f'{src}/{pose}.png').convert('RGBA')
    alpha = im.split()[3].point(lambda a: 0 if a < 16 else a)
    im.putalpha(alpha)
    box = alpha.getbbox()
    im = im.crop(box)
    im = im.resize((round(im.width * SCALE), round(im.height * SCALE)), Image.LANCZOS)
    hsv = im.convert('RGB').convert('HSV')
    pixels, tones = list(im.getdata()), list(hsv.getdata())
    # Painted green: hue between about 80 and 165 degrees, clearly saturated.
    green = [i for i, (h, s, v) in enumerate(tones) if 56 <= h <= 118 and s > 90]
    middle = sorted(tones[i][2] for i in green)[len(green) // 2]
    for k, colour in enumerate(KITS):
        target = [int(colour[j:j + 2], 16) for j in (0, 2, 4)]
        new = list(pixels)
        for i in green:
            shade = tones[i][2] / middle
            r, g, b, a = pixels[i]
            new[i] = tuple(min(255, round(c * shade + max(0, shade - 1) * 45)) for c in target) + (a,)
        dyed = Image.new('RGBA', im.size)
        dyed.putdata(new)
        dyed.save(f'{out}/{pose}_{k}.webp', quality=86)
    print(pose, box, len(green))
