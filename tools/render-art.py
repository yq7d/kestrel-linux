#!/usr/bin/env python3
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

SRC = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / 'src')
SHARE = SRC / 'usr/share/kestrel'
PLY = SRC / 'usr/share/plymouth/themes/kestrel'

BG = (14, 15, 17)
RUST = (200, 100, 42)
CREAM = (232, 220, 196)
SLATE = (91, 100, 112)

TEXT_FONT = None
for _f in ['/usr/share/fonts/TTF/JetBrainsMonoNerdFontMono-Regular.ttf',
           '/usr/share/fonts/TTF/JetBrainsMonoNLNerdFontMono-Regular.ttf',
           '/usr/share/fonts/TTF/DejaVuSansMono.ttf']:
    if Path(_f).exists():
        TEXT_FONT = _f
        break

def render(path, size, color, bg=None, pad=0):
    lines = Path(path).read_text(encoding='utf-8').rstrip('\n').split('\n')
    ss = 2
    fnt = ImageFont.truetype(TEXT_FONT, size * ss)
    cw = fnt.getlength('\u28ff')
    asc, desc = fnt.getmetrics()
    lh = asc + desc
    cols = max(len(l) for l in lines)
    W, H = int(cols * cw + 2 * pad * ss), int(len(lines) * lh + 2 * pad * ss)
    img = Image.new('RGBA', (W, H), bg + (255,) if bg else (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for row, line in enumerate(lines):
        for col, ch in enumerate(line):
            if ch != ' ':
                d.text((pad * ss + col * cw, pad * ss + row * lh), ch, font=fnt, fill=color + (255,))
    bbox = img.getbbox() if not bg else (0, 0, W, H)
    img = img.crop(bbox)
    return img.resize((img.width // ss, img.height // ss), Image.LANCZOS)

def font(size):
    for f in ['/usr/share/fonts/TTF/JetBrainsMono-Bold.ttf',
              '/usr/share/fonts/TTF/DejaVuSansMono-Bold.ttf',
              '/usr/share/fonts/dejavu/DejaVuSansMono-Bold.ttf']:
        if Path(f).exists():
            return ImageFont.truetype(f, size)
    return ImageFont.load_default()

def spaced(d, xy_center, text, fnt, fill, tracking):
    widths = [d.textlength(c, font=fnt) for c in text]
    total = sum(widths) + tracking * (len(text) - 1)
    x = xy_center[0] - total / 2
    for c, cw in zip(text, widths):
        d.text((x, xy_center[1]), c, font=fnt, fill=fill)
        x += cw + tracking

def main():
    PLY.mkdir(parents=True, exist_ok=True)
    splash = SHARE / 'logo-splash.txt'
    small = SHARE / 'logo-small.txt'

    logo = render(splash, 21, RUST)
    logo.save(PLY / 'logo.png')
    wm = Image.new('RGBA', (600, 60), (0, 0, 0, 0))
    spaced(ImageDraw.Draw(wm), (300, 10), 'KESTREL', font(30), CREAM + (255,), 14)
    wm.save(PLY / 'wordmark.png')
    Image.new('RGBA', (360, 2), SLATE + (160,)).save(PLY / 'track.png')
    Image.new('RGBA', (360, 2), RUST + (255,)).save(PLY / 'bar.png')
    Image.new('RGBA', (360, 36), (30, 32, 36, 255)).save(PLY / 'entry.png')
    Image.new('RGBA', (8, 8), CREAM + (255,)).save(PLY / 'bullet.png')

    wall = Image.new('RGBA', (1920, 1080), BG + (255,))
    art = render(splash, 24, RUST)
    art.putalpha(art.getchannel('A').point(lambda a: int(a * 0.85)))
    wall.alpha_composite(art, ((1920 - art.width) // 2, (1080 - art.height) // 2 - 60))
    spaced(ImageDraw.Draw(wall), (960, 1080 // 2 + art.height // 2 - 10), 'KESTREL', font(26), SLATE + (255,), 16)
    wall.convert('RGB').save(SHARE / 'wallpaper.png')

    big = render(small, 40, CREAM)
    for name, hgt in (('icon-bar.png', 20), ('icon-256.png', 256)):
        w = round(big.width * hgt / big.height)
        if name == 'icon-256.png':
            w, hgt = 256, round(big.height * 256 / big.width)
        big.resize((w, hgt), Image.LANCZOS).save(SHARE / name)
    print('rendered into', SHARE, 'and', PLY)

if __name__ == '__main__':
    main()
