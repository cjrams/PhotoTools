"""Generates assets/icon/icon.png and icon_foreground.png (camera glyph).
Run with: python3 tool/make_icon.py  (needs Pillow)."""
from PIL import Image, ImageDraw

S = 4096  # draw large, downsample for smooth edges
OUT = 1024


def glyph(scale=1.0):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    c = S / 2

    def r(x0, y0, x1, y1):  # coordinates relative to centre, in 1024 units
        k = S / 1024 * scale
        return (c + x0 * k, c + y0 * k, c + x1 * k, c + y1 * k)

    body, dark = (245, 247, 252, 255), (24, 32, 64, 255)
    d.rounded_rectangle(r(-300, -170, 300, 210), radius=70 * S / 1024 * scale, fill=body)
    d.rounded_rectangle(r(-110, -250, 110, -150), radius=35 * S / 1024 * scale, fill=body)
    d.rounded_rectangle(r(-250, -215, -170, -150), radius=18 * S / 1024 * scale, fill=body)
    d.ellipse(r(-175, -100, 175, 250), fill=dark)
    d.ellipse(r(-135, -60, 135, 210), fill=(70, 110, 220, 255))
    d.ellipse(r(-95, -20, 95, 170), fill=(18, 26, 56, 255))
    d.ellipse(r(-55, 20, 5, 80), fill=(190, 215, 255, 230))
    d.ellipse(r(190, -120, 250, -60), fill=(255, 140, 60, 255))
    return img


def background():
    img = Image.new("RGBA", (S, S))
    px = img.load()
    top, bot = (58, 64, 160), (16, 22, 60)
    for y in range(S):
        t = y / (S - 1)
        col = tuple(int(top[i] + (bot[i] - top[i]) * t) for i in range(3)) + (255,)
        for x in range(S):
            px[x, y] = col
    return img


bg = background()
full = Image.alpha_composite(bg, glyph(1.0))
full.resize((OUT, OUT), Image.LANCZOS).save("assets/icon/icon.png")
# Adaptive icons keep the glyph inside the central safe zone (~66%).
glyph(0.7).resize((OUT, OUT), Image.LANCZOS).save("assets/icon/icon_foreground.png")
