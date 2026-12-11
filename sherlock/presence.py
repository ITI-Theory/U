"""The programme's presence (ISS-109): do the places link to each other as they should?

    python sherlock/presence.py        # writes bld/sherlock/presence.md, media.json and media.png; exit 1 on a broken link

Reads registry/presence.yaml. For each place with a file: every place in `links_to` must be
linked (its URL, or a path to it) in that file, or it fails; every place in `should_link_to`
not yet linked is reported as a gap (not a failure). The attribution and the licence holder are
checked against registry/licences.yaml. No network: URLs are not fetched.

The media (TTLib.Media, read from TTLib/data/media.json): each asset's image is decoded (OpenCV, normal and inverted;
ZXing where OpenCV reads nothing, as for the white-on-black stickers); what each carries is written to
bld/sherlock/media.json, where sherlock/report/Media.lean decides it against TTLib (`make -C sherlock media`). Each must carry its
place's URL exactly, so a change of the web address cannot silently orphan a sticker or a
booklet. A code marked `printed` is already out in the world: its URL must keep working for good
(a redirect if the address ever moves). Without OpenCV the decode is reported as a gap. All the assets, each with
what it carries, are drawn on one sheet, bld/sherlock/media.png, for the eye.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import yaml

U = Path(__file__).resolve().parents[1]
OUT = U / "bld" / "sherlock" / "presence.md"


def linked(text: str, place: dict) -> bool:
    url = place.get("url", "").rstrip("/")
    bare = re.sub(r"^https?://(www\.)?", "", url)
    if bare and bare in text:
        return True
    # a relative link to the app from the web page
    return place.get("title") == "The Soma Machine" and re.search(r'href="\.?/?app/?"', text) is not None


def norm_url(u: str) -> str:
    return re.sub(r"^https?://(www\.)?", "", str(u or "")).rstrip("/").lower()


def decode_qr(path: Path) -> str | None:
    try:
        import cv2
    except ImportError:
        return None
    img = cv2.imread(str(path))
    if img is None:
        return ""
    det = cv2.QRCodeDetector()
    for im, pad in ((img, (255, 255, 255)), (255 - img, (0, 0, 0))):
        for s in (1, 2):
            x = cv2.resize(im, None, fx=s, fy=s, interpolation=cv2.INTER_NEAREST) if s > 1 else im
            v, _, _ = det.detectAndDecode(cv2.copyMakeBorder(x, 40, 40, 40, 40, cv2.BORDER_CONSTANT, value=pad))
            if v:
                return v
    try:
        import zxingcpp
    except ImportError:
        return ""
    found = zxingcpp.read_barcodes(cv2.imread(str(path)), try_invert=True)
    return found[0].text if found else ""


def qr_sheet(rows: list[tuple[str, str, str, bool]], out: Path) -> None:
    """One sheet of every asset: the image, its file, what it carries, and whether that is its address."""
    from PIL import Image, ImageDraw
    cell, cols = 260, 3
    sheet = Image.new("RGB", (cols * cell, ((len(rows) + cols - 1) // cols) * (cell + 70)), "white")
    draw = ImageDraw.Draw(sheet)
    for k, (f, got, want, good) in enumerate(rows):
        x, y = (k % cols) * cell, (k // cols) * (cell + 70)
        path = (U / f).resolve()
        if path.exists():
            im = Image.open(path).convert("RGBA")
            im.thumbnail((cell - 20, cell - 20))
            bg = Image.new("RGBA", im.size, "white")
            sheet.paste(Image.alpha_composite(bg, im).convert("RGB"), (x + 10, y + 10))
        draw.text((x + 10, y + cell - 4), Path(f).name, fill="black")
        draw.text((x + 10, y + cell + 12), got or "nothing readable", fill="black")
        draw.text((x + 10, y + cell + 30), ("OK  " if good else "WRONG  ") + ("wants " + want if want else "no code wanted"),
                  fill=(0, 120, 0) if good else (200, 0, 0))
    sheet.save(out)


def main() -> int:
    reg = yaml.safe_load((U / "registry" / "presence.yaml").read_text(encoding="utf-8"))
    lic = yaml.safe_load((U / "registry" / "licences.yaml").read_text(encoding="utf-8"))
    places = reg["places"]
    fails, gaps, ok = [], [], []
    if not str(lic.get("holder", "")).startswith(reg["holder"]):
        fails.append(f"holder: presence says {reg['holder']!r}, licences say {lic.get('holder')!r}")
    for pid, p in places.items():
        f = p.get("file")
        if not f:
            continue
        path = (U / f).resolve()
        if not path.exists():
            gaps.append(f"{pid}: its file {f} is not here (another repository not checked out?)")
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        for want in p.get("links_to", []):
            (ok if linked(text, places[want]) else fails).append(f"{pid} -> {want}" + ("" if linked(text, places[want]) else f": no link to {places[want].get('url')} in {f}"))
        for want in p.get("should_link_to", []):
            if not linked(text, places[want]):
                gaps.append(f"{pid} -> {want}: not linked yet ({places[want]['title']})")
            else:
                ok.append(f"{pid} -> {want}")
    printed, sheet, decoded = [], [], []
    media = json.loads((U / "TTLib" / "data" / "media.json").read_text(encoding="utf-8"))
    for a in media["assets"]:
        f, want = a["file"], a["address"] or ""
        path = (U / f).resolve()
        if not path.exists():
            gaps.append(f"media {a['id']}: {f} not here (another repository not checked out?)")
            continue
        got = decode_qr(path)
        decoded.append({"id": a["id"], "file": f, "carries": got})
        good = got is not None and (norm_url(got) == norm_url(want) if want else got == "")
        sheet.append((f, got or "", want, good))
        if got is None:
            gaps.append(f"media {a['id']}: not decoded (pip install opencv-python-headless)")
        elif want and a["status"] == "printed" and norm_url(got) == norm_url(want):
            printed.append(f"{got} ({f}): printed, so it must keep working for good")
    (OUT.parent / "media.json").write_text(json.dumps(decoded, indent=1) + "\n", encoding="utf-8")
    def cand(v):
        return "; ".join(f"{k}: {', '.join(map(str, x))}" for k, x in v.items()) if isinstance(v, dict) else ", ".join(map(str, v))
    out = ["# The programme's presence (ISS-109)", "", f"Attribution: {reg['attribution']}", "",
           f"## Failures ({len(fails)})", "", *([f"- {x}" for x in fails] or ["- none"]), "",
           f"## Gaps ({len(gaps)})", "", *([f"- {x}" for x in gaps] or ["- none"]), "",
           f"## Linked ({len(ok)})", "", *[f"- {x}" for x in ok], "",
           "## Printed codes (their URLs must never break)", "", *([f"- {x}" for x in printed] or ["- none"]), "",
           "## Not claimed yet (the author decides)", "",
           *[f"- {k}: {cand(v)}" for k, v in reg.get("candidates", {}).items() if k != "checked"], ""]
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(out), encoding="utf-8")
    if sheet:
        qr_sheet(sheet, OUT.parent / "media.png")
    print(f"bld/sherlock/presence.md: {len(ok)} linked, {len(gaps)} gaps, {len(fails)} failures; media: {len(sheet)} assets "
          f"decoded (bld/sherlock/media.json, media.png; Lean decides: make -C sherlock media)")
    for x in fails:
        print(f"  FAIL {x}")
    for x in gaps:
        print(f"  gap  {x}")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
