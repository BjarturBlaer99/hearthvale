# OKLab helpers for the lava cavern's fitting (no numpy needed).
def _lin(c):
    c = c / 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def _srgb(c):
    c = max(0.0, min(1.0, c))
    v = 12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055
    return int(round(max(0, min(1, v)) * 255))
def to_lab(rgb):
    r, g, b = (_lin(x) for x in rgb[:3])
    l = 0.4122214708*r + 0.5363325363*g + 0.0514459929*b
    m = 0.2119034982*r + 0.6806995451*g + 0.1073969566*b
    s = 0.0883024619*r + 0.2817188376*g + 0.6299787005*b
    l, m, s = (x ** (1/3) if x > 0 else 0 for x in (l, m, s))
    return (0.2104542553*l + 0.7936177850*m - 0.0040720468*s,
            1.9779984951*l - 2.4285922050*m + 0.4505937099*s,
            0.0259040371*l + 0.7827717662*m - 0.8086757660*s)
def to_rgb(lab):
    L, a, b = lab
    l = (L + 0.3963377774*a + 0.2158037573*b) ** 3
    m = (L - 0.1055613458*a - 0.0638541728*b) ** 3
    s = (L - 0.0894841775*a - 1.2914855480*b) ** 3
    r = 4.0767416621*l - 3.3077115913*m + 0.2309699292*s
    g = -1.2684380046*l + 2.6097574011*m - 0.3413193965*s
    bb = -0.0041960863*l - 0.7034186147*m + 1.7076147010*s
    return (_srgb(r), _srgb(g), _srgb(bb))
def dist(p, q):
    return ((p[0]-q[0])**2 + (p[1]-q[1])**2 + (p[2]-q[2])**2) ** 0.5
def mean_L(img):
    px = [p for p in img.getdata() if p[3] > 0]
    return sum(to_lab(p)[0] for p in px) / len(px)
def lift(img, dL):
    out = img.copy()
    data = []
    for p in img.getdata():
        if p[3] == 0:
            data.append(p); continue
        L, a, b = to_lab(p)
        data.append(to_rgb((L + dL, a, b)) + (p[3],))
    out.putdata(data)
    return out
