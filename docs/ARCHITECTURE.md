# USC's architecture: the parts and how the work flows through them

USC (the Universal Somantic Compiler) is the third of the programme's products: USF is the theory (the papers, the
books, the Lean model), USM the Soma Machine that shows it, USC the compiler that checks both against each other and
against the chats they came from. This page is the map; each part's own document or source says how it works.

## The flow

```
the chats (Me/chats) ──► affidavits (threads, fates) ──► triage, gaps ──► ISSUES.md (boxes)
        │                                                                     │
        ▼                                                                     ▼
the documents (papers, books) ──► affidavits (claims) ──► the ledger ◄── the Lean model (TTLib/, sherlock/)
                                                              │                  │
                                                              ▼                  ▼
                                               the export (bld/usc/model.json) ──► the app (USM): its data,
                                                                                    the USC screen, DOMAINS
                                                              ▲
                                     Moriarty (planted faults), the visual audit (the app against the model)
```

## The model: the Lean source of truth

- **[T]-Theory as Lean** (`TTLib/`, `TTLib.lean`, the census `TTLib/Tools/Census.lean`): a chapter per paper and book;
  every claim a `Claim` with its witness (`TTLib/Core/Claims.lean`), its state computed by the kernel (kernel-verified,
  derived under assumptions, open, refuted, inconsistent). The floors' own forms and ranks (`TTLib/Chapters/Reading.lean`), the
  academic browser's type (`TTLib/Machine/Browser.lean`), M-theory's web (`TTLib/Chapters/MTheoryWeb.lean`). How to build it:
  [LEAN.md](LEAN.md), [BUILD.md](BUILD.md); the axioms: [AXIOMS.md](AXIOMS.md); the evidence labels:
  `docs/agent/THEORY-STATUS.md`.
- **The method** (P3's co-identification, `sherlock/Method/`): a row imports a structure from a source domain into a
  target, with its assumptions witnessed (Lean, cited, assumed, open), a prediction, a disconfirmation and a negative
  control. **The fishing** (`sherlock/Fishing.lean`, `sherlock/Fishing/`, `make -C sherlock fishing`) runs the method on
  [T]-Theory; its bait follows the model (`make -C sherlock bait-floors`); the backtests run it on known history first
  (`sherlock/backtests/`, Einstein 1905).

## Sherlock: the documents against the model

- **OpenCyc in Lean** (NextKB's microtheories generated as Lean, `make -C sherlock lean-gen lean`): concepts typed by
  their Cyc classes (`make -C sherlock types level-types`), sentences read as Cyc facts (`readings`).
- **Affidavits** (`<doc>.aff` beside each document, the `.aff` language in `sherlock/Affidavits/DSL.lean`): a document
  frozen at a commit and git blob, its claims quoted with their lines, kinds, findings, verdicts and proofs; checked
  by Lean (`make -C sherlock aff`), each one a typed record (`bld/usc/affidavits.json`). How to write one:
  [SHERLOCK.md](SHERLOCK.md).
- **The ledger** (`sherlock/ledger.py`, `make -C sherlock ledger`): each document's labels against the model's states
  (agrees, understated, unbacked); **cite** places the claims at their lines (`make -C sherlock cite`); **the equations**
  every equation classed and matched to its Lean (`sherlock/equations.py`, `make -C sherlock equations equations-match`).
- **Moriarty, the breaker** (`sherlock/moriarty.py`, `registry/moriarty.yaml`): faults planted in a copy of a text, one
  at a time, to see whether Sherlock catches them; a fault in the Lean side (an affidavit's quote, proof or arithmetic,
  a TTLib count, a dated event) names its own Lean check; a known blind spot is kept as `expect: dot`. His relatives: leakage (`sherlock/leakage.py`), rivals, the BOFH, the
  stress tests (`sherlock/stress_quant.py`).

## The chats and the issues: the working record

- **The chats** (`Me/chats/Inbox/`, imported by `make -C ../../Me/chats copilot|takeout|ingest`) are read as threads in
  their affidavits (`Me/chats/affidavits/*.aff`): each idea with its prompts, checked against what is built, given a
  fate (implemented with a witness, queued to an issue, parked, discarded). How: `Me/README.md`, "save and import chats".
- **Triage** (`sherlock/chats.py triage`) and **the gaps** (`sherlock/gaps.py`, `python sherlock/usc.py gaps`: G1 to
  G9, the ways a thread or a box can be lost) keep the record whole; **the footprint** (`sherlock/footprint.py`) ranks the
  chats' promises against the built work; **the development graph** (`sherlock/devgraph.py`) draws the threads by month
  and product, dead ends kept.
- **ISSUES.md as a model** (`make -C sherlock issues`, `sherlock/Issue/`), its **views** (`sherlock/issue_views.py`,
  `docs/agent/views/`; the author view grouped DEV, UAT, RELEASE), **the board** (`sherlock/kanban.py`,
  `docs/agent/board.md`: the kanban, board.html and `:UscBoard` paired through the bridge), the **tags** in the originals (`{{usc:...}}`, `make -C sherlock tags`, `sherlock/Tag/`) and
  **the linker** (`sherlock/links.py`, `make -C sherlock links`: papers, issues, chats and the method's rows in one graph; what nothing links
  to). The chat model's concepts (USC, Sherlock, MTC, Moriarty, SheerLuck ...) are `sherlock/chats.py`'s vocabulary.

## Into the app: USM reads the model

- **The export** (`make -C sherlock export`, `bld/usc/model.json`): every claim's state, every ledger's verdicts; the
  report from it, [VERIFICATION.md](VERIFICATION.md) (`make -C sherlock verification`).
- **The app's data** (`make -C sherlock usm-data`): `public/model/usc.json` (the counts), `claims.json` (every claim,
  where it is in the Lean), `layers.json` (the books' rows on their floors: `sherlock/book_floors.py`,
  `registry/book-floors.yaml`), read by the Engine Room, the USC screen (`?screen=usc`, a claim's deduction) and
  DOMAINS. What USM shows and how: [USM.md](USM.md).
- **The visual audit** (`sherlock/appaudit.py`, `make -C sherlock app-audit`): the app's screens photographed, read
  (OCR) and checked in Lean; with the visual grammar (`make -C sherlock grammar`), the contract (`make -C sherlock
  contract`: the core's concepts against what the app shows) and the USM's options (`make -C sherlock usm-options`; the USM's model itself is `make -C sherlock usm`, ISS-160).

## Around it: the editors, the start, the other minds

- **The editors**: USC's language server (`sherlock/usc_lsp.py`), usc-vim (`HAL usc`, U.Dot); the layer compiler for a
  guest's proof (`sherlock/layer.py`).
- **The start** (`HAL copilot start` calls `python sherlock/usc.py start`, `sherlock/start.py`): USC's state, the
  procedures (`registry/procedures.yaml`), the chat's end, the rules changed since the session began; how USC works
  as Lean, held to the Makefile (`sherlock/UscHow.lean`, `make -C sherlock how`).
- **H-AL and MOTHER** (`apps/instrument/mother/`: NotebookLM notebooks over the chats and the papers; `HAL hal ask`,
  `HAL mother ask --compare` beside a mainstream baseline; question files by `uat/scripts/hal_uat.py`, answers into
  `Me/notebooklm/hal-answers/`). What goes into a notebook is Markdown: a **pack** (`sherlock/nlm_pack.py`,
  `registry/nlm-packs.yaml`, `make -C sherlock nlm-pack`) is one source with a USC manifest (each file at its commit and
  hash, its claims and their states) and an open agenda (its open claims and boxes), loaded by `Me/notebooklm/load.py`.
