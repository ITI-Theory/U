#!/usr/bin/env python3
"""sticker.py: the author's [T] sticker with the t-theory.org QR (README.md).

The sticker is the author's original drawing, tt-qr-github-t-theory.jpg (28 May 2026): a black square, the circle
defined in it by a white line, the thin [T], the QR. The PNGs and the SVG made from it later lost the square and the
line. Pixel for pixel, only the QR's box (x 189-610, y 289-710 of 800) is painted over with the circle's black and the
canonical QR (tt-qr-t-theory-org.svg, https://www.t-theory.org/) drawn in it, white, each module on whole pixels.
Moves pixels only: writes tt-sticker-t-theory-org.png.
"""
import re
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
QR = HERE / "tt-qr-t-theory-org.svg"
PAIRS = [("tt-qr-github-t-theory.jpg", "tt-sticker-t-theory-org.png")]
BOX = (189, 289, 610, 710)  # the printed sticker's QR, inclusive pixels
BLACK, WHITE = (17, 17, 17, 255), (255, 255, 255, 255)
QUIET = 4


def modules(svg: str) -> tuple[int, set[tuple[int, int]]]:
    size = int(re.search(r'viewBox="0 0 (\d+) \d+"', svg).group(1))
    d = re.search(r'<path stroke="#000000" d="([^"]+)"', svg).group(1)
    cells, x, y = set(), 0.0, 0
    for op, a, b in re.findall(r"([Mhm])([\d.]+)(?: ([\d.]+))?", d):
        if op == "M":
            x, y = float(a), int(float(b))
        elif op == "m":
            x += float(a)
        else:
            for k in range(int(a)):
                cells.add((int(x) + k - QUIET, y - QUIET))
            x += float(a)
    return size - 2 * QUIET, cells


def main() -> None:
    n, cells = modules(QR.read_text(encoding="utf-8"))
    x0, y0, x1, y1 = BOX
    edge = lambda lo, hi, k: round(lo + k * (hi + 1 - lo) / n)
    for src, dst in PAIRS:
        im = Image.open(HERE / src).convert("RGBA")
        draw = ImageDraw.Draw(im)
        draw.rectangle(BOX, fill=BLACK)
        for c, r in cells:
            draw.rectangle((edge(x0, x1, c), edge(y0, y1, r), edge(x0, x1, c + 1) - 1, edge(y0, y1, r + 1) - 1), fill=WHITE)
        im.convert("RGB").save(HERE / dst)
        print(f"{src} -> {dst}: its QR replaced by {len(cells)} modules ({n} x {n})")


if __name__ == "__main__":
    main()
