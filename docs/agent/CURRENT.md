# Current Work

Where the work is now and what comes next: one screen, rewritten (never
appended) at the end of each session (`HAL copilot wrapup`). Older states are
in git history and in `CURRENT-2026-10-01-to-06.md.OBSOLETE`; open items live
in [ISSUES.md](../../ISSUES.md); how we work is in [README.md](../../README.md);
the other working documents are listed in [docs/agent/README.md](README.md).

## Now (29 Nov 2026, late: the ISS-130 sprint, then the user phase, ISS-144)

- **The ISS-130 sprint (29 Nov, evening).** The fishing's corrections are in the papers' next versions (all papers
  were due one in this release: P2, P4, P5, P7-P17, P19-P22, P24), the cheatsheet and the books: 21 boxes ticked, each
  saying what changed and where. Left, and all the author's: the titles (P15, P20's "Twenty"), one scale dial for
  everything (four numberings now), the fractions' framing, the memory kernel, P6's direction, which River Film table
  is the score, quant_exp_1. Nine affidavits re-frozen, twelve claims restated; the model gained repaired claims
  (P17, P21, P24). Every booklet four pages again. The course points to Background; The Evolution has August.
  `HAL usc issues overnight` lists what is left, group 2 for ISS-130.

- **The drill-down (29 Nov evening).** `python sherlock/usc.py gaps` sweeps the issues and the chats' threads (G1-G8:
  threads queued but never written in, waiting with a parked issue, concepts no live issue owns, boxes that say done,
  issues never moved, homeless ideas with a home, chats grown past their affidavit, issues closed without naming a
  thread): all at 0. Every chat has an affidavit covering all its prompts (481 threads; the long June chat's 722-1183
  read in full). The decisions: `HAL usc issues overnight` (two on the desk, ISS-081; then the chats' threads written
  into their issues, by area).
- **The admin in Neovim (ISS-144).** `HAL usc issues` opens usc-vim on the issues' outline (views in docs/agent/views:
  `author`, `uat`; a view is a filter, a grouping, a sort and its own order). The six jobs all built, the author
  trying them: find an issue (`Space h`, `:UscIssue 81`), what needs me (the `author` view), read one item (ISS-081
  reordered), tick or note (`x`, `n`), what changed (`Space u n`), chat and issue both ways (`c`, `i`). Plugins came
  as needed (mini.nvim, render-markdown, lean.nvim; pinned in U.Dot). `HAL usc sandbox` for trying things. The front
  doors: Me's README (his), U's README "Using it", docs/NEOVIM.md (the cheatsheet; "Learned on the way" grows).
- **USF (ISS-130).** The sorry count re-frozen across nine affidavits (0 everywhere, the synthesis's "seven" still
  contradicted); the cheatsheet's corrections in; `wkbAmplitude` renamed `wkbProbability` (an alias kept; the model's
  counts unchanged; the ledger judge to confirm).

Below, the night's state at 08:20:

Three layers: USF (the theory), USM (the Soma Machine), USC (Sherlock and its tools); guides for each:
[docs/USF.md](../USF.md), [docs/USM.md](../USM.md), [docs/SHERLOCK.md](../SHERLOCK.md). The mandate stands: every
choice a best guess, an option where it can be, easy to change, reported. Beep: `bin\mother-beep.ps1 -Need`.

- **USF (ISS-130, ISS-128).** The model (`TTheory.lean`, export bld/usc/model.json): 800 claims, 282 kernel-verified,
  12 derived, 469 open, 37 refuted, **0 inconsistent**. Every ledger: 524 agree, **0 understated, 0 unbacked, 0
  contradicted**, 79 unrecorded; the same at each document's lines (`make -C sherlock cite`, in both editors). P11
  repaired as options (-δ in 3D; the catalogue a branch, `P11.CatalogueAsBranch`). Equation match: 0 errors. The
  ledger judge: 1 disagreement, the planted Moriarty fault. The fishing's corrections (ISS-130), first pass: the cheatsheet's
  seven (deep minima, Kramers' γ, SQ = λ₂, Nash for potential games, high β holds the same wells longer, the Einstein
  limit assumed, WKB's 2m) and the geophysics book's WKB; CS11-CS18, CS21, G7 re-frozen, consistent; `make -C sherlock
  check` 562 of 562. The sorry-count re-freeze is planned in its box (P2, P13, P14, P20 together).
- **USM (ISS-127, ISS-132, ISS-142).** The audit: 93 of 93 screens, 0 leaks. New settings, each off by default and in
  the USM model: DOCK ▸ RAIL (every panel a button down the left edge), DRAWER ▸ ROUTE (the path as a flight plan),
  HEART ▸ BEAT (a poke each heartbeat at the human scale), with CLOCK, HUD ▸ BAR and APERTURE from earlier. USC in the
  Engine Room (the model's state) and USC's own screen, `?screen=usc`: every claim with its computed state, label and
  verdict, filtered (public/model/usc.json and claims.json from `usc.py app`).
- **USC (ISS-126, ISS-129, ISS-136, ISS-140, ISS-141).** Neovim: `:UscChat` (the chat as it grows, a live outline),
  `:UscDraft`/`:UscSend` (a prompt drafted, spelled en_GB, tagged, sent to VS Code's chat or the Copilot CLI); ISS-129
  closed. `usc.py cite`, `board --issues`, `graph`, `app`, `how` (sherlock/UscHow.lean: how USC works, its order and
  targets proved against the Makefile), `new` (now with the affidavits and the links between issues). A thread queued
  to issues that have all closed is implemented by them (`chats.followed`): ChatCoverage 428 kernel-verified.
  `make -C sherlock chat-pages`: the chats as a reference. NextKB's credit in the editor extensions.

**Rules that stand (author, 18-19 Oct):** music is made in Ableton Live, never outside it; the music
is private (the Soma Machine passes its emotional score in, generates nothing); Phase Plant takes no
audio. Details in ISS-118 and ISS-120 and `registry/studio/standard.yaml`.

## Next

0. AUTHOR: the night's best guesses (each box says which: ISS-127, 128, 129, 130, 131, 132, 136, 137, 140, 141, 142,
   143); each paper's `ai-use:` and the thesis preamble's declaration (bld/sherlock/ai-use.md); UAT `hw-tiles`,
   `hw-tablet-tile`, `hw-linux-tiles`; whether ISS-121 and ISS-122 (no open boxes) close; ISS-127's "turn the features
   on one by one" (the start experience: a design call).
1. USM: the rest of ISS-127's unrouted ideas (the sherlock-glasses, flying-abstract, heat maps, the dimensions as a
   view); USC's screen: Moriarty's findings, the regression run across versions (ISS-132).
2. USF: ISS-130's twelve open boxes, each the author's call (group 2 of the `overnight` view); then the UAT reading of
   the fresh build (bld/, 29 Nov night) and `make dist`.
3. USC: models of what a document describes (ISS-126); the sherlock binary (ISS-141); the chats' threads written into
   their issues (the `overnight` view), each done there or routed.
