#!/usr/bin/env python3
"""sticker.py: the author's [T] sticker with the t-theory.org QR (README.md).

The sticker is the author's drawing (tt-qr-github-t-theory.svg: the black circle, the [T], the white ring), kept as it
is; only its QR squares are replaced, by the canonical QR (tt-qr-t-theory-org.svg, https://www.t-theory.org/), drawn
in the same box. Moves shapes only: writes tt-sticker-t-theory-org.svg.
"""
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
OLD, QR, OUT = HERE / "tt-qr-github-t-theory.svg", HERE / "tt-qr-t-theory-org.svg", HERE / "tt-sticker-t-theory-org.svg"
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
    old = OLD.read_text(encoding="utf-8")
    rects = re.findall(r'<rect x="([\d.]+)" y="([\d.]+)" width="([\d.]+)"', old)
    x0 = min(float(r[0]) for r in rects)
    y0 = min(float(r[1]) for r in rects)
    box = max(float(r[0]) + float(r[2]) for r in rects) - x0
    n, cells = modules(QR.read_text(encoding="utf-8"))
    w = box / n
    squares = "".join(f'  <rect x="{x0 + c * w:.3f}" y="{y0 + r * w:.3f}" width="{w:.3f}" height="{w:.3f}" fill="#ffffff" shape-rendering="crispEdges" />\n'
                      for r, c in sorted((r, c) for c, r in cells))
    body = re.sub(r'  <rect [^>]*/>\n', "", old)
    body = body.replace('  <circle cx="30.0" cy="30.0" r="29.5"', squares + '  <circle cx="30.0" cy="30.0" r="29.5"')
    body = body.replace('xmlns="http://www.w3.org/2000/svg" xmlns="http://www.w3.org/2000/svg"', 'xmlns="http://www.w3.org/2000/svg"')
    OUT.write_text(body, encoding="utf-8", newline="\n")
    print(f"{len(rects)} old squares replaced by {len(cells)} ({n} x {n} modules of {w:.3f} mm) -> {OUT.name}")


if __name__ == "__main__":
    main()
