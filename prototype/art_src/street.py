"""The street: a row of dead brick tenements over shops, a cracked pavement, setts and tram rails,
and south of the road an empty lot. The middle third is the user's first picture."""
import random
import sys
from px import *

W, H = 1920, 560
OX = 640                                     # where the picture lies in the street
STONE, STONE_L, STONE_D, STONE_S = "868178", "a39a87", "696665", "56565d"
CREAM = "c7b590"
ROOF, ROOF_D, DARK, INKY = "47464d", "413f4a", "3b3842", "332d38"
NIGHT = "26232e"
STEEL, STEEL_L, STEEL_D, STEEL_S = "6c787a", "96a09d", "5d6466", "4c4e55"
PALE = "7e8b8e"
RED = ("8b4e3f", "71403a", "91523f", "582f32")          # brick, joint, bright brick, shade
CLAY = ("a76b4f", "8b5444", "ac7050", "7a453b")
WINE = ("7a453b", "5f3733", "80493c", "4e3436")
RUST, RUST_L, RUST_D = "765541", "8f7962", "4e3436"
PLANK, PLANK_D = "b78c5e", "a76b4f"
GLOW, HALO = "fee97d", "b78c5e"


def bricks(c, x0, y0, x1, y1, tone, seed):
    r = random.Random(seed)
    b, j, l, s = tone
    c.rect(x0, y0, x1, y1, b)
    c.mottle((x0, y0, x1, y1), {b: l}, 9, 0.30, seed, 2.2)
    row = 0
    for y in range(y0 + 3, y1 + 1, 4):
        x = x0
        while x <= x1:                       # the long joints, broken here and there
            n = r.randint(5, 26)
            if r.random() < 0.80:
                c.h_(x, min(x1, x + n), y, j)
            x += n + r.randint(1, 4)
        off = (row % 2) * 5 + r.randint(0, 1)
        for x in range(x0 + 2 + off, x1, 10):
            if r.random() < 0.72:
                c.v_(x, max(y0, y - 3), y - 1, j)
            if r.random() < 0.07:
                c.rect(x + 1, max(y0, y - 3), min(x1, x + 9), y - 1, mix(b, s, 0.38))
        row += 1


def window(c, x, y, w=17, kind="glass", seed=0):
    """x, y: the frame's top left. A carved hood above, a stone sill below."""
    r = random.Random(seed)
    # hood
    c.rect(x - 2, y - 5, x + w + 1, y, BLACK)
    c.poly([(x - 3, y - 4), (x + 2, y - 7), (x + w // 2 - 3, y - 8), (x + w // 2, y - 9), (x + w // 2 + 3, y - 8),
            (x + w - 3, y - 7), (x + w + 2, y - 4), (x + w + 2, y), (x - 3, y)], STONE_D, BLACK)
    c.line([(x - 2, y - 5), (x + 2, y - 6), (x + w // 2 - 3, y - 7), (x + w // 2, y - 8), (x + w // 2 + 3, y - 7), (x + w - 3, y - 6), (x + w + 1, y - 5)], STONE_L)
    c.dots([(x + w // 2 - 2, y - 7), (x + w // 2 - 1, y - 8), (x + w // 2, y - 8), (x + w // 2 + 1, y - 8), (x + 3, y - 6)], CREAM)
    c.h_(x, x + w - 1, y - 3, STONE)
    c.h_(x - 1, x + w, y - 1, STONE_S)
    c.dots([(x - 2, y - 2), (x + w + 1, y - 2)], STONE)
    # frame and panes
    c.box(x, y, x + w - 1, y + 31, STEEL_S)
    c.v_(x + 1, y + 1, y + 30, ROOF)
    c.v_(x + w - 2, y + 1, y + 30, DARK)
    lower = y + 16
    c.rect(x + 3, y + 2, x + w - 4, y + 14, BLACK)
    c.rect(x + 3, lower + 1, x + w - 4, y + 30, BLACK)
    c.h_(x + 1, x + w - 2, lower - 1, STEEL_S)
    c.h_(x + 1, x + w - 2, lower, ROOF)

    def pane(y0, y1, whole=True):
        c.rect(x + 4, y0, x + w - 5, y1, STEEL if whole else STEEL_D)
        c.rect(x + 4, y0, x + w - 5, y0 + 2, STEEL_S)
        c.h_(x + 4, x + w - 5, y1, PALE)
        if r.random() < 0.5:
            c.line([(x + 6, y1 - 1), (x + w - 6, y0 + 4)], PALE)
    if kind in ("glass", "top", "unit_top"):
        pane(y + 3, y + 13)
    if kind in ("half", "unit_half"):
        pane(y + 3, y + 10)
    if kind in ("glass", "bottom"):
        pane(lower + 2, y + 29)
    if kind.startswith("unit"):                          # an old cooling box in the window
        c.box(x + 3, y + 21, x + w - 4, y + 30, STEEL_L)
        c.h_(x + 4, x + w - 5, y + 22, "a9b2ae")
        c.box(x + 5, y + 23, x + w - 6, y + 29, ROOF, STEEL_D)
        c.dots([(x + 7, y + 25), (x + 8, y + 26), (x + 9, y + 25)], STEEL_S)
    if kind == "boards":
        for k, yy in enumerate((y + 5, y + 14, y + 23)):
            plank(c, x - 1, yy + (k % 2), w + 2, 5, seed + k)
    if kind == "lit":
        c.rect(x + 4, y + 3, x + w - 5, y + 14, "d79a4a")
        c.rect(x + 4, lower + 2, x + w - 5, y + 29, "d79a4a")
        c.rect(x + 5, y + 5, x + w - 6, y + 14, GLOW)
        c.rect(x + 5, lower + 2, x + w - 6, y + 27, "f2c765")
    # sill
    c.box(x - 2, y + 31, x + w + 1, y + 36, STONE)
    c.h_(x - 1, x + w, y + 32, STONE_L)
    c.h_(x - 1, x + w, y + 35, STONE_D)
    c.h_(x - 1, x + w, y + 37, mix(RED[3], RED[0], 0.4))


def plank(c, x, y, w, h, seed=0, tilt=0):
    r = random.Random(seed)
    pts = [(x, y + tilt), (x + w - 1, y), (x + w - 1, y + h - 1), (x, y + h - 1 + tilt)]
    c.poly(pts, PLANK, BLACK)
    for k in range(max(1, h // 3)):
        yy = y + 2 + k * 2
        a = x + r.randint(1, 4)
        while a < x + w - 3:
            b = min(x + w - 3, a + r.randint(3, 8))
            t = tilt * (1 - (a - x) / max(1, w))
            c.h_(a, b, yy + t, PLANK_D if r.random() < 0.7 else "cb9d68")
            a = b + r.randint(2, 4)
    c.dots([(x + 2, y + h // 2 + tilt), (x + w - 3, y + h // 2)], RUST_D)


def patch(c, x, y, s, seed):
    """A scrap of paper or tin blown flat against the wall."""
    r = random.Random(seed)
    pts = []
    for k in range(7):
        a = k / 7 * math.tau + r.uniform(-0.2, 0.2)
        d = s * r.uniform(0.55, 1.0)
        pts.append((x + math.cos(a) * d, y + math.sin(a) * d * 1.1))
    c.poly(pts, PALE, BLACK)
    c.dots([(x - 1, y - 2), (x, y - 2), (x + 1, y - 1), (x - 2, y)], STEEL_L)


def escape(c, x, y, w=52, stairs=-1):
    """A fire escape: a landing with a railing at y, stairs down to the one below, and its shadow."""
    if stairs:
        x0, x1 = (x + w - 6, x + 16) if stairs < 0 else (x + 6, x + w - 16)
        c.shade([(x0 + 2, y + 18), (x0 + 14, y + 18), (x1 + 26, y + 54), (x1 + 6, y + 56)], RED[3], 0.55)
        for off, col in ((-5, None), (5, None)):
            c.line([(x0 + off - 1, y + 18), (x1 + off - 1, y + 56)], BLACK, 3)
        c.poly([(x0 - 5, y + 18), (x0 + 4, y + 18), (x1 + 4, y + 56), (x1 - 5, y + 56)], "241b22")
        for k in range(7):                               # treads
            t = (k + 0.5) / 7
            xx, yy = x0 + (x1 - x0) * t, y + 18 + 38 * t
            c.rect(xx - 3, yy, xx + 3, yy + 2, RUST_L if k % 3 else RUST)
            c.h_(xx - 3, xx + 3, yy + 3, BLACK)
        for off in (-5, 5):
            c.line([(x0 + off, y + 18), (x1 + off, y + 56)], RUST, 2)
            c.line([(x0 + off - 1, y + 18), (x1 + off - 1, y + 56)], RUST_L if off < 0 else RUST_D)
    c.shade([(x + 3, y + 18), (x + w + 5, y + 18), (x + w + 5, y + 24), (x + 7, y + 24)], RED[3], 0.7)
    # the floor of the landing seen through the bars
    c.box(x, y, x + w, y + 17, "69473f")
    c.rect(x + 1, y + 12, x + w - 1, y + 14, RUST)
    c.h_(x + 1, x + w - 1, y + 11, RUST_D)
    for k in range(x + 7, x + w - 5, 8):
        c.rect(k - 1, y + 3, k + 2, y + 13, BLACK)
        c.rect(k, y + 3, k + 1, y + 13, RUST)
        c.v_(k, y + 3, y + 13, RUST_L)
    c.box(x, y, x + w, y + 3, RUST)
    c.h_(x + 1, x + w - 1, y + 1, RUST_L)
    c.h_(x + 1, x + w - 1, y + 5, RUST)
    c.box(x, y + 14, x + w, y + 17, RUST)
    c.h_(x + 1, x + w - 1, y + 15, "69473f")
    for px in (x, x + w - 3):
        c.box(px, y - 7, px + 3, y + 3, RUST)
        c.v_(px + 1, y - 6, y + 2, RUST_L)
    c.box(x + 2, y + 17, x + 5, y + 20, RUST_D)
    c.box(x + w - 5, y + 17, x + w - 2, y + 20, RUST_D)


def chimney(c, x, y, pot):
    c.shade([(x + 15, y + 14), (x + 21, y + 17), (x + 22, y + 21), (x + 16, y + 25), (x + 15, y + 25)], NIGHT, 0.7)
    c.box(x, y + 9, x + 15, y + 26, RED[1])
    bricks(c, x + 1, y + 10, x + 14, y + 25, ("7a453b", "4e3436", "8b4e3f", "582f32"), x)
    c.box(x - 1, y + 5, x + 16, y + 10, STONE)
    c.h_(x, x + 15, y + 6, STONE_L)
    if pot == 1:
        c.box(x + 1, y - 3, x + 14, y + 6, STONE)
        c.rect(x + 4, y - 2, x + 11, y + 3, RED[3])
        c.rect(x + 5, y - 2, x + 10, y + 2, RED[1])
    elif pot == 2:
        c.box(x + 1, y + 1, x + 14, y + 8, STONE)
        c.box(x + 3, y + 2, x + 12, y + 6, DARK)
    else:
        c.box(x + 5, y - 7, x + 10, y + 4, DARK)
        c.v_(x + 6, y - 6, y + 3, STEEL_S)
        c.box(x + 1, y + 1, x + 14, y + 6, STONE)


def crown(c, x0, x1, y, seed):
    """The flat roof with its parapet, and the carved cornice below. y: the parapet's lower band."""
    r = random.Random(seed)
    c.rect(x0 + 2, y - 38, x1 - 2, y, BLACK)
    c.rect(x0 + 9, y - 37, x1 - 9, y - 1, ROOF)
    c.rect(x0 + 9, y - 34, x0 + 10, y - 1, DARK)
    c.h_(x0 + 9, x1 - 9, y - 33, DARK)
    c.rect(x0 + 9, y - 37, x1 - 9, y - 35, STONE_D)
    c.h_(x0 + 9, x1 - 9, y - 37, STONE)
    c.h_(x0 + 9, x1 - 9, y - 34, BLACK)
    c.mottle((x0 + 11, y - 32, x1 - 10, y - 1), {ROOF: "4b4a51"}, 12, 0.35, seed, 2)
    for px in (x0 + 2, x1 - 8):
        c.box(px, y - 40, px + 6, y, STONE_D)
        c.v_(px + 1, y - 39, y - 1, STONE)
        c.v_(px + 2, y - 39, y - 1, STONE)
        c.v_(px + 5, y - 39, y - 1, STONE_S)
    c.box(x0, y, x1, y + 8, STONE)
    c.h_(x0 + 1, x1 - 1, y + 1, STONE)
    c.h_(x0 + 1, x1 - 1, y + 5, STONE_L)
    c.h_(x0 + 1, x1 - 1, y + 6, STONE_D)
    c.h_(x0 + 1, x1 - 1, y + 7, STONE_D)
    for px in (x0, x1 - 10):
        c.box(px, y - 3, px + 10, y + 8, STONE_D)
        c.rect(px + 1, y - 2, px + 9, y - 1, STONE)
        c.rect(px + 1, y - 2, px + 2, y + 7, STONE)
    for k in range(2):
        a = r.randint(x0 + 16, x1 - 26)
        c.poly([(a, y + 8), (a + 4, y + 4), (a + 9, y + 5), (a + 12, y + 8)], STONE_S, BLACK)
    c.crack(r.randint(x0 + 20, x1 - 20), y + 1, 6, BLACK, 0.3, 1, seed)
    # cornice
    t = y + 9
    c.rect(x0 + 1, t, x1 - 1, t + 13, DARK)
    c.h_(x0 + 1, x1 - 1, t, STEEL_S)
    c.h_(x0 + 1, x1 - 1, t + 1, INKY)
    n = max(3, round((x1 - x0) / 27))
    step = (x1 - x0 - 6) / n
    for k in range(n):
        a = int(x0 + 6 + k * step)
        b = int(x0 + 6 + (k + 1) * step) - 6
        c.box(a, t + 3, b, t + 10, STEEL_S)
        c.rect(a + 2, t + 5, b - 2, t + 8, ROOF_D)
        c.h_(a + 1, b - 1, t + 9, ROOF)
    c.h_(x0 + 1, x1 - 1, t + 12, ROOF)
    c.h_(x0 + 1, x1 - 1, t + 13, BLACK)
    for k in range(n + 1):
        a = int(x0 + 1 + k * step)
        c.box(a, t + 1, a + 6, t + 15, ROOF)
        c.rect(a + 1, t + 2, a + 2, t + 14, STEEL_S)
        c.rect(a + 2, t + 5, a + 4, t + 8, INKY)
        c.dot(a + 3, t + 6, STEEL_S)


def awning(c, x0, x1, y, h=21, torn=None):
    c.shade([(x0 + 2, y + h), (x1 - 2, y + h), (x1 - 2, y + h + 7), (x0 + 2, y + h + 7)], BLACK, 0.45)
    n = round((x1 - x0) / 9)
    step = (x1 - x0) / n
    c.rect(x0, y, x1, y + h - 3, BLACK)
    for k in range(n):
        a, b = int(x0 + k * step), int(x0 + (k + 1) * step) - 1
        hot = k % 2 == 0
        top, low = ("904136", "582f32") if hot else (CREAM, RUST_L)
        c.rect(a + (1 if k == 0 else 0), y + 1, b, y + h - 6, top)
        c.rect(a + (1 if k == 0 else 0), y + h - 6, b, y + h - 3, low)
        c.rect(a + 1, y + h - 3, b - 1, y + h - 2, low)
        c.h_(a, b, y + h - 1, BLACK)
        c.h_(a + 1, b - 1, y + h - 1, low)
        c.h_(a + 1, b - 1, y + h, BLACK)
        c.dots([(a, y + h - 2), (b, y + h - 2)], BLACK)
        if hot:
            c.v_(a, y + 1, y + h - 7, "a14b3d")
    c.h_(x0, x1, y, BLACK)
    c.v_(x0, y, y + h - 3, BLACK)
    c.v_(x1, y, y + h - 3, BLACK)
    c.rect(x0 + 1, y + 1, x1 - 1, y + 2, mix(CREAM, "904136", 0.55))
    for k in range(n):
        a, b = int(x0 + k * step), int(x0 + (k + 1) * step) - 1
        c.rect(max(a, x0 + 1), y + 1, min(b, x1 - 1), y + 2, "7a3530" if k % 2 == 0 else "a89878")
    for px, s in (torn or []):
        patch(c, px, y + 13, s, px)


def shutter(c, x0, x1, y0, y1, seed=0, box=True):
    r = random.Random(seed + x0)
    if box:
        c.box(x0 - 5, y0 - 11, x1 + 5, y0, STEEL_S)
        c.h_(x0 - 4, x1 + 4, y0 - 7, STEEL_D)
        c.h_(x0 - 4, x1 + 4, y0 - 2, ROOF)
    c.box(x0 - 3, y0, x1 + 3, y1, DARK)
    c.rect(x0, y0, x1, y1 - 1, ROOF)
    for k, y in enumerate(range(y0 + 1, y1 - 1, 4)):
        t = (y - y0) / (y1 - y0)
        c.rect(x0, y, x1, y + 2, ROOF if t < 0.25 else (STEEL_S if t < 0.55 else STEEL_D))
        c.h_(x0, x1, y + 3, NIGHT if t < 0.5 else ROOF_D)
        if t > 0.4:
            a = r.randint(x0, x1 - 20)
            c.h_(a, a + r.randint(8, 30) if a + 30 < x1 else x1, y, STEEL)
    c.v_(x0 - 1, y0, y1, BLACK)
    c.v_(x1 + 1, y0, y1, BLACK)


def door(c, x, y1, tone, glass=False, w=20, h=38):
    """A panelled door, its foot at y1."""
    a, l, d = tone
    y = y1 - h
    c.box(x, y, x + w, y1, a)
    c.v_(x + 1, y + 1, y1 - 1, l)
    c.h_(x + 1, x + w - 1, y + 1, l)
    if glass:
        c.box(x + 3, y + 3, x + w - 3, y + 20, NIGHT, d)
    else:
        for px in (x + 3, x + w // 2 + 1):
            c.box(px, y + 4, px + w // 2 - 4, y + 19, a, d)
            c.v_(px + 1, y + 5, y + 18, l)
    for px in (x + 3, x + w // 2 + 1):
        c.box(px, y + 23, px + w // 2 - 4, y1 - 3, a, d)
        c.v_(px + 1, y + 24, y1 - 4, l)
    c.dots([(x + w - 2, y + 21), (x + w - 3, y + 21), (x + w - 2, y + 22)], STEEL_L)


def pillar(c, x, y0, y1, tone, w=8):
    a, l, d = tone
    c.box(x, y0, x + w, y1, a)
    c.v_(x + 1, y0 + 1, y1 - 1, l)
    c.box(x + 2, y0 + 3, x + w - 2, y1 - 11, a, d)
    c.rect(x + 1, y1 - 7, x + w - 1, y1 - 1, mix(a, STONE, 0.25))
    c.h_(x + 1, x + w - 1, y1 - 7, l)


def display(c, x0, x1, y0, y1, tone, seed, boards=()):
    """A broken shop window: dark inside, heaps of old goods, jagged glass, boards."""
    r = random.Random(seed)
    a, l, d = tone
    c.box(x0, y0, x1, y1, a)
    c.rect(x0 + 1, y0 + 1, x1 - 1, y0 + 8, NIGHT)
    c.h_(x0 + 1, x1 - 1, y0 + 8, l)
    m = (x0 + x1) // 2 + 4
    c.v_(m, y0 + 1, y0 + 8, a)
    c.rect(x0 + 1, y0 + 10, x1 - 1, y1 - 12, BLACK)
    top = y1 - 27
    pts = [(x0 + 1, y1 - 12)]
    x = x0 + 1
    while x < x1:
        pts.append((x, top + r.randint(-3, 4)))
        x += r.randint(4, 10)
    pts += [(x1 - 1, top), (x1 - 1, y1 - 12)]
    c.poly(pts, NIGHT)
    for k in range(5):                                   # heaps
        hx = r.randint(x0 + 3, x1 - 12)
        col = r.choice((PLANK_D, "8f7962", STEEL_S, ROOF, RED[0], STONE_D))
        for j in range(5):
            bx = hx + r.randint(0, 9)
            by = y1 - 13 - r.randint(0, 5)
            c.rect(bx, by, bx + 3, y1 - 13, col)
            c.h_(bx, bx + 2, by, mix(col, CREAM, 0.25))
    c.h_(x0 + 1, x1 - 1, y1 - 12, BLACK)
    c.rect(x0 + 1, y1 - 11, x1 - 1, y1 - 9, l)
    n = 2
    for k in range(n):
        w = (x1 - x0 - 4) // n
        c.box(x0 + 2 + k * w, y1 - 7, x0 + w + k * w, y1 - 2, a, d)
    for (bx, by, bw, bh, t) in boards:
        plank(c, bx, by, bw, bh, bx, t)


WOODS = {"red": ("69473f", "7f624f", "4e3436"), "tan": ("7f624f", "8f7962", "5a4238"), "grey": (ROOF, STEEL_S, INKY),
         "brown": ("7f624f", "a07a55", "69473f"), "wine": ("7a453b", "8b4e3f", "4e3436")}


def building(c, x0, x1, top, tone, cols, kinds, escape_at=None, seed=1, stacks=(), papers=(), lintel=None):
    """The storeys above the shop. top: the parapet band's y."""
    brick_y = top + 24
    bricks(c, x0 + 1, brick_y - 2, x1 - 1, 184, tone, seed)
    c.rect(x0 + 1, brick_y - 2, x1 - 1, brick_y - 1, mix(tone[3], BLACK, 0.2))
    c.mottle((x0 + 1, brick_y, x1 - 1, brick_y + 7), {tone[0]: tone[1], tone[2]: tone[0]}, 5, 0.5, seed + 3, 2)
    c.v_(x0, top, 244, BLACK)
    c.v_(x1, top, 244, BLACK)
    first = brick_y + 12
    second = first + 52
    for row, y in enumerate((first, second)):
        for k, cx in enumerate(cols):
            wd = 17 if k < 2 or x1 - x0 > 104 else 15
            window(c, cx - wd // 2, y, wd, kinds[row][k], seed * 10 + row * 3 + k)
    for (px, py, s) in papers:
        patch(c, px, py, s, px + py)
    crown(c, x0, x1, top, seed)
    for (sx, sy, pot) in stacks:
        chimney(c, sx, sy, pot)
    # belt course and the band for a sign
    b = 181
    c.rect(x0 + 1, b - 1, x1 - 1, b - 1, BLACK)
    c.rect(x0 + 1, b, x1 - 1, b + 5, STONE_D)
    c.rect(x0 + 1, b, x1 - 1, b + 2, STONE)
    c.h_(x0 + 1, x1 - 1, b, STONE_L)
    band = lintel or STEEL_S
    c.rect(x0 + 1, b + 6, x1 - 1, b + 12, band)
    c.h_(x0 + 1, x1 - 1, b + 6, mix(band, BLACK, 0.45))
    c.h_(x0 + 1, x1 - 1, b + 12, mix(band, BLACK, 0.3))
    c.crack(x0 + 24, b + 7, 6, mix(band, BLACK, 0.5), 0.4, 1, seed)
    c.crack(x1 - 30, b + 7, 6, mix(band, BLACK, 0.5), -0.4, 1, seed + 2)
    if escape_at is not None:
        escape(c, escape_at, second - 24, 52, -1)
        escape(c, escape_at, second + 32, 52, 0)


def ground(c):
    r = random.Random(5)
    # pavement
    c.rect(0, 245, W, 276, STONE)
    c.mottle((0, 245, W, 276), {STONE: "817c73"}, 7, 0.32, 3, 2.5)
    x = 32
    while x < W:
        c.v_(x, 245, 275, STONE_D if r.random() < 0.3 else STONE_S)
        x += r.choice((36, 38, 39, 41))
    for k in range(W // 36):
        cx, cy = r.randint(4, W), r.randint(247, 268)
        c.crack(cx, cy, r.randint(12, 26), ROOF_D if r.random() < 0.5 else STONE_S, r.choice((-1, 1)), r.uniform(0.15, 0.7), k, 1)
    c.rect(0, 245, W, 245, STONE_S)
    # kerb
    c.h_(0, W, 276, STONE_S)
    c.rect(0, 277, W, 279, STONE)
    c.h_(0, W, 280, STONE_L)
    c.rect(0, 281, W, 283, STONE_S)
    c.h_(0, W, 284, ROOF_D)
    for x in range(8, W, 39):
        c.v_(x, 276, 283, ROOF)
    # setts
    setts(c, 0, 285, W, 443, 11)
    for y in (320, 349):
        c.h_(0, W, y - 1, INKY)
        c.rect(0, y, W, y + 1, STEEL_L)
        c.h_(0, W, y + 1, PALE)
        c.h_(0, W, y + 2, ROOF)
        for k in range(26):
            a = r.randint(0, W - 12)
            c.h_(a, a + r.randint(2, 7), y, "a76b4f" if k % 4 == 0 else STEEL)
    # the south kerb and the empty lot behind it
    c.h_(0, W, 443, INKY)
    c.rect(0, 444, W, 446, STONE_S)
    c.h_(0, W, 444, STONE_D)
    c.rect(0, 447, W, 457, STONE)
    c.h_(0, W, 447, STONE_L)
    c.h_(0, W, 457, STONE_S)
    for x in range(20, W, 39):
        c.v_(x, 444, 457, STONE_S)
    for k in range(30):
        c.crack(r.randint(0, W), 448, 9, STONE_S, r.choice((-1, 1)), 0.9, k, 1)
    lot(c, 0, 458, W, H - 1)


def setts(c, x0, y0, x1, y1, seed):
    r = random.Random(seed)
    base, joint, deep = "79756e", DARK, NIGHT
    c.rect(x0, y0, x1, y1, base)
    row = 0
    for y in range(y0, y1 + 1, 5):
        c.h_(x0, x1, y, joint)
        x = x0 - r.randint(0, 6) + (row % 2) * 6
        while x <= x1:
            w = r.randint(12, 18)
            if y + 4 <= y1:
                tone = r.random()
                if tone < 0.16:
                    c.rect(x + 1, y + 1, x + w - 1, y + 4, "716d68")
                elif tone < 0.24:
                    c.rect(x + 1, y + 1, x + w - 1, y + 4, "827d74")
                c.v_(x, y + 1, y + 4, joint)
                c.dots([(x - 1, y + 1), (x + 1, y + 1), (x - 1, y + 4), (x + 1, y + 4)], joint)
                if r.random() < 0.35:
                    c.h_(x + 3, x + w - 4, y + 4, STONE_D)
                if r.random() < 0.012:
                    c.dots([(x + 1, y + 2), (x + 2, y + 2), (x + 1, y + 3), (x + 2, y + 3), (x + 3, y + 3)], deep)
                if r.random() < 0.10:
                    c.h_(x + 2, x + 5, y + 1, "8a857b")
            x += w
        row += 1


def lot(c, x0, y0, x1, y1):
    """Bare earth where a house stood: soft bands, old bricks, dry grass."""
    r = random.Random(9)
    e, l, d = "5f4c40", "6d584a", "4e3f38"
    c.rect(x0, y0, x1, y1, e)
    c.mottle((x0, y0, x1, y1), {e: l}, 11, 0.40, 21, 2.2)
    c.mottle((x0, y0, x1, y1), {e: d}, 8, 0.36, 22, 2.0)
    c.h_(x0, x1, y0, "3f3430")
    c.h_(x0, x1, y0 + 1, d)
    for k in range(520):
        x, y = r.randint(x0, x1), r.randint(y0 + 3, y1)
        q = r.random()
        if q < 0.25:
            c.rect(x, y, x + 2, y + 1, r.choice(("8b4e3f", "7a453b", STONE_D)))
            c.h_(x, x + 2, y + 2, "3f3430")
        elif q < 0.55:
            c.h_(x, x + r.randint(1, 3), y, d)
        elif q < 0.85:
            c.dots([(x, y), (x + 1, y - 1), (x + 2, y), (x + 1, y)], l)
        else:
            tuft(c, x, y, r)


def tuft(c, x, y, r, cols=("8a7f55", "6f6a48")):
    for k in range(5):
        a = r.randint(-3, 3)
        c.line([(x + a // 2, y), (x + a, y - r.randint(2, 5))], cols[k % 2])


def round_door(c, cx, cy, R):
    """The bunker's door in a broken house front: a round steel door with two amber eyes."""
    c.ell(cx - R - 3, cy - R - 3, cx + R + 3, cy + R + 3, NIGHT, BLACK)
    c.ell(cx - R, cy - R, cx + R, cy + R, "5a6f61", BLACK)
    c.ell(cx - R + 1, cy - R + 1, cx + R - 2, cy + R - 2, None, "7d9180")
    c.ell(cx - R + 4, cy - R + 4, cx + R - 4, cy + R - 4, "42604d", BLACK)
    c.ell(cx - R + 5, cy - R + 5, cx + R - 6, cy + R - 6, None, "5a6f61")
    for k in range(12):
        a = k / 12 * math.tau + 0.26
        c.dot(cx + math.cos(a) * (R - 2), cy + math.sin(a) * (R - 2), NIGHT)


def paint():
    c = Cv(W, H, BLACK)
    ground(c)
    o = OX
    # ---- the picture's six houses, left to right
    building(c, o - 36, o + 72, 54, WINE, (o - 14, o + 19, o + 53), (("top", "half", "glass"), ("glass", "top", "unit_top")), o - 14, 2,
             papers=())
    shutter(c, o + 8, o + 61, 206, 244, 1)
    for px in (o + 1, o + 63):
        pillar(c, px, 194, 244, WOODS["grey"], 8)
    plank(c, o + 27, 216, 20, 10, 4)
    c.rect(o - 35, 194, o, 244, INKY)
    door(c, o - 27, 243, WOODS["grey"])
    building(c, o + 74, o + 183, 53, RED, (o + 92, o + 138, o + 172), (("half", "glass", "glass"), ("glass", "top", "unit_top")), o + 112, 3,
             stacks=((o + 154, 12, 1),), papers=((o + 114, 98, 6), (o + 116, 154, 7)), lintel="69473f")
    pillar(c, o + 74, 194, 244, WOODS["red"])
    display(c, o + 83, o + 141, 194, 243, WOODS["red"], 12, ((o + 107, 214, 15, 9, 2),))
    pillar(c, o + 141, 194, 244, WOODS["red"])
    c.rect(o + 150, 194, o + 175, 244, INKY)
    door(c, o + 152, 242, WOODS["grey"], w=19)
    bricks(c, o + 176, 194, o + 182, 244, RED, 31)
    building(c, o + 184, o + 286, 53, CLAY, (o + 198, o + 232, o + 267), (("unit_half", "dark", "glass"), ("unit_half", "top", "dark")), None, 4,
             stacks=((o + 252, 16, 2),), papers=((o + 215, 88, 6), (o + 256, 95, 8), (o + 254, 127, 5), (o + 255, 162, 7), (o + 249, 188, 8)), lintel="7f624f")
    pillar(c, o + 184, 194, 244, WOODS["tan"])
    c.rect(o + 193, 194, o + 213, 244, NIGHT)
    c.h_(o + 193, o + 213, 200, "7f624f")
    door(c, o + 193, 242, WOODS["brown"], True, 20, 40)
    pillar(c, o + 214, 194, 244, WOODS["tan"])
    display(c, o + 223, o + 278, 194, 243, WOODS["tan"], 14, ((o + 257, 198, 19, 9, 3), (o + 266, 211, 16, 9, 0), (o + 225, 224, 14, 8, 0)))
    pillar(c, o + 278, 194, 244, WOODS["tan"])
    building(c, o + 287, o + 404, 45, RED, (o + 304, o + 339, o + 386), (("unit", "dark", "dark"), ("unit", "dark", "dark")), o + 321, 5,
             stacks=((o + 367, 7, 3),), papers=((o + 363, 92, 6),))
    pillar(c, o + 287, 194, 244, WOODS["grey"], 7)
    display(c, o + 294, o + 330, 194, 243, WOODS["grey"], 15, ((o + 314, 218, 14, 8, 1),))
    awning(c, o + 294, o + 329, 194, 13)
    door(c, o + 338, 242, WOODS["grey"], w=20)
    c.rect(o + 331, 194, o + 336, 244, STEEL_S)
    pillar(c, o + 360, 194, 244, WOODS["grey"], 7)
    display(c, o + 368, o + 397, 194, 243, WOODS["grey"], 16)
    c.rect(o + 398, 194, o + 403, 244, ROOF)
    building(c, o + 411, o + 519, 53, RED, (o + 429, o + 466, o + 502), (("half", "dark", "dark"), ("unit", "dark", "dark")), o + 442, 6,
             stacks=((o + 428, 9, 3),), papers=((o + 484, 98, 6),), lintel="8b4e3f")
    pillar(c, o + 411, 194, 244, WOODS["wine"], 7)
    c.rect(o + 418, 194, o + 440, 243, INKY)
    door(c, o + 419, 241, WOODS["grey"], True, 19, 34)
    pillar(c, o + 440, 194, 244, WOODS["wine"], 8)
    shutter(c, o + 450, o + 510, 206, 243, 3, False)
    pillar(c, o + 512, 194, 244, WOODS["wine"], 7)
    awning(c, o + 412, o + 517, 191, 23, ((o + 428, 5), (o + 508, 5)))
    plank(c, o + 449, 235, 22, 8, 8)
    building(c, o + 530, o + 640, 53, RED, (o + 548, o + 586, o + 622), (("unit", "half", "dark"), ("unit", "dark", "dark")), o + 564, 7,
             stacks=((o + 612, 8, 3),), papers=((o + 545, 98, 5),))
    bricks(c, o + 531, 194, o + 562, 244, RED, 33)
    c.rect(o + 536, 194, o + 560, 243, NIGHT)
    door(c, o + 538, 241, WOODS["brown"], False, 21, 37)
    c.rect(o + 538, 196, o + 559, 202, NIGHT)
    shutter(c, o + 569, o + 634, 206, 243, 5, False)
    pillar(c, o + 562, 194, 244, WOODS["tan"], 6)
    awning(c, o + 565, o + 638, 191, 23, ((o + 626, 7),))
    west(c)
    east(c)
    return c


def west(c):
    """Left of the picture: the house whose ground floor broke open on the bunker's round door."""
    building(c, 10, 118, 50, RED, (30, 66, 100), (("dark", "unit", "half"), ("glass", "boards", "dark")), 40, 21, stacks=((84, 10, 1),), papers=((48, 95, 6),))
    pillar(c, 10, 194, 244, WOODS["red"])
    display(c, 19, 84, 194, 243, WOODS["red"], 41, ((26, 200, 17, 9, 2), (52, 214, 18, 9, -2)))
    pillar(c, 84, 194, 244, WOODS["red"])
    door(c, 94, 242, WOODS["grey"])
    building(c, 119, 226, 46, CLAY, (138, 172, 206), (("top", "glass", "unit_half"), ("half", "dark", "top")), None, 22, stacks=((190, 6, 2),), papers=((155, 100, 7), (190, 130, 5)), lintel="7f624f")
    pillar(c, 119, 194, 244, WOODS["tan"])
    shutter(c, 134, 184, 206, 244, 7)
    pillar(c, 192, 194, 244, WOODS["tan"], 7)
    door(c, 203, 242, WOODS["brown"])
    plank(c, 150, 220, 20, 9, 3)
    # the bunker's house
    building(c, 236, 372, 42, WINE, (256, 304, 352), (("boards", "dark", "boards"), ("dark", "lit", "dark")), None, 23, stacks=((262, 4, 1), (338, 6, 3)), papers=((280, 92, 6), (330, 120, 7)))
    bricks(c, 237, 187, 371, 244, WINE, 51)
    cx, cy = 304, 219
    pts = [(cx - 44, 244), (cx - 46, 226), (cx - 40, 214), (cx - 42, 203), (cx - 32, 192), (cx - 20, 189), (cx - 8, 184), (cx + 10, 186), (cx + 22, 184),
           (cx + 34, 192), (cx + 40, 205), (cx + 45, 214), (cx + 41, 228), (cx + 46, 244)]
    c.poly(pts, "1b1c22", BLACK)
    for (x, y) in pts:
        c.box(x - 3, y - 2, x + 3, y + 1, WINE[2])
    for k in range(6):
        c.v_(cx - 36 + k * 14, 192, 243, "24262c")
    round_door(c, cx, cy, 25)
    c.rect(cx - 45, 245, cx + 45, 246, STONE_D)
    building(c, 382, 492, 53, RED, (400, 438, 474), (("dark", "half", "glass"), ("unit", "top", "dark")), 410, 24, stacks=((456, 12, 1),), papers=((420, 100, 6),), lintel="69473f")
    pillar(c, 382, 194, 244, WOODS["wine"])
    door(c, 393, 242, WOODS["grey"], True)
    pillar(c, 416, 194, 244, WOODS["wine"])
    display(c, 425, 484, 194, 243, WOODS["wine"], 44, ((430, 212, 18, 9, 0), (462, 201, 17, 9, 2)))
    awning(c, 418, 490, 191, 21)
    building(c, 493, 603, 47, CLAY, (512, 548, 584), (("unit", "top", "dark"), ("glass", "dark", "unit_half")), None, 25, stacks=((566, 8, 2),), papers=((530, 120, 7), (566, 150, 6)), lintel="7f624f")
    pillar(c, 493, 194, 244, WOODS["tan"])
    display(c, 502, 560, 194, 243, WOODS["tan"], 46, ((508, 200, 18, 9, 0),))
    pillar(c, 560, 194, 244, WOODS["tan"])
    door(c, 573, 242, WOODS["brown"], True)


def east(c):
    """Right of the picture: the trader's open shop, two more houses, and the fallen one."""
    o = 1290
    building(c, o, o + 124, 50, CLAY, (o + 20, o + 62, o + 104), (("glass", "lit", "half"), ("lit", "glass", "unit_top")), None, 61, stacks=((o + 90, 10, 1),), papers=((o + 40, 100, 6),), lintel="7f624f")
    pillar(c, o, 194, 244, WOODS["tan"])
    # the open counter, lit from inside
    c.box(o + 9, 194, o + 84, 243, "3a2a26")
    c.rect(o + 10, 214, o + 83, 226, "8d6238")
    c.rect(o + 18, 214, o + 74, 226, "b78c5e")
    for sx, col in ((14, "8b4e3f"), (22, STEEL), (31, "7e8b8e"), (40, "904136"), (49, "a39a87"), (58, "69473f"), (67, "6c787a"), (75, "8b4e3f")):
        c.box(o + sx, 215, o + sx + 6, 223, col)
        c.v_(o + sx + 1, 216, 222, mix(col, CREAM, 0.35))
    c.box(o + 10, 223, o + 83, 226, "69473f")
    c.box(o + 7, 229, o + 86, 243, "7f624f")
    c.h_(o + 8, o + 85, 230, "b78c5e")
    c.rect(o + 8, 231, o + 85, 232, "8f7962")
    for k in range(5):
        c.box(o + 10 + k * 15, 234, o + 22 + k * 15, 241, "69473f", "4e3436")
    pillar(c, o + 88, 194, 244, WOODS["tan"])
    door(c, o + 100, 242, WOODS["brown"])
    awning(c, o + 4, o + 91, 191, 23)
    building(c, o + 125, o + 232, 54, RED, (o + 145, o + 180, o + 214), (("dark", "dark", "unit"), ("half", "dark", "boards")), o + 152, 62, stacks=((o + 198, 12, 3),), papers=((o + 162, 90, 7),))
    pillar(c, o + 125, 194, 244, WOODS["grey"])
    shutter(c, o + 141, o + 194, 206, 244, 9)
    door(c, o + 206, 242, WOODS["grey"])
    plank(c, o + 160, 222, 22, 9, 9)
    fallen(c, o + 240, W - 118)
    building(c, W - 112, W - 4, 48, WINE, (W - 92, W - 58, W - 24), (("boards", "half", "dark"), ("dark", "unit", "boards")), W - 82, 63, stacks=((W - 40, 10, 1),), papers=())
    pillar(c, W - 112, 194, 244, WOODS["red"])
    display(c, W - 103, W - 44, 194, 243, WOODS["red"], 49, ((W - 98, 202, 20, 9, 3), (W - 70, 214, 20, 9, 0)))
    pillar(c, W - 44, 194, 244, WOODS["red"])
    door(c, W - 31, 242, WOODS["grey"])


def fallen(c, x0, x1):
    """What is left of a house: its back wall, broken down in steps, over a slope of rubble."""
    r = random.Random(77)
    top = [(x0, 96), (x0 + 12, 92), (x0 + 20, 118), (x0 + 38, 112), (x0 + 52, 140), (x0 + 80, 134), (x0 + 96, 166), (x0 + 130, 158), (x0 + 150, 136), (x0 + 170, 142), (x1 - 16, 104), (x1, 100)]
    m = Cv(W, 250)
    bricks(m, x0, 80, x1, 249, ("582f32", "4e3436", "653b35", "3a2429"), 78)
    for wx in (x0 + 24, x0 + 74, x0 + 120, x1 - 44):
        window(m, wx, 176, 17, "dark", wx)
    mask = Image.new("L", (W, 250), 0)
    ImageDraw.Draw(mask).polygon(top + [(x1, 249), (x0, 249)], fill=255)
    c.im.paste(m.im, (0, 0), mask)
    c.p = c.im.load()
    c.d = ImageDraw.Draw(c.im)
    for a, b in zip(top, top[1:]):
        c.line([a, b], BLACK, 2)
        n = max(1, int(abs(b[0] - a[0]) // 7))
        for k in range(n):
            t = k / n
            x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
            c.box(x, y, x + 7, y + 4, r.choice(("8b4e3f", "7a453b", "904136")))
    # the slope of rubble
    pts = [(x0, 246)]
    x = x0
    while x < x1:
        t = (x - x0) / (x1 - x0)
        pts.append((x, 246 - 34 * math.sin(t * math.pi) - r.randint(0, 8)))
        x += r.randint(8, 16)
    pts.append((x1, 246))
    c.poly(pts, "4b3b3a", BLACK)
    for k in range(430):
        x = r.randint(x0 + 3, x1 - 9)
        t = (x - x0) / (x1 - x0)
        y = 243 - r.random() * (34 * math.sin(t * math.pi) + 2)
        col = r.choice(("8b4e3f", "7a453b", "582f32", "904136", STONE_D, STONE, "a76b4f"))
        w = r.randint(4, 8)
        c.box(x, y, x + w, y + 4, col)
        c.h_(x + 1, x + w - 1, y + 1, mix(col, CREAM, 0.25))
    for k in range(5):
        plank(c, x0 + 14 + k * 46, 222 + r.randint(-6, 8), 26, 5, 90 + k, r.randint(-6, 6))


# ------------------------------------------------------------ the late days on the old street

SIGNS = ((24, 177, 56, "NAPS", "9d6bf0", 0.2, 11), (267, 167, 74, "TABBYHOLLOW", "f0b84a", 0.0, 4), (424, 177, 60, "YARN", "f05a9a", 0.3, 9), (504, 177, 54, "TUNA", "3fd8e0", 0.25, 14),
         (725, 177, 56, "CREAM", "f0a03a", 0.2, 15), (864, 177, 54, "REPAIRS", "6fe08a", 0.3, 3), (1300, 182, 74, "MILK BAR", "3fd8e0", 0.12, 5), (1432, 178, 60, "FISH", "f0a03a", 0.3, 8), (1816, 177, 60, "HATS", "9d6bf0", 0.4, 6))
TAGS = ((120, 84, 58, "f05a9a", 1), (822, 82, 58, "3fd8e0", 3), (1160, 80, 58, "9d6bf0", 2), (1407, 78, 58, "f05a9a", 2))
SCARS = ((742, 398, 46, 14, 3), (212, 388, 40, 13, 5), (1290, 410, 52, 15, 7), (1690, 330, 44, 13, 9))
LIT = ((1310, 138), (1352, 86), (304, 128))                # the windows with somebody behind them


def shining(c, only=False):
    """All that gives light of its own. only: with nothing round it, to lie over the street by night."""
    import ruins
    for x, y, w, words, col, broken, seed in SIGNS:
        ruins.holo(c, x, y, w, words, col, broken, not only, seed)
    for x, y, h, col, seed in TAGS:
        ruins.tag_v(c, x, y, h, col, seed)
    for x, y, rx, ry, seed in SCARS:
        ruins.scar(c, x, y, rx, ry, seed, only)
    if only:
        for x, y in LIT:
            c.rect(x - 4, y + 3, x + 4, y + 14, "f8cf68")
            c.rect(x - 4, y + 18, x + 4, y + 28, "f8cf68")
    return c


if __name__ == "__main__":
    import ruins
    c = ruins.open_air(paint())
    shining(c).save("street")
    shining(Cv(W, 430), True).save("street_glow")
    ruins.horizon().save("sky")
    ruins.horizon(True).save("sky_night")
