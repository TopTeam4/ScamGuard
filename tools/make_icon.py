"""Draws the ScamGuard AI app icon (shield + check + AI spark) with Pillow."""
import sys
from PIL import Image, ImageDraw, ImageFilter

OUT = sys.argv[1]
S = 1024


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def gradient(size, c1, c2):
    img = Image.new("RGB", (size, size))
    d = ImageDraw.Draw(img)
    for y in range(size):
        d.line([(0, y), (size, y)], fill=lerp(c1, c2, y / size))
    return img


def shield_mask(size, scale=1.0, cx=None, cy=None):
    cx = cx or size / 2
    cy = cy or size / 2
    w, h = 560 * scale, 640 * scale
    top = cy - h / 2
    m = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(m)
    pts = []
    import math
    # top edge with gentle curve, sides, and pointed bottom
    for i in range(0, 101):
        t = i / 100
        x = cx - w / 2 + w * t
        y = top + 40 * scale * (1 - math.sin(math.pi * t)) + 10 * scale
        pts.append((x, y))
    for i in range(0, 101):
        t = i / 100
        x = cx + w / 2 - (w / 2) * (t ** 1.6)
        y = top + 0.42 * h + (h * 0.58) * math.sin(t * math.pi / 2)
        pts.append((x, y))
    for i in range(100, -1, -1):
        t = i / 100
        x = cx - w / 2 + (w / 2) * (t ** 1.6)
        y = top + 0.42 * h + (h * 0.58) * math.sin(t * math.pi / 2)
        pts.append((x, y))
    d.polygon(pts, fill=255)
    return m


def draw_icon(transparent_bg=False, scale=1.0):
    if transparent_bg:
        base = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    else:
        base = gradient(S, (11, 31, 75), (30, 64, 175)).convert("RGBA")
        glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(glow).ellipse([180, 120, 844, 784], fill=(6, 182, 212, 90))
        base = Image.alpha_composite(base, glow.filter(ImageFilter.GaussianBlur(120)))
    # shadow
    sh = shield_mask(S, scale, S / 2, S / 2 + 18)
    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 110))
    base.paste(shadow, (0, 0), sh.filter(ImageFilter.GaussianBlur(22)))
    # shield body (white -> light cyan)
    m = shield_mask(S, scale)
    body = gradient(S, (255, 255, 255), (207, 250, 254)).convert("RGBA")
    base.paste(body, (0, 0), m)
    # inner shield (brand blue)
    inner = shield_mask(S, scale * 0.82, S / 2, S / 2 + 6 * scale)
    blue = gradient(S, (37, 99, 235), (14, 116, 144)).convert("RGBA")
    base.paste(blue, (0, 0), inner)
    # check mark
    d = ImageDraw.Draw(base)
    c = S / 2
    pts = [(c - 150 * scale, c + 10 * scale), (c - 45 * scale, c + 115 * scale), (c + 165 * scale, c - 110 * scale)]
    d.line(pts, fill=(255, 255, 255, 255), width=int(78 * scale), joint="curve")
    for p in (pts[0], pts[2]):
        r = 39 * scale
        d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=(255, 255, 255, 255))
    # AI spark (4-point star) top-right
    sx, sy, r = c + 250 * scale, c - 270 * scale, 70 * scale
    star = [(sx, sy - r), (sx + r * 0.28, sy - r * 0.28), (sx + r, sy), (sx + r * 0.28, sy + r * 0.28),
            (sx, sy + r), (sx - r * 0.28, sy + r * 0.28), (sx - r, sy), (sx - r * 0.28, sy - r * 0.28)]
    d.polygon(star, fill=(34, 211, 238, 255))
    return base


icon = draw_icon()
icon.convert("RGB").save(f"{OUT}/app_icon.png")
fg = draw_icon(transparent_bg=True, scale=0.62)
fg.save(f"{OUT}/app_icon_foreground.png")
icon.resize((512, 512), Image.LANCZOS).convert("RGB").save(f"{OUT}/app_icon_512.png")
print("icons written")
