"""The concept pictures of the cat world, drawn from the same pieces the game is to use: python -B concepts.py <folder> [names]"""
import sys
from px import *
import street
import props
import future as fu
from ruins import *
from future import K, CY, CYL, CYD, VI, VIL, VID, GR, GRL, GRD, AM, AML, AMD, ST, STL, STLL, STD, STDD

def bolt(c, x0, y, x1, col=CY, lit=CYL):
    """A shot of the pulse caster on its way."""
    a, b = min(x0, x1), max(x0, x1)
    c.rect(a, y - 2, b, y + 2, col)
    c.rect(a + 2, y - 1, b, y + 1, lit)
    c.h_(a + 5, b - 1, y, "ffffff")
    s = 1 if x1 > x0 else -1
    for k in range(6):
        c.h_(x0 - s * (4 + k * 6), x0 - s * (2 + k * 6), y + (k % 3 - 1), col)


def arc_trail(c, cx, cy, r0, r1, a0, a1, col=CY, lit=CYL):
    for a in range(a0, a1, 2):
        t = math.radians(a)
        q = (a - a0) / (a1 - a0)
        for r in range(int(r1 - (r1 - r0) * q), r1 + 1):
            x, y = cx + math.cos(t) * r, cy + math.sin(t) * r * 0.86
            c.dot(x, y, "ffffff" if r > r1 - 2 and q > 0.4 else (lit if r > r1 - 5 else mix(c.get(int(x), int(y)) if 0 <= int(x) < c.w and 0 <= int(y) < c.h else col, col, 0.75)))
            c.dot(x + 1, y, "ffffff" if r > r1 - 2 and q > 0.4 else (lit if r > r1 - 5 else mix(col, "2a3350", 0.35)))


def sparks(c, x, y, cols, n=16, r=14, seed=1):
    q = random.Random(seed)
    for k in range(n):
        a = q.uniform(0, math.tau)
        d = q.uniform(3, r)
        px, py = x + math.cos(a) * d, y + math.sin(a) * d
        c.rect(px, py, px + q.randint(0, 2), py + q.randint(0, 1), q.choice(cols))
        if k % 3 == 0:
            c.line([(px, py), (px + math.cos(a) * 4, py + math.sin(a) * 4)], q.choice(cols))


_KEPT = {}


def street_picture():
    """The street as it was painted from the user's picture, with the open air over its roofs cut out."""
    if "street" not in _KEPT:
        _KEPT["street"] = open_air(street.paint()).im
    return _KEPT["street"]


def street_base(X0, night=False):
    """640x360 of the street, and what stands behind it. The brick houses are the user's own picture."""
    global FAR, MID, NEAR
    w = 640
    c = Cv(w, 360)
    sky(c, w, 240, 205, SKY if not night else ("0c0d1c", "111428", "171b36", "1f2444", "292e52", "343660", "40406a"))
    keep = FAR, MID, NEAR
    if night:
        FAR, MID, NEAR = ("262b4a", "30365a", "1f2340"), ("1b1f38", "262b4a", "14172c"), ("10121f", "1c2036", "0a0b16")
        r = random.Random(8)
        for k in range(80):
            c.dot(r.randint(0, w), r.randint(0, 120), r.choice(("6a70a0", "9aa0c8", "d8dcf0")))
        c.ell(470, 14, 506, 50, "b8c0e0")                # a moon with a piece out of it
        c.ell(473, 17, 503, 47, "dfe4f6")
        for a, b, d in ((482, 26, 4), (492, 36, 3), (481, 38, 2)):
            c.ell(a - d, b - d, a + d, b + d, "b8c0e0")
        c.poly([(494, 10), (510, 12), (510, 30), (500, 28), (497, 20)], "111428")
        for a, b in ((508, 14), (513, 20), (510, 25), (517, 27)):
            c.rect(a, b, a + 2, b + 2, "b8c0e0")
    else:                                                # the sun behind the haze
        c.ell(460, 8, 514, 62, "8f8262")
        c.ell(466, 14, 508, 56, "c4a870")
        c.ell(471, 19, 503, 51, "f0dca0")
        for y, a, b, t in ((27, 456, 494, "7a7466"), (36, 476, 520, "8a7c68"), (45, 460, 499, "8a7c68")):
            c.rect(a, y, b, y + 1, t)
    skyline(c, w, 230, 5, 0, FAR)
    tower(c, 24, 58, 12, 230, MID, 41, "broken", (0.5,))
    tower(c, 122, 44, 6, 230, MID, 47, "spire", (0.35,))
    tower(c, 214, 70, 14, 230, MID, 52, "broken", (0.6,))
    tower(c, 336, 52, 14, 230, MID, 63, "broken", (0.4,))
    tower(c, 566, 60, 22, 230, MID, 66, "dome", (0.5,))
    skyrail(c, [(60, 78), (640, 56)], MID, (452, 508))
    tower(c, 392, 62, 52, 230, NEAR, 71, "broken", (0.3, 0.7))
    tower(c, 514, 46, 74, 230, NEAR, 75, "broken", (0.5,))
    FAR, MID, NEAR = keep
    c.blit(street_picture().crop((X0, 0, X0 + w, 360 - UP)), 0, UP)
    return c


def put(c, f, x, y, foot, flip=False, shadow=0):
    """Sets a figure down with its foot at x, y."""
    if shadow:
        for i in range(max(3, int(shadow * 0.55))):
            n = max(3, int(shadow * 0.55))
            t = (i + 0.5) / n * 2 - 1
            w = round(shadow * math.sqrt(1 - t * t))
            for q in range(-w, w):
                px, py = int(x + q), int(y - n // 2 + i)
                if 0 <= px < c.w and 0 <= py < c.h:
                    c.p[px, py] = mix(c.p[px, py], "05050d", 0.42)
    fx = foot[0] if not flip else f.w - 1 - foot[0]
    c.blit(f, int(x - fx), int(y - foot[1]), flip)


CAT = (28, 50)


def in_paw(c, name, x, y, turn, flip=False):
    """Something held: its grip lands on x, y."""
    c.blit(fu.held(name, turn), x - 32, y - 32, flip)


def street_day():
    X0 = 1200
    c = street_base(X0)
    holo(c, 100, 212, 74, "MILK BAR", CY, 0.12, True, 5)
    tag_v(c, 207, 108, 58, "f05a9a", 2)
    holo(c, 232, 208, 60, "FISH", "f0a03a", 0.3, True, 8)
    pod(c, 372, 291)
    scrap(c, 424, 288, 15, 3)
    crater(c, 474, 338, 44, 13, 4)
    c.blit(hover_tram(), -58, 236)
    # the monster comes over the rubble
    put(c, fu.shardback(1, "walk"), 566, 312, (46, 66), True)
    # the cat, and the one who came with him
    t = fu.tilda("side", hands=((41, 36), (38, 35)), step=(-3, 3))
    put(c, t, 206, 320, CAT, False, 12)
    in_paw(c, "caster", 218, 305, 0)
    bolt(c, 246, 301, 318)
    put(c, fu.stray(1), 418, 318, (32, 50), True, 15)
    put(c, fu.stray(0, "leap"), 352, 334, (32, 50), True, 14)
    put(c, fu.hero("swing_1", "side"), 272, 347, CAT, False, 13)
    arc_trail(c, 284, 328, 22, 42, -74, 40)
    in_paw(c, "nova", 286, 329, 28)
    sparks(c, 322, 318, (CYL, "ffffff", GRL), 18, 15, 3)
    fu.orb(c, 250, 283)
    return c


# ------------------------------------------------------------ night

def dusk(c, tone=(0.36, 0.40, 0.66)):
    for y in range(c.h):
        for x in range(c.w):
            p = c.p[x, y]
            c.p[x, y] = (int(p[0] * tone[0]), int(p[1] * tone[1]), int(p[2] * tone[2]), 255)


def lamp(c, day, x, y, rx, ry, tone, t=1.0):
    """What a lamp shows again of the day's picture, in three hard rings."""
    for yy in range(max(0, int(y - ry)), min(c.h, int(y + ry) + 1)):
        for xx in range(max(0, int(x - rx)), min(c.w, int(x + rx) + 1)):
            d = math.hypot((xx - x) / rx, (yy - y) / ry)
            if d < 1.0:
                k = (1.0 if d < 0.5 else (0.6 if d < 0.76 else 0.28)) * t
                p, q = day.p[xx, yy], c.p[xx, yy]
                c.p[xx, yy] = tuple(max(q[i], min(255, int(q[i] + (p[i] * tone[i] - q[i]) * k))) for i in range(3)) + (255,)


def street_night():
    X0 = 1200
    c = street_base(X0, True)
    sk = Cv(c.w, c.h)                                    # the sky is dark already
    sk.blit(c.im, 0, 0)
    im = street_picture()
    pod(c, 372, 291)
    scrap(c, 424, 288, 15, 3)
    crater(c, 540, 338, 44, 13, 4)
    c.blit(hover_tram(), -58, 236)
    p = fu.pip("side", hands=((40, 40), (37, 43)), step=(-4, 4), lift=(2, 0))
    put(c, p, 176, 330, CAT, True, 11)
    put(c, fu.hero("guard", "side"), 236, 342, CAT, False, 13)
    day = Cv(c.w, c.h)
    day.blit(c.im, 0, 0)
    dusk(c)
    for y in range(230):
        for x in range(c.w):
            if y < UP or (y - UP < 186 and im.getpixel((X0 + x, y - UP))[3] == 0):
                c.p[x, y] = sk.p[x, y]
    lamp(c, day, 236, 322, 74, 54, (1.06, 0.98, 0.86))
    lamp(c, day, 139, 226, 62, 44, (0.75, 1.1, 1.15), 0.8)
    lamp(c, day, 262, 222, 46, 34, (1.25, 0.95, 0.6), 0.7)
    lamp(c, day, 214, 140, 34, 50, (1.2, 0.7, 0.95), 0.7)
    lamp(c, day, 540, 334, 84, 34, (0.8, 1.2, 0.62), 0.9)
    # what gives light of its own
    holo(c, 100, 212, 74, "MILK BAR", CY, 0.12, True, 5)
    tag_v(c, 207, 108, 58, "f05a9a", 2)
    holo(c, 232, 208, 60, "FISH", "f0a03a", 0.3, True, 8)
    for wx, wy in ((1310 - X0, 50 + 24 + 12 + 52 + UP), (1352 - X0, 50 + 24 + 12 + UP)):
        c.rect(wx - 4, wy + 3, wx + 4, wy + 14, "f8cf68")
        c.rect(wx - 4, wy + 18, wx + 4, wy + 28, "f8cf68")
    c.ell(540 - 26, 338 - 7, 540 + 26, 338 + 9, GR)
    c.ell(540 - 15, 338 - 3, 540 + 15, 338 + 7, GRL)
    # the Tall One, and the light it looks with
    T = fu.tall_one()
    put(c, T, 408, 326, (75, 184), False)
    beam = Cv(c.w, c.h)
    beam.poly([(404, 202), (412, 212), (272, 352), (212, 340)], rgb("ffd070")[:3] + (66,))
    beam.poly([(405, 205), (410, 210), (258, 349), (222, 342)], rgb("fff0a8")[:3] + (62,))
    beam.d.ellipse((204, 336, 280, 356), fill=rgb("ffd070")[:3] + (90,))
    c.blit(beam, 0, 0)
    for f in ((fu.hero("guard", "side"), 236, 342),):        # he stands before the light, not behind it
        c.blit(f[0], f[1] - 28, f[2] - 50)
    for x, y, k in ((316, 262, 0), (536, 226, 2), (604, 290, 1)):
        lamp(c, day, x, y + 40, 40, 22, (0.95, 0.8, 1.5), 0.55)
        c.blit(fu.shimmer(k), x - 22, y - 22)
    c.blit(fu.shimmer(1, True), 262, 236)
    fu.force_shield(c, 258, 322, 34)
    fu.orb(c, 214, 288)
    c.pool(214, 288, 9, 9, AML, 0.25)
    return c


# ------------------------------------------------------------ the bunker, with people in it

def screen(c, x, y, w, h, col=CY):
    """A lit pane on the wall. Whoever draws on it draws after."""
    c.box(x - 3, y - 3, x + w + 2, y + h + 2, STD, K)
    c.h_(x - 2, x + w + 1, y - 2, STL)
    c.rect(x, y, x + w - 1, y + h - 1, "0a1a24")
    for yy in range(y, y + h, 2):
        c.h_(x, x + w - 1, yy, "0f2a36")
    c.h_(x, x + w - 1, y, mix(col, "0a1a24", 0.4))


def ghost(c, x, y, f, t=0.55, col=CY):
    """A figure made of light: every pixel of it goes to one colour."""
    p = f.im.load()
    for yy in range(f.h):
        for xx in range(f.w):
            if p[xx, yy][3]:
                q = sum(p[xx, yy][:3]) / 765.0
                a, b = x + xx, y + yy
                if 0 <= a < c.w and 0 <= b < c.h:
                    c.p[a, b] = mix(c.p[a, b], mix(CYD, CYL, min(1, q * 1.5)), t if (yy % 2 == 0) else t * 0.72)


def plan_table(c, x, y):
    """The plan table: the city in light, and where the next mission goes. Its foot at x, y; 92 wide."""
    c.d.ellipse((x - 50, y - 12, x + 50, y + 8), fill=(6, 10, 12, 120))
    fu.part(c, lambda m: (m.poly([(x - 20, y), (x - 14, y - 16), (x + 14, y - 16), (x + 20, y)], STD), m.line([(x - 18, y - 1), (x - 12, y - 15)], ST)))
    fu.part(c, lambda m: (m.ell(x - 46, y - 34, x + 46, y - 8, STD), m.ell(x - 46, y - 37, x + 46, y - 12, ST)))
    c.ell(x - 41, y - 35, x + 41, y - 14, "0a1a24", K)
    c.ell(x - 38, y - 33, x + 38, y - 16, "10303c")
    for q in range(-3, 4):                               # its grid
        c.line([(x + q * 11, y - 33 + abs(q) * 1.5), (x + q * 11, y - 16 - abs(q) * 1.5)], "1f5a68")
    for yy in (-29, -24, -20):
        c.h_(x - 34, x + 34, y + yy, "1f5a68")
    beam = Cv(c.w, c.h)
    beam.poly([(x - 34, y - 26), (x + 34, y - 26), (x + 44, y - 72), (x - 44, y - 72)], rgb(CY)[:3] + (34,))
    beam.poly([(x - 22, y - 26), (x + 22, y - 26), (x + 30, y - 72), (x - 30, y - 72)], rgb(CY)[:3] + (30,))
    c.blit(beam, 0, 0)
    r = random.Random(5)
    for bx, w, h in ((-34, 9, 17), (-23, 7, 28), (-14, 10, 13), (-2, 8, 36), (8, 11, 20), (21, 7, 31), (30, 7, 14)):
        by = y - 24 + r.randint(-3, 2)
        for yy in range(by - h, by):
            for xx in range(x + bx, x + bx + w):
                edge = xx in (x + bx, x + bx + w - 1) or yy == by - h
                c.p[xx, yy] = mix(c.p[xx, yy], CYL if edge else CY, 0.85 if edge else (0.34 if yy % 2 else 0.18))
    c.line([(x - 30, y - 22), (x - 12, y - 19), (x + 6, y - 21), (x + 24, y - 19)], AM)       # the way there
    c.rect(x + 23, y - 28, x + 25, y - 20, AM)
    c.poly([(x + 19, y - 36), (x + 29, y - 36), (x + 24, y - 27)], AM, K)
    c.rect(x + 23, y - 34, x + 25, y - 32, AML)


def forge(c, x, y):
    """The star forge, where the brick furnace stood: a small fire that never goes out. 52 wide."""
    c.rect(x - 1, y - 54, x + 53, y, "2f4839")
    fu.part(c, lambda m: (m.poly([(x + 2, y), (x + 2, y - 44), (x + 8, y - 52), (x + 44, y - 52), (x + 50, y - 44), (x + 50, y)], STD), m.v_(x + 3, y - 43, y - 1, STL), m.v_(x + 4, y - 44, y - 1, ST), m.rect(x + 45, y - 44, x + 50, y - 1, STDD)))
    c.ell(x + 8, y - 45, x + 44, y - 9, STDD, K)
    c.ell(x + 11, y - 42, x + 41, y - 12, "3a2030")
    c.ell(x + 14, y - 39, x + 38, y - 15, AMD)
    c.ell(x + 17, y - 36, x + 35, y - 18, AM)
    c.ell(x + 20, y - 33, x + 32, y - 21, AML)
    c.ell(x + 23, y - 30, x + 29, y - 24, "ffffff")
    for k in range(8):
        t = math.radians(k * 45 + 22)
        c.rect(x + 26 + math.cos(t) * 16.5 - 1, y - 27 + math.sin(t) * 16.5 - 1, x + 26 + math.cos(t) * 16.5 + 1, y - 27 + math.sin(t) * 16.5 + 1, STL)
    c.box(x, y - 7, x + 52, y, ST, K)
    c.h_(x + 1, x + 51, y - 6, STLL)
    for k in range(6):
        c.rect(x + 8 + k * 6, y - 4, x + 10 + k * 6, y - 3, CY if k < 4 else CYD)


def home():
    """The bunker as it might stand once they have worked on it: the user's own rooms, with cats and light in them."""
    import bunker
    c = bunker.paint()
    # ---- the workshop
    forge(c, 226, 226)
    glow_flat(c, 252, 242, 52, 20, AM, 0.5)
    c.rect(123, 187, 190, 195, "8a6a3f")                 # the bench is cleared for better work
    c.rect(130, 187, 184, 196, "3f5c49")
    c.rect(130, 187, 184, 196, "2f4839")
    c.h_(122, 190, 196, K)
    c.box(126, 189, 140, 197, STD, K)
    c.h_(127, 139, 190, STL)
    c.box(170, 186, 186, 197, STD, K)
    c.rect(172, 188, 184, 194, "0a1a24")
    for k, h in enumerate((3, 5, 2, 4)):
        c.rect(173 + k * 3, 194 - h, 174 + k * 3, 194, CY)
    b = fu.held("nova")
    ghost(c, 107, 143, b, 0.95)                          # the plan of a blade hangs in the air
    for x in (134, 176):
        c.line([(x, 189), (x + (6 if x < 150 else -6), 180)], CYD)
    screen(c, 84, 128, 22, 30)
    for k, (w, t) in enumerate(((18, GR), (13, GR), (16, CY), (6, AM), (11, CY))):
        c.rect(86, 132 + k * 5, 86 + w, 133 + k * 5, t)
    cook = fu.townscat(fu.BROWN, ("d8d2bc", "f4f0de", "a8a08a"), "side", scarf="8b3f36", hands=((40, 32), (39, 34)))
    put(c, cook, 104, 246, CAT, True, 11)
    for x, y in ((40, 164), (44, 158), (38, 153), (46, 150)):
        c.rect(x, y, x + 1, y + 1, "c8d2ce")
    put(c, fu.bram("side", hands=((40, 31), (38, 36))), 212, 256, CAT, False, 11)
    sparks(c, 243, 232, (AML, AM, "ffffff"), 14, 11, 6)
    box = fu.townscat(fu.BLACK_, ("7a4a5c", "a8708a", "54303e"), "side", scarf="c9a23a", hands=((42, 35), (41, 37)), step=(-4, 4), lift=(2, 0))
    put(c, box, 128, 306, CAT, False, 11)
    fu.part(c, lambda m: (m.rect(136, 280, 154, 294, "7a5438"), m.rect(136, 280, 154, 283, "a87c50"), m.rect(142, 286, 148, 290, "e6c268")))
    # ---- the bunks
    for x0, x1 in ((338, 398), (484, 548)):              # strings of little lamps
        pts = [(x0 + (x1 - x0) * q / 12, 82 + 9 * math.sin(q / 12 * math.pi)) for q in range(13)]
        c.line(pts, K)
        for k, (x, y) in enumerate(pts[1:-1:2]):
            c.rect(x - 1, y + 1, x + 1, y + 4, (AM, CY, "f05a9a")[k % 3])
            c.dot(x, y + 2, "ffffff")
    cream = fu.head_side(fu.CREAM_, True)
    c.blit(cream, 405, 83)
    c.poly([(420, 95), (468, 93), (474, 97), (474, 103), (418, 103)], "4f7a9a", K)
    c.h_(424, 470, 95, "7aa8c4")
    put(c, fu.pip("down", hands=((14, 27), (40, 30))), 372, 288, CAT, False, 11)
    drone = Cv(20, 20)
    fu.orb(drone, 10, 10)
    c.blit(drone, 348, 238)
    glow(c, 358, 248, 15, AML, 0.25)
    for x, pal, coat, sc in ((400, fu.WHITE_, ("58a0a0", "8ed0c8", "3a6a70"), "f05a9a"), (478, fu.GREY, ("a86a3a", "d89a5c", "744424"), None)):
        kit = fu.person("side", pal, coat, wide=-1, short=9, hem=46, ears=1, hands=((38, 38), (37, 42)))
        put(c, kit, x, 304 if x == 400 else 292, CAT, x == 400, 9)
    # ---- the great door
    c.poly([(626, 206), (664, 206), (664, 292), (626, 292)], "a89a72")          # the stores are full again
    bunker.counter(c, 618, 202, 668, 299, 22, 4)
    r = random.Random(3)
    for row, gy in enumerate((214, 233, 252, 271)):      # jars, tins and what the garden gave
        for k in range(4):
            gx = 624 + k * 11
            kind = (row * 3 + k) % 4
            if kind == 0:
                fu.part(c, lambda m: (m.rect(gx, gy - 8, gx + 7, gy + 2, "8b3f36"), m.ell(gx, gy - 10, gx + 7, gy - 7, STLL), m.v_(gx + 1, gy - 6, gy + 1, "d8604e"), m.h_(gx, gx + 7, gy - 2, "e8dcb8")))
            elif kind == 1:
                fu.part(c, lambda m: (m.rect(gx, gy - 7, gx + 7, gy + 2, ("d9742a", "c9a23a", "5f9a5a", "c783ae")[row]), m.rect(gx + 1, gy - 9, gx + 6, gy - 8, STL), m.v_(gx + 1, gy - 6, gy + 1, "f6e8c0")))
            elif kind == 2:
                fu.part(c, lambda m: (m.ell(gx, gy - 5, gx + 7, gy + 2, ("e8dfe2", "d9742a")[row % 2]), m.h_(gx + 2, gx + 4, gy - 4, "ffffff" if row % 2 == 0 else "ffc070")))
                c.dots([(gx + 3, gy - 7), (gx + 2, gy - 8), (gx + 5, gy - 8)], "8cc152")
            else:
                fu.part(c, lambda m: (m.rect(gx - 1, gy - 6, gx + 8, gy + 2, "7a5438"), m.h_(gx - 1, gx + 8, gy - 6, "b98350"), m.v_(gx + 3, gy - 5, gy + 1, "57402f")))
    c.box(622, 277, 664, 283, STD, K)
    for k in range(9):
        c.rect(626 + k * 4, 279, 627 + k * 4, 280, AM if k % 4 else CY)
    put(c, fu.tilda("down"), 690, 266, CAT, False, 13)
    glow_flat(c, 786, 300, 70, 24, CY, 0.42)
    plan_table(c, 786, 316)
    put(c, fu.hero("idle", "side"), 726, 314, CAT, False, 13)
    st = fu.townscat(fu.ORANGE, ("4a6a8a", "7a9cc0", "2f4760"), "side", scarf="d8d2bc", hands=((41, 28), (38, 37)))
    put(c, st, 850, 312, CAT, True, 11)
    # the house's flag: a blossom, for the tree below
    for fx in (632,):
        c.box(fx - 2, 140, fx + 24, 143, "6b4a37", K)
        c.poly([(fx, 144), (fx + 22, 144), (fx + 22, 190), (fx + 11, 182), (fx, 190)], "2459b3", K)
        c.v_(fx + 1, 145, 188, "427bbe")
        for a in range(-90, 270, 72):
            t = math.radians(a)
            c.ell(fx + 11 + math.cos(t) * 5 - 3, 162 + math.sin(t) * 5 - 3, fx + 11 + math.cos(t) * 5 + 3, 162 + math.sin(t) * 5 + 3, "f7a8c0", "8a3350")
        c.rect(fx + 10, 161, fx + 12, 163, "e0a83c")
    return c


# ------------------------------------------------------------ the cherry blossom room

def bloom():
    """The garden: the user's own picture, with a sun that shines where one was painted."""
    import garden
    c = garden.paint(False, True)
    # what grows: every bed full
    sheet = Image.open(os.path.join(ART, "crops.png"))

    def crop(kind, stage, x, y):
        c.blit(sheet.crop((stage * 24, kind * 32, stage * 24 + 24, kind * 32 + 32)), x - 12, y - 28)
    for k, x in enumerate((212, 236, 260)):
        crop(1, 3, x, 230)
    for k, x in enumerate((380, 404, 428)):
        crop(0, 3, x, 230)
    # little drones hold violet light over the front beds
    t = garden.tree()
    c.blit(t, 240, 130)
    r = random.Random(12)
    for k in range(34):                                  # the blossom falls all the time
        x, y = r.randint(206, 440), r.randint(150, 330)
        if k % 4 == 0:
            c.poly([(x, y), (x + 2, y - 2), (x + 4, y), (x + 2, y + 1)], "f7a8c0", "8a3350")
        else:
            c.rect(x, y, x + 1, y, "f7a8c0" if k % 2 else "ffd3df")
    hens = Image.open(os.path.join(ART, "hen.png"))
    c.blit(hens.crop((0, 0, 20, 18)), 258, 286)
    c.blit(hens.crop((60, 0, 80, 18)), 232, 296, True)
    put(c, fu.hero("idle", "down"), 362, 300, CAT, False, 13)
    put(c, fu.bram("side"), 432, 288, CAT, True, 11)
    kit = fu.person("side", fu.WHITE_, ("58a0a0", "8ed0c8", "3a6a70"), wide=-1, short=9, hem=46, ears=1, hands=((38, 24), (37, 22)))
    put(c, kit, 296, 312, CAT, False, 9)
    c.poly([(312, 278), (314, 276), (316, 278), (314, 279)], "f7a8c0", "8a3350")
    p = fu.pip("side", hands=((41, 38), (39, 40)))
    put(c, p, 108, 326, CAT, False, 11)
    fu.part(c, lambda m: (m.rect(118, 305, 128, 315, ST), m.h_(118, 128, 305, STLL), m.line([(128, 308), (134, 304)], STL, 2), m.rect(120, 309, 126, 311, CY)))
    for k in range(12):
        c.dot(136 + r.randint(0, 22), 304 + k * 2 + r.randint(0, 6), "b8ecf6" if k % 2 else "4a9ac4")
    for k, x in enumerate((148, 176, 204, 230)):
        crop(2, 3 if k % 2 == 0 else 2, x, 346)
    for k, x in enumerate((412, 440, 466, 492)):
        crop((0, 1, 0, 1)[k], 3, x, 346)
    for x, y in ((190, 296), (452, 296)):
        cone = Cv(c.w, c.h)
        cone.poly([(x - 4, y + 5), (x + 4, y + 5), (x + 44, y + 50), (x - 44, y + 50)], rgb("d08af0")[:3] + (52,))
        cone.poly([(x - 3, y + 5), (x + 3, y + 5), (x + 26, y + 50), (x - 26, y + 50)], rgb("e8b8ff")[:3] + (46,))
        c.blit(cone, 0, 0)
        fu.part(c, lambda m: (m.ell(x - 7, y - 4, x + 7, y + 5, ST), m.line([(x - 13, y - 3), (x - 7, y - 1)], STL), m.line([(x + 7, y - 1), (x + 13, y - 3)], STL)))
        c.line(arc(x, y, 6, 190, 300), STLL)
        c.rect(x - 3, y + 3, x + 3, y + 5, "e8b8ff")
    return c


# ------------------------------------------------------------ who they are and what they carry

def sheet():
    c = Cv(640, 436, "10161a")
    c.mottle((0, 0, 639, 435), {"10161a": "131b20"}, 26, 0.45, 3, 1.6)

    def panel(x0, y0, x1, y1, title, col=AM):
        c.box(x0, y0, x1, y1, "1b2529", K)
        c.rect(x0 + 1, y0 + 1, x1 - 1, y0 + 1, "3f574c")
        c.box(x0 + 8, y0 - 5, x0 + 18 + wide(title), y0 + 6, "2a3a36", K)
        write(c, x0 + 14, y0 - 3, title, col)

    def stand(f, x, y, foot, name, about=(), flip=False, shadow=12):
        glow_flat(c, x, y - 2, shadow * 2.4, shadow * 0.9, "7f9f85", 0.34)
        put(c, f, x, y, foot, flip, shadow)
        write(c, x - wide(name) // 2, y + 8, name)
        for k, t in enumerate(about):
            write(c, x - wide(t) // 2, y + 19 + k * 10, t, "8fa39a")
    panel(8, 12, 632, 118, "THE CREW")
    stand(fu.hero(), 86, 78, CAT, "The cat", ("leads the missions",))
    stand(fu.bram(), 236, 78, CAT, "Old Bram", ("kept the trams flying",))
    stand(fu.tilda(), 392, 78, CAT, "Tilda", ("keeps the stores",))
    stand(fu.pip(), 550, 78, CAT, "Pip", ("scouts, and is never still",))
    panel(8, 134, 632, 316, "OUTSIDE", GR)
    stand(fu.stray(0), 66, 206, (32, 50), "Stray", ("a cat the war", "left outside"), False, 16)
    c.blit(fu.shimmer(0), 178 - 22, 160)
    glow_flat(c, 178, 222, 26, 9, VI, 0.4)
    write(c, 178 - wide("Shimmer") // 2, 232, "Shimmer")
    for k, t in enumerate(("came with the glow,", "only after dark")):
        write(c, 178 - wide(t) // 2, 243 + k * 10, t, "8fa39a")
    stand(fu.shardback(0), 322, 218, (46, 66), "Shardback", ("grown huge, with", "glass on its back"), False, 28)
    glow_flat(c, 549, 304, 80, 11, VI, 0.30)
    big = fu.tall_one()
    c.blit(big.im.crop((0, 0, 150, 192)), 474, 118)
    write(c, 404, 212, "The Tall One", "f0d8a0")
    for k, t in enumerate(("it swallowed", "the sun core the", "garden needs")):
        write(c, 404, 223 + k * 10, t, "8fa39a")
    panel(8, 332, 632, 428, "WHAT THEY CARRY", CY)
    for k, (n, name) in enumerate((("blade", "Old Arc Blade"), ("nova", "Nova Blade"), ("caster", "Pulse Caster"), ("axe", "Arc Axe"), ("pick", "Pulse Pick"), ("spade", "Light Spade"))):
        x = 58 + (k % 6) * 84
        f = fu.held(n)
        b = f.im.getbbox()
        c.blit(f.im.crop(b), x - (b[2] - b[0]) // 2, 372 - (b[3] - b[1]) // 2)
        write(c, x - wide(name) // 2, 402, name)
    fu.force_shield(c, 547, 372, 30)
    write(c, 547 - wide("Force") // 2, 396, "Force")
    write(c, 547 - wide("Shield") // 2, 406, "Shield")
    fu.charge(c, 581, 379)
    write(c, 581 - wide("Shock") // 2, 396, "Shock")
    write(c, 581 - wide("Charge") // 2, 406, "Charge")
    fu.orb(c, 613, 372)
    write(c, 613 - wide("Lamp") // 2, 396, "Lamp")
    write(c, 613 - wide("Drone") // 2, 406, "Drone")
    return c


if __name__ == "__main__":
    folder = sys.argv[1]
    want = sys.argv[2:]
    for name, fn in (("street_day", street_day), ("street_night", street_night), ("bunker", home), ("garden", bloom), ("crew_and_enemies", sheet)):
        if not want or name in want:
            c = fn()
            z = 2 if c.w > 640 else 3                    # drawn at the game's own size, saved large enough to look at
            c.im.convert("RGB").resize((c.w * z, c.h * z), 0).save(os.path.join(folder, name + ".png"), optimize=True)
