# The [T]-Theory media (README.md): the drawings TTLib.Media lists, made from the author's originals.
# The outputs are committed: title pages, cheat sheets and Dist include them from any build directory.
include ../../mk/paths.mk
PYTHON ?= python
DRAWINGS := tt-sticker-t-theory-org.png tt-label-symbol.png tt-label-wordmark.png tt-label-strip.png

.PHONY: all
all: $(DRAWINGS)

# TTLib's media (the marks, the assets, the address), the author's sticker and label, the canonical code
$(DRAWINGS) &: media.py ../../../TTLib/data/media.json tt-qr-github-t-theory.jpg ../../../paper/figures/t-theory-label-pt900.png tt-qr-t-theory-org.svg
	$(PYTHON) media.py
