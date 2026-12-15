# [T]-Theory books Makefile: Make + pandoc defaults + Lua filters
include ../../lib/mk/paths.mk
# Shared filters for programme citations (every book that runs citeproc).
PROGRAMME_REFS := ../../lib/format/programme-refs.lua ../../lib/format/unicode-glyphs.lua ../../registry/papers.yaml
BLD := $(BOOKS_BLD)
# What every build reads first: the includes, TTLib's macros and its data (a changed level or value rebuilds them).
TTLIB_IN := ../../lib/format/include.lua ../../lib/format/ttlib.lua ../../lib/format/visualize-reader.lua $(wildcard ../../TTLib/data/*.json)
# The cheat sheets' Sherlock HUD prints each book's affidavit in brief (ISS-169), written by `make -C sherlock aff`.
HUD := $(wildcard ../../bld/usc/hud.json)
# TeX and filters shared by the book, volume and omnibus builds: a change must rebuild them.
BOOK_TEX := ../../lib/format/licence.lua ../../registry/licences.yaml ../../lib/format/ttheory-titlepage.tex ttheory-packages.tex ../../paper/journal.tex ../../lib/format/breakable-tokens.lua ../../lib/format/visualize.lua ../../lib/format/visualize-reader.lua ../../lib/visualize/render.py $(TTLIB_IN)
# The sources the books and volumes print: the books themselves and the papers they embed with
# {{AddPaper}} (canonical c: and fractal f: papers). Without these an edited paper never rebuilt
# the volumes (14 Oct: P2's corrections missing from the omnibus).
BOOK_TEX += $(wildcard */*.md) $(wildcard ../../paper/soma/*/*.md)
# The Lean model's export (ISS-141): each book's "ledger against the model" (lib/format/model.lua).
BOOK_TEX += ../../lib/format/model.lua $(wildcard ../../bld/usc/model.json)
# The bibliography citeproc reads: a new or corrected entry rebuilds the books.
BOOK_TEX += ../../paper/bibliography.bib
# The sticker on title pages and cheat sheets (TTLib.Media), redrawn from the author's original when it changes.
STICKER := ../../lib/images/sticker/tt-sticker-t-theory-org.png
BOOK_TEX += $(STICKER)
# What an HTML edition reads besides its own book: TTLib's data, the model's export, the bibliography.
BOOK_DATA := $(TTLIB_IN) ../../lib/format/model.lua $(wildcard ../../bld/usc/model.json) ../../paper/bibliography.bib
PANDOC ?= pandoc
ifeq ($(OS),Windows_NT)
GS ?= gswin64c
else
GS ?= gs
endif

DOMAINS := gateway physics complex-systems formal-mathematics \
           neuroscience consciousness computer-science \
           music-arts clinical-psychology psychiatry-asd \
           social-science geophysics law ppe economics
BOOKLET_DOMAINS := $(subst consciousness,philosophy,$(DOMAINS))
SOURCE_BOOK_IDS := gateway physics complex-systems formal-mathematics \
                   neuroscience computer-science music-arts clinical-psychology \
                   psychiatry-asd social-science geophysics law ppe economics \
                   philosophy
SOURCE_BOOK_PDFS := $(SOURCE_BOOK_IDS:%=$(BLD)/book-%.pdf)
ALL_BOOKLET_PAGES := $(foreach domain,$(BOOKLET_DOMAINS),$(addprefix $(BLD)/booklet-$(domain)-,$(addsuffix .pdf,1 2 3 4)))

.PHONY: evolution background astrophysics-cosmology all pdf html booklets fractal-thesis omnibus vol1 vol2 vol3 \
        html-all check clean help FORCE $(DOMAINS:%=book-%)
.SECONDARY: $(ALL_BOOKLET_PAGES)
.SECONDEXPANSION:

all: pdf

pdf: $(DOMAINS:%=$(BLD)/book-%.pdf)
	@echo "All 15 fractal books built in $(BLD)."

booklets: $(BOOKLET_DOMAINS:%=$(BLD)/booklet-%.pdf)
	@echo "All domain booklets built in $(BLD)."

html: $(BLD)/book-gateway.html $(BLD)/book-physics.html $(BLD)/booklet-gateway.html
	@echo "HTML samples built in $(BLD)."

# every book's HTML edition (ISS-152: the library reads them in the Soma Machine)
html-all: $(DOMAINS:%=$(BLD)/book-%.html)
	@echo "All $(words $(DOMAINS)) books' HTML editions built in $(BLD)."

fractal-thesis: omnibus
	@echo "T-Theory fractal thesis built."

omnibus: $(BLD)/ttheory-omnibus.pdf
	@echo "T-Theory omnibus built."

vol1: $(BLD)/ttheory-vol1.pdf
	@echo "T-Theory Vol I: Cosmos and Matter built."

vol2: $(BLD)/ttheory-vol2.pdf
	@echo "T-Theory Vol II: Mind and Body built."

vol3: $(BLD)/ttheory-vol3.pdf
	@echo "T-Theory Vol III: Culture and Society built."

$(DOMAINS:%=book-%): book-%: $(BLD)/book-%.pdf
	@echo "Built: $<"

$(BLD):
	mkdir -p "$@"

$(BLD)/noir-page.pdf: noir-page.md defaults/noir-pdf.yaml noir-header.tex | $(BLD)
	$(PANDOC) $< --defaults=defaults/noir-pdf.yaml --output=$@
	@echo "Built: $@"

$(STICKER): ../../lib/images/sticker/media.py ../../TTLib/data/media.json ../../lib/images/sticker/tt-qr-github-t-theory.jpg ../../lib/images/sticker/tt-qr-t-theory-org.svg
	$(MAKE) -C ../../lib/images/sticker

# A book's affidavit re-frozen after the book changed leaves the HUD stale until `make -C sherlock aff` rewrites it:
# stop rather than print the old affidavit on the cheat sheet (and in the book, which embeds it).
.PHONY: hud-fresh
hud-fresh:
	@stale="$$(find . -name 'book-*.aff' -newer ../../bld/usc/hud.json 2>/dev/null)"; \
	if [ -n "$$stale" ]; then echo "bld/usc/hud.json is older than:" $$stale; echo "Run: make -C sherlock aff"; exit 1; fi

$(BLD)/booklet-%.pdf: $$(wildcard */booklet-$$*.md) $$(wildcard */booklet-$$*-body.md) booklet/booklet_body.md format/cheatsheet-header.tex defaults/booklet-pdf.yaml ../../lib/format/macros.lua $(TTLIB_IN) $(HUD) $(STICKER) | $(BLD) hud-fresh
	$(PANDOC) $< --defaults=defaults/booklet-pdf.yaml --output=$@
	@echo "Built domain booklet: $@"

$(BLD)/booklet-%.html: $$(wildcard */booklet-$$*.md) $$(wildcard */booklet-$$*-body.md) booklet/booklet_body.md defaults/booklet-html.yaml ../../lib/format/macros.lua ../../lib/format/site.css $(TTLIB_IN) $(HUD) | $(BLD) hud-fresh
	$(PANDOC) $< --defaults=defaults/booklet-html.yaml --output=$@
	@echo "Built domain booklet HTML: $@"

define BOOKLET_PAGE_RULE
$(filter %-$(1).pdf,$(ALL_BOOKLET_PAGES)): $(BLD)/booklet-%-$(1).pdf: $(BLD)/booklet-%.pdf | $(BLD)
	$(GS) -sDEVICE=pdfwrite -dCompatibilityLevel=1.5 -dNOPAUSE -dBATCH -dFirstPage=$(1) -dLastPage=$(1) -sOutputFile=$$@ $$<
	@echo "Prepared booklet page $(1): $$@"
endef
$(foreach page,1 2 3 4,$(eval $(call BOOKLET_PAGE_RULE,$(page))))

$(BLD)/book-gateway.pdf: gateway/book-gateway.md $(BLD)/noir-page.pdf $(BLD)/booklet-gateway.pdf defaults/gateway-pdf.yaml $(BOOK_TEX) filters/ttheory-direct.lua ../../lib/format/macros.lua format/gateway-template.tex $(PROGRAMME_REFS) | $(BLD)
	$(PANDOC) $< --defaults=defaults/gateway-pdf.yaml --variable=gateway-noir="$(abspath $(BLD)/noir-page.pdf)" --output=$@
	@echo "Built Gateway book: $@"

$(filter-out $(BLD)/book-gateway.pdf $(BLD)/book-philosophy.pdf,$(SOURCE_BOOK_PDFS)): $(BLD)/book-%.pdf: $$(wildcard */book-$$*.md) $(BLD)/booklet-%.pdf defaults/book-pdf.yaml $(BOOK_TEX) filters/ttheory-direct.lua ../../lib/format/macros.lua $(PROGRAMME_REFS) | $(BLD)
	$(PANDOC) $< --defaults=defaults/book-pdf.yaml --toc --output=$@
	@echo "Built domain book: $@"

$(BLD)/book-philosophy.pdf: philosophy/book-philosophy.md $(BLD)/booklet-philosophy.pdf defaults/book-pdf.yaml $(BOOK_TEX) filters/ttheory-direct.lua ../../lib/format/macros.lua $(PROGRAMME_REFS) | $(BLD)
	$(PANDOC) $< --defaults=defaults/book-pdf.yaml --toc --output=$@
	@echo "Built domain book: $@"

$(BLD)/book-consciousness.pdf: philosophy/book-philosophy.md $(BLD)/booklet-philosophy.pdf defaults/book-pdf.yaml $(BOOK_TEX) filters/ttheory-direct.lua ../../lib/format/macros.lua | $(BLD)
	$(PANDOC) $< --defaults=defaults/book-pdf.yaml --toc --output=$@
	@echo "Built domain book: $@ (from philosophy source)"

$(BLD)/book-consciousness.html: philosophy/book-philosophy.md defaults/book-html.yaml filters/ttheory-direct.lua ../../lib/format/macros.lua ../../lib/format/site.css $(BOOK_DATA) | $(BLD)
	$(PANDOC) $< --defaults=defaults/book-html.yaml --output=$@
	@echo "Built domain book HTML: $@ (from philosophy source)"

$(BLD)/book-%.html: $$(wildcard */book-$$*.md) defaults/book-html.yaml filters/ttheory-direct.lua ../../lib/format/macros.lua ../../lib/format/site.css $(BOOK_DATA) | $(BLD)
	$(PANDOC) $< --defaults=defaults/book-html.yaml --output=$@
	@echo "Built domain book HTML: $@"

$(BLD)/ttheory-vol%.pdf: defaults/assembly.md defaults/vol%.yaml defaults/volume-pdf.yaml $(BOOK_TEX) defaults/fractal-manifest.yaml filters/ttheory-assemble.lua $(BLD)/noir-page.pdf $(ALL_BOOKLET_PAGES) $(PROGRAMME_REFS) | $(BLD)
	$(PANDOC) defaults/assembly.md --defaults=defaults/vol$*.yaml --output=$@
	@echo "Built: $@"

$(BLD)/ttheory-omnibus.pdf: defaults/assembly.md defaults/omnibus.yaml defaults/omnibus-pdf.yaml $(BOOK_TEX) defaults/fractal-manifest.yaml filters/ttheory-assemble.lua $(BLD)/noir-page.pdf $(ALL_BOOKLET_PAGES) $(PROGRAMME_REFS) | $(BLD)
	$(PANDOC) defaults/assembly.md --defaults=defaults/omnibus.yaml --output=$@
	@echo "Built: $@"

# The Evolution, Book 0 of the series (ISS-133): the chats condensed, public; its chronicle is generated from the chat models
# (`chats.py chronicle`, from the private Me/chats). Not in `pdf` while it is drafted.
evolution: $(BLD)/book-evolution.pdf

$(BLD)/book-evolution.pdf: evolution/book-evolution.md defaults/evolution-pdf.yaml defaults/book-pdf.yaml filters/chronicle.lua ../../bld/sherlock/chronicle.json $(BOOK_TEX) $(PROGRAMME_REFS) | $(BLD)
	$(PANDOC) $< --defaults=defaults/evolution-pdf.yaml --output=$@
	@echo "Built: $@"

# Background (ISS-134): the chats by concept, the course's companion; same data as The Evolution (Book 0, the
# author 10 Dec: "phase dot compressed is naturally book 0").
background: $(BLD)/book-background.pdf

$(BLD)/book-background.pdf: background/book-background.md defaults/background-pdf.yaml defaults/book-pdf.yaml filters/chronicle.lua ../../bld/sherlock/chronicle.json $(BOOK_TEX) $(PROGRAMME_REFS) | $(BLD)
	$(PANDOC) $< --defaults=defaults/background-pdf.yaml --output=$@
	@echo "Built: $@"

# Astrophysics and Cosmology (ISS-114): the levels above the planet. Built on its own, without a booklet, until its
# place in the series (number, volume, cheat sheet) is decided.
astrophysics-cosmology: $(BLD)/book-astrophysics-cosmology.pdf

$(BLD)/book-astrophysics-cosmology.pdf: astrophysics-cosmology/book-astrophysics-cosmology.md defaults/book-pdf.yaml $(BOOK_TEX) filters/ttheory-direct.lua ../../lib/format/macros.lua $(PROGRAMME_REFS) | $(BLD)
	$(PANDOC) $< --defaults=defaults/book-pdf.yaml --toc --output=$@
	@echo "Built: $@"

# The chronicle is rebuilt when what it reads changes: the chats' affidavits (Me, beside U) and chats.py.
CHRONICLE_SRC := $(wildcard ../../../../Me/chats/affidavits/*.aff) $(wildcard ../../../../Me/chats/affidavits/phase-dot/*.aff) ../../sherlock/chats.py
../../bld/sherlock/chronicle.json: $(CHRONICLE_SRC)
	cd ../.. && $(PYTHON) sherlock/chats.py chronicle

# Compatibility target names for callers that have not yet been repointed to $(BLD).
bld/%.pdf: $(BLD)/%.pdf
	@echo "Built: $<"

check:
	$(PANDOC) --version
	@echo "T-Theory build toolchain available."

clean:
	rm -rf "$(BLD)"

help:
	@echo "Targets: all pdf html booklets vol1 vol2 vol3 omnibus fractal-thesis book-<domain> check clean"
	@echo "Outputs are written to $(BLD)"

FORCE:
