# The lava cavern plan's step 2 (2026-12-02): fits PixelLab's E1 candidates and the Ember tools
# into the game's sheets. Run from the project root:
#   PYTHONPATH=art/pixellab/lava/fit python art/pixellab/ember/fit/fit_ember.py
# It appends to items.png (five icons), rocks.png (one rock) and held_tools.png (18 frames), each
# with its white flash row, and refuses to run twice (it checks the sheets' widths first).
# Every colour it writes is one of the master palette's (art/palettes/hearthvale.gpl).
import sys
from PIL import Image
from oklab import to_lab, dist

ROOT = '.'
E1 = ROOT + '/art/pixellab/ember/E1/frame_%d.png'
GPL = ROOT + '/art/palettes/hearthvale.gpl'
ITEMS = ROOT + '/gameplay/art/items.png'
ROCKS = ROOT + '/gameplay/art/rocks.png'
HELD = ROOT + '/gameplay/art/held_tools.png'
# The picks (E1's candidates).
ORE, BAR, ROCK = 3, 4, 8
# What the sheets hold before this step (frames).
ITEMS_BEFORE, ROCKS_BEFORE, HELD_BEFORE = 81, 11, 75
# The plain tools' frames in held_tools.png and their icons in items.png, in the sheet's order.
FACINGS = ['down', 'up', 'side']
TOOLS = [('hoe', ['raise', 'strike']), ('pickaxe', ['raise', 'strike']), ('watering_can', ['pour', 'dip'])]

palette = []
for line in open(GPL, encoding='utf-8').read().splitlines():
    parts = line.split()
    if len(parts) >= 3 and all(p.isdigit() for p in parts[:3]):
        palette.append(tuple(int(p) for p in parts[:3]))
labs = [to_lab(c) for c in palette]


def nearest(rgb):
    lab = to_lab(rgb)
    k = min(range(len(labs)), key=lambda i: dist(lab, labs[i]))
    return palette[k], dist(lab, labs[k])


worst = [0.0]


def onto(img):
    """Every pixel to the master palette's nearest colour in OKLab; alpha whole or none."""
    out = Image.new('RGBA', img.size, (0, 0, 0, 0))
    cache = {}
    for y in range(img.height):
        for x in range(img.width):
            p = img.getpixel((x, y))
            if p[3] < 128:
                continue
            if p[:3] not in cache:
                cache[p[:3]], d = nearest(p[:3])
                worst[0] = max(worst[0], d)
            out.putpixel((x, y), cache[p[:3]] + (255,))
    return out


# The ember metal: PixelLab's own ember tools (E1's 14 to 19) are dark crimson, red and orange,
# with a yellow-orange glint. Each grey of the plain tool's metal goes to one of these by its
# lightness, as the copper and iron tools are the plain ones with the grey in their metal's colours.
EMBER_RAMP = [  # (the plain grey's OKLab lightness below this, the ember colour it becomes)
    (0.49, (94, 10, 2)),
    (0.55, (116, 10, 2)),
    (0.63, (170, 4, 2)),
    (0.72, (190, 20, 10)),
    (0.79, (206, 47, 9)),
    (0.90, (253, 97, 3)),
    (9.00, (249, 142, 28)),
]
ramp = [(limit, nearest(rgb)[0]) for limit, rgb in EMBER_RAMP]


def ember_of(rgb):
    lightness = to_lab(rgb)[0]
    for limit, colour in ramp:
        if lightness < limit:
            return colour
    return ramp[-1][1]


def recolour(plain, copper):
    """The plain picture with each pixel the copper one changed (its metal) taken to ember."""
    out = plain.copy()
    for y in range(plain.height):
        for x in range(plain.width):
            a, b = plain.getpixel((x, y)), copper.getpixel((x, y))
            if a != b and a[3] > 0:
                out.putpixel((x, y), ember_of(a[:3]) + (255,))
    return out


def flash(img):
    out = Image.new('RGBA', img.size, (0, 0, 0, 0))
    for y in range(img.height):
        for x in range(img.width):
            if img.getpixel((x, y))[3] > 0:
                out.putpixel((x, y), (255, 255, 255, 255))
    return out


def append(path, before, width, frames):
    sheet = Image.open(path).convert('RGBA')
    height = sheet.height // 2
    if sheet.width != before * width:
        sys.exit('%s is %d wide, not %d: already fitted?' % (path, sheet.width, before * width))
    out = Image.new('RGBA', (sheet.width + len(frames) * width, sheet.height), (0, 0, 0, 0))
    out.paste(sheet, (0, 0))
    for k, frame in enumerate(frames):
        x = sheet.width + k * width
        out.paste(frame, (x, 0))
        out.paste(flash(frame), (x, height))
    out.save(path)


def e1(index):
    return Image.open(E1 % index).convert('RGBA')


def strip_frame(sheet, index, width):
    return sheet.crop((index * width, 0, index * width + width, sheet.height // 2))


items = Image.open(ITEMS).convert('RGBA')
held = Image.open(HELD).convert('RGBA')
icon_names = ['sword', 'bow', 'arrows', 'bomb', 'bomb_dim', 'key', 'coin', 'heart', 'heart_container', 'heart_piece', 'gem', 'shuttle', 'lantern', 'iron_sword', 'berries', 'mushroom', 'bread', 'blossom', 'tea', 'hoe', 'watering_can', 'water', 'turnip', 'carrot', 'wheat', 'potato', 'pumpkin', 'turnip_seeds', 'carrot_seeds', 'wheat_seeds', 'potato_seeds', 'pumpkin_seeds', 'roast_turnip', 'soup', 'stew', 'pie', 'jam', 'cake', 'shepherds_pie', 'cattail_root', 'marsh_berries', 'bog_mushroom', 'marsh_stew', 'wisp_ember', 'ember_tea', 'pickaxe', 'stone', 'copper_ore', 'coal', 'iron_ore', 'gold_ore', 'crystal', 'wood', 'copper_bar', 'iron_bar', 'gold_bar', 'sprinkler', 'miners_lantern', 'copper_pickaxe', 'iron_pickaxe', 'copper_hoe', 'iron_hoe', 'copper_watering_can', 'iron_watering_can']


def icon(name):
    return strip_frame(items, icon_names.index(name), 16)


# The icons: Ember Ore, the Ember Bar, then the Pickaxe, the Hoe and the Can (ItemIcons.FRAMES).
icons = [onto(e1(ORE)), onto(e1(BAR))]
for tool in ['pickaxe', 'hoe', 'watering_can']:
    icons.append(recolour(icon(tool), icon('copper_' + tool)))

# The rock (Rock.FRAMES' "ember_ore", after the great boulder).
rock = onto(e1(ROCK))

# The tools in his hands: HeldTools.frame_names()' order, "ember_<tool>_<facing>_<pose>".
held_names = []
for tool, poses in TOOLS:
    for facing in FACINGS:
        for pose in poses:
            held_names.append('%s_%s_%s' % (tool, facing, pose))
# Where the plain and copper frames stand (the sheet's first 21 are the plain tools and the
# sprinkler; the copper ones follow).
plain_order = held_names + ['sprinkler_down_reach', 'sprinkler_up_reach', 'sprinkler_side_reach']
frames = []
for name in held_names:
    plain = strip_frame(held, plain_order.index(name), 40)
    copper = strip_frame(held, len(plain_order) + held_names.index(name), 40)
    frames.append(recolour(plain, copper))

append(ITEMS, ITEMS_BEFORE, 16, icons)
append(ROCKS, ROCKS_BEFORE, 16, [rock])
append(HELD, HELD_BEFORE, 40, frames)
print('fitted: 5 icons, 1 rock, 18 held frames; worst distance to the palette %.3f' % worst[0])
print('ember ramp:', [c for _, c in ramp])
