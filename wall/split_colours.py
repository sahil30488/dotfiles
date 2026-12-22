"""Kitty split border colours derived from the wallpaper accent.

Usage: split_colours.py <accent hex without #>
Prints two hex colours: the focused split's border, then the other splits'.

Works in OKLCH, where equal number changes look like equal visual changes
(HLS hue degrees do not: a 40 degree turn is large for yellow, tiny for green).
  focused: a pale tint of the accent (same hue, near white). It differs from
           the vivid window border by lightness, so it never looks the same,
           yet stays in the accent's colour family. If the accent is already
           pale, a deeper shade is used instead.
  others:  a dark muted tint of the accent, visible on the background.
"""
import math, sys

def to_lin(c): return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
def from_lin(c): return 12.92 * c if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055

def hex_to_oklch(h):
    r, g, b = (to_lin(int(h[i:i + 2], 16) / 255) for i in (0, 2, 4))
    l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ** (1 / 3)
    m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ** (1 / 3)
    s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ** (1 / 3)
    L = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
    a = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
    bb = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    return L, math.hypot(a, bb), math.atan2(bb, a)

def oklch_to_hex(L, C, H):
    a, b = C * math.cos(H), C * math.sin(H)
    l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3
    m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3
    s = (L - 0.0894841775 * a - 1.2914855480 * b) ** 3
    rgb = (4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
           -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
           -0.0041960863 * l - 0.7034186168 * m + 1.7076147010 * s)
    return "%02x%02x%02x" % tuple(round(min(max(from_lin(min(max(c, 0), 1)), 0), 1) * 255) for c in rgb)

def distance(x, y):
    (L1, C1, H1), (L2, C2, H2) = hex_to_oklch(x), hex_to_oklch(y)
    return math.dist((L1, C1 * math.cos(H1), C1 * math.sin(H1)), (L2, C2 * math.cos(H2), C2 * math.sin(H2)))

def split_colours(accent):
    L, C, H = hex_to_oklch(accent)
    if C < 0.03:   # near-grey accent: its hue is noise, so keep the tints grey
        C = 0
    focused = oklch_to_hex(0.96, min(C * 0.3, 0.04), H)   # pale tint of the accent
    if distance(accent, focused) < 0.12:   # accent already pale: go deeper instead
        focused = oklch_to_hex(0.62, max(C, 0.1) if C else 0, H)
    others = oklch_to_hex(0.38, min(C * 0.35, 0.05), H)   # dark muted tint
    return focused, others

if __name__ == "__main__":
    print(*split_colours(sys.argv[1]))
