# The Cragboar's strip (docs/progress/quarry-charger-plan.md, step 2): cuts the 13 frames out of
# PixelLab's character 641555f8-... (rotations and animations under ../641555f8-.../Idle/), takes
# off the specks the animations threw round it, stands each on the pivot (16, 23) of a 32x24 frame,
# brings every pixel onto the master palette by the nearest colour in OKLab and adds the white
# flash row. Run from the project root:
#   python art/pixellab/quarry-charger/fit/fit_cragboar.py [vivid] [out.png]
# "vivid" passes each colour through the vibrant plan's remap first (vivid.py) before the nearest.
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from oklab import to_lab, dist  # noqa: E402

SRC = "art/pixellab/quarry-charger/641555f8-7074-4232-864c-3b19e76c8e61/Idle"
PALETTE = "art/palettes/hearthvale.gpl"
OUT = "gameplay/art/cragboar.png"
FRAME = (32, 24)
FEET_ROW = 23
# The rotations are 32x32 canvases; an animation's canvas is wider by its margin all round (40: 4,
# 44: 6), so a pixel's column there less the margin is its column on the rotation.
FRAMES = [
    ("front", "rotations/south.png"),
    ("front_step", "animations/rush/south/frame_003.png"),
    ("front_windup", "animations/windup/south/frame_001.png"),
    ("front_rush", "animations/rush/south/frame_002.png"),
    ("back", "rotations/north.png"),
    ("back_step", "animations/windup/north/frame_000.png"),
    ("back_windup", "animations/windup/north/frame_003.png"),
    ("back_rush", "animations/rush/north/frame_000.png"),
    ("side", "rotations/west.png"),
    ("side_step", "animations/walk/west/frame_001.png"),
    ("side_windup", "animations/windup/west/frame_001.png"),
    ("side_rush", "animations/rush/west/frame_001.png"),
    ("dazed", "animations/dazed/south/frame_001.png"),
]


# Hand edits (named in art/pixellab/prompts.md): pixels taken off a frame, in the frame's own
# pixels after it is stood on its pivot. The rush's white dust left two pixels on its outline.
TAKE_OFF = {
    "side_rush": [(24, 6), (24, 7)],
}


def read_gpl(path):
    out = []
    for line in open(path, encoding="utf-8"):
        parts = line.split()
        if len(parts) >= 3 and all(p.isdigit() for p in parts[:3]):
            out.append(tuple(int(p) for p in parts[:3]))
    return out


def body_only(image):
    """The largest 8-connected group of opaque pixels: the beast, without the specks round it."""
    w, h = image.size
    px = image.load()
    seen = set()
    best = []
    for y in range(h):
        for x in range(w):
            if px[x, y][3] < 128 or (x, y) in seen:
                continue
            group, todo = [], [(x, y)]
            seen.add((x, y))
            while todo:
                cx, cy = todo.pop()
                group.append((cx, cy))
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        nx, ny = cx + dx, cy + dy
                        if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen and px[nx, ny][3] >= 128:
                            seen.add((nx, ny))
                            todo.append((nx, ny))
            if len(group) > len(best):
                best = group
    out = Image.new("RGBA", image.size, (0, 0, 0, 0))
    for x, y in best:
        r, g, b, _ = px[x, y]
        out.putpixel((x, y), (r, g, b, 255))
    return out, sum(1 for y in range(h) for x in range(w) if px[x, y][3] >= 128) - len(best)


def main():
    use_vivid = "vivid" in sys.argv[1:]
    outs = [a for a in sys.argv[1:] if a.endswith(".png")]
    out_path = outs[0] if outs else OUT
    if use_vivid:
        from vivid import vivid
    palette = read_gpl(PALETTE)
    labs = [to_lab(c) for c in palette]
    cache = {}
    worst = 0.0

    def nearest(rgb):
        nonlocal worst
        if rgb not in cache:
            source = vivid(rgb) if use_vivid else rgb
            lab = to_lab(source)
            k = min(range(len(palette)), key=lambda i: dist(lab, labs[i]))
            cache[rgb] = palette[k]
            worst = max(worst, dist(lab, labs[k]))
        return cache[rgb]

    strip = Image.new("RGBA", (FRAME[0] * len(FRAMES), FRAME[1] * 2), (0, 0, 0, 0))
    for index, (name, path) in enumerate(FRAMES):
        raw = Image.open(os.path.join(SRC, path)).convert("RGBA")
        margin = (raw.width - 32) // 2
        body, specks = body_only(raw)
        box = body.getbbox()
        dx = -margin
        dy = FEET_ROW - (box[3] - 1)
        left, right = box[0] + dx, box[2] - 1 + dx
        assert 0 <= left and right < FRAME[0], (name, left, right)
        assert box[1] + dy >= 0, (name, "too tall", box[3] - box[1])
        for y in range(box[1], box[3]):
            for x in range(box[0], box[2]):
                r, g, b, a = body.getpixel((x, y))
                if a == 0:
                    continue
                at = (index * FRAME[0] + x + dx, y + dy)
                strip.putpixel(at, nearest((r, g, b)) + (255,))
                strip.putpixel((at[0], at[1] + FRAME[1]), (255, 255, 255, 255))
        for x, y in TAKE_OFF.get(name, []):
            strip.putpixel((index * FRAME[0] + x, y), (0, 0, 0, 0))
            strip.putpixel((index * FRAME[0] + x, y + FRAME[1]), (0, 0, 0, 0))
        print("%-13s %-42s %2dx%-2d specks %d" % (name, path, box[2] - box[0], box[3] - box[1], specks))
    strip.save(out_path)
    print("worst colour distance %.3f; %d colours; saved %s" % (worst, len(set(cache.values())), out_path))


main()
