"""What stands in the street apart from the houses, each a picture of its own so the cat can walk
behind it: the tram, the lamp posts, boards, the bin. props.json keeps where each one's foot is."""
import json
import random
from px import *
import ruins
import future as fu
from street import *

FEET = {}


def put(name, c, foot):
    c.save("props/" + name)
    FEET[name] = {"foot": list(foot), "size": [c.w, c.h]}


def lamp(kind):
    """An iron lamp post, its foot at the middle of its base. a: two arms; b: one to the left; c: one to
    the right; d: the tall plain one at the road's edge."""
    c = Cv(84, 112)
    fx, fy = 38, 104
    I, IL, ID, IS = "6c787a", "96a09d", "4c4e55", "5d6466"
    if kind != "d":
        c.d.polygon([(fx + 6, fy - 6), (fx + 26, fy - 19), (fx + 31, fy - 19), (fx + 31, fy - 15), (fx + 9, fy - 1)], fill=(38, 34, 46, 130))

    def arm(x0, y0, x1, y1, up):
        pts = []
        for k in range(13):
            t = k / 12
            pts.append((x0 + (x1 - x0) * (1 - math.cos(t * math.pi)) / 2, min(y0, y1) + (y0 - min(y0, y1)) * (1 - t) ** 2 + (y1 - min(y0, y1)) * t ** 2 - up * math.sin(t * math.pi)))
        c.line(pts, BLACK, 5)
        c.line(pts, I, 3)
        c.line([(x, y - 1) for x, y in pts], IL, 1)
        head(int(x1), int(y1))

    def head(x, y):
        c.ell(x - 7, y + 3, x + 7, y + 15, "b78c5e")
        c.poly([(x - 2, y - 2), (x + 2, y - 2), (x + 3, y + 1), (x + 6, y + 4), (x + 7, y + 8), (x - 7, y + 8), (x - 6, y + 4), (x - 3, y + 1)], IS, BLACK)
        c.h_(x - 5, x + 5, y + 6, I)
        c.dots([(x - 3, y + 3), (x - 4, y + 4), (x - 2, y + 2), (x - 2, y + 3), (x - 3, y + 4)], IL)
        c.poly([(x - 5, y + 8), (x + 5, y + 8), (x + 4, y + 10), (x + 2, y + 12), (x - 2, y + 12), (x - 4, y + 10)], "fee97d")
        c.h_(x - 6, x + 6, y + 8, "d9a95a")
    top = {"a": fy - 88, "b": fy - 86, "c": fy - 84, "d": fy - 86}[kind]
    c.box(fx - 2, top + (8 if kind in "ad" else 0), fx + 2, fy - 14, I)
    c.v_(fx - 1, top + 6, fy - 15, IL)
    c.v_(fx + 1, top + 6, fy - 15, ID)
    for y in (fy - 60, fy - 44, fy - 30):
        c.rect(fx, y, fx + 1, y + 5, "904136")
        c.dot(fx, y + 6, "7a453b")
    if kind == "a":
        arm(fx, fy - 82, fx + 14, fy - 78, 9)
        arm(fx - 1, fy - 58, fx - 14, fy - 50, 8)
    elif kind == "b":
        c.poly([(fx - 3, top), (fx, top - 4), (fx + 3, top)], I, BLACK)
        arm(fx - 1, fy - 66, fx - 16, fy - 54, 8)
    elif kind == "c":
        c.poly([(fx - 3, top), (fx, top - 4), (fx + 3, top)], I, BLACK)
        arm(fx + 1, fy - 72, fx + 18, fy - 78, 2)
    else:
        arm(fx, fy - 80, fx + 24, fy - 86, 4)
        arm(fx + 1, fy - 44, fx + 24, fy - 42, 5)
    # the cast foot
    c.poly([(fx - 4, fy - 16), (fx + 4, fy - 16), (fx + 5, fy - 4), (fx + 7, fy - 2), (fx + 7, fy + 2), (fx - 7, fy + 2), (fx - 7, fy - 2), (fx - 5, fy - 4)], I, BLACK)
    c.h_(fx - 4, fx + 4, fy - 14, IL)
    c.h_(fx - 4, fx + 4, fy - 12, ID)
    c.v_(fx - 2, fy - 11, fy - 5, IL)
    c.v_(fx - 1, fy - 11, fy - 5, IL)
    c.v_(fx + 3, fy - 11, fy - 4, ID)
    c.h_(fx - 6, fx + 5, fy - 1, IL)
    c.h_(fx - 6, fx + 6, fy + 1, ID)
    return c, (fx, fy)


def pod(empty=False):
    """A supply pod that came down on its fins; empty: its door hangs open."""
    c = Cv(34, 36)
    x, y = 17, 31
    c.d.ellipse((x - 16, y - 5, x + 16, y + 3), fill=(14, 12, 20, 120))
    fu.part(c, lambda m: (m.poly([(x - 10, y), (x - 11, y - 12), (x - 7, y - 21), (x, y - 26), (x + 7, y - 21), (x + 11, y - 12), (x + 10, y)], fu.ST), m.line([(x - 9, y - 11), (x - 6, y - 20), (x, y - 24)], fu.STLL),
                           m.poly([(x + 5, y), (x + 9, y), (x + 10, y - 11), (x + 6, y - 19), (x + 4, y - 21)], fu.STD)))
    c.box(x - 6, y - 17, x + 3, y - 3, "0c0e18" if empty else fu.STDD, fu.K)
    if not empty:
        c.rect(x - 4, y - 15, x + 1, y - 12, fu.AM)
        c.h_(x - 4, x, y - 15, fu.AML)
        c.h_(x - 5, x + 2, y - 7, fu.CY)
        c.dot(x + 1, y - 5, fu.CYL)
    else:
        c.h_(x - 5, x + 2, y - 8, fu.STDD)
        fu.part(c, lambda m: (m.poly([(x - 7, y - 16), (x - 13, y - 13), (x - 13, y), (x - 7, y - 3)], fu.STD), m.v_(x - 12, y - 11, y - 1, fu.STL)))
    for s in (-1, 1):
        fu.part(c, lambda m: m.poly([(x + s * 9, y - 8), (x + s * 15, y - 2), (x + s * 14, y + 2), (x + s * 8, y)], "8b3f36"))
    return c


def small():
    c = Cv(26, 26)                                       # a bin of ashes
    c.box(4, 9, 19, 23, "7a453b")
    c.v_(5, 10, 22, "8b4e3f")
    c.rect(16, 10, 18, 22, "582f32")
    c.h_(5, 18, 14, "582f32")
    c.h_(5, 18, 19, "582f32")
    c.ell(3, 4, 20, 12, "8b4e3f", BLACK)
    c.ell(5, 5, 18, 10, "332d38")
    c.dots([(7, 7), (8, 6), (9, 7), (10, 8), (11, 7), (12, 8), (14, 7), (15, 8), (9, 8), (13, 8), (8, 8)], "96a09d")
    c.dots([(7, 5), (8, 4), (9, 4), (12, 3), (13, 4), (16, 6), (10, 6)], "b78c5e")
    put("bin", c, (12, 23))
    c = Cv(26, 28)                                       # boards leaning on a wall
    for k, (x, y) in enumerate(((3, 5), (10, 3), (15, 6))):
        c.box(x, y, x + 7, 25, "b78c5e")
        c.v_(x + 2, y + 3, 20, "a76b4f")
        c.v_(x + 5, y + 6, 23, "cb9d68" if k % 2 else "a76b4f")
        c.dots([(x + 3, y + 2), (x + 4, 22)], "4e3436")
    put("boards", c, (12, 25))
    c = Cv(40, 18)                                       # broken planks lying in the road
    c.poly([(3, 9), (8, 4), (17, 6), (18, 11), (14, 14), (6, 13)], "a76b4f", BLACK)
    c.line([(6, 8), (15, 9)], "b78c5e")
    c.line([(7, 11), (14, 11)], "8b4e3f")
    c.poly([(19, 9), (34, 3), (37, 9), (35, 10), (22, 15)], "b78c5e", BLACK)
    c.line([(22, 10), (34, 6)], "a76b4f")
    c.line([(23, 13), (34, 9)], "a76b4f")
    put("planks", c, (20, 13))
    r = random.Random(4)
    c = Cv(48, 34)                                       # a scrap heap
    c.d.ellipse((1, 24, 46, 33), fill=(20, 16, 24, 110))
    c.poly([(3, 30), (7, 20), (14, 14), (22, 8), (30, 11), (38, 18), (44, 30)], "4c4e55", BLACK)
    for k in range(60):
        x, y = r.randint(5, 39), r.randint(9, 28)
        if c.get(x, y)[3] and c.get(x + 5, y + 2)[3] and c.get(x, y) != rgb(BLACK):
            col = r.choice(("6c787a", "7a453b", "904136", "5d6466", "96a09d", "8f7962", "35323d", "a76b4f"))
            c.box(x, y, x + r.randint(3, 7), y + r.randint(2, 4), col)
    c.ell(23, 8, 35, 20, fu.STD, BLACK)                  # a dead lifter in it, and a screen still on
    c.ell(25, 10, 33, 18, fu.STDD, fu.STL)
    c.rect(28, 13, 30, 15, fu.CYD)
    c.poly([(11, 20), (20, 18), (21, 24), (12, 26)], "0c1c24", BLACK)
    c.line([(13, 22), (18, 21)], fu.CY)
    c.line([(13, 24), (16, 23)], fu.CYD)
    c.line([(12, 16), (6, 5)], BLACK, 3)
    c.line([(12, 16), (6, 5)], "7e8b8e", 1)
    put("heap", c, (24, 29))
    c = Cv(48, 34)
    c.d.ellipse((4, 26, 43, 33), fill=(20, 16, 24, 90))
    for k in range(16):
        x = r.randint(8, 34)
        c.box(x, r.randint(24, 28), x + r.randint(3, 7), 30, r.choice(("6c787a", "7a453b", "5d6466", "35323d")))
    put("heap_done", c, (24, 29))
    put("trunk", pod(), (17, 31))
    put("trunk_done", pod(True), (17, 31))
    for name, w, h, cols in (("rock_stone", 26, 24, ("696665", "868178", "4c4e55", None)), ("rock_coal", 26, 24, ("4c4e55", "696665", "35323d", "f0a03a")),
                             ("rock_iron", 26, 24, ("696665", "868178", "4c4e55", "b8d4f0")), ("rock_copper", 26, 24, ("696665", "868178", "4c4e55", "e08a50"))):
        c = Cv(w, h)                                     # broken masonry to pick apart
        c.d.ellipse((1, 16, 24, 23), fill=(20, 16, 24, 110))
        c.poly([(3, 20), (4, 11), (9, 5), (17, 4), (22, 10), (23, 20)], cols[0], BLACK)
        c.poly([(5, 11), (9, 6), (16, 5), (13, 10), (7, 13)], cols[1])
        c.poly([(14, 19), (18, 9), (21, 11), (22, 19)], cols[2])
        c.line([(13, 10), (15, 15), (13, 19)], cols[2])
        if cols[3]:
            for (x, y) in ((8, 14), (16, 13), (11, 8), (18, 17), (6, 17)):
                c.rect(x, y, x + 2, y + 1, cols[3])
                c.dot(x + 1, y - 1, cols[3])
                c.dot(x, y, mix(cols[3], "ffffff", 0.35))
        put(name, c, (13, 20))
    c = Cv(46, 22)                                       # a roof beam to chop up
    c.d.ellipse((1, 14, 44, 21), fill=(20, 16, 24, 110))
    c.poly([(3, 12), (38, 6), (43, 9), (43, 14), (8, 19), (3, 17)], "7f624f", BLACK)
    c.line([(6, 12), (38, 7)], "a07a55")
    c.line([(9, 15), (41, 10)], "69473f")
    c.line([(14, 16), (34, 13)], "5a4238")
    c.ell(2, 11, 9, 19, "a07a55", BLACK)
    c.ell(4, 13, 7, 17, None, "7f624f")
    put("beam", c, (22, 17))
    for k in range(2):                                   # dry weeds
        c = Cv(18, 18)
        q = random.Random(30 + k)
        for j in range(9):
            a = q.randint(-7, 7)
            c.line([(9 + a // 3, 16), (9 + a, q.randint(3, 9))], ("8a7f55", "6f6a48", "a39a6a")[j % 3])
        c.edge()
        put("weeds_%d" % k, c, (9, 16))
    c = Cv(30, 40)                                       # a hand pump
    c.d.ellipse((3, 32, 27, 39), fill=(20, 16, 24, 110))
    c.box(6, 32, 22, 37, "696665")
    c.h_(7, 21, 33, "868178")
    c.box(11, 10, 17, 32, "3d5a52")
    c.v_(12, 11, 31, "5f8474")
    c.box(9, 6, 19, 11, "3d5a52")
    c.poly([(12, 6), (14, 2), (16, 6)], "5f8474", BLACK)
    c.box(3, 14, 11, 18, "3d5a52")
    c.box(3, 18, 6, 21, "5f8474")
    c.line([(18, 8), (26, 12), (27, 22)], BLACK, 4)
    c.line([(18, 8), (26, 12), (27, 22)], "7e8b8e", 2)
    put("pump", c, (14, 36))


def haul():
    """What Soot carries in from the great door: a crate with something sticking out of it. 22x20."""
    c = Cv(22, 20)
    fu.part(c, lambda m: (m.rect(5, 2, 8, 10, "8d8b86"), m.v_(6, 2, 9, "b9b6ae")))
    fu.part(c, lambda m: (m.poly([(11, 6), (16, 1), (18, 3), (14, 8)], "b06a48"), m.line([(12, 6), (16, 2)], "d89a5c")))
    fu.part(c, lambda m: (m.rect(1, 7, 20, 18, "7a5438"), m.rect(1, 7, 20, 9, "a87c50"), m.h_(1, 20, 13, "57402f"), m.rect(8, 11, 13, 15, "e6c268")))
    return c


def stores(full=False):
    """Tilda's shelves by the great door: what there is of the stores, with gaps, or without them once Soot carries
    things in. 54x126, its foot on the floor."""
    import bunker
    c = Cv(54, 124)
    bunker.counter(c, 1, 0, 51, 101, 22, 4)
    r = random.Random(11)
    for row, gy in enumerate((12, 31, 50, 69)):
        for k in range(4):
            gx, kind = 7 + k * 11, (row * 3 + k) % 4
            gap = (row, k) in ((0, 3), (1, 1), (2, 0), (2, 2), (3, 1), (3, 3))
            if gap and full:
                t = ("d9742a", "c783ae", "8cc152")[(row + k) % 3]
                fu.part(c, lambda m: (m.ell(gx, gy - 6, gx + 7, gy + 2, t), m.h_(gx + 2, gx + 4, gy - 5, "ffffff")))
                c.dots([(gx + 3, gy - 8), (gx + 5, gy - 8)], "5f9a3a")
                continue
            if gap:
                c.h_(gx + 1, gx + 6, gy + 2, "8c8a66")   # where something stood
                continue
            if kind == 0:                                # a jar
                fu.part(c, lambda m: (m.rect(gx, gy - 8, gx + 7, gy + 2, "8b3f36"), m.ell(gx, gy - 10, gx + 7, gy - 7, "d0dce0"), m.v_(gx + 1, gy - 6, gy + 1, "d8604e"), m.h_(gx, gx + 7, gy - 2, "e8dcb8")))
            elif kind == 1:                              # a tin
                fu.part(c, lambda m: (m.rect(gx, gy - 7, gx + 7, gy + 2, ("d9742a", "c9a23a", "5f9a5a", "5f8aa8")[row]), m.rect(gx + 1, gy - 9, gx + 6, gy - 8, "98a6b2"), m.v_(gx + 1, gy - 6, gy + 1, "f6e8c0")))
            elif kind == 2:                              # a power cell
                fu.part(c, lambda m: (m.rect(gx + 1, gy - 8, gx + 6, gy + 2, "454d5c"), m.rect(gx + 2, gy - 10, gx + 5, gy - 9, "98a6b2"), m.rect(gx + 2, gy - 5, gx + 5, gy - 2, "46d8e0"), m.h_(gx + 2, gx + 5, gy - 5, "d2fbff")))
            else:                                        # a little chest
                fu.part(c, lambda m: (m.rect(gx - 1, gy - 6, gx + 8, gy + 2, "7a5438"), m.h_(gx - 1, gx + 8, gy - 6, "b98350"), m.v_(gx + 3, gy - 5, gy + 1, "57402f")))
    c.box(5, 78, 47, 84, "454d5c", BLACK)                # what she counts on
    for k in range(9):
        c.rect(9 + k * 4, 80, 10 + k * 4, 81, "ffb43a" if k % 4 else "46d8e0")
    return c


def crew_box(full):
    """The box by his bunk, where the crew put what they made. 32x28."""
    c = Cv(32, 28)
    fu.part(c, lambda m: (m.rect(3, 9, 28, 25, "5a3c30"), m.rect(5, 11, 26, 15, "2a1f1c")))
    if full:
        fu.part(c, lambda m: (m.rect(6, 5, 11, 14, "454d5c"), m.rect(7, 7, 10, 10, "46d8e0"), m.h_(7, 10, 7, "d2fbff")))
        fu.part(c, lambda m: (m.ell(11, 4, 20, 14, "c98a4a"), m.line([(13, 6), (17, 6)], "f0c078"), m.line([(14, 9), (18, 8)], "8a5a38")))
        fu.part(c, lambda m: (m.rect(20, 7, 25, 14, "8b3f36"), m.h_(20, 25, 7, "d0dce0"), m.v_(21, 9, 13, "d8604e")))
    fu.part(c, lambda m: (m.rect(2, 14, 29, 26, "8a5a38"), m.h_(2, 29, 14, "b98350"), m.h_(2, 29, 20, "55362a"), m.h_(2, 29, 21, "a87040"), m.v_(6, 14, 26, "55362a"), m.v_(25, 14, 26, "55362a")))
    c.rect(14, 18, 17, 21, "f7a8c0")                     # a paw on it, in the pink of the tree
    c.dots([(12, 16), (13, 16), (15, 15), (16, 15), (18, 16), (19, 16)], "f7a8c0")
    return c


def pot(full):
    """The pot they all eat from, on a small heater of its own. full: 0 empty, 1 some, 2 plenty. 34x40."""
    c = Cv(34, 40)
    CU, CUL, CUD = "a86a3a", "dc9a5c", "6f4226"
    fu.part(c, lambda m: (m.rect(6, 31, 27, 36, fu.STD), m.h_(6, 27, 31, fu.ST), m.rect(5, 36, 8, 37, fu.STDD), m.rect(25, 36, 28, 37, fu.STDD)))
    for x in range(10, 25, 4):                           # its heat
        c.rect(x, 33, x + 1, 34, fu.AM if full else "5a3c30")
    fu.part(c, lambda m: (m.poly([(5, 17), (28, 17), (29, 24), (26, 30), (7, 30), (4, 24)], CU), m.line([(7, 19), (7, 26)], CUL), m.line([(8, 19), (8, 27)], CUL), m.poly([(24, 18), (28, 18), (28, 24), (25, 29), (22, 29)], CUD)))
    for x in (1, 29):                                    # its ears
        fu.part(c, lambda m: m.rect(x, 19, x + 3, 21, CUD))
    fu.part(c, lambda m: (m.ell(3, 11, 30, 21, CUL), m.ell(5, 13, 28, 20, "2a1a18")))
    if full:
        y = 15 if full == 1 else 13
        c.ell(6, y, 27, 20, "b5602e", None)
        c.h_(9, 22, y + 1, "e09a58")
        for x, yy, t in ((9, 16, "e8a23a"), (14, 18, "7fae4a"), (19, 16, "e8dfe2"), (23, 17, "e8a23a"), (13, 15, "7fae4a"))[:3 if full == 1 else 5]:
            c.rect(x, yy, x + 2, yy + 1, t)
    if full == 2:
        for x, y in ((10, 8), (11, 5), (10, 2), (17, 9), (18, 6), (17, 3), (23, 8), (22, 5)):
            c.rect(x, y, x + 1, y + 1, (200, 210, 206, 150))
    fu.part(c, lambda m: (m.line([(22, 16), (28, 4)], "b98350", 2), m.h_(27, 29, 3, "d8a86a")))       # the ladle
    return c


def plan_table(lit):
    """The plan table. Dead it is a dusty round of black glass with a crack in it; lit, the bunker stands in the light
    over it (that is a picture of its own, plan_light). 100x46, its foot at (50, 42)."""
    c = Cv(100, 46)
    x, y = 50, 42
    fu.part(c, lambda m: (m.poly([(x - 20, y), (x - 14, y - 16), (x + 14, y - 16), (x + 20, y)], fu.STD), m.line([(x - 18, y - 1), (x - 12, y - 15)], fu.ST)))
    fu.part(c, lambda m: (m.ell(x - 46, y - 34, x + 46, y - 8, fu.STD), m.ell(x - 46, y - 37, x + 46, y - 12, fu.ST)))
    c.d.arc((x - 45, y - 36, x + 45, y - 13), 185, 265, fill=rgb(fu.STLL))
    c.ell(x - 41, y - 35, x + 41, y - 14, "0a1a24", BLACK)
    if lit:
        c.ell(x - 38, y - 33, x + 38, y - 16, "10303c")
        for q in range(-3, 4):
            c.line([(x + q * 11, y - 33 + abs(q) * 1.5), (x + q * 11, y - 16 - abs(q) * 1.5)], "1f5a68")
        for yy in (-29, -24, -20):
            c.h_(x - 34, x + 34, y + yy, "1f5a68")
        for k, xx in enumerate((-40, -20, 0, 20, 40)):
            c.rect(x + xx - 1, y - 11 + (abs(xx) // 20 - 2) * -2 - 4, x + xx + 1, y - 10 + (abs(xx) // 20 - 2) * -2 - 4, fu.CY if k % 2 == 0 else fu.AM)
    else:
        c.ell(x - 38, y - 33, x + 38, y - 16, "141c22")
        c.crack(x - 30, y - 28, 34, "46545c", 1, 0.25, 12, 2)
        c.crack(x + 4, y - 31, 16, "46545c", 0.6, 1, 13, 0)
        r = random.Random(3)
        for k in range(26):                              # years of dust
            c.dot(x + r.randint(-34, 34), y - 25 + r.randint(-6, 6), "2c3840")
        for px, py, w in ((30, 10, 9), (62, 24, 7), (70, 12, 5)):                                # and what fell on it
            fu.part(c, lambda m: (m.poly([(px, py), (px + w, py - 2), (px + w + 2, py + 3), (px + 2, py + 5)], "6a6c66"), m.h_(px + 1, px + w - 1, py, "8d8b86")))
        fu.part(c, lambda m: (m.line([(28, 30), (24, 37), (28, 43)], "9a4a3a", 1), m.line([(33, 31), (35, 39)], "c79238", 1)))   # wires hanging out
    return c


def plan_light():
    """What stands in the light over the table: the bunker, small, with its door and its tree. 100x76, its foot at (50, 72)."""
    c = Cv(100, 76)
    x, y = 50, 72
    for a, b, q in ((34, 44, 34), (22, 30, 30)):
        m = Cv(100, 76)
        m.poly([(x - a, y - 26), (x + a, y - 26), (x + b, y - 72), (x - b, y - 72)], rgb(fu.CY)[:3] + (q,))
        c.blit(m, 0, 0)

    def wire(x0, y0, x1, y1, col=fu.CY, inside=70):
        for yy in range(y0, y1 + 1):
            for xx in range(x0, x1 + 1):
                rim = xx in (x0, x1) or yy in (y0, y1)
                if rim or yy % 2:
                    c.p[xx, yy] = rgb(col)[:3] + (225 if rim else inside,)
    wire(16, 22, 36, 36)
    wire(39, 22, 59, 36)
    wire(62, 22, 84, 36)
    wire(30, 43, 70, 58, fu.CYD, 90)
    for xx in range(18, 83):
        c.p[xx, 39] = rgb(fu.CYL)[:3] + (200,)
    c.d.ellipse((69, 25, 78, 34), outline=rgb(fu.CYL))
    c.v_(50, 49, 57, fu.CYL)
    for px, py in ((46, 47), (50, 45), (54, 47), (48, 50), (53, 50)):
        c.rect(px - 1, py - 1, px + 2, py + 1, "f7a8c0")
    c.rect(20, 31, 25, 35, fu.AM)
    c.rect(43, 26, 45, 35, fu.CYL)
    c.rect(43, 30, 55, 31, fu.CYL)
    return c


def desk():
    """The low round table of the school, with what they are drawing. 56x30, its foot at (28, 27)."""
    c = Cv(56, 30)
    fu.part(c, lambda m: (m.rect(10, 18, 14, 27, "57402f"), m.rect(41, 18, 45, 27, "57402f")))
    fu.part(c, lambda m: (m.ell(2, 5, 54, 25, "8a5a38"), m.ell(3, 3, 53, 21, "b98350")))
    c.d.arc((4, 4, 52, 20), 190, 260, fill=rgb("d8a86a"))
    c.poly([(14, 8), (25, 7), (26, 13), (15, 14)], "f4f0de", "8a7a66")
    c.poly([(31, 11), (41, 10), (43, 16), (32, 17)], "f4f0de", "8a7a66")
    c.line([(17, 11), (20, 9), (23, 11)], fu.CYD)
    c.dots([(35, 13), (37, 12), (39, 13), (37, 14)], "f05a9a")
    c.rect(27, 16, 28, 18, fu.AM)
    c.line([(45, 12), (49, 11)], "8b3f36")
    return c


def feast_table():
    """The table under the tree, laid for nine. 270x58, its foot at (135, 52)."""
    c = Cv(270, 58)
    names = json.load(open(os.path.join(ART, "items.json")))["icons"]
    icons = Image.open(os.path.join(ART, "icons.png")).convert("RGBA")
    x0, x1, y = 3, 267, 14
    for x in (x0 + 10, x1 - 16):
        fu.part(c, lambda m: m.rect(x, y + 18, x + 6, y + 38, "57402f"))
    fu.part(c, lambda m: (m.rect(x0, y, x1, y + 21, "8a5a38"), m.rect(x0, y, x1, y + 17, "b98350"), m.h_(x0 + 1, x1 - 1, y + 1, "d8a86a")))
    c.rect(x0 + 40, y, x1 - 40, y + 23, "e8e2cc")        # a cloth with a hem in the pink of the tree
    c.rect(x0 + 40, y + 18, x1 - 40, y + 23, "c9c0a8")
    c.h_(x0 + 40, x1 - 40, y + 21, "f7a8c0")
    for what, x, yy in (("bread", 206, 294), ("stew", 240, 297), ("soup", 268, 294), ("pie", 320, 298), ("roast_turnip", 294, 292), ("omelette", 350, 294), ("stew", 378, 297), ("pumpkin", 404, 294), ("pie", 434, 295)):
        k = names.index(what)
        c.blit(icons.crop((k * 26, 0, k * 26 + 26, 26)), x - 13 - 185, yy - 22 - 266)
    return c


def door_lamp():
    """The lamp over the great door, as it is seen from the street: a glass sun in an iron cradle. 48x40, its middle
    at (24, 18)."""
    c = Cv(48, 40)
    fu.part(c, lambda m: (m.poly([(10, 34), (38, 34), (34, 28), (14, 28)], fu.STD), m.h_(14, 34, 28, fu.STLL), m.rect(22, 26, 26, 30, fu.ST)))
    for s in (-1, 1):
        fu.part(c, lambda m: m.line([(24 + s * 11, 32), (24 + s * 16, 24), (24 + s * 16, 14), (24 + s * 12, 7)], fu.ST, 2))
    fu.part(c, lambda m: m.ell(11, 5, 37, 31, fu.AM))
    c.ell(14, 7, 34, 27, fu.AML)
    c.ell(18, 10, 30, 22, "ffffff")
    c.d.arc((12, 6, 36, 30), 20, 110, fill=rgb("c9862a"))
    fu.part(c, lambda m: (m.rect(20, 1, 28, 5, fu.ST), m.h_(20, 28, 1, fu.STLL)))
    return c


def door_beam():
    """Its light by night: a halo, and what goes up past the roofs. 220x240, the lamp's middle at (110, 190)."""
    c = Cv(220, 240)
    for w, a in ((58, 16), (40, 20), (24, 28), (11, 44)):
        for y in range(0, 190):                          # it thins out as it climbs
            t = y / 190.0
            h = 5 + (w - 5) * (1 - t)
            for x in range(round(110 - h), round(110 + h) + 1):
                was = c.p[x, y][3]
                c.p[x, y] = rgb(fu.AML)[:3] + (min(255, was + int(a * (0.25 + 0.75 * t))),)
    for r, a in ((46, 26), (32, 34), (21, 52)):
        m = Cv(220, 240)
        m.ell(110 - r, 190 - r, 110 + r, 190 + r, rgb(fu.AML)[:3] + (a,))
        c.blit(m, 0, 0)
    return c


if __name__ == "__main__":
    put("tram", ruins.hover_tram(), (118, 94))         # the tram of the late days: no wheels, no wire
    for k in "abcd":
        im, foot = lamp(k)
        put("lamp_" + k, im, foot)
    small()
    put("stores", stores(), (27, 122))
    put("stores_full", stores(True), (27, 122))
    put("haul", haul(), (11, 19))
    put("crew_box", crew_box(False), (16, 26))
    put("crew_box_full", crew_box(True), (16, 26))
    for k in range(3):
        put("pot_%d" % k, pot(k), (17, 37))
    put("plan_table", plan_table(True), (50, 42))
    put("plan_table_dead", plan_table(False), (50, 42))
    put("plan_light", plan_light(), (50, 72))
    put("desk", desk(), (28, 27))
    put("feast_table", feast_table(), (135, 52))
    put("door_lamp", door_lamp(), (24, 18))
    put("door_beam", door_beam(), (110, 190))
    json.dump(FEET, open(os.path.join(ART, "props.json"), "w"), indent=1)
