from PIL import Image, ImageDraw
import sys
sheet = Image.open('gameplay/player/player_sheet.png').convert('RGBA')
cols = [8, 9, 10, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35]
names = ['windup', 'slash', 'follow', 'heavy 1', 'heavy 2', 'heavy 3', 'charge', 'spin 1', 'spin 2', 'spin 3', 'spin 4', 'lunge 1', 'lunge 2', 'lunge 3']
Z = 5
W = len(cols) * 32 * Z
H = 3 * 32 * Z + 20
out = Image.new('RGBA', (W + 50, H), (40, 44, 52, 255))
d = ImageDraw.Draw(out)
for r, rn in enumerate(['down', 'up', 'side']):
    d.text((4, 20 + r * 32 * Z + 70), rn, fill=(255, 255, 255, 255))
    for i, c in enumerate(cols):
        fr = sheet.crop((c * 32, r * 32, c * 32 + 32, r * 32 + 32)).resize((32 * Z, 32 * Z), Image.NEAREST)
        bg = Image.new('RGBA', fr.size, (120, 170, 90, 255) if i % 2 == 0 else (105, 155, 80, 255))
        bg.alpha_composite(fr)
        x = 50 + i * 32 * Z
        y = 20 + r * 32 * Z
        out.paste(bg, (x, y))
        # Sword.HAND (16,16) magenta, feet (16,24) cyan
        for (px, py, col) in [(16, 16, (255, 0, 255, 255)), (16, 24, (0, 220, 255, 255))]:
            d.rectangle((x + px * Z, y + py * Z, x + px * Z + Z - 1, y + py * Z + Z - 1), outline=col, width=2)
for i, n in enumerate(names):
    d.text((50 + i * 32 * Z + 4, 4), n, fill=(255, 255, 255, 255))
out.save(sys.argv[1])
print('ok')
