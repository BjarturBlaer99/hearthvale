"""The garden under the city: a long iron hall with a hole in its roof, a painted sun, a cherry tree
and four stone beds. It is the user's third picture. Painted twice, by day and by moonlight."""
import random
import sys
from px import *
from future import CY, AM, AML, AMD, ST, STL, STLL, STD, STDD

W, H = 640, 360
K = "00000a"
V1, V2, V3, V4, V5 = "1f1a30", "272138", "2f2d42", "353b4d", "3c4957"
S1, S2, S3, S4, S5 = "43515e", "4c5f67", "607b7f", "83a6a5", "a9c9c4"
R1, R2, R3, R4, R5, R6 = "3f262c", "482c2f", "5c3d34", "6f4a39", "955f40", "bd7f44"
G0, G1, G2, G3, G4 = "21353d", "2f5642", "4d8068", "7b9f50", "a8c157"
VX, VY = 320, 70                              # where the hall's lines meet


def floor_x(k, y):
    return VX + k * (y - VY)


def wall_y(x, base):
    """The height of a line along the left wall, given where it is at x = 40."""
    return VY + (base - VY) * (VX - x) / 280.0


def warm(c, cx, cy, r, seed, t=0.62, box=None):
    """Lamplight on rough iron: a ragged warm patch."""
    for y in range(int(cy - r), int(cy + r) + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            if box and not (box[0] <= x <= box[2] and box[1] <= y <= box[3]):
                continue
            d = math.hypot(x - cx, (y - cy) * 0.8) / r
            n = noise(x / 3.6, y / 13.0, seed) * 0.95 - 0.12
            p = c.get(x, y)
            if p[3] == 0 or p == rgb(K):
                continue
            if d + n < 0.62:
                c.dot(x, y, mix(p, R6, t))
            elif d + n < 0.95:
                c.dot(x, y, mix(p, R5, t * 0.62))


def plates(c, pts, cols, seed):
    """An iron wall: a filled shape with patches of rust and paler metal."""
    m = Image.new("1", (W, H), 0)
    ImageDraw.Draw(m).polygon([(int(x), int(y)) for x, y in pts], fill=1)
    mp = m.load()
    b = m.getbbox()
    a, light, rust, rust_l = cols
    for y in range(b[1], b[3]):
        for x in range(b[0], b[2]):
            if mp[x, y]:
                n = noise(x / 13.0, y / 26.0, seed)
                q = noise(x / 6.0, y / 24.0, seed + 40)
                c.dot(x, y, rust_l if q > 0.84 else (rust if q > 0.70 else (light if n > 0.58 else a)))


def studs(c, x0, x1, base, step=8, col=S2):
    x = x0
    while x <= x1:
        y = wall_y(x, base)
        c.rect(x, y, x + 1, y + 1, col)
        c.dot(x + 1, y + 1, K)
        x += step


def post(c, x0, x1, top, foot, tone=(V4, S1, V1)):
    a, l, d = tone
    c.box(x0, top, x1, foot, a, K)
    c.v_(x1 - 1, top + 1, foot - 1, l)
    c.v_(x0 + 1, top + 1, foot - 1, S2)
    if x1 - x0 > 7:
        c.v_(x1 - 2, top + 1, foot - 1, l)
        c.rect(x0 + 2, top + 1, x0 + 4, foot - 1, d)
    c.mottle((x0 + 1, top + 1, x1 - 1, foot - 1), {a: V3}, 5, 0.45, x0, 0.5)
    for y in (top + 16, int(top + (foot - top) * 0.62)):
        c.h_(x0, x1, y, K)
        c.h_(x0 + 1, x1 - 1, y + 1, S1)


def brace(c, x0, y0, x1, y1, w, seed):
    """A slanting beam from the head of a post to the ceiling."""
    c.poly([(x0, y0), (x1, y1), (x1 + w * 0.75, y1 + w * 0.55), (x0 + w, y0)], R2, K)
    n = int(math.hypot(x1 - x0, y1 - y0))
    for k in range(n):
        t = k / n
        x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
        for j in range(1, int(w * 0.8)):
            p = c.get(x + j, y + j * 0.3)
            if p == rgb(R2):
                q = noise(k / 9.0, j / 3.0, seed)
                c.dot(x + j, y + j * 0.3, R5 if q + (1 - t) * 0.5 > 0.86 else (R3 if q > 0.5 else (V3 if j < 2 else R1)))
    for t in (0.3, 0.66):
        x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
        c.line([(x, y), (x + w * 0.8, y + w * 0.3)], K)


def cat_door(c, x0, x1, y0, yl, yr, big):
    """An arched iron door with a cat's face on it, seen aslant: yl and yr are its two bottom corners."""
    w = x1 - x0
    r = w / 2.0
    drop = (yl - yr) * 0.45

    def shape(i):
        pts = []
        for k in range(13):
            a = math.pi - math.pi * k / 12
            x = (x0 + x1) / 2.0 + math.cos(a) * (r - i)
            y = y0 + r * 0.95 - math.sin(a) * (r * 0.95 - i) + drop * (0.5 - (x - x0) / w)
            pts.append((x, y))
        return [(x0 + i, yl - i * 0.4)] + pts + [(x1 - i, yr - i * 0.4)]
    c.poly(shape(0), S1, K)
    c.line(shape(1)[1:-1], R6 if big != 0 else S3)
    c.line([shape(1)[-1], shape(1)[-2]], S3)
    c.line([shape(1)[0], shape(1)[1]], R5)
    b = 5 if big == 2 else (4 if big == 1 else 3)
    c.poly(shape(b), V3, K)
    m = shape(b)
    c.mottle((int(x0 + b), int(y0), int(x1 - b), int(yl)), {V3: V2}, 7, 0.45, int(x0), 0.8)
    f = {2: 1.0, 1: 0.72, 0: 0.5}[big]
    cx, cy = (x0 + x1) / 2.0 - 1, y0 + r * 0.95 + 16 * f
    face = [(-6, -7), (-3, -4), (3, -4), (6, -8), (7, 0), (6, 6), (2, 9), (-3, 9), (-7, 5), (-7, -1)]
    c.poly([(cx + a * f, cy + d * f) for a, d in face], R5 if big else V4, K)
    if big:
        c.dots([(cx - 3 * f, cy), (cx + 3 * f, cy - 1), (cx, cy + 3 * f), (cx - 1, cy + 4 * f), (cx + 1, cy + 4 * f)], V1)
        if big == 2:
            c.dots([(cx - 3, cy + 1), (cx + 3, cy)], V1)
    # the handle and the plate at the foot
    hx, hy = x1 - b - 4 * f, cy + 22 * f
    c.box(hx - 2 * f, hy - 6 * f, hx + 2 * f, hy + 6 * f, R5, K)
    c.v_(hx, hy - 2 * f, hy + 2 * f, K)
    ky = yl - (yl - y0) * 0.22
    c.line([(x0 + b, ky), (x1 - b, ky - (yl - yr) * 0.8)], K, 2)
    c.line([(x0 + b, ky - 1), (x1 - b, ky - 1 - (yl - yr) * 0.8)], R5 if big else S1)
    c.line([(x0 + b + 5 * f, y0 + r + 26 * f), (x0 + b + 5 * f, ky - 8 * f)], R2)


def hall_lamp(c, x, y, f, side=-1):
    """An old carriage lamp on a bracket. x: its middle, y: its foot, f: its size."""
    w, h = 8 * f, 14 * f
    c.line([(x + side * 13 * f, y + 9 * f), (x + side * 13 * f, y - 1), (x, y + 4 * f), (x, y)], K, max(2, int(5 * f)))
    c.line([(x + side * 13 * f, y + 9 * f), (x + side * 13 * f, y - 1), (x, y + 4 * f), (x, y)], S1, max(1, int(3 * f)))
    c.box(x - w + 1, y - h, x + w - 1, y, "e9bd4f", K)
    c.rect(x - w * 0.55, y - h + 1, x + w * 0.55, y - 1, "fbe06a")
    c.rect(x - w * 0.28, y - h * 0.75, x + w * 0.28, y - h * 0.2, "fdf6b4")
    for q in (-0.62, 0.62):
        c.v_(int(x + w * q), y - h, y, "7d6632")
    c.h_(x - w, x + w, y, S2)
    c.h_(x - w, x + w, y + 1, K)
    c.poly([(x - w - 3 * f, y - h), (x - 3 * f, y - h - 8 * f), (x + 3 * f, y - h - 8 * f), (x + w + 3 * f, y - h)], S1, K)
    c.line([(x - w - 1 * f, y - h - 1), (x - 3 * f, y - h - 7 * f)], S3)
    c.box(x - 2 * f, y - h - 12 * f, x + 2 * f, y - h - 7 * f, S2, K)


PIPE = [K, V5, S3, S4, S3, S2, S1, V4, R5, K]
PIPE_S = [K, S2, S4, S3, S1, R4, K]
PIPE_XS = [K, S3, S2, R4, K]


def collar(c, x0, y0, x1, y1):
    c.box(x0, y0, x1, y1, S2, K)
    if x1 - x0 > y1 - y0:
        c.h_(x0 + 1, x0 + (x1 - x0) // 2, y0 + 1, S4)
    else:
        c.v_(x0 + 1, y0 + 1, y0 + (y1 - y0) // 2, S4)


def side_wall():
    """The left wall in depth, without its pipes: posts, iron plates, doors and lamps."""
    c = Cv(W, H)
    # the plates between the posts
    base = lambda x: VY + 1.018 * (VX - x)
    c.poly([(0, 62), (24, 75), (24, 360), (0, 360)], V2)
    plates(c, [(0, 60), (24, 76), (24, 361), (0, 385)], (V2, V3, R1, R2), 3)
    plates(c, [(39, 74), (88, 92), (88, base(88)), (39, base(39))], (V4, S1, R3, R4), 5)
    plates(c, [(109, 82), (141, 94), (141, base(141)), (109, base(109))], (V4, S1, R3, R4), 6)
    plates(c, [(154, 84), (170, 92), (170, base(170)), (154, base(154))], (V3, V4, R2, R3), 7)
    c.shade([(38, 60), (90, 60), (90, 118), (38, 100)], V1, 0.55)
    c.shade([(108, 60), (142, 60), (142, 112), (108, 100)], V1, 0.55)
    c.shade([(152, 60), (170, 60), (170, 110), (152, 104)], V1, 0.5)
    # dark gaps where each post throws its shadow
    for (a, b) in ((88, 100), (141, 149), (170, 173)):
        c.poly([(a, 40), (b, 40), (b, base(b)), (a, base(a))], K)
    c.poly([(8, 100), (24, 100), (24, 360), (8, 360)], K)
    for x0, x1 in ((40, 87), (110, 140), (155, 169)):
        for b in (112, 197, 206):
            c.line([(x0, wall_y(x0, b + 4)), (x1, wall_y(x1, b + 4))], K) if b != 206 else None
            studs(c, x0 + 2, x1 - 2, b, 8 if x0 < 100 else 6, S2 if b == 112 else (R5 if x0 < 150 else S1))
        for y in range(120, int(base(x1)) - 6, 15 if x0 < 100 else 12):
            c.rect(x1 - 2, y, x1 - 1, y + 1, S2 if x0 < 100 else S1)
            c.dot(x1 - 1, y + 1, K)
        x = (x0 + x1) // 2 + (3 if x0 < 100 else 0)
        c.v_(x, wall_y(x, 116), wall_y(x, 200), K)
        c.v_(x + 1, wall_y(x, 118), wall_y(x, 200), S1)
        c.crack(x - 9, wall_y(x, 78) + 10, 34 if x0 < 100 else 18, K, 0.15, 1, x0, 1)
    warm(c, 50, 214, 40, 31, 0.60, (39, 170, 87, 300))
    warm(c, 116, 178, 30, 32, 0.55, (109, 145, 140, 240))
    warm(c, 160, 158, 20, 33, 0.50, (154, 130, 169, 200))
    cat_door(c, 47, 79, 226, 329, 304, 2)
    cat_door(c, 111, 132, 193, 268, 249, 1)
    cat_door(c, 153, 165, 174, 222, 211, 0)
    # the posts, near to far
    post(c, 172, 176, 72, 211)
    post(c, 148, 154, 94, 236)
    post(c, 99, 109, 92, 280)
    post(c, 24, 40, 91, 346)
    c.mottle((26, 180, 39, 270), {V4: R5, V3: R4, S1: R6, V1: R4}, 9, 0.62, 12, 0.7)
    c.mottle((25, 290, 39, 340), {V4: R1, V3: R1}, 8, 0.5, 13, 0.7)
    c.mottle((100, 160, 108, 222), {V4: R5, V3: R4, S1: R6}, 8, 0.62, 14, 0.7)
    c.mottle((149, 136, 153, 186), {V4: R5, V3: R4, S1: R6}, 7, 0.62, 15, 0.7)
    for (x0, x1, y, h) in ((11, 44, 340, 16), (90, 111, 271, 14), (140, 155, 229, 11), (168, 177, 206, 7)):
        c.poly([(x0, y + h), (x0 + 6, y + h * 0.3), (x1 - 6, y), (x1, y), (x1, y + h * 0.55), (x1 - 6, y + h)], V4, K)
        c.line([(x1 - 6, y + h - 1), (x1 - 6, y + 2), (x1 - 1, y + 1)], S2)
        c.line([(x0 + 6, y + h * 0.3 + 1), (x1 - 6, y + 1)], S1)
    brace(c, 30, 91, 101, 3, 12, 1)
    brace(c, 102, 93, 140, 47, 8, 2)
    brace(c, 149, 95, 174, 64, 6, 3)
    for x, y in ((24, 30), (99, 45), (147, 60)):
        c.v_(x, y, y + 62, V1)
    hall_lamp(c, 46, 231, 1.0)
    hall_lamp(c, 114, 192, 0.72)
    hall_lamp(c, 159, 166, 0.5)
    return c


def ceiling(c, night):
    """Beams, and the hole the light falls through."""
    c.poly([(108, 0), (532, 0), (532, 5), (108, 5)], V1)
    c.mottle((108, 0, 532, 4), {V1: R2}, 12, 0.36, 4, 4)
    c.h_(106, 534, 5, K)
    for m in (0, 1):
        X = (lambda v: v) if m == 0 else (lambda v: 640 - v)
        c.poly([(X(125), 14), (X(150), 6), (X(238), 6), (X(254), 33), (X(180), 33), (X(140), 22)], V1)
        c.poly([(X(170), 20), (X(218), 20), (X(224), 28), (X(254), 28), (X(254), 33), (X(180), 32)], V2)
        c.line([(X(146), 14), (X(168), 20), (X(218), 20), (X(224), 28), (X(250), 28)], K)
        c.line([(X(168), 19), (X(218), 19)], V5)
        for k in range(9):
            x, y = X(176 + k * 4), 7 + k * 3
            c.rect(x, y, x + 1, y, V3)
            c.rect(x + 7, y - 1, x + 8, y - 1, V3)
        c.poly([(X(236), 6), (X(250), 6), (X(262), 34), (X(253), 34)], V3, K)
        c.poly([(X(249), 6), (X(254), 6), (X(264), 34), (X(260), 34)], S4 if not night else S2, K)
        c.poly([(X(190), 9), (X(234), 9), (X(240), 17), (X(196), 17)], V2)
        c.mottle((min(X(150), X(254)), 6, max(X(150), X(254)), 33), {V1: V2, V2: R1}, 14, 0.30, 9 + m, 2)
    sky = "bdf0fb" if not night else "1c2f58"
    c.poly([(254, 6), (386, 6), (374, 30), (264, 30)], sky)
    if night:
        for x, y in ((268, 9), (281, 14), (292, 8), (306, 12), (322, 15), (338, 9), (352, 12), (366, 8), (300, 17), (330, 18)):
            c.dot(x, y, "e8f0ff" if x % 3 else "9db4e0")
        c.ell(341, 9, 349, 17, "f3f0d8")
        c.ell(344, 8, 351, 15, sky)
    # broken roof plates hanging into the hole
    a, b, d = (S3, S4, S2) if not night else (V5, S2, V4)
    c.poly([(262, 19), (283, 13), (281, 20), (276, 28), (264, 32)], a, K)
    c.poly([(277, 20), (294, 19), (291, 30), (270, 31)], b, K)
    c.poly([(294, 21), (346, 20), (350, 30), (292, 30)], S5 if not night else S2, K)
    c.poly([(346, 19), (362, 19), (364, 28), (350, 28)], "977f6b" if not night else R3, K)
    c.poly([(329, 18), (334, 17), (338, 25), (336, 30), (332, 26)], b, K)
    c.poly([(347, 12), (372, 6), (366, 11), (348, 14)], b, K)
    c.poly([(307, 5), (323, 5), (320, 9), (315, 10), (310, 9)], V3, K)
    # beams across, over the wall
    c.rect(106, 33, 534, 43, K)
    for y0, y1, x0 in ((43, 47, 142), (61, 64, 176)):
        c.rect(x0, y0, 640 - x0, y1, V2)
        c.mottle((x0, y0, 640 - x0, y1), {V2: R2}, 10, 0.34, y0, 5)
        c.h_(x0, 640 - x0, y0 - 1, V3)
        c.h_(x0, 640 - x0, y1 + 1, K)
    c.h_(212, 428, 38, V3)
    c.poly([(176, 48), (464, 48), (452, 53), (188, 53)], V1)
    for x in (224, 285, 326, 404, 428):
        c.v_(x, 43, 47, K)


def back_wall(c, night):
    c.rect(176, 64, 464, 210, V2)
    c.mottle((176, 64, 464, 210), {V2: V1}, 12, 0.36, 41, 1.3)
    c.mottle((176, 64, 464, 210), {V2: V3}, 14, 0.34, 42, 1.3)
    c.mottle((176, 100, 464, 200), {V3: R1, V2: R1}, 17, 0.36, 46, 1.1)
    c.rect(176, 64, 464, 74, K)
    for m in (0, 1):
        X = (lambda v: v) if m == 0 else (lambda v: 640 - v)
        for y in (109, 147, 181):
            c.h_(X(177), X(246), y, K)
            c.h_(X(177), X(246), y + 1, V4)
            for k in range(9):
                for dy in (-4, 3):
                    c.rect(X(180 + k * 8), y + dy, X(180 + k * 8), y + dy + 1, S1)
        c.v_(X(210), 82, 147, K)
        c.v_(X(211), 82, 147, V4)
        c.v_(X(229), 147, 209, K)
        c.v_(X(228), 147, 209, V4)
        for y in range(84, 206, 7):
            if y not in (105, 112, 147, 182):
                c.rect(X(206), y, X(206), y + 1, S1)
                c.rect(X(214), y, X(214), y + 1, S1)
        c.line([(X(180), 84), (X(200), 65)], V3, 2)
    c.crack(230, 78, 22, K, 0.1, 1, 3, 1)
    c.crack(190, 92, 18, K, 0.1, 1, 4, 1)
    c.crack(398, 92, 22, K, 0.6, 0.8, 5, 1)
    c.crack(407, 118, 20, K, 0, 1, 6, 0)
    # the middle bay, of concrete, and its two piers
    c.rect(246, 34, 394, 210, V5)
    c.mottle((246, 34, 394, 210), {V5: "384451"}, 10, 0.42, 51, 2.0)
    for y in (43, 48, 64):
        c.h_(250, 390, y, S1 if y != 64 else K)
    c.h_(260, 380, 53, S1)
    c.rect(246, 54, 394, 62, "2a3942")
    c.rect(246, 65, 394, 72, "31424c")
    for x, y0, y1 in ((274, 35, 47), (326, 35, 47), (316, 48, 53)):
        c.v_(x, y0, y1, V4)
    c.rect(259, 178, 381, 209, "384451")
    c.h_(259, 381, 178, S1)
    for x in (281, 300, 326, 350, 368):
        c.crack(x, 182, 16, V3, 0.1, 1, x, 0)
    for m in (0, 1):
        X = (lambda v: v) if m == 0 else (lambda v: 640 - v)
        a, b = sorted((X(246), X(259)))
        c.box(a, 64, b, 208, S1, V3)
        c.v_(X(248), 66, 206, S2)
        c.v_(X(257), 66, 206, V4)
        c.v_(X(254), 80, 130, V5)
        c.v_(X(252), 120, 190, V5)
        c.poly([(X(249), 106), (X(251), 104), (X(253), 118), (X(251), 122)], R4)
        c.v_(X(250), 150, 172, R3)
        a, b = sorted((X(242), X(262)))
        c.box(a, 206, b, 212, S2, V3)
        c.h_(a + 1, b - 1, 207, S3)
    cat_door(c, 192, 226, 160, 208, 208, 0)


def mural(c, night):
    """The painted sky with its sun, for those who would not see it again."""
    x0, y0, x1, y1 = 260, 73, 380, 177
    m = Cv(W, H)
    m.rect(x0, y0, x1, y1, "598ea8")
    m.poly([(x0, y0), (x1, y0), (x1, 90), (x0 + 60, 82), (x0, 92)], "56769f")
    m.ell(268, 82, 372, 130, "598ea8")
    m.rect(x0, y0, x0 + 6, 125, "4d5a84")
    m.rect(x1 - 10, y0, x1, 122, "4d5a84")
    m.rect(x0 + 6, 84, x0 + 12, 120, "56769f")
    pale = "a9cdc8"
    for pts in ([(260, 73), (278, 73), (286, 78), (292, 82), (260, 83)], [(346, 91), (356, 86), (364, 79), (380, 79), (380, 91)],
                [(260, 96), (267, 100), (274, 106), (282, 111), (260, 111)], [(349, 109), (358, 104), (366, 101), (380, 96), (380, 109)],
                [(349, 128), (360, 122), (368, 117), (380, 116), (380, 128)], [(260, 133), (268, 136), (274, 142), (286, 147), (260, 146)],
                [(260, 152), (268, 154), (276, 162), (288, 167), (302, 169), (318, 169), (334, 166), (346, 161), (358, 157), (368, 149), (380, 147), (380, 160),
                 (366, 166), (352, 171), (336, 174), (300, 174), (280, 171), (268, 165), (260, 162)]):
        m.poly(pts, pale)
    m.poly([(260, 163), (268, 166), (280, 172), (300, 175), (336, 175), (352, 172), (366, 167), (380, 161), (380, 177), (260, 177)], "56769f")
    cx, cy = 320, 117
    for k in range(16):                                  # the rays, long and short, each a little bent
        a = math.radians(k * 22.5 - 90)
        L = 36 if k % 2 == 0 else 32
        b = math.radians(11)
        m.poly([(cx + math.cos(a - b) * 20, cy + math.sin(a - b) * 20), (cx + math.cos(a + 0.05) * L, cy + math.sin(a + 0.05) * L), (cx + math.cos(a + b) * 20, cy + math.sin(a + b) * 20)], "c98a42")
    m.ell(cx - 21, cy - 21, cx + 21, cy + 21, "c98a42")
    m.line(arc(cx, cy, 21, 0, 360, 60), "a8683a")
    m.ell(cx - 18, cy - 19, cx + 18, cy + 17, "dcbc52")
    r = random.Random(3)
    for k in range(60):                                  # paint that has fallen away
        x, y = r.randint(x0, x1), r.randint(y0, y1)
        if noise(x / 9.0, y / 9.0, 61) > 0.7:
            m.rect(x, y, x + r.randint(0, 2), y + r.randint(0, 1), "7a939c")
    if night:
        m.shade([(x0, y0), (x1 + 1, y0), (x1 + 1, y1 + 1), (x0, y1 + 1)], "141a38", 0.45)
    c.shade([(262, 73), (378, 73), (381, 90), (381, 73), (259, 73)], "a8dcd2", 0.0)
    c.blit(m, 0, 0)
    c.d.rectangle((x0 - 1, y0 - 1, x1 + 1, y1 + 1), outline=rgb(V4))


ROWS = (210, 221, 233, 249, 272, 301, 336, 382)


def ground(c, night):
    r = random.Random(8)
    ks = (-1.018, -0.90, -0.80, -0.70)
    for m in (0, 1):
        X = (lambda v: v) if m == 0 else (lambda v: 640 - v)
        c.poly([(X(floor_x(-1.03, 210)), 210), (X(floor_x(-0.6, 210)), 210), (X(floor_x(-0.6, 361)), 361), (X(floor_x(-1.03, 361)), 361)], V4)
        for j, (y0, y1) in enumerate(zip(ROWS, ROWS[1:])):
            for i, (k0, k1) in enumerate(zip(ks, ks[1:])):
                col = r.choice((V4, V4, "3a4553", V3, V5))
                c.poly([(X(floor_x(k0, y0)), y0), (X(floor_x(k1, y0)), y0), (X(floor_x(k1, y1)), y1), (X(floor_x(k0, y1)), y1)], col)
                if r.random() < 0.6:
                    yy = y0 + (y1 - y0) * r.uniform(0.2, 0.6)
                    c.poly([(X(floor_x(k0 + 0.02, yy)), yy), (X(floor_x(k1, yy)), yy), (X(floor_x(k1, y1)), y1)], mix(col, S1, 0.4))
        for (cx, cy, rx, ry) in ((90, 320, 38, 14), (142, 263, 27, 10), (177, 227, 19, 7)):
            c.pool(X(cx), cy, rx, ry, "a8683a", 0.56)
        for y0, y1 in zip(ROWS, ROWS[1:]):
            c.line([(X(floor_x(-1.03, y0)), y0), (X(floor_x(-0.6, y0)), y0)], V1)
            c.line([(X(floor_x(-1.03, y0)), y0 + 1), (X(floor_x(-0.6, y0)), y0 + 1)], S1)
        for k in ks:
            c.line([(X(floor_x(k, 210)), 210), (X(floor_x(k, 361)), 361)], V1)
        c.crack(X(100), 306, 18, V1, 0.6 if m == 0 else -0.6, 1, 5 + m, 1)
    # the grass
    edge = lambda y: floor_x(-0.715, y)
    for y in range(224, 360):
        for x in range(int(edge(y)) - 5, int(640 - edge(y)) + 6):
            e = edge(y) + (noise(y / 1.5, 3, 5 if x < 320 else 6) - 0.5) * 6
            if not e < x < 640 - e:
                continue
            q = ((x - 317) / 113.0) ** 2 + ((y - 278) / 33.0) ** 2
            q += (noise(x / 1.6, y / 5.0, 9) - 0.5) * 0.16
            near = min(x - e, 640 - e - x)
            if q < 0.86:
                col = G4
            elif q < 1.08:
                col = G3
            elif y < 262 and abs(x - 320) < (y - 34) * 0.52 + 14:
                col = G2 if y > 240 else ("5c8f6c" if noise(x / 5.0, y / 2.0, 12) > 0.45 else "457a66")
            elif near < 14 and noise(x / 6.0, y / 5.0, 13) > 0.42:
                col = G0
            else:
                col = G1
            c.dot(x, y, col)
    for y in range(224, 360, 3):                         # its ragged edge
        for m in (0, 1):
            x = edge(y) if m == 0 else 640 - edge(y)
            c.line([(x, y), (x + r.randint(-4, 1) * (1 if m == 0 else -1), y - 3)], G0 if y > 262 else G1)
    for k in range(260):                                 # blades where one green meets another
        a = r.uniform(0, math.tau)
        for rr, col in ((1.0, G3), (0.92, G4)):
            x, y = 317 + math.cos(a) * 113 * rr, 278 + math.sin(a) * 33 * rr
            if y > 226:
                c.line([(x, y + 2), (x, y - r.randint(1, 3))], col)
    shadow(c)
    for (x, y, col) in ((188, 283, G3), (202, 303, G3), (238, 272, G2), (252, 289, G2), (229, 333, G3), (290, 332, G3), (301, 253, G3), (264, 279, G3), (438, 267, G3), (446, 282, G3), (346, 325, G3),
                        (409, 286, G2), (372, 256, G2), (330, 349, G3), (266, 319, G3), (415, 331, G3), (367, 320, G1), (459, 303, G3), (207, 253, "6fa07c"), (420, 252, "6fa07c")):
        for d, h in ((-4, 2), (-2, 5), (0, 3), (2, 6), (4, 3)):
            c.line([(x + d * 0.6, y), (x + d, y - h)], col)
    if night:
        c.shade([(floor_x(-0.74, 224), 224), (640 - floor_x(-0.74, 224), 224), (640 - floor_x(-0.74, 360), 360), (floor_x(-0.74, 360), 360)], "0c1838", 0.34)


def shadow(c):
    """The tree's shade: a ring of dark leaves round its foot."""
    c.ell(294, 264, 338, 281, G1)
    for k in range(19):
        a = math.radians(k * 360 / 19 + 6)
        for t, L, w in ((0.30, 0.42, 2.6), (0.60, 0.42 + 0.06 * (k % 3), 3.7)):
            cx, cy = 316 + math.cos(a) * 62 * t, 272 + math.sin(a) * 23 * t
            ex, ey = 316 + math.cos(a) * 62 * (t + L), 272 + math.sin(a) * 23 * (t + L)
            n = 14
            for j in range(n):
                q = j / n
                rr = w * math.sin(q * math.pi) ** 0.6 * (1.4 if q > 0.5 else 0.9)
                x, y = cx + (ex - cx) * q, cy + (ey - cy) * q
                c.d.ellipse((x - rr * 1.3, y - rr * 0.55, x + rr * 1.3, y + rr * 0.55), fill=rgb(G1))


def shaft(c, night):
    """The light that falls through the roof."""
    t, col = (0.30, "a8dcd2") if not night else (0.13, "8fb4e8")
    outer = [(253, 34), (373, 34), (424, 262), (192, 262)]
    keep = Image.new("RGBA", (1, 1))
    c.shade([(262, 34), (378, 34), (448, 262), (192, 262)], col, t)
    c.shade([(262, 34), (277, 34), (262, 75), (247, 90)], col, 0.10)
    c.shade([(378, 34), (363, 34), (378, 75), (393, 90)], col, 0.10)


def stone_bed(c, x0, x1, y0, y1, h, slant):
    """A bed of dressed stone with earth in it. slant: how far its top leans away on the outer side."""
    a, l, d, dd = S3, S4, S1, V4
    sl, sr = (slant, 2) if slant > 0 else (2, -slant)
    top = [(x0 + sl, y0), (x1 - sr, y0), (x1, y1), (x0, y1)]
    c.poly([(x0, y1), (x1, y1), (x1 - 1, y1 + h), (x0 + 1, y1 + h)], d, K)
    c.mottle((x0 + 1, y1 + 1, x1 - 1, y1 + h - 1), {d: dd}, 6, 0.45, x0, 2)
    for x in range(x0 + 14, x1 - 4, 21):
        c.v_(x, y1 + 1, y1 + h - 1, V3)
    c.poly(top, a, K)
    q = 8 if y1 - y0 > 25 else 5
    c.line([(x0 + sl + 1, y0 + 1), (x1 - sr - 1, y0 + 1)], l)
    c.line([(x0 + 1, y1 - 1), (x1 - 1, y1 - 1)], l)
    c.line([(x0 + sl, y0 + 1), (x0 + 1, y1 - 1)], l)
    fl, fr = sl * 0.75, sr * 0.75
    soil = [(x0 + sl + q, y0 + q * 0.8), (x1 - sr - q, y0 + q * 0.8), (x1 - q - 1, y1 - q * 0.75), (x0 + q + 2, y1 - q * 0.75)]
    c.poly(soil, "3a2426", K)
    c.mottle((x0, y0, x1, y1), {"3a2426": R2}, 6, 0.50, x0 + 3, 3)
    c.mottle((x0, y0, x1, y1), {R2: R3}, 5, 0.28, x0 + 5, 3)
    c.line([(soil[0][0], soil[0][1] + 1), (soil[1][0], soil[1][1] + 1)], "1f1620")
    for x in range(x0 + 20, x1 - 8, 26):
        c.v_(x + 3, y0 + 1, y0 + int(q * 0.8) - 1, d)
        c.v_(x, y1 - int(q * 0.7), y1 - 1, d)
    c.poly([(x0 + sl + 3, y0 + 2), (x0 + sl + 10, y0 + 2), (x0 + sl + 8, y0 + 4)], R4)


def pipes(c):
    # the left wall
    tube(c, [(50, 70), (68, 70)] + arc(68, 81, 11, 270, 360) + [(79, 81), (79, 164)] + arc(71, 164, 7, 0, 90)[:6], PIPE)
    collar(c, 72, 80, 85, 84)
    collar(c, 72, 96, 85, 100)
    collar(c, 72, 122, 85, 126)
    collar(c, 72, 139, 85, 143)
    collar(c, 64, 62, 68, 78)
    tube(c, [(84, 134), (92, 134)], PIPE_S)
    c.poly([(66, 160), (72, 158), (80, 166), (74, 172), (68, 170)], R3, K)
    tube(c, [(131, 64), (131, 104)] + arc(123, 106, 8, 0, 90) + [(109, 116)], PIPE_S)
    collar(c, 127, 92, 136, 96)
    collar(c, 118, 109, 121, 120)
    tube(c, [(109, 134), (142, 127)], PIPE_S)
    tube(c, [(166, 80), (166, 132)] + arc(161, 133, 5, 0, 90) + [(154, 141)], PIPE_XS)
    collar(c, 162, 124, 169, 127)
    tube(c, [(0, 236), (12, 234)], PIPE)
    c.ell(8, 228, 18, 240, S2, K)
    tube(c, [(170, 87), (212, 87)] + arc(212, 81, 6, 90, 0) + [(218, 65)], PIPE_S)
    collar(c, 197, 82, 200, 92)
    # the back wall, right of the painting
    tube(c, [(385, 76), (410, 76)] + arc(410, 82, 6, 270, 360) + [(416, 82), (416, 108)] + arc(424, 109, 8, 180, 90) + [(464, 117)], PIPE_S)
    collar(c, 394, 70, 398, 82)
    collar(c, 411, 91, 421, 94)
    tube(c, [(381, 130), (428, 130)] + arc(430, 122, 8, 90, 0) + [(438, 66)], PIPE_S)
    collar(c, 377, 126, 382, 137)
    collar(c, 408, 125, 411, 136)
    tube(c, [(464, 133), (456, 133)] + arc(456, 139, 6, 270, 180) + [(450, 139), (450, 182)] + arc(444, 182, 6, 0, 90) + [(404, 188)] + arc(402, 180, 8, 90, 180) + [(394, 168)] + arc(388, 166, 6, 0, -90) + [(384, 160)], PIPE_S)
    collar(c, 446, 137, 455, 140)
    collar(c, 446, 171, 455, 174)
    collar(c, 408, 183, 411, 194)
    tube(c, [(432, 193), (432, 208)], PIPE_XS)
    # the right wall
    tube(c, [(590, 70), (572, 70)] + arc(572, 81, 11, 270, 180) + [(561, 81), (561, 128)] + arc(553, 129, 8, 0, 90) + [(540, 137)], PIPE)
    collar(c, 554, 84, 567, 88)
    collar(c, 554, 112, 567, 116)
    collar(c, 574, 62, 578, 78)
    tube(c, [(541, 130), (640, 164)], [K, V5, S3, S4, S3, S3, S2, S2, S1, V4, R4, R5, R5, K])
    for x in (566, 602, 628):
        y = 130 + (x - 541) * 34 // 99
        collar(c, x, y - 9, x + 4, y + 10)
    tube(c, [(509, 64), (509, 118)] + arc(517, 118, 8, 180, 90) + [(531, 126)], PIPE_S)
    collar(c, 505, 88, 514, 92)
    tube(c, [(498, 138), (531, 146)], PIPE_S)


SUN = (320, 108)


def roof_lamps(c, night, lit):
    """The hole in the roof is shut with old grow lamps: weak and cold until the sun has its core."""
    c.poly([(252, 5), (388, 5), (375, 33), (263, 33)], STDD, K)
    r = random.Random(5)
    for j, (y0, y1) in enumerate(((7, 13), (15, 22), (24, 31))):
        for k in range(6):
            q0, q1 = 254 + j * 4 + 3, 386 - j * 4 - 3
            a = q0 + (q1 - q0) * k / 6
            dead = r.random() < 0.34 and not lit
            if lit:
                col, hi = ("ffe9a8", "fffbe0") if not night else ("8a6234", "b98a4a")
                if (k + j) % 5 == 0:
                    col = "f8cf78" if not night else "6b4a2c"
            else:
                col, hi = ("bfe6ea", "f0ffff") if not night else ("2c4a6a", "4a739a")
                if dead:
                    col, hi = "2a3440", "46545f"
            c.poly([(a + 1, y0), (a + (q1 - q0) / 6 - 2, y0), (a + (q1 - q0) / 6 - 2, y1), (a + 1, y1)], col)
            c.h_(a + 2, a + (q1 - q0) / 6 - 3, y0, hi)
            if dead:
                c.line([(a + 4, y0 + 1), (a + 9, y1 - 1)], "151b24")


def machine_sun(c, night, lit):
    """The sun of the garden: a globe in a ring of steel, hung before the sky somebody painted.
    Without its core only an ember glows in it. By night it sinks to an evening red."""
    cx, cy = SUN
    if lit:
        for r, t in ((58, 0.16), (48, 0.22), (39, 0.30)):
            c.pool(cx, cy, r, r, "ffe08a" if not night else "d8743a", t if not night else t * 0.8)
        for a in range(0, 360, 30):                      # its rays were painted on the wall; now they are lit
            t = math.radians(a)
            n = 45 if a % 60 else 50
            c.poly([(cx + math.cos(t - 0.10) * 31, cy + math.sin(t - 0.10) * 31), (cx + math.cos(t) * n, cy + math.sin(t) * n), (cx + math.cos(t + 0.10) * 31, cy + math.sin(t + 0.10) * 31)], "f2b84a" if not night else "8f4e34")
    c.ell(cx - 31, cy - 31, cx + 31, cy + 31, STD, K)
    c.line(arc(cx, cy, 30, 150, 320, 40), STLL if not night else ST)
    c.line(arc(cx, cy, 29, 150, 320, 40), STL if not night else ST)
    tones = ((AMD, AM, "ffd45e", AML, "ffffff") if not night else ("5c2f22", "a8542c", "cf7a34", "e8a04a", "f6c878")) if lit else (("2a1f22", "33262a", "3d2c2c", "57382c", "8a5230") if not night else ("1c161c", "241b22", "2c2126", "432a26", "7a4428"))
    c.ell(cx - 26, cy - 26, cx + 26, cy + 26, tones[0], K)
    c.ell(cx - 24, cy - 24, cx + 24, cy + 24, tones[1])
    c.ell(cx - 19, cy - 20, cx + 19, cy + 18, tones[2])
    if lit:
        c.ell(cx - 14, cy - 15, cx + 12, cy + 11, tones[3])
        c.ell(cx - 9, cy - 10, cx + 5, cy + 4, tones[4])
    else:                                                # the empty place for the core, and one ember in it
        c.ell(cx - 9, cy - 9, cx + 9, cy + 9, "0e0c12", K)
        c.line(arc(cx, cy, 9, 0, 360, 40), ST)
        c.ell(cx - 3, cy + 1, cx + 3, cy + 5, tones[3])
        c.rect(cx - 1, cy + 2, cx + 1, cy + 3, tones[4])
        for s in (-1, 1):
            c.rect(cx + s * 8 - 1, cy - 2, cx + s * 8 + 1, cy + 2, STL)
        c.line(arc(cx, cy, 22, 200, 260, 14), "7d6a62")
        c.line(arc(cx, cy, 21, 205, 250, 14), "5f4e4a")
        c.crack(cx + 6, cy - 21, 13, "0e0c12", 0.6, 1, 3, 1)
    for a in range(15, 375, 45):
        t = math.radians(a)
        x, y = cx + math.cos(t) * 28.5, cy + math.sin(t) * 28.5
        c.box(x - 2, y - 2, x + 2, y + 2, ST, K)
        c.dot(x, y, CY if lit else ("ff5a3a" if a == 15 else STDD))
    for s in (-1, 1):                                    # the arms it hangs by
        arm = [(cx + s * 32, cy - 6), (cx + s * 47, cy - 18), (cx + s * 58, cy - 18)]
        c.line(arm, K, 5)
        c.line(arm, ST, 3)
        c.line([(x, y - 1) for x, y in arm], STLL if not night else STL)


def paint(night=False, lit=False):
    c = Cv(W, H, K)
    c.poly([(108, 6), (532, 6), (464, 64), (176, 64)], K)
    ceiling(c, night)
    back_wall(c, night)
    side = side_wall()
    c.blit(side, 0, 0)
    c.blit(side, 0, 0, True)
    pipes(c)
    # the lamps stand before the pipes
    for m in (0, 1):
        X = (lambda v: v) if m == 0 else (lambda v: 639 - v)
        s = -1 if m == 0 else 1
        hall_lamp(c, X(46), 231, 1.0, s)
        hall_lamp(c, X(114), 192, 0.72, s)
        hall_lamp(c, X(159), 166, 0.5, s)
    ground(c, night)
    stone_bed(c, 198, 272, 217, 236, 11, 14)
    stone_bed(c, 368, 442, 217, 236, 11, -14)
    if lit and not night:                                # warmth falls where cold light fell
        c.shade([(262, 34), (378, 34), (456, 268), (184, 268)], "ffd884", 0.26)
        c.shade([(262, 34), (277, 34), (262, 75), (247, 90)], "ffd884", 0.10)
        c.shade([(378, 34), (363, 34), (378, 75), (393, 90)], "ffd884", 0.10)
    elif not lit:
        shaft(c, night)
    mural(c, night)
    stone_bed(c, 119, 247, 315, 361, 6, 30)
    stone_bed(c, 393, 521, 315, 361, 6, -30)
    if lit and not night:                                # the whole room is warmer for it
        for y in range(44, H):
            for x in range(W):
                p = c.p[x, y]
                k = min(1.0, max(0, sum(p[:3]) - 60) / 150.0)
                if k:
                    c.p[x, y] = mix(p, "ffdf96", k * (0.06 if math.hypot((x - 320) / 1.6, y - 200) > 128 else 0.13))
    if night:
        for y in range(H):
            for x in range(W):
                p = c.p[x, y]
                if p[2] >= p[0] - 12 or p[1] > p[0]:     # what the lamps don't warm goes blue
                    c.p[x, y] = mix(p, "0b1230", 0.38)
    if lit and night:                                    # the last light of its evening
        c.shade([(262, 34), (378, 34), (448, 262), (192, 262)], "d8743a", 0.10)
    roof_lamps(c, night, lit)
    machine_sun(c, night, lit)
    return c


BARK, BARK_L, BARK_D, BARK_DD = "5c3d2e", "8a5a38", "3f2a28", "2a1c22"


def blossom(c, x, y, r, seed):
    """An open flower, five petals; or a bud where r is small."""
    q = random.Random(seed)
    if r < 5:
        c.ell(x - r, y - r, x + r, y + r - 1, "b04a6a")
        c.ell(x - r + 1, y - r + 1, x + r - 1, y + r - 2, "f7a8c0")
        c.dots([(x - 1, y - 1), (x, y - 2)], "ffd3df")
        c.rect(x - 2, y + r - 1, x, y + r, "4c7a42")
        return
    a0 = q.uniform(0, math.tau)
    pet = [(x + math.cos(a0 + k * math.tau / 5) * r * 0.66, y + math.sin(a0 + k * math.tau / 5) * r * 0.60) for k in range(5)]
    s = r * 0.43
    for px, py in pet:
        c.ell(px - s - 1, py - s - 1, px + s + 1, py + s + 1, "8a3350")
    for px, py in pet:
        c.ell(px - s, py - s, px + s, py + s, "f7a8c0")
    for k, (px, py) in enumerate(pet):
        c.line([(x, y), (x + (px - x) * 1.2, y + (py - y) * 1.2)], "e8638c")
        c.dots([(px - 1, py - 1), (px, py - 1), (px - 1, py), (px + 1, py - 2)], "ffd3df")
        bx, by = (pet[k][0] + pet[(k + 1) % 5][0]) / 2, (pet[k][1] + pet[(k + 1) % 5][1]) / 2
        c.dot(bx + (bx - x) * 0.4, by + (by - y) * 0.4, "c44c74")
    c.rect(x - 1, y - 1, x + 1, y + 1, "e0a83c")
    c.dots([(x, y - 2), (x + 2, y + 1), (x - 2, y)], "e8638c")
    c.dot(x, y, "b0702c")


def tree(full=False):
    """The cherry tree, a picture of its own: the cat walks behind it. Its foot is at (76, 134).
    full: as it blooms under the sun, once that has its core."""
    c = Cv(150, 146)
    ox, oy = 240, 130
    limbs = [([(316, 222), (317, 204), (318, 192), (326, 181), (335, 169), (343, 157)], 8, 3), ([(326, 181), (327, 164), (327, 148)], 5, 3), ([(318, 197), (308, 185), (303, 181)], 6, 3),
             ([(305, 180), (300, 167), (296, 152)], 4, 3), ([(312, 226), (304, 211), (298, 198), (290, 187), (286, 176), (281, 165), (277, 160)], 9, 3),
             ([(297, 195), (285, 189), (272, 189), (262, 184)], 5, 3), ([(308, 222), (297, 213), (281, 211), (266, 207)], 7, 3), ([(290, 212), (281, 218)], 3, 2),
             ([(319, 226), (330, 214), (340, 205), (346, 194), (348, 184), (357, 171)], 8, 3), ([(343, 200), (355, 197), (363, 192)], 5, 3), ([(334, 211), (346, 216), (352, 219)], 4, 2),
             ([(333, 209), (333, 196)], 4, 3), ([(348, 186), (343, 180)], 3, 2), ([(286, 178), (290, 170)], 3, 2)]
    trunk = [(304, 220), (307, 230), (306, 246), (302, 256), (291, 262), (287, 265), (300, 264), (299, 271), (302, 273), (309, 266), (314, 266), (322, 268), (328, 273), (332, 272),
             (326, 264), (338, 266), (339, 264), (329, 258), (323, 248), (321, 234), (323, 222), (316, 212)]

    def limb(pts, a, b, col, dx=0, dy=0, thin=0):
        n = len(pts) - 1
        for i, (p, q) in enumerate(zip(pts, pts[1:])):
            m = max(2, int(math.hypot(q[0] - p[0], q[1] - p[1])))
            for k in range(m + 1):
                t = (i + k / m) / n
                w = (a + (b - a) * t) / 2.0 - thin
                if w <= 0:
                    continue
                x, y = p[0] + (q[0] - p[0]) * k / m - ox + dx, p[1] + (q[1] - p[1]) * k / m - oy + dy
                c.d.ellipse((x - w, y - w, x + w, y + w), fill=rgb(col))
    for pts, a, b in limbs:
        limb(pts, a * 0.78 + 2, b * 0.8 + 2, "120c12")
    c.poly([(x - ox, y - oy) for x, y in trunk], BARK, "120c12")
    for pts, a, b in limbs:
        limb(pts, a * 0.78, b * 0.8, BARK_D)
        limb(pts, a * 0.78, b * 0.8, BARK, -0.4, -0.7, 0.5)
        limb(pts, a * 0.36, 1.3, BARK_L, -a * 0.10, -a * 0.15, 0.2)
    c.poly([(x - ox, y - oy) for x, y in ((306, 222), (309, 232), (308, 248), (304, 257), (312, 262), (322, 262), (320, 246), (318, 232), (320, 222))], BARK)
    r = random.Random(2)
    for k in range(9):                                   # the bark's grain
        x = 307 + k * 1.7
        y = 220 + r.randint(0, 6)
        pts = [(x - ox, y - oy)]
        while y < 262:
            y += 5
            x += r.uniform(-1.1, 1.1) + (k - 4) * (0.16 if y > 246 else 0.0)
            pts.append((x - ox, y - oy))
        c.line(pts, (BARK_L, BARK_DD, BARK_D)[k % 3] if k > 0 else BARK_L)
    c.v_(320 - ox, 226 - oy, 250 - oy, BARK_DD)
    for a, b in (((302, 258), (291, 263)), ((306, 262), (301, 271)), ((324, 262), (330, 271)), ((325, 257), (337, 264))):
        c.line([(a[0] - ox, a[1] - oy), (b[0] - ox, b[1] - oy)], BARK_L)
    big = ((295, 149), (327, 145), (341, 154), (276, 158), (308, 160), (323, 157), (358, 169), (303, 178), (256, 182), (271, 181), (343, 179), (331, 193), (364, 191), (277, 201), (262, 206), (358, 210), (279, 220))
    size = (6.4, 6.2, 6.4, 6.6, 6, 5.6, 6.4, 6.4, 6.6, 5.2, 5.2, 6, 6.4, 5.6, 6.4, 6.4, 5)
    for k, ((x, y), s) in enumerate(zip(big, size)):
        blossom(c, x - ox, y - oy, s, k + 1)
    for k, (x, y) in enumerate(((295, 161), (290, 169), (275, 171), (340, 168), (299, 189), (267, 193), (352, 220))):
        blossom(c, x - ox, y - oy, 3 if k % 2 else 4, 50 + k)
    if full:
        for k, (x, y, s) in enumerate(((310, 142, 6.2), (283, 146, 6), (266, 168, 6), (258, 194, 5.6), (288, 174, 5.6), (316, 170, 5.6), (332, 162, 6), (354, 156, 5.8), (366, 178, 6), (346, 170, 5.4), (322, 184, 5.2),
                                       (292, 206, 5.6), (268, 214, 5.4), (346, 202, 6), (368, 204, 5.4), (340, 218, 5.2), (300, 168, 5.4), (288, 192, 5.2), (354, 184, 5.2), (314, 151, 5.2))):
            blossom(c, x - ox, y - oy, s, 80 + k)
    return c


if __name__ == "__main__":
    tree().save("props/tree")
    tree(True).save("props/tree_full")
    paint().save("garden")
    paint(True).save("garden_night")
    paint(False, True).save("garden_sun")
    paint(True, True).save("garden_sun_night")
