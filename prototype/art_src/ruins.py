"""What the war left of the late days, and the sky behind it: towers, signs of light, pods, the hover tram."""
import re
import sys
from px import *
import future as fu
from future import K, CY, CYL, CYD, VI, VIL, VID, GR, GRL, GRD, AM, AML, AMD, ST, STL, STLL, STD, STDD

UP = 30                                      # how much of the sky shows above the street's own picture
SKY = ("3c4252", "4b515c", "5f6262", "7a7466", "96836a", "b0926c", "c4a274")
FAR, MID, NEAR = ("6b6864", "7b766c", "5d5b5b"), ("474c58", "585e69", "393d4a"), ("2b2f3d", "3c4254", "1f222e")


def glyphs():
    t = open(os.path.join(HERE, "..", "..", "tools", "art", "make_font.gd"), encoding="utf8").read()
    g = t[t.index("const GLYPHS"):]
    g = g[:g.index("\n}")]
    return {a: b.split("/") for a, b in re.findall(r'"((?:\\.|[^"\\]))": "([#./]+)"', g)}


FONT = glyphs()


def write(c, x, y, words, col="e8e2cc", shade="0a0a12"):
    for dx, dy, cc in ((1, 1, shade), (0, 0, col)) if shade else ((0, 0, col),):
        q = x
        for ch in words:
            if ch == " ":
                q += 4
                continue
            rows = FONT.get(ch, FONT["."])
            for j, r in enumerate(rows):
                for i, k in enumerate(r):
                    if k == "#":
                        c.dot(q + i + dx, y + j + dy, cc)
            q += max(len(r) for r in rows) + 1
    return q - x


def wide(words):
    return sum(4 if ch == " " else max(len(r) for r in FONT.get(ch, FONT["."])) + 1 for ch in words) - 1


def glow(c, x, y, r, col, t=0.30):
    """Light on whatever is there: three hard rings, as the lamps have."""
    for k, q in ((1.0, 0.35), (0.72, 0.6), (0.44, 1.0)):
        c.pool(x, y, r * k, r * k, col, t * q * 0.6)


def glow_flat(c, x, y, rx, ry, col, t=0.30):
    for k, q in ((1.0, 0.4), (0.68, 0.7), (0.4, 1.0)):
        c.pool(x, y, rx * k, ry * k, col, t * q * 0.6)


# ------------------------------------------------------------ the sky, and the towers that were

def sky(c, w, h, base, tones=SKY):
    """Bands of haze, hard-edged. base: where the ground's haze is."""
    n = len(tones)
    for y in range(h):
        for x in range(w):
            q = (y / base) * n + (noise(x / 60.0, y / 9.0, 4) - 0.5) * 1.5 + (noise(x / 21.0, y / 4.0, 9) - 0.5) * 0.5
            c.p[x, y] = rgb(tones[max(0, min(n - 1, int(q)))])


def tower(c, x, w, top, base, tone, seed, kind="broken", lit=()):
    """A tower of the late days: smooth sides, bands of window, a light that runs up it, and its top gone."""
    r = random.Random(seed)
    a, l, d = tone
    lean = r.uniform(-0.03, 0.03) if kind == "broken" else 0.0
    pts = [(x, base), (x + lean * 100, top + r.randint(4, 14))]
    n = max(3, w // 7)
    if kind == "broken":
        for k in range(1, n):
            pts.append((x + lean * 100 + w * k / n, top + r.randint(-12, 16)))
    elif kind == "dome":
        for q in range(9):
            t = math.pi * (1 - q / 8)
            pts.append((x + w / 2 + math.cos(t) * w / 2, top - math.sin(t) * w * 0.42))
    else:
        pts += [(x + w * 0.3, top - w * 0.9), (x + w * 0.42, top - w * 1.5), (x + w * 0.55, top - w * 0.9)]
    pts += [(x + w + lean * 100, top + r.randint(2, 18)), (x + w, base)]
    m = Cv(c.w, c.h)
    m.poly(pts, a)
    k = Cv(c.w, c.h)
    y0 = max(0, top - int(w * 1.6))
    for y in range(y0, base):                            # its lit edge, its dark side
        s = lean * 100 * (base - y) / max(1, base - top)
        k.rect(x + s, y, x + s + max(1, w // 9), y, l)
        k.rect(x + s + w * 0.7, y, x + s + w, y, d)
    step = r.choice((7, 9, 11))
    for y in range(top + 6, base, step):                 # bands of window, broken here and there
        s = lean * 100 * (base - y) / max(1, base - top)
        q = x + s + 3
        while q < x + s + w - 4:
            n2 = r.randint(3, 9)
            if r.random() < 0.72:
                k.rect(q, y, min(q + n2, x + s + w - 4), y + 2, d if r.random() < 0.8 else mix(d, l, 0.6))
            q += n2 + 2
    for f in lit:                                        # the light that ran up it: dead but for a piece
        s = lean * 100 * 0.5
        lx = x + s + w * f
        k.v_(lx, top + 14, base, d)
        for y in range(top + 20, base, 1):
            if noise(y / 9.0, seed, 3) > 0.66:
                k.dot(lx, y, CY)
    for q in range(r.randint(1, 3)):                     # a hole shot through
        hx, hy, hr = x + r.randint(6, max(7, w - 8)), r.randint(top + 20, max(top + 21, base - 20)), r.randint(4, 8)
        k.ell(hx - hr, hy - hr, hx + hr, hy + hr * 0.8, d)
        for j in range(4):
            k.line([(hx - hr + j * 4, hy - hr), (hx - hr + j * 4 + 1, hy + hr)], mix(d, a, 0.5))
    for y in range(c.h):
        for q in range(max(0, x - 40), min(c.w, x + w + 40)):
            if m.p[q, y][3]:
                c.p[q, y] = k.p[q, y] if k.p[q, y][3] else m.p[q, y]
    if kind == "broken":                                 # bones of steel where it broke
        for q in range(max(2, w // 12)):
            bx = x + lean * 100 + r.randint(2, w - 2)
            c.line([(bx, top + 10), (bx + r.randint(-3, 4), top - r.randint(8, 20))], d)


def skyline(c, w, base, seed=3, lift=0, tone=None):
    r = random.Random(seed)
    x = -20
    while x < w:                                         # far off, thin in the haze
        tw = r.randint(16, 34)
        tower(c, x, tw, base - r.randint(60, 150) + lift, base, tone or FAR, r.randint(0, 9999), r.choice(("broken", "broken", "spire", "dome")))
        x += tw + r.randint(2, 20)
    return c


def skyrail(c, pts, tone, cut):
    """A road in the air between towers, with a piece gone."""
    a, l, d = tone
    for i, (p, q) in enumerate(zip(pts, pts[1:])):
        n = int(math.hypot(q[0] - p[0], q[1] - p[1]))
        for k in range(n):
            x, y = p[0] + (q[0] - p[0]) * k / n, p[1] + (q[1] - p[1]) * k / n
            if cut[0] < x < cut[1]:
                continue
            c.rect(x, y, x, y + 5, a)
            c.dot(x, y, l)
            c.rect(x, y + 4, x, y + 5, d)
            if int(x) % 26 == 0:
                c.rect(x, y + 6, x + 2, y + 10, d)
            if int(x) % 9 == 0:
                c.dot(x, y + 2, CY if noise(x / 14.0, 1, 2) > 0.62 else d)
    for x, s in ((cut[0], 1), (cut[1], -1)):
        y = pts[0][1] + (pts[-1][1] - pts[0][1]) * (x - pts[0][0]) / (pts[-1][0] - pts[0][0])
        c.line([(x, y + 2), (x + 6 * s, y + 9)], d)
        c.line([(x, y + 4), (x + 3 * s, y + 13)], d)


# ------------------------------------------------------------ what stands in the street now

def holo(c, x, y, w, words, col, broken=0.2, pole=True, seed=1):
    """A sign of light on a frame of steel, and what the war left of it."""
    r = random.Random(seed)
    lit = mix(col, "ffffff", 0.55)
    h = 15
    if pole:
        c.box(x - 4, y - 1, x - 1, y + h + 1, STD, K)
        c.box(x + w, y - 1, x + w + 3, y + h + 1, STD, K)
        c.v_(x - 3, y, y + h, STL)
        c.v_(x + w + 1, y, y + h, STL)
    c.rect(x, y, x + w - 1, y + h, "0c0e18")
    c.shade([(x, y), (x + w - 1, y), (x + w - 1, y + h), (x, y + h)], col, 0.24)
    for yy in range(y + 1, y + h, 2):
        c.h_(x, x + w - 1, yy, mix(col, "0c0e18", 0.68))
    c.h_(x, x + w - 1, y, col)
    c.h_(x, x + w - 1, y + h, col)
    q = x + (w - wide(words)) // 2
    for ch in words:
        n = wide(ch) + 1 if ch != " " else 4
        if ch != " ":
            if r.random() > broken:
                write(c, q, y + 5, ch, lit, mix(col, "0c0e18", 0.35))
            else:
                write(c, q, y + 5 + r.randint(0, 2), ch, mix(col, "0c0e18", 0.5), None)
        q += n


def tag_v(c, x, y, h, col, seed=1):
    """An upright sign, half its lamps out: a paw, a fish, a bowl."""
    lit = mix(col, "ffffff", 0.55)
    c.box(x - 1, y - 3, x + 14, y + h + 3, STD, K)
    c.v_(x, y - 2, y + h + 2, STL)
    c.rect(x + 1, y, x + 12, y + h, "0c0e18")
    c.box(x + 1, y, x + 12, y + h, "0c0e18", col)
    for k in range(h // 13):
        yy = y + 3 + k * 13
        cc = lit if (k + seed) % 3 else mix(col, "0c0e18", 0.6)
        if k % 3 == 0:                                   # a paw
            c.rect(x + 5, yy + 4, x + 8, yy + 7, cc)
            c.dots([(x + 3, yy + 3), (x + 5, yy + 1), (x + 8, yy + 1), (x + 10, yy + 3), (x + 4, yy + 6), (x + 9, yy + 6)], cc)
        elif k % 3 == 1:                                 # a fish
            c.poly([(x + 3, yy + 4), (x + 5, yy + 2), (x + 8, yy + 4), (x + 5, yy + 6)], cc)
            c.dots([(x + 9, yy + 3), (x + 10, yy + 2), (x + 9, yy + 5), (x + 10, yy + 6), (x + 9, yy + 4)], cc)
        else:                                            # a bowl
            c.poly([(x + 3, yy + 4), (x + 10, yy + 4), (x + 8, yy + 7), (x + 5, yy + 7)], cc)
            c.dots([(x + 5, yy + 1), (x + 6, yy + 2), (x + 8, yy + 1)], cc)


def hover_tram():
    """The tram of the late days: no wheels, no wire. Three of its four lifters are dead, so it lies on one side."""
    c = Cv(236, 104)
    C1, C2, C3, C4 = "c7b590", "e4d6b4", "9a8866", "6f6250"     # the cream of the old trams
    R, RL, RD = "8b3f36", "b8584a", "5c2a2c"
    c.d.ellipse((8, 84, 228, 103), fill=(14, 12, 20, 130))
    # the lifters under it
    for x, on in ((40, False), (96, False), (150, False), (196, True)):
        c.poly([(x - 16, 82), (x + 16, 82), (x + 11, 92), (x - 11, 92)], STD, K)
        c.h_(x - 13, x + 13, 84, ST)
        c.rect(x - 9, 89, x + 9, 91, CY if on else STDD)
        if on:
            c.h_(x - 7, x + 7, 90, CYL)
            for q in range(3):
                c.d.ellipse((x - 14 - q * 5, 92 + q, x + 14 + q * 5, 97 + q * 2), outline=rgb(CY)[:3] + (190 - q * 55,))
    # its body: one long smooth shell
    shell = [(4, 62), (6, 48), (14, 34), (28, 24), (48, 19), (186, 19), (206, 24), (221, 34), (229, 48), (232, 62), (228, 74), (216, 82), (20, 82), (8, 74)]
    c.poly(shell, C1, K)
    c.poly([(16, 34), (29, 25), (48, 20), (186, 20), (205, 25), (219, 34)], C2)
    c.poly([(5, 62), (231, 62), (227, 74), (216, 81), (20, 81), (9, 74)], R)
    c.h_(6, 230, 62, RL)
    c.h_(6, 230, 63, RL)
    c.poly([(10, 75), (226, 75), (216, 81), (20, 81)], RD)
    c.h_(5, 231, 61, K)
    for x in range(20, 220, 3):                          # the strip of light along its side
        c.rect(x, 68, x + 1, 69, CY if x > 150 or 100 < x < 112 else CYD if x > 96 else "3a2a30")
    # the window that runs all the way round, broken in the middle
    c.poly([(12, 54), (15, 44), (24, 36), (40, 32), (196, 32), (212, 36), (221, 44), (224, 54)], "10141f", K)
    c.poly([(16, 52), (18, 45), (26, 38), (40, 34), (74, 34), (62, 52)], "22404e")
    c.poly([(28, 52), (40, 34), (52, 34), (40, 52)], "3f7280")
    c.poly([(58, 52), (68, 34), (72, 34), (62, 52)], "3f7280")
    c.poly([(150, 52), (158, 34), (194, 34), (210, 38), (218, 46), (220, 52)], "22404e")
    c.poly([(176, 52), (184, 34), (194, 34), (188, 52)], "3f7280")
    for pts in ([(74, 34), (82, 40), (78, 44), (86, 52), (62, 52)], [(158, 34), (148, 41), (153, 45), (143, 52), (150, 52)]):
        c.poly(pts, "2f5866", K)
    for x in (92, 112, 130):                             # seats in the dark
        c.box(x, 45, x + 12, 53, "4e3436", K)
        c.h_(x + 1, x + 11, 46, "7a453b")
    # doors
    for x in (84, 146):
        c.v_(x, 55, 80, K)
        c.v_(x + 1, 55, 80, C2 if x == 84 else RL)
    # plates of the shell, rust, a scorched hole
    for x in (48, 118, 186):
        c.line([(x, 20), (x, 31)], C3)
        c.line([(x, 56), (x, 60)], C3)
    c.mottle((4, 19, 232, 60), {C1: C3, C2: C1}, 9, 0.30, 7, 1.8)
    c.mottle((4, 62, 232, 82), {R: "6d342a"}, 7, 0.36, 8, 1.8)
    c.poly([(100, 19), (106, 15), (122, 16), (138, 14), (144, 20), (136, 27), (124, 25), (114, 29), (104, 25)], "1a161e", K)
    c.line([(108, 21), (118, 24)], AMD)
    c.line([(128, 21), (138, 20)], AMD)
    for x, y in ((112, 22), (131, 23)):
        c.line([(x, y), (x + 5, y - 9)], STD)
    # its name, and its lamps
    c.rect(98, 56, 134, 60, C1)
    c.ell(8, 64, 15, 71, STD, K)
    c.ell(10, 66, 13, 69, "3a4a52")
    c.ell(221, 64, 228, 71, STD, K)
    c.ell(223, 66, 226, 69, "3a4a52")
    c.box(24, 14, 60, 20, STD, K)
    c.h_(26, 58, 15, STL)
    write(c, 162, 72, "14", C2, RD)
    return c


def crater(c, cx, cy, rx, ry, seed=1, col=(GR, GRL, GRD)):
    """A hole the war left, still lit from inside."""
    r = random.Random(seed)
    g, gl, gd = col

    def ring(k, wob):
        return [(cx + math.cos(q / 26 * math.tau) * rx * k * (1 + r.uniform(-wob, wob)), cy + math.sin(q / 26 * math.tau) * ry * k * (1 + r.uniform(-wob, wob))) for q in range(26)]
    glow_flat(c, cx, cy, rx * 1.7, ry * 1.8, g, 0.36)
    c.poly(ring(1.10, 0.07), "2c2833", K)
    for q in range(34):                                  # the setts it threw up lie round the rim
        a = r.uniform(0, math.tau)
        k = r.uniform(1.0, 1.28)
        x, y = cx + math.cos(a) * rx * k, cy + math.sin(a) * ry * k
        s = r.randint(3, 6)
        c.poly([(x - s, y + 2), (x - s + 2, y - 2), (x + s, y - 3), (x + s, y + 2)], r.choice(("716d68", "827d74", "5d5a5c")), K)
        c.line([(x - s + 2, y - 2), (x + s - 1, y - 3)], "a39a87")
    c.poly(ring(0.92, 0.05), "1c2422", K)
    c.poly(ring(0.78, 0.06), gd)
    c.poly([(x, y + ry * 0.10) for x, y in ring(0.60, 0.07)], g)
    c.poly([(x, y + ry * 0.14) for x, y in ring(0.36, 0.08)], gl)
    for q in range(5):                                   # lit cracks that run out of it
        a = q / 5 * math.tau + r.uniform(-0.4, 0.4)
        x, y = cx + math.cos(a) * rx * 1.08, cy + math.sin(a) * ry * 1.08
        c.crack(x, y, r.randint(12, 26), g, math.cos(a), math.sin(a) * 0.6, seed + q, 1)
    for q in range(12):                                  # motes
        x, y = cx + r.randint(-rx, rx), cy - r.randint(0, int(ry * 2.4))
        c.dot(x, y, gl if q % 2 else g)


def pod(c, x, y):
    """A supply pod that came down on its fins. Its foot at x, y."""
    c.d.ellipse((x - 20, y - 6, x + 20, y + 3), fill=(14, 12, 20, 120))
    fu.part(c, lambda m: (m.poly([(x - 14, y), (x - 15, y - 14), (x - 10, y - 24), (x, y - 29), (x + 10, y - 24), (x + 15, y - 14), (x + 14, y)], ST), m.line([(x - 13, y - 13), (x - 9, y - 23), (x, y - 27)], STLL),
                           m.poly([(x + 6, y), (x + 13, y), (x + 14, y - 13), (x + 9, y - 22), (x + 5, y - 24)], STD)))
    c.box(x - 6, y - 19, x + 4, y - 3, STDD, K)
    c.rect(x - 4, y - 17, x + 2, y - 13, AM)
    c.h_(x - 4, x + 1, y - 17, AML)
    c.h_(x - 5, x + 3, y - 8, CY)
    for s in (-1, 1):
        fu.part(c, lambda m: m.poly([(x + s * 13, y - 10), (x + s * 21, y - 2), (x + s * 20, y + 2), (x + s * 12, y)], "8b3f36"))


def scrap(c, x, y, n=16, seed=1):
    r = random.Random(seed)
    for k in range(n):
        px, py = x + r.randint(-20, 20), y - r.randint(0, 12) * (1 - abs(k - n / 2) / n)
        col, hi = r.choice(((ST, STLL), (STD, ST), ("7a453b", "b06a48"), ("8f7962", "c7b590"), (STDD, STD)))
        w = r.randint(4, 9)
        c.poly([(px, py), (px + w, py - 3), (px + w + 1, py + 2), (px + 1, py + 4)], col, K)
        c.line([(px + 1, py), (px + w - 1, py - 2)], hi)
    c.dots([(x - 6, y - 5), (x + 8, y - 8)], CY)


def open_air(c, H=186):
    """Cuts out the open air over the roofs: black two pixels deep all round (a line round a thing is not)."""
    W = c.w
    q = c.p
    void = [[q[x, y][:3] == (0, 0, 0) for y in range(H)] for x in range(W)]
    deep = [[all(void[a][b] for a in range(max(0, x - 1), min(W, x + 2)) for b in range(max(0, y - 1), min(H, y + 2))) for y in range(H)] for x in range(W)]
    seen = set((x, 0) for x in range(W) if deep[x][0])
    todo = list(seen)
    while todo:
        x, y = todo.pop()
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + a, y + b)
            if 0 <= n[0] < W and 0 <= n[1] < H and n not in seen and deep[n[0]][n[1]]:
                seen.add(n)
                todo.append(n)
    for x, y in seen:
        q[x, y] = (0, 0, 0, 0)
    return c


NIGHT_SKY = ("0c0d1c", "111428", "171b36", "1f2444", "292e52", "343660", "40406a")
NIGHT_FAR, NIGHT_MID, NIGHT_NEAR = ("262b4a", "30365a", "1f2340"), ("1b1f38", "262b4a", "14172c"), ("10121f", "1c2036", "0a0b16")


def horizon(night=False):
    """The sky and the dead towers behind the whole street, 1280x276: it moves half as fast as the street."""
    w = 1280
    c = Cv(w, 276)
    sky(c, w, 276, 100 if not night else 205, SKY if not night else NIGHT_SKY)
    far, mid, near = (FAR, MID, NEAR) if not night else (NIGHT_FAR, NIGHT_MID, NIGHT_NEAR)
    if night:
        r = random.Random(8)
        for k in range(170):
            c.dot(r.randint(0, w - 1), r.randint(0, 130), r.choice(("6a70a0", "9aa0c8", "d8dcf0")))
        x = 640                                          # a moon with a piece out of it
        c.ell(x - 18, 10, x + 18, 46, "b8c0e0")
        c.ell(x - 15, 13, x + 15, 43, "dfe4f6")
        for a, b, d in ((x - 6, 22, 4), (x + 4, 32, 3), (x - 7, 34, 2)):
            c.ell(a - d, b - d, a + d, b + d, "b8c0e0")
        c.poly([(x + 6, 6), (x + 22, 8), (x + 22, 26), (x + 12, 24), (x + 9, 16)], "0c0d1c")
        for a, b in ((x + 20, 10), (x + 25, 16), (x + 22, 21), (x + 29, 23)):
            c.rect(a, b, a + 2, b + 2, "b8c0e0")
    else:                                                # the sun behind the haze
        x = 640
        c.ell(x - 27, 4, x + 27, 58, "8f8262")
        c.ell(x - 21, 10, x + 21, 52, "c4a870")
        c.ell(x - 16, 15, x + 16, 47, "f0dca0")
        for y, a, b, t in ((23, x - 31, x + 7, "7a7466"), (32, x - 11, x + 33, "8a7c68"), (41, x - 27, x + 12, "8a7c68")):
            c.rect(a, y, b, y + 1, t)
    skyline(c, w, 230, 5, 0, far)
    for x, tw, top, seed, kind, lit in ((24, 58, 12, 41, "broken", (0.5,)), (122, 44, 26, 47, "spire", (0.35,)), (214, 70, 14, 52, "broken", (0.6,)), (336, 52, 24, 63, "broken", (0.4,)),
                                        (446, 60, 30, 66, "dome", (0.5,)), (548, 48, 20, 81, "broken", (0.5,)), (712, 66, 16, 83, "broken", (0.4,)), (806, 46, 34, 84, "spire", (0.5,)),
                                        (900, 72, 18, 87, "broken", (0.3, 0.7)), (1010, 58, 28, 88, "dome", (0.5,)), (1106, 50, 14, 90, "broken", (0.5,)), (1200, 66, 22, 92, "broken", (0.6,))):
        tower(c, x, tw, top, 230, mid, seed, kind, lit)
    skyrail(c, [(60, 82), (760, 58)], mid, (468, 560))
    skyrail(c, [(730, 60), (1279, 84)], mid, (1000, 1090))
    for x, tw, top, seed, lit in ((290, 62, 52, 71, (0.3, 0.7)), (404, 46, 74, 75, (0.5,)), (600, 54, 62, 77, (0.4,)), (764, 50, 78, 78, (0.5,)), (968, 64, 56, 79, (0.3, 0.7)), (1150, 48, 70, 80, (0.5,))):
        tower(c, x, tw, top, 230, near, seed, "broken", lit)
    return c


def scar(c, cx, cy, rx, ry, seed=1, light=False):
    """A place in the road the war burned: black glass, still lit in its cracks. Flat: he walks over it.
    light: only what shines of it, for the night."""
    r = random.Random(seed)
    if not light:
        for k, t in ((1.0, 0.30), (0.78, 0.45), (0.52, 0.62)):
            pts = [(cx + math.cos(q / 22 * math.tau) * rx * k * (1 + r.uniform(-0.12, 0.12)), cy + math.sin(q / 22 * math.tau) * ry * k * (1 + r.uniform(-0.12, 0.12))) for q in range(22)]
            c.shade(pts, "1c2422", t)
        c.pool(cx, cy, rx * 0.7, ry * 0.7, GR, 0.12)
    r = random.Random(seed + 50)
    for q in range(6):
        a = q / 6 * math.tau + r.uniform(-0.3, 0.3)
        n = int(rx * r.uniform(0.6, 1.0))
        c.crack(cx + math.cos(a) * 3, cy + math.sin(a) * 2, n, GRD, math.cos(a), math.sin(a) * ry / rx, seed + q, 1)
        c.crack(cx + math.cos(a) * 3, cy + math.sin(a) * 2, int(n * 0.7), GR, math.cos(a), math.sin(a) * ry / rx, seed + q, 1)
    c.poly([(cx - 6, cy), (cx - 2, cy - 3), (cx + 5, cy - 2), (cx + 6, cy + 1), (cx, cy + 3)], GR)
    c.poly([(cx - 3, cy), (cx, cy - 1), (cx + 3, cy), (cx, cy + 1)], GRL)
