"""Animated illustration of drag edit for the README (not gameplay footage).
Run: python3 assets/make_demo_gif.py   (needs Pillow)"""
import os
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 800, 360
F = "/usr/share/fonts/truetype/inter/Inter-Bold.ttf"
def font(s):
    for p in [F, "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]:
        if os.path.exists(p):
            return ImageFont.truetype(p, s)
    return ImageFont.load_default()
f_big, f_mid, f_small = font(26), font(18), font(14)
grid = [(r, c) for r in range(3) for c in range(3)]
path = [(0, 0), (1, 0), (1, 1), (2, 1), (2, 2)]          # tiles the cursor drags across
cell, gap, gx, gy = 70, 10, 60, 70

def centre(r, c):
    return gx + c * (cell + gap) + cell / 2, gy + r * (cell + gap) + cell / 2

def key(d, x, y, label, down, caption):
    fill, ink = ("#FFFFFF", "#000000") if down else ("#111111", "#FFFFFF")
    d.rounded_rectangle([x, y, x + 64, y + 64], 14, fill=fill, outline="#FFFFFF", width=3)
    d.text((x + 32, y + 33), label, font=f_big, fill=ink, anchor="mm")
    d.text((x + 80, y + 33), caption, font=f_mid, fill="#FFFFFF" if down else "#6B6B6B", anchor="lm")

frames = []
steps = 34
for i in range(steps):
    im = Image.new("RGB", (W, H), "#000000")
    d = ImageDraw.Draw(im)
    d.text((24, 20), "Drag edit", font=f_big, fill="#FFFFFF")
    d.text((178, 28), "illustration", font=f_small, fill="#6B6B6B")
    held = 2 <= i < 28                          # E (and H) held while dragging
    t = max(0, min(1, (i - 4) / 20))            # progress along the path
    seg = t * (len(path) - 1)
    k = min(int(seg), len(path) - 2)
    (r1, c1), (r2, c2) = path[k], path[k + 1]
    a, b = centre(r1, c1), centre(r2, c2)
    f = seg - k
    cx, cy = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
    visited = {path[j] for j in range(len(path)) if j <= seg + 0.5} if held else set()
    done = i >= 28
    for (r, c) in grid:
        x, y = gx + c * (cell + gap), gy + r * (cell + gap)
        on = (r, c) in visited or (done and (r, c) in path)
        d.rounded_rectangle([x, y, x + cell, y + cell], 10, fill="#FFFFFF" if on else "#0E0E0E", outline="#FFFFFF", width=3)
    if held or i < 2:
        pts = [(cx, cy), (cx, cy + 34), (cx + 9, cy + 26), (cx + 15, cy + 39), (cx + 22, cy + 36), (cx + 16, cy + 23), (cx + 28, cy + 23)]
        d.polygon(pts, fill="#FFFFFF", outline="#000000")
    key(d, 390, 80, "E", held, "Edit held by you")
    key(d, 390, 168, "H", held and i >= 3, "Select held by the macro")
    msg = "Hold E and drag across the tiles" if i < 28 else "Let go: Select up first, then Edit = confirmed"
    d.text((390, 280), msg, font=f_small, fill="#B8F5D0" if done else "#9A9A9A")
    frames.append(im)
frames += [frames[-1]] * 10
frames[0].save(os.path.join(HERE, "demo_drag_edit.gif"), save_all=True, append_images=frames[1:], duration=70, loop=0, optimize=True)
print("made demo_drag_edit.gif", os.path.getsize(os.path.join(HERE, "demo_drag_edit.gif")) // 1024, "KB")
