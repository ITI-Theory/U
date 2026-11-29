# Current Work

Where the work is now and what comes next: one screen, rewritten (never
appended) at the end of each session (`HAL copilot wrapup`). Older states are
in git history and in `CURRENT-2026-10-01-to-06.md.OBSOLETE`; open items live
in [ISSUES.md](../../ISSUES.md); how we work is in [README.md](../../README.md);
the other working documents are listed in [docs/agent/README.md](README.md).

## Now (29 Nov 2026, updated 02:40; the author asleep, Copilot ploughing on as asked)

Three layers: USF (the theory), USM (the Soma Machine), USC (Sherlock and its tools); guides for each:
[docs/USF.md](../USF.md), [docs/USM.md](../USM.md), [docs/SHERLOCK.md](../SHERLOCK.md). The mandate stands: every
choice a best guess, an option where it can be, easy to change, reported. Beep: `bin\mother-beep.ps1 -Need`.

- **USF (ISS-130, ISS-128).** The model (`TTheory.lean`, export bld/usc/model.json): 800 claims, 282 kernel-verified,
  12 derived, 469 open, 37 refuted, **0 inconsistent**. Every ledger: 524 agree, **0 understated, 0 unbacked, 0
  contradicted**, 79 unrecorded (measurements the model does not hold). P11 repaired as options (the author's
  decisions): the source written -δ everywhere in 3D, the catalogue with compact objects a branch (the USF MODEL
  universal-20-branch, the app's default; rows resting on it hold in `P11.CatalogueAsBranch`). The equation match
  (`make -C sherlock equations-match`): 0 errors. The ledger judge: 1 disagreement, the planted Moriarty fault.
- **USM (ISS-127, ISS-143, ISS-142).** The app audit honest now (measured contrast, clipped text dropped): 0 leaks
  (the INTERPRETIVE at 4D and 8D was hidden panels drawn: `[hidden]` now always hides); the row's claim beside the
  morphism title (audit rerun in progress). Tiles: devices through the relay (`thought@tablet1`), a tour step's
  `layout:`, tiling inside a tile (`level{h(field*2,v(controls,sherlock))}`: panels dock; `app:nvim{...}`: Neovim
  laid out by `:UscLayout`), Linux (i3 tiles the tree; sway, Hyprland placed). ISS-143 closed. Tours: the
  practitioners' ends with `layers/starter-method.usc`; `twenty-one-questions` (the levels' hooks, ISS-124).
- **USC (ISS-129, ISS-137, ISS-131, ISS-142).** One server, two thin clients: VS Code's Problems from
  `sherlock/usc_lsp.py` as Neovim's. A layer's own proofs (`states:`/`proof:`/`disproof:`; `make -C sherlock layer-check`).
  `make -C sherlock ai-use` (0 of 31 papers declare AI use; the evidence per paper), `make -C sherlock cover-letters` (from affidavit and
  model), `lib/format/counts.lua` (a count in prose from its build), the film's script (`make film-script`).

**Rules that stand (author, 18-19 Oct):** music is made in Ableton Live, never outside it; the music
is private (the Soma Machine passes its emotional score in, generates nothing); Phase Plant takes no
audio. Details in ISS-118 and ISS-120 and `registry/studio/standard.yaml`.

## Next

0. AUTHOR: the night's best guesses (each box says which: ISS-127, 128, 129, 130, 131, 137, 142, 143); each paper's
   `ai-use:` and the thesis preamble's declaration (bld/sherlock/ai-use.md); UAT `hw-tiles`, `hw-tablet-tile`,
   `hw-linux-tiles`.
1. USM: the audit's last screens (the row claim beside the title); the options one by one (ISS-127).
2. USF: ISS-130's per-paper refutations (P2-P26): each a repair or a rewording, the author's call; P11's next version.
3. USC: the unrouted chat threads; the guest REPL beyond the editor.
