"""Concept pictures of the bunker as it is rebuilt (docs/progress/society-plan.md), drawn from the game's own pieces:
python -B growing.py <folder> [names]"""
import sys
from px import *
import bunker
import props
import future as fu
from ruins import write, wide
from concepts import put, sparks, screen, ghost, plan_table, forge, glow, glow_flat, CAT
from future import K, CY, CYL, CYD, AM, AML, AMD, GR, ST, STL, STLL, STD, STDD

W2, H = 1284, 360
R0, R1 = 976, 1268                                       # the room behind the rubble
PINK, PINKL, PINKD = "f7a8c0", "ffd3df", "8a3350"
_BARE = []

# Those who come later: their fur, their coat, their scarf.
FOLK = {
    "hazel": (fu.BROWN, ("d8d2bc", "f4f0de", "a8a08a"), "8b3f36", {}),
    "soot": (fu.BLACK_, ("7a4a5c", "a8708a", "54303e"), "c9a23a", {}),
    "fern": (fu.CREAM_, ("4f8a68", "80bc90", "356048"), "f4f0de", {}),
    "dot": (fu.WHITE_, ("58a0a0", "8ed0c8", "3a6a70"), None, dict(wide=-1, short=9, hem=46, ears=1)),
    "button": (fu.GREY, ("a86a3a", "d89a5c", "744424"), None, dict(wide=-1, short=9, hem=46, ears=1)),
}


def folk(who, way="down", **kw):
    pal, coat, scarf, more = FOLK[who]
    kw = {**more, **kw}
    if way == "side" and "hands" not in kw:
        kw["hands"] = ((38, 38), (37, 42)) if who in ("dot", "button") else ((40, 34), (38, 37))
    return fu.townscat(pal, coat, way, scarf=scarf, **kw)


def shelf(c, x, y, w, what):
    c.box(x, y, x + w, y + 3, "7a5438", K)
    c.h_(x + 1, x + w - 1, y + 1, "b98350")
    for k, kind in enumerate(what):
        gx = x + 3 + k * 10
        if kind == "jar":
            fu.part(c, lambda m: (m.rect(gx, y - 8, gx + 6, y - 1, ("8b3f36", "5f9a5a", "c9a23a")[k % 3]), m.rect(gx + 1, y - 10, gx + 5, y - 9, STLL), m.v_(gx + 1, y - 7, y - 2, "f0d8b0")))
        elif kind == "bowl":
            fu.part(c, lambda m: (m.ell(gx - 1, y - 7, gx + 7, y - 1, "d8d2bc"), m.h_(gx, gx + 6, y - 6, "ffffff")))
        elif kind == "book":
            for q, t in enumerate(("8b3f36", "4a6a8a", "c9a23a")):
                c.box(gx + q * 3 - 1, y - 9 - q % 2, gx + q * 3 + 2, y - 1, t, K)


def kitchen(c):
    """White tiles behind the stove, a shelf, pans on a rail, something in the pot."""
    c.box(76, 139, 119, 175, "b9bfae", K)
    for y in range(140, 175, 7):
        c.h_(77, 118, y, "8f9a8a")
        for x in range(77 + (y // 7 % 2) * 5, 119, 10):
            c.v_(x, y, y + 6, "8f9a8a")
    shelf(c, 79, 152, 37, ("jar", "bowl", "jar"))
    c.h_(78, 117, 158, STD)
    for k, x in enumerate((84, 96, 108)):
        c.v_(x, 158, 161, STL)
        fu.part(c, lambda m: (m.ell(x - 4, 161, x + 4, 169, (ST, "a86a3a", ST)[k]), m.ell(x - 2, 163, x + 2, 167, (STD, "744424", STD)[k])))
    for x, y in ((42, 160), (46, 153), (40, 147), (48, 143)):
        c.rect(x, y, x + 1, y + 1, "c8d2ce")
        c.dot(x + 2, y - 1, "9fb0a8")


def pipes_lit(c):
    """Clean water: a lit gauge on the wall and a basin that is always full where the old barrel stood."""
    screen(c, 336, 146, 24, 18)
    for k in range(5):
        h = (6, 9, 7, 11, 8)[k]
        c.rect(339 + k * 4, 162 - h, 341 + k * 4, 162, CY)
        c.h_(339 + k * 4, 341 + k * 4, 162 - h, CYL)
    fu.part(c, lambda m: (m.rect(322, 292, 354, 320, ST), m.rect(322, 292, 354, 296, STLL), m.v_(323, 297, 319, STL), m.rect(349, 297, 354, 320, STD)))
    c.box(325, 289, 351, 296, "2c6a86", K)
    c.h_(327, 349, 291, "8fe0f0")
    c.h_(330, 343, 293, "58b8d8")
    fu.part(c, lambda m: (m.rect(335, 272, 338, 284, STL), m.rect(335, 272, 345, 275, STL), m.rect(343, 275, 345, 280, ST)))
    c.v_(344, 281, 290, "b8ecf6")
    c.rect(330, 304, 346, 311, "1f4a5a")
    c.poly([(338, 303), (342, 308), (338, 312), (334, 308)], CY)


def lights(c, x0, x1, y, sag=9):
    pts = [(x0 + (x1 - x0) * q / 12, y + sag * math.sin(q / 12 * math.pi)) for q in range(13)]
    c.line(pts, K)
    for k, (x, yy) in enumerate(pts[1:-1:2]):
        c.rect(x - 1, yy + 1, x + 1, yy + 4, (AM, CY, "f05a9a")[k % 3])
        c.dot(x, yy + 2, "ffffff")


def banner(c, x, y):
    c.box(x - 2, y - 4, x + 24, y - 1, "6b4a37", K)
    c.poly([(x, y), (x + 22, y), (x + 22, y + 46), (x + 11, y + 38), (x, y + 46)], "2459b3", K)
    c.v_(x + 1, y + 1, y + 44, "427bbe")
    for a in range(-90, 270, 72):
        t = math.radians(a)
        c.ell(x + 11 + math.cos(t) * 5 - 3, y + 18 + math.sin(t) * 5 - 3, x + 11 + math.cos(t) * 5 + 3, y + 18 + math.sin(t) * 5 + 3, PINK, PINKD)
    c.rect(x + 10, y + 17, x + 12, y + 19, "e0a83c")


def door_light(c):
    """The light over the great door: it goes up through the roof, and is seen all over the city."""
    beam = Cv(c.w, c.h)
    for w, a in ((40, 26), (26, 34), (12, 60)):
        beam.poly([(778 - w // 3, 62), (778 + w // 3, 62), (778 + w, 34), (778 - w, 34)], rgb(AML)[:3] + (a,))
    c.blit(beam, 0, 0)
    fu.part(c, lambda m: (m.rect(762, 66, 794, 73, ST), m.h_(762, 794, 66, STLL), m.ell(766, 50, 790, 72, AM)))
    c.ell(770, 53, 786, 68, AML)
    c.ell(774, 56, 782, 64, "ffffff")
    glow_flat(c, 778, 64, 58, 26, AML, 0.3)
    for x in (740, 816):
        fu.part(c, lambda m: (m.rect(x - 3, 74, x + 3, 82, STD), m.rect(x - 2, 75, x + 2, 80, AML)))


def closed_room(c, stage):
    """The room at the end of the walkway. First nobody can get in; then beds and a sick bed; then a school."""
    x0, x1 = R0, R1
    bunker.room(c, x0, x1, 70, (x0 + 100, x0 + 196), (x0 + 100, x0 + 196))
    for x in (x0 + 34, x0 + 148, x0 + 246):
        tube(c, [(x, 64), (x, 40)], [K, STDD, ST, STL, STD, K])
    tube(c, [(x0, 64), (x1, 64)], bunker.PIPE)
    for x in (x0 + 46, x0 + 128, x0 + 220):
        bunker.flange(c, x, 58, x + 6, 80, False)
    bunker.wall_cracks(c, ((x0 + 60, 84, 46, 0.5, 1, 1), (x0 + 210, 86, 40, -0.4, 1, 1)), 61)
    if stage:
        for x in (x0 + 74, x0 + 226):
            bunker.pools(c, x, 118)
            bunker.lantern(c, x, 103)
    bunker.floor_cracks(c, ((x0 + 60, 240, 30, 1, 0.6), (x0 + 220, 300, 26, -1, -0.4)), 62)
    if stage:                                            # beds for five, two and two and a sick bed by itself
        for x in (x0 + 8, x0 + 60):
            bunker.cot(c, x, 128, 208)
            bunker.cot(c, x, 202, 286, True)
        for x, y, t in ((x0 + 14, 172, "7a4a5c"), (x0 + 66, 172, "d8d2bc"), (x0 + 14, 246, "58a0a0"), (x0 + 66, 246, "a86a3a")):
            c.poly([(x, y), (x + 34, y), (x + 36, y + 30), (x - 2, y + 30)], t, K)
            c.h_(x + 1, x + 33, y + 1, mix(t, "ffffff", 0.45))
            c.line([(x + 10, y + 2), (x + 8, y + 28)], mix(t, "000000", 0.25))
        fu.part(c, lambda m: (m.rect(x0 + 118, 196, x0 + 168, 222, "d8d2bc"), m.rect(x0 + 118, 196, x0 + 130, 210, "ffffff"), m.rect(x0 + 132, 200, x0 + 168, 222, "80bc90"), m.h_(x0 + 132, x0 + 168, 200, "c8ecd0"), m.rect(x0 + 116, 186, x0 + 119, 228, STL), m.rect(x0 + 167, 194, x0 + 170, 228, STL)))
        c.box(x0 + 134, 136, x0 + 156, 158, "f4f0de", K)      # a heart, for whoever is hurt
        c.poly([(x0 + 145, 154), (x0 + 137, 145), (x0 + 139, 141), (x0 + 143, 141), (x0 + 145, 144), (x0 + 147, 141), (x0 + 151, 141), (x0 + 153, 145)], "d8485a")
        shelf(c, x0 + 122, 182, 44, ("jar", "bowl", "jar", "jar"))
    if stage > 1:                                        # the school: a lit board, a low table, books
        screen(c, x0 + 194, 134, 62, 40)
        bx, by = x0 + 194, 134
        c.ell(bx + 6, by + 8, bx + 18, by + 16, None, CYL)        # a fish, a sun and three marks on it
        c.poly([(bx + 18, by + 12), (bx + 24, by + 8), (bx + 24, by + 16)], CYL)
        c.dot(bx + 9, by + 11, AM)
        c.ell(bx + 42, by + 6, bx + 52, by + 16, None, AM)
        for a in range(0, 360, 45):
            t = math.radians(a)
            c.line([(bx + 47 + math.cos(t) * 7, by + 11 + math.sin(t) * 7), (bx + 47 + math.cos(t) * 9, by + 11 + math.sin(t) * 9)], AM)
        for k, w in enumerate((40, 28, 34)):
            c.rect(bx + 8, by + 23 + k * 5, bx + 8 + w, by + 24 + k * 5, (GR, CY, PINK)[k])
        shelf(c, x0 + 204, 196, 44, ("book", "bowl", "book", "jar"))
        lights(c, x0 + 108, x0 + 190, 86)
        lights(c, x0 + 190, x0 + 284, 86)
    bunker.moss(c, x1 - 26, 300, x1 - 4, 322, 71)
    bunker.ragged(c, x0, x1, 74)


def more_walkway(c, open_):
    x0, x1, y0, y1 = 818, 1150 if open_ else 862, 325, 345
    c.rect(x0, y0, x1, y1, "10161a")
    for x in range(x0 + 2, x1, 4):
        c.v_(x, y0, y1, "26343a")
    for y in range(y0, y1 + 1, 4):
        c.h_(x0, x1, y, "2c3d42")
    for y in (y0, y1):
        c.h_(x0, x1, y, "3f5a55")
        c.h_(x0, x1, y + 1, K)
    if open_:
        a, b = 1090, 1142
        c.rect(a, 320, b, 326, "3a4d47")
        c.h_(a, b, 322, "4d6a5a")
        c.h_(a, b, 325, "26343a")
        return
    r = random.Random(9)
    for k in range(26):                                  # what came down on the way there
        x, y = 846 + r.randint(0, 40), 346 - r.randint(0, 24) + abs(k % 5)
        w = r.randint(5, 12)
        t = r.choice(("6a6c66", "8d8b86", "565a58", "7a5a48"))
        fu.part(c, lambda m: (m.poly([(x, y), (x + w, y - 2), (x + w + 2, y + 6), (x + 2, y + 8)], t), m.h_(x + 1, x + w - 1, y, mix(t, "ffffff", 0.3))))


def bunker_at(stage):
    """0: today. 1: the first part done. 2: the second too. 3: all of it."""
    c = Cv(W2, H, bunker.K)
    if not _BARE:
        _BARE.append(bunker.paint())                     # it takes a while, and is the same each time
    b = Cv(960, H)
    b.blit(_BARE[0], 0, 0)
    if stage >= 1:
        kitchen(b)
        pipes_lit(b)
    if stage >= 2:
        forge(b, 226, 226)
        glow_flat(b, 252, 242, 52, 20, AM, 0.5)
        lights(b, 338, 398, 82)
        lights(b, 484, 548, 82)
    if stage >= 3:
        door_light(b)
        banner(b, 632, 144)
    c.blit(b, 0, 0)
    for y in range(36, 326):
        c.h_(931, R0 - 1, y, bunker.K)
    closed_room(c, max(0, stage - 1))
    if stage < 2:                                        # nobody has been in there since that night
        for y in range(34, 330):
            for x in range(R0 - 3, W2):
                c.p[x, y] = mix(c.p[x, y], "040308", 0.80)
    more_walkway(c, stage >= 2)
    c.blit(props.stores(), 645 - 27, 323 - 122)
    if stage >= 2:                                       # the gaps on the shelves are filled
        for row, k in ((0, 3), (1, 1), (2, 0), (2, 2), (3, 1), (3, 3)):
            gx, gy = 618 + 7 + k * 11, 201 + 12 + row * 19
            t = ("d9742a", "c783ae", "8cc152")[(row + k) % 3]
            fu.part(c, lambda m: (m.ell(gx, gy - 6, gx + 7, gy + 2, t), m.h_(gx + 2, gx + 4, gy - 5, "ffffff")))
            c.dots([(gx + 3, gy - 8), (gx + 5, gy - 8)], "5f9a3a")
    c.blit(props.crew_box(stage > 0), 398 - 16, 238 - 26)
    if stage >= 1:
        glow_flat(c, 850, 296, 62, 20, CY, 0.40)
        plan_table(c, 850, 312)
    # ---- who is there
    if stage == 0:
        put(c, fu.bram("side", hands=((40, 31), (38, 36))), 206, 244, CAT, False, 11)
        put(c, fu.pip("down"), 386, 268, CAT, False, 11)
        put(c, fu.tilda("side"), 690, 272, CAT, True, 13)
        put(c, fu.hero("idle", "down"), 500, 292, CAT, False, 13)
        return c
    put(c, folk("hazel", "side", hands=((40, 32), (39, 34))), 100, 246, CAT, True, 11)
    put(c, fu.bram("side", hands=((40, 31), (38, 36))), 206, 250, CAT, False, 11)
    put(c, fu.tilda("side"), 690, 272, CAT, True, 13)
    if stage >= 2:
        sparks(c, 240, 230, (AML, AM, "ffffff"), 14, 11, 6)
        put(c, folk("soot", "side", hands=((42, 35), (41, 37)), step=(-4, 4), lift=(2, 0)), 168, 304, CAT, False, 11)
        fu.part(c, lambda m: (m.rect(176, 278, 194, 292, "7a5438"), m.rect(176, 278, 194, 281, "a87c50"), m.rect(182, 284, 188, 288, "e6c268")))
        put(c, folk("fern", "side"), R0 + 186, 246, CAT, True, 11)
    if stage >= 3:
        fu.part(c, lambda m: (m.ell(R0 + 196, 268, R0 + 248, 290, "8a5a38"), m.ell(R0 + 197, 266, R0 + 247, 285, "b98350")))
        c.rect(R0 + 210, 272, R0 + 220, 277, "f4f0de")
        c.rect(R0 + 226, 274, R0 + 236, 279, "f4f0de")
        put(c, folk("dot", "side"), R0 + 192, 290, CAT, False, 9)
        put(c, folk("button", "side"), R0 + 252, 290, CAT, True, 9)
        put(c, fu.pip("down", hands=((14, 27), (40, 30))), R0 + 222, 256, CAT, False, 11)
    else:
        put(c, fu.pip("down"), 386, 268, CAT, False, 11)
    put(c, fu.hero("idle", "side"), 792, 306, CAT, False, 13)
    return c


def growing():
    rows = [("TODAY", "Four cats, and a room nobody can get into.", 0), ("HALFWAY", "Water, a kitchen, a star forge, the closed room open. Seven cats.", 2), ("A HOME", "The light over the door is seen all over the city. Nine cats.", 3)]
    top = 34
    out = Cv(W2, len(rows) * (H - 40 + top) + 8, bunker.K)
    for k, (name, about, stage) in enumerate(rows):
        y = k * (H - 40 + top)
        out.blit(bunker_at(stage).im.crop((0, 34, W2, H)), 0, y + top)
        t = Cv(400, 12)
        write(t, 0, 0, name, AM)
        out.blit(t.im.resize((800, 24), 0), 16, y + 10)
        write(out, 24 + 2 * wide(name), y + 17, about, "b9c4bc")
    return out


def plan():
    """What hangs in the light over the plan table: the bunker in lines. Bright is built, amber is chosen."""
    c = Cv(396, 156)
    c.rect(0, 0, 395, 155, "081820")
    for x in range(0, 396, 12):
        c.v_(x, 0, 155, "0c222c")
    for y in range(0, 156, 12):
        c.h_(0, 395, y, "0c222c")
    done, dim, far = CY, "2a6a78", "1c4450"

    def box(x0, y0, x1, y1, col, t=0.0):
        if t:
            c.rect(x0, y0, x1, y1, mix("081820", col, t))
        for a in range(2):
            c.d.rectangle((x0 + a, y0 + a, x1 - a, y1 - a), outline=rgb(col if a == 0 else mix("081820", col, 0.45)))

    rooms = {"work": (8, 14, 96, 72), "bunk": (104, 14, 188, 72), "door": (196, 14, 288, 72), "shut": (300, 14, 388, 72)}
    for k, b in rooms.items():
        box(*b, far if k == "shut" else done, 0.0 if k == "shut" else 0.10)
    c.rect(20, 78, 376, 81, dim)                          # the walkway, and the stair down
    c.rect(300, 78, 376, 81, far)
    c.rect(142, 82, 150, 92, dim)
    box(70, 92, 226, 148, done, 0.10)
    # built: the pipes and the table
    c.poly([(146, 26), (156, 40), (152, 50), (140, 50), (136, 40)], done)
    c.poly([(146, 32), (150, 40), (146, 46), (142, 40)], CYL)
    c.line([(104, 58), (188, 58)], done)
    for x in (116, 132, 160, 176):
        c.line([(x, 58), (x, 66)], done)
    c.ell(206, 52, 236, 62, mix("081820", done, 0.5), done)
    for x, h in ((211, 12), (217, 20), (223, 15), (229, 9)):
        c.rect(x, 56 - h, x + 3, 56, CYL)
    # chosen: the kitchen
    for a, b in (((12, 22), (1, 1)), ((52, 22), (-1, 1)), ((12, 66), (1, -1)), ((52, 66), (-1, -1))):
        c.line([a, (a[0] + 7 * b[0], a[1])], AML)
        c.line([a, (a[0], a[1] + 7 * b[1])], AML)
    c.rect(21, 44, 43, 58, AM)
    c.rect(18, 41, 46, 44, AML)
    c.rect(29, 37, 35, 41, AM)
    c.line([(17, 48), (21, 48)], AM, 2)
    c.line([(43, 48), (47, 48)], AM, 2)
    for x in (26, 32, 38):
        c.line([(x, 34), (x + 2, 31), (x, 28)], AML)
    # to come
    c.ell(62, 32, 88, 58, None, dim)
    for a in range(0, 360, 45):
        t = math.radians(a)
        c.line([(75 + math.cos(t) * 4, 45 + math.sin(t) * 4), (75 + math.cos(t) * 10, 45 + math.sin(t) * 10)], dim)
    c.ell(244, 28, 282, 66, None, dim)
    c.ell(250, 34, 276, 60, None, far)
    c.poly([(256, 14), (270, 14), (276, 4), (250, 4)], None or far, dim)
    for x in (308, 328):
        c.d.rectangle((x, 30, x + 14, 62), outline=rgb(dim))
        c.d.rectangle((x + 2, 33, x + 12, 39), outline=rgb(dim))
    c.poly([(352, 40), (365, 44), (378, 40), (378, 56), (365, 60), (352, 56)], far, dim)
    c.v_(365, 44, 60, dim)
    c.line([(148, 140), (148, 122)], dim, 3)
    for x, y in ((136, 118), (148, 112), (160, 118), (142, 124), (155, 124)):
        c.ell(x - 7, y - 6, x + 7, y + 6, far, dim)
    c.ell(190, 100, 208, 118, None, dim)
    for a in range(0, 360, 45):
        t = math.radians(a)
        c.line([(199 + math.cos(t) * 11, 109 + math.sin(t) * 11), (199 + math.cos(t) * 14, 109 + math.sin(t) * 14)], dim)
    for x in (80, 100):
        c.d.rectangle((x, 130, x + 14, 140), outline=rgb(done))
        for q in range(3):
            c.line([(x + 3 + q * 4, 130), (x + 3 + q * 4, 125)], GR)
    for y in range(0, 156, 2):                           # it is made of light, a line at a time
        for x in range(396):
            c.p[x, y] = mix(c.p[x, y], "040c10", 0.16)
    return c


def feast():
    """The end: everybody he brought home, at one table under the cherry tree."""
    import json
    c = Cv(640, 360)
    c.blit(Image.open(os.path.join(ART, "garden_sun.png")).convert("RGBA"), 0, 0)
    c.blit(Image.open(os.path.join(ART, "props", "tree_full.png")).convert("RGBA"), 316 - 76, 264 - 134)
    names = json.load(open(os.path.join(ART, "items.json")))["icons"]
    icons = Image.open(os.path.join(ART, "icons.png")).convert("RGBA")

    def dish(what, x, y):
        k = names.index(what) if isinstance(names, list) else list(names).index(what)
        c.blit(icons.crop((k * 26, 0, k * 26 + 26, 26)), x - 13, y - 22)
    lights(c, 134, 250, 176, 14)
    lights(c, 390, 506, 176, 14)
    y = 292
    for who, x in (("hazel", 216), ("tilda", 266), ("hero", 320), ("bram", 374), ("fern", 424)):
        f = {"tilda": fu.tilda, "bram": fu.bram}.get(who)
        f = fu.hero("idle", "down") if who == "hero" else f("down") if f else folk(who, "down")
        put(c, f, x, y, CAT, False, 12)
    x0, x1 = 188, 452
    for x in (x0 + 10, x1 - 16):
        fu.part(c, lambda m: m.rect(x, 298, x + 6, 318, "57402f"))
    fu.part(c, lambda m: (m.rect(x0, 280, x1, 301, "8a5a38"), m.rect(x0, 280, x1, 297, "b98350"), m.h_(x0 + 1, x1 - 1, 281, "d8a86a")))
    c.rect(x0 + 40, 280, x1 - 40, 303, "e8e2cc")          # a cloth with a hem in the pink of the tree
    c.rect(x0 + 40, 298, x1 - 40, 303, "c9c0a8")
    c.h_(x0 + 40, x1 - 40, 301, PINK)
    for what, x, yy in (("bread", 206, 294), ("stew", 240, 297), ("soup", 268, 294), ("pie", 320, 298), ("roast_turnip", 294, 292), ("omelette", 350, 294), ("stew", 378, 297), ("pumpkin", 404, 294), ("pie", 434, 295)):
        dish(what, x, yy)
    for who, x in (("dot", 258), ("soot", 296), ("pip", 344), ("button", 384)):
        f = fu.pip("up", sits=True) if who == "pip" else folk(who, "up", sits=True)
        put(c, f, x, 334 if who in ("soot", "pip") else 332, (28, 44), False, 12)
    hens = Image.open(os.path.join(ART, "hen.png"))
    c.blit(hens.crop((0, 0, 20, 18)), 164, 294)
    c.blit(hens.crop((60, 0, 80, 18)), 466, 300, True)
    r = random.Random(4)
    for k in range(60):
        x, yy = r.randint(150, 500), r.randint(120, 345)
        if k % 5 == 0:
            c.poly([(x, yy), (x + 2, yy - 2), (x + 4, yy), (x + 2, yy + 1)], PINK, PINKD)
        else:
            c.rect(x, yy, x + 1, yy, PINK if k % 2 else PINKL)
    return c


if __name__ == "__main__":
    folder = sys.argv[1]
    want = sys.argv[2:]
    for name, fn, z in (("bunker_growing", growing, 2), ("feast", feast, 2), ("plan", plan, 1), ("room", lambda: bunker_at(1), 1)):
        if not want or name in want:
            c = fn()
            c.im.convert("RGB").resize((c.w * z, c.h * z), 0).save(os.path.join(folder, name + ".png"), optimize=True)
