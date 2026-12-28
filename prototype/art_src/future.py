"""The cat world after the war: the crew, the strays, the monster, the strange beings, and what they carry.
The concept pictures (concepts.py) and the game's own (people.py, foes.py, items.py) are drawn by the same functions."""
import random
from px import *
import cat

K = "08080e"
CY, CYL, CYD = "46d8e0", "d2fbff", "1f7f94"            # the light in every machine that still works
VI, VIL, VID = "9a6cf0", "e6d4ff", "4c3290"            # the light of the strange beings
GR, GRL, GRD = "8fe04a", "e6ffb0", "3f7f2c"            # the glow the war left
AM, AML, AMD = "ffb43a", "fff0a8", "a85e1c"            # sunlight, kept
ST, STL, STLL, STD, STDD = "6d7886", "98a6b2", "d0dce0", "454d5c", "2a303c"
S, FX, FY = 56, 28, 50


class Small(Cv):
    """A canvas on which everything is drawn z times its size, its lines still one pixel wide."""

    def __init__(self, w, h, z):
        super().__init__(round(w * z), round(h * z))
        self.full, self.z = (w, h), z

    def like(self):
        return Small(*self.full, self.z)

    def dot(self, x, y, c):
        super().dot(round(x * self.z), round(y * self.z), c)

    def rect(self, x0, y0, x1, y1, c):
        super().rect(round(x0 * self.z), round(y0 * self.z), round(x1 * self.z), round(y1 * self.z), c)

    def line(self, pts, c, width=1):
        super().line([(round(x * self.z), round(y * self.z)) for x, y in pts], c, width)

    def poly(self, pts, c, line=None):
        super().poly([(round(x * self.z), round(y * self.z)) for x, y in pts], c, line)

    def ell(self, x0, y0, x1, y1, c, line=None):
        super().ell(round(x0 * self.z), round(y0 * self.z), round(x1 * self.z), round(y1 * self.z), c, line)

    def edge(self, c=BLACK, corners=False):
        z, self.z = self.z, 1                            # the line round it is found pixel by pixel
        super().edge(c, corners)
        self.z = z
        return self


def part(c, fn, line=K):
    m = c.like() if isinstance(c, Small) else Cv(c.w, c.h)
    fn(m)
    c.blit(m.edge(line) if line else m, 0, 0)


def fur(f, l, d, w="eaf0e4", ws="b9c4bc", e1="f2b632", e2="fff29a"):
    return {"K": K, "F": f, "L": l, "D": d, "W": w, "S": ws, "P": "dc7a72", "R": "a84f50", "E": e1, "e": e2, "B": K}


GREY = fur("6d7177", "8e959b", "474953")
SILVER = fur("b4b8bd", "dfe2e2", "868b98", "f4f4ee", "c6c8c8", "46d8e0", "d2fbff")
GINGER = fur("d9823a", "f4b066", "a4542a", "fbeed8", "d9bfa0", "7cc85a", "e6ffb0")
BLACK_ = fur("34343f", "50505e", "22222c", "6a6a78", "50505e", "f2b632", "fff29a")
ORANGE = fur("d07a3a", "f0a860", "9a4c28", "f6eee0", "cdbfae", "8fc65a", "e6ffb0")
CREAM_ = fur("dcc29a", "f4e2c0", "ac8c66", "fbf4e4", "d6c8ae", "58a8d8", "d8f4ff")
BROWN = fur("8a6448", "ae8660", "5e4032", "ecdcc4", "bfa88c", "8fc65a", "e6ffb0")
WHITE_ = fur("dfe3df", "f8f8f4", "a9b2b2", "fbfbf6", "c9d0cc", "58a8d8", "d8f4ff")
STRAY = fur("5d4a45", "7d655a", "3b2e30", "8f8074", "655850", GR, GRL)


def head_down(left, right=None, shut=False, ears=0):
    rows = list(cat.HALF)
    if shut:
        rows[8], rows[9], rows[10] = "KFFFFFFFFFF", "KDFKKKKFFFF", "KFFFFFFFFWP"
    c = Cv(26, 17 + ears)
    if ears:                                             # ears too big for the head, as the young have
        rows = rows[:2] + [rows[2]] * ears + rows[2:]
    a = grid(rows, left)
    b = grid(rows, right or left)
    c.blit(a, 2, 0)
    c.blit(b, 13, 0, True)
    for y in (10 + ears, 12 + ears):
        c.dots([(0, y), (1, y), (24, y), (25, y)], K)
    return c


def head_side(pal, shut=False, ears=0):
    rows = list(cat.SIDE)
    if shut:
        rows[8], rows[9], rows[10] = "..KFFFFFFFFFFFFFFK..", "..KDDFFFFKKKFFKKFK..", "..KFFFFFFFFFFWWFWK.."
    if ears:
        rows = rows[:2] + [rows[2]] * ears + rows[2:]
    return grid(rows, pal)


def head_up(left, right=None, ears=0):
    """From behind: no face, only stripes and the backs of the ears."""
    rows = [r.translate(str.maketrans("PREeWS", "FFFFFD")) for r in cat.HALF]
    for k, r in ((8, "KFFFFFFFFFF"), (9, "KDFFFFFLFFD"), (10, "KFFFFFFFFFD"), (11, "KDDFFFLFFFF"), (12, "KFFFFFFFFFD"), (13, ".KDFFFFFFFD"), (14, "..KDFFFFFFF")):
        rows[k] = r
    if ears:
        rows = rows[:2] + [rows[2]] * ears + rows[2:]
    c = Cv(26, 17 + ears)
    c.blit(grid(rows, left), 2, 0)
    c.blit(grid(rows, right or left), 13, 0, True)
    return c


def limb(m, a, b, w, paw, col, pawcol, pawd, band=None):
    n = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1])))
    for k in range(n + 1):
        t = k / n
        x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
        m.rect(round(x - w / 2), round(y - w / 2), round(x - w / 2) + w - 1, round(y - w / 2) + w - 1, band if band and t > 0.72 else col)
    x0, y0 = round(b[0] - paw / 2), round(b[1] - paw / 2)
    m.rect(x0, y0, x0 + paw - 1, y0 + paw - 1, pawcol)
    m.h_(x0, x0 + paw - 1, y0 + paw - 1, pawd)


def tail(m, pts, pal, w=4, tip=True):
    n = 0
    for a, b in zip(pts, pts[1:]):
        d = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1])))
        for k in range(d):
            x, y = a[0] + (b[0] - a[0]) * k / d, a[1] + (b[1] - a[1]) * k / d
            m.rect(round(x), round(y), round(x) + w - 1, round(y) + w - 1, pal["F"] if n % 6 < 4 else pal["D"])
            n += 1
    x, y = pts[-1]
    if tip:
        m.rect(round(x), round(y) - 1, round(x) + w, round(y) + 3, pal["W"])
        m.h_(round(x), round(x) + w, round(y) + 3, pal["S"])


def person(way, pal, coat, wide=0, short=0, hem=43, hands=None, step=(0, 0), lift=(0, 0), right=None, shut=False, ears=0, sleeve=None, lean=0,
           under=None, dress=None, wear=None, tl=0, glow=None, sits=False):
    """A cat on two feet in clothes of its own. way: down, up or side. coat: its colour, its light and its dark.
    dress: draws on the coat, before the head; wear: draws on the head, after it. sits: without its legs, to be
    set down on the ground."""
    c = Cv(S, S)
    a, al, ad = coat
    T = 27 + short
    boot = under or ("3a3640", "56525e", "26232c")
    if way == "down":
        part(c, lambda m: tail(m, [(36, 42), (41, 38), (42 + tl, 33), (41 + tl, 28 + short)], pal))
        for x, k in ((22 - wide // 2, 0), (30 + wide // 2, 1)) if not sits else ():
            part(c, lambda m: (m.rect(x, 42, x + 4, FY - 3 - lift[k], boot[0]), m.v_(x + 1, 42, FY - 4 - lift[k], boot[1]), m.rect(x - 1, FY - 2 - lift[k], x + 5, FY - lift[k], boot[2])))
        part(c, lambda m: (m.poly([(21 - wide, T), (35 + wide, T), (37 + wide, hem), (19 - wide, hem)], a), m.line([(22 - wide, T + 2), (20 - wide, hem - 1)], al),
                           m.line([(35 + wide, T + 2), (36 + wide, hem - 1)], ad), m.h_(20 - wide, 36 + wide, hem, ad), m.v_(28, T + 3, hem - 1, ad)))
        if dress:
            dress(c, T)
        L, R = hands or ((19 - wide, 38 + short // 2), (37 + wide, 38 + short // 2))
        for (sx, h) in ((21 - wide, L), (35 + wide, R)):
            if h:
                part(c, lambda m: limb(m, (sx, T + 3), h, 4, 5, sleeve or a, pal["W"], pal["S"], glow))
        c.blit(head_down(pal, right, shut, ears), 15, 10 + short - ears)
        if wear:
            wear(c, 15, 10 + short)
    elif way == "up":
        for x, k in ((22 - wide // 2, 0), (30 + wide // 2, 1)) if not sits else ():
            part(c, lambda m: (m.rect(x, 42, x + 4, FY - 3 - lift[k], boot[0]), m.v_(x + 1, 42, FY - 4 - lift[k], boot[1]), m.rect(x - 1, FY - 2 - lift[k], x + 5, FY - lift[k], boot[2])))
        L, R = hands or ((19 - wide, 38 + short // 2), (37 + wide, 38 + short // 2))
        arms = [((21 - wide, T + 3), L), ((35 + wide, T + 3), R)]
        for a0, h in arms:                               # what he reaches out before him is behind him from here
            if h and h[1] < T + 5:
                part(c, lambda m: limb(m, a0, h, 4, 5, sleeve or a, pal["W"], pal["S"], glow))
        part(c, lambda m: (m.poly([(21 - wide, T), (35 + wide, T), (37 + wide, hem), (19 - wide, hem)], a), m.line([(22 - wide, T + 2), (20 - wide, hem - 1)], al),
                           m.line([(35 + wide, T + 2), (36 + wide, hem - 1)], ad), m.h_(20 - wide, 36 + wide, hem, ad), m.v_(28, T + 9, hem - 1, ad)))
        if dress:
            dress(c, T)
        for a0, h in arms:
            if h and h[1] >= T + 5:
                part(c, lambda m: limb(m, a0, h, 4, 5, sleeve or a, pal["W"], pal["S"], glow))
        part(c, lambda m: tail(m, [(27, hem - 1), (31, hem - 3), (34 + tl, 36 + short // 2), (34 + tl, 31 + short)], pal))
        c.blit(head_up(pal, right, ears), 15, 10 + short - ears)
        if wear:
            wear(c, 15, 10 + short)
    else:
        L, R = hands or (None, (31 + lean, 38 + short // 2))
        part(c, lambda m: tail(m, [(20 - wide, 41), (15 - wide, 39), (12 - wide + tl, 34 + short // 2), (12 - wide + tl, 28 + short)], pal))
        if sits:
            part(c, lambda m: (m.rect(28, 38, 39, 42, boot[0]), m.h_(28, 38, 38, boot[1]), m.rect(38, 35, 42, 42, boot[2])))
        for x, k in ((27 + step[1], 1), (22 + step[0], 0)) if not sits else ():
            part(c, lambda m: (m.rect(x, 41, x + 4, FY - 3 - lift[k], boot[0] if k == 0 else boot[2]), m.v_(x + 1, 41, FY - 4 - lift[k], boot[1] if k == 0 else boot[0]), m.rect(x, FY - 2 - lift[k], x + 6, FY - lift[k], boot[2])))
            if k == 1 and L:
                part(c, lambda m: limb(m, (31 + lean, T + 3), L, 4, 5, ad, pal["W"], pal["S"], glow))
        part(c, lambda m: (m.poly([(23 + lean - wide, T), (33 + lean + wide, T), (35 + lean + wide, T + 6), (34 + wide, hem), (20 - wide, hem), (21 - wide, 36)], a),
                           m.line([(23 + lean - wide, T + 2), (21 - wide, hem - 1)], ad), m.line([(33 + lean + wide, T + 2), (34 + wide, hem - 2)], al), m.h_(20 - wide, 34 + wide, hem, ad)))
        if dress:
            dress(c, T)
        if R:
            part(c, lambda m: limb(m, (28 + lean, T + 4), R, 4, 5, sleeve or a, pal["W"], pal["S"], glow))
        c.blit(head_side(pal, shut, ears), 18 + lean, 10 + short - ears)
        if wear:
            wear(c, 18 + lean, 10 + short)
    return c


# ---- the crew. Each is drawn from in front and from the side

def bram(way="down", hands=None, **kw):
    """Old Bram: he kept the trams flying. Long silver fur, a beard, a lens for his bad eye, a long coat."""
    coat = ("4c5670", "7683a4", "333a50")

    def dress(c, T):
        if way == "down":
            c.dots([(30, T + 7), (30, T + 11), (30, T + 15)], CY)
            c.box(21, T + 12, 25, T + 16, "6b4a37", K)
            if not kw.get("sits"):
                c.h_(19, 37, 45, CYD)
        elif way == "up":
            c.line([(22, T + 1), (34, T + 13)], "6b4a37", 2)                     # the strap of his bag
            c.h_(21, 35, T + 15, "333a50")
            if not kw.get("sits"):
                c.h_(19, 37, 45, CYD)
        else:
            c.box(24, T + 11, 28, T + 15, "6b4a37", K)
            if not kw.get("sits"):
                c.h_(20, 34, 45, CYD)

    def wear(c, x, y):
        W1, W2, W3 = "f4f4ee", "d2d6d8", "a4aab4"
        if way == "down":
            part(c, lambda m: (m.poly([(x + 2, y + 10), (x + 6, y + 13), (x + 9, y + 12), (x + 13, y + 14), (x + 17, y + 12), (x + 20, y + 13), (x + 24, y + 10), (x + 23, y + 16), (x + 19, y + 21), (x + 13, y + 25), (x + 7, y + 21), (x + 3, y + 16)], W1),
                               m.line([(x + 8, y + 16), (x + 11, y + 22)], W2), m.line([(x + 18, y + 16), (x + 15, y + 22)], W2), m.line([(x + 13, y + 17), (x + 13, y + 23)], W3)))
            c.dots([(x + 12, y + 11), (x + 13, y + 11)], "dc7a72")
            c.h_(x + 10, x + 15, y + 15, K)
            c.ell(x + 14, y + 6, x + 21, y + 12, STD, K)
            c.ell(x + 16, y + 7, x + 20, y + 11, CY)
            c.dots([(x + 17, y + 8), (x + 18, y + 8)], CYL)
        elif way == "up":
            c.h_(x + 3, x + 22, y + 8, "2a303c")
            part(c, lambda m: (m.poly([(x + 3, y + 12), (x + 22, y + 12), (x + 23, y + 17), (x + 19, y + 19), (x + 16, y + 24), (x + 13, y + 20), (x + 9, y + 24), (x + 6, y + 19), (x + 2, y + 17)], W2),
                               m.line([(x + 8, y + 14), (x + 9, y + 21)], W1), m.line([(x + 17, y + 14), (x + 16, y + 21)], W1), m.line([(x + 13, y + 14), (x + 13, y + 18)], W3)))
        else:
            part(c, lambda m: (m.poly([(x + 5, y + 11), (x + 9, y + 13), (x + 16, y + 13), (x + 16, y + 17), (x + 13, y + 23), (x + 8, y + 20), (x + 4, y + 15)], W1), m.line([(x + 8, y + 15), (x + 11, y + 20)], W2), m.line([(x + 13, y + 15), (x + 13, y + 20)], W3)))
            c.h_(x + 13, x + 16, y + 14, K)
            c.ell(x + 8, y + 6, x + 14, y + 12, STD, K)
            c.ell(x + 10, y + 7, x + 13, y + 11, CY)
            c.dots([(x + 11, y + 8)], CYL)
    kw.setdefault("hem", 46)
    return person(way, SILVER, coat, hands=hands, dress=dress, wear=wear, **kw)


def tilda(way="down", hands=None, **kw):
    """Tilda: broad, calico, and in charge of the stores. A patched green coat with a plate on the shoulder."""
    coat = ("4f7050", "7ea070", "33493a")

    def dress(c, T):
        if way == "down":
            part(c, lambda m: (m.rect(20, T + 9, 36, T + 12, "6b4430"), m.h_(20, 36, T + 9, "98683f")))
            for x in (21, 31):
                c.box(x, T + 10, x + 4, T + 14, "86583a", K)
                c.h_(x + 1, x + 3, T + 11, "b4804c")
            c.rect(27, T + 10, 29, T + 12, CY)
            c.rect(23, T + 4, 26, T + 6, "8f8a4a")
        elif way == "up":
            part(c, lambda m: (m.rect(19, T + 9, 37, T + 12, "6b4430"), m.h_(19, 37, T + 9, "98683f")))
            c.box(26, T + 8, 30, T + 13, "86583a", K)
            c.rect(31, T + 3, 34, T + 6, "8f8a4a")
        else:
            part(c, lambda m: (m.rect(20, T + 9, 35, T + 12, "6b4430"), m.h_(20, 35, T + 9, "98683f")))
            c.box(29, T + 10, 33, T + 14, "86583a", K)

    def wear(c, x, y):
        if way == "down":
            part(c, lambda m: (m.poly([(x + 4, y + 17), (x + 22, y + 17), (x + 24, y + 20), (x + 19, y + 22), (x + 7, y + 22), (x + 2, y + 20)], "b3432f"), m.h_(x + 5, x + 21, y + 18, "de6c4c")))
            part(c, lambda m: (m.poly([(x + 20, y + 21), (x + 21, y + 18), (x + 25, y + 17), (x + 28, y + 19), (x + 29, y + 24), (x + 22, y + 25)], ST), m.line([(x + 21, y + 19), (x + 25, y + 18), (x + 27, y + 19)], STLL), m.line([(x + 22, y + 24), (x + 28, y + 23)], CY)))
        elif way == "up":
            part(c, lambda m: (m.poly([(x + 4, y + 16), (x + 21, y + 16), (x + 23, y + 20), (x + 2, y + 20)], "b3432f"), m.h_(x + 5, x + 20, y + 17, "de6c4c")))
            part(c, lambda m: (m.poly([(x + 11, y + 18), (x + 14, y + 18), (x + 16, y + 25), (x + 12, y + 23), (x + 9, y + 25)], "b3432f"), m.line([(x + 12, y + 19), (x + 11, y + 23)], "de6c4c")))
            part(c, lambda m: (m.poly([(x + 5, y + 21), (x + 4, y + 18), (x, y + 17), (x - 3, y + 19), (x - 4, y + 24), (x + 3, y + 25)], ST), m.line([(x + 4, y + 19), (x, y + 18), (x - 2, y + 19)], STLL), m.line([(x + 3, y + 24), (x - 3, y + 23)], CY)))
        else:
            part(c, lambda m: (m.poly([(x + 4, y + 17), (x + 17, y + 17), (x + 18, y + 20), (x + 14, y + 22), (x + 4, y + 21)], "b3432f"), m.h_(x + 5, x + 16, y + 18, "de6c4c")))
            part(c, lambda m: (m.poly([(x + 5, y + 20), (x + 8, y + 18), (x + 13, y + 19), (x + 14, y + 24), (x + 5, y + 25)], ST), m.line([(x + 6, y + 20), (x + 8, y + 19), (x + 12, y + 20)], STLL), m.h_(x + 6, x + 13, y + 24, CY)))
            for px, py in ((3, 8), (4, 9), (3, 10), (5, 11), (4, 12), (5, 4), (6, 5), (7, 4)):
                c.dot(x + px, y + py, "34343f")
    white = dict(WHITE_, E="8fc65a", e="e6ffb0")
    dark = dict(BLACK_, W="f8f8f4", S="c9d0cc", E="8fc65a", e="e6ffb0")
    kw.setdefault("hem", 44)
    if way == "up":                                      # her dark side is the other way about
        return person(way, dark, coat, wide=3, hands=hands, right=dict(ORANGE), dress=dress, wear=wear, **kw)
    return person(way, dict(ORANGE), coat, wide=3, hands=hands, right=dark, dress=dress, wear=wear, **kw)


def pip(way="down", hands=None, **kw):
    """Pip: the smallest, ginger, quick. A yellow coat with room to grow, goggles, and too much ear."""
    kw.setdefault("hem", 45)
    coat = ("dca238", "f8d468", "9c6a26")

    def dress(c, T):
        if way == "down":
            c.dots([(30, T + 5), (30, T + 9)], "6b4430")
            c.h_(20, 36, kw["hem"] - 1, "f8d468")
        elif way == "up":
            c.h_(22, 34, T + 8, "9c6a26")
            c.h_(20, 36, kw["hem"] - 1, "f8d468")
        else:
            c.h_(21, 34, kw["hem"] - 1, "9c6a26")

    def wear(c, x, y):
        if way == "down":
            for gx in (x + 5, x + 14):
                c.box(gx, y + 1, gx + 7, y + 6, CY, K)
                c.h_(gx + 1, gx + 4, y + 2, CYL)
                c.h_(gx + 1, gx + 6, y + 5, CYD)
            c.h_(x + 12, x + 14, y + 3, "4a3328")
            part(c, lambda m: (m.poly([(x + 5, y + 17), (x + 21, y + 17), (x + 22, y + 20), (x + 4, y + 20)], "f8d468"), m.h_(x + 5, x + 21, y + 20, "9c6a26")))
        elif way == "up":
            c.h_(x + 4, x + 21, y + 4, "4a3328")
            c.h_(x + 4, x + 21, y + 5, "6b4a37")
            part(c, lambda m: (m.poly([(x + 5, y + 16), (x + 20, y + 16), (x + 22, y + 20), (x + 3, y + 20)], "f8d468"), m.h_(x + 4, x + 21, y + 20, "9c6a26")))
        else:
            c.h_(x + 3, x + 9, y + 4, "4a3328")
            c.box(x + 9, y + 2, x + 15, y + 7, CY, K)
            c.h_(x + 10, x + 12, y + 3, CYL)
            part(c, lambda m: (m.poly([(x + 4, y + 17), (x + 16, y + 17), (x + 17, y + 20), (x + 4, y + 20)], "f8d468"), m.h_(x + 5, x + 16, y + 20, "9c6a26")))
    return person(way, GINGER, coat, wide=-1, short=5, hands=hands, ears=2, under=("a8412f", "d06a4c", "6f2a24"), dress=dress, wear=wear, **kw)


def hazel(way="down", hands=None, **kw):
    """Hazel, who smelled the kitchen from the street: a brown tabby in a cream coat, a cook's apron and a red
    kerchief, with a wooden spoon always about her."""
    coat = ("d8d2bc", "f4f0de", "a8a08a")
    RD, RDL, RDD = "a8443a", "d8705a", "6f2a28"

    def dress(c, T):
        if way == "down":
            part(c, lambda m: (m.poly([(23, T + 6), (33, T + 6), (35, 43), (21, 43)], "6f8a9a"), m.h_(23, 33, T + 6, "a4c0cc"), m.line([(24, T + 8), (22, 42)], "8fa8b8"), m.h_(21, 35, 43, "4a6274")))
            c.box(25, T + 10, 31, T + 14, "5a7486", K)                         # its pocket, and the spoon in it
            part(c, lambda m: (m.v_(29, T + 5, T + 9, "b98350"), m.ell(28, T + 2, 31, T + 5, "d8a86a")))
        elif way == "up":
            c.h_(20, 36, T + 9, "4a6274")
            c.h_(20, 36, T + 8, "8fa8b8")
            part(c, lambda m: (m.poly([(28, T + 9), (23, T + 7), (23, T + 12)], "6f8a9a"), m.poly([(28, T + 9), (33, T + 7), (33, T + 12)], "6f8a9a")))
        else:
            part(c, lambda m: (m.poly([(29, T + 6), (33, T + 6), (34, 43), (27, 43)], "6f8a9a"), m.h_(29, 33, T + 6, "a4c0cc"), m.h_(27, 34, 43, "4a6274")))
            c.h_(22, 28, T + 9, "4a6274")

    def wear(c, x, y):
        if way == "side":
            part(c, lambda m: (m.rect(x + 4, y + 17, x + 17, y + 20, RD), m.h_(x + 5, x + 16, y + 17, RDL)))
            part(c, lambda m: (m.poly([(x + 6, y + 3), (x + 13, y + 3), (x + 14, y + 6), (x + 3, y + 7)], RD), m.h_(x + 6, x + 12, y + 3, RDL), m.poly([(x + 3, y + 5), (x - 1, y + 7), (x, y + 10), (x + 4, y + 7)], RDD)))
            c.dots([(x + 8, y + 5), (x + 11, y + 5)], "f4e0c8")
            return
        part(c, lambda m: (m.rect(x + 4, y + 17, x + 22, y + 20, RD), m.h_(x + 5, x + 21, y + 17, RDL)))
        if way == "down":
            part(c, lambda m: (m.poly([(x + 9, y + 1), (x + 17, y + 1), (x + 20, y + 4), (x + 6, y + 4)], RD), m.h_(x + 9, x + 17, y + 1, RDL)))
            c.dots([(x + 9, y + 3), (x + 13, y + 3), (x + 17, y + 3)], "f4e0c8")
        else:
            part(c, lambda m: (m.poly([(x + 8, y + 3), (x + 18, y + 3), (x + 20, y + 7), (x + 13, y + 11), (x + 6, y + 7)], RD), m.h_(x + 8, x + 18, y + 3, RDL)))
            part(c, lambda m: (m.poly([(x + 13, y + 9), (x + 9, y + 13), (x + 12, y + 14)], RDD), m.poly([(x + 13, y + 9), (x + 17, y + 13), (x + 14, y + 14)], RDD)))
            c.dots([(x + 9, y + 5), (x + 13, y + 6), (x + 17, y + 5)], "f4e0c8")
    kw.setdefault("hem", 45)
    return person(way, BROWN, coat, wide=1, hands=hands, dress=dress, wear=wear, **kw)


def soot(way="down", hands=None, **kw):
    """Soot, who was a stray: black, with a torn ear and an old scar, in a mended coat that was somebody else's,
    a rope for a belt and a yellow scarf."""
    coat = ("7a4a5c", "a8708a", "54303e")
    YL, YLL, YLD = "c9a23a", "f0d070", "8a6a24"
    gone = (0, 0, 0, 0)

    def dress(c, T):
        if way == "side":
            c.h_(21, 34, T + 10, "b8ad94")
            c.h_(21, 34, T + 11, "7d735e")
            c.box(24, 40, 28, 43, "a86a3a", K)
            return
        c.h_(20, 36, T + 10, "b8ad94")                                     # the rope, and its two ends
        c.h_(20, 36, T + 11, "7d735e")
        if way == "down":
            c.line([(26, T + 11), (25, T + 15)], "b8ad94")
            c.line([(28, T + 11), (28, T + 14)], "b8ad94")
            c.box(31, T + 12, 35, T + 16, "a86a3a", K)                      # a patch, and its stitches
            c.dots([(32, T + 13), (34, T + 15)], "f0d8b0")
        else:
            c.box(22, T + 2, 27, T + 7, "a86a3a", K)
            c.dots([(23, T + 3), (26, T + 6), (26, T + 3)], "f0d8b0")

    def wear(c, x, y):
        if way == "side":
            part(c, lambda m: (m.rect(x + 4, y + 17, x + 17, y + 20, YL), m.h_(x + 5, x + 16, y + 17, YLL)))
            part(c, lambda m: (m.poly([(x + 5, y + 18), (x, y + 22), (x + 3, y + 25), (x + 7, y + 21)], YLD), m.line([(x + 4, y + 19), (x + 1, y + 22)], YL)))
            for q in range(4):                                              # the ear that is torn
                c.p[x + 4 + q, y] = gone
            c.dots([(x + 4, y + 1), (x + 5, y + 2), (x + 6, y + 1)], K)
            c.p[x + 5, y + 1] = gone
            c.line([(x + 10, y + 5), (x + 12, y + 8)], "9a6a72")
            return
        part(c, lambda m: (m.rect(x + 4, y + 17, x + 22, y + 20, YL), m.h_(x + 5, x + 21, y + 17, YLL)))
        for q in range(3):
            c.p[x + 5 + q, y] = gone
        c.p[x + 6, y + 1] = gone
        c.dots([(x + 5, y + 1), (x + 6, y + 2), (x + 7, y + 1)], K)
        if way == "down":
            part(c, lambda m: (m.rect(x + 16, y + 19, x + 19, y + 25, YL), m.v_(x + 16, y + 20, y + 24, YLL), m.h_(x + 16, x + 19, y + 25, YLD)))
            c.line([(x + 17, y + 5), (x + 19, y + 8)], "9a6a72")
        else:
            part(c, lambda m: (m.poly([(x + 13, y + 18), (x + 8, y + 23), (x + 12, y + 24)], YLD), m.poly([(x + 13, y + 18), (x + 17, y + 24), (x + 14, y + 25)], YL)))
    kw.setdefault("hem", 43)
    return person(way, BLACK_, coat, hands=hands, dress=dress, wear=wear, **kw)


def fern(way="down", hands=None, **kw):
    """Fern, who mends the hurt: cream, in a long green coat and a white scarf, with a leaf behind one ear and a bag
    with a heart on it at the hip."""
    coat = ("4f8a68", "80bc90", "356048")
    WH, WS = "f4f0de", "c4bda4"

    def dress(c, T):
        if way == "side":
            c.line([(32, T + 2), (23, T + 12)], "7a5438", 2)
            part(c, lambda m: (m.rect(19, T + 10, 27, T + 16, "a86a3a"), m.h_(20, 26, T + 10, "d89a5c")))
            c.dots([(22, T + 12), (24, T + 12), (22, T + 13), (23, T + 13), (24, T + 13), (23, T + 14)], "f05a6a")
            return
        a, b = (22, 34) if way == "down" else (34, 22)
        c.line([(a, T + 1), (b, T + 11)], "7a5438", 2)                      # the strap, and the bag
        x = 31 if way == "down" else 17
        part(c, lambda m: (m.rect(x, T + 10, x + 8, T + 16, "a86a3a"), m.h_(x + 1, x + 7, T + 10, "d89a5c")))
        c.dots([(x + 3, T + 12), (x + 5, T + 12), (x + 3, T + 13), (x + 4, T + 13), (x + 5, T + 13), (x + 4, T + 14)], "f05a6a")
        if way == "down":
            c.v_(28, T + 12, 41, "356048")
            c.dots([(26, T + 8), (26, T + 12)], WH)

    def wear(c, x, y):
        if way == "side":
            part(c, lambda m: (m.rect(x + 4, y + 17, x + 17, y + 20, WH), m.h_(x + 5, x + 17, y + 20, WS)))
            part(c, lambda m: (m.poly([(x + 3, y + 5), (x - 3, y + 1), (x - 3, y + 5), (x + 2, y + 8)], "5f9a3a"), m.line([(x + 2, y + 6), (x - 2, y + 3)], "a8d860")))
            return
        part(c, lambda m: (m.rect(x + 4, y + 17, x + 22, y + 20, WH), m.h_(x + 5, x + 21, y + 20, WS)))
        lx, k = (x + 21, 1) if way == "down" else (x + 5, -1)
        part(c, lambda m: (m.poly([(lx, y + 6), (lx + 6 * k, y), (lx + 7 * k, y + 4), (lx + 2 * k, y + 8)], "5f9a3a"), m.line([(lx + k, y + 6), (lx + 6 * k, y + 2)], "a8d860")))
        if way == "down":
            part(c, lambda m: (m.rect(x + 7, y + 19, x + 10, y + 24, WH), m.h_(x + 7, x + 10, y + 24, WS)))
    kw.setdefault("hem", 46)
    return person(way, CREAM_, coat, hands=hands, dress=dress, wear=wear, **kw)


def small_one(way, pal, coat, dress=None, wear=None, hands=None, **kw):
    """One of the two who are not grown yet: all head, in a coat down to the boots."""
    kw.setdefault("hem", 46)
    return person(way, pal, coat, wide=-1, short=9, ears=1, hands=hands, dress=dress, wear=wear, **kw)


def dot(way="down", hands=None, **kw):
    """Dot: white, but for the one dark spot she is called after, in a coat of the blue-green of the old pools."""
    coat = ("58a0a0", "8ed0c8", "3a6a70")

    def dress(c, T):
        if way == "down":
            c.dots([(30, T + 5), (30, T + 8)], "f4f0de")
        elif way == "up":
            c.h_(23, 33, T + 7, "3a6a70")

    def wear(c, x, y):
        if way == "side":
            c.rect(x + 7, y + 3, x + 10, y + 5, "50505e")
            c.dots([(x + 7, y + 3), (x + 10, y + 5)], WHITE_["F"])
        else:
            a = x + (16 if way == "down" else 6)
            c.rect(a, y + 3, a + 3, y + 6, "50505e")
            c.dots([(a, y + 3), (a + 3, y + 6)], WHITE_["F"])
        w = 12 if way == "side" else 16
        part(c, lambda m: (m.rect(x + 5, y + 17, x + 5 + w, y + 18, "8ed0c8"), m.h_(x + 6, x + 4 + w, y + 18, "3a6a70")))
    return small_one(way, WHITE_, coat, dress, wear, hands, **kw)


def button(way="down", hands=None, **kw):
    """Button: grey, in a coat cut down from a big one, with the one big button it had."""
    coat = ("a86a3a", "d89a5c", "744424")

    def dress(c, T):
        if way == "down":
            part(c, lambda m: m.rect(27, T + 4, 30, T + 7, "f2c458"))
            c.dots([(28, T + 5), (29, T + 6)], "744424")
            c.dots([(27, T + 4), (28, T + 4)], "fff0a8")
        elif way == "up":
            c.box(24, T + 4, 27, T + 7, "8a5a4a", "744424")
        else:
            c.rect(31, T + 5, 33, T + 7, "f2c458")

    def wear(c, x, y):
        w = 12 if way == "side" else 16
        part(c, lambda m: (m.rect(x + 5, y + 17, x + 5 + w, y + 18, "d89a5c"), m.h_(x + 6, x + 4 + w, y + 18, "744424")))
    return small_one(way, GREY, coat, dress, wear, hands, **kw)


def townscat(pal, coat, way="down", right=None, scarf=None, **kw):
    """Somebody who came in later."""
    def wear(c, x, y):
        if scarf:
            w = 13 if way == "side" else 18
            part(c, lambda m: (m.rect(x + 4, y + 17, x + 4 + w, y + 20, scarf), m.h_(x + 5, x + 3 + w, y + 17, mix(scarf, "ffffff", 0.35))))
    return person(way, pal, coat, wear=wear, right=right, **kw)


# ---- the outside

def stray(k=0, mode="prowl"):
    """A stray: a cat the war left outside. Low on all fours, fur in spikes, scrap tied on, eyes that glow.
    prowl: four steps; crouch and leap: its bite; run: away, once it is beaten."""
    c = Cv(64, S)
    P = STRAY
    F, L, D = P["F"], P["L"], P["D"]
    y = {"prowl": 37, "crouch": 41, "leap": 31, "run": 35 - k % 2}[mode] + (k % 2 if mode == "prowl" else 0)
    legs = {"prowl": (((14, FY - 1), (22, FY - 2), (39, FY - 1), (45, FY - 3)), ((16, FY - 1), (19, FY - 1), (42, FY - 1), (42, FY - 2)),
                      ((20, FY - 2), (15, FY - 1), (45, FY - 3), (38, FY - 1)), ((18, FY - 3), (17, FY - 1), (42, FY - 2), (40, FY - 1)))[k % 4],
            "crouch": ((13, FY - 1), (20, FY - 1), (42, FY - 1), (47, FY - 1)), "leap": ((6, FY - 6), (9, FY - 9), (54, FY - 14), (57, FY - 19)),
            "run": (((6, FY - 3), (10, FY - 6), (52, FY - 5), (56, FY - 8)), ((28, FY - 2), (24, FY - 1), (33, FY - 1), (37, FY - 3)))[k % 2]}[mode]
    r = random.Random(4)

    def tl(m):                                           # a tail like a bottle brush
        pts = {"prowl": [(14, y - 1), (8, y - 3), (5, y - 9), (6, y - 16)], "crouch": [(13, y), (7, y - 1), (4, y - 7), (6, y - 13)], "leap": [(13, y - 2), (7, y - 6), (2, y - 7)], "run": [(13, y - 1), (7, y - 2), (2, y - 1 + k % 2 * 3)]}[mode]
        for a, b in zip(pts, pts[1:]):
            for q in range(7):
                x, yy = a[0] + (b[0] - a[0]) * q / 7, a[1] + (b[1] - a[1]) * q / 7
                m.rect(x, yy, x + 3, yy + 3, F if q % 3 else D)
                m.dots([(x - 1 - q % 2, yy + q % 3), (x + 4 + q % 2, yy + 1)], F)
    part(c, tl)
    for x, h, far in ((18, 1, True), (40, 3, True)):
        part(c, lambda m: limb(m, (x + 2, y + 2), legs[h], 4, 5, D, D, "241c20"))

    def body(m):
        m.poly([(11, y), (15, y - 6), (24, y - 7), (33, y - 10), (42, y - 9), (46, y - 3), (44, y + 5), (34, y + 7), (24, y + 3), (14, y + 6)], F)
        for x, yy in ((15, y - 6), (19, y - 7), (23, y - 7), (27, y - 8), (31, y - 9), (35, y - 10), (39, y - 10)):
            h = r.randint(3, 6)
            m.poly([(x, yy + 1), (x - 2, yy - h), (x + 4, yy)], F)
        m.poly([(24, y + 3), (34, y + 7), (44, y + 5), (45, y + 1), (34, y + 3), (25, y)], D)
    part(c, body)
    for x in (21, 24, 27):                               # ribs
        c.line([(x, y - 3), (x + 1, y + 2)], D)
    c.line([(16, y - 5), (24, y - 6), (33, y - 9), (40, y - 8)], L)
    c.dots([(18, y - 2), (19, y - 1), (18, y), (29, y - 4), (30, y - 3), (30, y - 4)], GR)          # where the glow got in
    c.dots([(19, y - 2), (29, y - 3)], GRL)
    for x, h in ((17, 0), (40, 2)):
        part(c, lambda m: limb(m, (x, y + 2), legs[h], 5, 5, F, P["W"], "241c20"))
    lx, ly = legs[2]
    c.rect((40 + lx) / 2 - 2, (y + 2 + ly) / 2, (40 + lx) / 2 + 2, (y + 2 + ly) / 2 + 3, "b8ad94")       # a wrapped leg
    # a plate off some machine, tied over the shoulders
    part(c, lambda m: (m.poly([(33, y - 11), (43, y - 11), (46, y - 4), (42, y), (34, y - 2)], "7a4a38"), m.line([(34, y - 10), (42, y - 10)], "b06a48"), m.dots([(35, y - 8), (42, y - 3), (43, y - 8)], STLL)))
    c.line([(35, y - 1), (33, y + 5)], "b8ad94")
    hx, hy = {"prowl": (40, y - 17), "crouch": (41, y - 13), "leap": (43, y - 17), "run": (42, y - 14)}[mode]
    h = Cv(24, 20)
    rows = list(cat.SIDE)
    rows[0], rows[1], rows[2] = "....KK..............", "...KLFK......KKK....", "...KFPFK....KFPPKK.."        # one ear is torn
    h.blit(grid(rows, P), 0, 2)
    h.dots([(1, 11), (1, 14), (3, 16), (2, 13)], F)
    h.line([(9, 7), (12, 12)], "b06a5c")                                                               # an old scar
    for ex in (9, 14):
        h.rect(ex, 10, ex + 2, 12, K)
        h.rect(ex + (1 if ex == 14 else 0), 11, ex + 1 + (1 if ex == 14 else 0), 12, GR)
        h.dot(ex + 1, 11, GRL)
    h.h_(12, 17, 15, K)
    h.dots([(13, 16), (16, 16)], "ffffff")
    if mode in ("crouch", "leap"):
        h.rect(12, 15, 17, 18, "5c1f26")
        h.dots([(12, 15), (14, 15), (17, 15), (13, 18), (16, 18)], "ffffff")
        h.h_(12, 17, 19, K)
    c.blit(h, hx, hy)
    return c


CR, CRL, CRLL, CRD = "36b8b4", "8af0dc", "f0fff4", "1a6672"
DULL = ("3c5c66", "5f8088", "93aaae", "26404a")          # its glass when it has run into something


def shard(c, x, y, h, w, a, tone=(CR, CRL, CRLL, CRD)):
    """A splinter of glass grown out of a back. x, y: its root; a: degrees it leans to the right."""
    t = math.radians(a - 90)
    ux, uy = math.cos(t), math.sin(t)
    vx, vy = -uy, ux
    tip = (x + ux * h, y + uy * h)
    sl = (x + ux * h * 0.62 - vx * w, y + uy * h * 0.62 - vy * w)
    sr = (x + ux * h * 0.52 + vx * w, y + uy * h * 0.52 + vy * w)
    bl, br = (x - vx * w * 0.7, y - vy * w * 0.7), (x + vx * w * 0.7, y + vy * w * 0.7)
    part(c, lambda m: m.poly([tip, sr, br, bl, sl], tone[0]))
    c.poly([tip, sl, bl, (x, y)], tone[1])
    c.line([(tip[0], tip[1] + 1), (x, y)], tone[2])
    c.line([(sr[0] - 1, sr[1]), (br[0] - 1, br[1])], tone[3])


def shardback(k=0, mode="walk", z=1.0, shadow=True):
    """The shardback: whatever it was once, the glow made it as big as a cart and grew glass on its back.
    Its foot at (46, 66) of 96x74, or z times that. walk: four steps; wind and rush: its charge; daze: after a wall."""
    c = Small(96, 74, z)
    H, HL, HD, HDD = "4b3f4e", "6e5d6c", "322a38", "211b28"
    B, BL, BD = "cfc6ac", "f2ecd6", "8f8570"
    glass = (CR, CRL, CRLL, CRD) if mode != "daze" else DULL
    low = {"wind": 4, "rush": 2, "daze": 6}.get(mode, 0)
    st = {"walk": ((0, 0, 0, 0), (3, -3, -2, 3), (0, 1, 1, 0), (-3, 3, 3, -2))[k % 4], "wind": ((-2, -2, 4, 4), (-3, -1, 5, 2))[k % 2],
          "rush": ((-7, -4, 8, 5), (-2, 0, 3, 1), (6, 4, -5, -3), (1, 2, 0, -2))[k % 4], "daze": (-3, -4, 5, 4)}[mode]
    if mode == "rush":
        low += k % 2 * 2
    if shadow:
        c.d.ellipse((8 * z, 62 * z, 84 * z, 72 * z), fill=(12, 10, 18, 120))

    def leg(x, d, dark, y0=44):
        a, b = (HD, HDD) if dark else (H, HD)
        part(c, lambda m: (m.poly([(x - 6, y0), (x + 6, y0), (x + 5 + d, 62), (x - 5 + d, 62)], a), m.line([(x + 5, y0), (x + 4 + d, 61)], b), m.rect(x - 6 + d, 62, x + 6 + d, 66, a)))
        for q in range(3):
            part(c, lambda m: m.poly([(x + d - 4 + q * 4, 64), (x + d - 1 + q * 4, 64), (x + d + q * 4, 68)], B if not dark else BD))
    leg(24, st[1], True)
    leg(60, st[3], True)
    y = 20 + low
    for x, yy, h, w, a in ((20, y + 12, 17, 4, -38), (31, y + 5, 25, 5, -20), (44, y + 1, 30, 6, -6), (56, y + 3, 24, 5, 14), (38, y + 4, 17, 4, -30), (51, y + 3, 17, 4, 24)):
        shard(c, x, yy + 6, h, w, a, glass)
    part(c, lambda m: m.poly([(9, y + 28), (12, y + 17), (20, y + 9), (32, y + 4), (46, y + 2), (58, y + 5), (67, y + 13), (68, y + 24), (60, y + 32), (46, y + 36), (24, y + 36), (13, y + 34)], H))
    r = random.Random(11)
    for q in range(44):                                  # coarse fur, in tufts
        x, yy = r.randint(14, 62), r.randint(int(y + 9), int(y + 32))
        c.line([(x, yy), (x - 3, yy + 3)], r.choice((HL, HD, HD, HL, HDD)))
    c.line([(14, y + 15), (22, y + 8), (33, y + 4), (46, y + 3), (57, y + 6)], HL)
    c.poly([(14, y + 33), (24, y + 35), (46, y + 35), (60, y + 31), (58, y + 28), (40, y + 31), (20, y + 30)], HDD)
    for x, yy, h, w, a in ((26, y + 13, 14, 3, -30), (37, y + 9, 18, 4, -14), (50, y + 9, 16, 4, 6), (60, y + 13, 11, 3, 26)):
        shard(c, x, yy + 5, h, w, a, glass)
        c.dots([(x - 4, yy + 7), (x + 4, yy + 8), (x, yy + 9)], glass[3])
    for x, d in ((30, st[0]), (62, st[2])):              # the near legs grow out of the body: no line across it
        m = c.like()
        m.poly([(x - 9, 40 + low), (x - 6, 34 + low), (x + 3, 33 + low), (x + 9, 38 + low), (x + 9, 46 + low), (x + 6 + d, 58), (x + 6 + d, 65), (x - 6 + d, 65), (x - 6 + d, 58), (x - 9, 48 + low)], H)
        n = c.like()
        n.blit(m, 0, 0)
        n.edge(K)
        for q in range(n.h):
            for w in range(n.w):
                if n.p[w, q][3] and not m.p[w, q][3] and q < (53 + low) * z:
                    n.p[w, q] = rgb(HDD) if w > x * z else rgb(HD)
        c.blit(n, 0, 0)
        c.line([(x - 7, 40 + low), (x - 4, 35 + low), (x + 2, 34 + low)], HL)
        c.line([(x + 7, 46 + low), (x + 5 + d, 63)], HD)
        for q in range(7):
            a, b = x - 5 + (q * 5) % 11, 40 + low + q * 3
            c.line([(a, b), (a - 2, b + 3)], HL if q % 2 else HDD)
        for q in range(3):
            part(c, lambda m: m.poly([(x + d - 4 + q * 4, 63), (x + d - 1 + q * 4, 63), (x + d + 1 + q * 4, 69)], B))
    # the head: a plate of bone, which no blade gets through
    hy = y + 12 + {"walk": 0, "daze": 6}.get(mode, 3)
    part(c, lambda m: m.poly([(58, hy), (70, hy - 2), (80, hy + 5), (90, hy + 14), (90, hy + 20), (80, hy + 25), (66, hy + 24), (58, hy + 15)], H))
    part(c, lambda m: (m.poly([(62, hy - 3), (72, hy - 5), (82, hy + 2), (91, hy + 12), (89, hy + 16), (78, hy + 11), (68, hy + 11), (61, hy + 6)], B), m.line([(63, hy - 2), (72, hy - 4), (81, hy + 2), (89, hy + 11)], BL), m.line([(68, hy + 10), (78, hy + 10), (88, hy + 15)], BD)))
    c.crack(70, hy - 3, 10 if mode != "daze" else 20, BD, 0.5, 1, 3)
    c.rect(71, hy + 12, 76, hy + 15, K)
    if mode == "daze":
        c.line([(72, hy + 13), (75, hy + 13)], BD)
    else:
        c.rect(72, hy + 12, 75, hy + 14, "ff5a3a" if mode != "walk" else AM)
        c.dot(73, hy + 13, "fff0a8")
    c.rect(88, hy + 16, 91, hy + 18, K)
    c.line([(74, hy + 21), (88, hy + 20)], K)
    for x, h in ((78, 5), (85, 7)):
        part(c, lambda m: (m.poly([(x, hy + 20), (x + 3, hy + 20), (x + 3, hy + 19 - h)], BL)))
    part(c, lambda m: m.poly([(60, hy - 1), (57, hy - 8), (65, hy - 3)], HD))
    if mode == "wind":
        for q, (x, y, s) in enumerate(((9, 63, 3), (4 - k * 2, 60, 2), (13, 58 - k * 2, 2), (2 + k, 64, 1))):    # what its hind paws throw up
            c.ell(x - s, y - s, x + s, y + s, ("b9b6ae", "8d8b86")[q % 2])
    return c


def shimmer(k=0, dive=False):
    """A shimmer: a bell of light with an eye in it, and threads that hang. 44x56, its middle at (22, 22)."""
    c = Cv(44, 58)
    y = 6 + (0, 1, 2, 1)[k % 4]
    a, l, d = (VI, VIL, VID) if not dive else ("e0508a", "ffd2e4", "7a2458")
    for i, x in enumerate((10, 15, 20, 25, 30, 34)):     # the threads
        n = (20, 27, 32, 30, 25, 18)[i] if not dive else (9, 12, 15, 14, 11, 8)[i]
        pts = [(x + math.sin(q * 0.55 + i + k * 1.5) * (1.0 + q * 0.12), y + 21 + q) for q in range(n)]
        for q, p in enumerate(pts):
            if q % 5 != 4:
                c.p[max(0, min(43, int(p[0]))), min(57, int(p[1]))] = rgb(a if q % 3 else l)[:3] + (230 if q < n * 0.6 else 140,)
    for q in range(3):                                   # rings of its own light
        c.d.ellipse((2 - q, y - 3 - q, 41 + q, y + 28 + q), outline=rgb(a)[:3] + (60 - q * 18,))
    m = Cv(44, 58)
    m.poly([(6, y + 20), (6, y + 12), (10, y + 4), (17, y), (26, y), (33, y + 4), (37, y + 12), (37, y + 20), (33, y + 23), (29, y + 20), (25, y + 24), (21, y + 20), (17, y + 24), (13, y + 20), (9, y + 23)], d)
    m.poly([(9, y + 18), (9, y + 12), (12, y + 6), (18, y + 3), (25, y + 3), (31, y + 6), (34, y + 12), (34, y + 18), (28, y + 19), (15, y + 19)], a)
    m.edge(K)
    c.blit(m, 0, 0)
    c.line([(10, y + 13), (13, y + 6), (18, y + 3), (23, y + 3)], l)
    c.line([(11, y + 14), (14, y + 7), (18, y + 5)], l)
    for x in (12, 18, 24, 30):
        c.v_(x, y + 15, y + 20, d)
    c.ell(14, y + 6, 29, y + 18, "1c1236", K)             # and the eye
    c.ell(17, y + 7, 26, y + 17, l)
    c.ell(19, y + 9, 24, y + 15, "ffffff")
    c.rect(21, y + 9, 22, y + 15, "1c1236")
    return c


def tall_one(k=0, mode="walk"):
    """The Tall One: four legs like lamp posts, a bell of black glass, and in it the sun core it swallowed.
    150x192, its feet about (75, 184). walk: four steps; stomp_up, stomp; gaze: it looks, and the look burns;
    wound: worn out, it sits down and its light goes dim; dead."""
    c = Cv(150, 192)
    A, AL, AD = "221c3a", "4a3f7a", "120e22"
    cy = {"walk": 62 + (0, 1, 2, 1)[k % 4], "stomp_up": 57, "stomp": 72, "gaze": 64, "wound": 120, "dead": 130}[mode]
    down = mode in ("wound", "dead")
    dim = mode == "wound"
    out = mode == "dead"
    v, vl, vd = (VI, VIL, VID) if not down else (mix(VI, A, 0.55), mix(VIL, A, 0.6), mix(VID, A, 0.5))

    def leg(sx, sy, kx, ky, fx, fy, far):
        a, l = (AD, A) if far else (A, AL)
        part(c, lambda m: (m.line([(sx, sy), (kx, ky)], a, 6), m.poly([(kx - 3, ky), (kx + 3, ky), (fx + 1, fy), (fx - 1, fy)], a)))
        c.line([(sx - 1, sy), (kx - 1, ky)], l)
        c.line([(kx - 1, ky + 2), (fx - 1, fy - 6)], l)
        c.ell(kx - 5, ky - 5, kx + 5, ky + 5, vd, K)
        c.ell(kx - 3, ky - 3, kx + 2, ky + 2, v if not far else vd)
        c.dots([(kx - 1, ky - 2), (kx - 2, ky - 1)], vl)
        for q in (0.3, 0.55):
            x, y = kx + (fx - kx) * q, ky + (fy - ky) * q
            c.h_(x - 2, x + 2, y, v if not far else vd)
        part(c, lambda m: m.poly([(fx - 5, fy + 3), (fx, fy - 6), (fx + 5, fy + 3)], a))
    # where each foot is: the near left, the near right, the far left, the far right, and how high
    step = {"walk": (((0, 0), (0, 0), (0, 0), (0, 0)), ((3, 9), (-2, 0), (-2, 0), (2, 6)), ((0, 0), (0, 0), (0, 0), (0, 0)), ((-2, 0), (3, 9), (2, 6), (-2, 0)))[k % 4],
            "stomp_up": ((10, 40), (-10, 40), (0, 0), (0, 0)), "stomp": ((-6, 0), (6, 0), (-3, 0), (3, 0))}.get(mode, ((0, 0),) * 4)
    knee = cy - 2 if not down else cy - 44
    if out:
        leg(60, cy + 6, 36, knee + 22, 30, 176, True)
        leg(92, cy + 6, 116, knee + 22, 122, 176, True)
    else:
        leg(60, cy + 20 - 24 * down, 34, knee, 42 + step[2][0], 172 - step[2][1], True)
        leg(92, cy + 20 - 24 * down, 118, knee, 110 + step[3][0], 172 - step[3][1], True)
    # threads under it
    for i, x in enumerate((52, 58, 64, 70, 76, 82, 88, 94, 99)):
        n = min((30, 44, 56, 66, 70, 62, 52, 40, 26)[i], 182 - cy - 32)
        for q in range(n):
            px = x + math.sin(q * 0.22 + i * 0.9 + k * 1.57) * (1.0 + q * 0.05)
            if q % 7 != 6:
                c.dot(px, cy + 32 + q, v if q % 4 else vl)
    # the bell
    part(c, lambda m: m.poly([(36, cy + 34), (34, cy + 14), (38, cy - 8), (47, cy - 27), (60, cy - 38), (75, cy - 42), (90, cy - 38), (103, cy - 27), (112, cy - 8), (116, cy + 14), (114, cy + 34),
                              (106, cy + 40), (98, cy + 33), (90, cy + 42), (82, cy + 35), (75, cy + 44), (68, cy + 35), (60, cy + 42), (52, cy + 33), (44, cy + 40)], A))
    c.mottle((34, cy - 42, 116, cy + 42), {A: "2c2450"}, 9, 0.42, 5, 1.0)
    c.line([(37, cy + 20), (37, cy + 10), (41, cy - 8), (49, cy - 25), (61, cy - 36), (74, cy - 40)], AL)
    c.line([(39, cy + 20), (40, cy + 8), (44, cy - 7), (52, cy - 23), (62, cy - 33)], v)
    for x0, x1 in ((50, 46), (62, 59), (75, 75), (88, 91), (100, 104)):
        c.line([(75 + (x0 - 75) * 0.5, cy - 36), (x0, cy - 12), (x1, cy + 34)], AD)
    for q in range(7):
        c.rect(43 + q * 11, cy + 28 - abs(q - 3), 45 + q * 11, cy + 30 - abs(q - 3), v)
        c.dot(43 + q * 11, cy + 28 - abs(q - 3), vl)
    # what it swallowed
    hot = mode == "gaze"
    rim, mid, core, heart = (("8a2a1e", "ff7a3a", "ffd27a", "ffffff") if hot else (AMD, AM, AML, "ffffff"))
    if dim:
        rim, mid, core, heart = "4a2c22", "8a5a2c", "b98a44", "d8b46a"
    if out:
        rim, mid, core, heart = "241c22", "2f2428", "3a2c2c", "463430"
    c.ell(75 - 27, cy - 23, 75 + 27, cy + 27, AD, K)
    c.ell(75 - 24, cy - 20, 75 + 24, cy + 24, "3a2030")
    c.ell(75 - 20, cy - 16, 75 + 20, cy + 20, rim)
    c.ell(75 - 16, cy - 12, 75 + 16, cy + 16, mid)
    c.ell(75 - 11, cy - 8, 75 + 9, cy + 11, core)
    c.ell(75 - 7, cy - 5, 75 + 4, cy + 6, heart)
    if not down:
        for a in range(0, 360, 45 if not hot else 30):
            t = math.radians(a + 22 + (15 * (k % 2) if hot else 0))
            c.line([(75 + math.cos(t) * 17, cy + 2 + math.sin(t) * 17), (75 + math.cos(t) * 23, cy + 2 + math.sin(t) * 23)], mid)
    c.line(arc(75, cy + 2, 26, 160, 330, 30), v)
    pupil = "3a2030" if not hot else "5c0f14"
    if dim:                                              # its eye is nearly shut
        c.ell(75 - 20, cy - 16, 75 + 20, cy + 3, "1c1430")
        c.h_(75 - 19, 75 + 19, cy - 3, AL)
        for x, d in ((74, 0), (75, 1), (76, 0)):
            c.v_(x, cy + 3, cy + 9 + d, pupil)
    elif out:
        c.crack(60, cy - 14, 34, "0a0812", 0.6, 1, 4, 2)
        c.crack(90, cy - 20, 26, "0a0812", -0.4, 1, 9, 1)
    else:
        w = 1 if not hot else 0                          # it looks at you out of its own light
        for x in range(75 - w, 76 + w):
            c.v_(x, cy - 10 + abs(x - 75), cy + 13 - abs(x - 75), pupil)
    # splinters that go round its head and touch nothing
    for i, (a, rr) in enumerate(((200, 58), (228, 62), (258, 60), (290, 61), (318, 58), (342, 60))):
        t = math.radians(a + k * 8)
        x, y = 75 + math.cos(t) * rr, cy + math.sin(t) * rr * 0.92
        if out:
            x, y = 14 + i * 24, 182 - (i % 2) * 5
        if dim:
            y = min(y + 10, 176)
        if y > 7:
            part(c, lambda m: m.poly([(x, y - 6), (x + 3, y), (x, y + 6), (x - 3, y)] if not out else [(x - 6, y), (x, y - 3), (x + 6, y), (x, y + 3)], v))
            c.line([(x - 1, y - 4), (x - 1, y + 2)] if not out else [(x - 4, y - 1), (x, y - 2)], vl)
    if out:
        leg(50, cy + 12, 22, knee + 30, 8, 184, False)
        leg(100, cy + 12, 128, knee + 30, 142, 184, False)
    else:
        leg(50, cy + 24 - 30 * down, 18, knee + 4 - step[0][1] // 2, 12 + step[0][0], 184 - step[0][1], False)
        leg(100, cy + 24 - 30 * down, 132, knee + 4 - step[1][1] // 2, 138 + step[1][0], 184 - step[1][1], False)
    return c


# ---- what they carry, lying along x, the grip at (32, 32) of a 64x64 picture

def glowing(m, pts, core, rim, w=3):
    m.line(pts, rim, w)
    m.line(pts, core, max(1, w - 2))


def h_blade(m, new=False):
    """The arc blade: dark steel with a line of light for an edge. The old one's light has gaps."""
    G, GL = ("2a3c6c", "6f9ce8") if new else ("5a3c30", "9a6a48")
    m.rect(25, 31, 34, 33, G)
    m.dots([(27, 31), (29, 32), (31, 33), (33, 31)], GL)
    m.rect(23, 30, 24, 34, ST)
    m.poly([(35, 27), (38, 27), (39, 29), (39, 35), (38, 37), (35, 37)], ST)
    m.v_(35, 28, 36, STLL)
    m.rect(36, 31, 37, 33, CY if new else AM)
    if new:
        m.poly([(40, 28), (59, 28), (64, 33), (58, 36), (40, 36)], STDD)
        m.h_(40, 58, 34, STD)
        m.h_(40, 57, 35, ST)
        m.h_(40, 59, 28, CY)
        m.h_(40, 60, 29, CYL)
        m.h_(40, 61, 30, CY)
        m.line([(59, 28), (63, 32)], CYL)
        m.dots([(44, 32), (49, 32), (54, 32)], CY)
    else:
        m.poly([(40, 29), (55, 29), (60, 33), (55, 35), (40, 35)], STDD)
        m.h_(40, 55, 34, STD)
        m.h_(41, 44, 29, AM)
        m.h_(47, 52, 29, AM)
        m.h_(42, 44, 30, AML)
        m.h_(48, 51, 30, AML)
        m.dots([(55, 30), (57, 31)], AM)
        m.dots([(46, 33), (52, 32)], "9c4f33")


def h_caster(m):
    """The pulse caster: throws light. Two arms like a bow's, and no string."""
    m.poly([(26, 32), (31, 32), (30, 39), (25, 39)], "5a3c30")
    m.line([(27, 33), (27, 38)], "9a6a48")
    m.poly([(22, 26), (44, 26), (50, 28), (50, 32), (22, 32)], ST)
    m.h_(23, 44, 26, STLL)
    m.h_(22, 50, 32, STD)
    m.rect(27, 28, 38, 30, STDD)
    for q in range(4):
        m.rect(28 + q * 3, 28, 29 + q * 3, 30, CY if q < 3 else CYD)
    m.poly([(46, 20), (49, 20), (54, 27), (50, 28)], STD)
    m.poly([(46, 40), (49, 40), (54, 31), (50, 31)], STD)
    m.line([(47, 21), (52, 27)], STL)
    m.ell(51, 26, 57, 32, CY)
    m.ell(53, 27, 56, 31, CYL)


def h_axe(m):
    m.rect(24, 31, 50, 33, STD)
    m.h_(24, 50, 31, STL)
    m.rect(25, 31, 31, 33, "5a3c30")
    m.poly([(43, 31), (42, 24), (47, 19), (54, 20), (52, 31)], ST)
    m.line([(43, 24), (47, 20), (53, 21)], STLL)
    m.line([(55, 19), (57, 25), (54, 32)], CY, 2)
    m.line([(56, 20), (57, 25), (55, 31)], CYL)
    m.rect(44, 30, 51, 34, STDD)
    m.rect(46, 31, 48, 32, CY)


def h_pick(m):
    m.rect(24, 31, 50, 33, STD)
    m.h_(24, 50, 31, STL)
    m.rect(25, 31, 31, 33, "5a3c30")
    m.poly([(47, 17), (50, 20), (52, 27), (53, 32), (52, 37), (50, 44), (47, 47), (48, 42), (48, 22)], ST)
    m.line([(48, 19), (51, 26), (52, 32)], STLL)
    m.dots([(47, 16), (47, 17), (48, 18), (47, 47), (47, 46), (48, 45)], CYL)
    m.rect(46, 29, 51, 35, STDD)
    m.rect(48, 31, 49, 33, CY)


def h_spade(m):
    m.rect(18, 31, 42, 33, STD)
    m.h_(18, 42, 31, STL)
    m.rect(15, 28, 17, 36, "5a3c30")
    m.rect(41, 28, 44, 36, ST)
    m.v_(41, 28, 36, STLL)
    m.poly([(45, 27), (54, 27), (60, 32), (54, 37), (45, 37)], CYD)
    m.poly([(46, 28), (53, 28), (58, 32), (53, 35), (46, 35)], CY)
    m.line([(46, 28), (54, 28), (59, 32)], CYL)


def h_hoe(m):
    m.rect(20, 31, 51, 33, STD)
    m.h_(20, 51, 31, STL)
    m.rect(21, 31, 27, 33, "5a3c30")
    m.rect(49, 29, 54, 35, STDD)
    m.rect(51, 31, 52, 33, GR)
    m.poly([(51, 36), (55, 36), (55, 42), (53, 45), (51, 41)], CYD)
    m.v_(54, 36, 42, CYL)
    m.v_(53, 36, 43, CY)


def h_hook(m):
    """Tilda's: a stores hook on a long shaft, its inner edge lit. Slow, and heavy."""
    m.rect(17, 31, 48, 34, STD)
    m.h_(17, 48, 31, STL)
    m.rect(22, 31, 28, 34, "6b4430")
    m.dots([(23, 32), (25, 33), (27, 32)], "b4804c")
    m.rect(44, 29, 49, 36, STDD)
    m.poly([(49, 28), (56, 26), (62, 30), (63, 38), (59, 45), (53, 48), (50, 46), (55, 42), (57, 37), (56, 33), (52, 32), (49, 34)], ST)
    m.line([(50, 28), (56, 27), (61, 31), (62, 37)], STLL)
    m.line([(51, 46), (56, 42), (58, 37), (57, 33)], CY, 2)
    m.line([(56, 41), (58, 37), (58, 34)], CYL)
    m.rect(46, 31, 47, 33, AM)


def h_rod(m):
    """Old Bram's: a tram's signal rod. The lamp at its end throws a long beam."""
    m.rect(13, 31, 47, 33, "6b4a37")
    m.h_(13, 47, 31, "a87c50")
    m.rect(12, 30, 15, 34, ST)
    m.rect(28, 30, 31, 34, STD)
    m.v_(29, 30, 34, STL)
    m.poly([(46, 28), (52, 26), (53, 29), (49, 32), (53, 35), (52, 38), (46, 36)], ST)
    m.line([(47, 28), (52, 26)], STLL)
    m.ell(51, 29, 57, 35, AM)
    m.ell(53, 30, 56, 33, AML)


def h_cutter(m):
    """Pip's: a tin cutter with more light in it than it was made with."""
    m.rect(27, 30, 35, 34, "a8412f")
    m.h_(27, 35, 30, "e07a5a")
    m.rect(35, 29, 37, 35, STDD)
    m.poly([(38, 30), (46, 30), (50, 32), (46, 34), (38, 34)], CY)
    m.h_(38, 47, 32, CYL)
    m.dots([(40, 32), (43, 32)], "ffffff")


CREW_HELD = {"hook": h_hook, "rod": h_rod, "cutter": h_cutter}
HELD = {"blade": lambda m: h_blade(m), "nova": lambda m: h_blade(m, True), "caster": h_caster, "axe": h_axe, "pick": h_pick, "spade": h_spade, "hoe": h_hoe}


def held(name, turn=0):
    import items
    c = Cv(64, 64)
    part(c, HELD[name])
    return items.turned(c, turn) if turn else c


def force_shield(c, x, y, h=30, flip=False):
    """A wall of light, seen from the side: it stands before the one who holds it."""
    s = -1 if flip else 1
    pts = [(x + s * int(5 * math.sin(math.pi * q / 12)), y - h // 2 + h * q // 12) for q in range(13)]
    for off, al in ((-3 * s, 60), (-2 * s, 100), (-1 * s, 150)):
        for a, b in zip(pts, pts[1:]):
            c2 = Cv(c.w, c.h)
            c2.line([(a[0] + off, a[1]), (b[0] + off, b[1])], rgb(CY)[:3] + (al,))
            c.blit(c2, 0, 0)
    c.line(pts, CY, 2)
    c.line([(p[0] + s, p[1]) for p in pts[2:-2]], CYL)


def charge(c, x, y):
    """A shock charge, 12x13 about its foot."""
    part(c, lambda m: (m.ell(x - 6, y - 12, x + 5, y - 1, STD), m.rect(x - 2, y - 14, x + 1, y - 12, ST)))
    c.line(arc(x - 0.5, y - 6.5, 4, 180, 280), STLL)
    c.rect(x - 5, y - 8, x + 4, y - 5, K)
    for q in range(3):
        c.rect(x - 4 + q * 3, y - 7, x - 3 + q * 3, y - 6, ("ff5a7a", "ff9ab0", "ff5a7a")[q])


def orb(c, x, y):
    """The lamp drone: it lights his way by itself."""
    part(c, lambda m: (m.ell(x - 4, y - 4, x + 4, y + 4, ST), m.line([(x - 7, y - 1), (x - 5, y - 1)], STL), m.line([(x + 5, y - 1), (x + 7, y - 1)], STL)))
    c.ell(x - 2, y - 2, x + 2, y + 2, AM, K)
    c.dots([(x - 1, y - 1), (x, y - 1), (x, y)], AML)
    c.dots([(x - 3, y - 3), (x - 2, y - 3)], STLL)


def hero(pose="idle", way="down"):
    names = cat.NAMES
    im = Image.open(os.path.join(ART, "cat.png"))
    r = ("down", "up", "side").index(way)
    c = Cv(S, S)
    c.blit(im.crop((names.index(pose) * S, r * S, names.index(pose) * S + S, r * S + S)), 0, 0)
    return c


if __name__ == "__main__":
    import sys
    big = Image.new("RGB", (1900, 1000), (92, 96, 92))
    x, y, z = 4, 4, 4
    row = 0
    for f in [hero(), bram(), tilda(), pip(), bram("side"), tilda("side"), pip("side"), stray(), stray(1), stray(0, "crouch"), stray(0, "leap"), shimmer(), shimmer(2), shimmer(0, True),
              shardback(), shardback(0, "rush"), townscat(BLACK_, ("7a4a5c", "a8708a", "54303e"), scarf="c9a23a"), townscat(CREAM_, ("5a5f8a", "868cc0", "3a3e60"), "side", scarf="4f9a8a")]:
        im = f.im.resize((f.w * z, f.h * z), 0)
        if x + im.width > 1900:
            x, y, row = 4, y + row + 4, 0
        big.paste(im, (x, y), im)
        x += im.width
        row = max(row, im.height)
    big.save(sys.argv[1])
    big = Image.new("RGB", (1500, 780), (92, 96, 92))
    f = tall_one().im.resize((600, 768), 0)
    big.paste(f, (4, 4), f)
    for i, n in enumerate(HELD):
        f = held(n).im.crop((10, 12, 66, 52)).resize((56 * 7, 40 * 7), 0)
        big.paste(f, (620 + (i % 2) * 410, 4 + (i // 2) * 250), f)
    big.save(sys.argv[1].replace(".png", "_2.png"))
