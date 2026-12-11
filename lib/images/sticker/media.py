#!/usr/bin/env python3
"""media.py: the drawings TTLib.Media lists, made from the author's originals (README.md).

Reads TTLib/data/media.json (the marks, the assets, the web's address; `make ttlib` writes it) and the canonical code
(tt-qr-t-theory-org.svg, the web's address as a QR code). Moves pixels only; Sherlock decodes every code against
TTLib (`make -C sherlock media`).

- the round sticker: the author's JPG (28 May 2026), pixel for pixel, its code's box (x 189-610, y 289-710 of 800)
  repainted with the canonical code
- label A, the symbol: the author's label (16 May 2026, 453 x 779 px: 32 x 55 mm at 360 dpi on 36 mm tape), pixel
  for pixel, its code's box (x 40-412, y 323-694) repainted with the canonical code
- label B, the wordmark: the name, the code and the address, in the label's style (Courier, black on white, the same
  border), 32 mm wide on 36 mm tape
- label C, the strip: the name and the address on one line, no code, 18 mm high on 24 mm tape
"""
import json
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
U = HERE.parents[2]
MEDIA = json.loads((U / "TTLib" / "data" / "media.json").read_text(encoding="utf-8"))
QR = HERE / "tt-qr-t-theory-org.svg"
FONT = "C:/Windows/Fonts/cour.ttf" if Path("C:/Windows/Fonts/cour.ttf").exists() else "DejaVuSansMono.ttf"
DPI = 360
MM = DPI / 25.4
QUIET = 4


def asset(aid: str) -> dict:
    return next(a for a in MEDIA["assets"] if a["id"] == aid)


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


N, CELLS = modules(QR.read_text(encoding="utf-8"))


def draw_code(im: Image.Image, box: tuple[int, int, int, int], ink, paper) -> None:
    """The canonical code in `box` (inclusive pixels), each module on whole pixels."""
    x0, y0, x1, y1 = box
    edge = lambda lo, hi, k: round(lo + k * (hi + 1 - lo) / N)
    d = ImageDraw.Draw(im)
    d.rectangle(box, fill=paper)
    for c, r in CELLS:
        d.rectangle((edge(x0, x1, c), edge(y0, y1, r), edge(x0, x1, c + 1) - 1, edge(y0, y1, r + 1) - 1), fill=ink)


def font_for(text: str, width: int) -> ImageFont.FreeTypeFont:
    size = 200
    while size > 8:
        f = ImageFont.truetype(FONT, size)
        if f.getbbox(text)[2] - f.getbbox(text)[0] <= width:
            return f
        size -= 1
    return ImageFont.truetype(FONT, 8)


def centred(d: ImageDraw.ImageDraw, text: str, f, cx: int, top: int) -> int:
    l, t, r, b = f.getbbox(text)
    d.text((cx - (l + r) // 2, top - t), text, font=f, fill="black")
    return top + (b - t)


def sticker() -> None:
    a = asset("sticker")
    im = Image.open(U / a["source"]).convert("RGB")
    draw_code(im, (189, 289, 610, 710), "white", (17, 17, 17))
    im.save(U / a["file"])


def label_symbol() -> None:
    a = asset("label-symbol")
    im = Image.open(U / a["source"]).convert("RGB")
    draw_code(im, (40, 323, 412, 694), "black", "white")
    im.save(U / a["file"], dpi=(DPI, DPI))


def label_wordmark() -> None:
    a = asset("label-wordmark")
    w = round(32 * MM)
    margin, gap = 40, 34
    name, address = MEDIA["marks"]["wordmark"], MEDIA["places"]["web"].removeprefix("https://www.").rstrip("/")
    fn, fa = font_for(name, w - 2 * margin), font_for(address, w - 2 * margin - 40)
    code = w - 2 * margin
    hn = fn.getbbox(name)[3] - fn.getbbox(name)[1]
    ha = fa.getbbox(address)[3] - fa.getbbox(address)[1]
    h = margin + hn + gap + code + gap + ha + margin
    im = Image.new("RGB", (w, h), "white")
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, w - 1, h - 1), outline="black")
    y = centred(d, name, fn, w // 2, margin) + gap
    draw_code(im, (margin, y, margin + code - 1, y + code - 1), "black", "white")
    centred(d, address, fa, w // 2, y + code + gap)
    im.save(U / a["file"], dpi=(DPI, DPI))


def label_strip() -> None:
    a = asset("label-strip")
    h = round(18 * MM)
    text = f'{MEDIA["marks"]["wordmark"]} · {MEDIA["places"]["web"].removeprefix("https://www.").rstrip("/")}'
    f = ImageFont.truetype(FONT, round(h * 0.55))
    l, t, r, b = f.getbbox(text)
    pad = round(h * 0.45)
    im = Image.new("RGB", (r - l + 2 * pad, h), "white")
    d = ImageDraw.Draw(im)
    d.text((pad - l, (h - (b - t)) // 2 - t), text, font=f, fill="black")
    im.save(U / a["file"], dpi=(DPI, DPI))


def main() -> None:
    for make in (sticker, label_symbol, label_wordmark, label_strip):
        make()
    for aid in ("sticker", "label-symbol", "label-wordmark", "label-strip"):
        a = asset(aid)
        print(f"{a['file']}: {Image.open(U / a['file']).size}, {a['form']}")


if __name__ == "__main__":
    main()
