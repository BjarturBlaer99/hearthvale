"""The title: the great door of his home by lamplight, the cat before it, and the name in iron letters."""
from px import *
import bunker

K = "000000"
FONT = {
    "T": ["#######", "#######", "..###..", "..###..", "..###..", "..###..", "..###..", "..###..", "..###..", "..###.."],
    "A": ["..###..", ".#####.", "###.###", "##...##", "##...##", "#######", "#######", "##...##", "##...##", "##...##"],
    "B": ["######.", "#######", "##...##", "##...##", "######.", "######.", "##...##", "##...##", "#######", "######."],
    "Y": ["##...##", "##...##", "###.###", ".#####.", "..###..", "..###..", "..###..", "..###..", "..###..", "..###.."],
    "H": ["##...##", "##...##", "##...##", "##...##", "#######", "#######", "##...##", "##...##", "##...##", "##...##"],
    "O": [".#####.", "#######", "##...##", "##...##", "##...##", "##...##", "##...##", "##...##", "#######", ".#####."],
    "L": ["##.....", "##.....", "##.....", "##.....", "##.....", "##.....", "##.....", "##.....", "#######", "#######"],
    "W": ["##...##", "##...##", "##...##", "##...##", "##.#.##", "##.#.##", "#######", "###.###", "###.###", "##...##"],
}


def lettering(word, z):
    c = Cv(len(word) * 8 * z + 8, 10 * z + 10)
    face = Cv(c.w, c.h)
    for i, ch in enumerate(word):
        for y, row in enumerate(FONT[ch]):
            for x, k in enumerate(row):
                if k == "#":
                    X, Y = 4 + (i * 8 + x) * z, 4 + y * z
                    face.rect(X, Y, X + z - 1, Y + z - 1, "b9783a")
    top = {}
    for y in range(face.h):
        for x in range(face.w):
            if face.p[x, y][3]:
                q = (y - 4) / (10.0 * z)
                n = noise(x / 5.0, y / 7.0, 3)
                col = "f2c458" if q < 0.32 else ("d98f3a" if q < 0.68 else "a85e2c")
                if n > 0.76:
                    col = mix(col, "57302a", 0.45)
                face.p[x, y] = rgb(col)
    for y in range(face.h):                                # a lit edge above, a dark one below
        for x in range(face.w):
            if face.p[x, y][3]:
                if face.get(x, y - 1)[3] == 0:
                    face.p[x, y] = rgb("fff0b0")
                elif face.get(x, y + 1)[3] == 0:
                    face.p[x, y] = rgb("5c2f22")
    deep = Cv(c.w, c.h)
    for d in (3, 2, 1):
        m = Cv(c.w, c.h)
        for y in range(face.h):
            for x in range(face.w):
                if face.p[x, y][3]:
                    m.dot(x, y + d, "3a1c1c")
        deep.blit(m, 0, 0)
    deep.blit(face, 0, 0)
    c.blit(deep.edge(K, True), 0, 0)
    return c


def paint():
    b = Image.open(os.path.join(ART, "bunker.png"))
    c = Cv(640, 360, K)
    room = b.crop((608, 36, 932, 324))
    c.im.paste(room, (640 // 2 - (778 - 608), 62))
    c.p = c.im.load()
    c.d = ImageDraw.Draw(c.im)
    cx = 320
    for y in range(360):                                   # the dark closes in from both sides, in steps
        for x in range(640):
            p = c.p[x, y]
            if p[:3] == (0, 0, 0):
                continue
            d = math.hypot((x - cx) / 1.25, (y - 205) * 1.0)
            k = 0.0 if d < 92 else (0.35 if d < 112 else (0.62 if d < 132 else 0.86))
            if y < 80:
                k = max(k, 0.80)
            if k:
                c.p[x, y] = mix(p, K, k)
    cat = Image.open(os.path.join(ART, "cat.png")).crop((0, 56, 56, 112))
    for w, y in ((13, 0), (15, 1), (16, 2), (15, 3), (12, 4)):
        for x in range(-w, w):
            c.dot(cx + x, 270 + y, mix(c.get(cx + x, 270 + y), "000010", 0.5))
    c.blit(cat, cx - 28, 222)
    name = lettering("TABBYHOLLOW", 5)
    c.blit(name, cx - name.w // 2 + 2, 14)
    return c


if __name__ == "__main__":
    paint().save("title")
