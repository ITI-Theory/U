# [T]-Theory Sticker Assets

This directory is the canonical destination for sticker and QR assets. The
legacy sticker files remain in their current source locations until their
references and migration have been verified separately.

## The Sticker

`tt-sticker.tex` is the sticker's one source, as decided on 6 May and locked on 2 June 2026 (docs/PRINT.md): a black
circle; the `[T]` mark in IBM Plex Serif Bold with its microdot (a 0.5 pt void where the crossbar meets the stem,
visible only under magnification); the QR code to `https://www.t-theory.org/`, drawn by the `qrcode` package from the
address, white on black. `make -C lib/images/sticker` draws:

- `tt-sticker.pdf` -- the vector master.
- `tt-sticker.png` -- 800x800, transparent outside the circle, for screens.
- `tt-sticker-print.png` -- 800x800 on opaque white, for print.

Both PNGs decode to exactly `https://www.t-theory.org/` (OpenCV, read inverted: the code is white on black, as the
design has it; phone cameras read inverted codes). The earlier sticker (`tt-qr-github-t-theory.*`) set the mark in
Courier New and pointed at GitHub; it is kept for provenance only.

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
