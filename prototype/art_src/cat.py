"""The hero: a grey tabby in a blue cape. The head is written out pixel by pixel; the body is drawn
part by part, so every pose keeps its lines. cat.json says where each picture's paw is."""
import json
import sys
from px import *

K = "08080e"
F, FL, FD = "6d7177", "8e959b", "474953"
Wt, WS = "eaf0e4", "b9c4bc"
P, PD = "dc7a72", "a84f50"
E1, E2 = "f2b632", "fff29a"
B, BL, BD, BI = "2459b3", "427bbe", "183c80", "0e1838"
G, GD = "f2b236", "b0701f"
C = {"K": K, "F": F, "L": FL, "D": FD, "W": Wt, "S": WS, "P": P, "R": PD, "E": E1, "e": E2, "B": B}
S, FX, FY = 56, 28, 50                        # a frame's side, and where the feet stand in it
HALF = ["..KK.......", ".KLFK......", ".KPLFK.....", ".KPPLFKKKKK", ".KPPFFFLDFD", ".KRFFFLFDFD", ".KFFFLLFFFD", ".KDFFFFFFFF", "KFFKKKKFFFF", "KDFeEKKFFFF",
        "KFFFEEKFFWP", "KDDFFFWWWWR", "KFFFWWWWWWK", ".KDWWWWWKKW", "..KSWWWWWWW", "...KKSSSSSS", ".....KKKKKK"]
SIDE = ["....KK........KKK...", "...KLFK......KFPK...", "...KFPFK....KFPPK...", "...KFPPFKKKKFFPFK...", "...KFFFFDLDFDFFFK...", "..KFFFFLDFDFDFFFFK..", "..KFFFFFDFDFFFFFFK..",
        "..KDFFFFFFFFFFFFFK..", "..KFFFFFFKKKFFKKFK..", "..KDDFFFFeEKFFeKFK..", "..KFFFFFFEEKFWEKWK..", "..KDDFFFFFFWWWWPPK..", "..KFFFFFFWWWWWWWRK..", "...KDDFFWWWWWKKKWK..",
        "....KFFWWWWWWWWWK...", ".....KKSSSSSSSKK....", ".......KKKKKKK......"]


def mirror(rows):
    return [r + r[::-1] for r in rows]


def head(way, shut=False, hurt=False):
    if way == "side":
        rows = list(SIDE)
        if shut or hurt:
            rows[8] = "..KFFFFFFFFFFFFFFK.."
            rows[9] = "..KDDFFFFKKKFFKKFK.."
            rows[10] = "..KFFFFFFFFFFWWFWK.." if not hurt else "..KFFFFFKFFFKWKWWK.."
        return grid(rows, C)
    rows = list(HALF)
    if way == "up":
        rows = [r.replace("P", "F").replace("R", "F").replace("E", "F").replace("e", "F").replace("W", "F").replace("S", "D") for r in rows]
        for k, r in ((8, "KFFFFFFFFFF"), (9, "KDFFFFFLFFD"), (10, "KFFFFFFFFFD"), (11, "KDDFFFLFFFF"), (12, "KFFFFFFFFFD"), (13, ".KDFFFFFFFD"), (14, "..KDFFFFFFF")):
            rows[k] = r
    elif shut or hurt:
        rows[8] = "KFFFFFFFFFF"
        rows[9] = "KDFKKKKFFFF" if not hurt else "KDFKFFKFFFF"
        rows[10] = "KFFFFFFFFWP" if not hurt else "KFFFKKFFFWP"
    c = Cv(26, 17)
    c.blit(grid(mirror(rows), C), 2, 0)
    if way == "down":                                    # whiskers
        for y in (10, 12):
            c.dots([(0, y), (1, y), (24, y), (25, y)], K)
    return c


def part(c, fn):
    m = Cv(S, S)
    fn(m)
    c.blit(m.edge(K), 0, 0)


def limb(m, a, b, w, paw, col=F, band=True):
    """A leg or an arm from a to b with a white paw at b."""
    n = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1])))
    for k in range(n + 1):
        t = k / n
        x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
        cc = col
        if band and k % 4 == 2 and t < 0.75:
            cc = FD
        m.rect(round(x - w / 2), round(y - w / 2), round(x - w / 2) + w - 1, round(y - w / 2) + w - 1, cc)
    p = paw
    x0, y0 = round(b[0] - p / 2), round(b[1] - p / 2)
    m.rect(x0, y0, x0 + p - 1, y0 + p - 1, Wt)
    m.h_(x0, x0 + p - 1, y0 + p - 1, WS)


def leg(m, x, top, foot, out=0):
    m.rect(x, top, x + 4, foot - 3, F)
    m.h_(x, x + 4, foot - 5, FD)
    m.rect(x + min(out, 0), foot - 2, x + 4 + max(out, 0), foot, Wt)
    m.dots([(x + 1, foot), (x + 3, foot)], WS)


def tail(m, pts, w=4):
    n = 0
    for a, b in zip(pts, pts[1:]):
        d = max(1, int(math.hypot(b[0] - a[0], b[1] - a[1])))
        for k in range(d):
            x, y = a[0] + (b[0] - a[0]) * k / d, a[1] + (b[1] - a[1]) * k / d
            m.rect(round(x), round(y), round(x) + w - 1, round(y) + w - 1, F if n % 6 < 4 else FD)
            n += 1
    x, y = pts[-1]
    m.rect(round(x), round(y) - 1, round(x) + w, round(y) + 3, Wt)
    m.h_(round(x), round(x) + w, round(y) + 3, WS)


def upright(way, bob=0, lift=(0, 0), step=(0, 0), hands=None, lean=0, flare=0, tl=0, shut=False, hurt=False, hx=0, hy=0, free=True):
    """The cat on two feet. bob: how low he sinks; lift, step: each foot up and forward; hands: where
    the left and right paw are (None: at his sides); lean: how far his head and chest go forward."""
    c = Cv(S, S)
    b = bob
    T = 27 + b                                           # his shoulders
    if way == "down":
        part(c, lambda m: tail(m, [(36, 42 + b), (41, 38 + b), (42 + tl, 32 + b), (41 + tl, 27 + b)]))
        part(c, lambda m: m.poly([(20, T), (36, T), (41 + flare, 43 + b), (15 - flare, 43 + b)], BI))
        part(c, lambda m: leg(m, 22, 42 + b, FY - lift[0] - 1 + 1))
        part(c, lambda m: leg(m, 30, 42 + b, FY - lift[1]))

        def torso(m):
            m.rect(22, T, 34, 43 + b, F)
            m.rect(21, T + 6, 35, 41 + b, F)
            m.ell(23, T + 3, 33, 44 + b, Wt)
            m.h_(26, 30, 43 + b, WS)
        part(c, torso)
        L, R = hands or ((20, 38 + b), (36, 38 + b))
        part(c, lambda m: m.poly([(18, T - 1), (22, T - 1), (18 - flare, 43 + b), (14 - flare, 43 + b)], B))
        part(c, lambda m: m.poly([(34, T - 1), (38, T - 1), (42 + flare, 43 + b), (38 + flare, 43 + b)], B))
        for x0, x1 in ((19, 15 - flare), (37, 41 + flare)):
            c.line([(x0, T + 1), (x1, 41 + b)], BL)
        if L:
            part(c, lambda m: limb(m, (21, T + 3), L, 4, 5))
        if R:
            part(c, lambda m: limb(m, (35, T + 3), R, 4, 5))

        def scarf(m):
            m.poly([(19, T - 3), (37, T - 3), (38, T), (34, T + 2), (22, T + 2), (18, T)], B)
            m.h_(20, 36, T - 2, BL)
            m.h_(23, 33, T + 1, BD)
        part(c, scarf)
        part(c, lambda m: m.rect(27, T + 1, 29, T + 4, G))
        c.dots([(28, T + 3), (29, T + 4)], GD)
        c.blit(head("down", shut, hurt), 15 + hx, 10 + b + hy)
    elif way == "up":
        part(c, lambda m: leg(m, 22, 42 + b, FY - lift[0]))
        part(c, lambda m: leg(m, 30, 42 + b, FY - lift[1]))
        L, R = hands or ((18, 38 + b), (38, 38 + b))
        if L:
            part(c, lambda m: limb(m, (20, T + 3), L, 4, 5))
        if R:
            part(c, lambda m: limb(m, (36, T + 3), R, 4, 5))

        def cape(m):
            m.poly([(20, T - 2), (36, T - 2), (39 + flare, 44 + b), (17 - flare, 44 + b)], B)
            m.line([(23, T), (20 - flare, 43 + b)], BL)
            m.line([(24, T), (21 - flare, 43 + b)], BL)
            m.line([(28, T + 4), (28, 44 + b)], BD)
            m.line([(33, T + 1), (35 + flare, 43 + b)], BD)
            m.line([(34, T + 1), (36 + flare, 43 + b)], BD)
            m.h_(18 - flare, 38 + flare, 44 + b, BD)
        part(c, cape)
        part(c, lambda m: tail(m, [(27, 43 + b), (31, 40 + b), (34 + tl, 34 + b), (34 + tl, 29 + b)]))
        part(c, lambda m: (m.poly([(19, T - 3), (37, T - 3), (37, T + 1), (19, T + 1)], B), m.h_(20, 36, T - 2, BL)))
        c.blit(head("up"), 15 + hx, 10 + b + hy)
    else:
        L, R = hands or (None, (31 + lean, 38 + b))
        part(c, lambda m: tail(m, [(20, 41 + b), (15, 39 + b), (12 + tl, 34 + b), (12 + tl, 28 + b)]))
        part(c, lambda m: leg(m, 27 + step[1], 41 + b, FY - lift[1], 1))
        if L:
            part(c, lambda m: limb(m, (31 + lean, T + 3), L, 4, 5, FD, False))
        part(c, lambda m: leg(m, 22 + step[0], 41 + b, FY - lift[0], 1))

        def torso(m):
            m.poly([(23 + lean, T), (33 + lean, T), (34 + lean, T + 6), (33, 43 + b), (21, 43 + b), (21, 36 + b)], F)
            m.poly([(31 + lean, T + 1), (34 + lean, T + 1), (35 + lean, T + 7), (33, 42 + b), (30, 42 + b), (30 + lean, T + 6)], Wt)
            m.v_(30, 38 + b, 42 + b, WS)
        part(c, torso)

        def cape(m):
            m.poly([(23 + lean, T - 1), (31 + lean, T - 1), (30 + lean, T + 6), (27, 44 + b), (14 - flare, 42 + b), (18 - flare // 2, 35 + b)], B)
            m.line([(25 + lean, T + 1), (19 - flare // 2, 41 + b)], BL)
            m.line([(26 + lean, T + 1), (20 - flare // 2, 41 + b)], BL)
            m.line([(29 + lean, T + 4), (25, 43 + b)], BD)
            m.line([(28 + lean, T + 6), (24, 43 + b)], BD)
            m.line([(15 - flare, 42 + b), (26, 44 + b)], BD)
        part(c, cape)
        if R:
            part(c, lambda m: limb(m, (29 + lean, T + 4), R, 4, 5))
        part(c, lambda m: (m.poly([(22 + lean, T - 3), (35 + lean, T - 3), (36 + lean, T + 1), (22 + lean, T + 1)], B), m.h_(23 + lean, 34 + lean, T - 2, BL)))
        part(c, lambda m: m.rect(34 + lean, T, 36 + lean, T + 2, G))
        c.dot(36 + lean, T + 2, GD)
        c.blit(head("side", shut, hurt), 18 + lean + hx, 10 + b + hy)
    return c, hands


def gallop(k):
    """Running on all fours, as in the street picture. Six pictures to a bound."""
    c = Cv(S, S)
    #        hind near,far  fore near,far, rise, stretch
    poses = (((-11, 0), (-8, -1), (12, 0), (15, -2), 0, 2), ((-7, -3), (-12, -2), (7, 0), (10, -1), 0, 1), ((0, -3), (-4, -4), (2, -2), (5, -1), -1, -1),
             ((6, 0), (2, -1), (-1, -3), (2, -5), -2, -2), ((3, 0), (6, 0), (6, -6), (9, -5), -2, 0), ((-6, 0), (-3, 0), (12, -4), (14, -6), -1, 2))
    h1, h2, f1, f2, rise, st = poses[k]
    y = 36 + rise
    hx, fx = 17 - st // 2, 34 + st // 2
    part(c, lambda m: tail(m, [(12 - st // 2, y - 2), (8 - st // 2, y - 6), (7 - st // 2 + (k % 3 == 0), y - 12), (9 - st // 2, y - 17)]))
    part(c, lambda m: limb(m, (hx, y + 5), (hx + h2[0], FY - 2 + h2[1]), 4, 5, FD, False))
    part(c, lambda m: limb(m, (fx, y + 4), (fx + f2[0], FY - 2 + f2[1]), 4, 5, FD, False))

    def body(m):
        m.poly([(11 - st // 2, y - 1), (18, y - 4), (32, y - 5), (39 + st // 2, y - 3), (39 + st // 2, y + 4), (33, y + 7), (20, y + 7), (13 - st // 2, y + 6)], F)
        m.poly([(22, y + 6), (36 + st // 2, y + 5), (34, y + 8), (24, y + 8)], Wt)
    part(c, body)
    part(c, lambda m: limb(m, (hx, y + 4), (hx + h1[0], FY - 2 + h1[1]), 5, 5))
    part(c, lambda m: limb(m, (fx, y + 4), (fx + f1[0], FY - 2 + f1[1]), 4, 5))

    def cape(m):
        q = (0, 1, 2, 2, 1, 0)[k]
        m.poly([(34 + st // 2, y - 7), (38 + st // 2, y), (28, y + 6), (21, y + 5), (9 - st // 2, y + 2 - q), (6 - st // 2, y - 1 - q), (14, y - 5), (24, y - 7)], B)
        m.line([(12, y - 3), (22, y - 6), (32, y - 6)], BL)
        m.line([(14, y - 2), (24, y - 5), (33, y - 5)], BL)
        m.line([(10, y + 1 - q), (22, y + 4), (29, y + 4)], BD)
        m.line([(18, y + 1), (28, y)], BD)
    part(c, cape)
    part(c, lambda m: (m.poly([(32 + st // 2, y - 10), (39 + st // 2, y - 5), (40 + st // 2, y + 2), (36 + st // 2, y + 2), (31 + st // 2, y - 5)], B), m.line([(33 + st // 2, y - 8), (38 + st // 2, y - 3)], BL)))
    c.blit(head("side"), 34 + st // 2, y - 19 + (1 if k in (0, 5) else 0))
    return c, None


def fallen():
    c = Cv(S, S)
    part(c, lambda m: tail(m, [(12, 44), (8, 43), (5, 45), (3, 46)]))
    part(c, lambda m: m.poly([(12, 40), (30, 38), (36, 42), (36, 49), (12, 49)], F))
    part(c, lambda m: m.poly([(10, 42), (18, 38), (32, 38), (34, 45), (24, 49), (8, 48)], B))
    c.line([(14, 42), (30, 40)], BL)
    c.line([(12, 47), (26, 47)], BD)
    part(c, lambda m: m.rect(14, 47, 19, 50, Wt))
    part(c, lambda m: m.rect(26, 47, 31, 50, Wt))
    c.blit(head("side", True), 30, 33)
    return c, None


def poses(way):
    """Every pose this way he faces, in the order of NAMES."""
    out = {}
    side = way == "side"
    for n, (b, s) in {"idle": (0, 0), "breathe": (1, 0), "blink": (0, 1)}.items():
        c, h = upright(way, shut=bool(s), tl=1 if n == "breathe" else 0, hy=0) if n != "breathe" else upright(way, hands=None, tl=1, hy=1)
        out[n] = (c, h)
    walk = ((4, 0, -4, 0), (1, 0, -1, 3), (-2, 0, 2, 3), (-4, 0, 4, 0), (-1, 3, 1, 0), (2, 3, -2, 0))
    for k, (s0, l0, s1, l1) in enumerate(walk):
        b = 1 if k in (0, 3) else 0
        sw = (3, 1, -1, -3, -1, 1)[k]
        if side:
            hands = ((31 + sw, 38 + b), (29 - sw, 38 + b))
            out["walk_%d" % k] = upright(way, b, (l0, l1), (s0, s1), hands, 0, k % 2, (0, 1, 1, 0, -1, -1)[k])
        else:
            u = (0, 3, 2, 0, 0, 0)[k], (0, 0, 0, 0, 3, 2)[k]
            hands = ((20 if way == "down" else 18, 38 + b - (sw > 0) * 2), (36 if way == "down" else 38, 38 + b - (sw < 0) * 2))
            out["walk_%d" % k] = upright(way, b, u, (0, 0), hands, 0, k % 2, (0, 1, 1, 0, -1, -1)[k])
    for k in range(6):
        if side:
            out["run_%d" % k] = gallop(k)
        else:
            u = (0, 6, 4, 0, 0, 0)[k], (0, 0, 0, 0, 6, 4)[k]
            b = (2, 0, -1, 2, 0, -1)[k]
            hands = ((19, 34 + b), (37, 40 + b)) if k < 3 else ((19, 40 + b), (37, 34 + b))
            out["run_%d" % k] = upright(way, b, u, (0, 0), hands, 0, 2 + k % 2, (1, 2, 1, -1, -2, -1)[k], hy=1 if way == "down" else 0)
    if side:
        arms = {"swing_0": (((26, 36)), (17, 26), -1), "swing_1": ((25, 37), (42, 32), 2), "swing_2": ((26, 38), (36, 43), 2), "raise": ((29, 20), (24, 18), -1), "strike": ((41, 38), (39, 41), 2),
                "pour": ((40, 34), (38, 36), 1), "guard": ((26, 37), (38, 33), 0), "guard_hit": ((25, 37), (35, 33), -1), "draw": ((41, 31), (27, 32), 0), "loose": ((41, 31), (23, 30), 0)}
        for n, (l, r, lean) in arms.items():
            st = (3, -3) if n in ("swing_1", "swing_2", "strike") else (0, 0)
            out[n] = upright(way, 1 if n in ("swing_2", "strike", "guard_hit") else 0, (0, 0), (st[1], st[0]), (l, r), lean, 1 if lean > 0 else 0)
        out["hold"] = upright(way, 0, hands=((33, 14), (24, 13)))
        out["hurt"] = upright(way, 1, hands=((36, 30), (22, 32)), lean=-2, flare=2, hurt=True)
    else:
        d = way == "down"
        arms = {"swing_0": ((20, 36), (42, 28)), "swing_1": ((20, 38), (30, 42 if d else 24)), "swing_2": ((21, 36), (15, 38 if d else 30)), "raise": ((33, 12), (38, 13)), "strike": ((25, 42), (31, 43)) if d else ((25, 26), (31, 25)),
                "pour": ((25, 40), (32, 40)) if d else ((24, 28), (32, 28)), "guard": ((20, 38), (27, 37)) if d else ((18, 38), (28, 27)), "guard_hit": ((20, 38), (27, 35)) if d else ((18, 38), (28, 29)),
                "draw": ((24, 40), (33, 32)) if d else ((26, 24), (36, 31)), "loose": ((24, 40), (38, 31)) if d else ((26, 24), (39, 30))}
        for n, h in arms.items():
            out[n] = upright(way, 1 if n in ("swing_1", "strike", "guard_hit") else 0, hands=h, flare=2 if n.startswith("swing") else 0)
        out["hold"] = upright(way, 0, hands=((21, 13), (35, 13)))
        out["hurt"] = upright(way, 1, hands=((17, 32), (39, 32)), flare=2, hurt=True)
    out["fallen"] = fallen()
    out["crouch"] = upright(way, 3, hands=None)
    return out


NAMES = ["idle", "breathe", "blink"] + ["walk_%d" % k for k in range(6)] + ["run_%d" % k for k in range(6)] + \
        ["swing_0", "swing_1", "swing_2", "raise", "strike", "pour", "guard", "guard_hit", "draw", "loose", "hold", "hurt", "fallen", "crouch"]

if __name__ == "__main__":
    sheet = Cv(S * len(NAMES), S * 3)
    hands = {}
    for row, way in enumerate(("down", "up", "side")):
        got = poses(way)
        for col, n in enumerate(NAMES):
            c, h = got[n]
            sheet.blit(c, col * S, row * S)
            if h and h[1]:
                hands["%s/%s" % (way, n)] = {"near": [h[1][0] - FX, h[1][1] - FY], "far": [h[0][0] - FX, h[0][1] - FY] if h[0] else None}
    sheet.save("cat")
    json.dump({"names": NAMES, "size": S, "foot": [FX, FY], "hands": hands}, open(os.path.join(ART, "cat.json"), "w"))
    if len(sys.argv) > 1:
        big = Image.new("RGB", (15 * S * 2, 6 * S * 2), (100, 116, 104))
        for row in range(3):
            for k in range(len(NAMES)):
                f = sheet.im.crop((k * S, row * S, k * S + S, row * S + S)).resize((S * 2, S * 2), 0)
                big.paste(f, ((k % 15) * S * 2, (row * 2 + k // 15) * S * 2), f)
        big.save(sys.argv[1])
