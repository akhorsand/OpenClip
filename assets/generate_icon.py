#!/usr/bin/env python3
"""Generates the OpenClip app icon: a macOS-style rounded square showing
text lines with one highlighted, and a floating action bar above it.
Original artwork drawn programmatically. Outputs icon.png (1024px) and
OpenClip.icns."""

from PIL import Image, ImageDraw
import icnsutil
import os

S = 1024
img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(img)

# --- Background: rounded square with vertical indigo gradient ---
top = (72, 84, 216)      # indigo
bottom = (38, 42, 120)   # deep navy
grad = Image.new("RGBA", (S, S))
gd = ImageDraw.Draw(grad)
for y in range(S):
    t = y / (S - 1)
    r = int(top[0] + (bottom[0] - top[0]) * t)
    g = int(top[1] + (bottom[1] - top[1]) * t)
    b = int(top[2] + (bottom[2] - top[2]) * t)
    gd.line([(0, y), (S, y)], fill=(r, g, b, 255))

mask = Image.new("L", (S, S), 0)
md = ImageDraw.Draw(mask)
md.rounded_rectangle([64, 64, S - 64, S - 64], radius=200, fill=255)
img.paste(grad, (0, 0), mask)
d = ImageDraw.Draw(img)

# --- Text lines (bottom half) ---
line_h = 44
lx0, lx1 = 220, S - 220
line_color = (255, 255, 255, 90)

# line above highlight
d.rounded_rectangle([lx0, 560, lx1, 560 + line_h], radius=line_h // 2, fill=line_color)

# highlighted line: accent selection block behind a brighter line
hl_y = 660
d.rounded_rectangle([lx0 - 24, hl_y - 18, lx1 + 24, hl_y + line_h + 18],
                    radius=(line_h + 36) // 2, fill=(255, 200, 60, 235))
d.rounded_rectangle([lx0, hl_y, lx1, hl_y + line_h],
                    radius=line_h // 2, fill=(60, 50, 20, 255))

# line below highlight (shorter)
d.rounded_rectangle([lx0, 760, lx1 - 260, 760 + line_h], radius=line_h // 2, fill=line_color)

# --- Popup bar (top half), with pointer to the highlighted line ---
bar_w, bar_h = 560, 190
bx0 = (S - bar_w) // 2
by0 = 280
# soft shadow
sh = Image.new("RGBA", (S, S), (0, 0, 0, 0))
sd = ImageDraw.Draw(sh)
sd.rounded_rectangle([bx0 - 8, by0 + 10, bx0 + bar_w + 8, by0 + bar_h + 26],
                     radius=70, fill=(0, 0, 0, 90))
img = Image.alpha_composite(img, sh)
d = ImageDraw.Draw(img)

d.rounded_rectangle([bx0, by0, bx0 + bar_w, by0 + bar_h], radius=64,
                    fill=(250, 250, 252, 255))
# pointer triangle
cx = S // 2
d.polygon([(cx - 46, by0 + bar_h - 4), (cx + 46, by0 + bar_h - 4),
           (cx, by0 + bar_h + 60)], fill=(250, 250, 252, 255))

# three action "buttons" inside the bar
btn = 96
gap = (bar_w - 3 * btn) // 4
by = by0 + (bar_h - btn) // 2
colors = [(72, 84, 216, 255), (255, 170, 40, 255), (40, 180, 130, 255)]
for i, c in enumerate(colors):
    x = bx0 + gap + i * (btn + gap)
    d.rounded_rectangle([x, by, x + btn, by + btn], radius=28, fill=c)

out_dir = os.path.dirname(os.path.abspath(__file__))
png_path = os.path.join(out_dir, "icon.png")
img.save(png_path)

# --- Build .icns ---
sizes = [(16, "16x16.png"), (32, "32x32.png"), (64, "32x32@2x.png"),
         (128, "128x128.png"), (256, "256x256.png"), (512, "512x512.png"),
         (1024, "512x512@2x.png")]
icns = icnsutil.IcnsFile()
tmp = []
for s, name in sizes:
    p = os.path.join(out_dir, name)
    img.resize((s, s), Image.LANCZOS).save(p)
    tmp.append(p)
    icns.add_media(file=p)
icns.write(os.path.join(out_dir, "OpenClip.icns"))
for p in tmp:
    os.remove(p)

print("wrote icon.png and OpenClip.icns")
