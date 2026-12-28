"""The people of the street: Tilda at her counter, Old Bram, and Pip. And the hens of the garden.
Each stands on his feet at (24, 52) of a 48x56 frame: resting, breathing, blinking, speaking."""
import json
import sys
from px import *

K = "08080e"
W, H, FX, FY = 48, 56, 24, 52
SK, SKD, SKL = "d9a07c", "a86e55", "efc3a0"


def part(c, fn):
    m = Cv(W, H)
    fn(m)
    c.blit(m.edge(K), 0, 0)


def face(m, x0, y0, w, h, skin, dark):
    m.rect(x0, y0, x0 + w - 1, y0 + h - 1, skin)
    m.h_(x0, x0 + w - 1, y0 + h - 1, dark)
    m.dots([(x0, y0 + h - 1), (x0 + w - 1, y0 + h - 1)], dark)


def eyes(c, xl, xr, y, mode, col="2a1c22"):
    for x in (xl, xr):
        if mode == "blink":
            c.h_(x, x + 1, y + 1, SKD)
        else:
            c.v_(x, y, y + 1, col)
            c.v_(x + 1, y, y + 1, "f4ead8" if False else col)
            c.dot(x, y, "f4ead8")


def tilda(mode):
    """A broad trader in a patched green coat, a red scarf round her hair, a leather apron."""
    c = Cv(W, H)
    b = 1 if mode == "breathe" else 0
    coat, coat_l, coat_d = "4e6b4a", "6f8f62", "33493a"
    for x in (17, 26):                                        # boots
        part(c, lambda m: (m.rect(x, 44, x + 5, 52, "4a3328"), m.h_(x, x + 5, 52, "2f2019"), m.v_(x + 1, 45, 50, "6b4a37")))
    part(c, lambda m: (m.poly([(16, 25 + b), (32, 25 + b), (35, 46), (13, 46)], coat), m.line([(17, 27 + b), (15, 45)], coat_l), m.line([(32, 28 + b), (34, 45)], coat_d), m.h_(13, 35, 46, coat_d)))
    part(c, lambda m: (m.poly([(19, 29 + b), (29, 29 + b), (31, 43), (17, 43)], "86583a"), m.line([(19, 31 + b), (18, 42)], "aa7648"), m.box(21, 35 + b, 27, 40, "6b442e", "54331f"), m.h_(22, 26, 36 + b, "aa7648")))
    arm = 28 + b
    if mode == "speak":
        part(c, lambda m: (m.line([(15, arm), (12, arm + 7)], coat, 5), m.rect(10, arm + 8, 14, arm + 12, SK)))
        part(c, lambda m: (m.line([(33, arm), (38, arm + 3)], coat, 5), m.rect(37, arm - 3, 41, arm + 1, SK)))
    else:
        part(c, lambda m: (m.rect(11, arm - 2, 15, arm + 9, coat), m.v_(11, arm - 1, arm + 8, coat_l), m.rect(11, arm + 10, 15, arm + 13, SK)))
        part(c, lambda m: (m.rect(33, arm - 2, 37, arm + 9, coat), m.v_(37, arm - 1, arm + 8, coat_d), m.rect(33, arm + 10, 37, arm + 13, SK)))
    part(c, lambda m: (m.rect(20, 23 + b, 28, 26 + b, "b3432f"), m.h_(20, 28, 26 + b, "7c2a22")))
    y = 11 + b
    part(c, lambda m: (m.rect(17, y + 2, 31, y + 9, SK), m.rect(18, y + 10, 30, y + 12, SK), m.v_(17, y + 2, y + 9, SKL), m.v_(31, y + 2, y + 9, SKD), m.h_(19, 29, y + 12, SKD)))
    part(c, lambda m: (m.poly([(16, y + 4), (17, y - 2), (20, y - 5), (28, y - 5), (31, y - 2), (32, y + 4), (30, y + 1), (18, y + 1)], "b3432f"), m.line([(18, y - 2), (20, y - 4), (27, y - 4)], "d9694a"), m.poly([(31, y), (35, y + 2), (34, y + 6), (32, y + 4)], "b3432f")))
    c.dots([(20, y - 1), (24, y - 2), (28, y - 1), (22, y - 3), (26, y - 3)], "f0d9a8")
    c.h_(18, 30, y + 2, "6b442e")
    eyes(c, 20, 27, y + 5, mode)
    c.dots([(24, y + 7), (23, y + 8), (24, y + 8)], SKD)
    c.dots([(19, y + 8), (18, y + 8), (30, y + 8), (29, y + 8)], "e08a6c")
    if mode == "speak":
        c.rect(22, y + 10, 26, y + 11, "6b2a2a")
    else:
        c.h_(21, 26, y + 10, "8c4a3c")
        c.dot(27, y + 9, "8c4a3c")
    return c


def bram(mode):
    """An old man: a long grey coat, a white beard, a flat cap, a stick made of tram rail."""
    c = Cv(W, H)
    b = 1 if mode == "breathe" else 0
    coat, coat_l, coat_d = "565c74", "7b83a0", "3a3d54"
    part(c, lambda m: (m.v_(37, 20, 52, "8f8a80"), m.v_(38, 20, 52, "5b5750"), m.h_(33, 38, 19, "8f8a80"), m.dot(33, 20, "8f8a80")))
    for x in (18, 25):
        part(c, lambda m: (m.rect(x, 46, x + 4, 52, "3b2c28"), m.h_(x, x + 4, 52, "261b1a")))
    part(c, lambda m: (m.poly([(17, 25 + b), (31, 25 + b), (33, 49), (15, 49)], coat), m.line([(18, 27 + b), (17, 48)], coat_l), m.v_(24, 30 + b, 48, coat_d), m.line([(31, 27 + b), (32, 48)], coat_d), m.h_(15, 33, 49, coat_d)))
    c.dots([(26, 34 + b), (26, 39 + b), (26, 44 + b)], "d9b052")
    c.box(18, 40, 22, 44, "8a5a38", "54331f")
    up = mode == "speak"
    part(c, lambda m: (m.rect(12, 27 + b, 16, 37 + b, coat), m.v_(12, 28 + b, 36 + b, coat_l), m.rect(12, 38 + b, 16, 41 + b, SK)) if not up else (m.line([(15, 28 + b), (9, 31 + b)], coat, 5), m.rect(6, 25 + b, 10, 29 + b, SK)))
    part(c, lambda m: (m.line([(32, 28 + b), (36, 34 + b)], coat, 5), m.rect(35, 32 + b, 40, 36 + b, SK)))
    y = 11 + b
    part(c, lambda m: (m.rect(18, y + 1, 30, y + 9, SKL), m.v_(30, y + 2, y + 8, SK)))
    part(c, lambda m: (m.poly([(17, y + 7), (20, y + 8), (28, y + 8), (31, y + 7), (31, y + 13), (27, y + 20), (24, y + 22), (21, y + 20), (17, y + 13)], "e6e3da"), m.line([(20, y + 12), (22, y + 18)], "b8b6b2"), m.line([(27, y + 11), (26, y + 18)], "b8b6b2")))
    part(c, lambda m: (m.poly([(15, y + 1), (17, y - 4), (22, y - 6), (28, y - 5), (32, y - 2), (34, y + 1)], "6b4a37"), m.line([(18, y - 3), (22, y - 5), (27, y - 4)], "8f6a4a"), m.h_(16, 34, y + 1, "4a3328")))
    eyes(c, 20, 27, y + 4, mode)
    c.h_(19, 21, y + 3, "cfccc4")
    c.h_(27, 29, y + 3, "cfccc4")
    c.rect(23, y + 5, 25, y + 8, SK)
    c.dot(25, y + 8, SKD)
    c.h_(20, 28, y + 9, "f6f3ea")
    if up:
        c.rect(23, y + 11, 25, y + 12, "6b2a2a")
    return c


def pip(mode):
    """A child in a yellow raincoat much too large, with goggles pushed up."""
    c = Cv(W, H)
    b = 1 if mode == "breathe" else 0
    coat, coat_l, coat_d = "d9a13a", "f2c95a", "9c6c28"
    for x in (19, 25):
        part(c, lambda m: (m.rect(x, 46, x + 4, 52, "a8412f"), m.h_(x, x + 4, 52, "6f2a24"), m.v_(x + 1, 47, 50, "d06a4c")))
    part(c, lambda m: (m.poly([(19, 32 + b), (29, 32 + b), (33, 48), (15, 48)], coat), m.line([(20, 34 + b), (17, 47)], coat_l), m.v_(24, 34 + b, 47, coat_d), m.line([(29, 34 + b), (32, 47)], coat_d), m.h_(15, 33, 48, coat_d)))
    up = mode == "speak"
    part(c, lambda m: (m.line([(18, 34 + b), (14, 41 + b)], coat, 5), m.rect(12, 42 + b, 15, 44 + b, SKL)) if not up else (m.line([(17, 34 + b), (12, 28 + b)], coat, 5), m.rect(9, 23 + b, 12, 26 + b, SKL)))
    part(c, lambda m: (m.line([(30, 34 + b), (34, 41 + b)], coat, 5), m.rect(33, 42 + b, 36, 44 + b, SKL)))
    y = 17 + b
    part(c, lambda m: (m.poly([(15, y + 14), (14, y + 5), (17, y - 1), (24, y - 4), (31, y - 1), (34, y + 5), (33, y + 14)], coat), m.line([(16, y + 5), (18, y), (24, y - 3)], coat_l), m.line([(33, y + 5), (32, y + 13)], coat_d)))
    c.rect(18, y + 3, 30, y + 13, SKL)
    c.h_(19, 29, y + 14, SKD)
    c.poly([(18, y + 5), (18, y + 2), (30, y + 2), (30, y + 6), (27, y + 3), (24, y + 5), (21, y + 3)], "8a4a2c")
    for x in (18, 25):                                       # the goggles
        c.box(x, y - 1, x + 5, y + 3, "7fc0c8", K)
        c.dots([(x + 1, y), (x + 2, y)], "d8f4f0")
    c.h_(24, 24, y + 1, "4a3328")
    eyes(c, 20, 27, y + 7, mode)
    c.dots([(19, y + 10), (29, y + 10)], "e89a7c")
    c.dot(24, y + 9, SKD)
    c.rect(23, y + 11, 25, y + 12, "6b2a2a") if up else c.h_(22, 26, y + 12, "a8573f")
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


MODES = ("rest", "breathe", "blink", "speak")
if __name__ == "__main__":
    out = []
    for name, fn in (("tilda", tilda), ("bram", bram), ("pip", pip)):
        fr = [fn(m) for m in MODES]
        strip(fr, W, H).save("people/" + name)
        out += fr
    hens = [hen(k) for k in range(4)]
    strip(hens, 20, 18).save("hen")
    if len(sys.argv) > 1:
        cat = Image.open(os.path.join(ART, "cat.png")).crop((0, 0, 56, 56))
        big = Image.new("RGB", (48 * 13 * 3, 56 * 3 * 2), (110, 106, 96))
        for i, f in enumerate(out + [None]):
            im = (f.im if f else cat)
            im = im.resize((im.width * 3, im.height * 3), 0)
            big.paste(im, (i * 144, 0), im)
        for i, f in enumerate(hens):
            im = f.im.resize((120, 108), 0)
            big.paste(im, (i * 140 + 20, 190), im)
        big.save(sys.argv[1])
