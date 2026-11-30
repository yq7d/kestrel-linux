import sys
import numpy as np
from PIL import Image, ImageFilter, ImageOps

path, crop, mode, width = sys.argv[1], tuple(map(int, sys.argv[2].split(','))), sys.argv[3], int(sys.argv[4])
inv = len(sys.argv) > 5 and sys.argv[5] == 'inv'

img = Image.open(path).convert('L').crop(crop)
img = ImageOps.autocontrast(img, cutoff=1)
if inv:
    img = ImageOps.invert(img)

def out(lines):
    lines = [l.rstrip() for l in lines]
    while lines and not lines[0].strip(): lines.pop(0)
    while lines and not lines[-1].strip(): lines.pop()
    print('\n'.join(lines))

if mode == 'braille':
    thr = int(sys.argv[6]) if len(sys.argv) > 6 else 200
    w = width * 2
    h = int(img.height * w / img.width)
    h -= h % 4
    a = np.array(img.resize((w, h), Image.LANCZOS)) < thr
    bits = [(0,0,0x01),(1,0,0x02),(2,0,0x04),(0,1,0x08),(1,1,0x10),(2,1,0x20),(3,0,0x40),(3,1,0x80)]
    lines = []
    for y in range(0, h, 4):
        row = ''
        for x in range(0, w, 2):
            c = 0
            for dy, dx, b in bits:
                if a[y+dy, x+dx]: c |= b
            row += chr(0x2800 + c) if c else ' '
        lines.append(row)
    out(lines)

elif mode == 'ascii':
    ramp = " .'`^,:;Il!i><~+_-?][}{1)(|/tfjrxnuvczXYUJCLQ0OZmwqpdbkhao*#MW&8%B@$"
    h = int(img.height * width / img.width * 0.5)
    a = np.array(img.resize((width, h), Image.LANCZOS)).astype(float) / 255
    lines = []
    for row in a:
        lines.append(''.join(' ' if v > 0.93 else ramp[int((1 - v) * (len(ramp) - 1))] for v in row))
    out(lines)

elif mode == 'shade':
    ramp = " ░▒▓█"
    h = int(img.height * width / img.width * 0.5)
    a = np.array(img.resize((width, h), Image.LANCZOS)).astype(float) / 255
    lines = []
    for row in a:
        lines.append(''.join(' ' if v > 0.92 else ramp[min(4, 1 + int((1 - v) * 4.2))] for v in row))
    out(lines)

if mode == 'dbraille':
    thr = int(sys.argv[6]); gamma = float(sys.argv[7])
    w = width * 2
    h = int(img.height * w / img.width); h -= h % 4
    g = np.array(img.resize((w, h), Image.LANCZOS)).astype(float)
    mask = g < thr
    v = 1 - (g / 255) ** gamma   # ink amount
    v[~mask] = 0
    a = np.zeros_like(mask)
    e = v.copy()
    for y in range(h):
        for x in range(w):
            o = e[y, x] >= 0.5
            a[y, x] = o and mask[y, x]
            err = e[y, x] - (1.0 if o else 0.0)
            if x+1 < w: e[y, x+1] += err*7/16
            if y+1 < h:
                if x > 0: e[y+1, x-1] += err*3/16
                e[y+1, x] += err*5/16
                if x+1 < w: e[y+1, x+1] += err*1/16
    bits = [(0,0,0x01),(1,0,0x02),(2,0,0x04),(0,1,0x08),(1,1,0x10),(2,1,0x20),(3,0,0x40),(3,1,0x80)]
    lines = []
    for y in range(0, h, 4):
        row = ''
        for x in range(0, w, 2):
            c = 0
            for dy, dx, b in bits:
                if a[y+dy, x+dx]: c |= b
            row += chr(0x2800 + c) if c else ' '
        lines.append(row)
    out(lines)
