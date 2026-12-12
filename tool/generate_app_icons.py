"""Regenerates the boop. launcher icons for Android, iOS and web.

Run from anywhere: python3 tool/generate_app_icons.py (needs Pillow).
Draws a Fredoka Bold "b." (cream, rose period) on deep plum with an
ordered-dither dusk horizon and one pixel star, then writes every size.
"""
from PIL import Image, ImageDraw, ImageFont
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT = os.path.join(ROOT, 'assets/fonts/Fredoka-Variable.ttf')
PLUM, MID, PEACH = (35,25,45), (132,74,96), (230,159,147)
CREAM, ROSE = (247,239,229), (242,141,168)
BAYER = [[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]

def sky(n, cells=64, start=.78):
    """Deep plum with an ordered-dither dusk horizon in the lower part."""
    small = Image.new('RGB', (cells, cells), PLUM)
    px = small.load()
    for y in range(cells):
        v = (y + .5) / cells
        t = max(0., (v - start) / (1 - start)) ** 1.3
        for x in range(cells):
            th = (BAYER[y % 4][x % 4] + .5) / 16
            if t < .7:
                px[x, y] = MID if t / .7 > th else PLUM
            else:
                px[x, y] = PEACH if (t - .7) / .3 > th * 1.6 else MID
    return small.resize((n, n), Image.NEAREST)

def star(d, n, cx, cy, cell, color):
    for dx, dy in [(0,0),(-1,0),(1,0),(0,-1),(0,1)]:
        x, y = cx + dx * cell, cy + dy * cell
        d.rectangle([x, y, x + cell - 1, y + cell - 1], fill=color)

def glyph(n, height_frac, layer=None, mono=None):
    """Draw 'b.' centred, ascender-to-baseline height = height_frac*n."""
    img = layer if layer is not None else Image.new('RGBA', (n, n), (0,0,0,0))
    d = ImageDraw.Draw(img)
    size = 100
    f = ImageFont.truetype(FONT, size); f.set_variation_by_axes([700, 100])
    bb = f.getbbox('b', anchor='ls')
    size = size * height_frac * n / (bb[3] - bb[1])
    f = ImageFont.truetype(FONT, int(round(size))); f.set_variation_by_axes([700, 100])
    bb = f.getbbox('b', anchor='ls'); pb = f.getbbox('.', anchor='ls')
    gap = -size * .02
    w_b = bb[2] - bb[0]; w_p = pb[2] - pb[0]
    total = w_b + gap + w_p
    x0 = (n - total) / 2 - bb[0]
    h = bb[3] - bb[1]
    base = (n + h) / 2 - n * .035
    d.text((x0, base), 'b', font=f, fill=mono or CREAM, anchor='ls')
    d.text((x0 + bb[2] + gap - pb[0], base), '.', font=f, fill=mono or ROSE, anchor='ls')
    return img

def full(n=1024, rounded=False):
    img = sky(n).convert('RGBA')
    d = ImageDraw.Draw(img)
    cell = n // 40
    star(d, n, int(n*.76), int(n*.2), cell, CREAM)
    glyph(n, .5, img)
    if rounded:
        m = Image.new('L', (n, n), 0)
        ImageDraw.Draw(m).rounded_rectangle([0,0,n-1,n-1], radius=int(n*.2), fill=255)
        img.putalpha(m)
    return img

def save(img, size, path, rgb=False):
    out = img.resize((size, size), Image.LANCZOS)
    if rgb: out = out.convert('RGB')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out.save(path, optimize=True)

master = full(1024)
rounded = full(1024, rounded=True)

# iOS: opaque, full bleed.
ios = f'{ROOT}/ios/Runner/Assets.xcassets/AppIcon.appiconset'
for name in os.listdir(ios):
    if name.endswith('.png'):
        pt, scale = name[len('Icon-App-'):-len('.png')].split('@')
        px = round(float(pt.split('x')[0]) * int(scale[0]))
        save(master, px, f'{ios}/{name}', rgb=True)

# Android legacy (API < 26): rounded square.
res = f'{ROOT}/android/app/src/main/res'
dens = {'mdpi':1, 'hdpi':1.5, 'xhdpi':2, 'xxhdpi':3, 'xxxhdpi':4}
for k, s in dens.items():
    save(rounded, int(48*s), f'{res}/mipmap-{k}/ic_launcher.png')
# Android adaptive (API 26+): 108dp layers, glyph inside the 66dp safe zone.
bg = sky(1024, start=.64)
d = ImageDraw.Draw(bg); cell = 1024 // 40
star(d, 1024, int(1024*.655), int(1024*.315), cell, CREAM)
fg = glyph(1024, .5 * 72/108)
mono = glyph(1024, .5 * 72/108, mono=(255,255,255))
for k, s in dens.items():
    save(bg, int(108*s), f'{res}/mipmap-{k}/ic_launcher_background.png', rgb=True)
    save(fg, int(108*s), f'{res}/mipmap-{k}/ic_launcher_foreground.png')
    save(mono, int(108*s), f'{res}/mipmap-{k}/ic_launcher_monochrome.png')

# Web.
save(rounded, 192, f'{ROOT}/web/icons/Icon-192.png')
save(rounded, 512, f'{ROOT}/web/icons/Icon-512.png')
mask = Image.alpha_composite(bg.convert('RGBA'), glyph(1024, .5 * .8))
save(mask, 192, f'{ROOT}/web/icons/Icon-maskable-192.png', rgb=True)
save(mask, 512, f'{ROOT}/web/icons/Icon-maskable-512.png', rgb=True)
save(rounded, 32, f'{ROOT}/web/favicon.png')
print('Icons written.')
