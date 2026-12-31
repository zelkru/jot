"""Generates the logo files in assets/ from one shape, with no third-party packages.

The mark is a page with its folded corner cut loose, in the Ash palette:
https://github.com/zelkru/ash/blob/main/palette.md
"""
import struct
import zlib
from pathlib import Path

ASSETS = Path(__file__).resolve().parent.parent / "assets"
BG = (0x00, 0x00, 0x00)  # main background
FG = (0xF8, 0xF8, 0xF8)  # bright foreground
DIM = (0x30, 0x30, 0x30)  # text outside the current paragraph
LIT = (0xD8, 0xD8, 0xD8)  # main text
SIZES = [16, 24, 32, 48, 64, 128, 256]
WINDOW_ICON_SIZE = 64
SS = 8  # supersampling factor for smooth edges

# The mark lives on a 32-unit grid. Even units keep the straight edges sharp at 16 px.
RADIUS = 7
SVG = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32">\
<rect width="32" height="32" rx="7" fill="#000"/>\
<g fill="#f8f8f8"><path d="M8 6h8v10h8v10H8z"/><path d="M18 6l6 6v2h-6z"/></g></svg>
"""


def color_at(x, y):
    """Returns the color of a point on the 32-unit grid, or None outside the tile."""
    cx, cy = min(max(x, RADIUS), 32 - RADIUS), min(max(y, RADIUS), 32 - RADIUS)
    if (x - cx) ** 2 + (y - cy) ** 2 > RADIUS**2:
        return None
    page = 8 <= x < 24 and 6 <= y < 26 and (x < 16 or y >= 16)
    fold = 18 <= x < 24 and y < 14 and y - 6 >= x - 18
    return FG if page or fold else BG


def render(size):
    step = 32 / (size * SS)
    rows = []
    for j in range(size):
        row = bytearray([0])  # PNG filter type 0
        for i in range(size):
            points = (
                color_at((i * SS + si + 0.5) * step, (j * SS + sj + 0.5) * step)
                for sj in range(SS)
                for si in range(SS)
            )
            hits = [c for c in points if c is not None]
            rgb = [round(sum(c[k] for c in hits) / len(hits)) if hits else 0 for k in range(3)]
            row += bytes(rgb + [round(255 * len(hits) / SS**2)])
        rows.append(bytes(row))
    return rows


def png(size):
    raw = b"".join(render(size))

    def chunk(kind, data):
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body))

    header = struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")


def ico(images):
    out = bytearray(struct.pack("<HHH", 0, 1, len(images)))
    offset = 6 + 16 * len(images)
    for size, data in images.items():
        dim = 0 if size >= 256 else size
        out += struct.pack("<BBBBHHII", dim, dim, 0, 0, 1, 32, len(data), offset)
        offset += len(data)
    return bytes(out) + b"".join(images.values())


def bmp(width, height):
    """The installer's side picture: the mark over lines of text, with one lit as in focus mode."""
    pixels = [[BG] * width for _ in range(height)]
    for y in range(40):
        for x in range(40):
            # The mark without its tile, at one pixel per unit and a bit, on the text margin.
            if color_at(8 + (x + 0.5) * 0.75, 6 + (y + 0.5) * 0.75) == FG:
                pixels[24 + y][20 + x] = FG
    lines = [(DIM, (104, 118, 72)), (LIT, (112, 96, 120, 48)), (DIM, (90, 116, 108, 60))]
    y = 132
    for color, widths in lines:
        for line in widths:
            for row in range(y, y + 3):
                pixels[row][20 : 20 + line] = [color] * line
            y += 12
        y += 14
    # BMP rows go bottom up, in BGR, padded to 4 bytes.
    pad = b"\0" * (-width * 3 % 4)
    data = b"".join(b"".join(bytes(p[::-1]) for p in row) + pad for row in reversed(pixels))
    header = struct.pack("<2sIHHI", b"BM", 54 + len(data), 0, 0, 54)
    return header + struct.pack("<IiiHHIIiiII", 40, width, height, 1, 24, 0, len(data), 2835, 2835, 0, 0) + data


def main():
    images = {size: png(size) for size in SIZES}
    files = {
        "logo.svg": SVG.encode(),
        "jot.ico": ico(images),
        "icon.png": images[WINDOW_ICON_SIZE],
        "installer.bmp": bmp(164, 314),
    }
    for name, data in files.items():
        (ASSETS / name).write_bytes(data)
        print(f"wrote assets/{name} ({len(data)} bytes)")


main()
