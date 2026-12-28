"""The engines that still walk: the sweeper, the lamp moth, the tram ram and the Night Clock."""
import json
import sys
from px import *

K = "08080e"
D, M, L, LL = "33383f", "565e66", "7f8a90", "aab6b6"
R, RL, RD = "8a4a32", "b96a40", "57302a"
A, AL, AD = "f29a2c", "ffe28a", "a8561c"
BR, BRL, BRD = "b98a3e", "e6c268", "76552a"


def frame(w, h, fn):
    c = Cv(w, h)
    fn(c)
    return c


def part(c, fn):
    m = Cv(c.w, c.h)
    fn(m)
    c.blit(m.edge(K), 0, 0)


def rust(c, box, cols, seed, amount=0.34, to=R):
    c.mottle(box, {k: to for k in cols}, 4, amount, seed)


def sweeper(k, mode="walk"):
    """A street sweeper on tracks: a round hood, one lamp, a brush that spins. Foot at (22, 33)."""
    def draw(c):
        by = 1 if mode == "walk" and k % 2 else 0
        lean = {"wind": -3, "bite": 4}.get(mode, 0)
        part(c, lambda m: m.rect(8, 27, 34, 33, D))                                 # tracks
        for x in range(8, 35):
            c.dot(x, 27, M if (x + k) % 4 < 2 else D)
            c.dot(x, 33, M if (x - k) % 4 < 2 else "20242a")
        for x in (12, 21, 30):
            c.ell(x - 2, 28, x + 2, 32, M, K)
            c.dot(x + (k % 2), 30, LL)
        y = 12 + by
        part(c, lambda m: (m.poly([(9 + lean, 26), (8 + lean, 19 + by), (12 + lean, y + 1), (18 + lean, y - 2), (26 + lean, y - 2), (32 + lean, y + 2), (35 + lean, 19 + by), (35 + lean, 26)], "7a6a3a"),))
        c.swap((0, 0, 43, 26), {"7a6a3a": BR})
        c.line([(12 + lean, y + 3), (18 + lean, y), (26 + lean, y)], BRL)
        c.line([(13 + lean, y + 3), (18 + lean, y + 1)], BRL)
        c.rect(9 + lean, 22, 34 + lean, 25, BRD)
        c.h_(9 + lean, 34 + lean, 22, K)
        for x in range(11, 34, 5):
            c.rect(x + lean, 24, x + 1 + lean, 24, BRL)
        rust(c, (8 + lean, y, 34 + lean, 21), (BR,), 5, 0.36)
        c.line([(16 + lean, y + 1), (15 + lean, 21)], BRD)
        # its lamp of an eye
        ex, ey = 28 + lean, y + 6
        c.ell(ex - 5, ey - 5, ex + 5, ey + 5, D, K)
        c.ell(ex - 3, ey - 3, ex + 3, ey + 3, A if mode != "bite" else "ff5a2a")
        c.rect(ex - 1, ey - 1, ex + 1, ey + 1, AL)
        # a stub of a chimney and its brush
        part(c, lambda m: (m.rect(12 + lean, y - 6, 15 + lean, y + 1, M), m.h_(11 + lean, 16 + lean, y - 7, L)))
        bx = 37 + lean // 2
        part(c, lambda m: m.ell(bx - 4, 25, bx + 4, 33, "6b5a40"))
        for a in range(0, 360, 45):
            t = math.radians(a + k * 22)
            c.line([(bx, 29), (bx + math.cos(t) * 4, 29 + math.sin(t) * 4)], "c2a468" if a % 90 == 0 else "8f774a")
        c.dot(bx, 29, K)
    return frame(46, 36, draw)


def moth(k, mode="fly"):
    """A lantern with wings of tin. Its middle at (22, 22)."""
    def draw(c):
        up = (0, 5, 9, 5)[k % 4]
        for s in (-1, 1):
            X = lambda v: 22 + s * v
            part(c, lambda m: m.poly([(X(5), 18), (X(12), 9 + up), (X(20), 7 + up * 1.4), (X(19), 15 + up), (X(13), 22 + up * 0.5), (X(5), 23)], "7d8f92"))
            c.line([(X(6), 19), (X(18), 10 + up * 1.2)], "b9cccb")
            c.line([(X(6), 21), (X(16), 17 + up * 0.8)], "56666c")
            part(c, lambda m: m.poly([(X(4), 23), (X(13), 25 + up * 0.3), (X(14), 31 + up * 0.2), (X(8), 32), (X(4), 27)], "5f6f74"))
            c.dots([(X(14), 12 + up), (X(15), 13 + up)], A)
            c.line([(X(2), 12), (X(5), 6), (X(8), 5)], K)
            c.dot(X(8), 5, BRL)
        part(c, lambda m: (m.rect(18, 14, 26, 29, BR), m.rect(17, 13, 27, 15, BRD), m.rect(17, 28, 27, 30, BRD), m.poly([(19, 12), (22, 9), (25, 12)], BRD)))
        c.rect(19, 16, 25, 27, "3a2a20")
        hot = mode == "dive"
        c.ell(19, 17, 25, 26, A if not hot else "ff6a2a")
        c.ell(20, 19, 24, 25, AL if not hot else "ffd08a")
        c.v_(22, 16, 27, BRD) if k % 2 else None
        c.line([(20, 31), (19, 35)], K)
        c.line([(24, 31), (25, 35)], K)
    return frame(44, 40, draw)


def ram(k, mode="walk"):
    """A tram's buffer that learned to charge: an iron boar, all shoulders. Foot at (34, 45)."""
    def draw(c):
        low = {"wind": 3, "rush": 2, "daze": 4}.get(mode, 0)
        legs = {"walk": ((0, 3, 0, -3), (0, -3, 0, 3)), "rush": ((-6, 0, 6, 0), (6, 0, -6, 0))}.get(mode, ((0,) * 4,) * 2)
        lift = {"walk": ((0, 2, 0, 0), (0, 0, 0, 2)), "rush": ((0, 3, 0, 1), (0, 1, 0, 3))}.get(mode, ((0,) * 4,) * 2)
        i = k % 4
        if mode == "wind":
            legs, lift = ((k % 2 * 3,) * 4, (0,) * 4), ((k % 2 * 2,) * 4, (0,) * 4)

        def leg(x, n, dark):
            dx, up = legs[n][i], lift[n][i]
            col = D if dark else M
            part(c, lambda m: (m.poly([(x - 3, 30 + low), (x + 3, 30 + low), (x + 3 + dx, 41 - up), (x - 2 + dx, 41 - up)], col), m.rect(x - 4 + dx, 42 - up, x + 4 + dx, 45 - up, D), m.h_(x - 3 + dx, x + 3 + dx, 42 - up, L if not dark else M)))
        leg(17, 1, True)
        leg(46, 0, True)
        y = 14 + low
        part(c, lambda m: m.poly([(8, y + 11), (11, y + 4), (20, y + 1), (30, y - 3), (42, y - 5), (51, y - 1), (55, y + 7), (54, y + 17), (46, y + 21), (22, y + 20), (11, y + 18)], M))
        c.line([(12, y + 4), (20, y + 2), (30, y - 2), (42, y - 4), (50, y)], LL)
        c.line([(13, y + 5), (21, y + 3), (31, y - 1), (42, y - 3)], L)
        c.poly([(13, y + 17), (22, y + 19), (46, y + 20), (53, y + 16), (46, y + 15), (22, y + 14)], D)
        rust(c, (9, y - 4, 54, y + 14), (M,), 8, 0.40)
        rust(c, (9, y - 4, 54, y + 14), (R,), 18, 0.24, RL)
        for x, yy in ((20, y + 2), (31, y - 1), (42, y - 2)):                      # plates and rivets
            c.line([(x, yy), (x + 2, y + 18)], K)
            for d in (4, 9, 14):
                c.dot(x + 3, yy + d, LL)
        for x in (24, 28, 35, 39):                                               # cooling fins on its back
            part(c, lambda m: m.poly([(x, y - 1 - (x > 30) * 2), (x + 1, y - 8 - (x > 30) * 2), (x + 3, y - 2 - (x > 30) * 2)], D))
        leg(23, 0, False)
        leg(50, 1, False)
        hy = y + (5 if mode in ("wind", "rush") else 2)                           # the head and the buffer
        part(c, lambda m: m.poly([(48, hy), (57, hy + 1), (62, hy + 6), (62, hy + 15), (54, hy + 18), (47, hy + 13)], L))
        c.line([(49, hy + 1), (56, hy + 2), (61, hy + 7)], LL)
        c.mottle((48, hy, 62, hy + 17), {L: M}, 4, 0.4, 3)
        part(c, lambda m: (m.rect(62, hy + 3, 65, hy + 18, D), m.v_(63, hy + 4, hy + 17, L)))
        part(c, lambda m: m.poly([(54, hy + 17), (58, hy + 18), (64, hy + 13), (61, hy + 20), (55, hy + 21)], "d8d2bc"))
        eye = {"walk": A, "wind": "ff5a2a", "rush": "ff5a2a", "daze": "4a3a30"}[mode]
        c.rect(55, hy + 6, 58, hy + 8, K)
        c.rect(56, hy + 6, 57, hy + 7, eye)
        part(c, lambda m: m.poly([(47, hy + 1), (45, hy - 5), (51, hy - 1)], RD))
        part(c, lambda m: m.line([(9, y + 9), (5, y + 6), (4, y + 1), (7, y - 1)], M, 2))
        if mode in ("wind", "rush"):                                           # steam
            for q in range(3):
                c.ell(3 - q + (k % 2), y - 6 - q * 3, 6 + q, y - 3 - q * 2, "cfd6d2")
    return frame(68, 48, draw)


def clock(k, mode="walk"):
    """The Night Clock: a street clock on four iron legs, with its key turning in its side. Foot at (64, 138)."""
    def draw(c):
        down = {"stomp_up": -6, "stomp": 6, "wound": 14, "dead": 26}.get(mode, (0, 1, 0, 1)[k % 4] if mode == "walk" else 0)
        cy = 62 + down
        step = (0, 4, 0, -4)[k % 4] if mode == "walk" else 0

        def leg(sx, fx, up, dark):
            a, b = (D, M) if dark else (M, LL)
            kx, ky = (sx + fx) / 2 + (8 if fx > 64 else -8), cy + 36 - up * 0.5
            fy = 137 - up
            part(c, lambda m: m.line([(sx, cy + 24), (kx, ky)], a, 7))
            c.line([(sx - 1, cy + 24), (kx - 1, ky)], b)
            part(c, lambda m: m.poly([(kx - 3, ky), (kx + 4, ky), (fx + 2, fy - 3), (fx - 2, fy - 3)], a))
            c.line([(kx - 1, ky + 2), (fx - 1, fy - 4)], b)
            c.ell(kx - 5, ky - 5, kx + 5, ky + 5, BRD if dark else BR, K)
            c.ell(kx - 2, ky - 2, kx + 1, ky + 1, BRL if not dark else BR)
            part(c, lambda m: (m.poly([(fx - 8, fy), (fx - 5, fy - 5), (fx + 5, fy - 5), (fx + 8, fy)], D), m.h_(fx - 4, fx + 4, fy - 5, L)))
        ups = {"stomp_up": (12, 12), "stomp": (0, 0)}.get(mode, (max(0, step), max(0, -step)))
        leg(48, 34 + (step > 0) * 2, ups[1] * 0.6, True)
        leg(80, 94 - (step < 0) * 2, ups[0] * 0.6, True)
        # the pendulum under the case
        px = 64 + {0: -7, 1: 0, 2: 7, 3: 0}[k % 4] * (0 if mode in ("wound", "dead") else 1)
        c.line([(64, cy + 26), (px, cy + 46)], K, 3)
        c.line([(64, cy + 26), (px, cy + 46)], BRL)
        c.ell(px - 6, cy + 42, px + 6, cy + 54, BR, K)
        c.line(arc(px, cy + 48, 4, 180, 290), BRL)
        # its case: a square iron box with a gable, and a ring round the dial
        part(c, lambda m: m.poly([(36, cy + 22), (36, cy - 18), (46, cy - 28), (82, cy - 28), (92, cy - 18), (92, cy + 22), (84, cy + 30), (44, cy + 30)], M))
        rust(c, (36, cy - 28, 92, cy + 30), (M,), 21, 0.38)
        rust(c, (36, cy - 28, 92, cy + 30), (R,), 22, 0.26, RL)
        c.line([(37, cy + 21), (37, cy - 17), (47, cy - 27), (81, cy - 27)], LL)
        c.line([(91, cy - 16), (91, cy + 21), (83, cy + 29), (45, cy + 29)], D)
        part(c, lambda m: m.poly([(42, cy - 29), (64, cy - 42), (86, cy - 29)], RD))
        c.line([(45, cy - 30), (64, cy - 41), (84, cy - 30)], RL)
        c.ell(60, cy - 38, 68, cy - 31, BR, K)
        part(c, lambda m: (m.rect(63, cy - 50, 65, cy - 42, M), m.ell(61, cy - 54, 67, cy - 49, BRL)))
        for x, y in ((40, cy - 14), (88, cy - 14), (40, cy + 18), (88, cy + 18), (50, cy + 26), (78, cy + 26)):
            c.ell(x - 1, y - 1, x + 1, y + 1, LL, K)
        c.ell(64 - 25, cy - 25, 64 + 25, cy + 25, BRD, K)
        c.line(arc(64, cy, 24, 170, 320, 30), BRL)
        c.ell(64 - 22, cy - 22, 64 + 22, cy + 22, K)
        lit = {"wound": "5a4a34", "dead": "2c2a2c", "gaze": "ffd87a"}.get(mode, "eebc58")
        c.ell(64 - 21, cy - 21, 64 + 21, cy + 21, lit)
        if mode not in ("wound", "dead"):
            c.ell(64 - 16, cy - 16, 64 + 16, cy + 16, mix(lit, "fff4c0", 0.55))
        for a in range(0, 360, 30):
            t = math.radians(a)
            x, y = 64 + math.cos(t) * 18, cy + math.sin(t) * 18
            c.rect(x - 1, y - 1, x + (1 if a % 90 == 0 else 0), y + (1 if a % 90 == 0 else 0), "3a2418")
        # two hands set like a frown, and a pupil that follows
        c.line([(64, cy + 2), (52, cy - 7)], K, 3)
        c.line([(64, cy + 2), (77, cy - 8)], K, 3)
        eye = {"gaze": "e0341c", "wound": "3a2418", "dead": "1a1618"}.get(mode, "a8461c")
        c.ell(59, cy - 3, 69, cy + 7, eye, K)
        c.rect(62, cy - 1, 64, cy + 1, AL if mode not in ("wound", "dead") else eye)
        if mode in ("wound", "dead"):
            c.crack(56, cy - 18, 26, K, 0.4, 1, 4, 2)
        # the key in its side
        w = (9, 6, 2, 6)[k % 4] if mode in ("walk", "gaze") else 9
        part(c, lambda m: (m.rect(93, cy - 1, 101, cy + 2, BR), m.ell(102, cy - w, 108, cy + 1 + w, BR)))
        c.ell(104, cy - w * 0.5, 106, cy + 1 + w * 0.5, K)
        c.v_(103, cy - w + 1, cy, BRL)
        leg(46, 22 + (step < 0) * 3, ups[0], False)
        leg(82, 106 - (step > 0) * 3, ups[1], False)
    return frame(128, 142, draw)


if __name__ == "__main__":
    sets = {
        "sweeper": [sweeper(k) for k in range(4)] + [sweeper(0, "wind"), sweeper(1, "bite")],
        "moth": [moth(k) for k in range(4)] + [moth(0, "dive"), moth(3, "dive")],
        "ram": [ram(k) for k in range(4)] + [ram(0, "wind"), ram(1, "wind"), ram(0, "rush"), ram(1, "rush"), ram(2, "rush"), ram(3, "rush"), ram(0, "daze")],
        "clock": [clock(k) for k in range(4)] + [clock(0, "stomp_up"), clock(0, "stomp"), clock(0, "gaze"), clock(1, "gaze"), clock(1, "wound"), clock(1, "dead")],
    }
    info = {"sweeper": (22, 33), "moth": (22, 34), "ram": (34, 45), "clock": (64, 138)}
    for n, fr in sets.items():
        strip(fr, fr[0].w, fr[0].h).save("engines/" + n)
    json.dump({n: {"size": [f[0].w, f[0].h], "foot": list(info[n]), "frames": len(f)} for n, f in sets.items()}, open(os.path.join(ART, "engines", "engines.json"), "w"), indent=1)
    if len(sys.argv) > 1:
        big = Image.new("RGB", (1900, 1000), (84, 80, 76))
        y = 4
        for n, fr in sets.items():
            z = 3 if n != "clock" else 3
            x = 4
            for f in fr:
                im = f.im.resize((f.w * z, f.h * z), 0)
                if x + im.width > 1900:
                    x, y = 4, y + im.height
                big.paste(im, (x, y), im)
                x += im.width + 2
            y += fr[0].h * z + 4
        big.save(sys.argv[1])
