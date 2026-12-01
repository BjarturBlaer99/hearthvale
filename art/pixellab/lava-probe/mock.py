import sys, math
from PIL import Image, ImageDraw
root = sys.argv[1]
P = root + '/art/pixellab/lava-probe/'
OUT = root + '/docs/progress/lava-cavern-plan/'
L = [Image.open(P + f'L1/tile_{i}.png').convert('RGBA') for i in range(16)]
atlas = Image.open(root + '/world/tiles/greybox_tiles.png').convert('RGBA')
rocks = Image.open(root + '/gameplay/art/rocks.png').convert('RGBA')
hero = Image.open(root + '/gameplay/player/player_sheet.png').convert('RGBA').crop((0, 0, 32, 32))
def atile(c, r): return atlas.crop((c*16, r*16, c*16+16, r*16+16))
def rock(i): return rocks.crop((i*16, 0, i*16+16, 16))
SK = [
"####################",
"#.....o.<.....#~~~~#",
"#.o..........,,~~~~#",
"#..~~~~..o....,,~~o#",
"#.~~~~~~,....o..,..#",
"#.~~~~~~,,.......o.#",
"#..~~~~..,..~~~~...#",
"#o..,,......~~~~~..#",
"#.o.....o...~~~~,o.#",
"#~~..o....,,,..o..##",
"####################",
]
# which rock is which: E ember, G gold, C coal, S stone
ROCKS = {(6,1):'S',(2,2):'G',(9,3):'E',(18,3):'S',(13,4):'C',(17,5):'E',(1,7):'S',(2,8):'S',(8,8):'G',(17,8):'S',(5,9):'S',(15,9):'E'}
W, H = 20, 11
def floor_tile(x, y): return L[4] if (x*7 + y*3) % 5 == 0 else L[3]
img = Image.new('RGBA', (W*16, H*16))
lava_cells = []
for y in range(H):
    for x in range(W):
        c = SK[y][x]
        if c == '#':
            south = SK[y+1][x] if y + 1 < H else '#'
            t = L[6] if south != '#' else L[5]
        elif c == '~':
            t = L[0] if (x + y) % 3 else L[1]; lava_cells.append((x, y))
        elif c == ',':
            t = L[2]
        else:
            t = floor_tile(x, y)
        img.paste(t, (x*16, y*16))
        if c == '<':
            img.paste(atile(6, 25), (x*16, (y-1)*16))
        if c == 'o':
            k = ROCKS.get((x, y), 'S')
            if k == 'E':
                img.paste([L[9], L[10], L[11]][x % 3], (x*16, y*16))
            else:
                img.alpha_composite(rock({'S':0,'G':4,'C':2}[k]), (x*16, y*16))
img.alpha_composite(hero, (10*16 + 8 - 16, 6*16 + 15 - 24))
img.save(OUT + 'mock_raw.png')
# On the master palette: nearest colour in OKLab-ish (plain RGB distance for the probe)
pal = []
for line in open(root + '/art/palettes/hearthvale.gpl', encoding='utf-8'):
    p = line.split()
    if len(p) >= 3 and all(s.isdigit() for s in p[:3]): pal.append(tuple(int(s) for s in p[:3]))
def near(c):
    return min(pal, key=lambda q: (q[0]-c[0])**2*0.3 + (q[1]-c[1])**2*0.59 + (q[2]-c[2])**2*0.11)
cache = {}
pm = img.copy(); px = pm.load(); far = 0; total = 0
for y in range(pm.height):
    for x in range(pm.width):
        r, g, b, a = px[x, y]
        if a == 0: continue
        if (r, g, b) not in cache: cache[(r, g, b)] = near((r, g, b))
        q = cache[(r, g, b)]; total += 1
        if math.dist(q, (r, g, b)) > 24: far += 1
        px[x, y] = q + (a,)
pm.save(OUT + 'mock_palette.png')
print('palette', len(pal), 'colours; probe colours', len(cache), '; pixels further than 24 from the palette:', far, 'of', total)
# Lit: the dungeon's dim ambient warmed, and a glow over every lava cell
amb = (0.78, 0.60, 0.56)
lit = pm.copy(); lp = lit.load()
glow = Image.new('F', lit.size, 0.0); gp = glow.load()
R = 30.0
for (cx, cy) in lava_cells:
    ox, oy = cx*16 + 8, cy*16 + 8
    for y in range(max(0, oy-40), min(lit.height, oy+40)):
        for x in range(max(0, ox-40), min(lit.width, ox+40)):
            d = math.hypot(x-ox, y-oy)
            if d < R: gp[x, y] = max(gp[x, y], 1.0 - d / R)
for y in range(lit.height):
    for x in range(lit.width):
        r, g, b, a = lp[x, y]; s = gp[x, y]
        s = math.floor(s * 4) / 4  # stepped, as the game's lights are
        m = [amb[i] + (1.0 - amb[i]) * s for i in range(3)]
        add = (0.22 * s, 0.09 * s, 0.0)
        lp[x, y] = tuple(min(255, int(v * m[i] + 255 * add[i])) for i, v in enumerate((r, g, b))) + (a,)
lit.save(OUT + 'mock_lit.png')
# The board for the plan: floor 9 as it is is not drawn; the probe sheet, then the three mock-ups x3
S = 3
sheet = Image.open(P + 'L1/sheet_x8.png').convert('RGBA')
sheet = sheet.resize((sheet.width * 3 // 8 * 1, sheet.height * 3 // 8), Image.NEAREST)
boards = [Image.open(OUT + n).resize((W*16*S, H*16*S), Image.NEAREST) for n in ('mock_raw.png', 'mock_lit.png')]
bw = W*16*S
board = Image.new('RGBA', (bw*2 + 24, H*16*S + 28), (30, 27, 34, 255))
d = ImageDraw.Draw(board)
for i, b in enumerate(boards):
    board.paste(b, (i*(bw + 24), 28))
d.text((4, 8), 'A. the probe tiles as they came (cat hero for scale; gold, coal and stone are the game\'s own rocks)', fill=(240, 230, 210, 255))
d.text((bw + 28, 8), 'B. on the master palette, a warm dim light and the lava\'s glow (sketched by script)', fill=(240, 230, 210, 255))
board.save(OUT + 'mockup.png')
