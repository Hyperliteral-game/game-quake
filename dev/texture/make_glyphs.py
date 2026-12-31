import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from fontTools.ttLib import TTFont

FONT_PATH = "Font.ttf"
OUTPUT_DIR = "quake_glyphs"

BG_COLOR = (159, 91, 83, 255)
FG_COLOR = (235, 235, 235, 255)
OUTLINE_COLOR = (0, 0, 0, 255)

os.makedirs(OUTPUT_DIR, exist_ok=True)
hi_font = ImageFont.truetype(FONT_PATH, 120)

tt = TTFont(FONT_PATH)
supported_cmap = set()
for table in tt["cmap"].tables:
    if table.isUnicode():
        supported_cmap.update(table.cmap.keys())
tt.close()

TARGETS = []
for c in "abcdefghijklmnopqrstuvwxyz":
    TARGETS.append((f"{{charlow_{c}.png", c))
for c in "0123456789":
    TARGETS.append((f"{{char_{c}.png", c))
for c in "abcdefghijklmnopqrstuvwxyz":
    TARGETS.append((f"{{char_{c}.png", c.upper()))

def render_fitted_glyph(filename, ch):
    if ord(ch) not in supported_cmap:
        print(f"Skipped '{ch}' ({filename}): not in {FONT_PATH}")
        return False

    tmp = Image.new("L", (200, 200), 0)
    tmp_draw = ImageDraw.Draw(tmp)
    tmp_draw.text((20, 20), ch, font=hi_font, fill=255)
    
    bbox = tmp.getbbox()
    if not bbox:
        print(f"Skipped '{ch}' ({filename}): empty glyph")
        return False

    glyph_crop = tmp.crop(bbox)

    target_h = 14
    aspect = glyph_crop.width / glyph_crop.height
    
    if ch == "0":
        target_w = 10
        x_pos = 3
    elif ch == "1":
        target_w = 4
        x_pos = 5
    else:
        target_w = max(4, min(12, round(target_h * aspect)))
        x_pos = (16 - target_w) // 2

    resized = glyph_crop.resize((target_w, target_h), Image.Resampling.NEAREST)
    mask = resized.point(lambda p: 255 if p > 110 else 0)

    fg_mask = Image.new("L", (16, 16), 0)
    fg_mask.paste(mask, (x_pos, 1))

    outline_mask = fg_mask.filter(ImageFilter.MaxFilter(3))

    canvas = Image.new("RGBA", (16, 16), BG_COLOR)
    black_layer = Image.new("RGBA", (16, 16), OUTLINE_COLOR)
    white_layer = Image.new("RGBA", (16, 16), FG_COLOR)

    canvas.paste(black_layer, (0, 0), outline_mask)
    canvas.paste(white_layer, (0, 0), fg_mask)

    canvas.save(os.path.join(OUTPUT_DIR, filename))
    return True

created = 0
for filename, ch in TARGETS:
    if render_fitted_glyph(filename, ch):
        created += 1

trans_canvas = Image.new("RGBA", (16, 16), BG_COLOR)
trans_canvas.save(os.path.join(OUTPUT_DIR, "{char_trans.png"))
created += 1

print(f"Done! Generated {created} sprites in '{OUTPUT_DIR}'.")
