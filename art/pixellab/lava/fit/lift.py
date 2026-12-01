# The basalt lifted toward the quarry earth's lightness (the plan's L7); glowing pixels kept.
from oklab import to_lab, to_rgb
FLOOR_LIFT = 0.13
WALL_LIFT = 0.08
def lift_dull(img, dL, chroma_max=0.07):
    out = img.copy(); data = []
    for p in img.getdata():
        if p[3] == 0:
            data.append(p); continue
        L, a, b = to_lab(p)
        if (a*a + b*b) ** 0.5 > chroma_max:
            data.append(p); continue
        data.append(to_rgb((L + dL, a, b)) + (p[3],))
    out.putdata(data)
    return out
