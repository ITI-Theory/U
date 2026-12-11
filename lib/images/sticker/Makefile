# The [T]-Theory sticker (README.md): the author's drawing with the t-theory.org QR, and the PNGs drawn from it.
# The outputs are committed: title pages and cheat sheets include them from any build directory.
include ../../mk/paths.mk
PYTHON ?= python
RSVG ?= rsvg-convert

.PHONY: all
all: tt-sticker-t-theory-org.svg tt-sticker-t-theory-org.png tt-sticker-t-theory-org-print.png

# the author's sticker, its QR squares replaced by the canonical QR's
tt-sticker-t-theory-org.svg: sticker.py tt-qr-github-t-theory.svg tt-qr-t-theory-org.svg
	$(PYTHON) sticker.py

# screen: 800 x 800, transparent outside the circle
tt-sticker-t-theory-org.png: tt-sticker-t-theory-org.svg
	$(RSVG) -w 800 -h 800 $< -o $@

# print: the same on opaque white
tt-sticker-t-theory-org-print.png: tt-sticker-t-theory-org.svg
	$(RSVG) -w 800 -h 800 -b white $< -o $@
