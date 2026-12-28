"""What is built at the plan table (docs/progress/society-plan.md), as the game shows it: a picture for each work, laid
over the bunker once it is built, and the plan itself, in pieces that light up one by one.
works.json keeps where each picture lies. python -B works.py [a picture of it all]"""
import json
import sys
from px import *
import bunker
import concepts
import growing
import future as fu
from future import CY, CYL, CYD, AM

W, H = 396, 156
AT = {}
WHITE = "ffffff"


def over(name, fn):
    """A picture of the bunker's own size, the closed room with it, with only the new thing on it, cut to what is drawn."""
    c = Cv(growing.W2, 360)
    fn(c)
    b = c.im.getbbox()
    out = Cv(b[2] - b[0], b[3] - b[1])
    out.blit(c.im.crop(b), 0, 0)
    out.save("works/" + name)
    AT[name] = [b[0], b[1]]
    return out


def forge(c):
    """The star forge where the brick furnace stood, and the lights that run off it, in the workshop and round the bunks."""
    concepts.forge(c, 226, 226)
    growing.lights(c, 338, 398, 82)
    growing.lights(c, 484, 548, 82)


def forge_light():
    """What the forge throws on the floor before it, and its own fire, laid over it and never still. 120x96."""
    c = Cv(120, 96)
    for x, y, rx, ry, col, t in ((60, 72, 54, 20, AM, 26), (60, 72, 37, 14, AM, 34), (60, 72, 22, 8, AM, 46), (60, 27, 17, 17, "fff0a8", 60), (60, 27, 12, 12, "fff0a8", 70)):
        m = Cv(120, 96)
        m.ell(x - rx, y - ry, x + rx, y + ry, rgb(col)[:3] + (t,))
        c.blit(m, 0, 0)
    return c


def sick_bed(c, x):
    """A bed by itself for whoever is hurt, its foot on the floor at 228."""
    fu.part(c, lambda m: (m.rect(x, 196, x + 50, 222, "d8d2bc"), m.rect(x, 196, x + 12, 210, "ffffff"), m.rect(x + 14, 200, x + 50, 222, "80bc90"), m.h_(x + 14, x + 50, 200, "c8ecd0"), m.line([(x + 26, 203), (x + 24, 220)], "5f9a72"), m.line([(x + 40, 203), (x + 41, 220)], "5f9a72"),
                          m.rect(x - 2, 186, x + 1, 228, growing.STL), m.rect(x + 49, 194, x + 52, 228, growing.STL)))


def room(c):
    """The fourth room, as it is when the way there is clear: four beds, a sick bed and a heart on the wall."""
    x0, x1 = growing.R0, growing.R1
    bunker.room(c, x0, x1, 70, (x0 + 100, x0 + 196), (x0 + 100, x0 + 196))
    for x in (x0 + 34, x0 + 148, x0 + 246):
        tube(c, [(x, 64), (x, 40)], [fu.K, growing.STDD, growing.ST, growing.STL, growing.STD, fu.K])
    tube(c, [(x0, 64), (x1, 64)], bunker.PIPE)
    for x in (x0 + 46, x0 + 128, x0 + 220):
        bunker.flange(c, x, 58, x + 6, 80, False)
    bunker.wall_cracks(c, ((x0 + 60, 84, 46, 0.5, 1, 1), (x0 + 210, 86, 40, -0.4, 1, 1)), 61)
    for x in (x0 + 74, x0 + 226):
        bunker.pools(c, x, 118)
        bunker.lantern(c, x, 103)
    bunker.floor_cracks(c, ((x0 + 60, 240, 30, 1, 0.6), (x0 + 220, 300, 26, -1, -0.4)), 62)
    for x in (x0 + 8, x0 + 60):
        bunker.cot(c, x, 128, 208)
        bunker.cot(c, x, 202, 286, True)
    # a blanket each: Fern's and Soot's by the way in, and two that wait
    for x, y, t in ((x0 + 14, 172, "58a0a0"), (x0 + 66, 172, "4f8a68"), (x0 + 14, 246, "a86a3a"), (x0 + 66, 246, "7a4a5c")):
        c.poly([(x, y), (x + 34, y), (x + 36, y + 30), (x - 2, y + 30)], t, fu.K)
        c.h_(x + 1, x + 33, y + 1, mix(t, "ffffff", 0.45))
        c.line([(x + 10, y + 2), (x + 8, y + 28)], mix(t, "000000", 0.25))
    sick_bed(c, x0 + 118)
    c.box(x0 + 134, 136, x0 + 156, 158, "f4f0de", fu.K)
    c.poly([(x0 + 145, 154), (x0 + 137, 145), (x0 + 139, 141), (x0 + 143, 141), (x0 + 145, 144), (x0 + 147, 141), (x0 + 151, 141), (x0 + 153, 145)], "d8485a")
    c.dots([(x0 + 140, 143), (x0 + 141, 143)], "f8a0a8")
    growing.shelf(c, x0 + 122, 182, 44, ("jar", "bowl", "jar", "jar"))
    bunker.moss(c, x1 - 26, 300, x1 - 4, 322, 71)
    bunker.ragged(c, x0, x1, 74)
    for y in range(360):                                     # nothing past the room's own walls
        for x in list(range(819, x0)) + list(range(x1 + 1, growing.W2)):
            c.p[x, y] = (0, 0, 0, 0)
    growing.more_walkway(c, True)


def light(c):
    """The lamp over the great door, one to each side of it, and the banner with a blossom over Tilda's shelves."""
    growing.banner(c, 632, 144)
    fu.part(c, lambda m: (m.rect(762, 66, 794, 73, growing.ST), m.h_(762, 794, 66, growing.STLL), m.ell(766, 50, 790, 72, AM)))
    c.ell(770, 53, 786, 68, growing.AML)
    c.ell(774, 56, 782, 64, "ffffff")
    for x in (740, 816):
        fu.part(c, lambda m: (m.rect(x - 3, 74, x + 3, 82, growing.STD), m.rect(x - 2, 75, x + 2, 80, growing.AML)))


def pool(c, x, y, rx, ry, col, t):
    """Light, thrown on whatever is behind it: rings of it, one in another."""
    for k, q in ((1.0, 0.4), (0.68, 0.7), (0.4, 1.0)):
        m = Cv(c.w, c.h)
        m.ell(x - rx * k, y - ry * k, x + rx * k, y + ry * k, rgb(col)[:3] + (int(t * q * 255),))
        c.blit(m, 0, 0)


def door_glow():
    """What that lamp throws on the wall, and up through the roof. 200x120, the lamp's middle at (100, 40)."""
    c = Cv(200, 120)
    for w, a in ((40, 30), (26, 42), (12, 70)):
        m = Cv(c.w, c.h)
        m.poly([(100 - w // 3, 38), (100 + w // 3, 38), (100 + w, 10), (100 - w, 10)], rgb(growing.AML)[:3] + (a,))
        c.blit(m, 0, 0)
    pool(c, 100, 42, 58, 26, growing.AML, 0.22)
    pool(c, 100, 62, 92, 50, growing.AM, 0.11)
    return c


def school(c):
    """A lit board with a fish, a sun and three marks on it, a shelf of books, and coloured lights along the wall."""
    x0 = growing.R0
    growing.screen(c, x0 + 194, 134, 62, 40)
    bx, by = x0 + 194, 134
    c.ell(bx + 6, by + 8, bx + 18, by + 16, None, CYL)
    c.poly([(bx + 18, by + 12), (bx + 24, by + 8), (bx + 24, by + 16)], CYL)
    c.dot(bx + 9, by + 11, AM)
    c.ell(bx + 42, by + 6, bx + 52, by + 16, None, AM)
    for a in range(0, 360, 45):
        t = math.radians(a)
        c.line([(bx + 47 + math.cos(t) * 7, by + 11 + math.sin(t) * 7), (bx + 47 + math.cos(t) * 9, by + 11 + math.sin(t) * 9)], AM)
    for k, w in enumerate((40, 28, 34)):
        c.rect(bx + 8, by + 23 + k * 5, bx + 8 + w, by + 24 + k * 5, (growing.GR, CY, growing.PINK)[k])
    growing.shelf(c, x0 + 204, 196, 44, ("book", "bowl", "book", "jar"))
    growing.lights(c, x0 + 108, x0 + 190, 86)
    growing.lights(c, x0 + 190, x0 + 284, 86)


# ---- the plan: every piece in white and greys, for the game to colour (built, chosen, to come)

ROOMS = {"work": (8, 14, 96, 72), "bunk": (104, 14, 188, 72), "door": (196, 14, 288, 72), "shut": (300, 14, 388, 72), "garden": (70, 92, 226, 148)}


def base():
    c = Cv(W, H)
    c.rect(0, 0, W - 1, H - 1, "081820")
    for x in range(0, W, 12):
        c.v_(x, 0, H - 1, "0c222c")
    for y in range(0, H, 12):
        c.h_(0, W - 1, y, "0c222c")
    dim, far = "2a6a78", "1c4450"
    for k, (x0, y0, x1, y1) in ROOMS.items():
        col = far if k == "shut" else CY
        if k != "shut":
            c.rect(x0, y0, x1, y1, mix("081820", CY, 0.10))
        c.d.rectangle((x0, y0, x1, y1), outline=rgb(col))
        c.d.rectangle((x0 + 1, y0 + 1, x1 - 1, y1 - 1), outline=mix("081820", col, 0.45))
    c.rect(20, 78, 298, 81, dim)                         # the walkway, and the stair down
    c.rect(300, 78, 376, 81, far)
    c.rect(142, 82, 150, 92, dim)
    c.line([(148, 140), (148, 122)], dim, 3)             # the tree and its beds
    for x, y in ((136, 118), (148, 112), (160, 118), (142, 124), (155, 124)):
        c.ell(x - 7, y - 6, x + 7, y + 6, far, dim)
    for x in (80, 100, 180, 200):
        c.d.rectangle((x, 130, x + 14, 140), outline=rgb(dim))
        for q in range(3):
            c.line([(x + 3 + q * 4, 130), (x + 3 + q * 4, 125)], "3f7f2c")
    return c


def sun(c, x, y, r0, r1, r2, col):
    c.ell(x - r0, y - r0, x + r0, y + r0, None, col)
    for a in range(0, 360, 45):
        t = math.radians(a)
        c.line([(x + math.cos(t) * r1, y + math.sin(t) * r1), (x + math.cos(t) * r2, y + math.sin(t) * r2)], col)


def pieces():
    G = "b4b4b4"
    out = {}

    def add(name, fn):
        c = Cv(W, H)
        fn(c)
        out[name] = c

    def table(c):
        c.ell(206, 54, 236, 64, G, WHITE)
        for x, h in ((211, 12), (217, 20), (223, 15), (229, 9)):
            c.rect(x, 58 - h, x + 3, 58, WHITE)

    def water(c):
        c.poly([(146, 24), (156, 38), (152, 48), (140, 48), (136, 38)], G, WHITE)
        c.poly([(146, 30), (150, 38), (146, 44), (142, 38)], WHITE)
        c.line([(106, 56), (186, 56)], WHITE)
        for x in (116, 132, 160, 176):
            c.line([(x, 56), (x, 64)], WHITE)
        for x in (87, 107, 187, 207):
            c.dots([(x, 144), (x - 3, 143), (x + 3, 143)], WHITE)

    def kitchen(c):
        c.rect(21, 44, 43, 58, G)
        c.rect(18, 41, 46, 44, WHITE)
        c.rect(29, 37, 35, 41, G)
        c.line([(17, 48), (21, 48)], G, 2)
        c.line([(43, 48), (47, 48)], G, 2)
        for x in (26, 32, 38):
            c.line([(x, 34), (x + 2, 31), (x, 28)], WHITE)

    def room(c):
        c.d.rectangle(ROOMS["shut"], outline=rgb(WHITE))
        c.rect(300, 78, 376, 81, G)                      # and the way there
        for x in (308, 328):
            c.d.rectangle((x, 30, x + 14, 62), outline=rgb(WHITE))
            c.d.rectangle((x + 2, 33, x + 12, 39), outline=rgb(G))

    def light(c):
        c.poly([(256, 14), (270, 14), (276, 4), (250, 4)], None, WHITE)
        c.ell(244, 28, 282, 66, None, WHITE)
        c.ell(250, 34, 276, 60, None, G)

    def school(c):
        c.poly([(352, 40), (365, 44), (378, 40), (378, 56), (365, 60), (352, 56)], None, WHITE)
        c.v_(365, 44, 60, WHITE)

    def feast(c):
        c.rect(118, 132, 176, 134, WHITE)
        c.rect(122, 134, 123, 142, G)
        c.rect(171, 134, 172, 142, G)
        for x in (126, 138, 150, 162):
            c.ell(x, 128, x + 6, 132, None, G)
    add("table", table)
    add("water", water)
    add("kitchen", kitchen)
    add("forge", lambda c: (sun(c, 75, 45, 13, 4, 10, WHITE)))
    add("room", room)
    add("sun", lambda c: sun(c, 199, 109, 9, 11, 14, WHITE))
    add("light", light)
    add("school", school)
    add("feast", feast)
    return out


def lines(c, t=0.16):
    """It is made of light, a line at a time."""
    for y in range(0, c.h, 2):
        for x in range(c.w):
            if c.p[x, y][3]:
                c.p[x, y] = mix(c.p[x, y], "040c10", t)
    return c


if __name__ == "__main__":
    kitchen = over("kitchen", growing.kitchen)
    water = over("water", growing.pipes_lit)
    over("forge", forge)
    over("room", room)
    over("rubble", lambda c: growing.more_walkway(c, False))
    over("light", light)
    over("school", school)
    forge_light().save("props/forge_light")
    door_glow().save("props/door_glow")
    strings = Cv(640, 360)                               # the feast's lights, from the garden's walls to its tree
    growing.lights(strings, 134, 250, 176, 14)
    growing.lights(strings, 390, 506, 176, 14)
    strings.save("garden_lights")
    b = lines(base())
    b.save("plan/base")
    parts = pieces()
    for name, c in parts.items():
        lines(c).save("plan/" + name)
    json.dump(AT, open(os.path.join(ART, "works.json"), "w"), indent=1)
    if len(sys.argv) > 1:
        big = Image.new("RGB", (W * 3, H * 3 + 330), (47, 72, 57))
        c = Cv(W, H)
        c.blit(b, 0, 0)
        for name, p in parts.items():
            tone = rgb({"table": CY, "water": CY, "kitchen": "ffd35a"}.get(name, "2a6a78"))
            q = p.im.copy()
            px = q.load()
            for y in range(H):
                for x in range(W):
                    if px[x, y][3]:
                        px[x, y] = tuple(px[x, y][i] * tone[i] // 255 for i in range(3)) + (255,)
            c.blit(q, 0, 0)
        big.paste(c.im.convert("RGB").resize((W * 3, H * 3), 0), (0, 0))
        x = 6
        for f in (kitchen.im, water.im):
            f = f.resize((f.width * 3, f.height * 3), 0)
            big.paste(f, (x, H * 3 + 6), f)
            x += f.width + 12
        for n in ("pot_0", "pot_1", "pot_2", "plan_table_dead", "plan_table"):
            f = Image.open(os.path.join(ART, "props", n + ".png"))
            f = f.resize((f.width * 3, f.height * 3), 0)
            big.paste(f, (x % 1100, H * 3 + (6 if n.startswith("pot") else 180)), f) if n.startswith("pot") else None
            x += f.width + 6
        f = Image.open(os.path.join(ART, "props", "plan_table_dead.png")).resize((300, 138), 0)
        big.paste(f, (520, H * 3 + 180), f)
        for n, y in (("plan_table", 150 - 0), ("plan_light", 0)):
            f = Image.open(os.path.join(ART, "props", n + ".png"))
            f = f.resize((f.width * 3, f.height * 3), 0)
            big.paste(f, (860, H * 3 + (186 if n == "plan_table" else 96)), f)
        f = Image.open(os.path.join(ART, "icons.png"))
        k = json.load(open(os.path.join(ART, "items.json")))["icons"].index("hotpot")
        f = f.crop((k * 26, 0, k * 26 + 26, 26)).resize((78, 78), 0)
        big.paste(f, (1090, H * 3 + 10), f)
        big.save(sys.argv[1])
