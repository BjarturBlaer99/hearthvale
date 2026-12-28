"""The crew: Tilda, Old Bram, Pip, Hazel, Soot, Fern, Dot and Button, drawn by future.py. And the hens of the garden.
Each stands on two feet at (28, 50) of a 56x56 frame, as he does. people.json names the pictures and says where
the paws are in those that hold something."""
import json
import sys
from px import *
import future as fu

K = "08080e"


def breathe(c):
    """All above the belt a pixel lower."""
    o = Cv(c.w, c.h)
    o.blit(c, 0, 0)
    for y in range(38, 0, -1):
        for x in range(c.w):
            o.p[x, y] = c.p[x, y - 1]
    return o


def speaks(c, x, y, tongue="a84f50"):
    """An open mouth, its middle at x."""
    c.rect(x - 2, y, x + 2, y + 2, K)
    c.rect(x - 1, y + 1, x + 1, y + 2, tongue)
    c.h_(x - 1, x + 1, y + 3, K)


# ---- each of the crew: how they stand, walk, work, fight, sit and sleep

WAYS = ("down", "up", "side")
CREW = {"tilda": fu.tilda, "bram": fu.bram, "pip": fu.pip, "hazel": fu.hazel, "soot": fu.soot, "fern": fu.fern, "dot": fu.dot, "button": fu.button}
WIDE = {"tilda": 3, "bram": 0, "pip": -1, "hazel": 1, "soot": 0, "fern": 0, "dot": -1, "button": -1}
LOW = {"pip": 3, "dot": 5, "button": 5}                    # a short cat's paws hang lower
MOUTH = {"tilda": (27, 23), "bram": (27, 25), "pip": (27, 28), "hazel": (27, 25), "soot": (27, 25), "fern": (27, 25), "dot": (27, 32), "button": (27, 32)}
SAYS = {"tilda": ((14, 34), (44, 33)), "bram": ((12, 32), (39, 38)), "pip": ((13, 29), (42, 31)), "hazel": ((13, 33), (43, 32)), "soot": ((15, 35), (41, 34)), "fern": ((13, 32), (43, 32)), "dot": ((14, 36), (42, 36)), "button": ((16, 40), (41, 35))}
NAMES = ["rest", "breathe", "blink", "speak"] + ["walk_%d" % k for k in range(6)] + ["work_0", "work_1", "swing_0", "swing_1", "swing_2", "aim", "hurt", "sit", "sit_blink"]
WALK = ((4, 0, -4, 0), (1, 0, -1, 3), (-2, 0, 2, 3), (-4, 0, 4, 0), (-1, 3, 1, 0), (2, 3, -2, 0))


def lowered(c, by):
    o = Cv(c.w, c.h)
    o.blit(c, 0, by)
    return o


def seated(who, way, shut):
    """Down on the ground, feet out before them, paws on their knees."""
    fn, w = CREW[who], WIDE[who]
    hands = {"down": ((21 - w, 39), (35 + w, 39)), "up": ((19 - w, 39), (37 + w, 39)), "side": (None, (34, 37))}[way]
    if who in ("dot", "button"):                         # already near the ground
        hands = {"down": ((22 - w, 42), (34 + w, 42)), "up": ((20 - w, 42), (36 + w, 42)), "side": (None, (34, 40))}[way]
        c = lowered(fn(way, hands=hands, shut=shut, sits=True, hem=44), 6)
    else:
        c = lowered(fn(way, hands=hands, shut=shut, sits=True, hem=42), 8)
    if way == "down":
        boot = ("a8412f", "d06a4c", "6f2a24") if who == "pip" else ("3a3640", "56525e", "26232c")
        for x in (20 - w, 30 + w):
            part(c, lambda m: (m.rect(x, 46, x + 6, 50, boot[0]), m.h_(x + 1, x + 5, 46, boot[1]), m.h_(x, x + 6, 50, boot[2])))
    return c


def part(c, fn):
    fu.part(c, fn)


def poses(who):
    """Every picture of one of them: three ways, in the order of NAMES. And where the paws are in each."""
    fn = CREW[who]
    low = LOW.get(who, 0)
    w = WIDE[who]
    out, paws = {}, {}

    def add(way, n, hands=None, **kw):
        c = fn(way, hands=hands, **kw)
        out[way, n] = c
        if hands and hands[1]:
            paws["%s/%s" % (way, n)] = {"near": [hands[1][0] - 28, hands[1][1] - 50], "far": [hands[0][0] - 28, hands[0][1] - 50] if hands[0] else None}
        return c
    for way in WAYS:
        side = way == "side"
        add(way, "rest")
        out[way, "breathe"] = breathe(out[way, "rest"])
        add(way, "blink", shut=True)
        c = fn(way, hands=SAYS[who] if way == "down" else None)
        if way == "down":
            speaks(c, *MOUTH[who])
        elif side:
            c.rect(33, MOUTH[who][1], 35, MOUTH[who][1] + 2, K)
            c.rect(34, MOUTH[who][1] + 1, 35, MOUTH[who][1] + 1, "a84f50")
        out[way, "speak"] = c
        for k, (s0, l0, s1, l1) in enumerate(WALK):
            sw = (3, 1, -1, -3, -1, 1)[k]
            tl = (0, 1, 1, 0, -1, -1)[k]
            if side:
                c = fn(way, hands=((31 + sw, 38 + low), (29 - sw, 38 + low)), step=(s0, s1), lift=(l0, l1), tl=tl)
            else:
                u = (0, 3, 2, 0, 0, 0)[k], (0, 0, 0, 0, 3, 2)[k]
                c = fn(way, hands=((19 - w, 38 + low - (sw > 0) * 2), (37 + w, 38 + low - (sw < 0) * 2)), lift=u, tl=tl)
            out[way, "walk_%d" % k] = breathe(c) if k in (0, 3) else c
        y = low
        if side:
            add(way, "work_0", ((39, 33 + y), (37, 36 + y)))
            add(way, "work_1", ((41, 29 + y), (38, 37 + y)))
            add(way, "swing_0", ((26, 36 + y), (17, 26 + y)), lean=-1, step=(2, -2))
            add(way, "swing_1", ((25, 37 + y), (42, 32 + y)), lean=2, step=(-3, 3))
            add(way, "swing_2", ((26, 38 + y), (36, 43 + y)), lean=2, step=(-3, 3))
            add(way, "aim", ((41, 32 + y), (30, 34 + y)), step=(-2, 2))
            add(way, "hurt", ((36, 30 + y), (22, 32 + y)), lean=-2, shut=True)
        else:
            d = way == "down"
            add(way, "work_0", ((23, 35 + y), (33, 35 + y)) if d else ((21, 27 + y), (35, 27 + y)))
            add(way, "work_1", ((23, 32 + y), (33, 37 + y)) if d else ((21, 24 + y), (35, 29 + y)))
            add(way, "swing_0", ((20, 36 + y), (43 + w, 28 + y)))
            add(way, "swing_1", ((20, 38 + y), (30, 42 + y if d else 24 + y)))
            add(way, "swing_2", ((21, 36 + y), (15 - w, 38 + y if d else 30 + y)))
            add(way, "aim", ((24, 41 + y), (32, 35 + y)) if d else ((26, 24 + y), (34, 28 + y)))
            add(way, "hurt", ((16 - w, 31 + y), (40 + w, 31 + y)), shut=True)
        out[way, "sit"] = seated(who, way, False)
        out[way, "sit_blink"] = seated(who, way, True)
    return out, paws


def asleep(who, k):
    """In bed: a head on the pillow, and a blanket of their own that goes up and down. 44x46; Pip lies along
    the top bunk and Hazel along the one below it, and they are 76 wide."""
    if who in ("pip", "hazel"):
        c = Cv(76, 30)
        head = fu.head_side(fu.GINGER, True, 2) if who == "pip" else fu.head_side(fu.BROWN, True)
        a, al, ad = ("7a4a8a", "a878b8", "54305f") if who == "pip" else ("b06a3c", "dc9a62", "7a4226")
        c.blit(head, 1, 1 if who == "pip" else 4)
        part(c, lambda m: (m.poly([(17, 14 - k), (30, 11 - k), (52, 12 - k), (70, 15), (74, 20), (74, 25), (15, 25), (14, 19)], a), m.line([(18, 14 - k), (30, 12 - k), (52, 13 - k), (69, 16)], al),
                           m.h_(16, 73, 24, ad), m.line([(40, 15), (44, 23)], ad), m.line([(58, 16), (60, 23)], ad)))
        return c
    c = Cv(44, 46)
    if who == "soot":
        head = fu.head_down(fu.BLACK_, None, True)
        for x, y in ((5, 0), (6, 0), (7, 0), (6, 1)):
            head.p[x, y] = (0, 0, 0, 0)
        head.dots([(5, 1), (6, 2), (7, 1)], K)
        col = ("7a4a5c", "a8708a", "54303e")
    elif who == "fern":
        head = fu.head_down(fu.CREAM_, None, True)
        col = ("4f8a68", "80bc90", "356048")
    elif who == "dot":
        head = fu.head_down(fu.WHITE_, None, True, 1)
        head.rect(16, 4, 19, 7, "50505e")
        head.dots([(16, 4), (19, 7)], fu.WHITE_["F"])
        col = ("58a0a0", "8ed0c8", "3a6a70")
    elif who == "button":
        head = fu.head_down(fu.GREY, None, True, 1)
        col = ("a86a3a", "d89a5c", "744424")
    elif who == "tilda":
        head = fu.head_down(dict(fu.ORANGE), dict(fu.BLACK_, W="f8f8f4", S="c9d0cc"), True)
        col = ("9c4a3a", "cc7a5c", "6c2f2a")
    else:
        head = fu.head_down(fu.SILVER, None, True)
        col = ("3f6a7a", "6f9cac", "2a4854")
    c.blit(head, 9, 0 if who in ("dot", "button") else 1)
    if who == "bram":
        part(c, lambda m: (m.poly([(12, 13), (17, 16), (22, 14), (27, 16), (32, 13), (30, 20), (22, 24), (14, 20)], "f4f4ee"), m.line([(18, 18), (20, 21)], "d2d6d8"), m.line([(26, 18), (24, 21)], "d2d6d8")))
        c.dots([(21, 12), (22, 12)], "dc7a72")
    part(c, lambda m: (m.poly([(5, 19 - k), (14, 17 - k), (30, 17 - k), (39, 19 - k), (41, 44), (3, 44)], col[0]), m.line([(5, 20 - k), (14, 18 - k), (30, 18 - k), (39, 20 - k)], col[1]), m.rect(5, 21 - k, 39, 22 - k, col[1]),
                       m.line([(13, 25), (16, 34), (14, 42)], col[2]), m.line([(29, 24), (27, 33), (31, 42)], col[2]), m.h_(4, 40, 43, col[2])))
    return c


def curled(k):
    """Soot on the floor by the forge, before there is a bed: a black ring of a cat, nose under tail. 40x24."""
    c = Cv(40, 24)
    F, L, D = "34343f", "50505e", "22222c"
    part(c, lambda m: (m.ell(4, 6 - k, 34, 22, F), m.ell(7, 7 - k, 29, 15, L), m.ell(8, 9 - k, 31, 20, F)))
    part(c, lambda m: (m.poly([(14, 6 - k), (28, 6 - k), (33, 14), (30, 19), (12, 19), (8, 13)], "7a4a5c"), m.line([(14, 7 - k), (27, 7 - k), (31, 12)], "a8708a"), m.line([(17, 11), (19, 18)], "54303e"), m.rect(23, 11, 27, 15, "a86a3a")))
    head = fu.head_side(fu.BLACK_, True)
    c.blit(head.im.crop((0, 0, 20, 15)), 1, 7, True)
    part(c, lambda m: (m.line([(35, 14), (34, 20), (25, 22), (15, 22)], F, 4), m.rect(11, 20, 15, 23, "6a6a78")))
    c.h_(17, 32, 20, D)
    part(c, lambda m: (m.rect(14, 17, 21, 20, "c9a23a"), m.h_(14, 21, 17, "f0d070")))
    return c


HEN = {"K": K, "W": "efe6d2", "S": "c9b69a", "R": "cf3f34", "O": "e8962e", "B": "a8815a", "E": "1a1218", "D": "8a6544"}
HEN_A = ["......KK..........", ".....KRRK.........", "....KRWWK.........", "...KWWEWK.........", "..KOOWWWK.....KK..", "...KRWWWK...KKWSK.", "...KRWWWWKKKWWWSK.", "....KWWWWWWWWWWSK.",
         "....KWWWBBBBWWSSK.", "....KWWBDBDBBWSK..", "....KSWWBBBBWSSK..", ".....KSSWWWSSSK...", "......KKSSSSKK....", "........KKKK......", ".......OK.OK......", ".......O..O.......", "......OO.OO......."]
HEN_PECK = ["..................", "..................", "..................", "..............KK..", "............KKWSK.", ".....KKKKKKKWWWSK.", "....KWWWWWWWWWWSK.", "...KWWWWBBBBWWSSK.",
            "...KWWWBDBDBBWSK..", "..KWWWWWBBBBWSSK..", ".KRWWKSSWWWSSSK...", "KRWEWKKKSSSSKK....", "KRWWWK..KKKK......", ".KOWK..OK.OK......", "..OK...O..O.......", "......OO.OO.......", ".................."]


def hen(k):
    rows = list(HEN_PECK if k == 3 else HEN_A)
    if k == 1:
        rows[14:] = [".......OK..OK.....", "......OO....O.....", "...........OO....."]
    if k == 2:
        rows[14:] = ["........OKOK......", ".........OO.......", "........OOO......."]
    c = Cv(20, 18)
    c.blit(grid(rows, HEN), 1, 0)
    return c


if __name__ == "__main__":
    shown, hands = [], {}
    for name in CREW:
        got, hands[name] = poses(name)
        sheet = Cv(fu.S * len(NAMES), fu.S * 3)
        for row, way in enumerate(WAYS):
            for col, n in enumerate(NAMES):
                sheet.blit(got[way, n], col * fu.S, row * fu.S)
        sheet.save("people/" + name)
        shown.append(sheet)
        nap = [asleep(name, k) for k in range(2)]
        strip(nap, nap[0].w, nap[0].h).save("people/%s_asleep" % name)
    nap = [curled(k) for k in range(2)]
    strip(nap, nap[0].w, nap[0].h).save("people/soot_curled")
    json.dump({"names": NAMES, "hands": hands}, open(os.path.join(ART, "people.json"), "w"))
    hens = [hen(k) for k in range(4)]
    strip(hens, 20, 18).save("hen")
    if len(sys.argv) > 1:
        half = 10
        big = Image.new("RGB", (half * 56 * 3, 56 * 3 * 3 * 2 + 150), (92, 106, 98))
        for i, sheet in enumerate(shown):
            for part_ in range(2):
                im = sheet.im.crop((part_ * half * 56, 0, min(sheet.w, (part_ + 1) * half * 56), 168))
                if len(sys.argv) > 2 and sys.argv[2] != str(i):
                    continue
                y = part_ * 504
                im = im.resize((im.width * 3, im.height * 3), 0)
                big.paste(im, (0, y), im)
        x = 0
        for name in CREW:
            for k in range(2):
                f = asleep(name, k)
                im = f.im.resize((f.w * 3, f.h * 3), 0)
                big.paste(im, (x, 1010), im)
                x += im.width + 6
        big.save(sys.argv[1])
