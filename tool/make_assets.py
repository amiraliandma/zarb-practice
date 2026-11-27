"""Generates app icon images and sound effects.

Run:  python tool/make_assets.py   (needs Pillow)
"""
import math
import pathlib
import struct
import wave

from PIL import Image, ImageDraw, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parent.parent
ICON_DIR = ROOT / "assets" / "icon"
SOUND_DIR = ROOT / "assets" / "sounds"
STORE_DIR = ROOT / "store"

TOP = (124, 140, 255)
BOTTOM = (78, 58, 220)


# ---------------------------------------------------------------- icon
def gradient(size):
    img = Image.new("RGBA", (size, size))
    d = ImageDraw.Draw(img)
    for y in range(size):
        t = y / (size - 1)
        c = tuple(int(TOP[i] + (BOTTOM[i] - TOP[i]) * t) for i in range(3))
        d.line([(0, y), (size, y)], fill=c + (255,))
    return img


def draw_x(d, cx, cy, half, width, fill):
    r = width / 2
    for x0, y0, x1, y1 in (
        (cx - half, cy - half, cx + half, cy + half),
        (cx - half, cy + half, cx + half, cy - half),
    ):
        d.line([(x0, y0), (x1, y1)], fill=fill, width=int(width))
        for x, y in ((x0, y0), (x1, y1)):
            d.ellipse([x - r, y - r, x + r, y + r], fill=fill)


def star(d, cx, cy, r, fill):
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.45
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    d.polygon(pts, fill=fill)


def art(size, scale):
    """Transparent image with a white × and colourful stars."""
    b = size * 4  # supersampling
    c = b / 2
    half = b * 0.22 * scale
    w = b * 0.13 * scale
    img = Image.new("RGBA", (b, b), (0, 0, 0, 0))

    shadow = Image.new("RGBA", (b, b), (0, 0, 0, 0))
    draw_x(ImageDraw.Draw(shadow), c, c + b * 0.02 * scale, half, w, (20, 10, 80, 110))
    img.alpha_composite(shadow.filter(ImageFilter.GaussianBlur(b * 0.012)))

    d = ImageDraw.Draw(img)
    draw_x(d, c, c, half, w, (255, 255, 255, 255))
    star(d, c + b * 0.30 * scale, c - b * 0.30 * scale, b * 0.075 * scale, (255, 214, 64, 255))
    star(d, c - b * 0.31 * scale, c + b * 0.29 * scale, b * 0.05 * scale, (255, 138, 101, 255))
    star(d, c - b * 0.29 * scale, c - b * 0.27 * scale, b * 0.035 * scale, (129, 230, 160, 255))
    return img.resize((size, size), Image.LANCZOS)


def rounded(img, radius_frac=0.22):
    size = img.size[0]
    mask = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, size * 4 - 1, size * 4 - 1], radius=int(size * 4 * radius_frac), fill=255
    )
    mask = mask.resize((size, size), Image.LANCZOS)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(img, (0, 0), mask)
    return out


def make_icons():
    ICON_DIR.mkdir(parents=True, exist_ok=True)
    STORE_DIR.mkdir(parents=True, exist_ok=True)
    s = 1024

    full = gradient(s)
    full.alpha_composite(art(s, 1.0))
    rounded(full).save(ICON_DIR / "icon.png")  # legacy launcher icon
    full.convert("RGB").resize((512, 512), Image.LANCZOS).save(STORE_DIR / "icon-512.png")

    gradient(s).save(ICON_DIR / "icon_bg.png")  # adaptive background
    art(s, 0.62).save(ICON_DIR / "icon_fg.png")  # adaptive foreground (safe zone)


# ---------------------------------------------------------------- sounds
SR = 22050


def synth(notes, vol, kind="bell"):
    frames = bytearray()
    for freqs, dur in notes:
        n = int(SR * dur)
        for i in range(n):
            t = i / SR
            env = min(1.0, i / (SR * 0.008)) * min(1.0, (n - i) / (SR * 0.012))
            env *= math.exp(-3.0 * t / dur)
            v = 0.0
            for f in freqs:
                ph = 2 * math.pi * f * t
                if kind == "bell":
                    v += math.sin(ph) + 0.35 * math.sin(2 * ph) + 0.12 * math.sin(3 * ph)
                else:  # soft buzz
                    v += math.sin(ph) + 0.30 * math.sin(3 * ph) + 0.15 * math.sin(5 * ph)
            v = v / len(freqs) / 1.5 * env * vol
            frames += struct.pack("<h", int(max(-1.0, min(1.0, v)) * 32767))
    return bytes(frames)


def save_wav(name, data):
    SOUND_DIR.mkdir(parents=True, exist_ok=True)
    with wave.open(str(SOUND_DIR / name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data)


def make_sounds():
    c5, e5, g5, c6, e6, g6 = 523.25, 659.25, 783.99, 1046.5, 1318.5, 1568.0
    save_wav("correct.wav", synth([([c6], 0.10), ([e6], 0.10), ([g6], 0.28)], 0.55))
    save_wav("wrong.wav", synth([([233.1], 0.16), ([174.6], 0.34)], 0.45, kind="buzz"))
    save_wav(
        "finish.wav",
        synth([([c5], 0.13), ([e5], 0.13), ([g5], 0.13), ([c6], 0.13), ([c5, e5, g5, c6], 0.7)], 0.55),
    )


if __name__ == "__main__":
    make_icons()
    make_sounds()
    for p in sorted(list(ICON_DIR.iterdir()) + list(SOUND_DIR.iterdir()) + list(STORE_DIR.glob("*.png"))):
        print(p.relative_to(ROOT), p.stat().st_size)
