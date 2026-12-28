"""Hand-drawing tools for the prototype's pixel art. Every picture is drawn pixel by pixel by the
scripts beside this file: no generated art, no bought or borrowed art. Nothing is smoothed."""
import math
import os
import random
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.join(os.path.dirname(HERE), "art")
BLACK = "000000"


def rgb(c):
    if c is None:
        return (0, 0, 0, 0)
    if isinstance(c, tuple):
        return c if len(c) == 4 else c + (255,)
    return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16), 255)


def mix(a, b, t):
    a, b = rgb(a), rgb(b)
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3)) + (255,)


class Cv:
    """A canvas. Rectangles take both corners, inclusive."""

    def __init__(self, w, h, fill=None):
        self.w, self.h = w, h
        self.im = Image.new("RGBA", (w, h), rgb(fill))
        self.d = ImageDraw.Draw(self.im)
        self.p = self.im.load()

    def dot(self, x, y, c):
        x, y = int(x), int(y)
        if 0 <= x < self.w and 0 <= y < self.h:
            self.p[x, y] = rgb(c)

    def dots(self, pts, c):
        for x, y in pts:
            self.dot(x, y, c)

    def get(self, x, y):
        return self.p[x, y] if 0 <= x < self.w and 0 <= y < self.h else (0, 0, 0, 0)

    def rect(self, x0, y0, x1, y1, c):
        if x1 >= x0 and y1 >= y0:
            self.d.rectangle((x0, y0, x1, y1), fill=rgb(c))

    def box(self, x0, y0, x1, y1, fill, line=BLACK):
        self.rect(x0, y0, x1, y1, line)
        self.rect(x0 + 1, y0 + 1, x1 - 1, y1 - 1, fill)

    def h_(self, x0, x1, y, c):
        self.rect(min(x0, x1), y, max(x0, x1), y, c)

    def v_(self, x, y0, y1, c):
        self.rect(x, min(y0, y1), x, max(y0, y1), c)

    def line(self, pts, c, width=1):
        self.d.line([(int(x), int(y)) for x, y in pts], fill=rgb(c), width=width)

    def poly(self, pts, c, line=None):
        self.d.polygon([(int(x), int(y)) for x, y in pts], fill=rgb(c), outline=rgb(line) if line else None)

    def ell(self, x0, y0, x1, y1, c, line=None):
        self.d.ellipse((x0, y0, x1, y1), fill=rgb(c) if c else None, outline=rgb(line) if line else None)

    def blit(self, other, x, y, flip=False):
        im = other.im if isinstance(other, Cv) else other
        if flip:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
        self.im.alpha_composite(im, (int(x), int(y))) if x >= 0 and y >= 0 else self._clip(im, int(x), int(y))
        self.p = self.im.load()
        self.d = ImageDraw.Draw(self.im)

    def _clip(self, im, x, y):
        im = im.crop((max(0, -x), max(0, -y), im.width, im.height))
        self.im.alpha_composite(im, (max(0, x), max(0, y)))

    def swap(self, box, table):
        """Recolours exactly the colours named, inside a box."""
        t = {rgb(a): rgb(b) for a, b in table.items()}
        for y in range(max(0, box[1]), min(self.h, box[3] + 1)):
            for x in range(max(0, box[0]), min(self.w, box[2] + 1)):
                n = t.get(self.p[x, y])
                if n:
                    self.p[x, y] = n

    def mottle(self, box, table, size=6, amount=0.3, seed=1, stretch=1.0):
        """Uneven patches: recolours the colours named where a soft noise is high."""
        t = {rgb(a): rgb(b) for a, b in table.items()}
        for y in range(max(0, box[1]), min(self.h, box[3] + 1)):
            for x in range(max(0, box[0]), min(self.w, box[2] + 1)):
                n = t.get(self.p[x, y])
                if n and noise(x / (size * stretch), y / size, seed) < amount:
                    self.p[x, y] = n

    def pool(self, cx, cy, rx, ry, c, t, keep=()):
        """A flat disc of light with a hard edge, as the pictures have: what lies in it is tinted."""
        keep = {rgb(k) for k in keep}
        for y in range(max(0, int(cy - ry)), min(self.h, int(cy + ry) + 1)):
            for x in range(max(0, int(cx - rx)), min(self.w, int(cx + rx) + 1)):
                if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                    p = self.p[x, y]
                    if p[3] and p not in keep:
                        self.p[x, y] = mix(p, c, t)

    def shade(self, pts, c, t):
        """Tints what lies inside a polygon."""
        m = Image.new("1", (self.w, self.h), 0)
        ImageDraw.Draw(m).polygon([(int(x), int(y)) for x, y in pts], fill=1)
        b = m.getbbox()
        if not b:
            return
        mp = m.load()
        for y in range(b[1], b[3]):
            for x in range(b[0], b[2]):
                if mp[x, y] and self.p[x, y][3]:
                    self.p[x, y] = mix(self.p[x, y], c, t)

    def edge(self, c=BLACK, corners=False):
        """A one-pixel line round everything drawn (the picture must have a clear margin)."""
        add = []
        near = ((1, 0), (-1, 0), (0, 1), (0, -1)) + (((1, 1), (-1, 1), (1, -1), (-1, -1)) if corners else ())
        for y in range(self.h):
            for x in range(self.w):
                if self.p[x, y][3] == 0 and any(self.get(x + a, y + b)[3] for a, b in near):
                    add.append((x, y))
        self.dots(add, c)
        return self

    def crack(self, x, y, n, c, dx=1.0, dy=0.5, seed=0, forks=1, hi=None):
        """A crooked thin crack; hi: a light edge along one side of it."""
        r = random.Random(seed * 7919 + n)
        base = math.atan2(dy, dx)
        a, path, branch = base, [], []
        for i in range(n):
            path.append((int(x), int(y)))
            if r.random() < 0.22:
                a = base + r.uniform(-0.85, 0.85)
            if forks and n * 0.3 < i < n * 0.8 and r.random() < 0.12:
                forks -= 1
                branch.append((x, y, base + r.choice((-0.9, 0.9))))
            x += math.cos(a)
            y += math.sin(a)
        if hi:
            self.dots([(px + 1, py) if abs(dy) > abs(dx) else (px, py + 1) for px, py in path], hi)
        for bx, by, b in branch:
            self.crack(bx, by, max(4, n // 4), c, math.cos(b), math.sin(b), seed + 5, 0, hi)
        self.dots(path, c)

    def save(self, name):
        path = os.path.join(ART, name + ".png")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        self.im.save(path)


def _h(x, y, s):
    n = (x * 374761393 + y * 668265263 + s * 974711) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def noise(x, y, s=1):
    x0, y0 = math.floor(x), math.floor(y)
    u, v = x - x0, y - y0
    u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    a = _h(x0, y0, s) * (1 - u) + _h(x0 + 1, y0, s) * u
    b = _h(x0, y0 + 1, s) * (1 - u) + _h(x0 + 1, y0 + 1, s) * u
    return a * (1 - v) + b * v


def grid(rows, colours):
    """A little picture written out by hand: one letter for each pixel, a dot for nothing."""
    w = max(len(r) for r in rows)
    c = Cv(w, len(rows))
    for y, r in enumerate(rows):
        for x, k in enumerate(r):
            if k not in ". ":
                c.dot(x, y, colours[k])
    return c


def strip(frames, w, h):
    s = Cv(w * len(frames), h)
    for i, f in enumerate(frames):
        s.blit(f, i * w, 0)
    return s


def arc(cx, cy, r, a0, a1, n=14):
    """Points along an arc, degrees, y down."""
    return [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * k / n)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * k / n))) for k in range(n + 1)]


def tube(c, pts, profile):
    """A pipe along a path. profile: its colours across, from the side on the left of the way it runs
    (above, when it runs right) to the other."""
    half = len(profile) / 2.0
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    segs = [(a[0], a[1], b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:]) if a != b]
    for y in range(int(min(ys) - half) - 1, int(max(ys) + half) + 2):
        for x in range(int(min(xs) - half) - 1, int(max(xs) + half) + 2):
            best, side = 1e9, 0
            for ax, ay, dx, dy in segs:
                L = dx * dx + dy * dy
                t = ((x + 0.5 - ax) * dx + (y + 0.5 - ay) * dy) / L
                if t < -0.001 or t > 1.001:
                    if L > 60:
                        continue
                    t = min(1, max(0, t))
                ex, ey = x + 0.5 - ax - dx * t, y + 0.5 - ay - dy * t
                q = ex * ex + ey * ey
                if q < best:
                    best = q
                    side = 1 if dx * ey - dy * ex >= 0 else -1
            d = math.sqrt(best)
            if d < half:
                k = int(half + d) if side > 0 else int(half - d)
                k = max(0, min(len(profile) - 1, k))
                if profile[k]:
                    c.dot(x, y, profile[k])
