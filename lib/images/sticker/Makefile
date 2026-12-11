# The [T]-Theory sticker (README.md): one LaTeX source (tt-sticker.tex), its PDF and the PNGs drawn from it.
# The outputs are committed: title pages and cheat sheets include them from any build directory.
include ../../mk/paths.mk
XELATEX ?= xelatex
MAGICK ?= magick

.PHONY: all
all: tt-sticker.pdf tt-sticker.png tt-sticker-print.png

tt-sticker.pdf: tt-sticker.tex
	$(XELATEX) -interaction=nonstopmode -halt-on-error $<
	rm -f tt-sticker.aux tt-sticker.log

# screen: 800 x 800, transparent outside the circle (drawn at four times the size without anti-aliasing,
# then reduced, so that the QR's modules, each its own square in the PDF, show no seams)
tt-sticker.png: tt-sticker.pdf
	$(MAGICK) +antialias -density 1016 -background none $< -resize 800x800 $@

# print: the same on opaque white
tt-sticker-print.png: tt-sticker.pdf
	$(MAGICK) +antialias -density 1016 -background white $< -flatten -resize 800x800 $@
