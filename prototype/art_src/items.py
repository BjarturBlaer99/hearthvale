"""Everything small: what he holds, the pictures of what he carries, crops, what he sets down, the screen's parts."""
import json
import sys
from px import *
import future as fu
from future import CY, CYL, CYD, AM, AML, AMD, VI, VIL

K = "08080e"
ST, STL, STLL, STD = "8b969c", "b7c2c4", "e2ebe6", "565f68"
WD, WDL, WDD = "8a5a38", "b98350", "55362a"
RS, RSL, RSD = "9c4f33", "c97848", "61302a"
BR, BRL, BRD = "c79238", "f0cb6a", "7a5526"
LF, LFL, LFD = "4f8a3c", "8cc152", "2f5a34"


def new(w=20, h=20):
    return Cv(w, h)


def part(c, fn, line=K):
    m = Cv(c.w, c.h)
    fn(m)
    c.blit(m.edge(line) if line else m, 0, 0)


# ---- what he holds, lying along x, the grip at (32, 32) of a 64x64 picture (drawn in future.py)

HELD = {"rusty_sword": fu.HELD["blade"], "iron_sword": fu.HELD["nova"], "axe": fu.HELD["axe"], "pickaxe": fu.HELD["pick"], "shovel": fu.HELD["spade"], "hoe": fu.HELD["hoe"], "bow": fu.HELD["caster"]}


def held(fn):
    c = Cv(64, 64)
    part(c, fn)
    return c


def turned(c, a):
    """A picture turned by a degrees without smoothing: enlarged, turned, and each pixel voted for."""
    n = 5
    im = c.im.resize((c.w * n, c.h * n), 0)
    z = ((c.w / 2.0) + 0.5) * n
    im = im.rotate(-a, resample=0, center=(z, z))
    out = Cv(c.w, c.h)
    p = im.load()
    for y in range(c.h):
        for x in range(c.w):
            votes = {}
            for j in range(n):
                for i in range(n):
                    q = p[x * n + i, y * n + j]
                    votes[q] = votes.get(q, 0) + (1 if q[3] else 0.92)
            best = max(votes, key=votes.get)
            if best[3]:
                out.p[x, y] = best
    return out


ANGLES = 24


# ---- pictures of what he carries, 20x20

def tool_icon(fn, cut=None):
    """The tool aslant in a slot, with a piece of its handle (or blade) taken out so it fits."""
    raw = Cv(64, 64)
    fn(raw)
    if cut:
        x0, x1 = cut
        n = x1 - x0
        im = Image.new("RGBA", (64, 64))
        im.paste(raw.im.crop((0, 0, x0, 64)), (0, 0))
        im.paste(raw.im.crop((x1, 0, 64, 64)), (x0, 0))
        raw.im = im
        raw.p = im.load()
    c = turned(raw.edge(K), -45)
    im = c.im.crop(c.im.getbbox())
    o = new(26, 26)
    o.im.alpha_composite(im.crop((0, 0, min(26, im.width), min(26, im.height))), (max(0, (26 - im.width) // 2), max(0, (26 - im.height) // 2)))
    return o


CUT = {"rusty_sword": (42, 48), "iron_sword": (43, 54), "axe": (32, 40), "pickaxe": (32, 40), "shovel": (22, 38), "hoe": (28, 40), "bow": (36, 40)}


def lump(cols, bits, seed):
    """A stone with something in it."""
    c = new()
    a, l, d = cols
    part(c, lambda m: m.poly([(3, 13), (4, 7), (8, 4), (13, 4), (16, 8), (16, 14), (12, 16), (6, 16)], a))
    c.poly([(5, 8), (8, 5), (12, 5), (9, 9)], l)
    c.poly([(6, 15), (12, 15), (15, 13), (15, 10), (11, 13)], d)
    r = random.Random(seed)
    for x, y in ((6, 11), (10, 8), (12, 12), (8, 14), (13, 7)):
        if bits:
            c.rect(x, y, x + 1, y + 1, bits[0])
            c.dot(x, y, bits[1])
    return c


def bar(a, l, d):
    c = new()
    part(c, lambda m: (m.poly([(2, 12), (6, 7), (17, 7), (17, 11), (13, 16), (2, 16)], a), m.poly([(3, 12), (6, 8), (16, 8), (13, 12)], l), m.poly([(13, 13), (17, 9), (17, 11), (13, 16)], d)))
    c.h_(5, 9, 10, STLL)
    return c


def veg(body, light, dark, shape):
    c = new()
    part(c, lambda m: (m.line([(9, 6), (6, 2)], LF, 2), m.line([(10, 6), (10, 1)], LFL, 2), m.line([(11, 6), (15, 2)], LF, 2)))
    if shape == "round":
        part(c, lambda m: (m.ell(4, 6, 15, 16, body), m.line([(10, 16), (10, 18)], body), m.poly([(5, 8), (8, 7), (7, 11), (5, 11)], light), m.poly([(8, 15), (14, 12), (14, 14), (11, 16)], dark)))
    elif shape == "long":
        part(c, lambda m: (m.poly([(6, 6), (13, 6), (13, 10), (10, 18), (9, 18), (6, 10)], body), m.line([(7, 7), (8, 12)], light), m.h_(10, 12, 9, dark), m.h_(8, 9, 12, dark)))
    else:
        part(c, lambda m: (m.ell(2, 7, 17, 17, body), m.ell(6, 7, 13, 17, light), m.v_(9, 8, 16, body), m.v_(3, 10, 14, dark), m.v_(16, 10, 14, dark), m.rect(9, 4, 10, 7, WD)))
    return c


def bowl(food, light, bits=()):
    c = new()
    part(c, lambda m: (m.poly([(2, 9), (17, 9), (15, 15), (12, 17), (7, 17), (4, 15)], "8a5a38"), m.line([(3, 11), (5, 15)], WDL)))
    part(c, lambda m: (m.ell(2, 6, 17, 11, food), m.line([(4, 8), (9, 7)], light)))
    for x, y, col in bits:
        c.rect(x, y, x + 1, y + 1, col)
    c.dots([(7, 4), (8, 3), (7, 2), (12, 4), (11, 3), (12, 2)], "c8d2ce")
    return c


def packet(col, light, seed_pic):
    c = new()
    part(c, lambda m: (m.rect(4, 3, 15, 17, "d8c79c"), m.h_(4, 15, 3, "f0e6c4"), m.h_(4, 15, 5, "a88f60"), m.rect(6, 8, 13, 15, "f0e6c4")))
    seed_pic(c, col, light)
    return c


def ICONS():
    o = {}

    def add(name, fn, w=20, h=20):
        c = new(w, h)
        fn(c)
        o[name] = c

    add("coin", lambda c: (part(c, lambda m: (m.poly([(3, 6), (15, 3), (17, 13), (5, 16)], CYD), m.poly([(5, 7), (14, 5), (15, 12), (6, 14)], "2f97a8"), m.line([(3, 7), (14, 4)], CYL))), c.rect(8, 9, 11, 11, CYL), c.dots([(7, 8), (9, 7), (10, 7), (12, 8)], CYL), c.rect(4, 13, 5, 14, AM)))
    add("scrap", lambda c: (part(c, lambda m: (m.poly([(3, 15), (5, 6), (12, 4), (10, 12)], ST), m.line([(5, 7), (11, 5)], STLL))), part(c, lambda m: (m.poly([(8, 16), (11, 9), (17, 11), (15, 17)], RS), m.line([(11, 10), (16, 12)], RSL))), c.dots([(7, 9), (13, 14)], K)))
    add("wire", lambda c: (part(c, lambda m: (m.ell(3, 4, 16, 16, ST), m.ell(4, 5, 15, 15, CYD), m.ell(6, 7, 13, 13, STD), m.ell(8, 9, 11, 11, "00000a"))), c.line([(14, 15), (17, 17)], CY), c.line(arc(9.5, 10, 5, 190, 300), CYL), c.line(arc(9.5, 10, 5, 20, 80), CY), c.dot(17, 17, "ffffff")))
    add("glass", lambda c: (part(c, lambda m: (m.poly([(5, 16), (7, 5), (12, 3), (15, 9), (12, 17)], "4f8fa4"), m.poly([(7, 13), (8, 6), (11, 5)], "d8f4f0"))), c.line([(12, 6), (12, 14)], "2f6478"), c.dots([(9, 12), (10, 10), (13, 9), (11, 14)], CYL)))
    add("wood", lambda c: (part(c, lambda m: (m.poly([(2, 11), (13, 5), (16, 8), (5, 15)], WD), m.line([(3, 11), (13, 6)], WDL), m.ell(13, 5, 17, 9, "d9a86a"))), c.dot(15, 7, WDD), part(c, lambda m: (m.poly([(3, 15), (12, 11), (14, 14), (6, 18)], WD), m.line([(4, 15), (12, 12)], WDL), m.ell(11, 11, 15, 15, "d9a86a"))), c.dot(13, 13, WDD)))
    o["stone"] = lump(("8d8b86", "b9b6ae", "615f60"), None, 1)
    add("coal", lambda c: [(part(c, lambda m: (m.rect(x, y, x + 5, y + 10, STD), m.v_(x, y, y + 10, ST), m.rect(x + 1, y - 2, x + 4, y - 1, STL))), c.rect(x + 1, y + 3, x + 4, y + 7, AMD), c.rect(x + 1, y + 5 - k, x + 4, y + 7, AM), c.h_(x + 1, x + 3, y + 7 - k, AML)) for k, (x, y) in enumerate(((3, 5), (11, 7)))])
    o["copper_ore"] = lump(("7d7a78", "a5a199", "56545a"), ("d0703c", "f6b27a"), 3)
    o["iron_ore"] = lump(("5b6684", "8b9ab8", "3a4258"), ("b8d4f0", "f4fbff"), 4)
    o["copper_bar"] = bar("c0683a", "e8a06a", "7f3d28")
    o["iron_bar"] = bar("7486ac", "bcd0ec", "465272")
    o["clay"] = lump(("a8674a", "d09068", "734232"), None, 5)
    add("fibre", lambda c: (part(c, lambda m: [m.line([(10 + d, 17), (10 + d * 2, 9), (10 + d * 3, 3)], (LF, "a8b458", LFL)[i % 3], 2) for i, d in enumerate((-2, 2, -1, 1, 0))]), part(c, lambda m: m.rect(7, 12, 13, 14, "b98350"))))
    add("part", lambda c: (part(c, lambda m: (m.rect(4, 4, 15, 15, "2f5a4a"), m.h_(4, 15, 4, "4f8a6a"), [m.rect(x, y, x + 1, y + 1, BR) for x in (6, 9, 12) for y in (2, 16)], [m.rect(x, y, x + 1, y + 1, BR) for y in (6, 9, 12) for x in (2, 16)])), c.rect(7, 7, 12, 12, K), c.rect(8, 8, 11, 11, CYD), c.dots([(8, 8), (9, 8), (8, 9)], CYL), c.dots([(5, 6), (5, 13), (14, 6), (14, 13)], "8cc152")))
    add("berries", lambda c: (part(c, lambda m: (m.line([(10, 8), (8, 3)], LFD, 2), m.poly([(9, 4), (14, 1), (16, 4), (12, 6)], LFL))), [part(c, lambda m: (m.ell(x, y, x + 6, y + 6, "8a3a86"), m.rect(x + 1, y + 1, x + 2, y + 2, "d88ad0"))) for x, y in ((3, 7), (10, 7), (6, 11))]))
    add("mushroom", lambda c: (part(c, lambda m: (m.rect(8, 10, 12, 17, "d8e8dc"), m.v_(12, 11, 17, "98b4a4"))), part(c, lambda m: (m.poly([(2, 11), (4, 6), (8, 3), (12, 3), (16, 6), (18, 11)], "3f8f8a"), m.line([(5, 6), (9, 4)], "8ad8c8"))), c.dots([(7, 7), (8, 7), (12, 6), (13, 9), (5, 9)], "d8fff0")))
    add("tin", lambda c: (part(c, lambda m: (m.rect(3, 7, 16, 14, ST), m.ell(3, 4, 16, 10, STL), m.ell(3, 11, 16, 17, STD), m.rect(3, 9, 16, 13, "2f6a9a"), m.v_(4, 8, 14, STLL))), c.poly([(5, 11), (8, 9), (11, 11), (8, 13)], "f0d9a8"), c.dots([(12, 10), (12, 12), (13, 9), (13, 13), (12, 11)], "f0d9a8"), c.dot(7, 10, K), c.h_(6, 13, 6, STD)))
    o["turnip"] = veg("e8dfe2", "ffffff", "b06a96", "round")
    o["turnip"].swap((4, 6, 15, 9), {"e8dfe2": "c783ae", "ffffff": "e8b0d2"})
    o["carrot"] = veg("e8822e", "ffc070", "a8501f", "long")
    o["pumpkin"] = veg("d9742a", "f2a044", "9c4a1f", "wide")
    add("egg", lambda c: (part(c, lambda m: (m.ell(5, 3, 14, 17, "efe2ca"), m.ell(7, 5, 10, 9, "fffaf0"), m.line(arc(9.5, 10, 6, 20, 90), "c4ae90")))))
    add("bread", lambda c: (part(c, lambda m: (m.poly([(2, 14), (2, 10), (5, 6), (14, 5), (17, 8), (17, 13), (15, 15), (4, 16)], "c98a48"), m.line([(4, 8), (13, 6)], "f0c27c"), m.line([(4, 15), (15, 14)], "8a5a30"))), c.line([(6, 7), (8, 10)], "8a5a30"), c.line([(10, 6), (12, 9)], "8a5a30")))
    add("roast_turnip", lambda c: (part(c, lambda m: (m.ell(1, 11, 18, 17, STL), m.ell(3, 12, 16, 16, ST))), part(c, lambda m: (m.ell(3, 6, 10, 14, "d09a5c"), m.ell(9, 7, 16, 14, "c0803f"), m.dots([(5, 8), (6, 8), (11, 9)], "f6d49a"))), c.dots([(7, 4), (8, 3), (12, 4), (13, 3)], "c8d2ce")))
    o["stew"] = bowl("b5602e", "e09a58", ((6, 8, "e8a23a"), (11, 8, "7fae4a"), (9, 9, "e8dfe2")))
    o["soup"] = bowl("a88a62", "d9c09a", ((6, 8, "e8dcc4"), (11, 9, "7a5a3c"), (13, 7, "e8dcc4")))
    add("omelette", lambda c: (part(c, lambda m: (m.ell(1, 10, 18, 17, STL), m.ell(3, 11, 16, 16, ST))), part(c, lambda m: (m.poly([(3, 12), (5, 7), (11, 5), (16, 9), (16, 13), (9, 15)], "f2c84a"), m.line([(6, 8), (11, 6)], "fff0a0"))), c.dots([(8, 10), (12, 9), (11, 12)], LF)))
    add("pie", lambda c: (part(c, lambda m: (m.poly([(2, 10), (17, 10), (15, 16), (4, 16)], STD), m.ell(2, 6, 17, 13, "d98a3a"), m.ell(4, 7, 15, 12, "e8a85a"))), c.line([(6, 8), (13, 11)], "a8602a"), c.line([(6, 11), (13, 8)], "a8602a")))
    for n, col, hi in (("water", "4a9ac4", "b8ecf6"), ("ditch_water", "7a7a48", "b4b27a")):
        add(n, lambda c, col=col, hi=hi: (part(c, lambda m: (m.poly([(10, 2), (15, 10), (14, 15), (10, 17), (6, 15), (5, 10)], col), m.line([(8, 9), (7, 12)], hi), m.dot(8, 14, hi)))))
    add("flask", lambda c: (part(c, lambda m: (m.rect(8, 2, 11, 5, BRD), m.poly([(6, 6), (13, 6), (16, 10), (16, 15), (13, 17), (6, 17), (3, 15), (3, 10)], "5f7f6a"), m.line([(5, 9), (5, 14)], "a4c4a0"), m.h_(3, 16, 12, WD)))))
    o["turnip_seeds"] = packet("c783ae", "e8dfe2", lambda c, a, b: (c.ell(7, 9, 12, 14, b), c.rect(8, 9, 11, 10, a), c.dot(9, 8, LF)))
    o["carrot_seeds"] = packet("e8822e", "ffc070", lambda c, a, b: (c.poly([(7, 10), (12, 10), (10, 15)], a), c.dot(9, 9, LF), c.dot(8, 11, b)))
    o["pumpkin_seeds"] = packet("d9742a", "f2a044", lambda c, a, b: (c.ell(7, 10, 12, 14, a), c.v_(9, 10, 14, b), c.dot(10, 9, LF)))
    add("blossom", lambda c: (part(c, lambda m: [m.ell(10 + math.cos(math.radians(a)) * 5 - 3, 10 + math.sin(math.radians(a)) * 5 - 3, 10 + math.cos(math.radians(a)) * 5 + 3, 10 + math.sin(math.radians(a)) * 5 + 3, "f7a8c0") for a in range(-90, 270, 72)], "8a3350"), [c.line([(10, 10), (10 + math.cos(math.radians(a)) * 5, 10 + math.sin(math.radians(a)) * 5)], "e8638c") for a in range(-90, 270, 72)], c.rect(9, 9, 11, 11, "e0a83c")))
    add("watering_can", lambda c: (part(c, lambda m: (m.line([(13, 9), (17, 6)], STD, 2), m.rect(16, 3, 18, 8, ST), m.line(arc(5, 10, 4, 90, 270), STD, 2), m.rect(5, 6, 13, 16, "5f7a8c"), m.h_(5, 13, 6, "b4d0dc"), m.v_(6, 7, 15, "b4d0dc"), m.v_(13, 7, 16, "3a4e60"))), c.box(8, 8, 11, 14, CY, K), c.dot(9, 9, CYL), c.dots([(19, 3), (19, 6)], CYL)))
    add("arrow", lambda c: [(part(c, lambda m: (m.line([(3 + d, 16 + e), (11 + d, 8 + e)], WDL, 2), m.poly([(10 + d, 6 + e), (15 + d, 3 + e), (12 + d, 9 + e)], CY))), c.line([(11 + d, 7 + e), (14 + d, 4 + e)], CYL), c.dots([(3 + d, 15 + e), (5 + d, 17 + e)], STL)) for d, e in ((-1, -2), (3, 1))])
    add("bomb", lambda c: fu.charge(c, 10, 18))
    add("shield", lambda c: (part(c, lambda m: (m.poly([(3, 6), (6, 5), (6, 15), (3, 14)], STD), m.v_(4, 7, 13, STL))), c.rect(4, 9, 5, 11, CY), fu.force_shield(c, 10, 10, 17), c.dots([(16, 5), (17, 14), (18, 9)], CYL)))
    add("lantern", lambda c: (part(c, lambda m: (m.ell(4, 4, 15, 15, ST), m.poly([(1, 8), (4, 7), (4, 11), (1, 10)], STD), m.poly([(18, 8), (15, 7), (15, 11), (18, 10)], STD), m.line([(9, 4), (9, 2)], STD))), c.line(arc(9.5, 9.5, 5, 180, 280), STLL), c.ell(6, 6, 13, 13, AMD, K), c.ell(7, 7, 12, 12, AM), c.rect(8, 8, 10, 10, AML), c.dot(8, 8, "ffffff"), c.dot(9, 1, CY)))
    add("key", lambda c: (part(c, lambda m: (m.poly([(3, 5), (14, 3), (17, 14), (6, 17)], "b0843a"), m.line([(4, 5), (13, 4)], BRL))), c.poly([(6, 7), (10, 6), (11, 10), (7, 11)], K), c.poly([(7, 8), (9, 7), (10, 9), (8, 10)], CY), c.line([(8, 14), (15, 12)], BRD), c.dots([(13, 6), (13, 8)], BRL)))
    add("spring", lambda c: (part(c, lambda m: (m.ell(2, 2, 17, 17, STD), m.rect(8, 0, 11, 2, ST), m.rect(8, 17, 11, 19, ST))), c.line(arc(9.5, 9.5, 7, 180, 290), STLL), c.ell(4, 4, 15, 15, AMD, K), c.ell(5, 5, 14, 14, AM), c.ell(6, 6, 12, 12, AML), c.ell(7, 7, 10, 10, "ffffff")))
    add("heart_piece", lambda c: (part(c, lambda m: m.poly([(10, 17), (3, 10), (3, 6), (6, 3), (10, 6), (13, 3), (17, 6), (17, 10)], "d9444a")), c.poly([(5, 6), (7, 5), (6, 8)], "ffb0a8")))
    add("fence", lambda c: (part(c, lambda m: (m.rect(2, 4, 5, 17, STD), m.rect(14, 4, 17, 17, STD), m.v_(2, 4, 17, STL), m.v_(14, 4, 17, STL))), c.rect(6, 7, 13, 8, CY), c.rect(6, 12, 13, 13, CY), c.h_(6, 13, 7, CYL), c.h_(6, 13, 12, CYL), c.dots([(4, 7), (4, 12), (15, 7), (15, 12)], CYL)))
    add("plate_wall", lambda c: (part(c, lambda m: (m.rect(3, 3, 16, 17, STD), m.rect(3, 3, 16, 5, STL), m.rect(4, 7, 9, 16, RS))), c.dots([(5, 8), (14, 8), (5, 15), (14, 15)], STLL), c.v_(10, 6, 17, K)))
    add("lamp_post", lambda c: (part(c, lambda m: (m.rect(9, 8, 10, 17, STD), m.rect(6, 17, 13, 18, STD))), part(c, lambda m: m.ell(5, 1, 14, 10, AM)), c.ell(7, 3, 11, 7, AML), c.dots([(8, 4), (9, 4)], "ffffff"), c.line(arc(9.5, 5.5, 7, 150, 30), STD)))
    add("bench", lambda c: part(c, lambda m: (m.rect(2, 6, 17, 8, WDL), m.rect(2, 11, 17, 13, WD), m.rect(3, 14, 4, 17, STD), m.rect(15, 14, 16, 17, STD))))
    add("watch_fire", lambda c: (part(c, lambda m: (m.poly([(5, 18), (7, 9), (12, 9), (14, 18)], STD), m.v_(7, 10, 17, ST))), part(c, lambda m: m.poly([(9, 0), (13, 5), (10, 11), (6, 5)], AM)), c.poly([(9, 1), (9, 9), (7, 5)], AML), c.h_(8, 11, 13, AM), c.h_(8, 11, 15, AMD), c.dots([(3, 3), (16, 3), (3, 7), (16, 7)], AM)))
    add("chest", lambda c: (part(c, lambda m: (m.rect(3, 9, 16, 16, WD), m.poly([(3, 9), (4, 5), (15, 5), (16, 9)], WDL))), c.h_(3, 16, 9, K), c.rect(9, 8, 10, 11, BRL), c.v_(5, 6, 16, STD), c.v_(14, 6, 16, STD)))
    add("path", lambda c: (part(c, lambda m: m.poly([(3, 5), (15, 3), (17, 14), (5, 17)], "8d8b86")), c.line([(4, 6), (14, 4)], "b9b6ae"), c.line([(9, 5), (11, 15)], "615f60"), c.line([(5, 11), (16, 9)], "615f60")))
    add("sapling", lambda c: (part(c, lambda m: m.rect(9, 9, 10, 17, WD)), part(c, lambda m: (m.ell(5, 3, 14, 11, LF), m.ell(6, 3, 10, 7, LFL))), c.dots([(12, 6), (7, 8), (13, 9)], "f7a8c0")))
    add("hotpot", lambda c: (part(c, lambda m: (m.poly([(3, 9), (16, 9), (15, 16), (12, 17), (7, 17), (4, 16)], "a86a3a"), m.v_(5, 11, 15, "dc9a5c"), m.rect(0, 11, 2, 12, "6f4226"), m.rect(17, 11, 19, 12, "6f4226"))), part(c, lambda m: (m.ell(3, 6, 16, 11, "b5602e"), m.line([(5, 8), (9, 7)], "e09a58"))),
                              c.dots([(7, 9), (8, 9)], "e8a23a"), c.dots([(12, 8), (13, 8)], "7fae4a"), c.dots([(10, 9)], "e8dfe2"), c.h_(6, 13, 14, "a8443a"), c.dots([(7, 4), (8, 3), (7, 2), (12, 4), (11, 3), (12, 2)], "c8d2ce")))
    return o


# ---- what grows and what is set down

def crop(kind, stage):
    """24x32, its foot at (12, 28). Stages: seed, sprout, half grown, ripe, withered."""
    c = Cv(24, 32)
    if stage == 0:
        c.dots([(9, 26), (13, 27), (15, 25)], "d9c08a")
        return c
    wither = stage == 4
    a, l, d = (LF, LFL, LFD) if not wither else ("7a6440", "a08a58", "4f4230")
    if stage == 1:
        part(c, lambda m: (m.line([(12, 28), (12, 23)], a), m.poly([(12, 24), (8, 21), (9, 24)], l), m.poly([(12, 23), (16, 20), (15, 23)], l)))
        return c
    tall = {2: 0.65, 3: 1.0, 4: 0.6}[stage]
    if kind == "turnip":
        for ang, ln in ((-150, 12), (-30, 12), (-125, 15), (-55, 15), (-90, 17)):
            t = math.radians(ang)
            x, y = 12 + math.cos(t) * ln * tall, 25 + math.sin(t) * ln * tall
            part(c, lambda m: (m.line([(12, 25), (x, y)], a, 2), m.ell(x - 3, y - 3, x + 3, y + 3, a), m.line([(x - 1, y - 2), (x + 1, y - 2)], l)))
        if stage == 3:
            part(c, lambda m: (m.ell(6, 22, 17, 30, "e8dfe2"), m.rect(7, 22, 16, 24, "c783ae"), m.dots([(9, 23), (10, 23)], "f2c4e0")))
    elif kind == "carrot":
        for ang, ln in ((-145, 11), (-35, 11), (-120, 16), (-60, 16), (-90, 18), (-105, 13), (-75, 13)):
            t = math.radians(ang)
            pts = [(12 + math.cos(t) * ln * tall * q, 26 + math.sin(t) * ln * tall * q) for q in (0, 0.5, 1)]
            part(c, lambda m: (m.line(pts, a, 1), [m.rect(p[0] - 1, p[1] - 1, p[0] + 1, p[1], l if i else a) for i, p in enumerate(pts[1:])]))
        if stage == 3:
            part(c, lambda m: (m.poly([(8, 24), (16, 24), (15, 29), (9, 29)], "e8822e"), m.h_(9, 12, 25, "ffc070")))
    else:
        for x, y in ((5, 22), (19, 22), (8, 17), (16, 16), (12, 21)):
            x, y = 12 + (x - 12) * (0.6 + tall * 0.4), 26 + (y - 26) * tall
            part(c, lambda m: (m.line([(12, 27), (x, y)], d), m.poly([(x - 4, y + 1), (x - 3, y - 3), (x, y - 4), (x + 3, y - 3), (x + 4, y + 1), (x, y + 3)], a), m.line([(x - 2, y - 2), (x, y - 3)], l)))
        if stage == 3:
            part(c, lambda m: (m.ell(3, 19, 20, 30, "d9742a"), m.ell(8, 19, 15, 30, "f2a044"), m.v_(11, 20, 29, "d9742a"), m.rect(11, 16, 12, 19, WD), m.v_(4, 23, 27, "9c4a1f")))
    return c


def wild(k):
    """The plants that had the beds to themselves, as in the garden's picture. 28x32, foot (14, 28)."""
    c = Cv(28, 32)
    r = random.Random(k + 3)
    n = (9, 7, 7, 5)[k]
    for i in range(n):
        ang = -165 + 150 * i / (n - 1) + r.uniform(-6, 6)
        t = math.radians(ang)
        ln = (15, 13, 12, 9)[k] * (1.15 - abs(ang + 90) / 210.0)
        x, y = 14 + math.cos(t) * ln, 26 + math.sin(t) * ln
        mx, my = 14 + math.cos(t) * ln * 0.55, 25 + math.sin(t) * ln * 0.75
        part(c, lambda m: (m.line([(14, 27), (mx, my), (x, y + (3 if abs(ang + 90) > 45 else 0))], ("3f7a4a", "5a9a4a", "8cc152")[i % 3], 2)), "1c3a2c")
    if k in (1, 2):
        col, hi = ("f08aa0", "ffd3df") if k == 1 else ("f2b236", "fff0a0")
        for x, y in (((8, 8), (17, 5)) if k == 1 else ((14, 6),)):
            c.line([(14, 24), (x + 1, y + 3)], "3f7a4a")
            part(c, lambda m: (m.rect(x, y, x + 3, y + 3, col), m.dots([(x, y), (x + 1, y)], hi)))
    return c


def placed(name, k=0):
    """What he builds, in cells of 24. Its foot is at the middle of the cell's lower edge."""
    c = Cv(48, 72)
    x, y = 24, 68

    def fence(m):
        for px in (x - 11, x + 7):
            m.rect(px, y - 25, px + 3, y, STD)
            m.v_(px, y - 25, y, STL)
            m.v_(px + 3, y - 24, y, "2a303c")
            m.rect(px - 1, y - 2, px + 4, y, "2a303c")
    if name == "fence":
        for py in (y - 21, y - 14, y - 7):               # three bars of light between two posts
            for q, al in ((-1, 90), (2, 90)):
                m = Cv(48, 72)
                m.h_(x - 12, x + 11, py + q, rgb(CY)[:3] + (al,))
                c.blit(m, 0, 0)
            c.h_(x - 12, x + 11, py, CYL)
            c.h_(x - 12, x + 11, py + 1, CY)
        part(c, fence)
        for px in (x - 10, x + 8):
            for py in (y - 21, y - 14, y - 7):
                c.rect(px, py, px + 1, py + 1, CYL)
    elif name == "plate_wall":
        c.rect(x - 12, y - 34, x + 11, y, K)
        c.rect(x - 12, y - 33, x + 11, y - 26, STL)
        c.h_(x - 12, x + 11, y - 33, STLL)
        c.rect(x - 12, y - 24, x + 11, y - 1, STD)
        c.rect(x - 11, y - 23, x - 1, y - 2, "6d777d")
        c.rect(x + 1, y - 23, x + 10, y - 2, "7a4a38")
        c.mottle((x - 12, y - 33, x + 11, y - 2), {"6d777d": RS, STL: "9aa6a8"}, 5, 0.34, 8)
        c.mottle((x - 12, y - 33, x + 11, y - 2), {"7a4a38": RSL}, 5, 0.30, 9)
        c.v_(x, y - 24, y, K)
        for py in (y - 21, y - 13, y - 5):
            c.dots([(x - 9, py), (x - 3, py), (x + 3, py), (x + 9, py)], STLL)
    elif name == "lamp_post":
        part(c, lambda m: (m.rect(x - 2, y - 46, x + 1, y - 2, STD), m.v_(x - 1, y - 46, y - 3, STL), m.poly([(x - 6, y), (x - 3, y - 5), (x + 2, y - 5), (x + 5, y)], STD), m.h_(x - 3, x + 2, y - 5, STL)))
        for py in (y - 36, y - 26, y - 16):
            c.h_(x - 2, x + 1, py, AM)
        part(c, lambda m: m.line(arc(x - 0.5, y - 54, 9, 140, 40, 14), STD, 2))
        part(c, lambda m: m.ell(x - 7, y - 62, x + 6, y - 49, AM))
        c.ell(x - 5, y - 60, x + 3, y - 52, "ffd45e")
        c.ell(x - 4, y - 59, x + 1, y - 54, AML)
        c.rect(x - 3, y - 58, x - 1, y - 56, "ffffff")
    elif name == "bench":
        part(c, lambda m: (m.rect(x - 11, y - 5, x - 9, y, STD), m.rect(x + 8, y - 5, x + 10, y, STD), m.rect(x - 12, y - 19, x + 11, y - 15, "a06c42"), m.rect(x - 12, y - 13, x + 11, y - 10, WD), m.rect(x - 12, y - 8, x + 11, y - 4, "a06c42"), m.h_(x - 12, x + 11, y - 19, WDL), m.h_(x - 12, x + 11, y - 8, WDL)))
        c.v_(x - 10, y - 19, y - 9, STD)
        c.v_(x + 9, y - 19, y - 9, STD)
    elif name == "watch_fire":
        lift = (0, 1, 2, 1)[k]                             # a ward beacon: a splinter of light that hangs over its foot
        part(c, lambda m: (m.poly([(x - 10, y), (x - 6, y - 15), (x + 5, y - 15), (x + 9, y)], STD), m.line([(x - 9, y - 1), (x - 5, y - 14)], STL), m.rect(x - 7, y - 18, x + 6, y - 15, ST), m.h_(x - 7, x + 6, y - 18, STLL)))
        for q in range(3):
            c.h_(x - 4 - q, x + 3 + q, y - 12 + q * 4, AM if (q + k) % 3 else AML)
        for q, al in ((9, 70), (6, 110)):
            m = Cv(48, 72)
            m.ell(x - q - 1, y - 31 - lift - q, x + q, y - 31 - lift + q, rgb(AM)[:3] + (al,))
            c.blit(m, 0, 0)
        part(c, lambda m: m.poly([(x - 1, y - 45 - lift), (x + 5, y - 32 - lift), (x - 1, y - 21 - lift), (x - 7, y - 32 - lift)], AM), AMD)
        c.poly([(x - 1, y - 44 - lift), (x - 1, y - 23 - lift), (x - 6, y - 32 - lift)], AML)
        c.line([(x - 1, y - 43 - lift), (x - 1, y - 24 - lift)], "ffffff")
        for q in range(3):                                 # sparks that go round it
            a = math.radians(q * 120 + k * 30)
            c.rect(x - 1 + math.cos(a) * 13, y - 32 - lift + math.sin(a) * 5, x + math.cos(a) * 13, y - 31 - lift + math.sin(a) * 5, AML)
    elif name in ("chest", "chest_open"):
        part(c, lambda m: (m.rect(x - 11, y - 12, x + 10, y, WD), m.h_(x - 11, x + 10, y - 6, WDD), m.h_(x - 11, x + 10, y, WDD)))
        if name == "chest":
            part(c, lambda m: (m.poly([(x - 11, y - 13), (x - 10, y - 19), (x - 7, y - 21), (x + 6, y - 21), (x + 9, y - 19), (x + 10, y - 13)], "a06c42"), m.h_(x - 7, x + 6, y - 20, WDL)))
        else:
            part(c, lambda m: (m.rect(x - 11, y - 27, x + 10, y - 20, "a06c42"), m.rect(x - 11, y - 19, x + 10, y - 13, "1a1216")))
            c.h_(x - 10, x + 9, y - 26, WDL)
        for px in (x - 8, x + 6):
            c.rect(px, y - (20 if name == "chest" else 26), px + 1, y, STD)
        c.rect(x - 2, y - 14, x + 1, y - 9, BRL)
        c.rect(x - 1, y - 12, x, y - 10, K)
    elif name == "path":
        for i, pts in enumerate((((-12, -23), (-2, -23), (-1, -13), (-12, -12)), ((0, -23), (11, -23), (11, -15), (1, -13)), ((-12, -10), (-3, -11), (-4, 0), (-12, 0)), ((-1, -11), (11, -13), (11, 0), (-2, 0)))):
            c.poly([(x + a, y + b) for a, b in pts], ("8a8780", "7d7a76", "96928a", "858279")[i], "55525a")
            c.line([(x + pts[0][0] + 1, y + pts[0][1] + 1), (x + pts[1][0] - 1, y + pts[1][1] + 1)], "b2aea4")
    elif name.startswith("sapling"):
        s = int(name[-1])
        if s == 0:
            part(c, lambda m: (m.line([(x, y), (x, y - 12)], WD, 2), m.poly([(x, y - 9), (x - 6, y - 14), (x - 2, y - 13)], LFL), m.poly([(x, y - 11), (x + 6, y - 16), (x + 2, y - 14)], LF)))
        else:
            h = (0, 24, 34)[s]
            part(c, lambda m: (m.rect(x - 2, y - h, x + 1, y, WD), m.v_(x - 1, y - h, y, WDL), m.line([(x, y - h + 6), (x - 8, y - h - 6)], WD, 2), m.line([(x, y - h + 8), (x + 9, y - h - 4)], WD, 2)))
            rr = (0, 9, 14)[s]
            part(c, lambda m: (m.ell(x - rr, y - h - rr - 4, x + rr, y - h + rr // 2, LF), m.ell(x - rr - 5, y - h - rr // 2, x, y - h + rr // 2 + 3, LF), m.ell(x, y - h - rr // 2 - 1, x + rr + 5, y - h + rr // 2 + 2, LF)))
            c.mottle((0, 0, 47, 71), {LF: LFL}, 4, 0.36, 3)
            c.mottle((0, y - h, 47, 71), {LF: LFD}, 4, 0.42, 4)
            if s == 2:
                for i, (a, b) in enumerate(((-12, -36), (-3, -45), (8, -40), (14, -33), (2, -34), (-8, -28), (10, -27))):
                    part(c, lambda m: (m.rect(x + a, y + b, x + a + 3, y + b + 3, "f7a8c0"), m.dot(x + a + 1, y + b + 1, "e0a83c")), "8a3350")
    elif name == "nest":
        part(c, lambda m: (m.ell(x - 14, y - 12, x + 13, y, "b98a48"), m.ell(x - 10, y - 11, x + 9, y - 4, "6b4a2c")))
        r = random.Random(4)
        for i in range(26):
            a = r.uniform(0, math.tau)
            px, py = x + math.cos(a) * 12, y - 6 + math.sin(a) * 5
            c.line([(px, py), (px + r.uniform(-4, 4), py + r.uniform(-2, 2))], r.choice(("e0b86a", "8f6a38", "d0a050")))
        if k:
            part(c, lambda m: (m.ell(x - 5, y - 12, x + 2, y - 4, "efe2ca"), m.rect(x - 3, y - 10, x - 2, y - 9, "ffffff")))
    elif name == "crate":
        part(c, lambda m: (m.rect(x - 13, y - 26, x + 12, y, "7a5438"), m.rect(x - 13, y - 26, x + 12, y - 18, "a87c50")))
        c.h_(x - 13, x + 12, y - 17, K)
        for px in (x - 13, x + 9):
            c.rect(px, y - 16, px + 3, y, "a06c42")
        c.rect(x - 13, y - 3, x + 12, y, "a06c42")
        c.line([(x - 9, y - 4), (x + 8, y - 15)], "a06c42", 3)
        c.line([(x - 13, y - 22), (x + 12, y - 22)], "7a5438")
        c.dots([(x - 11, y - 14), (x + 10, y - 14), (x - 11, y - 2), (x + 10, y - 2)], STLL)
        c.rect(x - 4, y - 13, x + 3, y - 7, "e6c268")
        c.poly([(x, y - 13), (x - 3, y - 9), (x, y - 9), (x - 1, y - 7), (x + 3, y - 11), (x, y - 11)], "4a2c20")
    elif name in ("plate", "plate_down"):
        d = 0 if name == "plate" else 2
        c.poly([(x - 16, y - 4), (x - 12, y - 18), (x + 11, y - 18), (x + 15, y - 4)], "20302c", K)
        c.poly([(x - 14, y - 7 + d), (x - 11, y - 18 + d), (x + 10, y - 18 + d), (x + 13, y - 7 + d)], "a8702e" if not d else "5f9a5a", K)
        c.line([(x - 10, y - 17 + d), (x + 9, y - 17 + d)], "f0c060" if not d else "b4e08a")
        c.poly([(x, y - 16 + d), (x - 4, y - 12 + d), (x, y - 12 + d), (x - 1, y - 9 + d), (x + 4, y - 14 + d), (x, y - 13 + d)], "4a2c20")
    elif name in ("strongbox", "strongbox_open"):
        part(c, lambda m: (m.rect(x - 15, y - 20, x + 14, y, STD), m.rect(x - 15, y - 28, x + 14, y - 20, ST if name == "strongbox" else "15151c"), m.h_(x - 15, x + 14, y - 28, STLL)))
        c.h_(x - 15, x + 14, y - 20, K)
        c.mottle((x - 15, y - 28, x + 14, y), {STD: RS, ST: "a0aaa8"}, 5, 0.3, 12)
        c.box(x - 6, y - 16, x + 5, y - 6, "0a1a24", K)
        c.rect(x - 4, y - 14, x + 3, y - 12, "ff5a3a" if name == "strongbox" else "8fe04a")
        c.rect(x - 4, y - 10, x + 3, y - 8, BR)
        c.dots([(x - 13, y - 18), (x + 12, y - 18), (x - 13, y - 2), (x + 12, y - 2)], STLL)
    elif name == "bigrubble":
        r = random.Random(6)
        for i in range(34):
            a = r.uniform(0, 1)
            w = 21 * (1 - a * 0.75)
            px, py = x + r.uniform(-w, w), y - 4 - a * 30
            s = r.randint(4, 8)
            col, hi = r.choice((("8a4636", "b86a4c"), ("77747a", "a09c98"), ("6b3a34", "96523f"), ("8d8b86", "bcb8ae")))
            part(c, lambda m: (m.poly([(px - s, py + s * 0.5), (px - s * 0.7, py - s * 0.6), (px + s * 0.5, py - s * 0.7), (px + s, py + s * 0.4)], col), m.line([(px - s * 0.6, py - s * 0.5), (px + s * 0.4, py - s * 0.6)], hi)))
        c.line([(x - 6, y - 30), (x + 2, y - 18), (x - 3, y - 8)], K, 2)
    elif name == "hole":
        c.ell(x - 11, y - 18, x + 10, y - 3, "2a1c1c", "17101a")
        c.line(arc(x, y - 11, 9, 20, 160), "6b4a3a")
        c.ell(x - 7, y - 15, x + 6, y - 6, "1a1216")
    return c


PLACED = ["fence", "plate_wall", "lamp_post", "bench", "chest", "chest_open", "path", "sapling0", "sapling1", "sapling2", "crate", "plate", "plate_down", "strongbox", "strongbox_open", "bigrubble", "hole"]


# ---- the screen's own parts

def heart(k):
    c = Cv(15, 14)
    pts = [(7, 12), (1, 6), (1, 3), (3, 1), (5, 1), (7, 3), (9, 1), (11, 1), (13, 3), (13, 6)]
    c.poly(pts, "3a1c28", K)
    c.poly([(7, 11), (2, 6), (2, 3), (4, 2), (7, 5), (10, 2), (12, 3), (12, 6)], "4a2430")
    if k:
        full = [(7, 11), (2, 6), (2, 3), (3, 2), (5, 2), (7, 4), (9, 2), (11, 2), (12, 3), (12, 6)]
        m = Cv(15, 14)
        m.poly(full, "d9343f")
        m.dots([(3, 3), (4, 3), (3, 4)], "ffb0a8")
        m.line([(7, 11), (11, 7)], "98203a")
        if k == 1:
            m.rect(8, 0, 14, 13, None)
        c.blit(m, 0, 0)
    c.line(pts + [pts[0]], K)
    return c


def ui():
    strip([heart(k) for k in range(3)], 15, 14).save("ui/hearts")
    # the frame of every box: riveted steel round a dark inside, cut in nine by the game
    c = Cv(32, 32)
    c.rect(1, 0, 30, 31, K)
    c.rect(0, 1, 31, 30, K)
    c.rect(1, 1, 30, 30, "4d6a5a")
    c.h_(2, 29, 1, "9ab896")
    c.v_(1, 2, 29, "7a9a80")
    c.h_(2, 29, 30, "2c4038")
    c.v_(30, 2, 29, "2c4038")
    c.rect(4, 4, 27, 27, K)
    c.rect(5, 5, 26, 26, "141c20")
    c.h_(5, 26, 5, "0c1114")
    for x, y in ((3, 3), (28, 3), (3, 28), (28, 28)):
        c.rect(x - 1, y - 1, x + 1, y + 1, "c98f3a")
        c.dot(x - 1, y - 1, "ffe08a")
        c.dot(x + 1, y + 1, "7a4c22")
    c.save("ui/panel")
    for name, rim, hi, bg in (("slot", "3f574c", "6a8a72", "151d21"), ("slot_on", "d9973a", "ffe28a", "2a2a20")):
        c = Cv(28, 28)
        c.rect(1, 0, 26, 27, K)
        c.rect(0, 1, 27, 26, K)
        c.rect(1, 1, 26, 26, rim)
        c.h_(1, 26, 1, hi)
        c.v_(1, 1, 26, hi)
        c.rect(3, 3, 24, 24, K)
        c.rect(4, 4, 24, 24, bg)
        c.save("ui/" + name)
    c = Cv(9, 9)                                          # the pointer beside a line: a paw
    c.ell(2, 3, 7, 8, "ffe28a")
    c.dots([(0, 3), (1, 3), (1, 2), (3, 0), (3, 1), (4, 0), (4, 1), (6, 1), (7, 1), (7, 2), (8, 3), (8, 4)], "ffe28a")
    c.save("ui/paw")
    c = Cv(27, 27)                                        # the dial of the hours
    c.ell(0, 0, 26, 26, "b98a3e", K)
    c.ell(3, 3, 23, 23, "151d28", K)
    c.d.pieslice((4, 4, 22, 22), 180, 360, fill=rgb("5f9ab0"))
    c.h_(4, 22, 13, "c98a42")
    c.line(arc(13, 13, 12, 190, 290), "ffe08a")
    c.save("ui/dial")
    for name, col, hi in (("bolt", "f2b236", "fff29a"), ("drop", "4a9ac4", "b8ecf6")):
        c = Cv(11, 13)
        if name == "bolt":
            part(c, lambda m: m.poly([(6, 1), (2, 7), (5, 7), (4, 11), (8, 5), (5, 5), (7, 1)], col))
            c.dot(5, 3, hi)
        else:
            part(c, lambda m: (m.poly([(5, 1), (8, 6), (8, 9), (5, 11), (2, 9), (2, 6)], col), m.v_(4, 6, 8, hi)))
        c.save("ui/" + name)
    # light: hard rings, as the pictures have
    for n, rad in (("glow", 64),):
        c = Cv(rad * 2, rad * 2)
        for y in range(rad * 2):
            for x in range(rad * 2):
                d = math.hypot(x + 0.5 - rad, y + 0.5 - rad) / rad
                if d < 1.0:
                    v = 255 if d < 0.50 else (150 if d < 0.76 else 70)
                    c.p[x, y] = (255, 255, 255, v)
        c.save("ui/" + n)


def wall(way):
    """The force shield as it stands before him, 48x48, its middle at (24, 24). Facing down, up, or right."""
    c = Cv(48, 48)
    lit = lambda col, al: rgb(col)[:3] + (al,)
    if way == "side":
        for r, al in ((13, 26), (10, 40), (7, 60)):
            m = Cv(48, 48)
            m.poly([(24 + 6 * math.sin(math.pi * q / 12) - (r - 7), 6 + 3 * q) for q in range(13)] + [(24 + 6 * math.sin(math.pi * q / 12), 6 + 3 * q) for q in range(12, -1, -1)], lit(CY, al))
            c.blit(m, 0, 0)
        pts = [(24 + int(6 * math.sin(math.pi * q / 12)), 6 + 3 * q) for q in range(13)]
        c.line(pts, CY, 3)
        c.line([(x + 1, y) for x, y in pts[1:-1]], CYL)
        c.dots([(x + 1, y) for x, y in pts[4:9]], "ffffff")
    else:
        pts = [(24 + int(17 * math.cos(math.pi * q / 12)), 18 + int(6 * math.sin(math.pi * q / 12))) for q in range(13)]
        low = [(x, y + 18) for x, y in pts]
        m = Cv(48, 48)
        m.poly(pts + low[::-1], lit(CY, 74 if way == "down" else 48))
        c.blit(m, 0, 0)
        for q in range(1, 12, 2):                        # cells of light
            c.line([pts[q], low[q]], lit(CY, 120))
        c.line([(x, y + 9) for x, y in pts], lit(CY, 120))
        c.line(pts, CYL)
        c.line(low, CY, 2)
        c.line([pts[0], low[0]], CY)
        c.line([pts[-1], low[-1]], CY)
        c.dots(pts[5:8], "ffffff")
    return c


def drone(k):
    """The lamp drone that hangs by his ear, 16x16."""
    c = Cv(16, 16)
    fu.orb(c, 8, 8)
    c.dot(8, 2 + k, CY)
    return c


if __name__ == "__main__":
    os.makedirs(os.path.join(ART, "held"), exist_ok=True)
    strip([wall(w) for w in ("down", "up", "side")], 48, 48).save("held/shield")
    strip([drone(k) for k in range(2)], 16, 16).save("held/drone")
    for n, fn in HELD.items():
        base = held(fn)
        strip([turned(base, 360.0 * k / ANGLES) for k in range(ANGLES)], 64, 64).save("held/" + n)
    for n, fn in fu.CREW_HELD.items():                   # what the crew carry when they come along
        base = held(fn)
        strip([turned(base, 360.0 * k / ANGLES) for k in range(ANGLES)], 64, 64).save("held/" + n)
    icons = ICONS()
    for n, fn in HELD.items():
        icons[n] = tool_icon(fn, CUT[n])
    names = list(icons)
    sheet = Cv(26 * len(names), 26)
    for i, n in enumerate(names):
        c = icons[n]
        sheet.blit(c, i * 26 + (26 - c.w) // 2, (26 - c.h) // 2)
    sheet.save("icons")
    crops = ["turnip", "carrot", "pumpkin"]
    s = Cv(24 * 5, 32 * 3)
    for j, n in enumerate(crops):
        for k in range(5):
            s.blit(crop(n, k), k * 24, j * 32)
    s.save("crops")
    strip([wild(k) for k in range(4)], 28, 32).save("wild")
    strip([placed(n) for n in PLACED], 48, 72).save("placed")
    strip([placed("watch_fire", k) for k in range(4)], 48, 72).save("fire")
    strip([placed("nest", k) for k in range(2)], 48, 72).save("nest")
    c = Cv(13, 12)
    part(c, lambda m: [m.rect(6 + round(math.cos(math.radians(a)) * 3) - 1, 5 + round(math.sin(math.radians(a)) * 3) - 1, 6 + round(math.cos(math.radians(a)) * 3) + 1, 5 + round(math.sin(math.radians(a)) * 3) + 1, "f7a8c0") for a in range(-90, 270, 72)], "8a3350")
    c.dots([(6, 3), (4, 5), (8, 5)], "ffd3df")
    c.dots([(6, 5), (6, 6)], "e0a83c")
    c.save("petal")
    ui()
    json.dump({"icons": names, "placed": PLACED, "crops": crops, "angles": ANGLES}, open(os.path.join(ART, "items.json"), "w"))
    if len(sys.argv) > 1:
        big = Image.new("RGB", (1900, 1130), (70, 78, 74))
        for i, n in enumerate(names):
            f = sheet.im.crop((i * 26, 0, i * 26 + 26, 26)).resize((78, 78), 0)
            big.paste(f, ((i % 24) * 79, (i // 24) * 80), f)
        for i, n in enumerate(HELD):
            f = Image.open(os.path.join(ART, "held", n + ".png")).crop((0, 0, 64 * 5, 64)).resize((640, 128), 0)
            big.paste(f, ((i % 3) * 630, 160 + (i // 3) * 110), f)
        for i, n in enumerate(("shield", "drone")):
            f = Image.open(os.path.join(ART, "held", n + ".png"))
            f = f.resize((f.width * 3, f.height * 3), 0)
            big.paste(f, (1000 + i * 450, 340), f)
        f = s.im.resize((s.w * 3, s.h * 3), 0)
        big.paste(f, (0, 490), f)
        for i, (p, fw) in enumerate((("wild", 28), ("hen", 20))):
            f = Image.open(os.path.join(ART, p + ".png"))
            f = f.resize((f.width * 3, f.height * 3), 0)
            big.paste(f, (380, 490 + i * 110), f)
        f = Image.open(os.path.join(ART, "placed.png"))
        f = f.crop((0, 0, 48 * 9, 72)).resize((48 * 27, 216), 0)
        big.paste(f, (740, 480), f)
        f = Image.open(os.path.join(ART, "placed.png"))
        f = f.crop((48 * 9, 0, 48 * 17, 72)).resize((48 * 24, 216), 0)
        big.paste(f, (740, 700), f)
        for i, p in enumerate(("fire", "nest")):
            f = Image.open(os.path.join(ART, p + ".png"))
            f = f.resize((f.width * 3, f.height * 3), 0)
            big.paste(f, (i * 600, 900), f)
        x = 1000
        for p in ("hearts", "panel", "slot", "slot_on", "paw", "dial", "bolt", "drop"):
            f = Image.open(os.path.join(ART, "ui", p + ".png"))
            f = f.resize((f.width * 3, f.height * 3), 0)
            big.paste(f, (x, 960), f)
            x += f.width + 10
        big.save(sys.argv[1])
