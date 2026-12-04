#!/usr/bin/env python3
"""Generate launcher icons (mint/turquoise glass marble on cream) as PNGs, pure stdlib.
usage: make_icon.py <res_dir>
Writes mipmap-{m,h,xh,xxh,xxxh}dpi/icon.png (legacy, full square, rounded-ish corners no),
mipmap-xxxhdpi/icon_foreground.png (adaptive foreground, 432px, marble inside the 66dp safe zone),
mipmap-anydpi-v26/icon.xml and values/icon_colors.xml."""
import math, os, struct, sys, zlib

CREAM = (247, 238, 214)
def png(path, w, h, px):  # px: list of rows of (r,g,b,a) tuples
    raw = b"".join(b"\x00" + bytes(c for p in row for c in p) for row in px)
    def chunk(t, d):
        c = struct.pack(">I", len(d)) + t + d
        return c + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))

def lerp(a, b, t): return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))

def marble(size, radius_frac, bg):
    """Shaded sphere: turquoise body, darker rim, soft highlight, drop shadow. 3x3 supersampling."""
    ss = 3
    cx = cy = size / 2.0
    R = size * radius_frac
    px = []
    for y in range(size):
        row = []
        for x in range(size):
            acc = [0.0, 0.0, 0.0, 0.0]
            for sy in range(ss):
                for sx in range(ss):
                    fx = x + (sx + .5) / ss; fy = y + (sy + .5) / ss
                    r, g, b, a = bg if bg else (0, 0, 0, 0)
                    # drop shadow
                    ds = math.hypot(fx - cx - R * .06, fy - cy - R * .10)
                    if ds < R * 1.04:
                        k = max(0.0, 1 - ds / (R * 1.04)) * .22
                        if bg:
                            r, g, b = lerp((r, g, b), (60, 70, 70), k)
                        else:
                            r, g, b, a = 60, 70, 70, k * 255
                    d = math.hypot(fx - cx, fy - cy)
                    if d <= R:
                        nx = (fx - cx) / R; ny = (fy - cy) / R; nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
                        lx, ly, lz = -0.45, -0.55, 0.70
                        n = math.sqrt(lx * lx + ly * ly + lz * lz); lx, ly, lz = lx / n, ly / n, lz / n
                        diff = max(0.0, nx * lx + ny * ly + nz * lz)
                        base = lerp((16, 140, 150), (110, 232, 205), diff)          # deep turquoise -> mint
                        rim = (1 - nz) ** 2.2
                        base = lerp(base, (8, 90, 105), rim * .55)
                        refl = max(0.0, 2 * (nx * lx + ny * ly + nz * lz) * nz - lz)   # specular
                        spec = refl ** 24
                        hx, hy = (fx - (cx - R * .34)), (fy - (cy - R * .38))
                        glint = max(0.0, 1 - math.hypot(hx, hy) / (R * .22)) ** 1.6    # window-like highlight
                        col = lerp(base, (255, 255, 255), min(1.0, spec * .55 + glint * .85))
                        edge = min(1.0, (R - d) * 1.0)                                   # tiny AA already by SS
                        r, g, b = col; a = 255
                    acc[0] += r; acc[1] += g; acc[2] += b; acc[3] += a
            n = ss * ss
            row.append((int(acc[0] / n), int(acc[1] / n), int(acc[2] / n), int(acc[3] / n)))
        px.append(row)
    return px

def main(res):
    cream = CREAM + (255,)
    for d, s in (("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)):
        png(f"{res}/mipmap-{d}/icon.png", s, s, marble(s, 0.36, cream))
    png(f"{res}/mipmap-xxxhdpi/icon_foreground.png", 432, 432, marble(432, 0.27, None))
    os.makedirs(f"{res}/mipmap-anydpi-v26", exist_ok=True)
    open(f"{res}/mipmap-anydpi-v26/icon.xml", "w").write(
        '<?xml version="1.0" encoding="utf-8"?>\n<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/icon_background" />\n'
        '    <foreground android:drawable="@mipmap/icon_foreground" />\n</adaptive-icon>\n')
    os.makedirs(f"{res}/values", exist_ok=True)
    open(f"{res}/values/icon_colors.xml", "w").write(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="icon_background">#F7EED6</color>\n</resources>\n')

main(sys.argv[1])
