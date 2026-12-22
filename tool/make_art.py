"""Turns the painted source pictures into the app's art.

Usage: python3 tool/make_art.py SOURCE_DIR
SOURCE_DIR holds stadium.png, painted-penalty.png (for the ball) and the
poses run, run2, windup, strike, cheer, ready, leap and dive (see-through,
bright green kit). Each pose is written for 4 boys and 8 kits.
"""
import sys
from PIL import Image, ImageDraw

src, out = sys.argv[1], 'assets/art'
# Main kit colours, in the same order as `kits` in lib/widgets.dart.
KITS = ['E53935', '1E63D6', '5BC8F5', '1F9D55', 'FFC107', '7E3FF2', '26262C', '7A1F3D']
SCALE = .46

Image.open(f'{src}/stadium.png').convert('RGB').save(f'{out}/stadium.webp', quality=82)

ball = Image.open(f'{src}/painted-penalty.png').convert('RGB').crop((366, 848, 507, 975))
mask = Image.new('L', (ball.width * 4, ball.height * 4), 0)
ImageDraw.Draw(mask).ellipse([2, 2, mask.width - 3, mask.height - 3], fill=255)
ball.putalpha(mask.resize(ball.size, Image.LANCZOS))
ball.resize((140, 140), Image.LANCZOS).save(f'{out}/ball.webp', quality=90)

# Head areas (centre, radius) in the 1024px pictures: dark warm pixels there
# are hair, everything else warm is skin.
HEADS = {
    'run': (520, 140, 150), 'run2': (545, 135, 150), 'windup': (515, 140, 150),
    'strike': (447, 135, 150), 'cheer': (502, 155, 140), 'ready': (512, 165, 150),
    'leap': (440, 185, 160), 'dive': (410, 345, 150),
}
# (skin, hair) multipliers for each boy. The first is the painting as it is.
BOYS = [
    None,
    ((.55, .46, .42), (.45, .42, .42)),  # deep brown skin, black hair
    ((1.08, 1.12, 1.14), (2.7, 2.35, 1.35)),  # fair skin, blond hair
    ((.83, .76, .70), (1.9, .95, .55)),  # light brown skin, auburn hair
]


def smooth(x, low, high):
    return min(1.0, max(0.0, (x - low) / (high - low)))


def boys(im, pose):
    """The picture repainted once for each boy."""
    hx, hy, radius = HEADS[pose]
    hsv = list(im.convert('RGB').convert('HSV').getdata())
    pixels = list(im.getdata())
    warm = []  # (index, how much of it is skin)
    for i, (h, s, v) in enumerate(hsv):
        if not (h <= 27 or h >= 250) or s < 70 or pixels[i][3] == 0:
            continue
        x = (i % im.width) / SCALE + im.info['left']
        y = (i // im.width) / SCALE + im.info['top']
        head = (x - hx) ** 2 + (y - hy) ** 2 < radius ** 2
        warm.append((i, smooth(v, 105, 165) if head else 1.0))
    for boy in BOYS:
        if boy is None:
            yield pixels
            continue
        skin, hair = boy
        new = list(pixels)
        for i, part in warm:
            r, g, b, a = pixels[i]
            new[i] = tuple(
                min(255, round(c * (k * part + j * (1 - part))))
                for c, k, j in zip((r, g, b), skin, hair)
            ) + (a,)
        yield new


for pose in HEADS:
    im = Image.open(f'{src}/{pose}.png').convert('RGBA')
    alpha = im.split()[3].point(lambda a: 0 if a < 16 else a)
    im.putalpha(alpha)
    box = alpha.getbbox()
    im = im.crop(box)
    im = im.resize((round(im.width * SCALE), round(im.height * SCALE)), Image.LANCZOS)
    im.info['left'], im.info['top'] = box[0], box[1]
    tones = list(im.convert('RGB').convert('HSV').getdata())
    # Painted green: hue between about 80 and 165 degrees, clearly saturated.
    green = [i for i, (h, s, v) in enumerate(tones) if 56 <= h <= 118 and s > 90]
    middle = sorted(tones[i][2] for i in green)[len(green) // 2]
    for boy, pixels in enumerate(boys(im, pose)):
        for k, colour in enumerate(KITS):
            target = [int(colour[j:j + 2], 16) for j in (0, 2, 4)]
            new = list(pixels)
            for i in green:
                shade = tones[i][2] / middle
                a = pixels[i][3]
                new[i] = tuple(min(255, round(c * shade + max(0, shade - 1) * 45)) for c in target) + (a,)
            dyed = Image.new('RGBA', im.size)
            dyed.putdata(new)
            dyed.save(f'{out}/{pose}_{boy}_{k}.webp', quality=82)
    print(f"  static const {pose} = Rect.fromLTRB{box};")
