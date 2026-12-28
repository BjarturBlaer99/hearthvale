"""The bunker, the cat's home: a workshop with a kitchen, the bunk room and the room with the round
door. The two right-hand rooms are the user's second picture."""
import random
from px import *

W, H = 960, 360
O = 320                                       # where the picture lies
WALL, WALL_D, WALL_DD, TOP, TOP_D = "3d5740", "2f4839", "253a33", "273035", "1f2830"
FLOOR, FLOOR_L, FLOOR_D = "5a6f61", "6f8a76", "2a3439"
SEAM, SEAM_L = "1f2b31", "5d7162"
STEEL, STEEL_L, STEEL_LL, STEEL_D, STEEL_DD = "42604d", "5d7f69", "7f9f85", "34503f", "273a35"
AMBER, FIRE, HOT = "c48a32", "f79a1c", "fbf08f"
RUST, RUST_L, RUST_D = "76462d", "c97f36", "573129"
WOOD, WOOD_L, WOOD_D, WOOD_DD = "604a33", "ad975b", "453430", "2d2225"
MOSS, MOSS_L, MOSS_D, MOSS_DD = "7a9a20", "a5c03a", "4c7a24", "27502b"
TILE, TILE_L, TILE_D, TILE_S = "a89a72", "c2b58a", "7d8b67", "8fa983"
K = "040303"
PIPE = [K, STEEL_DD, STEEL, STEEL_L, STEEL_LL, STEEL_L, STEEL, STEEL, STEEL_D, STEEL_DD, "94743a", "b98a42", K]
PIPE_S = [K, STEEL_DD, STEEL, STEEL_LL, STEEL_L, STEEL, STEEL_D, "94743a", "b98a42", K]


def rivet(c, x, y, warm=False):
    c.dots([(x - 1, y - 2), (x, y - 2), (x + 1, y - 2), (x - 2, y - 1), (x + 2, y - 1), (x - 2, y), (x + 2, y), (x - 2, y + 1), (x + 2, y + 1), (x - 1, y + 2), (x, y + 2), (x + 1, y + 2)], SEAM)
    a, b = ("b08a45", "e0b45c") if warm else (STEEL_L, STEEL_LL)
    c.rect(x - 1, y - 1, x + 1, y + 1, a)
    c.dots([(x - 1, y - 1), (x, y - 1), (x - 1, y)], b)


def flange(c, x0, y0, x1, y1, upright):
    c.box(x0, y0, x1, y1, STEEL, K)
    if upright:                                          # a ring round a pipe that stands
        c.h_(x0 + 1, x1 - 1, y0 + 1, STEEL_LL)
        c.rect(x0 + 2, y0 + 1, x0 + 4, y1 - 1, STEEL_L)
        c.h_(x0 + 1, x1 - 1, y1 - 1, STEEL_DD)
        c.v_(x1 - 1, y0 + 1, y1 - 1, "b98a42")
    else:
        c.v_(x0 + 1, y0 + 1, y1 - 1, STEEL_LL)
        c.rect(x0 + 1, y0 + 3, x1 - 1, y0 + 5, STEEL_L)
        c.v_(x1 - 1, y0 + 1, y1 - 1, STEEL_DD)
        c.h_(x0 + 1, x1 - 1, y1 - 1, "b98a42")


def lantern(c, x, y):
    """A jar lamp on the wall, its middle at x, its top at y; 17 by 27."""
    c.poly([(x - 8, y + 3), (x - 4, y), (x + 4, y), (x + 8, y + 3), (x + 8, y + 23), (x + 5, y + 26), (x - 5, y + 26), (x - 8, y + 23)], "4c5b5a", K)
    c.ell(x - 7, y + 1, x + 7, y + 8, "4a5a5b", K)
    c.ell(x - 3, y + 2, x + 3, y + 6, None, "26313a")
    c.h_(x - 5, x + 5, y + 9, "6b7c78")
    c.rect(x - 7, y + 10, x + 7, y + 20, FIRE)
    c.v_(x - 7, y + 10, y + 20, "d9771a")
    c.v_(x + 7, y + 10, y + 20, "d9771a")
    c.dots([(x - 6, y + 9), (x - 3, y + 9), (x + 3, y + 9), (x + 6, y + 9)], K)
    c.poly([(x, y + 12), (x + 2, y + 14), (x + 4, y + 17), (x + 3, y + 20), (x - 3, y + 20), (x - 4, y + 17), (x - 2, y + 14)], HOT)
    c.poly([(x, y + 14), (x + 1, y + 18), (x - 1, y + 18)], "ffffdc")
    c.h_(x - 7, x + 7, y + 21, K)
    c.rect(x - 6, y + 22, x + 6, y + 24, "6b7c78")
    c.h_(x - 5, x + 5, y + 24, "3a4a49")


def pools(c, x, y, floor=True):
    """The flat rings of light round a lamp on the wall, and its pool on the floor."""
    c.pool(x, y, 39, 36, AMBER, 0.135)
    c.pool(x, y, 23.5, 23.5, AMBER, 0.54)
    if floor:
        c.pool(x + 3, 246, 27, 18, AMBER, 0.27)


def moss(c, x0, y0, x1, y1, seed, spikes=True):
    """A clump of moss: a ragged blob with leaf tips."""
    r = random.Random(seed)
    cx, cy, rx, ry = (x0 + x1) / 2, (y0 + y1) / 2, (x1 - x0) / 2, (y1 - y0) / 2
    m = Cv(c.w, c.h)
    for y in range(int(y0) - 4, int(y1) + 5):
        for x in range(int(x0) - 4, int(x1) + 5):
            d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
            if d + (noise(x / 3.0, y / 3.0, seed) - 0.5) * 1.5 < 0.95:
                m.dot(x, y, MOSS)
    if spikes:
        for k in range(int((x1 - x0 + y1 - y0) / 6)):
            a = r.uniform(0, math.tau)
            px, py = cx + math.cos(a) * rx * 0.75, cy + math.sin(a) * ry * 0.75
            L = r.uniform(4, 9)
            a += r.uniform(-0.6, 0.6)
            m.line([(px, py), (px + math.cos(a) * L, py + math.sin(a) * L)], MOSS, 2)
    b = m.im.getbbox()
    if not b:
        return
    for y in range(b[1], b[3]):
        for x in range(b[0], b[2]):
            if m.p[x, y][3]:
                n = noise(x / 2.0, y / 2.0, seed + 9)
                up = m.get(x, y - 1)[3] == 0 or m.get(x - 1, y)[3] == 0
                dn = m.get(x, y + 2)[3] == 0
                c.dot(x, y, MOSS_L if up and n > 0.35 else (MOSS_D if dn or n < 0.30 else (MOSS_L if n > 0.86 else MOSS)))
            elif any(m.get(x + a, y + b2)[3] for a, b2 in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                c.dot(x, y, MOSS_DD)


def vine(c, pts, seed=1, w=2, leaves=0):
    r = random.Random(seed)
    q = []
    for a, b in zip(pts, pts[1:]):                       # a gently waving line through the points
        n = max(2, int(math.hypot(b[0] - a[0], b[1] - a[1]) // 3))
        for k in range(n):
            t = k / n
            q.append((a[0] + (b[0] - a[0]) * t + r.uniform(-0.7, 0.7), a[1] + (b[1] - a[1]) * t + r.uniform(-0.7, 0.7)))
    q.append(pts[-1])
    c.line(q, "173626", w + 3)
    c.line(q, MOSS_D, w + 1)
    c.line([(x, y - 1) for x, y in q], MOSS, w)
    c.line([(x - 0.4, y - 1) for x, y in q[::1]], MOSS_L if w > 1 else MOSS, 1)
    for k in range(leaves):
        x, y = r.choice(q[2:-1])
        d = r.choice((-1, 1))
        L = r.randint(5, 11)
        p = [(x, y), (x + d * L * 0.4, y + L * 0.5), (x + d * L * 0.4, y + L)]
        c.line(p, "173626", 4)
        c.line(p, MOSS_D, 2)
        c.line(p, MOSS, 1)


def room(c, x0, x1, seed, seams, plates):
    """The shell of a room: its dark top, the wall, the darker foot, the riveted floor."""
    c.rect(x0, 40, x1, 322, TOP)
    c.mottle((x0, 40, x1, 61), {TOP: TOP_D}, 9, 0.42, seed, 1.6)
    c.mottle((x0, 40, x1, 61), {TOP: "1c1b26"}, 13, 0.24, seed + 1, 1.2)
    c.rect(x0, 62, x1, 176, WALL)
    c.mottle((x0, 62, x1, 176), {WALL: "3a533e"}, 14, 0.45, seed + 2, 1.6)
    c.rect(x0, 62, x1, 81, WALL_DD)
    c.h_(x0, x1, 78, SEAM)
    c.rect(x0, 177, x1, 215, WALL_D)
    c.mottle((x0, 178, x1, 215), {WALL_D: WALL_DD}, 9, 0.46, seed + 3, 1.6)
    c.h_(x0, x1, 176, SEAM)
    c.h_(x0, x1, 177, "4d6a4f")
    c.h_(x0, x1, 215, K)
    for x in seams:                                      # upright seams with rivets on both sides
        c.v_(x, 41, 214, SEAM)
        c.v_(x + 1, 79, 175, "4a6850")
        for y in (47, 59, 84, 96, 108, 171):
            rivet(c, x - 6, y)
            rivet(c, x + 6, y)
    c.rect(x0, 216, x1, 322, FLOOR)
    c.mottle((x0, 216, x1, 322), {FLOOR: "5e7466"}, 16, 0.40, seed + 4, 1.8)
    c.rect(x0, 216, x1, 219, "465a50")
    for x in plates:
        c.rect(x, 216, x + 1, 321, "33444a")
        c.v_(x, 216, 321, FLOOR_D)
        c.v_(x + 2, 217, 321, FLOOR_L)
        for y in range(223, 320, 13):
            rivet(c, x - 6, y)
            rivet(c, x + 7, y)
    c.h_(x0, x1, 320, FLOOR_L)


def ragged(c, x0, x1, seed):
    """The room's edge is worn: its corners and sides are eaten into the dark."""
    r = random.Random(seed)
    for y in range(36, 326):
        d = 0
        if y < 50:
            d = int((50 - y) ** 1.25 * 0.35)
        if y > 314:
            d = int((y - 314) ** 1.3 * 0.55)
        a = d + (1 if noise(3, y / 5.0, seed) > 0.55 else 0) + (1 if noise(9, y / 2.0, seed) > 0.7 else 0)
        b = d + (1 if noise(5, y / 5.0, seed + 1) > 0.55 else 0) + (1 if noise(7, y / 2.0, seed) > 0.7 else 0)
        c.rect(x0 - 3, y, x0 + a, y, K)
        c.rect(x1 - b, y, x1 + 3, y, K)
        if 52 < y < 312:
            c.dot(x0 + a + 1, y, "33503f")
            c.dot(x1 - b - 1, y, "33503f")
    for x in range(x0, x1 + 1):
        a = 39 + int(noise(x / 9.0, 2, seed) * 5)
        c.rect(x, 34, x, a, K)
        if noise(x / 7.0, 5, seed) > 0.62:
            c.rect(x, 321, x, 326, K)
        else:
            c.rect(x, 323, x, 326, K)


def wall_cracks(c, spots, seed):
    for k, (x, y, n, dx, dy, warm) in enumerate(spots):
        c.crack(x, y, n, "1a2424", dx, dy, seed + k, 1, "c98a3c" if warm else "4d6a4f")


def floor_cracks(c, spots, seed):
    for k, (x, y, n, dx, dy) in enumerate(spots):
        c.crack(x, y, n, "26323a", dx, dy, seed + k, 1, "7f9a83")


def barrel(c, x, y, water=False):
    """x: its middle, y: its foot."""
    c.poly([(x - 16, y - 32), (x + 16, y - 32), (x + 14, y), (x - 14, y)], WOOD, K)
    for k in (-10, -4, 3, 9):
        c.v_(x + k, y - 26, y - 1, WOOD_D)
        c.v_(x + k + 1, y - 26, y - 1, "755a3e")
    c.ell(x - 17, y - 44, x + 16, y - 24, "6e4a30", K)
    c.ell(x - 16, y - 43, x + 15, y - 27, WOOD_L)
    c.ell(x - 14, y - 41, x + 13, y - 28, "57302a", K)
    c.ell(x - 12, y - 37, x + 11, y - 28, "2b1a28")
    if water:
        c.ell(x - 12, y - 37, x + 11, y - 28, "2c5a63")
        c.h_(x - 6, x + 3, y - 34, "6fa7a6")
        c.h_(x + 1, x + 7, y - 32, "4c868a")
    for k in range(-12, 14, 5):
        c.v_(x + k, y - 26 + abs(k) // 6 * -1, y - 24, "4a3324")


def cot(c, x, y0, y1, foot=False):
    """A bed that runs down the wall, seen from above: posts, a rail, a pillow, a brown blanket."""
    c.rect(x + 1, y0 + 12, x + 46, y1, K)
    c.rect(x + 2, y0 + 14, x + 45, y1 - 1, "5f4c38")
    c.mottle((x + 2, y0 + 14, x + 45, y1 - 1), {"5f4c38": "6b5640"}, 9, 0.4, y0, 2.4)
    r = random.Random(y0)
    for k in range(4):
        y = y0 + 40 + k * 13
        if y < y1 - 4:
            c.line([(x + 6, y), (x + 16, y + 2), (x + 26, y - 1), (x + 40, y - 4)], "3a3233")
            if k % 2 == 0:
                c.line([(x + 4, y - 4), (x + 14, y - 4), (x + 26, y - 7)], "8f8152")
    for px in (x, x + 41):
        c.box(px, y0, px + 5, y0 + 22, WOOD, K)
        c.v_(px + 1, y0 + 2, y0 + 21, "755a3e")
        c.box(px, y0, px + 5, y0 + 3, WOOD_L, K)
    c.box(x + 5, y0 + 3, x + 41, y0 + 6, STEEL, K)
    c.h_(x + 6, x + 40, y0 + 4, "b98a42")
    c.rect(x + 6, y0 + 7, x + 40, y0 + 12, WALL_DD)
    for px in (x + 15, x + 29):
        c.box(px, y0 + 6, px + 3, y0 + 18, STEEL, K)
    pillow(c, x + 6, y0 + 19)


def pillow(c, x, y):
    c.box(x, y, x + 34, y + 13, "8f8152", K)
    c.rect(x + 1, y + 10, x + 33, y + 12, "57534a")
    c.h_(x + 2, x + 30, y + 1, "a89a66")
    c.line([(x + 18, y + 5), (x + 24, y + 4), (x + 27, y + 3)], "6f6648")
    c.dots([(x, y), (x + 34, y), (x, y + 13), (x + 34, y + 13)], K)


def bunks(c, o):
    """Three bunks in a steel arch."""
    for m in (0, 1):
        X = (lambda v: o + v) if m == 0 else (lambda v: o + 240 - v)
        pts = [(X(79), 108), (X(74), 114), (X(69), 124), (X(66), 138), (X(66), 217), (X(79), 217)]
        c.poly(pts, STEEL, K)
        c.line([(X(77), 110), (X(72), 118), (X(68), 130), (X(67), 150)], "b98a42")
        c.v_(X(67), 151, 215, STEEL_L)
        c.v_(X(77), 130, 215, STEEL_D)
        c.v_(X(78), 130, 215, STEEL_DD)
        for y in (135, 155, 175, 193, 211):
            rivet(c, X(72), y, y < 160)
    c.rect(o + 80, 108, o + 160, 216, "14161f")
    c.rect(o + 80, 195, o + 160, 215, "3a4d51")
    c.poly([(o + 80, 195), (o + 90, 195), (o + 82, 214), (o + 80, 214)], "1f2430")
    c.poly([(o + 160, 195), (o + 150, 195), (o + 158, 214), (o + 160, 214)], "1f2430")
    c.h_(o + 80, o + 160, 213, "57736c")
    for y, dim, pil in ((95, 0, "L"), (127, 1, "LR"), (155, 0, "R")):
        a, b = ("5a4636", "8f8152") if not dim else ("30283a", "3c3536")
        c.box(o + 83, y, o + 157, y + 24, a, K)
        c.line([(o + 97, y + 8), (o + 108, y + 11), (o + 122, y + 12), (o + 138, y + 5)], K if dim else "33292c")
        c.line([(o + 98, y + 13), (o + 118, y + 17), (o + 134, y + 13)], "1d1a26" if dim else "453430")
        if not dim:
            c.poly([(o + 128, y + 14), (o + 144, y + 3), (o + 156, y + 4), (o + 156, y + 14)], "8f8152")
            c.line([(o + 128, y + 14), (o + 138, y + 8), (o + 146, y + 3)], K)
        c.rect(o + 84, y + 15, o + 156, y + 22, mix(b, a, 0.35))
        c.h_(o + 84, o + 156, y + 17, b)
        c.h_(o + 84, o + 156, y + 15, K)
        c.box(o + 83, y + 22, o + 157, y + 26, WOOD, K)
        c.h_(o + 84, o + 156, y + 23, "8d6a3c")
        if "L" in pil:
            c.box(o + 84, y - 4, o + 96, y + 12, "8f8152" if not dim else "4d6350", K)
            c.rect(o + 85, y + 6, o + 95, y + 11, "57534a" if not dim else "2f4038")
        if "R" in pil:
            c.box(o + 143, y - 1, o + 156, y + 13, "8f8152" if not dim else "4d6350", K)
            c.rect(o + 144, y + 8, o + 155, y + 12, "6f6648" if not dim else "2f4038")
        if not dim:
            for m in (0, 1):
                X = (lambda v: o + v) if m == 0 else (lambda v: o + 240 - v)
                tube(c, [(X(84), y + 10), (X(100), y + 10)] + ([(X(103), y + 13), (X(103), y + 24)]), [K, STEEL_L, STEEL, K])
    for x in (o + 79, o + 157):
        c.box(x, 86, x + 5, 196, WOOD, K)
        c.v_(x + 1, 88, 194, "8d6a3c")
        c.box(x, 86, x + 5, 98, "573129", K)
    # the ladder's foot
    tube(c, [(o + 138, 184), (o + 138, 189), (o + 153, 189), (o + 153, 178)], [K, STEEL_L, STEEL, K])


def strip_floor(c, o):
    """The rusted plate that runs out from the bunks."""
    c.rect(o + 101, 187, o + 139, 215, "3a2028")
    c.rect(o + 101, 196, o + 139, 215, "573129")
    c.rect(o + 102, 217, o + 138, 321, RUST)
    c.mottle((o + 102, 217, o + 138, 321), {RUST: "7d4b30"}, 9, 0.42, 3, 1.0)
    for y in range(217, 322):
        a = o + 101 + (1 if noise(1, y / 4.0, 4) > 0.6 else 0)
        b = o + 139 - (1 if noise(2, y / 4.0, 4) > 0.6 else 0)
        c.dot(a, y, RUST_L)
        c.dot(b, y, RUST_L)
        c.dot(a - 1, y, K if y % 9 else FLOOR_D)
        c.dot(b + 1, y, K if y % 11 else FLOOR_D)
    c.h_(o + 109, o + 131, 217, RUST_L)
    c.h_(o + 115, o + 137, 320, RUST_L)
    for y in (198, 211):
        for x in (o + 106, o + 133):
            c.ell(x - 2, y - 2, x + 2, y + 2, "6b3d2c", "38201f")
    for y in range(226, 320, 13):
        rivet(c, o + 106, y, True)
        rivet(c, o + 133, y, True)
    c.line([(o + 128, 217), (o + 128, 232), (o + 124, 243), (o + 114, 254), (o + 110, 264), (o + 109, 276), (o + 103, 277)], RUST_L)
    c.line([(o + 127, 219), (o + 127, 231), (o + 123, 242), (o + 113, 253)], RUST_D)
    c.line([(o + 129, 253), (o + 129, 262), (o + 124, 268)], RUST_L)
    c.line([(o + 129, 262), (o + 137, 268), (o + 137, 282)], RUST_L)
    c.line([(o + 132, 292), (o + 131, 304), (o + 124, 313), (o + 113, 320)], RUST_L)


def big_door(c, cx, cy):
    """The round door with two amber eyes and a wheel for a mouth."""
    m = Cv(c.w, 217)                                     # what lies below the floor's line is cut away
    m.ell(cx - 78, cy - 79, cx + 78, cy + 80, "24322f", K)
    m.ell(cx - 75, cy - 76, cx + 74, cy + 77, "54695c", K)
    m.ell(cx - 73, cy - 74, cx + 72, cy + 75, "5d7f69")
    m.ell(cx - 71, cy - 71, cx + 72, cy + 77, "54695c")
    m.ell(cx - 63, cy - 60, cx + 63, cy + 56, K)
    m.ell(cx - 62, cy - 59, cx + 62, cy + 55, "2c4239")
    m.ell(cx - 60, cy - 55, cx + 62, cy + 55, "48634f")
    for y in range(cy - 58, min(217, cy + 60)):          # steel, darker toward the foot
        for x in range(cx - 61, cx + 62):
            if m.get(x, y) == rgb("48634f"):
                n = noise(x / 22.0, y / 13.0, 8) * 0.35 + (y - cy) / 170.0 + (x - cx) / 420.0
                m.dot(x, y, "4c6856" if n < 0.05 else ("48634f" if n < 0.22 else ("425b49" if n < 0.40 else "3b5342")))
    for k in range(18):
        a = math.radians(-90 + k * 20)
        x, y = cx + math.cos(a) * 68, cy + 1 + math.sin(a) * 67
        if y < 214:
            rivet(m, int(x), int(y))
    for a0, a1 in ((150, 215), (300, 335)):              # lamplight caught on the rim
        pts = arc(cx, cy, 60, a0, a1, 40)
        m.line([(x, y) for x, y in pts], "b98a42")
    for a0, a1 in ((168, 200), (318, 345)):
        m.line(arc(cx, cy, 74, a0, a1, 30), "c08a42")
    m.line(arc(cx, cy, 72, 205, 290, 50), STEEL_LL)
    for (x, y, n, dx, dy) in ((cx + 6, cy - 57, 22, 0.15, 1), (cx + 16, cy - 56, 8, -0.6, 0.6), (cx + 26, cy + 8, 30, 1, -0.3), (cx + 24, cy + 30, 22, 0.8, 0.55),
                              (cx - 24, cy + 30, 20, -0.4, 0.9), (cx - 30, cy + 41, 16, -1, 0.05), (cx - 52, cy + 12, 24, 0.25, 1)):
        m.crack(x, y, n, "1c2826", dx, dy, 3, 1, "6f8f76")
    # hinges
    for pts, ry in (([(cx + 45, cy - 26), (cx + 50, cy - 31), (cx + 68, cy - 35), (cx + 70, cy - 40), (cx + 78, cy - 40), (cx + 81, cy - 36), (cx + 80, cy - 19), (cx + 76, cy - 17), (cx + 49, cy - 16)], cy - 21),
                    ([(cx + 41, cy + 34), (cx + 46, cy + 28), (cx + 66, cy + 31), (cx + 74, cy + 29), (cx + 79, cy + 33), (cx + 78, cy + 48), (cx + 72, cy + 49), (cx + 48, cy + 42)], cy + 34)):
        m.poly(pts, "54695c", K)
        m.line([(pts[1][0], pts[1][1] + 1), (pts[2][0], pts[2][1] + 1)], STEEL_LL)
        m.v_(int(pts[3][0]) + 1, int(min(pts[3][1], pts[4][1])) + 2, int(pts[-2][1]) - 1, "2f4439")
        m.line([(pts[-1][0], pts[-1][1] - 1), (pts[-2][0], pts[-2][1] - 1)], STEEL_DD)
        rivet(m, cx + 50, ry)
    m.line([(cx + 45, cy - 24), (cx + 46, cy - 18), (cx + 49, cy - 17)], "c08a42")
    m.v_(cx + 79, cy - 36, cy - 20, "c08a42")
    # the eyes
    for ex in (cx - 30, cx + 30):
        m.pool(ex, cy - 21, 20, 21, AMBER, 0.42)
        m.ell(ex - 14, cy - 35, ex + 14, cy - 7, "2a3f37", K)
        m.ell(ex - 13, cy - 34, ex + 13, cy - 9, "54695c")
        m.line(arc(ex, cy - 21, 12, 180, 290, 20), STEEL_LL)
        m.ell(ex - 11, cy - 32, ex + 11, cy - 10, "3a5043", K)
        m.ell(ex - 9, cy - 30, ex + 9, cy - 12, "f0891a")
        m.ell(ex - 8, cy - 29, ex + 8, cy - 13, "ffb52e")
        m.ell(ex - 7, cy - 28, ex + 7, cy - 14, HOT)
    m.shade(arc(cx, cy + 21, 24, 0, 180, 20), K, 0.35)
    wheel(m, cx, cy + 10, 0)
    c.blit(m, 0, 0)


def wheel(m, x, y, turn):
    """The wheel in the door's middle, turned by so many degrees."""
    m.ell(x - 22, y - 22, x + 22, y + 22, "48634f", K)
    m.line(arc(x, y, 20, 170, 300, 30), "7f9f85")
    m.line(arc(x, y, 21, 215, 325, 30), "c08a42")
    m.line(arc(x, y, 20, 20, 140, 30), "2f4439")
    m.ell(x - 16, y - 16, x + 16, y + 16, "1a2322", K)
    m.line(arc(x, y, 14, 150, 210, 12), "3a5043", 2)
    m.line(arc(x, y, 14, -30, 30, 12), "3a5043", 2)
    for k in range(4):
        a = math.radians(45 + k * 90 + turn)
        p0, p1 = (x + math.cos(a) * 4, y + math.sin(a) * 4), (x + math.cos(a) * 18, y + math.sin(a) * 18)
        m.line([p0, p1], K, 7)
        m.line([p0, p1], "54695c", 5)
        m.line([(p0[0], p0[1] - 1), (p1[0], p1[1] - 1)], "7f9f85", 1)
        if k in (1, 2):
            m.line([(p0[0] - 1, p0[1] + 2), (p1[0] - 1, p1[1] + 2)], "b98a42", 1)
    m.ell(x - 5, y - 5, x + 5, y + 5, "54695c", K)
    m.ell(x - 3, y - 3, x + 3, y + 3, "7f9f85", "2f4439")
    m.dot(x, y, "2f4439")
    for k in range(8):
        a = math.radians(k * 45 + 22 + turn)
        m.rect(x + math.cos(a) * 19 - 0.5, y + math.sin(a) * 19 - 0.5, x + math.cos(a) * 19 + 0.5, y + math.sin(a) * 19 + 0.5, "a08a52" if math.sin(a) < 0 else "2f4439")


def counter(c, x0, y0, x1, y1, front, seed, warm_top=True):
    """A tiled bench seen from above, with its dark brick front below."""
    c.box(x0, y0, x1, y1, TILE, K)
    r = random.Random(seed)
    for j, y in enumerate(range(y0 + 1, y1 - 5, 13)):
        t = (y - y0) / max(1, (y1 - y0))
        a, b = (TILE, TILE_L) if t < 0.42 else ("93a07a", "aebc92") if t < 0.6 else ("84a07d", "a4c49a")
        for x in range(x0 + 1, x1, 14):
            xx, yy = min(x + 12, x1 - 1), min(y + 11, y1 - 6)
            c.rect(x, y, xx, yy, a)
            c.h_(x, xx, y, b)
            c.v_(x, y, yy, b)
            c.h_(x, xx, yy + 1, "6f7f5e")
            c.v_(xx + 1, y, yy + 1, "6f7f5e")
    c.rect(x0 + 1, y1 - 5, x1 - 1, y1 - 1, "4d7058")
    c.h_(x0 + 1, x1 - 1, y1 - 5, "6d9070")
    c.rect(x0 + 1, y1, x1 - 1, y1 + front, "2c3f3e")
    for j, y in enumerate(range(y1 + 1, y1 + front, 9)):
        c.h_(x0 + 1, x1 - 1, y + 8, "1b2629")
        for x in range(x0 + 4 + (j % 2) * 8, x1, 16):
            c.v_(x, y, y + 8, "1b2629")
            c.h_(x + 1, min(x1 - 1, x + 14), y, "3a5350")
    c.v_(x0, y1, y1 + front, K)
    c.v_(x1, y1, y1 + front, K)
    c.h_(x0, x1, y1, K)
    c.h_(x0, x1, y1 + front, K)


def door_room(c, o):
    x0, x1 = o + 291, o + 609
    room(c, x0, x1, 40, (o + 393, o + 528), (o + 396, o + 527))
    c.poly([(x0, 78), (x0 + 14, 60), (x0 + 60, 56), (x0 + 62, 78)], "35503a")
    for x, y in ((o + 332, 121), (o + 570, 121)):
        pools(c, x, y, False)
    c.pool(o + 336, 246, 38, 18, AMBER, 0.27)
    c.pool(o + 570, 246, 35, 18, AMBER, 0.27)
    wall_cracks(c, ((o + 344, 80, 90, -0.05, 1, 1), (o + 540, 142, 40, 0.7, 0.8, 1), (o + 350, 42, 24, 0.35, 1, 0), (o + 490, 42, 18, 0.2, 1, 0), (o + 344, 178, 26, -0.3, 1, 0), (o + 562, 42, 14, 0.4, 1, 0)), 5)
    for x in range(o + 304, o + 360, 11):
        rivet(c, x, 171)
    for x in range(o + 540, o + 604, 11):
        rivet(c, x, 171)
    big_door(c, o + 458, 154)
    c.h_(x0, x1, 215, K)
    # pipes
    tube(c, [(o + 304, 190), (o + 304, 78)] + arc(o + 313, 78, 9, 180, 270) + [(o + 320, 69)] + arc(o + 322, 60, 9, 90, 0) + [(o + 331, 40)], PIPE_S)
    flange(c, o + 297, 82, o + 310, 87, True)
    flange(c, o + 297, 124, o + 310, 130, True)
    flange(c, o + 297, 172, o + 310, 177, True)
    c.ell(o + 296, 178, o + 309, 191, STEEL_D, K)
    c.ell(o + 298, 179, o + 305, 187, STEEL)
    flange(c, o + 314, 64, o + 319, 79, False)
    flange(c, o + 324, 55, o + 338, 60, True)
    tube(c, [(o + 363, 214), (o + 363, 78)] + arc(o + 377, 78, 14, 180, 270) + [(o + 588, 64)], PIPE)
    tube(c, arc(o + 588, 78, 14, 270, 360) + [(o + 602, 78), (o + 602, 222)], [K, "b98a42", "94743a", STEEL_DD, STEEL_D, STEEL, STEEL_L, STEEL_LL, STEEL_L, STEEL, STEEL_DD, K])
    for y in (76, 124, 160):
        flange(c, o + 356, y, o + 370, y + 6, True)
    flange(c, o + 378, 54, o + 384, 73, False)
    flange(c, o + 581, 54, o + 587, 73, False)
    for y in (74, 103, 210):
        flange(c, o + 594, y, o + 609, y + 6, True)
    c.ell(o + 354, 210, o + 372, 221, STEEL, K)
    c.ell(o + 357, 211, o + 369, 217, STEEL_LL)
    c.ell(o + 358, 212, o + 369, 218, STEEL)
    c.line([(o + 498, 62), (o + 503, 70)], "1c2826")
    c.line([(o + 392, 60), (o + 398, 69)], "1c2826")
    lantern(c, o + 332, 106)
    lantern(c, o + 570, 106)
    # floor
    for y in (285,):
        c.h_(x0, o + 395, y, FLOOR_D)
        c.h_(x0, o + 395, y + 1, FLOOR_L)
        c.h_(o + 528, x1, y, FLOOR_D)
        c.h_(o + 528, x1, y + 1, FLOOR_L)
    for x in (o + 437, o + 459, o + 482):
        rivet(c, x, 314)
    floor_cracks(c, ((o + 494, 217, 40, 0.8, 1), (o + 399, 275, 40, 1, -0.35), (o + 399, 288, 46, 0.9, 1), (o + 525, 297, 44, -1, 0.75), (o + 375, 286, 24, 1, 0.8), (o + 512, 233, 16, -0.1, 1)), 60)
    counter(c, o + 298, 202, o + 348, 299, 22, 4)
    c.crack(o + 338, 203, 24, K, -0.6, 0.8, 4, 0)
    c.crack(o + 347, 228, 26, K, -0.8, 0.8, 5, 0)
    c.crack(o + 332, 280, 22, "2c3f3e", -0.8, 0.8, 6, 0)
    c.poly([(o + 331, 246), (o + 333, 250), (o + 343, 254), (o + 342, 264), (o + 338, 268), (o + 339, 276), (o + 335, 270), (o + 330, 272), (o + 327, 266), (o + 319, 262), (o + 321, 254), (o + 328, 251)], K)
    c.poly([(o + 331, 243), (o + 343, 254), (o + 340, 257), (o + 332, 250)], "8f8b66")
    c.line([(o + 320, 256), (o + 327, 250), (o + 330, 249)], "3b5342", 2)
    can(c, o + 311, 245)
    counter(c, o + 555, 181, o + 602, 260, 24, 6)
    c.crack(o + 570, 183, 34, K, 0.9, 0.7, 8, 0)
    c.crack(o + 556, 244, 32, K, 0.9, 0.55, 9, 0)
    c.shade([(o + 552, 230), (o + 555, 230), (o + 555, 284), (o + 598, 284), (o + 590, 293), (o + 552, 293)], K, 0.35)
    tube(c, [(o + 602, 170), (o + 602, 222)], [K, "b98a42", "94743a", STEEL_DD, STEEL_D, STEEL, STEEL_L, STEEL_LL, STEEL_L, STEEL, STEEL_DD, K])
    flange(c, o + 594, 210, o + 609, 216, True)
    # what grows
    moss(c, o + 308, 184, o + 326, 200, 1)
    moss(c, o + 350, 208, o + 386, 232, 2)
    c.ell(o + 354, 210, o + 372, 221, STEEL, K)
    c.ell(o + 357, 211, o + 369, 217, STEEL_LL)
    c.ell(o + 358, 212, o + 369, 218, STEEL)
    moss(c, o + 536, 212, o + 554, 232, 3)
    moss(c, o + 566, 292, o + 604, 322, 4)
    moss(c, o + 588, 283, o + 604, 306, 5)
    for x, y0, y1 in ((o + 537, 70, 90), (o + 546, 72, 84), (o + 566, 72, 92), (o + 574, 72, 86), (o + 583, 72, 98), (o + 590, 74, 112)):
        vine(c, [(x, y0), (x + 1, (y0 + y1) / 2), (x - 1, y1)], x, 2)
    moss(c, o + 533, 70, o + 592, 80, 6, False)
    vine(c, [(o + 536, 40), (o + 539, 54), (o + 548, 62), (o + 556, 72), (o + 566, 78)], 7, 2)
    vine(c, [(o + 606, 128), (o + 594, 142), (o + 590, 150), (o + 594, 162)], 8, 2)
    ragged(c, x0, x1, 70)


def can(c, x, y):
    c.box(x - 9, y - 32, x + 9, y, "76302a", K)
    c.v_(x - 7, y - 26, y - 2, "9a4634")
    c.v_(x - 6, y - 26, y - 2, "8a3b2e")
    c.rect(x + 5, y - 26, x + 8, y - 2, "3e1c22")
    c.dots([(x - 9, y), (x + 9, y), (x - 9, y - 1), (x + 9, y - 1)], K)
    c.rect(x + 2, y - 22, x + 5, y - 14, "6f8a2c")
    c.ell(x - 10, y - 39, x + 10, y - 25, "8a5a34", K)
    c.ell(x - 9, y - 38, x + 9, y - 27, "b07a40")
    c.ell(x - 7, y - 36, x + 7, y - 28, "2b3f63", K)
    c.dots([(x - 2, y - 33), (x - 1, y - 33), (x, y - 33), (x + 1, y - 32), (x - 1, y - 31), (x, y - 31)], "a9bcae")


def bunk_room(c, o):
    x0, x1 = o + 0, o + 246
    room(c, x0, x1, 10, (o + 69, o + 134, o + 198), (o + 70, o + 171))
    c.rect(o + 62, 79, o + 178, 214, WALL)
    c.rect(o + 62, 177, o + 178, 214, WALL_D)
    c.v_(o + 69, 79, 110, SEAM)
    for y in (84, 96):
        rivet(c, o + 75, y)
    c.h_(x0, x1, 215, K)
    pools(c, o + 38, 121)
    pools(c, o + 210, 121)
    for x in (o + 22, o + 41, o + 51, o + 61, o + 179, o + 189):
        rivet(c, x, 171, True)
    for x in (o + 61, o + 179):
        rivet(c, x, 210)
    wall_cracks(c, ((o + 48, 82, 16, 0.4, 1, 1), (o + 69, 90, 36, 0.05, 1, 1), (o + 143, 78, 16, 0.6, 1, 0), (o + 177, 140, 22, 0.7, 0.75, 1), (o + 188, 145, 50, 1, -0.22, 1), (o + 64, 178, 34, -0.6, 1, 0), (o + 180, 42, 24, 0.25, 1, 0), (o + 187, 178, 30, 0.2, 1, 0), (o + 170, 196, 20, 0.8, 0.5, 0)), 20)
    for x in (o + 57, o + 98, o + 133, o + 201):         # pipes hanging from above
        tube(c, [(x, 64), (x, 40)], [K, STEEL_L, STEEL_LL, STEEL, STEEL_D, K])
    tube(c, [(o + 10, 206), (o + 10, 78)] + arc(o + 24, 78, 14, 180, 270) + [(o + 246, 64)], PIPE)
    bunks(c, o)
    strip_floor(c, o)
    flange(c, o + 26, 60, o + 32, 79, False)
    flange(c, o + 54, 42, o + 61, 80, False)
    flange(c, o + 130, 42, o + 137, 80, False)
    flange(c, o + 145, 60, o + 151, 79, False)
    flange(c, o + 230, 60, o + 235, 79, False)
    flange(c, o + 3, 91, o + 17, 97, True)
    flange(c, o + 3, 201, o + 17, 207, True)
    c.ell(o + 1, 207, o + 19, 222, STEEL, K)
    c.h_(o + 5, o + 15, 209, STEEL_LL)
    c.line([(o + 156, 65), (o + 158, 76)], "1c2826")
    c.line([(o + 188, 64), (o + 198, 77)], "1c2826")
    lantern(c, o + 38, 106)
    lantern(c, o + 210, 106)
    c.h_(x0 + 30, o + 69, 284, FLOOR_D)
    c.h_(x0 + 30, o + 69, 285, FLOOR_L)
    c.h_(o + 172, o + 196, 284, FLOOR_D)
    c.h_(o + 172, o + 196, 285, FLOOR_L)
    floor_cracks(c, ((o + 169, 236, 40, -1, 0.5), (o + 68, 270, 24, -0.9, 0.75), (o + 72, 295, 40, 1, 0.85), (o + 173, 264, 30, 0.9, 0.95), (o + 66, 234, 24, 0.6, 1)), 30)
    # what grows
    moss(c, o + 0, 215, o + 52, 240, 11)
    moss(c, o + 0, 240, o + 14, 252, 12, False)
    moss(c, o + 180, 214, o + 200, 230, 13)
    moss(c, o + 30, 302, o + 50, 322, 14)
    vine(c, [(o + 24, 157), (o + 30, 170), (o + 36, 182), (o + 34, 194), (o + 27, 204), (o + 24, 214)], 21, 2)
    vine(c, [(o + 36, 184), (o + 48, 190), (o + 54, 198), (o + 54, 210), (o + 48, 222), (o + 40, 228), (o + 22, 234), (o + 14, 244), (o + 12, 254), (o + 0, 262)], 22, 2)
    vine(c, [(o + 22, 235), (o + 26, 242), (o + 36, 243), (o + 40, 249)], 23, 2)
    vine(c, [(o + 160, 78), (o + 174, 80), (o + 186, 88), (o + 200, 89), (o + 212, 86), (o + 220, 80)], 24, 2, 3)
    vine(c, [(o + 221, 62), (o + 224, 80), (o + 230, 94), (o + 238, 116), (o + 239, 130), (o + 242, 142)], 25, 2)
    vine(c, [(o + 230, 96), (o + 240, 102), (o + 246, 114)], 26, 2)
    vine(c, [(o + 230, 96), (o + 226, 104), (o + 224, 108)], 27, 1)
    c.rect(o + 199, 160, o + 246, 321, K)
    c.shade([(o + 192, 200), (o + 197, 200), (o + 197, 321), (o + 192, 321)], K, 0.3)
    cot(c, o + 197, 146, 212)
    cot(c, o + 197, 210, 282)
    pillow(c, o + 203, 268)
    c.rect(o + 198, 282, o + 243, 308, WALL_DD)
    c.box(o + 201, 284, o + 240, 288, STEEL, K)
    c.box(o + 201, 292, o + 240, 296, WOOD, K)
    c.box(o + 201, 302, o + 240, 306, STEEL, K)
    for px in (o + 212, o + 226):
        c.box(px, 286, px + 3, 304, STEEL, K)
    for px in (o + 197, o + 238):
        c.box(px, 280, px + 5, 317, WOOD, K)
        c.v_(px + 1, 282, 316, "755a3e")
        c.box(px, 280, px + 5, 283, WOOD_L, K)
    ragged(c, x0, x1, 80)
    barrel(c, o + 16, 322, True)
    vine(c, [(o + 0, 318), (o + 8, 317), (o + 14, 309), (o + 24, 308), (o + 28, 316), (o + 31, 321)], 28, 2)


def workshop(c):
    """The room the picture doesn't show: where the cat cooks, saws and keeps things."""
    x0, x1 = 12, 302
    room(c, x0, x1, 100, (108, 206), (108, 206))
    pools(c, 42, 121)
    pools(c, 220, 121)
    for x in list(range(26, 100, 12)) + list(range(218, 296, 12)):
        rivet(c, x, 171)
    wall_cracks(c, ((120, 84, 50, 0.4, 1, 0), (190, 82, 60, -0.3, 1, 0), (228, 130, 40, -0.4, 1, 1), (84, 140, 30, 0.5, 1, 1), (150, 42, 16, 0.3, 1, 0)), 90)
    for x in (40, 180, 262):
        tube(c, [(x, 64), (x, 40)], [K, STEEL_L, STEEL_LL, STEEL, STEEL_D, K])
    tube(c, [(12, 64), (288, 64)], PIPE)
    tube(c, [(146, 78), (146, 70)], [K, STEEL_L, STEEL_LL, STEEL, STEEL_D, K])
    for x in (37, 110, 177, 259):
        flange(c, x, 58, x + 6, 80, False)
    # a painted plate: the mark of the house, a cat's face
    c.box(134, 92, 180, 128, "35503f", K)
    c.box(136, 94, 178, 126, "3f5c49", "2a3f37")
    c.poly([(146, 121), (144, 110), (145, 99), (151, 104), (163, 104), (169, 99), (170, 110), (168, 121), (162, 124), (152, 124)], "b98a42", "573129")
    c.rect(150, 109, 152, 112, "2a1f1c")
    c.rect(162, 109, 164, 112, "2a1f1c")
    c.h_(156, 158, 115, "573129")
    c.dots([(154, 118), (155, 119), (156, 119), (157, 118), (158, 119), (159, 119), (160, 118)], "573129")
    for x, y in ((138, 96), (176, 96), (138, 124), (176, 124)):
        c.dot(x, y, STEEL_LL)
    lantern(c, 42, 106)
    lantern(c, 220, 106)
    c.h_(x0, 107, 285, FLOOR_D)
    c.h_(x0, 107, 286, FLOOR_L)
    c.h_(208, x1, 285, FLOOR_D)
    c.h_(208, x1, 286, FLOOR_L)
    floor_cracks(c, ((120, 230, 40, 1, 0.7), (200, 300, 34, -1, -0.3), (60, 300, 26, 1, -0.6), (232, 262, 26, 0.8, 0.8)), 95)
    stove(c, 26, 224)
    bench(c, 122, 226)
    furnace(c, 226, 226)
    moss(c, 280, 208, 300, 228, 51)
    moss(c, 12, 300, 34, 322, 52)
    vine(c, [(290, 62), (292, 84), (286, 104), (291, 128), (288, 150)], 53, 2, 3)
    vine(c, [(14, 82), (20, 100), (16, 124), (22, 140)], 54, 2, 2)
    ragged(c, x0, x1, 110)


def stove(c, x, y):
    """The kitchen range, its foot at y; 58 wide."""
    c.shade([(x - 2, y - 2), (x + 62, y - 2), (x + 62, y + 5), (x + 2, y + 5)], K, 0.4)
    c.box(x, y - 34, x + 58, y, "3b3f45", K)
    c.box(x - 2, y - 40, x + 60, y - 32, "5a6466", K)
    c.h_(x - 1, x + 59, y - 39, "8c9994")
    c.box(x + 4, y - 27, x + 26, y - 6, "2a2d33", K)
    c.box(x + 8, y - 20, x + 22, y - 10, "57210f", K)
    c.rect(x + 9, y - 14, x + 21, y - 11, FIRE)
    c.dots([(x + 11, y - 16), (x + 14, y - 17), (x + 15, y - 16), (x + 19, y - 16), (x + 12, y - 15), (x + 18, y - 15)], "ffb52e")
    c.h_(x + 10, x + 20, y - 11, HOT)
    c.box(x + 30, y - 27, x + 54, y - 17, "2a2d33", K)
    c.box(x + 30, y - 14, x + 54, y - 5, "2a2d33", K)
    c.h_(x + 38, x + 46, y - 22, "8c9994")
    c.h_(x + 38, x + 46, y - 9, "8c9994")
    # a pot, and a pan on its hook
    c.box(x + 6, y - 52, x + 24, y - 38, "7a4530", K)
    c.v_(x + 8, y - 50, y - 40, "a8663c")
    c.box(x + 4, y - 54, x + 26, y - 50, "a8663c", K)
    c.rect(x + 13, y - 57, x + 17, y - 55, "c98a4c")
    c.ell(x + 34, y - 47, x + 52, y - 38, "4a4f55", K)
    c.ell(x + 36, y - 46, x + 50, y - 41, "6b7275")
    c.line([(x + 52, y - 43), (x + 59, y - 46)], K, 3)
    # the flue
    tube(c, [(x + 44, y - 55), (x + 44, y - 146)], [K, "3b3f45", "6b7275", "5a6466", "4a4f55", "3b3f45", "2a2d33", K])
    c.box(x + 37, y - 60, x + 51, y - 54, "5a6466", K)


def bench(c, x, y):
    """The workbench, with its board of tools on the wall; 68 wide."""
    c.shade([(x - 2, y - 3), (x + 74, y - 3), (x + 74, y + 4), (x + 2, y + 4)], K, 0.4)
    for lx in (x + 2, x + 60):
        c.box(lx, y - 20, lx + 6, y, WOOD, K)
        c.v_(lx + 1, y - 18, y - 1, "8d6a3c")
    c.rect(x + 9, y - 20, x + 59, y - 9, "1c1a20")
    c.box(x + 12, y - 16, x + 34, y - 4, "57402f", K)
    c.h_(x + 13, x + 33, y - 15, "8d6a3c")
    c.box(x + 38, y - 12, x + 54, y - 3, "4c5b5a", K)
    c.box(x, y - 30, x + 68, y - 18, "8a6a3f", K)
    c.h_(x + 1, x + 67, y - 29, "c2a05c")
    c.rect(x + 1, y - 21, x + 67, y - 19, WOOD)
    for k in range(5):
        c.h_(x + 5 + k * 13, x + 12 + k * 13, y - 25 + k % 2 * 2, "6b4f30")
    # a vice, a saw lying, a jar of nails
    c.box(x + 46, y - 38, x + 60, y - 28, "5a6466", K)
    c.h_(x + 47, x + 59, y - 37, "a9b5ae")
    c.h_(x + 41, x + 64, y - 33, "a9b5ae")
    c.poly([(x + 8, y - 27), (x + 30, y - 31), (x + 30, y - 27)], "a9b5ae", K)
    c.box(x + 3, y - 30, x + 9, y - 25, "9a4634", K)
    c.box(x + 34, y - 37, x + 40, y - 28, "6fa7a6", K)
    c.rect(x + 35, y - 33, x + 39, y - 29, "7f8f8a")


def furnace(c, x, y):
    """The brick furnace, cold; 52 wide. Lit, the game lays its fire over the mouth."""
    c.shade([(x - 2, y - 3), (x + 57, y - 3), (x + 57, y + 4), (x + 2, y + 4)], K, 0.4)
    c.poly([(x, y), (x, y - 40), (x + 6, y - 48), (x + 46, y - 48), (x + 52, y - 40), (x + 52, y)], "6b3b30", K)
    r = random.Random(4)
    for j, yy in enumerate(range(y - 46, y - 1, 5)):
        c.h_(x + 2, x + 50, yy, "452724")
        for xx in range(x + 3 + (j % 2) * 5, x + 50, 10):
            c.v_(xx, yy, yy + 4, "452724")
            if r.random() < 0.3:
                c.rect(xx + 1, yy + 1, min(x + 50, xx + 8), yy + 3, "86503a")
    c.poly([(x, y), (x, y - 40), (x + 1, y - 40), (x + 1, y)], K)
    c.box(x + 12, y - 30, x + 40, y - 6, "2c2024", K)
    c.poly([(x + 12, y - 28), (x + 18, y - 34), (x + 34, y - 34), (x + 40, y - 28)], "2c2024", K)
    c.h_(x + 13, x + 39, y - 28, "2c2024")
    c.box(x + 9, y - 7, x + 43, y - 2, "5a6466", K)
    c.h_(x + 10, x + 42, y - 6, "8c9994")
    c.box(x + 4, y - 53, x + 48, y - 46, "5a6466", K)
    c.h_(x + 5, x + 47, y - 52, "8c9994")
    tube(c, [(x + 26, y - 52), (x + 26, y - 150)], [K, "3b3f45", "5a6466", "6b7275", "8c9994", "6b7275", "5a6466", "4a4f55", "3b3f45", "2a2d33", K])


def walkway(c):
    """The grating under the rooms that joins them, and the green-lit way down to the garden."""
    x0, x1, y0, y1 = 112, 818, 325, 345
    c.rect(x0, y0, x1, y1, "10161a")
    for x in range(x0, x1, 4):
        c.v_(x, y0, y1, "26343a")
    for y in range(y0, y1 + 1, 4):
        c.h_(x0, x1, y, "2c3d42")
    for y in (y0, y1):
        c.h_(x0, x1, y, "3f5a55")
        c.h_(x0, x1, y + 1, K)
    for x in range(x0 + 20, x1, 60):
        rivet(c, x, y0 + 1)
        rivet(c, x, y1 - 1)
    for a, b in ((120, 194), (O + 101, O + 139), (O + 426, O + 490)):      # the ways up into the rooms
        c.rect(a, 320, b, 326, "3a4d47")
        c.h_(a, b, 322, "4d6a5a")
        c.h_(a, b, 325, "26343a")
        c.v_(a - 1, 320, 326, K)
        c.v_(b + 1, 320, 326, K)
    a, b = O + 96, O + 144
    c.rect(a, y1 - 1, b, 359, "21402e")
    for k, y in enumerate(range(y1, 360, 5)):
        c.rect(a, y, b, y + 3, ("2c5a3a", "37703f", "478a45")[min(2, k)])
        c.h_(a, b, y, ("4c7a4a", "6a9a4a", "93b84f")[min(2, k)])
    c.box(a - 4, y1 - 1, a, 359, STEEL, K)
    c.box(b, y1 - 1, b + 4, 359, STEEL, K)
    moss(c, a - 22, 346, a - 2, 358, 91)
    moss(c, b + 3, 344, b + 22, 357, 92)
    moss(c, a - 6, 336, a + 4, 346, 93, False)


def paint():
    c = Cv(W, H, K)
    workshop(c)
    door_room(c, O)
    bunk_room(c, O)
    for y in range(H):                                   # nothing grows past the rooms' own walls
        for x in list(range(0, 12)) + list(range(303, O)) + list(range(O + 247, O + 292)) + list(range(O + 610, W)):
            c.dot(x, y, K)
    walkway(c)
    return c


if __name__ == "__main__":
    paint().save("bunker")
    frames = []                                          # the wheel as it turns
    for k in range(6):
        f = Cv(48, 48)
        wheel(f, 24, 24, k * 15)
        frames.append(f)
    strip(frames, 48, 48).save("wheel")
