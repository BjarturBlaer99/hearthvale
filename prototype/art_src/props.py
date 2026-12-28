"""What stands in the street apart from the houses, each a picture of its own so the cat can walk
behind it: the tram, the lamp posts, boards, the bin. props.json keeps where each one's foot is."""
import json
import random
from px import *
from street import *

FEET = {}


def put(name, c, foot):
    c.save("props/" + name)
    FEET[name] = {"foot": list(foot), "size": [c.w, c.h]}


def tram():
    c = Cv(216, 112)
    R, RD, RL = "6d342a", "582f32", "904136"
    G, GD = "5d6466", "413f4a"
    # the shadow on the setts
    c.d.ellipse((2, 92, 213, 111), fill=(20, 16, 24, 120))
    # undercarriage
    c.rect(20, 104, 196, 108, "24222b")
    c.box(98, 105, 124, 111, "35323d")
    for x in range(101, 122, 6):
        c.rect(x, 106, x + 3, 109, BLACK)
    for x in (60, 71, 83, 137, 148, 159):
        c.ell(x - 4, 104, x + 4, 111, "35323d", BLACK)
        c.ell(x - 2, 106, x + 2, 109, None, "56565d")
    # body: the red lower half with rounded ends
    c.poly([(6, 82), (6, 92), (9, 99), (15, 103), (24, 107), (193, 107), (202, 103), (208, 99), (211, 92), (211, 82)], R, BLACK)
    c.poly([(8, 90), (12, 97), (20, 102), (27, 105), (27, 101), (18, 97), (12, 90)], "4a2a2c")
    c.poly([(209, 90), (205, 97), (197, 102), (190, 105), (190, 101), (199, 97), (205, 90)], "4a2a2c")
    # the cream upper half
    c.poly([(8, 58), (9, 80), (17, 87), (30, 91), (187, 91), (200, 87), (208, 80), (209, 58)], "c7b590", BLACK)
    c.h_(30, 187, 68, "8f7962")
    c.h_(30, 187, 69, "8f7962")
    c.h_(30, 187, 90, "a87f57")
    c.h_(33, 184, 91, "7a453b")
    c.h_(33, 184, 105, "582f32")
    c.h_(28, 189, 106, BLACK)
    # end windows
    for m in (0, 1):
        X = (lambda v: v) if m == 0 else (lambda v: 217 - v)
        c.poly([(X(9), 63), (X(15), 67), (X(15), 83), (X(10), 79)], BLACK, "8f7962")
        c.poly([(X(17), 69), (X(28), 71), (X(28), 88), (X(18), 84)], BLACK, "653b35")
        c.line([(X(16), 84), (X(29), 90)], "7a453b")
        c.poly([(X(17), 93), (X(28), 95), (X(28), 102), (X(18), 99)], "4c4e55", "8b4e3f")
        c.dots([(X(22), 99), (X(23), 98), (X(24), 99), (X(24), 100), (X(25), 100), (X(26), 97)], RD)
        c.rect(min(X(11), X(13)), 91, max(X(11), X(13)), 95, "b78c5e")
        c.rect(min(X(11), X(12)), 92, max(X(11), X(12)), 94, "fee97d")
        c.dots([(X(7), 83), (X(7), 84), (X(7), 85)], "fee97d")
        # door and step
        a, b = sorted((X(33), X(52)))
        c.box(a, 70, b, 103, RD)
        c.rect(a + 1, 71, b - 1, 72, "7a453b")
        c.rect(a + 1, 88, b - 1, 102, R)
        c.rect(a + 2, 73, a + 7, 86, BLACK)
        c.rect(b - 7, 73, b - 2, 86, BLACK)
        c.v_((a + b) // 2, 72, 102, "35323d")
        c.v_((a + b) // 2 + 1, 72, 102, "8b4e3f")
        for x in (a + 5, b - 5):
            c.ell(x - 2, 91, x + 2, 99, "4c4e55", "35323d")
            c.dots([(x, 93), (x, 94)], "7e8b8e")
        c.box(a, 103, b, 107, "3b3842")
        c.box(a - 1, 107, b + 1, 111, "7a453b")
        c.h_(a, b, 108, "a76b4f")
    # the long windows
    for x in (59, 80, 101, 122, 143):
        c.box(x, 72, x + 19, 89, BLACK, "653b35")
        c.h_(x + 1, x + 18, 72, "8b4e3f")
        c.h_(x + 1, x + 18, 77, "4e3436")
        c.h_(x + 1, x + 18, 78, "653b35")
        c.dots([(x, 72), (x + 19, 72), (x, 89), (x + 19, 89)], "c7b590")
        c.v_(x + 20, 72, 89, "a87f57")
    c.box(56, 92, 165, 100, "4c4e55", "8b4e3f")
    c.h_(56, 165, 101, BLACK)
    c.rect(57, 93, 78, 99, RD)
    c.v_(79, 93, 99, "35323d")
    for (x, w) in ((95, 6), (128, 9), (150, 7)):
        c.poly([(x, 99), (x + w // 2, 95), (x + w, 96), (x + w + 3, 99)], RD)
    for (x, w) in ((108, 5), (70, 7), (150, 6)):
        c.rect(x, 102, x + w, 105, "7a3a30" if w != 5 else RD)
    # the roof
    c.poly([(9, 60), (9, 46), (14, 40), (20, 36), (28, 33), (190, 33), (197, 36), (204, 40), (209, 46), (209, 60), (203, 64), (195, 67), (187, 68), (30, 68), (22, 67), (14, 64)], G, BLACK)
    c.h_(29, 189, 34, RL)
    c.poly([(11, 58), (15, 62), (23, 65), (31, 66), (186, 66), (194, 65), (202, 62), (207, 58), (207, 60), (202, 64), (194, 67), (31, 67), (15, 64)], GD)
    c.h_(31, 186, 66, "35323d")
    c.v_(10, 47, 58, "7a453b")
    c.v_(208, 47, 58, "7a453b")
    c.line([(11, 45), (15, 40), (21, 37)], "8b4e3f")
    # rust eating in from the edges
    for pts in ([(24, 35), (43, 35), (40, 38), (39, 40), (36, 41), (34, 38), (28, 37)], [(11, 48), (12, 47), (12, 60), (14, 63), (11, 60)],
                [(185, 35), (193, 36), (199, 39), (196, 41), (195, 46), (196, 51), (193, 48), (191, 42), (187, 38)],
                [(203, 48), (207, 46), (207, 59), (204, 60), (206, 55), (202, 52)], [(24, 50), (29, 49), (27, 52), (23, 52)]):
        c.poly(pts, R)
    for x, w in ((34, 11), (67, 12), (117, 20), (172, 15)):
        c.poly([(x - w // 2, 67), (x, 60), (x + w // 2, 67)], R)
        c.poly([(x - w // 2, 67), (x - w // 4, 64), (x + w // 4, 64), (x + w // 2, 67)], RD)
    # the raised middle
    c.poly([(52, 34), (167, 34), (167, 58), (52, 58)], G)
    c.v_(52, 34, 58, BLACK)
    c.v_(168, 34, 58, BLACK)
    c.v_(53, 35, 54, RL)
    c.v_(167, 35, 53, RL)
    c.poly([(86, 34), (133, 34), (126, 38), (120, 43), (119, 47), (124, 51), (134, 54), (78, 54), (90, 51), (98, 47), (98, 43), (93, 38)], R)
    c.h_(53, 167, 54, "7a3a30")
    c.poly([(54, 58), (57, 55), (163, 55), (166, 58)], "35323d", BLACK)
    c.h_(53, 167, 59, GD)
    c.h_(25, 58, 46, "4a4951")
    # the two current collectors
    c.box(59, 41, 81, 47, R)
    c.rect(61, 43, 79, 45, "1a1216")
    c.box(130, 35, 161, 47, G)
    c.rect(131, 36, 132, 38, "c7b590")
    c.h_(132, 158, 46, GD)
    c.box(145, 41, 158, 44, R)
    c.box(157, 37, 161, 47, RL)

    def pole(x0, y0, x1, y1):
        c.line([(x0, y0 - 1), (x1, y1 - 1)], BLACK, 3)
        c.line([(x0, y0 + 1), (x1, y1 + 1)], BLACK, 2)
        c.line([(x0, y0), (x1, y1)], RL, 2)
        c.line([(x0, y0 + 1), (x1, y1 + 1)], "7a453b")
    pole(71, 44, 26, 23)
    pole(154, 42, 135, 20)
    for (x, y, tx) in ((26, 22, 34), (135, 19, 140)):
        c.line([(x, y), (tx, y - 10)], BLACK, 4)
        c.line([(x, y), (tx, y - 10)], "7e8b8e", 2)
        c.box(x - 2, y - 1, x + 2, y + 3, R)
    return c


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
    c.ell(24, 9, 34, 19, None, "96a09d")                 # a wheel in it
    c.ell(25, 10, 33, 18, None, "4c4e55")
    c.line([(29, 10), (29, 18)], "7e8b8e")
    c.line([(25, 14), (33, 14)], "7e8b8e")
    c.line([(12, 16), (6, 5)], BLACK, 3)
    c.line([(12, 16), (6, 5)], "7e8b8e", 1)
    put("heap", c, (24, 29))
    c = Cv(48, 34)
    c.d.ellipse((4, 26, 43, 33), fill=(20, 16, 24, 90))
    for k in range(16):
        x = r.randint(8, 34)
        c.box(x, r.randint(24, 28), x + r.randint(3, 7), 30, r.choice(("6c787a", "7a453b", "5d6466", "35323d")))
    put("heap_done", c, (24, 29))
    c = Cv(28, 24)                                       # a travelling trunk, shut and open
    c.box(3, 8, 24, 21, "7a453b")
    c.rect(4, 9, 23, 12, "8b4e3f")
    c.h_(4, 23, 13, BLACK)
    for x in (7, 19):
        c.box(x, 8, x + 2, 21, "b78c5e")
    c.box(12, 11, 15, 15, "fee97d")
    put("trunk", c, (13, 21))
    c = Cv(28, 24)
    c.box(3, 2, 24, 10, "582f32")
    c.box(3, 10, 24, 21, "7a453b")
    c.rect(5, 11, 22, 13, "1a1216")
    for x in (7, 19):
        c.box(x, 13, x + 2, 21, "b78c5e")
    put("trunk_done", c, (13, 21))
    for name, w, h, cols in (("rock_stone", 26, 24, ("696665", "868178", "4c4e55", None)), ("rock_coal", 26, 24, ("4c4e55", "696665", "35323d", "1a1216")),
                             ("rock_iron", 26, 24, ("696665", "868178", "4c4e55", "b0604a")), ("rock_copper", 26, 24, ("696665", "868178", "4c4e55", "5fa08a"))):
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


if __name__ == "__main__":
    put("tram", tram(), (108, 104))
    for k in "abcd":
        im, foot = lamp(k)
        put("lamp_" + k, im, foot)
    small()
    json.dump(FEET, open(os.path.join(ART, "props.json"), "w"), indent=1)
