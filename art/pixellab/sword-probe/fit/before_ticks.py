"""The slash as the game shows it today, one picture per 60 Hz tick, rebuilt offline from the
code's own numbers: the hero's frame by PlayerAnimator (windup < 0.18 <= slash < 0.6 <= follow),
the blade by Sword._draw_slash (from HAND (0,-8), length reach*0.65, angle linear over the arc),
drawn at the screen's 3x as the engine does (canvas_items stretch), the hero at 3x nearest."""
from PIL import Image, ImageDraw
import math, sys

S = 3          # screen pixels per art pixel (1920x1080 over 640x360)
Z = 2          # extra enlargement for the picture
sheet = Image.open('gameplay/player/player_sheet.png').convert('RGBA')
out_path = sys.argv[1]
facing_name = sys.argv[2] if len(sys.argv) > 2 else 'right'
FACE = {'right': (0.0, 2, True), 'down': (90.0, 0, False), 'up': (-90.0, 1, False)}
face_deg, row, flip = FACE[facing_name]
TIME = 0.3
TICKS = 18
reach = 28.0
length = reach * 0.65
HAND = (0.0, -8.0)
cell = 48  # art px per panel
panels = []
for t in range(TICKS + 2):
    p = min(t / TICKS, 1.0)
    active = t <= TICKS - 1 or t == TICKS  # the last tick ends it
    col = 8 if p < 0.18 else (10 if p >= 0.6 else 9)
    if t > TICKS:
        col = 0
    img = Image.new('RGBA', (cell * S, cell * S), (112, 164, 84, 255))
    fr = sheet.crop((col * 32, row * 32, col * 32 + 32, row * 32 + 32))
    if flip:
        fr = fr.transpose(Image.FLIP_LEFT_RIGHT)
    fr = fr.resize((32 * S, 32 * S), Image.NEAREST)
    feet = (cell // 2, cell // 2 + 6)
    img.alpha_composite(fr, ((feet[0] - 16) * S, (feet[1] - 24) * S))
    d = ImageDraw.Draw(img)
    if t <= TICKS:
        half = math.radians(60)
        start = math.radians(face_deg) - half
        ang = start + 2 * half * p
        hx, hy = (feet[0] + HAND[0]) * S, (feet[1] + HAND[1]) * S
        ux, uy = math.cos(ang), math.sin(ang)
        # the faint sweep at the reach, round his feet, and the trail
        if p > 0.02:
            bb = [(feet[0] - reach + 1) * S, (feet[1] - reach + 1) * S, (feet[0] + reach - 1) * S, (feet[1] + reach - 1) * S]
            d.arc(bb, math.degrees(start), math.degrees(ang), fill=(255, 255, 255, 120), width=2 * S)
        gx, gy = hx + ux * 3 * S, hy + uy * 3 * S
        tx, ty = hx + ux * length * S, hy + uy * length * S
        d.line([(gx, gy), (tx, ty)], fill=(26, 20, 31, 255), width=3 * S)
        d.line([(gx, gy), (tx, ty)], fill=(214, 168, 107, 255), width=1 * S)
        ax, ay = -uy * 2.5 * S, ux * 2.5 * S
        d.line([(gx - ax, gy - ay), (gx + ax, gy + ay)], fill=(140, 92, 46, 255), width=2 * S)
    img = img.resize((img.width * Z // 2, img.height * Z // 2), Image.NEAREST)
    lab = ImageDraw.Draw(img)
    lab.rectangle([0, 0, 118, 14], fill=(0, 0, 0, 160))
    name = {8: 'windup', 9: 'slash', 10: 'follow', 0: 'idle'}[col]
    lab.text((3, 2), f'tick {t:2d}  {name}', fill=(255, 255, 255, 255))
    panels.append(img)
cols = 10
w, h = panels[0].size
grid = Image.new('RGBA', (cols * (w + 3), ((len(panels) + cols - 1) // cols) * (h + 3)), (30, 30, 36, 255))
for i, pnl in enumerate(panels):
    grid.paste(pnl, ((i % cols) * (w + 3), (i // cols) * (h + 3)))
grid.save(out_path)
print(grid.size)
