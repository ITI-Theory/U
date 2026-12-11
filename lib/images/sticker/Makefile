# The [T]-Theory sticker (README.md): the author's printed sticker with the t-theory.org QR.
# The outputs are committed: title pages and cheat sheets include them from any build directory.
include ../../mk/paths.mk
PYTHON ?= python

.PHONY: all
all: tt-sticker-t-theory-org.png tt-sticker-t-theory-org-print.png

# the author's sticker as printed, its QR box repainted with the canonical QR
tt-sticker-t-theory-org.png tt-sticker-t-theory-org-print.png &: sticker.py tt-qr-github-t-theory.png tt-qr-github-t-theory-print.png tt-qr-t-theory-org.svg
	$(PYTHON) sticker.py
