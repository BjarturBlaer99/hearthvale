"""Mock-ups for the sword plan (scratch, not the game): a probed sword brought onto the master
palette, pre-rotated to 32 angles at the art's own pixels (a RotSprite-like scale, turn, and
majority-vote shrink), and the slash rebuilt tick by tick with it: held at the paw, an eased
sweep, and a smear of whole art pixels. Also the reach pictures, before and after."""
from PIL import Image, ImageDraw
from collections import Counter
import math, sys, os

ROOT = 'art/pixellab/sword-probe/upright-24'
OUT = 'docs/progress/sword-plan'
sheet = Image.open('gameplay/player/player_sheet.png').convert('RGBA')

# --- the master palette
pal = []
for line in open('art/palettes/hearthvale.gpl', encoding='utf-8'):
    parts = line.split()
    if len(parts) >= 3 and all(p.isdigit() for p in parts[:3]):
        pal.append(tuple(int(p) for p in parts[:3]))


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


PAL_LAB = [(c, oklab(c)) for c in pal]


def nearest(rgb):
    lab = oklab(rgb)
    return min(PAL_LAB, key=lambda pc: sum((a - b) ** 2 for a, b in zip(pc[1], lab)))[0]


def onto_palette(im):
    im = im.convert('RGBA')
    out = Image.new('RGBA', im.size, (0, 0, 0, 0))
    cache = {}
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = im.getpixel((x, y))
            if a < 128:
                continue
            k = (r, g, b)
            if k not in cache:
                cache[k] = nearest(k)
            out.putpixel((x, y), cache[k] + (255,))
    return out


def grip_of(im):
    """The grip: the column of the blade's middle, three rows above the sword's foot."""
    bb = im.getbbox()
    return ((bb[0] + bb[2] - 1) / 2.0, bb[3] - 3.5)


def rotated(im, grip, screen_deg, size=48, k=8):
    """The upright sword `im` turned to point at `screen_deg` (0 right, 90 down), its grip at
    the middle of a `size` canvas: scaled k times, turned nearest, shrunk by majority."""
    big = im.resize((im.width * k, im.height * k), Image.NEAREST)
    canvas = Image.new('RGBA', (size * k, size * k), (0, 0, 0, 0))
    gx, gy = grip
    canvas.alpha_composite(big, (int(size * k / 2 - gx * k - k / 2), int(size * k / 2 - gy * k - k / 2)))
    turned = canvas.rotate(-(screen_deg + 90.0), resample=Image.NEAREST, center=(size * k / 2, size * k / 2))
    out = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    px = turned.load()
    for y in range(size):
        for x in range(size):
            votes = Counter()
            for yy in range(y * k + 1, y * k + k - 1):
                for xx in range(x * k + 1, x * k + k - 1):
                    votes[px[xx, yy]] += 1
            colour, n = votes.most_common(1)[0]
            if colour[3] == 0:
                opaque = [(c, m) for c, m in votes.items() if c[3] > 0]
                if opaque and sum(m for _, m in opaque) >= n * 0.9:
                    colour = max(opaque, key=lambda cm: cm[1])[0]
            out.putpixel((x, y), colour)
    return out


ANGLES = 32
picks = {'wood': 3, 'iron': 10}
swords = {}
for name, idx in picks.items():
    im = onto_palette(Image.open(f'{ROOT}/frame_{idx}.png'))
    bb = im.getbbox()
    im = im.crop((0, 0, 24, 24))
    g = grip_of(im)
    tip_len = g[1] - bb[1] + 0.5
    frames = [rotated(im, g, i * 360.0 / ANGLES) for i in range(ANGLES)]
    swords[name] = (im, g, tip_len, frames)
    print(name, 'candidate', idx, 'bbox', bb, 'grip', g, 'grip to tip', tip_len)

# --- 1. the angles sheet
Z = 4
cellw = 48 * Z
rows = len(swords)
img = Image.new('RGBA', (16 * (cellw // 2 + 2) + 4, rows * 2 * (cellw // 2 + 2) + 4), (52, 56, 64, 255))
for r, (name, (_, _, _, frames)) in enumerate(swords.items()):
    for i, fr in enumerate(frames):
        f = fr.resize((48 * Z // 2, 48 * Z // 2), Image.NEAREST)
        bg = Image.new('RGBA', f.size, (118, 168, 88, 255))
        bg.alpha_composite(f)
        x = 2 + (i % 16) * (cellw // 2 + 2)
        y = 2 + (r * 2 + i // 16) * (cellw // 2 + 2)
        img.paste(bg, (x, y))
img.save(f'{OUT}/probe_32_angles.png')


# --- 2. the slash tick by tick, after
def ease(t):  # fast through the middle, slowing into the end (ease-out cubic)
    return 1 - (1 - t) ** 3


def smear_pixels(grip, reach, a0, a1, inner):
    """Whole art pixels between radius `inner` and `reach` round `grip`, from angle a0 to a1."""
    pts = set()
    lo, hi = min(a0, a1), max(a0, a1)
    steps = max(2, int((hi - lo) * reach))
    for i in range(steps + 1):
        a = lo + (hi - lo) * i / steps
        for rr in range(int(inner), int(reach) + 1):
            pts.add((round(grip[0] + math.cos(a) * rr), round(grip[1] + math.sin(a) * rr)))
    return pts


def slash_after(face, row, flip, name='iron', S=3, out_name='after_slash_ticks_side.png'):
    _, _, tip_len, frames = swords[name]
    TICKS = 18
    cell = 56
    panels = []
    prev_angles = []
    for t in range(TICKS + 2):
        p = min(t / TICKS, 1.0)
        col = 8 if p < 0.18 else (10 if p >= 0.6 else 9)
        if t > TICKS:
            col = 0
        art = Image.new('RGBA', (cell, cell), (112, 164, 84, 255))
        fr = sheet.crop((col * 32, row * 32, col * 32 + 32, row * 32 + 32))
        if flip:
            fr = fr.transpose(Image.FLIP_LEFT_RIGHT)
        feet = (cell // 2, cell // 2 + 8)
        half = 60.0
        start = face - half
        if p < 0.18:
            ang = start - 25.0 * (p / 0.18)          # drawn back with the wind-up
        else:
            ang = start - 25.0 + (2 * half + 25.0) * ease(min((p - 0.18) / 0.55, 1.0))
        hand = (feet[0], feet[1] - 8)
        layer = Image.new('RGBA', (cell, cell), (0, 0, 0, 0))
        if t <= TICKS:
            # the smear: where the tip went in the last three ticks, in whole art pixels
            d = ImageDraw.Draw(layer)
            trail = prev_angles[-3:]
            if trail and p >= 0.18:
                for k, a_prev in enumerate(trail):
                    fade = (k + 1) / (len(trail) + 1)
                    for (x, y) in smear_pixels(hand, tip_len, math.radians(a_prev), math.radians(ang), tip_len * 0.55):
                        d.point((x, y), fill=(236, 244, 255, int(70 + 110 * fade)))
                for (x, y) in smear_pixels(hand, tip_len - 0.5, math.radians(trail[-1]), math.radians(ang), tip_len - 1.5):
                    d.point((x, y), fill=(255, 255, 255, 230))
            idx = round((ang % 360) / (360.0 / ANGLES)) % ANGLES
            sw = frames[idx]
            behind = math.sin(math.radians(ang)) < -0.3
            pos = (hand[0] - 24, hand[1] - 24)
            if behind:
                art.alpha_composite(layer)
                art.alpha_composite(sw, pos)
                art.alpha_composite(fr, (feet[0] - 16, feet[1] - 24))
            else:
                art.alpha_composite(fr, (feet[0] - 16, feet[1] - 24))
                art.alpha_composite(layer)
                art.alpha_composite(sw, pos)
            prev_angles.append(ang)
        else:
            art.alpha_composite(fr, (feet[0] - 16, feet[1] - 24))
        big = art.resize((cell * S, cell * S), Image.NEAREST)
        lab = ImageDraw.Draw(big)
        lab.rectangle([0, 0, 118, 14], fill=(0, 0, 0, 160))
        nm = {8: 'windup', 9: 'slash', 10: 'follow', 0: 'idle'}[col]
        lab.text((3, 2), f'tick {t:2d}  {nm}', fill=(255, 255, 255, 255))
        panels.append(big)
    cols = 10
    w, h = panels[0].size
    grid = Image.new('RGBA', (cols * (w + 3), ((len(panels) + cols - 1) // cols) * (h + 3)), (30, 30, 36, 255))
    for i, pnl in enumerate(panels):
        grid.paste(pnl, ((i % cols) * (w + 3), (i // cols) * (h + 3)))
    grid.save(f'{OUT}/{out_name}')


slash_after(0.0, 2, True)
slash_after(90.0, 0, False, out_name='after_slash_ticks_down.png')

# --- 3. the reach, before and after
def reach_picture(after):
    Zr = 5
    cell = 96
    faces = [('down', 90.0, 0, False, (0, -6)), ('up', -90.0, 1, False, (0, -10)), ('right', 0.0, 2, True, (0, -8))]
    _, _, tip_len, frames = swords['iron']
    out = Image.new('RGBA', (len(faces) * (cell * Zr + 8), cell * Zr + 24), (40, 42, 50, 255))
    for i, (nm, face, row, flip, grip) in enumerate(faces):
        art = Image.new('RGBA', (cell, cell), (112, 164, 84, 255))
        d = ImageDraw.Draw(art)
        feet = (cell // 2, cell // 2 if nm != 'up' else cell // 2 + 22)
        if nm == 'down':
            feet = (cell // 2, cell // 2 - 18)
        if nm == 'right':
            feet = (cell // 2 - 22, cell // 2 + 4)
        # the ground's cells
        for gx in range(0, cell, 16):
            d.line([(gx + (feet[0] % 16) - 8, 0), (gx + (feet[0] % 16) - 8, cell)], fill=(100, 150, 74, 255))
        for gy in range(0, cell, 16):
            d.line([(0, gy + (feet[1] % 16) - 8), (cell, gy + (feet[1] % 16) - 8)], fill=(100, 150, 74, 255))
        ux, uy = math.cos(math.radians(face)), math.sin(math.radians(face))
        # targets one and two cells straight ahead: a slime's hurt circle (radius 6, 3 up)
        targets = [(feet[0] + ux * 16, feet[1] + uy * 16 - 3), (feet[0] + ux * 32, feet[1] + uy * 32 - 3)]
        fr = sheet.crop((9 * 32, row * 32, 9 * 32 + 32, row * 32 + 32))
        if flip:
            fr = fr.transpose(Image.FLIP_LEFT_RIGHT)
        over = Image.new('RGBA', (cell, cell), (0, 0, 0, 0))
        od = ImageDraw.Draw(over)
        if not after:
            centre, radius = feet, 28.0
            colour = (220, 60, 60, 90)
        else:
            centre, radius = (feet[0] + grip[0], feet[1] + grip[1]), tip_len
            colour = (60, 120, 230, 90)
        bb = [centre[0] - radius, centre[1] - radius, centre[0] + radius, centre[1] + radius]
        od.pieslice(bb, face - 60, face + 60, fill=colour, outline=colour[:3] + (230,))
        art.alpha_composite(over)
        hit = []
        for (tx, ty) in targets:
            dist = math.hypot(tx - centre[0], ty - centre[1])
            ok = dist - 6 <= radius
            hit.append(ok)
            d = ImageDraw.Draw(art)
            d.ellipse([tx - 6, ty - 6, tx + 6, ty + 6], outline=(40, 200, 80, 255) if ok else (90, 90, 90, 255))
            d.ellipse([tx - 4, ty - 2, tx + 4, ty + 4], fill=(120, 200, 230, 255) if ok else (150, 160, 170, 255))
        art.alpha_composite(fr, (feet[0] - 16, feet[1] - 24))
        if not after:
            # today's blade at the arc's middle: from the belt, 0.65 of the reach
            d = ImageDraw.Draw(art)
            hx, hy = feet[0], feet[1] - 8
            L = 28 * 0.65
            for a in (face,):
                tx, ty = hx + math.cos(math.radians(a)) * L, hy + math.sin(math.radians(a)) * L
                d.line([(hx + math.cos(math.radians(a)) * 3, hy + math.sin(math.radians(a)) * 3), (tx, ty)], fill=(26, 20, 31, 255), width=3)
                d.line([(hx + math.cos(math.radians(a)) * 3, hy + math.sin(math.radians(a)) * 3), (tx, ty)], fill=(214, 168, 107, 255), width=1)
        else:
            idx = round((face % 360) / (360.0 / ANGLES)) % ANGLES
            art.alpha_composite(frames[idx], (int(feet[0] + grip[0] - 24), int(feet[1] + grip[1] - 24)))
        big = art.resize((cell * Zr, cell * Zr), Image.NEAREST)
        x = i * (cell * Zr + 8)
        out.paste(big, (x, 20))
        lab = ImageDraw.Draw(out)
        lab.text((x + 4, 4), f'{nm}: {"after" if after else "today"}  one cell {"hit" if hit[0] else "missed"}, two cells {"hit" if hit[1] else "missed"}', fill=(255, 255, 255, 255))
    out.save(f'{OUT}/{"after" if after else "before"}_reach.png')


reach_picture(False)
reach_picture(True)

# the two picks, on the palette, enlarged
pk = Image.new('RGBA', (2 * 24 * 8 + 12, 24 * 8), (118, 168, 88, 255))
for i, (name, (im, g, _, _)) in enumerate(swords.items()):
    pk.alpha_composite(im.resize((24 * 8, 24 * 8), Image.NEAREST), (i * (24 * 8 + 12), 0))
pk.save(f'{OUT}/probe_picks_on_palette.png')
print('done')
