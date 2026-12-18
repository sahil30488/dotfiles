"""Print a readable accent colour (rrggbb, no #) that stands out from a wallpaper image.

Method (v2, whole-palette):
  1. Shrink the image to 96x96 and quantise it to 12 colours (ImageMagick) with their coverage.
  2. Try 24 hues (every 15 degrees). Each is made vivid (saturation 0.60-0.80) and light enough
     to read on the dark bar (#201d2a, contrast >= 4.5:1, WCAG AA).
  3. Score each candidate against ALL wallpaper colours using CIELAB distance (delta E):
       + coverage-weighted distance (capped at 60, so one very different colour can't dominate)
       - penalty for being within delta E 25 of any wallpaper colour (hard to tell apart at a border)
       + small tie-break toward the complement of the wallpaper's most vivid colour
  4. Pick the best. Near-greyscale images still score fine; if the image can't be read, use mint.

v1 only complemented the single most vivid colour, so it could pick a hue the wallpaper
already contained (e.g. teal border on a wallpaper that is partly teal).

Results are cached in ~/.cache/wallaccent/cache.tsv, keyed by method version + path + mtime.
Usage: python3 -I wallaccent.py /path/to/image
"""
import colorsys
import os
import re
import subprocess
import sys

VERSION = "2"  # bump to invalidate the cache when the method changes
BAR = (0x20, 0x1D, 0x2A)
FALLBACK = "74d7a0"
CACHE = os.path.expanduser("~/.cache/wallaccent/cache.tsv")
HUES = 24
NEAR = 25.0  # delta E below which a border colour is hard to tell from the wallpaper
CAP = 60.0   # beyond this, "more different" doesn't help visibility


def luminance(rgb):
    v = [x / 255 for x in rgb]
    v = [x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4 for x in v]
    return 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2]


def contrast(a, b):
    hi, lo = sorted([luminance(a), luminance(b)], reverse=True)
    return (hi + 0.05) / (lo + 0.05)


def lab(rgb):
    """sRGB (0-255) -> CIELAB (D65)."""
    v = [x / 255 for x in rgb]
    v = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in v]
    x = (0.4124 * v[0] + 0.3576 * v[1] + 0.1805 * v[2]) / 0.95047
    y = 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2]
    z = (0.0193 * v[0] + 0.1192 * v[1] + 0.9505 * v[2]) / 1.08883
    f = lambda t: t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116
    return (116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z)))


def delta_e(a, b):
    return sum((p - q) ** 2 for p, q in zip(lab(a), lab(b))) ** 0.5


def palette(path, k=12):
    """[(share, (r, g, b)), ...] sorted by share, from ImageMagick's histogram."""
    out = subprocess.run(
        ["magick", path, "-resize", "96x96!", "-colors", str(k), "-format", "%c", "histogram:info:-"],
        capture_output=True, text=True, check=True,
    ).stdout
    cols = []
    for line in out.splitlines():
        m = re.match(r"\s*(\d+):\s*\(([\d.]+),([\d.]+),([\d.]+)", line)
        if m:
            cols.append((int(m[1]), tuple(round(float(x)) for x in m.groups()[1:4])))
    total = sum(n for n, _ in cols) or 1
    return [(n / total, c) for n, c in sorted(cols, reverse=True)]


def readable(hue, sat):
    """Colour with this hue/saturation, lightened until it reads on the dark bar."""
    light = 0.62
    while True:
        rgb = tuple(round(x * 255) for x in colorsys.hls_to_rgb(hue, light, sat))
        if contrast(rgb, BAR) >= 4.5 or light >= 0.85:
            return rgb
        light += 0.02


def accent(path):
    pal = palette(path)
    # Complement of the most vivid colour covering >= 3%: only a tie-break now
    hls = [(w, colorsys.rgb_to_hls(*(x / 255 for x in c))) for w, c in pal]
    vivid = [x for x in hls if x[0] >= 0.03 and 0.15 < x[1][1] < 0.9] or hls
    _, (vh, _, _) = max(vivid, key=lambda x: x[1][2])
    comp = (vh + 0.5) % 1.0

    best_score, best_rgb = None, None
    for i in range(HUES):
        hue = i / HUES
        rgb = readable(hue, 0.75)
        dists = [(w, delta_e(rgb, c)) for w, c in pal]
        score = sum(w * min(d, CAP) for w, d in dists)
        score -= sum(w * (NEAR - d) * 4 for w, d in dists if d < NEAR)
        hue_gap = min(abs(hue - comp), 1 - abs(hue - comp))  # 0 .. 0.5
        score += (1 - hue_gap * 2) * 3
        if best_score is None or score > best_score:
            best_score, best_rgb = score, rgb
    return "%02x%02x%02x" % best_rgb


def main():
    path = os.path.abspath(sys.argv[1])
    key = f"{VERSION}\t{path}\t{int(os.path.getmtime(path))}"
    os.makedirs(os.path.dirname(CACHE), exist_ok=True)
    if os.path.exists(CACHE):
        with open(CACHE) as f:
            for line in f:
                if line.rsplit("\t", 1)[0] == key:
                    print(line.rsplit("\t", 1)[1].strip())
                    return
    try:
        hexcol = accent(path)
    except Exception as e:  # unreadable image, ImageMagick missing, ...
        print(f"wallaccent: {e}; using fallback", file=sys.stderr)
        print(FALLBACK)
        return
    with open(CACHE, "a") as f:
        f.write(f"{key}\t{hexcol}\n")
    print(hexcol)


if __name__ == "__main__":
    main()
