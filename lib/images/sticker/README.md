# [T]-Theory Sticker Assets

This directory is the canonical destination for sticker and QR assets. The
legacy sticker files remain in their current source locations until their
references and migration have been verified separately.

## The Sticker

The sticker is the author's drawing as it was printed in May 2026 (the black circle, the thin `[T]` above, the QR below;
read on 10 August as the Vitruvian figure: the T the man, the brackets the square, the circle the circle). Only its QR
changes. `sticker.py` takes the printed PNGs (`tt-qr-github-t-theory.png`, `-print.png`) pixel for pixel, repaints
their QR box (x 189-610, y 289-710 of 800) black and draws the canonical QR (`tt-qr-t-theory-org.svg`) in it. The
PNGs, not the SVG, are the drawing: the SVG asks for Courier New bold, which the printed stickers do not show.
`make -C lib/images/sticker` writes:

- `tt-sticker-t-theory-org.png` -- 800x800, transparent outside the circle, for screens.
- `tt-sticker-t-theory-org-print.png` -- 800x800 on opaque white, for print.

Sherlock checks them with the others (`make -C sherlock presence`, registry/presence.yaml `qr_codes:`): each code is
decoded (OpenCV, then ZXing for the white-on-black stickers) against its place's address, and all of them are drawn on
one sheet, `bld/sherlock/qr-codes.png`, each with what it carries and its verdict.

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
