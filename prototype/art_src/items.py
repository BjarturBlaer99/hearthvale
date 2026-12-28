"""Everything small: what he holds, the pictures of what he carries, crops, what he sets down, the screen's parts."""
import json
import sys
from px import *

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


# ---- what he holds, lying along x, the grip at (32, 32) of a 64x64 picture

def held(fn):
    c = Cv(64, 64)
    part(c, fn)
    return c


def h_rusty(m):
    m.rect(27, 31, 34, 33, WDD)
    m.dots([(28, 31), (30, 31), (32, 31)], WDL)
    m.rect(35, 28, 36, 36, STD)
    m.poly([(37, 30), (56, 30), (60, 32), (57, 34), (37, 34)], ST)
    m.h_(37, 56, 30, STLL)
    m.h_(37, 57, 34, STD)
    m.dots([(42, 32), (43, 33), (49, 31), (50, 32), (54, 33), (41, 33)], RS)
    m.dot(47, 34, None)


def h_iron(m):
    m.rect(26, 31, 34, 33, "27407c")
    m.dots([(28, 31), (30, 32), (32, 33)], "5f8fd8")
    m.rect(24, 30, 25, 34, BR)
    m.rect(35, 26, 37, 38, BR)
    m.v_(35, 26, 38, BRL)
    m.poly([(38, 29), (59, 29), (63, 32), (59, 35), (38, 35)], STL)
    m.h_(38, 59, 29, STLL)
    m.h_(38, 58, 30, STLL)
    m.h_(39, 57, 32, STD)
    m.h_(38, 59, 35, ST)


def h_axe(m):
    m.rect(24, 31, 52, 33, WD)
    m.h_(24, 52, 31, WDL)
    m.poly([(44, 31), (43, 24), (47, 20), (54, 21), (56, 25), (52, 31)], ST)
    m.line([(44, 24), (47, 21), (54, 22)], STLL)
    m.rect(45, 30, 52, 34, STD)


def h_pick(m):
    m.rect(24, 31, 50, 33, WD)
    m.h_(24, 50, 31, WDL)
    m.poly([(47, 16), (50, 20), (52, 27), (53, 32), (52, 37), (50, 44), (47, 48), (48, 42), (48, 37), (48, 27), (48, 22)], ST)
    m.line([(48, 18), (51, 25), (52, 32)], STLL)
    m.rect(47, 29, 50, 35, STD)


def h_shovel(m):
    m.rect(18, 31, 44, 33, WD)
    m.h_(18, 44, 31, WDL)
    m.rect(15, 28, 17, 36, WDD)
    m.poly([(45, 27), (54, 27), (60, 32), (54, 37), (45, 37)], ST)
    m.line([(46, 28), (54, 28), (59, 32)], STLL)
    m.h_(45, 53, 32, STD)


def h_hoe(m):
    m.rect(20, 31, 52, 33, WD)
    m.h_(20, 52, 31, WDL)
    m.poly([(50, 30), (55, 30), (55, 42), (52, 44), (50, 40)], ST)
    m.v_(54, 31, 42, STLL)


HELD = {"rusty_sword": h_rusty, "iron_sword": h_iron, "axe": h_axe, "pickaxe": h_pick, "shovel": h_shovel, "hoe": h_hoe}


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


CUT = {"rusty_sword": (44, 50), "iron_sword": (44, 56), "axe": (26, 36), "pickaxe": (26, 36), "shovel": (20, 38), "hoe": (22, 36)}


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

    add("coin", lambda c: (part(c, lambda m: (m.poly([(4, 5), (15, 3), (16, 13), (5, 16)], "c9a25a"), m.line([(5, 6), (14, 4)], "f0d898"))), c.line([(7, 8), (13, 7)], "6a4a28"), c.line([(7, 11), (12, 10)], "6a4a28"), c.rect(13, 11, 14, 12, "b3432f")))
    add("scrap", lambda c: (part(c, lambda m: (m.poly([(3, 15), (5, 6), (12, 4), (10, 12)], ST), m.line([(5, 7), (11, 5)], STLL))), part(c, lambda m: (m.poly([(8, 16), (11, 9), (17, 11), (15, 17)], RS), m.line([(11, 10), (16, 12)], RSL))), c.dots([(7, 9), (13, 14)], K)))
    add("wire", lambda c: (part(c, lambda m: (m.ell(3, 4, 16, 16, "c0683a"), m.ell(5, 6, 14, 14, "8a4428"), m.ell(6, 7, 13, 13, "e0945a"), m.ell(8, 9, 11, 11, "00000a"))), c.line([(14, 15), (17, 17)], "e0945a"), c.line(arc(9.5, 10, 6, 190, 280), "f6bd8a")))
    add("glass", lambda c: (part(c, lambda m: (m.poly([(5, 16), (7, 5), (12, 3), (15, 9), (12, 17)], "8fc6cc"), m.poly([(7, 13), (8, 6), (11, 5)], "d8f4f0"))), c.line([(12, 6), (12, 14)], "5f99a4")))
    add("wood", lambda c: (part(c, lambda m: (m.poly([(2, 11), (13, 5), (16, 8), (5, 15)], WD), m.line([(3, 11), (13, 6)], WDL), m.ell(13, 5, 17, 9, "d9a86a"))), c.dot(15, 7, WDD), part(c, lambda m: (m.poly([(3, 15), (12, 11), (14, 14), (6, 18)], WD), m.line([(4, 15), (12, 12)], WDL), m.ell(11, 11, 15, 15, "d9a86a"))), c.dot(13, 13, WDD)))
    o["stone"] = lump(("8d8b86", "b9b6ae", "615f60"), None, 1)
    o["coal"] = lump(("33353f", "5c606c", "1c1d25"), ("4a4d58", "8f95a4"), 2)
    o["copper_ore"] = lump(("7d7a78", "a5a199", "56545a"), ("d0703c", "f6b27a"), 3)
    o["iron_ore"] = lump(("77777c", "a09f9f", "525158"), ("b9c8d2", "f0f8f8"), 4)
    o["copper_bar"] = bar("c0683a", "e8a06a", "7f3d28")
    o["iron_bar"] = bar("8b969c", "c4d0d0", "565f68")
    o["clay"] = lump(("a8674a", "d09068", "734232"), None, 5)
    add("fibre", lambda c: (part(c, lambda m: [m.line([(10 + d, 17), (10 + d * 2, 9), (10 + d * 3, 3)], (LF, "a8b458", LFL)[i % 3], 2) for i, d in enumerate((-2, 2, -1, 1, 0))]), part(c, lambda m: m.rect(7, 12, 13, 14, "b98350"))))
    add("part", lambda c: (part(c, lambda m: ([m.rect(9 + round(math.cos(math.radians(a)) * 6) - 1, 9 + round(math.sin(math.radians(a)) * 6) - 1, 9 + round(math.cos(math.radians(a)) * 6) + 1, 9 + round(math.sin(math.radians(a)) * 6) + 1, BR) for a in range(0, 360, 45)], m.ell(4, 4, 14, 14, BR), m.line(arc(9, 9, 4, 180, 280), BRL, 1))), c.ell(7, 7, 11, 11, BRD, K)))
    add("berries", lambda c: (part(c, lambda m: (m.line([(10, 8), (8, 3)], LFD, 2), m.poly([(9, 4), (14, 1), (16, 4), (12, 6)], LFL))), [part(c, lambda m: (m.ell(x, y, x + 6, y + 6, "8a3a86"), m.rect(x + 1, y + 1, x + 2, y + 2, "d88ad0"))) for x, y in ((3, 7), (10, 7), (6, 11))]))
    add("mushroom", lambda c: (part(c, lambda m: (m.rect(8, 10, 12, 17, "e8dcc4"), m.v_(12, 11, 17, "b9a688"))), part(c, lambda m: (m.poly([(2, 11), (4, 6), (8, 3), (12, 3), (16, 6), (18, 11)], "b86a42"), m.line([(5, 6), (9, 4)], "e09a68"))), c.dots([(7, 7), (8, 7), (12, 6), (13, 9), (5, 9)], "f4e2c4")))
    add("tin", lambda c: (part(c, lambda m: (m.rect(5, 5, 14, 16, ST), m.ell(5, 3, 14, 7, STL), m.ell(5, 14, 14, 18, STD), m.rect(5, 8, 14, 13, "b3432f"), m.v_(6, 7, 15, STLL))), c.rect(8, 9, 11, 12, "f0d9a8"), c.h_(7, 12, 5, STD)))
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
    add("watering_can", lambda c: (part(c, lambda m: (m.line([(13, 9), (18, 5)], STD, 2), m.line(arc(5, 10, 4, 90, 270), STD, 2), m.rect(5, 7, 13, 16, "5f8a8c"), m.h_(5, 13, 7, "a4ccc8"), m.v_(6, 8, 15, "a4ccc8"), m.v_(13, 8, 16, "3f6066"))),))
    add("bow", lambda c: (part(c, lambda m: m.line(arc(5, 10, 10, -62, 62, 20), WD, 2)), c.line([(10, 2), (10, 18)], "e8e2d0"), c.line(arc(5, 10, 10, -30, 0), WDL), part(c, lambda m: m.rect(14, 8, 15, 12, "2459b3"))))
    add("arrow", lambda c: (part(c, lambda m: (m.line([(4, 16), (14, 6)], WDL), m.poly([(12, 5), (17, 3), (15, 8)], STL), m.line([(3, 14), (5, 12)], "b3432f"), m.line([(6, 17), (8, 15)], "b3432f")))))
    add("bomb", lambda c: (part(c, lambda m: (m.ell(3, 6, 15, 18, "3a3f4c"), m.rect(8, 4, 11, 6, STD), m.line([(10, 4), (13, 2), (16, 3)], "c9a25a"))), c.line(arc(9, 12, 4, 180, 270), "8f95a4"), c.dots([(16, 3), (17, 2), (17, 4), (18, 3)], "ffcf4a"), c.rect(6, 13, 12, 14, "b3432f")))
    add("shield", lambda c: (part(c, lambda m: m.ell(2, 2, 17, 17, ST)), c.ell(4, 4, 15, 15, None, STD), c.ell(7, 7, 12, 12, STL, STD), c.line(arc(9.5, 9.5, 7, 180, 280), STLL), c.dots([(5, 13), (6, 14), (13, 5), (14, 6), (13, 13)], RS)))
    add("lantern", lambda c: (part(c, lambda m: (m.line(arc(10, 6, 4, 180, 360), STD), m.rect(6, 6, 13, 7, STD), m.rect(6, 8, 13, 15, "ffcf5a"), m.rect(5, 16, 14, 17, STD))), c.rect(8, 9, 11, 14, "fff4b0"), c.v_(6, 8, 15, STD), c.v_(13, 8, 15, STD)))
    add("key", lambda c: (part(c, lambda m: (m.ell(3, 3, 10, 10, BR), m.line([(9, 9), (16, 16)], BR, 2), m.line([(13, 16), (15, 14)], BR, 2))), c.ell(5, 5, 8, 8, K), c.dots([(4, 5), (5, 4)], BRL)))
    add("spring", lambda c: (part(c, lambda m: m.ell(2, 2, 17, 17, BR)), c.line(arc(9.5, 9.5, 6, 0, 330, 20), BRD), c.line(arc(9.5, 9.5, 4, 30, 360, 16), BRL), c.ell(7, 7, 12, 12, "ffcf5a", BRD), c.rect(9, 9, 10, 10, "fff8d0")))
    add("heart_piece", lambda c: (part(c, lambda m: m.poly([(10, 17), (3, 10), (3, 6), (6, 3), (10, 6), (13, 3), (17, 6), (17, 10)], "d9444a")), c.poly([(5, 6), (7, 5), (6, 8)], "ffb0a8")))
    add("fence", lambda c: part(c, lambda m: (m.rect(3, 5, 5, 17, WD), m.rect(14, 5, 16, 17, WD), m.rect(2, 7, 17, 9, WDL), m.rect(2, 12, 17, 14, WD))))
    add("plate_wall", lambda c: (part(c, lambda m: (m.rect(3, 3, 16, 17, STD), m.rect(3, 3, 16, 5, STL), m.rect(4, 7, 9, 16, RS))), c.dots([(5, 8), (14, 8), (5, 15), (14, 15)], STLL), c.v_(10, 6, 17, K)))
    add("lamp_post", lambda c: (part(c, lambda m: (m.rect(9, 8, 10, 17, STD), m.rect(6, 17, 13, 18, STD))), part(c, lambda m: (m.rect(6, 2, 13, 8, "ffcf5a"), m.h_(5, 14, 1, STD))), c.rect(8, 4, 11, 7, "fff4b0")))
    add("bench", lambda c: part(c, lambda m: (m.rect(2, 6, 17, 8, WDL), m.rect(2, 11, 17, 13, WD), m.rect(3, 14, 4, 17, STD), m.rect(15, 14, 16, 17, STD))))
    add("watch_fire", lambda c: (part(c, lambda m: (m.poly([(4, 10), (15, 10), (13, 16), (6, 16)], STD), m.rect(6, 17, 7, 18, STD), m.rect(12, 17, 13, 18, STD))), part(c, lambda m: m.poly([(5, 10), (6, 5), (8, 7), (10, 1), (12, 6), (14, 4), (14, 10)], "f28a2c"), "a8461c"), c.poly([(8, 10), (10, 5), (12, 10)], "ffe28a")))
    add("chest", lambda c: (part(c, lambda m: (m.rect(3, 9, 16, 16, WD), m.poly([(3, 9), (4, 5), (15, 5), (16, 9)], WDL))), c.h_(3, 16, 9, K), c.rect(9, 8, 10, 11, BRL), c.v_(5, 6, 16, STD), c.v_(14, 6, 16, STD)))
    add("path", lambda c: (part(c, lambda m: m.poly([(3, 5), (15, 3), (17, 14), (5, 17)], "8d8b86")), c.line([(4, 6), (14, 4)], "b9b6ae"), c.line([(9, 5), (11, 15)], "615f60"), c.line([(5, 11), (16, 9)], "615f60")))
    add("sapling", lambda c: (part(c, lambda m: m.rect(9, 9, 10, 17, WD)), part(c, lambda m: (m.ell(5, 3, 14, 11, LF), m.ell(6, 3, 10, 7, LFL))), c.dots([(12, 6), (7, 8), (13, 9)], "f7a8c0")))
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
        for px in (x - 10, x + 6):
            m.rect(px, y - 24, px + 4, y, WD)
            m.v_(px, y - 24, y, WDL)
            m.v_(px + 4, y - 23, y, WDD)
        for py in (y - 19, y - 9):
            m.rect(x - 12, py, x + 11, py + 4, "a06c42")
            m.h_(x - 12, x + 11, py, WDL)
            m.h_(x - 12, x + 11, py + 4, WDD)
    if name == "fence":
        part(c, fence)
        c.dots([(x - 8, y - 17), (x + 8, y - 17), (x - 8, y - 7), (x + 8, y - 7)], K)
        c.rect(x - 13, y - 20, x - 13, y - 4, None)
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
        part(c, lambda m: (m.rect(x - 2, y - 44, x + 1, y - 2, "4a5560"), m.v_(x - 1, y - 44, y - 3, ST), m.rect(x - 5, y - 4, x + 4, y, "4a5560"), m.h_(x - 5, x + 4, y - 4, ST), m.h_(x - 6, x + 5, y - 45, "4a5560")))
        part(c, lambda m: (m.rect(x - 5, y - 58, x + 4, y - 47, "f2b236"), m.poly([(x - 7, y - 59), (x - 3, y - 64), (x + 2, y - 64), (x + 6, y - 59)], "4a5560")))
        c.rect(x - 2, y - 56, x + 1, y - 49, "fff4b0")
        c.v_(x - 4, y - 58, y - 47, "7d6632")
        c.v_(x + 3, y - 58, y - 47, "7d6632")
    elif name == "bench":
        part(c, lambda m: (m.rect(x - 11, y - 5, x - 9, y, STD), m.rect(x + 8, y - 5, x + 10, y, STD), m.rect(x - 12, y - 19, x + 11, y - 15, "a06c42"), m.rect(x - 12, y - 13, x + 11, y - 10, WD), m.rect(x - 12, y - 8, x + 11, y - 4, "a06c42"), m.h_(x - 12, x + 11, y - 19, WDL), m.h_(x - 12, x + 11, y - 8, WDL)))
        c.v_(x - 10, y - 19, y - 9, STD)
        c.v_(x + 9, y - 19, y - 9, STD)
    elif name == "watch_fire":
        part(c, lambda m: (m.rect(x - 8, y - 3, x - 6, y, STD), m.rect(x + 5, y - 3, x + 7, y, STD), m.poly([(x - 10, y - 18), (x + 9, y - 18), (x + 8, y - 3), (x - 9, y - 3)], "4a4f58"), m.h_(x - 10, x + 9, y - 18, ST)))
        for px, py in ((x - 6, y - 13), (x - 1, y - 13), (x + 4, y - 13), (x - 4, y - 8), (x + 2, y - 8)):
            c.rect(px, py, px + 2, py + 2, "f2892c")
            c.dot(px + 1, py + 1, "ffe28a")
        q = ((0, -4, 3), (2, -7, 1), (-1, -5, 4), (-3, -8, 2))[k]
        part(c, lambda m: m.poly([(x - 9, y - 19), (x - 8, y - 28 + q[0]), (x - 5, y - 24), (x - 1 + q[0], y - 34 + q[1]), (x + 3, y - 25), (x + 7, y - 30 + q[2]), (x + 8, y - 19)], "f2892c"), "a8461c")
        c.poly([(x - 5, y - 19), (x - 4, y - 24), (x + q[0], y - 29 + q[2]), (x + 3, y - 22), (x + 4, y - 19)], "ffc84a")
        c.poly([(x - 2, y - 19), (x + q[0] * 0.5, y - 24), (x + 2, y - 19)], "fff4c0")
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
        c.ell(x - 5, y - 16, x + 4, y - 6, BR, K)
        c.v_(x - 1, y - 13, y - 9, K)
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


if __name__ == "__main__":
    os.makedirs(os.path.join(ART, "held"), exist_ok=True)
    for n, fn in HELD.items():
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
            big.paste(f, ((i % 3) * 630, 240 + (i // 3) * 120), f)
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
