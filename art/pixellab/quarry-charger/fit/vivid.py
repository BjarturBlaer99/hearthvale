import math
from oklab_v import to_oklab, from_oklab_lin, l2s
## The vibrant plan's V-1 "B vibrant", as V1 made it (fitted to its table: 104 of 168 exact,
## the rest within 6): OKLab lightness 1-(1-L)^1.3, chroma x1.5 (x0.95 again until in range),
## hue +8 degrees at 120 (olive), tapering to nothing 28 degrees either side.
def vivid(rgb):
    L,a,b=to_oklab(rgb); C=math.hypot(a,b); h=math.degrees(math.atan2(b,a))%360
    L2=1-(1-L)**1.3
    d=((h-120+180)%360)-180
    h2=h+8*max(0.0,1-abs(d)/28)
    def rgb_of(c): return from_oklab_lin(L2,c*math.cos(math.radians(h2)),c*math.sin(math.radians(h2)))
    ok=lambda r: all(-1e-9<=x<=1+1e-9 for x in r)
    m=1.5
    while not ok(rgb_of(C*m)): m*=0.95
    return tuple(max(0,min(255,int(round(l2s(max(0.0,min(1.0,v))))))) for v in rgb_of(C*m))
def read_gpl(p):
  out=[]
  for line in open(p):
    parts=line.split()
    if len(parts)>=3 and all(x.isdigit() for x in parts[:3]): out.append(tuple(int(x) for x in parts[:3]))
  return out
