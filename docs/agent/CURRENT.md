# Current Work

Where the work is now and what comes next: one screen, rewritten (never
appended) at the end of each session (`HAL copilot wrapup`). Older states are
in git history and in `CURRENT-2026-10-01-to-06.md.OBSOLETE`; open items live
in [ISSUES.md](../../ISSUES.md); how we work is in [README.md](../../README.md);
the other working documents are listed in [docs/agent/README.md](README.md).

## Now (28 Nov 2026, updated 23:00)

Three layers: USF (the theory: papers and books), USM (the Soma Machine, the theory made visible) and
USC (the Universal Semantic Compiler: Sherlock plus the meta-theory compiler). The author's mandate (28 Nov):
plough on, every design choice a best guess built as options in the settings, each with a screen reference
(its hash), easy to change, reported later. Beep for attention: `bin\mother-beep.ps1 -Need`.

- **[T]-Theory as a Lean model (ISS-141).** Every publication is modelled (`TTheory.lean`), with the core
  (`TTheory.Core`) and now the hall of philosophers (`TTheory.Hall`: a door per thinker on the band, 5 of 18 lit).
  Census: 135 kernel-verified, 42 open, 35 refuted, 2 inconsistent (the papers'); the export (bld/usc/model.json)
  798 claims. Build module by module after a change (never `lake build TTheory` after Claims or Labels); at most
  two Lean processes.
- **USF (ISS-130).** Tonight, with the author's answers: the swarm axiom repaired in the paper itself (a theorem under
  `GreenMinimises`, no axiom): **no claim inconsistent** any more (census: 135 kernel-verified, 42 open, 37 refuted, 0
  inconsistent). Every ledger: **0 unbacked** (31 relabelled: interpretive, sourced with sources, open-hypothesis), the
  51 understated rows raised to what the model proves; 2 contradicted left (P11's catalogue order: the dial, AUTHOR).
  FieldAxioms a lean_lib (the registry row derived under its sixteen axioms). The field equation's reading undecided,
  an edition setting for the books (`lib/format/fieldreading.lua`); the choosing sentences: `make -C sherlock field-readings`.
- **USM (ISS-127, ISS-142).** The visualisation contract (`make -C sherlock contract`): every core concept and
  philosophy idea shown, decided by Lean against the app's model (UsmData, now with each setting's choices).
  New settings, each with a hash: W8 (grid, chords), EYE FEELING, SCREENS TWO, READING (the gravity question's
  Green function: undecided, screened, oscillating, by level), DREAM (state, drift, lens, the dream room), HALL
  (the 3D hall, the quiet map, your own philosophies), BOOK (the philosophy chapters as impulses: beside,
  cinema, follow), SELF (the machine inside itself). Checks: `npm run check:settings`, `check:explorer`,
  `check:console`.
- **The window manager (ISS-143).** A layout is a tree (`layout-tree.js`: `v(cockpit,h(level,thought))`);
  `tiles.html` (Engine Room TILES) draws it as tiles, AS WINDOWS, or TILE MY DESKTOP through MOTHER's bridge
  (`POST /wm`, `mother/wm.py`, Win32: Ableton Live as a tile). Checks: `check:wm`, `check:tiles`. Author UAT
  `hw-tiles` on the real desk.
- **Design chat (ISS-142, 28 Nov).** The curious public first; two usages (the theory, and drifting in it); every
  idea in all its readings; not deciding the reading is the decision; guests extend [T]-Theory through a tour that
  ends in a REPL; the flight sim is how one moves, not what USM is; the browser reads, an install works.
- **Phones and the stores (ISS-132).** LAYOUT (auto, desktop, tablet, phone: one thing at a time, a tab bar;
  `check:mobile`) and the PWA (installable, offline; `check:pwa`). The stores when a packaged app carries the REPL.
- **Guests extend the model (ISS-142).** Layers: `layers/*.usc`, `python sherlock/usc.py layer FILE` (VS Code: USC:
  Check this Layer, extension 0.4.0; Neovim `:UscLayer`): a guest's claims compiled to Lean against the model, each
  state computed; the public ones listed read-only in the hall's map. The practitioner's tour
  (`#tour=for-practitioners`) ends there. The field equation's readings across the publications:
  `make -C sherlock field-readings` (the papers and books mostly oscillating, the Atlas and course screened).
- **The chats (ISS-126).** All 183 untriaged threads routed; ChatCoverage 428 of 428.
- **USC's language server (ISS-129).** `sherlock/usc_lsp.py` (standard library only; `make -C sherlock usc-lsp`):
  findings as diagnostics, hover a claim id, complete claim ids, go to a claim's Lean; usc.nvim starts it for .usc.
- **The big bang (ISS-132).** December; "[T]-Theory Explorer"; the release umbrella on ITI-Theory/T (four
  artefacts: USF, USM, USC, [T]-Theory), after the USM refactor.

**Rules that stand (author, 18-19 Oct):** music is made in Ableton Live, never outside it; the music
is private (the Soma Machine passes its emotional score in, generates nothing); Phase Plant takes no
audio. Details in ISS-118 and ISS-120 and `registry/studio/standard.yaml`.

## Next

0. AUTHOR: the best guesses of 28 Nov to review (ISS-127, ISS-130, ISS-142, ISS-143: each box says which); the
   real desk with tiles and Ableton (UAT `hw-tiles`); the SwarmPropagator axiom in the paper.
1. USM: the phone layout (a small tree, ISS-132/143); the books' sentences that choose a reading (ISS-142); the
   hall's dark doors (each thinker read in the model, a theorem or an honest open claim).
2. Guests extending the model (ISS-142 (5), (7)): the therapist's tour ending in a REPL, in an install.
3. USC: the 264 pursued-but-unrouted threads; the language server (ISS-129).
4. USF: ISS-130's boxes that wait on no decision; the equation match (ISS-128).
