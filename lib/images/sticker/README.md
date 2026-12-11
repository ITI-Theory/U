# [T]-Theory Sticker Assets

This directory is the canonical destination for sticker and QR assets. The
legacy sticker files remain in their current source locations until their
references and migration have been verified separately.

## The Media (TTLib.Media, the one place)

What [T]-Theory puts into the world as a sign is listed once, in `TTLib/Media.lean`: the two marks (`[T]`, the symbol;
`[T]-Theory`, the wordmark) and where each is used, every sticker, label and QR code with the address it must carry
and its status (current; printed, so its address must keep working; provenance), the mark's dated story with its
evidence, and the short printed texts. `make ttlib` writes it to `TTLib/data/media.json`.

The drawings are the author's: the round sticker, `tt-qr-github-t-theory.jpg` (28 May 2026: a black square, the circle
defined in it by a white line, the thin `[T]`, the QR), and the label, `paper/figures/t-theory-label-pt900.png` (16 May
2026, for the Brother PT-P900Wc). A new drawing keeps them and changes only the code. `make -C lib/images/sticker`
(`media.py`) draws, from TTLib's data and the canonical code (`tt-qr-t-theory-org.svg`):

- `tt-sticker-t-theory-org.png` -- the round sticker, the symbol (the author's JPG, its code's box repainted).
- `tt-label-symbol.png` -- label A, the symbol and the code (the author's label, its code's box repainted); 36 mm tape.
- `tt-label-wordmark.png` -- label B, the wordmark, the code and `t-theory.org`; 36 mm tape (TZe-S261).
- `tt-label-strip.png` -- label C, the wordmark and the address on one line, no code; 24 mm tape (TZe-251).

The labels are 360 dpi: in P-touch Editor, Insert, Image. `make -C sherlock media` decodes every asset (OpenCV, then
ZXing for white on black) and Lean decides each against TTLib (`sherlock/report/Media.lean`); all of them are drawn on
one sheet, `bld/sherlock/media.png`, each with what it carries and its verdict. The PNGs and SVG made from the JPG
later lost the square and the line (the SVG asks for a bold `[T]`, declares `xmlns` twice and does not parse): kept as
printed provenance.

## Current Custom-Domain QR Assets

All three files encode `https://www.t-theory.org/`:

- `tt-qr-t-theory-org.svg` -- editable SVG master.
- `tt-qr-t-theory-org.png` -- 800x800 sRGB screen variant.
- `tt-qr-t-theory-org-print.png` -- 800x800 sRGB opaque print variant.

The SVG was generated with the maintained `qrcode` npm package using a
four-module quiet zone and black modules on white. PNG variants were rendered
from that SVG with `rsvg-convert` and ImageMagick. A local ZXing decode of the
screen PNG confirmed the exact payload `https://www.t-theory.org/`; it does not
yet replace any live sticker artwork.

## Preserved GitHub-Target Assets

The `tt-qr-github-t-theory.*` files preserve the prior sticker family, whose QR
target is `https://github.com/ITI-Theory`. They were moved here from
`paper/figures/` after the custom-domain family was committed, with the
byte-identical former `books/T-Theory/t-theory-sticker.png` removed. Live
renderers now use the `tt-qr-t-theory-org-*` assets.

## Related Work

- [Current print specification](../../../paper/archive/PRINT-SPEC.md) records
  the original sticker design and its former GitHub-organization QR target.
- [ISS-032](../../../ISSUES.md#iss-032-t-theoryorg-landing-page-and-sticker-qr-destination--open)
  tracks the custom-domain landing page, scan validation, and later migration
  of legacy sticker assets into this directory.
- [ISS-033](../../../ISSUES.md#iss-033-archive-publication-and-print-context-curation--open)
  tracks curation of useful durable material currently held in the paper
  archive.
