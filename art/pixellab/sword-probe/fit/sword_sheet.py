"""The sword plan's step 1 (2026-12-01): gameplay/art/sword.png from the probe's candidates 3
(the Wooden Sword) and 10 (the Iron Sword), PixelLab's call SW1 (art/pixellab/prompts.md).

Each upright sword is brought onto the master palette (nearest in OKLab, as every phase did; the
palette's first 175 colours, PixelLab's own, not the lava cavern's later ones), then turned to 32
angles at the art's own pixels, RotSprite's way: scaled up 8 times by Scale2x (which keeps the
outline's diagonals clean), turned, and each pixel of the 48x48 frame chosen by a vote of the 6x6
samples inside it. The four square angles (right, down, left, up) are the upright picture turned
exactly. Then each angle is cleaned by script (P14): lone specks taken off, pinholes filled, every
pixel on the edge of the shape made the sword's outline colour where the turn had left it a
blade's colour, and a lost tip put back 20 px from the grip.

The grip is the pixel 20 px below the tip in both pictures (12, 21): the frame's (24, 24). Angle 0
points right and they go clockwise on screen, 11.25 degrees apart. The sheet is 64 frames of 48x48
(32 wood, then 32 iron), with a row of the same frames in white beneath (the flash row every sheet
of gameplay/art/ has).

Run from the project's root:  python art/pixellab/sword-probe/fit/sword_sheet.py [preview_dir]
"""
from PIL import Image, ImageDraw
from collections import Counter
import math, os, sys

SOURCE = 'art/pixellab/sword-probe/upright-24'
OUT = 'gameplay/art/sword.png'
PICKS = [('wood', 3), ('iron', 10)]
GRIP = (12, 21)          # in the 24x24 upright picture
FRAME = 48
CENTRE = (24, 24)        # the grip's pixel in a frame
ANGLES = 32
LENGTH = 20              # grip to point, px (the plan's D5)
K = 8                    # Scale2x three times
PALETTE_COLOURS = 175    # PixelLab's own colours (phases A to E and the cat)


# --- the master palette ---------------------------------------------------------------------
def read_palette():
    out = []
    for line in open('art/palettes/hearthvale.gpl', encoding='utf-8'):
        parts = line.split()
        if len(parts) >= 3 and all(p.isdigit() for p in parts[:3]):
            out.append(tuple(int(p) for p in parts[:3]))
    return out[:PALETTE_COLOURS]


def to_lin(c):
    c = c / 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def oklab(rgb):
    r, g, b = (to_lin(v) for v in rgb)
    l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b
    m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b
    s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b
    l, m, s = (x ** (1 / 3) for x in (l, m, s))
    return (0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s)


PAL = read_palette()
PAL_LAB = [(c, oklab(c)) for c in PAL]


def nearest(rgb):
    lab = oklab(rgb)
    return min(PAL_LAB, key=lambda pc: sum((a - b) ** 2 for a, b in zip(pc[1], lab)))[0]


def onto_palette(im):
    out = Image.new('RGBA', im.size, (0, 0, 0, 0))
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = im.getpixel((x, y))
            if a >= 128:
                out.putpixel((x, y), nearest((r, g, b)) + (255,))
    return out


# --- turning ------------------------------------------------------------------------------------
def scale2x(px, w, h):
    """EPX / Scale2x: each pixel becomes four, a corner taking a neighbour's colour where two
    neighbours meet there, so diagonal edges stay one pixel wide."""
    out = [[None] * (w * 2) for _ in range(h * 2)]
    get = lambda x, y: px[min(max(y, 0), h - 1)][min(max(x, 0), w - 1)]
    for y in range(h):
        for x in range(w):
            p = px[y][x]
            a, b, c, d = get(x, y - 1), get(x + 1, y), get(x - 1, y), get(x, y + 1)
            e0 = c if (c == a and c != d and a != b) else p
            e1 = a if (a == b and a != c and b != d) else p
            e2 = c if (d == c and d != b and c != a) else p
            e3 = b if (b == d and b != a and d != c) else p
            out[2 * y][2 * x], out[2 * y][2 * x + 1] = e0, e1
            out[2 * y + 1][2 * x], out[2 * y + 1][2 * x + 1] = e2, e3
    return out


CLEAR = (0, 0, 0, 0)


def pixels(im):
    return [[im.getpixel((x, y)) for x in range(im.width)] for y in range(im.height)]


def turned(upright, index):
    """The upright 24x24 sword pointing at angle `index` (of 32), its grip at CENTRE of a 48x48
    frame, as rows of RGBA tuples."""
    frame = [[CLEAR] * FRAME for _ in range(FRAME)]
    src = pixels(upright)
    quarter = index % 8 == 0
    if quarter:
        # Exact: right, down, left, up. Upright is up; right is a quarter turn clockwise.
        turns = (index // 8 + 1) % 4
        for y in range(24):
            for x in range(24):
                if src[y][x][3] == 0:
                    continue
                dx, dy = x - GRIP[0], y - GRIP[1]
                for _ in range(turns):
                    dx, dy = -dy, dx
                frame[CENTRE[1] + dy][CENTRE[0] + dx] = src[y][x]
        return frame
    big = src
    w = h = 24
    for _ in range(3):
        big = scale2x(big, w, h)
        w, h = w * 2, h * 2
    theta = math.radians(index * 360.0 / ANGLES + 90.0)
    cos, sin = math.cos(-theta), math.sin(-theta)
    gx, gy = (GRIP[0] + 0.5) * K, (GRIP[1] + 0.5) * K
    for y in range(FRAME):
        for x in range(FRAME):
            votes = Counter()
            for sy in range(1, 7):
                for sx in range(1, 7):
                    ox = x + (sx + 0.5) / 8.0 - (CENTRE[0] + 0.5)
                    oy = y + (sy + 0.5) / 8.0 - (CENTRE[1] + 0.5)
                    u = (ox * cos - oy * sin) * K + gx
                    v = (ox * sin + oy * cos) * K + gy
                    iu, iv = int(math.floor(u)), int(math.floor(v))
                    votes[big[iv][iu] if 0 <= iu < w and 0 <= iv < h else CLEAR] += 1
            colour, n = votes.most_common(1)[0]
            if colour[3] == 0:
                # Half covered or more: keep it, so the thin tip and the pommel aren't lost.
                opaque = [(c, m) for c, m in votes.items() if c[3] > 0]
                if opaque and sum(m for _, m in opaque) >= 18:
                    colour = max(opaque, key=lambda cm: cm[1])[0]
            frame[y][x] = colour
    return frame


# --- cleaning (P14, by script) -------------------------------------------------------------------
N4 = [(1, 0), (-1, 0), (0, 1), (0, -1)]
N8 = N4 + [(1, 1), (1, -1), (-1, 1), (-1, -1)]


def lightness(c):
    return oklab(c[:3])[0]


def clean(frame, outline_colours, outline, index):
    def opaque(x, y):
        return 0 <= x < FRAME and 0 <= y < FRAME and frame[y][x][3] > 0
    fixes = Counter()
    # Pinholes: a clear pixel with three or four sides painted is filled with its darkest side.
    for y in range(FRAME):
        for x in range(FRAME):
            if frame[y][x][3] == 0:
                sides = [frame[y + dy][x + dx] for dx, dy in N4 if opaque(x + dx, y + dy)]
                if len(sides) >= 3:
                    frame[y][x] = min(sides, key=lightness)
                    fixes['pinhole'] += 1
    # Specks: a painted pixel with no painted neighbour is taken off.
    for y in range(FRAME):
        for x in range(FRAME):
            if frame[y][x][3] > 0 and not any(opaque(x + dx, y + dy) for dx, dy in N8):
                frame[y][x] = CLEAR
                fixes['speck'] += 1
    # The outline: the edge of the shape is the sword's outline, as in the upright picture.
    edge = []
    for y in range(FRAME):
        for x in range(FRAME):
            if frame[y][x][3] > 0 and any(not opaque(x + dx, y + dy) for dx, dy in N4):
                edge.append((x, y))
    for x, y in edge:
        if frame[y][x][:3] not in outline_colours:
            frame[y][x] = outline
            fixes['outline'] += 1
    # The tip: the point is LENGTH from the grip along the angle; put it back if the turn lost it.
    a = math.radians(index * 360.0 / ANGLES)
    ux, uy = math.cos(a), math.sin(a)
    far = max(((x - CENTRE[0]) * ux + (y - CENTRE[1]) * uy for y in range(FRAME) for x in range(FRAME) if frame[y][x][3] > 0))
    if far < LENGTH - 1.0:
        tx, ty = CENTRE[0] + round(ux * LENGTH), CENTRE[1] + round(uy * LENGTH)
        frame[ty][tx] = outline
        fixes['tip'] += 1
    return fixes


def frame_image(frame):
    im = Image.new('RGBA', (FRAME, FRAME), CLEAR)
    for y in range(FRAME):
        for x in range(FRAME):
            im.putpixel((x, y), frame[y][x])
    return im


def main():
    preview = sys.argv[1] if len(sys.argv) > 1 else None
    sheet = Image.new('RGBA', (FRAME * ANGLES * len(PICKS), FRAME * 2), CLEAR)
    report = []
    all_frames = []
    for s, (name, candidate) in enumerate(PICKS):
        upright = onto_palette(Image.open(f'{SOURCE}/frame_{candidate}.png').convert('RGBA'))
        src = pixels(upright)
        # The outline colours: every colour on the upright shape's edge.
        outline_colours = Counter()
        for y in range(24):
            for x in range(24):
                if src[y][x][3] > 0 and any(not (0 <= x + dx < 24 and 0 <= y + dy < 24) or src[y + dy][x + dx][3] == 0 for dx, dy in N4):
                    outline_colours[src[y][x][:3]] += 1
        outline = min(outline_colours, key=lambda c: lightness(c + (255,)))
        outline_rgba = outline + (255,)
        print(name, 'candidate', candidate, 'outline colours', ['%02x%02x%02x' % c for c in outline_colours], 'darkest', '%02x%02x%02x' % outline)
        for i in range(ANGLES):
            frame = turned(upright, i)
            fixes = clean(frame, set(outline_colours), outline_rgba, i) if i % 8 else Counter()
            report.append((name, i, dict(fixes)))
            im = frame_image(frame)
            all_frames.append(im)
            at = (s * ANGLES + i) * FRAME
            sheet.alpha_composite(im, (at, 0))
            white = Image.new('RGBA', (FRAME, FRAME), (255, 255, 255, 255))
            mask = im.split()[3]
            sheet.paste(white, (at, FRAME), mask)
    sheet.save(OUT)
    for name, i, fixes in report:
        if fixes:
            print(f'  {name} {i:2d} {i * 11.25:6.2f} deg  cleaned: {fixes}')
    if preview:
        os.makedirs(preview, exist_ok=True)
        z = 4
        cell = FRAME * z
        grid = Image.new('RGBA', (16 * (cell + 4) + 4, 4 * (cell + 4) + 4), (40, 42, 50, 255))
        for n, im in enumerate(all_frames):
            bg = Image.new('RGBA', (FRAME, FRAME), (118, 168, 88, 255))
            bg.alpha_composite(im)
            d = ImageDraw.Draw(bg)
            big = bg.resize((cell, cell), Image.NEAREST)
            grid.paste(big, (4 + (n % 16) * (cell + 4), 4 + (n // 16) * (cell + 4)))
        grid.save(os.path.join(preview, 'sword_angles.png'))
    print('wrote', OUT)


if __name__ == '__main__':
    main()
