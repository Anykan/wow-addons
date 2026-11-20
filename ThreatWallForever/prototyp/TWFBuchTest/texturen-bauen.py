# Erzeugt die eigenen Texturen für TWFBuchTest (alles selbst gemacht, nichts kopiert).
# Aufruf: python texturen-bauen.py  -> schreibt nach Media/
import math, os, random, struct

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "Media")
os.makedirs(OUT, exist_ok=True)


def write_tga(name, w, h, pixel):
    """pixel(x, y) -> (r, g, b, a) mit 0..255; Ursprung oben links."""
    data = bytearray()
    for y in range(h):
        for x in range(w):
            r, g, b, a = pixel(x, y)
            data += bytes((int(b), int(g), int(r), int(a)))
    header = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, w, h, 32, 0x28)
    with open(os.path.join(OUT, name + ".tga"), "wb") as f:
        f.write(header + data)
    print("geschrieben:", name, w, "x", h)


def clamp(v):
    return max(0, min(255, v))


def tile_noise(size, octaves, seed):
    """Kachelbares Rauschen aus Sinuswellen mit ganzzahligen Frequenzen."""
    rnd = random.Random(seed)
    waves = []
    for o in range(octaves):
        for _ in range(6):
            fx, fy = rnd.randint(1, 2 + o * 3), rnd.randint(1, 2 + o * 3)
            if rnd.random() < 0.5:
                fx = -fx
            waves.append((fx, fy, rnd.random() * 6.283, 1.0 / (o + 1)))
    total = sum(w[3] for w in waves)

    def n(x, y):
        s = 0.0
        for fx, fy, ph, amp in waves:
            s += amp * math.sin(6.283 * (fx * x + fy * y) / size + ph)
        return s / total
    return n


# Pergament: warmes Creme, weiche Flecken, feines Korn
paper_noise = tile_noise(256, 4, 7)
rp = random.Random(1)
grain = [[rp.uniform(-1, 1) for _ in range(256)] for _ in range(256)]


def paper(x, y):
    v = paper_noise(x, y) * 14 + grain[y][x] * 5
    return clamp(242 + v), clamp(229 + v), clamp(198 + v * 1.1), 255


write_tga("Paper", 256, 256, paper)

# Leder: dunkelbraun, Narben + Poren
leather_noise = tile_noise(256, 5, 21)
rl = random.Random(2)
pores = [[rl.random() for _ in range(256)] for _ in range(256)]


def leather(x, y):
    v = leather_noise(x, y)
    crease = -12 * max(0.0, 1 - abs(v) / 0.018)
    pore = -14 if pores[y][x] > 0.97 else 0
    d = v * 18 + crease + pore
    return clamp(78 + d), clamp(46 + d * 0.7), clamp(26 + d * 0.5), 255


write_tga("Leather", 256, 256, leather)


# Seitenrand: innen durchsichtig, nach außen bräunlich (angebrannt)
def pageshade(x, y):
    dx = min(x, 255 - x) / 128.0
    dy = min(y, 255 - y) / 128.0
    d = min(dx, dy)
    a = max(0.0, 1.0 - d / 0.22) ** 2 * 120
    return 120, 80, 35, a


write_tga("PageShade", 256, 256, pageshade)


# Schatten-Verlauf: links durchsichtig -> rechts dunkel (für Bundsteg und Blatt)
def shade(x, y):
    t = x / 127.0
    return 0, 0, 0, clamp((t ** 2) * 255)


write_tga("Shade", 128, 8, shade)


# Lesezeichen: weißes Band mit Webstruktur, unten Schwalbenschwanz (wird eingefärbt)
def ribbon(x, y):
    w, h = 64, 256
    notch = 40
    if y > h - notch:
        depth = (y - (h - notch)) / notch * (w / 2)
        if abs(x - w / 2 + 0.5) < depth:
            return 0, 0, 0, 0
    edge = 1.0
    if x < 3 or x > w - 4:
        edge = 0.72
    elif x < 6 or x > w - 7:
        edge = 1.08
    weave = 0.93 if (y // 3) % 2 == 0 and x % 4 == 0 else 1.0
    v = clamp(235 * edge * weave)
    return v, v, v, 255


write_tga("Ribbon", 64, 256, ribbon)


# Eselsohr (Ecke unten rechts umgeknickt): oben links die umgeschlagene
# Rückseite des Blatts, unten rechts die Seite darunter, dazwischen Schatten.
def dogear(x, y):
    s = 64
    d = x + y - s          # < 0: Lasche, > 0: Seite darunter
    if d > 0:
        sh = max(0.0, 1 - d / 10.0) * 0.45
        base = (219, 201, 160)
        return clamp(base[0] * (1 - sh)), clamp(base[1] * (1 - sh)), clamp(base[2] * (1 - sh)), 255
    t = -d / s              # 0 an der Knickkante, 1 in der Spitze
    if x == 0 or y == 0:
        return 150, 120, 80, 200
    light = 0.86 + 0.12 * t
    if -d < 2:
        light = 0.72
    return clamp(240 * light), clamp(228 * light), clamp(200 * light), 255


write_tga("DogEar", 64, 64, dogear)
