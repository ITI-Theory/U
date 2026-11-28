# Current Work

Where the work is now and what comes next: one screen, rewritten (never
appended) at the end of each session (`HAL copilot wrapup`). Older states are
in git history and in `CURRENT-2026-10-01-to-06.md.OBSOLETE`; open items live
in [ISSUES.md](../../ISSUES.md); how we work is in [README.md](../../README.md);
the other working documents are listed in [docs/agent/README.md](README.md).

## Now (28 Nov 2026, updated 17:00)

Three layers: USF (the theory: papers and books), USM (the Soma Machine, the theory made visible) and
USC (the Universal Semantic Compiler: Sherlock plus the meta-theory compiler). The author's order:
**USC first, USF points, then USM correctness**; Neovim in USM later (ISS-129). Every layer has a Lean
model and a make target in `sherlock/`; how to use them is `docs/SHERLOCK.md`, "USC: the working record".

- **[T]-Theory as a Lean model (ISS-141).** Every publication is modelled (`TTheory.lean`): the papers
  (P1-P26, SH1), the books (`TTheory/Books/`: Gateway, Physics, the specialist volumes, Philosophy,
  Background), the course (`TTheory.Course`) and the Field Atlas (`TTheory.Atlas`). A book's labels are
  checked against the computed states by `#labels` (agree, understated, unrecorded, UNBACKED,
  CONTRADICTED); each module's line is its counts. `lake env lean TTheory/Census.lean`: 213 claims, 134
  kernel-verified, 42 open, 35 refuted, 2 inconsistent (SwarmPropagator's axiom proves False). P1's words are
  anchored in native OpenCyc (`TTheory/P1/Cyc.lean`, kernel-verified in UniversalVocabularyMt). Modules that
  cannot share the environment stand apart (`.Dial`, `.Scales`: Physlib; `.Dyadic`: DyadicField's root J).
  Findings: ISS-130 ("found by the Lean model"). Next: the documents from the model (ISS-136's export, the
  verification report, the README panel, the books' model column), the chat prototype (ISS-126: this chat
  first), the core (one dial, one W8, one field equation, the body-neural tensor), the visualisation
  contract, then USM's refactor under USC (ISS-127: every choice an option with a screen reference).
- **USC (ISS-126).** The chats (349, 6507 prompts, each with an affidavit), ISSUES.md (131 issues, 820
  boxes), the `{{usc:...}}` tags (120, classes IDEA, LOOSE_END, DECISION, QUESTION, written where the
  thing was said, kept across re-exports) and the linker. `python sherlock/chats.py ideas` writes
  Me/chats/ideas.md by kind (16 loose ends, 15 drift, 264 pursued not yet routed); `--grep WORD --by
  kind|product|date` searches it. Tag loose ends in the chat as they come up, on their own lines.
- **USF (ISS-130).** The fishing's corrections, place by place (17 boxes); the method's ledger
  (`make -C sherlock fishing`): 16 rows, 1 validated (the Einstein backtest), 2 falsified (the
  cosmological budget), 13 at S1 with 32 open assumptions. Several boxes wait on the author's
  decisions (desk, ISS-081).
- **The web closes (ISS-139, 27 Nov late).** 67 affidavits, 480 of 480 checks; values report 9 DIFFERs
  (`bld/sherlock/values.md`). Coverage counts the Field Atlas's front pages; the ladder is covered
  (`atlas-ladder`). The ladders resolved (ISS-130): one zoom operator, several models (canonical-5,
  universal-21, bird-flock), written up in `registry/README.md` and checked (`registry-models`); the app
  asks for the USF MODEL first. Music gathered on ISS-124 for later (the author's own voice).
- **USM (ISS-127).** The app audit (93 screens): the 3D scene's INTERPRETIVE plates at 4D and 8D, and
  the buttons' contrast; fixes wait on the author's approval (desk).
- **The write-up (ISS-131, done 27 Nov).** SH1 "A second run"; P3's next version, "The Protocol as
  Code" (with the failure ledger table); the course, ch. 15 "Backtest: Einstein, 1905". Sherlock run
  on its own write-up: affidavits re-frozen at 13a3fb3, 428 of 428 checks. The technical-book idea
  (Manning and others) is parked until USC ships as a plugin.
- **The big bang (ISS-132, epic).** Three products, one package. Done 27 Nov: `make -C sherlock usc` (one
  fast command for every editor, bld/sherlock/usc.txt); the VS Code extension 0.2.0 (USC's findings, tag
  the selection, the ideas list, the `.aff` language, the papers and books by DOI; `node test/run.js` in
  apps/vscode: 13 ok); usc.nvim (U apps/nvim, installable; U.Dot's sherlock.lua is a shim). Waiting on the
  author: accounts, the name ("[T]-Theory Explorer" proposed), the date.
- **The chats in three forms.** Phase Dot (raw, private, Me; Part I split into 11 conversations, Me/chats/phase-dot,
  a second source of chats for every tool except the collation); The Evolution (by time, public, ISS-133: all four
  periods written, 41 citations of conversations, each checked by `usc.py check`; `make -C books/T-Theory
  evolution`); Background, Book 0 (by concept, ISS-134: 12 entries, each the standard idea, its role and the method's
  verdict, with its own affidavit: 19 entries, every chapter begun; `make -C books/T-Theory background`). The chronicle never lists the author's
  own health (a guard in chats.py; 9 threads marked Health on 27 Nov).
- **Thinking with USC (ISS-136).** `usc.py recall WORD ...` / `:UscRecall` ("didn't I think about ...?");
  `:UscBrowse` ("there was something else": what for, which kind, the list; opens the chat there); `usc.py rank`
  (the author's 0-3, `:UscRank` in Neovim; the picker sorts by it; none set). Next: a thought graph, writing prompts in Neovim.
- **Triage, 27 Nov evening.** About 130 threads routed with evidence or queued to the issue that covers them (the
  16 loose ends no issue covered are in ISS-135); triage flags a closed issue's threads and a decided idea's twins.
  157 threads remain untriaged (`Me/chats/ideas.md`, `:UscBrowse`); ISS-137 (peer review, the first journal)
  opened for the publishing threads no issue covered.
- **Decided (author, 27 Nov):** the big bang in December (1 Dec the earliest, no stress); "[T]-Theory
  Explorer"; one repository until the release; The Evolution and Background (spines "[T] ...").
- **The web closes (ISS-139).** `usc.py coverage`: 50 of 86 documents have an affidavit: every paper (27), every book
  (17), the registry and four front doors; the course (1 of 21) and the Field Atlas (0 of 13) next. `usc.py make`
  and the values report are in `usc.py check` (37 warnings: 32 open assumptions, 5 values quoted differently since
  October). Next: the build ledger (never built, stale), the course and the Atlas.
- **First impressions (ISS-138).** README's first screen, a clean root, `make help` grouped, the org page;
  release-check 27 PASS, 2 FAIL (both the promotion step, after the author reads the builds). The thoughts' Kanban
  board: `usc.py board` (ISS-136).
- **Line endings.** LF everywhere (.gitattributes in every repo, 27 Nov); never `Set-Content` from
  PowerShell for repo files.

**Rules that stand (author, 18-19 Oct):** music is made in Ableton Live, never outside it; the music
is private (the Soma Machine passes its emotional score in, generates nothing); Phase Plant takes no
audio. Details in ISS-118 and ISS-120 and `registry/studio/standard.yaml`.

## Next

0. AUTHOR: the overnight findings in ISS-130 (the "found by the Lean model" boxes, P12-P26), the
   SwarmPropagator axiom first; the census and OpenCyc measurements in ISS-141.
1. AUTHOR (desk, ISS-081): read the write-up and upload P3's new version; the provisional decisions
   (sign, bulk or brane, the fractions, SQ = λ₂, b, Kramers' γ, "deep"), which unlock ISS-130's edits;
   approve the two app fixes (ISS-127); wire `usc-tags.lua` into the builds.
2. USC: a template that checks a prose count against a build's output (ISS-131); route the 264
   pursued-but-unrouted threads, the USC chats of 18-26 Nov first; the USC language server (ISS-129).
3. USF: the ISS-130 boxes that wait on no decision; the equation-by-equation match (ISS-128).
4. The release epic (ISS-114) is still open: review its state with the author.
