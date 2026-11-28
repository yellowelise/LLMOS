"""Composizione della testata nelle risoluzioni usate da GRUB e ISOLINUX."""
from pathlib import Path
import sys
from PIL import Image, ImageDraw, ImageFont

src, output, width, height = sys.argv[1:]
w, h = int(width), int(height)
im = Image.open(src).convert("RGB").resize((w, h), Image.Resampling.LANCZOS)
draw = ImageDraw.Draw(im)
fontdir = Path("/usr/share/fonts/truetype/dejavu")


def font(name, scale):
    return ImageFont.truetype(str(fontdir / name), round(h * scale))


x, y = round(w * .07), round(h * .17)
draw.rectangle((x, y, x + round(w * .045), y + max(2, h // 240)), fill="#37e9f5")
draw.text((x, y + h * .026), "L L M O S", font=font("DejaVuSans-Bold.ttf", .084), fill="#e7f6f8")
draw.text((x + 2, y + h * .157), "CONSOLE DI INFERENZA", font=font("DejaVuSansMono.ttf", .023), fill="#61d5dd")
if w == 640:
    im = im.quantize(colors=240)
im.save(output)
