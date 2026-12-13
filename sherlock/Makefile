# Sherlock: a document's claims (an affidavit) checked against its own numbers
# and against OpenCyc, in Lean 4 + Aesop (ISS-055; paper SH1).
#
# OpenCyc comes from NextKB (Northwestern QRG, CC BY 4.0): CycL with one file
# per microtheory. gen_krf.py writes one Lean module per microtheory into
# bld/sherlock/lean/CycKB (generated, never committed); each microtheory stays
# a scope, so a contradiction stays inside it. The OWL route (OpenCyc repaired
# to OWL 2 DL) lives in the private U.Ops repo.

include ../lib/mk/paths.mk

KB  := $(BLD)/sherlock/lean
RAW := $(BLD)/sherlock/raw
LOG := $(BLD)/sherlock/lake.log
NEXTKB_URL := https://www.qrg.northwestern.edu/nextkb/nextkb_files_20190107.zip
NEXTKB_ZIP := $(RAW)/nextkb_files_20190107.zip
NEXTKB_SHA := 5489856b64c9db1c69965ecb6a9a82382ddffd3fdf76c571b8bbde97405d7b79

.PHONY: bignames lowlevel media usm audio citations ttlib-index usm-bridge refcheck reading cycids subjects semtrans-check generators anymap geotime moviefacts sitemap thinkers before-after bait-floors book-floors nlm-pack names devgraph footprint how cite chat-pages chat-markup usc-lsp layer-check equations-match ai-use cover-letters counts-check axioms usm-links field-readings export spans side graph contract usm-data verification usc issues tags links app-audit usm equations method backtests fishing chats writers studio help fetch lean-gen lean affidavits all clean check ledger delta rules-gen types towers readings readings-lean skyline clinical level-types leakage grammar impact presence model rivals bofh standalone gallery privacy provenance features views

help:
	$(info Sherlock (ISS-055), outputs in bld/sherlock/)
	$(info   fetch       download NextKB into bld/sherlock/raw and check SHA-256)
	$(info   lean-gen    NextKB to Lean, one module per microtheory (MT="BiologyMt ..." limits it))
	$(info   lean        build the core and all microtheories, one Lean process at a time (hours, several GB))
	$(info   affidavits  check the affidavits in Affidavits/, after lean; then check and ledger; reports in bld/sherlock/)
	$(info   typed-counts every number typed before what the model counts, decided against TTLib (bld/sherlock/typed-counts.txt))
	$(info   inventory   every .py and .yaml sorted: theory, Sherlock's, app, record, Python deciding or moving files)
	$(info   aff         every .aff affidavit (U and Dist) checked by Lean; affidavits.md, values.md, palace.json, bld/usc/affidavits.json)
	$(info   check       names, then aff, then the equations' findings)
	$(info   ledger      documents' claims about the programme's Lean (all affidavits' documents, or LEDGER_DOCS=...); ledger.md)
	$(info   delta       ID=<affidavit> [REV=...]: what an edit did to its claims; delta-<ID>.md)
	$(info   rules-gen   OpenCyc's Horn rules to Lean (CycRules), no facts rebuild)
	$(info   types       the concept registry's OpenCyc classes as Lean types (SLICE=1: axioms, seconds; else proofs from the KB))
	$(info   level-types the levels as OpenCyc classes; concepts typed against them (WRITE=1: recompute the verdicts))
	$(info   leakage     model objects said to be body parts (OpenCyc's), no map stated (ISS-094))
	$(info   grammar     the app's pictures against the model, both ways: the chocolate-bar test (ISS-104))
	$(info   impact      where the programme could have an impact: Penrose's chapters x evidence x doubts (bld/sherlock/impact.md; ISS-106))
	$(info   presence    the web site, GitHub, the app and the notebook link to each other (registry/presence.yaml; ISS-109))
	$(info   bignames    kernel-verified paper claims whose words are bigger than their proofs, to read (ISS-177))
	$(info   lowlevel    the papers' and books' Lean citations against the axioms and the model's states (ISS-177))
	$(info   media       every sticker, label and QR code carries what TTLib.Media says; all on one sheet, bld/sherlock/media.png)
	$(info   rivals      the Dark Matter Lord: claims whose simpler rival is never named (registry/rivals.yaml; ISS-094))
	$(info   bofh        the BOFH: feelings on levels that cannot feel; jargon with no bridge for the general reader (ISS-094))
	$(info   standalone  every cheat sheet stands on its own: identity, its own words, its own references)
	$(info   gallery     every picture in A Gallery of Thoughts is the programme's own (ISS-097))
	$(info   issues      ISSUES.md as a Lean model: the format's rules, loose ends, the author's desk (Issue/, IssueQueries; ISS-126))
	$(info   usc         USC's findings for every editor, fast (no Lean): tag errors, untriaged tags, the method's open assumptions -> bld/sherlock/usc.txt (ISS-132))
	$(info   tags        the {{usc:...}} tags in the originals (chats, ISSUES.md): checked, as Lean, joined to the issues (ISS-126))
	$(info   equations   every equation of the papers, books and levels, classed and matched to its Lean (ISS-128; minutes))
	$(info   usm         the USM's model: registry/usm.yaml, THE RULES in Lean, usm.json for the app (ISS-160))
	$(info   usm-options the USM's options from 4D up, what each shows, which papers nothing shows (ISS-127))
	$(info   reading     papers read against the books: each once, anchors standing, counts (ISS-161))
	$(info   cycids      OpenCyc by ID: the two OWL files one structure (Lean); the thought concepts' IDs (ISS-161/162))
	$(info   audio       a leg's audio in tabs: its direction, the gate, the versions, on the USM's journeys (ISS-164))
	$(info   citations   references listed and never cited, per paper, in all three citation forms (ISS-130))
	$(info   ttlib-index where each TTLib id is cited: documents, lines, link targets (bld/usc/ttlib-index.json; ISS-168))
	$(info   refcheck    every bibliography entry against Crossref: DOIs that point at another work, entries not found (ISS-130))
	$(info   subjects    when is a level a subject: the profiles under each philosophy's test (ISS-163))
	$(info   app-audit   USC on the Soma Machine: screenshots, OCR, the page's text, checked in Lean (LEVELS="..."; Windows OCR; ISS-127))
	$(info   links       the linker: papers, issues, chats and the method's rows in one graph; what nothing links to (ISS-126))
	$(info   chats       the chats as Lean models: Me/chats and their affidavits (FILES="..." limits it); private, built in bld/)
	$(info   method      the method's model: P3's co-identification rows, scope labels and the loop (Method/, MethodQueries; ISS-126))
	$(info   backtests   the system on known history first: Einstein 1905 (backtests/, Lean with U's Mathlib; ISS-126))
	$(info   fishing     the method on [T]-Theory: gravity in the USF (Fishing/, Lean with U's Mathlib; the ledger and the bait; ISS-126))
	$(info   bait-floors the bait from the floor type (TTLib/Chapters/Reading.lean), remade when it changes; fishing starts from it)
	$(info   privacy     what is private stays private: Phase Dot, H-AL's answers, the film notes (needs Me; ISS-116))
	$(info   provenance  whose emotions a score carries, and whether the author has attested it (ISS-115))
	$(info   features    every Soma Machine feature tagged science or show, and the author's approvals (ISS-095))
	$(info   views       levels of visualisation by viewer: what has a view, what is a gap (ISS-098))
	$(info   readback    REC=<recording.wav> SCORE=<id>: does a recording carry the score? (ISS-115))
	$(info   model       the high-level model of [T]-Theory: its pointers resolve, its labels hold (registry/model.yaml; ISS-108))
	$(info   neighbours  the Wizard: OpenCyc neighbours of the concepts that no paper or book names (ISS-092))
	$(info   towers      the programme's Lean exported for the city of code (bld/sherlock/towers.json; about 25 min))
	$(info   clinical    sentences claiming a clinical effect with no hedge or evidence label (bld/sherlock/clinical.md; seconds))
	$(info   readings    sentences read as OpenCyc facts through NextKB's FrameNet translations, checked (bld/sherlock/readings.md; ISS-088))
	$(info   anymap      the Any map: how much of OpenCyc's located things the machine shows (Lean; ISS-155))
	$(info   skyline     OpenCyc's facts per microtheory for the city's horizon (bld/sherlock/skyline.json; after lean-gen, seconds))
	$(info   export      the [T]-Theory model as JSON: every claim's state, every ledger's verdicts (bld/usc/model.json; ISS-136))
	$(info   spans       where each modelled row is in its document, for the editors and the HTML (bld/usc/spans.json; ISS-136))
	$(info   side        each document beside the model, row by row (bld/usc/side/index.html; ISS-136))
	$(info   cite        each document's claims against the model, at their lines (bld/sherlock/cite.txt; ISS-141))
	$(info   how         how USC works, as Lean: its steps in order, held to this Makefile (sherlock/UscHow.lean; ISS-126))
	$(info   chat-pages  the chats as a reference: a page per chat, its threads and their fates (bld/usc/chats/index.html; ISS-136))
	$(info   chat-markup one chat marked up by its threads, CHAT=STAMP (bld/usc/chat/STAMP.html, private; ISS-136))
	$(info   graph       the claim graphs: what rests on a refuted claim, each document's ledger (bld/usc/graph/*.svg; ISS-136))
	$(info   usm-data    the app's data from the model: W8 and the mechanisms, the hall's doors (apps/.../public/model/; ISS-141))
	$(info   book-floors each book's ledger row on a floor (registry/book-floors.yaml) and the DOMAINS panel's layers (ISS-141))
	$(info   names       the products' names: USF the Universal Somatic Field, USM the Soma Machine (sherlock/names.py))
	$(info   nlm-pack    NotebookLM packs: one Markdown source each, a USC manifest and an open agenda (registry/nlm-packs.yaml, bld/nlm/; ISS-127))
	$(info   usc-lsp     USC's language server, checked as an editor uses it (sherlock/usc_lsp.py; ISS-129))
	$(info   equations-match each master equation in a normal form against the model's sign (bld/sherlock/equations-match.txt; ISS-128))
	$(info   ai-use      each paper's AI-use declaration, and the commits it is written from (bld/sherlock/ai-use.md; ISS-137))
	$(info   cover-letters each paper's cover letter, from its affidavit and its model (bld/sherlock/cover-letters/; ISS-137))
	$(info   counts-check lib/format/counts.lua on its fixture: a count in prose read from the build that made it (ISS-131))
	$(info   usm-links   every figure's usm= view is one the Soma Machine has (bld/sherlock/usm-links.txt; ISS-127))
	$(info   axioms      the axioms: what each assumes, which document says it, what rests on it (docs/AXIOMS.md; ISS-141))
	$(info   layer-check the layer compiler on a layer of every kind: a guest's proof, sorry, a disproof (sherlock/layer.py; ISS-142))
	$(info   field-readings where a publication chooses the field equation's reading (bld/sherlock/field-readings.md; ISS-142))
	$(info   contract    the visualisation contract: the core's concepts against the Soma Machine (shown, missing, unbacked; ISS-127))
	$(info   verification the verification report from the export (docs/VERIFICATION.md, bld/usc/verification.html; ISS-141))
	$(info   all         fetch lean-gen rules-gen lean affidavits)
	@:

all: fetch lean-gen rules-gen lean affidavits

fetch:
	mkdir -p "$(RAW)"
	[ -f "$(NEXTKB_ZIP)" ] || curl -sSL -o "$(NEXTKB_ZIP)" "$(NEXTKB_URL)"
	echo "$(NEXTKB_SHA)  $(NEXTKB_ZIP)" | sha256sum -c -

lean-gen:
	$(PYTHON) gen_krf.py "$(NEXTKB_ZIP)" "$(KB)" $(MT)

# One Lean process at a time (Lake has no job limit, and the big microtheories
# need several GB each): modules smallest first (big microtheories come in parts
# of 8,000 facts), then the part-importing modules, the root and the queries.
lean:
	lake build Cyc CycKB.Mts
	@for f in $$(ls -Sr "$(KB)/CycKB"/*.lean); do \
	  head -n 1 $$f | grep -q '^-- parts' && continue; \
	  m=CycKB.$$(basename $$f .lean); \
	  [ -f .lake/build/lib/lean/CycKB/$$(basename $$f .lean).olean ] && continue; \
	  echo "lean $$m ($$(du -h $$f | cut -f1))"; \
	  LEAN_NUM_THREADS=2 lake build $$m > "$(LOG)" 2>&1 || { tail -n 30 "$(LOG)"; exit 1; }; tail -n 1 "$(LOG)"; \
	done
	lake build CycKB Queries

# One affidavit at a time: each imports all of UniversalVocabularyMt.
affidavits:
	@for f in $$(find Affidavits -name '*.lean' | sort); do \
	  m=$$(echo $${f%.lean} | tr / .); echo "lean $$m"; \
	  LEAN_NUM_THREADS=2 lake build $$m > "$(LOG)" 2>&1 || { tail -n 30 "$(LOG)"; exit 1; }; tail -n 1 "$(LOG)"; \
	done
	lake build Affidavits
	$(MAKE) check
	$(MAKE) ledger

# The affidavits (every .aff, checked by Lean: `aff`), then the equations' findings against them.
check: names aff
	cd .. && $(PYTHON) sherlock/equations.py

# Documents' claims about the programme's own Lean: every document with an affidavit
# (bld/usc/affidavits.json, after `aff`), or LEDGER_DOCS=... paper sources.
LEDGER_DOCS ?=
ledger:
	cd .. && $(PYTHON) sherlock/ledger.py extract $(patsubst ../%,%,$(LEDGER_DOCS))
	cd .. && $(PYTHON) sherlock/ledger.py judge
	cd .. && $(PYTHON) sherlock/ledger.py report

# What an edit did to an affidavit: make delta ID=zoomable-somatic-field [REV=...]
delta:
	cd .. && $(PYTHON) sherlock/delta.py $(ID) $(if $(REV),--rev $(REV),)

# The programme's Lean for the Soma Machine's city of code (ISS-071): one Lean process per module.
towers:
	cd .. && $(PYTHON) sherlock/towers.py

skyline:
	cd .. && $(PYTHON) sherlock/skyline.py

readings:
	cd .. && $(PYTHON) sherlock/semtrans.py build
	cd .. && $(PYTHON) sherlock/readings.py report
	cd .. && $(PYTHON) sherlock/readings.py qp

readings-lean:
	cd .. && $(PYTHON) sherlock/readings.py lean
	LEAN_NUM_THREADS=2 lake build CycReadings.Slice

clinical:
	cd .. && $(PYTHON) sherlock/clinical.py

# One set of types (ISS-063): each level's OpenCyc class and what it can bear; the app reads the verdicts.
neighbours:
	$(PYTHON) neighbours.py

leakage:
	$(PYTHON) leakage.py

grammar:
	$(PYTHON) visual_grammar.py
	$(PYTHON) sound_grammar.py

impact:
	$(PYTHON) impact.py

presence:
	$(PYTHON) presence.py

# The media (TTLib.Media, the one place): presence.py decodes every sticker, label and code; Lean decides each against
# TTLib; bld/sherlock/media.png shows them all.
# The low-level claims (ISS-177, audits 1 and 2): every paper/proofs declaration the papers and books name, against the
# axioms Lean computed for it (after `towers`) and the model's states; Lean decides.
# Big names, small proofs (ISS-177, audit 4): each kernel-verified paper claim's proof weight against the words of
# its text, lightest first, to be read (after `make lean-seq` built TTLib.Tools.Export).
bignames:
	cd .. && LEAN_NUM_THREADS=2 lake env lean sherlock/report/BigNames.lean

lowlevel:
	$(PYTHON) leancites.py
	cd .. && LEAN_NUM_THREADS=2 lake env lean sherlock/report/LowLevel.lean

media: presence
	cd .. && LEAN_NUM_THREADS=2 lake env lean sherlock/report/Media.lean

rivals:
	$(PYTHON) rivals.py

# The Writers' Room (ISS-123): four authors by four reader levels, scored and compared (Me/writers, private)
writers:
	$(PYTHON) writers.py check
	$(PYTHON) writers.py report

# A Live set against the studio standard (ISS-120): SET=<set.als> (default the newest in the Live folder), TRACKS=<regex>
studio:
	$(PYTHON) studio.py --self-test
	$(PYTHON) studio.py $(if $(SET),"$(SET)",) $(if $(TRACKS),--tracks "$(TRACKS)",)

bofh:
	$(PYTHON) bofh.py

standalone:
	$(PYTHON) standalone.py

gallery:
	$(PYTHON) gallery_sources.py

# Backtests (ISS-126): known results the system must find before it is pointed at the programme.
# The method's model (ISS-126): P3's registration rows; the backtests and the fishing are rows of it.
method:
	lake build Method MethodQueries

backtests: method
	cd .. && LEAN_NUM_THREADS=2 lake build Einstein1905

# Fishing (ISS-126): the method pointed at [T]-Theory, from the cheatsheet's premises.
# One module at a time (at most two Lean processes); Fishing is the catalogue: the ledger and the bait.
FISH := Fishing.Gravity Fishing.KleinGordon Fishing.Cosmology Fishing.Scales Fishing.Expansion Fishing.KaluzaKlein Fishing.Kramers Fishing.Locking Fishing.Seismic Fishing.Games Fishing.Networks Fishing.WKB Fishing.Graviton Fishing.Clinical Fishing.Linear Fishing.MTheory Fishing
# The floor type's bait (sherlock/bait_floors.py), remade whenever the floor table changes; fishing starts from it.
../bld/sherlock/bait-floors.md: ../TTLib/Chapters/Reading.lean ../TTLib/Chapters/MTheoryWeb.lean bait_floors.py $(wildcard Fishing/*.lean)
	$(PYTHON) bait_floors.py

bait-floors: ../bld/sherlock/bait-floors.md

fishing: backtests ../bld/sherlock/bait-floors.md
	@cd .. && for m in $(FISH); do echo "lean $$m"; \
	  LEAN_NUM_THREADS=2 lake build $$m > "$(LOG)" 2>&1 || { tail -n 30 "$(LOG)"; exit 1; }; tail -n 1 "$(LOG)"; \
	done
	cd .. && lake env lean sherlock/Fishing.lean

# The before/after pictures, made from the model (lib/visualize/before_after.py): bld/before-after/*.png.
before-after:
	cd .. && $(PYTHON) lib/visualize/before_after.py

# USC's one command for every editor (ISS-132): compiler-style findings in bld/sherlock/usc.txt.
usc:
	$(PYTHON) usc.py check

# Every affidavit in the `.aff` language (ISS-141; Affidavits/DSL.lean), beside its document in U or Dist: each
# built as a module of AffDocs (bld/sherlock/aff/, by aff.py), one Lean process at a time, and checked by Lean: the
# frozen blob, every quote and line, every cited theorem and its contract, every check and template (kernel-checked).
# Then report/Affidavits.lean: bld/sherlock/affidavits.md, values.md, palace.json and bld/usc/affidavits.json.
.PHONY: typed-counts
# Counts typed in the documents (ISS-141 box 17): Python finds the candidates, Lean decides each against TTLib (a wrong
# total an error, a right one a warning: cite {{Val}}). bld/sherlock/typed-counts.txt.
typed-counts:
	cd .. && $(PYTHON) sherlock/typed_counts.py && LEAN_NUM_THREADS=2 lake env lean sherlock/report/TypedCounts.lean

.PHONY: inventory
# Every .py and .yaml file sorted (the author's eye, 10 Dec): theory, Sherlock's, app, record, Python deciding or moving
# files; the two to bring down are theory and Python deciding. bld/sherlock/inventory.md.
inventory:
	cd .. && LEAN_NUM_THREADS=2 lake env lean sherlock/report/Inventory.lean

.PHONY: aff
aff:
	cd .. && $(PYTHON) sherlock/aff.py

# The [T]-Theory model as JSON (ISS-136): every claim's computed state and every ledger's verdicts, for
# every viewer. After `lake build TTLib` (module by module after a change to Claims or Labels).
export:
	cd .. && LEAN_NUM_THREADS=2 lake env lean TTLib/Tools/Export.lean

# Where each modelled row is in its document (ISS-136): bld/usc/spans.json, for the viewers.
spans: export
	$(PYTHON) spans.py

# Each document beside the model (ISS-136 (c)): bld/usc/side/<document>.html and an index, laid out by
# lib/format/model.lua from the export and the spans (nothing typed).
side: spans
	mkdir -p ../bld/usc/side
	cd .. && pandoc sherlock/report/side-index.md --lua-filter=lib/format/model.lua -s --eol=lf \
	  -o bld/usc/side/index.html
	cd .. && for l in $$($(PYTHON) -c "import json;print(' '.join(x['name'] for x in json.load(open('bld/usc/model.json',encoding='utf-8'))['ledgers']))"); do \
	  d=$$(echo $$l | sed -e 's/^TTLib\.Books\.//' -e 's/^TTLib\.Papers\.//' -e 's/^TTLib\.Chapters\.//' -e 's/^TTLib\.Machine\.//' -e 's/^TTLib\.//' -e 's/\.ledger$$//'); \
	  pandoc sherlock/report/side.md --lua-filter=lib/format/model.lua -s --mathjax --eol=lf \
	    -M side-ledger=$$l -M title="$$d: the ledger beside the model" -o bld/usc/side/$$d.html; done

# How USC works (ISS-126): the readable account in Lean, its steps' order and targets proved against this Makefile.
how:
	$(PYTHON) usc.py how
	lake build UscHow

# cite_check (ISS-141): every document's claims against the model, the label's verdict at the row's line, as
# findings the editors show (usc_lsp reads cite.txt). From the export and spans already built (`make spans`).
cite:
	$(PYTHON) usc.py cite

# The chats as a reference (ISS-136): a page per chat, its threads and what became of them, laid out by
# lib/format/chats.lua from the chronicle (public by design: nothing quoted; private chats stay in bld/).
chat-pages:
	$(PYTHON) chats.py chronicle
	mkdir -p ../bld/usc/chats
	cd .. && pandoc sherlock/report/chats-index.md --lua-filter=lib/format/chats.lua -s --eol=lf -o bld/usc/chats/index.html
	cd .. && for s in $$($(PYTHON) -c "import json;print(' '.join(sorted({t['chat'] for m in json.load(open('bld/sherlock/chronicle.json',encoding='utf-8'))['months'] for t in m['threads']})))"); do \
	  pandoc sherlock/report/chats-page.md --lua-filter=lib/format/chats.lua -s --eol=lf -M chat-stamp=$$s -o bld/usc/chats/$$s.html; done

# One chat marked up by its threads (ISS-136): each of the author's turns coloured by its thread, the threads beside
# it; a click lights a thread's prompts. Private (the chat's own words): bld/usc/chat/STAMP.html, never committed.
CHAT_FILE = $(firstword $(wildcard $(ROOT)/../../Me/chats/Inbox/$(CHAT)*.md $(ROOT)/../../Me/chats/phase-dot/$(CHAT)*.md))
chat-markup:
	@test -n "$(CHAT)" -a -n "$(CHAT_FILE)" || { echo 'usage: make -C sherlock chat-markup CHAT=<stamp, e.g. 20261130_182800>'; exit 1; }
	mkdir -p ../bld/usc/chat
	$(PYTHON) chats.py outline "$(CHAT_FILE)" > ../bld/usc/chat/$(CHAT).json
	cd .. && pandoc "$(CHAT_FILE)" -f markdown-yaml_metadata_block --metadata title="$(notdir $(CHAT_FILE))" --lua-filter=lib/format/chat-threads.lua -M chat-outline=bld/usc/chat/$(CHAT).json \
	  -s --eol=lf --embed-resources --css lib/format/chat-threads.css --include-after-body lib/format/chat-threads.js.html -o bld/usc/chat/$(CHAT).html
	@echo "bld/usc/chat/$(CHAT).html"

# The claim graphs (ISS-136): what rests on a refuted claim, and each document's ledger; DOT rendered to
# SVG by Graphviz compiled to WebAssembly (npx, nothing installed).
graph: export
	$(PYTHON) graph.py
	cd ../bld/usc/graph && for f in *.dot; do npx --yes @hpcc-js/wasm-graphviz-cli "$$f" > "$${f%.dot}.svg"; done

# T-Theory's development graph (ISS-136, author 29 Nov): every thread of the USF, USM and USC chats with what
# became of it, dead ends and refuted claims included; one graph per product, rendered as above.
devgraph:
	cd .. && $(PYTHON) sherlock/devgraph.py
	cd ../bld/sherlock && for f in development-*.dot; do npx --yes @hpcc-js/wasm-graphviz-cli "$$f" > "$${f%.dot}.svg"; done
	cp ../bld/sherlock/development.json $(APPDIR)/public/model/development.json

# Meta-Sherlock (ISS-126, author 30 Nov): the chats' promises ranked, what is unbuilt -> bld/sherlock/footprint.md
footprint:
	cd .. && $(PYTHON) sherlock/footprint.py

# The app's data from the model (ISS-141): the core's W8 and the mechanisms, written by the export, into the
# Soma Machine's public/model/ (committed, generated: do not edit).
APPDIR := ../apps/instrument/visuals/soma-field-operator
field-readings:
	cd .. && $(PYTHON) sherlock/fieldreading.py

usc-lsp:
	cd .. && $(PYTHON) sherlock/usc_lsp.py --check

layer-check:
	cd .. && $(PYTHON) sherlock/layer.py --check

ai-use:
	cd .. && $(PYTHON) sherlock/ai_use.py

counts-check:
	cd .. && pandoc lib/format/counts.fixture.md --lua-filter=lib/format/counts.lua -t plain > bld/counts-check.txt 2>&1
	cd .. && grep -q "^3 and 6,507 and 3" bld/counts-check.txt && grep -q "the prose says 9, the build 3" bld/counts-check.txt \
	  && echo "counts check: PASS" || (cat bld/counts-check.txt; echo "counts check: FAIL"; exit 1)

cover-letters: export
	cd .. && $(PYTHON) sherlock/cover_letter.py --all

equations-match:
	cd .. && $(PYTHON) sherlock/equations.py check
	cd .. && $(PYTHON) sherlock/equations.py match

usm-data: export
	mkdir -p $(APPDIR)/public/model
	cp ../bld/usc/core.json $(APPDIR)/public/model/core.json
	cd .. && python sherlock/appaudit.py hall
	$(PYTHON) usc.py app
	$(MAKE) book-floors

# The books into the browser (ISS-141): each ledger row on a floor (Sherlock's suggestion, registry/book-floors.yaml;
# the author's confirmed rows kept), then the DOMAINS panel's layers (apps/.../public/model/layers.json).
book-floors:
	$(PYTHON) book_floors.py suggest
	$(PYTHON) book_floors.py app

# The products' names: USF the Universal Somatic Field, USM the Soma Machine (T.Ops naming.md; 1 Dec)
names:
	cd .. && $(PYTHON) sherlock/names.py

# NotebookLM packs (ISS-127 nlm-format): PACK=<name> for one, all by default
nlm-pack:
	$(PYTHON) nlm_pack.py $(PACK)

# The visualisation contract (ISS-127): the core's concepts against the Soma Machine's model; shown, missing,
# wrong, and the switches no concept claims (unbacked).
contract: usm
	cd .. && lake build UsmData && LEAN_NUM_THREADS=2 lake env lean TTLib/Core/Contract.lean

# The verification report (ISS-141): laid out from the export by lib/format/model.lua, nothing typed;
# docs/VERIFICATION.md is the published copy (README's panel links to it).
usm-links:
	cd .. && $(PYTHON) sherlock/usm_links.py

axioms:
	cd .. && LEAN_NUM_THREADS=2 lake env lean TTLib/Tools/Axioms.lean
	cd .. && $(PYTHON) sherlock/axioms.py
	cd .. && pandoc sherlock/report/axioms.md --lua-filter=lib/format/axioms.lua --eol=lf -t gfm -s \
	  --template=sherlock/report/gfm.template -V target=axioms --shift-heading-level-by=1 -o docs/AXIOMS.md

verification: export
	cd .. && pandoc sherlock/report/verification.md --lua-filter=lib/format/model.lua --eol=lf -t gfm -s \
	  --template=sherlock/report/gfm.template --shift-heading-level-by=1 -o docs/VERIFICATION.md
	cd .. && pandoc sherlock/report/verification.md --lua-filter=lib/format/model.lua --eol=lf -s \
	  -o bld/usc/verification.html

# U's issues as a Lean model (ISS-126): generated from ISSUES.md into bld/, checked by IssueQueries.
issues:
	$(PYTHON) chats.py issues
	lake build Issue Issues IssueQueries

# The {{usc:...}} tags (usc_tags.ebnf; ISS-126): checked, compiled into bld/, questions in TagQueries.
tags: issues
	$(PYTHON) usctags.py lean
	lake build Tag Tags TagQueries

# The programme's equations (ISS-128): listed by the Lua writer, classed, matched to the Lean.
equations: method
	$(PYTHON) equations.py
	lake build EquationsData
	cd .. && LEAN_NUM_THREADS=2 lake build Fishing.Equations
	cd .. && lake env lean sherlock/Fishing/Equations.lean 2>&1 | $(PYTHON) sherlock/equations.py report

# The USM's options (ISS-127): from the page's controls, the registry and Dist/PAPERS.yaml. (`usm` was this target's
# name until ISS-160's model took it below, which silently overrode it.)
usm-options:
	$(PYTHON) appaudit.py features
	lake build Usm UsmData UsmQueries

# USC on the Soma Machine (ISS-127): the app's capture, Windows' OCR, the rules from the code, Lean decides.
app-audit:
	$(PYTHON) appaudit.py capture $(LEVELS)
	$(PYTHON) appaudit.py ocr
	$(PYTHON) appaudit.py lean
	lake build App AppAudit AppQueries

# The linker (ISS-126): the models put together, directly.
links: tags
	$(PYTHON) links.py
	lake build Links LinkQueries

# The chats as Lean models (USC iteration 1): Me/chats and their affidavits in Me/chats/affidavits.
chats: tags
	$(PYTHON) chats.py lean $(FILES)
	lake build Chat Chats ChatQueries

# The chats against each book (ISS-114, dev-done point 7): pending threads per book, to triage before the reading.
book-sweep: chats
	lake build BookSweep
	lake env lean BookSweepQueries.lean

# The scenes the books ask of the Soma Machine: every {{Scene}} tag against registry/scenes-built.yaml (wanted,
# partial, built); fails on a built scene no tag asks for.
scenes:
	$(PYTHON) scenes.py
	lake build ScenesData
	lake env lean SceneQueries.lean

privacy:
	$(PYTHON) privacy.py

provenance:
	$(PYTHON) provenance.py

features:
	$(PYTHON) features.py

views:
	$(PYTHON) views.py

readback:
	$(PYTHON) readback.py "$(REC)" $(SCORE)

model:
	$(PYTHON) model.py

level-types:
	$(PYTHON) level_types.py $(if $(WRITE),--write,)

# The concept registry's OpenCyc classes as Lean types (ISS-063, D12): SLICE=1 for the fast loop.
types:
	$(PYTHON) gen_types.py $(if $(SLICE),--slice,)
	LEAN_NUM_THREADS=2 lake build CycTypes.Concepts

# OpenCyc's Horn rules (bld/sherlock/lean/CycRules.lean); importing only Cyc.Rules, they never rebuild the facts.
rules-gen:
	$(PYTHON) gen_rules.py "$(NEXTKB_ZIP)" "$(KB)"
	lake build CycRules

clean:
	rm -rf "$(BLD)/sherlock" .lake/build

# The Any map (ISS-155): what part of OpenCyc's located things the Soma Machine shows; the tool and its checks in Lean.
# The geological time scale (ISS-155): the ICS chart (CC BY 4.0) fetched, translated to Lean (geotime.py), checked
# (GeoTimeQueries: the tiling; the published chart's slips pinned, their corrections named), written for the app
# The River Film's facts for the app (ISS-156): MovieFacts built (its checks hold), exported by Lean's interpreter
moviefacts:
	cd .. && lake build MovieFacts && lake env lean --run paper/proofs/MovieFactsExport.lean bld/film/moviefacts.json
	cp ../bld/film/moviefacts.json $(APPDIR)/public/model/moviefacts.json

# The site map (ISS-150): the app's pages, roles and rooms and the ways between them, read (sitemap.py), checked in Lean
sitemap:
	$(PYTHON) sitemap.py
	LEAN_NUM_THREADS=2 lake build SiteMapQueries

# the USM's model (ISS-160): registry/usm.yaml and the app's lists translated, THE RULES decided in Lean, usm.json for the app
usm:
	$(PYTHON) usm.py
	LEAN_NUM_THREADS=2 lake build UsmModel
	lake exe usm ../bld/sherlock
	cp ../bld/sherlock/usm.json $(APPDIR)/public/model/usm.json

# The audio model (ISS-164): registry/audio.yaml on the USM's journeys; directions, tabs, the gate's order decided
audio:
	$(PYTHON) usm.py
	$(PYTHON) audio.py
	LEAN_NUM_THREADS=2 lake build AudioModel
	lake exe audio ../bld/sherlock
	cp ../bld/sherlock/audio.json $(APPDIR)/public/model/audio.json

# The books against the visuals (ISS-151): the names read (thinkers.py), the gaps both ways pinned in Lean
thinkers:
	$(PYTHON) thinkers.py
	LEAN_NUM_THREADS=2 lake build ThinkersQueries

# Papers read against the books (ISS-161): each read once, each anchor standing in its book, the counts
$(KB)/ReadingData.lean: reading.py $(wildcard ../registry/reading-sets/*.yaml) $(wildcard ../books/T-Theory/*/book-*.md) $(wildcard $(ROOT)/../../Me/reading/*/papers.yaml)
	$(PYTHON) reading.py
# References listed and never cited (ISS-130): each paper's list against its text, decided in Lean
citations:
	$(PYTHON) citations.py
	LEAN_NUM_THREADS=2 lake build Citations

# Where each TTLib id is cited (ISS-168): the documents read, the ids checked against TTLib, in Lean.
ttlib-index:
	cd .. && LEAN_NUM_THREADS=2 lake env lean sherlock/report/TTLibIndex.lean

# The bridge (ISS-168): the app opened as a reader opens it, what it shows written down (bld/usm/app.json), and Lean
# deciding it against TTLib: every elevator's floors TTLib's, the dial in its order, every panel and control helped
usm-bridge:
	cd ../apps/instrument/visuals/soma-field-operator && npm run --silent bridge
	cd .. && LEAN_NUM_THREADS=2 lake env lean sherlock/report/USMBridge.lean

# Every reference exists (ISS-130): each bibliography entry against Crossref (cached in bld/sherlock/crossref), decided in Lean
refcheck:
	$(PYTHON) refcheck.py
	LEAN_NUM_THREADS=2 lake build RefCheck

reading: $(KB)/ReadingData.lean
	LEAN_NUM_THREADS=2 lake build Reading

# OpenCyc by ID (ISS-161 CYC BY ID, ISS-162): the release's two OWL files one structure, decided at run time by Lean;
# the thought concepts' IDs as theorems. The raw files are private (U.Ops/opencyc/raw); the output stays in bld/
CYC_RAW := $(ROOT)/../U.Ops/opencyc/raw
$(KB)/CycIdsData.lean: cycids.py $(wildcard $(CYC_RAW)/opencyc-latest.owl.gz $(CYC_RAW)/opencyc-2012-05-10-readable.owl.gz) $(APPDIR)/public/model/anymap.json
	$(PYTHON) cycids.py
cycids: $(KB)/CycIdsData.lean
	LEAN_NUM_THREADS=2 lake build CycIdsQueries
	LEAN_NUM_THREADS=2 lake build cycids
	lake exe cycids ../bld/sherlock

# When is a level a subject (ISS-163): the levels' profiles (registry/levels) under each philosophy's test, in Lean
subjects:
	cd .. && LEAN_NUM_THREADS=2 lake build TTLib.Concepts.Profiles && LEAN_NUM_THREADS=2 lake env lean TTLib/Chapters/Subjects.lean

GEOTIME_URL := https://raw.githubusercontent.com/i-c-stratigraphy/chart/main/chart.ttl
geotime:
	mkdir -p ../bld/geotime
	[ -f ../bld/geotime/chart.ttl ] || curl -sSL -o ../bld/geotime/chart.ttl "$(GEOTIME_URL)"
	$(PYTHON) geotime.py
	LEAN_NUM_THREADS=2 lake build GeoTimeQueries
	lake exe geotime ../bld/sherlock
	cp ../bld/sherlock/geotime.json $(APPDIR)/public/model/geotime.json

# the zoomable structure's generators (ISS-159): the table and its checks, generators.json for the app
generators:
	LEAN_NUM_THREADS=2 lake build Generators
	lake exe generators ../bld/sherlock
	cp ../bld/sherlock/generators.json $(APPDIR)/public/model/generators.json

# the words' senses and binding templates read in Lean (ISS-155): held to semtrans.py's own reading, word by word;
# then the build, the programme's vocabulary checked in Lean (vocabcheck) and held to merge_vocabulary's checks
semtrans-check:
	LEAN_NUM_THREADS=2 lake build semtrans
	lake exe semtrans ../bld/sherlock/raw/nextkb ../bld/sherlock/semtrans-lean.json
	PYTHONIOENCODING=utf-8 python semtrans_compare.py
	LEAN_NUM_THREADS=2 lake build kbindex
	lake exe kbindex ../bld/sherlock/raw/nextkb ../bld/sherlock/kb-index-lean.json
	PYTHONIOENCODING=utf-8 python kbindex_compare.py
	LEAN_NUM_THREADS=2 lake build vocabcheck
	cd .. && PYTHONIOENCODING=utf-8 python sherlock/semtrans.py build

anymap:
	lake exe anymap ../bld/sherlock/raw/nextkb ../bld/sherlock
	LEAN_NUM_THREADS=2 lake build AnyMapQueries
	cp ../bld/sherlock/anymap.json $(APPDIR)/public/model/anymap.json
	lake exe lexicon ../bld/sherlock/raw/nextkb ../bld/sherlock
	cp ../bld/sherlock/words-shown.json $(APPDIR)/public/model/words-shown.json
