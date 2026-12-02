from PIL import Image
import base64, io, json, sys
out_dir = sys.argv[1]
items = Image.open('gameplay/art/items.png').convert('RGBA')
sheet = Image.open('gameplay/player/player_sheet.png').convert('RGBA')
pics = {}
for name, idx in [('sword_icon', 0), ('iron_sword_icon', 13)]:
    ic = items.crop((idx * 16, 0, idx * 16 + 16, 16))
    pad = Image.new('RGBA', (24, 24), (0, 0, 0, 0))
    pad.paste(ic, (4, 4))
    pics[name] = pad
for name, col, row in [('cat_south', 0, 0), ('cat_side_slash', 9, 2)]:
    fr = sheet.crop((col * 32 + 4, row * 32 + 1, col * 32 + 28, row * 32 + 25))
    pics[name] = fr
b64 = {}
for name, im in pics.items():
    im.save(f'{out_dir}/{name}.png')
    buf = io.BytesIO()
    im.save(buf, 'PNG')
    b64[name] = base64.b64encode(buf.getvalue()).decode()
json.dump(b64, open(f'{out_dir}/style_b64.json', 'w'))
print({k: len(v) for k, v in b64.items()})
