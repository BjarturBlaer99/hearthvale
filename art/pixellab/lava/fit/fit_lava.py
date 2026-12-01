# Fits the Ember Hollow's tiles (the lava cavern plan, step 1) into the game:
#   atlas rows 38 and 39 of world/tiles/greybox_tiles.png, the rim row (10) of
#   world/tiles/ground_edges.png, and the palette's "# lava:" colours.
# Run from the project root:  PYTHONPATH=art/pixellab/lava/fit python art/pixellab/lava/fit/fit_lava.py
# Reads LC1 (create_tiles_pro) and LC2 (create_topdown_tileset pro) under art/pixellab/lava/.
import json, random
from PIL import Image
from oklab import to_lab, to_rgb, dist
from lift import lift_dull, FLOOR_LIFT, WALL_LIFT

ROOT = '.'
R = ROOT + '/art/pixellab/lava/'
ATLAS = ROOT + '/world/tiles/greybox_tiles.png'
EDGES = ROOT + '/world/tiles/ground_edges.png'
GPL = ROOT + '/art/palettes/hearthvale.gpl'
ROW_LAVA, ROW_LAVA_DECOR, RIM_ROW = 38, 39, 10
NEW_COLOURS = 14
FAR = 0.035  # OKLab distance past which a colour is "far" from the palette
FAR_BASALT = 0.012  # the basalt's quiet greys are held closer: a near miss splits them into blotches
MERGE = 0.045  # new colours closer than this to one another are one

def tile(i): return Image.open(R + f'LC1/tile_{i}.png').convert('RGBA')
def chroma(lab): return (lab[1] ** 2 + lab[2] ** 2) ** 0.5

# --- The tiles chosen (LC1 counts from 1 in its words; files from 0) ---
lava = tile(0)                                   # 1). glowing molten lava
# 3). dark basalt floor: PixelLab drew each floor tile as a lighter square in a darker frame, which
# laid cell by cell shows a grid. The floor is its plain colour with a quiet grain of its own
# darker colour and of 4).'s grit (the grass's way since phase D), lifted (L7).
def grain_floor():
    plain, dark, darker, grit = (0x4e, 0x43, 0x3a), (0x41, 0x39, 0x33), (0x3c, 0x31, 0x29), (0x5e, 0x52, 0x49)
    out = Image.new('RGBA', (16, 16))
    for y in range(16):
        for x in range(16):
            h = (x * 73856093) ^ (y * 19349663) ^ 0x2f6b
            h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
            roll = (h ^ (h >> 16)) % 100
            c = dark if roll < 11 else darker if roll < 13 else grit if roll < 17 else plain
            out.putpixel((x, y), c + (255,))
    return out
floor = lift_dull(grain_floor(), FLOOR_LIFT)
wall = lift_dull(tile(4), WALL_LIFT)             # 5). a basalt wall from above
face = lift_dull(tile(5), WALL_LIFT)             # 6). its face, glowing at the foot
crust = lift_dull(tile(6), FLOOR_LIFT * 0.7)     # 7). cooled crust, glowing cracks
ladder = lift_dull(tile(7), WALL_LIFT)           # 8). a ladder up a basalt wall

# The lava's other three frames: the first rolled along (4, 4) pixels a frame, a slow churn
# (the water's frames move four pixels a frame; the plan's L6).
def roll(img, dx, dy):
    out = Image.new('RGBA', img.size)
    w, h = img.size
    for y in range(h):
        for x in range(w):
            out.putpixel(((x + dx) % w, (y + dy) % h), img.getpixel((x, y)))
    return out
lava_frames = [roll(lava, 4 * k, 4 * k) for k in range(4)]

# Ash (a decoration): 9)'s pale grey drift, the floor under it taken away.
def cut_ash(img):
    out = Image.new('RGBA', img.size)
    for y in range(16):
        for x in range(16):
            p = img.getpixel((x, y)); lab = to_lab(p)
            if lab[0] > 0.62 and chroma(lab) < 0.04:
                q = to_lab(p)
                out.putpixel((x, y), to_rgb((q[0], q[1], q[2])) + (255,))
    return out
ash = cut_ash(tile(8))

# An ember seam (a decoration over a wall's face): 16)'s glowing vein and the dark at its edges.
def cut_seam(img):
    out = Image.new('RGBA', img.size)
    glowing = set()
    for y in range(16):
        for x in range(16):
            lab = to_lab(img.getpixel((x, y)))
            if chroma(lab) > 0.09 and lab[0] > 0.35:
                glowing.add((x, y))
    for (x, y) in glowing:
        out.putpixel((x, y), img.getpixel((x, y)))
    for (x, y) in glowing:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if 0 <= n[0] < 16 and 0 <= n[1] < 16 and n not in glowing:
                lab = to_lab(img.getpixel(n))
                if lab[0] < 0.3:
                    out.putpixel(n, img.getpixel(n))
    return out
seam = cut_seam(tile(15))

# --- The rim, from LC2's corner tiles ---
meta = json.load(open(R + 'LC2/metadata.json'))
sheet = Image.open(R + 'LC2/sheet.png').convert('RGBA')
wang = {}
for t in meta['tileset_data']['tiles']:
    c = t['corners']; b = t['bounding_box']
    key = ''.join('U' if c[k] == 'upper' else 'L' for k in ('NW', 'NE', 'SW', 'SE'))
    wang[key] = sheet.crop((b['x'], b['y'], b['x'] + 16, b['y'] + 16))

def kind(p):
    lab = to_lab(p)
    if chroma(lab) < 0.035 and lab[0] >= 0.12:
        return 'floor'
    if lab[0] >= 0.48 and chroma(lab) >= 0.15:
        return 'lava'
    return 'rim'

def line_kind(pixels):
    kinds = [kind(p) for p in pixels]
    for k in ('floor', 'lava'):
        if kinds.count(k) >= 0.6 * len(kinds):
            return k
    return 'rim'

# Each side's strip: the rows (or columns) of rim between the floor and the lava, moved so the
# rim begins at the lava cell's edge on the land's side.
def strip(side):
    key = {'N': 'UULL', 'S': 'LLUU', 'W': 'ULUL', 'E': 'LULU'}[side]
    img = wang[key]
    lines = []
    for i in range(16):
        if side in 'NS':
            px = [img.getpixel((x, i)) for x in range(16)]
        else:
            px = [img.getpixel((i, y)) for y in range(16)]
        lines.append(line_kind(px))
    rims = [i for i, k in enumerate(lines) if k == 'rim']
    out = Image.new('RGBA', (16, 16))
    if side in 'NW':
        start = rims[0]; depth = rims[-1] - rims[0] + 1
        offset = -start
    else:
        end = rims[-1]; depth = rims[-1] - rims[0] + 1
        offset = 15 - end
    for i in rims:
        for j in range(16):
            src = (j, i) if side in 'NS' else (i, j)
            dst = (j, i + offset) if side in 'NS' else (i + offset, j)
            out.putpixel(dst, img.getpixel(src))
    return out, offset, depth

strips = {s: strip(s) for s in 'NESW'}
# LC2 draws the south rim one row deep: it is the north rim's three rows mirrored, so the dark
# rock lies against the land and the glowing edge against the lava on every side (by hand).
_north, _offset, _depth = strips['N']
strips['S'] = (_north.transpose(Image.Transpose.FLIP_TOP_BOTTOM), strips['S'][1], _depth)  # the corners keep LC2's own shift
SIDE_BITS = {'N': 1, 'E': 2, 'S': 4, 'W': 8}

def side_piece(bits):
    out = Image.new('RGBA', (16, 16))
    for s in 'NESW':
        if bits & SIDE_BITS[s]:
            out.alpha_composite(strips[s][0])
    return out

# A corner piece: the tile whose one corner is floor, its rim kept, moved out toward that corner
# by the strips' own offsets (so its rim meets the sides' rims), clipped to the cell.
CORNERS = [('NE', 'LULL', 'N', 'E'), ('SE', 'LLLU', 'S', 'E'), ('SW', 'LLUL', 'S', 'W'), ('NW', 'ULLL', 'N', 'W')]
def corner_piece(key, vs, hs):
    img = wang[key]
    dy = strips[vs][1]; dx = strips[hs][1]
    out = Image.new('RGBA', (16, 16))
    for y in range(16):
        for x in range(16):
            p = img.getpixel((x, y))
            if kind(p) != 'rim':
                continue
            # only the corner's own quadrant
            if (hs == 'E') != (x >= 8) or (vs == 'S') != (y >= 8):
                continue
            nx, ny = x + dx, y + dy
            if 0 <= nx < 16 and 0 <= ny < 16:
                out.putpixel((nx, ny), p)
    return out

# LC2's corner tiles keep their rim about the middle of the tile, too far in to move out to the
# cell's corner whole: each corner piece is made from the sides' rim (by script), an arc of it
# round the corner, each pixel the north rim's at its distance from the corner pixel.
def corner_from_sides(corner):
    north = strips['N'][0]; depth = strips['N'][2]
    out = Image.new('RGBA', (16, 16))
    cx = 15 if 'E' in corner else 0
    cy = 15 if 'S' in corner else 0
    for y in range(16):
        for x in range(16):
            d = int(((x - cx) ** 2 + (y - cy) ** 2) ** 0.5)
            if d < depth:
                out.putpixel((x, y), north.getpixel((x, d)))
    return out

rim_pieces = [side_piece(bits) for bits in range(1, 16)] + [corner_from_sides(c) for c, _, _, _ in CORNERS]

# --- The palette ---
lines = open(GPL, encoding='utf-8').read().split('\n')
palette = []
for line in lines:
    parts = line.split()
    if len(parts) >= 3 and all(s.isdigit() for s in parts[:3]):
        palette.append(tuple(int(s) for s in parts[:3]))
assert len(palette) >= 175, len(palette)
master = palette[:175] if not any(l.startswith('# lava:') for l in lines) else palette
pictures = lava_frames + [floor, wall, face, crust, ladder, ash, seam] + rim_pieces
basalt = [floor, wall, face, ladder]
pixels = []
for img in pictures:
    limit = FAR_BASALT if img in basalt else FAR
    for p in img.getdata():
        if p[3] > 0:
            pixels.append((p[:3], limit))
master_lab = [to_lab(c) for c in master]
def nearest(lab, labs): return min(range(len(labs)), key=lambda i: dist(lab, labs[i]))
far = [to_lab(p) for p, limit in pixels if min(dist(to_lab(p), m) for m in master_lab) > limit]
print('pixels', len(pixels), 'far', len(far), 'distinct far', len(set(far)))
added = []
if not any(l.startswith('# lava:') for l in lines):
    random.seed(10)
    distinct = sorted(set(far))
    centres = random.sample(distinct, min(NEW_COLOURS, len(distinct)))
    for _ in range(30):
        groups = [[] for _ in centres]
        for lab in far:
            groups[nearest(lab, centres)].append(lab)
        centres = [tuple(sum(v[i] for v in g) / len(g) for i in range(3)) if g else centres[k] for k, g in enumerate(groups)]
    # Weight by how many pixels each holds, then merge centres closer than MERGE.
    counts = [0] * len(centres)
    for lab in far:
        counts[nearest(lab, centres)] += 1
    kept = []
    for k in sorted(range(len(centres)), key=lambda k: -counts[k]):
        if counts[k] and all(dist(centres[k], c) > MERGE for c in kept):
            kept.append(centres[k])
    added = [to_rgb(c) for c in kept]
    added = sorted(set(added), key=lambda c: to_lab(c)[0])
    with open(GPL, 'a', encoding='utf-8', newline='\n') as f:
        f.write('# lava: %d colours added for the Ember Hollow (lava-cavern-plan, step 1, 2026-12-01), from the %d its tiles draw far from the 175 above\n' % (len(added), len(set(far))))
        for c in added:
            f.write('%3d %3d %3d\t%02x%02x%02x\n' % (c + c))
    master = master + added
    master_lab = [to_lab(c) for c in master]
print('palette', len(master), 'added', added)

def onto(img):
    out = img.copy(); worst = 0.0
    data = []
    cache = {}
    for p in img.getdata():
        if p[3] == 0:
            data.append((0, 0, 0, 0)); continue
        if p[:3] not in cache:
            lab = to_lab(p); i = nearest(lab, master_lab)
            cache[p[:3]] = (master[i], dist(lab, master_lab[i]))
        c, d = cache[p[:3]]; worst = max(worst, d)
        data.append(c + (255,))
    out.putdata(data)
    return out, worst

# --- Into the atlas ---
atlas = Image.open(ATLAS).convert('RGBA')
if atlas.height < (ROW_LAVA_DECOR + 1) * 16:
    grown = Image.new('RGBA', (atlas.width, (ROW_LAVA_DECOR + 1) * 16))
    grown.paste(atlas, (0, 0)); atlas = grown
row38 = lava_frames + [floor, floor, wall, face]
row39 = [crust, ladder, ash, seam]
worst = 0.0
for col, img in enumerate(row38):
    fitted, w = onto(img); worst = max(worst, w)
    atlas.paste(Image.new('RGBA', (16, 16)), (col * 16, ROW_LAVA * 16))
    atlas.paste(fitted, (col * 16, ROW_LAVA * 16))
for col, img in enumerate(row39):
    fitted, w = onto(img); worst = max(worst, w)
    atlas.paste(Image.new('RGBA', (16, 16)), (col * 16, ROW_LAVA_DECOR * 16))
    atlas.paste(fitted, (col * 16, ROW_LAVA_DECOR * 16))
atlas.save(ATLAS)

edges = Image.open(EDGES).convert('RGBA')
if edges.height < (RIM_ROW + 1) * 16:
    grown = Image.new('RGBA', (edges.width, (RIM_ROW + 1) * 16))
    grown.paste(edges, (0, 0)); edges = grown
for col, img in enumerate(rim_pieces):
    fitted, w = onto(img); worst = max(worst, w)
    edges.paste(Image.new('RGBA', (16, 16)), (col * 16, RIM_ROW * 16))
    edges.paste(fitted, (col * 16, RIM_ROW * 16))
edges.save(EDGES)
print('rim depths', {s: strips[s][2] for s in strips}, 'offsets', {s: strips[s][1] for s in strips})
print('worst distance onto the palette', round(worst, 4))
