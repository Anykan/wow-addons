# Zeichnet den Einband des geschlossenen Handbuchs (alles selbst gemacht):
#   Media/Cover.tga  – Ledereinband mit Goldrahmen, Eckbeschlägen, Runenring und
#                      zwei verschlungenen Schlangen (Mitte frei für den Stein)
#   Media/CoverInner.tga – Innenseite des Deckels (für die Aufklapp-Animation)
#   Media/Gem.tga    – roter Stein (pulsiert im Spiel)
#   Media/Strap.tga  – Band mit Goldschließe
# Braucht Pillow (PIL). Aufruf: python einband-bauen.py
import math, os
from PIL import Image, ImageDraw, ImageFilter, ImageChops

HERE = os.path.dirname(os.path.abspath(__file__))
MEDIA = os.path.join(HERE, "Media")

# Einband im Spiel: 386 x 468 Punkte (rechte Buchhälfte). Gezeichnet doppelt so groß,
# dann verkleinert (glatte Kanten), in eine 512er-Textur oben links.
CW, CH = 386, 468
S = 2
W, H = CW * S, CH * S

GOLD_LIGHT, GOLD_MID, GOLD_DARK = (246, 220, 138), (201, 149, 46), (122, 84, 19)


def save_tga(img, name):
    img.save(os.path.join(MEDIA, name + ".tga"))
    print("geschrieben:", name, img.size)


def gradient(size):
    """Diagonaler Goldverlauf hell -> mittel -> dunkel."""
    w, h = size
    g = Image.new("RGB", (w, h))
    px = g.load()
    for y in range(h):
        for x in range(w):
            t = (x / w + y / h) / 2
            if t < 0.5:
                a, b, u = GOLD_LIGHT, GOLD_MID, t / 0.5
            else:
                a, b, u = GOLD_MID, GOLD_DARK, (t - 0.5) / 0.5
            px[x, y] = tuple(int(a[i] + (b[i] - a[i]) * u) for i in range(3))
    return g


GRAD = None


def gold(base, mask, depth=3):
    """Goldschicht durch Maske auftragen, mit Schlagschatten (geprägt)."""
    shadow = ImageChops.offset(mask, depth, depth).filter(ImageFilter.GaussianBlur(2))
    dark = Image.new("RGB", base.size, (25, 12, 4))
    base.paste(dark, (0, 0), shadow.point(lambda v: int(v * 0.65)))
    base.paste(GRAD, (0, 0), mask)
    # feine Glanzkante oben links
    hi = ImageChops.subtract(mask, ImageChops.offset(mask, 2, 2))
    base.paste(Image.new("RGB", base.size, (255, 240, 190)), (0, 0), hi.point(lambda v: int(v * 0.5)))


def leather(size, darken=1.0):
    tile = Image.open(os.path.join(MEDIA, "Leather.tga")).convert("RGB")
    tile = tile.resize((tile.width * S, tile.height * S))
    img = Image.new("RGB", size)
    for y in range(0, size[1], tile.height):
        for x in range(0, size[0], tile.width):
            img.paste(tile, (x, y))
    if darken != 1.0:
        img = img.point(lambda v: int(v * darken))
    return img


def cover():
    global GRAD
    GRAD = gradient((W, H))
    img = leather((W, H), 0.85)
    d = ImageDraw.Draw(img)
    # Buchrücken links dunkler, mit Bünden
    d.rectangle([0, 0, 26 * S, H], fill=(40, 22, 11))
    for y in (70, 160, 308, 398):
        d.rectangle([2 * S, y * S, 24 * S, (y + 6) * S], fill=(58, 32, 16))
    # geprägter Rand im Leder
    d.rounded_rectangle([8 * S, 8 * S, W - 8 * S, H - 8 * S], 8 * S, outline=(30, 16, 8), width=3 * S)

    mask = Image.new("L", (W, H), 0)
    m = ImageDraw.Draw(mask)
    # Goldrahmen doppelt
    m.rounded_rectangle([38 * S, 18 * S, W - 18 * S, H - 18 * S], 6 * S, outline=255, width=2 * S)
    m.rounded_rectangle([46 * S, 26 * S, W - 26 * S, H - 26 * S], 4 * S, outline=255, width=1 * S)
    # Eckbeschläge
    L, T, R, B = 38 * S, 18 * S, W - 18 * S, H - 18 * S
    a, b, c = 52 * S, 10 * S, 36 * S
    for sx, sy, x0, y0 in ((1, 1, L, T), (-1, 1, R, T), (1, -1, L, B), (-1, -1, R, B)):
        pts = [(x0, y0), (x0 + sx * a, y0), (x0 + sx * (a - b), y0 + sy * b), (x0 + sx * b, y0 + sy * b),
               (x0 + sx * b, y0 + sy * (a - b)), (x0, y0 + sy * a)]
        m.polygon(pts, fill=255)
        m.ellipse([x0 + sx * 18 * S - 4 * S, y0 + sy * 18 * S - 4 * S, x0 + sx * 18 * S + 4 * S, y0 + sy * 18 * S + 4 * S], fill=255)
    # Medaillon: zwei Ringe
    cx, cy = (W + 26 * S) // 2, int(H * 0.58)
    R1, R2 = 120 * S, 98 * S
    m.ellipse([cx - R1, cy - R1, cx + R1, cy + R1], outline=255, width=5 * S)
    m.ellipse([cx - R2, cy - R2, cx + R2, cy + R2], outline=255, width=2 * S)
    # Runen zwischen den Ringen
    glyphs = [
        [(-4, 6), (0, -6), (4, 6)],
        [(-3, -6), (-3, 6), None, (-3, -2), (3, -6)],
        [(0, -6), (0, 6), None, (-4, -2), (4, 2)],
        [(-4, -6), (4, 6), None, (4, -6), (-4, 6)],
        [(-3, 6), (-3, -6), (3, 0), (-3, 0)],
        [(0, -6), (0, 6), None, (0, -6), (4, -2), None, (0, 0), (4, 4)],
        [(-4, -6), (0, 0), (4, -6), None, (0, 0), (0, 6)],
        [(-3, -6), (3, -6), (-3, 6), (3, 6)],
    ]
    rr = (R1 + R2) / 2
    n = 20
    for i in range(n):
        ang = i / n * 2 * math.pi
        gx, gy = cx + math.cos(ang) * rr, cy + math.sin(ang) * rr
        rot = ang + math.pi / 2
        seg = []
        for p in glyphs[i % len(glyphs)] + [None]:
            if p is None:
                if len(seg) > 1:
                    m.line(seg, fill=255, width=int(2.2 * S), joint="curve")
                seg = []
                continue
            px_, py_ = p[0] * 1.5 * S, p[1] * 1.5 * S
            seg.append((gx + px_ * math.cos(rot) - py_ * math.sin(rot), gy + px_ * math.sin(rot) + py_ * math.cos(rot)))
    gold(img, mask)

    # Zwei Schlangen, die sich umeinander winden (je ein Kreis mit Wellen in Gegenphase)
    for phase, body, dark in ((0.0, (212, 164, 60), (94, 63, 12)), (math.pi, (184, 134, 42), (74, 48, 9))):
        pts = []
        N = 420
        span = math.pi * 2 * 0.93
        for i in range(N + 1):
            t = i / N
            ang = phase + t * span
            r = (62 + 13 * math.sin(5 * ang + phase * 3)) * S
            pts.append((cx + math.cos(ang) * r, cy + math.sin(ang) * r))
        # Schatten, Körper, Glanz
        sh = Image.new("L", (W, H), 0)
        ImageDraw.Draw(sh).line([(x + 3 * S, y + 3 * S) for x, y in pts], fill=200, width=11 * S, joint="curve")
        img.paste(Image.new("RGB", (W, H), (20, 10, 3)), (0, 0), sh.filter(ImageFilter.GaussianBlur(3)))
        d.line(pts, fill=dark, width=11 * S, joint="curve")
        d.line(pts, fill=body, width=7 * S, joint="curve")
        d.line(pts, fill=(249, 231, 168), width=2 * S, joint="curve")
        # Schuppen: kurze dunkle Querstriche
        for i in range(6, N - 6, 9):
            (x1, y1), (x2, y2) = pts[i - 1], pts[i + 1]
            nx, ny = -(y2 - y1), (x2 - x1)
            ln = math.hypot(nx, ny) or 1
            nx, ny = nx / ln * 3 * S, ny / ln * 3 * S
            x, y = pts[i]
            d.line([(x - nx, y - ny), (x + nx, y + ny)], fill=dark, width=max(1, S))
        # Kopf
        hx, hy = pts[-1]
        px_, py_ = pts[-8]
        ang = math.atan2(hy - py_, hx - px_)
        head = []
        for k in range(24):
            a2 = k / 24 * 2 * math.pi
            ex, ey = math.cos(a2) * 11 * S, math.sin(a2) * 7 * S
            head.append((hx + ex * math.cos(ang) - ey * math.sin(ang), hy + ex * math.sin(ang) + ey * math.cos(ang)))
        d.polygon(head, fill=body, outline=dark, width=2 * S)
        for side in (-1, 1):
            exx = hx + math.cos(ang) * 4 * S - math.sin(ang) * side * 3.5 * S
            eyy = hy + math.sin(ang) * 4 * S + math.cos(ang) * side * 3.5 * S
            d.ellipse([exx - 2 * S, eyy - 2 * S, exx + 2 * S, eyy + 2 * S], fill=(212, 42, 30))
    # Fassung für den Stein
    fm = Image.new("L", (W, H), 0)
    ImageDraw.Draw(fm).ellipse([cx - 24 * S, cy - 24 * S, cx + 24 * S, cy + 24 * S], outline=255, width=5 * S)
    d.ellipse([cx - 22 * S, cy - 22 * S, cx + 22 * S, cy + 22 * S], fill=(30, 14, 6))
    gold(img, fm, 2)

    small = img.resize((CW, CH), Image.LANCZOS)
    out = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    out.paste(small, (0, 0))
    save_tga(out, "Cover")
    print("Mitte des Steins (Punkte):", (cx / S, cy / S))


def inner():
    img = leather((CW, CH), 0.6)
    d = ImageDraw.Draw(img)
    d.rectangle([CW - 26, 0, CW, CH], fill=(30, 16, 8))
    d.rounded_rectangle([14, 14, CW - 40, CH - 14], 6, outline=(150, 110, 40), width=2)
    out = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    out.paste(img, (0, 0))
    save_tga(out, "CoverInner")


def gem():
    n = 64
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    px = img.load()
    for y in range(n):
        for x in range(n):
            dx, dy = (x - n / 2 + 0.5) / (n / 2), (y - n / 2 + 0.5) / (n / 2)
            r = math.hypot(dx, dy)
            if r <= 1:
                t = r
                col = (int(230 - 120 * t), int(45 - 25 * t), int(30 - 15 * t))
                hl = max(0.0, 1 - math.hypot(dx + 0.35, dy + 0.35) / 0.35)
                col = tuple(min(255, int(c + (255 - c) * hl * 0.85)) for c in col)
                a = 255 if r < 0.94 else int(255 * (1 - r) / 0.06)
                px[x, y] = col + (a,)
    save_tga(img, "Gem")


def strap():
    # Band kommt von hinten um die rechte Buchkante (rechts, abgerundet und
    # dunkler = Biegung) und endet vorne in der Goldschließe (links).
    # Im Spiel 66 x 40 Punkte; die Biegung ragt nur knapp über die Kante.
    w, h = 264, 160
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    top, bot = 34, h - 34
    fold = 228                         # ab hier biegt das Band um die Kante
    d.rectangle([60, top, fold, bot], fill=(90, 29, 20, 255))
    d.line([(60, top + 10), (fold, top + 10)], fill=(122, 44, 32, 255), width=3)
    d.line([(60, bot - 10), (fold, bot - 10)], fill=(122, 44, 32, 255), width=3)
    for x in range(70, fold - 8, 16):
        d.line([(x, top + 5), (x + 7, top + 5)], fill=(200, 150, 90, 210), width=3)
        d.line([(x, bot - 5), (x + 7, bot - 5)], fill=(200, 150, 90, 210), width=3)
    # Biegung: halbrundes Ende, nach außen dunkler
    for x in range(fold, w):
        t = (x - fold) / (w - fold)
        shade = 1 - 0.65 * t
        inset = int((t ** 2) * 10)
        d.line([(x, top + inset), (x, bot - inset)], fill=(int(90 * shade), int(29 * shade), int(20 * shade), 255))
    global GRAD
    GRAD = gradient((w, h))
    base = img.convert("RGB")
    mask = Image.new("L", (w, h), 0)
    m = ImageDraw.Draw(mask)
    m.rounded_rectangle([4, 10, 104, h - 10], 18, fill=255)
    gold(base, mask, 4)
    d2 = ImageDraw.Draw(base)
    cx, cy = 54, h // 2
    d2.ellipse([cx - 20, cy - 20, cx + 20, cy + 20], fill=(59, 33, 16), outline=(246, 220, 138), width=4)
    d2.polygon([(cx, cy - 12), (cx + 10, cy), (cx, cy + 12), (cx - 10, cy)], fill=(212, 42, 30))
    alpha = ImageChops.lighter(img.split()[3], mask)
    base.putalpha(alpha)
    out = Image.new("RGBA", (512, 256), (0, 0, 0, 0))   # Zweierpotenz; im Spiel Ausschnitt 264 x 160
    out.paste(base, (0, 0))
    save_tga(out, "Strap")


def watermark():
    """Emblem (Runenring + Schlangen) aus dem fertigen Einband als blasses Wasserzeichen
    für leere Buchseiten: Gold wird zu brauner Tinte, Leder wird durchsichtig."""
    import numpy as np
    im = Image.open(os.path.join(MEDIA, "Cover.tga")).convert("RGBA")
    cx, cy, R = 206, 271, 126
    a = np.asarray(im.crop((cx - R, cy - R, cx + R, cy + R)).resize((256, 256), Image.LANCZOS)).astype(float)
    lum = 0.299 * a[..., 0] + 0.587 * a[..., 1] + 0.114 * a[..., 2]
    sat = a[..., :3].max(-1) - a[..., :3].min(-1)
    alpha = np.clip((lum - 85) / 70, 0, 1) * np.clip((sat - 30) / 40, 0, 1)
    yy, xx = np.mgrid[0:256, 0:256]
    alpha *= np.clip((1 - np.hypot(xx - 127.5, yy - 127.5) / 128) / 0.03, 0, 1)
    out = np.zeros((256, 256, 4))
    out[..., 0], out[..., 1], out[..., 2], out[..., 3] = 90, 60, 30, alpha * 255
    save_tga(Image.fromarray(out.astype("uint8"), "RGBA"), "Watermark")


if __name__ == "__main__":
    cover()
    inner()
    gem()
    strap()
    watermark()
