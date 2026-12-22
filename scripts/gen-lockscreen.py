#!/usr/bin/env python3
"""Generate the Tokyo Night lock-screen wallpaper: a pixel-art space scene.

Draws at a low logical resolution, upscales with nearest-neighbour and
writes a PNG using only the standard library.
"""
import math
import random
import struct
import zlib

SCALE = 5
W, H = 1470 // SCALE, 956 // SCALE
OUT = "home/rice/lockscreen/space-lock.png"
SEED = 11

BG = (0x16, 0x16, 0x1E)
PURPLE = (0xBB, 0x9A, 0xF7)
BLUE = (0x7A, 0xA2, 0xF7)
CYAN = (0x7D, 0xCF, 0xFF)
PINK = (0xF7, 0x76, 0x8E)
YELLOW = (0xE0, 0xAF, 0x68)
WHITE = (0xC0, 0xCA, 0xF5)

random.seed(SEED)


def blend(img, x, y, color, alpha):
    if not (0 <= x < W and 0 <= y < H):
        return
    r, g, b = img[y][x]
    cr, cg, cb = color
    img[y][x] = (
        round(r + (cr - r) * alpha),
        round(g + (cg - g) * alpha),
        round(b + (cb - b) * alpha),
    )


def main():
    img = [[BG] * W for _ in range(H)]

    # nebula clouds
    for cx, cy, radius, color in [
        (W * 0.22, H * 0.30, min(W, H) * 0.22, PURPLE),
        (W * 0.55, H * 0.20, min(W, H) * 0.16, BLUE),
        (W * 0.30, H * 0.72, min(W, H) * 0.18, CYAN),
        (W * 0.62, H * 0.80, min(W, H) * 0.14, PINK),
        (W * 0.85, H * 0.25, min(W, H) * 0.15, PURPLE),
        (W * 0.10, H * 0.55, min(W, H) * 0.12, BLUE),
    ]:
        for _ in range(700):
            a = random.random() * math.tau
            d = random.random() ** 2
            x = round(cx + math.cos(a) * d * radius)
            y = round(cy + math.sin(a) * d * radius * 0.6)
            blend(img, x, y, color, 0.02 + random.random() * 0.05)

    # star field
    for _ in range(1100):
        x, y = random.randrange(W), random.randrange(H)
        color = random.choice([WHITE, WHITE, WHITE, CYAN, PURPLE, YELLOW])
        blend(img, x, y, color, 0.15 + random.random() * 0.6)
        if random.random() < 0.05:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                blend(img, x + dx, y + dy, color, 0.18)

    # black hole
    cx, cy, r = W * 0.70, H * 0.58, min(W, H) * 0.07
    for _ in range(1600):
        angle = random.random() * math.tau
        radius = 1.4 + random.random() * 2.2
        x = round(cx + math.cos(angle) * r * radius * 1.6)
        y = round(cy + math.sin(angle) * r * radius * 0.55)
        t = (radius - 1.4) / 2.2
        color = YELLOW if t < 0.25 else PINK if t < 0.5 else PURPLE if t < 0.75 else BLUE
        blend(img, x, y, color, 0.25 + (1 - t) * 0.35)
    for i in range(int(r * 1.5)):
        a = i / (r * 1.5) * math.tau
        blend(img, round(cx + math.cos(a) * r * 1.15), round(cy + math.sin(a) * r * 1.15), CYAN, 0.5)
    for y in range(-int(r), int(r) + 1):
        span = math.sqrt(max(0, r * r - y * y))
        for x in range(-int(span), int(span) + 1):
            img[round(cy + y)][round(cx + x)] = (5, 5, 8)

    # ringed planet
    px, py, pr = W * 0.18, H * 0.70, min(W, H) * 0.055
    for a in range(0, 360, 2):
        rad = math.radians(a)
        blend(img, round(px + math.cos(rad) * pr * 2.1), round(py + math.sin(rad) * pr * 0.55), PURPLE, 0.4)
    for dy in range(-int(pr), int(pr) + 1):
        span = int(math.sqrt(max(0, pr * pr - dy * dy)))
        for dx in range(-span, span + 1):
            d = math.sqrt(dx * dx + dy * dy) / pr
            lit = max(0, -(dx / pr) * 0.7 - (dy / pr) * 0.5)
            color = CYAN if lit > 0.35 else BLUE if lit > 0.08 else PURPLE
            blend(img, round(px + dx), round(py + dy), color, 0.3 + (1 - d) * 0.45)

    # vignette
    for y in range(H):
        for x in range(W):
            d = math.hypot((x - W / 2) / (W / 2), (y - H / 2) / (H / 2))
            if d > 0.45:
                blend(img, x, y, (5, 5, 8), min(0.6, (d - 0.45) * 0.55))

    # upscale and encode
    raw = bytearray()
    for y in range(H):
        row = b"".join(bytes(img[y][x]) * SCALE for x in range(W))
        for _ in range(SCALE):
            raw += b"\x00" + row

    def chunk(kind, data):
        return (
            struct.pack(">I", len(data))
            + kind
            + data
            + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)
        )

    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", W * SCALE, H * SCALE, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
        + chunk(b"IEND", b"")
    )
    with open(OUT, "wb") as f:
        f.write(png)
    print(f"wrote {OUT} ({W * SCALE}x{H * SCALE}, {len(png) // 1024} KiB)")


if __name__ == "__main__":
    import sys

    if len(sys.argv) > 1:
        SEED = int(sys.argv[1])
        random.seed(SEED)
    if len(sys.argv) > 2:
        OUT = sys.argv[2]
    main()
