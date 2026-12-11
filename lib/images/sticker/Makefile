# The [T]-Theory sticker (README.md): the author's original sticker with the t-theory.org QR.
# The outputs are committed: title pages and cheat sheets include them from any build directory.
include ../../mk/paths.mk
PYTHON ?= python

.PHONY: all
all: tt-sticker-t-theory-org.png

# the author's original sticker (the JPG), its QR box repainted with the canonical QR
tt-sticker-t-theory-org.png: sticker.py tt-qr-github-t-theory.jpg tt-qr-t-theory-org.svg
	$(PYTHON) sticker.py
