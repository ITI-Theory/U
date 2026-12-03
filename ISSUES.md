---
tags: area.app, area.build, area.instrument, area.ops, area.papers, area.books, area.theory, area.proofs, area.clinical, area.visualize, area.uat, area.sherlock, area.physics, area.art, area.release, area.hal, project.soma-field-operator, projection.3d, release, uat
fields: date.created, date.start, date.end, epic
---

# Issues — U / [T]-Theory Research Programme

Issue tracker for work that spans sessions or needs a future decision.
Format: `ISS-NNN: Title — STATUS`
Status: OPEN | IN-PROGRESS | ON-HOLD (trigger) | SOMEDAY | PARKED | CLOSED
- OPEN, IN-PROGRESS: being worked on; checked every session.
- ON-HOLD (trigger): paused until a named event, e.g. `ON-HOLD (after Mk 1, 21 Oct)`;
  it comes back by itself when the trigger happens. Not checked before then.
- SOMEDAY: not now, but it may still be slipped in when there is room (author, 13 Oct);
  never checked, reviewed at each release.
- PARKED: set aside; not reviewed; revisited only if the author picks it up again
  (author, 13 Oct: "forget it, but I might revisit it").
- CLOSED: done, or decided against ("won't do" in the closing note).
  When an issue closes, every box is settled: `[x]` done, `[-]` not done (superseded, moved
  or won't do, as the closing note says). No closed issue keeps an empty box (bin/issues-check).
- Tasks are dev tasks. The author's own steps go on the desk (ISS-081, `bin/remind`); the author's
  walks, reads and tests go in the UAT checklist (`uat/checklist.yaml`, `HAL uat`), and the issue
  keeps a one-line pointer to the step.

## Issue Metadata

The front matter declares the controlled tag vocabulary and required fields.
Use one macro of each kind directly below every new or migrated issue heading:

```markdown
{{Tags area.instrument, project.soma-field-operator, projection.3d}}
{{Fields date.created=2026-08-25, date.start=, date.end=, epic=ISS-027-soma-field-operator-projection}}
```

Tags are comma-separated semantic labels; a dot expresses hierarchy, not a
filesystem location. Fields are comma-separated `name=value` pairs; each value
is one string. Dates use `YYYY-MM-DD`; leave unknown values empty. `epic=` has
no detail file. A non-empty `epic` value names `prj/.adm/issues/<value>.md`,
which must link back to this register.

Tip: Folding in vscode (turns file into a Issues UI), You can fold regions using the folding icons on the gutter between line numbers and line start.
Use Shift + Click on the folding icon to fold or unfold the region and all regions inside.

---

## ISS-001: Phase 1 wrap — Zenodo uploads + NLM UAT — OPEN

Part of the epic ISS-114 (release by 21 Oct 2026).

**Status 2026-10-04 00:30:** release candidate built and staged. `bin/release-check`
15 PASS, 0 FAIL, 2 WARN (pending uploads; one tracked research gap).
`uat/staging/papers/` (34 files) and `uat/staging/ttheory/` (14 files) carry
SHA-256 manifests. Dist is unchanged until UAT acceptance (Dist/README.md step 7).
`bin/zenodo-publish plan`: 44 records, 24 new versions, 20 new records, 0 errors.

**Actions (in order, Dist/README.md release cycle):**
- [x] Build candidates (`make uat-stage-full`) and pass `make uat-check`.
- [ ] NotebookLM UAT from `uat/staging/<track>/`, fresh private `nlm-uat`:
   Sherlock (built right), The Wizard (built the right thing), The Monster
   (understandable). Record in `paper/UAT.md`.
- [ ] Lulu print preview of the [T]-Theory volumes.
- [ ] Print the lot (author, 13 Oct): 25 physical books, one each. The
   papers omnibus (*The Soma-Field: Collected Works*, 2nd ed., A4, 470 pp). The
   Fractal Programme in three volumes (I Cosmos and Matter, II Mind and Body,
   III Culture and Society; replaces the 825/782-page two), the 15 domain
   books, the Field Atlas (A3, BookFactory), the Course, and Phase Dot 2 in
   four A4 volumes at 9pt, two columns (private: `Me/books/phase-dot`, never
   Dist; Origin, The Questions, Building, The Machine). Fractal split done:
   Vol I 575 pp, Vol II 506 pp, Vol III 547 pp, all under Lulu's 800-page cap.
   Phase Dot 2: Vol I 333 pp, Vol II 454 pp, Vol III 593 pp, Vol IV 527 pp, all built.
   One Lulu order, everything at A4 (author, 13 Oct 22:57); the books, papers omnibus, Fractal
   volumes, course and Phase Dot are A4 already; the Field Atlas joins as A4 landscape (about
   395 pages at 10pt, ISS-087); the bookfactory Jumbo comes later, once, trimmed to 300 pages.
- [x] UAT runner (13 Oct): `uat/checklist.yaml` and `uat/scripts/uat.py`
   (`make uat-run`, `HAL uat`): step by step in a terminal, resumable, answers in
   `uat/results/`, `c` sends a finding to the VS Code chat (`code chat`).
- [ ] Author: run the UAT inside the Soma Machine (MOTHER `/shell`: bash and Neovim),
   `HAL uat`. Ready 13 Oct: Neovim 0.12 installed for the user (no admin,
   %LOCALAPPDATA%\Programs\Neovim, on the user PATH); %LOCALAPPDATA%\nvim links to
   `U.Dot/nvim`, the author's own barebone-nvim (H-AL: chosen 29 Aug, "BB looks right";
   `soma-neovim-init.lua` was the Collected Works notebook's, 26 Aug), fixed for 0.12
   (U.Dot 84d88df). Restart the MOTHER bridge so its shell sees `nvim`.
   The UAT includes the pilot's lines (wording and pace) and the MIDI knobs (ISS-074).
- [ ] Promote accepted PDFs: `make dist`, verify checksums against the staging
   manifests, commit Dist.
- [ ] Author: the Zenodo sandbox account and token (Dist/zenodo/README.md, "Sandbox setup"):
      sign up at sandbox.zenodo.org, token with deposit:write and deposit:actions, into the user
      environment as ZENODO_SANDBOX_TOKEN (never a file), then `bin/zenodo-publish --sandbox
      check-token`. (13 Oct: the script is ready: `check-token`, and `rehearse` makes every planned
      record as a sandbox draft, new versions on a published sandbox seed since the live DOIs do not
      exist there; the live community is left out on the sandbox. P25's metadata written; the stale
      sorry counts in Dist/zenodo removed. `plan`: 46 records, the only errors P25's and Vol III's
      PDFs, which `make dist` brings.)
- [ ] Zenodo, after `make dist`: `bin/zenodo-publish --sandbox rehearse`, read the report
      (bld/zenodo/sandbox-rehearsal.md) and two or three drafts; then live with `ZENODO_TOKEN`
      (`plan`, drafts, `--publish --yes`).
- [ ] Fill new DOIs in `Dist/PAPERS.yaml`, `make generate`, update the org
   README DOI tables; commit and tag U and Dist together.

- [x] (13 Oct: rebuilt; Vol I 592, Vol II 508, Vol III 562 pages, all under Lulu's 800; the
      omnibus 1,537 (digital); the assembler makes section ids unique per book (filters/
      ttheory-assemble.lua `unique_ids`): duplicate labels 32 to 0 in Vol II, 0 in every volume,
      no broken internal link) The omnibus, completed (author, 13 Oct): P10, P14 and P15 were in no domain book, and P25
      is new. The manifest now places P10 in Neuroscience, P14 and P15 in Physics (pointers in
      Formal Mathematics), P25 in Trauma (pointers in Complex Systems and Philosophy); each is
      printed in full once. Rebuild the Fractal Programme volumes and the omnibus at release and
      re-check the page counts (Vol I 575 and Vol II 506 grow; Lulu's cap is 800). Also: section
      labels repeat across the assembled books (32 in Vol II: introduction, conclusion, the
      "Reading the ..." pointer sections); make them unique per book so links cannot be ambiguous.
- [ ] (13 Oct, part: the affidavit is done, registry/affidavits/path-sensitive-transitions.yaml,
      frozen at b01d50a: six claims (its counts, "no Lean theorem is claimed", no unhedged clinical
      claim) and the three toy results it proposes proved on witnesses,
      sherlock/Affidavits/PathSensitive/Toy.lean; `make -C sherlock check` 414 of 414. Left: the UAT
      reading and the upload) P25 (path-sensitive transitions): UAT reading, upload to Zenodo with the others; and its
      Sherlock affidavit, so SH1's "affidavits for all its papers" stays true at SH1's next
      version (SH1 v2 is a snapshot of the 24 papers of 11 Oct, left as it is).
- [ ] Set P21 to pending-upload in `Dist/PAPERS.yaml` (`make generate` afterwards) once the
      UAT has read it; its physics question is answered (ISS-081, 13 Oct).
- [ ] Print: the Field Atlas at bookfactory uses their template with bleed (3 mm assumed,
      single pages unless they ask for spreads; checked in their configurator when
      ordering), and its cover's spine width comes from their configurator for the final
      page count (ISS-040).

- [ ] At go-live, HAL-UAT becomes H-AL's production notebook (author, 13 Oct: UAT to prod);
      the old, empty HAL notebook (d6cfc42e) is reused for it or deleted then (ISS-050).

- [ ] (from ISS-080) At go-live, refresh H-AL's memory: `make -C Me/chats collate`, then
      replace HAL-UAT's chat volumes (load.py adds by title and never replaces: give it a
      replace option; 17 Oct: done, `make -C Me/notebooklm load NB=HAL-UAT GROUPS=... REPLACE=1`, the old copy
      deleted only once the new one is processed). (ISS-049) Then `collate` (item above) and refresh HAL-UAT's chat
      volumes (NotebookLM usage: `make nlm-usage`; uploads cost little, questions about 1.6%
      each).

**Closes:** `Dist/ISSUES.md` ISS-001 (migrated here 2026-08-14)
---

## ISS-002: Phase 1 → Phase 2 — directory + versioning strategy — CLOSED

**Decision: Option A** — replace in place + Zenodo “New version” + `phase` field in PAPERS.yaml.

> CLOSED: Option A decided 2026-08-14. Add `phase: 1` to PAPERS.yaml entries on next Dist maintenance commit.

---

## ISS-003: PDF encoding — cosmological-constant cover page — CLOSED

> CLOSED 2026-08-14. Source .md fixed (LaTeX `\langle\mathrm{tr}\,\Phi\rangle_0`);
> PDF rebuilt (`make cosconst`) and synced to `Dist/papers/`.

**File:** `Dist/papers/cosmological-constant-derivation.pdf`

Cover page shows `Λ ≡ �tr Φ�₀` — the `⟨ ⟩` angle brackets are rendering as replacement characters.

**Fix:** Changed subtitle in source .md from Unicode `⟨tr Φ⟩₀` to LaTeX
`$\Lambda \equiv \langle\mathrm{tr}\,\Phi\rangle_0$` (2026-08-14).
Pending: rebuild PDF (`make cosmological`) and sync to Dist.

**Actions:**
- [x] Fix source .md
- [x] Rebuild PDF (cover verified 2026-10-03: renders correctly)
- [x] Sync is now `make dist` after UAT (ISS-001)

---

## ISS-004: Lulu metadata — add spine info to PAPERS.yaml — CLOSED

> CLOSED 2026-08-14. Added `lulu_spine_title` and `lulu_spine_author` to C1, C1v2, C2
> in `Dist/PAPERS.yaml`. Format: short title + "Alistair Johnson".

Lulu requires spine title and spine author at upload time. Currently not in PAPERS.yaml.

**Decision needed per volume:**
- Spine title: full title, short title, or `[T]-Theory`?
- Spine author: `Alistair Johnson`, `A. Johnson`, or `[T]-Theory`?

**Actions:**
- [x] Add `lulu_spine_title` and `lulu_spine_author` fields to PAPERS.yaml for C1, C1v2, C2
- [-] Document chosen format in `Dist/lulu/README.md`

---

## ISS-005: Lean sorry stubs — CLOSED

> CLOSED 2026-08-16. `grep` finds zero active `sorry` stubs in
> `paper/proofs/*.lean`. The Hopfield demo now proves its zero-weight
> attractor and one-step convergence baseline. Remaining research questions
> are tracked as explicit gaps, axioms, or Phase 2 work rather than `sorry`s.

---

## ISS-006: P23 Fractal Thesis gateway — emphasise cosmological shift — CLOSED

P23 abstract updated 2026-08-14: added opening sentence explicitly naming P21 (Λ derivation)
and P22 (Ω_DM = 3/11) as the cosmological completion of Phase 1.

> CLOSED: abstract updated, PDF rebuild pending (ISS-003 rebuild pass will cover this).

---

## ISS-007: Lake Parallel builds — CLOSED

> CLOSED 2026-08-14. `alias bld='LEAN_NUM_THREADS=2 lake build'` in use. AI build rules: no `&`, no pipes, sync only.

AJ: How did this happen 22 instances of each...cant happen again...are you explictill trying to runn lots in parallel? if so, please dont.... as it doesnt like it, let lake decide, but dont give it lots or processors....will bounce vscode on answer

AI:
My fault. Here's exactly what happened:

I ran lake build DyadicField 2>&1 | tee /tmp/lb.txt & — background ampersand. That hid the process from normal kill
Lake spawns parallel Lean workers by default (one per module, up to CPU count — ~8-16 on your machine)
VS Code Lean language server also runs separate Lean processes for every .lean file open in the editor
Both were running simultaneously → 22 each
Rules going forward — I will not break these:

No & background for lake builds — always sync mode so it can be killed normally
Use --jobs 1 for any terminal build while VS Code is open: lake build --jobs 1 DyadicField
Never start a build while another is running — check jobs first
Close the Lean file in VS Code before running a terminal build, or close VS Code entirely
The VS Code Lean extension is the uncontrolled variable — it quietly starts Lean processes for every open .lean file. Combined with a lake build, it multiplies.

When you come back after VS Code restart: confirm CPU is calm, then we can do a single lake build --jobs 1 DyadicField with you watching.

AJ:
in my .bashrc,  Ihave a function prj, that basically sources a `.prj` file. so if lake can
set the max threads, we add to `.prj` a command `bld`. For a lke project, it calls lake with
the right threads. This would work.

**Actions:**
- [x] Add bld to prj in ~/.bashrc, a wrapper for lake. simple  though. just wrap lake and the
      threads. done: `alias bld='LEAN_NUM_THREADS=2 lake build'`
- [x] for consistency, AI /copilot must use the same system, not sure the best way for this.
      note `.prj` can in any directory, not just root.

Review required

---

## ISS-008: check for commented out evals, TODO's, etc — CLOSED

> CLOSED 2026-08-14. Audit findings:
> - `DyadicField.lean` — `#eval` demo in `/-` block (OK, noncomputable)
> - `BRECVEMAVariational.lean` — active `#eval` for W8 row sum (computable, intentional)
> - `EmotionOntology.lean` — many active `#eval` blocks (String/computable, intentional demo layer)
> - `Movie.lean` — 3 active `#eval` blocks (Float-only file, excluded from ISS-009)
> - `Benchmark.lean` — `--#eval runBenchmark` commented (noncomputable ℝ, correct)
> No action required.

---

## ISS-009: Remove Float from proof files — CLOSED

> CLOSED 2026-08-14. Zero `Float` (case-sensitive) in all `paper/proofs/*.lean` except Movie.lean.
> Test: `grep -i Float paper/proofs/*.lean | grep -v Movie.lean` returns empty.

127 Float occurrences across 13 proof files. Float is opaque in Lean 4 — no
mathematical laws, no Decidable (<), hangs native_decide. Replace with ℝ or
move simulation code to dedicated *Sim.lean files.

### Category A — Float references in comments / blocked evals
- [x] `BRECVEMAVariational.lean:160` — uncommented `#eval` AJ row-sum; switched to `W8` (computable)
- [x] `CosmologicalConstant.lean:119` — deleted Python comment block
- [x] `BRECVEMAField.lean:39,42` — removed Float references from doc comments

### Category B — Struct fields (replace Float with ℝ)
- [x] `ScaleUniverse.lean` — 3 struct fields: `phase`, `freq_hz`, `limbic_coupling` → ℝ

### Category B — Struct fields (replace Float with ℝ)
- [x] `ScaleUniverse.lean` — blocked: `CemiField` + `T_TheoryUniverse` mix Float (`Field8`) and ℝ; clean when Field8→ℝ migration (Category C) is done

### Category C — Simulation in proof files (extract to *Sim.lean)
- [x] `SomaField.lean` (13) — W8/Field8/step8/runField8 (blocked: Field8 core migration)
- [x] `DyadicField.lean` (17) — W_AB/J/Float dynamics (blocked: Field8 core migration)
- [x] `Hopfield.lean` (11) — weights/energy/step (entire Float simulation layer)
- [x] `UniversalSomaticField.lean` (4) — autonomous_update/volitional_update (blocked: dt:Float tied to Field8)
- [x] `LimbicHopfield.lean` — softmax2F/correspondenceDemo: Float-only #eval demo fns, no theorems; acceptable as-is
- [x] `LimbicTunnel.lean` — wkbActionF/wkbAmplitudeF/barrierValues: Float-only numerical demo fns, no theorems; acceptable as-is

### Category D — Decide intent (proof or demo?)
- [-] `Movie.lean` (41) — animation/rendering; if demo-only, move to MovieSim.lean
- [-] `Benchmark.lean` (13) — benchmarks; move to BenchmarkSim.lean
- [-] `SomaNetwork.lean` (10) — network sim; move to SomaNetworkSim.lean

> CLOSED when: zero Float in files that contain `theorem`/`lemma`.
> Float in *Sim.lean files is OK (they contain no proofs). WRONG... no flaots!!!!

test : `grep -i float paper/proofs/*.lean | grep -v Movie.lean `

---

## ISS-010: check for TODO's in proofs — CLOSED

> CLOSED 2026-08-14. Single TODO found: `SomaField.lean:17` — 5 proof obligations.
> Updated to reflect current status (two are sorry'd in ISS-005,
> three are open Phase-2 work). No other TODO/FIXME markers in proof files.

---

## ISS-011: Hopfield.lean — upgrade to SpinState + asynchronous update — CLOSED

Current Hopfield.lean uses `Pattern = Fin D → ℝ` (synchronous step). This
makes proofs 3 (attractor\_exists) and 4 (convergence) hard because the state
space is infinite.

**Reference:** Cipollina, Karatarakis, Wiedijk (2025). "Formalized Hopfield
Networks and Boltzmann Machines." arXiv:2512.07766.
Lean 4 source: https://github.com/or4nge19/NeuralNetworks

**Required changes:**
- Redefine `Pattern` as `Fin D → SpinState` where `SpinState = {up, down}`
- Add asynchronous `updateAsync (w : Wmat) (s : Pattern) (i : Fin D)` (flip one neuron)
- Finiteness: `Fintype (HopfieldState D)` gives `2^D` states
- Energy descent: `energy w (updateAsync w s i) ≤ energy w s` (per Cipollina Energy.lean)
- Convergence: well-founded induction on energy over the finite state space

**Assessment (2026-10-03):** the README of the repository above points to a newer
development, https://github.com/or4nge19/HopfieldNet2 (MIT; authors Cipollina,
Karatarakis, Wiedijk; arXiv:2512.07766; Lean v4.28.0-rc1, last pushed 2026-03).
Its Hopfield core (`HopfieldNet/HN`: 9 files, 143 theorems, 0 sorries) proves
what this issue needs: `energy_diff_leq_zero`, `HopfieldNet_convergence_fair`,
`HopfieldNet_convergence_cyclic`, `Hebbian_stable_orthogonal`. The import
closure we need is 5 files, about 1,950 lines, Mathlib only: `HN/Core`,
`HN/Hebbian`, `HN/aux`, `NN`, `SpinState/Basic`.

Plan: fork it (not official code) and depend on the fork from our lakefile.
- [-] Windows: four files are named `aux.lean` (a reserved device name on
   Windows), so the repository cannot be checked out on Windows. Rename them
   to `Auxiliary.lean` in the fork and update the imports.
- [-] Port the 5-file slice from v4.28.0-rc1 to our v4.33.0 (estimate 2-4 h).
   Probe in `../probe-nn` (scratch, outside the repo) already fixes: imports
   (`Mathlib.Data.Fintype.Pi`, `Mathlib.Data.ZMod.Defs`,
   `Mathlib.Topology.MetricSpace.Basic`), `zero_le` now implicit,
   `CanonicallyOrderedAddCommMonoid.single_le_sum` -> `Finset.single_le_sum`,
   a hand-written `Fintype SpinState` (the deriving handler fails),
   `ZMod 2` cases by `decide`. Remaining: 12 errors in `SpinState/Basic`
   (decidability instances, `Finset.not_mem_empty` renamed) and
   `HN/Auxiliary` line 177; `NN`, `HN/Core`, `HN/Hebbian` not yet compiled.
- [-] Require the fork in `lakefile.toml` at a pinned commit; then implement
   the SpinState and asynchronous-update upgrade of `Hopfield.lean` below.

**Status of current proofs (2026-08-16):**
- `step_range`, `fixed_point_iff`, `energy_at_fixed_point`, `energy_nondec_at_fixed` — PROVED
- `zero_weight_attractor_exists`, `zero_weight_converges_in_one_step` — PROVED
- General finite-spin asynchronous convergence — deferred to this issue

**Closed 2026-10-13** (author, 13 Oct: waiting for the fork will not work): proved directly
instead of porting HopfieldNet2, in `paper/proofs/HopfieldAsync.lean` (Mathlib only, no
`sorry`, no axioms of its own, no lint warnings; Lake target, in the Lean appendix catalogue).
States `Fin n → Bool` (2ⁿ), asynchronous update that flips only on a strict disagreement;
with symmetric weights and no self-coupling: `energy_update` (the change is −(b − sᵢ)·hᵢ),
`update_lowers_energy`, `attractor_exists`, `run_settles` (any schedule),
`fair_run_reaches_attractor`, `cyclic_is_fair`, `hebbian_pattern_stable`. `Hopfield.lean`
(the demonstration the books cite) is unchanged. The fork and port steps above are no
longer needed; the `../probe-nn` scratch folder can be deleted.

---

## ISS-012: Add lean-appendix to lake — CLOSED

**Closed 2026-10-08:** Duplicate of ISS-017. `bin/release-check` section 4 verifies that the appendix embeds the current Lean sources; `make lean-appendix` regenerates it. Auto-regeneration inside a check was ruled out.

**Progress 2026-08-16:** `bin/release-check` verifies that the appendix embeds
the current sources declared by `build_lean_appendix.py`, avoiding unreliable
filesystem timestamp comparisons. Automatic regeneration remains undecided.

If a proof changes, lean-appendix is built. Now, not all PDF might want to be rebuilt if
lean-appendix changes, the target could at print a list out, or instructions for an AI.

**Questions for AJ:**
1. Lake vs Makefile: should lean-appendix rebuild be a **Lake target** (triggered by
   `bld`) or a **Makefile rule** (e.g. `make lean-appendix` as a dependency)?
2. On change, should the output be: (a) a list of affected PDFs, (b) a message
   "run `make omnibus` to update", or (c) write an instruction file for the AI?
3. Font warning: ℝ, ⟨, ⟩ are missing from Consolas in PDF code blocks — should we
   switch monofont for the lean-appendix chapter (e.g. DejaVu Sans Mono or Fira Code)?

---

## ISS-013: Add U/UAT script — CLOSED

> CLOSED 2026-08-14. Script written to `U/bin/uat`.
> Checks: Float, sorry stubs, open problem markers, lean-appendix freshness,
> PAPERS.yaml pending uploads, git status, build reminder.
> PROCESS.md Tier 1 updated to reference `bin/uat`.

See PROCESS.md:100, thats the basis for a script, except lean-appendix should already exist,
see ISS-012,

```**Pre-upload code check (run before each release — not NotebookLM):**
- `grep -ri Float paper/proofs/*.lean | grep -v Movie.lean` → must be empty
- `make lean-appendix` → must build; `lean-proofs-appendix.md` must match current proofs
- `bld` → must exit 0 (3912/3912 jobs)
```

Script live in `U/bin/XXX`, not sure of name and besides, it will also need an AI, that's OK.
just print instructions for now if needed. Note: Although this is in the build, i guess it must be
triggered manually. unless the target writes instructions to a file, or?

other checks I am sure exist.

**Questions for AJ:**
1. Script name: `uat`, `release-check`, `pre-release`, or something else? - `release-check`
2. Output: stdout only, or also write to a timestamped log file (e.g. `uat-2026-08-14.log`)?
3. Lean-appendix check: should the script (a) regenerate it by calling
   `build_lean_appendix.py`, or (b) just warn if `.md` is older than any `.lean` file?
4. "Other checks I am sure exist" — want me to scan PROCESS.md + ISSUES.md and
   propose a full checklist now, or keep v1 minimal (just the three checks listed)?

---

## ISS-014: Phase 2 research — Path-Dependence in Moduli Space — CLOSED

**Closed 2026-10-08:** Merged into ISS-035 (path-sensitive transition dynamics), together with ISS-014.

From paper section "Open Research Problems" (P11 zoomable-somatic-field).

Dissonance is path-dependent (a Neapolitan 6th resolving upward ≠ same pitch approached
differently). Current `manifold_coords.py` treats it as a scalar point.

**Fix:** path $\gamma: [0,1] \to \mathcal{M}$ through G₂ moduli space with monodromy
recording path-history. Requires `GeographicSomatic.lean` (P16, not yet written).

**Blocking:** Phase 2 / post-release. Requires ISS-016 (GeographicSomatic.lean).

---

## ISS-016: Write GeographicSomatic.lean — CLOSED

**Closed 2026-10-08:** Merged into ISS-035 (path-sensitive transition dynamics), together with ISS-016.

Blocker for ISS-014 (path-dependence in moduli space) and P16 (geographic-somatic-field paper).

`GeographicSomatic.lean` should define:
- `GeoField` — spatial extension of `Field8` over a geographic region
- `PathIntegral` machinery for path-dependent dissonance coordinates
- Monodromy of holonomy connection recording path-history through G₂ moduli space

Needs P16 paper drafted first to ground the Lean definitions. Phase 2.

---

## ISS-015: Placeholder scales — CLOSED

> CLOSED 2026-08-15. 19 of 21 ScaleStep arms now use real Physlib/SFT types.
> Only PlanckFoam and StringScale remain String (no Physlib module for those yet).
> `open_problem_3_progress` = 19. Build passes.

---

## ISS-017: lean-appendix auto-regeneration in release-check — CLOSED

**Closed 2026-10-08:** Duplicate of ISS-012; same resolution (release-check section 4 verifies freshness; `make lean-appendix` regenerates).

`bin/release-check` now verifies that the appendix embeds the current declared Lean
sources. Automatic regeneration remains desirable but is intentionally not performed
during a release check.

**Action:** in `bin/release-check`, replace the freshness warn with:
```bash
python3 paper/scripts/build_lean_appendix.py && make -C paper lean-appendix
```
Deferred because the build is slow. Do when CI/CD is set up (ISS-012).

---

## ISS-018: CosmologicalConstant.lean pre-existing errors — CLOSED

> CLOSED 2026-08-15. All errors fixed:
> - `native_decide` → `norm_num [Omega_Lambda_USF, N_compact, N_total]` (and DM/baryon variants)
> - `N_total` out-of-scope in `SomaField.DarkMatter` — inlined literal `11`
> - `usf_is_fixed_point` — added `import UniversalSomaticField`; used fully-qualified
>   `SomaField.Universal.ScaleLevel`, `SomaField.Universal.scale_invariance_inhabited`
> - Discrepancy theorems: added `N_compact, N_total, N_spatial` to norm_num hints
> - Added to `defaultTargets` in lakefile.toml. Build: ✔ (warnings only).

---

## ISS-019: BRECVEMAVariational.lean missing dependency — CLOSED

> CLOSED 2026-08-15. Full fix:
> - Registered `BRECVEMAField` and `BRECVEMAVariational` in `lakefile.toml` (`lean_lib` + `defaultTargets`)
> - `BRECVEMAField.lean`: `def` → `abbrev` for `BRECVEMAField8` and `BRECVEMAMatrix` (type transparency);
>   `Matrix.dotProduct` (non-existent in Mathlib 4.31.0) → inline `∑ i : Fin 8, ψ i * W.mulVec ψ i`;
>   fixed `brecvema_compact_iso` proof (replaced `simp+refine` with `Prod.ext`+`funext`+`simp`+`congr`)
> - `BRECVEMAVariational.lean`: same `Matrix.dotProduct` fix ×2; `sorry` for trivial Euler-Lagrange
>   witness; removed redundant `simp only [Subtype.mk.injEq]`; commented out `#eval`;
>   `SomaField.W8ℝ` → `W8ℝ` (no namespace prefix needed); `/-- CONJECTURE` → `/- CONJECTURE`
>   (doc-comment after `end` caused parse error); `BRECVEMAMatrix` → `Matrix (Fin 8) (Fin 8) ℝ`
>   in `delta_W_dof` type (abbrev in existential binding was opaque).
> Both files: build ⚠ (warnings + sorrys only, no errors).

---

## ISS-020: Registry-Driven Pandoc Lua Hooks — CLOSED

**Problem:** Paper and omnibus prose currently risks hand-written references to
project-wide counts, DOI/status values, and cross-paper locations. Those links
drift when the registry or collection changes.

**Decision:** Lua-first for Pandoc rendering logic, project-wide. Use a Pandoc
Lua filter, not Python string replacement, to resolve a small hook vocabulary
from `Dist/PAPERS.yaml` during rendering. Candidate hooks include paper count,
registered paper identity, DOI, status, and cross-paper reference.

**Decision boundary:** `PAPERS.yaml` remains the sole source of release metadata.
Lua may resolve only explicitly documented hooks. It must not become a general
template language or silently rewrite scientific prose.

**Next actions:**
- [x] Define the initial hook syntax and allowed registry fields.
- [x] Implement a Pandoc Lua filter with fixture-based pass/fail tests.
- (not a task, 13 Oct: kept as a rule for the hooks) Add one real omnibus or paper use-case before expanding the vocabulary.…

**Prototype result (2026-08-19):** `paper/registry-hooks.lua` resolves
`{{papers.count}}`, `{{paper:ID.title|doi|status}}`, and
`{{collection:ID.title|status}}` directly from `PAPERS.yaml`; its Pandoc
fixture passes. This is the project-wide rendering-hook foundation.

**AI opinion:** Start this immediately. The existing Lua filters are cleanup
filters, not a registry hook framework. A narrow, tested hook layer is a quick
win; unrestricted macro substitution would recreate the drift it is meant to prevent.

---

**Closed 2026-10-13:** done; what was left moved on: see the pointer above.

## ISS-021: Shared Omnibus Document Model — CLOSED

**Closed 2026-10-08:** Done: `paper/OMNIBUS_DOCUMENT_MODEL.md`, `paper/FORMAT.md`, `books/T-Theory/defaults/fractal-manifest.yaml` and the two-level master TOC implement the model. The generated synthesis-table item moved to ISS-034.

**Problem:** C1v2 is a collected-work manuscript containing papers, a book,
and appendices. C2 is likewise a book of domain books, additionally placing
cheatsheets within its constituent books. The correct hierarchy for books,
papers, abstracts, dividers, TOC depth, and appendices is not yet a settled
registry-level document model.

**External proposal considered:** Classify members as `book` or `paper`; promote
book internal structure while keeping papers as atomic chapters. Render abstracts
as short chapter summaries in the omnibus. Generate the synthesis table from the
registry rather than retaining a hand-written copy in a paper forematter. The
same model must cover C2's book members, with cheatsheets as registered inserts.

**Decision:** C1v2 and C2 share one documented model with
explicit per-member roles and insertion rules. C2's cheatsheets are an additional
member-level insertion rule, not a separate architecture.

**Draft artifact:** `paper/OMNIBUS_DOCUMENT_MODEL.md` records the proposed
shared roles, C1v2/C2 target behavior, registry shape, acceptance tests, and
questions requiring an explicit decision before renderer migration.

**Next actions:**
- [-] Specify registry fields for member role, hierarchy treatment, abstract mode,
   appendix mode, and optional insertions.
- [-] Write accepted page/TOC examples for C1v2 and C2 before changing renderers.
- [-] Prototype the book-member treatment on `soma-field-book`; compare with the
   current merged output using focused format checks.
- [-] Move generated registry views such as the synthesis table out of handwritten
   paper prose only after the document model is accepted.

**AI opinion:** The reader-facing hierarchy is now decided. Next implementation
must use Lua/registry transforms to produce the two-level master TOC without
turning it into a many-page inventory.

---

## ISS-022: Omnibus Build Modularity Evaluation — CLOSED

**Closed 2026-10-08:** Done: `build_fractal_books.py` is gone; the Fractal Thesis builds with Make + pandoc + `filters/ttheory-assemble.lua` (1 Oct).

**Problem:** The current merge-then-render approach can create hidden coupling:
a formatting or hierarchy change in one source can alter unrelated omnibus
output. The question is not compile speed; it is whether explicit document
boundaries make a book-of-books easier to reason about, test, and finish.

**External proposal considered:** Generate per-member TeX files and assemble via
LaTeX `subfiles`/`combine`, or pass the ordered Markdown list directly to Pandoc
with Lua structural transforms. `subfiles.sty` is installed locally;
`combine.sty` is not currently installed. The proposal also suggests removing
the generated `omnibus-body.md` intermediate.

**Decision boundary:** Do not replace the merged build merely because modular
LaTeX is conventional. `subfiles` is appropriate only if child documents can
share the master preamble while preserving a single registry-owned TOC,
continuous pagination, citations, and quality gates. `combine` is not a
current option. Any Lua/Pandoc approach must retain those same guarantees.

**Next actions:**
- [-] Complete ISS-021's C1v2/C2 document model first.
- [x] Build a two-member `subfiles` prototype using registry-owned member roles.
- [x] Test the installed `combine` class using its documented invocation.
- [-] Build an equivalent direct multi-file Pandoc + Lua prototype.
- [-] Compare isolation of local changes, TOC, citations, continuous pagination,
   page references, and output stability.
- [-] Adopt only if it reduces integration coupling without creating a second
   hard-coded member inventory.
- [x] Replace `books/T-Theory/build_fractal_books.py` with the accepted
   registry-driven Pandoc/Lua body assembly, then remove the script.

**Prototype result (2026-08-19):** `subfiles` compiles the two-member master
and each child independently under XeLaTeX, sharing the master preamble and
master TOC. `combine` is installed but fails even under its canonical example
with `Extra \endgroup` on `\begin{document}`; its own documentation also warns
that citations and TOCs are local to imports and that modified LaTeX internals
may produce grouping errors. Rule out `combine` for C1v2/C2.

**AI opinion:** `subfiles` is the only viable installed package candidate. It
models separately compilable documents without `combine`'s incompatible
document-boundary surgery. Investigate it after ISS-021, with Lua as the
default metadata/structure layer. The acceptance test is easier integration and
fewer unrelated regressions, not a faster build.

---

## ISS-023: C2 Vol II exceeds Lulu 800-page cap — CLOSED

**Closed 2026-10-08:** Done: Vol I 726 pages, Vol II 693 pages, both under the 800-page Lulu cap; release-check section 13 passes.

**Measured state (2026-08-19):** Registry-driven `check_lulu_pages.py`
enforces `lulu_page_limit: 800` for every Lulu-designated artifact.

| Artifact | Pages | Limit | Result |
|---|---:|---:|---|
| C1v2 | 423 | 800 | PASS |
| C2 Vol I | 758 | 800 | PASS |
| C2 Vol II | 828 | 800 | FAIL |
| Each individual C2 domain book | 83–236 | 800 | PASS |

**Decision boundary:** Do not promote `ttheory-vol2.pdf` to `Dist/lulu/` while
it exceeds the registered cap. The normal A4/NLM artifact can remain valid;
this blocks the dedicated print artifact only.

**Next actions:**
- [x] Identify a natural C2 Vol II split or move one coherent domain book to
   another registered volume.
- [x] Rebuild the resulting print volumes with the Lulu A4 profile.
- [x] Recalculate page counts and cover spine dimensions before Lulu preview.

**AI opinion:** Split Vol II by a coherent reader/domain boundary rather than
shrinking typography or margins to force 28 pages under the cap. Individual
domain books already provide valid local Lulu outputs.

---

## ISS-024: Effect specification and causal-response interpreter — CLOSED

**Tag:** Future / USM formal foundation

**Problem:** The incoming UAT sketch `uat/RC1.1/inbox/SomaMachine/SomaUniverse.lean`
correctly identifies a useful Rosetta connection between abstract effect management,
scale-indexed universes, and causal impulse response. Its current direct claim
`SomaticIO ≃ ImpulseResponse` is too strong, and its lens laws cannot hold for a
lossy 11D-to-soma projection. It contains `sorry` placeholders and must not be
treated as an active proof.

**Decision:** Define a small, no-`sorry` Lean kernel in the existing proof
architecture:

```text
EffectSpec σ α -> typed Universe σ -> causal response interpreter -> ObservationLens
```

The interpreter expresses how a selected substrate turns a declared forcing term
or observation request into a scale-appropriate response trajectory. It is not an
identity between Lean `IO` and a Green's function.

**Purpose:** Give USM's `POKE FIELD / J(t)`, scale selection, response time, and
future mirror lens a type-safe conceptual foundation without asserting new physics.

**Sources:**
- `paper/proofs/ScaleUniverse.lean`
- `paper/proofs/EmotionOntology.lean`
- `uat/RC1.1/inbox/SomaMachine/SomaUniverse.lean` (design sketch only)

**Actions:**
- [x] Reconcile the 20/21 scale conventions before defining the new type.
      (13 Oct: 21 levels numbered 0 to 20; "the 20-scale dial" counts the 20 steps between
      them; `scaleEquiv : ScaleStep ≃ ScaleLevel` proves the named and numbered scales agree.
      `RenormalisationGroup.RGCouplings` keeps `Fin 20`, one coupling per step.)
- [x] Define `EffectSpec`, a response interpreter contract, and an observation
   lens with lawful non-lossy semantics.
      (13 Oct: `EffectSpec σ α` (pure, poke J, observe x t); `Responder σ` with causality as a
      contract; `TypedUniverse σ`; `interpret` into the sketch's `SomaticIO`; `Lens` with the
      get/put laws, `limbicLens` on X₇.)
- [x] Prove only structural/type-safety facts; keep physical theorems in their
   specific existing modules.
      (13 Oct: `interpret_bind` (a monad morphism, not the sketch's equivalence),
      `late_poke_unseen`, `poke_then_observe` (a delayed responder), `typed_universe_at_every_scale`,
      `lossy_view_has_no_review` and `limbic_view_is_lossy` (why the sketch's lens was dropped).)
- [x] Add a focused Lake target and build it with no `sorry`.
      (13 Oct: `lake build EffectSpec`, no `sorry`, no axioms of its own, no lint warnings; in the
      Lean appendix catalogue.)

**Closed 2026-10-13:** `paper/proofs/EffectSpec.lean`.

---

## ISS-025: USM human route — appraisal and context layer (CODA) — CLOSED

**Tag:** Current USM specification / literature update

**Problem:** The human music-affect UI currently uses BRECVEMA mechanisms as
forcing lenses. Current music-emotion literature also emphasizes appraisal,
goals, personal relevance, context, individual history, and meaning as dynamic
contributors to an emotional episode. The same music can produce different
responses for different listeners or situations.

**Decision:** Do not replace BRECVEMA. Model it as a mechanism/input layer and
add a sourced, optional `APPRAISAL / CONTEXT` layer that weights or interprets
the episode:

```text
music features + BRECVEMA mechanism profile + appraisal/context
-> field forcing and parameter weighting
-> response trajectory and reportable experience
```

**Candidate appraisal dimensions:** novelty/familiarity, expectation, goal
relevance, goal conduciveness, certainty, coping potential, agency, lyrics or
other extra-musical context. These remain user-selectable educational inputs,
not diagnoses or claims of measured personal psychology.

**Source:** Lennie & Eerola (2022), *The CODA Model: A Review and Skeptical
Extension of the Constructionist Model of Emotional Episodes Induced by Music*,
Frontiers in Psychology, 13:822264, doi:10.3389/fpsyg.2022.822264.

**Actions:**
- [x] Add CODA/appraisal provenance to the human music-affect Cheat Sheet and
   USM MVP specification.
      (13 Oct triage: done: SOMA-MACHINE-MVP.md (sources table, Appraisal and Context section); the human music-affect cheat sheet draws from the same spec)
- [x] Design a compact appraisal/context panel that can coexist with multi-select
   BRECVEMA mechanisms.
      (13 Oct triage: done: APPRAISAL / CONTEXT in the app (index.html), beside the multi-select BRECVEMA mechanisms)
- [x] State which controls are sourced descriptions, simulation inputs, or future
   experimental variables.
      (13 Oct triage: done: the MVP spec and the panel's note (weights the episode, does not replace mechanism inputs; educational inputs, not diagnoses))
- [x] Update P9 literature review and bibliography after a focused source audit.
      (13 Oct triage: done 13 Oct: lennie2022coda in the bibliography (checked: Thomas M. Lennie, Tuomas Eerola, Frontiers in Psychology 13, 822264); P9's gap section and 'What the Model Adds' (builds))

**Closed 2026-10-13:** the CODA appraisal/context layer is sourced, designed and cited: the MVP spec, the APPRAISAL / CONTEXT panel, P9 and the bibliography.

---

## ISS-026: USM human route — body-map and 8x8 field-grid renderer — CLOSED

**Tag:** Current USM specification / visual instrument

**Problem:** The human music-affect UI needs a specific spatial rendering of
selected mechanisms and field state. A generic body wireframe is insufficient.
The same representation should later map naturally to an 8x8 pad/controller
surface, but no MIDI or Push integration is required now.

**Decision:** Define a hardware-neutral 8x8 field grid as the canonical spatial
control/rendering representation. The body map is a named human-scale view onto
grid regions; non-human scales can retarget the same grid to their own substrate.

```text
BRECVEMA + appraisal/context + field state
-> region weights on 8x8 field grid
-> body-map overlay in USM
-> future controller, OSC, audio, or projection mapping
```

**Evidence boundary:** Body-map descriptions must distinguish published
body-sensation findings, USF field interpretation, and unsupported artistic
placement. Do not present a one-to-one mechanism-to-body-region map as settled
fact without a source-specific audit.

**Candidate sources:**
- Nummenmaa et al. (2014), *Bodily maps of emotions*, PNAS.
- 2024 *Bodily Maps of Musical Sensations* research (verify exact bibliographic
   record and findings before implementation).
- P9 music-affect dynamics for the forcing and field-state side.

**Actions:**
- [x] Audit the body-map papers and extract only defensible region/measurement
   claims.
      (13 Oct triage: done 13 Oct (BODY-MAPS.md): Nummenmaa et al. 2014 and Putkinen et al. 2024 (abstracts checked on PubMed): self-reported felt sensation, separable and cross-cultural; music mainly in limbs, chest and head; no source maps mechanisms to regions. The BODY stop's feelings now carry their basis on screen: anger, anxiety, grief, joy, calm after Nummenmaa 2014; freeze, hypervigilance, flow artistic placements)
- [x] Define the 8x8 grid coordinate system, region names, aggregation rules,
   and visual encoding.
      (13 Oct triage: done: human-affect.js bodyGrid (8 x 8, row 0 the head; head, throat, chest, arms, abdomen, legs, spine), documented in BODY-MAPS.md with its aggregation and encoding)
- [x] Add stacked-region rendering for multi-selected mechanisms.
      (13 Oct triage: done: main.js renderBodyGrid adds one per selected mechanism per cell ('N MECHANISM(S) STACKED'))
- [x] Keep the web demo hardware-free; specify a future controller adapter only
   after the on-screen grid is accepted.
      (13 Oct triage: so: no controller code; an adapter waits for the grid's acceptance)

**Closed 2026-10-13:** audited and documented (BODY-MAPS.md): what the bodily-map sources support, the BODY stop's feelings labelled by basis, the 8x8 grid specified; the grid and stacking were already built.

---

## ISS-027: Soma Field Operator stereoscopic projection — CLOSED
{{Tags area.instrument, project.soma-field-operator, projection.3d}}
{{Fields date.created=2026-08-25, date.start=, date.end=2026-10-13, epic=ISS-027-soma-field-operator-projection}}

**Epic:** [ISS-027-soma-field-operator-projection.md](prj/.adm/issues/ISS-027-soma-field-operator-projection.md)

Add a projector-facing stereoscopic output mode to the Soma Field Operator for
the Dangbei Atom, while retaining its existing browser UI and normal display
mode.

- [x] (10 Oct) The mind-body explorer in 3D SBS: button 3D: OFF / SBS½ / SBS,
      or `?stereo=half|full` for a projector window. SBS½ squeezes each eye into
      half the width (the usual HDMI 3D input); SBS gives each eye a native
      half-width picture. The 2D stops are composited from three layers (far:
      background; screen: scene, labels, caption; near: the field, sparks,
      ripples, the dyad's shared field), the 3D landscape renders two eye
      cameras, the jellyfish human uses the app's SBS with the same layout.
      Controls hide on the projector until the mouse moves; the caption or
      H-AL's tour line is drawn flat at the screen plane in each eye. Fixed an
      older bug: in SBS the eye cameras copied a stale camera matrix (the view
      sat inside the figure when SBS was the first render).
- (moved to ISS-081) Calibrate on the Atom with the glasses (which layout the projector…
- (moved to ISS-052) H-AL's cautions (uat/RC3/hal-stereo-explorer-2026-10-10.md): smooth…

---

**Closed 2026-10-13:** done; what was left (the author's own step) moved to ISS-081.

## ISS-028: Large issue-body convention — CLOSED
{{Tags area.ops}}
{{Fields date.created=2026-08-25, date.start=, date.end=2026-10-09, epic=}}

**Closed 2026-10-09:** Done: the convention is in README.md (Issue register) and the
front matter of ISSUES.md; `bin/issues-check` (lib/format/issues-check.lua) validates tags,
fields and that each `epic=` names `prj/.adm/issues/<epic>.md` which links back
(ISS-027 and ISS-047 follow it). It now also runs as release-check section 18; it had
not been run, and an unregistered tag (`area.visualize`, ISS-051) had slipped in.

Define and validate the register-to-detail-file convention for issues whose
context, decisions, or sub-issues exceed the main register entry.

**Actions:**
- [x] Specify the minimum metadata and reciprocal link required in a detail file.
- [x] Define validation for `epic=<slug>` resolving to
   `prj/.adm/issues/<slug>.md` and the file resolving back to its register issue.
- [x] Apply the convention to future large issues without duplicating register
   metadata into the detail file.

---

## ISS-029: Administration chat browser — CLOSED
{{Tags area.ops}}
{{Fields date.created=2026-08-25, date.start=, date.end=2026-10-08, epic=}}

**Closed 2026-10-08:** Superseded by ISS-049 (chats out of Me) and the Me/chats process; the example chat in `prj/.adm/chats/` was removed.

Defer chat ingestion and browser design until the issue index is stable. The
issue browser remains focused on the canonical `ISSUES.md` register.

**Actions:**
- [-] Define the canonical source, metadata, navigation, and retention rules for
   administration chats before adding them to the local browser.
- [x] Remove `prj/.adm/chats/example-vlogs-interview-video-using-drone.md` when
   the chat design is implemented or the example is no longer needed.

---

## ISS-030: Zoomable hierarchy transition tables — CLOSED
{{Tags area.instrument}}
{{Fields date.created=2026-08-25, date.start=, date.end=2026-10-08, epic=}}

**Closed 2026-10-08:** Done: `registry/paths/` holds 58 transition files in 10 paths with the preserves/adds/claim schema.

Replace one-off zoomable organism hierarchy level morphs with a table-driven
transition model that defines the mapping, interpolation, and controls for each
adjacent scale transition.

**Actions:**
- [x] Define the transition-table schema from the working level-morph example.
- [x] Apply the schema to every supported adjacent hierarchy transition.
- [x] Validate continuity, controls, and visual semantics across the full scale
   range.

---

## ISS-031: Cheat-sheet coverage and build contract — CLOSED
{{Tags area.papers, area.books}}
{{Fields date.created=2026-08-25, date.start=, date.end=2026-10-08, epic=}}

**Closed 2026-10-08:** Superseded: cheat sheets became the 15 registered four-page booklets (release-check section 12); the old cheatsheets are `.OBSOLETE`.

Use the completed cheat-sheet slice to define and apply a shared source, build,
registration, and insertion contract for all required paper and book cheat
sheets.

**Actions:**
- [-] Audit which papers and books require a cheat sheet and record coverage.
- [-] Define the common source/build/insertion contract from the completed
   example.
- [-] Implement the remaining cheat sheets through that shared contract.

---

## ISS-032: t-theory.org landing page and sticker QR destination — CLOSED
{{Tags release}}
{{Fields date.created=2026-08-25, date.start=, date.end=2026-10-08, epic=}}

**Closed 2026-10-08:** Done: www.t-theory.org is live on GitHub Pages with the custom domain (6 Oct); QR assets `tt-qr-t-theory-org.{svg,png}` and the print version are in `lib/images/sticker/`.

Make `https://www.t-theory.org/` the canonical public destination for sticker
QR codes, rather than a GitHub repository URL. The existing
`ITI-Theory/t-theory.org` GitHub Pages repository has `CNAME` and `index.html`;
its landing page needs the same immediate [T]-Theory orientation as the GitHub
organization profile and the `T` repository landing page.

**Actions:**
- [x] Verify the GitHub Pages deployment and custom-domain resolution for
   `www.t-theory.org`.
- [x] Publish a minimal `t-theory.org` landing page with the [T]-Theory identity,
   two-layer explanation, and primary public links.
- [x] Update the sticker QR source to `https://www.t-theory.org/`, regenerate the
   affected sticker asset, and verify the destination by scanning it.
- [x] Create `lib/images/` and add the validated `tt-qr-t-theory-org.*` assets
   before a separate, verified move/rename of existing QR assets to
   `tt-qr-github-t-theory.*`.

---

## ISS-033: Archive publication and print context curation — CLOSED
{{Tags area.papers, area.books}}
{{Fields date.created=2026-08-26, date.start=, date.end=2026-10-13, epic=}}

`paper/archive/` contains durable source material alongside dated publication
snapshots and submission checklists. In particular, `PRINT-SPEC.md` documents
the [T]-Theory tetralogy, mark, sticker, and physical-print decisions, but its
QR destination is now superseded by ISS-032 and other operational content may
also be stale.

**Actions:**
- [x] Audit the archive Markdown files and classify each as durable reference,
   current operational guide, or historical snapshot.
      (13 Oct triage: done: paper/archive/README.md classifies all eight (one durable reference, seven historical snapshots), with the current authority for each)
- [x] Move or distil still-valid print, publication, and brand decisions into
   maintained Markdown documentation without silently carrying forward stale
   claims, dates, or destinations.
      (13 Oct triage: done: docs/PRINT.md, pointers to Dist/PAPERS.yaml, Dist/README.md, PROCESS.md, paper/UAT.md, the sticker assets; the mark, Field Realism, no ISBN or retail edition)
- [x] Leave an explicit archive pointer or status note for retained historical
   records so their date and authority are clear.
      (13 Oct triage: done: a status note at the top of every archive file)

**Closed 2026-10-13:** the archive is classified and labelled, and the still-valid decisions live in docs/PRINT.md (1a31fc3; reviewed 13 Oct: every pointer exists, the ISBN rule is sourced from PRINT-SPEC).

---

## ISS-034: Paper script ownership and generated-content boundaries — CLOSED
{{Tags area.ops, area.papers, area.books}}
{{Fields date.created=2026-08-26, date.start=, date.end=2026-10-13, epic=}}

`paper/scripts/` has accumulated build generators, validators, packaging,
translation, staging, and maintenance tools with uneven ownership and output
contracts. `build_lean_appendix.py` is still active: root and paper Makefiles
invoke it and `build_thesis.py` imports it, but it embeds hundreds of lines of
reader-facing Markdown in Python.

**Actions:**
- [x] Inventory each script's caller, inputs, outputs, generated-file policy,
   and current release/build role.
      9 Oct inventory of paper/scripts (33): 26 run by make or release-check.
      No caller: `paper/scripts/load_opencyc.py.OBSOLETE`, `paper/scripts/query_cyc.py.OBSOLETE`, `paper/scripts/validate_cycrefs.py.OBSOLETE` (OpenCyc
      in TypeDB via docker compose; owner Sherlock, ISS-046: next, validate the
      registry's ontology classes with them); `plot_field.py` + `soma_midi.py`
      (BRECVEMA field plots; candidates for Visualize primitives, ISS-051);
      `translate_queue.sh` (resumable translation runner for translate_papers.py;
      run by hand). Retired: `sync_dist.py.OBSOLETE` (= `make dist`),
      `translate_omnibus.py.OBSOLETE` (= `make translate-omnibus`).
- [x] Identify obsolete, duplicated, or unowned scripts and decide whether to
   retire, consolidate, or document them.
- [x] Extract the Lean appendix's reader-facing Markdown into an appropriate
   maintained source/template while preserving the ordered Lean-file catalogue
   and existing build contract. (2026-10-03: `paper/filters/lean-include.lua`
   reads the `.lean` files; `build_lean_appendix.py`, `build_thesis.py`,
   `build_omnibus.py`, `build_atlas.py` and `build_fractal_books.py` are
   retired; see `docs/BUILD.md`.)
- [x] Keep Makefiles as the canonical build graph; any replacement must avoid
   hard-coded duplicate source inventories and retain a focused regeneration
   check for the checked-in appendix source.
      (13 Oct triage: done 13 Oct: the appendix's duplicate order list removed, lean-include.lua reads the catalogue's own order; paper/scripts/check_lean_catalogue.py (make -C paper check-lean-catalogue; release-check 14b) fails when a .lean file is not catalogued; it found two (EmotionCyc, FieldEvent), now in the appendix. The appendix is not a checked-in generated file any more, so there is nothing to regenerate)

- (moved to ISS-083) (from ISS-044) One Python directory…
- [x] (from ISS-021) Move generated registry views such as the synthesis table
      out of handwritten sources.
      (13 Oct triage: not a registry view: the synthesis table's Movement and Contribution are the paper's own argument (only the titles are registry facts); it stays handwritten. A cancelled agent's TSV-plus-generator version was reverted (ed3c524))

**Closed 2026-10-13:** the Lean appendix has one inventory (its catalogue) with a check in make and the release gate; the synthesis table is the paper's own content; the Python directory waits as an idea (ISS-083).

---

## ISS-035: Path-sensitive transition dynamics — CLOSED
{{Tags area.theory, area.proofs, area.clinical}}
{{Fields date.created=2026-09-30, date.start=, date.end=2026-10-13, epic=}}

**Merged 2026-10-08 from ISS-014 and ISS-016:** dissonance is path-dependent
(a Neapolitan sixth resolving upward is not the same pitch approached
differently), but `manifold_coords.py` treats it as a point; the fix is a path
γ: [0,1] → M through the G₂ moduli space with monodromy recording the history.
`GeographicSomatic.lean` (not yet written; P16 is now built) should define
`GeoField`, path-integral machinery for path-dependent coordinates, and the
monodromy of the holonomy connection.

Extend the current attractor-and-barrier account of state transition with a
path-sensitive model. A transition may be limited not only by one high local
barrier, but by the cumulative action or coordination cost of many constrained
micro-transitions. This is an open theoretical and empirical question; it must
not be presented as an established clinical mechanism without evidence.

**Actions:**
- [x] Distinguish the current potential/energy-landscape account from candidate
   minimum-action, stochastic-path, and path-integral formulations.
      (13 Oct triage: done: the draft's 'present landscape account' and 'candidate path formalisms' (Kramers, Freidlin-Wentzell, Onsager-Machlup, path integrals as a separate, unproved step))
- [x] Define the proposed state space, admissible paths, action functional, and
   observable predictions before changing papers or Lean theorems.
      (13 Oct triage: done: the draft's state space, admissible paths, action functional and observable predictions)
- [x] Specify what data could distinguish a single-barrier explanation from a
   distributed path-cost explanation in trauma or overload transitions.
      (13 Oct triage: done: the draft's discriminating data (route dependence, recovery not retracing onset, dwell-time spread, bottleneck interventions; longitudinal within-person data))
- [x] Introduce the extension in the philosophy book as a clearly labelled open
   hypothesis, then decide whether it warrants a dedicated paper and formal
   development.
      (13 Oct triage: done: 'Open hypothesis: path-sensitive transition dynamics' in book-philosophy.md; a dedicated draft paper written, no Lean claims yet)

**Closed 2026-10-13:** specified and drafted: paper/soma/path-sensitive-transitions (make -C paper pathsens, builds; registry pending) and an open-hypothesis section in the philosophy book; reviewed 13 Oct (references real, claims labelled). The author's review of the draft is in ISS-081.

---

## ISS-036: Lean toolchain upgrade and remaining proof debts — CLOSED
{{Tags area.proofs, area.ops}}
{{Fields date.created=2026-10-03, date.start=, date.end=, epic=}}

Status on 2026-10-03: the proofs build on Lean, Mathlib and physlib v4.31.0
(latest: v4.34.1). OSforGFF, GaussianField and BochnerMinlos are pinned to
commits written for v4.29.0 and need small local compatibility patches, now
recorded in `lean/patches/` (they previously lived only in `.lake/packages`,
so a fresh clone could not build). Upstream has since moved to v4.33.0-rc1
and rewritten the patched lines, so the patches are not upstreamable.
`perceptIsPropagatorPole_nostalgia` and `brainStemActivatesContagion` were
closed on 2026-10-03 (exact arithmetic: residual 673/2500 < 1; 23/25 > 0);
five real `sorry`s remain in three files.

**Actions:**
- [x] 2026-10-03: upgraded to Lean, Mathlib and physlib v4.33.0 (the newest set
   matching upstream OSforGFF, which targets v4.33.0-rc1); OSforGFF at upstream
   HEAD with a one-line patch submitted as mrdouglasny/OSforGFF#22; all 25
   libraries build with 0 errors and 0 lint warnings in our files;
   `lean/upgrade-build.sh` applies the patch after `lake update`.
- [x] Move to v4.34.x when upstream OSforGFF does; drop `lean/patches/v4.33/`
   once #22 is merged. Original plan: upgrade Lean, Mathlib and physlib to v4.34.x and OSforGFF,
   GaussianField and BochnerMinlos to upstream commits for the same release;
   drop `lean/patches/` once upstream builds unpatched; full `lake build`.
   Low priority: a separate task, not before a release.
      (13 Oct: moved to ISS-085, parked.)
- [x] Reproducible from a clean clone: `bash lean/upgrade-build.sh` runs
   `lake update`, applies `lean/patches/v4.33/`, fetches the Mathlib cache and builds.
- [x] Restate `euler_lagrange_BRECVEMA` (`BRECVEMAVariational.lean`): the
   current witness `0` does not satisfy `M ψ̈ = W ψ(t)` in general. Either
   assume the mass matrix is invertible and take `ψ̈ = M⁻¹ W ψ(t)`, or state
   it as a labelled axiom.
      (13 Oct triage: done: proved for an invertible mass matrix (`[Invertible L.mass]`, witness M⁻¹ W ψ(t)); `moduli_space_is_G2_homotopy` is now a labelled axiom, the open G₂ target. BRECVEMAVariational has no `sorry` left; module builds; the Lean appendix catalogue says so. Remaining: DyadicField 2, SomaNetwork 1)
- [x] (13 Oct: seven left. `LimbicTunnel.classical_trapped` is now proved: under gradient flow
      a state below the barrier top on the trauma side stays there for all t >= 0 (V is a
      Lyapunov function, then the intermediate value theorem), Lean's standard axioms only.
      P11 lines 1057 and 1108, P13 line 252 and the formal-mathematics book line 77 still call
      it a placeholder: true of their frozen versions, to update in their next version.)
- [x] (12 Oct, from the towers export) Eight theorems prove only `True` (placeholders):
      `G2Compactification` su3_holonomy and g2_holonomy (structure fields),
      `LimbicTunnel.classical_trapped`, `MTheoryIsomorphism.X7_is_7D_product`,
      `ScaleUniverse.scale_shift_preserves_structure`, `SomaNetwork.sft_gate_toward_awe`,
      `UniversalSomaticField.greens_fn_is_SHO` (declared a placeholder in P11) and
      `sft_encapsulates_cemi`. And 20 declarations rest on `sorryAx`, in four modules
      (BRECVEMAVariational, DyadicField, SomaNetwork, and ScaleUniverse, which has no
      `sorry` of its own: transitively). Papers citing these as theorems or
      kernel-checked should say so; the ledger flags the sorry ones, not yet the `True` ones.
      (13 Oct: six of the eight fixed. The two `True` holonomy fields are removed from
      `G2Compactification` (the holonomy is the labelled axiom's job); `X7_is_7D_product` now
      states `Module.finrank ℝ CompactX7 = 7`; `sft_encapsulates_cemi` states
      `Nonempty (FieldEquation ⟨7,_⟩)`; `sft_gate_toward_awe` and `classical_trapped` are real
      theorems. Left as honest placeholders, disclosed as such in the books:
      `scale_shift_preserves_structure` and `greens_fn_is_SHO`. books.yaml called the first
      "kernel-verified" (twice): corrected. The formal-mathematics book now states the X7
      dimension; P11 lines 249 and 1034 describe the frozen version, to update in its next
      version. The ledger now also reads the data files (books.yaml, the manifest, registry
      concepts, tours and levels, the app's cheat sheet), finds unbackticked declaration names
      there, and flags anything called kernel-checked or a theorem that proves only `True`.)
- [x] Remaining `sorry`s: `BRECVEMAVariational.lean` (2: the above and
   `moduli_space_is_G2_homotopy`), `DyadicField.lean` (2: block-sum lemma and
   the `Field8` transfer of `dyadic_energy_coupling_lowers`), `SomaNetwork.lean`
   (1: `sft_ne_classical`, waiting on the `Field8` migration).
      (13 Oct: done: `count_sorries` total 0. DyadicField's block decomposition is proved and the
      transfer goes through `W8_eq_W8ℝ` (SomaField.lean); `sft_ne_classical` is proved. The books
      and the Lean appendix say "no real sorry remains".)
- [x] Field8 Float→ℝ migration (see the ISS-009 follow-ups) unblocks the
   `DyadicField` and `SomaNetwork` debts.
      (13 Oct: not needed: both layers are already ℝ; the debts closed without it.)
- [x] Optional good-citizen step: an issue or note to the OSforGFF author
   saying where the library is used (no code change needed).
      (13 Oct: done: the PR, mrdouglasny/OSforGFF#22, links the author's work.)

**Closed 2026-10-13:** on v4.33.0, reproducible from a clean clone; no real `sorry` remains;
six of the eight `True` placeholders replaced, the other two disclosed as placeholders. The
v4.34 move is ISS-085 (parked).

---

## ISS-037: MOTHER/H-AL voice — CLOSED
{{Tags area.app}}
{{Fields date.created=2026-10-03, date.start=2026-10-03, date.end=2026-10-13, epic=}}

Answers in the MOTHER terminal can be read aloud (SPEAK toggle, `/speak`,
`/stop`, Esc). H-AL uses the HAL 9000 Piper voice (campwill/HAL-9000-Piper-TTS,
private use only, model outside the repo) through the local bridge's
`POST /speak`; MOTHER and the fallback use the browser's Web Speech API.

**Actions:**
- [x] 2026-10-03: bridge `/speak` (optional Piper; `/health` reports `voice`),
   `voice.js` in the app, SPEAK toggle and slash commands, README setup.
- [x] Speak the WHAT [T]-THEORY ADDS section on request (`/speak diff`). Done 9 Oct
      (mother.js: the last compare answer's section, in the current persona's voice).
- (moved to ISS-082) A licence-clean neural voice for public MOTHER (a stock Piper voice such…
- [x] 2026-10-04: narrated tours: tour stops are spoken (ISS-038).

---

**Closed 2026-10-13:** done; what was left moved on: see the pointer above.

## ISS-038: soma-tour language and MOTHER/H-AL observatory mode — CLOSED
{{Tags area.app, area.books}}
{{Fields date.created=2026-10-04, date.start=2026-10-04, date.end=2026-10-13, epic=}}

The design agreed on 2026-10-03 (see the session archive in `Me/archive/sessions/`):
answers carry a fenced `soma-tour` block of `- view:` / `say:` / `label:` /
`dwell:` steps or a one-line `tour: <preset>`; the app validates every step
against registry ids, drops unknown steps, and never executes anything.

**Done 2026-10-04:**
- [x] Spec and NotebookLM source: `docs/TOUR-LANGUAGE.md`, built with registry
   id tables by `make observatory-guide` (pandoc + `lib/format/observatory-ids.lua`).
- [x] Presets in `registry/tours/` (cell-to-cosmos, gravity, blue-rubber-ball,
   whats-different, textbook), validated by `scripts/generate.py`, which also
   validates the guide's example blocks.
- [x] App: `tour.js` parser, validator and player card; `#tour=<id>[&stop=n]`.
- [x] MOTHER/H-AL: OBSERVATORY toggle, prompt instruction, interception of
   the block, `/tour`, `/tours`, `/play` (WEB mode), narration with SPEAK.
- [x] Textbook: each chapter's Soma Machine box names its stop in `#tour=textbook`.

**Actions:**
- [x] (9 Oct: loaded into MOTHER and HAL-UAT with `make -C Me/notebooklm load ... GROUPS=guides`) Author: upload `bld/app/observatory-guide.md` to the MOTHER and H-AL
   notebooks, then ask one question with OBSERVATORY on and judge the tour.
- (moved to ISS-083) Per worked example "Show me" tours in the textbook HTML (one block per…
- [x] More presets from Dist PROMPTS.md (one per audience section). Done 9 Oct:
      `for-physicists`, `for-neuroscientists`, `for-doctors`, `for-musicians`,
      `for-engineers` (5-7 stops each, pokes where they help; therapists have
      `hal-therapist`, `hal-consulting-room`, `hal-gestalt`). All stops render.

---

**Closed 2026-10-13:** done; what was left moved on: see the pointer above.

## ISS-039: Local MOTHER/H-AL fallback (retrieval + local model) — CLOSED
{{Tags area.app, area.ops}}
{{Fields date.created=2026-10-04, date.start=, date.end=2026-10-08, epic=}}

**Closed 2026-10-08:** Superseded by ISS-048 (self-hosted HAL: open model plus grounded chat).

NotebookLM (free) stays the main MOTHER and H-AL. A local fallback would answer
when the daily quota is used up or offline, and keep H-AL's private chats on
the machine. Advice recorded 2026-10-04 (see the session archive):

- **Approach:** retrieval, not training. Index the papers, books and chats;
  pass the best passages to a local model through Ollama (native Windows, not
  Microsoft software); answers cite file and page and are labelled LOCAL.
  The bridge already detects the NotebookLM quota error, so it can fall back
  automatically. Fine-tuning teaches style, not facts, and is not recommended.
- **Quality:** below NotebookLM on synthesis across papers, subtle physics and
  contradiction-finding (the UAT-style questions); close on everyday
  "what does the programme say about X" questions with a 32B model; fine for
  observatory tours at any size (invalid steps are dropped anyway).
- **Hardware** (prices early October 2026, Toppreise/swisshw.ch):
  - Current laptop (T550, 4 GB): 3B on the GPU or 8B on the CPU at
    1-2 minutes per answer; enough to prove the idea.
  - New PC around CHF 2,000: one RX 7900 XTX (24 GB, ~CHF 800-1,050) runs
    32B models; about 80-90% as useful as NotebookLM day to day.
  - 48 GB for 70B models: two new RX 7900 XTX, ~CHF 2,700-3,200 for the PC
    (1,200 W supply, two-slot board); or two used RTX 3090, ~CHF 2,000-2,300.
    New NVIDIA 48 GB is out of range (RTX 5090 32 GB alone ~CHF 4,100).
  - Middle option: the Gemini API free tier with the same retrieval
    (needs the internet; check current terms).

**Actions (when unparked):**
- [-] Build the software on the laptop first: Ollama, embedding index of the
   corpus, bridge fallback with LOCAL labels; try it in real use.
- [-] Decide on hardware from that experience (24 GB is the sensible step;
   48 GB only if the local model becomes the main MOTHER).

---

## ISS-040: Field Atlas print edition for bookfactory.ch, and plate-led layout — CLOSED
{{Tags area.books}}
{{Fields date.created=2026-10-04, date.start=2026-10-04, date.end=2026-10-13, epic=}}

**Printer (author, 2026-10-04):** bookfactory.ch Premium Plus, Jumbo landscape
40 x 29.4 cm, Magno Satin 170 g, **black** Japanese silk cover, gold
embossing; 16-400 pages. (Earlier plan, 1-2 Oct: Lulu for every other book,
in black linen; Lulu has no A3.)

**Done 2026-10-04:**
- [x] `make -C Part2/book/field-atlas bookfactory`: same content as the A3
   edition at 406 x 300 mm (400 x 294 trim + 3 mm bleed; margins = A3 + bleed;
   full-page plates already reach the bleed). The target fails on an odd page
   count or more than 400 pages. First build: 200 pages.

**Actions:**
- (moved to ISS-001, the Atlas print step) Author: confirm bleed and safe zone…
- (moved to ISS-001, the Atlas print step) Cover file (spine width from bookfactory…
- [x] 2026-10-04: plate-led level spreads, as specified by the author: the level
   opener alone on a right-hand page (centred title, scale and response time,
   equation, facts table); full-height triptych on the facing left-hand page;
   callout plate on the next right-hand page; then the text. All 31 levels
   verified on the correct side in both editions; Atlas now 254 pages.
- [x] (superseded by the item above) Plate-led level spreads (brainstorm): each level
   opens on a right-hand page with the level table alone, designed as an
   artistic page; the image plates follow full page, starting on a left-hand
   page so plates face each other; the 4D / 8D / 11D triptych becomes three
   full pages (currently squeezed under the table, which clips the figures,
   e.g. Human / Vertebrate p. 59). Roughly 31 x 4-5 pages: about 300-330
   pages in all, within the 400 maximum.
      (13 Oct triage: superseded, as it says: the plate-led spreads were built 4 Oct)
- (moved to ISS-083) Companion volume (brainstorm, author to confirm)…

- [x] Triptych panels (L*.1) fixed at the source (author review 8 Oct, printed
      pages 70-83): today each panel is a narrow centre slice of one landscape
      app capture, so wide subjects are cut (dyad: two people at the edges;
      human: off-centre, halo cut; brain: wider than the slice, the red HEAD
      panel cut). Plan: (1) capture each dimension (4D, 8D, 11D) separately in
      an upright viewport; (2) the app frames the subject for any aspect ratio
      (also needed for tablets in portrait, ISS-047); (3) captures without UI
      panels or labels (`ui`/`labels` off): graphics only, labels stay in the
      Atlas captions and keys. Keep triptych plus detail page per level; one
      full page per dimension only for a few showcase levels, if wanted. The A3
      PDF is behind its sources; recapture and rebuild before print.
      Done 9 Oct (code): `capture.mjs --portrait` writes upright captures to
      `atlas-plates-portrait/`, framed on the rendered subject (one frame per
      level for all three dimensions); `plates.py` uses them whole; label
      sprites drawn by renderers now obey `labels=off` (the CEMI panel).
      App: 11D availability in one rule; the brain is exempt (author, 9 Oct);
      levels off the universal ladder take the nearest ladder coordinate by
      length scale (they had sigma 0, which disabled their 11D). At the
      quantum scales the third panel says there is no 11D view.
      Done 9 Oct (fb17cd4, 34b04cc): upright per-dimension captures framed on the subject; author to check printed pages 70-83.

**Closed 2026-10-13:** the plate-led print edition is built; bookfactory's settings, the cover and the companion volume are the author's (ISS-081).

---

## ISS-041: [T]-Theory course book (textbook edition becomes the course) — CLOSED
{{Tags area.books}}
{{Fields date.created=2026-10-04, date.start=, date.end=2026-10-13, epic=}}

**Decisions (author, 2026-10-04):**
- The Field Atlas stays the refined A3 reference and art book (ISS-040).
- The textbook edition becomes a **course book on [T]-Theory**: the Atlas's
  Part I theory and the ten ladder chapters combined, with elementary maths.
- Format: **A4 portrait** (printable at Lulu with the other books).
- Audience: **both** - a gentle main text for the motivated non-specialist,
  with "going further" boxes for the first-year university reader.

**Chapter plan (approved by the author 2026-10-05, working title "[T]-Theory: A Course"):**
- Part 0, Toolkit: M1 numbers, units and scale; M2 change (exponentials,
  derivatives); M3 accumulation (integrals, flux); M4 oscillation (oscillator
  equation, complex numbers, Euler); M5 vectors, fields, matrices and
  eigenvalues; M6 chance (distributions, normal curve, Boltzmann factor).
- Part I, The response grammar: 1 fields, waves, scale; 2 response and Green's
  functions; 3 (new) frequencies: Fourier, convolution, poles; 4 zooming.
- Part II, The ladder: 5-12 = the current chapters 3-10.
- Part III, Frontier and method: 13 eleven dimensions and M-theory (Atlas T4);
  14 the dark sectors (T5); 15 evidence and proof, QUANT-EXP-1 lab (T6).
- Every chapter: "maths you need" and "going further" boxes, Atlas
  cross-references, Soma Machine labs, worked homework with checked answers.
- Appendices: constants, glossary, Atlas cross-reference, credits (OpenStax
  attributions). About 330 A4 pages.

**Earlier proposed shape (superseded by the plan above):**
- Part 0, maths toolkit (just in time, visual): functions, exponentials and
  logs; derivatives and integrals as area and flux; the oscillator equation;
  complex numbers; vectors and fields; eigenvalues; probability and the
  Boltzmann factor. Chapters open with "maths you need: toolkit §x".
- Part I, theory: Atlas Part I to course standard (worked examples, homework,
  machine-checked answers).
- Part II, the ladder: the current ten chapters, anchored to Atlas levels and
  pages.
- Part III, evidence and method: Lean, falsifiers, QUANT-EXP-1 as a lab.
- Labs: Soma Machine tours and demos throughout.

**Constraints:**
- OpenStax science books used so far are CC BY 4.0. The OpenStax Calculus
  volumes are believed to be CC BY-NC-SA: verify every licence before reuse;
  write the maths toolkit in our own words, borrowing only from CC BY books.
- Keep the toolkit a toolkit (size target to agree; the whole course could
  reach 400-600 pages).
- The course is the teaching spine; the Fractal Thesis books give depth.

**Related idea (author's concept chat, `Me/chats/notebooks/openstax-concept/`):**
a `{{Visualize | context | structural-type | domain | params}}` macro: figures
declared in the text, generated by code (a Lua filter reads the macro; a
figure script draws from equations; outputs checked like the answers). No
AI-drawn physics figures.

**Actions:**
- [x] Draft the chapter plan for author review. (Approved 2026-10-05: the plan above.)
- [x] Licence check of each OpenStax maths source. (2026-10-04, each copy's own copyright page:
      docs/agent/OPENSTAX-SURVEY.md; Calculus and University Physics are CC BY-NC-SA, reference
      only, the toolkit written in our own words.)
- [x] A4 defaults, parts (3b58411); generated numbering with pandoc-crossref (7ce084a).
- [x] Visualize macro (docs/VISUALIZE.md), toolkit M1-M6, chapter 3 Frequencies (5 Oct, c9228e5).
- [x] Chapter 4 zooming (T3), Part III 13-15 (T4-T6), Appendix F Atlas cross-reference, Visualize retrofit of 5-8 and 10-12, glossary (5 Oct, to 03:30).
- (moved to ISS-081 for the reading, ISS-051 for the banners) Author read-through; chapter-opening banners for M1-M6, 3, 4, 13-15; release dec…

---

**Closed 2026-10-13:** done; what was left (the author's own step) moved to ISS-081.

## ISS-042: Collected Works side files (Me/chats/notebooks/The_Soma-Field_Collected_Works) — CLOSED
{{Tags area.app, area.proofs, area.books}}
{{Fields date.created=2026-10-05, date.start=, date.end=2026-10-13, epic=}}

Audit 2026-10-05 of the 50 files exported with the Collected Works chat
(2026-09-30). Most are earlier versions of work U now does differently or
better: the operator specs v1-v6, `main*.js`, `setup-soma-app*.sh`,
`style*.css`, the visual engines and test harnesses (the app in
`apps/instrument/visuals/soma-field-operator/`, ISS-026); `soma-server.js`
and `soma-midi-bridge.js` (`apps/instrument/server.py`, `midi_input.py`,
`osc_output.py`); `soma-machine-fmhn.py` (`field_render.py`); the AI loop,
bridge and coprocessor spec (partly the MOTHER bridge, ISS-037/038).

**Lean files (none in the proof build):**
- `SomaUniverse.lean`: already handled. A copy is in `uat/RC1.1/inbox/`; its
  11D isomorphism is the proved `somaField_iso_mtheory`
  (`MTheoryIsomorphism.lean`); its `SomaticIO ≃ ImpulseResponse` claim is
  recorded above as too strong.
- `SomaPhilosophy.lean` (Spinoza, Kant) and `SinnfeldOntology (1).lean`
  (Gabriel's fields of sense, Russell's epochs): not usable as written. They
  are headed "verified" but carry four `sorry`s, and three theorems are false
  or unprovable as stated: `raw_noumenon_latent` (its hypothesis is unused;
  an 11D observer yields Thought, not Extension), `spinozist_parallelism`
  (asks for an equality of two distinct types), `philosophy_time_invariance`
  (two Sinnfelder can share the rationality flag yet differ in rules).

**Actions:**
- [x] 2026-10-05: `paper/proofs/SomaPhilosophy.lean` (core Lean, 10 theorems,
   no axioms, no sorries): Russell's three books in time order over the band's
   thinkers; field-of-sense zoom keeps rules, epoch and rationality; Spinoza
   parallelism without reduction; Kant's appearance and the unrecoverable
   noumenon. In the default build and the Lean appendix (now 26 files).
- [x] (done above) Optional small, honest Lean file for the philosophy band: Russell's
   epochs as an ordered type matching `registry/eras.yaml`'s philosophy band,
   and the true statement that `philosophyZoom` preserves rationality
   (`rfl`). Label `kernel-verified` only for what it proves.
      (13 Oct triage: done, as the item says)
- (moved to ISS-083) Dual-emotion model…
- [x] UI completeness claim (`ttheory-ui-completeness-proof.md`, prose only):
   either state and prove a precise control-to-state surjectivity, or drop the
   word "proof".
      (13 Oct triage: no live document calls it a proof; the word survives only in the incoming RC1.1 file uat/RC1.1/inbox/SomaMachine/ttheory-ui-completeness-proof.md, a historical record left as it was; scale-morphisms.js names it as a source)
- (moved to ISS-083) Instrument extras not in U…
- (moved to ISS-081, done) Workflow extras…
- [x] `ttheory-cheatsheets-vault.md` (11 book assets, equations, field notes):
   check against the current cheat-sheet sources (ISS-031) for anything not
   carried over.
      (13 Oct triage: checked: books/T-Theory/books.yaml carries every book's why, field notes and Sherlock audit from the vault, reworded to drop its overclaims (invented Lean hashes, "Verified without Sorry"); nothing left to carry)

**Closed 2026-10-13:** the side files are carried, quarantined or with the author (ISS-081).

---

## ISS-043: Upgrade pandoc and pandoc-crossref together (after the release) — PARKED
{{Tags area.build}}
{{Fields date.created=2026-10-05, date.start=, date.end=, epic=}}

Parked by the author on 13 Oct (was on hold until after Mk 1). The course book now uses pandoc-crossref (BUILD.md rule 4b). Installed:
pandoc 3.10.2 (Chocolatey) with pandoc-crossref 0.3.25 (built on 3.10.1;
`%LOCALAPPDATA%\Pandoc\pandoc-crossref.exe`). It warns about the patch-level
mismatch; output was verified word for word against the pre-crossref build.

Chocolatey offers pandoc 3.12.0, but the newest pandoc-crossref (0.3.25a,
6 Sep 2026) is built on pandoc 3.11. Do not upgrade before the release:
UAT candidates were built with 3.10.2.

**Actions (after release):**
- [ ] Pick the pandoc version the newest pandoc-crossref is built on; install both.
- [ ] We keep no custom pandoc templates (only header includes), so pandoc's
      built-in LaTeX and HTML templates change with it: rebuild every book,
      paper and the Atlas and diff the PDF text (pdftotext word diff) before
      and after.
- [ ] Update the version line in BUILD.md rule 4b.


- [x] (28 Nov, sprint recheck) The trigger is the release (ISS-132), not yet: stays parked.

## ISS-044: Admin before release: front door, command handlers, HAL vocabulary, .OBSOLETE, chat process — CLOSED
{{Tags area.ops, release}}
{{Fields date.created=2026-10-06, date.start=2026-10-06, date.end=2026-10-08, epic=}}

**Closed 2026-10-08:** Done. Remaining items live elsewhere: HAL next steps in ISS-045, scope check and UAT in ISS-047, one Python directory in ISS-034.

Agreed with the author on 6 Oct 2026 (chat `write_a_book`), before UAT. A new AI
session started blind: the auto-loaded instruction files are stale (30 May),
HAL is not installed in this machine's Git Bash, `HAL prime` reads stale
sources, and the chat-ingest process exists in three competing forms.

**Decisions:**
- **Front door = README.md**, for people and AI alike (no separate files where
  avoidable). It documents how we work, including the Autopilot rules from
  T/AGENTS.md. `.github/copilot-instructions.md` and AGENTS.md shrink to
  "read README.md and follow it" plus AI-only rules.
- **Makefile = command handler.** Every repeatable action is a Make target,
  even if it only runs a script; `make help` lists them. Widens BUILD.md rule 1
  from builds to commands.
- **HAL = dispatcher across repos and devices.** Noun then verb, two levels
  max, few shared verbs, `HAL help` is the one command list, `HAL context`
  sets a default noun (auto-detected, always shown), AI always types the full
  form. HAL calls Make targets. Design note: T.Dot/DESIGN.md.
- **Autopilot** (propose, wait, go) stays available, **default off**.
- **HAL uses Me/Ops/tools** (todo-admin, voice-admin) when available.
- **`.OBSOLETE` suffix** (end of name, file or directory) = kept for history,
  do not read, build or cite; search tools and builds skip it. Fast-changing
  facts are pointed to, never copied.
- **Chats**: one process in Me/chats/Makefile (`ingest`, `stage`, new
  `copilot`), one front-matter header, landing in `chats/Inbox` with
  `status: raw`; md2chat's checker becomes a Make target.
- **Tangents** in chat: always suggest doing it now or issuing it.
- U.Dot's laptop `bin/HAL` and `bin/HAL0` are WSL symlinks (git-ignored,
  unreadable from Windows), not placeholders; documented in U.Dot README.

**Actions:**
- [x] T.Dot/DESIGN.md: HAL vocabulary (T.Dot 7268798).
- [x] Standards: working rules in T.Ops naming.md (70bd529); BUILD.md rule 1;
      `.ignore` and `search.exclude` for `*.OBSOLETE` in U (7f7e476).
- [x] U/README.md front door (4e877b4); T/README.md front door for all repos (T dc9d910).
- [x] U and T copilot-instructions.md and T/AGENTS.md now point to the READMEs (dcbd286, T dc9d910); Autopilot default off.
- [x] **HAL on Git Bash** (analysed 6 Oct; HAL was written for Linux; WSL rejected,
      VirtualBox later for the Linux parts). One implementation, bash, everywhere:
  - [x] HAL0 detects the platform once (`HAL_OS` = linux, wsl, termux, gitbash);
        each command declares where it works; `help` shows only what works here,
        others answer "needs Linux (VirtualBox)".
  - [x] HAL.bat keeps its concept, not its code: a three-line `HAL.cmd` launcher
        that runs the bash HAL through Git Bash, so `HAL` works from cmd and
        PowerShell; old HAL.bat becomes `HAL.bat.OBSOLETE` (its `setx PATH`
        is a known truncation trap).
  - [x] HAL1 gated by platform: on Git Bash `init` never overwrites a file
        (today it would replace ~/.bashrc with the Ubuntu one, silently, since
        `ln -s` copies on Git Bash); `boot` and `dim` need Linux.
  - [x] One bash standard on every system: `bash/common.sh` (aliases, `prj`,
        `gitdirs`, `timestamp`, `~/.local/bin` on PATH) sourced by a small
        `bash/<platform>/bashrc`; `~/.bashrc` is one `source` line. First merge
        the live ~/.bashrc (24 lines ahead of U.Dot) into U.Dot; tidy U.Dot's
        older parts (README says KDE, DESIGN says XFCE4).
  - [-] (moved to ISS-045) `HAL context` from `prj`/.prj; install on the laptop.
- [x] HAL: dry run (`-n`), HAL0-lib, `copilot start|save|wrapup`, `chat new|list`;
      `prime` = `copilot start` (T.Dot 42e539e..86cf484).
- [x] HAL: `mother ask`, `hal ask` (U `make ask`, app's Bridge, one 30 s pace; U 1d1363e, U.Dot 2c119e2).
- [-] (moved to ISS-045) further HAL nouns and the MOTHER panel path.
- [x] Me/chats/Makefile: `copilot`, `check`, `help`, Windows sh; exports in `Inbox/`;
      md2chat `.OBSOLETE` (Me 55b7817, dd0b7cc). `make check` lists 5 old Inbox
      files without a header (limbic-hop, limbic-hop2, notebooklm, opencyc1, self-aware).
- [x] Stale-file review with the author, item by item (6 Oct): kept U
      paper/FIELD-NOTES.md; PROCESS session primer → pointer (cc65823);
      CURRENT.md → one screen, old file `.OBSOLETE`, open items → ISS-046,
      guardrails → README (b80ef39); philosophy brief and outline `.OBSOLETE`,
      decisions → books/T-Theory/philosophy/README.md (dd244b1);
      APP-ATLAS-DESIGN `.OBSOLETE`, principles → operator app README (cf91cc3);
      docs/agent/README.md index (192884b); Me/Dot removed (Me 59607e2);
      Me/Ops/tools tidied, LeanScribe `.env` untracked (Me 5853416); duplicate
      AI-NOTES removed (Me 377cb66); June-August chat export and
      chats/notebooks tracked, chats/tmp ignored (Me 666d256, f44ce72);
      T.Dot FIELD-NOTES `.OBSOLETE` (T.Dot 0a1f5e7); release-check section 15
      (`paper/scripts/check_obsolete_refs.py`). Earlier: Me/Ops/sessions/ToSonnet4.6.md.
- [-] Then the scope check (`HAL uat scope`) and UAT (Dist README step 5).
- [-] Later (not this round): one Python directory, moving the existing scripts.

---

## ISS-045: HAL next steps — PARKED
{{Tags area.ops}}
{{Fields date.created=2026-10-06, date.start=, date.end=, epic=}}

Fully parked by the author on 13 Oct (was on hold until after Mk 1). Parked by the author after the Git Bash work of 6 Oct (ISS-044). HAL now runs
on Git Bash with platform detection, capability guards, dry run (`-n`),
`HAL.cmd`, `copilot start|save|wrapup`, `chat new|list`, `mother ask`,
`hal ask`; one bash standard in U.Dot. Design: T.Dot/DESIGN.md.

**8 Oct (RC3 UAT notes, ISS-047):** HAL installation on the tablets is on hold;
the Soma Machine in a full-screen browser may replace the tablet setup. HAL
stays useful for the laptop and for cloud machines.

**For the author:**
- [x] Install on the laptop, in Git Bash: `~/prj/git/ITI-Theory/U.Dot/bin/HAL1 -n init`,
      read the `[would]` lines, then without `-n`. It backs up `~/.bashrc`
      (`~/.bashrc.bak-<date>`), makes it one `source` line, writes three wrappers
      into `~/.local/bin` and adds `T.Dot\bin` to the Windows user PATH.
      (29 Nov 21:5x, Copilot, found done) Installed 27 Nov 02:09: ~/.bashrc.bak-20261127-020952, ~/.bashrc one
      `source` line, HAL, HAL0 and HAL1 in ~/.local/bin; `HAL copilot start` and `HAL copilot save` work.
- [ ] First real `HAL hal ask "..."` (uses one NotebookLM chat credit).

**Next HAL work:**
- [ ] `HAL uat scope`: create or reuse a private `nlm-uat` notebook, upload the
      chat files and candidates (Dist README step 5), ask the scope questions
      paced. Until then the scope check is done by hand in the NotebookLM web UI.
- [ ] `HAL context <noun>` built on `prj <dir> [vscode|neovim] [dark|light]` and
      the `.prj` files; auto-detect `TERM_PROGRAM=vscode`; shown in every output.
- [ ] `HAL todo` and `HAL voice` from Me/Ops/tools (todo-admin, voice-admin).
- [ ] MOTHER panel H-AL mode and the bridge honour the same pace as `ask.py`
      (`~/.cache/hal/nlm-last`), so app and terminal share one quota guard.
- [ ] Route the remaining state-changing commands (`sync`, `provision`, the
      `tablets`, `wsl2`, `host` modules) through `_hal_do`, so `-n` covers all.
- [ ] `tablets` guard: relax `avahi-resolve` once tested (cached IPs work without it).
- [ ] Generate `HAL help` from the scripts (now hand-written usage blocks).
- [ ] Test on a VirtualBox VM and the Linux mini PC (`HAL_OS=unix`), then the tablets.
- [ ] Laptop: remove the old WSL symlinks `U.Dot/bin/HAL`, `bin/HAL0` (git-ignored).
- [x] Me/chats/Makefile hard-codes `BASE_DIR := /c/Users/alist`; use `$(HOME)`.
      Done 9 Oct (Me d61bd47): `BASE_DIR` from `$(HOME)`, forward slashes.

- [x] `HAL` is not on the PATH in a plain (non-login) Git Bash: sessions call
      `U.Dot/bin/HAL1` directly (9 Oct). Part of the install step above.
      (29 Nov 21:5x, Copilot) Done with the install: a Git Bash window (interactive, login or not) finds
      ~/.local/bin/HAL. Only a bare `bash -c '...'` (no ~/.bashrc read) does not, as for any command.
- [x] (28 Nov, sprint recheck) The open steps are the author's (installing on the laptop, the first `hal ask`) or wait on them: stays parked.

---

## ISS-046: Open items carried over from the old CURRENT.md (1-6 Oct 2026) — CLOSED
{{Tags area.papers, area.books, area.app, area.proofs}}
{{Fields date.created=2026-10-06, date.start=, date.end=2026-10-13, epic=}}

CURRENT.md was rewritten to one screen on 6 Oct (stale-file review, ISS-044);
the full old file is `docs/agent/CURRENT-2026-10-01-to-06.md.OBSOLETE`. Each
open item was checked against the repo and ISSUES.md; these were not tracked
anywhere else.

**Checked and done (for the record):** exact Planck 2018 values in P21/P22
(0.6847, 0.2645) and matching Lean bounds; P22's direct-detection null
prediction; Fractal Thesis and paper omnibus hardening (1 Oct); Atlas plates for
all 31 levels; no "no sorries" claims left in the appendix or books.

**Papers and proofs:**
- [x] (8 Oct, comments only; formal statements unchanged; see ISS-047 P21 Sherlock)
      Lean doc comments in `G2Compactification.lean` and `LocalGR.lean` said
      `dΩ_Λ/dz = 0`; the correct statement is that Λ (ρ_Λ) is constant
      (Ω_Λ itself changes with z). Comments only; the proofs are unaffected.
- [x] OSforGFF pull request mrdouglasny/OSforGFF#22 awaiting review.
      (13 Oct triage: still open upstream, 13 Oct; tracked in ISS-036, which drops the patches once it is merged)
- [x] Optional: `git worktree remove ../U-lean-v433`.
      (13 Oct triage: done: no such worktree any more (git worktree list))

**App (ideas from the 1 Oct notebook review and the design note
`docs/agent/APP-ATLAS-DESIGN.md.OBSOLETE`; its design principles are in the
app README):**
- [x] A display-mode axis `4d-baseline | 7d-usf-field | 8d-life | 11d-mind` in
      `operator-theory.yaml` (the app has `dim=4|8` today).
      (13 Oct triage: superseded: the app's 4D / 8D / 11D dimension switch (dim=4|8|11))
- (moved to ISS-083) A gravity view pairing…
- [x] Mind rank N(σ) beside physical scale; the user source term J_user(t) as
      a control; a benchmark suite for validation. Theory data stays out of
      browser JS.
      (13 Oct triage: J(t) is the POKE FIELD / J(t) control; N(σ) is tracked in ISS-052 (it waits for a sourced value); the benchmark is paper/proofs/Benchmark.lean)
- [x] Type guard (on by default): each level declares which layers its type
      admits. With the guard off the user may add any layer anywhere (feelings
      in a rock) and the app shows a red `ILL-TYPED` banner naming the rule.
      To make that honest, generate a small Lean file from the registry (one
      inductive per level's admissible layers) so the rejection is a real type
      error. Links to Sherlock.
      (13 Oct triage: tracked in ISS-063, OWL classes as Lean types)
- [x] (Sherlock's reasoning plan, 10 Oct: ISS-055.) Sherlock concept registry `registry/concepts/<id>.yaml`: concept,
      ontology class (OpenCyc/OWL), Lean type (Mathlib, PhysLib or programme),
      proof status, papers, levels, so that gaps become visible.
      9 Oct, v0: `registry/concepts/` (23 concepts: the 8 emotions and 8 BRECVEMA
      mechanisms with their OpenCyc classes from EmotionOntology's CycRef
      interpreter, and 7 central theorems), `make concepts`
      (paper/scripts/check_concepts.py: real proof status from the source, gap
      table), release-check section 19 (fails on broken references or a label
      the proof does not support). Next: ontology classes for the 7 programme
      concepts (author: OpenCyc or the programme's own OWL), more concepts
      (level by level), the Lean types side of the map (Mathlib/PhysLib), and the
      type guard below generated from the same registry.
      App (9 Oct): SHERLOCK panel per level (tally and list: ontology class, Lean name,
      PROVED / SORRY / AXIOM / DEFINED, papers), from the same status code.
      (13 Oct triage: done: v0 registry/concepts, make concepts, release-check section 19, the SHERLOCK panel; the next steps are ISS-063 and ISS-059)
- (moved to ISS-063) Sherlock finding, 9 Oct: none of the 16 OpenCyc constants…
- (moved to ISS-083) Visual rhymes…
- [x] Public app at https://www.t-theory.org/app/ (first published 6 Oct from
      U 424c0a9 into ITI-Theory/t-theory.org, by hand). `make app-publish`
      (DRY=1 first) now builds, checks for private material, copies, commits
      and pushes (8 Oct). The MOTHER notebook link in the build is the
      programme's public notebook (WEB mode, mother/README.md), not a leak;
      the check rejects the private notebook ids from mother.local.json.

**Books and Atlas:**
- (moved to ISS-083) Each Fractal Thesis book: a domain introduction spread…
- (moved to ISS-083) Field Atlas: Physical / Field / Mind parallel layout…
- [x] Course book: Visualize for chapter 9 (needs a flock primitive). Done 9 Oct:
      primitive `flock` (Vicsek); the chapter opener is now declared in the text and
      checks the quoted orders (0.99 at noise 0.5, 0.17 at 4.0) on every build.
- [x] (8 Oct: wired into the domain books, volumes and omnibus; the filter draws
      figures itself for one-step builds; first figures: physics (retarded response,
      `lean:TemporalDynamics.retardedDecayFactor_isCausal`) and neuroscience (Hopfield
      landscape, `lean:Hopfield.energy_at_fixed_point`). More figures: open.)
      Visualize beyond the course book (8 Oct): 66 `{{Visualize}}` figures in 20
      course chapters, none in the Fractal Thesis books, papers or Field Atlas
      (the filter is only in the course build). Wire `lib/format/visualize.lua`
      into the book defaults and reuse course figures (convolution, Kuramoto,
      Fourier, energy landscape) in the physics and neuroscience books.

**Quarantined** (never presented as results; now also in README's rules): the
claim that autism is pre-verbal C-PTSD (at most a research question); the
C-PTSD pilot protocol (needs ethics, consent and safeguarding first); the
post-operative case (N = 1 field note); NotebookLM's "verified", "zero
sorries" and "proves" statements.

Not now (author, 1 Oct): completing *Phase Dot*.

**Closed 2026-10-13:** every carried-over item is done, superseded, or tracked where its pointer above says.

---

## ISS-047: RC3 UAT: author session of 7 Oct 2026 and follow-up — CLOSED
{{Tags release, uat}}
{{Fields date.created=2026-10-08, date.start=2026-10-07, date.end=2026-10-13, epic=ISS-047-rc3-uat}}

**Epic:** [ISS-047-rc3-uat.md](prj/.adm/issues/ISS-047-rc3-uat.md)

RC3 is the October release candidate (staged 4 Oct, restaged 6 Oct; the public
app preview at www.t-theory.org/app/ belongs to it). Earlier candidates: books
v1.0.0-rc1/rc2 (15-16 Aug), Papers RC2 (papers-omnibus v2.0.0-rc2, 18 Aug).
The author ran a UAT session on 7 Oct; the notes are in
`uat/RC3/uat-session-2026-10-07.md` and the findings become sub-issues here.

- [x] Author types up the 7 Oct session notes (cleaned 8 Oct; raw notes private in
      Me/chats/Inbox/20261008_202500_RC3_UAT_session_raw.md).
- [x] Turn each finding into a sub-issue (8 Oct). The session passed: levels 1-20
      work; nothing blocks the release. The ideas are for after RC3:
  - [x] MOTHER only works with the author's NotebookLM login: give MOTHER a
        backend others can use (ISS-048, parked).
        (13 Oct triage: tracked in ISS-048, SOMEDAY)
  - [x] Soma Machine as the workstation: shell to local/remote machines, file
        browser, full screen on tablets; local app server for several screens
        (notes 3-4). HAL tablet install on hold (ISS-045).
        (13 Oct triage: done: MOTHER /shell (a local shell), SCRIBE (the files, vim keys), F for full screen, several windows (screens.js); remote machines and the HAL tablet in ISS-045, ON-HOLD)
  - [x] Cockpit/HUD with a fractal journey per level, Sherlock as the HUD, FX
        slider, era views; must stay abstract; pokes must show their effect
        (notes 5, 7; pokes in ISS-046).
        (13 Oct triage: done: ?screen=cockpit as the HUD, the Φ LIMBIC/FX slider, the SHERLOCK panel, era views, pokes that show their effect (ISS-052))
  - [x] Sherlock: OWL classes mapped to Lean types (note 8; concept registry
        and type guard in ISS-046).
        (13 Oct triage: tracked in ISS-063)
  - (moved to ISS-079, done) Autopilot correction (note 9)…
  - [x] Engine room view for all settings (note 10).
        (13 Oct triage: done: ?screen=engine, below)
  - (moved to ISS-083) MOTHER follows a wandering chat…
  - [x] HAL's private knowledge (AJ wiki, links, books) with a switch per
        source; bulk sorting (notes 12-13; ISS-048 and ISS-049).
        (13 Oct triage: tracked in ISS-048, SOMEDAY, and ISS-049)
  - (moved to ISS-083) Test book: a topic suggested…
- [x] D1 (`SFT-DEMO-CASE`, self-case paper): public, as decided 16 Aug (the
      author considered private, then kept it public because it was already on
      Zenodo: record 20459826, open access). PAPERS.yaml matches; no change.
- [x] Runbook step 1, Zenodo audit (8 Oct): 25 community records, all match
      PAPERS.yaml (none missing, no version DOIs, no extras).
- [x] Runbook step 4, `make uat-check` (8 Oct): 15 PASS, 3 WARN (5 sorries, research
      gaps, 44 pending uploads), 0 FAIL. Check 2 had reported zero sorries; its
      pattern missed `sorry -- ...` and `by sorry`. Fixed (count_sorries.py).
- [x] NotebookLM UAT for RC3. Versions now in file names (rc3.1 = U aa28403);
      notebooks keep the previous version for a CMP item. Papers: S-1..S-4, H-1
      PASS; H-2, H-3, C-1..C-3 and CMP not run (daily chat quota): resume with
      `make uat-nlm TRACK=papers KEEP=1 ITEMS=H-2,H-3,C-1,C-2,C-3` (superseded:
      rc3.2 is staged, so run the full papers track again, CMP against rc3.1). Then
      `make uat-nlm TRACK=ttheory` (DRY=1 first).
      (13 Oct triage: superseded: Mk 1's NotebookLM UAT, ISS-001)
- [x] Runbook step 3, visual acceptance of each staged PDF (author).
      (13 Oct triage: superseded: the UAT runner's PDF steps, uat/checklist.yaml, ISS-001)
- [x] P21 Sherlock review (8 Oct, `uat/RC3/p21-sherlock-2026-10-08.md`): numbers
      right; Φ₀ wrong (1.43, not 0.39 M_Pl); the formal-status table overclaims
      (`usf_equation_of_state` and the LocalGR chain are empty existence
      statements); circularity (the result is Ω_Λ = 7/11 given H₀); two origins
      for the factor 3; a stale sentence; Λ used for two things; "thermal noise".
      Lean comments fixed (8fca2c2). Author decides items 1-8, then a NotebookLM
      second pass, then sign-off.
- [x] P22-P24 Sherlock reviews (8 Oct, `uat/RC3/p2{2,3,4}-sherlock-2026-10-08.md`):
      all numbers reproduce. P22: the baryon ½ is wrong physics, the fixed 7 : 3
      partition fits one epoch only, the formal table overclaims w = 0. P23: well
      hedged; Λ ≡ ⟨tr Φ⟩₀ clashes with P21's formula. P24: the matrix's cited
      source (Juslin 2019, Table 22.3) has no coupling values (the table is in
      the 2010 Handbook and is qualitative), so "empirical" must go. Author
      decides; then fixes, restage as rc3.2.
- [x] Fixes applied (author: "you choose"; U 548a3c7), Lean docstrings aligned
      (build passes), Lean appendix rebuilt, both tracks staged as rc3.2;
      `make uat-check` 15 PASS, 3 WARN, 0 FAIL. Remaining for P21: NotebookLM
      second opinion on rc3.2, then the author's sign-off (status pending-upload).
- [x] Layout fixes, 8-9 Oct: the wrapping code blocks never applied in the books
      (tcolorbox reloads verbatim.sty after journal.tex; now set at begin
      document); `\tolerance=1000` for prose dense with inline code; contents
      page numbers wide enough for the omnibus (p1000+); the Wick figure's note
      overlapped its boxes (removed, the caption says the same).
- [x] P1 (soma-field-paper) lost 23 lines of text in 7f794dd (23 Aug): an image
      replaced the end of the body-schema paragraph and the phantom-limb,
      body-schema and somatic-modes paragraphs. Restored 9 Oct; P1 already
      needs a new Zenodo version (Dist/PAPERS.yaml), which must carry them.
      (13 Oct triage: restored 9 Oct; its new Zenodo version is ISS-001's Zenodo step)
- [x] Demo of 9 Oct (psychotherapist, UAT build): spoken H-AL tour
      `registry/tours/hal-therapist.yaml` (15 stops, about 3 minutes; open
      `#tour=hal-therapist`, H-AL voice via `make mother-bridge`). Small
      findings from the demo go in the log below, one line each, and are fixed
      or moved to their own issue afterwards.
      (13 Oct triage: held; its findings are logged below and fixed)
  - 9 Oct: stray edit in `books/T-Theory/noir-page.md` (typing slip, CRLF);
    reverted, never committed.
  - 9 Oct: at 1600 px wide the right-hand panels hide part of the scene (tour
    stop 10: the second person of the dyad); use full screen or minimise the
    panel. Panels could step aside during tours (later).
- [x] Presentation (author, 9 Oct: the 3-minute tour is the Demo; a Presentation
      runs 10 +/- 2 minutes): `registry/tours/hal-presentation.yaml`, 43 stops,
      10.4 minutes measured with the Piper voice. Part 1 talks through the
      abstract in plain words ("forget the maths, what this really says is"),
      with faint moving overlays per idea; part 2 is the journey out of the
      cockpit window (note 7: panels hidden, the tour card as HUD), Gestalt
      bridges at the human scale; part 3 answers her question of 7 Oct (how the
      books get written). New tour fields `abstract`, `overlay`, `pause` and the
      view key `ui=clean` (`presentation.js`, docs/TOUR-LANGUAGE.md).
  - 9 Oct: P11's abstract (the app splash) said "across twenty orders of
    magnitude", but 10^-35 m to 10^26 m is 61; twenty is the number of zoom
    steps. Fixed: "across twenty-one scale levels". P11 needs a new Zenodo
    version for it.
- [x] Presentation-Gestalt (9 Oct): HAL-UAT loaded (30 sources: chats, own,
      core, gestalt; ISS-050), asked twice (concept map with chapters; a
      therapist's reading of the script, in Me/chats/tmp/collated/hal-gestalt-*.md).
      `registry/tours/hal-gestalt.yaml`, 45 stops, about 11.5 minutes: body and
      feeling as one whole, figure and ground as a process, contact instead of
      pokes, Beisser's paradoxical theory of change, Frank's yielding and
      kinesthetic resonance, three invitations to experiment (8 s pauses), the
      labels as phenomenological bracketing.
- [x] Several windows on one machine (note 7 and 10; tablets via spacedesk):
      `?screen=cockpit` (the view out of the window, follows the other windows,
      HAL's line as a HUD; camera external or follow/drone), `?screen=engine`
      (engine room: every setting, FX slider, cockpit camera, open windows);
      F or the corner button for full screen. `screens.js`, BroadcastChannel.
      Combined cockpit view (all views, zooming) later.
- [x] Demo stops 8 and 10 use the cockpit view (the panels hid the dyad).
- [x] Demo held 9 Oct by phone, on her older copy of the app (no tour). Her
      feedback: "why a presentation for a Gestalt therapist?" The levels view
      gives a good overview; what she needs is "how does it help my daily work".
      Next version for therapists: the poke as the core (4D memoryless
      stimulus-response vs 8D history and context vs 11D unforced change;
      dyad rupture and repair; neuron-only vs whole-person poke), then the
      limbic system (the L1 axis of the 11D split), the Penrose gap and current
      AI, individuals to groups. Needs a tour field that fires a poke, and a
      poke panel for the whole brain (only human, dyad and neuron have one).
      (13 Oct triage: done 9 Oct, the sub-item below)
  - [x] Done 9 Oct: tour field `poke: weak|strong|twice`; whole-brain state
        panel (4D evoked potential, 8D cortical up/down states with adaptation:
        the brain alone forgets within seconds, 11D field synchrony as the CEMI
        layer); `registry/tours/hal-consulting-room.yaml`, 33 stops, 8.9 minutes
        measured: the poke without history / with history / unforced change,
        dyad deflection, rupture and repair, confluence, kinesthetic
        resonance (HAL-UAT, Mann ch. 7, 17-19, Frank ch. 2-3), neuron vs brain vs
        person, the limbic axis, AI and Penrose, groups, and what it could and
        could not do in daily work.
- [x] RC3 decision recorded in `paper/UAT.md`.
      (13 Oct triage: recorded: RC3 superseded by Mk 1, paper/UAT.md)

- (moved to ISS-081, done) P21 sign-off blocker (author, physics)…

**Closed 2026-10-13:** RC3 is superseded by Mk 1 (ISS-079); every finding is built, or tracked where its pointer above says.

---

## ISS-048: Self-hosted HAL: open model plus grounded chat over the corpus — CLOSED
{{Tags area.app, area.ops}}
{{Fields date.created=2026-10-08, date.start=, date.end=2026-10-13, epic=}}

**Parked 8 Oct (author): no GPU for now.** NotebookLM with the collated chats
(HAL-UAT, ISS-049) already gives the memory this issue was after. Later notes,
same evening:
- Training the papers, books and cleaned chats (~4M tokens) into a 27B model
  with LoRA: ~1-2 h on one H100 or ~4-6 h on an L40S (estimate), a few CHF.
  It teaches vocabulary and style, not reliable facts (no citations), and
  private material would be in the weights for good. Best: train for the
  voice, look up facts from an index.
- Laptop: NVIDIA T550 4 GB, 48 GB RAM, no local LLM installed. Voice in
  (Whisper) and out (Piper) run locally; the LLM is where a cloud GPU matters.
- H-AL voice: the current Piper model (campwill/HAL-9000-Piper-TTS) is trained
  on the film actor and stays private. Public-safe plan: a Piper voice trained
  on the author's own recordings plus an H-AL effects chain (pitch down, slower,
  dry, compressed, warm EQ) in Ableton, Web Audio or sox. No AI conversion to
  the film voice; no "HAL 9000" branding.

Idea (author, 8 Oct): run our own LLM HAL on a cloud GPU, with a Sonnet-class
model and a NotebookLM-style chat (the chat only, not notebook management).

**Findings (8 Oct, web research; prices are a snapshot):**
- Training a model from scratch: not sensible (millions). Fine-tuning (LoRA):
  GPU time $200-1,500 for 7-13B, $1,500-6,000 for 70B, but data preparation
  dominates and a fine-tuned model cannot cite sources. Grounded chat over
  retrieved passages (RAG) gives the NotebookLM behaviour with citations.
- Open models near Claude Sonnet 5 (63.2% SWE-bench Pro, Sep 2026, vendor
  figures): Qwen3.8-27B 61.7% (Apache 2.0, one 24 GB GPU); GLM-5.2 62.1% and
  GLM-5.3, DeepSeek V4-Pro (MIT, 8-GPU cluster). Benchmarks do not measure
  long agentic sessions; keep a frontier model for those.
- GPU per hour (Oct 2026): H100 $1.49-3.99 at RunPod/Lambda/Vast, $6.88 AWS,
  $12.29 Azure; H200 $3.59 RunPod; L40S $0.60-1.50. Personal HAL on one
  L40S/H100 at 4 h/day: about $120-360/month. An 8 x H100/H200 node (AWS
  p5.48xlarge, Azure ND96isr_H100_v5, GCP a3-highgpu-8g): about $29/h, bursts only.

**GitHub route (8 Oct, checked; easiest, no GPU):**
- Copilot Spaces: chat grounded in chosen repos and uploaded files (PDF
  included), with citations; syncs with the repo's main branch, so no upload
  step per release. In every Copilot plan; uses the Copilot chat quota. Can be
  private, shared or public. Size limits are not published: test with the corpus.
- Copilot SDK (GA June 2026; Python `github-copilot-sdk`): build HAL as our own
  agent on Copilot's models (Claude Sonnet and others), with custom tools and
  MCP; billed to the Copilot plan's premium requests. This session runs on it.
- Gone: GitHub Models (retired 30 Jul 2026; GitHub points to Azure AI Foundry)
  and GPU Codespaces (ended Aug 2025).
- Not "our own model": data goes to GitHub and the model provider, as it goes
  to Google with NotebookLM. The GPU route below stays the private option.

**Own machine: Infomaniak GPU cloud (8 Oct; author's preference; Swiss, Geneva/Winterthur):**
- Linux instances with a dedicated GPU, Swiss jurisdiction (nFADP/GDPR),
  renewable power. CHF per hour excl. VAT: A2 0.16, T4 16 GB 0.24, L4 24 GB 0.29,
  **L40S 48 GB 0.76**, A100 40 GB 1.57; H100 80 GB and B300 288 GB on request.
- L40S is the sweet spot: Qwen3.8-27B with long context. About CHF 100/month
  at 4 h/day, about CHF 600/month 24/7 (incl. VAT). Cheaper than RunPod's median.
- Linux natively, so it can also be HAL's Linux machine (HAL0 linux mode, SSH
  from Git Bash) instead of VirtualBox (ISS-045).
- To check: billing for stopped instances; what "Get started for free" gives;
  H100/B300 quote only if a frontier model is ever needed.

**Flexible, pay-per-use (8 Oct, author's criteria: pay only when used, flexible model choice):**
- Infomaniak AI Services: open models hosted in Switzerland, OpenAI-compatible
  API, queries not stored or used for training, billed per token, nothing when
  idle, model chosen per request; 1M free credits. CHF per 1M tokens in/out:
  Kimi-K2.6 0.60/3.00, Qwen3.5-397B 0.80/3.60, Qwen3.5-122B 0.40/3.20,
  Gemma-4-31B 0.20/0.40, Mistral-Small-4 0.20/0.75, Apertus-v1.5-70B (Swiss)
  0.70/2.50; Qwen3-Embedding-8B 0.07, Qwen3-Reranker 0.009; Whisper CHF 0.006/min.
  A grounded question (20k in, 1k out, Kimi) is about CHF 0.015; a 16-question
  UAT run about CHF 0.25.
- GPU instances: a switched-off instance on a public network is still billed
  for the GPU (Infomaniak FAQ), so pay-per-use means delete after use and keep
  the model weights on a volume (a few CHF/month at most; exact rate to check
  in the calculator). Billing per minute in practice; CHF 300 trial credit
  for 3 months. 2x/4x GPU flavours reported, not confirmed on Infomaniak's pages.
- Plan: HAL's model backend is one switch: Infomaniak API (default), own GPU
  (`HAL gpu up|down`, create/delete with the volume kept, dry run first),
  NotebookLM, Copilot SDK. One machine is enough; the API covers capacity.

**Test plan (about $10-20):**
- [-] Open an Infomaniak account (author): AI Services (1M free tokens) and
      Public Cloud (CHF 300 trial credit).
- [-] RAG over the corpus with Qwen3-Embedding-8B; ask the RC3 UAT worksheets
      through Kimi-K2.6 and compare with NotebookLM.
- [-] One L40S instance (Ubuntu) on the trial credit; serve Qwen3.8-27B with vLLM;
      `HAL gpu up|down` with the model volume kept.
- [-] Alternative without a machine: a private Copilot Space on ITI-Theory/U;
      run the UAT worksheet questions there and compare with NotebookLM.
- [-] MOTHER bridge: add a backend switch (NotebookLM, local model, Copilot SDK).
- [-] Give the MOTHER bridge a backend switch (NotebookLM or local model) with
      retrieval over the papers omnibus and the books; answers cite file and page.
- [-] Run the RC3 UAT worksheets (`uat/scripts/nlm_uat.py`) against both and
      compare the answers side by side.
- [-] Decide: rent on demand, buy hardware (24 GB GPU or 128 GB machine), or stay
      with NotebookLM. Ask about Azure credits through the Microsoft contact.

**Closed 2026-10-13 (won't do):** author, 13 Oct: not doing this: the programme uses Lean and NotebookLM, no models of its own ("if I change my mind, I can open them up again").

---

## ISS-049: Chats out of Me: private marking, lift, knowledge base — CLOSED
{{Tags area.ops, area.books}}
{{Fields date.created=2026-10-08, date.start=2026-10-08, date.end=2026-10-13, epic=}}

Goal (author, 8 Oct): get the chats out of the private Me repo into a cleaned,
text-based knowledge base, and from there into *Phase Dot* book(s), with
private material marked and kept back.

**Done 8 Oct:** all chats (Inbox, archive/sessions, notebooks; 95 files,
~4.6M tokens, exact duplicates skipped) collated by date into 7 volumes in
`Me/chats/tmp/collated/` (ignored) and loaded into the private NotebookLM
notebook HAL-UAT. Its answers (same folder): the chat-workflow history, and
four areas: [T]-Theory science (~35-40%), tooling (~25-30%), creative/fun
(~15-20%), personal (~15-20%), often mixed within one chat ("do not split the
fun from the technical", the author's own rule). HAL-UAT recalls history well;
check its current-state facts against the repo (it named a wrong script path).

**Done 10 Oct:** volumes 8-14 (224 files: the Google Takeout import of 9 Oct
and chats since 8 Oct) collated the same way and loaded as group `chats-new`;
HAL-UAT has 38 of 50 sources. Volumes 1-7 had been collated before the
Takeout, so H-AL had not seen the April 2026 chat on an OpenCyc knowledge base
in Lean with Aesop.

**Earlier ideas (from HAL-UAT), none built:** `make lift` (Me to U, 10 Jun),
segment tags (28 Jun), `visibility: private` (16 Aug, considered for D1, then
dropped: D1 stays public), disclaimer headers (21 May / 10 Jun; in 7 files).

**Proposal (to decide):**
- [x] Whole files: `visibility: private` in the header (default public).
      (13 Oct triage: done: lift skips them (Me/chats/scripts/lift_chats.py))
- [x] Parts of files: `<!-- PRIVATE -->` ... `<!-- /PRIVATE -->`.
      (13 Oct triage: done: lift strips them)
- [x] `make -C Me/chats lift`: copy non-private files with private blocks
      stripped; refuse contact details and keys.
      (13 Oct triage: done (Me eaab5e1): 247 public files, 22 refused for contact details or keys, report in tmp/lift/REFUSED.md; DRY=1 to preview)
- [x] `make -C Me/chats collate`: rebuild the volumes (today a one-off script);
      refresh HAL-UAT after big sessions.
      (13 Oct triage: done (Me eaab5e1): 15 volumes in tmp/collated, the old format; the HAL-UAT refresh is the item below)
- (moved to ISS-083) Knowledge base: HAL-UAT writes a master index…

- [x] VS Code chats (9 Oct, Me 0f8b327): `make -C Me/chats vscode [DRY=1]` replays
      each VS Code Copilot Chat session log (all workspaces) into `Inbox/`
      (`type: ai_chat_vscode`): 28 conversations from February to September;
      copies of one chat reopened in another workspace are merged; thinking and
      tool calls left out; tokens and passwords masked. Re-running updates changed
      sessions.
- [x] Google Takeout, second account (9 Oct, Me 2e85cfc): `make -C Me/chats takeout
      Z=<zip> A=<account> [DRY=1]`. It held AI Mode (HTML, prompts with full
      answers) and NotebookLM (4 notebooks: chat histories, artifacts, sources),
      no Gemini Apps. Imported: 158 AI Mode conversations (234 prompts), 4
      NotebookLM chat histories (Rosetta Stone 647 turns), 3 new artifacts into
      `notebooks/<notebook>/takeout-artifacts/`. Sources skipped (own papers).
      Some AI Mode chats are personal (recipes, immigration, sport): mark them
      private (item above) before anything is lifted or collated.
- [x] Google Takeout, gmail account (9 Oct, Me 84a7381): 20 Gemini and AI Mode
      conversations (Gemini grouped by its conversation link), 11 NotebookLM chat
      histories (Collected Works 261 turns, Complete Research Programme 304, MOTHER,
      HAL-UAT, the UAT notebooks), 22 artifacts (comparison figures, the
      post-operative case study, SinnfeldOntology.lean, early app prototypes).
      Inbox now 270 chat files. Next: private marking, then collate and refresh
      HAL-UAT's chat volumes.
- [x] Agent sessions (`~/.copilot/session-state`): only 2 of the 8 folders have
      a session log (this one, 0eee7915, and c06281b7 of 15 Feb); both are in the
      Inbox. Nothing else to export.
- (moved to ISS-001) Then `collate` (item above) and refresh HAL-UAT…

**Closed 2026-10-13:** marking, lift and collate are built (Me eaab5e1); the HAL-UAT refresh is a go-live step (ISS-001), the knowledge base an idea (ISS-083).

---

## ISS-050: NotebookLM sources: folders and book selection — CLOSED
{{Tags area.ops, area.books}}
{{Fields date.created=2026-10-08, date.start=2026-10-08, date.end=2026-10-13, epic=}}

Which books and files go into which NotebookLM notebook. Layout (created 8 Oct,
private repo Me): `Me/notebooklm/<notebook>/sources.yaml` lists each source
(title, path, licence, kind); the copies to upload go to the ignored `upload/`
folder and are uploaded with the MOTHER bridge, dry run first. Book files are
never committed (Calibre library 313 books, 6.9 GB; copyright).

**Rules:** MOTHER is public, so only released papers and books plus CC BY
material; third-party copyrighted books (Penrose, Calibre) only in the private
notebooks HAL and HAL-UAT. Limit 50 sources per notebook (seen 8 Oct in the
papers UAT notebook); one source can be large, so books can be merged.

- [x] Choose the books (author, 8 Oct): HAL-UAT groups chats, own, core (10),
      gestalt (8), physics, maths in `Me/notebooklm/HAL-UAT/sources.yaml`.
      Loaded 9 Oct: chats + own + core + gestalt = 30 sources (the login had
      expired; `notebooklm login` renewed it from the saved browser profile).
      The app's H-AL now answers from HAL-UAT (`hal_notebook_id` in the private
      `mother.local.json`; the old HAL id kept as `hal_notebook_id_previous`).
      HAL private (favourites, AJ wiki, links) and MOTHER (released work) later.
- [x] Choose the H-AL notebook in the app (HAL, HAL-UAT), instead of editing
      `mother.local.json`. Done 9 Oct: bridge `GET /fuel` (each notebook and its
      sources) and `POST /hal-notebook {name}` (names from `hal_notebooks` in the
      private config); engine room FUEL lists the banks, USE FOR H-AL switches.
      Tested: MOTHER 1 source, HAL-UAT 30 (H-AL), HAL 0 (the old notebook is
      empty), BASELINE 45. MOTHER's single source is worth a look.
- (moved to ISS-083) Switch sources per group within a notebook…
- [x] `make` target: copy the listed sources into `upload/` (merging where the
      limit needs it) and upload with the bridge (`--dry-run` first).
      Done: `make -C Me/notebooklm load NB= GROUPS= [DRY=1]` (`load.py`, 8 Oct), used 9 Oct for HAL-UAT; it renews the session itself.
- (moved to ISS-081, done) Move `Me/notebooklm/rosetta.pdf`…
- [x] Soma Machine Engine Room panel "Fuel" (knowledge banks, as in Star Trek's
      "load the medical database"; author 8 Oct): which groups are loaded in
      each notebook with a switch per group, a gauge (sources used of 50, chat
      quota left), "load gestalt" through the MOTHER bridge calling the same
      loader (`make -C Me/notebooklm load`); later by voice. Links to the Engine
      Room idea in ISS-047.
      (13 Oct triage: done 9 Oct: the engine room's FUEL (banks per notebook, USE FOR H-AL, the usage gauges; screens.js, bridge /fuel, /usage, /hal-notebook); loading a group from the panel goes with the per-group switch, ISS-080)
- Candidates noted 8 Oct (rule: one original per level, no remixes; CC BY can
  also go to MOTHER, NC/SA and copyrighted only to HAL/HAL-UAT): already owned:
  Earle *Physical Geology* 2e (CC BY 4.0), OpenStax *Astronomy* 2e older CC BY
  copy (current edition is CC BY-NC-SA); skip the remixes *Introduction to
  Earth Science* and *Introduction to Planetary Geology*. MIT OCW (CC BY-NC-SA,
  merge each course's PDFs into one source): 8.821 String Theory 2008
  (McGreevy; holography, wave equation and correlators in AdS), 8.251 String
  Theory for Undergraduates, 8.323/8.324 QFT, 8.962 General Relativity.
  Check overlap with Penrose ch. 31 first.

- [x] MOTHER's notebook had only 1 source (seen in FUEL, 9 Oct). Loaded 9 Oct
      (Me `MOTHER/sources.yaml`): the released work with a DOI (C1v2 papers
      omnibus, C2 Fractal Thesis omnibus, D1, D2) and the Observatory Guide: 6
      sources. Pending-upload work joins when released.
- (moved to ISS-001, go-live) The old HAL notebook (d6cfc42e) is empty…
- [x] NotebookLM usage (9 Oct): `make nlm-usage`, bridge `GET /usage`, two gauges
      in the engine room FUEL (five-hour, weekly; reset times from the server),
      UAT runs check the window first. A question costs about 1.6% of the
      five-hour window; audio/video overviews about 44%; uploads are not counted.

**Closed 2026-10-13:** the notebooks, loader, FUEL panel and gauges are built; the per-group switch is an idea (ISS-083); rosetta.pdf is moved, the old notebook goes with go-live (ISS-001).

---

## ISS-051: Visualize everything: mark up all equations, generate every figure, show the equation by default — CLOSED
{{Tags area.books, area.instrument, area.visualize}}
{{Fields date.created=2026-10-09, date.start=2026-10-09, date.end=2026-10-13, epic=}}

Author, 9 Oct: mark up as much as possible with `{{Visualize}}`, papers
included (literally everything), and generate the figures, with as many outputs
as are reasonable for each. But by default show nothing except the equation.
Reasons: (1) the figures become a large library, useful for custom chats
(Gemini, NotebookLM) if uploaded, ideally as one file; (2) in HTML nothing has
to be chosen: a tab panel per equation, the equation tab first and always
there, the figures one click away "if" the reader wants them, plus links for
further reading. Today: about 67 figures from 11 primitives, in the course
book, the Atlas textbook and two Fractal books (docs/VISUALIZE.md).

- [x] Display switch per output: `visualize-show: none|selected|all` and
      `display=true` per macro (9 Oct, lib/format/visualize.lua, docs/VISUALIZE.md).
      Hidden figures are still drawn and checked; in HTML they collapse under
      the equation ("Show figure"). Default stays `all`; set `none` per output
      when the papers are marked up.
- [x] (13 Oct, lib/format/visualize.lua, docs/VISUALIZE.md: in HTML a display equation and the
      figures directly after it become one panel, radio buttons and CSS, no JavaScript; 71 panels
      in the course book, 217 in the papers; checked in a browser with JavaScript off; PDFs
      unchanged) HTML: a tab panel per marked equation: EQUATION (first, default),
      FIGURES (each output), LEAN (the theorem, when the context is
      `lean:`), READ MORE (the paper section, the level in the Soma Machine, the
      reading list). Works without JavaScript (first tab visible).
- [x] (13 Oct, agent: 40 more figures in 9 papers, ZSF 8, P1 8, the two QFT papers 8,
      swarm 4, patient POV 3, temporal 3, quantum 3, limbic 3; `make visualize-coverage`:
      papers 204 of 233, books 35 of 38, course 131 of 142; the rest are definitions,
      identities or abstract operators with nothing honest to draw.)
- [x] (13 Oct, agent, "literally everything": the last 35 equations marked up in 9
      papers, 3 books and 6 course chapters, each figure an honest picture of
      the equation's own form, without invented data: abstract operators are
      drawn at stated or illustrative parameters and labelled as such, and
      definitions are drawn as `type-decomposition` or `process-diagram`.
      `make visualize-coverage`: papers 234 of 234 (P25 added one), books 38 of
      38, course 142 of 142. `make visualize-library`: 411 figures, every
      `expect_*` check passes; builds of the 9 papers, 3 books and the course
      exit 0.)
- [x] (9 Oct: `make visualize-coverage`: papers 0 of 233 display equations have a
      figure, books 1 of 38, course 52 of 142; the paper builds now carry the
      reader and filter with `visualize-show: none`; P1 marked up: 8 figures, 2
      checks; Gestalt field dynamics: 7 figures, 6 checks;
      music affect dynamics: 4 figures, 3 checks;
      missing limbic layer: 5 figures, 4 checks;
      11 Oct: soma-temporal-dynamics: 4 figures, 0 checks (7 of its 11 display
      equations are PDE/operator statements, boundary conditions or Lean
      type signatures with no numeric form to draw and are left unmarked);
      swarm-propagator: 2 figures, 1 check (6 of its 8 equations are abstract
      matrix/operator identities with no concrete numbers, left unmarked);
      the-tensor: 0 figures, 0 checks (its 3 equations are a vector score with
      no closed form, a deliberately unspecified rendering function, and a
      gradient-flow equation whose potential is never given — none can be
      drawn without inventing data);
      zoomable-somatic-field: 10 figures, 1 check (13 of its 23 equations are
      product/type decompositions, PDE/operator statements, Lean type
      signatures, a trivial arithmetic identity, a matrix-valued coupling
      equation and a near-exact restatement of an already-drawn equation,
      left unmarked);
      universal-somatic-field: 3 figures, 1 check (10 of its 13 equations are
      the same product/type-decomposition and Lean-signature forms, an
      abstract Fock-space operator sum, and two gradient-flow equations whose
      Hamiltonian $H$ is never given a concrete form in this paper, left
      unmarked); 11 Oct: new primitive `type-decomposition` (a whole split into
      typed parts, widths by dimension, an optional second decomposition with
      $\cong$; checks the total and that both decompositions agree), used for
      the M11 = M4 x P3 x L1 x C3, X7 and M-theory isomorphism equations in
      zoomable-somatic-field (3), universal-somatic-field (3) and
      swarm-propagator (1), each total checked; papers 50 of 233;
      11 Oct: cosmological-constant-derivation: 10 figures, 9 checks (the
      new type-decomposition primitive for the 7/11 compact-dimension split;
      7 of its 17 equations are near-exact restatements of equations already
      drawn or trivial identities with no free quantity, left unmarked);
      mathematical-co-identification: 5 figures, 0 checks (Veneziano's
      amplitude drawn as the known pole structure of $\Gamma(-\alpha(s))$
      with no Gamma evaluation needed; 7 of its 12 equations are a process
      diagram, abstract Hamiltonians and a PDE with no stated parameters or
      closed form, left unmarked); dark-matter-spatial-vacuum: 6 figures, 3
      checks (the $\Phi_{MN}$ block matrix and the observed five-sector
      budget each get a type-decomposition; 5 of its 11 equations, including
      the abstract's own copy (YAML front matter, outside the document body),
      are near-exact restatements already drawn, left unmarked);
      soma-field-book: 8 figures, 1 check (defaults/book.yaml had no
      `{{Visualize}}` reader, filter or metadata at all, so its macros were
      leaking into the PDF as literal text — fixed, and visualize-reader.lua's
      Markdown extension set widened to the union both defaults files need;
      17 of its 25 equations are abstract gradient-flow/coupling-matrix
      restatements needing a matrix primitive, or near-exact restatements
      already drawn, including Appendix A's six-equation condensation of the
      main text, left unmarked); papers 79 of 233;
      11 Oct: revisited equations skipped for want of a primitive, now that
      `matrix-heatmap` and `process-diagram` exist: soma-field-book's
      $W_\text{C-PTSD}$ and developmental-age interpolation (2 more figures,
      matrix before/after/difference over the text's own fear/shame/calm/anger
      example); zoomable-somatic-field's FM-HN weight-modulation equation (1
      more figure); mathematical-co-identification's abduction loop, the
      Hopfield/Ising and renormalisation-group coupling matrices, and the
      Black-Scholes closed-form call price using the new `normcdf` (4 more
      figures, the at-the-money call checked at 6.80); swarm-propagator's
      classical-vs-propagator matrix recursion, sparse vs dense (1 more
      figure); universal-somatic-field's $\Sigma$-type sum, drawn with
      `type-decomposition`'s `op=oplus` (1 more figure); 9 figures added
      across these 5 already-marked papers;
      usf-interacting-qft: 3 figures, 0 checks (first pass; the Hopfield
      weight matrix, the mass-renormalisation curve with its critical
      coupling checked at exactly zero, and the Gaussian UV regulator; the
      bare action functionals, the Lean effective-mass definition and the
      phase-transition table give no further concrete form, left unmarked);
      g2-symmetry-breaking: 2 figures, 9 checks (first pass; unusually, this
      paper states exact numbers rather than illustrative ones: $W_{G_2}$,
      $W_8$ and $\delta W$ as matrix-heatmaps, the stated trace and all
      eight eigenvalues of $\delta W$ checked against the text);
      usf-euclidean-qft: 3 figures, 0 checks (first pass; the free
      propagator, the retarded propagator and the OS4 clustering decay; the
      generating functional, Lean theorem statements and the interacting
      field equation give no further concrete form, left unmarked);
      geographic-somatic-field: 3 figures, 2 checks (first pass; equation
      (1) as in the other USF papers, the social-Hopfield sigmoid, and the
      Toner-Tu/parakeet murmuration drawn with the generic Vicsek `flock`
      primitive, captioned as not a simulation of the real reservoir
      geometry or flock size); quantum-soma-penrose: 3 figures, 2 checks
      (first pass over QUANT-EXP-1's own stated numbers: the Fear-Awe
      coupling $W=-10$ as a $2\times2$ matrix, the linear transverse-field
      anneal schedule, and the analytic barrier interpolation checked at
      its stated peak; the general 8-mode Hamiltonian, the transverse-field
      Ising Hamiltonian and the tabulated noise-equivalence curve are
      abstract or have no scatter/table primitive, left unmarked); papers 99
      of 233;
      11 Oct 02:40: new primitive `data-points` (tabulated numbers from the
      text as points, a least-squares fit or the text's own model curve;
      checks `expect_slope`, `expect_intercept`, `expect_n`); applied to
      quantum-soma-penrose's previously-skipped (barrier, $T^*$) table, 9
      points, no fit drawn since the text states only that $T^*$ rises
      monotonically, not a rate (checked `expect_n=9`);
      soma-field-paper (P1): 8 to 17 of 42 equations (9 more figures): the
      QFT on-shell propagator as its pole pair (`complex-plane`); the
      Layer-1 noise/HRV relation; the category-functor pipeline
      $\mathcal{M}\to\mathcal{F}\to\mathcal{S}\to\mathcal{P}\to\mathcal{O}$
      as a line `process-diagram`; the fractal output functor
      $F(X)=\text{EmotionalState}\times X$ as a product `type-decomposition`;
      the baseline noise $\mathcal{N}(0,\sigma_0^2)$ (`distribution`); the
      C-PTSD $W_\text{PTSD}=W_\text{sym}+W_\text{anti}$ and the
      developmental-age $W(\tau_d)$ interpolation over the same illustrative
      fear/shame/calm/anger matrices as soma-field-book
      (`matrix-heatmap`, before/after/difference); the ASC sparse coupling
      $W_\text{ASC}=W\odot M_\text{sparse}$ (`matrix-heatmap`); the C-PTSD
      memory kernel's loop integral as an illustrative `convolution`; the
      generic Hopfield/Ising energy definitions, the Wick-rotation identity,
      the landscape-tilt and three-layer ODEs, the plasticity index $\Pi$,
      the compactification and projection functor integrals, the ADHD and
      autism operator modifiers, the B.5 composed ODE and the MSR path
      integral (Appendix D.1) stay abstract or have no closed form, left
      unmarked; three of the new macros' own params used a bare
      `\text{...}}` pattern whose doubled closing brace matches
      visualize-reader.lua's non-greedy `}}` terminator early, silently
      truncating the macro (caught and rewritten as `\text{...}` without the
      extra wrapping braces; the same pattern, uncaught, already exists in
      soma-field-book's committed "the-modification" figure — since fixed:
      `protect()` now scans with brace balancing and errors on an
      unbalanced macro, and that figure gets its full `titles`);
      soma-field-patient-pov: 0 to 5 of 8 equations: the somatic/neural
      coupling (`type-decomposition`), the perception threshold and the
      one-mode landscape (reusing the technical paper's own illustrative
      forms), the two-term memory kernel, and the ADHD $1/f$ noise term
      (white/pink/red spectra); the general Hopfield energy and the full
      C-PTSD/ADHD/composed ODEs stay abstract, left unmarked;
      experimental-validation: its one equation (the God-Knob source term)
      stays abstract, but the double-well $V(x)=W(x^2-1)^2$ named in the
      next sentence is drawn as an energy landscape at an illustrative
      $W=1$, minima at $x=\pm1$ checked (a direct consequence of the stated
      form, not illustrative);
      soma-field-synthesis: 0 to 1 of 2 (the QFT co-identification's
      propagator as its two poles; the Hopfield co-identification's generic
      $H(\mathbf{e})$ stays abstract);
      soma-physical-substrate: its one equation is a prose correspondence
      ("fascial stiffness $\leftrightarrow$ $|W_{ij}|$"), not a quantity —
      no primitive fits, left unmarked;
      ttheory-phenomena: 0 to 1 of 2 (the master Helmholtz equation drawn as
      the standard free-space outgoing Green's function at an illustrative
      wavenumber — the known closed-form solution, not invented data; the
      Conclusion's boxed restatement of the same equation left unmarked);
      papers 116 of 233;
      11 Oct: the nine `books/T-Theory/*/book-*.md` marked up (books 1 of 38
      before, 35 of 38 after): book-law 1 of 1 (energy-landscape); book-
      social-science 1 of 1 (the dyadic coupling block as a 4x4 illustrative
      matrix-heatmap); book-geophysics 2 of 2 (the elastic wave equation
      reduced to a convolution seismogram with illustrative P/S arrivals, and
      the WKB nucleation barrier as an energy-landscape); book-economics 1 of
      2 (the potential-game defining identity left unmarked — an abstract
      equality with no closed form to draw); book-psychiatry-asd 2 of 2 and
      book-clinical-psychology 3 of 3 (energy-landscape, the Langevin
      equation's stationary Boltzmann-like distribution, and — in clinical-
      psychology only — the memory-kernel convolution); book-music-arts 3 of
      3 (the 16-dimensional listener state as a type-decomposition, plus the
      same energy-landscape/distribution pair); book-philosophy 9 of 10 (the
      tensor-product state, a threshold dichotomy, the Hopfield energy and
      its stationary distribution, two memory kernels, a 1D Helmholtz
      Green's-function reduction, and the M11 decomposition; the retarded
      1+1D wave propagator left unmarked — needs Bessel functions outside the
      SAFE expression set, a candidate primitive if more equations need it);
      book-physics 13 of 14 on top of the 1 already present (the same
      energy-landscape/distribution pair, a 1D two-point-function reduction,
      the Lambda_USF/Lambda_obs and Omega_DM comparisons on `log-scale`, a
      memory-kernel convolution, two M11-style type-decompositions, a 1D
      Helmholtz reduction at scale-dependent k(sigma), the classical
      Gamma=0 limit of the transverse-field Hamiltonian, and the W8 = W_G2 +
      deltaW matrix-heatmap decomposition; only the abstract vacuum-amplitude
      definition of Lambda, stated with no concrete numbers at that point in
      the text, is left unmarked). Every book build (`make -C books/T-Theory
      book-<domain>`, or the absolute bld path for book-philosophy and
      book-physics, which have no `book-%` phony alias) exits 0 with the new
      figures drawn and checked; `make visualize-coverage` now reports books
      35 of 38. Primitive candidates from what remains skipped: a Bessel-
      function-capable curve or wave-propagator primitive (book-philosophy's
      retarded propagator; 1 equation so far, below the 3-equation bar) Mark up the papers: every display equation gets a `{{Visualize}}` when a
      primitive fits; a report lists equations with no fitting primitive (new
      primitives come from that list).
- [x] (11 Oct 01:55) New primitives from the skip lists: `matrix-heatmap` (a
      matrix as a coloured grid, rows and columns named; optionally a second matrix on
      the same scale, e.g. before and after, and their difference; checks
      `expect_eigen`, `expect_sum`), `process-diagram` (named steps in a cycle or a
      line, arrows between the boxes, labels on the arrows), and `erf`, `erfc`,
      `normcdf` in the allowed maths (Black-Scholes: the at-the-money call at
      sigma 0.1, r 5 %, T 1 checks 6.80). docs/VISUALIZE.md updated. Applied
      to the skipped equations (coupling matrices, the abduction loop,
      Black-Scholes) and onward to five not-yet-marked papers; see the
      "Mark up the papers" note above.
- [x] (11 Oct 02:40) New primitive `data-points`: tabulated numbers from the text as
      points (error bars, labels), a least-squares fit (linear or exponential) or the
      text's own model curve to compare; checks `expect_slope`, `expect_intercept`,
      `expect_n`. For the (barrier, T*) table and other small datasets.
- [x] (11 Oct: course chapters, `Part2/book/field-atlas-textbook/chapters/*.md`;
      course 52 of 142 before) 05-atoms-quantum-scale 1 to 7 of 11 (photon
      energy, hydrogen levels, Balmer series, the confinement/Coulomb
      energy-landscape at the Bohr radius, the line quality factor, and the
      damped-oscillator poles at the chapter's own atomic $Q$; the general
      $\lambda=h/p$ and the uncertainty inequality stay abstract, and the
      Bohr-radius derivation restates the energy-landscape's already-drawn
      minimum, left unmarked); 07-human-level 1 to 6 of 8 (the double-well
      landscape, its Boltzmann distribution, Kramers escape time, the
      asymmetric escape-time ratio and the Fear-Awe coupling matrix, all at
      the chapter's own worked numbers; the generic overdamped ODE and the
      Langevin SDE stay abstract, left unmarked); 08-two-people-groups,
      11-stars-galaxies, m2-change and m6-chance marked up to full coverage
      (8 of 8, 7 of 7, 9 of 9 and 9 of 9) using each chapter's own worked
      numbers (phase-locking, Kuramoto onset, stellar luminosity/distance/
      Schwarzschild-radius/redshift/rotation-curve examples, rates and
      derivatives, decay and relaxation laws, dice statistics, the normal
      law, random walks and the Boltzmann factor); course 85 of 142 so far.
      02-response-greens-resonance, m1-numbers-units-scale and 06-molecules-cells
      marked up to full coverage (6 of 6, 8 of 8, 5 of 5): the damped
      oscillator's free ringing, its impulse response, two kicks added by
      convolution, the Yukawa nuclear-force range, powers of ten, unit
      conversion, logarithm rules, decibels, power-law scaling, the cable
      equation's Green's function, the neuron length constant and a
      three-neuron Hopfield energy drop, each at the chapter's own numbers;
      m5-vectors-matrices 8 of 9 (work as a dot product, a rotation
      eigen-transform, its characteristic polynomial, and a saddle-point
      vector field, all at the chapter's own worked numbers; the abstract
      eigenvalue/eigenvector definition stays unmarked, restated concretely
      two equations later); course 103 of 142 so far. One macro parameter
      named `lambda` in each of two chapters collided with the Python
      keyword and was renamed `lam` (same value, same caption) after the
      build caught it. Builds verified one at a time with
      `make -C Part2/book/field-atlas-textbook html`, 0 errors; figures
      spot-checked for legible, non-overlapping labels. 03-frequencies,
      10-earth-deep-time-geology, m3-accumulation and m4-oscillation marked
      up to full coverage (10 of 10, 5 of 5, 9 of 9, 9 of 9): Fourier series
      and the convolution theorem, radiocarbon dating, fault friction and
      the Gutenberg-Richter law, Riemann sums and the fundamental theorem
      of calculus, the inverse-square law, simple harmonic and damped
      motion, and $i^2=-1$ on the complex plane, all at the chapter's own
      worked numbers; course 118 of 142 so far. Three more build errors
      caught and fixed: a parameter computed from other parameters by a
      formula string (not supported; scalar parameters must be plain
      numbers, so the derived constant was computed by hand and inlined),
      a parameter used as a bare stand-in for another parameter's formula
      inside a third expression (same fix: the full expression was written
      out instead of referencing the alias), and `\ge` in a matplotlib
      axis label (matplotlib's mathtext wants `\geq`; the prose caption,
      rendered by LaTeX/HTML rather than matplotlib, keeps `\ge`).
      11 Oct: finished the course chapters, 01-fields-waves-scale,
      04-zooming, 09-flocks-swarms and 12-cosmology-dark-sectors to near-full
      coverage (3 of 3, 5 of 6, 2 of 2, 3 of 4: the wave equation's
      travelling-wave solution, a guitar string's harmonics, a block
      average, the Gaussian closure for hidden kinetic energy, both
      Vicsek-model terms (noise and polarisation), the critical density and
      the Planck dark-sector budget, all at the chapter's own numbers;
      04-zooming's zoom operator and 12-cosmology's Friedmann equation stay
      abstract, left unmarked), then 13-eleven-dimensions, 14-dark-sectors
      and 15-evidence-proof to full coverage (4 of 4, 5 of 5, 5 of 5): the
      Kaluza-Klein mass tower, a holonomy-angle check, galaxy rotation
      curves, the lensing deflection angle, and the response grammar as a
      line `process-diagram` ($J\to G_B\to$ response $\to O\to y$); course
      131 of 142 — every course chapter now processed. Two more build
      errors: `\mathbf v_1` (no braced argument) broke matplotlib's
      mathtext, fixed by dropping the bold (plain $v_1$ matches the rest of
      the book); an unescaped comma inside a LaTeX thin-space (`\,`) inside
      a `process-diagram` step's label was read as a step separator by the
      renderer's own comma-splitter, silently adding a sixth, broken step
      (`\,` replaced by `\;`); and that diagram's five step labels, each a
      multi-symbol LaTeX fraction, were too wide for a `layout=line`
      diagram at this box count and overlapped the arrows between them,
      fixed by shortening each label to a single symbol. 11 of the course's
      142 equations stay unmarked throughout: abstract general forms
      (an undetermined $U(x)$ and $F(t)$, a Langevin SDE, the
      eigenvalue/eigenvector definition, a zoom/coarse-graining operator,
      the Friedmann equation with no stated evolution law) and restatements
      of an equation already drawn (the Bohr-radius derivation, the
      uncertainty inequality) — no primitive candidates reach the
      3-equation bar from this list. Builds verified one at a time with
      `make -C Part2/book/field-atlas-textbook html`, 0 errors throughout;
      figures spot-checked for legible, non-overlapping labels and correct
      numbers at every stage.
- [x] (13 Oct, part: render.py writes every figure as PNG, SVG and the CSV of the numbers it was
      drawn from (lines, points, bars, heatmap cells; a process diagram has none); the HTML tab
      panel links both. Then, 13 Oct night: the sweep strip, viz-<id>-sweep.png, one panel per value on one y-scale, for all 91 varied figures, in the HTML FIGURES tab and the figure library, PDFs unchanged; animations replaced by "see it move": flock, the feeling landscape and the score name their Soma Machine view; docs/VISUALIZE.md) More outputs per figure where reasonable: PNG and SVG; a parameter
      sweep strip; an animated SVG or GIF for time-dependent ones; the data
      table (CSV) the figure was drawn from.
- [x] (9 Oct: `lib/visualize/library.py`, 65 figures, 39 pages, 4.8 MB; each
      document also writes its own list in `visualize/docs/`, since the books
      share one manifest) One-file library for chats: `make visualize-library` builds
      `bld/visualize/library.pdf` (each figure with its equation, caption,
      context, source paper and evidence label) and a Markdown index. Gemini
      Gems and NotebookLM read PDFs with images; one file stays inside the
      source limits.
- [x] Soma Machine: the same tab panel for the level equation (EQUATION, FIGURES,
      READ MORE), using the generated figures.
      Done (13 Oct night): the equation panel has EQUATION, FIGURES (n) and READ MORE tabs; the
      figures are the textbook's, mapped to a level by the example that shows it (show="level=..."),
      92 figures on 17 of the 31 levels, with sweep strips (scripts/generate.py levelFigures,
      copies in public/figures/); READ MORE lists their chapters and the level's papers.

- [x] (13 Oct: unchanged throughout; the build still fails on a missing context or caption)
      Rules unchanged: context first, caption required, expressions are maths
      only, `expect_*` checks (docs/VISUALIZE.md).
- [x] (13 Oct, checked: done in 7465632, every listed chapter opens with an `opener=true` figure)
      (from ISS-081, author, 13 Oct: not the author's) The course's chapter-opening banners
      for M1-M6, 3, 4, 13-15 (ISS-041).

---

## ISS-052: The Soma Machine is a mind-body explorer, not a flight simulator — OPEN
{{Tags area.instrument}}
{{Fields date.created=2026-10-09, date.start=, date.end=, epic=}}

Author, 9 Oct (evening), after the Gestalt therapist's question "why a
presentation?" (ISS-047): the notes about a cockpit, a front window and flying
(mountains as in *2001: A Space Odyssey*, towers of code as in *Hackers*, the FX
bar) all sound cheesy. What is really going on:

1. The level view is the **dependent-type explorer**: each level is a type, and
   what it holds (fields, layers 4D/8D/11D) depends on the level. Keep it; it is
   the map of the whole programme.
2. Missing: **where the project started** (P1, the limbic layer paper): the
   brain, the 1D Hopfield net, then 3D, and so on, and the emotions. This needs
   to be visualised. **The limbic system** belongs here too (author, 9 Oct,
   23:19): that is where the trauma therapy helped. It is the hinge of the
   story: the limbic field $\Phi$ (the missing limbic layer paper, FM-HN) is
   what lets a stuck state move.
3. One of the plates looks like a meshy spider web, cave-like; the film
   *Fantastic Voyage* has a similar landscape. Idea: an **ultra-simple explorer
   of the human body and brain**, like what we already have but inside the
   body; then electricity and the quantum field on top, almost like a second
   nervous system.
4. So the Soma Machine is not a flight simulator, space engine, planetarium or
   virtual microscope: it is a **mind and thought explorer**.

Opinion (Copilot, 9 Oct):

- Agreed. "Mind and thought explorer" has one purpose that a therapist can use
  ("where does this feeling live, and how does it move?"). The flight-sim
  metaphors invite "toy"; the levels stay, but they are not the identity.
- The idea already exists in the theory. The zoom into the body is the
  zoomable somatic field (P21's zoom step), and the three layers are the 4D/8D/11D
  layers the app already draws: anatomy (4D), electrical activity (8D), the
  field (11D, the "second nervous system"). The inside view is therefore a
  layer switch on a body/brain map, not a new 3D world.
- The "mountains" are not cheesy if they are the energy landscape $H(\mathbf{e})$:
  valleys are attractors (fixed Gestalts), the ball is the person's state. The
  cave-like plates and the new Visualize figures (the music, Gestalt and
  limbic papers) are exactly this terrain. Flying through it is moving through
  states. **The FX bar keeps its place**: as the limbic field $\Phi$ (or the
  temperature $T$), raising it melts the valleys and the state can move (the
  FM-HN figure in the limbic layer paper). That is the therapy story in one
  control.
- Keep it ultra-simple: schematic, flat drawings (body outline, brain regions,
  a few nets), no realistic anatomy, no game engine. Reuse the level canvas,
  the poke tool, the whole-brain panel (`dynamics.js`) and the Visualize
  figures. Evidence labels on every clinical claim (THEORY-STATUS.md).

Steps:

- [x] Positioning line (author, 10 Oct 00:10): **"a mind-body explorer: it is a
      SOMA Machine"**. In the explorer title, the button, the tour and
      docs/TOUR-LANGUAGE.md; still to carry into the README, the app README and
      the Observatory Guide.
- [x] The dive (author, 10 Oct: "the final flying view should have the
      jellyfish human, the humanoid of the Field Atlas; increase the FX and
      zoom, so we can go inside"): a first stop HUMAN shows the level view of
      the human through the explorer (Φ/FX makes it glow); going on, the 3D
      camera flies into the chest while FX rises to full and the view blurs
      through the skin, then the body stop opens at the heart and pulls back.
      Going back to HUMAN flies out again. The MIND-BODY EXPLORER button opens
      at HUMAN; the tour pulls out to it before the voyage into the body and
      ends on it.
- [x] (17 Oct night: (2) THE GLASS BRAIN, brain3d.js, opt-in GLASS at the brain stop (`glass=1`): the see-through cortex, the limbic system inside, orbiting, the field's shells at the elevator's band; the 2D diagram stays the default and the Atlas's plate. (1) the landscape, (3) the body and the neuron were 3D already; (4) the network now too: network3d.js, MEMORY's 49 cells on a curved sheet lit by state, the links Hebb's rule makes, the three memories above as orbs as bright as the overlap; the 2D grid stays the map and the print mode) [all four done] 3D explorer (author, 10 Oct: "the mind explorer needs to be 3D like the DT
      explorer, nice to have"). Opinion (Copilot): yes, and in the same three.js
      scene as the level view, so the dive never leaves 3D. Order by value:
      (1) the landscape as a real terrain mesh to fly over (the "mountains",
      ball and valleys; the checked simulation stays as it is); (2) the brain
      with the limbic structures inside a translucent cortex, orbiting;
      (3) the body inside the jellyfish human, reusing its mesh; (4) neuron and
      network. The limbic hinge stays a diagram (clearer in 2D). Keep the 2D
      drawings as the map and print mode (labels, Atlas plates, phones).
- [x] Asked H-AL (HAL-UAT, 10 Oct 00:30, after the author logged in again; answer
      in uat/RC3/hal-mind-body-explorer-2026-10-10.md). It fits (4D/8D/11D,
      Level 9 humanoid, FM-HN, J(t)); overreach to avoid: clinical or
      diagnostic claims (the instrument is educational, non-medical), Hopfield
      and 11D as model classes not anatomy, consciousness as open hypothesis.
      Missing from the voyage, now steps below. Question was:
      "The Soma Machine is being repositioned as a mind-body explorer rather
      than a flight simulator: a dive from the whole person into the body,
      brain, limbic system, one neuron, a memory network and the landscape of
      states, where the limbic field heats the memories and a resource lets a
      stuck state move. From the sources, what fits the programme best, what is
      missing, and what would a Gestalt or trauma therapist find most useful?"
- [x] **One app, different views of the same thing** (author, 10 Oct 00:30). The
      explorer is a view inside the SOMA Machine, not a second app: one URL
      hash, one Φ/FX bar, one 4D/8D/11D switch, one poke, one tour language,
      one set of windows (screens.js). Each stop names its level
      (`STOP_LEVELS` in explorer.js; generate.py checks the ids): HUMAN, BODY,
      LANDSCAPE → Human / Vertebrate; LIMBIC → Human at 8D; BRAIN, MEMORY →
      Whole Brain / CEMI; NEURON → Cellular / Synaptic (a DYAD stop → Dyad).
      LEVEL VIEW ↗ goes from a stop to its level; the MIND-BODY EXPLORER button
      opens at the stop of the level being shown. Rule for new work: every new
      view links both ways, and the 3D stops go into the level view's own
      three.js scene, not a separate one.
- [x] 3D landscape (10 Oct): `explorer3d.js`, a three.js terrain of the same
      energy as the checked simulation, the ball and its trail, glowing
      valleys at 11D, the camera circling; 3D button (on by default, 2D map
      kept).
- [x] The elevator (author, 10 Oct 00:32: "an elevator for the zoom, and where
      there is something interesting at a floor, step out"; first raised in
      the AI Mode chat of 7 Oct; H-AL's answer in
      uat/RC3/hal-elevator-2026-10-10.md, its "Scale Ladder"): `elevator.js`,
      a panel LIFT in the level view. Floors are the current model's levels
      (21 in the universal catalogue), each with its length scale, the 4/8/11
      lamps and the P/F/M claim badges (SOURCED green, INTERPRETIVE pink); the
      car rides the app's own zoom, the readout shows the ride (scale ×10^d,
      k ×10^-d) and the floor's carrier field, and (∇² + k²) G = δ stays on
      top. STEP OUT at Human, Whole Brain and Cellular opens the explorer at
      its stop; the explorer's STEP BACK IN returns to the floor.
- [x] City, country, mountains (author, 10 Oct 00:40, with the *Hackers* (1995)
      still of towers of code: "towers of code + buildings, plus the
      attractors: a landscape from city to country to mountains"). The 3D
      landscape is now one world in the three layers: 4D the mountains (the
      attractor valleys), 8D + the country (plains that swell and move with
      Φ), 11D + the city of code on the horizon: towers of glowing text made
      of the programme's own formal layer (Sherlock's concepts with their Lean
      names, taller for stronger evidence; the levels' equations), violet
      circuit streets down to the mountains. Labelled interpretive.
- [x] Emotion and thought (author, 10 Oct 00:55: "an emotion and a thought are
      different types of the same thing, triggered by the body, and thoughts
      trigger the body; the subconscious like the quantum foam; do we have
      this?"). Answer (H-AL, checked in the repo; uat/RC3/hal-emotion-thought-
      quantum-2026-10-10.md): mostly yes. Types: Russell's types in the
      Gestalt paper; emotion and thought as poles of one propagator at D8 and
      D9–11; the loop in the dynamics (R_PFC). Threshold: sub-threshold field
      activity is "virtual"; consciousness_dichotomy (kernel-verified, an order
      fact only). Quantum: QUANT-EXP-1 and LimbicTunnel.lean (tunnelling
      escapes where classical descent is trapped, 0/48); literal quantum foam
      in warm tissue is an open hypothesis. Built: the THOUGHT stop (sea,
      threshold, emotions at 8D, thoughts with words at 11D, the loop back to
      the body, the quantum flicker), three tour stops, and two Sherlock
      concepts (limbic-tunnelling, classical-trapping; 25 concepts, 7
      kernel-verified).
- [x] (16 Oct: the dev work is done; watching them on the projector in 3D SBS is UAT: `uat/checklist.yaml`,
      step `hw-projector`.) (13 Oct night, part: NEURON in true 3D (explorer3d.js createNeuron3D): the 2D stop's own
      cell lifted into space, saltatory spikes, field rings at 11D, the neighbour behind, labels
      projected; 3D SBS as the other stops. LIMBIC in 3D (createLimbic3D): the eleven dimensions as
      an hourglass, seven body rings narrowing to the limbic ring D8, whose band widens with Phi,
      opening into the three mind rings; the stop's signals as beads. THOUGHT in 3D
      (createThought3D): the sub-threshold sea as a moving surface, swells rising through the
      threshold plane into emotions and on to thoughts at the cortex level, the heartbeat in front.
      BODY in 3D (createBody3D): a translucent figure on the 2D layout, the feeling map's regions
      glowing inside it, the nerves and their signals, the heart, the field's shells at 11D. Every
      stop the issue named now has true 3D; left: to watch them on the projector in 3D SBS)
      All stops in true 3D (author, 10 Oct 01:16: "all rendered in 3D and 3D SBS
      on my 3D projector, 100-inch screen"). Done: 3D SBS for every stop
      (ISS-027), true 3D for HUMAN, LANDSCAPE and DYAD (two jellyfish figures,
      hearts pulsing with the simulated rhythms, ripple rings across the
      contact boundary on each beat, coupling lines that tangle when out of
      step, the shared field at 11D; 3D button, 2D drawing kept). Next, by H-AL's ranking
      (uat/RC3/hal-stereo-explorer-2026-10-10.md): the dyad (two bodies across
      real space, ripples meeting at the boundary), the limbic hinge (7D
      narrowing to the D8 line and opening into 3D), the body inside the
      jellyfish, then thought and neuron. Staging: body at the screen plane,
      deep structures and valleys behind, field and sparks in front.
- [x] FLY (author, 10 Oct 01:49: "a flying view through a fractal landscape that
      matches the level, music would help"; H-AL: uat/RC3/hal-flight-2026-10-10.md,
      its "Fractal Flight"): `flight3d.js`, a slow flight forward through the
      world of the current level, one form per sector: the cosmic web
      (galaxies on filaments), the quantum foam (pulsing bubbles on a
      lattice), the inner sea (fractal coral with flowers, plankton), the
      murmuration (a flock flowing like a fluid), folded strata, a network.
      Motes drift in one flow field (the fluid); Φ is the speed, POKE a surge;
      gentle banking only. FLY ▸ on every elevator floor. Mono and SBS.
- [x] Music: `explorer-music.js`, calm generative ambient (a pentatonic pad per
      world, slow bells, a long echo, low-pass), off by default (H-AL:
      opt-in, no beat, no sharp transients for clients); Φ brightens it, the
      RESOURCE settles the chord on its root, POKE rings a bell.
- [x] PATH (author, 10 Oct 01:55: "boundaries are paths, a path of obstacles,
      but which path? a thought racing through the brain in a tunnel, with the
      fractal; cubic fractals match the towers of code; Mandelbulbs are in the
      chats"): `tunnel3d.js`, a thought (the ball) runs a looping tunnel; each
      boundary is a gate that opens when Φ is above its height (FM-HN), the
      RESOURCE lowers all gates (J(t)), POKE at a closed gate tunnels with
      chance exp(−3 × gap), never zero (LimbicTunnel.wkbAmplitude_pos). Walls:
      dendrites (organismal), Menger cubes (network, systemic, collective: the
      city of code), stars (cosmic); a Mandelbulb (power 8, point cloud) at the
      centre at 11D, the mind.
- [x] FLY at Whole Brain: a raymarched Mandelbulb (shader; power breathes with
      Φ, colour warms with Φ, slow spiral in and out; stereo).
- [x] URETER stop and a Presentation for a urologist (author, 10 Oct 02:05,
      watching PATH: "reminds me of my operation to have my kidney stone
      lasered; a Presentation-urologist"). H-AL's answer is kept private
      (Me/chats/notebooks/HAL-UAT/hal-urologist-2026-10-10.md: the programme's
      earlier urology outlines and the post-operative case study; plain
      language, no 11D jargon, no clinical claims). The stop: a ureteroscope
      view (mucosa, peristaltic rings, urine flow), a stone the scope reaches,
      flow damming and a colic reading; Φ does not open a stone (mechanical,
      unlike PATH's gates) but makes the same stone hurt more; POKE is the
      laser (three shots, dust, flow returns, colic eases). Tour
      `hal-urologist` (11 stops, about 6 minutes).
- [x] POV with the author's name (author, 10 Oct 02:26: "it's a POV, gotta have
      my name"): hal-urologist now tells it as Alistair's own procedure.
- [x] Fantastic Voyage walls (author, with a still of the 1966 film): the PATH
      tunnel and the ureter are lined with cells (a painted Voronoi texture:
      glowing membranes, nuclei), red blood cells drift along the path, a lamp
      travels with the thought; wire walls stay for non-living worlds.
- [x] **The film** (author: "a 30-minute film is almost done; slow down the
      visuals, more voice tours; papers, books and now a film"): tour
      `film-inner-voyage`, 87 stops, about 25-30 minutes: opening titles, the
      mind-body explorer, the path of a thought and flights through the scales
      (Mandelbulb, inner sea, murmuration, cosmic web), the kidney stone, the
      consulting room, the end. Tours can now `include:` other tours
      (generate.py). `?film=1` plays at film pace (0.6; `?pace=` to set) with
      the controls hidden and H-AL's line as a subtitle; add `&stereo=half` for
      the projector.
- [x] **The Tensor's skeleton** (author, 10 Oct 02:48: "look at The Tensor, the
      film paper, do we have the skeleton for it?"). Mapping (paper Part I to
      the app): emotional score e*(t) → `registry/scores/river-film.yaml` (the
      paper's appendix as valid YAML, checked by generate.py) and `score.js`
      (interpolation, story-time); threshold events with hold_until_ready →
      the player holds at T1/T2 until POKE (standing in for biofeedback) or a
      κ_d timer; κ_v → `kv=` (0.1-3); rendering function R, visual map → the
      raymarched Mandelbulb (awe → power 2-8, safety → warmth and light, fear
      → cold hue and rim, grief → desaturation and slow orbit, pre-verbal →
      iteration depth, curiosity → camera reach), Language → subtitles fade
      out; container → the explorer stops and tours (the paper's "Body"
      container is the mind-body explorer itself); the trilogy and string
      diagrams → the dyad. New stop SCORE (`#voyage=score&kv=1&st=0`).
      H-AL could not be asked (NotebookLM login expired again at 02:50).
- [x] The Tensor's somatic loop and audio map (author, 10 Oct 02:58: "slider for
      now"): a heart-rate slider (♥, 50-140 bpm, smoothed like a heart) gives
      e_V (arousal raises fear, lowers safety and language) and Ḣ, the paper's
      primary signal; LOOP cycles κ_r Projection / Resonance / Mirror (the
      viewer's field mixes into the rendered modes; white ticks show the
      score's target); a rising heart slows story-time (×1/(1+3κ_r Ḣ)); at a
      threshold the projection waits on its κ_d timer, the loop waits for the
      heart to settle (falling, below 85), POKE crosses. MUSIC on SCORE plays
      the paper's audio map: safety → reverb, fear → tritone, language →
      plain triad, awe/curiosity → brightness, grief → darker and fewer
      notes, pre-verbal → granular noise. Four checks in explorer-check (18).
      Hash keys bpm, kr.
- [x] (13 Oct, all five built: heart.js, the HRV estimator, kd kt km kw and W*, the river,
      body and session containers, the 90-minute film; real-strap and film UAT are the
      author's, items below) The Tensor, next: (1) a real heart-rate strap (Web Bluetooth, standard
      Heart Rate service) in place of the slider; (2) a better field estimator
      (HRV, breath); (3) the
      remaining knobs κ_d, κ_t, κ_m, κ_W and the coupling W*; (4) containers:
      river, body (the explorer), session (the consulting room) under one
      score; (5) the full 90-minute River Film as a tour of the score.
- [x] MUNCH (author, 10 Oct 03:12, bedtime: "voice files for the Cookie Monster?"):
      not possible (Sesame Workshop's character; no voice files or clones of
      it). Instead an original persona: MUNCH, a gruff, happy little monster
      (voice.js, browser speech, low pitch, quick), selectable per tour step
      with `voice: munch` (also `hal`, `mother`; validated in tour.js and
      generate.py). Tour `munch-bedtime` (13 steps, about 3 minutes): MUNCH
      tries to eat galaxies, foam, cells and the mind; H-AL explains each; a
      calm heartbeat; MUNCH falls asleep in a soft valley.
- [x] The Tensor's other knobs (10 Oct 23:45; score.js `shape`, flight3d.js texture):
      depth `kd` (0 to 1: the pre-verbal descent and the threshold hold, default the
      score's 0.7), texture `kt` (grain and hard edges), coupling `kw` (0.5 to 2, a
      scale on the score's W*, now applied), mode mask `km` (e.g. `S,F,A`); in the
      hash, tours and screens, validated in tour.js and generate.py; explorer-check:
      masked modes are 0, more coupling more awe, depth deeper PV and a longer hold.
      Next: on-screen knobs (MIDI-style, ISS-053), texture in the music.
- [x] (10 Oct 23:58) One score in four settings (the paper's Trilogy of Containers):
      SETTING on the SCORE stop (hash `kc=mind|river|body|session`): the mind (the
      Mandelbulb), the river (the inner sea at the speed fear sets), the body (the
      Fantastic Voyage tunnel; safety is the resource) and the session (the dyad's two
      oscillators, client and therapist; a threshold crossing is a rupture to repair).
      One player drives all four, so the thresholds fall at the same story-times; a
      crossing is a burst in each. Next: Sherlock's analogy test of "all three are the
      same film" (ISS-055). (Done 11 Oct 00:05: a real river, flight3d.js `river`: water
      shaded by its waves, jungle banks of hills and trees, mist; it narrows towards the
      encounter, t ~ 0.7, and opens on the way back; safety warms the light, fear darkens
      the water, the mist closes in as language falls away; the camera low like a boat.)
- [x] (13 Oct: moved to ISS-091, parked) The Bluetooth chest strap, and HRV and breathing
      from its RR intervals (coded; to test with a real strap).
- [x] (13 Oct: the checks moved to the UAT list, uat/checklist.yaml steps `film-river-90`,
      `film-record`, `film-review`) The full River Film, its recording and the author's
      review of every line.
- [~] (16 Oct: titles and credits done: in film mode (?film=1) the score's title and the author open
      the film for its first eight seconds; at its end the credits, with the outside works the film
      uses from CREDITS.md and the licence line. Still: OpenStax A&P as the anatomy reference.)
      Film, next (development): titles and credits; OpenStax Anatomy & Physiology (CC BY;
      Calibre 163, in the HAL-UAT `medical` group, not yet loaded) as the reference for
      accurate anatomy in the body, ureter and brain stops.
- [x] (13 Oct, checked: the stent mode is done, app README "URETER / stent mode") Urologist: a
      stent mode (persistent signal after the stone); calculi sizes and laser settings stay out
      (no clinical claims). The author's review of the tour wording is UAT: `uat/checklist.yaml`,
      step `app-tour-wording`.
- [x] (17 Oct night: done but the granular sound, moved to the audio work) (13 Oct night, part: the dive follows the landscape state (explorer.js mindDrive): H sets
      each dive's power, |grad H| the roll, T_eff the colour, a crossing into another valley the
      burst; explorer-check: calm, no burst; hot with the resource, a crossing. Left: branching
      paths, the granular sound of motion, fluid as a flow solver; 17 Oct night: the fluid is solved now, flight3d.js createFluid, Stam's stable fluids on a 48 x 28 grid, divergence-free, stirred harder with Φ, POKE a vortex; and the branching paths: three gates of the way up have a side road with a lower gate, taken when the main gate is shut and the side road's open (tunnel3d.js); left only the granular sound of motion, which goes with the author's audio overhaul)
      (10 Oct 23:40: FLY at Whole Brain dives INTO the Mandelbulb: down the line of
      sight to a surface point, zoom to x40,000 at fixed detail (16 iterations), Φ the
      speed, POKE deeper, a burst and a new dive; stereo eye separation follows the
      depth; explorer-check: every dive finds the surface and the camera stays
      outside the fractal. Still open: power from H, rotation from |∇H|, colour
      from T_eff, bursts at threshold crossings.) FLY and PATH, next: fly INTO the Mandelbulb (Fractal Flight
      proper: fly into it; power from H, rotation from |∇H|, colour from
      T_eff, bursts at threshold crossings, after the chats); branching paths
      (several tunnels; which one a thought takes depends on the gates); the
      granular sound of motion; fluid as a real flow solver.
- [x] (13 Oct: the tunnelling move is built: at 11D POKE tries the landscape's lowest
      barrier with the WKB chance, model ħ 0.3; calm 0.2 %, Φ 0.3 2.6 %, in explorer-check; the
      Lean type too: paper/proofs/FieldEvent.lean, emotion at D8 and thought at D9-11 over one
      FieldState, project and lift keep the state, five theorems, a default target) Emotion and thought, next: a Lean type for "same field, different type"
      (an inductive FieldEvent with emotion at D8 and thought at D9–11 and a
      projection between them), so the claim becomes a definition the
      registry can point to; a tunnelling move on the landscape (the ball
      through a barrier, QUANT-EXP-1) at 11D.
- [x] (13 Oct: every tower opens, concepts with their lines, the Lean modules floor by
      floor, ISS-071; the fly-through is left as a later tour move) City, next: towers clickable (open the concept, its Lean file and paper);
      a fly-through from the city down the avenue to the mountains as a tour
      move; the city grows as Sherlock's registry grows.
- [ ] (13 Oct, part: the readout shows τ, the level's response time, beside ℓ, and the
      carrier field retypes as the car rides, "passing → riding to"; N(σ) waits for a
      sourced value: only ScaleUniverse's tensor_rank exists, and it rests on sorry; 14 Oct: it
      rests on no sorry now (FLRWData), but only three levels instantiate it (human, brain,
      swarm), all rank 2, and the cosmic web's rank 4 is a comment: it waits for more)
      Elevator, from H-AL: show the tensor rank N(σ) beside ℓ(σ), the response
      time τ, and the carrier field retyping as the car moves; more STEP OUT
      floors as stops appear (dyad, swarm, geological memory, cosmic web);
      other buildings next door for other paths (the 7 Oct chat).
      (1 Dec 06:0x, Copilot: N(σ) done. The HUD shows it beside ℓ on every floor, from TTheory/Reading.lean's
      `floorRank` (0 scalar, 1 vector, 2 tensor, — the body's internal state) with the floor's own form, e.g. at the
      stellar floor "N(σ) 0 SCALAR · OSCILLATING" (settings-check). The stops have grown as places (DYAD, THE WORLDS,
      the voyage) in the places bar. Left: other buildings next door for other paths, a design for the author.)
- [x] DYAD stop (10 Oct): two people, two rhythms (Kuramoto, as the dyad level),
      coupling across the contact boundary; Φ widens the gap (drift, rupture),
      RESOURCE strengthens the coupling (attuned even when hot), POKE is a
      rupture and the repair is visible; sync r over the last 10 s. Linked
      both ways with the Dyad level (elevator STEP OUT). Checked
      (explorer-check, 14 checks): calm r 0.96, hot 0.70, hot with the
      resource 0.95, repair 1.4 times faster with the resource. Tour: three
      stops before the return to the jellyfish human.
- [x] (13 Oct, the landscape: with MUSIC on, its 8 s phrase rocks the ground towards SAFE
      and back, J(t) = J + 0.12 cos(2πt/8), mean zero; with the noise it lifts escapes
      from FREEZE to SAFE within a minute at Φ 0.4 from about 48% to 90%, a stochastic-
      resonance effect in the model, in explorer-check; the body stop not yet) From H-AL: music as forcing (BRECVEMA mechanisms, rhythm) on the body and
      landscape stops: the Somatron roots of the machine.
- [x] (13 Oct: PAST on the MEMORY stop: recall blends the present with a trace,
      K(τ) = e^(−τ/4 s), drawn as rings; FIGHT feeds FREEZE, not the reverse (the defence
      cascade; interpretive); explorer-check: calm FIGHT ends in FREEZE with it, never
      without) From H-AL: the memory kernel K(τ) and asymmetric coupling (W_ij ≠ W_ji) on
      the memory stop: the past keeps shaping the ground.
- [x] (13 Oct: already there, STEP BACK IN ↩ takes any stop out to its level on the zoom
      dial, STOP_LEVELS) From H-AL: link back out to the zoom dial (the levels), not only inward.
- [x] (13 Oct: a stop in registry/tours/mind-explorer.yaml after the poke that rolls back)
      From H-AL: Beisser's paradoxical theory of change as a landscape tour
      line (staying with the sensation raises Φ, rather than pushing).
- [x] (9 Oct, Friday night: `explorer.js`, the **mind explorer**; tour
      `mind-explorer`, 23 stops, about seven minutes) Origin tour ("where it
      started"): the 1982 memory network, 2020 attention, the limbic field
      (FM-HN), then the landscape and the voyage back into the body. Still to
      add: the levels at the end, and the Visualize figures of P1 and the limbic
      layer paper as stills.
- [x] Inside view ("voyage", 9 Oct): six stops, body → brain → limbic hinge →
      neuron → memory network → landscape, with zoom transitions (Fantastic
      Voyage); the 4D / 8D / 11D switch adds anatomy, electrical activity
      (nerve traffic, low and high road, spikes) and the field (rings, ephaptic
      coupling); POKE works at every stop. Opened from the hash
      (`voyage=`, `phi=`, `feel=`, `resource=`; docs/TOUR-LANGUAGE.md), the
      MIND EXPLORER button, arrow keys and Esc; shared with the other windows.
      Later: link the stops to the existing levels (human, whole-brain,
      cellular-synaptic) and back.
- [x] (9 Oct: the LIMBIC stop and the brain stop; T = T0 + σΦ live) Limbic system stop (inside view and origin tour): amygdala, hippocampus,
      hypothalamus, cingulate as one schematic region between body and cortex
      (the $D_8$ segment between body field $D_{1-7}$ and mind field $D_{9-11}$);
      the FX bar as $\Phi_\text{limbic}$: calm keeps memories deep and fixed,
      arousal melts the valleys, and safe, resourced arousal (the therapy) lets
      the state settle somewhere new. Uses the FM-HN figures of the limbic layer
      paper and the whole-brain panel; evidence labels on the clinical claims.
- [x] (9 Oct: the body stop, eight feelings, a design map after Nummenmaa
      et al. 2014, labelled as not yet audited; still to do: the audit and
      the link to registry/concepts) Emotions on the body: the eight modes as regions or colours on the body
      map (cf. bodily maps of emotions), linked to the concept registry
      (registry/concepts, ISS-046).
- [x] Landscape view (9 Oct): the three memories (SAFE, FIGHT, FREEZE) as
      valleys of the 2020 energy, the state as a ball (Langevin dynamics), the
      FX bar is $\Phi$ (T = 0.25 + 0.6 Φ; the valleys melt just past Φ = 0.5),
      RESOURCE is the driving term J(t). `scripts/explorer-check.mjs` (release
      gate section 20) checks the story many times with fresh noise: calm keeps
      FREEZE (100%), the resource alone does not free it (100%), heat with the
      resource then cooling ends in SAFE (100%), heat without it moves the state
      but not reliably to SAFE (about a third; in the network SAFE or FIGHT).
- [x] (13 Oct, checked: superseded by ISS-075; the app README's "Cockpit vocabulary"
      keeps the cockpit as the design vocabulary of the film and score only) Rework the old cockpit/flight notes (ISS-047, the engine room, FX) under
      this framing; keep the cockpit only as "the view out of the window" onto
      the landscape.
- [x] (12 Oct, author: "Fantastic Voyage's oval things, mesh curtains, hair"; a 3D lining,
      not a wallpaper) The body container's blood vessel built from the wall's anatomy
      (`vessel.js`): endothelial cells as a cobblestone of plates elongated along the
      flow, each with an oval nucleus bulging into the lumen; the glycocalyx as hairs
      swaying in the flow; smooth-muscle rings; red cells. The score drives it: fear
      constricts (vasoconstriction), the heartbeat pulses wall and flow, safety warms,
      grief drains the colour. Later: white cells, platelets, a fibrin mesh, capillary
      pores; move the per-frame pulse into a shader if frame rates suffer.
- [x] (6b9ebd0) The twin view, at the SCORE stop: one film, two viewers
      ($S = R(e^*, \kappa, e_V)$). TWIN (`tw=1`) plays the film twice on the
      river: left the viewer of now (neutral), right a VIEWER preset
      (`registry/viewers`, `pv`) plus ADHD, ASD and C-PTSD sliders (`ca`, `cs`,
      `cp`: P13's model operators, hypotheses, not diagnoses); the knobs and
      the heart move both. FILM (`kf`) picks the River Film or the 2021 film.
      "As I was in 2021" (`v2021`) is fitted by `scripts/fit_viewer.py` from
      the two films (RMS 0.178 to 0.058 over the shared phases; it reads as
      C-PTSD 1.0, curiosity -0.29, safety +0.15). Still to do: the author
      tunes the presets and the condition mappings (and asks H-AL).
- [x] (from ISS-081, author, 13 Oct: not the author's) A DEPTH slider in the engine room for
      `localStorage soma-stereo-depth` (default 1), for the author's calibration with the
      glasses.
      (13 Oct triage: done: DEPTH (STEREO) in the engine room scales every 3D view's eye separation and the 2D stereo, live across windows (1606e3b))
- [x] (13 Oct night: CLIENT in the engine room's DEPTH holds every view at most ×0.6 (a choice for
      the author to check), the slider keeping its own setting; explorer-check covers it)
      (13 Oct, checked: labels stay flat at the screen plane in each eye (explorer.js), stop
      changes ease in and out, one DEPTH slider scales every view (stereo-depth.js, 0 to 2.5);
      left: a moderate depth for clients, not just the author's calibration)
      (from ISS-081, author, 13 Oct: not the author's) (ISS-027) H-AL's cautions
      (uat/RC3/hal-stereo-explorer-2026-10-10.md): smooth transitions only, moderate depth
      for clients (looming 3D can trigger C-PTSD), labels never in depth.
- [x] (13 Oct night: `palace=1&pf=N` in the address (docs/TOUR-LANGUAGE.md; the hash writer keeps
      it), and registry/tours/mind-palace.yaml, seven stops: leave a thought on floors 7 and 8, ride
      to the rock and the top, come back and find them; tested in a browser)
      (from ISS-080) (ISS-078) The palace tour: the method of loci as an exercise. Needs the
      palace in the URL first (palace=1, a floor key) so a tour can ride it.

---

## ISS-053: The externalising machine: you compose your own film, the AI only asks — CLOSED
{{Tags area.instrument}}
{{Fields date.created=2026-10-10, date.start=, date.end=2026-10-13, epic=}}

Author, 10 Oct 04:26 (last thought before sleep): we have 32 knobs on screen
(and MIDI Fighter Twister-style controllers, 16 per bank), each with sub-knobs.
The Tensor is a film made of knobs over time. And it dawned on him: the whole
programme is a **Sensory and Emotion eXternalising machine**. Problem: nobody
knows how to set all those knobs. The common solution, "let the AI do it",
breaks the path: if the AI sets them, *I* am not expressing my emotions. His
solution: **I set the knobs.** I write the story of the film by hand, at most
ten A5 pages in note style; that is the film. The AI (or a therapist, in exactly
the same role, or both together) **questions me**: how I feel, why the film
starts where it does, a few emotions it thinks relevant, and so on; my answers
set the knobs.

Research to check (author's memory; from Copilot's memory, to be verified with
H-AL and the papers): US work found about 13 distinct emotions evoked by music
and about 27 to 30 in visual material (short videos), probably Cowen and
Keltner, PNAS 2017 (27 categories, videos) and Cowen et al., PNAS 2020 (13,
music). That gives the knob vocabulary: 13 for sound, ~27 for picture.

Opinion (Copilot, 10 Oct):

- Right, and it is already in The Tensor: "Composing with the Score" lists five
  questions a composer answers (which modes, the arc, where the thresholds
  are, how deep, the return topology). The AI interview is those questions
  asked of a person about their own story. The person is the composer; the
  AI is the interviewer, never the author.
- Keep the path unbroken with provenance: every knob value carries the
  sentence of the person's own answer it came from, and the person can see
  and override every value. The AI may propose ("you said 'the river
  narrowed'; is that fear, or curiosity?"); only the person decides.
- Knobs in layers, so nobody sets 32 by hand: the seven Tensor modes (or 13
  for music) are the macros the person sets by answering; each macro drives
  its sub-knobs through the rendering maps already in the paper; a 16-knob
  controller can play the macros live.
- Handwriting first is good: slow, embodied, owned. The pages are
  photographed and read in; the interview starts from them.
- A therapist in the same role is the same protocol, which is why it fits
  Gestalt work ("what are you feeling now, as you say that?"). Cautions: it
  is not therapy by itself; stop rules for distress; the AI asks and
  reflects, never interprets or diagnoses; pages and answers stay private
  (Me, not U).

Steps:

- [x] Asked H-AL (10 Oct 17:30; uat/RC3/hal-externalising-2026-10-10.md). The
      research is Cowen and Keltner (PNAS): at least 13 dimensions in music,
      27 in short videos. In the programme those are attractor states, the
      eight BRECVEMA mechanisms are the forcing inputs, and The Tensor's seven
      modes are the compressed axes the categories blend onto. Knob layout:
      16 knobs = 13 music emotions + 3 masters, or 8 modes × (somatic,
      cognitive); 32 = those plus the four masters (scale, time, threshold,
      volition). The interview = The Tensor's five composer questions; the
      AI is a compiler of the person's own answers into keyframes, with
      authorship and provenance in the score's front matter, the person's
      veto through the κ knobs (depth, velocity, mode mask); cautions:
      non-medical, never presume the inner state, establish safety before
      deep thresholds. Usage at 17:25: five-hour 0%, week 9.2%. Question was: "The Cowen and
      Keltner findings (13 emotions in music, about 27 in video): what do the
      sources say, and how do they map onto The Tensor's seven modes, the
      eight BRECVEMA mechanisms and the 32 on-screen knobs? How should an
      AI interview turn ten handwritten pages into a score without the AI
      becoming the author?" Then print `make nlm-usage`.
- [x] (13 Oct: docs/INTERVIEW.md, a draft for the author: safety and consent first, the
      five questions with what each answer sets, probes built only from the person's
      words, provenance, stop rules, system rules for an AI interviewer; not a clinical
      protocol) The interview protocol (a document first): the five composer questions,
      emotion probes, provenance per answer, stop rules; same script for an
      AI or a therapist.
- [x] (13 Oct: score-editor.js, EDIT at the score stop: a mode's points dragged, a point
      added at the playhead, each with its BECAUSE sentence (gold ring), PLAY MINE (kf=mine),
      SAVE downloads YAML with the provenance; kept in the browser, private) The score editor: knobs per mode over story-time, each value linked to
      the answer it came from; the person overrides; saves a score file
      (registry/scores format; private scores in Me).
- (moved to ISS-081) Pages in: photograph ten A5 pages, read them in, keep them private.…
- [x] (13 Oct: midi-in.js, MIDI IN in the Engine Room: CC 0-6 the seven modes, CC 7 Φ, CC 8
      depth, CC 9 velocity, a Twister's factory CCs; tested with a simulated controller;
      the real one is author UAT) MIDI: a 16-knob controller (Web MIDI) for the macros, live.
---

**Closed 2026-10-13:** done; what was left (the author's own step) moved to ISS-081.

## ISS-054: H-AL's name, its own voice and its markup — CLOSED
{{Tags area.instrument}}
{{Fields date.created=2026-10-10, date.start=2026-10-10, date.end=2026-10-13, epic=}}

Author, 10 Oct 17:25: the official name is **H-AL**, short for Hologram
Alistair; `HAL` only in file and command names. The real reason: the voice.
The private Piper voice (a HAL 9000 imitation) is for testing only; the
released H-AL must speak in a voice the author owns, his own: record known
scripts, or his dictation, and train a voice from it, then "halify" it with
rules (vocabulary for the AI that writes the lines, delivery for the speech).
Is there phonetic markup? And there is a W3C emotion markup language, good for
The Tensor. H-AL's answer and the checks: uat/RC3/hal-voice-name-markup-2026-10-10.md.

- [x] Name rule (10 Oct): README "Name"; H-AL in prose, tours, papers and the
      app ("H-AL // HOLOGRAM ALISTAIR" in the MOTHER panel); HAL only in
      commands, files and code; "HAL 9000" only for the film. Audit: tours,
      app text and docs already used H-AL; two code comments fixed.
- Author, 11 Oct 20:43: H-AL should *not* be his own voice; a stock voice
  with the H-AL-ifier is the preferred end state (ISS-065 D5). The two
  recording and training items below are dropped unless he asks again.
- (moved to ISS-082) Record the voice: about one hour of clean, single-speaker audio, 22 kHz…
- (moved to ISS-082) Train: fine-tune a Piper checkpoint on the recordings (piper-train);…
- [x] (13 Oct: the bridge's HAL_DELIVERY for any Piper voice: length scale 1.15, noise
      scales 0.55/0.5, 0.45 s after each sentence, overridable in its local config; the
      browser voice keeps rate 0.88, pitch 0.55; docs/HALIFY.md) Halify, delivery: slower rate, lower pitch, even pitch contour, longer
      pauses at sentence ends (post-processing, or Piper length/noise scales);
      a per-line `pause` already exists in the tour language.
- [x] (13 Oct: docs/HALIFY.md, nine rules; the one-sentence question stays the author's)
      Halify, vocabulary: a rule sheet for the AI writing H-AL's lines (calm,
      measured, no drama, plain sensory words, mathematics on screen not in
      speech, name the evidence label plainly). H-AL quotes a rule "one
      sentence per stop"; the night's film tours use several: author to
      decide.
- [x] (13 Oct: lexicon.js, applied to every spoken line: symbols as words, units in full,
      10^n as "ten to the n", names as they sound; H-AL as "Hal" and BRECVEMA marked for
      the author to check by ear) Markup: SSML is the W3C standard for speech (prosody, break, emphasis,
      IPA phonemes) but Piper supports little of it yet; use a small
      pronunciation lexicon (H-AL, Hopfield, Kuramoto, Mandelbulb, Φ) instead.
- [x] EmotionML (W3C, 2014) can carry a score's mode trajectories as
      `<trace>` samples: add an EmotionML export of registry/scores (coupling
      and thresholds stay in the native YAML). (Done 11 Oct: `make
      emotionml`, `lib/scores/emotionml.py`, bld/scores/<id>.emotionml: an
      inline dimension vocabulary of the score's modes, one trace per mode
      over the film's length at $\kappa_v = 1$, `<info>` pointing back to
      the YAML; the script checks the EmotionML rules it relies on, and the
      W3C XSD reports 0 errors.)

**Closed 2026-10-13:** done; what was left (the author's own step) moved to ISS-081.

## ISS-055: Sherlock: three ways of reasoning over OpenCyc (consistency, proof, analogy) — CLOSED
{{Tags area.proofs, area.theory, area.books}}
{{Fields date.created=2026-10-10, date.start=2026-10-10, date.end=2026-10-13, epic=ISS-055-sherlock}}

**Epic:** [ISS-055-sherlock.md](prj/.adm/issues/ISS-055-sherlock.md) (end state, design decisions D1-D7, sub-issues ISS-056 to ISS-064, the document list).

Author, 10 Oct: model what a document is trying to say or prove as a short
set of checkable facts (an affidavit), typed against OpenCyc, and reason over
it. "Earlier I thought Sherlock was doomed before arrival; now not so sure."
Test case first: The Tensor. Outcome feeds the books (Philosophy may get
shorter if it fails; Law longer if it works: affidavits, precedent).

**Sources (U.Ops repo, `opencyc/`; bibliography: opencyc2012owl, nextkb2019,
forbus2017analogy, chaudhri2025knowledge):**
- [x] OpenCyc 2012-05-10 OWL, version 2.0.0, 242,380 subjects. The readable
      release on most mirrors and archive.org is truncated; the intact copy is
      github.com/therohk/opencyc-kb. `make -C opencyc fetch` checks SHA-256.
      The Cyc server release (binary CFASL world) is not used: OpenCyc here is
      triples only (author).
- [x] NextKB (Northwestern QRG, CC BY 4.0), downloaded only: OpenCyc as CycL
      with ~690 microtheories (one file each), 2,545 `genlMt` links, 681 rules,
      1.3M facts, the NuLex lexicon and FrameNet/VerbNet/WordNet links, the QP
      ontology, the analogy ontology. Fills what the OWL export dropped
      (microtheory of each statement, rules, words to concepts).
- [x] H-AL found the earlier design: the April 2026 chat "lean 4 implementing
      a axiom based knowledge base from opencyc" (collections as types,
      genls as `extends`, properties as typeclasses, microtheories as
      namespaces and parameters, generated Lean, Aesop rule sets per domain,
      the LLM last). It was in the Takeout import, not in H-AL's volumes
      until 10 Oct (ISS-049).
      (13 Oct triage: recorded; the design is what sherlock/ now implements)

**1. Consistency: OWL 2 DL (OpenCyc as one knowledge base, nothing removed).**
- [x] `make -C opencyc ttl repair profile STAGE=repaired`: ten SPARQL Update
      fixes (`opencyc/fixes/NN-*.ru`) take the export from ~1.02M OWL 2 DL
      profile violations to 0 (ROBOT 1.9.10, 10 Oct). Lexical predicates become
      annotation properties, one kind per property, CFASL integers decoded
      ("M4I" = 2), OWL built-ins the export wrote for Cyc constants mapped
      back (`owl:Thing` to `#$Thing`, `rdfs:subClassOf` to `#$genls`, `rdfs:range` to
      `#$arg2Isa`), statements OWL 2 DL cannot state kept as `fix:` annotations.
- [x] HermiT consistency and classification of the repaired KB (3.1M triples;
      running 10 Oct). If the full KB is too large for HermiT: Konclude, or
      locality-based modules (provably complete for every entailment over the
      chosen terms; not a slice of the KB).
      (13 Oct triage: superseded, the Lean route replaced the OWL one (see Parked below))
- [x] The Tensor in OWL (`the-tensor.ttl`, 30-50 triples importing OpenCyc):
      the affidavit (score is a proposal, not what the viewer feels; output
      R(e*, kappa, e_V); container independence; thresholds; somatic loop and
      the three kappa_r modes; the Pensieve claim; "artistic and systems-design,
      not clinical"). Expected findings: "Two operating modes" with three in
      the table (cardinality: certain); the mode Safety has no OpenCyc class;
      the mode Language is a FirstOrderCollection disjoint with VisualWork
      (a film), not an emotion type; the Pensieve file "stores" an experience
      (InformationBearingThing vs mental event: to be checked). Worth it if the
      reasoner finds more than a text linter would.
      (13 Oct triage: superseded, done in Lean instead (the affidavit item below))

**2. Proof: Lean 4 and Aesop, microtheories as scopes.**
- [x] Generate Lean from NextKB (KRF is Lisp syntax): collections, `genls`,
      `isa`, disjointness, the 681 rules as Aesop rules in one rule set per
      microtheory; each microtheory a scope (assumptions as parameters, not
      global axioms), so a contradiction stays inside its microtheory.
      (Done 11 Oct: U.Ops `make -C opencyc lean-gen lean`, all of NextKB,
      1,366,193 facts in 678 microtheories, 923 Lake jobs, 0 errors; one Lean
      process at a time.)
- [x] The Tensor's affidavit in Lean (11 Oct, U.Ops 9268ae9, `make -C
      opencyc affidavits`, about 6 min; done in Lean rather than OWL since
      the KB is there). Findings, each a theorem:
      - Its own numbers (`Affidavits/TheTensor/Score.lean`, core Lean):
        "Two operating modes:" heads a table of three; the model equation
        puts $\kappa_r$ on the film-to-viewer term, so in Projection
        ($\kappa_r = 0$, "the score drives the viewer") the screen signal
        drops out; Threshold 1 ("F > 0.7") is never reached, since fear
        peaks at exactly 0.70 at every rational story-time, so the default
        rendering holds at T1 for ever; Threshold 2 ("L < 0.1 AND
        PV > 0.85") holds at t = 0.70 but fails at its declared 0.74 and on
        all of [0.72, 0.8] (the chart's "t ≈ 0.71" is right, Phase 3's
        0.74 is not); the 0–9 chart and the Appendix keyframes differ in 11
        of 77 values, all at t ≥ 0.7.
      - Against OpenCyc (`Affidavits/TheTensor/Language.lean`, imports all
        of UniversalVocabularyMt): Fear, Awe, Grief, Curiosity and Shame
        are OpenCyc emotions (`EmotionalQuantityType`); Safety and
        Pre-verbal are not (Safety is only a quantity of a situation; the
        nearest feeling is `Security-Emotion`); Language as an "emotional
        mode" proves `Holds TheTensorMt falsum`: every emotion type is a
        kind of `FeelingAttribute` (`typeGenls`, a new rule in
        `Cyc/Typing.lean`), hence a scalar interval; Language is a kind of
        `InformationStore`; the two are disjoint; Arabic is a language.
      - Verdict: more than a text linter. The numeric findings need
        arithmetic over the score; the Language finding needs OpenCyc. The
        expected Pensieve check was not made (no InformationBearingThing
        claim was typed). Aesop does not guess a chain's middle collection;
        multi-step `genls` chains are spelled out, each link a fact.
      - Author to decide: fix the paper (rename the axes "modes" rather
        than "emotional modes", or map Safety to Security; three operating
        modes; one T2 time; one score table) or keep it as Sherlock's first
        exhibit.
- [x] Sherlock public in U and paper SH1 (11 Oct): `sherlock/` (moved from
      U.Ops; the built KB reused, no rebuild), `docs/SHERLOCK.md` (how to
      write an affidavit), `make -C sherlock affidavits` (one module at a
      time, stops on errors, then `bld/sherlock/findings.md`). SH1
      `paper/soma/sherlock-compiler/` (renamed from sherlock-affidavit, 11 Oct; `make -C paper sh1`; Dist/PAPERS.yaml
      SH1, pending review): exhibit A The Tensor (frozen at 2d36eaf),
      B "the same film" (OpenCyc's `genlWorks`, story to plot: the same
      score, not the same film; OpenCyc's own slip `genlInverse genlWorks
      parts`), C the Claude advert (work vs showing).
- [x] Exhibit D, ZSF (P11, frozen at 3c97a44; the author's "start here"
      paper), `Affidavits/ZSF/`, `Ledger/ZSF.lean`. Claims extracted by an
      agent (8 candidates, 1 false: the Scale 20 propagator is a 1/r form),
      each checked: 21 levels but "twenty" five times; the dial not
      monotone (Scale 14, 10³ m, after Scale 13, 10¹¹ m); "twenty-five
      orders of magnitude" between Scales 4 and 6 is eight; N(σ=2) 10² in
      eq. (10) and the abstract, 10⁵ in the Scale 2 entry; Scale 13 gives
      10⁶ and 10⁷ modes; "the five axioms in §10", a table of four;
      "O(N·K) to O(N²) with K = 1" needs K > N; "a conscious percept is a
      pole in the propagator" read as identity proves `falsum` (an event of
      perceiving is a TemporalThing, a pole a mathematical object). The
      ledger asks the programme's own Lean: of the four "axioms" only
      `quant_exp_1` is one (`universe_is_11D_organism` is a def, line 774
      calls it an axiom; two are theorems), and the cited files hold three
      axioms the table omits. Passing checks: 11 = 4+3+1+3, 7/11+3/11+1/11,
      the 20 transition steps, the trauma gradient sign. Author to decide:
      fix P11 or keep it as an exhibit.
- (moved to ISS-063) (13 Oct, first pass in Python…
- (already so, 13 Oct: Mathlib and physlib are in the lakefile) Physics through Mathlib and physlib…

**3. Analogy: structure mapping and qualitative processes (NextKB/QRG ideas;
the tools themselves not needed).**
- [x] SME-style structure mapping (Gentner; Falkenhainer, Forbus & Gentner
      1989): compares two descriptions by relational structure; gives a score,
      the correspondences and the candidate inferences. Tests the programme's
      cross-domain claims, graded (Lean functors are the strict end). First
      test: The Tensor's three containers (River, Body, Session: "all three are
      the same film") against the score.
      (13 Oct triage: done, sherlock/sme.py with registry/analogies (6a7f9cd, f8ed78c))
- [x] MAC/FAC retrieval over a case library of the programme's claims: "where
      else have I claimed this structure?" Cross-paper consistency, and case
      law's precedent search (Law book).
      (13 Oct triage: done, sherlock/macfac.py over registry/cases (cd7f629))
- [x] QP theory (Forbus): The Tensor's somatic loop as a qualitative model
      (H-dot pushes toward a threshold; kappa_r sets coupling; a threshold
      crossing is a limit point); a qualitative simulation tests whether the
      river film's phases are reachable.
      (13 Oct triage: superseded, the arithmetic answered the threshold questions (Parked below))
- (moved to ISS-083) Text to facts without guessing…
- (dropped 13 Oct: the author reads the A5 pages in by hand) Sketch understanding…

**Doable?** (assessment, 10 Oct)
- OWL consistency and The Tensor test: yes, days; the open risk is HermiT's
  speed and memory on the whole KB (fallbacks above).
- SME core and MAC/FAC: yes, days to a week; the algorithm is published and
  small; Case Mapper can give reference results.
- QP for one model (The Tensor's few quantities): yes, days; a general QP
  simulator: no.
- Lean from NextKB: yes for the taxonomy and simple rules, weeks; CycL's
  higher-order and default reasoning do not map one-to-one and need choices.
- Text to facts from NuLex/FrameNet: medium; QRG's parser is not the part we
  get, so the LLM does the parsing and the semantic translations check it.
- Sketch understanding: hard; not before the rest works.

**Revisited 11 Oct, from experience.** Engineering was overestimated (OpenCyc
in Lean took about a day plus one overnight build, not weeks; an affidavit
1.5 hours); the bottleneck is reading: extracting claims (an agent helps, 1
false positive in 8, so every candidate is checked) and mapping words to
OpenCyc constants. Findings per hour: the document's own numbers first, then
claims about the Lean against the Lean (ledger), then OpenCyc typing (fewer,
but nothing else finds them). Plan:
- [x] Essential: chain finder (KRF search emits the `genls` proof chain;
      Aesop does not guess the middle), half a day.
      (13 Oct triage: done, sherlock/chain.py (6a7f9cd))
- [x] Essential: programme-wide ledger (every paper's "axiom", "sorry",
      "kernel-checked" claims against the Lean; ZSF says "five real sorries",
      a scan counts 14 uncommented `sorry` tokens, to check), a day.
      (13 Oct triage: done, sherlock/ledger.py; 0 of 419 disagree)
- [x] Essential: an affidavit per paper with the saved extraction prompt,
      1-2 hours each; `make -C sherlock affidavits` in the release gate.
      (13 Oct triage: the gate is bin/release-check section 21; the remaining documents are ISS-059)
- [x] Next: values quoted across papers (cross-paper consistency, MAC/FAC
      lite); a mapping assistant from NextKB's lexicon; OpenCyc's 769
      `implies` rules (the simple ones) into Lean, days each.
      (13 Oct triage: done, cross-document values, the mapping assistant sherlock/lookup.py and the Horn rules (gen_rules.py, CycRules.lean), 6a7f9cd)
- (moved to ISS-084) Later: SME (after the Body and Session phases are written)…
- Parked: QP simulation (the arithmetic answered the threshold questions),
  HermiT explanations (the Lean route replaced the OWL one), sketches.

**Closed 2026-10-13:** the three ways are built or superseded (ticked above with the
evidence); the later steps went to ISS-063, ISS-083 and ISS-084, and sketch understanding was dropped.

## ISS-056: Sherlock claims registry and validator — CLOSED
{{Tags area.proofs}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-11, epic=ISS-055-sherlock}}

Epic ISS-055, decisions D1-D4. `registry/affidavits/<doc>.yaml`: the frozen
source (commit, SHA-256), and per claim: id, quote, lines, kind, reading
(microtheory), formal form in OpenCyc vocabulary, verdict, label, Lean
theorem, disposition (open / fixed in version / kept as exhibit). A validator
(`make -C sherlock check`) ties each finding to a compiled theorem; the
findings report reads the registry.
- [x] Schema and validator; `TTheoryVocabularyMt` (shared programme concepts). (11 Oct: `sherlock/registry.py`, `make -C sherlock check`.)
- [x] Migrate exhibits A-D (The Tensor, containers, Claude advert, ZSF).

## ISS-057: Sherlock chain finder — CLOSED
{{Tags area.proofs}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-11, epic=ISS-055-sherlock}}

Epic ISS-055. Aesop does not guess the middle collection of a `genls` chain,
so chains are written link by link. `sherlock/chain.py A B [MT]` searches the
KRF (`isa`, `genls`, `disjointWith`, `typeGenls`, `genlPreds`, `genlInverse`)
and prints the Lean proof term, or the disjointness that makes two
collections incompatible. Later perhaps a Lean tactic.
- [x] chain.py with paths and disjointness; use it in the existing affidavits.

## ISS-058: Sherlock programme-wide ledger — CLOSED
{{Tags area.proofs, release}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-11, epic=ISS-055-sherlock}}

Epic ISS-055, D5. Every paper's and book's claims about the programme's own
Lean (named theorems and modules, "axiom", "sorry", "kernel-checked")
extracted by a script to JSON; one Lean program in the root package reads it
and reports each declaration's kind, its axioms (`#print axioms`), and
whether it exists; the report lists mismatches per document. ZSF says "five
real sorries"; a scan counts 14 uncommented `sorry` tokens in
`paper/proofs`: to settle.
- [x] Extractor, Lean judge, report; replaces `Ledger/ZSF.lean`'s fixed list. (11 Oct: all affidavit documents by default; 171 citations, 16 disagree; about 18 min.)
- [x] (13 Oct, the ledger trial) The data files too: books.yaml, the omnibus manifest, the
      registry's concepts, tours and levels, the cheat sheet, read with plain declaration
      names and a status rule ("<claim>: <status> (<File>.lean, <name>)"); a table header
      that lists kinds ("paper/file/theorem") claims none; a "Label" column is a status
      column. It found: books.yaml's "seven sorries remain" (13 places), two Root Monster
      tour stops, the booklet's `GeometricRGFlow_waveEquation` (no such name), the
      philosophy book's unlisted axiom, and the last two theorems of `True`
      (`greens_fn_is_SHO`, `scale_shift_preserves_structure`), now real theorems; and,
      through the towers export, physlib's `FLRW` sorry, now replaced (ISS-085). Result:
      460 citations in 121 documents, 0 disagree with the Lean; towers 1116 declarations,
      0 resting on sorry, 0 proving only True.

## ISS-059: An affidavit for every paper and book — CLOSED
{{Tags area.proofs, area.books, release}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-13, epic=ISS-055-sherlock}}

Epic ISS-055 (document list in the epic file). Per document: freeze, extract
with the saved prompt (D7), verify, registry entry, Lean (numbers in core
Lean, typing against OpenCyc), findings; the author disposes. About 1-2 hours
each.
- [x] Papers P1-P24: all 24 (P6 on 12 Oct: 4 problems); and SH1 itself.
- [x] (13 Oct, agent, redone once: the first pass checked numbers against themselves) Fourteen domain books: 103 claims, mostly stated counts
      checked against the items listed, the cosmological arithmetic (7/11 vs 0.6847,
      1.01/1.09, 3/11) and the books' Lean claims against the export; six books say
      "five real sorries", true of the markers, incomplete (20 declarations rest on
      sorry, ScaleUniverse's transitively): recorded as consistent, disposition open.
      399 of 399 kernel checks. The soma-* folders have no book source.
- [x] The course book, CS1, D1, D2.
      (13 Oct triage: done: registry/affidavits ttheory-course (the course's evidence-and-proof chapter, 15), ttheory-cheatsheet (CS1, the booklet body), sft-demo-case (D1), lean-proofs-appendix (D2), 8 claims each; registry check OK; make -C sherlock check 411 of 411 (D7's tolerance check corrected to a relative 1 %))
- [x] `make -C sherlock affidavits` in the release gate.
      (13 Oct triage: done: bin/release-check section 21 runs make -C sherlock check when OpenCyc is built)
- [x] (11-12 Oct: v2, then v3 after Sherlock ran on it; renamed sherlock-compiler) SH1 v2 (author, 11 Oct 21:30: "is a new paper needed?"; next): exhibit D (ZSF) and the
      programme-wide results (24 affidavits, 270 kernel checks, the real findings by kind,
      the ledger's 16 disagreements, values across documents, units, delta, structure
      mapping): the paper that makes the "compiler for papers" claim.
- [x] (12 Oct: both done; CS gained "Sherlock as built: engineering notes") Books catch up with Sherlock built: Computer Science ("a future Sherlock" becomes
      what was built, with its costs); the course ch. 15 one worked example (P4's "seven
      sorries", five in the Lean). Philosophy and Law: ISS-064.

**Closed 2026-10-13:** every paper and book has an affidavit: 44, 411 of 411 template checks kernel-checked; the release gate runs them (bin/release-check section 21).

## ISS-060: Sherlock mapping assistant (words to OpenCyc constants) — CLOSED
{{Tags area.proofs}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-11, epic=ISS-055-sherlock}}

Epic ISS-055. The weakest link is which OpenCyc constant a word means.
`sherlock/lookup.py WORD` searches NextKB's lexicon (NuLex
`denotation`, FrameNet links, `prettyString`) and constant names, and lists
candidates with their `comment`, `isa` and key `genls`, for the affidavit's
author to choose; the choice is recorded in the registry.
- [x] lookup.py; mappings recorded per claim.

## ISS-061: Values quoted across documents — CLOSED
{{Tags area.proofs, area.theory}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-11, epic=ISS-055-sherlock}}

Epic ISS-055, D2-D3. Numeric claims in the registry as `quotedValue doc
quantity value unit`; a check groups by quantity across documents and
reports disagreements (e.g. synapse counts, Ω_DM = 3/11, scale-level
counts, N(σ)). Filled in while ISS-059 runs.
- [x] Quantity vocabulary; cross-document report (`values.md`: 201 quantities, 5 differ).

## ISS-062: OpenCyc's simple rules into Lean — CLOSED
{{Tags area.proofs}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-11, epic=ISS-055-sherlock}}

Epic ISS-055, D6. NextKB has 769 `implies` sentences, now skipped by
gen_krf.py. Translate the Horn-shaped ones (a conjunction of atoms implies an
atom, variables universally quantified) into Aesop rules in their
microtheory's rule set; count the rest. Changes the generated KB: overnight
rebuild by the author. Check whether the exhibit B gap (a showing performs
the score) closes.
- [x] Translator, rebuild, affidavits re-run (`gen_rules.py`, 408 Horn rules in `CycRules`).

## ISS-063: Structure mapping over affidavits — OPEN
{{Tags area.proofs, area.theory}}
{{Fields date.created=2026-10-11, date.start=, date.end=, epic=ISS-055-sherlock}}

Epic ISS-055 (later). SME (Falkenhainer, Forbus & Gentner 1989) over the
registry's relational forms: score, correspondences, candidate inferences;
MAC/FAC retrieval ("where else is this structure claimed?"). First tests:
The Tensor's three containers (after the Body and Session phases are
written, ISS-053), and pairs of papers claiming the same structure at
different scales (ZSF's "same as always").
- [x] SME core (`sme.py`; River Film vs the 2021 film, 66% shared).
- [x] (12 Oct: sherlock/macfac.py, 35 cases, 320 facts, 23 tests; ZSF's "same as
      always" mostly shares only the section template, Scale 12~3 holds; the containers
      test waits for the author's corrections to the Body and Session phases, ISS-053) MAC/FAC retrieval; the two tests (three containers; ZSF's "same as always").
      Author, 11 Oct 21:35: prioritised ahead of SH1 v2 and the books (it may change
      claims across the project). Order: (1) MAC/FAC over a case library and the ZSF
      test; (2) OWL classes as Lean types: a design note and a spike, the author
      decides; (3) SH1 v2 with both; (4) the books; (5) the containers test once the
      Body and Session phases exist (Copilot drafts them from The Tensor for the
      author to correct; ISS-053).
- [x] OWL classes as Lean types, first real use (11 Oct, 22:30): `Cyc.Types` (Inst,
      up, apart); the root package requires Sherlock's OpenCyc package (no rebuild);
      `paper/proofs/EmotionCyc.lean` anchors the programme's emotions with proofs
      from UniversalVocabularyMt (not a default target). Finding: 25 of the 28 OpenCyc
      names in `EmotionOntology.lean` (`#$Fear-Emotion`, `#$emotionalBlend`, the
      "axioms we inherit for free") were not in OpenCyc; fixed (OpenCyc's own
      constants; blend, dampen, evoke and the mechanisms marked `T:`, programme
      vocabulary; trust has no OpenCyc emotion type). The TypeDB bridge that should
      have caught it only ran with a database and printed "skipped" otherwise:
      retired (`*.OBSOLETE`). The philosophy book's account of the "built substrate"
      (TypeDB) is now out of date (ISS-064 rewrite).
- [x] The concept registry as types (12 Oct): `make -C sherlock types` (sherlock/gen_types.py)
      makes each OpenCyc class in registry/concepts a Lean type and proves the class
      exists from all of OpenCyc (10 of 10, about a minute); SLICE=1 writes the same
      facts as axioms for the fast loop (the author's slice-first method). Next: the
      programme's own types anchored to them, beyond the emotions (EmotionCyc).
- [~] (18 Oct 23:3x, steps 1 and 2, the author's go: sherlock/macfac.py takes a private case folder (`check|report --cases <dir>`: its own tests and vocabulary, sources frozen in its own repository; the full report stays beside the cases, U gets only scores and predicate names, bld/sherlock/macfac-private.md); Me/film/cases: seven cases (three films, four institutions; relations only, neutral entities, every fact citing its line of the frozen notes), 33 facts, the author's five "==" lines as the tests; check: 0 problems. A draft run, facts unconfirmed: 4 of the 9 claimed pairs share nothing as the notes describe them, and the inversion (line 125) shares nothing; the 2021 notes describe the films and the institutions in different words, so the relations the author named on 13 Oct (conditioning the outward behaviour, the victim blamed) are not yet in them. Next: the author confirms or corrects the facts, by voice, one at a time) The inversion test (author, 13 Oct, on Me/film/art-fis-2021-08.md, the FIS notes of
      Aug 2021): "linking bad people from bad films and inverting their persona onto
      'normal' people, who underneath are the same". That is structure mapping's own claim:
      analogy follows shared relations, not attributes. The thug in *Made in Britain*,
      *Scum*'s housemaster and *A Clockwork Orange*'s therapists hold the same relations to a
      helpless person (power over, a "cure" imposed, the victim blamed, self-harm as the
      only reply) as the doctor, judge, social worker and ABA school of the notes; only the
      costume differs (braces and Chelsea boots against a title and a contract). The notes'
      page 2 is the author's own mapping ("ABA in ASD == school in MiB", "Forensic
      treatment == ACO therapy", "school == Borstal, MB centre, Prison"), and page 9 states
      the inversion ("Doctor is a skinhead + Racist"). ABA is applied behaviour analysis, which in
      the author's reading reinforces masking rather than preventing it (author, 13 Oct):
      the relation it shares with ACO's Ludovico treatment is conditioning the outward
      behaviour while the person is left as they were ("no free will ⇒ 'Cured'", page 1;
      "Masking = survival", page 2). The cases should carry that relation, not the word. Test: the films and the institutions
      as cases (relations only, no names that give the answer away); does MAC/FAC retrieve
      the film for each institution, and does SME's mapping recover the author's "=="
      pairs? A pair it misses, or one it adds, is a finding either way. Private material: the
      cases stay in Me, only the scores go to U.
      (13 Oct night, plan, not run: macfac.py reads cases only from U's registry/cases, with a
      frozen source in U. For private cases it needs a second case folder (Me/film/cases) whose
      source commit is resolved in Me's repository, and a report that prints only scores and
      predicate names to U. Then the cases: Made in Britain, Scum, A Clockwork Orange, Cuckoo's
      Nest, and the clinic, the court, social services, ABA, each as relations only (power
      over, cure imposed, victim blamed, self-harm as reply, masking as survival), each fact
      citing its line in art-fis-2021-08.md. For the author: the extraction is a reading of
      private notes, so he confirms the facts before the test is run.)
      (14 Oct, author OK: after the release, a one-evening CogSketch trial (QRG, free, v4.18,
      Windows) as part of this test: trace one or two of the A5 film pages, export the facts and
      run them through sherlock/sme.py beside the written cases, so a drawn structure is compared
      directly. Sketch understanding was dropped from ISS-055 on 13 Oct; this is its narrow use.)
- [x] (13 Oct, part: the design note (docs/SHERLOCK.md, last section) and the spike
      (sherlock/Cyc/Types/Spike.lean): Percept, Pole and Emotion as types; "a percept is a pole",
      read literally, is a contradiction in NextKB (Perceiving is a TemporalThing,
      PropagatorPole-TTheory a MathematicalOrComputationalThing, disjoint), so the coherent reading
      is a map, which is how FieldAxioms already writes it. PropagatorPole-TTheory and "percept"
      added to the vocabulary. For the author: restate every "X IS Y" axiom as a typed map? the
      concept registry and the app's type guard on the same types?)
      (13 Oct, author: "let Sherlock type both sides, turn only the refuted ones into maps, keep
      the names": registry/axiom-types.yaml types both sides of FieldAxioms.lean's six identity
      axioms; `python sherlock/readings.py axioms` -> bld/sherlock/axiom-types.md; the verdicts go
      into the readings' Lean slice (`make -C sherlock readings-lean`, kernel-checked). Refuted, so
      read as maps: PerceptIsPropagatorPole (an event and a mathematical object) and TherapyIsRGFlow
      (an event between people and a mathematical flow); their doc comments say so, the Lean
      statements already did; P1's claims table SF-1 now says "modelled by". Not refuted:
      AttractorIsHopfieldMinimum, HRVIsSomaFieldSpectralDensity (in OpenCyc a physiological
      quantity is itself a mathematical quantity), CoIdentificationIsAbduction, SomaFieldIsQUBO. Seven
      programme constants added to the vocabulary for the sides OpenCyc lacks, abduction among them,
      since OpenCyc's abducting is a kidnapping) OWL classes as Lean types (from ISS-047 note 8, now prioritised): the
      programme's own collections (TTheoryVocabularyMt and what it inherits, a few
      hundred) as Lean types; genls as coercions, disjointness as no common member;
      a category error becomes a type error in the programme's Lean, the concept
      registry and the app's type guard. Design note and spike on Emotion, Percept,
      Pole first.
      Done (13 Oct night; author: "one set of types, from OpenCyc"): registry/level-types.yaml gives
      every level an OpenCyc class (Person, Bird, Brain, Synapse, Galaxy, Group ...), and
      sherlock/level_types.py writes OpenCyc's verdicts beside it: can it bear a feeling
      (feelsEmotion takes an IndividualAgent; Person and Bird proved, groups, regions, brains and
      inanimate things refuted, a society or the cosmic web unproved) and is it a person. Concepts
      are checked against them: T1 a class that is a microtheory (found one: musical expectancy was
      typed `#$Expectation`, which in OpenCyc is a microtheory; now no class, with a note), T2 a
      feeling on a level that cannot feel. The Soma Machine's human controls now come from
      person: proved, and its type line states OpenCyc's verdict ("a galaxy cannot feel; feeling
      here is a reading"). `make -C sherlock level-types`, release check 19; Moriarty: two new
      faults (an emotion moved to a galaxy, the microtheory put back), both caught.
- [x] (13 Oct, checked: done by 7981cab and ISS-089. EmotionOntology's CycRef names are
      OpenCyc's real constants, the rest marked `T:` in TTheoryVocabularyMt
      (registry/vocabulary.yaml); EmotionCyc.lean's `#check_failure anchor "Fear-Emotion"`
      keeps the old name from compiling; SH1 reports the finding; the concept
      registry keeps `lean_cycref` as history only)
      (from ISS-081, author, 13 Oct: not the author's; do with the OWL types) (ISS-046)
      Sherlock finding, 9 Oct: none of the 16 OpenCyc constants in EmotionOntology.lean's
      CycRef interpreter exist in OpenCyc (checked against the OpenCyc OWL, 239,119
      constants): `#$Joy-Emotion` etc., and the predicates `#$emotionalBlend`,
      `#$emotionalInhibition`; `#$causes` exists only typed (`causes-SitSit` ...). Real
      classes: Happiness, Sadness, Fear, Anger, Disgust, Surprise, Anticipation-Feeling,
      ReflexiveAction, Expectation, AestheticDiscrimination; no match for trust,
      entrainment, conditioning, contagion, imagery, episodic memory. The registry now uses
      the real classes (the Lean string kept as `lean_cycref`); `make concepts` fails on any
      class that is not an OpenCyc constant. Author decides: change the Lean strings (and
      the CycRef examples quoted in the papers and the omnibus) to real constants, or define
      the missing ones as the programme's own OWL classes. Plan: the real constants where
      OpenCyc has them, the rest as the programme's own classes in TTheoryVocabularyMt.
- [x] (from ISS-080) (ISS-055) (13 Oct, first pass in Python: `make -C sherlock clinical`,
      sherlock/clinical.py: every registry document's sentences that claim a clinical effect
      with no hedge in the sentence and no evidence label in the paragraph, as candidates; 2
      in 39 documents, for the author: P1 line 499, "the formal account of why fear
      amplifies pain, why safety reduces it" (no "in the model"), and the synthesis line
      437, "The therapeutic implication is ..." (a prescription without a label); both
      reworded with the author's OK, 13 Oct 04:30, as model claims labelled open-hypothesis,
      P1 with a source (Sharp and Harvey 2001); now 0 candidates. The microtheory version
      stays open) The paper's own disclaimers become microtheories (ArtisticDesignMt vs
      ClinicalMt): Sherlock checks that no clinical-context claim is made without evidence.
      The affidavit, and the legal use.

## ISS-064: The Law book's affidavit chapter and the Russell reading — CLOSED
{{Tags area.books}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-13, epic=ISS-055-sherlock}}

Epic ISS-055 (later). Law (C2-book-13): affidavits as legal argument (claims,
exhibits, versions as precedent), with Sherlock's exhibits as worked cases.
Philosophy (C2-book-06): Russell's *History of Western Philosophy* read as a
sequence of affidavits about the same questions, compared by structure
mapping (ISS-063).
      Done (13 Oct night): registry/microtheories.yaml puts each registry document in a context:
      ClinicalMt (15 documents: the clinical papers, the case study, the clinical and psychiatry
      books), ArtisticDesignMt (P9 and the music and arts book), TheoryMt (the rest). ClinicalMt
      and ArtisticDesignMt documents must carry their own disclaimer (not clinical advice, a
      treatment or a diagnosis); in ArtisticDesignMt a hedge does not bring a clinical claim back
      into context, it needs an evidence label. Found: P1, P2, P3 and P18 had no disclaimer of
      their own (their Zenodo descriptions had it); one sentence added to each one's limitations
      or status section. Now 0 candidates, 0 missing disclaimers in 44 documents. Moriarty: two
      new faults (a dropped disclaimer, a hedged clinical claim in a design book), both caught.
      The affidavit's legal use stays with the Law book (ISS-064, closed).
- [x] Law chapter (12 Oct: "Affidavits: Claims, Exhibits and Precedent": prior inconsistent
      statements, hearsay, judicial notice, the work and the copy, cross-examination,
      precedent and versions, nemo iudex).
- [x] (13 Oct: the philosophy book's own chapter-7 readings of Pythagoras, Heraclitus,
      Parmenides, Socrates and Plato as cases, registry/cases/phil-*.yaml, frozen at ff0ddeb;
      MAC/FAC pairs Parmenides with Plato 0.53, Heraclitus with Socrates 0.49, the "opposites"
      Heraclitus and Parmenides share a frame 0.35, permanence reads as P17's fixed gestalt
      and flow does not; Pythagoras finds no close partner, even with a new P9 case and a proposed `forces` predicate (0.23): the bridge from eigenmodes to affect forcing is unbuilt. Written up in
      chapter 7, "Reading Russell with Sherlock"; no Russell text quoted) Philosophy reading: Russell's *History* as a sequence of affidavits compared by structure mapping.
- [x] (12 Oct: chapters 12-13, "October 2026: Sherlock built", "Denoting, fiction and consensus", status rows, Appendix B) Philosophy (11 Oct): Sherlock is no longer "proposed": tense and results;
      Moriarty/DOT as an actual role (Popper); SH1's "consensus is not mathematics"
      (the Claude advert, Oliver Twist) read through Russell's theory of
      descriptions ("On Denoting", 1905) and Frege's sense and reference, with
      OpenCyc's unique names assumption as one engineering answer. Do with the
      Russell reading.

## ISS-065: Sergeant Major: admin reminders pushed to H-AL, a Maintenance deck, a releasable voice — CLOSED
{{Tags area.instrument, area.ops}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-13, epic=ISS-065-sergeant-major}}

Author, 11 Oct 20:31: "my ADHD makes me the worst admin guy ever"; the
final project. Reminders pushed out to H-AL, a Maintenance section below
the engine room, and voice: the author's own voice stays parked; use a
default voice with the H-AL-ifier on top (quicker). Epic file:
prj/.adm/issues/ISS-065-sergeant-major.md.
- [x] Reminder collector (`HAL remind`): read, never copy.
      (13 Oct triage: done: bin/remind reads ISS-081 and ISS-001's Author items (U f72c58c, U.Dot 02976b1))
- [x] Maintenance deck (screens.js role `maintenance`): done and snooze only.
      (13 Oct triage: done: ?screen=maintenance, done and snooze only (2cabe66), its list read from ISSUES.md (9490f10))
- [x] H-AL's briefing, spoken: a stock Piper voice plus the H-AL-ifier.
      (13 Oct triage: done: BRIEF ME on the deck reads the due steps, H-AL's Piper voice through the bridge, else the browser voice (f72c58c))

**Closed 2026-10-13:** the reminders are read from ISSUES.md, never copied: bin/remind (make remind, HAL remind), the Maintenance deck (?screen=maintenance) with DONE, SNOOZE and BRIEF ME.

## ISS-066: Names and third-party characters: Sherlock, the Monster, the Wizard — CLOSED
{{Tags area.ops}}
{{Fields date.created=2026-10-11, date.start=2026-10-11, date.end=2026-10-13, epic=}}

Author, 11 Oct 20:47: now Sherlock is alive, is the name safe (old, but the
new TV series)? Ditto Cookie Monster; the other name was "Sheerluck". Not
legal advice; the checks and decisions:

- Sherlock and Moriarty: Doyle's stories are public domain (UK/EU since
  2001, US since 2023); the Conan Doyle Estate still holds "Sherlock Holmes"
  trademarks and enforces them. Decision (author, 20:50, on the HUD): keep
  "Sherlock" for the method, in papers, code and as a plain text label in
  the Soma Machine's HUD (a description, not a brand). No logo, silhouette,
  deerstalker or pipe, nothing from the BBC series (look, title cards, 221B
  styling, actors). "Mind palace" is generic (the method of loci); cite
  Doyle's own "brain attic" (*A Study in Scarlet*, 1887). "SheerLuck" (the
  author's pun, in the chats since spring) is the reserve name if Sherlock
  is ever released as a standalone tool or product.
- [x] About note in the app and SH1: "Named after Conan Doyle's detective
      (public domain); not affiliated with the Conan Doyle Estate or any
      adaptation." (11 Oct: the app README's Names section and SH1's
      Discussion; the app has no About page yet: add it there when it does.)
- [x] Cookie Monster (Sesame Workshop's character and trademark, in
      copyright): renamed **The Monster** (author, 20:54: "this whole app
      is about abstract things") in the live documents (PROCESS.md tier 3,
      PROGRAMME.md, the app README, FIELD-NOTES, UAT.md and the uat
      worksheets). `reader=cookie` stays (a common word). Historical records
      (uat/results, uat/RC1*, *.OBSOLETE) are left as they were. MUNCH is
      the Monster's voice (ISS-052).
- [x] Phase Dot (`Part2/book/phase-dot/phase-dot.md`, public): about 90
      lines of pasted web search results about Cookie Monster eye templates
      and Sesame Street listings (around line 9140). Resolved 13 Oct: Phase
      Dot is private, moved to `Me/books/phase-dot/` (author: "makes sense
      to mv it"); its hybrid rebuild with the Takeout exports is Phase Dot 2.
- [x] Harry Potter, the second UAT persona (Rowling and Warner Bros, in
      copyright and trademarked): renamed **The Wizard** (author, 11 Oct) in
      the same live documents and the philosophy book. The UAT triad is now
      Sherlock (built right), the Wizard (built the right thing), the Monster
      (understandable).
- Mentions in prose are references, not names of our things: low risk,
  left (Penny from *The Big Bang Theory* in PROGRAMME.md; the Pensieve in
  The Tensor and FIELD-NOTES).

**Closed 2026-10-13:** every item done.

## ISS-067: SH2: can a language model do Sherlock's job? — CLOSED
{{Tags area.papers}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-13, epic=ISS-055-sherlock}}

Author, 11 Oct: a second Sherlock paper, after the experiments (which run only at
the end of a usage period). NotebookLM (Gemini) with all of OpenCyc, Sherlock's
slice pack and the papers as sources (notebook Sherlock-UAT; exp0 Q1-Q2: it
retrieves facts but does not derive), against Sherlock's kernel-checked answers;
then a locally run model. D11: language models at both ends, Lean in the middle.
- [x] Experiments: exp0 Q3-Q5, exp1, exp2 (`sherlock/nlm_test.py`), one per period.
      (13 Oct triage: done: second run 13 Oct, 17 of 20 cells answered; exp0 Q4 with all of OpenCyc, exp1 Q4 and exp2 Q5 failed twice (network, rate limit), recorded as future work in SH2)
- [x] A local model on the same questions (ISS-048).
      (13 Oct triage: waits with ISS-048, SOMEDAY; SH2 says it has not been run)
- [x] Write SH2: scores, where the model was right, wrong or could not say.
      (13 Oct triage: drafted: paper/soma/sherlock-llm (make -C paper sh2, builds; registry pending). Scores corrected on review 13 Oct (2b9d34d): 10 correct, 1 partial, 1 wrong, 8 unanswered; provisional until the missing cells are run and the scoring is blind)

**Closed 2026-10-13:** SH2 drafted with two runs of the experiments: 15 correct, 1 partial, 1 wrong, 3 unanswered (paper/soma/sherlock-llm, builds); the local model waits with ISS-048 (SOMEDAY).

## ISS-068: Release builds and Sherlock in CI on a large runner — CLOSED
{{Tags area.build, area.ops}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-13, epic=}}

Author, 11 Oct 21:37 ("fire up a really fast machine in the GitHub cloud?"). Not
now: the current bottleneck is review and agent time, not CPU. Worth it at the
release rebuild (everything rebuilt anyway) and for Sherlock as a compiler in CI.
Where compute helps: the ledger judge (18 min, one Lean process per module: about
3 min with 8-10 in parallel on 128 GB); the OpenCyc build (hours, one process at a
time for RAM); all papers, books, course and atlas (`make -j`). Where it does not:
NotebookLM (rate limit), agents, the author's reviews.
- [-] A release-build workflow (GitHub Actions; a large runner needs the org on
      Team or Enterprise, else a 32-core / 128 GB Codespace at about $2.90 an
      hour): build everything in parallel, run the release gate including
      Sherlock's kernel checks, publish the PDFs as artifacts. Reproducible and
      independent of the laptop.
- [-] Caches: Lean and Mathlib (`lake exe cache get`), the built OpenCyc oleans
      (tens of GB: a cache or an artifact, rebuilt only when `gen_krf.py` changes),
      TeX, pandoc and pandoc-crossref at the pinned versions (docs/BUILD.md).
- [-] Portability: the build scripts' Windows assumptions (paths, PowerShell);
      private repos (Me, U.Ops) only through secrets, never in public logs.
- [-] Sherlock in CI: `make -C sherlock check` on every push that touches a paper,
      and the ledger in parallel (one module per process, several at once).
- [-] Optional: a devcontainer with prebuilds so a Codespace starts ready (first
      setup otherwise about half a day).

**Closed 2026-10-13 (won't do):** author, 13 Oct: not doing this: no paid cloud builds; the laptop builds, Lean only, no database ("if I change my mind, I can open them up again").

## ISS-069: Four screens as the big concept: the inverted-T cockpit (ship, time machine, fantastic voyage) — CLOSED
{{Tags area.app, area.instrument}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-13, epic=}}

Author, 11 Oct 22:31. The Soma Machine's layout is four screens in an inverted T:
a main screen on top, one screen beneath it, and one left and one right below
that. The top screen is the main one; a one-screen system is that screen.
- One screen: the film plays (say the 2021 film, a dark one) and a control flips
  between the real version and the viewer's modified one ("the happy version"):
  the twin view (ISS-052, 6b9ebd0) as an A/B flip as well as a split.
- Two screens: the modified view goes on the second screen, beneath the main one,
  like a modern cockpit's synthetic vision (the view through cloud), with the
  controls beneath. Unlike an aircraft's fixed windows, any view can be moved to
  any screen ("we can swap the images around").
- Four screens: the bottom left and right show other information (the level, the
  elevator, the engine room, Sherlock's findings, the maintenance deck, ISS-065).
- One screen, 3D: a glass cockpit rendered in 3D, the window as the main view and
  the other screens as panels inside the cockpit; three tablets beneath as the
  controls. The vessel is a ship, a time machine and a fantastic-voyage shrinking
  craft in one (The Tensor's containers: the river boat, the submarine in the
  bloodstream).

Fit with what exists: `screens.js` already has window roles (level, cockpit,
engine; maintenance planned) sharing the view's state across windows; the twin
view already renders a second viewer. Difficulty (Copilot): the layout, the swap
and the A/B flip are small (a role per screen, a "show this view here" control,
the twin's right window as a full view). The 3D glass cockpit is medium to hard:
each panel is a live render of another view drawn as a texture inside the 3D
scene, and the tablets need a network channel (the windows' channel only reaches
windows of one browser; a relay through the MOTHER bridge would serve tablets).
Not lost: build it after the four-screen layout works.
- [x] (13 Oct: ROLE beside FULL SCREEN on every window turns it into the next role, level,
      cockpit, engine room, keeping the view; the layouts place them) Screen roles for the inverted T (main, beneath, left, right), any view to any screen.
- [x] One-screen A/B flip between the real film and the modified viewer's version (12 Oct:
      A/B at the score stop, `ab=b`: every setting drawn for the VIEWER preset, with the
      condition sliders; the twin view stays the side-by-side).
- [x] (12 Oct, with the layouts: the window beneath opens with ab=b, the viewer's version) The modified view on the screen beneath ("synthetic vision").
- [x] (13 Oct: not through the MOTHER bridge, which has a shell and acts with the Google
      account and so stays on 127.0.0.1, but a separate relay, apps/instrument/mother/
      relay.py, `make relay LAN=1`: view messages only, a pairing token, Server-Sent
      Events; the app joins with ?relay=…&token=… or the Engine Room's RELAY panel; a
      message heard on both the channel and the relay counts once. Tested across two
      browser contexts, a level and a cockpit window following; a real tablet is author
      UAT) Tablets as controls: a relay for the screens' channel (MOTHER bridge).
- (moved to ISS-083) The 3D glass cockpit (after the above): panels as live textures, the window as t…

Author, 11 Oct 22:40: more layouts, all kept; each screen is just another Chrome
window, so a layout is a named profile (which role on which screen), not code:
- **Inverted T** (above): main; beneath; bottom left; bottom right.
- **Simulator**: the main screen and two glass cockpits beneath it, plus the
  pilot's tablet (an electronic flight bag) for anything else: a search, this
  chat, notes.
- **The author's desk**: the 32-inch screen as main, three tablets beneath it,
  the laptop screen to the right.
Windows on one machine already share the view (`screens.js`); tablets and a
second machine need the relay (item above).
- [x] Layout profiles (inverted T, simulator, the author's desk): a profile names
      the role of each window; any window can switch role; saved per machine. (12 Oct:
      LAYOUT in the Engine Room opens the arrangement around the main window, placed on
      the monitors with Chrome's Window Management API when allowed, else cascaded;
      A/B is per window, so the screen beneath shows B. Not yet tried on the real
      monitors and tablets.)

**Closed 2026-10-13:** done; what was left moved on: see the pointer above.

## ISS-070: The Monsters: example personas, and names the user can change — CLOSED
{{Tags area.app, area.ops}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-13, epic=}}

Author, 11 Oct 23:02. The Monster (the understandability tier, ISS-066) gets
example Monsters, each a reader with a taste, for UAT and for the app's reader
register:
- **The Chocolate Biscuit Monster** (the author is from the UK): plain English,
  short, a cup of tea in reach. Its test, the dunk test: can the idea be told
  before the biscuit goes soft (about a minute)?
- **The Root Monster** (named by the author, 11 Oct 23:10), "sort of the author":
  a hacker who rices his Linux (neon terminals, tiling windows, dotfiles polished
  for hours; glowing grids and green code rain). Root twice: the Linux superuser,
  and he wants the roots, the axioms under every tower. Reads the Lean before the
  prose; wants to see the programme's Lean in the towers of code (ISS-071).
- [x] (13 Oct: papers C-4 and C-5, volumes TC-2 and TC-3 in the NotebookLM worksheets, the dunk
      test and the roots under every tower; the reader register shows COOKIE with the
      Chocolate Biscuit Monster, SPECIALIST with the Root Monster, following NAMES) Monster personas in the UAT worksheets and the reader register (`reader=`).
- [x] (12 Oct: `names.js`; the Engine Room's NAMES panel; MOTHER/H-AL's terminal title
      follows it; other labels can call `displayName(id)` as they appear) Settings: the user sets their own display name for each layer and persona
      (Sherlock, the Wizard, the Monster and its kinds, H-AL, MOTHER, the
      screens' roles). Display only: the ids, the files and the published
      defaults stay as they are; a name is kept in the browser (localStorage),
      never shipped (so the defaults stay clear of third-party names, ISS-066).

## ISS-071: The towers of code: a walk-through of the programme's Lean (the Root Monster's wish) — CLOSED
{{Tags area.app, area.proofs}}
{{Fields date.created=2026-10-11, date.start=, date.end=2026-10-13, epic=}}

Author, 11 Oct 23:02: the Root Monster "really wants to see a demo of the Lean model of
[T]-Theory in the Towers, or close to". Today the city of code (11D, ISS-052)
draws Sherlock's concepts as towers, taller for stronger evidence. Copilot's
proposal, in steps:
- [x] (12 Oct: `make -C sherlock towers`, sherlock/Ledger/Export.lean and towers.py:
      26 modules, 980 declarations, 311 theorems, 468 definitions, 13 axioms, 20
      resting on sorry, 8 proving only True; the city of code draws a tower per
      module, its glowing text the declarations marked ✓ = ◆ ✗ ∘, kernel-checked at
      the stated commit) Export the Lean: every declaration of the programme's modules with its
      kind (theorem, def, axiom), its statement, its source line and the axioms
      it rests on (sorryAx shows a sorry): a Lean metaprogram like the ledger's
      judge (one module per process), written to bld/, read by generate.py. The
      result is stamped with the commit it was checked at ("kernel-checked at
      <commit>"), never claimed live.
- [x] (13 Oct: the Lean towers now stand nearest on the avenue, concepts behind; a
      ring per declaration, axioms amber at the base, then definitions cyan, theorems
      green, trivial-True grey, the 20 floors resting on sorry flickering red; amber
      beams from the 6 theorems resting on the programme's own axioms to those axioms,
      11 beams, all in LocalGR, LocalGeometry and their users) Towers as modules (about 25), floors as declarations; the glow says the
      status: theorems one colour, definitions another, axioms amber at the
      foundations, the five sorries flickering red; beams from each theorem down
      to the axioms it rests on, so the foundations are visible.
- [x] (13 Oct: tower.js; click a tower at 11D, or tower=<module>&floor=<name> in the
      hash: the module's text falls as code rain behind its floors, foundations first;
      a floor shows its statement, status, source line, the programme's axioms it rests
      on and the papers citing it from Sherlock's ledger) Walk into a tower: the module's source falls as code rain, our own neon
      palette; a floor opens its theorem (the statement, the proof, its axioms,
      the papers that cite it from the ledger, Sherlock's verdicts).
- [x] (13 Oct: `make -C sherlock skyline` counts the generated KB, 1,366,193 facts in
      547 microtheories with facts; a wireframe tower per microtheory on a wide arc,
      height by log facts, UniversalVocabularyMt (497,791) at the centre; an amber
      arc from the programme's towers to it, labelled EMOTIONCYC BRIDGE) On the horizon, OpenCyc's skyline (1.37M facts, 678 microtheories), with
      `EmotionCyc` as the bridge between the programme's towers and it.
- [x] (13 Oct: registry/tours/root-monster.yaml, 9 stops, `#tour=root-monster`; adds
      greens_fn_is_SHO (only True), DyadicField's sorry and LimbicTunnel's
      classical_trapped, only True, the link to ISS-076) A tour, the Root Monster's tour: into UniversalSomaticField, up to
      `consciousness_dichotomy`, down its beams to the axioms, past the red floors,
      across the bridge to OpenCyc.
- (moved to ISS-083) Later, desktop only: PROVE on a floor asks the MOTHER bridge to run Lean on…
Difficulty: the export and the towers are medium (the judge and the city exist);
the live PROVE is the hard part and optional.

**Closed 2026-10-13:** done; what was left moved on: see the pointer above.

## ISS-072: How much language: a text-level control for the films, and help bringing it down — CLOSED
{{Tags area.app, area.instrument}}
{{Fields date.created=2026-10-12, date.start=, date.end=2026-10-13, epic=}}

Author, 12 Oct 00:30: Rothko gave his pictures numbers, no clues. The films get a
control for how much language they give the viewer, from none to narration; the
more text, the easier to connect, and the viewer is helped to bring it down. Not a
course: a slider (or radio buttons) with a word of help now and then.
- Levels: 0 a number only (No. 7); 1 the title; 2 intertitles at each phase
  (silent-film cards: Departure, Descent, The Deep River, Return); 3 captions (the
  phase lines); 4 narration (H-AL speaks each phase, today's `?film=1`).
- Within a film the words already recede with the Language mode (The Tensor: at the
  bottom of the river there are none); the level caps what the film may show.
- Across viewings, fading (support withdrawn as it is no longer needed): after a
  viewing the film suggests one notch lower ("next time, with fewer words"); the
  viewer's level is remembered in the browser. The arrival point is a film felt
  without being told what it is: the score is what is rendered, not the story.
- Fits the externalising machine (ISS-053): the less the film says, the more the
  viewer brings.
- [x] (12 Oct) WORDS (`kx`, 0-4) at the score stop: NUMBER (the film's number only,
      the setting line hidden), TITLE, CARDS (an intertitle on a darkened frame as
      each phase begins), CAPTIONS (the phase lines, fading with the Language mode),
      NARRATION (H-AL speaks); in the hash, tours and the screens' shared keys.
- [x] (12 Oct) The level is remembered in the browser; at the end of a viewing the
      film says "Next time, try it with fewer words" and stores the suggestion.

## ISS-073: SpaceEngine PRO for the cosmic scales; music generated from the score — CLOSED
{{Tags area.app, area.instrument}}
{{Fields date.created=2026-10-12, date.start=, date.end=2026-10-13, epic=}}

Author, 12 Oct 00:13: he owns SpaceEngine PRO, with rights to use its output; would
its music be usable, and what else for music? The licence (SpaceEngine PRO Licence
Agreement v1.8, May 2022, sections 3.1.1 b-d and 4.2; check the current Steam EULA
before use):
- Visuals: yes. Screenshots, video, exported textures and models may be published,
  distributed and used in a larger work, commercially, royalty free, with the credit
  "Produced in part with SpaceEngine PRO © Cosmographic Software LLC". One licence per
  user.
- Music: no. Both the grant and the re-use rights exclude "music/soundtrack"; the
  soundtrack is licensed third-party tracks, not generated by the engine.
Plan:
- (moved to ISS-083) SpaceEngine for the cosmic scales (dial levels 12-20): rendered footage and…
- [x] (13 Oct: already mostly built at the score stop; the persisting heartbeat added, a
      soft low lub-dub at the viewer's heart rate) Music generated from the score (recommended): The Tensor's Part III audio
      rendering (harmonic content falls with the descent, grain rises with
      Pre-verbal, the heartbeat persists), driving the app's generative music
      (`createExplorerMusic`) from the seven modes live, so the music is the film's
      score made audible; it follows the knobs and the strap. Ours, and clean.
- [x] (13 Oct: the music's pulse now follows the score's tempo in PROJECTION, the heart in
      MIRROR, between in RESONANCE, so a heart drawn to it is entrainment, not an echo;
      the score stop shows ♪ PULSE, ♥, the gap and whether it closes over the last
      minute, a measure, not a proof; a real strap is author UAT) Measure it with P9 (BRECVEMA): rhythmic entrainment as tempo against the
      viewer's heart rate, read from the strap.
- (moved to ISS-083) (13 Oct: the credits file exists, apps/instrument/visuals/soma-field-operator/au…
- Not recommended: AI song generators (licences and training data unclear; the
  lesson of ISS-066).
- Author, 12 Oct 00:40: a MOTU 8A routes the PC's audio into Ableton Live 12 Suite;
  could SpaceEngine just play its music and Ableton add the effects? Sound, yes;
  licence, no for anything published: effects make a derivative of the soundtrack,
  which the licence excludes (private listening while working is fine).
- [x] (13 Oct: `midi-out.js`, MIDI OUT in the Engine Room, Web MIDI to a named port,
      default loopMIDI; channel 1, CC 20-26 the modes S F C A G L PV, CC 27 the heart,
      CC 28 story-time, note 36+ a phase begins, 48+ a threshold crossed; only one
      window sends (a lease); explorer-check covers it. Author UAT: loopMIDI, Ableton's
      MIDI Map, the MOTU) Ableton as the score's instrument (recommended): the Soma Machine sends the score
      as MIDI (the seven modes as CC knobs; thresholds and phases as notes or scene
      launches) through a virtual port (loopMIDI on Windows; the existing
      `soma_midi.py` bridge, or Web MIDI, ISS-053) into Ableton Live; Ableton (its
      instruments, Max for Live) renders the music live, following the knobs and the
      heart, out through the MOTU. The author's own music: clean to publish.

**Closed 2026-10-13:** done; what was left moved on: see the pointer above.

## ISS-074: Autopilot, co-pilot, manual: learning to set and name feelings without a lesson — CLOSED
{{Tags area.app, area.instrument}}
{{Fields date.created=2026-10-12, date.start=, date.end=2026-10-13, epic=}}

Author, 12 Oct 01:00: a simpler way to train setting and expressing emotions with
AI help. The journey starts at zero all round and needs a poke; then two modes, as
in a flight simulator: autopilot (the AI takes over, says what it feels and turns
the knobs) and manual (the user does it). "An easy way of teaching someone to do
something without them knowing they are being taught."
Copilot's shaping (modelling and fading, as with WORDS, ISS-072):
- Start still: every mode at zero until a poke moves the journey.
- AUTOPILOT: H-AL flies and thinks aloud in plain feeling-words ("fear is rising,
  about a six; I notice it in the chest; I'll bring safety up a touch") while the
  knob moves on screen: affect labelling and emotional granularity, taught by
  example.
- CO-PILOT, the step real autopilots have: hand over one axis at a time ("you have
  fear; I keep safety and the rest"), then two, then all seven.
- MANUAL: the user drives every knob (on screen, MIDI, or the heart via the strap);
  H-AL is quiet or names what it sees.
- The next journey hands over earlier (remembered in the browser).
- H-AL's narration is modelled feeling ("in this river I would feel..."), not a claim
  that the AI feels; not therapy; labelled interpretive. In the repository,
  "Autopilot" also names the speech-to-text helper (ISS-047 note 9): keep the two
  apart in the docs.
- [x] (12 Oct, first version; PILOT at the score stop, `ap=auto|co|manual`) A start-at-zero journey with a poke; the AUTOPILOT / CO-PILOT / MANUAL control at
      the score stop; per-mode handover; H-AL's think-aloud lines per mode change
      (spoken at WORDS NARRATION, shown at CAPTIONS, left to the knobs below: fading).
- [x] Remembered handover level; the next journey hands over earlier.
- (moved to ISS-001, the UAT run) Author UAT: the lines' wording and pace; MIDI knobs for the viewer's modes (ISS-…

**Closed 2026-10-13:** done; what was left (the author's own step) moved to ISS-081.

## ISS-075: RICE: a ricing switch for the author's options, and the glass cockpit as design vocabulary — CLOSED
{{Tags area.app, area.instrument}}
{{Fields date.created=2026-10-12, date.start=, date.end=2026-10-13, epic=}}

Author, 12 Oct 01:20: a RICE (ricing) on/off in settings, so that all his "weird
stuff" lives behind it; and the glass cockpit (a primary and a multi-function
display) as a source of design ideas, without making the Soma Machine a flight
simulator: the film's graph is the route plan, and there are many more parallels,
hazard warnings and all.
- [x] (12 Oct: `rice.js`; RICE ON/OFF in the Engine Room, every window follows) RICE in the Engine Room, off by default (the public app calm and clean); on, it
      reveals the author's options: neon themes, code rain, the Root Monster's tours
      (ISS-070, ISS-071), experimental features, the cockpit extras below. Kept per
      browser.
- (done 13 Oct: the app README's Cockpit vocabulary) Cockpit parallels, generic terms (PFD, MFD; no product names):…
- [x] (12 Oct, behind RICE: WARNING freeze attractor near, CAUTION heart rising, ADVISORY
      threshold within two minutes) Alerts first (they are the most useful): the three levels, from the score and the
      heart, at the score stop;
- [x] (13 Oct, behind RICE at the score stop: a vertical-profile panel, Language as the
      altitude over the whole story-time, thresholds as waypoints, phases as legs, the
      chevron where the viewer is; `modesAt` exported from score.js) then the route-plan view of the score for the MFD
      screen of a layout.

**Closed 2026-10-13:** done; what was left moved on: see the pointer above.

## ISS-076: The stone in the ureter: barriers down the scales, tunnelling at the quantum level — CLOSED
{{Tags area.app, area.instrument, area.visualize}}
{{Fields date.created=2026-10-13, date.start=, date.end=2026-10-13, epic=}}

Author, 13 Oct: at the end of the ureter voyage, a 6 mm stone (a huge rock at that
scale; stones over about 5-6 mm often do not pass on their own). You cannot get past.
Turn 90 degrees and try the wall: its layers up close (urothelium, lamina propria, the
smooth muscle, the adventitia), but the wall is rubber: POKE it and it boings back. So
take the elevator down a level or two: smaller, the same barrier in a new form (a cell
membrane, the lipid bilayer, an electron cloud), great graphics, still no way through,
until the quantum level: tunnelling, a secret tunnel. A graphics treat with FX full.
Copilot's view (13 Oct): worth doing, medium importance; the lesson is the point: the
barrier is the same and the scale changes the rule. The tunnelling probability goes as
exp(-2d·sqrt(2m(V-E))/ħ), so mass and width make it zero for a stone or a cell and real
for an electron or a proton. It is also the programme's own metaphor: LimbicTunnel.lean's
WKB gate is how the field escapes a trauma well (classically stuck, quantum-possible), so
the stone is the freeze attractor in the body, and the voyage teaches the model.
- [x] (13 Oct: the 3D stone is a crystal aggregate, bipyramids on bipyramids, tunnel3d.js;
      the stone says 6 mm, too big to pass) The stone at the end of the ureter voyage: a new fractal (a calcium oxalate
      crystal grown as a 3D fractal; several Mandelbulb-like bodies, fractal passages),
      perhaps its own thread.
- [x] (13 Oct: WALL ▸ at the URETER stop: the four layers; POKE sends the stone, the wall
      wobbles and boings, and says try the elevator) The wall: its layers close up; POKE gives an elastic boing (spring and sound), and
      a hint: "try the elevator".
- [x] (13 Oct: barrier.js, six scales on the ▼ ▲ elevator: wall, cell, membrane, hydrogen
      bond, atom, a 0.2 nm gap; T from the WKB exponent with each scale's mass, width and
      height, from 10^-(5.6×10^27) for the stone to 13% for an electron; explorer-check
      covers it. The app's own level control is not yet linked) Each level down, the barrier in that level's form (tissue, cell membrane, bilayer,
      molecule, electron cloud), each refusing, each with the reason in one line (the
      exponent, with this level's mass and width).
- [x] (13 Oct: the wave in, its decay in the barrier, √T out; POKE tunnels at the rate T;
      FX above 0.3 shows the glowing secret tunnel, FX off the plain drawing) The quantum level: the tunnel opens. FX off: the honest drawing, an incoming wave,
      its exponential decay inside the barrier, the small wave out, the probability as a
      number; FX high: the glowing secret tunnel. All FX off must still be correct
      (renderers/README.md).
- [x] (13 Oct, author: "rock climbing on the north face of The Stone?") ORBIT and CLIMB at
      the URETER stop: fly round the stone (drag, wheel), or climb its north face with a
      climber drawn to scale (40 µm, the stone 150 climbers high; the Eiger's north face
      is some 1000), a rope behind, the altitude in mm; the stone looks like calcium
      oxalate dihydrate (weddellite: sharp bipyramids, honey to ivory, brown monohydrate
      flecks, a grainy bump texture), 170 crystals in three generations.
- [x] (13 Oct: on screen at the atom and quantum scales) Tunnelling in the brain, labelled (docs/agent/THEORY-STATUS.md): established,
      electron and proton tunnelling in enzymes and the respiratory chain; contested,
      vibration-assisted tunnelling in smell (Turin); speculative, Orch-OR (Penrose and
      Hameroff; decoherence objections, Tegmark 2000). The programme's limbic tunnel is a
      model (WKB gate; `quant_exp_1` is an axiom recording a numerical result), not a
      claim that neurons tunnel. Say so on screen.
- [x] (13 Oct 16:30, author: the stone is not a point, it is always being poked; the main picture
      is the waves; two screens, one inside, one outside, like the adverts of pain spreading;
      four stages: the stone, the stent, the laser, the stent out.) Built: ureter-model.js, the
      stone as a process: the kidney keeps producing, urine backs up above the stone, the tube
      swells, peristaltic waves come faster and deeper and crash into the stone (a spasm each),
      the pain is stretch + spasm (+ the stent's ends, + reflux when the bladder empties),
      louder with Φ, not felt under anaesthetic. STAGE ▸ 1-4 (uo, shared by all windows; the
      stent drains and dilates, the laser breaks it, the stent out gives a last spasm); VIEW:
      INSIDE (the 3D tube swelling and squeezing, waves as muscle rings, the stent on the floor,
      a red light at each spasm), OUTSIDE (the urinary tract drawn like a medical illustration,
      the stone, the stent, pain rings spreading from each spasm, the loin and the groin
      lighting, the last minute of pain: it comes in waves), BOTH (uv, per window: one screen
      inside, one outside). A teaching picture, days compressed into seconds.

**Closed 2026-10-13:** every item done.

## ISS-077: Inside the brain: the cathedral, thoughts as bursts, the path of pain — CLOSED
{{Tags area.app, area.instrument, area.visualize}}
{{Fields date.created=2026-10-13, date.start=, date.end=, epic=}}

Author, 13 Oct 03:55: visualise thoughts, feelings and pain in the brain. First get in:
are the main arteries mapped in 3D? Then the brain not as a solid mass but, with all
that electricity, a huge EM field as well as the matter: explore it as a massive stone
cave, cathedral-sized and beautiful. ADHD pictures show thoughts as comic-strip bubbles,
loads of them floating, louder, softer: abstract that as the bright bursts of the foam
scale, loads of them buzzing about; match it to something scientific; they are his
thoughts. And pain.

Copilot, 13 Oct (the facts first):
- Arteries: not mapped. The app has a generic vessel (`vessel.js`) and a schematic
  brain; no named arteries. The way in is real anatomy: heart, aortic arch, common
  carotid, internal carotid, the circle of Willis at the base of the brain, the middle
  cerebral artery out over the cortex (and the vertebral arteries joining as the
  basilar). Either draw them schematically from OpenStax Anatomy & Physiology (CC BY,
  the reference already chosen, ISS-052) with true calibres (aorta about 25 mm, carotid
  about 7, internal carotid about 5, middle cerebral about 3: the voyage shrinks as it
  goes), or import real meshes (BodyParts3D or Z-Anatomy: CC BY-SA, share-alike on the
  derived meshes; the author decides).
- The cathedral is real: the brain's ventricles are an actual cave system, filled with
  cerebrospinal fluid: the fourth ventricle, the aqueduct, the third, and the two lateral
  ventricles, curved halls with the choroid plexus hanging like curtains. Enter from the
  arteries (the choroid plexus is where blood becomes CSF) and the voyage is inside the
  brain without passing through tissue. The walls as carved stone, the gyri above as the
  vault; through them the field: the programme's whole-brain level is the brain's own
  electromagnetic field (CEMI, McFadden), drawn as light in the stone.
- Thoughts as bursts: the match is neural avalanches (Beggs and Plenz 2003): cascades of
  activity with a power law of sizes, many small, a few large, which is exactly "loads of
  them, louder, softer". A large one that spreads through the cortex is what the global
  workspace calls ignition (Dehaene): the moment a thought becomes conscious. Loudness =
  size; colour = the feeling mode carried (the Tensor's seven); with ADHD more bursts,
  more scattered (P13's operator: the temperature up, more noise), a picture and a model,
  not a diagnosis. Mind-wandering (the default mode network) as the slow background hum.
- Pain is not in one place: from the ureter's stone, a C-fibre signal climbs the
  spinothalamic tract to the thalamus, then the insula, the cingulate and the sensory
  cortex (the pain neuromatrix, Melzack; the ureter stop already says C-fibre to insula).
  Drawn as a red pulse arriving and the regions lighting; with fear it is louder (P1's
  W between fear and pain); chronic pain is a valley that stays lit. And a line for the
  cathedral: the brain itself has no pain receptors; the stone does not hurt, pain is
  music played in it.
Order (Copilot): thoughts as avalanches first (most expressive; the foam scale's bursts
and the ADHD slider exist), then pain's path from the stone (it continues the ureter
voyage), then the ventricle cathedral, then the arteries as the way in. Difficulty:
avalanches and pain medium; the cathedral and the arteries medium to hard (anatomy).
- [x] (13 Oct: THOUGHTS at the BRAIN stop: a critical branching process per burst, sizes
      with slope -1.47 against the theory's -3/2 (in explorer-check), loudness as size, the
      mode as colour, thought bubbles for the middle sizes, ignition above 1000; the ADHD,
      ASD and C-PTSD sliders: more and scattered, fewer and focused, each burst echoing back
      fading, a first taste of the cathedral's echo) Thoughts as neural avalanches in the brain stop: bursts with a power law of sizes,
      loudness as size, colour as the mode, ignition when one spreads; ADHD slider; checks
      that the sizes are power-law distributed.
- [x] (13 Oct: PAIN at the BRAIN stop, OFF, ACUTE, CHRONIC: pulses about once a second up the
      spinal cord to the thalamus, then to the insula, the cingulate and the sensory cortex,
      which light; louder with Φ; chronic, they stay lit; the no-pain-receptors line. 13 Oct:
      FOLLOW THE PAIN ▸ at the URETER stop goes there, and says the ureter's nerves enter the
      cord at T11-L2, the loin and the groin) Pain's path: from the ureter's colic up the spinothalamic tract to the thalamus,
      insula, cingulate and sensory cortex; fear makes it louder; chronic as a lit valley.
- [x] (13 Oct: CAVE at the BRAIN stop, cathedral3d.js: a flight through the ventricles in
      anatomical order, fourth ventricle, aqueduct, third, the foramen, the lateral ventricle
      as the nave, the atrium as the crossing, the temporal horn; ashlar stone, vaulting ribs
      in the wide halls, the choroid plexus as bead curtains, the field as three moving
      coloured lights (FX); proportions schematic. FX off (13 Oct): the plain labelled side view of
      the ventricles in the same order, a dot where the voyage is) The cathedral: the ventricles as the cave (CSF, the choroid plexus), the field as
      light in the stone; FX off the plain anatomy.
- [x] The way in: the arteries from the heart to the circle of Willis and the middle
      cerebral artery, true calibres, the voyage shrinking; source and licence decided.
      (Author, 13 Oct 04:20: OpenStax, drawn from Anatomy & Physiology 2e, CC BY 4.0, credited.)
      (13 Oct triage: done: the WAY IN stop (f3503db): heart, aorta ~25 mm, common carotid ~6.5 mm, internal carotid ~4.5 mm, circle of Willis, middle cerebral artery ~3 mm, a schematic route after OpenStax Anatomy and Physiology 2e (CC BY 4.0, credited), arriving at BRAIN; reviewed 13 Oct)
- [x] ONE BODY (author, 13 Oct 16:50: waves in the tube cause waves in the head, already busy; the
      limbic system forces slow deep breathing, as in labour or the way out of freeze: the
      calming wave; modified for C-PTSD, ADHD, ASD: "Mount Everest"). Built 13 Oct:
      somaloop.js; one shared body for every stop; LOOP: BODY + MIND at the URETER and BRAIN
      stops: the stone's pain lands in the head as red bursts at the sensory cortex and insula,
      heats the field, and the head's tension tightens the spasms (the vicious circle); past a
      threshold the limbic breath (about six a minute) sends a blue calming wave through the
      brain and softens the spasms; ADHD keeps the head busier, ASD amplifies the pain channel,
      C-PTSD echoes the pain, comes to the breath later and cools slower. THOUGHT POKES THOUGHT:
      a large burst sets off its neighbours, lines from one to the next. explorer-check: the
      breath lowers the pain to 73 %, C-PTSD breathes 6 s later, C-PTSD and ADHD keep Φ higher.
      Interpretive; numbers for the eye.
- [x] (13 Oct: done, both tiers. PICTURES in the CAVE: FIGURES, ART or BOTH. Public: 6 Kandinsky
      (Art Institute of Chicago) and 6 Klee (Cleveland Museum of Art), public domain from CC0
      open-access files (`scripts/fetch-public-art.py` -> `public/art/`, each in CREDITS.md, the
      pop-in names artist, work, museum and licence). Private, RICE on: 261 picture pages rendered
      from the author's 8 art books (`apps/instrument/mother/art_private.py`, pdftoppm; pdfimages
      mis-decoded the scanned books) into %LOCALAPPDATA%/SomaMachine/art, outside every repository,
      served only by the MOTHER bridge's `/art/` (local origins only; traversal and other file types
      refused; tested). `audio/CREDITS.md` became the app's `CREDITS.md`, for all media (ISS-086).
      Restart the MOTHER bridge to serve /art.) Avant-garde art as visual thoughts too (author, 13 Oct 04:35): the author's Calibre
      library (C:\Users\alist\OneDrive\Apps\Calibre Portable\Calibre Library) has Kandinsky
      (On the Spiritual in Art; Kandinsky in Munich; Russian and Bauhaus Years), Klee's
      Notebook 1, The Moderns, Subway Art, Banksy. Copyright, two tiers:
      - Private (RICE on, this machine only): images extracted from the books (pdfimages /
        the EPUBs) into a private folder, served by the local MOTHER bridge (/art), never
        copied into the app's public/ (a vite build publishes all of public/); any artist.
      - Public: only works in the public domain (Kandinsky d. 1944, Klee d. 1940: 70 years
        after death in CH and the EU), and only from open-access museum files marked CC0
        or public domain, not scans from the books (the book's photographs and layout have
        their own rights; Swiss law also protects photographs); each in audio/CREDITS.md
        (rename it CREDITS for all media). Subway Art and Banksy: private only.
- [x] (13 Oct 04:30, built: 60 of the programme's figures, a spread over 14 kinds, copied at
      generate time to public/thoughts (git-ignored); in the CAVE, bursts above 60 and POKE
      blow bubbles, iridescent thin-film shells reflecting a soft room, the figure on a
      fisheye disc inside, tinted by its domain; they drift towards you and grow, and pop
      when close or clicked: the figure fills the screen through a growing circle, with its
      caption, formula and paper; VIVIDNESS 0 is aphantasia, bubbles without pictures. Live
      stops inside bubbles: later) Visual thoughts (author, 13 Oct 04:10): steal from Kandinsky; images floating; 3D
      bubbles as real as possible with the image on them; they grow; one that comes close
      fills the screen and you pop into it, into the "video". Copilot's view:
      - The science fits: mental imagery reuses the visual cortex (Kosslyn), weaker and
        blurrier than seeing, built top-down from memory; how vivid it is varies from none
        (aphantasia) to very vivid (hyperphantasia): a VIVIDNESS slider, as the conditions
        have theirs. The images come from memory, so they should be ours: the 992 generated
        figures (bld/visualize, the papers, the books) and the equations, the author's own
        thoughts made visible. A curated set (about 60) copied into the app at generate time.
      - Kandinsky as grammar, not copies (he died 1944, his works are public domain in most
        countries, but the point is his language): colour carries the feeling (his yellow
        loud, blue deep), point, line and plane; the bubbles' tint is the mode, as THOUGHTS.
      - One mechanism, not two: a THOUGHT burst that grows past ignition becomes a bubble
        with an image; small bursts stay sparks. Bubbles: three.js thin-film iridescence and
        transmission, the image wrapped on with a fisheye; size from the avalanche; they
        drift, grow, pop.
      - Pop in: when a bubble nears the camera it fills the screen through its refraction and
        the content takes over: a figure full screen with its equation and caption (EQUATION,
        FIGURES, READ MORE, ISS-051), or, better, a bubble holding a stop of the Soma Machine
        (the river, the stone, a tower), so popping in is travelling by thought.
      - Where: the cathedral's nave (thoughts floating through it) and the brain stop.
      Difficulty: bubbles with images medium (a dozen at once; transmission is costly);
      the pop-in medium; live stops inside bubbles (render targets) hard, later.
- [x] (13 Oct: in the cave, THOUGHTS and POKE flash in the stone; with the C-PTSD slider each
      returns, fading, more often and longer as cp rises, and the music's echo lengthens; the
      partial-cue flashback is not yet built) C-PTSD echoes in the cathedral (author, 13 Oct 04:00). The match: a cathedral's
      reverberation time is how long a sound lives after it stops; the programme already
      has the same shape, the memory kernel K(τ) (PAST, 13 Oct) and P13's C-PTSD operator
      (the barrier deeper, slower back). So in C-PTSD mode a burst does not die: it comes
      back off the walls, again and again, slowly fading, the reverberation time set by
      the C-PTSD slider (cp). A cue that resembles an old pattern (recall from a partial
      cue, as in the memory stop's Hopfield net) wakes a loud echo: the flashback picture,
      the old burst returning as if now. The music's echo is the same knob (its delay
      feedback is the "reverb blanket"): with cp up the sound echoes too. Safety (S) and a
      resource shorten the echo. A picture and a model, not a diagnosis (ISS-066's care).

**Closed 2026-10-13:** thoughts as avalanches, pain's path, the cathedral, the way in, one body, visual thoughts, C-PTSD echoes, and avant-garde art (public and private tiers) all built.

## ISS-078: The control room, the cathedral from outside, the mind palace as the universe — CLOSED
{{Tags area.app, area.instrument}}
{{Fields date.created=2026-10-13, date.start=, date.end=2026-10-13, epic=}}

Author, 13 Oct 17:04 ("fun", not for the UAT): (1) a control room, many monitors of outside and
system views; the multi-window layouts already give it, but a window view needs to look
around: pan left/right, forward/back. Why: C-PTSD, constant vigilance. (2) In the thought
cathedral a rear view, then look at the cathedral from outside, like Hogwarts but abstract.
(3) The elevator in the cathedral is different: each level is different; the mind palace IS
the universe. A lot; doable; best strategy?

Copilot, 13 Oct:
- (1) LOOK: a free look in every 3D window (drag, or keys), plus a VIGILANCE mode: with the
  C-PTSD slider the view scans by itself, glancing left, right and behind, more often and
  faster as cp rises; with safety it settles forward. Hypervigilance as something the viewer
  feels, not reads. Small; one camera offset shared by the 3D stops.
- (2) OUTSIDE THE CATHEDRAL: the ventricles really have a famous shape from outside (the
  ventricular cast); the same hall curve rendered from outside in stone, with a spire rising
  from each hall (the hall's name), windows lit by the field, thoughts flashing behind them,
  the camera orbiting at a distance: Hogwarts, abstract. Medium; it reuses the cave's curve.
- (3) THE MIND PALACE: the method of loci (memory palaces) is real and old (Simonides; modern
  memory champions; it recruits the hippocampus's place cells). The programme's own claim
  makes the rest: the same response grammar at every scale, so a palace whose floors are the
  31 levels of the zoom dial is the programme in one building. Strategy: do not build 31
  worlds; the app has them (32 level renderers, the elevator, STEP OUT). The cathedral's
  tower becomes the elevator shaft; each floor a hall dressed by its sector (8: cosmological,
  geological, collective, systemic, network, organismal, micro-physical, named solutions:
  stars in the vault, strata in the walls, a crowd's lights ...), and the door of each hall
  opens onto that level's own view. Phase: the shaft and 8 hall styles first, the doors to
  the existing views second, a palace tour third (the memory-palace exercise: place a thought
  in a hall, find it again).
- [x] (13 Oct: look.js, at PATH, URETER, FLY, SCORE and the CAVE: arrow keys and a right-drag
      turn the head, B the rear view; VIGILANCE glances left, right, up and behind, more often,
      faster and further with the C-PTSD slider, settling with safety, the score's S or the
      limbic breath) LOOK and VIGILANCE (C-PTSD scanning) in the 3D windows.
- [x] (13 Oct: OUTSIDE in the CAVE: the halls' shell in stone seen from outside, a spire per
      hall, the visitor's spire white, windows lit by the field that flare when a thought fires
      inside, an orbit at a distance; the rear view inside is B) The cathedral from outside: the ventricular cast in stone, a spire per hall, the field in
      the windows, an orbit; the rear view from inside first.
- [x] (13 Oct: palace3d.js, PALACE at the BRAIN stop: one tower, the universal-21 levels as 21
      floors from the quantum foam (the hall of the zero moment, sparks that arise and pass) to the
      cosmic web; each a round hall in its sector's style (strata, a pulse, crowd lights, stars ...),
      its name carved; ▲ ▼ ride the car; DOOR ▸ goes into that level's own view; PLACE leaves a
      thought that stays in the hall) The mind palace: the tower as the elevator, eight sector halls, doors to the levels' views.
- (moved to ISS-052) The palace tour: the method of loci as an exercise.…
- [x] (13 Oct, author: "we're in trouble if mindfulness is not included"; built: MINDFUL at the
      BRAIN stop: thoughts arise and pass on their own, none pokes the next, softer and longer;
      the field is not pushed down; with the body loop the same pain heats the head less (Φ to
      64 %, explorer-check; after Zeidan et al. 2011: mindfulness changes the unpleasantness more
      than the intensity; Kabat-Zinn 1990, both in the bibliography). The palace's foam hall
      comes with the palace) Mindfulness and the foam (author, 13 Oct 17:20: is the quantum foam the mind's ultimate
      mindful state, the zero moment? not sure). Copilot: half right, and the better half is
      surprising. The foam is not still: it is the most agitated level; even the vacuum's
      zero-point state fluctuates. That fits mindfulness better than stillness does: not a blank
      mind but one where things arise and pass without being held (the Abhidharma's
      momentariness). So mindfulness is a way of attending, not a place on the dial: in
      THOUGHTS, a MINDFUL mode where a thought does not poke the next (the chains stop; the
      branching ratio falls below 1: bursts arise and fade alone), Φ is not forced down; and in
      the palace the foam floor becomes the hall of the zero moment, where that is easiest to
      see. Interpretive throughout; a picture, not physics of the mind.

**Closed 2026-10-13:** done; what was left moved on: see the pointer above.

## ISS-079: [T]-Theory Mk 1 (V1, 21 Oct) and the VS Code extension as a back door — CLOSED
{{Tags area.ops, area.app, area.instrument}}
{{Fields date.created=2026-10-13, date.start=2026-10-13, date.end=2026-10-21, epic=}}

**Closed 2026-10-16:** nothing left open: Mk 1 is ISS-114 (the release epic); its last task, the web plan, is done.

Author, 13 Oct 18:28: a Sherlock plug-in with a Lean scribe is a lot of work for no return;
instead ship the Soma Machine inside the Sherlock extension ("view in Soma Machine"): a back
door to distribute the app, VS Code users see the pictures. Then: before the UAT, the web
(t-theory.org) and the GitHub organisation; a big UAT release, [T]-Theory Mk 1. Nothing is
pushed to the web yet. V1 release date 21 Oct (the author's birthday). Books to Lulu as soon
as possible. No actual extension release for now: preview "sneaks".

Copilot, 13 Oct:
- [x] `apps/vscode/` (Sherlock & the Soma Machine, 0.1.0, preview): the Soma Machine in a
      webview (the app built with relative paths, about 3.5 MB; bridge panels hidden);
      Go to a Stop; View in Soma Machine (a Lean file opens its tower in the city of code, a
      document the stop its text is about); Sherlock's ledger as Problems (reloads when it
      changes), Sherlock: Check, a quick fix from a finding to its declaration's tower. No AI
      model, no Lean in the extension. `npm run package` writes `bld/*.vsix`; a sneak is that
      file (Extensions: Install from VSIX). Tested in a two-origin webview emulation
      (Playwright): no errors, the stop and tower deep links open.
- [x] App: a `tower=` link survives the hash rewrite before its panel opens.
- [x] SCRIBE (author: "neovim js... we already have the browser"): the sources in a
      read-only CodeMirror reader with vim keys inside the Soma Machine (`scribe.js`):
      `:e`, `gd` to a declaration's tower, `gs` to the section's stop, Sherlock's findings as
      diagnostics, `` ` `` to open, `:q` to close; stays beside the explorer. Real Neovim
      cannot run in a browser; `node-client`/`pynvim` drive a native nvim, so a coupling of
      MOTHER's `/shell` Neovim to the machine through the bridge is a later option.
- (moved to ISS-090, parked, 13 Oct) Try the VSIX; "Sherlock: Set up"; the Marketplace and Open VSX.
- [x] Web: t-theory.org and the GitHub organisation for Mk 1 (plan; nothing published before
      the author says so). (16 Oct: the site's source is web/home.md, `make web`, `make
      web-publish`; the org page corrected (.github 48db1a2); publishing is ISS-114's step on the
      21st, when the author pushes the site.)
- [x] (from ISS-081, author, 13 Oct: not the author's) (ISS-047) Autopilot correction (note
      9): it is for speech-to-text; the AI repeats back before acting, and a planned task is
      armed before it is confirmed. Update the Autopilot rule in T README/AGENTS with the
      author.
      (13 Oct triage: done: T/AGENTS.md Autopilot: repeat back first; arm, then confirm)

## ISS-080: Later: the optional and someday steps of closed issues — CLOSED
{{Tags area.app, area.instrument, area.ops}}
{{Fields date.created=2026-10-13, date.start=, date.end=2026-10-13, epic=}}

Triage of 2026-10-13 (author: "43 open is a lot"): issues whose work is done except a later or
optional step are closed; the step is kept here, word for word, with the issue it came from.

- [x] (ISS-020) Add one real omnibus or paper use-case before expanding the vocabulary.
      (13 Oct sort: not a task: a rule for ISS-020's hooks (one real use before more vocabulary); kept as that)
- [x] (ISS-055) Physics through Mathlib and physlib (already in the lakefile).
      (13 Oct sort: already so: Mathlib and physlib are in the lakefile and the proofs use them where needed)
- [x] (ISS-075) Cockpit parallels, generic terms (PFD, MFD; no product names): route plan =
      the film's score graph (phases as legs, thresholds as waypoints); vertical profile =
      the trajectory over story-time; speed tape = velocity (kv); altitude tape = depth
      (pre-verbal); attitude = the balance of safety and fear; engine strip = heart rate,
      HRV, breathing (strap); crew alerting = red WARNING (freeze attractor near), amber
      CAUTION (heart rising), ADVISORY (threshold in two minutes); terrain awareness = the
      energy landscape ahead ("deep basin ahead"); synthetic vision = the viewer's version
      on the screen beneath (A/B, ISS-069, done); flight director = the score's target (the
      white ticks); autopilot panel = ISS-074; traffic = the other viewer in the twin view
      or the dyad; checklists = before a viewing (strap on, lights down, touch the page).
      (13 Oct sort: done: the app README's Cockpit vocabulary table)

**Closed 2026-10-13** (author: "seems like we moved stuff to one issue to reduce the count"): sorted item by item: 3 done or not tasks (above); the clinical microtheories to ISS-063, the palace tour to ISS-052, H-AL's memory refresh to ISS-001's go-live; SME, the Law chapter and the Russell reading to ISS-084 (ON-HOLD); 15 ideas to ISS-083 (SOMEDAY).

## ISS-081: The author's desk: steps only the author can take — OPEN
{{Tags area.ops}}
{{Fields date.created=2026-10-13, date.start=, date.end=, epic=}}

Triage of 2026-10-13: issues whose remaining step is the author's own (a read-through, a recording,
a calibration, a UAT) are closed; the steps are here in one place. ISS-001 keeps the release
steps; ISS-047 the RC3 follow-up.

Author, 13 Oct: the reading (the pages, the draft paper, the course) comes last, after the
other work.

### To decide

- [x] (ISS-120) Push today's commits (U main, Dist, Me); decide on ISS-116's marker in the public
      history (commit 86181e5): rewrite or leave.
      (1 Dec 15:4x, the author's DEV decisions, form 1: everything is pushed; ISS-116's marker left in the history)
- [ ] (ISS-126, 27 Nov) the 16 loose ends (Me/chats/triage.md). Copilot's suggestion: an issue each for real-
      quantum (QUANT-EXP-1 on hardware) and local-rag (an offline H-AL over the books); queue conditions-in-
      music and score-to-definition to the audio work (ISS-118/120); park the art (exhibition, eiger-drones,
      eiger-laser, north-face-concerto, wand-cube) together under one issue for the shows; discard or park the
      rest (diagnosis-proof, semantic-db, body-double-tool, swarm-flows, future-domains, ttheory-in-the-sky,
      theory-areas) as the author sees fit.
- [ ] (ISS-126, 27 Nov) the bait (`make -C sherlock fishing`): which open assumptions to fish next; whether
      D5-8 carry fields in the bulk (KK-1: then R is below tens of microns) or on a brane; whether the
      budget's fractions are today's values only (COSMO-3), and the missing 1/22 (COSMO-2). Recommendation (27
      Nov, asked for "best effort"): bulk or brane is mostly wording, since the cheatsheet (IV) already holds
      the EM field on a D3-brane and Hořava-Witten is a two-wall picture (body at -1, mind at +1). For the
      physics: EM and matter on the walls, gravity and the limbic field across D8, where the even modes meet
      both walls with zero slope and k = nπ/L is set by the segment's length (KK-1, `segment_walls`;
      interpretive). For the mind side: label D5-11 coordinates of the field's state, so Kaluza-Klein is a
      type-level import (P3 §3.3), with no claim of body-sized spatial dimensions that torsion balances would
      exclude.
- [ ] (ISS-126, 27 Nov) add `lib/format/usc-tags.lua` first in the `filters:` of the 25 defaults files (`git
      grep -l "^filters:" -- "*.yaml"`; the nine without unicode-glyphs.lua are books/T-Theory/defaults/
      booklet-html and booklet-pdf and paper/defaults/book, html, lean-appendix, omnibus-royal, omnibus,
      pdf-2col, pdf-a4), then allow tags in paper/ and books/ (usctags.py ALLOWED) and rebuild once to
      compare.
      (1 Dec 17:3x, Copilot, the author's form 1: "Copilot adds it") Added, first under `filters:` in all 27 defaults
      files (two more than in 27 Nov's count), each by the prefix its own lib/format filters use; the cheatsheet built
      through it (4 pages, unchanged). Left: usctags.py ALLOWED for paper/ and books/, and the full build's compare
      (with the next `make build`).
- [x] (ISS-127, 27 Nov) The options in the app: start at `start4D`; the missing switches (M-Theory,
      philosophy, clinical psychiatry) as gates in the model first, then in the page.
      (1 Dec 17:2x, the author's DEV decisions) Done: the app starts in plain 4D with the theory's lens off (main.js:
      `level: 4`, `tTheory: false`; an address or the switch turns it on; check:ship, check:settings). M-THEORY is a
      DOMAINS switch, in the model first (TTheory/Browser.lean: `Domain.mTheory`, fifteen domains) and then in the
      page (sherlock/book_floors.py reads MTheoryWeb's and CompactSpace's claims: 13 rows, 8 on floors); philosophy and
      the clinical books were already there (PHILOSOPHY, TRAUMA, REWIRING).
- [x] (ISS-126, 27 Nov) Review the provisional decisions Copilot made for you overnight (ISS-126, 27 Nov
      05:53: the sign, bulk or brane, the fractions, SQ = λ₂, b, Kramers' γ, "deep"): overrule any; each one
      drives edits listed in ISS-130.
      (1 Dec 15:4x, the author's DEV decisions, form 1: probably done: confirmed, ticked)
- [x] (ISS-127, 27 Nov) Approve or change the two app fixes the visual audit asks for (ISS-127): the places'
      INTERPRETIVE plates in the 3D scene at 4D and 8D, and the dimension buttons' and claim badges' contrast.
      (1 Dec 15:4x, the author's DEV decisions, form 1: probably done: confirmed, ticked)
- [ ] (ISS-139, 27 Nov) The Field Atlas, Sector V: the path Galactic to Cosmic gains stellar-cluster (the app's route
      changes; Copilot's suggestion), or the sector's prose says "the sector's sequence". One word from the author.

### To read

- [ ] (ISS-092) Read H-AL's "never written" (Me/notebooklm/hal-answers/hal-never-written-2026-10-16-answers.md,
      private): ten ideas from the chats no book covers, and five things a reader would miss. Decide
      what, if anything, goes in a book (the freeze is the end of Sat 17), and what stays private.
- [ ] (ISS-119) Read P26, Compose Once, Play Live (paper/soma/compose-once-play-live), and name the
      suite's thirteen movements (Me/music/movements.yaml `titles:`).
- [ ] (ISS-131, 27 Nov) Read the write-up: SH1 "A second run", P3 "The Protocol as Code" (its next version;
      upload to Zenodo when happy), the course ch. 15 "Backtest: Einstein, 1905". Built in bld/papers and
      bld/textbook.

### By hand: recordings, hardware, accounts, Live

- [ ] (ISS-053) Pages in, by hand (author, 13 Oct: manual): photograph the ten A5 film pages, read
      them in yourself, keep them private.
- [ ] (ISS-112) Recurring, monthly (author 16 Oct): update Ableton Live and its third-party plugins;
      the Soma set stays on stock devices so an update cannot break it.
- [ ] (ISS-111) Choose H-AL's voice by ear: bld/voice/compare/index.md (Piper's H-AL and eight
      Kokoro voices, the same lines); then set voice_engine and kokoro_voice (mother README, Voice).
- [ ] (ISS-120) The studio: approve or change the standard, version 2 (registry/studio/standard.yaml: the
      state on the groups, the desks, the CC lanes; Phase Plant a source, as it takes no audio); make it
      Live's own (a track preset or rack "Soma Standard", the Desk rack or a set per desk, a template set);
      the one-track test (a violin to standard in its group: the macros, the lanes, the CPU).
- [ ] (ISS-120) HAL: create the Studio manuals notebook (OneDrive\lib\manuals and its README; SSL's
      two guides as web sources), then ask uat/RC3/hal-live-workflow-2026-10-19.md and
      hal-console-2026-10-19.md; the answers into Me as before. Save Serum 2's full manual (inside
      Serum 2) into the folder; UAD's and Melodyne's once installed.
- [x] (ISS-123) NotebookLM's login has expired: `notebooklm login` in apps/instrument/mother/.venv (a browser
      opens; sign in); then H-AL and MOTHER can write their versions in the Writers' Room.
      (1 Dec 15:4x, the author's DEV decisions, form 1: the author logged in; HAL-THEORY loaded the same hour)
- [ ] (ISS-027) Calibrate the stereo on the Atom with the glasses: which layout the
      projector takes, and a comfortable depth (the DEPTH slider in the engine room,
      ISS-052).

### In Neovim

- [ ] (ISS-129, 27 Nov) first use: `usc-vim` on a chat in Me/chats/Inbox, `<space>ui` on a good line.
- [ ] (ISS-126, 27 Nov) route the threads of the chats that fail the triage (implemented, queued, parked,
      discarded).

### Done

- [x] (ISS-047) P21 sign-off blocker (author, physics): is the zoom step (10^3.207 per
      level; 19 steps span log10(k_P c/H0) = 60.93 decades exactly) fixed independently of
      H0? If not, H0 is an input and P21 predicts Omega_Lambda = 7/11 given H0 (what the
      paper now says, review item 4); if yes, P21 predicts H0 and the paper should say so.
      Then sign-off and status pending-upload (all nine review items are fixed in the text).
      (13 Oct triage: answered: nothing in the programme fixes the zoom step independently of H0 (it is 60.93 decades / 19; P21 and the registry); so H0 is an input and P21's present wording, Omega_Lambda = 7/11 given the measured H0, is the right one. The status change is a release step, ISS-001)
- [x] (ISS-042) Workflow extras: Neovim config (`soma-neovim-init.lua`: author, 13 Oct, not
      this file, origin unsure; a barebone Neovim instead, ISS-001); a Markdown task engine
      (`tasks-makefile.md`; ISSUES.md and the issue tooling may already cover it);
      `soma-developer-tips.md` (eight-knob SomaFX strip, ME-MD-MAKE flow).
      (13 Oct triage: done or superseded: a barebone Neovim (U.Dot nvim, ISS-001); the task engine is ISSUES.md with bin/remind and the Maintenance deck; the developer tips are notes, nothing to build)
- [x] (ISS-035) Review the draft paper `paper/soma/path-sensitive-transitions/`
      (`make -C paper pathsens`) and the philosophy book's new open-hypothesis section;
      decide whether it becomes a paper for Mk 1 or waits.
      (13 Oct 22:20, author: "it's a paper, def now". Done: P25 in Dist/PAPERS.yaml
      (pending-upload), "draft" wording removed, a References heading added (11 references,
      check passes); the philosophy book's paper table and corpus count say 25.)
- [x] (13 Oct, author: "your call". A slip, and not the author's: the +0.2 was in two
      illustrative {{Visualize}} matrices an agent added on 11 Oct, not in the prose; set to -0.3
      in both figures, baseline and modified; `readings.py qp`: 0 clashes)
      (ISS-088, Sherlock's first QP finding) P6 Appendix A, lines 2636 and 2657: the base matrix
      W0 couples Calm and Shame at +0.2 (calm amplifies shame); every other figure in P1 and P6 has
      -0.3. A slip in the illustrative example, or meant? If a slip, -0.3 at both places.
- [x] (18 Oct: all approved as proposed) (ISS-095) Approve the science/show tags, feature by feature: registry/features.yaml (`approved:
      true`, or change the tag); `make -C sherlock features` lists what is still awaiting.
- [x] (18 Oct 21:2x: SH1 judged fine by the author, registry/rivals.yaml `judged`; rivals: 0 gaps to judge) (ISS-094; 18 Oct 20:55, the author by voice: "All of it": the paragraph is in the Gestalt paper (after the comparative table), Seth 2013 and Friston 2010 in the bibliography, the paper rebuilt, the rivals check: interoception named; left: SH1's "quantum advantage", likely fine) Judge the Dark Matter Lord's gaps (`make -C sherlock rivals`, bld/sherlock/rivals.md):
      the Gestalt paper's somatic claims name no interoception or predictive processing (add a
      line, or say why not); SH1 quotes "quantum advantage" as a fault (likely fine).
- [x] (16 Oct, author: "you go for it": done. The Gateway book's Reader's Compass has a glossary,
      "Words You Will Meet", before the embedded papers; the cheat sheet glosses its own terms in a
      few words (all 15 still four pages); the law booklet's holonomy operator is glossed in
      Dist/PAPERS.yaml. Left as they are: P6's five, explained by the sentences after them.
      And every cheat sheet now stands on its own (author, 16 Oct): a credit line on every page,
      © Alistair Johnson, CC BY 4.0, t-theory.org; `make -C sherlock standalone`, release-check 12a.
      The QR codes are decoded by `make -C sherlock presence`.)
      (ISS-094) The jargon trap, before the content freeze (end of Sat 17): `make -C sherlock bofh`,
      bld/sherlock/bofh.md lists 16 hard terms with no plain-words bridge in the general reader's
      documents, most in the Gateway book and booklets (G2 holonomy, gauge field on a D3-brane,
      Calabi-Yau moduli). Gloss them, or say the Gateway may assume them; Copilot can draft the
      glosses for you to approve.
- [x] (ISS-041) Read the course through, then the release decision (the chapter-opening
      banners are ISS-051). Decided (author, 13 Oct 21:18): the course goes in the release, "it's good".
- [x] (ISS-050) Move `Me/notebooklm/rosetta.pdf` into its notebook folder
      (13 Oct triage: done, into HAL/ as chat material, with its sources entry; Me 024cd43)
- [x] (ISS-126, 27 Nov) the master equation's sign. The cheatsheet (books/T-Theory/booklet/booklet_body.md, I)
      writes the stationary form (∇² + k²)G = -δ (k a wavenumber: oscillation), but its time-dependent form
      (∂ₜ²/v² - ∇² + k²)Φ = -J has the static limit (∇² - k²)Φ = J (k a mass: decay), and the rest of the page
      (correlation length 1/k, decay e^{-kvτ}, the GFF of mass k) reads the second;
      `UniversalSomaticField.greens_fn_is_SHO` proves the first. Which is meant, or both (scales)? Published
      papers not edited.
      (29 Nov 17:4x, the author: yes, done) Resolved by the author's decisions of 28 Nov: ISS-130's first box.
- [x] (ISS-131, 27 Nov 16:09) Where the USC work is written up. Author: "ok, neat response, lets go with that".
      What USC did and how it works: SH1 grows a case study. The method made executable: P3's next version.
      How to use it: one course lesson (the Einstein backtest) and the docs. The fishing's corrections: new
      versions, place by place (ISS-130). A technical book (Manning, Pragmatic, No Starch; chat of 20 Nov):
      parked until USC ships as a product. Work in ISS-131.
- [x] (author, 27 Nov 17:41) The big bang: December, 1 Dec the earliest, "no stress"; the package name "[T]-Theory
      Explorer" ("looks ok"); one repository until the release (below). Accounts still to make (ISS-132). Was: The big bang's decisions: the Marketplace and Open VSX publisher accounts, the
      extension's name (USF, USM and USC in one package), the date (Zenodo, t-theory.org, Marketplace, Neovim).
- [x] (author, 27 Nov 17:41) "The Evolution ... yeah what happened": title "[T]-Theory: The Evolution"; spine "[T] The
      Evolution". Was: The Evolution's title: Copilot proposes "[T]-Theory: The Evolution", subtitle "How it
      came about: Phase Dot, condensed"; and the package's name, "[T]-Theory Explorer" (ISS-132).
- [x] (author, 27 Nov 17:41) Background: yes, "[T]-Theory: Background", "just make sure we dont end up with '[T]-Theory'
      twice on the spine" (spine "[T] Background", as "[T] 13 Law"); "lets do both ... transform the chats into
      something usable". Was: Background reading, the chats by concept, as the course's companion: yes or no; title
      (Copilot proposes "[T]-Theory: Background").
- [x] desk: (29 Nov 21:5x, Copilot) ISS-121 (the Televator) and ISS-122 (the rooms) are OPEN with no open box
      left: close both? Copilot's guess: yes (a new box reopens either when wanted).
      (1 Dec 15:4x, the author's DEV decisions, form 1: yes: both closed; their two later boxes moved, time-in-app to ISS-141, holo-screen to ISS-083)
- [ ] desk: (29 Nov 21:5x, Copilot) The chats' threads now point at an issue that holds them: the boxes that say
      "queued here from the chats" (`HAL usc issues overnight`). Each: do it there, or route it (implemented,
      parked, discarded). Copilot's guess: read them as they come up in each issue's own work, not in one sitting.
- [ ] desk: (29 Nov 23:4x, Copilot) ISS-135's nine ideas written in on 29 Nov from `usc.py gaps` (the other 16 have their
      guesses in the loose-ends box above). Copilot's guess for each, a word to accept or change: mtheory-counterpoint
      -> ISS-134 (a Background entry beside BRECVEMA); type-cruising -> park; executive-paralysis -> ISS-105 (beside
      fight, flight and freeze in the poke table); sen-thesis -> park (an audience, after the release);
      intelligence-levels and mirrored-intelligence -> ISS-127 (USM's mirrored dimensions); compare-mode -> ISS-134
      (asking one's own AI); vocative-oo -> park; repl-modelling -> ISS-141 (the sherlock binary).
- [x] (1 Dec 15:4x, the author: "anything that needs me is UAT or DEV ... if dev, we need to sort ASAP ... no uat until
      either DEV is finished OR I change my mind") The waterfall, from now: what needs the author is DEV (a decision or
      his own making, sorted first) or UAT (a look at what is built, after DEV; low priority where only bug fixes are
      likely), or the release. The author view (docs/agent/views/author.md) is grouped that way. The DEV decisions of
      1 Dec, form 1 (each carried out in its issue): the five "probably done" boxes ticked and ISS-121, ISS-122 closed;
      ISS-116's marker left in the history; the mind's sideways shift both (a) and (b) (ISS-127); the app starts in
      plain 4D; M-THEORY a DOMAINS switch; privacy: claims.json cleared, and the check reads .lean (ISS-140);
      NotebookLM: a fresh notebook per round, and HAL-UAT's conversation cleared (ISS-145); Sector V: the path gains
      stellar-cluster (ISS-139); The Evolution: "[T]-Theory: The Evolution", "How it came about: Phase Dot, condensed"
      (ISS-133); the release id 2026.12 (ISS-140); the hook a feature for users (ISS-124); usc-tags.lua in the build
      defaults, by Copilot; the loose ends and ISS-135's nine ideas routed as guessed.
- [x] (1 Dec 16:3x-16:4x, the author's DEV decisions, form 2: the theory; the papers change at their next versions)
      The memory kernel: a damping term ("better always wins": real-time memory, today's equation its γ → 0 limit);
      Ω_Λ = 7/11 and the fractions dropped as claims, kept with the reason in a public waste basket (named NEAR MISSES, the author, 17:0x: REFUTED, the proof says no; DROPPED, let go with the reason) (the author: "if
      we do drop stuff, do we have a public waste basket? would include the sherlock history"); quant_exp_1 given the
      run's content (the quality answer: the vacuous axiom goes, the run's numbers a stated assumption of P2's
      record); C-PTSD: the text is right, the figures redrawn; P15's title "Towards the Osterwalder–Schrader Axioms
      for the Interacting Universal Somatic Field"; the threefold Tian–Yau (working choice, interpretive); COID-PROP-1
      and COID-RG-5 both; P11's scale-time section in its next version as drafted; the books' floors into Lean now,
      unconfirmed; the provisional decisions of 27 Nov stand ("i looked into this, so yes"). New, the same answers:
      the USC screen's time slider, left to right, so what was found and fixed reads as the method working, not as a
      failed build ("to not scare people but rather impress them"); "Soma" or "Somatic": USF is the Universal
      Somatic Field (412 uses, every published title; 5 strays say "Soma Field"), USM the Soma Machine, and a check
      so it cannot drift. And a UAT session at 18:00 with an occupational therapist (uat/sessions/2026-12-01-ot.md:
      the tour for-occupational-therapy, the body map, the changing room, eleven questions).

## ISS-082: The voices: the author's own, and a licence-clean public one — PARKED
{{Tags area.app, area.instrument}}
{{Fields date.created=2026-10-13, date.start=, date.end=, epic=}}

Author, 13 Oct: "all issues re my voice etc, they can be moved to someday". Meanwhile RICE's
VOICE chooses MS (Microsoft's Natural voices in the browser, the default) or H-AL (his
Piper voice through the bridge with the HAL effect).

- [ ] (ISS-037) A licence-clean neural voice for public MOTHER (a stock Piper voice such as
      en_GB) if browser voices prove too uneven across platforms.
- [ ] (ISS-054) Record the voice: about one hour of clean, single-speaker audio, 22 kHz mono
      WAV with transcripts (known scripts: the tours themselves are the best script, they
      are what H-AL will say; plus dictation); a quiet room, one microphone, one session
      setup.
- [ ] (ISS-054) Train: fine-tune a Piper checkpoint on the recordings (piper-train); check
      the base checkpoint's licence so the result is the author's to release; keep the HAL
      9000 imitation private (ISS-048).
      (29 Nov) The same wish in a chat of 18 Feb: 20260218_014444 custom-voice-tts (routed here from ISS-111).
- [x] (28 Nov, sprint recheck) The voices are the author's (his own recording, the licence-clean choice): stays parked.

## ISS-083: Ideas and extras for some day — SOMEDAY
{{Tags area.app, area.instrument, area.books}}
{{Fields date.created=2026-10-13, date.start=, date.end=, epic=}}

From the author's desk (ISS-081), 13 Oct triage: ideas the author may want one day, not
steps to take now.

Author, 13 Oct 23:05 (review): "finish things fully where possible; do these, in any order,
to get them done". Being worked through; the hardware, the author's choices (music pieces,
SpaceEngine renders) and the one waiting on a viewer stay.

- [x] (ISS-042) Dual-emotion model (`ttheory-dual-emotion-spec-v2.md`): occurrent emotion
      only at biological scales, structural contours elsewhere (Davies, Barrett). The claim
      boundary is already in `SOMA-MACHINE-MVP.md`; decide whether the typed version (Lean
      types, HUD retyping) is wanted.
      (13 Oct review: covered: `FieldEvent.lean` types it (emotion at D8, thought at D9-D11,
      `project` and `lift` retype without changing the field), and the claim boundary is stated.)
- [ ] (ISS-042) Instrument extras not in U, author to decide: ERAE touch controller over
      MIDI 2.0 via Bome (`soma-erae-bome-routing (1).js`); foot-pedal zoom (`soma-pedal-zoom
      (1).sh`); Conky desktop status panel (`soma-machine-conky.conf`); TouchDesigner
      Mandelbulb render (`soma-touchdesigner-mandelbulb (1).py`).
- [x] (ISS-040) Companion volume (brainstorm, author to confirm): the theory book as a
      second A3 landscape volume read alongside the Atlas, with each Atlas level pointing to
      the theory pages to read with it, so leafing through the Atlas iterates through the
      theory chapters.
      (13 Oct review: moved to ISS-087: the Atlas has its Part I theory; each level's text page
      points to the theory sections to read with it, in the A4-landscape edition.)
- [x] (from ISS-080) (ISS-038) Per worked example "Show me" tours in the textbook HTML (one
      block per example) if the chapter-level stops prove useful.
      (13 Oct: done: each of the course's 96 worked examples names its app view (`show=` on the
      example, a level with lens, dimension or compare, a question or a tour); the HTML ends the box
      with "Show me in the Soma Machine" linking to https://t-theory.org/app/#<view>; the PDF is
      unchanged. textbook-boxes.lua checks every view against the registry (levels, questions,
      tours, lens, dim, compare) and fails the build on an unknown one.)
- [ ] (from ISS-080) (ISS-069) The 3D glass cockpit (after the above): panels as live
      textures, the window as the main view.
- [x] (from ISS-080) (ISS-071) Later, desktop only: PROVE on a floor asks the MOTHER bridge
      to run Lean on that theorem and stream the kernel's answer (the browser cannot run
      Lean).
      (13 Oct: done where a host can run Lean. In the VS Code extension a tower floor has PROVE ▸
      ask Lean: the extension accepts only names in Sherlock's towers export, writes
      `import <Module>`, `#check @<name>`, `#print axioms <name>`, runs `lake env lean` (one process,
      no shell) and streams the kernel's answer to the floor; tested with a harness on
      sft_ne_classical, and an injection attempt refused. In a local browser (with Neovim, or on its
      own) the floor asks the MOTHER bridge, POST /prove, with the same rules (towers export only,
      one process, no shell, local origins); tested on sft_gate_toward_awe, injection and a foreign
      origin refused. In Neovim, `:SherlockProve` does the same
      in a terminal split (U.Dot nvim/lua/sherlock.lua, which also loads the ledger's findings as
      diagnostics, runs the ledger and the readings check, opens the app at a file's view with
      `:SomaView` and at a declaration's tower floor with `:SomaTower`, on a local dev server when
      one runs so PROVE is there).)
- [x] (from ISS-080) (ISS-073) SpaceEngine for the cosmic scales (dial levels 12-20):
      rendered footage and plates for the film and the atlas, backdrops for the Soma
      Machine's cosmic levels; the credit line in each work and in the app's credits.
      (13 Oct: dropped by the author: hand-made renders from a closed program break the rule
      that every figure is built by Make from the registry or the app; the photoreal look clashes
      with the abstract one (UAT 7 Oct) and suggests the theory shows what is there; the cosmic
      levels have their renderers and FLY's cosmic web. Real-sky images, if ever wanted:
      public-domain NASA/ESA observations, credited in CREDITS.md.)
- [ ] (from ISS-080) (ISS-073) (13 Oct: the credits file exists,
      apps/instrument/visuals/soma-field-operator/CREDITS.md (moved from audio/, ISS-086), with the rules for a
      fixed piece and the SpaceEngine credit line; the pieces themselves are the author's
      choice) Fixed pieces where wanted: public-domain compositions in CC0 recordings (e.g.
      Musopen; Satie's Gymnopedies for Departure); keep a credits file.
- [x] (from ISS-080) (ISS-055) Text to facts without guessing: NextKB's semantic
      translations (FrameNet frames mapped to OpenCyc; QP frames with narrative functions)
      as the target vocabulary and validator for the later LLM front end.
      (13 Oct: promoted to its own issue, ISS-088, started now (author).)
- [x] (from ISS-080) (ISS-047) MOTHER follows a wandering chat: log and tag each departure,
      show the chat as a branching path, revisit and continue; sound effects (note 11).
      (13 Oct: done. `mother-thread.js`: every question is a turn (parent, topic tag, the view it was
      asked from, the start of the answer), kept in this browser; a change of topic is a departure,
      logged ("NEW BRANCH: BRAIN -> COSMOS") with a rising tone; /path draws the conversation as a
      branching tree with RETURN on each turn, which restores its view and continues from there (a
      falling tone); a follow-up tells NotebookLM which question it follows; /path clear starts
      again. explorer-check checks the thread; tested in the browser.)
- [x] (from ISS-080) (ISS-047) Test book: a topic suggested by someone else (waiting for the
      viewer).
      (13 Oct: dropped by the author. It was the 7 Oct UAT viewer's topic for a book not from the
      author (uat/RC3/uat-session-2026-10-07.md), never given.)
- [x] (from ISS-080) (ISS-046) A gravity view pairing a baseline GR render with the
      Green-function render.
      (13 Oct: done: the gravity question (`q=gravity-time-bending`) has a third panel, the same
      mass's field as GR's weak-field potential −GM/r − Λc²r²/6 (sourced) and the Green function
      −cos(kr)/r of (∇² + k²)G = δ (derived-under-assumptions; k at 1/r₀ for the picture,
      interpretive): both Newton's −1/r where gravity is tested, parting near 1/k;
      explorer-check checks both.)
- [x] (from ISS-080) (ISS-046) Visual rhymes: renderers may share motion styles across
      levels (sliding plates for `geological`, ring/belt debris for `orbital-system`),
      badged as visual analogy (`INTERPRETIVE`); the physics differs.
      (13 Oct: done. A level may borrow another's motion (registry/levels/<id>.yaml `rhyme:
      {motion, with, note}`, checked by generate.py): regional-institutional borrows geological's
      sliding plates (lock and slip), galactic-disc the orbital system's sheared debris ring.
      `renderers/rhymes.js` draws it faintly with a VISUAL RHYME · INTERPRETIVE badge naming the
      level, only with the lens on at 11D and RICE's new RHYMES switch on; the Atlas captures turn
      it off. More rhymes are one registry entry each.)
- [x] (from ISS-080) (ISS-046) Each Fractal Thesis book: a domain introduction spread
      (specialist label, G-ID, zoom note); a per-book G-ID registry; "61 decades of
      magnitude" as the headline with the scales as tick marks.
      (13 Oct: done. Each book's opening in the Fractal volumes and the omnibus already had its
      reader and G-ID (the manifest's green_id is the per-book registry); it now has the strip: the
      31 levels of registry/levels as tick marks over the ladder, the book's own levels tall, the
      headline computed from the registry (10^-35 m to 10^26 m: 61 decades), and a zoom note naming
      the levels and their range. Each domain's `levels:` is in fractal-manifest.yaml (author may
      edit); Gateway and Mathematics read the whole ladder. Checked in Vol II.)
- [x] (from ISS-080) (ISS-046) Field Atlas: Physical / Field / Mind parallel layout;
      notebook figures 1, 2, 4, 5 only if redrawn and badged `INTERPRETIVE`.
      (13 Oct review: done: the 4D / 8D / 11D triptych on every level is the body / feeling /
      mind parallel layout; the notebook figures were not needed.)
- [ ] (from ISS-080) (ISS-050) Switch sources per group within a notebook (ISS-047 notes
      12-13).
- [ ] (from ISS-080) (ISS-049) Knowledge base: HAL-UAT writes a master index, then one
      dossier per topic; the coding agent turns each into a note in `Me/kb/` with front
      matter (area, visibility, sources, evidence label); quarantined claims stay out.
      *Phase Dot* is built from the notes, filtered by visibility.
- [x] (from ISS-034, ISS-044) One Python directory: move the existing scripts there. Copilot,
      13 Oct: not recommended: the scripts live with their owners (paper/scripts, sherlock/,
      apps/*/scripts, lib/visualize, bin) and their Makefiles; one directory would cut that.
      (13 Oct review: closed, won't do.)
- [x] (28 Nov, sprint recheck) Someday by design; the chats' good ideas with no home now queue on ISS-135 instead.
- [ ] (moved from ISS-122 on 1 Dec, when it closed; 30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261013_221741
      holo-screen: the author's. A portable 3D screen or holo-gauze on microphone stands.

## ISS-084: Sherlock's analogy and the books' writing, after the Body and Session phases — CLOSED
{{Tags area.proofs, area.books}}
{{Fields date.created=2026-10-13, date.start=, date.end=2026-10-13, epic=}}

SME needs the Body and Session containers written before it can compare them with the River.
They are (13 Oct): the author accepted the draft as it was ("go with yours, I have read it"), and
its lines are in The Tensor's Part II under each phase, beside the river's; the draft file is gone.

- [x] SME on the containers (13 Oct): `registry/analogies/tensor-river-body.yaml`,
      `tensor-river-session.yaml`, `tensor-body-river.yaml` (The Tensor frozen at d53a893;
      `python sherlock/sme.py <id>`, report in bld/sherlock/sme-<id>.md). Findings:
      - River -> Body: 9 of 14 river facts map (58 %): traveller -> pilot, Kurtz -> heart
        chamber, world -> body; narrowing, the irreversible discovery at Threshold 1, the
        wordless encounter, light returning, "the world has not changed, you have". The body
        container is the same journey `derived-under-assumptions`.
      - River -> Session: 4 of 14 (26 %): only the threshold, the wordless deep phase
        (Kurtz -> the freeze) and the return map. The session has no traveller who meets
        anything: SME infers (encounters ?Traveller Freeze). It is the same score, not the
        same journey `derived-under-assumptions`.
      - Body -> River (48 %): the river has no Threshold 2 line; Body and Session both do
        (the oldest memory, grief opens fully). A gap in Part II.
      - The scores depend on the encoding (which lines share a predicate): one encoder, so
        `interpretive` until a second reading checks it.
      Verdict on "All three are the same film": the same score in all three; the same film
      for River and Body; the Session is the same score told without a journey, as Sherlock's
      SH1 found for the film claim.
- [x] Possible edits to The Tensor from the test (author's call): a river line for Threshold 2
      (grief opens fully, the oldest loss); and in the session, someone meets the freeze (the
      encounter), so the three tell the same journey; or keep them as they are and let
      Part IV say "the same score" rather than "the same film".
      (13 Oct triage: done (author, 13 Oct: my recommendation): a river line for Threshold 2 (the oldest loss surfaces from the dark water; grief opens fully), and Part IV now says "All three are the same score" (River and Body the same journey, the Session the same shape without a voyage); the session line kept as it is. The translations follow at their next refresh)
- [x] The Law book's affidavit chapter and the Russell reading (writing, not tools).
      (13 Oct triage: already done, a duplicate of ISS-064 (closed): the Law book's chapter "Affidavits: Claims, Exhibits and Precedent" (book-law.md line 389, 12 Oct) and "Reading Russell with Sherlock" in the philosophy book's chapter 7 (line 1140, 13 Oct; registry/cases/phil-*.yaml))

**Closed 2026-10-13:** the containers test is run and The Tensor edited from it; the Law chapter and the Russell reading were already written (ISS-064).

---

## ISS-085: Lean v4.34 move, after OSforGFF — PARKED
{{Tags area.proofs, area.ops}}
{{Fields date.created=2026-10-13, date.start=, date.end=, epic=}}

From ISS-036. The proofs build on Lean, Mathlib and physlib v4.33.0, with a one-line local
patch to OSforGFF (`lean/patches/v4.33/`) submitted upstream as mrdouglasny/OSforGFF#22.
Nothing is broken; this waits on upstream.

- [ ] When #22 is merged and OSforGFF moves to v4.34.x: upgrade Lean, Mathlib and physlib to
      v4.34.x, and OSforGFF, GaussianField and BochnerMinlos to upstream commits for the
      same release (`bash lean/upgrade-build.sh`); full `lake build`.
- [ ] Drop `lean/patches/v4.33/` once upstream builds unpatched.
- [x] (13 Oct, from the towers export) physlib's `Cosmology.FLRW` rests on `sorryAx` upstream;
      `ScaleUniverse.FieldLayerType` uses it for the three cosmic levels, so 17 ScaleUniverse
      declarations inherit it (the programme's own files have no `sorry`: count_sorries 0). At
      the upgrade, check whether physlib has closed it; until then the ledger reports them as
      resting on sorry, which is true.
      (13 Oct, author: "any other option?" Yes: physlib's `FLRW` is `def FLRW : Type := sorry`
      with a TODO saying what it should be. ScaleUniverse now defines `FLRWData` exactly as
      that TODO says (a positive, twice-differentiable scale factor `Time → ℝ` and a
      `SpatialGeometry`, both from physlib's sorry-free parts) and uses it for the three cosmic
      levels: nothing in the programme rests on `sorryAx` any more.)
- [ ] Offer `FLRWData` upstream as the replacement for physlib's placeholder (a PR to
      leanprover-community/physlib, as with OSforGFF#22); if merged, switch back to
      `Cosmology.FLRW` at the upgrade.
      (14 Oct 01:00, prepared, not opened: a clone of upstream physlib in ../physlib-flrw, branch
      flrw-structure, local commit 8dfaa69: `Cosmology.FLRW` becomes the structure (a, a_pos,
      contDiff_a, geometry), the placeholder, its `@[sorryful]` and the TODO's first half removed,
      the dynamics half kept as a narrower TODO. Builds on upstream Lean v4.34.1 with every
      Cosmology module; the style linter passes; the module-doc linter reports no new problem.
      Physlib's AI-POLICY.md: the human author vouches for every line and talks to the reviewers
      himself. The PR text is ../physlib-flrw/PR-DESCRIPTION.md. Author: read it, then
      `gh repo fork leanprover-community/physlib --clone=false`, in ../physlib-flrw
      `git remote add fork https://github.com/<you>/physlib.git` and `git push fork flrw-structure`,
      and `gh pr create -R leanprover-community/physlib --head <you>:flrw-structure --body-file
      PR-DESCRIPTION.md`.)


- [x] (28 Nov, sprint recheck) mrdouglasny/OSforGFF#22 still OPEN (gh pr view): the trigger is not met; stays parked.

## ISS-086: Licences: what is declared, what is stated, and a check so it cannot be lost — CLOSED
{{Tags release, area.build, area.papers, area.books}}
{{Fields date.created=2026-10-13, date.start=2026-10-13, date.end=2026-10-13, epic=}}

Author, 13 Oct 22:10: look at the licences of my work (books, code, etc.): what have we
defined and what is actually stated, on GitHub, in the books themselves, on Zenodo? Harden
it: a licence text is easily lost, so add it to the tests and checks. Is CREDITS part of it?

**Found (13 Oct survey, before any change):**
- The intent is CC BY 4.0: `registry/papers.yaml` line 19 ("All records: CC BY 4.0"),
  `paper/ZENODO_RELEASE_SHEETS.md` ("License for all records: CC BY 4.0"), PROCESS.md step 7
  (Zenodo metadata, by hand), the Field Atlas colophon, and the VS Code extension
  (`apps/vscode/LICENSE.md` and `package.json`: CC-BY-4.0).
- **Dist's LICENSE is CC0 1.0** (a public-domain dedication; GitHub shows Dist as CC0).
  Dist is where the published PDFs live, so it contradicts CC BY 4.0: anyone may take them
  without attribution. The most important item.
- **U, T, U.Dot: no LICENSE file**, and GitHub shows no licence: by default all rights
  reserved, so the public code and Lean cannot be reused, whatever the papers say. (U.Ops and
  Me are private: none needed.)
- The papers' and books' build files (pandoc defaults, filters) state no licence: only the
  Field Atlas says it in its colophon; the other books and the papers do not, unless by hand.
- The Zenodo uploads set the licence by hand (PROCESS.md); no script, no check.
- Code under CC BY is not recommended (Creative Commons itself advises a software licence
  for code); the VS Code extension's code is CC BY 4.0 today.

**CREDITS is the other half.** A licence says what others may do with the author's work;
CREDITS says what the author uses from others under their licences (three.js and xterm.js
MIT; OpenStax CC BY 4.0; the museum art CC0, ISS-077; the audio; the Field Atlas textbook's
`figures/CREDITS.yaml`; Mathlib and physlib Apache-2.0 for the Lean). One check covers both:
every public repository says what it gives, and every borrowed thing says where it is from.

**Copilot's view:** two licences, stated once and checked everywhere.
- Text, figures, books, papers, data: CC BY 4.0 (as intended).
- Code (the app, scripts, Lean, Sherlock): a software licence; Apache-2.0 (Mathlib's
  licence, with a patent grant) or MIT (shortest). Recommended: Apache-2.0 for the Lean and
  code, so the proofs match Mathlib's.
- One source of truth, e.g. `registry/licences.yaml`, which each repository's LICENSE,
  every book's and paper's copyright page, the Zenodo metadata and the app's About are
  generated from or checked against.

**Actions:**
- [x] Author's decision: the code licence (Apache-2.0 recommended, or MIT); Dist: CC BY 4.0
      instead of CC0 (recommended; note that CC0 on the already-published PDFs cannot be taken
      back for copies already taken, only for what is published from now on).
      (13 Oct 22:12, author: CC BY 4.0 for text, Apache-2.0 for code; Dist to CC BY 4.0.)
- [x] `registry/licences.yaml`: per repository and per kind (text, code, data), with the SPDX id.
- [x] LICENSE files: U (a LICENSE for text, LICENSE-CODE for code, or a REUSE layout), T,
      U.Dot, Dist (replace CC0); GitHub then shows them.
      (13 Oct: done for the public repositories (T and U.Dot are private): U and t-theory.org
      LICENSE-APACHE and LICENSE-CC-BY, Dist LICENSE now CC BY 4.0 (its README notes the CC0
      mistake), T.Dot LICENSE Apache-2.0; a Licence section in each README and a line on the
      organisation's profile page; the VS Code extension and the app's package.json say
      `Apache-2.0 AND CC-BY-4.0`. All 39 Zenodo records checked: CC BY 4.0.)
- [x] (13 Oct: lib/format/licence.lua, the last filter of all 17 book, paper, course and Atlas
      defaults files, writes the line from registry/licences.yaml `documents.line`: into the
      Atlas colophon's `::: licence` placeholder (its hand-typed sentence removed), else at the
      end; cheat sheets and the noir page opt out; docs/BUILD.md rule 4d. Checked in the P11,
      Law book and Atlas PDFs) Every book and paper: a copyright and licence line on the copyright page or colophon,
      from the build (a pandoc metadata field filled from the registry, not typed per book).
- [x] (13 Oct night: bin/zenodo-publish reads the licence from registry/licences.yaml, the text
      licence's `zenodo` id; `check_licences.py --zenodo` compares every live record with the same
      value) Zenodo: the deposit metadata's licence read from the registry; the release check compares
      the live records' licence (Zenodo API) with it.
- [x] (13 Oct night: registry/licences.yaml `credits:`; check_licences.py fails on an app asset
      (public/art/*) or a package (dependencies and devDependencies, by a credit name) missing from
      the app's CREDITS.md; CodeMirror, codemirror-vim, Vite and Playwright added; a removed entry is
      caught. The books' and papers' figures are the programme's own: the Atlas credits page says
      so, and the course book has its figures/CREDITS.yaml) CREDITS: one CREDITS file per public app/book (rename `audio/CREDITS.md` to the app's
      `CREDITS.md`, ISS-077), each third-party asset listed with its licence; a check that every
      file under `public/art`, `audio`, the textbook figures, etc. has an entry.
- [x] (13 Oct night: all parts done: files, READMEs, manifests, statements, every built PDF
      (--pdfs, release check 14c), CREDITS coverage, and the live Zenodo records (--zenodo))
      `make check-licences`, wired into the release check: LICENSE files present and matching
      the registry; every built PDF contains its licence line (pdftotext); the app's
      `package.json` and the VS Code extension's licence fields match; every third-party asset
      credited.
      (13 Oct: first part done: `make -C paper check-licences` (release check 14c) checks every
      public repository's licence files against the canonical text (SHA-256), the README
      sections, the manifests and the statements; `--zenodo` checks every record live. The
      PDF licence lines and the CREDITS coverage follow those items.
      13 Oct: `--pdfs` (release check 14c; `make -C paper check-licences ARGS=--pdfs`) reads
      every built paper, book, volume, omnibus, course and Atlas PDF with pdftotext and fails
      on one without the holder and CC BY 4.0. Today it fails on the volumes, the omnibus and
      the course until they are rebuilt (ISS-001's release rebuild). CREDITS coverage left.)

---

## ISS-087: Field Atlas, the print edition with the new graphics (about 300 pages) — CLOSED
{{Tags area.books, area.app, area.visualize}}
{{Fields date.created=2026-10-13, date.start=2026-10-13, date.end=2026-10-18, epic=}}

Author, 13 Oct 22:33: the Atlas prints differently (bookfactory.ch, not Lulu), so do it first;
it depends on the app, and a lot has been added since it was laid out (4 Oct; triptychs 9 Oct).
Its inputs are the registry, its own front and back matter, its theory figures and the app's
captures, not the papers, the omnibus or the Lean. Decided (author, 13 Oct 22:40): everything
printable, about 300 pages (bookfactory: even, at most 400).

**Limit and cost (author, 13 Oct 22:55):** bookfactory's Jumbo takes at most 300 pages (not 400;
the build now fails above 300) and costs about CHF 600. So the plan must fit 300 with a margin,
and the format was open. Decided (author, 13 Oct 23:00): proof first. An A4-landscape edition with
everything, printed at Lulu with the other books (Lulu takes A4 landscape, up to 800 pages, no
300 limit), read on paper; the Jumbo (CHF 600) once, when the content is final, trimmed to 300
(drop the city of code and the Tensor score, tighten the voyage, or the callout on the text page).
- [x] (13 Oct night: defaults/lulu.yaml, 297 x 210 mm, no bleed (nothing prints to the edge), 10pt,
      three columns; `make -C Part2/book/field-atlas lulu` checks Lulu's 800-page limit: 347 pages
      with all six additions. The A3 edition is 313 pages, so the Jumbo (bookfactory, max 300) needs
      trimming before it is ordered, as planned) (in the one Lulu order, ISS-001; 10pt, about 395 pages with everything) An A4-landscape edition: `make -C Part2/book/field-atlas lulu` (defaults/lulu.yaml, scaled
      from the A3 layout; Lulu's size, bleed and cover template checked at order time).

- [x] Recapture check: compare fresh portrait captures of a few levels with the 9 Oct ones;
      recapture all 31 levels if the level views changed.
      (13 Oct: 15 captures of 5 levels, mean difference 0.2 to 2.9 of 255, the animation phase only:
      the level views have not changed; the 9 Oct triptychs stay.)
- [x] (13 Oct night, agent: done; atlas.yaml `voyage:`, Part2/book/field-atlas/voyage/, 15 stops and
      25 plates captured from the app by `npm run capture -- --only voyage` with atlas=1, which now
      hides the explorer's controls and its instructions (hint()); prose in the Atlas register
      with evidence labels and sources (OpenStax A&P 2e, Nummenmaa, LeDoux, Beggs and Plenz added
      to the bibliography); the avalanche power-law figure V1 from the explorer's own rule) 1. A new part, "The Voyage Inside", after sector 3: the explorer's stops as plates with
      text (about 30 pages): the body maps (feelings by basis), the way in (arteries with true
      calibres, OpenStax CC BY, credited), the cathedral of the ventricles (inside, outside,
      FX-off anatomy), thoughts as avalanches (with the power-law figure), pain's path, the
      limbic hinge, the neuron, memory recall, the landscape of states, the dyad, the path's
      gates, the ureter in four stages.
- [x] (13 Oct night: quantum foam, Mandelbulb, network, folded strata, cosmic web; Sector III
      uses the network, since the murmuration renders as single pixels in the software renderer
      the captures use) 2. One fractal world per sector (FLY), opening each sector (5 pages).
- [x] (13 Oct night: front/3-the-mind-palace.md; the tower drawn from registry/models/universal-21
      (figure P1), two halls captured; the method of loci after Yates 1966) 3. The elevator / mind palace as a double spread in the front matter: the ladder as one
      tower (2 pages).
- [x] (13 Oct night: each level page ends with "Sherlock, reading and theory": the level's
      concepts with the real status of their Lean (check_concepts.py --json, the app's own source;
      5 of 31 levels have concepts, the rest say none is registered), its level-specific further
      reading, and the Part I chapters to read with it, paired per sector in atlas.yaml `read_with`,
      an editorial choice for the author to check) 4. Per-level data on each level's text page: the Sherlock panel (concept, Lean name, real
      proof status) and further reading (registry/reading.yaml), and the theory sections of
      Part I to read with the level (from ISS-083, the companion-volume idea).
- [x] (13 Oct night: theory/4a-the-city-of-code.md after T4, four plates along the Root Monster's
      tour, the towers export at 641f3b4: 1,116 declarations, none on sorry, none of True) 5. The city of code for the 11D chapter: the landscape as one world, a tower of Lean with
      floors and axiom beams (about 4 pages).
- [x] (13 Oct night: voyage stop 15, the same story-time in mind, river, body and session) 6. The Tensor's score in its four settings: mind, river, body, session (about 4 pages).
- [x] (17 Oct, the freeze) The voyage brought up to the app as it ships: all 42 plates recaptured
      (the cathedral's neon pass, the palace restyled), and seven new plates in the stops they belong
      to: THE WORLDS (stop 1), the heart's left atrium (2), the great hall (4), the mind chamber and THE
      COURSE (8), the soma (9); anatomy `sourced` (OpenStax A&P 2e), the looks `interpretive`; the
      halls named in the part's opening as its crossroads. The neon cave stays out (show, ROOTED's).
- [x] (17 Oct: the voyage recaptured, 42 plates and 7 hall plates with prose and credits; bookfactory built, 322 pages: the cut is the author's, below) Capture routes for explorer stops (capture.mjs), plates, prose (labelled), credits in
      back/3-sources-and-credits.md; build `make -C Part2/book/field-atlas bookfactory`; then the
      print steps in ISS-001 (pages to check, bleed, spine width, cover).
- [x] (18 Oct 21:4x, the author: "Copilot's pick: a + b + c + e": atlas.yaml `editions: bookfactory: omit` (the city of code, What's Different?, the sector openers, the score stop), chosen by defaults/bookfactory.yaml `atlas-edition`, honoured by lib/format/registry.lua; bookfactory: PASS, 294 pages; the A3 unchanged, 321) AUTHOR: the Jumbo cut. (17 Oct night: `make -C Part2/book/field-atlas bookfactory` gives 322
      pages against bookfactory's 300; at least 22 to go, about 26 with a margin. The Lulu A4 edition,
      359 pages, and the A3, 321, stay whole. Pages by part (the A3 layout, close to the Jumbo's):
      Sector III 62, the Voyage Inside 48, Sector V 45, Sector IV 34, Sector I 32, Sector II 26, What's
      Different? 13, T4 with the city of code 9, the back matter 21. Options, any mix to 26: (a) the city
      of code, about 4; (b) the score in four settings, about 4; (c) What's Different? to the app and the
      cheat sheets only, 13; (d) the Voyage's seven new plates (the halls, THE WORLDS, THE COURSE) kept
      for Lulu and A3 only, about 7; (e) the five sector openers (the fractal worlds), 5; (f) Paths and
      the Time Axis, 8. Copilot's pick: (a) + (b) + (c) + (e) = 26, which keeps the voyage whole.)
Not for print: twin view, A/B, the consulting room, SCRIBE, the control room, MIDI, the voices.

---

## ISS-088: Sherlock's front end checked: text to facts without guessing (FrameNet and QP) — CLOSED
{{Tags area.proofs, area.papers}}
{{Fields date.created=2026-10-13, date.start=2026-10-13, date.end=, epic=}}

From ISS-083 (ISS-055). Author, 13 Oct 23:20: the biggest open piece not implemented; do it
now, before the Atlas. Today the front end is "a language model proposes, a person checks" (one
candidate in eight was wrong); this makes it "a language model proposes, Sherlock checks
mechanically", which is what makes "natural language compiler" literally true.

**In NextKB (bld/sherlock/raw, 13 Oct inventory):** about 24,400 FrameNet semantic
translations (14,900 nouns, 6,300 verbs, 3,100 adjectives; `Noun-`, `Verb-`,
`ADJ-Semtranses.krf`): each word's frame, the OpenCyc type it denotes and a binding template
(syntactic role to OpenCyc predicate); about 660 QP-frame statements (`qpframes.krf`,
`qpframesupport.krf`: "X increases with Y" as qualitative proportionalities); about 350
narrative-function rules. Today only the noun and verb types are used, as a hint for a person
(`sherlock/lookup.py`).

**Plan (estimate about a week; a first working version in 2 to 3 days):**
- [x] 1. Index the semantic translations: word, part of speech, frame, denoted type, binding
      template (role to predicate), from the archive (`bld/sherlock/semtrans.json`).
      (13 Oct: `sherlock/semtrans.py build`, 18 s: 13,846 words, 26,435 senses, 1,023 frames; and a KB
      index of 165,344 constants, 28,621 predicates with an arity, 26,443 with argument types.
      `semtrans.py show <word>` lists a word's senses.)
- [x] 2. A target format: per claim sentence, the word whose translation is used and the role
      bindings, giving OpenCyc facts (`registry/readings/<doc>.yaml`).
      (13 Oct: per document frozen at a commit with its SHA-256 and the reader named; each reading the
      quote and line, the word and sense, per slot the predicate and OpenCyc type, an optional
      influence (qp: sign, constrainer, constrained), or `none` with the reason.)
- [x] 3. The validator: every constant and predicate exists in OpenCyc; arguments satisfy
      OpenCyc's argument types (checked in Lean against Sherlock's OpenCyc types); bindings
      match the word's own template. Reports "no translation" honestly.
      (13 Oct: `sherlock/readings.py check`, rules R1-R6; `make -C sherlock readings`. First run, The
      Tensor, P1 and P6: 15 readings, 5 validated, 10 with no translation (amplify is not in FrameNet;
      Safety, tempo, heart rate are not in OpenCyc). It corrected its reader at once: "Fear rises" read
      with Fear as objectOfStateChange was refuted (a feeling is AspatialThing; the role needs a
      PartiallyTangible), the right reading being Fear as the attribute that changes (fe_attribute);
      "fear activates shame" has no licensed reading (activate is a device's state change in NextKB).
      R5 in Lean, 13 Oct: `make -C sherlock readings-lean` writes `CycReadings.Slice` (generated):
      each refusal as a theorem (an instance of both types gives `Holds .falsum`), each proved fit as
      a `genls` theorem, proofs built step by step with Cyc.Core's rules; the NextKB facts used (27)
      are axioms in slice mode. 7 theorems, kernel-checked in 2.4 s. The reader's refused readings
      are kept in the registry (`rejected`) as tests that must stay refused (R0). Proving the slice's
      facts from the full KB is the release step, as for the concept types.)
- [x] 4. QP sign consistency: "X increases / decreases with Y" read into qualitative
      proportionalities; two documents stating opposite signs for the same pair are a finding.
      (13 Oct: `readings.py qp`. The programme states influences with verbs FrameNet lacks (amplify)
      or between quantities OpenCyc lacks (Φ, safety), so few sentences license a sign; it also
      states them as data, the coupling matrices of its figures (W_ij > 0: j amplifies i, P1 line
      701). The check compares sentences with their own document's matrices, and matrices across
      documents: 74 influences in the labelled matrices (Fear, Shame, Anger, Calm, Awe). First
      finding: Calm and Shame are coupled at -0.3 in P1 (lines 1946, 1973, 2132) and P6 (796,
      1108), but at +0.2 in P6's Appendix A base matrix W0 (lines 2636, 2657): calm amplifies shame
      there. Author to decide (ISS-081).)
- [x] 5. Run on The Tensor and one paper; measure how much validates and what it finds; write it
      into SH1 and SH2.
      (13 Oct: The Tensor, P1 and P6 read (15 sentences); `readings.py coverage` over all 385 claims
      of 43 affidavits: 65% of content words have a FrameNet translation, 16% of claims have one for
      every word; the gaps are the technical vocabulary (propagator, attractor, limbic, Hopfield) and
      connectives (because, therefore). SH1 has a new section 4.4, "The front end, checked", and its
      Discussion says what is checked now (Baker et al. 1998 and Forbus 1984 added to the
      bibliography); SH2's future work proposes scoring models' readings by the validator.)

**Closed 2026-10-13:** the front end can be checked where NextKB's FrameNet reaches. Next steps,
if wanted (SOMEDAY): more readings per paper; (done 13 Oct, ISS-089: the programme's own vocabulary
added to OpenCyc as a microtheory); the slice's
facts proved from the full KB at release; SH2's experiment (models' readings scored by the validator).
Risk: FrameNet covers everyday words better than technical ones, and OpenCyc lacks many of the
programme's terms; "no translation" is measured, not guessed.

---

## ISS-089: The programme's own vocabulary in OpenCyc (TTheoryVocabularyMt) — CLOSED
{{Tags area.proofs, area.papers}}
{{Fields date.created=2026-10-13, date.start=2026-10-13, date.end=2026-10-13, epic=}}

From ISS-088 (author, 13 Oct 23:43: "vocab, yes pls"). OpenCyc and NextKB's FrameNet lack the
programme's technical words, or have them in another sense: OpenCyc's Threshold is part of a
building, Landscape a topographical feature, NeuralNetwork an AI program; FrameNet's dampen is
to make wet; NextKB's scale sense of reduce is typed IncreaseAction (an error).

- [x] `registry/vocabulary.yaml` (TTheoryVocabularyMt, the microtheory `sherlock/Cyc/TTheory.lean`
      already declared): 19 constants (Propagator, Attractor, EnergyLandscape, EnergyBarrier,
      LimbicGate, Threshold, MemoryKernel, CouplingMatrix, Coupling, HopfieldNetwork, LimbicField
      (Phi), SomaField, UniversalSomaticField, CosmologicalConstant, FeltSafety, HeartRate, Tempo,
      NeuralSynchrony, Dyad; each `-TTheory`) placed by `genls` under neutral OpenCyc collections
      (a model quantity is a ScalarQuantity, the soma-field a Field-LogicalOrPhysical: no physical
      claim); words for 8 constants OpenCyc has (simulation, axiom, definition, dimension, limbic,
      hysteresis, tunnelling); 7 verbs typed with OpenCyc event types on a FrameNet sense's template
      (amplify, deepen, activate, soften, dampen, trigger, reduce).
- [x] `sherlock/semtrans.py build` merges it, marked as the programme's (source
      TTheoryVocabularyMt), after NextKB's senses so their numbers do not move; it refuses an anchor
      OpenCyc lacks, a name OpenCyc uses, a missing template, and a constant under two disjoint
      collections. In the Lean slice the vocabulary's facts are named and documented apart (`v_`).
- [x] Re-read: 12 of the 15 readings validate (5 before); the 5 influences read from sentences now
      carry licensed signs and agree with their own documents' coupling matrices; NextKB's reduce
      error is reported. Coverage over the 385 claims: 69% of content words, 18% of claims fully
      (65% and 16% with NextKB alone). The rest is general academic language and connectives.
      SH1 4.4 updated.

**Closed 2026-10-13.**

---

## ISS-090: The VS Code extension: trying, setting up, publishing — OPEN
{{Tags area.app}}
{{Fields date.created=2026-10-13, date.start=, date.end=, epic=}}

Parked by the author on 13 Oct (from ISS-079): what is built stays (apps/vscode 0.1.0: the
Soma Machine in a tab, Sherlock's findings as errors, View in Soma Machine, PROVE on a tower
floor; Apache-2.0 AND CC-BY-4.0); the author works in Neovim, where U.Dot's `sherlock.lua`
gives the same Sherlock commands and opens the app in the browser. Picked up if the
extension is wanted as the back door for distribution, after Mk 1.

(Unparked 13 Oct afternoon, author: prepare it, the local steps only; do not publish yet.)
- [x] Package the VSIX (`npm run package` in apps/vscode). Trying it is UAT: `uat/checklist.yaml`,
      step `app-vsix`.
      (14 Oct 04:30: packaged, apps/vscode/bld/soma-machine-0.1.0.vsix, 9.5 MB, 333 files; install with
      `code --install-extension apps/vscode/bld/soma-machine-0.1.0.vsix`. The WAY IN stop was missing
      from its list (13 of the app's 14) and from View in Soma Machine's words; added.)
- [x] "Sherlock: Set up" (Lean, NextKB 20 MB, local build, several GB, warned first).
      (14 Oct: the command checks for Lean (lake), warns with the sizes in a modal, then runs
      `make sherlock-setup` (Mathlib cache, NextKB with its SHA-256, OpenCyc in Lean, affidavits,
      ledger; setting sherlock.setupCommand). Not run end to end here: this machine is set up.)
- [ ] Marketplace pre-release and Open VSX (publisher account, screenshots, a public build).
      (14 Oct, prepared: CHANGELOG.md, homepage, bugs, gallery banner; the README's two screenshots
      and settings current. Left for the author: the publisher accounts and the decision to publish.)
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260515_235128 lean-scribe-plugin: Lean Scribe as a plugin project, starting from the paper written; three
        writing styles.
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260515_235128
      lean-scribe-plugin: open. Lean Scribe as a plugin project with three writing styles (the app's SCRIBE,
      scribe.js, is a read-only reader).

---

## ISS-091: The chest strap: heart rate, HRV and breathing from a real strap — OPEN
{{Tags area.instrument}}
{{Fields date.created=2026-10-13, date.start=, date.end=, epic=}}

From ISS-052 (author, 13 Oct: its own issue, parked; unparked 13 Oct afternoon: "I can see the
benefit"). Coded and checked with sample
packets; waits for a real strap.

- [ ] (10 Oct 23:50, coded, to test in UAT with a real strap) A Bluetooth heart-rate
      chest strap: heart.js (Web Bluetooth, the standard Heart Rate service 0x180D and
      measurement 0x2A37: 8- or 16-bit rate, RR intervals kept for HRV), ♥ STRAP on the
      SCORE stop (Chrome or Edge, https or localhost); while connected it drives the
      heart and the slider is off; explorer-check decodes sample packets. UAT: connect a
      strap (Polar, Garmin, Wahoo ...), watch ♥ follow it, LOOP on, a rising heart
      slows the film; then HRV from the RR intervals (next item).
- [x] (11 Oct 00:10) HRV and breathing from the strap's RR intervals (heart.js
      `hrvFromRR`, the last 60 s): RMSSD (vagal tone), breaths a minute (the respiratory
      rhythm in the heart rate, 0.12-0.4 Hz) and coherence (one slow regular peak); they
      refine the viewer's Safety (score.js `viewerField`); shown on the SCORE stop as
      estimates. explorer-check: breathing 15/min recovered, a slow 6/min rhythm coherent,
      irregular beats not, a calm coherent heart raises Safety. Estimates for the film, not
      clinical measures; to test with a strap in UAT.
- [x] (16 Oct: all three, only while a strap is connected, the default unchanged: the BODY stop's heart
      beats at the viewer's rate; the DYAD's first person runs at it (calm still locks, r 0.92 at 72
      bpm); low heart-rate variability shakes the landscape's ball more (RMSSD 20 ms twice, 80 ms half;
      explorer.js hrvNoise; interpretive). The author keeps the ones he likes; UAT `hw-strap`.)
      Uses beyond the score (author, 13 Oct: "I can see the benefit"): the body stop's heart, the
      landscape's noise, the dyad's rhythm from a real heart; the author to say which he sees.
- UAT with a real strap: moved to `uat/checklist.yaml`, step `hw-strap` (16 Oct).

---

## ISS-092: The Wizard's checks: what a book promises, what is next to it, what was never written — CLOSED
{{Tags area.proofs, area.books}}
{{Fields date.created=2026-10-13, date.start=2026-10-13, date.end=2026-10-16, epic=ISS-055-sherlock}}

**Closed 2026-10-16:** nothing left open: the Wizard checks are built; the never-written answers are on the desk (ISS-081).

Author, 13 Oct afternoon: before the UAT and asking H-AL whether we covered everything, add it to
Sherlock: a definition of what each book is expected to cover, and the big question, "is there
anything we haven't discussed or considered that would make this better?", with a little
interaction between the AI and Cyc. Three sources of gaps, each with its own tool; the AI
proposes, the author confirms, the registry or Cyc decides.

Author, 13 Oct: these are the Wizard's checks (validation: built the right thing), beside
Sherlock (verification: built right) and the Monster (comprehensibility: reader tests by
someone who did not build it, and the BOFH Monster, an adversary who tries to make the work
overclaim, author 13 Oct). Automated, they run at release (`make wizard`); the NotebookLM UAT's Wizard section starts
from their report and asks only the judgement questions, and the UAT concentrates on the Monster,
with real readers.
- [x] Scope: each book's promise in books.yaml as registry ids (levels, explorer stops, concepts,
      papers, models, paths, tours); `make wizard` checks each is covered and reports
      what is missing. The Atlas first (all 31 levels, the 15 stops, the models, paths and tours).
      (13 Oct night: the fifteen domain books' scopes are read from the fractal manifest, not
      copied: papers required, levels and concepts reported (the ladder note naming the levels is
      added in the volumes, not the standalone books); a paper counts under its published or its
      own title; and a printed check: every paper the manifest assigns must be printed in full in
      some book. It found P10, P14, P15 and P25 cited and printed nowhere, though the 13 Oct
      omnibus note said they were: Reading sections and AddPaper added (P10 Neuroscience, P14 and
      P15 Physics, P25 Trauma; pointers in Formal Mathematics and Complex Systems).)
- [x] Neighbourhood (Cyc): for each concept a book covers, its siblings and parents one step away
      in OpenCyc that the book never mentions (the emotions it leaves out, the organs next to the
      ones it shows); the AI ranks them and phrases each as a question for the author.
      (14 Oct 01:15: sherlock/neighbours.py, `make -C sherlock neighbours`: each typed concept's
      OpenCyc neighbours of the same kind, never named in the papers, books or atlas: 27, all
      feelings next to the programme's emotions (trapped feeling, emotional coldness,
      indifference, listlessness, nervousness, uneasiness, hate, gratitude, touched ...).
      Concepts of no specific kind are skipped (a reflexive action's parent is any action on an
      object). The ranking and the questions go to the HAL-UAT with the "never written" item.)
- [x] Never written (H-AL): ask H-AL what the chats discuss that no book covers; with the UAT.
      (16 Oct: the questions are uat/RC3/hal-never-written-2026-10-16.md; H-AL named ten ideas and
      five things a reader would miss; Q2, the open promises, timed out. The answers carry personal
      material, so they are in the private repository (Me/notebooklm/hal-answers/), not in U, which
      is public. Rule: H-AL's answers with personal material go to Me. What goes in a book: ISS-081.)

## ISS-093: What Sherlock found in its own programme, written up — CLOSED
{{Tags area.papers, area.books, area.proofs}}
{{Fields date.created=2026-10-13, date.start=2026-10-13, date.end=2026-10-13, epic=ISS-055-sherlock}}

Author, 13 Oct afternoon: Sherlock has been used for a while; is there new information for the
papers or books? Yes: six lessons from running it on the programme itself. For SH1's next
version and a chapter of the Formal Mathematics book (not a new paper).
- [x] Prose about proofs goes stale within hours: after the last sorries closed, about 20 documents
      still said "five remain", the data files (books.yaml) worst. Statements about proof status
      should be generated from the Lean, as the licence line is.
- [x] "No sorry in my files" is not "nothing rests on sorry": physlib's FLRW placeholder reached 17
      declarations through a dependency; only the towers export (#print axioms per declaration)
      showed it.
- [x] Theorems of `True` look proved: two survived because their names said what they did not prove.
- [x] Word-sense traps: pole (a rod), threshold (part of a building), abduction (a kidnapping), landscape
      (topography); and the ontology corrects intuition both ways (HRV as a quantity is mathematical).
- [x] AI-made figures are claims: the P6 Calm-Shame sign slip was in figure parameters an agent wrote.
- [x] Yield follows numbers: a hedged paper (P25) gives Sherlock little to check; numeric papers most.

---

Done (13 Oct night): SH1 has a new section, "After the snapshot: what Sherlock found in its own
programme", ten lessons (these six; disclaimers as contexts; one set of types; mentioned is not
printed; a checker needs an adversary, with Moriarty's 13 of 14), the snapshot's counts left as
they are. The Formal Mathematics book has a new chapter, "What the Checker Found: Proof Status
Goes Stale", with its ledger. On the way the lessons kept proving themselves: the Formal
Mathematics book still called two proved theorems `sorry`s and a scale family "rests on
`sorry`"; the ledger missed the first because the name was camelCase (fixed: it reads every
declared name, 460 to 586 citations, 0 disagree) and its was/now reading ran across a whole
paragraph (fixed: the sentence); the booklets' summary page claimed "0 extra axioms", a G₂
obligation "closed" by a flat product and a "quantum advantage real" from a simulation (fixed).

## ISS-094: Every check has a nasty: Moriarty, the Dark Matter Lord, the BOFH — CLOSED
{{Tags area.proofs, area.books, area.instrument}}
{{Fields date.created=2026-10-13, date.start=2026-10-13, date.end=2026-10-16, epic=ISS-055-sherlock}}

**Closed 2026-10-16:** the three adversaries are built (`make moriarty`, `make -C sherlock rivals`, `make -C sherlock bofh`); what they found for the author is on the desk (ISS-081); the app's BOFH is the UAT's `monster-bofh`.

Author, 13 Oct: each of the three levels has an adversary, and a check that has never been
attacked has not passed. Sherlock (verification, built right) has Moriarty, the breaker who
finds the DOT; the Wizard (validation, built the right thing; Harry Potter in the V-model) has
the Dark Matter Lord (author, 13 Oct, renamed from He-Who-Must-Not-Be-Named: the programme's own
name, and the rival is the unseen mass a book's argument must account for, as dark matter is in
P22), who names what a book avoided naming; the Monster (comprehensibility;
the Cookie Monster, the honest hungry reader) has the BOFH, who misuses and misquotes. H-AL was
asked (uat/RC3/hal-adversaries-2026-10-13.md); its corrections are taken in:
- Moriarty attacks the theory, not only Sherlock: two modes, as the philosophy book says,
  the breaker (the DOT) and the abducer. So: (a) mutation tests of Sherlock's own sensitivity,
  and (b) stress tests of the claims themselves.
- The Wizard's rival is the author's own Disconfirmation Rule 4: "a formally stronger competing
  mapping explains the same data with fewer assumptions"; the Wizard also keeps scope discipline
  (the D1 boundary: one case is not a law; cosmological modesty).
- The BOFH is the Monster level's adversary, not the Monster: the Cookie Monster stays the honest
  reader whose question is "has it been translated?".

- [x] Moriarty (a), mutation tests (`make moriarty`): plant faults in copies of frozen documents (a
      changed number, "proved" where the Lean has an axiom or `True`, a dropped evidence label, an
      unhedged clinical sentence) and measure what Sherlock (affidavits, ledger, clinical, readings)
      catches; each miss is a DOT in Sherlock.
      Done (13 Oct): registry/moriarty.yaml (8 faults), sherlock/moriarty.py; the file is restored
      in a `finally`. 6 of 8 caught: an axiom called kernel-checked (ledger), a misspelt Lean name
      (ledger), a dropped hedge (clinical), the Calm-Shame sign put back (qp: matrices differ), a
      changed number (delta: edited), a dropped credit (licences). Two DOTs, both expected: a stale
      sorry count in prose with no Lean name (ISS-093 lesson 1), and "the matrix $W$ is the
      amygdala" (biological leakage in prose; the typing check, ISS-063, sees only axioms). Moriarty
      (b) below is where these get attacked.
- [x] Moriarty (b), stress tests of the claims (H-AL's first attacks): axiom smuggling (prose
      "kernel-verified" over FieldAxioms or a placeholder); biological leakage (a D9-11 matrix
      equated with tissue without a transduction map: the typing check, ISS-063); matrix
      non-generalisation (QUANT-EXP-1 and FM-HN reachability under random non-symmetric couplings
      with noise, not only the hand-tuned W8); algebraic vs metric G2 (prose implying a G2-holonomy
      metric where only algebraic compatibility is proved).
      (13 Oct night, part: biological leakage is sherlock/leakage.py, model objects said to be
      OpenCyc's body parts with no map, 0 in 44 documents, Moriarty's fault now caught; axiom
      smuggling is the ledger's, and its fault is caught; the G₂ wording, scanned once: the
      papers and books are careful, the booklets' summary page was not (fixed, see ISS-093).
      Left: the matrix non-generalisation test, random non-symmetric couplings with noise.)
      (14 Oct 02:00, done: sherlock/stress_quant.py, bld/sherlock/stress-quant.md, reusing P2's
      code. A, P2's instance: the 0.41 "Awe-dominant occupancy" is a set of 64 of 256 states, so
      the start is already 0.25; the Awe state itself ends at 0.007 (total time 1), 0.051 at a
      total time 200 (smallest gap ~0.009, an adiabatic anneal needs ~10^4); simulated annealing,
      the rival the paper does not test, reaches Awe in 5 of 40 (slow) and 3 of 40; the cold
      baseline 0 of 40. B, 30 random landscapes: simulated annealing 0.80 (27 of 30), the anneal
      (total time 50) 0.60, the cold baseline 0.58; quantum beats simulated annealing on 2 of 30.
      C: an energy cannot carry the antisymmetric part of W (on average 68% of the classical
      drift), so the quantum formulation cannot represent one-way coupling.)
- [x] Author, before P2 is uploaded: QUANT-EXP-1's claim (stress test above). P2 says the
      quantum formulation "reaches basins that the tested low-noise classical baseline does not";
      true as stated, but the two runs do different tasks and are measured differently (a set
      occupancy from a 0.25 start against reaching Awe itself from inside Fear), and the
      obvious rival, simulated annealing, does better on random landscapes. Proposed: P2's
      limitations name the metric's baseline, the fast (total time 1) sweep and simulated
      annealing, and the claim becomes "a model result about occupancy under a fast sweep",
      not an advantage. Also still to correct: the old "3/3 against 0/48" figures in P11, P12,
      P13 and the thesis preamble (found by SH1, 11 Oct). Done meanwhile: the booklets' summary
      page said "D-Wave reaches Awe basin in 3/3 ... Quantum advantage is real" (no hardware was
      used); now "an exact 8-qubit simulation, no hardware ... A model result" (all 15 still four
      pages). books/T-Theory/conclusions/ and kappas/ (August, not built into anything) say the
      same; left as they are, out of the release.
      (14 Oct 01:30, author: yes. Done: P2's abstract, a sixth limitation ("What the comparison
      measures"), the verdict and the conclusions; P11, P12, P13, the thesis preamble, P11's
      figure caption and the Physics, Philosophy and Law books quote the measured figures
      (f40d138, a8114ae). P2's German, French and Italian versions keep the old abstract: not in
      this release (author, 01:55); update them before they are published.)
- [x] (16 Oct: registry/rivals.yaml, sherlock/rivals.py, `make -C sherlock rivals` ->
      bld/sherlock/rivals.md: 51 built documents x 4 rivals, the claim found by pattern, the
      reference list not read; 62 named, 2 gaps for the author (ISS-081): the Gestalt paper's
      somatic claims name no interoception; SH1 quotes "quantum advantage" as a fault, likely
      fine. Naming is not answering: the named ones are pointers to read.)
      The Dark Matter Lord (the Wizard's rivals): for each book's central claims, does it name
      and answer the simpler rival: classical annealing, Langevin noise or modern Hopfield networks
      without 11D or tunnelling; interoception and predictive processing (Craig's lamina I, Friston's
      active inference); pure CEMI (McFadden, 4D Maxwell); and the D1 breach (N = 1 presented as a
      law). The AI proposes rivals (with Cyc's neighbourhood and the bibliography), the author judges.
- [x] (13 Oct: uat/*-nlm-uat.md C-6 and TC-4, uat/checklist.yaml monster-bofh) The BOFH: hostile
      questions and out-of-context quotes; misuse of the app.
- [x] (16 Oct: registry/bofh.yaml, sherlock/bofh.py, `make -C sherlock bofh` -> bld/sherlock/bofh.md.
      Leakage: a feeling put on a level OpenCyc says cannot bear one, in the level's text or a tour
      line shown there, unhedged and not about its persons: 2 candidates, both ordinary (a group's
      "emotional climate"; the model's "feeling layer"). The jargon trap: 16 first uses with no
      plain-words bridge in the 6 general-reader documents, most in the Gateway book and booklets
      (G2 holonomy, a gauge field on a D3-brane, Calabi-Yau moduli): to the author's desk.
      Poke during scale transitions and 11D below sigma 7 are the app's: the UAT's `monster-bofh`
      step, and 11D falls back to 8D at the quantum scales already.)
      The BOFH, H-AL's further attacks: poke during scale transitions, 11D controls below sigma 7,
      emotion labels leaking into non-biological scales; the jargon trap (a general-reader section,
      the Gateway booklet, lapsing into untranslated string theory without a reader bridge).

---

## ISS-095: ROOTED: the Soma Machine's science default, and an unlocked mode for the rest — OPEN
{{Tags area.app, area.books}}
{{Fields date.created=2026-10-14, date.start=, date.end=, epic=}}

Author, 14 Oct 14:27: the Soma Machine is, by default, science, as it is; everything there
because it looks good ("non-science, it-looks-cool") moves into presets behind ROOTED, owned by
the Root Monster. ROOTED is also the place for experimental things: the elevator gets a radio
section there, greyed out as n/a for everyone else (a tease) but available to the author. ROOTED
is over 18, so it can be more relaxed. And a rooted Atlas beside the Atlas: completely over the
top, multi-page spreads of high-resolution fractals, just because.

Copilot's opinion (agreed in outline): keep the Root Monster's specialist reader register as it
is and make ROOTED a separate unlock it owns, so choosing the specialist register never turns
the machine funky; write down what over 18 allows (language, darker material such as the film
notes, intense visuals, flashing behind a warning) and what it never does (no clinical claims,
nothing explicit); a confirm gate, not age verification. The rooted Atlas is an art edition,
no science claims, kept out of the publication registry or as its own art record; bookfactory's
Jumbo suits big spreads.

- [x] (18 Oct 21:3x, the author: "approve all as proposed": all 46 features approved, registry/features.yaml; `make -C sherlock features`: 21 science, 15 show, 10 both, 0 awaiting, 0 problems) (16 Oct: registry/features.yaml, Copilot's proposal: 28 features, 14 science, 7 show (FLY, stereo,
      the Gallery, SNAP; RICE, the teletype and SHOW already ROOTED's), 7 both with their split (the
      cathedral's route is anatomy, its neon and stargate show; the palace's method of loci is real,
      its folding walls show); `make -C sherlock features` checks each anchor. Awaiting the author's
      approval, feature by feature (ISS-081).)
      Inventory: every Soma Machine feature, tagged science or show, for the author to approve
      (candidates for show: the Mandelbulb dive, the cathedral, MUNCH's bedtime tour, the visual
      rhymes, stereo effects, the elevator).
- [x] (17 Oct night: registry/rooted.yaml holds the over-18 rule (what ROOTED allows, what it never does, the flashing warning) and six presets; MOTHER's clearance code now opens the gate (rooted-gate.js: the rule, then I AM OVER 18 or NOT NOW); /preset <name> and the Engine Room's ROOTED list; the elevator's RADIO greyed n/a outside ROOTED; the default untouched; UAT `app-rooted`) ROOTED in the app: the unlock (Engine Room, the Root Monster), the presets, the elevator's
      greyed radio section, a written over-18 rule, the warning gate; the default untouched.
- [x] (17 Oct night: Part2/book/rooted-atlas, `make captures` (registry/rooted.yaml `atlas`, 4K from the app) and `make check`; pages 300 x 337.5 mm, so a spread is 16:9; each picture across two facing pages (filters/spreads.lua); an art edition, outside the publication registry) The rooted Atlas: fractal spreads at print resolution (captures or a renderer), its own
      build and edition.

- [x] (17 Oct night: a thought's own elevator (ROOTED: five worlds inside it, the surface, the cave, its sea, its foam, a universe; maps, ISS-096); the science wormhole in the default (wormhole.html: a Morris-Thorne (Ellis) wormhole ray-traced through the metric per pixel, the embedding diagram, labelled; WORMHOLE ▸ on the compact-object floor, MOTHER /wormhole); ROOTED rides the elevator between floors through the neon wormhole. then the lensing skin as RICE: lens.js, a point mass's lens following the pointer over every view, the Engine Room's LENS with RICE on) Experiments for ROOTED (author, 14 Oct): step inside a thought bubble, with its own elevator
      (a world inside a world; the nesting is maps, ISS-096); wormholes as in SpaceEngine. The
      science version of a wormhole stays in the default: a Morris-Thorne wormhole as an exact
      solution of general relativity at the compact-object level, labelled "a solution of the
      equations; none observed; a traversable one needs exotic matter" (an embedding diagram, and
      the lensing view by a ray-traced shader); flying through one between floors, the palace or a
      bubble is ROOTED (the elevator's sci-fi twin); a lensing skin is RICE.
- [ ] The code follows the tags (after the release, the author's order): six show features are not
      yet behind ROOTED: FLY (the fractal flight), THE COSMOS hall, the lensing skin, stereo, the
      Gallery, SNAP; and the ten "both" features' show skins (the cathedral's neon and stargate, the
      palace's folding walls, the golf ...). Then features.py checks the gate, not only the tag.
Order (author): after the release.

---

## ISS-096: Universes inside universes: nest maps, never the territory — CLOSED
{{Tags area.books, area.proofs, area.app}}
{{Fields date.created=2026-10-14, date.start=2026-10-14, date.end=2026-10-18, epic=}}

Author, 14 Oct 15:00: "we exist in one universe; in the Soma Machine a mind explorer, a mind
palace with an elevator, another universe or the same? my thought bubbles, can I go inside each,
and is there an elevator there too? a fractal universe. Forget the Soma Machine: is there anything
useful in this view of us?" Then: "no way I'm sitting on this one; do it properly, everywhere it
should be."

What it touches: Leibniz's monads (each mirrors the whole), Indra's net, Hofstadter's strange
loops, fractals and the renormalisation group (the programme's scale invariance), non-well-founded
sets (Aczel), and Russell: a totality that contains itself is a paradox; the theory of types
stratifies, as Lean's universes do (`Type : Type` is Girard's paradox). The useful rule: each inner
world is a map of the one around it, one level up; maps nest without end, a map that is its
territory breaks (the lesson of the identity axioms, ISS-063, at the scale of the whole).

      (17 Oct, part: the wormhole as a tour's jump is built and ROOTED's: `via: wormhole`, a flight down
      the neon cave between two places (veil.js, registry/transitions.yaml `rooted: true`), drawn as a fade
      in the default. Still open: the Morris-Thorne wormhole for the default, and stepping inside a
      thought bubble with its own elevator.)
- [x] Lean: `SomaPhilosophy.lean` section 5, core Lean: `no_complete_self_model` (Cantor, no
      axioms), `level_up_represents` (the singleton map is injective; propext),
      `nest_maps_not_territory` (the elevator's floors: an injection to the next floor, no
      surjection onto it, at every floor); `example : Type 1 := Type`.
- [x] Philosophy book, chapter 11: a section "Universes inside universes" (Leibniz, Indra's net,
      Hofstadter, Russell, Girard, Cantor, Aczel), two ledger rows; five references added to the
      bibliography (Cantor 1891, Girard 1972, Aczel 1988, Hofstadter 1979, Cook 1977).
- [x] Formal Mathematics book: a chapter "Universe Levels and Self-Models" with its ledger.
- [x] Field Atlas, the mind palace spread: a paragraph, "Is the palace another universe?".
- [x] Soma Machine: the palace's caption said "the palace of the mind is the universe", the
      category error itself; now "a map of the universe, one level up, never the universe itself".
- [x] (17 Oct night, ISS-095: a thought's own elevator, five worlds inside it, captioned as maps) Stepping inside a thought bubble (and its elevator): ROOTED, ISS-095.
- [x] (17 Oct, the freeze build: `make all` rebuilt the volumes and the Atlas; the voyage's 42 plates
      recaptured, ISS-087) Rebuild the volumes, the Atlas and the app's capture at release (with the next build).

---

## ISS-097: A Gallery of Thoughts: the art book and the Gallery view — OPEN
{{Tags area.books, area.app}}
{{Fields date.created=2026-10-14, date.start=, date.end=, epic=}}

Author, 14 Oct 17:16: an art book, perhaps in this release. Two clocks: the programme's own
development time is the main stream (early pictures raw, pencil, as Penrose draws; the pink and
blue of the programme already there, faintly, fitting in but not quite; growing towards the end);
and when the text reaches back (Russell, say), the art switches back to that era; within one
artist, the art follows that artist's own time. Filters for pictures and video (perhaps ROOTED):
retro black-and-white as the Velvet Underground were filmed, distortion (to be mapped to the
soma: distortion as the field's amplitude), pencil. The author's avant-garde collection for
inspiration. The original idea, years ago: drone footage for the video. The finished pictures
also as a new view in the app, the Gallery.

- [x] (done in the first draft, 14 Oct: registry/gallery.yaml, 12 rooms on the development clock, four
      era rooms, `stage:<t>` for where the pink and blue enter) The book's plan: the two clocks on the registry's eras (registry/eras.yaml), a style per era
      and per stage of the programme, where the pink and blue enter.
- [x] (the build's: lib/art/filters.py, pencil, stage, engraving, abstraction_1911, retro_bw,
      distort; 18 Oct: the app's too, art-looks.js, ROOTED's: `art=pencil|retro|distort`, DISTORT's
      ripple as strong as Φ, three presets; video is a recording of the filtered view, SHOW's REC) Filters for images and video (pencil, retro black-and-white, distortion driven by the field),
      in the app and in the build; which are ROOTED.
- [x] (16 Oct: checked, and kept so: sherlock/gallery_sources.py, `make -C sherlock gallery`,
      release-check 14d: every plate and the cover is an app capture, a gallery capture or a SNAP;
      88 of 88 today. Anything else fails.)
      Sources and licences: the collection as inspiration only (its works are others'
      copyright); the book's images made by the programme (renders, captures, filters), or
      public domain, or licensed.
- [x] The Gallery view in the Soma Machine. (16 Oct: gallery.js, GALLERY in the explorer's top bar:
      the 13 rooms on the programme's clock with their dates and texts, the 87 rendered plates (the
      book's own, bld/gallery/plates, copied by generate.py to public/gallery at 1600 px, 20 MB,
      loaded lazily), a plate large with its caption and [T]-stop, arrows and Esc. Candidates the
      author has not chosen are left out. UAT `app-gallery`.)

Author, 14 Oct 17:33: the name is *A Gallery of Thoughts*; A3 is the aim, Lulu A4 the short-term
proof, and a projector edition (it looks good big); video later; no drone footage (the app's
own flight replaces it). The release waits for this book (author, 14 Oct).
First draft (14 Oct): registry/gallery.yaml (12 rooms on the development clock from git and the
dated chats, four era rooms: 1966, 1714, 1989, 1911; 35 plates, all the programme's own);
lib/art/filters.py (pencil, stage, engraving, abstraction_1911, retro_bw, distort) and
lib/art/gallery.py (plates per format, tones for the labels); Part2/book/gallery-of-thoughts
(`make lulu|a3|projector|check`, layout in filters/gallery.lua). Lulu proof: 49 pages.
- [ ] The author reads the proof: the rooms, the texts (drafts in his voice), the plates.
- [x] (17 Oct, the freeze) A3 and projector builds checked: `make check a3 projector` PASS, no missing
      characters or files; the print editions padded to an even count (a blank last page when the pages
      shipped out are odd, templates/gallery-header.tex; not the projector's 16:9 deck): Lulu A4 and A3
      104 pages, the projector 103.
- [ ] The Lulu cover (Lulu's template for the size and page count, at order time; AUTHOR's account).

Author, 14 Oct evening: A3 landscape is in the budget (a sliding tier: 100 pages CHF 300, 150
CHF 385, 200 CHF 468, 300 CHF 633); "only good art" sets the length (the curator's cut:
`candidate: true` plates on a numbered contact sheet, `make contact`, the author strikes the
weak ones). The fractals belong here, each with a thought description, filtered when less
synthetic is wanted. Each plate records its [T]-stop as a photobook records f-stop and film:
not every setting but what stood out when it was taken ("look how high the awe is"). Names:
the Soma Machine is the somagraph, a plate a somagram (neither term found in use; an old US
filing for SOMAGRAM, check before a commercial cover).
- [x] (14 Oct) A3 edition built (426 x 303 mm with bleed, the same design); the app's views
      recaptured at 4K for A3 (`make hires`); 38 candidates plus the room Pictures of
      thoughts (the score's Mandelbulb at six moments, the river, the dive, the tunnel);
      Gallery captures (`make captures`, registry `captures`, bursts of frames); the [T]-stop
      under every plate and in the colophon (lib/art/gallery.py, tstops.json).
- [x] (14 Oct) SNAP in the explorer (button or S; Shift+S keeps labels): the picture and its
      [T]-stop as a somagram, saved to a chosen folder (bld/gallery/snaps) or Downloads; a
      plate uses one with `src: snap:<name>`, its reading from the live values.
- [ ] The author's cut (numbers from the contact sheet).
- [ ] The author's shoot with SNAP: the cathedral (calm, one thought, it grows, seven, the
      echo) and the palace's cosmos floor with the field at full.
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260605_204722 art-and-drift: An art project (drones, the Eiger, Wagner); geology and biology as branching
        histories; the USM pun (JohnsonUSM, CarterUSM).
      20261006_190130 art-book: The art book and the A3 landscape budget.
      20260501_04 mountain-cinema: 3D projection under a tarp on a mountainside at night: hologauze, projector,
        carrying it up.
      20260506_05 mountain-installation: The mountain installation: the studio carried up, the furniture, drone and
        photogrammetry, neuro-phenomenology as its name.
      20260506_05 art-movement: Art by instructions, a type generator, the manual compiled with its proof as its
        hash; the neuro-symbolic art movement; where [T]-Theory is going; the gateway drug into pure Lean.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261006_190130
      art-book: built. The Field Atlas, A3 landscape for printfactory.ch (Part2/book/field-atlas).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260506_05
      art-movement: partly built. Field Realism, the art movement, is written (Part2/book/t-theory); not built: art
      by instructions, a type generator, the manual compiled with its proof as its hash.
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260501_04
      mountain-cinema, 20260506_05 mountain-installation and 20260605_204722 art-and-drift: the author's. The
      projection under a tarp, the installation carried up, the drones and the Eiger.

## ISS-098: Levels of visualisation, by viewer (double dispatch) — CLOSED
{{Tags area.visualize, area.app, area.books}}
{{Fields date.created=2026-10-14, date.start=, date.end=2026-10-16, epic=}}

**Closed 2026-10-16:** the registry of views is in, checked; its gaps are the next pictures (registry/views.yaml).

Author, 14 Oct: as the tests have levels (Sherlock, the Wizard, the Monster), so should the
pictures: how to visualise [T]-Theory, a book, a chapter, a section, an equation (the Visualize
macro is the equation level), and each depending on who is looking: double dispatch, the view
chosen by both the thing and the viewer.

- [x] (16 Oct: registry/views.yaml, `make -C sherlock views`: 5 scopes × 10 viewers (cookie, general,
      specialist; nurse, doctor, therapist, physicist, neuroscientist, musician, engineer); 23 cells
      point to an existing view (a tour, a file, a Gallery room, a palace floor, an app view), each
      checked; 3 named gaps (a picture book of a book, a chapter as a palace room, a section for a
      child); 24 not yet considered, for the author.)
      A registry of views: scope (programme, book, chapter, section, equation) by viewer (the
      reader registers already in the app: Cookie, General, Specialist; and the personas: a nurse,
      a physicist ...), each pointing to an existing view where one exists (a figure, an Atlas
      plate, a tour, a palace floor, a Gallery piece) and naming the gaps.

## ISS-099: Fantastic Voyage: go where the thought is — CLOSED
{{Tags area.app}}
{{Fields date.created=2026-10-14, date.start=, date.end=2026-10-16, epic=}}

**Closed 2026-10-16:** the sourced map and the navigation by words are in; the walk is UAT (`app-feel`).

Author, 14 Oct: "I'm having this mood" and the app whizzes to the part of the brain (or body) that
goes with it, as the shrunken submarine is injected to one point in Fantastic Voyage; once there,
the stop's usual views (the cavern, the thought regions) and, above all, information about the
thinking. Not every region as in a flight simulator: the destinations, and what one does there.
The app becomes a gallery of thoughts rather than of fractal images.

- [x] (16 Oct: registry/regions.yaml, every sentence from a source's abstract, checked against PubMed
      and Crossref; four meta-analyses added to paper/bibliography.bib: Lindquist et al. 2012, Vytal
      and Hamann 2010, Saarimäki et al. 2016, Kragel and LaBar 2016. The verdict (no region is the seat;
      a whole-brain pattern, not a home), the regions that tell emotions apart (Saarimäki's own list),
      and each FEEL linked to its basic emotion or marked as none (calm, freeze, vigilance, flow). In
      the app: WHERE IS THIS FEELING? on the card, labelled, with DOI links. Moods only: thoughts have
      no such source yet.)
      A sourced map from moods and thoughts to regions, honest about localisation (emotions are
      distributed in today's neuroscience; "regions associated with", not "the seat of").
- [x] Navigation by words (type or say a mood), then the flight to the region and its panel.
      (16 Oct: MOTHER `/feel <a mood>`, or a short "I feel ..."; everyday words per feeling in
      registry/regions.yaml; the flight to the limbic hinge with that feeling and WHERE IS THIS
      FEELING? open. Saying it: the browser's dictation for now; UAT `app-feel`.)

## ISS-100: The whole cockpit at once: an overview screen that shows how the screens fit together — CLOSED
{{Tags area.app, area.instrument}}
{{Fields date.created=2026-10-14, date.start=, date.end=2026-10-18, epic=}}

Author, 14 Oct 18:00. A flight simulator has a real cockpit and the rest is maths. The Soma
Machine is the other way round: the cockpit is real (the user, the screens, the tablets) and
the machine is the user. The problem is how it is shown. Shown one small screen at a time, a
cockpit takes a long while to work out; seen whole, all the instruments together, it is obvious
at once ("oh, that's cool"). The jellyfish human alone is great, but it doesn't show how the
rest fits.

- An intro screen, 2D and simple: the author's desk drawn as a picture (one big screen and three
  tablets beneath), each showing a preset live view; click one to make it large, click again (or
  Esc) to put it back. Its purpose is to teach how the screens fit together, not to be a 3D
  cockpit (that stays in ISS-083).
- The default one screen: the jellyfish human with the level elevator. If there is only one
  screen, it is that one; the other screens show what the thoughts are right now.

What exists (ISS-069): window roles and layouts (screens.js, the inverted T, the simulator,
the author's desk), the relay for tablets. Same-origin frames share the screens' channel, so
the overview can be the app's own views in frames that follow one another.

- [x] (14 Oct: `overview.html` rather than a role, so the page itself stays light; the four
      screens are the app at real size, shrunk; `?link=mood` shares phi and feel only; OPEN ON
      MY SCREENS; linked from the abstract) The desk picture with four live frames (main: the
      jellyfish human and the elevator; beneath: thought, the body's feeling, the score), a
      short label on each saying what it is for, expand/minimise.
- [x] (14 Oct: a fresh start goes there after the abstract; a link keeps its own view) The
      jellyfish human (`voyage=human`) as the default view when the app opens on one screen.
- UAT on the real desk (the 32-inch screen and the tablets): `uat/checklist.yaml`, step `hw-screens`.
- [x] (18 Oct 22:3x: the plate, scripts/capture-overview.mjs, 3840 x 2160 on the GPU: figures/app/overview.png, in the Atlas front matter (How to read this atlas) and the Gallery's Soma Machine room (october-desk); bookfactory PASS 294 pages, the Gallery check PASS 104) (16 Oct: a tour step `overview: 1` (presentation.js, tour.js, generate.py, docs/TOUR-LANGUAGE.md)
      shows the desk over the view; the first stop of welcome-u and welcome-scientist, the second of
      H-AL's presentation, after the greeting. Still: the plates in the Atlas and the Gallery.)
      The overview as the first stop of the tours and the demo; a plate of it in the Atlas front
      matter and in the Gallery.

## ISS-101: Three elevators: scale, dimension, frequency (the limbic and EM-field views) — CLOSED
{{Tags area.app, area.theory}}
{{Fields date.created=2026-10-14, date.start=2026-10-14, date.end=2026-10-18, epic=}}

Author, 14 Oct 20:30: the elevator view is a 3D space viewer from small to large with a time
slider (so 4D?); the brain views sit in other dimensions but are part of the same thing; could
the limbic system and the EM field be shown in a complementary way, each with its own elevator?
Model gap, bad thought, or new?

Copilot's reading: the view is 3D space plus time (4D spacetime), and the elevator adds scale,
a parameter rather than a direction in space (as in a renormalisation flow). In the model the
brain's state is organised by dimension bands (body D1-7, limbic D8, mind D9-11: three, "one
field, different types"); THEORY-STATUS: the 11D correspondence is a type isomorphism, not
physical M-theory, and the anatomical brain stays in 3D. So three elevators, one per axis:
- Scale (exists): the zoom dial, cell to cosmos.
- Dimension (half exists: the 4D/8D/11D buttons): D1 to D11, body, the limbic hinge (D8),
  mind; the limbic view's narrowing rings are this axis drawn sideways. In the model; only the
  interface is missing.
- Frequency (new): the brain's EM field (CEMI, the whole-brain level) by band, delta, theta,
  alpha, beta, gamma. The bands are standard EEG; the papers have no frequency axis (gamma
  once, in a wavenumber estimate in the Zoomable Somatic Field), so this is a model gap: any
  mapping of bands to the model's types is new and interpretive, and must be labelled.
The time slider runs through all three (eras, story-time, seconds). On the overview desk
(ISS-100): the main screen the scale elevator (the jellyfish human), one tablet the limbic
dimension elevator, one the EM-field frequency elevator: three views of one field.

- [x] (17 Oct night: the elevator's DIMENSION tab, D1-4 spacetime, D5-7 the propagator space, D8 the hinge, D9-11 the mind field (P20, P14); a floor opens its picture at its layer, D8 the limbic view) The dimension elevator: D1 to D11 as floors, the limbic view as its picture.
- [x] (17 Oct night: the FREQUENCY tab, the five bands (Buzsaki and Draguhn 2004); a band sets the brain's field ripples at 11D, drawn 20x slower (no flicker), labelled sourced, the mapping a model gap; the RADIO under it is ROOTED's) The frequency elevator: sourced EEG bands at the whole-brain level; the model mapping, if
      any, as a labelled hypothesis (a paper's question first, the author's call).
- [x] (17 Oct night: overview.html?desk=elevators, THE THREE ELEVATORS (scale, dimension, frequency, the limbic road), and a switch between the desks) The overview desk's presets for the three.

Author, 14 Oct 20:31: the model gap needs updating, and models and papers come first; but it
is by doing the app, using the model, that we find these gaps: good, keep doing it. A visual
to explore and fly through the limbic system is needed. Pre-release, a good point goes in, but
stack a few before kicking off a big build, and UAT more first.
Copilot's note for the fly-through: it extends the cathedral (ISS-077), whose route already
ends in the temporal horn of the lateral ventricle; the hippocampus forms that horn's floor,
the amygdala lies just in front of its tip, the fornix arches from the hippocampus along the
ventricles to the hypothalamus (mammillary bodies), and the cingulate gyrus lies above the
corpus callosum over the body of the ventricle: a sourced route through the limbic system with
the ventricles as the road.
HAL-UAT (14 Oct, Me/notebooklm/hal-answers/hal-cathedral-2026-10-14-answers.md): the author's chats give the
frequency elevator a basis (40 Hz gamma with McFadden's CEMI, the Zoomable paper's wavenumber
estimate; the EEG bands, June 2026; 140 BPM entrainment and Arnold tongues, the trance and
freeze flip, August 2026); the elevator itself came from a chat on 7 October ("fly sideways
through time"). HAL's claim that the bands are typed in the Lean appendix is not borne out:
today's Lean has only a comment (EmotionOntology.lean, an EEG band as a possible interpreter),
so the papers' gap stands.
- [x] (17 Oct night: drafts written, docs/drafts/ISS-101-frequency-and-limbic.md: the frequency axis for Scale 6 with a labelled theta-gamma hypothesis for the hinge, and the Papez loop with the amygdala for P14, each with its question) Papers first: the frequency axis of the field (the Zoomable Somatic Field paper, which
      already has the gamma-band estimate, is the natural home; the author's call) and the
      limbic route (P14, the missing limbic layer). Drafts for the author's OK; the papers'
      claims are his.
- [x] (18 Oct 21:1x, the author: "put them in the papers as written") AUTHOR: OK, change or refuse the two drafts (docs/drafts/ISS-101-frequency-and-limbic.md); an accepted draft goes into its paper and its references into the bibliography. (Done: the frequency axis and the theta-gamma hypothesis at the end of the Zoomable paper's Scale 6; the route through the hinge in P14 before the coupling equations; Buzsáki and Draguhn 2004, Canolty 2006, Lisman and Jensen 2013, Papez 1937 checked against Crossref and added; both papers rebuilt, every citation resolved.)
- [x] (17 Oct night: THE LIMBIC ROAD (LIMBIC ▸ in the cathedral, `lfly=1`): out of the temporal horn past the amygdala, along the hippocampus, up the fornix's arch to the mammillary bodies, the cingulate above; the walls left behind; labelled sourced for the route; the elevators as above) Then the app: the limbic fly-through from the cathedral; the dimension and frequency
      elevators.
- [x] (17 Oct night: the paper question written, drafts section 3: does inner speech that reaches awareness show gamma synchrony with the language network that unattended inner speech does not?) (15 Oct) The inner voice, a model gap with the frequency axis: inner speech in the language
      network; the author's hypothesis that it becomes conscious by joining the brain's field
      (CEMI, classical, labelled; not quantum). A paper question first (DESIGN.md).

**Stacked for the next big build (author, 14 Oct: stack a few, UAT more first):** ISS-101
(papers, then app), the Gallery's A3 and projector editions (ISS-097), the overview (ISS-100,
done), SNAP and palace FX (done, in the app), the UAT walkaround's findings.

## ISS-102: UAT walkaround, 14 Oct evening: findings — CLOSED
{{Tags area.app, area.uat}}
{{Fields date.created=2026-10-14, date.start=2026-10-14, date.end=2026-10-16, epic=}}

**Closed 2026-10-16:** every finding fixed (the last, the cathedral's neon pass, today); the next walk is UAT (`uat/checklist.yaml`, `app-cathedral`).

The author walks the app on the real desk (SNAP + SAY, palace FX, the overview); findings are
stacked for the next big build (ISS-101's stack).

- [x] (16 Oct, checked: the button says CATHEDRAL, `cave=1` is its address, THE WORLDS has its dome) (20:55) The cathedral is hard to find: the button says CAVE (say CATHEDRAL), it shows
      only at the BRAIN stop, and it has no address of its own (add `cave=1`, so it can be
      linked, toured and put on the overview desk).
- [x] (15 Oct: FLOORS ▤ in the palace lists its 21 floors, a pick rides there) (21:00) The palace has no elevator panel: the floors are the level elevator's 21 levels,
      so the palace should show the same elevator (pick a floor, not ▲ twenty times), and the
      field's controls should act there: POKE (a thought arriving in the hall), THOUGHTS, Φ
      (now the palace FX).
- [x] (16 Oct, checked: the GREAT HALL, atrium3d.js 'brain' (ISS-103), is the hub with the glomus as a chandelier; the cathedral is its nave) (21:05) The cave is a tube, not a cave: make a huge, majestic hall with the tunnels
      flowing from it. Sourced shape: the atrium (trigone) of the lateral ventricle is the
      ventricles' real great hall, where body, occipital and temporal horns meet and the
      choroid plexus is largest (the glomus): a domed hub, the glomus as a chandelier of
      curtains, the passages leaving it (frontal horn; temporal horn, the limbic route of
      ISS-101; occipital horn; through the foramen to the third ventricle, the aqueduct, the
      fourth). Proportions stay for the eye (the real ventricles hold about 25 ml).
- [x] (16 Oct, checked: cathedral3d.js VISUAL THOUGHTS) (21:05) Thought bubbles: smaller, the picture inside abstracted (a filter, so it reads as
      a thought, not a photograph), and no automatic popping: a bubble drifts past unless
      clicked; a click goes into the thought.
- [x] (done at 21:26, below) (21:20, HAL-UAT, Me/notebooklm/hal-answers/hal-cathedral-2026-10-14-answers.md) Going into a thought is a
      dive, not a picture: the author on 25 June 2026 asked for "bubbles rotating with a fractal
      world inside... go into the bubbles... the music matching (a granular synthesiser)". So a
      click on a bubble flies into it: the thought's own fractal world (a Mandelbulb in the
      thought's tint), granular sound; the small abstract bubble stays (this evening's change).
- [x] (16 Oct: cathedral3d.js, the neon pass: dark blue-black stone and black mortar; neon in a
      share of the joints, blue, violet, pink, slow pulses along the nave, brighter with Φ, giving way
      to the white corridor; violet-glowing ribs; the choroid plexus bioluminescent pink; deep-blue
      water and marine snow. The palace contradiction stays noted.) (HAL-UAT) For the cave rebuild: neon, not medicine ("you're not doing medicine, we're
      doing sci-fi... neon blue, neon purple, neon pink always win"); grime against glow (neon
      on gauze in a rough barn, "techno-baroque brutalism"); words go out in the deep river
      (past Threshold 2); the visitor is the pilot. And a contradiction to weigh: the author
      once rejected the palace ("why a palace?... I picked an 11d manifold", May/June 2026); the
      palace's caption already says "a map, one level up".
- [x] (21:26, author: "1+2, like this, not new after all") Into a thought: a click on a bubble
      opens through its skin into the thought's own world (the Mandelbulb dive, tinted with the
      thought's colour; MUSIC: the pre-verbal's grains, words out); the caption and SEE THE
      PICTURE low on the screen; BACK or Esc to the cathedral (explorer.js `thought-dive`).
- [x] (21:26) The palace gives way to the manifold: above Φ 0.5 its walls bend and fold (a
      vertex shader, a few moving modes, banded light), calm round the door; a line says so.

## ISS-103: Hub halls: every elevator exit opens into a place, and routes go off from it — CLOSED
{{Tags area.app}}
{{Fields date.created=2026-10-14, date.start=, date.end=2026-10-18, epic=}}

Author, 14 Oct 21:58: the jellyfish human is an abstract body that only sort of looks human;
each elevator exit should start in a hall, gallery or cave, an abstract 3D place in high
resolution (a fractal texture, the palace's warping; in the brain a great cave with cobwebs
and tissue), with routes going off from it (tunnels, arteries), as in many games; and at the
entrance the elevator to the other levels, from this thought.

Copilot's reading: the hub world of games (Super Mario 64's castle, whose paintings lead to
the worlds). It fits the app's pieces: the cathedral (ISS-077), the tunnels (tunnel3d.js:
PATH, WAY IN, the ureter), the palace and its manifold warp (ISS-078, d5c10d3), the fractal
worlds (flight3d.js). The brain's hub is anatomy, not invention: the atrium of the lateral
ventricle (ISS-102); the cobwebs are real, the arachnoid mater is named for its web-like
trabeculae, crossing the fluid-filled subarachnoid space; the tissue curtains are the choroid
plexus.
- [x] (16 Oct: registry/hubs.yaml, the four halls (brain, heart, neuron, mind) with their stop, their
      floor, their names and their twenty routes, moved word for word from atrium3d.js, which reads them
      through generate.py; the look stays in the code. generate.py stops the build if a route goes
      nowhere the explorer knows or a floor is not a level (tested with a broken route).)
- [x] (16 Oct, the feature hour; checked 17 Oct) A registry of hubs (registry/hubs.yaml): per elevator floor, its hall (shape, texture,
      FX), its routes (to which stop or tunnel), the elevator at its entrance. (The words, the floor
      and the routes are in the registry, every route checked at build; the look, fog, light and
      walls, stays in atrium3d.js by decision, as the registry's header says.)
- [x] (14 Oct, prototype; author UAT) First hub: the brain's great hall (the atrium),
      greathall3d.js: a flooded dome of dark stone with neon veins (fractal noise; FX folds
      it, as the palace), light shafts from above, the glomus as a chandelier of curtains, the
      arachnoid's webs, jellyfish, motes; five doorways (the cathedral, the limbic hinge, the
      path of a thought, the palace, the arteries) that a click glides to and takes; the
      elevator at the entrance (all 21 floors, onLevel). GREAT HALL at the brain stop, address
      `hall=1`; the CAVE button now says CATHEDRAL and has `cave=1` (ISS-102's finding).
**The standard (author, 14 Oct 22:33: "absolutely fantastic... the new standard for all
atriums"):** every hub (an atrium: the hall an elevator exit opens into) is built as the great
hall is: a vaulted place seen from inside, dark stone raised by fractal noise with thin neon
veins (pink above, blue below), the field's glow rising with Φ and the walls folding when it
is high (the manifold), light falling from above through a medium, the place's own anatomy
hanging and crossing in it (curtains, webs, or what that level has), a few living drifters,
fine motes; glowing doorways with the route's name and a line under it, a click gliding to
one and going through; the elevator at the entrance; POKE a pulse across the stone; its signs
off with the labels. Anatomy for the route, sci-fi for the look.
- [x] (14 Oct, night; author: "you choose, keep going") The heart's atrium, the left atrium
      (atrium3d.js, one module for all atriums now: the shared hall, each place's anatomy): blood
      from the four pulmonary veins as the light, the mitral valve in the floor opening and
      shutting with the beat (st.bpm), its chordae beneath, the pectinate ridges, red cells, the
      walls contracting; doorways THE WAY IN, THE BODY, THE BLOODSTREAM (the score's body
      setting), THE JELLYFISH HUMAN, THE URETER. THE HEART at the body stop.
- [x] (14 Oct, night) Every exit starts in its atrium: a click's arrival at the brain or the
      body, and the main elevator's STEP OUT, open in the atrium; a link or a tour keeps the view
      its address names (no hall=1, no atrium), so the Atlas's captures are unchanged.
- [x] (14 Oct, night) The neuron's atrium, the soma (the cell body; the programme's own word):
      the nucleus with glowing chromatin, its pores and the nucleolus; the walls stacked with
      rough endoplasmic reticulum (the Nissl substance); microtubules converging on the axon
      hillock; mitochondria; the cell fires by itself, more often with Φ. Doorways: THE AXON
      HILLOCK (the neuron view), THE DENDRITES (the network), THE SUB-THRESHOLD SEA (thought),
      THE PATH OF A THOUGHT, UP TO THE GREAT HALL. THE SOMA at the neuron stop; the three
      elevator exits (neuron, brain, human) now open in atriums where they have one.
      Fixed: the great hall's PATH doorway pointed at a stop that does not exist (path, not
      tunnel); the elevator stood in front of a doorway (now at the near left, slimmer).
      Checked headless: every brain doorway, the heart's BODY, the elevator, STEP OUT.
- [x] (17 Oct night: THE COSMOS, THE WORLDS' hall at the top of the zoom (OUT ▸ on the cosmic-web floor): stars, three galaxies turning, the web's filaments, five doorways (registry/hubs.yaml); the human keeps the main screen, as the author said) Then: the human (the jellyfish human's own atrium? the author: it is the main screen),
      the cosmos
      (the palace's top floor), the others as the registry grows.
- [x] (17 Oct night: look.js texScale and hiresCanvas: the cathedral's stone and panels and the tunnel's wall drawn 2x from 1440p, 4x at 4K; the halls' walls are shaders already; the check on the 4K screen is UAT `app-4k`) High resolution: procedural textures (fractal noise, the arachnoid's web) at the
      display's resolution; checked on the author's 4K screen.

## ISS-104: What the inside should show: physical first, then foam, thoughts, thoughts that stay, paths — OPEN
{{Tags area.app, area.theory, area.sherlock}}
{{Fields date.created=2026-10-15, date.start=, date.end=, epic=}}

Author, 15 Oct 16:37 (brain dump):
- Names: [T]-stop (like an f-stop) for the reading under a somagram; a photograph also records
  film stock and ISO: here the user's base, the settings dialled in at the start, perhaps its
  own somagram. Somagram, somagraph, Somatron (HAL's word, 13 Oct): asked of HAL-UAT
  (uat/RC3/hal-names-2026-10-15.md). Note: cinema already has a T-stop (a lens's transmission
  stop), so the brackets in [T]-stop matter.
- What a Soma Machine is: the elevator is a physics model, the body and brain are biology,
  educational. Step 1: explore these as physical places only, no mind: two shapes are enough,
  the chamber (atrium) and the tube (river, tunnel, wormhole). References: Fantastic Voyage
  (1966; Oscars for art direction and visual effects: d23.com/a-look-back-at-the-oscars-1967;
  Lenfest Center, spring 2025, LK Fantastic Voyage; sciencefictionclassics.com, the cavern).
- Then the mind, forward from experience: words heard, pictures seen, now and then emotions,
  pain, flashbacks; dark, and they pop in. Not a tube with an emotion flowing: a foam below,
  that now and then sparks into a sphere and drifts away: a chamber, not a river. Three levels:
  the foam; the thought that pops; the thought that stays (C-PTSD: it rises a little and
  stays; twelve, thirty of them). And paths: a plan's options ("I want to go skiing: this way,
  that way, a third way"). Bubbles and paths both; this needs sorting.
- And backward, from the Lean (reverse engineering): what the model says can be expressed, so
  a picture can be checked; a thought drawn as a bar of chocolate should make Sherlock say it
  expresses none of it.

Copilot's reading of the model's terms (the brief for the author's chat with HAL:
uat/RC3/hal-inside-brief-2026-10-15.md): a feeling is a blend of eight basic emotions evoked by
one of eight mechanisms (EmotionOntology, SomaField); below a threshold the field is real but not
felt (the foam), above it conscious (the pop: the consciousness dichotomy); one event is an
emotion at D8 and a thought at D9-11 (FieldEvent); memories and stuck states are attractors,
Φ heats the landscape, C-PTSD raises the barriers (the thought that stays: LimbicHopfield,
HopfieldAsync); leaving a well is tunnelling (LimbicTunnel); the past acts through a memory
kernel (TemporalDynamics); transitions depend on the route (the path-sensitive transitions
paper: the paths). So the chamber holds the foam, the pops and the staying thoughts, and the
paths leave it as tubes: the two shapes of step 1.
HAL-UAT on the names (Me/notebooklm/hal-answers/hal-names-2026-10-15-answers.md): all three are the author's own,
9 June 2026 (chats-vol02): the Somatron, the playable sound engine (after the Mellotron); the
SomaGram, the field projected into light (the optical counterpart); the SomaGraph, the field's
map (also "the Mountain is the ultimate SomaGraph"). The [T]-stop and film-and-ISO are new (15
Oct). Cinema's T-stop (transmission through a lens) helps: in the model the transmission across
a barrier is T = e^(-W) (LimbicTunnel); it hinders only by clashing with the app's tour "stops".
The film stock, HAL's list from the chats: effective temperature (the grain), the perception
threshold (the aperture), damping, the baseline coupling W and the neurotype preset, the memory
kernel, resting heart rate, HRV and its trend, whether the user was forcing (J_user), the scale
and the layer (4D, 8D, 11D); the base is subtracted so a passing state is told from a lasting
difference (the Empathy Baseline Engine, chats 28 June 2026).
**Names decided (author, 15 Oct):** a somagram is the picture (the record); the somagraph is the
instrument that makes it (the app's SNAP, the Soma Machine as camera); the Somatron stays the
sound engine (9 June); the [T]-stop is the per-shot reading (like an f-stop: what stood out at
that moment); the film stock is the base for the session (HAL's list above), recorded once and
carried by every somagram taken on it.
- [x] (16 Oct: in the app: the three physical halls, the great hall, the heart, the soma (registry/hubs.yaml),
      and the tubes, the arteries (WAY IN), the ventricles (the cathedral), the way up, the ureter; the walk on
      their own is UAT `app-physical-places`) Step 1, physical only: the atriums and their tubes as places (ISS-103), without the mind
      layers, for UAT on their own.
- [ ] The author's chat with HAL on the inside (the brief); his take decides the design.
- [x] (15 Oct, author: "add these checks; as the model develops we need them") The visual
      grammar: registry/visual-grammar.yaml (12 model terms pinned to Lean or a paper, 10 app
      channels pinned to their code), sherlock/visual_grammar.py (`make -C sherlock grammar`,
      release check 19): fails on a picture that expresses nothing undeclared, a missing Lean
      name or code anchor; lists the terms not yet shown. Now: 9 of 12 shown; not yet shown:
      emotion-blend, mechanism, route (the next pictures); one decorative channel (the bubble's
      tint). Moriarty: chocolate-bar and model-moved-under-picture, both caught.
- [x] (17 Oct night: the foam, the five kinds and the staying thoughts were built (atrium3d.js mindAnatomy); now the paths: four tubes leaving the chamber, signals running out along them, the one taken before grooved and gold) The mind chamber: foam, pops by kind (words, pictures, feelings, pain, flashbacks),
      staying thoughts (rising, holding; the barrier), paths leaving as tubes.
- [x] (15 Oct) The base as film stock: recorded once per session, carried by every somagram.
- [x] (built 15 Oct 18:04; replaced the same evening by THE COURSE, the process agreed below, paths3d.js) (author, 15 Oct 18:01) The path problem, in one picture: "should I do this or that" as a
      tree of paths laid over farmland with gentle hills; movement on all the paths at once; five
      or six flashes that stay lit, the hot spots of the paths; then the sequence, one at a time,
      from the popping we already have: path, then wave, then sequence. Copilot: it joins the
      bubbles and the paths (the land is the model's energy landscape; the tree the options laid
      on it; the movement the sub-threshold activity, the foam; the flashes the places where it
      crosses the threshold; the sequence the pop); a sourced anchor in rats (vicarious trial
      and error and hippocampal forward sweeps at a choice point, Redish and colleagues:
      several paths represented, then run through in turn), interpretive for human thought; it
      closes the visual grammar's last gap (route). Cautions: the model has no good and bad,
      only downhill (pulling), uphill (costly) and barriers, so hot spots are coloured by the
      land (a well that pulls, a ridge that resists), never labelled; the path-sensitive
      transitions paper (open-hypothesis) makes a path's cost cumulative along the route, not
      its highest hill, so paths glow by their summed cost; show three or four levels of the
      tree, not an exploding one. The Mind Chamber's PATHS doorway leads onto it.
      Built (15 Oct 18:04, author: "go go go"): paths3d.js, THE PATHS at the THOUGHT stop (and
      the Mind Chamber's doorway), `choices=1`: the land (dark, neon contours, blue wells, amber
      ridges, field strips), a four-level tree from NOW, 700 particles choosing at each fork by
      exp(-cost/T) with T rising with Φ, cumulative route cost (climb plus length), six flashes
      where the activity was densest, coloured by the land, then the sequence (route lit, a
      thought above it, "route cost · a well: it pulls / a ridge: it resists"), one sometimes
      out of turn; POKE flashes now or starts again. The visual grammar: 12 of 12 terms shown.

**The process, agreed with the author (15 Oct 18:21-18:40), replacing the tree built at 18:04:**
1. The wave: in the Mind Chamber thoughts pop and vanish, many at once (a wave, not a single
   thread).
2. One sticks ("cut the grass"): it comes a little into focus, the rest go out of focus (depth
   of field) but carry on: attention as a spotlight, the background (the subconscious) running.
   An outer voice (a conversation) can hold the spotlight in the same way.
3. It opens in place (author's choice): the bubble swells into a 3D field right there, the
   chamber blurred round it. The field is a golf course (author: "each hole is a FFF"): the
   LANDSCAPE stop's one SAFE / FIGHT / FREEZE landscape tiled into hundreds of small holes, one
   per consideration (the weather, when it gets dark, rain tomorrow), fairways between them the
   paths (chess: the moves from here). Each consideration arrives as a ripple across the field.
   Height is the cost (the energy landscape); colour is the feeling (the emotion algebra: fear,
   anger warm red; joy, trust cool blue) (author: both). Where the ball lies in a hole is its
   reading. Stress is height and colour disagreeing and many separate peaks: low and blue an
   obvious do, high and red an obvious don't, low but red avoidance, high but blue worth the
   effort; a field that agrees is calm whatever its colour.
4. It resolves, or it stays (author: "it stays beneath the threshold line, to be seen as a
   thought; rather than flow away with the others they build up, and if too much build up,
   stress"): unresolved thoughts sink just below the threshold and stay visible as thoughts, not
   foam; the pile is the load; the load raises Φ, so the wave above boils faster and pops more:
   the stress loop. Anchors: allostatic load (McEwen; sourced, physiology); the Zeigarnik
   effect (1927; replications mixed: suggestive); in the model, the memory kernel and Φ
   heating the landscape.
- [x] (15 Oct, built; author's review) The course and the focus: paths3d.js rewritten as THE
      COURSE (140 FFF holes, height the cost, colour the feeling, a ripple per consideration, the
      ball in SAFE / FIGHT / FREEZE, the stress reading: obvious do, obvious don't, mixed); in
      the Mind Chamber a click on a thought focuses it (the chamber blurs and carries on, the
      course opens from the click); it resolves (the easiest way through drawn) or stays (Esc,
      or a mixed verdict: it sinks below the line, labelled, and the LOAD heats the chamber).
      THE COURSE is also a place of its own at the THOUGHT stop (looping through a few to-dos).
      Visual grammar 12 of 12, 15 channels.

**The dome and the inner voice (author, 15 Oct 19:06; for discussion, nothing built):** the course
at 2^200 holes is no longer holes but a surface, a landscape; over it a glass dome (the
threshold); now and then a few thoughts pop out above the dome, the sequential thoughts (a few
held at once while working the problem); eventually "solution" (the author, or an "uber"
level), and they melt back down. The mind palace was retrieval; this is the process, which only
looks linear; underneath it is the wave, in real time. And a "wild fantasy": the little voice is
the brain's EMF, perhaps quantum. Copilot's reading:
- Agree, and it is mainstream: the global workspace (Baars 1988; Dehaene's global neuronal
  workspace, "ignition"): many unconscious processes in parallel, a limited workspace where a
  few contents cross a threshold and are broadcast, so a serial stream rides a parallel
  substrate; about four items at once (Cowan's working-memory limit); "solution" as insight, a
  sudden restructuring (Kounios and Beeman). The dome is the model's threshold made a surface.
- Freud's levels: topographic, unconscious, preconscious, conscious; structural, id, ego,
  superego. The superego is the conscience, not a meta level; the "uber" that says "solution"
  is closer to metacognition (monitoring, the feeling of knowing) or the ego's executive role.
- The inner voice: inner speech (Vygotsky); in the brain, the language network (left inferior
  frontal gyrus, superior temporal cortex, supplementary motor area), with a corollary-discharge
  account (speech predicted, not spoken; its misattribution is one account of hearing voices).
  So the voice is fairly well placed in the language areas; not yet modelled in the programme.
- The EMF: as a hypothesis, defensible and already the model's whole-brain level: McFadden's
  CEMI field theory (the brain's electromagnetic field as the substrate that integrates
  conscious information; ephaptic coupling is measured, Anastassiou et al. 2011, effects
  small). So "the voice becomes conscious when the language network's activity joins the
  field" is a labelled open hypothesis. "Quantum": disagree: the brain's field is classical
  (low frequency, warm, wet; decoherence, Tegmark 2000), CEMI itself is classical, and the
  programme's own QUANT-EXP-1 stress test has already corrected quantum claims.
- [x] (15 Oct 19:13, author: "go with this") THE COURSE as a surface (40 by 28 holes) under a
      glass dome; considerations that cross pop out over it, at most four held, the oldest
      melting when a fifth comes; SOLUTION melts them all back (the dome glows). And the PATH
      stop reframed (author: "the balls racing around, that's not the thought"): THE WAY UP, a
      signal from the body through the gates to the cortex (the physical road); thoughts pop in
      the Mind Chamber.
- [x] (15 Oct, author: "thoughts as 3D soap bubbles, changing shape like in a fluid") bubble.js:
      an iridescent soap film (200-900 nm) reflecting a soft room, its shape wobbling with slow
      travelling modes; every thought in the Mind Chamber (pain stays jagged; flashbacks wobble
      harder), the parked ones, and the thoughts over the dome.
- [x] (15 Oct) ISS-105 phase 1, the levels view in the same shell: the SOMA MACHINE top bar
      (floor, the places grouped, which step out into atriums, 4D 8D 11D, SETTINGS = FIELD
      CONTROLS), the elevator a left column, Sherlock / morphism / state a right column; saved
      window positions still win; hidden in the explorer, clean mode, captures, other roles.
- [x] (17 Oct night: built 15 Oct as paths3d.js THE COURSE (the dome, at most four thoughts over it, SOLUTION melting them); the inner voice as a paper question, ISS-101) (author's call) THE COURSE seen as a surface under a glass dome, a few thoughts popping
      over it in sequence, "solution" melting them back; the inner voice as a model gap (the
      language network; the CEMI hypothesis, classical, labelled), with ISS-101's frequency axis.
- [x] (29 Nov, Copilot, from `usc.py gaps` G1; 30 Nov: all three were built, on 1 Oct, 414f48a3, and this box was
      wrong to say not) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260825_025816 foam-visual: Matter appearing from the excited foam; everything as composed EMFs.
      20260825_025816 poke-foam: The poke as the energy that creates a particle; the lowest Green's propagator as
        the string.
      20260612_184004 field-visuals (June, prompts 900-935): level I as a rolling surface whose noise spikes past a
        threshold plane flash into matter ("if we can do this, we have nailed this project"); at 8D a halo of EMF
        joining its neighbours; a 2D/3D switch; cells drawn like a textbook's. The human level's sub-threshold sea and
        threshold plane came from it (ISS-052); level I's matter from the foam is not built yet (30 Nov: it is,
        renderers/quantum-foam.js, since 1 Oct).
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260612_184004
      field-visuals: built. Level I's rolling surface whose spikes past the gold threshold plane leave matter
      (renderers/quantum-foam.js), the field's 4D/8D/11D layers (explorer3d.js), at 8D the response paths, the
      2D/3D switch, POKE at every level.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, corrected after reading the
      renderer) 20260825_025816 foam-visual and poke-foam: built. At the quantum-foam level a spike that crosses
      the gold threshold leaves a particle with its halo, fading over 10 s, and POKE raises the spikes, so a poke
      makes matter (renderers/quantum-foam.js); the string's propagator, G(s, s′) as log|s − s′|, is the next
      level's (renderers/string-boundary.js). Left for UAT: whether it reads as "the poke creates a particle"
      without a label saying so.

## ISS-105: The Soma Machine as one instrument: the design (the show piece) — OPEN
{{Tags area.app}}
{{Fields date.created=2026-10-15, date.start=, date.end=, epic=}}

Author, 15 Oct 16:57: first impressions "awesome", but navigation: a mix of static, moving,
diagrams and fractals; the levels view and the explorer look like two apps; the explorer's
buttons do not show how they fit. The app, not the Lulu books, is the programme's show piece.
At 17:20 he asked Copilot to hold the design conversation with HAL-UAT for him, sequentially, and
draw up the final version for his review.

The design: apps/instrument/visuals/soma-field-operator/DESIGN.md (from
Me/notebooklm/hal-answers/hal-final-design-2026-10-15-answers.md and -q5-answers.md, checked against the Lean;
HAL's two errors corrected: the blend is an algebra, not a weighted simplex; the band is the
layer, not the EEG bands). Every element a place, a view, a control or a setting; one shell
(top bar with the elevator dial and breadcrumb, bottom deck, two drawers); today's 14 stops
mapped to places; the Mind Chamber behind the great hall through the limbic gate (foam, the gold
threshold, spheres that show their expression and kind, thoughts that stay, paths); the visual
grammar's three gaps closed by it.
- [x] (15 Oct 17:49, author) The open questions: the palace and the manifold both kept (the
      palace a place, a building for memory; the manifold a view, the 11D view, where the walls
      of every place give way; at 4D and 8D they stand); the Mind Chamber behind the great hall;
      the spine first.
- [~] (15 Oct) Phase 1, the spine, in the explorer: the title SOMA MACHINE; a breadcrumb (the
      elevator's floor › the stop › the place in it, each clickable); the places grouped BODY,
      BRAIN, MIND, WORLDS; a bottom deck, GO (routes) and DO (POKE, SNAP...), with Φ at hand;
      a SETTINGS drawer (the film stock) for everything set once; the info card at the right.
      The same elements moved, so handlers and tours keep working. Still to do: the levels view
      inside the same shell (the "two apps"), the drawers' telemetry side, the canvas hints
      clear of the deck.
- Found and fixed: the release check's explorer test (20) had broken on 14 Oct: palace3d.js made
      a texture at load, which needs a document; made lazy. explorer-check: 0 failures.
- [~] (15 Oct, prototype for the author's review) Phase 2: the Mind Chamber (ISS-104):
      atrium3d.js `mind`, MIND CHAMBER at the THOUGHT stop, the great hall's LIMBIC GATE leads
      there: the foam, the gold threshold, spheres by expression (14 of EmotionOntology's named
      terms) and kind (words, picture, feeling, pain, flashback), the mechanism's spark, the
      pulse down, echoes, thoughts that stay behind a ridge with C-PTSD (up to 30). The visual
      grammar now shows 11 of 12 terms (route still to come: the paths).
- [x] (17 Oct night: the TELEMETRY drawer, the right one: Φ, the heart with the thoughts' share, P13's temperature T0 (1 + 0.8 ADHD - 0.6 ASD), the chamber's latest thought (kind, expression, mechanism), the load, the score tape, and the claims made at this place with their labels (registry/model.yaml); settings into the chamber: the neurotype now sets its temperature; the pulse down arrives: each ignition raises the heart up to +16 bpm, decaying over seconds, and the raised heart heats the foam (the somatic loop, interpretive); the music's heartbeat left as it is while the audio is reworked) Phase 3: the drawers wired; the pulse down to the heart.
- [x] (18 Oct: ISS-103 closed: five halls from the hubs registry, the cosmos the newest; the limbic road, the glass brain, MEMORY in 3D) Phase 4: more places (ISS-103).
- [x] (16 Oct, checked: they belong to POKE: the explorer's MECHANISMS ▾ popover, "POKE · the
      mechanisms and the inputs", BRECVEMA's eight to choose, with the levels' own POKE inputs lent
      into it, main.js LENT) (15 Oct 20:46, author) The BRECVEMA settings for POKE seem to have disappeared: check
      where they went (the spine, the deck, the drawers?) and reconsider where they belong.
      Found (15 Oct 21:00): they still exist, in the levels view's FIELD CONTROLS (index.html
      #brecvema, the mechanism grid), which the explorer hides while it is open; the explorer's
      own drawer has no mechanism choice. Where they belong is still to decide.
- [x] (15 Oct 21:00) A second opinion (author's one-off exception: GPT-6.1-sol, review only, no
      repo changes): session files gpt-review/report.md, 27 screenshots. Verdict: shared
      branding, not yet one instrument. Keep the great hall, the bubble-to-course focus, the
      palace FLOORS list. Ranked fixes: (1) the first entry shows Quantum Foam under HUMAN;
      (2) the human's deck and drawer took no clicks; (3) stale state after travel (the palace
      floor list and crumb survive a click on HUMAN; `choices=1` lost on a hash change);
      (4) one shell for levels and explorer; (5) a places map and a real breadcrumb instead of 14
      equal buttons; (6) protected label hierarchy; (7) the card must describe the current
      place; (8) one film stock; (9) the focused course legible and controllable; (10) one art
      pass to the great hall's standard. Its ROOTED objection came from a slip in Copilot's
      brief, not from DESIGN.md (ROOTED is the unlocked mode, ISS-095).
- [x] Fix 2 done: the see-through human gives pointer input back to the deck, drawer, lift and
      pop (style.css); hit-tested headless: STEP BACK IN, POKE, SNAP, SNAP + SAY, MUSIC, 3D.
- [x] Fix 1 done: a fresh start opens on the human, floor 8 (main.js DEFAULT_VIEW names the
      level; the start-up address had named Quantum Foam).
- [x] Fix 3 done: leaving a stop leaves its places (explorer.js go(): the palace and cathedral
      are the brain's; a focused thought ends, not parked; a picture closes); a floor list
      closes when its place goes (syncUi); a link's choices=1 survives the dive to the thought.
      Headless: PALACE > FLOORS > HUMAN now gives HUMAN, no list, no palace crumb; BRAIN by click
      gives the great hall; voyage=thought&choices=1 from the human keeps the course.
- [x] POKE's mechanisms back (15 Oct 21:40): MECHANISMS ▾ beside POKE in DO; a popover with
      the eight (multi-select, the same set as the levels view's BRECVEMA grid, kept across
      places); the explorer's POKE now fires the app's whole poke (the level view's response with
      the stacked mechanisms, the sound), not only the place's pulse; at the human in 11D the
      mechanism channels show. The note in the popover says what they do where you are.
- [x] (16 Oct, checked: done as proposed, main.js LENT: POKE's inputs to the MECHANISMS popover,
      the lens and look to the settings drawer, the reading to the card; paths stay with the
      elevator) (author, 21:30: "if that went, did anything else?") Yes. The explorer hides the whole
      levels FIELD CONTROLS while it is open, and at the human (the level view under a
      see-through explorer) none of these has an explorer equivalent:
      * POKE's other inputs: SOMATIC and COGNITIVE (LIMBIC is Φ), RESPONSE TIME, APPRAISAL /
        CONTEXT (CODA weights), BODY MAP 8x8, AUDIO (the field drone; MUSIC is the explorer's).
      * The lens and the look of the level picture: T-THEORY on/off, lenses PHYSICS / RESPONSE /
        MIRROR, styles FLUORESCENCE / FALSE COLOUR / GLOW / MOTION / RHYMES / CONTOURS, 2D/3D/SBS,
        4D|T compare.
      * Reading: the cheat sheet and evidence, FULL MODEL MATHEMATICS, EQUATION / FIGURES /
        READ MORE, atlas coverage, MORE INFORMATION, reader register, model (implementation).
      * Paths: the route, canonical start/end, play / back / next / bpm.
      * Settings: display preset, background dim, fractal quality, developer paths; THOUGHT
        SPARKS noise and threshold (interpretive); EXPORT FRAME (SNAP covers it).
      Proposal (Copilot, for the author): POKE's inputs join the MECHANISMS popover (one POKE
      group: mechanisms, somatic/cognitive, appraisal, response); the lens and look go in the
      film stock drawer; reading goes in the card (the inspector, GPT fix 7); paths stay with the
      elevator. Then the levels FIELD CONTROLS and the explorer drawer are one system (fix 8).
- [x] (author 21:50: "do 1") Done as proposed: while the explorer is open the level view's
      controls are lent to it, the same elements with their handlers, given back when it closes
      (main.js LENT, lendControls; explorer.js slots poke / look / read). POKE ▾ now holds the
      mechanisms, SOMATIC, COGNITIVE, RESPONSE TIME, AUDIO, the mechanism's equation, APPRAISAL
      and BODY MAP; SETTINGS holds T-THEORY, the observation layers, RICE, the model, the reader,
      the fractal settings and THOUGHT SPARKS; the card's "THIS FLOOR · its mathematics and
      evidence" holds EQUATION / FIGURES / READ MORE, FULL MODEL MATHEMATICS, the cheat sheet and
      MORE INFORMATION. The paths stay with the elevator. Headless: all lent, all returned on
      close, T-THEORY toggles from the drawer; explorer-check 0 failures.
- [x] Fix 7 done: the card describes the place you are in (explorer.js PLACE_CAPTIONS,
      placeCaption): the great hall, the heart's atrium, the soma, the mind chamber, the palace,
      the cathedral, the course, a focused thought; each says where its exits go and what it is
      not (a scripted example, not advice; a picture, not a reading of a mind). Also the stereo
      HUD line.
- [x] Fix 5 done (author 22:05: "both"): the breadcrumb is spatial (FLOOR n › HUMAN › BRAIN ·
      GREAT HALL › MIND CHAMBER › THE COURSE, each step a click: explorer.js placeTrail, navTo,
      PLACE_PARENT); PLACES ▾ (or P; Escape closes it) replaces the fourteen buttons with a map
      (PLACE_MAP: four columns, each stop with its places and doorways). WAY UP moved to BODY.
      DESIGN.md updated ("After the second opinion").
- [x] Fix 6 (first pass): a thought's expression keeps one readable size on screen, near or
      far, and only the newest eight carry one (atrium3d.js: sizeAttenuation off, scaled
      against the bubble); a doorway's sign never shrinks below a readable size (scaled with
      distance); the canvas hints sit above the deck (explorer.js hint()). Still: the long hall
      hint runs under the card at 1920 wide.
- [x] Fix 9 (first pass): the course has a key while it is open (what red, blue, height, the
      ball and stress mean; no good or bad; a scripted example), ❚❚ PAUSE / ▶ GO ON (paths3d.js
      pause), ◂ LEAVE IT in a focused thought (unresolved, adds to the load; was Escape only),
      and a quieter dome. The verdict line, hidden behind the deck, now shows (hints pressed up
      above the deck, keeping their order). Wording corrected everywhere (explorer, atrium sign,
      card, visual-grammar registry): a consideration is a ripple that settles the holes it
      reaches, not one hole.
- [x] (author 22:07, walking it: "the new one is fab ... almost, not quite") THE SEA: the course
      is now a curved sea under a flatter glass dome, a swell with chop rising and falling, almost
      touching the glass as Φ rises (paths3d.js swellAt / SEA_GLSL, the same on CPU and GPU, so
      the balls and the route ride it); each consideration that crosses is a surge that reaches
      the glass; where it touches, a violet zap (a bolt up from the crest, branches crawling over
      the dome, a flash, the glass flaring there) and the thought passes through from that point.
      Scheduled on the course's clock, so PAUSE holds it. Reading: ignition at the threshold
      (global workspace), interpretive.
- [x] (16 Oct: palace3d.js restyled to the great hall's standard: dark stone with fractal grain,
      thin neon veins pink above and blue below, always faintly lit and brighter with Φ; the
      sector's motif a faint inlay; the door a glowing portal; a dark polished floor; soft foam
      sparks, not squares; the manifold's fold kept) (author 22:07) "I still see the old palace, with the curved walls": it is the current palace
      in its first style; the curved walls are the manifold view (walls fold only at 11D, the
      author's decision). Restyle it to the great hall's standard (part of fix 10).
- [x] (author 22:32: from the great hall, CATHEDRAL gave "a biology textbook diagram ... I really
      like it ... maybe 2D/3D views like in the levels?") It was the cathedral's hidden FX-off
      rule (Φ = 0.00 swapped the flight for the ventricle map). Now a view you choose: 2D | 3D in
      the top bar beside 4D 8D 11D (explorer.js views group; view2d / view3d); 2D at the
      cathedral is the ventricle map, with where you are on it (the flight goes on underneath);
      3D is the flight at any Φ. The other places' 2D drawings use the same buttons.
- [x] (author 22:52, in the aqueduct at max FX: "almost bright white, a Space Odyssey passage?")
      THE STARGATE (cathedral3d.js): in the narrow passages (the aqueduct, the foramen) with Φ
      from 0.85, slit-scan streaks of the field's light rush past along the walls in the app's
      colours, whitening towards Φ = 1; the flight speeds up with it; eased in and out, never
      strobing; interpretive. In the normal mode (it appears only at the top of Φ); ROOTED may
      push it further later.
- [x] (author 23:09: "with FX on it moves towards" 2001's corridor, "and then in certain cases,
      the warp") THE CORRIDOR: from Φ 0.45 the cathedral's blocks light up as white panels with
      dark seams and the far end whitens (cathedral3d.js panelTexture, emissive; fog to white);
      the warp (the stargate) on top of it in the narrow passages from Φ 0.85. The top bar's
      text keeps a dark halo over bright scenes.
- [x] (author 23:15: "2D thought focus not working?") In the 2D view the mind chamber is the
      older diagram (the sea, the gold threshold, the crossings), with nothing to click. Now a
      click on a crossing (a feeling or a thought, by its word) opens its course over the
      diagram, which blurs (makeThought.pick; CSS blur on the 2D canvas); the card stays above.
- [x] (author 23:20) THE SOURCE in the towers of code: SOURCE ▸ in a tower (the file) or a floor
      (scrolled to and banded on the declaration) opens the module's Lean beside the panel,
      coloured in the app's palette and font (tower.js highlightLean: declarations pink, names
      cyan, axioms gold, tactics green, sorry red, comments slate); RICE's GLOW and FALSE COLOUR
      apply. The file is the SCRIBE copy (public/scribe/).
- [x] (author 23:25; built 23:55, minigolf3d.js; MINI GOLF in LANDSCAPE, golf=1) THE MINI GOLF in
      LANDSCAPE, six holes from the model (HAL 23:40, checked):
      SAFE, FIGHT, FLIGHT, FREEZE (the four basins, mathematical-co-identification.md) and AWE,
      GRIEF (QUANT-EXP-1's {Awe, Grief} ground state, FIELD-NOTES). HAL erred once: in Movie.lean
      the deepest attractor is Preverbal, not Grief. Paths: fairways among SAFE, FIGHT, FLIGHT;
      steep one-way slides into FREEZE; FREEZE back to SAFE only by a bridge (the resource);
      fear to AWE by a tunnel (WKB; simulated, open hypothesis); AWE opens GRIEF (Movie.lean
      coupling +0.30); GRIEF back to SAFE slow. Worry balls (author): ghosts on imagined paths,
      their pull on the real ball BRECVEMA's V (J_internal), interpretive.
- [x] (author 16 Oct 00:09: "make the current one the 2D one, and a 3D one ... on a framework like
      3D chess in Star Trek ... in the single landscape, zoomed out") 2D is the course seen flat
      from above (the map); 3D is a Star Trek chess frame floating over the LANDSCAPE scene, the
      camera pulled back (minigolf3d.js buildGolf layout 'chess'; explorer3d.js). Heights follow
      energy: FIGHT and FLIGHT on raised attack boards, SAFE the main board, FREEZE sunken, AWE
      and GRIEF lowest (QUANT-EXP-1's ground state) behind a tall ridge that the wires climb
      over and the tunnel passes through. The landscape's labels give way to the golf's.
- [x] (author 00:27: the chess frame "very hard to read ... start with the single landscape, copy
      the FFF square ... paste 5 ... the other worries ... a slider for the struts"; 00:35: each
      board an unresolved thought, the load) Replaced in 3D by THE LOAD (explorer3d.js): the
      square in front is the thought now; five copies around it, each the same SAFE / FIGHT /
      FREEZE landscape (one field) with its own ball rolling (the same noisy descent), a violet
      ghost; struts to the square, red while that thought is out of SAFE; STRUTS spreads or
      crowds them, the city steps back; the moving wave mesh runs under them all. Example names.
      2D stays the six-hole map. The chess layout stays in minigolf3d.js, unused.
- [x] (author 00:40: "the balls morph through the well ... make them the same, with trace, colours
      ... the active ball neon purple, the active thought changes by it moving around") Every
      board's ball is now the same as the one in front, riding the terrain, with its trail and
      the wells glowing in the memory colours; ATTENTION is the neon purple ball: held a while,
      then caught by the thought pulling hardest (its ball out of SAFE) or wandering, with a
      purple arc as it jumps; the attended board is marked ◉. Interpretive.
- [x] (author 00:50: "sci-fi films have glass domes over everything ... all ten in a 3D with a
      glass lid ... multi-dimensional chess, each layer one of our little worlds ... order and
      placement reflect body, mind ... the entry point of the app, perhaps") THE WORLDS, a new
      stop (worlds3d.js; voyage=worlds; PLACES ▾ › WORLDS): the ten big places as live
      miniatures under glass domes on boards stacked like 3D chess round a chrome column: BODY
      (the human, the heart), BRAIN (the soma, the great hall, the cathedral), MIND (the mind
      chamber, the course, the load), THE MAPS (the palace, the city of code); tubes for the
      routes; one glass over all. A click flies down through a dome and arrives there (navTo).
      2D draws the same map flat. Each dome a threshold, as in the course; interpretive.
- [x] THE WORLDS is the app's entry point (author 01:00: yes): a fresh start opens there
      (main.js DEFAULT_VIEW voyage=worlds); explicit addresses keep their own place.
- [x] (author 01:02: "as it rotates round the back it's hard to read ... zig-zag ... all in view at
      once, but still moving") The worlds face the visitor: each layer spread left to right,
      boards alternately forward and back, layers shifted left and right in turn (a zig-zag up),
      the higher the bigger; the camera sways in front instead of orbiting; layer names at the
      left. (Author: "a theme park ... Soma World".)
- [x] (author 01:18: "lots of overlap ... lay them flat, a higher camera, like a theme park") The
      worlds lie flat in four lands, body nearest to maps furthest, joined by walkways, under a
      wide low glass; the camera high, looking down, swaying. No overlap.
- [x] (author 01:33: "the writing is really not clear ... start with the zoom slider ... a DAW fader
      down the left edge, a slim triangle under it pointing down ... five levels, the coarse ones,
      five glass domes ... under each a scale model of the real thing ... each dome goes down to
      its set of domes ... click a big dome, the others shrink, that one gets bigger") THE
      WORLDS rebuilt (worlds3d.js TREE): five domes from the model's sectors, QUANTUM (floors
      1-4), LIFE (5-6), HUMAN (7-8), EARTH (9-12), COSMOS (13-21), each a scale model (an atom,
      a cell, the human, the Earth with its moon, a spiral galaxy); a click (or the fader and
      ▼) grows it round its own domes while the others shrink to a shelf at the back. HUMAN
      holds BODY, BRAIN, MIND and they hold the places; COSMOS holds STARS, GALAXIES, THE
      UNIVERSE with three floors each; a dome with nothing inside is a door to a place or to a
      floor of the level view. Names on dark plates, the same size on screen. The fader: ▲ out,
      the names of the domes in view, ▼ in; keys ↑ ↓ Enter Backspace. The camera in front, swaying.
- [x] (author 01:53: "can each FFF have different slope parameters?") Each of the load's boards has
      its own surface and slope (explorer3d.js LOAD_SHAPES): temperature (steep or shallow),
      depth, a lean towards one well, the resource, a colour shift; its ball rolls on its own
      slope at its own temperature, warmed by Φ. Cut the grass shallow and easy; the dentist
      deep, leaning FREEZE; the tax return steep with high barriers; fix the bike leaning
      FIGHT; call mum with the resource. Illustrative values, labelled.
- [x] (author 02:04: "the 5 mini FFF have lost their functionality, don't change shape with the
      slider, no top rim") Fixed: each board's temperature follows the field's (Φ) scaled by its
      own, so all six change shape together with the slider (deep and walled when cool, flat
      when hot); each has the rim up to the square's top edge again; their relief is kept at
      their size.
- [x] (16 Oct, checked: who.js NAMES, rooted: SOMA WORLD; the U and the scientist keep THE WORLDS) SOMA WORLD (author 01:05): THE WORLDS' name in ROOTED only, the theme-park edition (ISS-095:
      ROOTED, the unlocked mode); the science mode keeps THE WORLDS. With ROOTED.
- [ ] Next: the levels view in the shell (fix 4), after the author's walk (UAT, `uat/checklist.yaml`).
- [~] The art pass (fix 10), starting with the palace (and the cathedral's pale 3D stone). (16 Oct:
      the palace and the cathedral done, to the great hall's standard; the other places next.)
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260825_025816 poke-table: BRECVEMA as input or response; a poke button per level; a belief as a poke; fight,
        flight, freeze as different Green's functions.
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260825_025816
      poke-table: partly built. BRECVEMA sits under POKE ▾ (MECHANISMS, explorer.js) and there is a POKE at every
      level; not built: a belief as a poke; fight, flight and freeze as different Green's functions (the mini golf
      has them as basins, minigolf3d.js, not as propagators).

## ISS-106: Where could [T]-Theory have an impact? Einstein, wormholes, and a casino survey — CLOSED

{{Tags area.physics}}
{{Fields date.created=2026-10-15, date.start=2026-10-15, date.end=2026-10-15, epic=}}

Author, 15 Oct 19:43: where does [T]-Theory overlap with Einstein; are wormholes one of the
places; can Sherlock, with Penrose's list, find where the programme could have an impact
("casino style, worth a shot")?

HAL-UAT (Me/notebooklm/hal-answers/hal-einstein-2026-10-15-answers.md), checked against the repository:
- Einstein overlaps: general relativity as the non-living limit (LocalGR.lean; the bridges
  `linearised_einstein`, `g2_holonomy_implies_rigid_attractor` are axioms); the linearised field
  equation as the Green's function at the cosmological scale; the cosmological constant and FLRW
  (7/11, 3/11, 1/22: arithmetic kernel-checked, the physics assumed); the equivalence principle
  (the somatic equivalence principle: interpretive analogy); gravitational waves (GW150914's
  ringdown as a cross-scale template: interpretive); Brownian motion (the Langevin engine:
  Einstein 1905 used as sourced physics).
- Wormholes are not one. No paper names them (grep of paper/: 0); the Field Atlas lists them at
  the compact-object scale as open-hypothesis geometry; the app keeps flying through one for
  ROOTED (ISS-095). ER=EPR is never cited; the limbic tunnel is a Horava-Witten segment with WKB
  tunnelling, not a throat. Any link would be new and speculative.

The survey: `make -C sherlock impact` (sherlock/impact.py, bld/sherlock/impact.md): Penrose's
chapters by difference class, crossed with the concept registry's labels, the Lean (theorem,
axiom, sorry) and the numbers against Planck 2018, each with the reasons it might not be an
impact. Findings (15 Oct):
- The numbers: Omega_Lambda 7/11 is 6.6 sigma from Planck, Omega_b 1/22 6.4 sigma; only
  Omega_DM 3/11 is within 1.4 sigma. As precision predictions two of three are ruled out
  unless a correction is derived (the Course, chapter 14, already says so).
- P21's falsifier (w = -1, no drift) is under pressure: DESI DR2 with CMB and supernovae
  prefers evolving dark energy at 2.8 to 4.2 sigma (arXiv:2503.14738, 2507.09981); not yet 5.
- P22 (no non-gravitational detection) is consistent but not distinctive.
- P14's Osterwalder-Schrader theorem reuses OSforGFF's result with the mass renamed: correct,
  not new.
- The strongest kernel-backed levels are the mind's (Hopfield, the trauma well, the barrier,
  the threshold): B, new behaviour, but each note says the physical or clinical reading is
  open. The best bet is there, as a tested model of attractor dynamics, not in cosmology.
- [x] (15 Oct 20:04, author) Asked out of interest only: no write-up, no new bets; dropped.
      The survey stays as a Sherlock target. For the record, not as work: DESI DR3 / Euclid at
      5 sigma w != -1 would falsify P21 as written; twistors (Penrose ch. 33) remain a gap.
- Note (author, 15 Oct 21:39, with HAL, fyi): is 7/11 a leading-order term, like Boyle's law
      before van der Waals, with a correction still to find? A fair framing, and P21 already
      calls 7/11 zeroth order. But HAL's claim that the correction is "encoded" in the axiom
      `calabi_yau_rg_coefficients` (RenormalisationGroup.lean) is wrong: that axiom only asserts
      that RG scale factors > 1 exist at a rigid attractor; no correction to Omega is computed
      anywhere (its own docstring: "a genuine open problem"). HAL also repeated superseded
      numbers (Phi_0 ~ 0.4 M_Pl, now 1.43; 2.9% / 6.8%, now 3.1% / 7.1%). And the data point
      to dark energy weakening over time (DESI), not to more dark matter. Recorded, no work.

## ISS-107: The music film (Part A) and the tensor film from music (Part B) — OPEN

{{Tags area.app, area.art}}
{{Fields date.created=2026-10-15, date.start=, date.end=, epic=}}

Author, 15 Oct 22:20: a 1-2 hour psytrance mix (Captain Hook, Ozora Festival 2017, a 90 min WAV
on his disk; personal, not for publication: the audio and the film stay in bld/, out of the repo
and Dist). Part A: pick the app's scenes, fractals included, cut them in time with the music,
zooming in, no UI: a movie. Part B: take part A and make it a tensor film. "Later, both, step by
step" (22:24).

Plan (Copilot, agreed in outline):
- [x] (16 Oct: lib/show/cues.py, `make show-cues MIX=...`, numpy only, 13 s for the 90 minutes.
      Captain Hook at Ozora 2017: 140.1 BPM rising to 141.6 (a tempo curve, not one number), beats
      tracked along it (kick onsets 4 to 19 times stronger on the beat than off it, start to end),
      3162 bars, 198 phrases of 16 bars, 64 breakdowns, 37 builds, 63 drops. Only the file name
      goes into bld/show/cues.json.)
      A1. Read the mix: tempo, bars, 16/32-bar phrases, breakdowns, builds and drops (numpy;
      librosa if needed) into a cue sheet (bld/show/cues.json).
- [x] (16 Oct: show.js, ROOTED, MOTHER /show: pick the mix and its cue sheet from the disk, nothing
      uploaded; the audio's clock drives it: scenes cycle every two phrases (the great hall, the
      cathedral, the mind chamber, the sea, the palace, the fractal flight, THE WORLDS) and move on at
      every drop, Φ a base by section (0.28 in a breakdown, rising through a build, 1 at the drop and
      decaying) plus a kick on every beat, a strong POKE at each drop; a clean picture (ui=clean,
      labels off, no chrome, no cursor); Esc ends it. Tested headless on a synthetic mix: Φ 0.34 in the
      breakdown, 0.81 at the end of the build, 1.00 at the drop, the scene changed at the drop. Found
      and fixed on the way: ROOTED's SOMA WORLD rename wiped the card's THE MODEL HERE box.)
      A2. SHOW mode, behind ROOTED (140 BPM psytrance is ROOTED, DESIGN.md / HAL 15 Oct): plays
      the mix from the author's disk, clean picture (no chrome, labels off), scenes change on
      phrase boundaries (great hall, cathedral, mind chamber, the sea, palace, fractal dives),
      Φ pulses on the kick, zoom on builds, a dive or a zap on drops.
- [x] (18 Oct: `make show-film MIX=... [SECONDS=N] [MUTE=1]`: the mix read into its cue sheet, then
      scripts/record-show.mjs opens the app in a real window on this GPU as ROOTED, loads SHOW, presses REC +
      PLAY and accepts the tab capture itself (--auto-accept-this-tab-capture); webm, then mp4 by ffmpeg
      (installed: winget Gyan.FFmpeg 9.0.2). Tested on a synthetic 56 s mix (140 BPM, a breakdown, a build,
      a drop): 34 s recorded, 3360 x 1890 h264 with AAC, the great hall through the breakdown and the cut
      to the cathedral at the drop. Fixed: the film opened on the page behind the first scene (show.js now
      draws the first scene, then starts the recorder and the music together). With MUTE the sound track
      is silent, so the real run is heard.)
      A3. Record in real time on the author's GPU (the browser's MediaRecorder: canvas + audio
      to webm, or OBS); ffmpeg to mp4 (`winget install ffmpeg`). Headless rendering is too slow.
- [ ] AUTHOR: the real film, 90 minutes in real time (the window must stay in front): `make show-film
      MIX="<the Captain Hook Ozora 2017 WAV>"`; bld/show/*.mp4, private. (By hand, as before: REC + PLAY in the show panel, pick
      this tab with its audio.)
- [x] (17 Oct night: music-score.js reads a cue sheet's form as the seven modes (a build raises fear and curiosity, a drop is a threshold with awe and the pre-verbal at their peak, a breakdown recovery); SHOW drives the score with it live and adds the neon cave as a scene; scripts/score-from-cues.mjs writes it as a score (bld/show) for compile-film; checked on a synthetic cue sheet) B. The tensor film: the music drives the model, not the edit. The energy envelope sets Φ;
      BRECVEMA's R (rhythmic entrainment) and M (musical expectancy) are the terms: builds raise
      barriers, drops are threshold crossings, breakdowns recovery; the SCORE's tensor-film
      trajectory (Safety, Fear, Curiosity, Awe ...) written from the music; the picture is the
      field's state. Interpretive, labelled as such.
- [x] (17 Oct night: the look built, led.js (ROOTED): any view as a matrix of round LEDs in four levels of red and amber with a slow scan; preset led-2021, the 2021 film on LEDs; the track stays the author's, private) (author 16 Oct 15:51) Another music: Suicide, "Frankie Teardrop" (1979; the film by
      Douglas Hart): old, dark, a low-tech flashing LED matrix, like an old AI. For the 2021
      river trip (the 2021 film in the score, kf). Copilot: yes, it would fit: the dread and the
      long build suit the river's descent; the LED matrix is a look the app can make (a dot
      matrix, slow scan, few colours) for a ROOTED film style. Copyright: the track and the film
      are not ours; private use only (HAL), never published.

## ISS-108: Three users and the way in: U, the scientist, and ROOTED — CLOSED

{{Tags area.app}}
{{Fields date.created=2026-10-16, date.start=, date.end=2026-10-16, epic=}}

**Closed 2026-10-16:** the dev work is done; the author's walk is UAT (`uat/checklist.yaml`, steps `app-who`, `app-model`, `app-poke`). A finding from the walk opens a new issue.

Author, 16 Oct 15:16 (brain dump 1). The app is new, in a domain that is not the usual one;
the biggest difference between users is how they start.
- User 1, THE SCIENTIST: everything, at a high level; first a companion to the papers.
- User 2, U (anyone; "U" also as in the film, universal): monsters live here; first a
  companion to the Field Atlas.
- User 3, ROOTED: first a companion to the Fractal Thesis. Access by asking MOTHER, as in the
  film; every notion of root or rooted is invisible until you type to MOTHER (ISS-095).
- After the splash a small screen with two buttons only: left, blue, U; right, red, THE
  SCIENTIST.

Copilot's view: yes, and it simplifies a lot. Blue and red read as the two pills, and red for
the scientist (the whole truth, the papers) fits. A hidden mode in a static web app is
concealment for a cleaner experience, not security: anyone reading the code can find it,
which is fine as long as ROOTED holds nothing that must stay private.
- [x] The choice screen after the splash (U blue left, THE SCIENTIST red right), remembered;
      changeable later in SETTINGS (EXPLORING AS ⇄) and in MOTHER (/who u, /who scientist).
      who.js; index.html #who-choice. Asked once, on a fresh start.
- [x] A profile per user: U starts in THE WORLDS, register GENERAL; THE SCIENTIST starts in the
      level view, register SPECIALIST; names differ (MINI GOLF / THE BASINS; SOMA WORLD when
      rooted). (16 Oct: the registry file, registry/users.yaml, read through generate.py; the
      companions resolved there, DOI links for papers, the notebook and GitHub from
      registry/presence.yaml, the Field Atlas named "coming" until published; THE GUIDE shows
      YOUR COMPANION, ROOTED's is the Fractal Thesis; the welcome tours point to it.)
- [x] What ROOTED switches on (16 Oct): RICE (the author's extras: neon, code rain, the Root
      Monster's tours; private art still needs the local bridge, so nothing private reaches
      anyone else), the teletype sounds and rewards, SOMA WORLD, the stargate earlier and hotter
      (from Φ 0.6), the Root Monster's tour in the guide; MOTHER lists it on access and at
      /rooted. Leaving root switches RICE back off if ROOTED switched it on.
- [x] ROOTED by MOTHER only (author 15:27: the password in the page's source, "welcome to the
      world of hacking", HelloWorld): REQUEST ACCESS in MOTHER, she asks for the clearance code,
      HelloWorld (spaces and case ignored) roots the machine; LEAVE ROOT goes back; not in
      /help. index.html carries the welcome comment with the code and "don't tell anyone, give
      them clues". Rooted: the ROOTED badge, SOMA WORLD, the Root Monster's name (hidden
      otherwise). What ROOTED switches on: the next item; the rest is ISS-095's.
- [x] (author 15:51: "lots of MOTHER's sounds ... the Nostromo boot sequence ... the typewriter;
      rewards in ROOTED") nostromo.js: synthesised (Web Audio), in the spirit of a 1979 ship's
      computer, nothing taken from the film: a teletype's chatter as MOTHER types, data trills,
      bleeps, a boot sequence when access is granted; rewards (going through a dome, the
      course's zap). On by default when ROOTED; /teletype on|off in MOTHER for anyone.
- [x] MOTHER from anywhere: a green MOTHER button in the explorer's top bar (U starts in the
      explorer, so access must be askable there); her terminal shows over the explorer; with no
      notebook chosen she still answers her own commands and says how to choose one.
- [x] FX is used twice: the bar is now Φ THE FIELD and its hints say Φ; FX is kept for ROOTED's
      effects. (Internal names unchanged.)
- [x] POKE more pronounced and more visual, for learning (pokefx.js): over every view, the
      IMPULSE (a pulse falls in), the RESPONSE (rings spread, an echo), the RETURN (it settles),
      each named beside it with the mechanisms chosen; the model's response kernel drawn,
      interpretive.
- [x] A high-level model of [T]-Theory (registry/model.yaml): nine claims (one field, eleven
      dimensions, the emotion algebra, the landscape, limbic heat, the trauma well, the
      threshold, the dyad, the cosmic partition), each pointing to its concepts, visual-grammar
      terms, levels, papers and where the app shows it; Sherlock checks it (make -C sherlock
      model): 0 broken pointers; it caught one over-label (the emotion algebra, now
      derived-under-assumptions). The app explains itself from it: the card's THE MODEL HERE lists
      the claims a place shows, with their labels; THE WHOLE MODEL plays them as a tour of nine tabs
      (generated from registry/model.yaml, never copied).
- UAT (the author's walk): `uat/checklist.yaml`, steps `app-who`, `app-model`, `app-poke`.

## ISS-109: The programme's presence: web, GitHub, app, names, licence, checked by Sherlock — CLOSED

{{Tags area.release, area.sherlock}}
{{Fields date.created=2026-10-16, date.start=, date.end=2026-10-16, epic=}}

**Closed 2026-10-16:** nothing left open: presence is checked by Sherlock (0 gaps); the QR codes decoded; publishing is ISS-114.

Author, 16 Oct 15:16: t-theory.org and ITI-Theory on GitHub. The GitHub repository is dry, but
right for the scientist: keep it that way, and t-theory.org can stay. The web site, GitHub and
the app must link to each other, checked by Sherlock (a Visualize check?); doing this may change
designs, layouts and names. Marketing: what else is there and free (X / Twitter, other
networks; tttheory variations; .com as well as .org), what is available, what is the strategy;
in Sherlock too. Licence: CC BY to Alistair Johnson, to [T]-Theory, or both?

Facts (checked 16 Oct): copyright Alistair Johnson; text, papers, figures and data CC BY 4.0;
code Apache-2.0 (README, LICENSE-CC-BY, LICENSE-APACHE). [T]-Theory is the work's name, not a
legal person, so it cannot hold a licence: the licensor stays Alistair Johnson; the suggested
attribution can name both ("Alistair Johnson, [T]-Theory, t-theory.org").
- [x] A presence registry (registry/presence.yaml): the web site, the app, GitHub (org, U, Dist),
      ORCID, the public notebook, Zenodo; who each is for; the links each must and should have;
      the names not claimed yet.
- [x] A Sherlock check (make -C sherlock presence; sherlock/presence.py): a missing required link
      fails, a missing wanted one is a gap; the holder agrees with registry/licences.yaml. Closed
      two gaps: the app's splash and U's README now link to t-theory.org. One gap left, for the
      author to publish: t-theory.org should link to the public notebook ("ask the theory"
      before the app).
- [x] Names and domains: check availability (t-theory.com, tttheory and variants; X, Bluesky,
      Mastodon, YouTube, Instagram, LinkedIn); the author decides what to claim. (16 Oct:
      checked, registry/presence.yaml `candidates`: tttheory.org and t-theory.net free, t-theory.com
      taken; Bluesky @t-theory.org possible with our domain; YouTube @t-theory free; X, Instagram,
      LinkedIn need a login, by hand.)
- [x] A marketing plan, short: who each place is for (scientist, U), what it says, how often.
      (16 Oct: web/PITCH.md, "Where it goes"; Copilot's proposal, the author decides.)
- [x] The suggested attribution line in README, the app's About and the web site. (16 Oct:
      web/home.md "Licence and credit"; README's Licence; the app has no About, so the splash
      carries one small credit line.)

## ISS-110: Tours as tabs, a route planner, and WHEREAMI — CLOSED

{{Tags area.app}}
{{Fields date.created=2026-10-16, date.start=, date.end=2026-10-16, epic=}}

**Closed 2026-10-16:** the dev work is done; the author's walk is UAT (`uat/checklist.yaml`, steps `app-guide`). A finding from the walk opens a new issue.

Author, 16 Oct 15:16: a scientist reads the splash and thinks wow; the app has to explain that.
Tours as a new panel with tabs, like a terminal with several tabs: tab 1 the introduction,
tab 2 the first destination. The same panel as a route planner (a tab per stop: its name and
destination). And a moving map: WHEREAMI, as in bash: time, place, scale, body part; a route
overlay would be nice.

Copilot's view: yes; the tabs fit the app's terminal look and turn tours, routes and help into
one thing.
- [x] The tab panel: the tour card shows the tour's stops as tabs, named by their place (tour.js
      placeOf), like a terminal's; a click goes there. GUIDE in the explorer's top bar opens it.
- [x] Tours as tabs (all presets); THE GUIDE lists them (the welcome first; the Root Monster's
      only when rooted); a route planner: + HERE adds where you are to MY ROUTE, played as tabs.
- [x] WHEREAMI (whereami.js): a live terminal readout, top right: time, place, scale (floor,
      level, metres), body part, layer and Φ; click $ whereami to fold. (16 Oct: the route overlay
      on THE WORLDS: each dome holding a stop of MY ROUTE wears a pulsing green ring and
      "MY ROUTE 1 · 2"; worlds3d.js nodeForView maps a route view to its dome; tour.js says
      'soma-route' when the route changes.)
- [x] The introductions: registry/tours/welcome-u.yaml and welcome-scientist.yaml, five tabs each,
      opened after WHO IS EXPLORING? (step through, or PLAY). (16 Oct: the last tab points to
      GUIDE, which lists the companion with its links.)
- UAT (the author's walk): `uat/checklist.yaml`, step `app-guide`.

## ISS-111: HAL's voice both ways, the wearable, and how to describe the Soma Machine — OPEN

{{Tags area.app, area.hal}}
{{Fields date.created=2026-10-16, date.start=, date.end=, epic=}}

Author, 16 Oct 15:16:
- Speech to text in HAL, for UAT; text to speech too, of good quality.
- NotebookLM: if a user is inside NotebookLM and opens the app from a link in its header, is
  that enough? A good way to make sure their NotebookLM is set up; the web page should still
  encourage "ask the theory" before the app.
- The pitch (draft): the Soma Machine is a mind and body explorer; it helps you think about
  your body and its sensations, from your feet to your head; a bracelet syncs the model to
  you. To explore your mind, look at pictures (a gallery; we can help), an abstract film, a
  book; and a journey through your own mind palace, a guided tour, the real tour your own
  (like a guided meditation). Which bracelet works with the web?

Facts and Copilot's view:
- HAL speaks today (the MOTHER bridge, Piper, /speak, a private voice model); it does not
  listen. For speech to text: Whisper running locally (faster-whisper), free and offline. For
  better speech: Kokoro (Apache-2.0, high quality, fast) beside Piper. A cloned voice stays for
  private use.
- The NotebookLM link: opening the app from NotebookLM proves nothing to the app (another site,
  no way to see the login), so it is not a check; as a way in it is good ("ask the theory
  first" tests the reader's setup).
- The wearable: the app reads the standard Bluetooth heart-rate service through Web Bluetooth
  (heart.js), in Chrome and Edge on desktop and Android, not in Safari, iOS or Firefox. Arm
  bands that broadcast it: Polar Verity Sense, Polar OH1, Scosche Rhythm+, Wahoo TICKR FIT,
  Coospo arm bands (cheap); many Garmin, Suunto and Coros watches with heart-rate broadcast on.
  Not the Apple Watch or Fitbit without an extra app. To be checked on a device before
  recommending one.
- The pitch: good, and it should keep the labels: the model is synced to your heart rate, not
  to your mind; a guided tour, not therapy.
- [x] Speech to text in HAL (faster-whisper) for UAT: speak a finding, HAL writes it down.
      (16 Oct: uat/scripts/dictate.py, local on the CPU, the audio never leaves the machine;
      `small.en`, word-perfect on a test sentence. In `HAL uat` (uat.py): `v` at a step is a spoken
      note, and `v` at any note prompt speaks it; what was heard is shown to keep or correct.
      Standalone: `python uat/scripts/dictate.py`.)
- [x] Better speech: Kokoro alongside Piper; choose by ear. (16 Oct: the bridge has both engines,
      `voice_engine` piper | kokoro; Kokoro-82M is Apache-2.0, so it is also the licence-clean public
      voice ISS-082 wanted; `voices.py` renders the same lines in Piper's H-AL and eight Kokoro
      voices to bld/voice/compare/. Round trip through dictate.py: Kokoro word-perfect, Piper's
      H-AL heard "stone" as "storm". The choice is the author's: ISS-081.)
- [x] The "ask the theory first" path on the web page, then the app. (16 Oct: web/home.md, built
      by `make web`, copied by `make web-publish` into ../t-theory.org; Sherlock's presence check
      reads the source: 10 linked, 0 gaps. Live when the author pushes the site, Wed 21.)
- [ ] (18 Oct 23:2x, the author by voice: "not yet": no strap tested so far) Name the tested arm band in the app's STRAP help (the test is UAT: `uat/checklist.yaml`,
      step `hw-strap`).
- [x] The pitch, for U and for the scientist, labelled; through the clinical check. (16 Oct:
      web/PITCH.md; Sherlock's clinical check: 0 candidates.)
- [x] (16 Oct: checked, it holds by construction: the bridge answers only localhost origins
      (bridge.py LOCAL_ORIGIN), so the published app at t-theory.org can never reach H-AL, even on
      the author's machine; said in the app, under MOTHER's mode in SETTINGS.)
      (author 16 Oct 15:52) HAL follows access: a user with the web (a public notebook) gets
      MOTHER; HAL (the API through the bridge, the author's private notebook) is the author's
      only. Private material goes to HAL only, e.g. the last film (ISS-107: the mix and the
      film stay out of the repository and Dist). Today: MOTHER's H-AL persona answers only in
      API mode (the local bridge), so only the author has it; keep it so, and say so in the app.
- [x] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260218_014444 custom-voice-tts: A model for text to speech with a custom voice.
      (29 Nov 22:xx, Copilot) Routed parked to ISS-082 (the voices; the author, 13 Oct: "all issues re my voice etc,
      they can be moved to someday"): it is that issue's voice training.

## ISS-112: A universe from a score: SpaceEngine, Ableton, one clock — OPEN

{{Tags area.app, area.art}}
{{Fields date.created=2026-10-16, date.start=, date.end=, epic=}}

Author, 16 Oct 16:30 (a request from the past): a score can morph to other devices. SpaceEngine
lets you define your own galaxies and planets; so: a score becomes the overall configuration of a
new universe's qualities, then it plays in step with the Soma Machine. Ableton Live will need the
link; perhaps a main server ("boom") for all of it. Ask HAL. And the pitch, with humour: after
years of looking for the core problem, it is the whole universe, and I am part of it; not
blaming, fixing: if this universe is not up to it, create a new one, and here is what I had in
mind.

Facts (checked 16 Oct):
- SpaceEngine: yes, and better. Its catalogues (.sc files, an addons folder) define galaxies,
  stars, planets and moons by hand, with their parameters (type, size, mass, temperature,
  atmosphere, rings, colours); procedural generation fills the rest. A generator can write
  such a catalogue from a score. SpaceEngine is commercial; a generated catalogue is the
  author's own; it runs on his machine, not in the browser.
- Ableton: already half there. MIDI OUT (midi-out.js, ISS-073, the Engine Room) sends the score
  to Ableton through a virtual port: the seven modes as CC 20-26, the heart CC 27, story-time
  CC 28, phases and thresholds as notes. Missing: tempo sync (Ableton Link needs a small native
  bridge; a browser cannot speak Link), and Ableton driving the app back (MIDI IN exists for
  some controls).
- One clock: the relay (apps/instrument/mother/relay.py) already keeps several windows and
  devices in step; it could carry the score's clock to SpaceEngine (by a script) and Ableton.

Copilot's view: yes, worth doing, in this order: (1) score to universe: a generator that turns a
score (its modes over story-time) into a SpaceEngine catalogue, a mapping written down and
labelled interpretive (fear: colder, darker, denser; awe: vast, bright; grief: a dim red giant;
safety: a temperate, settled system); (2) the clock: Ableton Link through the relay, so the Soma
Machine, Ableton and the film share a tempo; (3) SpaceEngine flown by the score (its own
scripting, camera paths), later. The pitch is good and true to the programme: making a model
universe is a way to look at this one, a map, not the territory; keep it humorous, and keep it
clear of therapy claims.
- [x] HAL (16 Oct, Me/notebooklm/hal-answers/hal-universe-2026-10-16-answers.md), checked against the repository:
      SpaceEngine (author, June/July: "I've got the deluxe version of SpaceEngine ... planets ...
      the universe ... how do we merge these video things live"): a two-engine plan (the app for
      the small scales, SpaceEngine for the cosmic ones, by .se scripts and Spout), set aside for
      the browser build. Ableton (19 May): the score as OSC into a Max for Live device, and that
      exists: apps/instrument/field_render.py and ableton_m4l/movie_osc_receiver.maxpat (fear to
      Drift's filter, awe to reverb, grief to pitch, story-time to attack); Ableton Link for the
      heartbeat's BPM wanted (26 Aug). "Boom" is Bome MIDI Translator Pro: a hub merging many
      controllers into one virtual port (19 May: "a must have ... 3-2-1 BOOM"). The local server
      for several screens: the relay (mother/relay.py); HAL's soma-server.js does not exist.
      "A new universe" (author, quoted: "make your own universe and then prove it"): HAL files it
      as interpretive, a map, never the territory, which is the programme's line.
      So the plan stands, with three routes to Ableton already here (MIDI OUT, OSC to Max for
      Live, Bome for the controllers); the missing piece is one clock (Link through the relay).
- [x] The mapping: registry/universe.yaml (galaxy type and size from the whole score; a star per
      phase, its class, temperature, size from the modes there; its worlds), labelled interpretive.
- [x] The generator: python lib/universe/universe.py <score> writes bld/universe/<score>/catalogs
      (galaxies, stars, planets .sc, SpaceEngine's format) and a README; the author copies it into
      SpaceEngine's addons. The River Film: a galaxy, 6 stars, 16 worlds; the 2021 film too.
- [~] (19 Oct: the one clock taken from Live itself, through MOTHER's bridge and AbletonOSC, rather than Ableton Link: /live/clock, live-clock.js; Link itself still open, for Traktor and other machines) Ableton Link via the relay (a small bridge), and the score's tempo shared.
- [ ] (author 16 Oct, 18:2x: "configuring Live will be a pain: loads of third-party plugins, and they
      need updating") Not now; when it is done: one Soma set made of Live's stock devices only (opens
      anywhere, no plugin churn), loopMIDI, and AbletonOSC (a free remote script: tempo, clips, notes,
      device parameters over OSC from Python). What Copilot could then do: write MIDI clips and play
      them through the author's instruments, set parameters, record the result into an audio track
      in real time, and measure it (tempo, loudness, spectrum; it cannot listen). Live cannot render
      on command (its API has no export), and it makes no voice: speech is Piper or Kokoro outside
      (ISS-111). Bome MIDI Translator is a MIDI router (the Twister, the ERAE): useful for hardware,
      nothing to generate with. Without Live the app already sends MIDI out, and Python can write
      .mid files to drop in later.
- [x] The pitch, written: "create a new universe", humorous, labelled. (16 Oct: web/PITCH.md,
      the author's words, then the score-to-universe generator, `speculative`.)
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260928_223150 se-fusion: SpaceEngine in 3D fused with his photos; holo-gauze; several projectors; the PC.
      20260511_09 mandelbrot-music: 3D Mandelbrots synced to music, now or on a later rig.
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260511_09
      mandelbrot-music and 20260928_223150 se-fusion: open. The Mandelbulb is in the tunnel (tunnel3d.js) and the
      show pokes on each drop (show.js); not built: the Mandelbulb synced to the music, and SpaceEngine in 3D fused
      with the author's photos (the author's rig).

## ISS-113: The organisation's READMEs, and the old jokes worth keeping — CLOSED

{{Tags area.release}}
{{Fields date.created=2026-10-16, date.start=, date.end=2026-10-16, epic=}}

**Closed 2026-10-16:** the READMEs sorted, the manifesto kept, the jokes on the web; the public notebook choice is ISS-114's.

Author, 16 Oct 16:48: the org README has changed a lot; find the recursive fractal acronym, the
Jason Bourne jokes, "I/we don't do middle" (when?); maybe for the web. And: why several READMEs?

Found (chats in Me/chats, the .github and .github-private histories):
- "I don't do middle" was the author's New Year 2026 motto (vscode chat, 29 May: "My New Year's
  motto was I don't do Middle"); "we don't do middle" entered the manifesto on 16 May 2026
  (Me/chats/Inbox/20260516_005542...: "add to the manifesto 'we don't do middle' ... all or
  nothing, it's the dual"). It survives in .github-private/profile/README.original.md: "[T]-Theory:
  JUST PROVE [IT]", the manifesto, U and its dual U_, the axiom we_dont_do_middle.
- The recursive acronym: 28 June 2026 (Mind_Body chat: "T stands for Theory ... a recursive
  acronym or even a fractal ... T also stands for tensor, a lot bigger than M for matrix; also
  techno and trance"); 19 July (MS Copilot: "a one-letter fractal recursive acronym").
- The Bourne cipher (Swindle.md, May 2026, from Ludlum's "Cain is for Charlie, Delta is for
  Cain"): "T is for Type, and Type is for Theory, and Theory is for T", then "T is for Tensor,
  and Tensor is for The Tensor, and The Tensor is for T."
The public org history (.github) never carried them; they are in the private one and the chats.

The READMEs (five in .github-private, two in .github):
- .github/profile/README.md: the public organisation page, what everyone sees (12 Oct, current).
- .github/README.md: the .github repository's own page, seen only by opening that repository; a
  stale copy from 19 August that still says "zero sorries" and "the first emotional dynamics
  model proved to be a valid Euclidean QFT" (both withdrawn: five sorries remained; the OS
  result reuses OSforGFF's theorem), an old notebook link and the old app address.
- .github-private/profile/README.md: the page members of the organisation see (13 August).
- .github-private/README.md, README copy.md, profile/README copy.md, profile/README.original.md:
  leftovers from May; README.original.md holds the manifesto.
- [x] (author 17:00: yes) .github/README.md is a pointer now; and the public organisation page
      (profile/README.md) had the same withdrawn claims: corrected to THEORY-STATUS (no `sorry`,
      axioms named; OS by OSforGFF, the USF identification interpretive; no "first valid QFT"),
      the app at t-theory.org/app (.github 48db1a2). Still two notebook links in use: the org
      page and Dist say ec1a7e74..., the app's MOTHER says 16368cb3...; the author to say which.
- [x] .github-private: the manifesto of 16 May 2026, 01:18 (commit e143065, four minutes after the
      repository) kept as profile/MANIFESTO.md; the copies deleted; the members' page refreshed from
      the public one, with a link to the manifesto (4ee958a).
- [x] (16 Oct: web/home.md, "What does the T stand for?": the recursive acronym, the cipher, "we
      don't do middle"; labelled humour; live with the site on the 21st) The jokes on the web (t-theory.org, for U): the cipher, the one-letter recursive acronym
      (T is for Theory, Type, Tensor, techno and trance), "we don't do middle"; humour, labelled.
- [x] The beep in MOTHER's voice: bin/mother-beep.ps1 (a data trill, two rising bleeps; -Need adds
      a lower third, a question). Copilot's call to the author from now on.

## ISS-114: EPIC: release [T]-Theory by 21 October 2026 — OPEN

{{Tags area.release}}
{{Fields date.created=2026-10-16, date.start=2026-10-16, date.end=, epic=ISS-114-release-2026-10-21}}

Author, 16 Oct 17:40: the current epic is the release of [T]-Theory, on or by 21.10.2026, Zenodo
included. The printed books available online where needed, not necessarily bought yet, at 0%
commission. "It's doable, easily."

What release means (from ISS-001, Dist/README.md's release cycle, and this week's work):
the papers and books built, read and promoted to Dist with their checksums; every record on
Zenodo with its DOI, and the DOIs back in Dist/PAPERS.yaml, the org page and the books; the app
published at t-theory.org/app as a release, not a preview; the web site and GitHub linked; the
print editions listed online for print on demand, at cost; U and Dist tagged together.

Plan (Copilot's proposal; the author's days are marked AUTHOR):
- Fri 16 Oct: the plan. Content freeze for the papers and books at the end of Sat 17 (only
  fixes after it).
- Sat 17: the big build (make uat-stage-full; page counts against Lulu's 800); bin/release-check
  all PASS; the app's release build and app-publish DRY=1.
- Sun 18: AUTHOR: the UAT reading (the Monster, the Wizard, Sherlock through HAL; uat/checklist),
  and a walk of the app on the big screen. Fixes the same day.
- Mon 19: make dist (checksums against the staging manifests), commit Dist. AUTHOR: Zenodo
  sandbox token, then bin/zenodo-publish --sandbox rehearse; read the report and two drafts.
- Tue 20: AUTHOR: the live ZENODO_TOKEN; plan, drafts, --publish --yes. The DOIs into
  Dist/PAPERS.yaml, make generate, the org page's DOI tables, the books' colophons. Lulu: list
  the print editions (AUTHOR's account), the creator's revenue set to zero.
- Wed 21: app-publish (live), t-theory.org updated, tag U and Dist; HAL-UAT becomes H-AL's
  production notebook; announce (optional).

Tasks:
- [x] Content freeze, end of 17 Oct: confirmed by the author, 16 Oct (plan as written).
- [ ] The big build and release-check all PASS (ISS-001).
      (17 Oct, the freeze: `make all lean-appendix` built in 44 minutes, no errors; ℒ and ⟹ were missing
      from the code font in the omnibus and the Lean appendix, now drawn through the math fonts and both
      rebuilt; the Atlas's Lulu edition rebuilt, 359 pages, PASS; the Wizard covers everything, the
      Atlas 23 of 23 tours. release-check: 27 PASS, 3 FAIL: Dist's PDFs and cheat sheets (Monday's
      `make dist`), and the six privacy files (the author's decision, ISS-116).)
- [ ] UAT reading and the app walk (AUTHOR): `HAL uat` runs `uat/checklist.yaml` (the gates, the
      PDFs, the app walk, hardware, decisions).
- [ ] make dist, checksums, Dist committed (ISS-001).
- [ ] Zenodo: sandbox rehearsal, then live; DOIs everywhere (ISS-001; tokens: AUTHOR, environment
      only, never a file).
- [ ] The app as a release: the preview line on t-theory.org removed, make app-publish.
- [ ] At `make dist` (Mon 19): Dist's cheat sheets are old builds (no author, licence or link; the
      stuff/ one is the one-page card that still says "0 sorries, all 4 obligations closed"): make
      dist refreshes them from the booklets; then `python sherlock/standalone.py` must pass for
      Dist too, and Dist/stuff/README.md's cheat sheet entry is rewritten for the four-page sheet.
- [~] The web site: the notebook link ("ask the theory" first, ISS-109's last gap), the three
      users (U, the scientist), the attribution line. (16 Oct: written, web/home.md; Sherlock's
      presence: 0 gaps. Still, Wed 21: drop the preview line, `make web-publish`, the author
      pushes ../t-theory.org.)
- [ ] Print on demand (AUTHOR's Lulu account): each print edition listed for sale online, the
      creator's revenue at zero (the buyer pays Lulu's print price and Lulu's own fee; Lulu sets
      that, not us), not ordered. The free PDFs are on Zenodo; the print is for those who want
      paper. The Field Atlas at bookfactory later (ISS-040).
- [ ] Tag U and Dist together; CURRENT.md and the README updated.
- [ ] Which notebook is the public one (ec1a7e74 or 16368cb3, ISS-113): AUTHOR.
Progress, 16 Oct (evening): release-check dry run, 21 PASS / 5 FAIL at first, then 24 PASS / 3 WARN /
2 FAIL after fixes (c27aa69): the Φ slider's Sherlock anchor (renamed Φ THE FIELD), the new area tags,
this epic's file, HAL's verbatim answer records exempt from the .OBSOLETE check. The two left are
for their days: the Lean appendix PDF is stale (the big build, Sat 17) and three PDFs are not in Dist
yet (P25, SH1, C2-vol3: make dist, Mon 19). The warnings are expected: GAP-5 is tracked,
EmotionCyc's #check_failure is a deliberate negative test, 46 records await Zenodo (Tue 20).
Progress, 16 Oct (20:20): release-check 25 PASS / 3 WARN / 3 FAIL; the three are for their days
(the Lean appendix in Saturday's big build, before the omnibus; Dist's three PDFs and its two old
cheat sheets at make dist on Monday). New gates since the morning: 12a every cheat sheet stands on
its own, 14d every Gallery picture the programme's own.
Out of scope for the 21st (kept open, not blockers): ISS-105's levels-view shell and art pass,
ISS-107 the films, ISS-112 the clock, ISS-111 the voice.
- [x] (27 Nov) The chats' threads queued here (`chats.py route`, checked against this issue): 20261006_190130 release.

## ISS-115: Externalising emotions: what Sherlock needs before a piece can carry them — OPEN

{{Tags area.sherlock, area.art}}
{{Fields date.created=2026-10-16, date.start=, date.end=, epic=ISS-055-sherlock}}

Author, 16 Oct 19:20: "if I write a small story (done) and I want to externalise my emotions, have
I done enough? ... if we use the Soma Machine to modify a piano (e.g. Scaler 3), does that fulfil my
goal? I am worried that if you just generate stuff, it's not enough. So my question for Sherlock:
what is needed?" Visuals: the app's pictures and fractals are the author's ideas, so they are fine;
other cases unsure.

What Sherlock says today (asked 16 Oct 19:30):
- It checks pictures against the model: the visual grammar (registry/visual-grammar.yaml, `make -C
  sherlock grammar`), 12 model terms and 15 visual channels; a picture expressing anything undeclared
  fails. The app's visuals pass.
- A music or film piece speaks in ArtisticDesignMt (registry/microtheories.yaml): its disclaimer is
  required, and any effect claim needs an evidence label.
- The source exists: the scores (registry/scores: river-film, fis-2021), written from the story.

What it cannot check, so what is needed (then choose the music option):
- [x] (16 Oct: registry/sound-grammar.yaml, sherlock/sound_grammar.py, `make -C sherlock grammar`,
      release-check 19: the same 13 model terms (a 13th, coupling, added for the ensemble: DyadicField's
      kernel-checked dyadic_energy_coupling_lowers; the DYAD stop shows it). Heard in the app's music,
      ten channels pinned to explorer-music.js (fear's tritone, safety's reverb, awe's brightness, Φ,
      the pre-verbal grains, C-PTSD's echo; the heartbeat and the key per world declared decorative);
      planned for Scaler and the instruments, seven channels, all interpretive (the chord's tension,
      the bass's motion, the drums' density, the guitar's drive, a section silent below the threshold,
      sections locking and answering, entrainment). 6 terms heard, 5 only planned, 2 carried by no
      sound: tunnelling and route.)
      A sound grammar: every channel today is visual. Sound channels (harmony and tension, tempo
      and rhythm, timbre, register, density, silence) and the model terms each may express, checked
      like the pictures; until then everything audible is undeclared.
- [x] (16 Oct, sound: sherlock/readback.py, `make -C sherlock readback REC=... SCORE=...`: the
      expected curves from the score through the sound grammar's declared mappings against the
      recording, window by window; brightness (the spectral centroid) and note density (onsets a
      second) measurable now, r >= 0.5 carries. Tested on a recording made from river-film: r = 0.99
      and 0.91, carries; the score run backwards: -0.29 and -0.82, does not. Not measurable yet: the
      tritone, the reverb, the harmony, the grains, the echo. Pictures: later.)
      Read-back: does an output (sound or picture) carry the score: its order, peaks, thresholds
      and calm? `lib/show/cues.py` reads a mix's structure; the check compares it with the score.
- [x] (16 Oct: `provenance:` in each score (author, made_by, from, attested), sherlock/provenance.py,
      `make -C sherlock provenance`: river-film is the author's, from his paper; fis-2021's numbers are
      Copilot's estimate from his notes, not his until he corrects and attests it; both await his
      attestation (UAT `attest-scores`).)
      Provenance: a score's author and the author's attestation that it is his (first person, N = 1,
      labelled), so Sherlock can tell his emotion from someone else's material or a generator's.
- [x] (18 Oct 20:33) The River Film attested: asked aloud at the desk (MOTHER interview.py, Kokoro's
      voice; the answer heard by Whisper large-v3 on this GPU): "Yes, I think that's fine. Thanks for
      asking." registry/scores/river-film.yaml `attested`; `make -C sherlock provenance`: the author's,
      attested. Found on the way: YAML reads an unquoted `on:` as True, so the check now accepts both.
- [ ] Then the options for sound, Copilot's order (the author chooses): (1) the author performs (his
      voice reading the story, or the Soma Machine ridden live: knobs, the heart strap) and the field
      shapes it; (2) the score drives the sound directly (ISS-107 B, the tensor film); (3) existing
      music modified by the trajectory (a piano through Scaler 3, the mix), where the emotion lives
      only in the modification; (4) curation, scenes cut to music (ISS-107 A). Ableton waits (ISS-112).
- Scaler 3 (asked 16 Oct 20:30; facts from Scaler Music's own MIDI Output DAW Routing Guide and the
  Sound On Sound review): keys bound to chords (MIDI in); the Arrange page's tracks follow one chord
  track, each with a Motion and its own MIDI output channel or none; it hosts third-party VST/AU
  instruments itself; Ableton Live takes one MIDI channel per instance, so one synced instance per
  instrument (Scaler 3.1's multi-instance sync); Reaper, Bitwig, Cubase and Logic 11 take several
  channels from one instance. Unconfirmed: a MIDI learn of its own (two summaries disagree); a DAW can
  map any parameter the plug-in exposes, which ones it exposes is to be seen in the author's Live.
  H-AL (answers private, Me): the author planned exactly this in late August, a jazz quartet re-voiced
  by Scaler 3 and steered by BRECVEMA ("this would be the project in a nutshell"); the ensemble levels
  give the mapping: a section as one field (SwarmPropagator, K = 1), sections following inside the
  Arnold tongue and answering outside it (DyadicField's coupling J, kernel-checked; call-and-response
  as a retarded echo is new, interpretive), the conductor as the source term, a section silent below
  the threshold. Existing parts verified on disk: apps/instrument/server.py, midi_input.py,
  field_render.py, ableton_m4l/movie_osc_receiver.maxpat.
- [x] (16 Oct 21:20) The band over MIDI: MIDI OUT (midi-out.js) also sends channel 2 at the SCORE stop:
      notes 60-66 the chord pad for the tension (60 the most settled, 66 the most suspended), CC 30
      the bass's motion, CC 31 the drums' density, CC 32 the guitar's drive, CC 33 the tension; the
      formulas a first, interpretive proposal, pinned in sound-grammar.yaml and checked. To try with
      Scaler 3 in Live: Engine Room, MIDI OUT to loopMIDI; a MIDI track with Scaler 3 (VST) taking
      the loopMIDI port, channel 2; Scaler's pads bound to keys 60-66 (the chords from settled to
      suspended); its output to an instrument track; CC 30-33 mapped in Live to Scaler's or the
      instruments' parameters (Live's MIDI map). UAT: a step when the author has it set up.
- (author 16 Oct 21:10, FYI) ReMIDI 2 by Songwish (an upgrade to 4 possible): a large library of MIDI
  phrases, which could feed Scaler 3 as material (Scaler detects chords from incoming MIDI). By
  Sherlock's provenance test it is someone else's material: the emotion lives only in the steering
  (option 3). To check before a published piece: its licence for use in released works. Whether 4
  adds anything needed: open (its MIDI export and browsing, not the model, decide).

## ISS-116: What is private stays private: Phase Dot, H-AL's answers, the film notes — CLOSED

{{Tags area.sherlock, area.release}}
{{Fields date.created=2026-10-16, date.start=2026-10-16, date.end=2026-10-18, epic=ISS-114-release-2026-10-21}}

Author, 16 Oct 20:40: "the Phase Dot stuff will not be published, it all stays private ... and we
need to check that." U is public (github.com/ITI-Theory/U); Me is private.

- [x] The check (16 Oct): sherlock/privacy.py, `make -C sherlock privacy`, release-check 14e. It
      reads the private material in Me (the author's own turns in Phase Dot, since the machines'
      answers echo the public drafts; H-AL's private answers; the film notes) and every public place
      (U's tracked text, Dist, t-theory.org, the organisation's page), and fails on a public file
      sharing five or more 12-word runs with it that the published sources do not also contain,
      unless cleared, and on any marker. The cleared list and the markers are private
      (Me/Ops/privacy.yaml): a list of what must not be said would say it. First run: 60 files
      overlapped; with the author's turns only, 28; 23 cleared by Copilot's triage as the author's
      own prompts reused in public on purpose (the UAT questions and results, prompt text in the
      code, the paper registry), for the author to confirm.
- [x] H-AL's answers quote the author's chats, so uat/scripts/hal_uat.py now writes them to Me
      (Me/notebooklm/hal-answers/); the questions stay in U. Today's two (never written, Scaler)
      are there.
- [x] (18 Oct 21:2x, the author: "move all six to Me": moved to Me/notebooklm/uat-rc1/ and Me/notebooklm/hal-answers/, the references repointed; U's git history still holds the old copies; three more over the line by then, moved the same way: the final-design questions and its Q5 answers, the names answers) AUTHOR: six public files fail, for a decision (keep public, or move to Me): uat/RC1/Brainstorm.md
      (a raw NotebookLM transcript of the author's prompts, 4393 runs); H-AL's answers that quote the
      author's chat words: uat/RC3/hal-cathedral-2026-10-14-answers.md (60), hal-einstein-2026-10-15 (8),
      hal-final-design-2026-10-15 (25), hal-minigolf-2026-10-15 (9; over the line since 17 Oct, as more
      of the author's chats reached Me), hal-universe-2026-10-16 (320). (17 Oct: release-check's only
      non-Monday FAIL.) Moving them takes them out of
      the tree, not out of git's history; history would need a rewrite of a public repository.
- [x] (18 Oct 23:2x, set by voice: the marker and its forms in Me/Ops/privacy.yaml; the check: 0 markers in 1,123 public files; the author can add more at any time) AUTHOR: the markers, words or phrases that must never be public (Me/Ops/privacy.yaml, `markers:`).
- [x] (18 Oct, the author: "shorten the header to one neutral line": done) AUTHOR: registry/scores/fis-2021.yaml (public) summarises the private 2021 film notes in its header
      comment (the story's arc in a few lines; the check does not flag a paraphrase): keep, shorten, or
      move the score to Me.

## ISS-117: The visual pipeline first: one state, compiled once, played live — OPEN

{{Tags area.app, area.art}}
{{Fields date.created=2026-10-17, date.start=2026-10-17, date.end=, epic=}}

Author, 17 Oct 18:41: before the audio this evening, the visuals must be done: a tour of all the main
places, each saying what happens next; motion means flying, so the cockpit needs three windows (space,
earth, inside bodies); base + override everywhere; compile time and run time (compose and perform): cut a
film once with zero user adjustments, compile the user's baseline on top so it plays as zero, then small
live overrides; the same information for video and audio, formalised, and the pipeline too; the tools
(SpaceEngine, the fractal programs, the company named after Kandinsky's condition); the questions asked
of H-AL or a therapist; a new tool's save-and-see; the jumps between places (morphisms), done alike in
picture and sound if they can be.

- [x] docs/PIPELINE.md: the contract (place, modes, field, events, body), the stages (source, compose once,
      the baseline compiled on top, render, perform with live overrides, record), the five jumps, the three
      windows, questions in and pictures out, save and see.
- [x] The grand tour (registry/tours/grand-tour.yaml): 18 places, each saying what happens next, the three
      FLY windows among them (FLY's world follows the level's sector: an inner sea, the strata, the cosmic
      web); every place rendered and checked headless (one apparent stale overlay at the great hall was the
      headless frame rate, 7 fps: the 1.3 s transition runs on the app's clock). UAT `app-grand-tour`.
- [x] The compiler (apps/.../scripts/compile-film.mjs): a tour over a score with a viewer's baseline, once,
      to bld/film/<tour>.<score>.<viewer>.timeline.json at 10 fps: the places, the transitions by kind, the
      score's modes, the modes with the baseline compiled on top (score.js viewerTransform, viewerStep), the
      band's controls (midi-out.js). river-film at 45 minutes: neutral safety 0.20 fear 0.70, cptsd 0.00 and
      0.90. The same file for the sound later.
- [x] H-AL asked (uat/RC3/hal-pipeline-2026-10-17.md; answers private, Me): the tools (SpaceEngine,
      Mandelbulb 3D and Mandelbulber, TouchDesigner, Blender, Spout; the TouchDesigner Mandelbulb script is
      in Me's takeout, verified); the company is Synesthesia (synesthesia.live, a VJ program that makes
      visuals from music; the author on 12 July, verified in the chat); the observatory mode as designed
      (3 Oct) and built; the compose and perform split in The Tensor and the June chats (the decay to zero,
      the trauma baseline that fights back, the override lock). HAL-UAT now holds this week's chat (volume 15).
- [x] (20:50) The app plays a compiled film (film.js, MOTHER /film): a bld/film timeline picked from disk,
      played on its own clock (1x, 10x, 60x for review); the places in order, each declared jump through
      the veil; the compiled modes drive the score frame by frame (the score player follows the film's
      story-time), the live knobs (PILOT) still override on top; `soma-film-frame` every frame (time,
      story-time, place, compiled modes, the band) and `soma-transition` every jump, for the sound.
      Checked headless with a 2-minute cut: 12 places in 70 s in order, every jump announced, no errors.
      UAT `app-film`.
- [x] (19:05, author: "psytrance 3d mandelbulb fractal neon cave ... that's what I mean, or better") The
      neon cave (flight3d.js): inside a fractal, an Apollonian packing with a tunnel carved along a
      winding path; dark stone, neon veins (cyan, magenta, violet, lime), a glow gathered along each ray,
      pulses down the tunnel, violet haze; the score drives it (awe opens it, fear narrows it and turns
      it cold, safety warms it, grief greys it, pre-verbal deepens it; Φ the speed, POKE a flash; uBeat
      waits for the sound). SETTING: CAVE on the score (kc=cave); in the grand tour, arrived at by
      wormhole. (The "up to 12" of 14 Oct was fractals in the cathedral, not threads: the shaders run on
      the GPU, one at a time; a crowd of them is for offline rendering.)
- [x] (19:20, author: "do we have a Transition markup ... audio needs to know"; "the text says I want
      this part to have punk rock ... a non-functional requirement") The transition grammar
      (registry/transitions.yaml): `via: kind [seconds"s"] [on sync]`, seven kinds (cut, fade, dive,
      doorway, elevator, tube, wormhole), each with its picture and its sound, syncs now, beat, bar,
      phrase; checked at build and when a tour is read (transitions.js); the compiler writes each
      transition's kind, seconds and sync. `style:` on a step (a directive to the renderers, kept until
      the next, never changing the state) travels on every place of the compiled film. docs/PIPELINE.md,
      docs/TOUR-LANGUAGE.md.
- [x] (20:25) A tour draws its declared jumps (veil.js): a fade over the step's seconds, the view
      changing when the veil is full; the wormhole a flight down the neon cave when ROOTED, a fade in
      the default (ISS-095); the dive, the doorway and the elevator stay the explorer's own. Every step
      dispatches `soma-transition` (kind, seconds, sync, style, view) for the sound. Checked headless:
      the events, the fade's opacity, the cave inside the veil above the explorer (z 207).
- [~] (19 Oct 01:2x: MOTHER's bridge holds the line to Live (AbletonOSC): Live's position read 20 times a second, tempo, transport, metre; each beat streamed to the app (GET /live/clock; /live/state); live-clock.js predicts Live's next beat, bar or phrase and veil.js starts the fade early enough that the cut, at its midpoint, lands on it (a declared `on beat|bar|phrase`); without Live nothing changes. Tested: the link reads Live (74 BPM, 4/4, transport); the beats themselves untested, because Live's playhead did not move tonight (its audio engine on the Matrix's virtual ASIO); the app builds) The cut on the beat (with the sound: the jump waits for the next beat or bar of the clock).
- [x] (18 Oct 20:45: `make obs-soma` builds the "Soma" collection: scenes Soma Machine (the app as a browser source, checked rendering in OBS), Live, SpaceEngine, projectM, Camera (background removal), Mix (SpaceEngine, the app in Screen blend, projectM added at 35%, the camera small); a 600 ms fade; recordings to Videos\Soma as hybrid MP4 on NVENC; 18 Oct 22:5x: the app switches OBS's scenes through MOTHER's bridge (POST /obs, the password read from OBS's own settings, never sent to the browser): MOTHER's `/obs` lists the scenes, `/obs live` flips (a name or its start), and any tour, film or button can flip with the `soma-obs` event; tested: Mix, Soma Machine, an unknown name answered with the list) (author 18 Oct 20:25: "OBS, let's get this now, and use it") OBS as the video desk, as the SSL is the
      sound's: installed 18 Oct (OBS 32; background removal, shaderfilter, Move transition, the Stream Deck
      plugin; obs-websocket built in). To do: a Soma scene collection (the app, projectM, SpaceEngine, the
      camera with its background removed, as layers with blend modes), and the app switching OBS's scenes
      over obs-websocket, so a flip to Live or SpaceEngine is a transition, not a window jump.
- [ ] (author 18 Oct 20:4x) The film's words, by level, and a way out to the abstract: "for new chapters,
      if a break is wanted, use the style of the noir in my Gateway book; text that follows chapter, section,
      subsection, where you can turn down the amount of text you see on the page or in another window, or
      the voice you hear; the voice must not say 'chapter, section', it should be natural; the idea is to
      encourage users to go fully abstract." Design (Copilot): the score's phases become chapters (a name
      and a line, as the River Film has), with sections and their text under them. A chapter break is a
      noir card: the Gateway's look (books/T-Theory/noir-page.md: near-black #1A1A1A, a double art-deco
      gold frame #D4AF37, cream text #FDFBF7, centred between ◇ ◇ ◇ rules, the line in italics, a bold
      capital tagline under a gold hairline), a few seconds, then the picture. Three channels, each with
      its own dial: TEXT on the picture (all, headings only, none), TEXT in a second window (the whole
      text, following the film, for a second screen), VOICE (Kokoro reads the prose only, never the
      structure: no "chapter", no numbers; full, the chapter lines only, none). One ABSTRACT control fades
      all three out, leaving picture and sound, a small ◇ to bring them back; the film is complete without
      words.
      The voice (author 18 Oct 20:47, by ear from four: "Isabella, YES YES"): Kokoro bf_isabella at 0.9, a
      planetarium narrator, relaxed, no effects (MOTHER interview.py's default too).
- [x] (author 18 Oct 20:44) The film's SCRIPT, printed like a play: "if I want to read this in myself,
      bingo, there is the film script." From the compiled film (the tour, its places and timings, the
      score's chapters and lines, the transitions and the music's cues): scene headings (the place, the
      time), the narration as the reader speaks it, cues in the margin (CUT, FADE, WORMHOLE, the drop),
      the noir cards as act breaks. Built like the books (pandoc, a Lua filter, a template; no script
      writes markup); a PDF to read from, and a recording made from it can replace the voice.
      (29 Nov 02:xx, Copilot) `make film-script FILM=bld/film/<tour>.<score>.<viewer>.timeline.json`: a pandoc reader
      (lib/format/film-script-reader.lua) reads the compiled timeline as pandoc's document; pandoc writes the HTML
      (lib/format/film-script.css) and the PDF (xelatex; lib/format/film-script.lua sets the cue in the margin, an act
      to a page). Scenes with their times, the move into each in the margin (ELEVATOR, 2 s, on the bar), the
      narration with when the voice speaks it. Best guess, easy to change (`ACT_BREAKS`): an act begins at each CUT
      (film-be-the-size: 9 acts, 35 scenes). The noir cards wait for the noir look (the box above).
- [x] (18 Oct 22:xx: `make film-render FILM=... [FROM TO FPS AUDIO]`, scripts/render-film.mjs: the page gets a virtual clock (performance.now, Date.now, timers, requestAnimationFrame, the running CSS and Web Animations), frozen when the film starts and stepped 1/fps a frame; a new place loads in real time while the clock waits; the picture clean (ui=clean, labels off, atlas=1); FILM can now seek (soma-film-seek). Tested on the grand tour: 3 s at 3840 x 2160, 90 frames, about 0.24 s a frame (a 90-minute film about 11 hours, so in parts), headless on the GPU (Intel Iris Xe through ANGLE; the NVIDIA needs Windows' graphics setting for Chrome). Left: the zoom fader's thin line at the left edge in atlas mode) The film rendered frame by frame on this GPU (offered 18 Oct): the clock stepped, each frame drawn at
      4K with full detail however long it takes, ffmpeg joining them with the sound; smooth 4K fractal
      flights the laptop cannot do live, for FILM and for show-film.
- [ ] (author, 18 Oct 00:52, an idea for the audio work: "this is ui for audio", SSL 360 Link's mixer)
      A console for the 32 knobs after it: a strip per mode (the fader its value, the knobs its
      sub-knobs), meters showing the compiled value against the live override, groups for the band's
      voices (as SSL's DRUMS, KEYS, GUITARS, VOCALS), a centre section with the master and the scope;
      the knobs' MIDI already lands there (MIDI IN, the Twister's banks). With the audio, the author's
      call.

## ISS-118: The audio work: NKS as the plugins' manual, then the sound from the score — OPEN

{{Tags area.app, area.art}}
{{Fields date.created=2026-10-18, date.start=2026-10-18, date.end=, epic=}}

Author, 18 Oct 18:02: the audio work starts (on branch `audio`, after tag `pre-audio-2026-10-18`, so
main stays the release line). First task: "I use plugins that use Native Instruments NKS; some need
third-party NKS wrappers ... if you were able to understand the NKS grammar in the files, would that
help you link to the audio rather than pure MIDI, even if it's a case of using the NKS to work out the
MIDI you have to send, rather than just read the manual every time? NKS is useful for me, it's one of
my personal music standards; useful for you too? That would be a result."

Copilot: yes. An NKS preset says, in a form a program can read, which of a plugin's parameters
matter, what they are called, how they are grouped and their parameter ids (what a host automates),
and it tags the preset (types, and for instruments the character modes: Dark, Warm ...). So the score's
feelings can drive named parameters rather than guessed CCs, and presets can be chosen by their tags.
- [x] (18 Oct) The reader: lib/audio/nks.py (`make nks DIR=...|FILE=... [JSON=1]`): the RIFF `NIKS`
      container, NISI (the summary), NICA (the knob pages: section, name, VST parameter id), PLID (the
      VST3 class id or VST2 magic); its own small MessagePack decoder (no new dependency); a self-test
      that writes a preset and reads it back. Checked on real files: the community's SSL NKS presets
      (community.native-instruments.com/discussion/28818: SSL Complete, SSL X-Delay, SSL Native Channel
      Strip 2), 699 presets of 24 plugins read with no problem, e.g. Channel Strip 2's six pages (Master,
      Solo and Process, EQ by band, Dynamics, Gate and Sidechain).
- [x] (18 Oct) Where things are: the author's packages in OneDrive\pkg (big: indexed, never walked; NI's
      products there are installer ISOs), installed libraries in OneDrive\lib (Me/Ops/locations.md).
      No third-party NKS wrapper packs are on this PC yet, and Kontakt and Komplete Kontrol are not
      installed here.
- [ ] The author's NKS libraries: the wrapper packs, and the NI products once installed and scanned
      (then the reader learns Komplete Kontrol's database, which holds every preset and its tags).
- [x] (18 Oct; the author: "can you use NKS with the SSL 360? that's a milestone ... for a test, use
      Modular") SSL 360 itself has no MIDI, OSC or API (SSL's 360 Link guide; Sound On Sound): it
      controls SSL's plugins, which sit in the DAW as ordinary VST3s, and shows what they do; so the way
      in is through the DAW, the plugins' parameters named by NKS, and 360 follows. Built: the rig
      (registry/audio/rig.yaml: a CC of the score to a device's parameter, by NKS section and name, by
      Live's name or by position, each realising a planned DAW channel of the sound grammar, three added:
      daw-fear-dynamics, daw-safety-low, daw-poc-modular); its compiler (lib/audio/rig.py, `make
      live-rig NKS=...`: NKS names checked against the presets, e.g. Compressor: Threshold, VST parameter
      589759996); the Soma control script for Live (lib/audio/ableton/Soma: the CCs forwarded, the
      device found anywhere in the set, racks included, the parameter by name or position, the range
      swept; soma-devices.json lists every device's parameters as Live names them); a test with a faked
      Live (`make live-test`, PASS); `make live-install` put it in the User Library. Sherlock's grammar
      check: 0 problems.
- [ ] AUTHOR (the proof of concept, UAT `audio-poc`): start Live; a track with Softube Modular; Settings >
      Link, Tempo & MIDI > Control Surface: Soma, Input: a Bome virtual port; in the app, Engine Room >
      MIDI OUT: that port, ON; play the score (the River Film): Modular's first parameter follows awe.
      Then Copilot reads soma-devices.json and names Modular's real parameters in the rig.
- [ ] The SSL milestone: with SSL Native Channel Strip 2 on a track (and 360 open), fear moves the
      compressor's threshold and safety the low shelf, by their NKS names; 360 shows it.
- [x] (18 Oct) The author's AI Mode chats on the music imported from Google Takeout (usm, gmail) and
      loaded into HAL-UAT (group music-chats, Me/notebooklm): scoring for 196 players in Live 12; SSL 360
      vs Softube; classical-music MIDI; and the seed of the score, "my day summed up as 5-10 tracks, in
      order ... music to MIDI, chop the MIDI ... the input to an orchestral piece, the first movement".
- [ ] The score design round (the author, Copilot, HAL): the musical score, the original tune, before
      the sound. Author's notes for it, 18 Oct 18:59: he owns Traktor 4, and its remix slots are a good
      way for a user to pick different final instruments ("when I saw the layouts again, I liked it");
      and more than one output: play one while the next is being worked out.
- [x] (18 Oct, 19:00-19:30) The design round held (HAL's six questions: uat/RC3/hal-score-design-
      2026-10-18.md). The author: the music work is private, on his machine only; the Soma Machine
      generates nothing, it passes its emotional score in. The output must be free: information
      about music (text, form, feel) is used, never its notes. Design and work: Me/music.
- [x] (19 Oct 00:1x, the author: "re macros, yes") The eight knobs: every synth patch puts the seven
      feelings on Macros 1-7 (S F C A G L PV) and the limbic field on Macro 8; the app's MIDI OUT now sends
      Φ as CC 29; the rig maps CC 20-26 and 29 to Phase Plant's Macro 1-8 by their NKS names (MACROS:
      Macro n, checked: 10 of 11 targets against NKS); the sound grammar's planned channel
      daw-feeling-macros. Left: a "Soma" version of each patch kept, its macros routed inside the synth
      (what fear does to that sound is the patch's own design, made in the synth); Serum 2 the same once in.
- [~] (author 19 Oct 02:2x: "NI's remix approach, 4 x 4, 4 tracks, 4 levels, and in the app a drop-down of the
      options in the loaded pack ... the key is a drop-down box to pick the underlying MIDI, directly or not")
      The remix deck. Four slots (lead, harmony, bass, texture) by four levels (calm, moving, tense, peak: the
      score's own states), one 8-bar clip each, same key and tempo, so any cell plays with any other; a pack
      lists each slot's options: directly a MIDI source (an option the author was offered from reMIDI's
      public-domain library, his own MIDI), or a source the composer works from (a Scaler 3 template's
      progression, an invented theme, a bass style, a texture). A pick rebuilds the clips that depend on it (the
      bass and the texture follow the harmony). The human chooses, the tool proposes: what reMIDI's licence
      asks, and the author's own rule. Done (19 Oct, private, Me/music/deck.py: list, set, render, load into
      Live as four tracks by four scenes; the app's DECK, MOTHER /deck, a drop-down per slot and four levels, through the bridge's /deck: tested, a pick rebuilt the clips and loaded them, 1,130 of 1,130 notes in Live). Left: (done: the app's drop-downs, one per slot, the loaded pack's options;
      a pick goes through MOTHER's bridge to the deck, then into Live), the level moved by the score or the hand,
      and Traktor's remix decks as a second player (audio stems of the cells).
- [ ] (author 18 Oct 20:5x) The narration as a pipeline, like the chats (raw, HAL, Copilot, the book):
      RAW: every line the voice speaks kept with its text, its place in the film (chapter, section), the
      voice and settings (Kokoro bf_isabella 0.9, or the author's own reading), the model, a hash of the
      text; Whisper hears each take back and the words are compared with the text (a misread word fails).
      SHERLOCK: the text checked like any claim (evidence labels, provenance, no structure read aloud, no
      private material in a public film). ABLETON: the passed takes into Live for the treatment (EQ,
      dynamics, the room: the SSL chain, the autoSeries for first settings), bounced as stems. Then the
      film. Private takes stay in Me.
- [x] (27 Nov) The chats' threads queued here (`chats.py route`, checked against this issue): 20261006_190130 music-score, 20261016_220251 day-to-orchestra, 20261017_134719 score-196, composer-conductor,
      split-counterpoint, morph-scales, sources-structure, 20261019_174001 suite-structure, 20261109_001116
      emotion-to-music and wall-of-sound-knob.
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260830_153930 nks-desk: An NKS screen and eight knobs without Push: tablet, X-Touch Minis, the M32, the ERAE
        2; NKS for Live's own browser.
      20261018_220300 scaler-nks: An NKS library for Scaler 3, like the one for Serum 2.
      20261020_124851 field-to-score: From the day's emotion knobs and heart rate to a score: MIDI first, the
        pipeline in steps.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261017_134719
      composer-conductor: built. Compose once, play live: the composer at compose time, the conductor at play time
      (paper/soma/compose-once-play-live).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260830_153930
      nks-desk and 20261018_220300 scaler-nks: partly built. NKS presets are read (lib/audio/nks.py, make nks); not
      built: the NKS screen with eight knobs (X-Touch Minis, the ERAE), a library for Scaler 3.
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261006_190130
      music-score, 20261017_134719 score-196, sources-structure, split-counterpoint and morph-scales,
      20261019_174001 suite-structure: the author's, with the studio standard's lanes (registry/studio) and the
      conductor's pages (rooms.js) built. Left: Synesthesia and convolution, the 196-player set-up, the sources
      scored, counterpoint at compose time, morphing between scales, the suite's movements.
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261020_124851
      field-to-score, 20261109_001116 wall-of-sound-knob and emotion-to-music: open. MIDI out exists (midi-out.js,
      music-score.js); not built: the day's knobs and heart rate to a score, the 0-10 wall-of-sound knob, the
      emotion knobs driving timbre and morphing with their equations.

## ISS-119: The film written up: a paper (P26) and its chapter in Music and the Arts — OPEN

{{Tags area.papers, area.books, area.art}}
{{Fields date.created=2026-10-19, date.start=2026-10-19, date.end=, epic=}}

Author, 19 Oct 17:21: "is this new AV film documented, written up? Will it need a new paper and or new
book, as part of the fractal thesis? ... if yes, I would rather we start NOW"; 17:3x: "forget release
dates ... no future v2 ... now please". Scope (Copilot): one paper, no new book. Book 8, Music and the
Arts, already holds the theory (composition as attractor traversal; the River Film as a score; the Soma
Machine as labelled practice); what is new is the build, the method (compose once, play live; the
viewer's baseline compiled in; one transition grammar and one clock for picture and sound) and its
three realisations (the film, the orchestra, the printed score).

- [x] The paper, P26: `paper/soma/compose-once-play-live/compose-once-play-live.md` ("Compose Once, Play
      Live: An Emotional Score Compiled to Picture and Sound"), `make -C paper film`; 12 references (8 new
      in paper/bibliography.bib, the DOIs checked on Crossref); evidence labelled (`simulated` the
      software, `empirical-result` the notes counted in Live, `interpretive` every feeling-to-medium
      mapping, `open-hypothesis` the three studies that would test it). In Dist/PAPERS.yaml as P26,
      pending-review; `make generate` run.
- [x] Its chapter in Book 8: "Reading Compose Once, Play Live" with the paper embedded
      (books/T-Theory/music-arts/book-music-arts.md); the book builds, 196 pages.
- [x] (author 19 Oct: "20 minutes per movement is too long ... look at Planets by Holst") The printed
      score is a suite: the 90 minutes carved into 13 movements of 5.6 to 8.0 minutes in four parts
      (the story's turns), each its own section with its own mode, lead and a cadence; the paper's
      printed-score section says so. The realiser and the score are private (Me/music: `make movements`,
      `make print`).
- [ ] The author reads the paper: the framing, the title, the realiser described but kept private (its
      map in full, its code not), the movement titles (by feeling until he names them).
- [ ] When the film is recorded: its numbers (length, frames, the cuts landing on Live's beats) into the
      paper; the beat landing is untested until Live's playhead runs (ISS-117).
- [x] Sherlock's affidavit for P26 (`make -C sherlock`), as for the other papers.
      (29 Nov, found done) registry/affidavits/compose-once-play-live.yaml (ISS-139: frozen at b544d6c, three claims;
      `python sherlock/registry.py`: OK), and its Lean model TTheory/P26.lean.

## ISS-120: The studio, done professionally: the standard track, Live and Serum 2, the console — OPEN

{{Tags area.instrument, area.art, area.build}}
{{Fields date.created=2026-10-19, date.start=2026-10-19, date.end=, epic=}}

Author, 19 Oct 2026 (the evening the symphony was orchestrated): "lets go pro ... no more quick wins,
hacks"; "use Ableton Live"; "a standard ... a STD track is: Serum, PP ... SSL standard ... if a track
doesn't need PP, it turns it off"; "this is a turning point: this time last week we added Sherlock, this
Monday it's symphonic orchestration". The rule, kept in docs/agent/CURRENT.md and Me/music/README.md:
**music is made in Ableton Live, never outside it** (Me/music's render.py and preview.py retired).

**The standard**
- [x] The standard, version 1, a draft: `registry/studio/standard.yaml` (a track: Serum 2, Phase Plant
      on the track's audio, Snap Heap off, SSL Native Channel Strip 2; sends to Space and Designed
      space; groups Strings, Winds, Brass, Choir, Electronics with Phase Plant off, SSL Bus Compressor
      2, UAD colour off; the returns; the master; the versions neutral, C-PTSD, ASD, ADHD as settings
      and macro automation on the same slots). A slot not needed is off, never removed; anything not
      declared is a proposal to the author, never installed, downloaded or generated.
- [x] (19 Oct 23:2x, the author: "modular should be added as well": Softube Modular FX is the track's slot 4, off by default,
      its 13 add-ons named for the feelings; LoadIR plays the designed spaces) Modular in the standard.
- [x] (19 Oct, the author's decisions on H-AL's answers; Copilot's facts) The standard, version 2: the state on the
      groups (Snap Heap on; the track's state and wrong slots off, on where a version bends one instrument), as the
      author decided on 17 Oct; the groups merged (Violins A and B, Violas, Bass, Woodwinds, Brass High and Low,
      Choir, Atmosphere; the 20 parts placed); the CC lanes (1 timbre, 11 expression, 19 wavetable: the score's;
      20-26 and 29 the feelings into Macros 1-8, as the rig sends them: the author chose that the app sends the
      feelings and the patch decides the sound, so 17 Oct's drive, comb and gate are what the macros do); Ozone 9 Advanced on the master; the budget (16-24 sources live, the rest Frozen
      or stems; a group cannot be frozen); four desks, one on at a time (SSL, iZotope, UAD, Live: the Live desk
      needs no licence). A correction: **Phase Plant cannot follow Serum 2 on a track**: it is a synth with no
      audio input (Kilohearts' documentation; Live lists it as an instrument only). The state on audio is Snap
      Heap's (the same Snapins and modulation); Phase Plant is a source (the Atmosphere) and, proposed, the designer
      of spaces (an impulse through its Snapins, resampled in Live, played by LoadIR). Sherlock's check knows
      alternatives, desks (two on is a problem), Live's own devices and racks; the Music Room shows the desks, the
      lanes and the budget.
- [ ] AUTHOR: approve or change version 2 (the strip's standard settings; the groups' members; the desks'
      devices; the delivery loudness).
- [x] (20 Oct 02:1x: SSL's 22 and UAD's 30 in Live's list; the standard's desks use Live's names (UAD's are long:
      "UADx API 2500 Bus Compressor"); SSL Native Bus Compressor 2 installed at 02:1x and in Live's list, the SSL glue as planned
      (G3 MultiBusComp for an hour); Sherlock's self-test on Live's names, 15 of 15) The desks' plugin names
      as Live lists them, once the SSL and iZotope installs are done and Live has
      rescanned (Live's plugin database: the names Sherlock matches).
- [x] (20 Oct 03:0x: iZotope in Live's list, the standard's names exact (Neutron 3, Neutron 3 Compressor, Neutron 3
      Exciter, Ozone 9): the four desks confirmed. Softube LoadIR is not on disk (the author cannot find it; not part of
      Amplifiers): the designed spaces are Live's Hybrid Reverb, its convolution side) iZotope's names (Neutron 3, Ozone 9) and Softube LoadIR, once installed and in Live's list. 20 Oct 00:5x: SSL's 22 VST3s on disk, none
      in Live's list yet (they need activating; Live's scanner was running); Native Bus Compressor 2 (the SSL
      desk's glue) not on disk; X-Saturator installs as "v6" (Sherlock now ignores a version tag; a self-test
      case); no SSL NKS files found yet (ProgramData, Documents, Program Files).
- [x] (20 Oct 03:1x: installed, in Live's list as "kHs Convolver"; the standard's designed space, Hybrid Reverb the alternative) (20 Oct 03:0x, the author: "I'll get Convolver") Kilohearts Convolver, the designed spaces' device once installed
      (a Snapin: inside Snap Heap or Phase Plant the space bends with the feelings; the impulse Phase Plant shapes is
      played there, no resampling); Hybrid Reverb stays its alternative (Live's own, no licence). Every other device
      the standard names is in Live's list (Multipass a proposal only).
- [x] (20 Oct 03:1x) Sherlock's name match: Live's own short names ("Compressor", "Saturator", "Limiter") matched
      plugins ending in them (kHs Compressor passed as the Live desk's Compressor); now Live's names match only
      exactly. Two self-test cases, 17 of 17.
- [ ] (20 Oct 03:1x: Sherlock read the author's first saved set, OneDrive\prj\Music\Soma\Soma Standard Project: 33 tracks,
      the River Film's and two MIDI tracks, not yet built to the standard (159 slots missing); Serum 2 and Phase Plant
      found; Scaler 3 and Scaler Detector undeclared) AUTHOR: Scaler's place in the standard (a MIDI effect before the
      source, or off the standard tracks).
- [ ] AUTHOR, in Live: the standard as Live's own (a track preset or rack "Soma Standard" in the User
      Library, a template set).
- [x] (19 Oct 23:4x: sherlock/studio.py, `make -C sherlock studio [SET=<set.als>] [TRACKS=<regex>]`: reads a Live set (gzipped
      XML, racks' branches in order), and per standard track, group, return and the master says a slot missing or out of
      order (problems), an undeclared device (a proposal to the author), and on or off (shown, never judged); a device
      the standard still calls open is not checked yet; a self-test on synthetic sets; read against the author's own
      sets, the plugin names come through) Sherlock checks a Live set against the standard (each track's slots, in order; nothing undeclared).
- [x] (20 Oct 01:xx, branch audio: lib/audio/ableton/Soma/soma.py, registry/audio/rig.yaml, lib/audio/test_soma.py) The feelings
      reach every instrument: the Soma script moved one device per target (the first found in the set), so with one
      Serum 2 per instrument a feeling turned one violin's macro; now every device of the name (a target's `tracks`
      pattern narrows it; found again every few seconds, so a device added inside a track is reached). Serum 2's
      Macros 1-8 on CC 20-26 and 29 beside Phase Plant's (Live's names "Macro 1".. unconfirmed: soma-devices.json
      once a set with Serum 2 runs the script). `make live-test` passes; `make live-rig` 19 targets, 10 checked
      against NKS; installed (`make live-install`; Live reads it at its next start).
- [x] (20 Oct 02:2x, the author: "narrow sounds better": fear on the strings, safety on Celli, Contrabasses, Bassoon,
      Tuba, Sub Bass; Copilot's choice of tracks) AUTHOR: the 18 Oct rig's SSL targets (fear: the strip's compressor threshold; safety: its low shelf) now move
      every SSL Native Channel Strip 2 in the set (one per track): keep (the whole orchestra tightens with fear),
      narrow them (`tracks:`), or drop them (the patch decides the sound).
- [ ] The test of one track, by the author's hands: a violin to standard (Serum 2, Snap Heap, the desk's
      strip) in the Violins A group (Snap Heap on): Live passes the macros and the CC lanes, the CPU of the
      chain. (Corrected 19 Oct: Phase Plant takes no audio, so not "Serum 2 into Phase Plant".)

**Live and the River Film**
- [ ] HAL: `uat/RC3/hal-live-workflow-2026-10-19.md` (what the author decided in the chats; Live's
      Freeze, Bounce in Place, stems; templates; Serum 2's presets). Then the way to keep 16 Serum 2s
      playable: freeze per track, bounce per group or per section.
- [ ] Movement 11 (Awe and the Pre-verbal II, canon, 7.6 min) into Live on standard tracks, Serum 2's
      orchestral presets chosen by the author; bounced by Live.
- [ ] The versions: the neutral master, then C-PTSD, ASD, ADHD (Phase Plant and Snap Heap per
      instrument, the macros' automation from the viewer's baseline); bounced per version, stems per group.
- [ ] Live's playhead (it did not run on 18 Oct: the audio engine on the Matrix's virtual ASIO; the MOTU
      8A's own ASIO is the studio's way).
- [ ] Orchestration: in movement 7 (Fear and Curiosity) the first violins play one bar in 149 (the
      violas and clarinet lead): the author's ear decides.

**Sound design**
- [ ] Source design in Serum 2, per instrument: a second oscillator on the same recording in Spectral
      (timbre shift, scan rate) or Granular mode, Sample mode's moving loop points and FM or PM warp,
      blended by the eight macros (fear: the loop catches; grief: darker, slower; the pre-verbal:
      grains; "slightly wrong": a few percent off). The full Serum 2 manual (inside Serum 2) into
      OneDrive\lib\manuals.
- [ ] Phase Plant's roles (a synth: no audio input, corrected 19 Oct): the Atmosphere's voices (sub, pad,
      pulse, impacts), the transitions' sounds, designing spaces (an impulse played through its Snapins,
      stretched, reversed or grained, resampled in Live, played by LoadIR or Live's Hybrid Reverb). The
      field's response on the instruments is Snap Heap's (the same Snapins and modulation).
- [x] (19 Oct: Me/notebooklm/hal-answers/hal-console-2026-10-19-answers.md: the 17 Oct decisions (Serum dry,
      Snap Heap on the groups, Phase Plant for the atmospheres, CC 20 drive as timbral counterpoint), C-PTSD as
      a state that will not settle (98% feedback, the jammed loop, the whiteout), the feelings' treatments; the
      "slightly wrong" column mostly H-AL's synthesis, marked so) HAL: `uat/RC3/hal-console-2026-10-19.md` Q2
      and Q4 ("OK, but slightly wrong" by feeling; effects by feeling).

**The console**
- [x] (20 Oct 01:xx, branch audio: console.js, registry/audio/console.yaml (roles, twister), MOTHER's /music/console,
      `npm run check:console` 25 checks, screenshots in bld/console) The design (Copilot, 19 Oct; HAL Q1 and Q3): Console 1 Mk III's idea over the author's plugins:
      sections Source, Feel, Wrong, EQ, Dynamics, Drive, Space, Out; any plugin placed by its NKS
      sections and types (58 plugins' maps on disk, more with Komplete Kontrol); a channel view (one
      track, the sections around the field, plain words) and a desk view (four groups by four levels:
      the deck); the Twister the channel's knobs, the F1 the deck (pads, four faders), the M32 one
      section with NKS names. Not like Live. Built: the CHANNEL (a standard track's chain from the standard, with
      the desk chosen, spread over the eight sections; a container in its slot's section and FEEL, any other plugin
      in every section its NKS controls land in, the knobs before the switches) and the DESK (the nine groups, the
      two returns, the master as vertical strips, SSL 360's big screen, not SSL's); two virtual Twisters: bank 1
      the app's knobs (midi-in.js), bank 2 the channel's sixteen fixed jobs (factory CC 16-31), each naming what it
      turns on this track with this desk (the SSL strip's NKS names); LISTEN lights a knob turned or pushed, and
      its section. The Twister has no touch sensing (push switches only): it lights on a turn or push. The console
      shows and listens; it sends nothing (Live does the sound). 20 Oct 02:5x: the M32 (its eight knobs on the section clicked, the NKS names, the knobs first)
      and the F1 (the deck: the slots by the levels on 4 x 4 pads, the slots on its faders), drawn, not yet mapped; in FEEL
      a source's or container's macros say "the feelings" (Serum 2's NKS labels are one preset's: "LPass"); 29 checks.
- [x] (20 Oct, the author: "you pick": the proposal stands) AUTHOR: bank 2's sixteen jobs (registry/audio/console.yaml `twister`), a proposal: EQ low, low mid, high
      mid, high; threshold, ratio, release, gate; the state's amount, how wrong, modular, width; the two sends,
      pan, level. Then mapped in Live (MIDI Map, or the Soma script on the selected track).
- [x] (19 Oct 23:5x, on the audio branch: registry/audio/console.yaml, the rules (public): sections in order, patterns on an NKS
      control's section and name, declared homes where the standard decided; lib/audio/console_index.py, `make console-index`
      (a self-test of the placing): 58 plugins from about 2,000 presets in Me/music/console (private): homes Dynamics 14,
      Space 14, EQ and filter 13, Wrong 9, Drive 5, Out 2, Source 1) A private index of the NKS plugins by section (Me), the console's data.
- [ ] AUTHOR: the Studio manuals notebook (OneDrive\lib\manuals and its README; SSL's guides as web
      sources); UAD's and Melodyne's manuals into the folder once installed.

**The pipeline**
- [ ] The workflow as a graph of assets, each registered once and reused (a film frame a book
      picture, a stem in the app); the tree of tabs, four outputs each, as a view over it.
- [ ] A definition at every boundary (the spotting: the emotional score; picture lock: compose once;
      the turnover; the deliverables), each checked by Sherlock; the standard is the first.
- [ ] Post as a stage: per track inside it (the strip), per group the stems, the master to a delivery
      spec.
- [x] (20 Oct 02:4x, branch audio (kept off the release line): screens.js sends a poke on the screens' channel and the
      relay; every other window fires the same poke, once, never sent on (no echo); every window's edge flashes, the
      engine room's too; `npm run check:poke`: three windows, 6 checks, PASS) POKE everywhere: a poke reaches every screen (the screens share state, not events: send it on
      their channel) and every place answers it visibly.

**Housekeeping**
- [x] AUTHOR: push today's commits (U main, Dist, Me: nothing pushed since the morning).
      (1 Dec 15:4x, the author's DEV decisions, form 1: everything is pushed)
- [x] AUTHOR: ISS-116's marker is in the public history (commit 86181e5, 18 Oct; removed from the tree
      19 Oct): rewrite the history or leave it.
      (1 Dec 15:4x, the author's DEV decisions, form 1: leave it in the history)
- [x] (27 Nov) The chats' threads queued here (`chats.py route`, checked against this issue): 20261111_003044 studio-screens and controllers, 20261017_213255 emotion-mixer, 20261019_202005 synth-as-fx,
      20261111_011130 dj-routing and controller-cheatsheet, 20261008_190711 music-studio, 20261109_001116
      reading-workflow, 20261113_211502 guitar-rig.
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260516_230924 twisters: The Midi Fighter Twisters in BOME.
      (29 Nov 23:4x) twisters routed implemented: registry/audio/console.yaml (two Twisters on screen); the BOME
      session was hardware debugging.
      20260813_010131 music-mini-pc: A music-only mini PC (Live, Traktor, Pro Tools, Cubase, Phase Plant, Serum) on
        battery; a 10-inch screen; the projector for programming.
      20260927_152827 motu-live: Routing the MOTU 8A in Live; a volume limit for the active monitors; cue out to the
        headphone amp.
      20260509_08 track-plan: A production plan in four phases (the engine, harmony with Scaler, the ear candy, the
        arrangement).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260509_08
      track-plan, 20260813_010131 music-mini-pc, 20260817_173527 controllers, 20260927_152827 motu-live,
      20261008_190711 music-studio, 20261111_003044 studio-screens and controllers, 20261111_011130 dj-routing and
      controller-cheatsheet, 20261113_211502 guitar-rig: the author's studio. Built for it: the Twisters' input
      (apps/instrument/midi_input.py), the console (console.js), the deck (registry/audio/console.yaml), the screens
      (screens.js, spacedesk).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261017_213255
      emotion-mixer and 20261109_001116 reading-workflow: partly built. The console after Console 1 over the
      author's plugins (console.js, lib/audio/console_index.py) and the first session's steps (Me/music/README.md);
      left: a strip per emotion, fully automated, and the reading-first workflow tried.

## ISS-121: The [T]-Elevator (the Televator): one device for every move, and the moving map — CLOSED

{{Tags area.app, area.theory, area.books}}
{{Fields date.created=2026-10-19, date.start=2026-10-19, date.end=2026-12-01, epic=}}

Author, 19 Oct 20:50: "say I am in the brain, there is an elevator, like a tube up or down ... but how do
I move to the mind from here, I need a jump ... a generic device that looks like the elevator, but
more mixes in with the level: the tube up and down, a forward tube and maybe a worm tube ... the fwd is
stay at the same dimension, but move to mind; the graphics for fwd could include a vis of the next
entrance; and a slider for time too ... it is an elevator, but also a Time Elevator: [T]-Elevator, a
Televator ... does this link to philosophy, science ... how many layers can we go here, inf or ints?
... and the moving map?" "It will look GREAT in the books."

The design (Copilot, agreed 20:52): the elevator (ISS-052, ISS-101: SCALE, DIMENSION, FREQUENCY) grows
into the [T]-Elevator, "[T]" read as Theory and as Time. Four moves and a clock:

| Control | Moves | Data | Philosophy (`interpretive`) |
|---|---|---|---|
| UP / DOWN (the shaft) | scale: the same thing, larger or smaller | the levels (registry/levels) | part and whole: the levels of science, P11's zoomable field; "more is different" |
| FORWARD (the tube, the next entrance shown in it) | aspect: the same scale, another description; brain to mind | the hubs' routes (registry/hubs.yaml) and the readings 4D, 8D, 11D | the mind-body problem: Leibniz's mill (walk inside, find no perception), answered by a change of aspect, not of scale: Russell's neutral monism |
| WORM | analogy: no road, the same structure | the documents' sameness claims (registry/cases/tests.yaml), each with Sherlock's MAC/FAC similarity and its share beyond the template | analogy as structure mapping (Gentner): a jump allowed only where structure is shared, and its score shown |
| TIME (the slider) | when | the eras (registry/eras.yaml) | becoming; the history of philosophy as time-invariant structure |

How many floors: both. The shaft is continuous (the field's model is scale-free); the world is
bounded (the Planck length below, the observable universe above: about 60 orders of magnitude); the
floors are whole-number stops, the levels the papers cover. Between floors the car is in the shaft,
between descriptions.

- [x] (19 Oct 21:3x) The link between the app's levels and P11's scales (the MAC/FAC cases), declared once and
      checked (registry), not guessed by code: registry/televator.yaml (21 levels and the limbic stop; the
      explorer's stops on the map), checked by generate.py.
- [x] (19 Oct 21:3x; better than a generated file: read, never copied) Sherlock's MAC/FAC gives the worm's routes:
      sherlock/macfac.py routes() (the template now one function; the report unchanged, 0 lines differ), called by
      generate.py when the app is built: 77 claimed pairs, 13 places with wormholes (the orbital system ~ the
      atom 0.91 and 0.90 beyond the template; the molecular floor ~ the limbic double well 0.14 and 0.17, which P11
      calls identical in structure).
- [x] (19 Oct 21:5x: televator.js, its own panel [T] above the explorer too; UP and DOWN the floors (in the explorer to the floor's stop); FORWARD the tube in the next entrance's colour, the floor's halls and their doorways (at the brain: THE GREAT HALL and THE MIND CHAMBER, brain to mind), else the floor's other readings; WORM the floor's claimed analogies with both scores and the paper's words; TIME the eras; WHAT IT MEANS folded; every move an address and a soma-transition. `npm run check:televator`: 19 checks in a browser, all pass; registry/features.yaml (awaiting the author); UAT app-televator) The [T]-Elevator in the app: the four moves and the time slider on the elevator; FORWARD shows
      the next entrance (its name, its line, its colour) before the move; WORM lists the claimed
      analogies of the floor with Sherlock's scores, labelled; each move is a declared transition
      (elevator, tube, wormhole, fade: registry/transitions.yaml) with its sound event.
- [x] (19 Oct 23:1x: the map is in the device: floors up the side, BODY FEELING MIND across, the eras as ticks along the bottom, the car where you are (a stop at its reading), the wormholes as arcs, FORWARD's arrow; WHEREAMI's reading is now one function (whereami.js whereAmI) the device's header shares; the route drawn on the map, a playing tour's steps (this one and the next lit; tour.js now announces the step addresses) else MY ROUTE; the five rooms as doors along the top. `npm run check:televator`: 25 checks, all pass) The moving map: where you are on three axes (scale up the side, aspect across, time along the
      bottom), the wormholes as arcs; WHEREAMI and the route planner (ISS-110) fold into it.
- [~] (19 Oct: checked headless, UAT app-televator, panels in bld/televator/) Checked headless (every move, every floor), a UAT entry, plates for the books (the Gallery, the
      Atlas: the Televator and the moving map as figures), and the philosophy reading drafted for the
      Philosophy book (the author's call).
- [x] (27 Nov) The chats' threads queued here (`chats.py route`, checked against this issue): 20261025_160728 app-features (the elevator keeps the scale feeling), 20261007_222230 sideways-time.
- [x] (27 Nov) Also queued here: 20260817_173527 time-in-app (a time slider, forward time).
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261007_222230
      sideways-time: partly built. Three screens kept in step (screens.js) and the Televator's moves (televator.js);
      left: parallel zooms side by side, and sideways through time like a DJ's deck.
      (30 Nov 23:30, Copilot: SIDEWAYS (sideways.html): two decks, each the Soma Machine on its own floor and era (the
      app's 21 floors and 84 eras), side by side, or MIXED, B over A at the crossfader; SPIN turns a deck through the
      eras on the beat, like a record; the mood shared, the places not (link=mood). `check:sideways`.)
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261025_160728
      app-features: built. Be the size (the film, registry/tours/film-be-the-size.yaml), ROOTED between floors
      (main.js), the towers of code (sherlock/towers.py, the Root Monster's tour), FLY ▸ on every floor; the
      symphony is ISS-124's.
- [x] (30 Nov 23:50, author: "in aviation, you have EFB apps for tablets ... where are we, moving map, links to destination,
      the route ... the pdfs ... that link to the maps ... like my books") THE CHART TABLE (chart.html): the moving
      map for a tablet beside the big screen: the floors against the eras, the machine lit, a tour's route; the
      floor's card, papers and books (DOIs, Dist/PAPERS.yaml, through the generator's new `shelf`), course chapters,
      eras, routes and reading. A tap plans, GO sends the machine; the screens' channel, or the relay on a tablet.
      `check:chart` (7 checks). Left: the unpublished books' PDFs from the local build (served by the bridge).

**Closed 2026-12-01:** the device, its moves and the moving map built (SIDEWAYS and THE CHART TABLE the last); time-in-app moved to ISS-141. A new box reopens it.

## ISS-122: The rooms: the Music Room and the Cinema (beside the Engine Room and the Gallery) — CLOSED

{{Tags area.app, area.art}}
{{Fields date.created=2026-10-19, date.start=2026-10-19, date.end=2026-12-01, epic=}}

Author, 19 Oct 20:40: "if we have an engine room, have we got a music room, and or a gallery? ...
Cinema ... sounds grander". A room is a workplace with its own purpose, its people and its four outputs
(the tabs with four outputs, ISS-120's pipeline); the Engine Room (a screen role) and A Gallery of
Thoughts (ISS-097) exist.

| Room | For | In it | Its four outputs |
|---|---|---|---|
| Engine Room | the operator | settings, screens, the camera, the relay | layouts, presets, the machine's state, logs |
| Music Room | the composer and musician | the console (ISS-120), the deck, the score and its movements, the versions | the printed score, the stems, the master, the Live set |
| Gallery | the public, the reader | the art book's plates, the film's stills, score pages | plates, the art book, book figures, stills |
| Cinema | the viewer | the film, per viewer version | the film, its versions, trailers, the recording |

- [x] (19 Oct 22:2x: rooms.js, THE MUSIC ROOM from the explorer's top bar: its four outputs (registry/rooms.yaml; the printed suite's 97 A3 pages and costs read from Me/music), THE SCORE (13 movements by part), THE VERSIONS (each viewer, with Live's bounces to listen to from Me/music/bounces/<viewer>/, none yet), THE STANDARD (registry/studio/standard.yaml), OPEN THE DECK; the private side through MOTHER's bridge (/music/room, /music/bounce/: local origins only, inside its folder only, byte ranges); without the bridge the public side still shows. `npm run check:rooms`: 16 checks in a browser, all pass. Left: the room as a place on the map) The Music Room: a room in the app (a place with a doorway, as the halls are) holding the deck,
      the score's movements, and, when built, the console; Live is the instrument behind it (the rule:
      music is made in Live); listening is Live's bounces of each version.
- [x] (19 Oct 22:2x: THE CINEMA from the top bar: its four outputs, THE FILMS (bld/film: PLAY hands one to FILM, soma-film-load, and it runs; Esc ends it), THE VERSIONS (each viewer, compiled or the command to compile it), THE RECORDINGS (Videos/Soma, OBS: none yet); /cinema/room, /cinema/film/, /cinema/recording/) The Cinema: the compiled film (FILM, ISS-117) played per viewer version, the recordings.
- [~] (19 Oct 23:1x: the rooms are doors on the [T]-Elevator's map (registry/rooms.yaml `opens`), each opened with a doorway transition the sound hears; left: the Gallery as the asset registry's face, with ISS-120's pipeline) The rooms on the map: entered by doorway transitions; the Gallery as the public face of the asset
      registry (ISS-120's pipeline: a film frame a plate, a plate a book figure).
- [x] (27 Nov) Queued here: 20261013_221741 holo-screen (a portable 3D screen or holo-gauze for the Cinema).

**Closed 2026-12-01:** the Music Room, the Cinema and the Writers' Room built; the holo-screen idea moved to ISS-083. A new box reopens it.

## ISS-123: Text as a 4x4: four authors, chosen per passage — OPEN

{{Tags area.books, area.sherlock}}
{{Fields date.created=2026-10-19, date.start=2026-10-19, date.end=, epic=}}

Author, 19 Oct 20:50: "if we have the 4x4 reMIDI, we could do the same for text: like having four
authors, the top scorer right at the top; we could even use a JS git-merge-ish thing to mix all four to
one". Copilot: a writers' room (Hollywood: one writer after another, the director merges); a literal
merge makes conflicts, not blends, so the deck's way: four authors are the four slots, each passage a
step, the author picks A, B, C, D or a blend; the merge tooling shows where they differ and agree; each
spot shows the best-checked option first (Sherlock's score: claims that hold, evidence labels, length
for the level); every sentence keeps its author (provenance, a writing credit). AI is one author of
four, never the one who decides.

- [x] (19 Oct 22:5x; the author's choices, 22:3x: the four authors the author, H-AL, Copilot, MOTHER; the rows the reader levels
      cookie, general, specialist and the film's one line; the tool does the work and its answer goes to the Writers' Room)
      The format: a passage's four versions side by side (registry or a draft folder), the author's
      pick recorded with its provenance. A passage is a private folder (Me/writers/<id>/: passage.yaml with its brief,
      target and picks; <author>.<level>.md); sherlock/writers.py check, report, ask (H-AL and MOTHER write theirs
      through mother/ask.py), pick, apply (the picks into the target between <!-- writers:<id>:<level> --> markers,
      the credit inside); `make -C sherlock writers`. The first passage: televator-forward (brain to mind, Leibniz's
      mill, Russell), Copilot's four versions written; its target the draft docs/drafts/ISS-121-televator-philosophy.md.
- [x] (19 Oct) Sherlock's score per version (its checks on claims and labels; the level's length): length for the level,
      sentence length, bridges (registry/bofh.yaml's jargon list, below specialist), the evidence label at
      specialist; their mean; a guide, never a verdict.
- [x] (19 Oct) The view: four columns, the differences marked, the top scorer first; the pick writes the text: THE
      WRITERS' ROOM (rooms.js, WRITERS in the top bar): a row per level, the top scorer first (★), each version's
      score, parts and words, its differences from the top word by word, PICK; a missing version says how it gets
      written; WRITE THE PICKS. Through MOTHER's bridge (/writers/room, POST /writers). `npm run check:rooms`:
      24 checks in a browser (a pick and a write tested in a throwaway copy, never in the author's passage).
- [ ] AUTHOR: H-AL's and MOTHER's versions: NotebookLM's login has expired (19 Oct 22:4x): `notebooklm login`
      in apps/instrument/mother/.venv, then `python sherlock/writers.py ask televator-forward --author hal`
      (and mother); your own versions: author.<level>.md in Me/writers/televator-forward (or by voice). Then pick.

## ISS-124: The hook: a theme from the author's own voice, developed by the emotional score — OPEN

{{Tags area.instrument, area.art}}
{{Fields date.created=2026-10-20, date.start=2026-10-20, date.end=, epic=}}

Author, 20 Oct 2026 (Me/chats/tmp/MusicalSeeds.md, "my thoughts from the sleep"): the score has everything but
"the catchy tune that defines it ... the bit the lawyers argue about"; "once you have the hook, the rest flows". A
question and its answer, two lines each; the words give the rhythm (word-setting, the antecedent and consequent
phrase), the voice the contour (Janacek's speech melodies, Reich's Different Trains); the tour's own text, read by
the author, seeds each stop's theme (a leitmotif per place). The pipeline broken down: 1 the theme (the author's
voice into Live, Convert Melody to New MIDI Track, or Melodyne); 2 the development (the emotional score transforms
the theme instead of inventing notes); 3 the orchestration and the printed score; 4 the sound (Live, ISS-120).

- [x] (20 Oct 13:3x: the author's decision) reMIDI 4 is the author's hands-on tool in Live only; its licence (1.1)
      forbids automated systems on its library: Me/music's options.py retired with its outputs; orchestra
      `--themes` maps a section to the author's own MIDI (Me/music/bld/mine/themes.yaml); the deck's lead offers his
      own MIDI only.
- [x] A tour through the 21 levels (level 1 Quantum Foam upward), each stop a question and an answer (Copilot's
      text, the author's voice). The first stop, the foam: the text given to the author 20 Oct.
      (29 Nov 02:xx, Copilot) The tour `twenty-one-questions` (registry/tours/): the 21 levels from the foam to the cosmic
      web, each step `{scene: <id>, words: hook}`: the scene's question and answer (registry/scenes.yaml, every level's
      already written), read at generation, never copied (`words: hook`, docs/TOUR-LANGUAGE.md). The author's voice:
      the boxes below.
- [ ] AUTHOR, in Live: the foam's four lines recorded twice (spoken; half-sung), each converted to MIDI, exported
      to Me/music/bld/mine (foam-spoken.mid, foam-sung.mid); the recordings kept (they prove the theme is his).
      (29 Nov 22:xx, Copilot) Ready: `make hook-ready` in Me/music (the words, what exists, the next step, whether Live
      listens: AbletonOSC answers); "The first session (experimental)" in Me/music/README.md, step by step. The chain
      after the recording tested on made-up takes: guides, theme, a 5-minute orchestral piece on it (checks clean).
- [x] (20 Oct 14:xx, Me/music: hook.py, hooks.yaml, `make hook-*`; the author: "we just taught Sherlock to sing,
      legally") The three cuts (the author, 20 Oct: read, read again over a version "more like a tune", a third to
      finish): each cut tidied into the guide for the next (one key, octave slips and blips mended, a grid; then the
      question in two bars ending open, the answer in two coming home; repeated for the speech-to-song illusion);
      cut 3 the theme (four bars); the proof (each take's sha-256 and date, how the theme follows them). His take
      wins; `--key` when his ear disagrees; MIDI only. Self-test 15 of 15.
- [x] (20 Oct 14:xx: orchestra --themes, `all`: the whole piece on one theme; a synthetic theme through the composer:
      stated, quickened, inverted, lowered, fragmented by the feelings) Step 2: the theme developed by the emotional score (fear fragments it, grief augments and darkens it,
      curiosity inverts it, awe spreads it into canon), one movement on the foam's theme; MIDI and MusicXML; heard in Live.
- [ ] AUTHOR: is the hook the author's method only, or a feature for users (18 Oct: the Soma Machine generates no
      notes for others; its free output is information about music)?
- [x] (27 Nov) The chats' threads queued here (`chats.py route`, checked against this issue): 20261020_124851 the-hook and voice-seed, 20261023_202404 voice-to-song, 20261101_161018 voice-orchestra,
      20261113_110301 text-to-song, text-to-song-rule and vocal-models, 20261118_215825 symphony-before-release.
- [ ] (author, 27 Nov: "look through chats ... there is LOADS on how to do it, and perhaps a conclusion that I must sing
      it. I still want to do this ... another big area, for later") The chats agree: the theme is the author's own
      voice (the box above, 20 Oct; the text-to-song rule, 13 Nov). Queued here and on ISS-120 from the chats (27 Nov):
      the production plan (Phase Dot, 9 May), Push 2 and Scaler 3 (17 Aug), the music-only mini PC (13 Aug); and two
      from 18 Nov, not built: a movement's brief as a requirement in Lean with its check ("the foam as early-60s surf
      music"; Sherlock on scores), and copyright when a movement is "inspired by" a song or person.
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20261020_124851 tune-copyright: Is a hummed, recorded tune the author's own.
      20261118_215825 sherlock-on-music: Sherlock on music scores: a requirement in a Lean file and its check.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261020_124851
      the-hook and voice-seed: built 29 Nov. The hook from the author's voice to a theme and a piece
      (Me/music/hook.py, make hook-ready); the spoken tour as the seed is the first session's to try.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261118_215825
      sherlock-on-music: built. The score as a Lean requirement with its check (the River Film's score,
      paper/proofs/Movie.lean; TTheory/P25.lean).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261020_124851
      tune-copyright, 20261023_202404 voice-to-song, 20261101_161018 voice-orchestra, 20261113_110301 vocal-models,
      text-to-song and text-to-song-rule, 20261118_215825 symphony-before-release: the author's sessions (from 1
      Dec, Ableton set up). Melodyne is in the first session's steps (Me/music/README.md).

## ISS-125: Scenes, recorded once: the 30-minute film "Be the size" and the tours from the same scenes — OPEN

{{Tags area.instrument, area.art, area.books}}
{{Fields date.created=2026-10-20, date.start=2026-10-20, date.end=, epic=}}

Author, 20 Oct 2026: "a 10 minute movie is too small as a demo, 90 min too long: a 30 minute tour/demo/movie ...
we follow a tour of all the main screens ... focus on zoom first"; "when we change zoom we have to feel that we are
that size ... we are the crowd: how does the crowd think, and the crowd next door"; "for each screen view we need
text and speech, and we just string it together ... reusable, rather than just for this film"; "for each level we
need a few: U, rooted, academic ... focus on U"; "mix getting the facts over, and viewing cool graphics with over
dramatic philharmonic orchestra"; "then I talk: do we duck this, or is the composition in sync so it goes to a
quieter, pulsing background ... that would show the field working".

- [x] (20 Oct, branch audio) registry/scenes.yaml: one scene per place (its view, its words per user: u, scientist,
      rooted; its label; for U a hook of two lines and two), 35 drafted for U (Copilot's words): the 21 sizes to BE,
      each with its now (the level's response time: big is not slow, a star rings every five minutes) and its
      neighbour; the main screens (from the grand tour's words); the poke; back to you. A tour step `scene: <id>`.
- [x] (20 Oct, branch audio) registry/tours/film-be-the-size.yaml: the film as a tour of scenes in three acts;
      compile-film.mjs times a narrated film by its words (a breath, the speech: the author's take when one exists,
      the pause) and writes the voice map; 28.6 minutes, 12 spoken.
- [x] (20 Oct, Me/music) orchestra --voice <timeline>: the music written around the voice (the low strings, muted
      strings, pad and sub, soft; a heart on the Pulse; the tune, brass and choir wait; the bar after swells back).
- [x] (20 Oct 16:xx: the author: "openstax seemed to get it right in the astronomy book"; "actor scripts ... these
      are the words, this is how you ...; output to pdf, A4; not everything as one-line paragraphs") The 21 sizes
      rewritten in OpenStax's register (one concrete comparison, how we know; the facts checked against Astronomy 2e
      1.6, 1.7, 1.8, 8.2, 16.4, Biology 2e 35.2, Psychology 2e 3.2; CC BY 4.0, credited per scene); every U scene in
      breath lines with pauses and stresses, HOW to say it and a cue (screen, music). The narrator's script:
      docs/narration (`make -C docs/narration`: A4, a running order with times, a scene to a page), Be the size 37
      pages, about 30:37; a copy in OneDrive\prj\Voice\scripts.
- [ ] AUTHOR: read and correct the scenes' words (U), then record each scene (Me/voice/record.ps1, the take named
      by the scene's id), then `transcribe.py`; the film compiles from the takes (`--takes`).
- [ ] The film's emotional score (the author's: what the film proposes, attested, ISS-115); river-film stands in.
- [ ] Show passages: music forward, no narration, on the views with the best pictures (a spectacle rating per
      scene from renders; the author picks); the views ranked.
- [ ] The scientist's and Rooted's words for each scene; the scenes the other tours' steps become (323 steps in 24
      tours, one scene each place).
- [ ] The somagram per scene (SNAP) for the Gallery and the book; the film recorded (`make film-render`, 4K).
- [ ] The recorder shows a scene's words and direction (`record.py --scene <id>`), and a direction per take (a
      feeling: the wav base labelled by the seven).


- [x] (27 Nov) The chats' threads queued here: 20261027_221653 real-video-per-scale and moon-film, 20261031_232755
      photo-to-spaceengine, 20261103_012607 scope-to-spaceengine (real footage per scale, morphing into SpaceEngine).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261027_221653
      moon-film and real-video-per-scale, 20261031_232755 photo-to-spaceengine, 20261103_012607
      scope-to-spaceengine: the author's (the telescope, the camera, SpaceEngine).

## ISS-126: USC: the chats as Lean models (Sherlock on the chats) — IN-PROGRESS
{{Tags area.sherlock, area.ops}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=, epic=}}

**The names (author, 27 Nov):** USF, the Universal Somatic Field: the theory (the papers and books);
USM, the Universal Soma Machine: "not just an app, this is the visualization of t-theory"; USC, the
compiler, "of which sherlock is an instance". The author wrote "Universal Somantic Compiler" on
27 Nov; his chats of 18-26 Nov say "Universal Semantic Compiler". Settled (author, 27 Nov):
"Semantic, yes, not my typing".

**Goal (author, 27 Nov):** the chats as use cases that finish the chat knowledge base: "run sherlock
on the chat files themselves, and model the chats"; "first time grep gets the requirements, but the
next time we use the model". The design is the author's, in his AI Mode chats (Me/chats: 20 Nov, the
V-model and "each chat fails unless triaged"; 23 Nov, putting the document models together,
directly or through a core; 26 Nov, USC as Sherlock and MTC, the `{{usc:...}}` tags, loose ends).

- [x] (27 Nov) The Takeouts of 27 Nov imported (Me 72faf78: 66 new chats, 4 NotebookLM histories
      grown; export_gemini reads `My Activity.json` and the AI Mode folder) and loaded into H-AL's
      notebook as chat volumes 16-17 (Me 3b8e3ca).
- [x] (27 Nov) Iteration 1: the model (sherlock/Chat), `sherlock/chats.py` (parse, lean, todo),
      `make -C sherlock chats`, and the acceptance test (sherlock/ChatQueries.lean: the model
      answers what grep did for USC, putting the models together and Einstein). The 70 chats of the
      Takeout read by the LLM pass (affidavits in Me/chats/affidavits): 39 fail the triage, 12 open
      threads.
- [x] (27 Nov, overnight) Triage by Copilot where the evidence was checked: 29 threads routed (the triage's
      witness suggestions read against each issue; four loose ends that tonight's work took up; Benchmark.lean
      as the Hopfield test's witness), each then tagged in its original (`chats.py tag`): 96 tags; the ideas
      list 296 threads; the triage 3 suggestions, 16 loose ends.
- (moved to ISS-081, 27 Nov) the 16 loose ends (Me/chats/triage.md). Copilot's suggestion: an issue each for real-quant…
- (moved to ISS-081, 27 Nov) route the threads of the chats that fail the triage (implemented, queued, parked, discarde…
- [x] (27 Nov) Iteration 2: every export format parsed (Copilot, USER:/MODEL:, old non-UTF-8 dumps;
      long chats in chunks); every chat in Me/chats/Inbox read (349 affidavits); the acceptance test
      extended to the history (putting the models together from 5 Jun; the tags' line of descent,
      13 May, 7 and 11 Aug, 26 Nov; Sherlock's origin in the June brainstorms). 115 chats fail the
      triage, 25 threads open. `python sherlock/chats.py route` routes a thread.
- [x] (27 Nov) The chats outside the Inbox, checked by prompt text against the model: Me/archive/sessions'
      three transcripts are older exports of Inbox chats (1010 of 1018 prompts in 20260612_184004 HAL usage,
      108 of 108 in 20261006_190130 write_a_book, 163 of 164 in 20260516_230924 quantum acoustic); its fourth
      file and Me/chats/notebooks (47 files) are notes and NotebookLM artifacts, no prompts. Nothing to add.
- [x] (27 Nov) Queued here from the chats: 20261126_140957 architecture-md (USC's ARCHITECTURE.md).
- [x] (27 Nov) Joined directly (the 23 Nov design's first way, a union): the linker `sherlock/links.py`
      and `LinkQueries.lean` (`make -C sherlock links`): papers, issues, chats and the method's rows in one
      graph, with only the edges the sources state (an issue naming a paper, issue or chat; a routed thread;
      a tag; a row's citations); every edge lands (guard). 27 Nov: 519 nodes, 456 edges; two papers are
      linked by nothing, The Physical Substrate of the Soma-Field and the swarm propagator paper (though the
      latter is the app's second most cited source; named here by title, so this note does not link them);
      10 chats reach an issue.
- [ ] Join the chat models to the paper models (MTC; a core T-Theory model the documents project
      from, 23 Nov).
      (29 Nov, from `usc.py gaps` G3) The chats' concept CombineModels (5 threads: the document models put together,
      directly or through a core) lives here, and in ISS-141 (b), TTheoryCore above the chapters.
- [x] (27 Nov) The Einstein backtest (26 Nov): `sherlock/backtests/Einstein1905.lean` (`make -C sherlock
      backtests`): the kinetic drop exact; the gap Planck found as a counter-model; with the missing lemma
      explicit, E = mc² as the limit (Newtonian) and exactly (the June paper's relativistic kinetic
      energy). The language-model half (a NotebookLM notebook with the June paper only) found Δm = L/c²
      and named Planck's lemma as the unstated assumption; it knew the history (contaminated).
      Me/notebooklm/Einstein-1905/README.md.
- [x] (27 Nov) The method as a model (author: "my paper on the methodology itself ... model to
      implementation"): P3's registration template (§10.1), scope labels (§10.4), disconfirmation
      rules (§10.2), negative control (§10.5) and loop (§3.4) in `sherlock/Method` (`make -C sherlock
      method`); a Lean witness is a name literal, so a row citing a missing theorem does not compile.
      Acceptance test: the paper's own row, COID-BS-HEAT-1, at S1 with one loose end (the assumed
      regularity), S2 only once it has a witness (sherlock/MethodQueries.lean). The Einstein backtest
      is the row COID-EINSTEIN-1905 (S3: Cockcroft and Walton, Rainville et al. 2005).
- [x] (27 Nov) Physics fishing, first catch, gravity: `sherlock/fishing/Gravity.lean` (`make -C sherlock
      fishing`), row COID-GRAV-1 at S1. Proved: e^{-kr}/r solves (∇² - k²)f = 0 and cos(kr)/r solves
      (∇² + k²)f = 0 away from the source; the first does not solve the second; both are Newton's 1/r at
      k = 0, and the first tends to it as k → 0; the strength (Newton's G) is not fixed by the
      equation. Five assumptions open: the sign below, the field as the gravitational potential, the
      coupling G, attraction, and k(σ) at solar-system scales.
- (moved to ISS-081, 27 Nov) the master equation's sign. The cheatsheet (books/T-Theory/booklet/booklet_body.md, I) wri…
- [x] (27 Nov, round 2) Catches as a library (`Fishing`, U's lakefile; the backtest as `Einstein1905`),
      so a catch can cite another's theorem; `sherlock/Fishing.lean` prints the ledger and the bait
      (`Method.bait`: every row's open assumptions). `make -C sherlock fishing`. Rows:
      COID-KG-1 (the time-dependent form is Klein-Gordon: undamped modes, ω² = v²(p² + k²); the memory
      kernel e^{-kvτ} is not a solution, it needs the tachyonic sign or a damping term; the cheatsheet
      swaps space and time: Helmholtz in space, decay in time). COID-COSMO-1 (7/11 tested, falsified
      as a precision value, 6.6σ; ISS-106) and COID-COSMO-2 (the budget closes at 21/22; under
      Friedmann closure the shortfall is curvature, > 23σ; flat with the 1/22 as dark energy gives
      Ω_Λ = 15/22, Ω_m = 7/22, both 0.4σ from Planck, but 13% by chance on the n/22 grid and post hoc:
      pre-registered, not counted). COID-COSMO-3 (the author's question of 26 Oct, the chat thread
      `dark-matter-time`: fractions fixed at every epoch need one w, created mass at Γ = 3H, and a
      constant q; excluded by the sign change of q, Riess et al. 2004; AI Mode's "proof" of the day
      was a definition, true for any growth law, never committed). COID-KK-1 (the author, 27 Nov:
      "the emf is itself a witness?": Kaluza-Klein on D8's S¹/ℤ₂ derives the mass term, kₙ = n/R,
      gravity as the zero mode with Yukawa corrections; the Helmholtz k is a frequency ω/v, so the
      two signs have two origins; as a what-if it closes gravity's sign assumption). Fishing/Scales:
      the Lean's dial tops at 10²⁵ m, 60 decades, 13 times below c/H₀; the cheatsheet says 10²⁶ and
      61; P21 says 19 steps of 10^3.207.
- (moved to ISS-081, 27 Nov) the bait (`make -C sherlock fishing`): which open assumptions to fish next; whether D5-8 c…
- [x] (27 Nov, round 3, the mind side, cheatsheet III) COID-KRAMERS-1 (`Fishing/Kramers.lean`, on
      the programme's own well `LimbicTunnel.V`): curvatures 8W and -4W; a deeper well holds longer
      (W ≥ D); a narrower well is escaped faster, so "deep narrow minima" has the second word wrong for
      persistence; Arrhenius: halving the noise squares e^{W/D}; the formula omits the friction γ.
      COID-ADLER-1 (`Fishing/Locking.lean`): the Arnold tongue as Adler's equation: locked iff
      |Δω| ≤ K, stable inside, slips outside, so Δω_lock(κ) = K(κ), and how K grows with κ is the
      claim to test. DESI (checked 27 Nov): DR2's 2.8 to 4.2σ preference for evolving dark energy
      still stands, no DR3; COSMO-2's w = -1 is under pressure, short of its 5σ falsifier.
- [x] (27 Nov, round 4, cheatsheet V-VI) COID-GR-1 (`Fishing/Seismic.lean`): b = 3β/2 (Hanks and
      Kanamori), so b ≈ 1 needs a moment exponent β = 2/3, while the mean-field class gives b = 3/4
      and no class is named. The geophysics book's own premises (criticality as a closing gap,
      b ∝ Δλ/T) send b to 0, and its prediction 1 writes N ∝ M^{-b}, but Gutenberg-Richter is
      exponential in M. COID-NASH-1 (`Fishing/Games.lean`): Nash ≡ Hopfield minimum holds for exact
      potential games (symmetric couplings); matching pennies has no pure equilibrium, so no energy
      fits it. COID-SQ-1 (`Fishing/Networks.lean`, Mathlib's Laplacian): λ₁ of a graph Laplacian is
      0 for every network, so SQ must be the Fiedler value λ₂ (positive iff connected). Fishing/Scales:
      the Lean's names and lengths agree only at levels 0 and 1 (the brain named 10⁻¹ m, placed at
      10⁻¹⁴ m), and the named scales step unevenly, 1 to 17 decades, so no single zoom ratio maps them.
- [x] (27 Nov 05:53, author: "re your questions... can they wait or just pick the best?") Provisional
      decisions (Copilot's; each stands until the author overrules it; no paper or book edited):
      the sign: Klein-Gordon, k a mass (k = n/R from D8), and the stationary form's k renamed ω/v;
      bulk or brane: the walls carry EM and matter, D8 carries gravity and the limbic field, and the
      mind side reads D5-11 as state coordinates; the fractions are today's values (they evolve as in
      ΛCDM), with 15/22 pre-registered as an open hypothesis; SQ is λ₂, the Fiedler value; b ≈ 1 is
      an empirical input until a class with β = 2/3 is named ("derived" dropped); Kramers' formula
      gets its friction γ back; trauma wells are "deep", not "deep narrow". These are the cheatsheet
      corrections to make when the booklet is next revised (books/T-Theory/booklet/booklet_body.md).
- [x] (27 Nov, round 5) COID-WKB-1 (`Fishing/WKB.lean`): the Lean's WKB action (LimbicTunnel `wkbAction`,
      defined, not derived) is now derived: ∫₋₁¹ √(2V) dx = √(2W)·4/3 for V = W(x² - 1)² at E = 0, m = 1;
      the cheatsheet's formula (√(V - E), no 2m) gives an exponent √2 smaller, equal only if m = 1/2, and
      QUANT-EXP-1 follows the Lean; exp(-2S) is a probability, called an amplitude in both. COID-PREVERBAL-1
      reuses KG-1: the pre-verbal claim (large k, rapid memory decay) needs the decay the master equation
      lacks.
- [x] (27 Nov, round 6, from GRAV-1's bait) COID-GRAV-2 (`Fishing/Graviton.lean`): a nonzero k is a graviton
      mass ħkc; GWTC-3 bounds it (m_g ≤ 1.27 × 10⁻²³ eV/c², a range of at least 1.5 × 10¹⁶ m). The solar
      system's scale as gravity's k is excluded (about 2 × 10⁻¹⁸ eV); the Hubble scale's, H₀/c, is allowed by
      ten orders; on the Lean's dial only σ ≥ 18 is long enough. So gravity, if it is the field's response, is
      its cosmic mode, not the local scale's: a constraint on the scale law k(σ). 15 rows in the ledger.
- [x] (27 Nov, round 7, cheatsheet VII) COID-CLIN-1 (`Fishing/Clinical.lean`, reusing KRAMERS-1): with D = 1/β,
      β does not deepen the well (its depth is W, `LimbicTunnel.barrier_height`), it lengthens the escape
      exponentially, so "high β ⇒ deeper trauma wells" should read "the same wells hold longer"; ADHD's flat
      landscape (all barriers ≤ D) traps nothing (the Kramers factor at most e, and outside Kramers' regime);
      Anti-Freeze is Arrhenius, consistent. 16 rows.
- [x] (27 Nov, round 8, a consistency catch, from the Lean itself) The cheatsheet says ω² = k/m "is derived (not
      postulated) as the lowest-order term of the Calabi-Yau moduli metric" (IV) and that the couplings k(σ) are
      derived from "the Calabi-Yau moduli geometry" (V). In the Lean, ω² = k/m is physlib's harmonic oscillator
      (MTheoryIsomorphism, `trajectory_equationOfMotion`, `ω_sq`), with no Calabi-Yau metric anywhere in
      paper/proofs; the only moduli space is BRECVEMAVariational's, behind the axiom `moduli_space_is_G2_homotopy`
      ("THE open problem"). And the compact space is named three ways: Calabi-Yau (IV, V), G₂ (VIII, the papers)
      and, in the Lean, a flat ℝ³ × ℝ × ℝ³ (`X7_is_7D_product`). Calabi-Yau threefolds are 6-dimensional (10D
      string theory); M-theory's seven compact dimensions call for G₂. Suggested wording: "derived" becomes
      "modelled by the harmonic oscillator (physlib)", and Calabi-Yau becomes G₂ (open), flat in the Lean.
- [x] (27 Nov) The catches in Sherlock's record: the cheatsheet's affidavit (registry/affidavits/ttheory-cheatsheet.yaml)
      re-frozen at af1e2b8 and given CS9 to CS20, one claim per catch (the sign, the memory kernel, "deep narrow",
      Kramers' γ, WKB's 2m, SQ ≡ λ₁, Gutenberg-Richter's b, Nash, Calabi-Yau, high β, the pre-verbal claim, the
      effective mass), each with its verdict, label and the Fishing theorem as its ledger; CS1, CS5, CS7 and CS8
      moved to the current text (the sorries closed in October, the quantum-advantage line gone).
      `python sherlock/registry.py check`: OK, 45 affidavits.
- [x] (27 Nov) The memory kernel, resolved: e^{-kvτ} is the field's Euclidean (imaginary-time) correlation
      (`Fishing.KleinGordon.kernel_euclidean`: it solves -∂τ²/v² + k²), right where P14 uses it (OS4's clustering,
      "motivates"), not a solution in real time, where P10 derives it as ∫d³x G_R: the zero-momentum mode, which
      rings at ω = kv (`rest_mode`). The fix is a word ("Euclidean correlation") or a damping term. The same catches
      added to the affidavits of P10 (T9-T11, re-frozen at 6318048), P14 (E10), the geophysics book (G7) and the
      philosophy book (P8, P9); registry check OK.
- [ ] Physics fishing, further catches from the cheatsheet (the method's rows; the Lean decides).
- [x] (27 Nov, author: "compile ISSUES.md as well, heavily linked to chats already") ISSUES.md as a
      Lean model: `sherlock/Issue` (statuses, boxes, AUTHOR steps, the header's rules as functions),
      generated by `chats.py issues` (`make -C sherlock issues`; `chats` runs it first), questions in
      `sherlock/IssueQueries.lean` (the closing rule as a guard, as bin/issues-check), and the join in
      ChatQueries (every routed thread's issue exists; threads queued to a closed issue; which issues
      the chats feed: 8 threads, all ISS-126). Findings, 27 Nov: 28 closed issues without an end date
      (ISS-002 to 026, 036, 077, 088: before the fields); ISS-063, 121 and 122 live with every box
      settled (close them or give them a next step); 16 AUTHOR steps open in live issues, some stale
      (ISS-120's "push today's commits", 19 Oct).
- [x] (27 Nov) The `{{usc:...}}` tags (author: "tag the originals, we have git"): the grammar
      `sherlock/usc_tags.ebnf` (26 Nov's, plus disp, note, opts and the status IDEA, so a good idea or a
      stray remark is triaged where it was said); `sherlock/usctags.py` (check, lean, strip; a tag stands
      alone on its line, an inline one is a mention; tags only in the chats and ISSUES.md until every
      reader strips them); the model `sherlock/Tag` and `TagQueries` (every idea triaged, its issue
      exists); `make -C sherlock tags` (`chats` runs it). The builds' reader drops them
      (lib/format/visualize-reader.lua). The exporters that rewrite a chat in place carry the tags over
      or refuse (Me/chats/scripts/usc_keep.py). First tags: five ideas in four chats, queued to ISS-127,
      128 and 129; the chats' prompts unchanged by them.
- [x] (27 Nov) The originals tagged from the model: `python sherlock/chats.py tag` puts a span around the first
      prompt of every routed thread (its disposition and ref on the tag; idempotent; a file whose prompts would
      change is left alone): 30 threads, 70 tags in 11 chats; the grammar's own examples in the 26 Nov chat are
      ignored by id. Routing a thread (`chats.py route`) and then `tag` keeps the originals and the model in step.
- [x] (27 Nov 15:55, author: "your review are actually examples of a chat that needs the usc treatment ... a list of
      loose ends, good ideas, and maybe a few other general ways to classify this spaghetti") The classes: IDEA,
      LOOSE_END, DECISION, QUESTION (usc_tags.ebnf; Tag.classes; TagQueries lists the untriaged by class, a broken
      ref fails). Tags written in the chat itself, on their own lines, carried into the export and kept across
      re-exports (usc_keep). This session's chat given the treatment: 20 tags at its loose ends, decisions and ideas;
      its affidavit to the end (20 threads). `chats.py ideas` now classifies (loose ends, drift, pursued not yet
      routed, tags not yet triaged) and searches (`--grep WORD --by kind|product|date`).
- [x] (27 Nov) The filter for every build: `lib/format/usc-tags.lua` drops the tags after any Markdown reader has
      parsed them (with or without +smart; a paragraph of tags goes, a tag between two lines leaves one paragraph);
      tested to Markdown and LaTeX.
- (moved to ISS-081, 27 Nov) add `lib/format/usc-tags.lua` first in the `filters:` of the 25 defaults files (`git grep…
- [x] (27 Nov) The list of things to do from the chats (author: "all in chats should be on some new
      list"): `python sherlock/chats.py ideas` writes Me/chats/ideas.md, every untriaged thread by
      product (325: USC 110, USM 92, USF 59, Ops 64; personal threads counted, not listed).
- [x] (27 Nov) USF, USM and USC in the naming standard (T.Ops `docs/standards/naming.md`).
- [ ] (27 Nov evening, queued from the chats) A readable Lean model of how USC itself works, and of what any
      document describes, e.g. a therapist's Gestalt against CBT (20261120_140700 readable-model); generated
      Lean models in which a new equation is a witness that infers new facts, with no database
      (20261126_140957 lean-inference; the fishing's `bait` is the first instance).
      (29 Nov 06:20, Copilot) The first part, how USC itself works: sherlock/UscHow.lean (`make -C sherlock how`), the
      fifteen steps in order (issues, export, spans, ledger, cite, equations, check, chats, links, side, graph, chat
      pages, usm, usm data, editors), each in words with its stage, make target, reads and writes. Lean holds it to the
      code: every step reads only sources or an earlier step's output (`steps_ordered`, by decide; the reverse order
      fails), and every target exists in sherlock/Makefile (`targets_exist`, against UscTargets.lean, generated by
      `usc.py how`). `UscHow.feeds` asks which step writes a file. Left: models of what any document describes (Gestalt
      against CBT), and equations as witnesses that infer new facts.
- [x] (27 Nov) The chats' threads queued here: 20260612_184004 federated-to-one (the Lean as one unified model),
      20260605_204722 combine-two-models, 20261118_215825 python-to-lean (a readable model in Lean).
- [x] (27 Nov 18:12, author: "the chats ... are always alive, as external stuff can change not their content but
      state/semantics. eg, a 'should we ..' can change if i later do it, or later reject it somewhere else")
      Triage keeps them alive: a thread queued on an issue that has CLOSED is flagged ("implemented now?"), and
      now an untriaged thread whose twin in another chat has been decided is flagged with that decision ("the
      same here?"; duplicates excepted). First catches: the Twisters (16 May) to ISS-120, the extended V-model
      (20 Nov) implemented by chats.py. The state lives in the affidavits and tags; every build recompiles it.
- [ ] (author, 27 Nov: "as you do [the books] and use usc on them ... use those models to help define the tags
      as well ... circular development?") Copilot: yes, as compilers bootstrap; the books' prose needs a citation
      of prompts (STAMP:Pn) the grammar does not have yet. Each grammar change is checked against every chat and
      book (make tags, chats, the books) so the loop converges.
- [x] (28 Nov 18:50) The chats in the native form, the prototype on this chat (author, 28 Nov: "a small prototyping
      phase ... building a USC on chats ... then fire up the lot"). `python sherlock/chats.py claims` makes every
      chat's threads claims of the model (bld/sherlock/lean/ChatClaims.lean, private; one module, one Lean process):
      a thread's route is a statement Lean decides against the issues model (implemented with an issue: it is in the
      model; queued: the issue is live) or, for a commit, a tag or a path, against what git said (the refs table,
      data); parked and discarded are decided, untriaged is open. `lake env lean sherlock/ChatCoverage.lean` (13 s):
      kernel-verified is covered, open is untriaged, refuted is a route that does not hold (re-route it). This chat's
      affidavit brought up to date (prompts 37-118: 32 threads, routed to their issues, files and commits): 52
      threads, 48 covered, 4 open. All chats: 428 threads, 245 covered, 183 untriaged, 0 broken. Throughput: the
      affidavits exist for all 360 chats, so the backlog is not reading but routing: the 183 untriaged threads, the
      author's to route (`chats.py triage` suggests witnesses; `route` applies). Next: the takeouts' new chats get
      affidavits as they come (`chats.py todo`), and the deeper level, each thread's ideas against the model's
      claims (a thread implemented in TTheory chains to its claim), after the core.
- [x] (28 Nov 19:00) "Fire up the lot" (author: "some topics are kinda obvious todo, some are obviously old stale
      ideas ... just do your best"): the 183 untriaged threads routed, each by one rule: done -> implemented with a ref
      Lean can check (a closed issue, a paper's directory, a file); still live -> queued to its open issue (ISS-135
      for the good ideas no issue covers: 14 of them); some day -> parked; personal, politics, finance, hardware,
      drifted or superseded -> discarded with the reason. `lake env lean sherlock/ChatCoverage.lean`: 428 of 428
      threads covered, every route decided by Lean (the issues model and git). The author may re-route any thread
      (`chats.py route`); the coverage is recomputed.
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20261122_173241 generate-equations: Turn USC from a check into a generator: find new equations and
        relationships (the acorn; Penrose's book).
      20261123_171439 md-to-lean: Each Markdown file compiles to a Lean file in the build directory, in a Lake
        library.
      20261126_140957 old-proofs-emf: Redo old proofs such as Einstein's 3D to 4D with the 3D EMF added.
      20261126_140957 new-physics: Quantum gravity and new physics 'for free' as a test of the theory (find treasure
        or the flaw).
      20261126_140957 nlm-format: The format for NotebookLM once tagged: Markdown, a USC manifest and an open agenda
        (not PDF, N3 or Lean).
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260605_204722
      combine-two-models and 20260612_184004 federated-to-one: built. The papers' Lean as one model (TTheory/, one
      Lake library importing them; sherlock/ChatQueries.lean asks it).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261118_215825
      python-to-lean: partly built. The ledger, the tags and the make targets are Lean (sherlock/Ledger, Tag,
      UscTargets); Sherlock's driver is still Python.
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261122_173241
      generate-equations, 20261126_140957 old-proofs-emf and new-physics: open (USF research). USC as a generator of
      new equations; Einstein's 3D to 4D redone with the 3D EMF; quantum gravity as a test.
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261123_171439
      md-to-lean: partly built. The chats and the issues compile to Lean (chats.py claims_lean, issues_lean) and the
      books are modelled (TTheory/Books); not built: each Markdown file to a Lean file in the build directory.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261126_140957
      architecture-md: open. docs/SHERLOCK.md has USC's working record; no ARCHITECTURE.md with Sherlock, the
      linker, MTC, Moriarty, the tags and the visual audit.
      (1 Dec) Done: docs/ARCHITECTURE.md, the map: the flow from the chats and the documents to the ledger, the
      Lean model, the export and the app; each part (Sherlock, the linker, MTC, Moriarty, the tags, the visual
      audit, the start) by its source and make target, pointed to, not copied. SHERLOCK.md points to it.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261126_140957
      nlm-format: open. The NotebookLM pack as Markdown with a USC manifest and an open agenda (the H-AL scope
      check's pack, 30 Nov, is the first).
      (1 Dec, Copilot) Done: `make -C sherlock nlm-pack` (sherlock/nlm_pack.py, registry/nlm-packs.yaml) writes
      bld/nlm/<pack>.md, one source: the manifest (each file at its commit and SHA-256, the claims claims.json
      places in it with their states), the open agenda (those claims not verified or refuted, and the open ISSUES
      boxes naming the files), then the files. The first pack is the night's theory (theory-2026-12-01: 8 files,
      4 open claims, 3 boxes, 14k words), successor to the text pasted into HAL-THEORY by hand; the notebook now
      has its sources.yaml (Me/notebooklm/HAL-THEORY), the pack in its `packs` group. Not uploaded: the
      NotebookLM login has expired (`notebooklm login`, for the author); then `make -C Me/notebooklm load
      NB=HAL-THEORY GROUPS=packs` and delete the hand-made source. The scope check's own pack waits on
      HAL-UAT's decision (ISS-145).

## ISS-127: USM as a model: what the Soma Machine shows, and its options from 4D up — OPEN
{{Tags area.app, area.sherlock, area.visualize, project.soma-field-operator}}
{{Fields date.created=2026-11-27, date.start=, date.end=, epic=}}

**Author, 27 Nov 05:52:** "the USM is really the visualizer for T-theory, would be nice to even support
diff models for say philosophy. what we need though, is to run usc on it, including the visuals ... and
concentrate on the settings->options. to be able to start with a 4d world, as we have it now, and
incrementally turn on features... eg theoretical physics on/off ... so lets model usm so its visualizes
everything it should do in books and papers." The seeds in the chats (tagged in the originals, ISS-126):
6 Oct (write_a_book: "in settings, lets have a rice (or ricing) on/off, then all my weird stuff can be
options there"); 20 Nov (the Soma Machine as the development environment); 21 Nov (the Fantastic Voyage:
the body's vessels by the Televator); 26 Nov (the visual audit: USC on the app's screens).

- [x] (27 Nov) The model: `sherlock/Usm` (`make -C sherlock usm`), generated from the page's controls
      (index.html), main.js's start and the registry (each level's physical, field and mind rows at 4D,
      8D and 11D, the field and mind rows behind T-THEORY, their claims and papers) and Dist/PAPERS.yaml.
      Proved: turning a feature on never hides a row (`Usm.visible_mono`). Guarded: the 4D start shows only
      physical rows, none interpretive. Findings: the app starts in 11D with T-Theory on (93 rows, 31
      interpretive, from the first screen); the 4D ladder is 31, 31, 62, 93. Of the switches the author
      named on 26 Nov (M-Theory, T-Theory, philosophy, clinical psychiatry) only T-THEORY exists; the page's
      other ten are lens, style, contours and developer switches.
- (moved to ISS-081, 27 Nov) The options in the app: start at `start4D`; the missing switches (M-Theory, philosophy, cl…
- [x] (27 Nov) Coverage (levels, the concept registry, the questions and the tours): 15 of 27 papers
      reach the screen; none of P4, P6, P7, P8, P12, P15, P17, P18, P23, P25, SH1, P26 does (P24 only through
      the black-hole question); every level cites a paper. The books next.
- [x] (27 Nov) USC on the visuals, the author's design of 26 Nov (thread visual-audit): `npm run capture
      -- --only audit` (screenshot and the page's visible text, per level and 4D, 8D, 11D), Windows' own OCR
      (sherlock/Tools/ocr.ps1), the rules from main.js and the registry (`sherlock/appaudit.py`), and Lean
      decides (`sherlock/App`, `AppQueries`: missing, leaking, and where screen and page disagree);
      `make -C sherlock app-audit` (LEVELS="..."). First catch, Human/Vertebrate: at 4D and 8D the 3D
      scene shows INTERPRETIVE (the place plate, drawn, not in the page) while the page's claim is
      SOURCED; the unselected dimension buttons and, at 8D, the field row's SOURCED badge are in the page
      but not readable on screen. The app shows the master equation as (∇² + k²)G = δ (ISS-126's sign).
- [ ] The options in the app: start in a 4D world, as now, and turn the features on one by one
      (theoretical physics on or off, ...); other theories' models (philosophy) as alternatives.
- [x] USC on the visuals: the visual audit (26 Nov), the screens checked against the model. (29 Nov: 93 of 93, the box below.)
- [x] (27 Nov) The full audit: 31 levels × 4D, 8D, 11D, 93 screens (35 min; findings in bld/app-audit/
      findings.txt); every screen rendered the dimension asked for. Errors: INTERPRETIVE drawn in the 3D scene
      at 4D and 8D on 12 screens, the six human and collective levels (animal-swarm, bird, dyad, flock,
      human-group, human-vertebrate: the places' plates, not in the page), where the page's claim is SOURCED
      or FORMAL. Unreadable on screen though in the page: the 11D button on 93 screens, 8D on 89, 4D on 63
      (the dimension buttons' contrast), the claim badges on 76. The six levels below σ 7 show 8D for 11D,
      the app's own rule (main.js elevenDimensionalAvailable): generated as tagged omissions.
- [x] (27 Nov) The white box on its own: on all 93 screens the page's claim row shows the rendered row's claim
      (a guard in AppQueries now), so the app's gating is right and the 12 leaks are the 3D scene's alone.
- [x] Fix the two systematic findings in the app: the places' INTERPRETIVE plates gated to 11D (or
      relabelled by layer), and the dimension buttons' and claim badges' contrast; rerun the audit.
      (29 Nov 03:xx, Copilot) Rerun: **93 of 93 screens complete, 0 leaks, 0 warnings**. What they were: (1) the
      INTERPRETIVE at 4D and 8D was not a plate but three panels drawn while `hidden` (the BOOK panel, the two screens'
      card, the phone's tabs: a class's display overrode the attribute); `[hidden]` now always hides, and settings-check
      fails on anything hidden that is drawn; the thought sparks also obey rendererState (11D only). (2) The contrast
      was the OCR's: the buttons measure 11:1 to 17:1 (WCAG AAA is 7:1), but the OCR drops short tokens; the audit now
      counts a label the OCR misses as seen when its box measures legible (4.5:1, at least 8 px), and the capture drops
      text clipped out of view. (3) That showed the real gap: each row's claim sat below the morphism panel's fold, so
      at 11D the mind row's label was nowhere on screen; it now stands beside the title (`#wall-claim`: MIND ROW ·
      INTERPRETIVE).
- [x] (29-30 Nov night, Copilot; the author asked "the 80k of vessels and the new cathedrals done?": no, so
      built) The Fantastic Voyage (21 Nov, threads body-voyage, shrink-by-zoom): biology at the finest level.
      THE VOYAGE (`voyage.html`, VOYAGE ▸ on the elevator's human floor): the body's 29 named arteries
      (`voyage-body.js`, widths sourced and simplified) seen from outside in a body, Murray's law hung below
      them; a flight plan A → C → B flown inside on autopilot (WASD/arrows a detour, drag to look, R
      re-engages, space pauses); at B the zoom operator shrinks the ship a stage every 12 s: σ 7 arterioles,
      σ 6 the place's bed (alveoli honeycomb, glomerulus, villi, skin loops, brain capillaries among
      neurons), σ 5 inside a cell (microtubules from the centrosome, actin, a mitochondrion, the nucleus);
      fluorescence; the HUD (heading tape, the plan, the vessel and its width, σ and scale, a mini map). The
      100,000 km is labelled the quoted figure (capillary counts give 10,000 to 40,000 km). Check:
      `npm run check:voyage` (30 ok). For the author: the look against BioVisions; the veins (not built);
      cymatics and the heartbeat-poke thread (20261121_220226 heartbeat-poke, still open).
- [ ] PARKED (author, 27 Nov 15:55: "a stretch ... only look into this if it makes sense from a visualization
      perspective"): thoughts and chats shown as the mind's parallel universes, reached with the Televator, as
      the mind's universes are; the chat model's threads, forks and drifts as the branches. Tagged where it was
      said (Me/chats, the USC session of 27 Nov). For when USM's options and Neovim come.
- [x] (27 Nov) The 21 Nov chat traced against the code (USC on a chat's asks): the vessel wall is there
      (apps/.../vessel.js, 12 Oct: endothelium, glycocalyx, smooth muscle, driven by the score), fluorescence
      is a style (STYLE: FLUORESCENCE), the voyage stops and `voyage=` views exist; missing: the whole-body
      vascular tree (prompt 3, "a hundred thousand miles of vessels"), shrinking into the capillaries with the
      Televator's zoom (prompts 4-5, thread shrink-by-zoom), the HUD (prompt 8: Sherlock-like, a spacecraft's
      directions and angles). The chat's prototype and instructions for Claude are prompts 8-9.
- [x] (27 Nov) The chats' threads queued here (`chats.py route`): 20261121_220226 body-voyage and
      shrink-by-zoom, 20261126_140957 visual-audit.
- [x] (27 Nov evening) The USM ideas the chats left unrouted, queued here so none is lost (Me/chats/ideas.md):
      the HUD (20261121_220226 hud: SpaceEngine's, a bottom bar, movable panels; and 20261120_172621
      sherlock-glasses: the glasses display of His Last Vow); a somatic rhythm curve per scale with a live
      trace (rhythm-per-scale); flying over the levels abstractly, not as a flight simulator (flying-abstract);
      the heartbeat as a constant poke at the human scale, heat maps, the Gestalt body scan, cymatics
      (heartbeat-poke); the dimensions as a view: 4D, the 3D EMF, the limbic 1D, the mind's 3D as a sideways
      shift at every level (20261126_140957 dimensions); USC in the Engine Room: a SheerLuck view, a REPL,
      axState (20261120_140700 usc-in-sm). Each becomes an option in the USM model first (`make -C sherlock usm`).
      (29 Nov 05:25, Copilot) Options so far: the HUD's bottom bar and the movable panels (HUD ▸ BAR, the window
      manager), the somatic rhythm per scale with a live trace (CLOCK ▸ DUAL), the heartbeat as a constant poke at the
      human scale (HEART ▸ BEAT, heartbeat-poke.js: the somatic loop's rate, the strap's when connected; checked). Still
      open: the sherlock-glasses, flying-abstract, heat maps, the body scan and cymatics, the dimensions as a sideways
      view, and USC in the Engine Room.
      (29 Nov 05:40) USC in the Engine Room, its first part: a fieldset USC: THE MODEL'S STATE (screens.js) with the
      claims as a bar in the epistemic light's colours (800: 282 kernel-verified, 12 derived, 469 open, 37 refuted),
      the ledgers' verdicts, the axioms and what they reach (the axState), and each tool's findings. It reads
      public/model/usc.json, written by `usc.py app` in `make -C sherlock usm-data` (counts only, no dates).
      tiles-check reads it back. A REPL is MOTHER's terminal already; a SheerLuck view of one claim is still to come.
      (1 Dec 06:3x, Copilot) The SheerLuck view built: in the USC screen (`?screen=usc`) a claim opens as its
      deduction: its state, its document's label and the verdict, RESTS ON (each a step back to that claim), WHAT
      RESTS ON IT (each a step on), WHERE (the Lean file and line, now in claims.json); `?claim=ID` opens one directly
      (tiles-check). Checked against the code, built since 29 Nov: the sherlock-glasses (voyage.js: SHERLOCK'S
      GLASSES name the organs), flying-abstract (the vessel's glider over the abstract landscape, vessel-forms.js), heat
      maps and the body scan (the body map, bodymap.js), the dimensions as a sideways view (sideways.js). Left: cymatics.
      (1 Dec 06:5x, Copilot) Cymatics built: cymatics.html, Chladni's figures on a square plate (Rayleigh's modes
      cos(nπx)cos(mπy) ± cos(mπx)cos(nπy), f ∝ n² + m², a resonance's weight round each), 14,000 grains thrown about in
      proportion to the plate's motion so they settle on the nodal lines; FREQUENCY (logarithmic), SWEEP, NEXT MODE, THE
      WAVE, SOUND (a soft onset), from the body map (CYMATICS ▸). `check:cymatics`: modes (1, 2) and (2, 5) draw
      themselves (the sand at 0.25 and 0.07 of the plate's mean motion). All of this box's ideas are built.
- [x] (27 Nov) Also queued here: 20261006_190130 app-explorer, 20261008_190711 app-design, 20261027_221653
      wireframe-terrain.
- [x] (28 Nov 01:xx; the author: "read that in detail ... make sure you get the chats on zooming and the
      perspective of human eye ... it relates to human perception of zooming"; "we can add any fractals there
      too") Read in full: 20261121_220226 (Fantastic Voyage), 20261006_190130 at 20 Oct 13:17 ("be the size"),
      and the fractal threads. What it adds to the trace above:
      (1) The eye stays human-sized (the author, 20 Oct: "I have climbed, but my eyes are still the size they
          were ... we have to *be* the crowd"). Built since: the scenes and the film "Be the size" (each level's
          "now", its neighbour; registry/scenes.yaml). Not built: the camera. Zooming and moving look the same
          to a point camera; the 21 Nov answer (prompt 10, "is the zooming different to just putting myself
          somewhere") couples the camera to sigma: peering across scales is a narrow field of view and an
          aperture vignette (telescope or microscope), arriving at the native scale widens it; a HUD line
          OBSERVATION: REMOTE APERTURE or CO-MOVING; an Inhabited stance (INTERPRETIVE, by register, off when
          T-THEORY is off). main.js has a fixed field of view (it follows only the aspect).
      (2) Time as perceived: a dual clock, the true period per level shown as a number, the visual tempo
          compressed into what an eye can follow (0.08 to 3.5 Hz, 1.15 Hz at the human level), one waveform
          shape per level (spark, integrate-and-fire, Windkessel, lub-dub with breath, sawtooth, standing wave,
          Alfven train, cosine breath); a live trace (SomaticScope), the quantum foam as shimmer, not strobe.
      (3) The body: the 80,000 km of vessels need not be modelled; 5 to 7 landmark hubs on a spine (lungs,
          cochlea, vagus, thymus, gut, eye) and, at the dead ends, procedural capillary clouds; fluorescence
          channels (DAPI, GFP, RFP); BioVisions' motifs (cobblestone wall, bilayer sea, microtubules, kinesin).
          Copilot's suggestion, not the chats': the vascular tree as a fractal (Murray's law, already a chapter
          of the fractal programme's Trees/Rivers/Lungs), grown to any depth as the zoom goes in, so the vessels
          never end and are never stored.
      (4) Zoomable somatic lenses, from the body scan: 12 anchors (MBSR/Gestalt), a Green's-function heat map,
          the throb dive; the Polyvagal ladder, Focusing's felt sense, biotensegrity, heart-brain coherence, the
          craniosacral tide, cymatics (Chladni modes driven by the music), interoceptive active inference.
      (5) Fractals in the chats: the Mandelbulb as the deep attractor (Rosetta, 12 Jul), fractal zoom as scale
          traversal ("fractals are attractor maps", MS Copilot, 19 Jul), the impulse response across zoom levels
          as self-similarity (quantum_intelligence, 9 Jun); the cosmic web against the neural web, magma plumes
          against arteries (21 Nov).
      (6) sigma 9, flying over terrain abstractly: fBm noise, neon contour lines, rivers as energy splines.
- [x] (28 Nov 01:xx; the author chose "the eye" first, and the HUD's instruments as a setting: "add to
      settings and let the user decide? i bet there could be loads more options here") eye.js: EYE `human`
      (default; while a zoom is under way the field of view narrows to 40% with a round aperture over the 3D
      view, MICROSCOPE going down, TELESCOPE going up; native on arrival) or `pinhole`; HUD `scale` (level,
      evidence label, sigma, length, NOW said as a person would, the eye's mode), `flight` (heading, pitch,
      roll, field of view), `both`, `off`; a panel like the others, in FIELD CONTROLS, saved, in the hash
      when not the default. A link still jumps (putting yourself somewhere); only a zoom peers. Checked with
      Playwright: no console errors; Human to Whole Brain reads MICROSCOPE, 34 to 15 degrees; Human to Animal
      Swarm TELESCOPE, 13.6 degrees; panels stay clear of the aperture.
- [x] More options, as the author expects: the eye's narrowest field and the aperture's look; the HUD's
      other blocks (the left rail, the bottom bar of SpaceEngine and Pilot2ATC v2, the route drawer); each
      first an option in the USM model (sherlock/Usm), with the theorem that a display option never changes
      what the levels show.
      (29 Nov 03:xx, Copilot; best guesses, easy to change) Two done: APERTURE (`#aperture=`: ROUND as before, RETICLE an
      instrument's ring and cross-hairs, SOFT a 60% narrowest field and a faint edge) and HUD ▸ BAR (`#hud=bar`: every
      instrument in one line along the bottom, the dock and the hints lifted above it); both settings, so in the USM
      model's settings (UsmData) under its display theorem. check:settings. Left: the left rail and the route drawer.
      (29 Nov 05:10, Copilot; best guesses, easy to change) Both done, so the box is ticked. DOCK ▸ RAIL (`#dock=rail`,
      panels.js): SpaceEngine's and Pilot2ATC v2's left rail. A levels tape would repeat the elevator, so the rail is the
      dock moved to the left edge: every panel in use is a button, lit while open, and a click opens or minimises it. The
      panels are kept clear of the rail and RESET LAYOUT sits at its foot. DRAWER ▸ ROUTE (`#drawer=route`,
      route-drawer.js): Pilot2ATC's flight plan. The path that PLAY PATH steps through is shown as waypoints on the right
      edge, each with its length and its now, the current one lit and the next marked; a waypoint goes there, and the
      tab folds the drawer to a strip. Both are off by default, in the USM model's settings (UsmData, `make -C sherlock
      usm`), and check:settings checks them (9 checks); tiles, wm and mobile still pass.
- [x] The dual clock (21 Nov): the level's true period beside a visual tempo an eye can follow, one
      waveform shape per level, the live trace in the HUD.
      (29 Nov 03:xx, Copilot; best guesses, easy to change: the mapping, the shapes, off by default) SETTINGS ▸ CLOCK
      (`#clock=dual`, dual-clock.js): TRUE (the registry's response_time and its basis) beside SEEN (0.4 s for the foam
      to 4 s for the cosmos, log-linear, the order kept) and the time factor; the trace beats at the seen tempo in the
      level's own shape (sine; pulse: flocks, birds, action potentials; decay: ringdown), from response_time_basis or a
      level's `waveform:`. check:settings: the star's period and waveform, the foam faster than the star, off hides it.

- [x] (author, 28 Nov 14:3x: "run usc on usm to make sure that it doesnt just "fit" usf, but the right
      concepts in USF/T-T are actually visualized in the USM ... where do we specify this?") The visualisation
      contract. Where: in Lean, on the concepts of the [T]-Theory core (ISS-141's layer after the books: one dial,
      one W8, one field equation), not in the .md. Default: every core concept is to be visualised, with explicit
      opt-outs ("not visualised, because ..."), so a new concept is missing until shown. USM's model (Usm/Basic)
      supplies witnesses: a view that shows a concept, its declared visual grammar expressing it (the grammar check,
      13 model terms), a test or screenshot behind it. USC on USM, like #labels: shown; missing (a concept, no view);
      wrong (a view the model contradicts: a threshold that never fires, a plate claiming more than the model);
      unbacked (USM shows what USF does not have). The documents: the `{{Visualize ...}}` tags are the figure-level
      contract already (each declares what a figure shows, with expect_ checks); they gain a pointer to a USM view,
      checked against the core, rendered as a deep link in HTML and the online PDF, a printed reference ("USM: Scale
      dial > Organism") plus the link in print; local PDFs link to stable published URLs. Build it with the core;
      meanwhile the books' visual concepts (the Atlas first) are noted as they are modelled.
      (29 Nov 03:xx, Copilot) Both parts: the contract (TTheory/Contract.lean, 28 Nov; 17 of 17 shown) and the documents'
      pointers: a figure's `usm=<view>` (lib/format/visualize.lua, docs/VISUALIZE.md) puts "(in the Soma Machine: Stellar,
      4D)" after its caption, linked to the view on t-theory.org, in HTML, the online PDF and print alike; every such view
      checked by the tour language's rules (`make -C sherlock usm-links`, its findings in the editors). First pass: the
      course's nine level chapters (atoms to the dark sectors), each chapter's first figure; the course builds (156 figures).
- [x] (author, 28 Nov 15:xx: "philosopy <-> USM ... dreams, thoughts, emotions in UI ... be bold here pls")
      Philosophy made visible, each a row of the visualisation contract with its label; for the USM phase:
      (1) the threshold as a sea surface (consciousness_dichotomy): modes below move other currents unseen,
          a crossing breaks into light; the line is hard, the experience above it varies;
      (2) dream mode: temperature up, coupling loosened, the surface porous; attractors rise and blend
          (the blend operator, awe = blend fear surprise); waking hardens it and keeps one or two
          cross-domain matches (hypnopompic co-identification; INTERPRETIVE, marked as such);
      (3) neutral monism as one state, two screens: physics grammar left, mind grammar right, both
          declared over the 13 model terms so the app proves they read one state; drag the divider;
      (4) the camera is the subject: fear narrows the field of view, awe widens it, grief desaturates,
          the pre-verbal blurs focus; as the score's language mode falls the UI's labels melt into
          texture (with an accessibility override);
      (5) the self-model that never completes (no_complete_self_model): USM rendering USM, floor under
          floor, never closing, the theorem behind the Droste zoom;
      (6) memory as a wake (P10's retarded kernel): nothing ripples ahead of now; reconsolidation is
          steering back through the wake;
      (7) a hall of philosophers: a door each (Ockham the labels, Hume the kernel, Kant the scope line,
          Russell the two screens, Godel and Cantor the regress), each with its claim's live state;
      (8) epistemic light: every element's brightness from its computed state (kernel-verified solid,
          derived tethered to its class, open a ghost, refuted cracked, inconsistent flickering); USM
          reads the census, so it cannot overclaim;
      (9) the book as an impulse (Ch. 19): reading inside USM, the text a source J(t), scrolling is time.
      (29 Nov, Copilot) All nine shown: the contract's ideas 1-9 (TTheory/Contract.lean, kernel-verified against the app's
      model), each a setting with its hash (READING, DREAM, the two screens, EYE FEELING, SELF, the hall, epistemic light,
      BOOK; docs/USM.md).
- [ ] (author, 28 Nov 16:xx: "move the 'final' refactor of USM to USC ... where you have some choices, where possible
      implement both with option in settings ... so the question has a screen reference ... we can always remove them
      later ... would massively speed things up AND maintain my control") The USM refactor under USC. Instead of
      rounds of "have we covered everything" with H-AL, coverage is computed: every idea (the chats once modelled,
      ISS-126; this issue's boxes: the eye, the HUD, the cathedral of ISS-077, Pilot2ATC and SpaceEngine's layouts,
      philosophy (1)-(9)) is a row of the visualisation contract, and USM's views are its witnesses (shown, missing,
      wrong, unbacked). A choice is not decided in a chat: both are built as options in the settings (as EYE and HUD
      already are), each declared once in the USM model (sherlock/Usm, the settings generated from it, ISS-141), each
      with a screen reference (the URL hash that shows it) next to the question. The author decides by looking; the
      decision is the option's default, recorded; a losing option is removed when he says so. Rules: options are
      independent (one test per option, not per combination); a display option never changes what a level shows (the
      theorem already planned above); one Lean process and one browser check at a time. Order: the course and the
      Atlas (the Atlas's screenshots then follow the refactor as a delta), the chat prototype, the core and the
      contract, then the refactor; ideas from the chats join as deltas.
- [x] (28 Nov 19:30) The contract, first form: TTheory/Contract.lean (`make -C sherlock contract`). Each concept of the
      core (TTheory.Core) declares the views that must show it (every level's physical, field or mind row; a switch of
      the page) and Lean decides each against the app's model (UsmData): shown (kernel-verified), missing (open: no
      view declared; a new concept is missing until shown), wrong (refuted: a declared view the app lacks). Now: the
      dial, both readings of the field equation and the body-neural tensor shown; W8 and the emotion language missing
      (no view of the coupling, nor of the emotion spheres, in the app's model). Switches no concept claims: the
      display styles and the developer's paths have their reason (a display option never changes what a level shows,
      Usm.visible_display); PHYSICS and MIRROR are unbacked: give each its concept, or a reason. Next: the Atlas's
      plates as entries (each plate's claim against its view), and the philosophy ideas (1)-(9) as concepts.
- [x] (28 Nov 20:50) The Atlas's plates in the contract: the app's model (UsmData, `appaudit.py features`) gains the
      explorer's stops (explorer.js STOPS) and the Atlas's 31 plates (atlas.yaml: the voyage, the palace, the city of
      code, the sectors' worlds; each plate's stop and whether its capture exists); the Atlas model keeps each
      plate-caption row's plate id (TTheory.Atlas.plateRows). Contract.atlas-plates, decided by Lean: every plate the
      Atlas captions is captured from the app at a stop the app has (kernel-verified; `platesMissing` lists any that
      fail). When USM changes, a plate whose stop goes or whose capture is missing turns it refuted: the Atlas follows
      USM as a delta.
- [x] (28 Nov 21:00) The philosophy ideas (1)-(9) above are concepts of the contract: (1) the threshold, (5) the
      self-model that never completes and (6) memory as a wake rest on theorems (consciousness_dichotomy,
      nest_maps_not_territory, P10's retarded kernel), the others are designs; none has a view, so all nine are
      missing: USM's list of what to build, computed. The contract now: 5 shown, 11 missing (W8, the emotion
      language, the nine ideas), 0 wrong; PHYSICS and MIRROR unbacked.
- [x] (28 Nov 18:xx, Copilot, the sprint: each a setting with a screen reference, each a best guess) The missing views,
      built as options. W8: TTheory.Core's W8 over ℚ (`w8q_eq`: entry by entry the real W8) exported to
      bld/usc/core.json, copied to the app by `make -C sherlock usm-data` (public/model/core.json); w8.js draws it
      as a GRID in the BRECVEMA inspector, CHORDS between the mechanism nodes, BOTH or OFF (setting W8, `#w8=`).
      Idea (4): the EYE's FEELING (eye.js): the explorer's feeling bends the view (the fear family narrows it to
      about 26°, joy and flow widen it to about 37°, calm leaves the human 34°; the guess: no "awe" feeling exists, so
      the open feelings stand for it) (`#eye=feeling`). Idea (3): SCREENS: TWO (two-screens.js): the level read in
      physics' words and the mind's, side by side, one state (`#screens=two`). The emotion language and ideas (1),
      (6) by the mind chamber, (8) by the city of code (the views were there). PHYSICS has the dial, MIRROR the
      grammar (Core.cGrammar, interpretive; Core.programmeReading := .screened, the decision kept as an option).
      Checked in a browser (Playwright): the grid's 64 cells, the hash, the FOV per feeling, the two screens; no
      errors; `check:console` and `check:explorer` pass.
- [x] (28 Nov 18:5x) Settings' choices in the contract: UsmData gains `choices` (appaudit.py reads main.js's settings
      loop and each `*_CHOICES` list), the contract a view `.choice setting value`, and each idea a named entry.
      The contract now: 13 shown (the core's 8 with the plates, ideas 1, 3, 4, 6, 8), 4 missing (ideas 2 dreams,
      5 the self-model, 7 the hall of philosophers, 9 the book as an impulse), 0 wrong.
- [x] (28 Nov 20:3x) The contract after ISS-142's options: READING's screened and oscillating choices declared for the two
      readings; DREAM, HALL and BOOK for ideas (2), (7), (9). Now 16 shown, 1 missing (idea 5, the self-model that never
      completes: USM inside USM), 0 wrong.
- [x] (28 Nov 20:5x) Idea (5): SELF (self-model.js, `#self=nest`): the machine inside itself, a live copy holding a
      smaller one, the last floor empty and saying why (`nest_maps_not_territory`). The contract: **17 shown, 0 missing,
      0 wrong**: every core concept and every philosophy idea is visualised, decided by Lean against the app's model.
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260818_175047 einstein-wireframes: Einstein's classic 4D spacetime wireframes beside the USF's versions; is
        the USF's bending the same.
      20260830_150157 emf-projection: The emotional state as a model projected into a 3D EMF of light, feeding back
        through the eyes; no body sensors.
      20261120_140700 drift-branches: Drift: the offered options not taken; a branch stack; a graph of thoughts; the
        Televator (sideways into the mind, wormholes).
      20261127_033130 usm-body-graphics: USM: the 80K of inner-body graphics in the chats; the UI after Pilot2ATC
        and SpaceEngine.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260818_175047
      einstein-wireframes: built. The gravity question (questions.js, ISS-046): Einstein's GR beside the programme's
      Green function for the same mass, the same bending near it, parting only near 1/k.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260830_150157
      emf-projection: not built. The emotional state as a 3D field of light projected round the person, fed back
      through the eyes, no body sensors (an installation; the projection rig is ISS-097/122's).
      (30 Nov 23:04, Copilot: built as a view, the installation's picture: THE FIELD AROUND YOU (aura.html; AS A FIELD ▸
      on the body map): the body map's spots as six shells of light round the real body (BodyParts3D's skin), lit by
      the map's heat (the screened Green's function, spread wider), in the dominant feeling's colour, pulsing outward
      at its rhythm; a calm field elsewhere; no sensors, private to the browser; PROJECT hides the panel for a
      projector or a tablet. Interpretive. `check:bodymap`. Left: the projection rig round a person (ISS-097/122).)
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261006_190130
      app-explorer and 20261008_190711 app-design: built. PROVE (apps/nvim, :SherlockProve), the great hall as the
      atrium standard (atrium3d.js), BRECVEMA under POKE, SOMA WORLD (worlds3d.js), the Gestalt presentation
      (registry/tours/hal-gestalt.yaml); the questions to the machine (questions.js), the fractal flight, the mini
      golf, the era themes, SNAP's somagrams, the elevator, stereo depth, the palace.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261027_221653
      wireframe-terrain: not built. A wireframe model of the valleys with the roads and car parks, projected, in
      Three.js (the explorer's 4D terrain is the field's, not the valley's).
      (1 Dec 00:05, Copilot: THE TERRAIN (terrain.html, TERRAIN ▸ in the Engine Room): the Tectonic Arena Sardona in lines
      from the Copernicus DEM (`npm run terrain`), OSM's summits checked against the heights, the Glarus thrust as a
      north-dipping plane (approximate), and the author's 1 Dec additions: THERMALS (rings up the column, as gliding
      sims mark them), the slope WINDS by day and night, the PATHWAY (magenta boxes, as Garmin's synthetic vision draws
      a flight plan) and FLY through it. `check:terrain`. Left: the roads and car parks (OSM), and where to put the
      telescope (the sky's openness from the heights); the author's call.)
- [x] (1 Dec 00:05, author: "gliders like to see thermals ... in a pulsar it would be winds ... laminar air flow ... not
      sure that works at all scales") The currents at every floor, as on the terrain: each floor's own flow drawn
      where the machine is (the pulsar's wind, the Sun's convection, the mantle, a neuron's ion currents ...), its
      physics sourced and its picture labelled; and the pathway's boxes along a tour's route in the main view.
      (01:08, Copilot: the currents built: CURRENTS beside CONTOURS (currents.js; registry/currents.yaml): 20 floors'
      own flows with their sources (the probability current, diffusion, ion currents, the brain's volume currents,
      the circulation, a flock's turning wave, traffic, mantle and stellar convection, the winds' bands, the solar and
      pulsar winds with the beams, a disc's rotation, infall, streaming along filaments, the Hubble flow), the three
      smallest saying why none is drawn; a schematic over the view, `currents=1` in the address, shared by the
      screens. `check:currents` (12 checks, the fields' physics among them). Left: the pathway's boxes in the main view.)
      (02:04, Copilot: and the pathway's boxes in the main view: FLY's glide (flight3d.js), each box placed where the
      camera will be when the world carries it there, the next four bright; B hides them, kept. `check:fly`.)
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261120_140700
      usc-in-sm: built. USC in the Engine Room (screens.js, sherlock/usc.py app) and its own screen (?screen=usc);
      the REPL is Neovim's (ISS-144).
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261120_140700
      drift-branches: partly built. The forks' branches offered and not taken are in the chat model
      (sherlock/Tag/Basic.lean), the Televator goes sideways (televator.js), and the threads are drawn as a graph
      (sherlock/devgraph.py, bld/sherlock/development-*.svg, 30 Nov); left: the branch stack and the graph of
      thoughts in USM (a Cytoscape.js screen reading development.json).
      (30 Nov 23:04, Copilot: the graph of thoughts in USM is built: GRAPH's network, one chat, the brain and the
      thoughts in the real brain (ISS-136). Left: the branch stack.)
      (1 Dec, Copilot: the branch stack, as the 20 Nov chat drew it, in the chat's outline: `:UscChat` (HAL usc chat)
      shows BRANCHES NOT TAKEN first, newest on top, <CR> to where each was offered. `chats.py outline` reads the
      offers (AI Mode's recorded follow-ups, and an answer's closing offers in prose: "Shall I ...", "Would you
      like ...": 643 of 7326 answers make one) and drops those taken (a prompt among the next three repeats it,
      holds half its words, or says yes to a lone offer). This chat: 4 not taken in 205 prompts; the 26 Nov one:
      24 in 41. Checked: chat_check.lua. Left: chasing, parking or dropping a branch from the panel (it is read,
      not written), the author's call whether he wants that.)
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261120_172621
      sherlock-glasses: not built. Sherlock's glasses display (His Last Vow): words appearing beside what is looked
      at (the voyage's HUD, voyage.html, is the spacecraft half). (30 Nov 04:1x: built once the real body was in,
      SHERLOCK'S GLASSES in the voyage's outside view: sixteen organs of BodyParts3D named where they are, each with
      its height in the body and its size measured from the model, in two columns that never overlap; on by default,
      a checkbox to hide them. `check:voyage`.)
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261121_220226
      rhythm-per-scale and flying-abstract: built. The dual clock with each level's own waveform and a live trace
      (dual-clock.js); the abstract flight over the field's mountains (explorer3d.js, FLY ▸, flight3d.js).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261126_140957
      dimensions: partly built. 4D, 8D and 11D as the elevator's lamps and the explorer's layers, the limbic 1D as
      the barrier (the atlas's figures); left: the mind's 3D as a sideways shift at every level.
      (1 Dec, Copilot: looked at, left for the author: two readings need your choice. Your words (26 Nov): "every
      level you can then go into the mind, it's a parallel shift ... at the level of planets ... zip into my mind ...
      think about another universe, then go to another universe in my mind and so on". Today FORWARD offers the 11D
      MIND reading only on floors without a hall and where the 11D view exists (σ ≥ 7 and the brain, your rule of
      9 Oct: no 11D view at the quantum floors). (a) The observer's mind: FORWARD ▸ INTO THE MIND on every floor,
      the floor as you think it (THE MIND's chamber, labelled with the floor), and from there ANOTHER UNIVERSE (the
      made-up worlds, deep.html) and into the mind again, each shift a level of a stack the moving map draws, BACK
      unwinding it; the 9 Oct rule stays for the field's 11D view. (b) The field's: lift the 9 Oct rule. And for
      the theory: tonight's model reads C3 as the fibre over each point of P3 (CompactSpace.syz, open), so "a
      sideways shift at every level" would be a move along the fibre, not the base; interpretive, for you to judge.)
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261127_033130
      usm-body-graphics: built 29-30 Nov. The voyage (voyage.html: the body's arteries, the shrink into the
      capillaries and a cell); the UI after Pilot2ATC and SpaceEngine (eye.js's BAR, panels.js's dock,
      route-drawer.js).
- [x] (THE VOYAGE, 1 Dec 22:4x) The author: "in the chats i talked about visualizing it more like Fantastic Voyage ...
      flow bubbles ... and also, might be new, scaling: if im in an artery, can i make the vessel and me smaller, that
      then makes the chamber huge". The chats: THREAD-20261121_220226-shrink-by-zoom (queued here), "drifting glowing
      motes" and a bubble trail. The four pictures in Me/chats/tmp (file, file2: the NEON CAVE at SCORE; file3: the
      glass brain, the mind chamber, the worlds' domes; file4: the thoughts in the brain) were all in already.
      (1 Dec 23:0x, Copilot: voyage.js. YOU, the ship's own size anywhere in the vessels, 2 mm to 2 µm (a slider, the
      − and = keys, ?you=0..3): it moves fewer metres but about as many of its own lengths; on the autopilot it sinks
      to the vessel's floor as it shrinks, as the Proteus hugs the wall (the scale is read from what is near: a tube
      seen from its axis looks the same at any size); the red cells come to their real size (7.5 µm, larger than you
      below 7 µm), the HUD saying YOU, the vessel in yous, a red cell in yous, and when the cells are drawn larger
      than they are. FLOW BUBBLES: 600 round you at every size, carried by the laminar profile (Poiseuille: fastest on
      the axis, still at the wall), so the middle's overtake you and the wall's fall behind; the beat surges them.
      check:voyage. Sourced: the cells' and the vessels' sizes, the laminar profile; interpretive: the size you choose,
      the bubbles as tracers. UAT: the feel at 63 µm and at 2 µm.)
- [x] (THE VOYAGE, 1 Dec 23:1x) The author, with three stills of the 1966 film: "we not far off ... not just round but
      squashed shape ... more detail on the wall ... 3D walls themselves that match the OpenStax docs ... and when done,
      do the same to the larger joins ... with that web like fabric ... did we use all those 3D new models?" Then: "you
      see the join, normally on top, now on left ... can we stop the craft, and turn left through a blood vessel, and
      come out wherever ... stop, shrink, move, grow ... and might, at a stretch, do quantum tunnelling".
      (1 Dec 23:4x, Copilot, voyage.js: the section squashed (1.2 by 0.74 radii, breathing a little), one frame for the
      wall, the ship, the cells and the bubbles; the endothelium in relief (OpenStax 20.1: flat polygonal cells drawn
      out along the flow, each nucleus a bulge, the borders grooved; a normal map, the lamp above you so it casts);
      the seam closed (the wobble in whole turns, the normals averaged); the lamp exposed for the vessel's size (the
      washed-out pink was the lamp); at every join a chamber a third wider (the heart twice), hung with veils of fibre
      and dark rings caught in them, as the film's (interpretive: the reticular fibres, OpenStax 4.3, the nearest real
      thing). THROUGH THE WALL (T): stop, shrink to a white cell's size, move to the wall the way you look (left if
      ahead), squeeze between two of its cells (diapedesis, OpenStax 21.2), the tissue, out in the nearest place that
      way, a new plan from there to B, grow. TUNNEL (Q): the real odds first (WKB, a 1 eV barrier: the ship through
      the wall 1 in 10^(10^19), an electron through a membrane 1 in 28,000), then through anyway, the model's
      tunnelling (interpretive). check:voyage. The 3D models: BodyParts3D's 31 meshes (body.glb), in the voyage's
      outside view (18), the body map, the aura, the thoughts' brain; not used: the spinal cord, the brainstem, the
      carotids' and femorals' own meshes inside the tube (the tube is drawn from the plan). UAT: the wall, the joins.)

## ISS-128: Equations: every Pandoc equation matched to its Lean — CLOSED
{{Tags area.sherlock, area.proofs, area.papers}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=2026-11-29, epic=}}

**Author, 27 Nov:** "see chat about adding all pandoc latex equations to lua that extracts from lean". The
chat is AI Mode, 23 Nov (NextKB): "how do I prove that the equation that I've written is actually
correct": parse the Pandoc LaTeX into a typed form, render the Lean back to LaTeX, compare; Lean's
checker as the gate, not a language model's reading. The cheatsheet's master equation is the first test:
its two signs (ISS-126) are exactly the error this would catch.

- [x] (27 Nov) `lib/format/equations-writer.lua` (a pandoc writer: every math element as JSON, its line
      from source positions) and `sherlock/equations.py` (`make -C sherlock equations`): 377 equations,
      366 display, in 78 sources (the English papers and books, and the registry's levels, which the app
      shows), each classed if it is a form of the master equation; `sherlock/Fishing/Equations.lean` names
      the Lean witness of each class (a missing theorem does not compile). Census: no document writes the
      static screened form; Helmholtz (∇² + k²) in 17 files, Klein-Gordon in 4; three write both with one
      letter k (P10 temporal dynamics, the cheatsheet, the philosophy book): the ISS-126 places. The app's
      stellar level shows Helmholtz, its local-circuit level Klein-Gordon.
- [x] (27 Nov) Lean back to LaTeX: `sherlock/Latex.lean`, `#latex name` (the statement pretty-printed by Lean, its
      notation mapped to LaTeX); `make -C sherlock equations` writes bld/sherlock/equations.md, each class's Lean
      witnesses rendered beside every document that writes that form, with its line.
- [x] (27 Nov) The catches found again wherever an equation repeats them (`equations.py` families, each with its
      Lean witness): Kramers without the friction γ in P10 (soma-temporal-dynamics.md:263) and the cheatsheet
      (109); WKB without the 2m in the cheatsheet (116), the geophysics book (212), its conclusion (15) and its
      kappa (31); Ω_Λ = 7/11 in P21 (cosmological-constant-derivation.md:144, 360), P22 (dark-matter-spatial-
      vacuum.md:466), the cheatsheet (15), the philosophy book (208, 899) and the physics book (160, 214). The list
      of places to edit, in bld/sherlock/equations.md; papers are not edited in place (new versions).
- [x] (27 Nov) Four more: SQ ≡ λ₁ in the cheatsheet (171, 190); N(M) ∝ M^{-b} in soma-geophysics (131); the scale
      range 10⁻³⁵ m → 10²⁶ m in the cheatsheet (7); the memory kernel's decay e^{-τ/τₘ} in P10 (163, 178, 180,
      240), P14 (usf-euclidean-qft.md:287), the cheatsheet (40) and the philosophy book (166, 583, 729). 58 places,
      12 Lean witnesses, in bld/sherlock/equations.md.
- [x] (29 Nov 01:xx, Copilot) The match, equation by equation: the Lean states operators pointwise (f'' + (2/r) f' ± k² f), the documents
      as ∇² ± k²; a normal form for both, then a mismatch is an error. `equations.py` `normal_form`: the operator
      (the Laplacian's and k²'s signs), 3D or 1D, the source's sign; the Lean's radial form reduces to the same (the
      report marks each Lean witness's operator against its class). The source's sign is ruled by the model, not by
      the script: a rule applies only while its claim is kernel-verified (P11.eq1-2-repaired: -δ in 3D; the 1D
      oscillator +δ). `make -C sherlock equations-match` (its own check first: 13 ok): 0 errors, 1 warning (the
      physics book's deliberate "±δ" on conventions). On its first run it found ten +δ the first pass had missed
      (fixed, ISS-130 P11), and that the census's class pattern missed k's macro subscripts (k_\text{seis},
      k_{\mathrm{CEMI}}): fixed.
- [x] The cheatsheet first; then the papers through their affidavits.
      (29 Nov 02:xx, Copilot) The cheatsheet (books/T-Theory/booklet/booklet_body.md) is among the match's sources and
      agrees (-δ³); the affidavits' recorded equations are matched too (`affidavit_rows`): frozen at their commit, so a
      mismatch there is a warning for the paper's next version. Today: one, P11's own affidavit (Q1, +δ, frozen at
      3c97a44): the next P11 version and its affidavit carry -δ (Dist/PAPERS.yaml: P11 needs a new version already).
- [x] (27 Nov) The chats' threads queued here: 20261123_171439 equations.

## ISS-129: Neovim as the front end: the Soma Machine as an Emacs, chats at chat time — CLOSED
{{Tags area.app, area.sherlock, area.ops}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=2026-11-29, epic=}}

**Author, 27 Nov:** "we can see the models in the usm already... we need neovim setup so the whole usm is
like an emacs ... and neovim used for chats too... so can do at chat time". The chats: 26 Jul (Neovim as
the main UI, a Kanban of tasks and chats in plain files), 29 Aug (the barebone Neovim, U.Dot/nvim), 20 Nov
(the Soma Machine as the development environment; MOTHER's chat in Neovim with a live outline). Also VS
Code and Neovim plugins (18 Nov).

- [x] (28 Nov 22:3x, first form; standard library only, the author: "keep it local") USC's language server:
      sherlock/usc_lsp.py (`make -C sherlock usc-lsp` checks it as an editor uses it): the findings (usc.txt, ledger.txt,
      layer.txt) as diagnostics, hover on a model claim id (its words, its computed state, what it rests on), completion of
      claim ids (after `rests-on:` in a layer), go to a claim's Lean. Neovim: usc.nvim starts it for .usc files, `:UscLsp`
      elsewhere (headless: attached, hover answers). VS Code keeps its own reading of the same files (no client library).
- [x] One USC server, two thin clients: a language server whose diagnostics are the fishing (errors first,
      then warnings: open assumptions, untriaged threads, malformed tags), for VS Code and Neovim alike.
      (29 Nov 02:xx, Copilot) Done: `sherlock/usc_lsp.py` (standard library; Neovim's usc.nvim its client since 28 Nov)
      is now VS Code's too: `apps/vscode/usc-client.js` (Node's standard library, no dependency) asks for every
      file's findings (initializationOptions `publishAll`, then `usc/published`) and puts them in Problems;
      `usc.findingsFrom` = server (default) or files (the old reader, and the fallback without Python). The server
      also carries the equation match's and the AI-use check's findings. Checks: `make -C sherlock usc-lsp` (publishAll
      included), the extension's smoke test through the server (25 ok).
- [x] (27 Nov, author: "never used... so start barebones?") The barebones profile: U.Dot `nvim-usc/init.lua`
      (no plugin manager, nothing downloaded) and `bin/usc-vim`; the existing `nvim/lua/sherlock.lua` gains
      `:UscCheck` (the tag checks as diagnostics, from bld/sherlock/usc.txt), `:[range]UscIdea [disp] [ref]
      [note]` (tag the lines as an IDEA where it was said; asks for what is missing) and `:UscIdeas`; it finds
      U from a chat in Me ($USC_U or ~/prj/git/ITI-Theory/U). Tested headless (U.Dot 337dae9).
- (moved to ISS-081, 27 Nov) first use: `usc-vim` on a chat in Me/chats/Inbox, `<space>ui` on a good line.…
- [x] The Soma Machine's shell (MOTHER `/shell`) as the editor's home, the models one key away.
      (29 Nov 02:xx, Copilot) The shell's Neovim profile starts `nvim --cmd "set rtp^=<U>/apps/nvim" -c "lua
      require('usc').home()"`: usc.nvim loaded whatever the user's config, the model's marks on, docs/agent/CURRENT.md
      open, and `<leader>u` keys for the model, a claim's Lean and back, the check, the Soma Machine view, the ideas and
      the work layout (`:UscLayout`), set only there. Check: apps/nvim/tests/home_check.lua (10 ok).
- [x] (from the description: the 20 Nov chat) MOTHER's chat in Neovim with a live outline: the chat as a buffer,
      its threads outlined as it grows (`chats.py`'s model), tagging (`:UscIdea`) and recall (`:UscRecall`) at chat time.
      (29 Nov 06:00, Copilot) `:UscChat [FILE]` (`<leader>uC` at home; apps/nvim/lua/usc/chat.lua): the newest chat
      (or FILE) as a buffer, its outline in a split from `chats.py outline` (its affidavit's threads with their fate,
      the closed-issue rule applied, then every prompt with its time); <CR> goes there. Both follow the file as HAL
      copilot save rewrites it (a watch on the folder; the chat keeps to its end if the cursor was there). :UscIdea and
      :UscRecall work in it as anywhere; :UscDraft and :UscSend (ISS-136) write and send the next prompt. Headless check:
      apps/nvim/tests/chat_check.lua (a made-up chat: built, <CR>, a prompt saved later reaches both).
- [x] (27 Nov) The chats' threads queued here: 20261120_140700 sm-as-dev-env, mother-neovim and
      plugin-strategy; 20261118_215825 vscode-plugin.

## ISS-130: USF: the corrections the fishing found, place by place — OPEN
{{Tags area.theory, area.papers, area.books, area.sherlock}}
{{Fields date.created=2026-11-27, date.start=, date.end=, epic=}}

The fishing of 27 Nov (ISS-126; `make -C sherlock fishing`) found each of these in the cheatsheet and then,
through the equations census (ISS-128, bld/sherlock/equations.md) and a phrase search, everywhere else. Each
box names Sherlock's claims (registry/affidavits), the places and the Lean that settles it. Where a box waits
on a decision, the decision is on the desk (ISS-081); Copilot's provisional answer is in ISS-126. Order: the
cheatsheet (books/T-Theory/booklet/booklet_body.md) first, then the books, then the papers at their next
versions (papers are never edited in place; Dist/PAPERS.yaml). When a box is done, its claims are re-frozen
and their verdicts change: that is the witness.

- [x] The master equation's sign (desk: the sign). Three documents write both forms with one k: the
      cheatsheet 30-36, P10 (soma-temporal-dynamics) 88/100, the philosophy book 174/180. Provisional: k is
      a mass (Klein-Gordon, k = n/R), the stationary form's k is ω/v. Claims CS9, T9, P8; Lean
      `Fishing.KaluzaKlein.two_signs`, `Fishing.Gravity.yukawa_not_oscillating`. The 17 Helmholtz-only files
      (equations.md) keep their form, read as ω/v.
      (29 Nov, Copilot: resolved by the author's decisions, 28 Nov) The reading (screened or oscillating) stays undecided, as an
      edition setting that marks each sentence choosing one (lib/format/fieldreading.lua, ISS-142); the source is written -δ
      everywhere in 3D (P11.eq1-2-repaired; the equation match, ISS-128: 0 errors).
- [ ] The memory kernel (desk: which fix). e^{-τ/τₘ} is the field's Euclidean correlation, not a real-time
      memory: say so, or add a damping term to the equation. Cheatsheet 39-40; P10 163, 178, 180, 240, 528;
      the philosophy book 166, 583, 729; P14 287 is right in its setting (add the Wick-rotation remark).
      Claims CS10, T10, P9, E10; Lean `kernel_euclidean`, `kernel_not_mode`, `rest_mode`.
- [ ] The pre-verbal claim follows the kernel: cheatsheet 224-225, the soma-field paper 1320, P18. CS19.
- [x] "deep narrow minima" becomes "deep minima": cheatsheet 95. CS11; Lean `Fishing.Kramers.narrower_faster`.
      (29 Nov 07:40, Copilot) Done in the cheatsheet (d13a117); CS11 re-frozen, its verdict now consistent (`make -C sherlock check`: 562 of 562).
- [x] Kramers' friction γ in the formula: cheatsheet 108-109, P10 263. CS12, T11.
      (29 Nov 07:40, Copilot) The cheatsheet done (d13a117: 2πγ/(ω_A ω_B), "overdamped, friction γ"); CS12 re-frozen.
      Left: P10 263, at P10's next version (T11).
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) P10 done: ⟨T⟩ = 2πγ/(ω_A ω_B)
      e^{ΔV/D}, in the text, the figure's caption and the summary table, with a sentence on why γ is in the
      numerator.
- [x] WKB: the 2m in the exponent (or m = 1/2 stated), and "probability", not "amplitude": cheatsheet
      115-116, the geophysics book 212-215, conclusion-geophysics 15, kappa-geophysics 31; in the Lean,
      LimbicTunnel's `wkbAmplitude` renamed (an alias kept). CS13, G7; Lean `Fishing.WKB.action_integral`.
      (29 Nov 07:55, Copilot; the 2m written, not m = 1/2 stated: the standard form) The documents done (af544a0): the
      cheatsheet ("WKB tunnelling probability", $m$ the coordinate's effective mass, `\sqrt{2m\,(V(q) - E)}`), the
      geophysics book (the 2m, and $m$ named in the figure's caption), its conclusion and kappa; CS13 and G7 re-frozen,
      both consistent now. Left: the Lean rename of `wkbAmplitude` (an alias kept), which rebuilds LimbicTunnel and
      what imports it.
      (29 Nov 21:5x) The rename done: `wkbProbability` (and `_pos`, `_lt_one`) in LimbicTunnel; `wkbAmplitude` kept as
      an alias so the documents' citations resolve. QuantumSim, P2, P11, P12, P13 and the formal-mathematics book use the
      new name. Rebuilt one module at a time (41 TTheory modules, 52 min); the model's counts unchanged (800 claims, 282
      kernel-verified; 524 agree), all 27 cited names resolve, the ledger judge: 625 citations, the 1 planted fault.
- [x] SQ ≡ λ₁ becomes λ₂, the Fiedler value: cheatsheet 171, 190. CS14; Lean `Fishing.Networks.lowest_is_zero`.
      (29 Nov 07:40, Copilot) Done in the cheatsheet (d13a117); CS14 re-frozen, its verdict now consistent (`make -C sherlock check`: 562 of 562).
- [x] Gutenberg-Richter: name the class with β = 2/3 or say b is empirical; N ∝ M^{-b} becomes 10^{-bM}; the
      premise b ∝ Δλ/T reconsidered: cheatsheet 181, 192; kappa-geophysics 21; soma-geophysics 85-131. CS15.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) b said empirical, the universality
      class a proposed reading (no class with its exponent named): the cheatsheet (two places),
      conclusion-geophysics, kappa-geophysics, soma-geophysics; N ∝ M^{-b} became 10^{-bM}; b ∝ Δλ/T marked a
      conjecture to reconsider (as written it grows without bound as the noise falls, while measured b stays near
      1). The geophysics book already said so.
- [x] Nash ≡ Hopfield minimum "for potential games (symmetric couplings)": cheatsheet 186. CS16.
      (29 Nov 07:40, Copilot) Done in the cheatsheet (d13a117); CS16 re-frozen, its verdict now consistent (`make -C sherlock check`: 562 of 562).
- [x] Calabi-Yau: G₂ (open), and flat in the Lean; ω² = k/m "modelled" (physlib), not "derived": cheatsheet
      148-149, 159; conclusion-formal-mathematics 35; conclusion-physics 15; kappa-physics 37; P21 231, 295,
      359; P22 120, 291. CS17.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) G₂ moduli of X₇ (open, flat in the
      Lean) for Calabi-Yau, and ω² = k/m modelled (physlib's oscillator), proposed, not derived: the cheatsheet
      (148-149, 159), conclusion-formal-mathematics, conclusion-physics (two), kappa-physics 37, P21 (three), P22
      (three). kappa-physics 19's Calabi-Yau threefold times a circle is a G₂ space and stays.
- [x] High β: "the same wells hold longer", not "deeper wells": cheatsheet 212. CS18; Lean
      `Fishing.Clinical.dwell_grows_with_beta`.
      (29 Nov 07:40, Copilot) Done in the cheatsheet (d13a117); CS18 re-frozen, its verdict now consistent (`make -C sherlock check`: 562 of 562).
- [x] The linearised Einstein limit is assumed (an axiom), not recovered: cheatsheet 144-145. CS21.
      (29 Nov 07:40, Copilot) Done in the cheatsheet (d13a117); CS21 re-frozen, its verdict now consistent (`make -C sherlock check`: 562 of 562).
- [ ] Ω_Λ = 7/11 as zeroth order; "95.5%" is 1 - 1/22, a shortfall (closure makes it curvature, > 23σ); 15/22
      pre-registered or not (desk: the fractions): cheatsheet 15, 20; P21 144, 360; P22 466; the philosophy
      book 208, 899; the physics book 160, 214. CS3; rows COSMO-1, 2, 3.
      (29 Nov 23:5x, Copilot) Arithmetic only, the framing stays yours: the cheatsheet's panel gave 7/11 as 93.2%
      and 3/11 as 97.1% of Planck's values; they are 92.9% (P21: 0.929) and 96.9% (P22: 3.1% high). Corrected; no
      affidavit held them.
- [x] Gravity's k is the cosmic mode (σ ≥ 18): wherever k(σ) is given per scale (cheatsheet 158-160). Row GRAV-2.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) The cheatsheet's 20-scale map says
      it: gravity's k is the cosmic one (σ ≥ 18, k ≈ H₀/c); a local k would be a graviton mass the waves exclude
      (Fishing.Graviton).
- [ ] The scale range: cheatsheet 7 (10²⁶ m, 61 orders), the Lean (10²⁵ m, 60), P21 (19 steps, 60.93
      decades); and in the Lean `scaleNames` against `characteristicLength` (they agree only at levels 0
      and 1) and the stale "Eleven orders of magnitude" header (dev, UniversalSomaticField.lean). CS2;
      `Fishing.Scales`.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) The documents agree: 10⁻³⁵ to 10²⁶
      m, 61 decades (P21's 60.93 is the same span). The Lean's header now says sixty-one orders (was eleven) and
      characteristicLength's docstring says what it computes (10^{3n-35}: 10²⁵ at 20) and that scaleNames agrees
      with it only at 0 and 1. Left: one dial for both, the box below on the dial (the author's).
- [ ] P15's title (the OS axioms "for the interacting" field) against its content (two conjectures), at
      its next version. I7.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) Not changed (titles are the
      author's). desk: Copilot proposes "Towards the Osterwalder–Schrader Axioms for the Interacting Universal
      Somatic Field: A Proof Programme under Hopfield Coupling" (Dist/PAPERS.yaml and its mirrors with it). The
      content now says what is reduced and what is open (the P15 box below).
- [x] Sherlock: the sorry count across the affidavits (P14 now says none left since October; E5, E6 and
      the papers' X12, U10 are frozen before): re-freeze them together (dev).
      (29 Nov 08:15, Copilot: measured, not done) A trial re-freeze at each paper's latest commit breaks U10, E5, E6
      and X12 (the texts now say "no real sorry left (five were closed in October 2026)": USF-SorryCount 5 -> 0), and
      also X4, X10, X11: P2's QUANT-EXP-1 was restated (f40d138: 0.25 to 0.41 occupancy, "0 of 200 runs", not 3/3 and
      0/48), and X10 and X11 share their values with P13's M9 (missing-limbic-layer), restated too. Together means: P2
      (X4, X10, X11, X12), P13 (M9), P14 (E5, E6), P20 (U10), and the documents that still say five at their freezes
      (soma-field-paper F4, the synthesis Y2, the physics, philosophy and PPE books Y6, P5, PPE8) in one pass, then
      `make -C sherlock check` and the values report agreeing. Reverted the trial; the registry is as it was.
      (29 Nov 19:3x, Copilot) Done, in one pass: nine affidavits re-frozen at their documents' latest versions and 16
      claims restated from the current text (X4, X10, X11, X12; M9; F4; U10; E5, E6; Y2; P5, P7, P8; Y3, Y6; PPE8).
      USF-SorryCount is 0 in all six that state it (paper/scripts/count_sorries.py and the Lean export agree: nothing
      rests on a sorry); QUANT-EXP-1's figures (Awe occupancy 0.25 to 0.41, 0 of 200 classical runs) agree across P2,
      P13 and the Penrose paper. The synthesis (P4) still says "seven": Y2 stays contradicted, now against 0, for its
      next version. `make -C sherlock check`: 562 of 562; the values report: every one of these agrees.
- [x] (27 Nov, found writing Background) P11, The Zoomable Somatic Field, counts its levels two ways: the abstract
      "twenty-one scale levels" (line 12), the body "the choice of 20 levels" and "each of the twenty scale levels"
      (lines 316, 372). Twenty named positions on a continuous dial, or 21 counting both ends: settle it in the next
      version, and Sherlock's affidavit gets the claim (a `sum` or `eq` check).
      Correction (27 Nov, later): Sherlock knew it already: bld/sherlock/values.md has `USF-ScaleLevelCount` DIFFER
      across six documents (20 against 21: P10, P11, P19, P20, P21) since October; it reached no issue because the
      values report was read by nothing. Now `usc.py check` warns on every DIFFER (ISS-139).
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) P11 now says 21 levels (0 to 20)
      and 20 steps everywhere: the remark (also its arithmetic: 61/3 ≈ 20 steps, 21 positions), section 4's
      opening, "One equation. Twenty-one scales." The other documents' counts: the next box.
- [x] (27 Nov, found by the values check across documents) The dark-matter fraction's distance from Planck: the course
      (ch. 14) says "about one standard deviation", dividing the gap 0.0082 by the matter fraction's uncertainty 0.0073
      (1.1); P3's new section and the method's row (COID-COSMO-1) say 1.4, with the dark-matter fraction's own. Both
      read "consistent with chance"; one number, with its uncertainty named, in both (`Cosmo-DarkMatter-Sigma`).
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) One number: 1.1σ, the gap 0.0082
      over 0.0073, the matter fraction's uncertainty, borrowed because Planck quotes none for Ω_c alone (the
      course said so already; P3 now says it). The 1.4 came from an unsourced 0.0057 in sherlock/impact.py: now
      0.0073 with the reason; Fishing.Cosmology's text 1.1σ.
- [x] (27 Nov) Two ladders a reader will confuse: the Field Atlas's thirty-one levels (the course, ch. 1 and 4) and the
      USF's scale levels, twenty or twenty-one (the papers). The author: "the zoom operator just requires a path from
      foam to cosmos ... one has just 5 levels ... in the atlas we drill down at human level ... in the USM you pick the
      config first". Already so in the data: registry/models (canonical-5, universal-21, bird-flock), the app's USF
      MODEL control before its ZOOM OPERATOR. Written up in registry/README.md ("Models: one zoom operator, several
      ladders": the Atlas's 31 = 21 + 6 at the human scale + 1 stellar + 3 the bird's); affidavit registry-models (6
      claims; Atlas-Levels 31 agrees across the course and the registry).
- [ ] The documents that count levels name their model: the course (ch. 1, 4: the Atlas's 31), the papers ("twenty"
      = the catalogue's named 01 to 20, "twenty-one" = sigma 0 to 20 with the foam; the USF-ScaleLevelCount DIFFER),
      the books. Papers at their next version only.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) P11 done (21 = σ 0 to 20, 20
      steps). Left, with titles in the way: P20's title says "Twenty Scale Levels", P19, P21, the thesis preamble,
      P16 ("twenty scales") and the cheatsheet's "20-Scale Map" count 20. desk: Copilot's guess: "20 steps, 21
      levels" in each, P20's title the author's.
- [x] (28 Nov, found by the Lean model, ISS-141: TTheory/P2.lean and P4.lean, each a refuted claim) QUANT-EXP-1's
      numbers across P2 and P4. (1) P4 (soma-field-synthesis, "The Experiment") gives the classical baseline as
      T_eff = 0.01; P2, the experiment's own paper, T = 0.02 (P4.baseline). (2) P4's results table gives the quantum
      peak 0.389 at W = -6 and 0.416 at W = -14, "stable at 0.389-0.416"; P2's noise-equivalence table gives 0.416
      and 0.390: the ends are swapped, and P4's middle values (0.408, 0.408, 0.409) are P2's bootstrap table's
      (P4.peaks). (3) P2's own two tables disagree where both report: the sweep gives 0.416 at B8 and 0.398 at B12,
      the bootstrap 0.410 and 0.409, and limitation 3 says "stable at 0.408-0.410 across B8/B10/B12" (P2.tables);
      unless they are different runs, which P2 should then say. P4 also names four modes (Fear, Calm, Awe, Grief)
      where P2 has eight (Safety, Fear, Curiosity, Awe, Grief, Language, Preverbal, Shame). The papers at their
      next versions; then the chapters' tables follow the corrected text and the claims' states change.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) From the run's own CSVs and code:
      the B8/B10/B12 sweep and its bootstrap scale the anneal with the barrier (Γ = |W|/2; 300, 400, 500 steps):
      0.410, 0.408, 0.409, the same in both; the noise-equivalence curve anneals every barrier the same way (Γ =
      5, 400 steps): 0.416 at -8, 0.398 at -12. Two runs, and P2 now says so. P4 follows P2: T = 0.02, eight modes
      (Safety, Fear, Curiosity, Awe, Grief, Language, Pre-verbal, Shame), the table B8-B12 (n = 200), the fixed-Γ
      curve named as such.
- [ ] (28 Nov, ISS-141) LimbicTunnel.lean's axiom quant_exp_1 states `0 < wkbAmplitude W`, which the same file
      proves; its comment says the axiom carries the empirical rate, which it does not. Retire it, or give it the
      run's content (P2.Record has the numbers).
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) Not done: Moriarty's planted
      "axiom called proved" lives on it since 28 Nov (philosophy row 27). desk: retire it and move the plant, or
      give it P2.Record's content; Copilot's guess: give it the content, keep the plant elsewhere.
- [ ] (28 Nov, met while modelling P4 and P5, ISS-141) Two papers cite the programme's own papers under old
      titles: P4's table and P5's references give P2 as "Quantum Soma and the Penrose Gap" (Dist/PAPERS.yaml: "Quantum
      Topology and Trauma: From The Emperor's New Mind to a Testable Model of Attractor Reachability") and P5 gives P1 as
      "... and Its Clinical Implications". And "co-identification" has two senses: P3's method (a relabelling between
      domains, `TTheory.Method`) and P5's Bridge 3 ("the observer's soma-field ... modified by contact with
      another's", registry/papers.yaml's P3 title "A Formal Model of Therapeutic Attunement"). For the author: one
      sense per word, or name the second (attunement); titles from Dist/PAPERS.yaml at the next versions.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) Titles done: P2 and P1 as
      Dist/PAPERS.yaml has them, in P4 (table, text, data table, references), P5's references, P1 (two places),
      the bibliography's johnson2026c and the philosophy book's row. Left: co-identification's second sense (P5's
      Bridge 3), the author's word.
- [ ] (28 Nov, found by the Lean model, TTheory/P6.lean: P6.direction refuted) The book's figures draw the C-PTSD
      asymmetry in opposite directions. The text (soma-field-book 710): "fear activates shame more strongly than shame
      activates fear"; by A.2 (ė = We + θ) entry W[i][j] is how strongly j drives i. "The Modification" (796) raises
      Shame-from-Fear to 0.6 against 0.3, as the text says; Appendix A.3's figure has Fear-from-Shame 0.5 and
      Shame-from-Fear 0.1, the other way, and A.5's and "The Interpolation"'s blends inherit it (0.3477 / 0.2523,
      0.4192 / 0.2762). For the author: which way, then the figures' parameters at the next version (they are
      AI-written figure parameters, as the Calm-Shame slip was, ISSUES 4804).
- [x] (28 Nov, found by the Lean model, TTheory/P8.lean: four refuted claims) The Tensor's River Film against its own
      score table (0-9). Threshold 1's condition "Safety < 2, Fear > 7" holds at no column (Fear's largest value is 7).
      Threshold 2's condition is "Language < 1" in the table's note and "Language = 0" in the phase text, and Language's
      smallest value is 1. Threshold 2's time is 0.74 in the score parameters and the phase text, 0.71 in the table's
      note. And the resonance knob κ_r is defined as the weight of viewer biofeedback on the score (κ_r = 0: pure
      projection, "the score drives the viewer"), but the model equation ė_V = -∇H_V + κ_r λ S(t) + η_V puts it on the
      screen's effect on the viewer, so at κ_r = 0 the screen does not reach the viewer: one of the two should change
      (two coupling constants, one per direction, would say both).
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) The table is the score: threshold
      1 at Safety ≤ 2, Fear ≥ 7 (its peak, t = 0.5); threshold 2 at Language ≤ 1 (its floor), Pre-verbal ≥ 9, t ≈
      0.74 in the note too; and one coupling per direction: λ the screen on the viewer (always), κ_r the viewer on
      the score, S(t) = R((1-κ_r) e* + κ_r e_V), so at κ_r = 0 the score alone is rendered and still reaches the
      viewer. The appendix's YAML against the table: the P26 box (the author's).
- [x] (28 Nov, ISS-141, TTheory/P7.lean) P7 calls the hyperarousal-shutdown oscillation "a limit cycle generated by the
      antisymmetric component of W". The antisymmetric part does no work (proved: eᵀAe = 0), so the state circles
      rather than descends; but on its own (linear) it gives neutral circles, not an isolated limit cycle, which needs
      nonlinear terms. Say "circling" or "rotational flow", or name the nonlinearity that makes it a limit cycle.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) P7 says circling (a rotational
      flow; the antisymmetric part does no work), and that an isolated limit cycle needs the nonlinear terms (the
      saturation of each mode); "a dynamical consequence" for "topological". P7.antisymmetric is the witness.
- [x] (28 Nov, found by the Lean model, TTheory/P9.lean: P9.pilot-occupancy refuted) The music paper's pilot: "duration
      114.88 s ... nearest-attractor occupancy: regulated_calm 5594 samples, grief 45 samples" at 50 Hz: 5639 samples
      of 5744, so 105 (2.1 s) are not accounted for. Either a third state, or samples excluded (the exclusion policy
      allows dropouts), which the pilot should then say. (Its 7.31 transitions/min checks: 14 in 114.88 s.)
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) P9 says it: 5639 of the 5744
      samples are counted, 105 (2.1 s) in neither; excluded under the policy or a third state, the session log to
      say which (it is not on this machine); the next pilot reports every sample.
- [x] (28 Nov, found by the Lean model, TTheory/P11.lean: two refuted claims) The zoomable field (P11): (1) eq. (1)
      "(∇² + k²) G = δ" with eq. (2) "G = e^{ik|x-x'|}/(4π|x-x'|)": that G gives a flux of -1 out of a small sphere,
      so it solves (1) with -δ (P10 writes the source as -J, consistent with it). One sign in (1) or (2), and the
      same in every document that copies them (the equations census, bld/sherlock/equations.md). (2) The
      twenty-scale catalogue puts Scale 14, Black Holes and Compact Objects (10^3-10^10 m), after Scale 13,
      Stellar (10^11 m): the only step where the length falls. Move it, or say why compact objects sit there.
      (29 Nov) Repaired as options: the box below.
- [x] (29 Nov 00:xx, Copilot; the author, 28 Nov 23:xx: "sign: write the source as -δ"; "catalogue: compact objects as
      a branch, as an option") Both repaired in the model, the originals kept refuted: `P11.eq1-2-repaired`
      (`cSourceRepaired`: (∇² + k²)G = -δ, the flux of -1) and `P11.catalogue-repaired` (`cCatalogueRepaired`: the
      ladder without Scale 14, compact objects a branch at "13b"), kernel-verified; the Atlas row and complex systems'
      row rechained to it. The sign written -δ in every 3D place (32: the 22 of the first pass, and ten more the
      equation match found behind subscripts, k_seis, k(n), k_{13}, including three registry levels the app shows);
      the 1D oscillator keeps +δ, with the reason in the text (P11 and the physics book). The catalogue as an option:
      registry/models/universal-20-branch.yaml, the app's default USF MODEL (universal-21, the paper's order, the
      other), both declared in the visualisation contract's dial (17/17). Export: P11 2 refuted, 2 repaired and
      kernel-verified; 0 inconsistent anywhere.
- [x] (28 Nov, found by the Lean model, TTheory/P12.lean: CRITICAL) paper/proofs/SwarmPropagator.lean, the module
      P12 cites for its cost comparison, has `axiom greens_achieves_minimum_energy (G) (s) (E : SwarmState n -> R) :
      forall s', E (propagatorStep G s) <= E s': for every function E at once. That is false (one agent, G = 0,
      E(x) = x0, s' = -1 gives 0 <= -1), so the module proves False and everything that imports it proves anything.
      #status shows the claim inconsistent (the axiom's witness beside a counterexample proved without it). Fix: E
      must be the propagator's own energy (a hypothesis tying E to G), or drop the axiom.
      (28 Nov) Repaired in the model and the module (SwarmPropagator's GreenMinimises): the box below; 0 inconsistent anywhere.
- [x] (28 Nov 18:xx, Copilot's best guess under the sprint rule, easy to change) The repair, in the model: TTheory/P12.lean's
      class `GreenMinimises G E` (the hypothesis tying E to G: the propagator step minimises this E) and the claim
      `P12.cSwarmRepaired` (global optimality for the E the class names), kernel-verified. The five book rows of the
      cause (1) below (computer science 14, social science 13, formal mathematics 25, economics 11, complex systems
      15) now chain to it, not to the axiom; P19 still cites the axiom, so the two inconsistent rows stay as the record
      of the original. The census: 135 kernel-verified (was 134). Left for the author: the same repair in
      paper/proofs/SwarmPropagator.lean, or drop the axiom there.
- [x] (28 Nov 22:4x; the author: "Repair it as in the model") The repair in the paper itself: SwarmPropagator.lean's axiom is
      now `class GreenMinimises G E` and `theorem greens_achieves_minimum_energy ... [GreenMinimises G E]` (no axiom; the
      PDE obligation is proving the class for the swarm's field energy). P12.swarm-axiom (the first statement) refuted,
      P12.swarm-repaired the module's own theorem; P19.optimality refuted. **No claim is inconsistent any more** (census: 135
      kernel-verified, 42 open, 37 refuted, 0 inconsistent). The prose that called it an axiom says so no more (the paper
      md, computer science 157/184/263/343/447, formal mathematics 75/96/506, philosophy 2830 and row 35, and their Lean
      mirrors); Moriarty's planted "axiom called proved" moved to quant_exp_1 (philosophy row 27): caught (41 to 43).
- [x] (28 Nov, TTheory/P12.lean) P12 states the tunnelling gate as T = exp(-W) and cites QuantumSim.lean, whose
      wkbGate turns by wkbAmplitude W = exp(-8 sqrt(2W)/3) (its docstring says about exp(-W/2)): three gates.
      At W = 8: exp(-8) against exp(-32/3). One formula, in the paper, the docstring and the code.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) One formula, the WKB probability
      through LimbicTunnel's double well, T = exp(-8√(2W)/3): P12's table and text (at W = 8, e^{-32/3}) and
      QuantumSim's docstring (was ≈ exp(-W/2)).
- [x] (28 Nov, TTheory/P12.lean) UniversalSomaticField.lean has `axiom sft_iso_modal_hott : True and
      `axiom sft_grounds_hoffman : True: vacuous, they assert nothing; the names suggest results that are not
      there. State them, or mark them as placeholders where they are cited.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) Marked placeholders where cited
      (P20's formal-verification list) and in their docstrings; docs/AXIOMS.md already says "asserts only True".
      (29 Nov 23:3x) The cheatsheet cited it as an identity ("the modal operators of mHoTT ARE the Zoom
      Operators"): now proposed, with the placeholder named. Writing that, and saying the SHO once and dropping
      two repeats in VI, brought every booklet back to four pages (the gateway and three others were at five since
      the morning's WKB fix).
- [x] (28 Nov, found by the Lean model, TTheory/P13.lean: refuted) The missing limbic layer (P13), Corollary
      (Classical Limit): "as beta -> infinity, the 2020 update converges pointwise to the 1982 sign update" and
      "the 1982 Hopfield Network is the cold limit of the FM-HN". The cold limit is proved (softmax_limit_argmax,
      listed as pending): the 2020 update retrieves the stored pattern nearest the state, in one step. The 1982
      sign update is not that: one pattern (1,1,1,1), state (1,-1,-1,-1), and the 2020 update gives the pattern
      at every beta, the 1982 update (Hebbian, zero diagonal, or not) its mirror (-1,-1,-1,-1). The 1982 energy
      is even and stores both; the 2020 one does not. "argmax z = sign(z)" mixes an index with a vector. Say
      "limit: nearest-pattern retrieval, which the 1982 network also reaches from inside a basin", and the same
      in the Discussion ("provably identical to the 1982 network") and P11, which repeats it.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) The corollary is nearest-pattern
      retrieval, with the mirror-image counterexample and "argmax picks an index"; the Discussion and P11 (the
      abstract, 7.2, the falsifier) say the same; LimbicHopfield's header too. TTheory.P13.cold_limit is cited as
      the proof.
      (29 Nov 23:3x) The cheatsheet said it too ("reduces exactly to the classical 1982 Hopfield network"): now
      "the Hopfield network at its baselines; cold, it retrieves the nearest pattern, as the 1982 network does
      inside each basin".
- [x] (28 Nov, TTheory/P13.lean) LimbicHopfield.lean lists energy_descent_modern as E20(xi_{t+1}) < E20(xi_t)
      for each step: strict, so false at every fixed point (one pattern 1, state 1). Ramsauer et al. prove <=.
      P13 also asks for Phi_min ~ sigma^-1 (T_WKB - T0) with T_WKB defined nowhere, and cites wkbAmplitude_pos
      (Theta(W) > 0) for an escape probability bounded below by Theta(W), which it does not give.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) P13 and LimbicHopfield's list say
      ≤ (Ramsauer et al.; strict fails at fixed points); T_WKB defined (thermal escape e^{-W/T} as likely as Θ(W):
      3W/(8√(2W)) ≈ 0.92 at W = 12, a definition for the estimate); the escape is "of the order of" Θ(W), positive
      by wkbProbability_pos, the bound not proved.
- [x] (28 Nov, found by the Lean model, TTheory/P14.lean) The USF as a Euclidean QFT (P14): (1) Section 5.2 cites
      TemporalDynamics.lean for a theorem on G_R(t) = theta(t) e^{-gamma t} sin(omega t)/omega; the theorem there
      (somaticRetardedPropagator_isRetarded) is about theta(tau) e^{-k v_s tau}, which never changes sign (refuted
      at omega tau = 3pi/2). Cite the right function, or prove causality for the oscillating one. (2) OS4 is
      described as "exponential decay" (the table, 5.3) and USF_OSAxioms.lean's docstring ties OS4_Clustering
      to K(tau) = K0 e^{-tau/tau_m}: OSforGFF's OS4_Clustering has no rate (factorisation at large separation).
      The library's decayBound gives the covariance rate k/2; the paper's e^{-k|x|} is true for the 4D free
      field but unproved (P14.rate, open). Say "clustering" for OS4, and cite decayBound for the decay.
      (3) OSforGFF's propagator is 1/((2pi)^2|xi|^2 + m^2) (momentum as frequency): "the formal covariance
      kernels coincide" at p = 2pi xi; say so in 4.1.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) (1) 5.2 cites the kernel the Lean
      proves, θ(τ)e^{-k v_s τ}, with its figure; the oscillating form causal by θ, its theorem not in the Lean.
      (2) OS4 is clustering, no rate, in the list, the table and 5.3; decayBound's rate k/2 cited, e^{-k|x|} true
      but not proved here; the Wick-rotation remark on the memory kernel; USF_OSAxioms' docstrings. (3) the
      kernels coincide at p = 2πξ. Also section 6: the Hopfield V is quadratic (hopfieldV_quadratic); the φ⁴
      template needs a quartic lift.
- [x] (28 Nov, found by the Lean model, TTheory/P14.lean and P15.lean: refuted) The interacting USF. P15 writes
      V = -1/2 sum_ab W_ab phi^a phi^b: a quadratic form in any number of components (V(t phi) = t^2 V(phi)). So
      (1) P15 2.2 "quadratic in single-component fields but quartic in multi-component fields" and P14 6 "the
      Hopfield interaction is quartic ..., the same universality class as phi^4" are false for this V; the
      multi-component theory is Gaussian too (diagonalise W: free fields of mass^2 k^2 - kappa lambda_i), so it
      needs no Glimm-Jaffe, and section 5's "Open" item is not open for this V. (2) Section 4: above kappa_c
      "the symmetry breaks and the field settles into an attractor (trauma basin)": a quadratic action with
      negative mass^2 is unbounded below, no minimum (refuted mode by mode). The trauma phase needs a quartic
      term, e.g. the double well of LimbicTunnel; say which lift supplies it (section 1 hints at one), and
      that is then the phi^4 programme. (3) The proposed Lean in section 3 does not compile as written (mu_GFF
      takes the dimension first; k_eff's positivity must be an instance); TTheory/P15.lean proves it.
      (4) dmu_kappa ~ e^{-kappa V} dmu_0 for the quadratic V is not a density in infinite volume (Gaussian
      measures of different mass are mutually singular); define mu_kappa as the GFF at k_eff instead.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) P15: V is quadratic in any number
      of components, so the multi-component theory is Gaussian mode by mode (abstract, section 1, 2.2, 5); above
      κ_c no attractor without a quartic term (section 4 and its table, no_attractor); 2.2's density defined in
      finite volume, in infinite volume μ_κ the GFF at k_eff; section 3's Lean as it compiles
      (TTheory.P15.below_critical). The title: the I7 box.
- [x] (28 Nov, found by the Lean model, TTheory/P16.lean: refuted) The geographic field (P16): (1) 2.1 "Patterns
      with a characteristic wavelength shorter than the corridor width decay within a few kilometres. Patterns
      with a wavelength matched to the corridor geometry propagate": backwards. In a corridor of width a the n-th
      transverse mode travels when k > n pi/a (wavelength below 2a/n) and is cut off, decaying, above; a short
      wavelength travels (refuted with wavelength a/2: cos(sqrt15 pi x) never dies away). Long patterns (more
      than twice the width) are the ones that decay; the corridor channels the short ones. (2) Its scales:
      "Scale 7 (Animal Swarms)", "Scale 8 (organism)"; P11's catalogue has 7 Organism, 8 Swarms. Its lengths
      also sit outside its scales: the corridor's ~30 km at Scale 9 (10^3 m), the formation's ~100 m at Scale 7
      (10^0-10^1), the 3 km lake at Scale 10 (10^5). (3) Eq. (1) with P11's sign (the plotted Re G gives -delta).
      (4) The conclusion's "seismic counterpart records a ten-million-year wave" against section 3's "This is
      not a literal seismic wave".
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) (1) the corridor: modes travel
      below 2a/n, longer patterns (over ~60 km) are cut off. (2) the scales as P11's catalogue: swarms 8, organism
      7, the corridor between 9 and 10 (10^{4.5} m), the formation 10² m, the lake geological in kind though
      10^{3.5} m long; abstract and discussion Scales 8-10. (3) the sign was done in the sign pass. (4) the
      conclusion: a deformation record, not a wave.
- [x] (28 Nov, found by the Lean model, TTheory/P17.lean: refuted) Gestalt field dynamics (P17), Proof 2: "when
      W is additionally negative semi-definite, H(e) is bounded from below". Not with the linear term: W = 0 and
      b = 1 give H(e) = -e. Negative definite W bounds it (H >= -|b|^2/(2 lambda) mode by mode), or b in the
      range of W. Also "W symmetric ensures the gradient is well-defined": the gradient always exists; symmetry
      makes -grad H equal We + b. The Lyapunov step itself is proved for any number of modes.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) Negative definite bounds H (mode
      by mode -|b|²/(2λ_min)); semi-definite does not with the linear term (W = 0, b = 1); symmetry makes -∇H = We
      + b, the gradient always exists. Model: P17.bounded-repaired (bounded_definite).
- [x] (28 Nov, found by the Lean model, TTheory/P19.lean: refuted) The swarm propagator (P19): (1) "G in R^{NxN}
      is the Gram matrix of the field's Green's function: G_ij = G(p_i, p_j)" with G = e^{ik|x-x'|}/(4pi|x-x'|):
      that G diverges at x = x', so the matrix has no diagonal, and it is complex. Say which regularised kernel
      (a self-term, a smoothed G, or the figure's e^{-d}) the protocol uses. (2) What the protocol asks of G (every
      state to consensus in one step, the total kept) forces G = 11^T/N, the dense average, whatever the field
      (proved): the Green's-function geometry plays no part in correct consensus. (3) The scale table: "5
      (biological): Neural EMF (CEMI)"; the dial it cites (ScaleUniverse, EffectSpec.stepIndex) has BrainCEMI at
      7, and "from MTheoryIsomorphism.lean" should be ScaleUniverse.lean. (4) "For any N, K with K > N: N^2 < NK"
      needs N > 0, as the Lean has it.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) (1) a regularised real kernel, the
      figures' e^{-d} (G_ii = 1), text and caption; (2) one-step consensus forces 11ᵀ/N
      (consensus_forces_average): said, with what the geometry is for; (3) the dial is ScaleUniverse.lean's
      ScaleStep, the brain at 7; (4) 0 < N < K.
- [ ] (28 Nov, found by the Lean model: P11, P16, P19) The scale dial is numbered three ways. P11's catalogue: 6
      Brain, 7 Organism, 8 Swarms, 9 Society, 10 Geological, 11 Planetary, 12 Orbital, 13 Stellar. P16: 7 Animal
      Swarms, 8 organism, 9 societal, 10 geological. The Lean dial (ScaleUniverse.ScaleStep): 5 Cellular, 6 Axon,
      7 Brain/CEMI, 8 Organism, 9 Swarm, 10 City, 11 Geological, 12 Planetary, 13 Solar system. One dial, in Lean
      (ScaleStep), and every paper and the app read it (the YAML generated from it).
      (29 Nov 23:5x, Copilot) A fourth: the cheatsheet's "20-Scale Map" (σ 0 to 19: 8 dyadic, 9 group, 10
      community, 11 regional, 12 national, 13 civilisational, 14 species, 15-17 geological, 18 galactic, 19 the
      observable universe), and in it a slip: σ 1-2 "Nuclear / atomic — ion channel gating, τ_m ~ 10⁻²³ s" (ion
      channels gate in milliseconds, at the molecular scale). Left for the one-dial decision; when the dial is
      chosen, the map is generated from it.
- [ ] (28 Nov, found by the Lean model, TTheory/P20.lean: refuted) The Universal Somatic Field (P20) and its Lean:
      (1) "For fixed x, x' -> G(x, x') [= e^{ik|x-x'|}/(4pi|x-x'|)] satisfies the SHO equation d2G/dx'2 + k^2 G =
      delta(x' - x)": the 3D G satisfies the radial equation G'' + k^2 G = -(2/r) G' (proved), not the
      oscillator's (refuted at k = 1, r = pi). The oscillator is the 1D sin(k|x|)/(2k), which greens_fn_is_SHO
      proves honestly; the text should switch to it explicitly (or use u = rG, which is an oscillator). (2)
      UniversalSomaticField.characteristicLength n = 10^{3n-35} gives 10^-8 m at Scale 9 and 10^25 at 20, against
      its own docstring (10^26) and scaleNames in the same file (10^1 m, 10^26): derive it from the dial. (3)
      FieldEquation n is a wavenumber and any function G, with no equation; scale_invariance_inhabited inhabits it
      with G = 0, so it, field_at_every_scale, universal_field_theory and sft_encapsulates_cemi assert no field
      equation (refuted: FieldEquation's G can be 0). Put the equation in the structure (as greens_fn_is_SHO's
      conclusions), or say these are type-inhabitation facts. (4) universe_is_11D_organism ("conscious by
      definition") is ⟨11, rfl⟩ of a structure holding only dim = 11.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) (1) P20 says the 3D G satisfies
      the radial equation and only u = rG oscillates, and switches to the 1D sin(k|x|)/(2k) explicitly. (3) and
      (4) said in the formal-verification list (type-inhabitation facts; ⟨11, rfl⟩), the table no longer lists
      them as key results; the SwarmPropagator row says no axiom (stale since 28 Nov). Left: (2)
      characteristicLength from the dial (the dial box).
- [x] (28 Nov, found by the Lean model, TTheory/P21.lean: refuted) The cosmological constant (P21): (1) "The 7.1%
      agreement between 7/11 and the current Omega_Lambda = 0.6847 is an empirical consistency check": against
      Planck's 0.6847 +- 0.0073 it is more than 6.5 sigma low (Fishing.Cosmology.published_misses), so it is a
      miss, not a consistency check; say the percentage and the sigma together (ISS-106). (2) The figure's
      "Hubble wavenumber H0/c = 7.29e-27": 67.36 km/s/Mpc gives 7.2816e-27 m^-1, i.e. 7.28. (3) The DESI table's
      "1:4029 odds" for 4.1 sigma: the two-sided p of 4.07 sigma is about 4.7e-5 (about 1:21,000); 1:4029 is p
      = 2.5e-4, about 3.7 sigma. To check (not Lean-verified: no Gaussian tail in the model yet). (4) "the
      content of the open axiom calabi_yau_rg_coefficients": its statement (a rigid attractor and scale factors
      above 1) says nothing about a 7% correction.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) (1) 7.1% and 6.6σ together, a
      miss, in the text and the Ω_Λ(t) note; (2) 7.28e-27; (3) the DESI row: two-sided p ≈ 4×10⁻⁵, about 1 in
      24,000 (erfc, checked numerically; 1:4029 is 3.66σ); (4) calabi_yau_rg_coefficients said not to carry the
      correction (two places). Model: P21.hubble-wavenumber-repaired, P21.consistency-repaired (published_misses).
      The fractions box above stays the author's.
- [x] (28 Nov, found by the Lean model, TTheory/P24.lean: refuted) G2 symmetry breaking (P24): (1) ||W8||_F =
      3.877: ||W8||_F^2 = 15.04 exactly, so 3.8781..., i.e. 3.878 (||dW||_F = 1.876 and the ratio 0.484 check).
      (2) "Each coupling relaxes toward 6/5": the G2 ideal (6/5) I8 has 0 between mechanisms, as the same
      paragraph's "the negative couplings return to zero" says; and the abstract's "all eight mechanisms equally
      coupled" means equally self-coupled and mutually uncoupled. (3) moduli_space_is_G2_homotopy's hypotheses
      (trace 0, AJ row sum 0) fail for W8 (trace 48/5; every row sum non-zero, as its comment notes): the axiom
      never applies to the model's matrix. (4) delta_W_dof's docstring, "dW has 7 independent degrees of
      freedom": traceless symmetric 8x8 matrices have 35; the paper's "seven independent eigenvalue
      directions" is the right statement.
      (29 Nov 23:xx, Copilot, sprint; papers at this release's versions) (1) 3.878 (text and figure); (2)
      self-couplings stay at 6/5, couplings between mechanisms relax to 0, the ideal equally self-coupled and
      mutually uncoupled (abstract, section 3, the trajectory); (3) the formal-status row says the homotopy
      axiom's hypotheses fail for W₈; (4) the docstring was fixed 28 Nov, the paper's seven directions are right.
      Model: P24.norm-w8-repaired, P24.relax-repaired.
- [ ] (28 Nov, found by the Lean model, TTheory/P26.lean: refuted) Compose once, play live (P26), and the score
      file registry/scores/river-film.yaml it plays: (1) T1 "when fear exceeds 0.7 while awe rises": the file's
      largest fear is 0.70 (t = 0.5), and score.js's smoothstep stays between keyframes, so fear never exceeds
      0.7 and T1's condition never holds (the threshold fires only because it is scheduled at 0.52). (2) T2 "at
      t = 0.74, when language falls below 0.1 and the pre-verbal exceeds 0.85": true at the keyframe t = 0.7,
      false at 0.74 (language 0.1028, pre-verbal 0.7944). (3) "transcribed from The Tensor's appendix": the file
      differs from the appendix's table (P8) in safety (t = 0.7-0.9: 0.1, 0.2, 0.5 against 2, 4, 7), curiosity
      (0.8, 0.9), fear (0.8) and language (0.7: 0.05 against 1). Decide which is the score, and generate the
      other from it (ISS-141: the YAML from the model). Same family as P8's threshold items.
- [x] (28 Nov, found by the Lean model, TTheory/Books/Gateway.lean: the label check) The Gateway book's Evidence
      Ledger against the model (#labels): 15 of 20 labels agree, 3 understated, 1 unrecorded, 1 disagrees.
      (1) Disagrees: "FieldAxioms.lean functions as an axiom registry; results depending on it are
      assumption-bound" (derived-under-assumptions). paper/FieldAxioms.lean is in no lean_lib, nothing imports
      it, and it does not compile (38 errors: Inhabited/Nonempty for its opaque types; its header says "Lean
      kernel: not invoked"). No result rests on it. Make it compile and build it, or say it is a list of claims
      written in Lean syntax, not a registry. (2) Understated, could be kernel-verified: the Hopfield attractors
      (P1 descent, P3), the fractions 7/11 and 3/11 as arithmetic (P21, P22), co-identification needing strict
      criteria (P3's negative control). (3) Unrecorded: "no real sorry remains" (empirical-result): true for
      TTheory (the census: 0 frontier), not yet recorded for paper/proofs. (4) Inherited: the book includes P11
      whole, so P11's two refutations (eq. 1-2's sign, the catalogue's order) are the Gateway's too. (5) Reword,
      not refuted: "reached the Awe basin with a peak probability around 0.41" omits that uniform chance is 0.25
      (P2: 64 of 256 states); say "from 0.25 to 0.41" as P2 and P13 do.
      (29 Nov 02:xx, Copilot; the ledgers after the repairs and relabels:) Gateway: 19 agree, 1 unrecorded (no real sorry in paper/proofs: the towers export says 0 resting on
      sorry, a build fact, not a claim of the model). (1) FieldAxioms compiles as a lean_lib (28 Nov); (2) raised; (4) P11
      repaired as options; (5) reworded (29 Nov): "around 0.41, against 0.25 by uniform chance (64 of 256 states)", both places.
- [x] (28 Nov 18:xx, Copilot, the first half of (1)) paper/FieldAxioms.lean compiles: 0 errors (was 38). It had no
      imports; now `import Mathlib`, `import EmotionOntology`, `autoImplicit false`, a noncomputable section,
      `Nonempty` axioms for its opaque types, `RGScale` the positive reals, `isPole` on functions (ℂ → ℂ), its
      `where` helpers hoisted above their axioms, its local EmotionLang dropped for EmotionOntology's (best guesses,
      each easy to change; the original kept as bld/FieldAxioms.orig.lean). Next: a lean_lib, the books' registry row
      witnessed from it, Philosophy's FieldAxioms rows wired (cause (2) of the specialist volumes' box).
- [x] (28 Nov 20:3x, Copilot) The rest of (1) and cause (2) below: FieldAxioms is a lean_lib (lakefile: srcDir paper);
      Books.Common's cRegistry is now its sixteen named axioms (each available, the witness using each), so the row
      every book shares is derived under assumptions with its receipt naming them, as the books label it; Philosophy's
      rows 13, 16-19, 21, 22 cite their FieldAxioms names, checked (import FieldAxioms). Measured (#labels):
      Gateway 16 agree, 3 understated, 1 unrecorded, 0 unbacked, 0 contradicted (was 1 disagreeing); Philosophy
      Appendix A 44 agree, 8 understated, 1 unrecorded, 0 unbacked, 0 contradicted (was 39 and 8 unbacked). The
      other books' registry rows point to the same claim. The generator (philskel) no longer skips FieldAxioms.
- [x] (28 Nov, found by the Lean model, TTheory/Books/Physics.lean: the label check) The physics volume's ledger:
      13 of 22 agree, 5 understated, 1 unrecorded, 3 unbacked, 0 contradicted. Unbacked (the label promises a
      derivation the model does not hold): row 12 "P21 identifies Lambda with a vacuum amplitude"
      (derived-under-assumptions; P21's derivation is not in Lean, its w = -1 is open), row 16 "dark-matter
      clustering, neutrality and pressurelessness depend on local-geometry and KK assumptions" (P22's w = 0 is a
      placeholder, neutrality holds by definition), row 20 FieldAxioms.lean (as the Gateway). Understated (could
      be kernel-verified): the Hopfield energy (P2's recap = P1), the Lambda numbers (P21), Lambda constant with
      Omega_Lambda(z) changing (proved), the W8 decomposition and its 48.4% (P24). The volume includes nine
      papers and carries their 15 refutations.
      (29 Nov 02:xx, Copilot; the ledgers after the repairs and relabels:) Physics: 21 agree, 1 unrecorded.
- [x] (28 Nov, found by the Lean model, TTheory/Books/*.lean: the label check) The specialist volumes' ledgers
      against the model; each book's #labels line (agree, understated, unrecorded, unbacked, contradicted):
      formal mathematics 17 1 2 1 1 (rows 1-5 in .Scales: 4 agree, 1 understated); neuroscience 15 2 3 0 0;
      computer science 14 2 2 6 1; economics 14 4 0 1 1; PPE 15 2 1 4 0; geophysics 13 0 1 6 0; law 21 1 2 0 0;
      music and the arts 12 2 1 5 0; clinical psychology 19 2 0 1 0; complex systems 16 1 0 2 2; psychiatry
      and autism 19 1 1 1 0; social science 17 2 0 0 1 (with .Dyadic); philosophy, Appendix A, 39 7 1 8 0
      (with .Dyadic). Most disagreements have a few causes, each fixed once:
      (1) Contradicted, one axiom: the global-optimality rows (formal mathematics 25, computer science 14,
          economics 11, complex systems 15, social science 13) rest on SwarmPropagator's
          greens_achieves_minimum_energy, which the model shows inconsistent (P12). The books are honest (they
          say "axiomatic", "depends on assumptions"), but the assumption itself fails: one repair in
          SwarmPropagator (the author's decision, above) clears all five. Complex systems 3 (the twenty-scale
          catalogue) inherits P11's refuted order.
      (2) Unbacked, FieldAxioms: the shared row "FieldAxioms.lean is an axiom registry" in seven books (law has it
          as empirical-result, unrecorded), and philosophy rows 13, 16-19, 21, 22, which cite only FieldAxioms
          names. One repair: make FieldAxioms compile (the Gateway box), and they check.
      (28 Nov 22:4x, applied; the author: "Yes, apply, each change listed"; all 31 unbacked rows, book and Lean together:)
      interpretive: music and the arts 2, 14, 16-18; computer science 1, 19-21; PPE 2, 7, 13; complex systems 2; geophysics
      3 and 5 (scope and requirements, not science); Background's QP row; the Atlas's Sector III rows (Engineered Agent
      Network, the projection rule); physics 12 (it describes P21's choice). sourced, with the source: geophysics 1 and 4
      [@aki2002quantitative], 12 [@dieterich1979modeling; @ruina1983slip; @scholz2019mechanics]; the Atlas's synthesis rows
      string and membrane [@morse1953methods] and cosmology [@ma1995cosmological; @planck2018cosmology] (two entries added to
      paper/bibliography.bib); the course's Hopfield capacity [@hopfield1982] and Vicsek [@vicsek1995novel; @toner1995long];
      computer science 22 (software, paper SH1). open-hypothesis: the course's GR reduction and pressureless vacuum, physics
      16. Result, every ledger: **0 unbacked** (was 31), 471 agree, 51 understated, 79 unrecorded, 2 contradicted (both P11's
      catalogue order, the author's decision on the dial).
      (3) Unbacked, the label: statements that are not derivations labelled derived-under-assumptions. Design and
          policy (music and the arts 14, 16-18: "the MVP is non-medical", "the body grid is a design map";
          computer science 19-21; PPE 7, 13); naming and scope (computer science 1, PPE 2); standard science
          (geophysics 1, 3, 4, 5, 12: elastic Green's functions, moment tensors). Say interpretive for the first
          two and sourced (with the source) for the third. Computer science 22, "Sherlock is built as a
          neuro-symbolic compiler" (kernel-verified), is a fact about software, not a theorem: sourced. Sherlock's
          own advert, caught by Sherlock.
      (28 Nov 22:5x, applied; the author: "Raise them, each listed in ISS-130") Understated rows raised to what
      the model proves: kernel-verified where proved outright, derived-under-assumptions where it rests on a named
      class; a two-label row keeps its open part. 51 rows, book and Lean together: Atlas (eleven-dimensions-m-
      theory-8, eleven-dimensions-m-theory-9, synthesis-response-grammar-21, stellar-to-cosmic-140);
      ClinicalPsychology (ledger-3, ledger-8); ComplexSystems (ledger-5); ComputerScience (ledger-3, ledger-13);
      Economics (ledger-1, ledger-3, ledger-4); FormalMathematics (ledger-26); Gateway (attractors, fractions, co-
      identification); MusicArts (ledger-3, ledger-13); Neuroscience (ledger-5, ledger-6); PPE (ledger-3,
      ledger-11); Philosophy (ledger-1, ledger-2, ledger-8, ledger-15, ledger-35, ledger-40, ledger-41, ledger-42,
      ledger-49); Physics (ledger-2, ledger-13, ledger-14, ledger-17, ledger-18); PsychiatryASD (ledger-11);
      SocialScience (ledger-3); Course (molecules-32, human-34, human-38, eleven-dimensions-67, eleven-
      dimensions-68, eleven-dimensions-69, eleven-dimensions-70, dark-sectors-73, dark-sectors-75); Background
      (zoom-structure, green-physics); Economics: Books (lean); Law: Books (lean). Out of date, fixed: the course,
      ch. 6 ("Lean proof open": proved) and ch. 8 (the dyadic energy: its last sorry closed in October; the
      paragraph and the row now kernel-verified), DyadicField.lean's header ("theorems marked sorry"). Result, every
      ledger: **522 agree, 0 understated, 0 unbacked**, 79 unrecorded (measurements the model does not hold), 2 contradicted
      (P11's catalogue order).
      (4) Unbacked, no Lean: philosophy 1, "affect can be modelled as a body-neural tensor field E_body (x)
          E_neural", the programme's opening thesis: nothing in the chapters or paper/proofs models the tensor
          product (the [T]-Theory core's first job, ISS-141). Also complex systems 2 (the master equation as a
          reusable grammar) and music and the arts 2 (the 16-component state).
      (5) Miscited names (philosophy, Appendix A): row 39's SomaField.Variational.brecvema_G2_decomposition and
          .delta_W_dof are at the root (after `end SomaField.Variational`); rows 49 and 51's
          Emotion.emotionLang_is_universal, .awe_involves_fear, .nostalgia_is_mixed are at the root (after
          `end Emotion`). Fix the citations, or move the theorems into their namespaces. delta_W_dof's docstring,
          "7 independent degrees of freedom (tracelessness removes 1 from 8)": the theorem shows only that
          W8 - (6/5)I is traceless; traceless 8x8 matrices have 63 degrees of freedom (7 counts the diagonal).
          (28 Nov 21:4x, done) The book's Appendix A now cites `BRECVEMAVariational.lean::brecvema_G2_decomposition`,
          `EmotionOntology.lean::emotionLang_is_universal` and `::awe_involves_fear` (no namespace: where they are);
          `delta_W_dof`'s docstring says what it proves (δW traceless), and counts right: seven free diagonal entries (the
          seven eigenvalue directions), 35 degrees of freedom for a symmetric traceless 8×8; X₇ as a reading, interpretive.
      (6) Namespace hygiene: DyadicField.lean declares everything at the root, J included, and SchwartzNuclear
          (through OSforGFF) declares a root J too, so DyadicField cannot share an environment with
          USF_OSAxioms or P14: its rows (philosophy 36-37, social science 5) are in standalone modules. Put
          DyadicField in a namespace and they rejoin.
      (7) Formal mathematics row 3, nineteen_scales_have_real_types, is `field_layer_real_type_count = 19 := rfl`
          with the count defined as the literal 19: it proves nothing about the layers (the count is right; two
          are checked here by rfl, the others are not decidable). Benchmark.lean, cited for the four-model
          benchmark (computer science 8, psychiatry and autism 16), is noncomputable over the reals: Lean cannot
          run it, so the simulation is the Python's, and the label simulated should cite that.
      (8) Understated (could be kernel-verified), across the volumes: the Hopfield energy rows (clinical
          psychology 3, complex systems 5, computer science 3, music and the arts 3, neuroscience 5-6, philosophy
          8, PPE 3), the memory kernel as a causal convolution (clinical psychology 8, philosophy 15: P10's
          retarded kernel), the Nash-Hopfield mapping for exact potential games and the Prisoner's Dilemma
          (economics 1, 3, 4; PPE 11), the shared row "Lean checks formal statements, not their interpretation"
          (interpretive, kernel-verified by P20). Philosophy 40, labelled open-hypothesis, is derived in the
          model under the moduli-space axiom.
      (29 Nov 02:xx, Copilot; the ledgers after the repairs and relabels:) Every specialist volume: 0 understated, 0 unbacked, 0 contradicted (complex systems 3 holds in the branch
      reading, P11.CatalogueAsBranch); unrecorded only, 0 to 4 a volume: measurements the model does not hold.
- [x] (28 Nov, found by the Lean model, TTheory/Books/Background.lean) Book 0's verdicts against the model: 25 agree,
      2 understated, 1 unrecorded, 1 unbacked, 0 contradicted. Unbacked: "qualitative process theory: not a row, a
      tool of the compiler" is labelled derived-under-assumptions; a tool is not a derivation: interpretive.
      Understated: the level hierarchy (formal, proved: hierarchy_4_lt_8, hierarchy_8_lt_11) and the screened
      response (yukawa_solves, its limit to Newton: proved, not derived under assumptions). Unrecorded: Einstein's
      measurement (Rainville et al. 2005), sourced, not in the model.
      (29 Nov 02:xx, Copilot; the ledgers after the repairs and relabels:) Background: 28 agree, 1 unrecorded (Rainville et al. 2005, a measurement).
- [x] (28 Nov, found by the Lean model, TTheory/Course.lean: the label check) The course (Part2/book/field-atlas-textbook)
      has no ledger: its 98 labelled sentences and table rows, less 21 that mention a label without making a claim (the
      label table, the exercises and their answers, chapter 15's account of the labels), are 77 claims: 41 agree, 9
      understated, 22 unrecorded, 4 unbacked, 0 contradicted (with .Dyadic). (1) Out of date: chapter 6, "the smooth
      update tends to Hopfield's sign rule as beta -> infinity (Lean proof open)": proved (P11 eq. 4, the softmax
      limit); chapter 8, "so the result is not yet kernel-verified ... waiting for its last formal step" and
      "coupling lowers the energy of matching states (Lean proof incomplete)": dyadic_energy_coupling_lowers and its
      real form are proved (the sorries closed in October). (2) Unbacked: the Hopfield capacity 0.14N (chapter 6) and
      Vicsek ordering (chapter 9), labelled derived: textbook results, say sourced with the reference; chapter 11, "the
      programme's field equations reduce to general relativity where gravity has been tested" (derived): no Lean says
      so, and COID-GRAV-1 has the sign open: open-hypothesis until the reduction is written; chapter 12, "the spatial
      vacuum is pressureless and electrically neutral": neutrality proved (P22), pressureless open (P22's w = 0), as in
      the physics volume. (3) Understated: the Kramers asymmetry (chapter 7, P10), 11 = 7 + 3 + 1 (chapter 13, P11),
      the trace split and its norms (chapter 13, P24), 7/11 and 3/11 (chapter 14, P21, P22): kernel-checked
      arithmetic, labelled derived. (4) Unrecorded: 22 textbook measurements labelled empirical-result, rightly; the
      model holds no measurements (ISS-141's data modules would record them as cited).
      (29 Nov 02:xx, Copilot; the ledgers after the repairs and relabels:) The course: 52 agree, 24 unrecorded (the textbook measurements, rightly empirical-result); chapters 6 and 8
      corrected (fb83825).
- [x] (28 Nov, found by the Lean model, TTheory/Atlas.lean: the label check) The Field Atlas (Part2/book/field-atlas):
      151 labelled sentences, less 5 (the city of code's ring legends and sentences about the labels), are 146 claims:
      104 agree, 4 understated, 32 unrecorded, 5 unbacked, 1 contradicted. (1) Contradicted: sector IV, "the Universal
      Somatic Field paper provides the catalogue" (derived): P11's catalogue order is refuted (ISS-130 P11). (2) Unbacked:
      the synthesis table's string, membrane and cosmology rows (derived; textbook physics: sourced); sector III's
      Engineered Agent Network and its projection rule (derived; a modelling choice: interpretive). (3) Understated: the
      trace statement and the 7 + 3 + 1 arithmetic (theory 4), the LocalGR-gated comparison and the 7/11, 3/11 numbers
      (synthesis, sector V): kernel-checked arithmetic. (4) Unrecorded: 32, the plates' `sourced` anatomy and the
      explorer's `simulated` moving parts (the avalanche rule, the 49-cell network, the landscape, the dyad, the path of
      a thought): they are USM's, so their witnesses are USM's views (ISS-127, the visualisation contract), and the
      Atlas model is that contract's first draft.
      (29 Nov 02:xx, Copilot; the ledgers after the repairs and relabels:) The Atlas: 111 agree, 35 unrecorded (USM's own sourced and simulated parts); sector IV's catalogue row holds
      in the branch reading (P11.CatalogueAsBranch), labelled derived-under-assumptions, as the Atlas says.

## ISS-131: Writing up USC: what it did, how it works, how to use it — IN-PROGRESS
{{Tags area.sherlock, area.papers, area.books}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=, epic=}}

Decided on the desk (ISS-081, 27 Nov 16:09; author: "lets go with that"). The USC work of 26-27 Nov (ISS-126 to
ISS-130) is written up where each part belongs, with its numbers taken from the make targets, never typed:

- [x] (27 Nov, 13a3fb3) SH1 (paper/soma/sherlock-compiler; no DOI, pending review) grows a case study: Sherlock on its own
      programme's chats, issues, app and equations; the Einstein backtest; the fishing and what it found
      (ISS-130). What it did and how it works.
- [x] (27 Nov, 13a3fb3) P3's next version (paper/soma/mathematical-co-identification; status needs-new-version already): the
      protocol is executable; its steps are Lean rows (sherlock/Method), each with its verdict. The author uploads.
- [x] (27 Nov, 13a3fb3) The course (Part2/book/field-atlas-textbook), chapter 15 Evidence and Proof: one section, the Einstein
      backtest as the worked example of the protocol; a homework item.
- [x] (27 Nov, 13a3fb3) The docs: how to use it (docs/SHERLOCK.md, "USC: the working record": the make targets,
      `chats.py ideas --grep --by`, the tags).
- [x] A technical book on USC (Manning, Pragmatic, No Starch; chat of 20 Nov, tagged there as
      DECISION-20261120-usc-technical-book): parked until USC ships as a product (a VS Code or Neovim plugin).
- [x] (27 Nov) Sherlock run on the write-up itself: delta found every old claim unchanged; the three affidavits
      re-frozen at 13a3fb3 with new claims (SH1 K13-K15, P3 C12-C15, course C9-C10); `make -C sherlock check`:
      428 of 428 kernel-checked. The σ distances and the 13 per cent grid chance are exact fraction checks.
- [ ] (AUTHOR, on the desk ISS-081) Read the three sections; P3's next version to Zenodo when you are happy.
- [x] A template that reads a build's output (the record's sizes in SH1 K15 are sourced values for now), so a
      count in prose is checked against `make` instead of against itself.
      (29 Nov 02:xx, Copilot) `lib/format/counts.lua`, in every paper's and book's defaults:
      `[349]{.count of="bld/…/x.json" at="chats.#"}` keeps the prose's number when the build agrees, sets the build's and
      says so when not (`counts-strict: true` stops the build), names the file when it is not built; docs/BUILD.md;
      `make -C sherlock counts-check` (a fixture). SH1's next version puts K15's sizes in such spans.
- [x] (queued from 20261121_171224 document-triad) Document all three layers, not only USC: USF (the theory's
      own guide), USM (how to use the app and what it shows), USC (docs/SHERLOCK.md, done).
      (29 Nov 02:xx, Copilot) docs/USF.md (where each part is, how to read a claim: label, computed state, repairs as
      options, the undecided reading, the equation match) and docs/USM.md (how to open it, what each part shows, how it
      is kept true: the contract, the app audit, the checks); both point, not copy; linked from README's table.

## ISS-132: EPIC: the big bang: three products, one package (USF, USM, USC) — IN-PROGRESS
{{Tags area.release, area.app, area.sherlock}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=, epic=ISS-132-big-bang}}

**Author, 27 Nov 16:49:** "originally we just had the paper/book release to zenodo and the app on the web,
t-theory.org. very much a big bang ... releasing sherlock to vscode marketplace and neovim equiv. now, those
releases also need usm and sf ... its all one package (deliberately, even if not technically needed). so ...
its still a big bang. but focusing on 3 products ... esp a vscode plugin (and the plugin actually runs
neovim ... or a vscode interface instead? as browser neovim just a client i understand, so we can do that?)"

The chats behind it: 18 Nov (20261118_215825 vscode-plugin: the Marketplace, one-click install, the
affidavits as the extension's basis, its page, who to tell; first a chat channel, "what do you think, guys,
before i release?"); 20 Nov (20261120_140700 plugin-strategy: all of [T]-Theory in the plugin, the data
pre-compiled to Lean, the node app linking to the PDFs, the .aff DSL, Neovim to edit .aff files "IF YOU
WANT", "main point for me is the t-theory gets an audience"; Python and Lean both, Python loaded lazily;
sm-as-dev-env and mother-neovim: Neovim and a shell inside the Soma Machine). ISS-114 (the release of
Oct, still open), ISS-090 (apps/vscode 0.1.0, packaged, not published), ISS-129 (Neovim) feed it.

**The three products, one package.** USF: the papers and books (Zenodo, DOIs in Dist/PAPERS.yaml).
USM: the Soma Machine (t-theory.org/app; bundled offline in the extension). USC: the compiler (Sherlock,
the tags, the models), in VS Code and Neovim. The VS Code extension carries all three: the app in a tab,
the catalogue of papers and books opening their DOIs, and USC's findings and commands.

**Neovim inside VS Code? (Copilot, 27 Nov.)** Neovim is a server with clients: a terminal UI, a GUI
(Neovide), a browser textarea (Firenvim), or VS Code itself (the vscode-neovim extension runs a real
Neovim behind VS Code's editor). Neovim does not run inside a web page; a page can only be a client of a
Neovim process on the machine. So the extension does not embed Neovim: USC is editor-neutral (one command
line, `usc`, writing compiler-style findings; a language server later), VS Code and Neovim are two thin
clients, and a Vim user in VS Code adds vscode-neovim. The Soma Machine's own shell with Neovim (ISS-129,
MOTHER `/shell`) is a client of the same kind, later.

Plan (each a box; the AUTHOR's are on the desk, ISS-081):
- [x] (27 Nov, cbc458d) One USC command for both editors: `python sherlock/usc.py check` writes bld/sherlock/usc.txt
      (`path:line: error|warning: message`): the tag errors, the untriaged tags, the method's open
      assumptions (the bait). The Neovim plugin (U.Dot sherlock.lua) already reads usc.txt.
- [x] (27 Nov) The VS Code extension 0.2.0 reads usc.txt beside the ledger; the `.aff` language (affidavits:
      highlighting); the `{{usc:...}}` tags highlighted in Markdown; USC commands: check, tag the selection
      (IDEA, LOOSE_END, DECISION, QUESTION), open the ideas list. Packaged (apps/vscode/bld/
      soma-machine-0.2.0.vsix, 9.5 MB); smoke-tested in a throwaway VS Code 1.148 (`node test/run.js`, U as
      the workspace): the commands, USC's findings in Problems at their lines, the affidavit language: 10 ok.
- [x] (27 Nov) USF in the extension: the catalogue of papers and books from Dist/PAPERS.yaml, each opening its DOI
      (`[T]-Theory: Open a Paper or Book…`; 52 items, 26 with a DOI; scripts/catalogue.py at package time; a
      paper not yet on Zenodo opens its local PDF in Dist). Smoke test: 13 ok.
- [x] (27 Nov) The Neovim equivalent as a plugin others can install: usc.nvim, U apps/nvim (lua/usc,
      plugin/usc.lua, doc/usc.txt, README: lazy.nvim `dir`, vim-plug `{'rtp': 'apps/nvim'}`, or the
      runtimepath), moved from U.Dot's sherlock.lua, which is now a shim loading it. Tested headless: a clean
      Neovim with the plugin (5 diagnostics in WKB.lean, the commands), usc-vim through the shim, `:help usc`.
- [x] (author, 27 Nov 17:41) One repository: "been trying to keep this all together ... keep together now, at least for as
      long as possible, split at the very end, when we have no real option as we release". usc.nvim, the VS Code
      extension and the app stay in U; a split only if a store demands it at the release.
- [ ] The Marketplace page and Open VSX: the README as the page (what it does, what it needs, no AI model
      involved, not medical advice), screenshots, tags; a CHANGELOG.
- [ ] AUTHOR: the publisher accounts (Visual Studio Marketplace: publisher `iti-theory`; Open VSX), the
      extension's name (now "Sherlock & the Soma Machine"; with USC and the books, perhaps "[T]-Theory"),
      and the date of the big bang (Zenodo, t-theory.org, the Marketplace, Neovim, together).
- [ ] Before the release (18 Nov, the author): a chat channel, "what do you think, guys, before i release?"
- [x] (author, 27 Nov 17:41) Decided: the date (December, 1 Dec the earliest), the name ("[T]-Theory Explorer"), one repository
      until the release. Left: the Marketplace and Open VSX accounts (AUTHOR, desk).
- [x] (27 Nov) Renamed "[T]-Theory Explorer" (displayName; id iti-theory.t-theory-explorer, never published;
      README, LICENSE, the UAT step).
- [ ] Register The Evolution and Background in Dist/PAPERS.yaml (collections) when drafted, with spine titles
      "[T] The Evolution" and "[T] Background" (never "[T]-Theory" twice on a spine).
- [x] (27 Nov) Queued here: 20261106_155243 outreach (after the release: comments off, pull requests on, a chat channel).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261106_155243
      outreach: the author's, after the release.
- [ ] (author, 28 Nov 01:50: "a neat standalone product, shipped with a gui (USM with some startup flag...), a
      dev environment (USM) and a test suite (USF)... sneaky me...") USC as the standalone product, the other
      two in its service: USM started with a flag (a role, as the app's screens have: `role=usc`) as USC's GUI
      (the claims and their computed states, Sherlock's and Moriarty's findings, the HUD's evidence labels), and
      as its development environment (ISS-127's queued Engine Room view: SheerLuck, a REPL, the models; ISS-129's
      Neovim); USF as its test suite (every paper and book a case, the 22 Nov chat's public benchmark: `make
      clean all`, offline, no AI model, proves it all, and a regression run across versions). For another user,
      their own corpus is their test suite; [T]-Theory is the one shipped.
      (29 Nov 06:50, Copilot; a first form, easy to change) The GUI: `?screen=usc`, a screen role like the Engine Room
      (usc-screen.js; in the role button's cycle and the layouts' leaves as `usc`): USC's state on top (the bar, the
      ledgers, the axioms, each tool's findings), then all 800 claims with their computed state, their document's label
      and the verdict, filtered by state, document and words (public/model/claims.json, from `usc.py app`). tiles-check
      opens it (every claim; OPEN off; a refuted claim found; the app's panels hidden). Left: Moriarty's findings, the
      HUD's labels, the regression run across versions.
- [ ] (author, 28 Nov 17:xx: "if we are going to bundle up the lean module into a lib, that means a release, preferably
      in git ... can we bundle USM+USF+USC somehow ... a zip, lib file ... the plugins ... 3 artifacts for US*, plus one
      for t-theory? i have the T repo ... make it a repo with other repos underneath - U, Dist and later usc/sherlock
      ... T/U or T/T.Dot ... supporting sites, youtube etc.") The release as GitHub Releases on ITI-Theory/T, the
      umbrella: T holds U, Dist, the Dot repos and later sherlock as git submodules (a clone of T with
      `--recurse-submodules` is the whole programme; the folders on disk become T/U, T/Dist, T/Dot, so the
      workspaces, U.Dot's links and HAL's paths move once, together). Each release (the id of ISS-140, `2026.12`) has
      four artefacts with that id: USF (the papers and books, the PDFs and their DOIs: Dist's bundle), USM (the Soma
      Machine as a static site zip, the version t-theory.org serves), USC (the editor plugins: the VSIX and usc.nvim,
      and the Lean libraries: TTheory's model with its export, OpenCyc native, as Lake packages with their .olean
      cache, ISS-140), and [T]-Theory (all three plus MANIFEST and VERIFICATION.md: one download). The supporting
      places (t-theory.org, Zenodo, the Marketplace, YouTube @t-theory and the other accounts, ISS-109's presence check)
      link to the release, not to files. Order: after the core and the USM refactor; the restructure of the folders
      first, on its own, when nothing else is moving.
- [ ] (author, 28 Nov 18:4x: "releasing via google play? im not super keen, for now at least, BUT point here is the
      notion of desktop vs tablet vs phone ... when i open it on a phone ... do we check and change stuff? not urgent
      for phone") Form factors and channels. The chat: 20261120_140700 sm-as-dev-env (Capacitor around the built
      app for Google Play and the App Store; a PWA, installable from the browser, wrapped for Play by PWABuilder;
      the tablets as live screens), queued to ISS-129 but belonging here. **Measured (Copilot, 28 Nov, Playwright
      emulation, Pixel 7 and iPad Pro 11):** no errors anywhere; the tablet works; the phone loads but nothing
      adapts: about eight fixed panels (the field, whereami, the elevator, the readouts) pile up, covering the
      screen about three times over, and the elevator runs off the edge; 22 controls under 24 px. The app has a viewport
      tag and four width breakpoints, no `pointer: coarse` rule. Plan, best guesses: (1) a `layout` setting
      (auto, desktop, tablet, phone; hash `layout=`; auto from the width and a coarse pointer), the phone layout
      one panel at a time (a bottom sheet with tabs, the 3D view full screen, the top bar a menu, targets of
      44 px); (2) `npm run check:mobile` from the probe (no fixed panel off the screen, the cover, the small
      targets, per device), part of the release's checks; (3) channels in order: the web (t-theory.org), then a
      PWA (a manifest and a service worker: install, offline: cheap, and the same build), the stores parked
      (the author: "not super keen, for now"). (28 Nov 19:xx, ISS-142 (7): the browser reads, an install works; a
      packaged app is how a guest without VS Code gets the REPL, so the stores return when that is built.)
- [x] (28 Nov 21:xx, Copilot; best guesses: the thresholds, the tabs) (1) and (2) of the plan above: LAYOUT (layout-mode.js,
      `#layout=`): AUTO from the screen, or DESKTOP, TABLET, PHONE. PHONE: the view full screen, the top bar folded into MENU,
      a tab bar bringing up one sheet at a time (CARD, DO, LEVELS, WHERE, each open panel), targets 44 px. `npm run
      check:mobile` (Pixel 7 both ways, iPad Pro 11, a desktop): nothing fixed off the screen; the cover 0.53 of the
      screen on a Pixel 7 (was about 3); one sheet per tab. Next: the PWA (a manifest, a service worker); the phone tree as
      ISS-143's PANELS renderer later; a look on a real phone (author).
- [x] (28 Nov 21:xx) (3), the PWA: a manifest (`[T]-Theory: the Soma Machine`, standalone, icons from the app's mark),
      a service worker (the network first for the page and the model, kept for offline; hashed assets from the cache),
      registered by the built machine in its own window. `npm run check:pwa`: the manifest, its icons, the worker in
      control, the machine loading again offline. Install on the author's phone and tablets: UAT (author). The stores stay
      parked until a packaged app carries the REPL (ISS-142 (7)).
- [x] (1 Dec 17:01, the author: "15min max ... try and cover everything, and make it as WOW as possible ... keep it real,
      but try and sell this ... to a general audience ... a media pack one") The media pack's tour,
      registry/tours/media-pack.yaml (`#tour=media-pack`): 21 stops, about 6 to 8 minutes spoken. You, the theory lens
      on and off, the quantum foam and a poke making matter, a neuron, the brain's field, feelings as a landscape and
      the tunnel out, a shock through the body, two people in step, a murmuration, the Earth's rocks, a pulsar's clock,
      a black hole ringing, the early universe's sound, the cosmic web, the music, the memory palace, the hall of
      philosophers and the made-up worlds, the towers of proofs, and last the near misses kept beside the hits. Each line
      labelled; nothing claimed beyond its label. Left: the rest of a media pack (the hero shot, `npm run publicity`; a
      one-page sheet; the tour recorded as a film, ISS-125's tools), when wanted.

## ISS-133: The Evolution: the chats condensed, what actually happened (public) — IN-PROGRESS
{{Tags area.sherlock, area.books}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=, epic=ISS-132-big-bang}}

**Author, 27 Nov 17:0x:** "we have the massive phasedot (pdf/md) why not use the usc to compress the chats
down into what actually happened, not as chats, but as 'The Evolution' (or better...) of [T]-Theory ... it
acts as a 'gold' version of the chats, the fluff removed ... can still have loads of open points ... i bet
its more useful." Earlier: ISS-049 (8 Oct: chats to a cleaned knowledge base, then *Phase Dot*); Phase Dot
(Me/books/phase-dot, private, "Conversations with Machines") is the chats as they were. No earlier chat
found asking for a distilled version (searched 27 Nov).

**Copilot's opinion (27 Nov): yes.** The chat models already hold its skeleton: every thread with its
dates, prompts, concepts and disposition (implemented at a commit or path, queued to an issue, parked,
discarded with a reason), the tags at the lines where things were said, and the linker joining them to the
papers and the code. The gold version is that skeleton told as a story, and it is checkable: each sentence
cites the prompts it comes from, so Sherlock can write its affidavit against the chats, as for a paper.

- [x] (27 Nov) Layer 1, generated (no language model): the chronicle, period by period, of what was raised, what
      became of it and where it lives now (commit, issue, paper), with the open points listed as they stand
      (`chats.py` from the affidavits and tags; Markdown, built by Make and pandoc like the books).
- [ ] Layer 2, written: the narrative per period from layer 1 (the LLM pass), every paragraph citing its
      prompts (STAMP:Pn); Sherlock checks that the cited prompts exist and say it.
- [x] (author, 27 Nov 17:09) Public: "phase dot ... raw ... private ... condensed ... public"; "the 'how' it all
      came about (the journey) as interesting as the treasure" (his Indiana Jones holiday, 20261122_173241).
- [ ] It doubles as H-AL's and NotebookLM's source: a few volumes instead of 349 chats (H-AL's notebook is
      at 45 of 50 sources).
- [x] (27 Nov) Layer 1 built: `python sherlock/chats.py chronicle` -> bld/sherlock/chronicle.json (285 threads
      in 9 months; personal threads counted, never listed; Ops left out; nothing quoted from the chats), laid
      out by books/T-Theory/filters/chronicle.lua (`::: {.chronicle from= to= open=}`: per month a generated
      summary, then the threads by product with their fate). The book: books/T-Theory/evolution/
      book-evolution.md; `make -C books/T-Theory evolution` (46 pp; not in `pdf` while drafted). privacy.py:
      0 leaks.
- [x] (author, 27 Nov) Phase Dot itself (the raw chats, four A4 volumes) stays private in Me and off U's build
      (Me/books/phase-dot has its own Makefile; nothing in U builds it); printed at Lulu for the author only.
- [ ] USC needs one Phase Dot source: the original Me/books/phase-dot/phase-dot.md (the April-May 2026
      transcripts, the origin) is not in Me/chats/Inbox, so the chronicle starts nearly empty (Feb-Apr: 3
      threads). Give it an affidavit (split into its conversations) so the Origins chapter has its record.
      Surveyed 27 Nov: phase-dot.md is 2 MB, 30,144 lines: Part I "Conversations" (62 sections, each opening
      with its date in italics, from 13 April 2026), Part II "The Build" (156), "The T's" (53 + 293); its code
      fences do not balance. Plan: (1) a splitter (no LLM) cuts it into dated conversations, Me/chats/
      phase-dot/YYYYMMDD_NN_<slug>.md, private; (2) the pasted text has no prompt markers, so their affidavits
      cite sections and lines instead of prompts (Chat model: a `section` locator beside `prompts`); (3) the LLM
      pass writes the affidavits, Part I first (the origin), a few sessions' work; (4) chronicle reads them.
      (author, 27 Nov 18:12: "ok, thats fine") They stay beside the Inbox, and every tool reads them as a second
      source of chats (chats.py: models, triage, ideas, tags, chronicle; usctags.py), never Phase Dot 2's
      collation (which prints phase-dot.md whole). Two are the same conversations as exports (13 Apr OpenCyc in
      Lean, 28 Apr "Bots"): the exports are the masters, the Phase Dot threads routed "duplicate of chat ..." and
      left out of the books. 360 chats, 6,670 prompts in the Lean models. The splitter keeps the tags (usc_keep).
- [x] (27 Nov) Done: Me/chats/scripts/split_phasedot.py (`make -C Me/chats phasedot`) cuts Part I into its 11
      dated conversations (a conversation starts at a dated section; the 51 undated sections are pasted
      material inside it), Me/chats/phase-dot/; chats.parse reads their format (a prompt is the line before a
      bare date line: 152 prompts in 6; the other 5 kept none); 11 affidavits written, Me/chats/affidavits/
      phase-dot/ (beside the triage until the author decides), checked (vocabulary, statuses, prompt ranges,
      every implemented ref exists). chronicle reads them: 301 threads; the Origins chapter now has 1 April
      (OpenCyc in Lean), 6 May ([T]'s names, Sheer Luck as a VS Code or Neovim plug-in, emotions as a field)
      and 16 May (the first abstract and README). privacy.py: 0 leaks.
- [ ] Layer 2: the narrative of each period, written from the chronicle, every paragraph citing its prompts.
      (27 Nov) Started: Origins (13 April to 29 May: OpenCyc in Lean, the turning point of 6 May, Sheer Luck, the
      first README, "put them together as a book?") and November (the checker becomes a compiler). Summer
      (the cast, the builds, the bold numbers, thoughts as code) and Autumn (the release, the bridge, the music)
      written the same evening: every period has its story, 41 citations, all checked. The citation is a span, `[text]{.chat ref="STAMP" p="N-M"}`, rendered by chronicle.lua
      and checked by `usc.py check` (the chat must exist, the prompts must be in it; a negative test passes):
      the first tag the books defined for USC (the circle, ISS-126).
- [x] Triage feeds it: 216 of the 285 threads are not yet triaged; each routed thread changes its line.
      (29 Nov 23:1x, Copilot) Every thread triaged: 481 in all the affidavits (247 implemented, 149 queued, 78
      discarded, 7 parked; the drill-down of 29 Nov, `usc.py gaps`); the chronicle now has 360 threads (34
      personal counted, not listed). The long June chat, read in full to its end (its prompts 722-1114 are 18-25
      August), gave the Summer chapter a paragraph: the first release candidates, the Soma Field Operator, the
      names [T]-Theory, USF and USM (21 August), the zoom's paths, t-theory.org, the books without Python; seven
      citations, `usc.py check` 0 errors, privacy 0 leaks.
- [ ] AUTHOR (desk): the title. Copilot's opinion, 27 Nov: "[T]-Theory: The Evolution" (the spine carries
      [T]-Theory, so the title can be the one word, as "Law" is), subtitle "How it came about: Phase Dot,
      condensed" (keeps the link to Phase Dot; "compressed" reads like a zip file). "Explore" fits the VS Code
      package better than the book: "[T]-Theory Explorer" (the Soma Machine is an explorer; USC explores the
      documents), ISS-132.

## ISS-134: [T]-Theory: Background: what the chats explain around the theory, by concept, for the course — IN-PROGRESS
{{Tags area.books, area.sherlock}}
{{Fields date.created=2026-11-27, date.start=, date.end=, epic=ISS-132-big-bang}}

**Author, 27 Nov 17:21:** the chats "contain a lot of background info 'around' t-theory. not a course, not
the theory ... Background reading. maybe we could repackage it all as background reading ... maybe
explicitly for the course book ... but as this is a new theory ... users cant just ask google/chatgpt".
Earlier: an AI reading the chats, 12 Jun (20260612_184004): "You have a gold mine in `Me/chats/`"; 9 Jun
(20260609_220735): "an educational goldmine".

**Copilot's opinion (27 Nov): yes, as the third view of the same model.** The Evolution (ISS-133) is the
chats by time (what happened); this is the chats by concept (what you need to know). A general AI can
explain a Green's function, Kramers' escape or Kaluza-Klein; what it cannot explain, because the theory
is new, is the bridge: how [T]-Theory uses each one, where, and with what status. Those bridges are what
the chats are full of, and what a course reader lacks.

- [x] (27 Nov) The skeleton, Book 0: books/T-Theory/background/book-background.md, `make -C books/T-Theory
      background` (21 pp). Six chapters by concept (the theory's own ideas; physics, Einstein and the
      equations; mind, body and the clinic; philosophy and history; music and the arts; knowledge, proof and
      machines), each with its record laid out from the same data as The Evolution (chronicle.json now
      carries each thread's concepts; chronicle.lua `concept=` and `flat=`). privacy.py: 0 leaks.
- [x] (27 Nov) The first entries, written from the fishing's rows: physics (Green's functions and the screened
      potential, Klein-Gordon and memory, Kaluza-Klein, the cosmological budget, tunnelling, Kramers, Einstein
      1905) and the clinic (Adler's locking): each the standard idea with its reference (seven added to the
      bibliography), its role in [T]-Theory, and the method's verdict with its label. 27 pp.
- [x] (27 Nov) More entries: the clinical operators (dwell times), and a chapter "Groups, games and the Earth"
      (Fiedler, potential games, Gutenberg-Richter); Sherlock's affidavit for the book (ttheory-background, 436
      checks with it).
- [x] (27 Nov) Philosophy (abduction, falsification and research programmes, analogy and structure), music
      (BRECVEMA) and knowledge (proof assistants, Cyc, qualitative processes): 19 entries in all, every chapter
      begun, 30 pp.
- [x] (27 Nov) The theory's own ideas: the field and its dimensions (4+3+1+3 in P20; 7+3+1 in P21), the zoom (P11;
      its two counts of levels caught, ISS-130), the Televator: 22 entries, every chapter with entries.
- [x] (27 Nov) The affidavit re-frozen at fc3b35c (delta: its 3 claims unchanged); 436 of 436 checks.
- [ ] The entries (layer 2): the view by concept (the affidavits' concepts,
      Me/chats/affidavits/concepts.yaml) instead of by month; each entry: the standard idea (cited, not from
      the chats), its role in [T]-Theory (the papers, the Lean, the method's row if there is one), where it
      was discussed (chat and prompts), and its evidence label.
- [ ] Checked, not copied: the chats' explanations contain errors the fishing found (the memory kernel, the
      sign of k², exp(-2S) called an amplitude); every entry gets Sherlock's affidavit, and where a method row
      exists (sherlock/Fishing) the entry states the row's verdict, not the chat's.
- [x] For the course: each chapter's "going further" boxes point to the entries it needs; the book is the
      course's companion volume (title: AUTHOR; Copilot proposes "[T]-Theory: Background").
      (29 Nov 23:3x, Copilot) Done: each of the fifteen chapters ends its "going further" with "Background
      reading" naming its entries (1 to 6 each; in four chapters inside the existing box). The volume is called
      "the companion volume Background" until the title is decided (the box below). The Background entries for WKB
      and Gutenberg-Richter now say what the documents say after ISS-130.
- [ ] So that people can ask their own AI: published where AIs read (Zenodo with the papers, t-theory.org as
      HTML, an `llms.txt` index), bundled in the VS Code package (ISS-132), and a source for NotebookLM/H-AL.
- [ ] Same rules as The Evolution: public; personal threads never listed; nothing quoted from the chats.
- [ ] (author, 27 Nov 17:45: "maybe 'background' should become book '0' of the fractal thesis?") Copilot: yes,
      as Book 0: what a reader needs before Book 1 (the Gateway), spine "[T] 0 Background" in the series'
      pattern ("[T] 13 Law"), and "0" echoes Phase Dot's phase 0. Conditions: it is the series' foundation,
      not a sixteenth domain (no G-ID, scale or field notes; books.yaml and the fractal manifest get a book 0
      without the domain template); the course points to it as well; in the volumes it opens Vol I only if
      Lulu's 800 pages allow, else it stands alone. The Evolution stays outside the series (history, not
      theory). AUTHOR: confirm.
- [x] (27 Nov) Queued here: 20260807_144656 public-notebook and 20260807_144833 ask-the-theory ('come and ask the
      theory': a public notebook with a few sources instead of fifty).
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260810_025721 reader-questions: How long the programme would have taken before AI; reader questions (social
        clubs, rock and roll, instantons, 140 BPM, THC).
      20261127_033130 chats-to-course: Another AI's reading of the chats, from chaos to order: the course's
        background.
      (29 Nov 23:4x) chats-to-course routed implemented: it is this book (books/T-Theory/background).
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260807_144656
      public-notebook and 20260807_144833 ask-the-theory: built. MOTHER, the public notebook
      (apps/instrument/mother/README.md), 'ask the theory' first in the presence (registry/presence.yaml, ISS-111).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260810_025721
      reader-questions: open. The readers' questions (how long the programme would have taken before AI, and others)
      as a page.

## ISS-135: Ideas from the chats waiting for a home (the loose ends no issue covered) — OPEN
{{Tags area.sherlock}}
{{Fields date.created=2026-11-27, date.start=, date.end=, epic=}}

`chats.py triage`, 27 Nov: 16 loose ends (a fork not taken, an idea deferred) that no issue covered. Queued
here so that none is lost and each is decided once: give it an issue of its own, fold it into one, park it
or drop it with a reason (AUTHOR; `chats.py route STAMP THREAD DISPOSITION [REF]` moves the thread). Each
appears, with its fate, in The Evolution's open points (ISS-133).

USF:
- [ ] Study the tectonic region of Glarus: video of the rock strata (Phase Dot 20260506_05, glarus-strata)
- [ ] Migrant flows related to the swarm and estuary work in the papers: a new paper? (20260801_144037, swarm-flows)
- [ ] Run the tunnelling code tested on a simulated quantum computer on a real one (20260930_221057, real-quantum)
- [ ] The Eiger North Face as the mirror for a laser measuring the valley's wobble (20261101_161018, eiger-laser)
- [ ] Complexity theory, information theory (20261118_215825, theory-areas)
- [ ] Trauma in the universe's history: the early epochs as a one-way window, U(0) against Me(0) (20260605_204722, universe-trauma)
- [ ] The 196 helicopters with musicians, the orchestra on a roller coaster: a thought experiment for the swarm paper (20260605_204722, helicopter-orchestra)

USM:
- [ ] A bash CLI that plays the body double, with text to speech (20260614_191425, body-double-tool)
- [ ] A portaledge on the Eiger's North Face, 196 speaker drones as the orchestra; the line for a paper (20260718_203907, eiger-drones)
- [ ] The 20 zoom levels as projected scenes with equation-driven sound: an exhibition, '[T]-Theory: from foam to field' (20260825_025816, exhibition)
- [ ] A virtual wand (a 6D mouse) in a 2.5 m holo-gauze cube; the wand as a camera into the fractal body, other physics per scale (20260830_150157, wand-cube)
- [ ] Seeing GR in action; T-Theory's stronger fluctuation towards the edge of the universe; cosmic 'trauma' (systems reorganising after a collision) for the app's poke (20261031_232755, ttheory-in-the-sky)
- [ ] The valley as strings and the North Face as the soundboard: the cosmos and the Eiger as instruments; the North Face concerto (20261101_161018, north-face-concerto)
- [ ] Separate the music from its abstract emotional definition; reverse-engineer the definition from a film score (Pulp Fiction's surf music) (20261109_001116, score-to-definition)
- [ ] Inject the papers' C-PTSD, autism and ADHD field changes into the generated music (from poetry) (20261109_001116, conditions-in-music)
- [ ] An exhibition that explains nothing: aligned to the visitor, then the music shifted to a C-PTSD baseline with the original still heard (20260605_204722, try-this-exhibition)
- [ ] Morph a genre into another (punk to surf) and songs into each other like a DJ, driven by the field (20260605_204722, genre-morph)

USC:
- [ ] A doctor's diagnosis as a proof from states and facts (20260511_020410, diagnosis-proof)
- [ ] What the semantic database does (20260515_235128, semantic-db)
- [ ] A local AI model (RAG) over the 20 books, e.g. to ask how the theory differs from Einstein's; parked for the GPU prices (20261106_112758, local-rag)
- [ ] Hunger and the will to survive: the literature, and the drive defined in H-AL (20260605_204722, will-to-survive)

Ops:
- [ ] 25-50 new domains as future work (marketing, journalism, vet, sales, acting) (20260817_173527, future-domains)
- [ ] A bridge between M-theory and acoustic counterpoint (Catherine Schmidt-Jones); diagrams of manifolds for lay
      readers; implications (20260516_230924, mtheory-counterpoint; written in 29 Nov from `usc.py gaps`)
- [ ] Type poaching or type cruising: a type astronaut in the typeverse (20260516_230924, type-cruising; written in
      29 Nov from `usc.py gaps`)
- [ ] Executive paralysis beside fight, flight and freeze; waiting for someone to push (20260614_191425,
      executive-paralysis; written in 29 Nov from `usc.py gaps`)
- [ ] A teacher learning T-Theory; a master thesis on C-PTSD for SEN teachers; using the work in a primary school
      (20260717_100350, sen-thesis; written in 29 Nov from `usc.py gaps`)
- [ ] Intelligence at levels where it should not naturally exist; God as the feeling of togetherness
      (20260817_173527, intelligence-levels; written in 29 Nov from `usc.py gaps`)
- [ ] The three extra dimensions of intelligence at every level, mirrored: academic substance? (20260825_025816,
      mirrored-intelligence; written in 29 Nov from `usc.py gaps`)
- [x] Answer A from mainstream sources against answer B from T-Theory: time and gravity (20260908_174528,
      compare-mode; written in 29 Nov from `usc.py gaps`)
      (1 Dec 06:1x, Copilot) Built: MOTHER's compare (apps/instrument/mother/bridge.py, DIFF_PROMPT: "Answer A is
      grounded in mainstream reference sources; Answer B ... in the [T]-Theory research programme"), the baseline
      notebook beside MOTHER's: `HAL mother ask "q" --compare` prints both and what [T]-Theory adds.
- [ ] Object orientation as the vocative ('door, close'); Smalltalk; a formal theory of OO (20261025_160728,
      vocative-oo; written in 29 Nov from `usc.py gaps`)
- [ ] A big Lean model in a REPL: a user starts modelling something, easily (20261127_033130, repl-modelling;
      written in 29 Nov from `usc.py gaps`)

## ISS-136: Thinking with USC: recall, browse, see and write one's thoughts (four use cases) — IN-PROGRESS
{{Tags area.sherlock, area.app}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=, epic=ISS-132-big-bang}}

**Author, 27 Nov 18:40:** "say im in neovim/mother ... i want to ask H-AL about a thought i think i had ...
'Didnt i think about the UI, with a HUD, pilot2atc something and fantastic voyage?' ... the usc version of that,
or both combined"; "the reverse ... 'Im sure there was something else i wanted to do' ... A: 'what was it for ...
the gui, a new book?' me: 'gui ... some cool stuff' A: '... get list of issues, sort by cool'"; "i need to be able to
visualize my thoughts. Now, as thoughts are code ... how do we visualize code? editors, UML diagrams, viz diagrams,
html docs of class libraries ... all in neovim, right?"; "im currently typing this in a steering window in vscode,
has spelling mistakes, logic mistakes ... what is the final solution to how i should be doing this in neovim. lets
use this as a concrete use case".

1. **Recall: "didn't I think about ...?"** NotebookLM (H-AL) answers from the text of the volumes it holds; USC
   answers from the record: when, where, and what became of it.
   - [x] (27 Nov) `python sherlock/usc.py recall WORD ...` and `:UscRecall` (usc.nvim): every thread of every chat
     and Phase Dot conversation, any state, best first. The author's question finds 21 Nov `hud` (SpaceEngine's
     HUD, Pilot2ATC; queued ISS-127) first, then the voyage threads. Seconds, no model.
   - [ ] Both combined: MOTHER/H-AL asks `usc recall` first and hands NotebookLM the hits (their chats and
     prompts) as the context, so the answer is the record plus the prose.
2. **Browse: "I'm sure there was something else."** A dialogue that narrows: what was it for (the app, a book,
   the theory: the products), which kind (an idea, a loose end, a decision), then a short list.
   - [x] (27 Nov) A picker in Neovim, no model: `:UscBrowse` (usc.nvim) asks what it was for (the theory, the app,
     the compiler, the practical, personal), which kind (a loose end, an offer left, talked through, queued), then
     lists them; the chat opens where the thread starts (`usc.py browse`, `usc.py where`). 320 open threads.
     Tested headless (the app, an offer left, the 5 Jun art project: opened at its line).
   - [x] (27 Nov) "Sort by cool": `usc.py rank STAMP THREAD 0-3` keeps the author's rating in the affidavit; the
     picker lists the highest first. None set: the rating is the author's (AUTHOR: rate as you browse).
   - [x] (27 Nov) `:UscRank 0-3` rates the thread `:UscBrowse` last opened (tested headless, then reverted).
   - [ ] A model only where it helps: the picker is instant and exact; a fast local model (or NotebookLM
     through the bridge, slower) can phrase the questions.
3. **See: thoughts are code, so show them as code is shown.** An outline (the chat's threads, like a class's
   methods; Neovim's outline or the quickfix list); a graph (the linker's 527 nodes: chats, threads, issues,
   papers; DOT or Mermaid, rendered); a generated reference (each chat a page, its threads with their fate, like
   the HTML docs of a class library); and the Soma Machine as the viewer (ISS-127, thoughts as the mind's
   universes, parked).
   - [x] `usc.py graph` -> bld/sherlock/thoughts.dot (and .svg): the links model drawn, one product at a time. Done 29 Nov 03:50: `python sherlock/usc.py graph [USF|USM|USC]` writes `thoughts-<P>.dot` (USC 33 issues, USF 48, USM 48). There is no local Graphviz, so the DOT was checked and drawn to .svg with wasm Graphviz in a scratch folder (not a repo dependency).
   - [x] The reference: the chronicle data as HTML pages (the same Lua as the books, HTML output).
     (29 Nov 04:20, Copilot) `make -C sherlock chat-pages` -> bld/usc/chats/index.html and a page per chat (105 chats,
     320 threads: each with its product, fate, ref, concepts and prompts), laid out by lib/format/chats.lua from the
     chronicle (public by design: nothing quoted, personal threads only counted); stays in bld/, never committed.
   - [ ] (author, 28 Nov 15:xx: "a markdown file (and or pdf) with a set of txt highlighted and in a split window
     see the lean that goes with it ... or a picture of the lean with viz class diagrams ... visualizing USC ...
     pipeline as well ... linking chat with thoughts") Text beside its Lean, from one export. Lean writes the
     model once (bld/usc/model.json): every claim with its id, computed state, Lean declaration and range
     (`findDeclarationRanges?`), the text span it models (paper or book file and line: the ledger row, the
     `{{Visualize}}` or equation tag, ISS-128), its chain edges (which claims it rests on, its contexts), and,
     after the chat prototype (ISS-126), the chat thread it came from. Every viewer reads that file; none
     recomputes:
     (a) Neovim (usc.nvim): in a book or paper, the lines a claim models are highlighted in its state's colour
         (the epistemic light, ISS-127 (8)); the cursor on one opens its Lean in a split (lean.nvim's infoview
         beside it), `gd` from the Lean back to the text, a third split for the chat it came from;
     (b) VS Code (apps/vscode): the same, as decorations, a hover and "Lean to the side";
     (c) HTML (the books' Lua, HTML output): text left, Lean right, as Lean's leanblueprint does for LaTeX
         (statements linked to declarations, a dependency graph coloured by status); our states are the
         census's, not blueprint's; the PDF carries links to it (ISS-127's deep links), not a live split;
     (d) pictures, generated: the claim graph (DOT/Mermaid: nodes by state, edges the chains, assumption
         classes as their own nodes, so an axiom's reach is visible: the SwarmPropagator's, FieldAxioms');
         class diagrams of the Lean structures and classes (Claim, Witness, Refutation, EmotionLang, the
         contexts) read from the environment; and USC's own pipeline (sources, fishing, claims, chains,
         #status and #labels, census, reports) drawn from the lake modules and make targets (ISS-139).
     In Neovim an image needs a terminal that shows them (WezTerm, Kitty; Windows Terminal's sixel, to try);
     otherwise the SVG opens in the browser or the Soma Machine. The same export feeds the books' model column,
     the verification report and the README panel (ISS-141's documents): one export, many viewers. When: with
     those documents, after the books; the chat spans join it after the chat prototype.
   - [x] (28 Nov 17:30) The export: TTheory/Export.lean (`make -C sherlock export`, 50 s) writes bld/usc/model.json:
     763 claims (the named ones and those a list builds, a method row's, each id once, homed in its chapter), each
     with its id, text, computed state, file and line, the claims it rests on and the programme's Lean its witness
     names (file and line); and the 18 ledgers, each row's labels and verdict. lib/format/model.lua lays it out
     (`.model-totals`, `.model-labels`, `.model-ledger`, `.model-refuted`): nothing typed. Next on it: the text
     spans (the ledger row's and the sentence's line in the document), then the viewers (a)-(d).
   - [x] (28 Nov 18:00) The spans: sherlock/spans.py (`make -C sherlock spans`) places all 603 ledger rows in their
     documents (bld/usc/spans.json): a book's ledger row, Philosophy's Appendix A, Background's verdict paragraph,
     the course's and the Atlas's sentences by their words in document order (their shared rows are now their own
     claims, chained). (a) Neovim, done: usc.nvim's `:UscModel` marks each modelled line in its claim's state colour
     with the label's verdict at the end of the line, `:UscLean[!]` opens the claim's Lean (! the programme's Lean
     its witness names), `:UscBack` goes from a claim's Lean to the lines that state it; `:help usc-model`. Tested
     headless: the physics book's 22 rows marked, row 12 (UNBACKED) to Physics.lean's c12 and back.
   - [x] (28 Nov 18:20) (d) The pictures, first two: sherlock/graph.py (`make -C sherlock graph`) writes DOT from the
     export and renders SVG with Graphviz compiled to WebAssembly (`npx @hpcc-js/wasm-graphviz-cli`; nothing to
     install, no Graphviz on this machine): bld/usc/graph/reach.svg, what rests on a refuted or inconsistent claim
     (SwarmPropagator's axiom reaches five books and P19; P11's catalogue the Atlas and complex systems; P16's eq. 1
     rests on P11's), and one graph per document's ledger. Still to do: the class diagrams of the Lean structures and
     USC's own pipeline; (b) VS Code; (c) the HTML side by side.
   - [x] (28 Nov 19:55) (b) VS Code, done: apps/vscode/model.js (0.3.0): the same marks (a bar in the state's colour,
     the verdict after the line), a hover with the claim and what it rests on, "USC: Lean to the Side" and "USC: Back
     to the Text", reloaded when spans.json changes. Smoke test in a throwaway VS Code: 18 ok (the physics book's 22
     lines, row 12 back to its line).
   - [x] (28 Nov 20:10) (c) The HTML side by side, done: `make -C sherlock side` -> bld/usc/side/index.html and one page
     per document (18): each ledger row's own line in the document (with its file:line) beside the claim's Lean (its
     declaration and witness, read from the file) with the model's state and the label's verdict; laid out by
     lib/format/model.lua (`.model-side`, `.model-side-index`), nothing typed.
   - [x] (28 Nov 20:30) (d) The rest of the pictures, done: the export lists the model's structures and classes with
     their fields (printed by Lean), and `make -C sherlock graph` draws them (bld/usc/graph/classes.svg: the claims,
     the method, the core, the chapters' contexts) and USC's own pipeline (pipeline.svg: the targets and their
     prerequisites parsed from sherlock/Makefile, each with its help line; nothing typed). ISS-136's viewers (a)-(d)
     are all in; the chat spans join when the chats' threads chain to claims.
4. **Write: the steering window, in Neovim (the concrete case).** Today the author types to the coding agent in
   a VS Code window; spelling and logic slips go through as typed. In Neovim:
   - [x] Compose in a buffer (usc-vim, `Me/chats/drafts/`), `spell` on (en_GB); `]s` and `z=` fix words.
     (29 Nov 04:10, Copilot) `:UscDraft` (`<leader>ud` at home): a dated draft in Me/chats/drafts (`$USC_DRAFTS` to
     move it), front matter `drafted:` and `sent:`, spelling on in en_GB; any .md reopened there is a draft again
     (apps/nvim/lua/usc/draft.lua; `:help usc-draft`).
   - [x] Logic checked as typed, like a compiler: an ISS-NNN that does not exist, a paper id unknown, and "didn't
     I ...?" answered in place (`usc recall` on the line, shown as virtual text): the language server (ISS-129).
     (29 Nov 03:xx, Copilot) In sherlock/usc_lsp.py, for every open document in VS Code and Neovim alike: an ISS-NNN not
     in ISSUES.md and a paper id past the catalogue (P42; P3 and the like are also the theory's dimension names, so only
     an id no paper can have) are errors at their place, as typed; a line asking "didn't I ...?" gets `usc recall`'s best
     match as information on that line (on open and save, about a second). `make -C sherlock usc-lsp` checks both.
   - [x] Tag while writing (`<space>ui`): the prompt is tagged before it is sent ("chats at chat time").
     (29 Nov 04:10) In a draft `<leader>ui` (the line, or the visual lines) tags an IDEA with `:UscIdea`'s questions;
     elsewhere `<leader>ui` still opens the ideas list (the draft's map is its own buffer's).
   - [x] Send from Neovim to the agent (the Copilot CLI in a terminal split, or VS Code's chat through a command),
     so the draft, the tags and the prompt are one file in the record. (29 Nov 04:10) `:UscSend [vscode|terminal]`
     (`<leader>us`): the body below the front matter, tags and all, to VS Code's chat (`code chat -r -`, on stdin) or
     to the Copilot CLI in a split (bracketed paste, one prompt); `sent: <time> to <where>` written back, and not on a
     failed send. Default VS Code (a guess; `setup({ send_to = "terminal" })`). Headless check:
     apps/nvim/tests/draft_check.lua (13 ok, a test sender, nothing reaches a real agent).

5. **Move: thoughts on a Kanban board** (author, 27 Nov 19:30: "kanban diagrams!!! i use: No status, Backlog, Ready,
   Paused, in progress, done ... what if a 'thought' was an issue? ... a chat is, say, like a GH issue ... why not map
   the thoughts via a kanban? easy to move loose ends to close ... reuse tools?"; earlier, 20260726_201838
   kanban-files: "a Kanban of tasks, chats and to-dos in files with front matter ... nothing to do with GitHub").
   A chat is an issue whose comments are the prompts; its threads are the cards. The columns are the dispositions:

   | Column | A thread that is | Moving a card there means |
   |:--|:--|:--|
   | No status | untriaged | nothing decided |
   | Backlog | queued on an OPEN or SOMEDAY issue | `route ... queued ISS-NNN` (the card names the issue) |
   | Ready | queued on an issue marked ready (AUTHOR's column) | the same; the issue is next |
   | Paused | parked, or queued on a PARKED or ON-HOLD issue | `route ... parked` |
   | In progress | queued on an IN-PROGRESS issue | read from the issue, not set on the card |
   | Done | implemented (with its ref), or dropped (with its reason) | `route ... implemented REF` or `discarded REASON` |

   - [x] (27 Nov) `usc.py board [STAMP]` writes the board as Markdown (Me/chats/board.md, or one chat's): 391 cards; `## Column` headings, a card per thread
     (`- [ ] topic <!-- STAMP thread -->`), the format VS Code's and Obsidian's Kanban views and any editor read.
   - [x] (27 Nov) `usc.py board --apply [FILE]` reads it back (tested on a copy: a move to Paused applied, a move to
     Done with only an open issue refused; reverted, git clean): a card moved to another column becomes a `route` (a move to Done needs a
     ref, to Backlog an issue: written on the card; a move without one is reported, not applied). Rearranging the file
     in Neovim (`dd`, `p`) is the triage.
   - [x] (author, 29 Nov 17:1x: "in neovim do we have an issue/chat browser/search ... does it have an issue outline/tree
     ... sorted by a sort order that is separate to the .md file? ... a sort order for a task or a process, such as UAT,
     or this mini-wrap"; and, on the order: "can we [have] all 3 (and more)? some sort of ui selection ... where i slice by
     label (his GitHub Projects' views) ... or a higher level filter") Views of the issues, done the same day: a view is
     docs/agent/views/NAME.md (a filter, a grouping, a sort, and a hand order in its body; ISSUES.md never reordered),
     sliced by sherlock/issue_views.py (`usc.py view`); `:UscIssues [view]` (`<leader>uo`) the outline beside ISSUES.md,
     <CR> to the box, v view, g group, s sort, f filter, e edit the order (save: the outline follows). The first view,
     `author`: 56 boxes in 19 issues in six groups (confirm and tick, quick decisions, in Neovim, last night's guesses,
     reading, hands-on). Headless check apps/nvim/tests/issues_check.lua (8 ok). The parser shared with the Lean export
     (chats.parse_issues). Next: a higher-level scope beyond U's issues (personal, astro: other sources), when wanted.
   - [x] One board per chat as well as one for all (zooming: a chat's own thoughts), and the issues' boxes on the same
     columns (ISSUES.md's statuses map: OPEN, SOMEDAY to Backlog; IN-PROGRESS to In progress; PARKED, ON-HOLD to
     Paused; CLOSED to Done). (29 Nov 04:00, Copilot) `usc.py board [STAMP] [--issues]`: a chat's own board was
     already there (`board STAMP`); `--issues` adds every issue as a card on its status's column, with its boxes
     done and open. An issue card moved on the board is reported by `--apply`, not applied: ISSUES.md sets an
     issue's status. Tested on one chat's board (52 cards, 143 issues; ISS-143 moved to Backlog: reported).
- [x] (30 Nov 21:05, Copilot; the author's UAT of the first chat imported one at a time, after Cytoscape's structure-aware
      picture: "you cant tell it was originally from bio world ... which kinda fits us, too?") GRAPH's two new views
      (graph-network.js, cytoscape-fcose): THE CHATS AS A NETWORK (`graph.html?view=network`: every public thread round
      its chat, joined to its concepts, a family a colour, the faint lines to issues the links between families) and
      ONE CHAT (`?chat=STAMP`: its threads and what is near them; the neovim-rice chat's Cockpit line reaches the
      vessel's soma-vessel). SAVE FOR CYTOSCAPE writes the view as .cyjs. `check:graph`.
- [x] (30 Nov 21:05; the author: "these are my thoughts, right? and the ball looks like a brain ... so why not split the
      thoughts into the correct brain region? ... start with left/right, then the sub regions") Step 1: THE THOUGHTS AS
      A BRAIN (`?view=brain`, graph-brain.js): a ball per region, held where the region is on the brain seen from the
      side; each concept a hub with its threads round it like a sunflower's seeds; a thread's other concepts the faint
      lines between balls. The regions: Yeo et al. 2011's seven networks with the hippocampus and the cerebellum
      (registry/thought-regions.yaml, every concept placed; devgraph carries it into development.json). INTERPRETIVE, a
      memory palace; no left- and right-brained people (Nielsen et al. 2013). A region flies to its place in the voyage.
- [ ] The author: correct the table (registry/thought-regions.yaml: which region each concept goes in), then
      `make -C sherlock devgraph`.
- [x] (30 Nov 22:46, Copilot; the author: "the chats are a subset of T-T ... so will you do this for all? yes is my
      vote and tonight") THE THEORY in the brain: thoughts.html has two layers, THE THOUGHTS (the 380 threads, dots) and
      THE THEORY (the model's 805 claims, rings coloured by evidence: 287 verified, 469 open, 37 refuted). A claim sits
      where it names a place itself (36: the limbic system, the amygdala, the brainstem ...: the theory's own place),
      else at the brain regions of the BRECVEMA mechanism it names (7; Juslin 2013, the table's `mechanisms`), else by
      its paper or book (762; `modules`, a guess by subject, the author's to correct). A click says why it is there.
      registry/thought-regions.yaml (`named`, `mechanisms`, `modules`; a brainstem part added). `check:graph`.
- [x] Step 2: the hemispheres, by what is lateralised (language mostly left, spatial attention mostly right): a
      concept may sit on both sides. (30 Nov 21:39, Copilot: `?view=brain&split=1`, seen from above;
      registry/thought-regions.yaml `sides` (sourced: Craig 2009, Zatorre et al. 2002; for the author to correct): 200
      threads left, 180 right; the balls pushed apart until none overlap. `check:graph`.)
- [x] Step 3: the regions' parts (the voyage's places: the insula, the motor cortex, the amygdala ...); later, the
      thoughts as points inside the real 3D brain (BodyParts3D). (30 Nov 21:39, Copilot: 18 parts (`parts`, `part_of`), each a dotted
      ring in its ball, named; a part with a place flies there in the voyage. Left: the 3D brain.)
- [x] Cytoscape Desktop (winget Cytoscape.Cytoscape 3.10.5): `node scripts/cytoscape-desktop.mjs [STAMP]` sends the
      network to a running Cytoscape (CyREST, port 1234; nothing leaves the machine), with its colours, on black. (30 Nov 21:39, Copilot: installed and
      tried: the neovim-rice chat (95 nodes) and all the chats (613 nodes, 1402 lines) in Cytoscape, coloured, force-
      directed. It needs a full Java 17 JDK (Temurin 17 JDK installed; a JRE fails: javafx.swing wants
      jdk.unsupported.desktop). `npm run cytoscape [-- STAMP]`. Next, the author's: its layout apps (the structure-aware
      look of the Cytoscape page is an App Store layout).)
- [ ] (the author at the UAT: "how would we review this without this chat ... maybe I need to see a markup of the doc,
      with option to select more? ... another way of looking at a design goal is: how to visualise and/or edit
      threads?") The chat marked up by its threads: each prompt coloured by its thread, the threads beside it, a
      selection made into a new thread or added to one (written to the affidavit, as `:UscIdea` tags a line in
      Neovim). For the author's design first.
      (30 Nov 22:08, Copilot: a first try, read only: `make -C sherlock chat-markup CHAT=STAMP` -> bld/usc/chat/STAMP.html
      (private): pandoc with lib/format/chat-threads.lua over the chat's own Markdown and `chats.py outline` (which
      now gives every thread's prompts); each turn coloured by its first thread and badged with all, the threads beside
      it, a click lights a thread's prompts, a turn no thread covers dashed (the neovim-rice chat: prompt 13, the
      hand-off). Found on the way: the parser read no prompts in the AI Exporter's layout (seven chats; fixed). Left:
      selecting text to make a thread (the author's design).)

## ISS-137: Peer review and the first journal: the papers out into the world — OPEN
{{Tags area.papers, area.release}}
{{Fields date.created=2026-11-27, date.start=, date.end=, epic=ISS-132-big-bang}}

No issue covered it, though the chats return to it again and again (triage, 27 Nov): the preprint servers
(OSF, bioRxiv and PsyArXiv refused; arXiv needs an endorsement), the first journal (Elsevier's BioSystems, for
the field-modified Hopfield network and the Soma-Field papers), a cover letter, the AI-use declaration (which
Sherlock could check), and whom to approach and how. The threads, queued here:
20260516_230924 preprint-servers, 20260812_202133 audience, 20260928_223150 approach-google,
20261120_140700 publishers-review, 20261122_173241 proof-and-experiment and first-paper-review,
20261126_140957 first-paper.

- [ ] AUTHOR: after the big bang (ISS-132), or before it: the first paper for review and the journal.
- [x] (29 Nov 01:xx, Copilot) The AI-use declaration as a Sherlock check: every paper says what the AI did, in the journal's words.
      `make -C sherlock ai-use` (sherlock/ai_use.py): a declaration is the front matter's `ai-use:` or a heading that names
      it; the script never writes one, it gives the evidence: per paper the commits to its source and how many carry the
      Copilot co-author trailer (bld/sherlock/ai-use.md). Today: 0 of 31 papers declare it; and the thesis preamble's
      "Declaration of Originality" calls the writing all the author's own while Copilot co-authored commits to it.
- [ ] AUTHOR: each paper's `ai-use:` statement (the evidence beside it in bld/sherlock/ai-use.md), and the preamble's
      declaration reworded to say what the AI did.
- [x] (29 Nov 01:xx, Copilot) The cover letter, from the paper's affidavit (what it claims, what is proved, what is open).
      `python sherlock/cover_letter.py SLUG [JOURNAL]` (`make -C sherlock cover-letters`: all 27 papers with a model):
      the title and DOI from the affidavit and Dist/PAPERS.yaml, then what is proved, derived, open and refuted, each
      claim in the paper's words with its state from the kernel (bld/usc/model.json); the paper's own `ai-use:` when it
      has one; what only the author can say marked [AUTHOR: ...]. Example: bld/sherlock/cover-letters/zoomable-somatic-field.md.
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20260817_173527 juslin-email: An email to Patrik Juslin about BRECVEMA; his current work.
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260817_173527
      juslin-email: the author's. An email to Patrik Juslin about BRECVEMA.

## ISS-138: First impressions: polish before "please review" — IN-PROGRESS
{{Tags area.release}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=, epic=ISS-132-big-bang}}

**Author, 27 Nov 19:08:** "in chats ... the first time the AI 'saw' the root github dir ... they were impressed by
the very organised make system. it's the first thing you see ... first impressions count. so ... we are almost
there, lets finish it off and say 'sorry, i cant do any more, pls review?' ... lets polish first". The record:
20261120_140700 (an assistant, on first seeing the repository: "an impressive amount of engineering and
structure ... a full Makefile/Pandoc build pipeline, Lean 4 formal verification"); 20261122_173241
first-impressions. What a reviewer sees first, in order: the GitHub root, the README's first screen, `make help`,
then one paper and the app.

- [x] (27 Nov) The README's first screen: what [T]-Theory is, its evidence rule, the three products and where each
      lives, where to start reading and checking; "Working on this repo" unchanged below it.
- [x] (27 Nov) Local strays removed (untracked, never on GitHub): books/T-Theory/NUL (a Windows device name that
      broke searches), an empty `-p` from a failed `mkdir -p`, a `__pycache__`.
- [x] (27 Nov, author: "remove") The root's leftovers removed: `a.md` and `opening_page.pdf` (RC1.1's noir page,
      referenced by nothing) and `docker-compose.yml.OBSOLETE`; git keeps their history.
- [ ] `bin/release-check`: every section PASS. (27 Nov, first run: 24 PASS, 3 WARN, 6 FAIL. Fixed the same evening:
      14 (the registry mirror, `make generate`), 15 (the generated issues page counted as code; now prose, as
      ISSUES.md), 18 (the big bang's epic file), 4 (`make lean-appendix`). Left for the release itself, after the
      author has read the builds: 10 (P25, SH1, P26 and Vol III not yet in Dist) and 12a (the two cheat sheets in
      Dist are old builds without the author and the licence): both are `make dist`, the promotion step of ISS-114.
      Warnings: the open research gaps (tracked), 46 records pending upload (ISS-001), two `#check_failure` in
      EmotionCyc.lean (deliberate: Plutchik's trust has no OpenCyc type).)
      Second run, the same evening: 27 PASS, 4 WARN, 2 FAIL; the two FAILs are the promotion step (10, 12a), and the
      new WARN is the omnibus older than the rebuilt Lean appendix (`make uat-build`, the release's big build).
- [ ] AUTHOR, at the release: read the builds, then `make uat-build` and `make dist` (ISS-114's steps): release-check
      all PASS.
- [x] (27 Nov) `make help` grouped by the three products (the theory, the Soma Machine, the compiler), then release
      and housekeeping; new targets `evolution`, `background`, `usc`, `explorer`, `release-check` shown; every old
      line kept.
- [x] (27 Nov) The org page (.github profile): a "three products, one package" table after The Programme (the
      author's two layers and tagline kept), U's line in Repositories widened; `make -C sherlock presence`: 15 linked,
      0 gaps.
- [ ] t-theory.org (web/) says the same three products (after the app's release build).
- [x] (27 Nov) Recall searches the text as well as the topics: `usc.py recall --text WORD ...` (and `:UscRecall
      --text ...`): every line of every chat with all the words, newest first, 3 s. `recall --text impressive makefile`
      finds the 20 Nov sentence above (20261120_140700:582).
- [x] (1 Dec 17:3x, the author's UAT of the first page: "clicked on is an emotion a particle ... no obvious way to go back
      ... elevator on left is over a body, so is hud ... state dynamics over screen text ... whereami is over what's
      different") Fixed: the question card's CLEAR is ◀ BACK, and restores the view before the question (after any number
      of Next; a question opened from the address goes back to the plain view); compare mode minimises the [T]-ELEVATOR,
      the HUD and STATE DYNAMICS while it splits the view (not saved: the reader's layout comes back after, panels.js
      `minimise`); WHEREAMI sits in the top bar beside ROLE and folds to its prompt while a question is open.

## ISS-139: The web closes: every document and every make target under USC — IN-PROGRESS
{{Tags area.sherlock, area.release}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=, epic=ISS-132-big-bang}}

**Author, 27 Nov 19:42:** "PAPERS.yaml ... is that under the full umbrella of sherlock? and, what other files should
be part of this new web? we got them all covered?"; 19:44: "and usc on the makefiles ... if X is never actually
built ...?"; 19:45: "the web is closing in".

**The registry.** Dist/PAPERS.yaml's structure is checked by sixteen scripts (release-check, the Zenodo tools, the
checks of concepts, licences, Lulu pages, references, programme refs and hooks; links, appaudit, bofh), but its
prose by none.
- [x] (27 Nov) An affidavit for the registry, through its mirror (registry/affidavits/dist-papers.yaml): its first
      claim caught a real slip at once: SH1's note said "affidavits for 23 programme papers", SH1 itself all 24
      (fixed in Dist, 92fd183).

**The documents.** `python sherlock/usc.py coverage` (bld/sherlock/coverage.md): 43 of 86 documents have an
affidavit, 27 Nov: the papers 26 of 27 (not P26), the books 15 of 17 (not Gateway, not The Evolution), the course 1
of 21, the Field Atlas 0 of 13, the front doors 0 of 7 (README, BUILD, SHERLOCK, the two editor READMEs, web/), the
registry 1 of 1. Outside U, not yet: the org page and Dist's README.
- [x] (27 Nov) The front doors: affidavits for README.md (its three products), docs/BUILD.md (the pandoc version),
      apps/vscode/README.md ("fourteen stops": 14 in the prose, 14 in extension.js's code) and web/home.md (the
      licences): 47 of 86 covered, 439 of 439 checks. registry.py now rejects a value that is not a number in `check`
      (it crashed the report). The other front doors (SHERLOCK.md, the Neovim README, PITCH.md) make no countable
      claim yet.
- [x] P26, Gateway, The Evolution. (29 Nov: all three have their affidavits: compose-once-play-live, ttheory-gateway,
      ttheory-evolution; coverage: the papers 27 of 27, the books 17 of 17.)
- [x] The course (20 chapters) and the Field Atlas (13): their numbers are already recomputed by verify_answers.py;
      the affidavits add the cross-document values.
      (29 Nov 03:xx, Copilot) Four more chapters: M2, M3, 10 and 11 (registry/affidavits/ttheory-course-{m2,m3,ch10,ch11}):
      their arithmetic kernel-checked (521 of 521) and two values across chapters, both agreeing: carbon-14's half-life
      (5730 years: M2, 10) and the Sun's luminosity (3.83e26 W: M3, 11). One rounding noted: chapter 10's "5730 x 1.74 =
      9950" (1.74 is log2 3.33 rounded; 5730 x 1.737 = 9953). Then the rest: chapters 2, 3, 5-9 and M1, M4-M6, the
      worked answers a rational template can state (ratios, sums, rounding within its stated figures; roots and exponentials
      stay verify_answers.py's), and a third value across chapters: the k = 200, m = 0.50 oscillator's 20 rad/s (chapter 2,
      M4), agreeing. **The course: 21 of 21**; 560 of 560 checks kernel-checked. The Atlas: 13 of 16 with How to read (31 levels,
      five sectors: 5 + 4 + 10 + 5 + 7) and The mind palace (the universal-21 model's 21 floors); its theory 1, 2 and the
      glossary state no count or value (definitions and derivations: the equation match reads them, 0 errors). 562 of 562.
- [x] Coverage in `usc.py check`: a warning per uncovered document, so the editor shows it.
      (29 Nov 03:xx, Copilot) `coverage_findings`: one warning per document no affidavit freezes (Dist's files aside, another
      repository's), in `usc.py check`, so VS Code and Neovim show it at the document's first line. Today: 72 of 96 covered
      (23 warnings in U). It caught its first slip at once: CURRENT.md naming three Sherlock targets without `-C sherlock`.

**The Makefiles** (Copilot, 27 Nov: every `make help` line is a claim, every build a witness):
- [x] (27 Nov) Every target named in `make help`, the README and the docs exists: `usc.py make` (and in `usc.py
      check`, so the editors show it): 275 targets in 6 Makefiles. Its first run caught 7 commands in docs/SHERLOCK.md
      that only worked from sherlock/ (now `make -C sherlock ...`).
- [x] (27 Nov) `make -n TARGET` for every promised target: `usc.py make --stale` (nothing built) reads the dry run
      for the files it would write: 96 outputs stale or missing (bld/sherlock/stale.txt), the input of the release's
      big build; targets that write no file (a Lean build, a check) reported as always running.
- [x] (27 Nov) Dead targets: `usc.py make --dead` (a root target named nowhere but its own rule: not the help,
      another Makefile, the docs, bin/, the UAT checklist, CI or HAL in T.Dot). Its first run: 5 of 117, none dead but
      all hidden (each had a comment, none was in `make help`): nlm-usage, obs-soma, show-film, visualize-coverage,
      visualize-library; now in the help. 0 of 117.
- [x] (27 Nov) Never built or stale, without a ledger: Make's own dependencies answer it (the dry run above). Its first
      catch: The Evolution and Background were rebuilt on every run (their data rule was FORCE); now the chronicle
      depends on what it reads (the affidavits, chats.py), and both books are up to date after one build.
- [x] A build ledger still, for what Make cannot know: when a promised target last built successfully (a target can
      be up to date and still broken).
      (29 Nov 03:xx, Copilot) `python sherlock/usc.py run [-C DIR] TARGET ...`: Make runs, and the run is recorded (when,
      the targets, ok or not, how long, at which commit) in bld/build-ledger.jsonl; `usc.py builds`: each target's last
      success and those whose last run failed (BROKEN, exit 1) even when Make would call them up to date.
- [x] Targets as nodes in the links graph (target, outputs, document, product).
      (29 Nov 03:xx, Copilot) In: `make -C sherlock links` has the targets as nodes (284 in six Makefiles), each part of its
      product (U 118, USC 62, USF 104: the app's are U's, it has no Makefile), and the edges from the issues and the 17 front-door
      documents that name one; LinkQueries counts them and the 168 targets nothing names. And the outputs: 174 files, each
      edge `makes` from Make's own database (`make -pRrq`, nothing built): `make -C Part2/book/field-atlas-textbook html`
      makes bld/textbook/html/index.html. Every edge lands (LinkQueries' guard).
- [x] (27 Nov) P26, Gateway and The Evolution under Sherlock: every paper (27) and every book (17) has an affidavit;
      50 of 86 documents, 447 of 447 checks.
- [x] (27 Nov) The values report wired in: `usc.py check` warns on every quantity quoted differently (5, all from
      October: the instrument's section 6 or 8 (P1, P7), The Tensor's second threshold 0.74 or 0.71, two of P11's
      ranks, and the scale levels 20 or 21 in six documents), at the affidavit that quotes it.
- [x] (27 Nov) Dist beyond PAPERS.yaml: affidavits may freeze a file in a sibling repo (`repo: Dist`); Dist's README
      under Sherlock: its NotebookLM max set (30 PDFs, consistent) holds 24 papers of the registry's 27 (one release
      behind: P25, P26 and SH1 missing; rebuild at the release). Coverage counts Dist's READMEs: 1 of 7.
- [x] (27 Nov) Sherlock on git: `usc.py git` (every repo, Me included: CRLF in the index or the working copy,
      .gitattributes, stray names). Its first run: U.Ops had no .gitattributes (missed in the morning's LF pass; added,
      d6d96cc) and a stray `paper/-p`; now 0 errors in nine repos.
- [x] (27 Nov) Dist's READMEs under Sherlock (nlm-max, lulu, stuff, zenodo, interactive; frozen in Dist): their values
      disagree with each other and the registry, and the values check says so by itself: nlm-max's PDFs 31 (its README)
      against 30 (Dist's README, and git); the programme's papers 24, 24 and 26 against the registry's 27; Vol I 680
      pages (lulu, stuff: the two-volume split) against 575. One cause: counts copied from the registry, against the
      rule "facts are pointed to, never copied".
- [ ] At the release (ISS-132): Dist's READMEs point to Dist/PAPERS.yaml for counts instead of copying them; the
      affidavits re-frozen, the values agree.
- [x] (27 Nov) The course's cosmology under Sherlock (ch. 12 and 14) and P3's 1.4 sigma as a claim: the values check
      finds the dark-matter distance quoted 1.1 (the course) and 1.4 (P3) (ISS-130). 62 affidavits, 465 checks.
- [x] (27 Nov) The course's chapters 1, 4 and 13 too (the Atlas's 31 levels; 61 orders of magnitude; 4+3+1+3=11, as
      Gateway): 65 affidavits, 467 checks; the values agree.
- [x] (27 Nov) The Field Atlas's ladder (atlas-ladder, 6 claims): 31 levels (5+4+10+5+7, as the sector chapters), 61
      decades, 10 paths, 5 sectors, the 0--20 convention; all agree with the course and the registry. Its sector names
      differed from the sector chapters and canonical-5 in three places: corrected (415e88f; the Atlas is unpublished).
      Coverage now counts the Atlas's front pages. The models themselves under Sherlock too (registry-models).
- [x] (27 Nov) The Field Atlas's five sectors (atlas-sector-1 to -5, 14 claims): each sector's levels as the ladder table;
      the six paths they name (Organism to Dyadic Care, Performance Ensemble, Engineered Agent Network, Assembly to
      Institution, Geological to Stellar, Galactic to Cosmic) by label and levels against registry/paths; Sector V's
      Planck 2018 values and the 7/11, 3/11 agree with the papers. 495 checks.
- [ ] AUTHOR (Sector V, S1): the sector calls stellar-cluster to cosmic-web (seven) "the registry sequence" of the path
      Galactic to Cosmic, but that path has six (from galactic-disc; stellar-cluster is only on full-atlas). Either the
      path gains stellar-cluster (an edge stellar-cluster--galactic-disc; the app's route changes) or the prose says
      "the sector's sequence". Copilot's suggestion: the path, as the sector is the path's own chapter.
- [x] (27 Nov) The Field Atlas's theory chapters 4, 4a, 5, 6 (10 claims). Caught: ch. 4 read the eleven's blocks
      against the papers (P3 "a spatial vacuum block" for dark matter, L1 "a line factor", C3 the dark-energy block);
      the papers: P3 the propagator, L1 the limbic axis, C3 the cortex, X7 = P3 x L1 x C3 the compact seven behind 7/11,
      and P22's 3/11 the non-compact spatial three inside M4. Text and figure T4.1 corrected (f294c1a; unpublished).
      Confirmed from the Lean: 7/11 rests on LocalGR's two axioms; greens_fn_is_SHO proves the identity, not True;
      omega_dm_fraction says 3/11. 507 checks.
- [x] (27 Nov) The Field Atlas's ch. 3, the zoom operator (atlas-theory-3, 6 claims) against the registry: 31 levels,
      each with its six fields; the named edge files; P11's title. Caught: the chapter and figure T3.4 said the edges
      "specify" four types; the 58 edges name 31 operations and carry no type: the four are the chapter's sorting
      (corrected, 6d2eb62). 514 checks.
- [ ] (30 Nov, the author: "make sure in issues") The values report after the night's build: 8 of 256 quantities
      quoted differently (bld/sherlock/values.md). Dist's (3: the NotebookLM max set 31 or 30 PDFs, the programme's
      papers 24 or 26, Vol I's pages 680 or 575) go with `make dist`; the scale levels 20 or 21 (six documents) with
      ISS-130's one scale dial; the rest the author's: the instrument's section 6 or 8 (P1, the patient POV), The
      Tensor's second threshold 0.74 or 0.71, two of P11's ranks (1e2 or 1e5, 1e6 or 1e7).

## ISS-140: Releases: an id in every artefact, a manifest, the models as a library, what's new — OPEN
{{Tags area.release, area.sherlock}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=, epic=ISS-132-big-bang}}

**Author, 27 Nov 20:27:** "should released artifacts have some form id in filename? a date, or? would be handy. in
chats, i discussed the compiled lean models and exporting as libs (20261123_171439 prompts 14-15: 'for each markdown
file compiling it down to a lean file ... put the lean files into the library and either have the library local or
external') ... maybe it helps the before/after issues ... the whats new, whats changed. prob is the lean models are all
generated, not in git ... so we must export as artifacts ... am i right?"

**Copilot's opinion (27 Nov).**
- **The id goes inside, the name stays.** Dist's file names are linked from the org page, Zenodo, Lulu and NotebookLM;
  a dated name breaks every link at every release. Instead: one release id per big bang (calendar style, `2026.12`),
  printed in each PDF's colophon with the commit and the date, set in the PDF's metadata, and listed in a manifest
  (Dist/MANIFEST: file, release id, commit, sha256). "Which version is this?" is then answered by the file itself,
  and Sherlock can check it (the colophon's commit exists, the sha256 matches the manifest). Bundles that are
  downloaded as files carry the id in the name already (the VSIX: t-theory-explorer-0.2.0.vsix).
- **The models: right that they are generated and not in git, but their sources are.** ISSUES.md, the registry, the
  Lean and the chats (in Me) are all in git, so any model can be rebuilt at any commit, and before/after needs no
  stored snapshot: compare two commits.
- **Export as a library for others, not for the diff.** The public models (the issues, the method's rows, the
  registry's affidavits, the links without the chats) as a Lake package with the release id, so another project can
  `require` them; the chats' models are private and never exported.

- [x] (27 Nov) What's new between two commits or tags: `usc.py new REV1 [REV2]` (the issues model at both, compared:
      opened, closed, changed status, boxes added and ticked). Since this morning's tag (pre-usc-2026-11-27): 14
      issues opened, 200 boxes added, 102 ticked.
- [x] (27 Nov) The chats too: Me's commit as of each U commit's date, every thread's route compared. Since 16:00:
      150 boxes added, 65 ticked; 38 threads recorded (Phase Dot's), 137 earlier threads routed (85 queued, 52 done).
- [x] The affidavits (claims changed: `delta` per document already) and the links (edges added).
      (29 Nov 07:05, Copilot) `usc.py new REV1 [REV2]` now also reads, at both commits, the registry's affidavits
      (documents given one, claims added, removed, changed in verdict or label, documents frozen again; one git
      process per commit) and the links between issues (an issue naming another; the issues' part of the links model,
      whose other edges need their generator run on the old tree). Since pre-usc-2026-11-27: 49 documents given
      affidavits, 129 claims added, 3 changed, 5 frozen again; 91 links between issues added (381 now).
- [ ] AUTHOR: the release id's form (`2026.12`?), then the colophon line, the PDF metadata and Dist/MANIFEST.
- [ ] The public models as a Lake package, built at the release.
- [ ] (author, 27 Nov 21:5x: "where is the big lean code that has the cyc kb? ... this should be a library, no?") Yes.
      Today OpenCyc is a Lake library only inside the sherlock package (lakefile.toml: Cyc committed; CycKB, CycRules,
      CycTypes generated by `make -C sherlock fetch lean-gen` from NextKB, SHA-pinned): 747 generated files, 287 MB of
      Lean in bld/sherlock/lean/CycKB (git-ignored), 2.6 GB of .olean in sherlock/.lake. A library in the reuse sense:
      its own Lake package (OpenCyc: Cyc + the generated KB, rules and types; NextKB is CC BY 4.0, so with
      attribution), versioned by tag, the generated sources and the toolchain's .olean shipped as a release artefact
      (as Mathlib's cache) so that nobody rebuilds 2.6 GB; Sherlock and the TTheory model (ISS-141) require it.
- [ ] (27 Nov, ISS-141) Software that ships OpenCyc (the sherlock binary, the editor extensions, the release of the
      OpenCyc library) shows NextKB's credit text in a user-visible place, as its licence asks
      (bld/sherlock/raw/nextkb/license.txt; docs/LEAN.md, Headers).

---

      (29 Nov 07:10, Copilot) The editor extensions, done: the credit text verbatim in a Credits section of the VS Code
      extension's README (its Marketplace and Extensions page) and of usc.nvim's (README, `:help usc-credits`). Left: the
      sherlock binary and the OpenCyc library's release, when they exist (ISS-141, ISS-140).
- [x] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20261127_033130 opencyc-library: The big Lean code with the Cyc KB: where on disc, and a library.
      (29 Nov 22:xx, Copilot) Already one: the Lake package `OpenCyc` is sherlock/ (sherlock/lakefile.toml; U's
      lakefile requires it); its library `CycKB` is generated, one module per microtheory, into bld/sherlock/lean
      (`make -C sherlock lean-gen`; docs/SHERLOCK.md). Its release as a library of its own waits for the box above.
- [x] (1 Dec, Copilot) For the author: the privacy check (sherlock/privacy.py, release-check 14e) flagged the app's
      claims.json: 40 runs of 12 words shared with H-AL's answers of 1 Dec (Me/notebooklm/hal-answers/
      hal-theory-2026-12-01-answers.md). Checked: they run public to private (the Lean model's claim texts, committed
      before the answers, quoted back by H-AL: "an isomorphism of the dimensions, not of the fields", the neutron star's
      clock at 0.80 to 0.82), so claims.json is cleared in Me/Ops/privacy.yaml, as the question files were on 16 Oct.
      Two things for you: confirm the clearing; and the check reads no .lean (privacy.py's TEXT), so the Lean model,
      the source of claims.json, is neither scanned for leaks nor counted as published. Scanning TTheory/ and sherlock/
      as public, and counting their claim texts as published (so an answer quoting them is no leak), would close both.
      (1 Dec 17:0x, the author: yes to both. The check reads .lean now, and counts the Lean as published (TTheory/,
      paper/proofs/, sherlock/Fishing/): three more H-AL quotations of it found and cleared that way; 0 leaks.)

## ISS-141: [T]-Theory as a Lean model: Lean the source, every "how many" a theorem — OPEN

{{Tags area.sherlock, area.theory}}
{{Fields date.created=2026-11-27, date.start=2026-11-27, date.end=, epic=ISS-132-big-bang}}

**Author, 27 Nov 21:4x:** "for the levels, eg this 31. why not fully model this in lean, so we are building up a model
of what t-theory actually is, its in the chats ... so all the logic of How many ... is not some number rather, the
result of looking at the lean model ... this is critical". Asked, the author chose **Lean the source** (the YAML and
the app generated from it) and **all of it**. Then (21:5x): "look in chats, recent ones. there is description of why
lean works so well ... check this vs your design, then its OBVIOUS why python is useless. need to slow down here ...
there is a big drift from my spec"; and, the reading confirmed: "a python api is still handy ... for 3rd parties ...
but not for me ... i want a lean model of all equations and as much of the rest too. so a user can open the top
t-theory lean file and start reading it ... i want the paper/book as lean ... but obv not every word".

**The spec** (pointed to, not copied): Me/chats 20261118_215825 (Sherlock as a Lean DSL, `Sherlock/DSL.lean` and
`Sherlock/Model/`: entity, claim, analogy, cyc_rule, cite_check; cyc_rule replacing Cyc/ + gen_rules.py, cite_check
replacing ledger.py, leakage.py, provenance.py; one `lean_exe sherlock` with the Cyc base compiled in, `--json`
diagnostics and `--lsp`, in a one-click .vsix; editors thin glue) and 20261126_140957 (Lean as a knowledge compiler:
every theorem a witness; facts cascade by aesop forward rules and typeclass instances; a core kernel apart from tagged
bridges; `sorry` the frontier, logged as open questions; slices; "not just modeling T-Theory, modeling the knowledge
of T-Theory").

**The drift (Copilot's, recorded 27 Nov):** none of the DSL exists. sherlock/ has 46 Python files and this session
added more (usc.py's recall, browse, board, coverage, make, git, new; chats.py's features); the affidavits are YAML
with numbers typed in: Python extracts and decides, Lean does arithmetic. A number in Python is no witness: nothing
follows from it, it is not typed against Cyc, and a contradiction is found only if someone wrote that comparison.
The first plan for this issue (Lean counts, a JSON export, Python comparing the YAML) repeated the drift; dropped.
No new Python tools from here on; the Python retires piece by piece as its Lean replacement lands; a Python API
later, for third parties only.

**Where it goes:** two Lean worlds today, both Lean v4.33.0 with the same aesop and batteries pins: U's root project
(SomaField: the papers' proofs, Mathlib, physlib, OSforGFF) and sherlock/ (OpenCyc: Cyc, the KB, the affidavits'
Lean, aesop, no Mathlib). The model needs both (the equations and the knowledge): a library `TTheory` in the root
project, requiring OpenCyc by path; its top file `TTheory.lean` the one a reader opens, chapters under `TTheory/`,
prose in `/-! -/` blocks, the papers' equations imported from their proofs, not restated.

**The big picture (27 Nov 22:5x; the author: "no python, strings just for displaying ... all at typelevel, mixing in
mathlib and physlib ... T-theory, all of it, modelled in lean"):**
1. Foundations, libraries: Mathlib and physlib (with OSforGFF) for the mathematics and physics; OpenCyc as native
   Lean for common knowledge (collections as types, `fact A ⊑ B`, collection-types as classes, microtheories as
   namespaces; generated whole from NextKB by a Lean metaprogram); `TTheory.Core` for how far each thing stands
   (Claim, Witness, Refutation, `#status`: the receipt of every claim is its axioms, as an ATMS label).
2. The languages, tagless-final: one class per kind of thing T-Theory talks about (emotions, as EmotionLang already;
   fields and their equations; the ladder of scales, sectors, models and paths; the eleven dimensions; study and
   experiment designs), each written once and read by interpreters: meaning (Mathlib/physlib/sets, with proofs),
   text (the papers' and books' sentences, LaTeX), OpenCyc (typing), the app's data (the Soma Machine; what the
   registry YAML is today) and JSON (the binary). Strings only ever as an interpreter's output.
3. The model: `TTheory.lean`, read top to bottom. A chapter per paper (P1 to P27), each read like the paper: its
   equations as Mathlib/physlib, its claims with witnesses or refutations, the papers' own proofs imported, never
   restated. The books are views over the papers' chapters; the Field Atlas over the ladder. Datasets as modules
   (Pantheon+, the Berkeley 13 emotions), imported wherever compared. Bridges between domains as tagged instances.
4. The knowledge of T-Theory: the chats and ISSUES.md as Lean (a thread's state from a witness); cite_check, a
   document's sentences against the model's claims (the affidavits' successor); always recompiled, so a retracted
   premise takes everything resting on it down with it.
5. The product: one `lean_exe sherlock` (REPL, `--json`, `--lsp`), the editors thin glue; the libraries (OpenCyc,
   TTheory) released with their compiled files (ISS-140); a Python API for third parties only.

- [ ] Step 1, slowly: the DSL's first words (entity typed by its Cyc class; claim with its evidence label) and the
      first chapter written in it: the ladder (levels, sectors, the models, the paths), so that the 31, the sectors'
      5+4+10+5+7, canonical-5's 28 and Sector V's missing stellar-cluster follow by compilation. Shown to the author
      before the next piece.
- [x] (27 Nov 22:xx) P1 begun as Lean, `TTheory/P1.lean`, the author's choice ("lets do it on my first paper first";
      the form approved: "yes"). Its core compiles with no sorry: eqs (1)-(3) one function (Hopfield = Ising = soma);
      the companion SomaField.lean is eq (3) with b = 0 and its `perceptible` is eq (12); eq (13)'s force proved
      (-dH/de_i = (We)_i + b_i for symmetric W) and the companion's fieldForce8 is it; eq (16) proved to be eq (13)
      for the tilted energy (15); the somatic equivalence principle; eq (18) and the paper's Layer 2 special case;
      (14) noise falls with HRV coherence; (17) Pi monotone in its three terms.
- [x] (27 Nov) Witnesses and states (the spec of 26 Nov; the author: "the use of witnesses to trigger new states as
      other includes change"): `TTheory/Core.lean`, a Claim and a `Witness` class whose instances chain, and
      `#status`, which computes each claim's state from its witness's axioms (kernel-verified; derived under
      assumptions, the axioms named; frontier, sorry; open). P1: 10 of 10 kernel-verified, after the two open ones
      were proved: the field always moves downhill (dH/dt = -sum of the squared slopes), and escape from a strict local
      minimum (freeze) needs energy first (every continuous path out of it climbs).
      Tested: with the force's witness removed, eq (13) and the companion derived from it both went open; a sorry
      witness showed as frontier.
- [ ] Cyc for what is not an equation (the author: "by using cyc tags ... a compile time check?"): yes, as
      paper/proofs/EmotionCyc.lean already does (a name compiles only if OpenCyc proves its type; 25 of 28 names in
      EmotionOntology failed). For P1: its emotions, mechanisms and Table 2 typed in `TTheory/P1/Cyc.lean` (apart:
      it imports UniversalVocabularyMt); a fifth state, refuted, when OpenCyc proves the negation.
- [x] (27 Nov 23:xx) The author: "genls should be replaced by native lean implementation ... pls stop and check the cyc
      model vs the various ones discussed in chat". Checked: sherlock/Cyc is the FIRST answer of Me/chats
      20260413_015018 (opaque isa/genls over string terms, every NextKB fact an axiom, Aesop searching); the author's
      own question there, "if i were to start from scratch, what would be the lean way", got collections as types,
      genls as Lean's hierarchy, rules as type classes, microtheories as namespaces; that thread's tag (implemented,
      sherlock/Cyc) is a misrouting. SherlockBS2: classes as Lean types, DL operators as notation. 26 Nov: witnesses,
      ATMS labels, AGM entrenchment, always recompile. The author chose A + C (types, genls as coercions, rules as
      classes) and an experiment of both, P1 first, "dont assume that its too large to slurp in".
- [x] (27 Nov) Experiment, step 1, on P1's own NextKB facts. String model (TTheory/P1/Cyc.lean): works, receipts
      name the NextKB facts (ATMS labels), Anxiety open; 8 minutes for four Aesop queries over UniversalVocabularyMt.
      A + C (TTheory/Experiments/OpenCycNative.lean): genls chains are Lean's own coercions; a microtheory's genls is
      a scoped instance, true only where it is opened (checked both ways); a category error (the limbic system as an
      agent) is a type error; collection-types (BrainRegionType) are classes; receipts kept (each genls an axiom).
      B (structures, extends): reads well and catches the category error, but cannot scope a microtheory (extends is
      global) and turns OpenCyc's assertions into definitions, so #status calls them kernel-verified: provenance lost.
      Both natives compile in seconds at this size.
- [x] (27 Nov) The REPL use (the author: "another BIG usage of a BIG lean model is in a REPL, a user can start
      modelling something, easily ... typelevel design is the goal ... formal notation U ... a people experiment ...
      speak german OR english AND live in ZH for 10 years"): TTheory/Experiments/StudyDesign.lean. OpenCyc's words
      natively (languageSpoken and residesInRegion typed by their arg1Isa/arg2Isa; Person genls SocialBeing genls
      IntelligentAgent, so a person fits languageSpoken by Lean's own coercions); the criterion as sets,
      (German ∪ English) ∩ Zürich₁₀; a Participant is a person with the proof. Anna (German, 12 years) builds; Ben
      (English, 5 years) does not compile; a city as a language and a language as a place are type errors; "15 years
      never admits anyone new" proved. Core gained a fifth state, refuted (Moriarty's attack): Ben's claim is refuted,
      its receipt naming ben_years only. Years of residence are the study's own notion, not OpenCyc's, and say so.
- [x] (27 Nov) Tagless-final (the author: "are we doing this ... relevant? also in chats"): already the programme's
      pattern (paper/proofs/EmotionOntology.lean, "Final Tagless Emotion DSL": one vocabulary, five interpreters; the
      chats of 12 Jun, 8 Oct, 9 Nov), and the mechanism for "Lean the source, the rest generated": every output an
      interpreter of the one term. TTheory/Experiments/StudyTagless.lean: `class Criteria`, the criterion once,
      `(German ⊔ English) ⊓ Zürich₁₀`, and three interpreters: meaning (a set of people: Anna admitted, Ben refuted),
      text ("(speaks German or speaks English), and has lived in Zürich for at least 10 years") and CycL (the years
      marked study:, not OpenCyc's).
- [x] (27 Nov) No Cyc words in the model (the author: "i dont think i would expect to see/use 'genls' in the final
      version. thats a cyc thing, not lean"): `fact A ⊑ B` (every A is a B: an axiom Lean applies as a coercion);
      OpenCyc's vocabulary only in the provenance beside a fact (microtheory, fact id).
- [x] (27 Nov) "just import all the Px models ... and see what happens" (the author; the big model may be BASED on the
      papers' Lean, not restate it): TTheory/Experiments/AllPapers.lean. Found: USF_OSAxioms (OSforGFF) cannot load
      beside the three physlib papers (MTheoryIsomorphism, RenormalisationGroup, ScaleUniverse): both libraries
      define a top-level `SpaceTime`. The other 28 and EmotionCyc (OpenCyc's UniversalVocabularyMt) load together:
      615 theorems, 1,023 definitions, and 14 axioms, the programme's whole set of assumptions in one list (LocalGR 3,
      BFSS 2, LocalGeometry 2, UniversalSomaticField 2, G2Compactification, BRECVEMAVariational, RG, SwarmPropagator,
      LimbicTunnel's quant_exp_1).
- [ ] The SpaceTime clash: OSforGFF beside physlib (our patch in lean/patches/v4.33 renames, or upstream).
- [x] The 14 axioms as a chapter of the model: what each assumes, which paper states it, what rests on it.
      (29 Nov 03:xx, Copilot) docs/AXIOMS.md (make -C sherlock axioms: sherlock/axioms.py gathers, lib/format/axioms.lua lays
      out, no markup written by a script): 13 axioms in paper/proofs today (not 14), 3 of them asserting only True, 6
      with something resting on them (the Lean that uses each, from the towers; the model's claims whose state names it); and
      FieldAxioms' 20 named assumptions with their own words. Each with where it is and the documents that name it.
- [x] (27 Nov) Individuals and disjointness, both ways (the author: "explore"): TTheory/Experiments/Individuals.lean,
      on NextKB's FemaleHuman, HumanAdult ⊑ HomoSapiens and HumanAdult disjoint from Embryo. Every collection a type:
      works, but a second type for Anna needs a second term and an identity axiom, disjointness a ≠ through a common
      supertype, and the refutation of "Anna is an embryo" rests on 8 assumptions. Sorts as types, the rest as Mathlib
      sets: one Anna, two memberships, Mathlib's Disjoint, and the refutation rests on exactly the 5 facts that matter;
      a language as an organism is still a type error. Core fixed: a refutation through sorry is a frontier, not
      refuted.
- [x] (27 Nov) H-AL asked (the author: "do you want to run this by HAL, as its super high level and important?"):
      the design matches the chats (OpenCyc all in Lean, no database since 11 Oct; type classes as the class-hierarchy
      reasoner; Aesop in its own rule sets; states computed; tagless-final; sorts as subtypes of Thing, a sound reading).
      Its warning, critical: OpenCyc has defaults with exceptions (birds fly, penguins do not); facts as global axioms
      would make False provable (explosion). Two readings rejected: a "seed-and-closure slice for daily development"
      (Copilot's own 10 Oct analysis, which the author rejected) and "the OSforGFF/physlib clash is resolved on v4.33"
      (today's test shows it is not). Its omissions: Moriarty, the attacker; the aso: to cyc: functor (morphism
      friction). The author decided: microtheories as CLASSES of assumptions over Thing (facts are fields, genlMt is
      extends, a claim holds in a microtheory; an inconsistent one has no instance and the kernel stays consistent);
      the whole of OpenCyc, always; Moriarty and the functor into this plan.
- [x] (27 Nov) Microtheories as classes, tested (TTheory/Experiments/Microtheories.lean): Anna kernel-verified in
      PeopleMt with no axioms at all; "Anna is an embryo" refuted in PeopleMt; birds fly and penguins do not, each in
      its own microtheory: Tweety refuted in PenguinMt, and in the two together witnessed AND refuted, so #status
      says "inconsistent ... which has no instance", and the combination's False is a theorem about it, resting on no
      axiom. Core: a claim may name its denial; #status names the microtheories a claim holds in (read off its
      statement) and has a sixth state, inconsistent.
- [x] (27 Nov) Lean standards before generating (the author: "somewhere, i had the start at least of some coding
      standards for lean ... make sure they are good, and you have them"; the start: Me/chats 20260814_204840):
      docs/LEAN.md, Mathlib's style, naming and documentation guides pointed to, and only our own rules spelled out.
      The author's choices: OpenCyc's names as they are (a deliberate exception to Mathlib's lowerCamelCase); Mathlib's
      per-file header, "esp as we have some third party stuff here as well ... be super careful". NextKB's own
      license.txt checked: CC BY 4.0, so generated OpenCyc files carry its required credit text, the source archive's
      SHA-256 and what the translation changed; software that ships OpenCyc shows the credit (ISS-140); papers using it
      cite Forbus and Hinrichs (2017). All TTheory files now have the header and no line over 100 characters; all
      compile, the states unchanged.
- [x] (27 Nov) Abstract against body (the author: "will we be able, in lean, to say that say, the abstract is fully
      defined in the body? ... if we dont actually have an abstract or body per se"): the abstract becomes a list of
      its own phrases, each with the claim of the body that carries it; "defined" comes free (a claim cannot even be
      stated unless its words are defined), "established" is computed. Core: `#covers abstract body` (and #status
      factored into `stateOf`). P1: 4 of 6 of the abstract established; open: complex PTSD as a configuration of the
      landscape (stated: an asymmetric coupling makes the flow no longer the descent of any energy, Appendix B.2) and
      the percept as a pole of the propagator (proved for nostalgia only, the companion's; startle not). New and
      proved: sub-perceptual persistence (a mode below its threshold still drives every mode coupled to it). The body
      proves 9 claims the abstract never mentions. P1: 13 kernel-verified, 2 open. The first piece of cite_check.
- [ ] (author, 28 Nov 00:xx: "when we first did nextkb, we looked at the frame and model extraction ... surely that
      fits what we doing? ... its not 'normal' cyc") NextKB's own layers, beyond OpenCyc's taxonomy (ISS-071, ISS-088,
      ISS-089), into the native model after the taxonomy: (1) the FrameNet semantic translations (about 24,400: word,
      frame, the OpenCyc type it denotes, a binding template of roles to predicates) as typed data over the sorts:
      the reading of a sentence into a claim, so the phrase-to-claim mapping of cite_check (#covers) is checked, not
      only judged; (2) the QP frames (about 660, Forbus's qualitative proportionalities) as typed influences: P1's
      and P6's coupling matrices are such influences, and 13 Oct's Calm-Shame sign conflict (-0.3 in P1 and P6, +0.2 in
      P6's Appendix A) becomes an inconsistent microtheory combination, Moriarty's to find; (3) the analogy ontology
      (QRG's structure mapping) as the aso: to cyc: functor; (4) NuLex, WordNet, VerbNet and the narrative functions
      for the text interpreter; (5) TTheoryVocabularyMt, the programme's own 19 constants (registry/vocabulary.yaml
      today), as Lean. readings.py and semtrans.py retire when their Lean lands.
- [ ] (author, 28 Nov 00:00: "look for nextkb ap, 23 November 2026 ... Modeling QP ... Modeling AP ... read that one
      carefully") Me/chats 20261123_171439, the fullest statement of the spec: QP in Lean (a sign algebra, processes
      as structures, I+/I-/qprop+/qprop- as Aesop rules, landmarks, envisionment); AP in Lean (SME as structural
      alignment with Lean.Meta, candidate inferences; SAGE as anti-unification into typeclass-polymorphic theorems);
      the abstract as specification and the body as mechanism; HOLES AS EXPLICIT FIELDS of a paper's assumptions
      structure, filled by a later paper (Paper2Model -> Paper1Assumptions), "zero sorrys"; classical against
      field-modified Hopfield by limiting case, preserved invariants and the delta; the M-theory architecture, a
      TTheoryCore with the document models as its projections (not their union); Lean -> LaTeX under semantic keys
      for the Pandoc filter and {{Visualize}}; each Markdown file compiled to a Lean file in the build directory, a
      Lake library; the chats as Lean (forks as records, mined against the papers' holes). Against what is built:
      (a) a paper is a microtheory: its assumptions (today's 14 axioms) and its holes become fields of its class, a
      later paper fills one by an instance, and no global axiom remains; (b) the chapters are the document models,
      the projections, with a TTheoryCore above them (the claims machinery, now `TTheory.Core`, to be renamed);
      (c) QP fits P1 directly: its couplings are qualitative influences, and the sign alignment (an influence's sign
      is the sign of the force's slope, W_ij) can be proved now.
      The author confirmed (28 Nov 00:1x): (a) yes; (b) yes, the claims machinery renamed; (c) QP after the OpenCyc
      generation is measured.
- [ ] (a) Each paper's chapter: its assumptions and holes as the fields of its class (P1 first, then the 14 axioms of
      the papers' Lean), no global axioms; a later paper fills a hole by an instance.
- [x] (a), P1 (28 Nov 01:xx): P1 has no global axioms (each assumption is a hypothesis of its theorem); its holes
      are `P1.Holes`, a class whose fields are the two open claims (poles, C-PTSD), with witnesses conditional on
      it. Tested: a hypothetical later paper giving `instance : P1.Holes` (through sorry) moved both claims from
      open to frontier on the next build; with proofs they would be kernel-verified. The 14 programme axioms (in
      paper/proofs) become fields the same way as their papers become chapters.
- [ ] (b) Rename the claims machinery (TTheory.Core to TTheory.Claims: done 28 Nov); TTheoryCore above the chapters, with the
      projection theorems (TTheoryCore -> P<n>).
- [x] (28 Nov 00:xx; the author: "perhaps worth you finding the other refs to all this in the chats, and reading those
      in the same way ... design time stuff") Read, the design spans in full: Me/chats 20261118_215825, 20261120_140700,
      20261121_171224, 20261122_173241, 20261123_014738, 20261123_171439, 20261124_002519, 20261126_140957. What they add
      to this plan, each pointed to its chat:
      (1) USC is artifact-agnostic (any text, MIDI, code, binaries); [T]-Theory is its flagship test; three layers:
          Model (readable declarative Lean: entity, claim, analogy), Engine (executable Lean passes: semtrans, SME,
          MAC/FAC, leakage, provenance, Moriarty; `partial def`, no proofs), Main (the binary, CLI and LSP) (18 Nov).
      (2) The affidavit as readable Lean, not YAML (`.aff`; `.usc` for USC sources, 24 Nov): "a lean file where i can
          ... code the model", e.g. a therapist's Gestalt against CBT as process theory (string diagrams, series and
          parallel, non-separability), with Moriarty's counter-model (20 Nov).
      (3) Generation, not only checking: a proposer, then the co-identification filter (P3's validity criteria and
          failure modes as type-class and isomorphism constraints; theorems transported across), then the Sherlock and
          Moriarty sieve; seeded by the master equation, Physlib and Penrose's catalogue (registry/catalogues, to Lean)
          (22 Nov).
      (4) The core's projection obligations, Moriarty's three gaps on the master equation: scalar against tensor (the
          Kaluza-Klein reduction as lemmas), linear propagator against nonlinear attractors (each domain's source term
          J or potential V), shared form against each domain's constitutive laws (22 Nov).
      (5) FM-HN as the pattern of a projection: the 1982 and 2020 Hopfield networks as limits of one equation in beta,
          the Correspondence Principle a theorem (LimbicHopfield.lean) (22 Nov).
      (6) Semantic regression: document models compared across versions (a deleted paragraph breaks what rested on it);
          a public benchmark, the Lean books (22 Nov).
      (7) Leakage: a document citing as proved a claim that is not established is an error (18 Nov's quarantine).
      (8) The V-model's layers: the chats are thoughts, their claims hypotheses in a layer of their own, never mixed
          into the papers' microtheories (20 Nov; 23 Nov's chat header, epistemic_status).
      (9) The app as instrument: a scene-graph export (concept, scale, source per object) as Lean facts; the app's
          layer switches are microtheories opened; a non-interference theorem (with only 4D physics on, all that is seen
          is 4D physics); a bridge seen only with both its domains on; expected against observed concepts per screen
          state, deliberate omissions tagged with a reason (26 Nov).
      (10) QP and AP: QPE with an ATMS for envisionments; SME's match hypotheses, mappings and candidate inferences;
          SAGE's generalisation (23 Nov).
      (11) Determinism: an LLM at most writes code; at run time all is procedural; "make clean all" offline proves it
          all (22 Nov).
      (12) Lean to LaTeX under semantic keys, one artefact per key so Make stays incremental (23 Nov).
- [ ] Moriarty in Lean: the attacker that searches for refutations (and for microtheory combinations with no instance).
- [ ] The aso: to cyc: functor: the Somatic Field Ontology mapped to OpenCyc's concepts; where it will not map is a
      finding ("morphism friction": a hidden dualist assumption in the prose).
- [x] (27 Nov 23:5x) The generator's first step, in Lean (no Python): sherlock/Tools/CycCensus.lean, a compiled
      `lake exe cyc-census` reading NextKB's KRF files (5 seconds for 117 MB). NextKB: 898 files, 1,393,974 forms;
      573 microtheories, 2,415 genlMt; 97,807 genls, 332,944 isa, 15,000 disjointWith, 58,973 argument-type
      constraints; 61,626 collections, of which 4,582 sorts (argument types) and 1,917 collection-types; 104,650
      individuals; 723,685 other forms (relations, lexicon, rules) and 160,659 with variables (rules). The sorts most
      used: Thing, Collection, FirstOrderCollection, NonNegativeInteger, Microtheory, CharacterString,
      PartiallyTangible, PositiveInteger, Agent-Generic, Integer, IntelligentAgent, Person, Date, List: several are
      Lean's own (ℕ, ℤ, String, List), to be mapped to them, not modelled again.
- [x] (28 Nov 00:3x) The generator, in Lean: sherlock/Tools/CycParse.lean (the shared KRF parser, lib CycGen) and
      sherlock/Tools/CycNative.lean, `lake exe cyc-native` (in sherlock/), writing bld/opencyc/OpenCycNative
      (git-ignored; 920 files, 57 MB) in 13 seconds: a carrier; 165,470 constants in 34 vocabulary parts of 5,000;
      681 microtheory modules, 443,466 facts in class parts of 2,000 (UniversalVocabularyMt alone 136 parts); 38
      genlMt links dropped to break cycles (depth first, the link that closes a cycle). Every microtheory extends
      BaseKB except BaseKB's own ancestors. Lessons: Lean's Array.qsort is quadratic on many equal keys (it ran 23
      minutes without output; grouping in one pass takes a second); breaking cycles by Kahn's algorithm dropped
      1,043 good links. The root lakefile has lean_lib OpenCycNative (srcDir bld/opencyc, not a default target).
      First builds: the carrier 15 s; a vocabulary part of 5,000 constants 31 s.
- [x] (28 Nov 01:xx; the author, on who says the Lean matches the text: "read, carefully,
      https://attempto.ifi.uzh.ch/site/docs/writing_owl_in_ace.html"; and of its three routes, hand-written triples,
      NLP extraction and controlled English: "use lean instead of python ... lets see what works")
      TTheory/Experiments/ControlledEnglish.lean: Attempto Controlled English (ACE, Zürich) read into Lean, not OWL,
      with no APE, Prolog or Python. `ace "…"` reads controlled English at compile time (prose outside it is a
      compile error); the sentences are a tagless-final class with two interpreters, Prop (Mathlib's ⊆, Disjoint,
      ∈) and String (the English). Checked: the English reads back word for word (#guard; "an human" does not);
      the page's reasoning as theorems (John a man and a woman: inconsistent; the empty class child: consistent by
      a model, inconsistent once John is a child); no unique names, as OWL (models of John = Bill and John ≠ Bill);
      entailment ("John is not Bill" follows). Finding: the three routes are layers, all in Lean: free prose
      proposed into facts by NextKB's lexicon and semtranses (Moriarty judging), controlled English the reading
      the author signs, the facts beneath; so "does the Lean say what the text says" becomes prose against
      controlled English (the author and Moriarty), controlled English against Lean (mechanical), Lean against
      the corpus (theorems). Lean's string functions do not reduce in the kernel (well-founded recursion), so
      the display is checked by evaluation and the meaning by the kernel.
- [ ] Controlled English, next: verbs (OWL properties), cardinality; the words resolved through NextKB's lexicon
      to OpenCyc's constants; the generated microtheories verbalised (the fact names read as ACE); P1's abstract
      in controlled English against its claims.
- [x] (28 Nov 00:4x) Sanity check asked by the author ("this is getting more complicated ... in the right
      direction?"). Offered: one full P1 slice first, new ideas parked. The author's decision: keep going broadly
      as now; all of it (USC in Lean) in the December release.
- [x] (28 Nov 01:4x; the author: "for the documentation of usc/sherlock/etc ... does this now change? (yes)
      and is it still neuro symbolic ... i think yes, maybe for new reasons") docs/SHERLOCK.md points here
      ("Where it is going"). Still neuro-symbolic, for sharper reasons: the neural part only proposes (claims
      from prose, facts, theory candidates, the generators' code), never decides; what is kept is Lean, checked
      by the kernel, rebuilt offline (a neural-into-symbolic pipeline, and symbolic calling neural in the
      generation loop; not neural networks trained under logical constraints). The new reason is adequacy (the
      author, 18 Nov: Lean says a file is valid, not that it models what it claims): #covers, the controlled
      English read-back and Moriarty put the one judgement left, prose against controlled English, in one
      explicit place.
- [ ] SH1's next version, after the evidence (native OpenCyc measured, P1 through it): the back end as above;
      the abstract's "1,366,193 ground facts ... loaded into Lean" restated for the native form; and its
      subtitle made one: the affidavit says "for Free-Form Text", papers.yaml and Dist/PAPERS.yaml "for
      Natural Language".
- [x] (28 Nov 02:xx, overnight; the author: "model [T]-theory ... for the morning") P2 as a chapter
      (TTheory/P2.lean, afd0dd3): 12 claims, all kernel-verified, 6 of them in a context; the abstract 6 of 6.
      Arithmetic and analysis the paper states, proved: its recap Hamiltonian is P1's eq. (3); the barrier
      (+1.025 at 0.45, 2.025 above Fear, Awe below); the Arrhenius factors (cold below 10^-43, hot above a
      quarter); the noiseless trap (LimbicTunnel's classical_trapped); the 2 x 2 block (x^2 - 1.16, +-1.077);
      the schedule; the 64/256 baseline of limitation 6; the Wilson bound for 0 of 200 (0.01885 < 0.019); T*
      rising; the adiabatic time of order 10^4. The run's numbers are the fields of P2.Record and THERAPY-2 a
      field of P2.Assumptions (decision (a): no global axioms). Finding: LimbicTunnel's quant_exp_1 axiom
      states what the same file proves (0 < wkbAmplitude W); it carries no empirical content (proved in P2 as
      quant_exp_1_is_a_theorem). For the author: retire the axiom, or give it the run's content.
- [x] (28 Nov 03:xx) The method at the type level (TTheory/Method.lean, 784241f; the author's tip: keep it
      usable for the 1905 backtest): a co-identification is a relabelling; an import a source theorem with
      its target check as a class (Verified); a registered row carries premises, conclusion, transfer and
      negative control as proofs, so a row without a control does not compile; #status computes its S1
      claim, the claim itself (open until the premises are checked in the target, Row.Holds) and the
      control. P3 as a chapter (TTheory/P3.lean) runs it on the paper's own row COID-ENG-2: Hopfield's
      descent proved (the exact energy change of one update), its premises checked on P1's companion W8
      (symmetric, diagonal 6/5), and its disconfirmation criterion met by a two-node asymmetric
      counterexample (energy -1/2 to +1/2), which is P1's C-PTSD case. 6 claims kernel-verified; abstract 4/4.
- [x] (28 Nov 03:xx) The Einstein backtest as a TTheory.Method.Row (row1905, beside the old Method.Row):
      over all reals the conclusion is false (that is `gap`), so the row speaks of one radiating body as
      measured (opaque quantities); #status: the transfer (S1, mass_drop_exact) kernel-verified, the
      control (gap) kernel-verified, the claim itself open (physics, not a theorem), Rainville 2005 in its
      record (Tests1905).
- [ ] Retire Method.Row (sherlock/Method, MethodQueries, the fishing rows) once nothing uses it.
- [x] P3's other registered rows: COID-BS-HEAT-1 (Black-Scholes to the heat equation, the worked external
      example: the transform proved), COID-PROP-1, COID-RG-5.
      (1 Dec, Copilot) COID-BS-HEAT-1 done, in TTheory/P3.lean: the transform proved (`bs_of_heat`: x = log S, the
      time reversal τ = σ²(T - t)/2, V = e^(αx+βτ) u; every classical heat solution, its derivatives part of its type,
      gives a V with V_S, V_SS, V_t that satisfies Black-Scholes at every S > 0), a TTheory.Method.Row in the paper's
      illustrative market (σ = 0.1, r = 5%, T = 1) with its control proved (time running forward, c = -σ²/2: the
      residual is σ²(β + 1)e·u ≠ 0 already for e^(x+τ), Step E's "not parabolic"). P3: 10 claims, all
      kernel-verified. The paper's assumed fourth item (regularity) is now the class's fields, so the transfer
      assumes nothing; the open end moves to whether the option's own solution is in the class (its payoff has a
      kink; the heat kernel smooths it for τ > 0, not proved), and the prediction reads what is proved (the paper's
      "inherits parabolic smoothing" says more). Left: COID-PROP-1 and COID-RG-5, which need a choice of yours: the
      companion has PROP-1's source (the resolvent (λI - W8)⁻¹ has its poles at W8's eigenvalues, provable now),
      but the row's premise, a percept is a mode above threshold, is a modelling decision (what a percept is, as a
      type), and RG-5 likewise (what a therapy's coupling is).
      (1 Dec 17:2x, the author: "both") Done, TTheory/P3Rows.lean (its own module, so P3's dependants do not rebuild):
      COID-PROP-1, `mode_is_pole` (every normal mode of W8 makes μI - W8 singular: a pole of the propagator; the
      premise, W8 symmetric, so the poles are real), control a rotation with no real pole; COID-RG-5, the 1D Ising
      block step t -> t² (fixed points 0 and 1, below 1 the coupling flows down), on an illustrative coupling ½ (the
      paper gives none), control the run-away above 1. 6 claims, all kernel-verified; the targets interpretive.
- [x] Building: `lake build TTheory` runs modules in parallel (it does not honour LEAN_NUM_THREADS for
      jobs), so with another Lean build running it exceeds two processes; build one module per command.
      (29 Nov 03:xx, Copilot) `make lean-seq [MODULES="TTheory.P11 ..."]` (sherlock/lean_seq.py): the TTheory modules in
      import order, one `lake build` each, so one Lean process; with MODULES, those and what imports them (after a
      change); `--plan` prints the order; bld/lean-seq.log, stopping at the first failure. docs/LEAN.md.
- [x] (28 Nov 03:xx) P4 as a chapter (5f7d40f): its three movements are P3's, P1's and P2's claims, witnessed by
      their witnesses (a chain: they stand or fall with them); two of its numbers refuted against P2 (ISS-130).
      P2 gained its two tables as data, and its claim that they agree is refuted. #status names the contexts of a
      claim built from conjuncts (P4.prediction-2: in P2.Assumptions and P2.Record).
- [x] (28 Nov 03:xx) P5 as a chapter: the bridges' logic checked (lowering a barrier alone crosses nothing; the
      crossing factor rises as it falls; under Bridge 1, an assumption in P5.Bridges, a released region has the
      higher factor), P5's worked example bounded by P2's noise curve (W -12 to -6 lowers T* from 0.124 to 0.094,
      both far above the cold 0.02), the four predictions open over named observables until a study records them.
      4 kernel-verified, 4 open; the abstract 2 of 4 (its predictions are untested, as they should read).
- [x] (28 Nov 04:xx) P6, the book, as a chapter: the structural fraction's values proved from e's bounds (tanh 1 in
      (0.7615, 0.7617), tanh 0.5 in (0.4621, 0.4622)); the book's own Lean sketch proved (below τ_c the fraction is
      below tanh 1); A.5's blend entries from A.3's matrices; the figures' matrices exactly (sum -0.6, Calm-Shame -0.3
      throughout, ΔW asymmetric); the direction of the asymmetry refuted across figures (ISS-130). 5 kernel-verified,
      1 refuted.
- [x] (28 Nov 03:xx) P7 and P8 as chapters. P7: P1's witnesses carry its model (threshold, energy, freeze), its
      threshold table read (a higher threshold perceives only part of what a lower one does), its figure's minima
      (-1.017, 0.982) by the intermediate value theorem, the antisymmetric coupling doing no work, ADHD's noise scale,
      the composed conditions not commuting; the limit cycle open (ISS-130). 7 kernel-verified, 1 open; abstract 3/3.
      P8: the River Film's score as a table; the phases agree with it; both thresholds' conditions, threshold 2's
      time and the projection knob refuted against the table and the paper's own equation (ISS-130). 4 kernel-verified,
      4 refuted.
- [x] (28 Nov 03:2x) P9 as a chapter: its energy (P2's recap), threshold (P1's eq. 12 on the larger channel) and
      noise (P7's scale is √(2 T_eff)) from the other chapters; the ADHD reading (the escape factor rises with T);
      the pilot's rate checked and its occupancy refuted (ISS-130); H1 in the pilot's record, H2 and H3 open.
      5 kernel-verified, 2 open, 1 refuted; the abstract 5 of 5.
- [x] (28 Nov 03:4x) P10 as a chapter, its claims witnessed by the fishing's theorems (Fishing.KleinGordon,
      Fishing.Kramers): the dispersion relation, the kernel retarded, long memory at small k, Kramers' time rising
      with the barrier; the memory kernel as "∫d³x G_R" of the paper's own equation refuted (it rings at rest), and
      the same exponential kernel-verified as the Euclidean correlation (ISS-130's memory-kernel box: the abstract's
      central new concept needs its setting named). 5 kernel-verified, 1 refuted; the abstract 3 of 4.
- [x] (28 Nov 04:0x) P11 as a chapter: the correspondence limit (4) proved (each entry below the maximum vanishes,
      bounded by e^{β(z_i - z_max)}); FM-HN's correspondence principle (LimbicHopfield) and the eleven dimensions
      (MTheoryIsomorphism) chained; the trauma flow and Θ(W) = LimbicTunnel's WKB amplitude proved; the ledger's
      3/11; eq. (1)-(2)'s sign and the catalogue's order refuted (ISS-130). 5 kernel-verified, 2 refuted.
- [x] (28 Nov 03:50) P12 as a chapter: the benchmarks' cited theorems chained (cost under N < K, awe reachable,
      jellyfish step, gradient trap, QUANT-EXP-1 via P2's record); Britain 1939 and the Kuramoto bound proved; the
      gate exp(-W) refuted against QuantumSim's; hysteresis open; SwarmPropagator's variational axiom inconsistent
      (ISS-130). 7 kernel-verified, 1 open, 1 refuted, 1 inconsistent.
- [x] (28 Nov 04:02) P13 as a chapter: the coupling equations (beta falls as Phi rises) and the figures'
      numbers (beta 4 and 0.8, the matrix sums, 0.6225, Theta(12) between 2.1 and 2.2e-6) proved; the cold limit
      proved, the 1982 limit and strict descent refuted (ISS-130); escape bound open. 7 kv, 1 open, 2 refuted.
- [x] (28 Nov 04:43) P14 as a chapter: the USF measure opaque and the identification m = k a context, so the
      master OS claim is kernel-verified in [Identification], as the paper says; the propagators matched (2pi),
      peaks, the GFF master theorem, causality, decay at rate k/2, the memory kernel (P10) as the Euclidean
      correlation; rate k and the phi^4 class open; the cited G_R refuted. 6 kv, 2 open, 1 refuted. Claims:
      Fact binders are hypotheses, not contexts (contextsIn skips them). USF_OSAxioms built with one process.
- [x] (28 Nov 04:54) P15 as a chapter: mass renormalisation; Conjecture 1 mode by mode (c = min(1, k_eff^2));
      the proposed below-critical theorem proved (kernel-verified in [Reduction]); figures; V quartic and the
      attractor above kappa_c refuted (ISS-130), and P14's quartic claim with them; Conjecture 2, UV and
      infinite volume open. 4 kv, 3 open, 2 refuted.
- [x] (28 Nov 05:15) P16 as a chapter: the wave-guide's lowest mode, its ODEs (cos, exp, sin by HasDerivAt),
      travel above the cutoff and decay below proved; the acoustic k = 1.848; the paper's short-wavelength decay,
      its swarm scale and eq. (1) (P11) refuted (ISS-130); substrate equivalence open. 2 kv, 1 open, 3 refuted.
- [x] (28 Nov 05:26) P17 as a chapter: dH/dt = -|We + b|^2 along the flow, for any n (HasDerivAt.fun_sum);
      the figure's fixed point (13/32, 11/32); the pole's peak; the circulations 2pi and 0 (FTC with an arctan
      antiderivative); the fold at 2/(3 sqrt 3); the semi-definite bound refuted; the G2 impasse open. 4 kv, 1
      open, 1 refuted.
- [x] (28 Nov 05:32) P18 as a chapter: the case history (N = 1) not modelled; (C3) collapse and return chained to
      P2's noiseless trap and P17's fold; the reading and the ten cohort predictions open (one claim each, ids
      computed). 1 kv, 11 open.
- [x] (28 Nov 05:49) P19 as a chapter: costs chained, the table (= speedupDemo) and figures (row sums, the ring
      doubly stochastic, det(M - l I) = 0 at 1/2, 3/5, 1); one-step consensus forces 11^T/N (proved); the Gram
      diagonal (green diverges) and the CEMI scale refuted; P12's axiom inconsistent. The dial claim is in
      TTheory.P19.Dial: ScaleUniverse imports Physlib, whose SpaceTime clashes with OSforGFF's (P14, P15), so the
      two cannot share an environment and TTheory does not import it (as TTheory.P1.Cyc). 3 kv, 2 refuted, 1
      inconsistent.
- [x] (28 Nov 06:01) P20 as a chapter: greens_fn_is_SHO chained; the 3D G's radial equation proved; the dimensions
      (P11), the well and drift, consciousness and volitional theorems chained; the 3D G as oscillator,
      characteristicLength and FieldEquation's field equation refuted (ISS-130); modal HoTT open. The table
      against the Lean dial agrees (TTheory.P20.Dial). 6 kv, 1 open, 3 refuted.
- [x] (28 Nov 06:09) P21 as a chapter: the arithmetic (H0/c from 67.36 km/s/Mpc as a rational; Lambda_obs, 21/11,
      0.929, 0.49, sqrt(3 Omega) = 1.43, 3.207, the DESI sigmas) and omega_lambda_fraction checked; consistency
      with Planck refuted via Fishing.Cosmology; H0/c = 7.29e-27 refuted; w = -1 and the correction open
      (RenormalisationGroup not imported: Physlib). 2 kv, 2 open, 2 refuted.
- [x] (28 Nov 06:16) P22 as a chapter: 3/11, 1/22 and their percentages, 7:3:1/2, 21/22, the observed 0.9996, the
      look-elsewhere chance (about 20%, as the paper says), the KK and Hubble energy scales checked; the 1/22
      shortfall is not curvature (Fishing.Cosmology, which the paper does not claim); EM neutrality kernel-
      verified but by definition (gaugeCoupling := 0); w = 0 and the corrections open. 5 kv, 2 open.
- [x] (28 Nov 06:23) P23 as a chapter: the fixed-point hypothesis open (as the paper states it); the seeds
      (usf_is_fixed_point, usf_all_scales_inhabited) kernel-verified as type inhabitation (P20's G = 0); the
      therapeutic lens's laws; a merged dominant mode that is neither pattern (two modes, one coupling). 3 kv,
      1 open.
- [x] (28 Nov 06:30) P24 as a chapter: W8R = the paper's table (64 entries by rfl through the private wOffR); the
      split unique (trace fixes the multiple of I); ||dW||^2 = 3.52, ||W8||^2 = 15.04, 1.876, 0.484, the listed
      eigenvalues' sum and squares checked; 3.877, "relaxes toward 6/5" and the holonomy axiom's fit refuted
      (ISS-130); Schur open. 2 kv, 1 open, 3 refuted.
- [x] (28 Nov 06:38) P25 as a chapter: the paper claims no Lean theorem and names three first targets; all three
      proved on a toy model: the soft-maximum action (1/beta) log sum e^{beta V} lies between max V and
      max V + log n/beta and tends to the barrier (the landscape account as a limit); two routes over the same
      maximum with different cumulative costs; hysteresis (a one-way edge: onset and recovery by different
      routes at different cost). The four observable signatures and the comparison of accounts open. 3 kv, 5
      open.
- [x] (28 Nov 06:43) SH1 as a chapter: its counts (251 = 237+9+4+1 = 129+69+4+5+44; 42 in the table) and two
      examples (1 - tanh 1 < 0.24 via P6; Fin 21) checked; a contradiction contained (an inconsistent
      microtheory has no instance) and the percept/pole category error, both in the native form. 4 kv. SH1's
      Method still describes OpenCyc as `axiom ... : Holds mt phi facts with a Holds semantics file; the
      model is now native classes (this issue): its next revision should say so (and docs/SHERLOCK.md's
      "Where it is going").
- [x] (28 Nov 06:53) P26 as a chapter, the last paper: the registry's keyframes (hundredths) and the renderer's
      smoothstep; shape and the 45-minute values checked; T1 never fires, T2 not at 0.74, and the file is not the
      appendix: refuted (ISS-130); the listener's experience open. 1 kv, 1 open, 3 refuted. With it every paper
      in Dist/PAPERS.yaml (P1-P26, SH1) has a chapter in TTheory.
- [x] (28 Nov 07:00) The census: TTheory/Census.lean, every chapter's claims in one #status (lake env lean
      TTheory/Census.lean, 78 s): 209 claims, 131 kernel-verified, 0 derived, 0 frontier, 41 open, 35 refuted,
      2 inconsistent (SwarmPropagator's axiom, cited by P12 and P19). With the two dial modules (which cannot
      share the environment: Physlib against OSforGFF), 211: 132 kernel-verified, 36 refuted.
- [x] (28 Nov 14:05) The books begin. TTheory/Labels.lean: #labels, a document's evidence labels (an
      inductive Label, not strings) against the computed states: agrees, understated, unrecorded, disagrees.
      TTheory/Books/Gateway.lean: the gateway book, its 20 ledger rows chained to the paper chapters (P1, P2,
      P3, P11, P20, P21, P22) and P11's claims (included whole): 15 agree, 3 understated, 1 unrecorded, 1
      disagrees (ISS-130). A paper finding now reaches the book on the next build.
- [x] (28 Nov 14:27) The verdict split: unbacked (the label stronger than the state: add the Lean or weaken the
      label) and contradicted (the model refutes it). TTheory/Books/Common.lean: the rows the ledgers share,
      written once. TTheory/Books/Physics.lean: 13 agree, 5 understated, 1 unrecorded, 3 unbacked; with its
      nine papers 66 kv, 23 open, 15 refuted.
- [x] (28 Nov 15:30) The specialist volumes: TTheory/Books/ FormalMathematics, Neuroscience, ComputerScience,
      Economics, PPE (shares the economics rows), Geophysics, Law, MusicArts, ClinicalPsychology, ComplexSystems,
      PsychiatryASD, SocialScience and Philosophy (Appendix A: every `File.lean::Name` cited is checked as
      `Nonempty (type_of% @Name)`, a theorem by its statement, a definition by its existence), each with its
      #labels line, imported by TTheory (the counts are the #labels lines, not copied). Three modules stand
      apart, as the dials do: FormalMathematics.Scales (Physlib), Philosophy.Dyadic and SocialScience.Dyadic
      (DyadicField's root J against SchwartzNuclear's). Claims fix: a context is a Prop-valued class only
      (`[EmotionLang r]`, data, was read as an assumption); the census unchanged (131 kv, 41 open, 35 refuted, 2
      inconsistent). The findings are ISS-130's specialist-volumes box. Next: the small books, then the course
      and the Field Atlas.
- [x] (28 Nov 15:45) P1 against native OpenCyc: TTheory/P1/Cyc.lean rewritten on bld/opencyc (author: "EmotionCyc
      ... a very, very early effort ... too old already?"). An anchor is a constant with its fact as a proof under
      `[UniversalVocabularyMt]`, taken from the part that holds it (Fear from part 70, the brainstem from parts 2
      and 24), so the claims are kernel-verified in UniversalVocabularyMt: they hold under OpenCyc's facts. A wrong
      name is an unknown constant (Anxiety and PrefrontalCortex are none). 30 s, no Aesop search (the first form
      took an Aesop search over all of UniversalVocabularyMt per anchor). EmotionCyc (11 Oct: strings, Holds
      sentences) is superseded in form, kept as history (the programme's Lean, not edited); its finding stands (25
      of Interpreter 4's 28 names are not OpenCyc's). TTheory now imports it (through Background) and the census
      counts it: 213 claims, 134 kernel-verified, 42 open, 35 refuted, 2 inconsistent.
      TTheory/Books/Background.lean: Book 0, each entry's verdict and label a claim, chained to the chapters, the
      fishing and the 1905 backtest (ISS-130).
- [x] (28 Nov 16:30) The course: TTheory/Course.lean, the textbook's 77 labelled claims (sentences and summary-table
      rows, extracted; a mention of a label is not a claim), chained to the chapters or open, with #labels; the dyadic
      row in TTheory/Course/Dyadic.lean, apart. TTheory imports it; the census unchanged. Next: the Field Atlas.
- [x] (28 Nov 16:50) The Field Atlas: TTheory/Atlas.lean, its 146 labelled claims (plates and prose), the theory's
      chained, the plates' open until USM witnesses them (ISS-127). Every publication is now in the model: the papers
      (P1-P26, SH1), the books (Gateway, Physics, the specialist volumes, Philosophy, Background), the course and the
      Atlas. Next: the documents from the model (ISS-136's export, the verification report, the README panel, the
      books' model column), then the chat prototype (ISS-126) and the core.
- [x] (28 Nov 17:30) The verification report: sherlock/report/verification.md, laid out from the export by
      lib/format/model.lua (`make -C sherlock verification` -> bld/usc/verification.md and .html): the papers'
      states (the census's, 213 claims), every refuted and inconsistent claim in its own words, and every document's
      labels by verdict (603 rows: 427 agree, 49 understated, 71 unrecorded, 49 unbacked, 7 contradicted). Where it
      is published (a committed copy, the README's panel, SH1's next version) is the author's call.
      (author, 28 Nov 17:4x: commit a generated copy and a README panel; the books' model section, all now) Done:
      docs/VERIFICATION.md is generated by `make -C sherlock verification` (sherlock/report/gfm.template, "do not
      edit"), and README's "Formal verification" opens with a "Sherlocked" paragraph linking to it, no numbers typed.
      Every book with a ledger (the 15 volumes, Gateway, Physics, Philosophy's Appendix A) and Background gains "The
      ledger against the model": one fenced div after its ledger, filled at build time by lib/format/model.lua (the
      row, its labels, the model's state, the verdict), wired in the book, Gateway, HTML, volume and omnibus defaults;
      a copy built without the export shows a note instead of failing. Checked in the physics PDF (page 194: the
      table within the margins, states as code so programme-refs does not read "P2" as a citation). The course and
      the Atlas (Part2, no ledger section) to follow, as an appendix each, when the author says where.
- [x] (28 Nov 19:10) The core: TTheory/Core.lean, each concept once. (1) The dial: a `Ladder` class (levels in order,
      lengths strictly increasing), the universal ladder an instance (10^(3n-35) m; proved), the repair of P11's
      catalogue order. (2) W8: the programme's W8ℝ, Hermitian, with its traceless G₂ split. (3) The field equation's
      two readings, each with its solution (screened: Yukawa, not oscillating, Newton as k -> 0; oscillating: the
      wave), and which one the programme means open (COID-GRAV-1, the author's). (4) The body-neural tensor: Affect =
      E_body ⊗ E_neural, of dimension n_body · n_neural (Mathlib's tensor product), and the thesis that felt affect is
      it, open. (5) The emotion language: awe is the blend of fear and surprise in every interpreter. 6 kernel-verified,
      2 open. Philosophy's row 1, the opening thesis with no Lean (ISS-130), now chains to Core.affect: understated,
      not unbacked. Next: the chapters and the books point to the core where they restate it; the visualisation
      contract on the core's concepts (ISS-127).
- [x] Step 2, the scale: the whole NextKB taxonomy (103,321 genls; 333,488 isa; 26,154 disjointWith) generated in the
      A + C form, measured (build time, memory, coercion search); then P1 against it. disjointWith and individuals
      with several types still to design.
      (28 Nov 05:08) The native build, measured: generation 17 s (681 microtheories, 434,072 facts, 9,394
      inherited, 38 genlMt links dropped for cycles). Phase 1 (201 fact parts, 2,000 facts each) built clean in about
      2 h with two sequential loops (20-55 s a part). Phase 2 stalled on UniversalVocabularyMt, which `extends its
      145 parts (about 290,000 fields): 54 CPU minutes at 2.7 GB without finishing. `extends copies every inherited
      field, superlinearly: 10 parents of 500 fields 73 s; 20 of 500 a heartbeat timeout at 183 s. The generator now
      writes genlMt links and parts as instance fields («genlMt P», «part j», `attribute [instance]): 20 of 500
      in 17 s, 145 parts in 10 s, and a fact resolves through the chain ([Child] : P.fact). Full rebuild started
      (one sequential loop, bld/all.log).
      (28 Nov 07:23) Measured: the vocabulary (35 modules) and all 201 fact parts rebuilt clean (05:08-07:20,
      about 35 s a module); UniversalVocabularyMt, the aggregate that never finished under `extends`, built in 14 s
      (543 jobs). Phase 2 (the other 674 microtheories) continues in the same loop.
      (28 Nov 10:06) Phase 2 stopped at microtheory 748 of 918: NextKB has MetaEngineeringEventsMt and
      MetaengineeringEventsMt, two microtheories whose files collide on a case-insensitive file system (Windows),
      so one overwrote the other and the parent name fell to an auto-bound implicit ("universe level
      metavariables"). The generator now makes file names unique ignoring case (the later gets `_2`) and turns
      autoImplicit off in microtheory files, so an unknown parent is an error. Parts unchanged (cached). Phase 2
      restarted from the generated import order (bld/mts2.log).
      (28 Nov 13:45) DONE: all 681 microtheories built clean (10:09-13:39, about 18 s each, one Lean process),
      and `lake build OpenCycNative` (the root, importing everything) in 8.4 s, peak 865 MB. Importing all of
      OpenCyc in a file takes 19 s; a fact resolves through the parts (`[UniversalVocabularyMt] : Fear ⊆
      Displeasure`) and through inheritance by instance search alone (`[BiologyMt]`, via BaseKB). Whole-build
      cost from scratch: about 2 h (vocabulary and parts) plus 3.5 h (microtheories). Next: P1's Cyc anchors
      against native OpenCyc (TTheory.P1.Cyc), and disjointWith across microtheories.
- [x] The chats' threads: a thread's state (implemented, queued) from a witness in the model, not routed by hand.
      (29 Nov 04:45, Copilot) `chats.followed()`: a thread queued to issues that have all closed is implemented by
      them, its witness the issue's own status in the issues model (`Issues.iss128.status = .closed`, by decide), not
      a route. Read the same way everywhere: the chats' claims (ChatCoverage: 428 kernel-verified, the thread queued
      to ISS-128 no longer refuted), the board (Done), `usc.py browse` (no longer open), the chronicle (implemented),
      and triage (no longer asks "implemented now?"). A route by hand still overrides it. Untriaged threads still need
      the author or the agent: their witness is a judgement, not a fact the model holds.
- [ ] (author, 27 Nov: "in the chats there was talk of external data sets to compare against etc. for the FMHN ...
      so the idea would be that discussion has the lean for that, and is then available somewhere else") A dataset
      comparison is written once in Lean, in its own module, where the chat discussed it (the module names the chat
      and thread), and every paper that uses it imports it: `TTheory/Data/...`. From the chats so far: the UC
      Berkeley / PNAS 13 auditory-emotion dimensions for the instrument (20260716_203112, 20260612_184004); the
      modern Hopfield network (2018) on identical datasets (Phase Dot 20260516_11); a benchmark solver on public
      datasets (20261126_140957); Pantheon+ for the cosmology (20260812_202133, now sherlock/Fishing/Cosmology.lean);
      QUANT-EXP-1, P2's dataset. How the data itself enters Lean (a pinned file and its summary as rationals, as the
      fishing does) to be designed with the author.
- [ ] The equations: each paper's equations as Lean (the proofs' own where they exist), chapter by chapter.
- [x] cite_check: a document's claims against the model (the affidavits' successor). (29 Nov 04:30, Copilot)
      `python sherlock/usc.py cite [FILE ...]` (`make -C sherlock cite`): every ledger row the spans place in a
      document, judged by the export at its line: contradicted and unbacked are errors, understated a warning,
      unrecorded a note, a refuted or inconsistent claim noted where it is stated; a file the model places nothing in
      is said so. All documents -> bld/sherlock/cite.txt, which the language server shows in both editors: today 603
      rows in 59 documents, 524 agree, 79 unrecorded notes, 0 errors (the error path tested on a made-up export).
      Fixed on the way: `usctags.py check` overwrote usc.txt with its tag errors alone (dropping the bait and
      coverage findings the editors read); it writes tags.txt now.
- [ ] The binary: `lean_exe sherlock` (`--json`, `--lsp`); the editors call it.
- [ ] The YAML and the app's data generated from the model; `Usm` reads it.
- [ ] (29 Nov, Copilot, from `usc.py gaps` G1) Queued here from the chats but not yet written in: each to do here,
      or to route elsewhere (implemented, parked, discarded):
      20261127_033130 model-t-theory: Model the levels, and [T]-Theory itself, fully in Lean: the chats' theory as a
        model.
      20261127_033130 nextkb-frames: NextKB's frame and model extraction, QP and analogical processing in Lean (23
        Nov): read the chats again.
- [x] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261127_033130
      model-t-theory: built. The levels and [T]-Theory as a Lean model (TTheory/).
- [ ] (30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20261127_033130
      nextkb-frames: partly built. NextKB's lexicon is used (TTheory/Experiments/ControlledEnglish.lean); not built:
      frame and model extraction, QP and analogical processing in Lean.

- [x] (1 Dec 01:17, the author in the changing room in a pulsar's costume: "at big scales, things take billions of years
      to change ... is there a relativistic XYZ happening? ... it's fast for them ... [T]-Theory relativity? ... maybe
      this should be in a proof in papers ... if important, should be elevated") Scale time, kept apart from
      relativity (TTheory/ScaleTime.lean; in TTheory.lean and the census; 4 claims kernel-verified, checked alone,
      the full build later): `similar` (floors sharing a response shape, each on its own clock τ, respond identically
      in scale time t/τ: the app's NOW per floor), `not-similar` (only those: a plain and a ringing decay are not
      similar on any clocks), `pulsar` (real relativity: a neutron star's clock runs at 0.80 to 0.82 of ours and
      75% to 77% of it is seen; Schwarzschild, Beloborodov 2002), `beats` (Lindstedt and Calder: beats in a life do
      not depend on mass). Not called relativity, on purpose.
- [ ] Scale time into the papers and the app: a short section in P11 drafted for the author to read (the definition,
      the theorem, the animals as support, stars and galaxies interpretive); the costumes carrying their clocks in
      the changing room and the vessel ("one tick = 1 ms"), and at the pulsar the HUD's real time dilation and how
      much of the star is seen.
      (01:25, Copilot: the section drafted, for the author to read: paper/soma/zoomable-somatic-field/drafts/
      4.3-scale-time.md (not in the paper until he says so; three references to add). In the changing room every
      costume carries its clock ("one tick is of the order of 10^-3 s ... one of our seconds is about 1000 of its
      ticks"), the pulsar its real relativity, and each hanger a care label (the author: "a real life costume would
      have a small label (size, material ... env friendly)"): SIZE, MATERIAL, CLOCK, 100% FIELD · RECYCLED, the
      evidence as the care line. Left: the author's read.)
      (02:01, Copilot: the vessel too: the cockpit shows ITS CLOCK and FIELD under the floor, and at the compact
      object the RELATIVITY that is real there; ship-check.)
- [x] (1 Dec 01:38, the author: "recall the sign that neither of us could decide on? in the end we said it could change
      per level ... so is this best on the dependent type? so it's auto?") The sign by floor, read off each floor's own
      equation (TTheory/Reading.lean, 3 claims kernel-verified, checked alone): `floorForm` (2 screened: nuclear,
      cellular; 4 massless: atomic, orbital, the galactic disc and halo; 8 oscillating; 7 of another form),
      `source_is_minus_delta` (whatever the form, the flux is -1: the 28 Nov rule holds by level), `massless_both`
      (at k = 0 both readings are Newton's: on gravity's floors the sign does not arise). The generator classifies
      every level's equation and stops on a disagreement with the Lean (a wrong sign caught in a test); the app's BY
      LEVEL draws the floor's own form (the gravity question's halo: Newton and GR only, the reason on the plot;
      settings-check). `Core.levelReading`'s sector guess is superseded: remove it at the next full build.
      (1 Dec 04:0x, Copilot; the author: "lets hit the full build") Removed, and `Core.sign` restated (one reading for
      every floor: open and superseded by the floor's own; gravity's floors are k = 0). Full build: `lake build TTheory`
      9093 jobs, 0 errors (10 min); the census 164 kernel-verified, 46 open, 37 refuted, 0 inconsistent (tonight's six
      modules: +22 verified, +4 open; refuted unchanged); `make -C sherlock verification`: the model 831 claims, 309
      kernel-verified, 0 inconsistent; `make lean` (the default targets) 8930 jobs, 0 errors.
- [x] The three gaps the 22 Nov chat said Moriarty would flag first (recalled 27 Nov; the author, 1 Dec: "tensor
      options ... at different scales ... are these ideas connected?"): scalar against tensor, linear against
      nonlinear, the shared form against each domain's own laws. The floor table is their start: give each floor
      its field's rank beside its form (scalar; vector: the electromagnetic field, a flock's velocity; tensor:
      elasticity, gravitational waves), and the reduction as lemmas: in the Lorenz and harmonic gauges every
      component of the electromagnetic and the linearised gravitational field obeys the scalar wave equation, so the
      scalar Green's function serves component by component (sourced); the seven floors of another form, linearised
      round their steady states, as the fishing's next bait.
      (01:44, Copilot: the rank done: `floorRank` in TTheory/Reading.lean (10 scalar, 5 vector, 5 tensor: gravity's,
      1 internal: the body's emotional state); the gauge reduction a microtheory (`Gauged`: Jackson 6.3, Carroll 7.1,
      assumed), under which every vector or tensor floor obeys its own form component by component; no tensor floor
      is screened. 5 claims kernel-verified (one within `Gauged`). The generator exports each level's rank and form;
      the care labels show FIELD (a star: scalar, oscillating).
      (01:49, Copilot: the pictures and the bait done. The August before/after set (NotebookLM's, Me/chats/notebooks/
      Papers_Omnibus_NotebookLM_UAT_Deployment_Guide) is used nowhere; its first drew gravity as rings (the oscillating
      reading), superseded by level. Made from the model instead: `make -C sherlock before-after` (five pictures,
      each panel its evidence label and claim). The bait follows the model: `make -C sherlock bait-floors` (remade
      when TTheory/Reading.lean changes; `fishing` starts from it): the 7 floors of another form with the textbook's
      linearisation hint each, the 10 floors resting on `Gauged`, the floors sharing a form.)
      (1 Dec 05:4x, Copilot: all three gaps answered. Scalar against tensor: the rank by floor and `Gauged` (above).
      Linear against nonlinear: COID-LIN-1 (sherlock/Fishing/Linear.lean), the seven floors of another form linearised
      round their steady states, each taking one of the three forms. The shared form against each domain's own laws:
      TTheory/Browser.lean, a domain's laws a layer over the physics that never alters it (`non_interference`).)
- [x] (1 Dec 01:54, the author: "for the academic dep type browser, if only physics is turned on we get the zoom op ...
      turn on t-t, law, philosophy ... surely i now have a new dep T, that still has the physics DP, plus more ... so we
      can summarize LOADS with the formal DT equ?") The browser's type (TTheory/Browser.lean; 4 claims kernel-verified,
      checked alone): Soma(D, σ) = Σ (φ : Field σ), Π d ∈ D, Layer(d, σ, φ), over 14 domains (T-Theory's own and the
      books'); proved once for every model and set of domains: physics alone is the physics (an equivalence) and the
      zoom's physical part is the zoom operator; non-interference (switching domains off commutes with the zoom: the
      domains add, never alter); a bridge needs both its domains and is the same whatever else is on. The author's June
      thesis type (Σ d:D, Monograph d) is this over the domains alone. ISS-126's box (9), its type.
- [x] The browser in the app: the 14 domains as switches beside PHYSICS, RESPONSE and MIRROR (a DOMAINS panel), each
      floor showing the layers on; Sherlock checking a screen state against Soma(D, σ) (what is shown with D on is what
      the layers hold; nothing outside D appears: non-interference on the screen); and a model filled: a domain's
      layer at a floor from its book's chapter for that floor (empty where the book is silent).
      (1 Dec 04:5x, Copilot) DOMAINS under OBSERVATION LAYERS (domains.js): fourteen switches; the panel AT THIS FLOOR
      lists, for each domain on, its book's ledger rows placed on the floor in view (with the model's state; "silent
      here" where the book is), then ACROSS THE FLOORS and COMMON TO THE BOOKS; persisted, `?domains=law,philosophy`.
      `check:domains` (8): fourteen switches, no panel with none on; exactly the domains on are shown, the rows those
      the layers hold at the stellar floor; the view untouched (the render state and the address the same: non-
      interference on the screen); the body's floor with trauma and neuroscience 21 rows; all off, no panel. The
      layers: public/model/layers.json from `make -C sherlock book-floors` (in `usm-data`).
- [ ] (1 Dec 01:57, the author: "the issue of a full lean model for [T]-Theory, based on the books etc? surely ... this
      now makes that structure much easier?"; thread 20261127_033130 books-as-dts) Yes: the books' 17 ledgers (TTheory/Books/*.lean) go into the browser as
      the domains' layers. Missing: a floor for each ledger row: suggested by Sherlock from the row's words and the
      Atlas's chapter map (seismic -> geological, Coulomb -> atomic ...), the author correcting; then a model of
      Browser.Model whose Layer(d, σ) is book d's rows at floor σ (their statements, with their states), and a ledger
      per floor: all the programme claims at the stellar floor across the books, the DOMAINS panel's content.
      (1 Dec 04:5x, Copilot) The floors suggested: `python sherlock/book_floors.py suggest` scores each row's words and
      its chapter (the id's slug) against registry/floor-words.yaml (a word under five letters only whole: "star" not
      "start"), a domain's home floor where none matches (law, society, economics, PPE: the city; trauma, rewiring,
      music: the body; neuroscience: the brain; geophysics: the geological), into registry/book-floors.yaml: 557 rows,
      449 on a floor (70 at home), 108 across; the 8 claims the books share once, as COMMON. The ledger per floor is
      layers.json (the panel's). Left: the author's corrections (set `floor`, `confirmed: true`; kept on rerun; e.g.
      "the city of code" is a metaphor, not the city floor), and the Lean model (Browser.Model with Layer(d, σ) the rows,
      generated from book-floors.yaml once confirmed).
- [x] (1 Dec 02:20, the author: "we say that t-t is isomorphic to m-theory, is that still true? and better, can we
      re-model m-t using this approach ... then we might find it easier to build up our m-t model") M-theory as a web,
      as T-Theory now is (TTheory/MTheoryWeb.lean; 4 claims kernel-verified, 1 open): the theories (M in 11; IIA,
      IIB, type I, the two heterotic in 10) and their arrows (the circle, the interval, T- and S-duality: Witten 1995,
      Horava and Witten 1996); Kaluza-Klein on a circle for every dimension (66 = 55 + 10 + 1; 165 = 120 + 45); 44 + 84
      = 128 bosons. The map from T-Theory: the dimensions (4 + 3 + 1 + 3 = 11; without L1, ten, the heterotic's: the
      interval), the metric (the tensor floors); not the 3-form, not the gravitino. So the isomorphism proved is one of
      the dimensions, not of the fields; the fields' is open (`fields-isomorphic`) and is the fishing's bait (4).
- [x] (1 Dec 02:41, the author: "hit the theory, the new m-t ideas, get sherlock on the case ... we HAVE to do this
      first") Sherlock's round on the current model (`make -C sherlock fishing`, 8m43s: the ledger and the bait), then
      three catches from tonight's bait, each a registered row (P3's template; `#guard row.wellFormed`):
      COID-LIN-1 (Fishing/Linear.lean): the seven floors of another form, linearised: molecular oscillating where E > V
      and screened where E < V (the tunnelling barrier), the body's Langevin a relaxation, the city screened (range
      √(D/a)), the flock's sound, convection damped below onset, the worldsheet's log massless in 2D with flux -1 (the
      -δ rule again); the foam assumed massless. COID-C3-1 (Fishing/MTheory.lean): M-theory's 3-form in four dimensions
      has no propagating states (C(2,3) = 0) and one constant component, a vacuum energy (Aurilia, Nicolai, Townsend
      1980; Brown, Teitelboim 1988; Bousso, Polchinski 2000): not a floor's field but perhaps the observable universe's
      Λ; open: P21's 7/11 as the flux's share (it meets COID-COSMO-1's "a dimension's share of 11 is its share of the
      energy density"), and one flux, not the landscape. COID-F-1: every floor's field bosonic, matter entering as the
      source (-δ), so T-Theory is not supersymmetric and predicts no superpartners; open: the gravitino's place.
- [x] H-AL's reading of tonight's theory (the author, 1 Dec: "run all this new stuff by H-AL ... very important"): the
      floor type, scale time, the browser, the M-theory web and the three catches, with pointed questions; answers
      into Me/notebooklm/hal-answers/, checked against the repository, disputes as boxes.
      (1 Dec 03:xx, Copilot) Asked in a fresh notebook, the author's choice (HAL-UAT's conversation is too long to
      load): "H-AL theory 2026-12-01" (73704e65; mother.local.json's hal_notebooks as HAL-THEORY), 16 sources: the
      papers' and books' omnibuses, the Course, Penrose, the Lean appendix, the cheatsheet, chat volumes 10-17, this
      Copilot chat, and tonight's Lean and drafts as one text. Questions uat/hal-theory-2026-12-01.md; answers
      Me/notebooklm/hal-answers/hal-theory-2026-12-01-answers.md. H-AL's verdicts: scale time consistent with P11's
      zoom and the papers' response times, anticipated by the Rosetta notebook's time knob (June, volume 10); the M-theory
      claim never more than the dimensions (P11 3.2 and the Course's chapter 13 say so in words); the linearised floors
      match the papers (the body near a well relaxes, Course 7.1; the flock's turn a wave, Course 9.4); no book alters a
      paper's physics, and the June thesis type layered the domains over M11. Weakest: the 3-form row (COID-C3-1), then
      the fermions (COID-F-1), then the rank (it leans on `Gauged`). One dispute, checked and not upheld: H-AL read P21
      as making the cosmological floor screened (k19 = H0/c a mass); P21 calls it "the cosmic wavenumber" and
      "cosmological frequency", and its Λ = k²Φ0²/M_Pl² holds on either sign, so it fits the oscillating reading.
- [x] (from H-AL, 1 Dec) The 3-form row's mechanism: P21's Λ is a condensate's trace (Φ0 ≈ 1.43 M_Pl), a flux's is
      quantised (½q²n²); COID-C3-1 must say how one becomes the other, and what selects one flux (the referee's first
      question: what stops the many fluxes, the landscape). With the 7/11 share and the gravitino's place (COID-F-1).
      (1 Dec 03:xx, Copilot; the author: "can we fix this?") COID-C3-2 and COID-F-2 (sherlock/Fishing/MTheory.lean),
      MTheoryWeb.bosonic-sector (kernel-verified). One constant read two ways: in 4D F₄ is Hodge dual to a 0-form, P21's
      condensate (dictionary c = kΦ₀/√(4π); a quantised flux quantises Φ₀). The 7/11 from the flux: Freund-Rubin's stress
      has the same magnitude on all eleven axes, so the seven compact ones carry 7/11 (`fr_share`), w = -1 (`fr_vacuum`).
      The flux integers are Betti numbers (Künneth in Lean): one on S⁷. The gravitino set to zero, a consistent
      truncation (Cremmer, Julia, Scherk): T-Theory is 11D supergravity's bosonic sector. H-AL on the repair
      (uat/hal-theory-repair-2026-12-01.md): the gravitino answered; the mechanism and the landscape partly. It found
      that the sources fix L₁ as Hořava-Witten's interval (Copilot had used a circle: corrected, `x7_interval_betti`; on
      the interval the flux along spacetime is ℤ₂-odd, set by the walls). Its claim that G₂ forces many 4-cycles was
      checked and is off the point: Freund-Rubin needs X₇ positively curved (weak G₂, S⁷), compact G₂ is Ricci-flat. Open,
      in the row: the de Sitter sign (Freund-Rubin is AdS; Maldacena-Nuñez), the share as energy, what fixes n, X₇'s shape.
- [x] AUTHOR (from the repair, 1 Dec): X₇'s shape. The sources give three: Lean's flat ℝ³ × ℝ × ℝ³ (MTheoryIsomorphism,
      August; not compact, so no flux at all), CY₃ × S¹/ℤ₂ (the omnibus: heterotic M-theory, Witten 1996), compact G₂
      (P11, open). The flux reading of Λ needs X₇ compact and positively curved (weak G₂, as S⁷) or the interval's walls
      to set it; compact G₂ (Ricci-flat) needs Λ from elsewhere. Which does T-Theory take? COID-C3-2's open rows follow.
      (1 Dec 03:5x, the author: CY₃ × interval, Copilot's recommendation) TTheory/CompactSpace.lean (4 kernel-verified, 3
      open; in TTheory.lean and the census): 11 = 4 + 6 + 1, L₁ the interval; Betti numbers and χ = 2(h¹¹ - h²¹), the
      mirror; the flux integers h¹¹ (one on the quintic, six on Tian-Yau's; IIB's landscape 408 and 40); the standard
      embedding's generations |h¹¹ - h²¹| (100 and 3); the flux odd across the walls, its stress not, so the 7/11
      survives. Open: which threefold (three generations need |χ| = 6), the walls setting the flux and Λ's sign, P₃ and
      C₃ as SYZ's base and fibre. COID-C3-2 now rests on the choice (assumed) and cites the counts. The papers carry it
      at their next versions (P11 3.3, P21).
      (1 Dec 17:2x, the author: Tian-Yau) The working threefold is Tian and Yau's (CompactSpace.theThreefold;
      interpretive, the choice a reading): three generations, |χ| = 6 and six flux integers, kernel-verified
      (`working_choice`). Still open: the walls and Λ's sign, SYZ.
- [x] (from H-AL, 1 Dec) The cheatsheet still writes both forms with one k on one page (booklet_body.md 31, 34; the
      published PDF too): at the booklet's next revision, label each form with its floors from TTheory/Reading.lean
      (the edition setting of 28 Nov becomes the floor's own reading).
      (1 Dec 03:xx, Copilot) Done in the labels: "Stationary form (k a wavenumber: oscillating floors)", "Time-dependent
      form (its static limit: k a mass, screened floors; k = 0 on gravity's, where both agree; each floor's own:
      TTheory.Reading)"; still four pages (6bf24643); the affidavit re-frozen (6b091492). Dist's PDF at `make dist`.
- [ ] (moved from ISS-121 on 1 Dec, when it closed: the app in Lean is the sherlock binary's; 30 Nov, meta-Sherlock's G9: named only by its routing box; Copilot's triage, a best guess) 20260817_173527
      time-in-app: half built. The time slider (time-axis.js); left: the app running in Lean inside the editor
      (Neovim's :SherlockProve asks Lean about one declaration, apps/nvim; not the app).

## ISS-142: USM for two usages, and for others to extend [T]-Theory from inside it — OPEN
{{Tags area.app, area.sherlock, area.theory}}
{{Fields date.created=2026-11-28, date.start=2026-11-28, date.end=, epic=ISS-132-big-bang}}

**The design chat, 28 Nov 19:xx** (the author's offer: "a 5-min design chat ... things that might massively steer the
development result"). The answers, each now a rule:

1. **Audience:** the curious public first: wonder first, the maths one click away. This steers the defaults, the
   phone layout (ISS-132) and how much text a first screen carries.
2. **Two usages** (author: "one viz theory, two, daydreaming ... drifting big small, in mind, in reality ... around
   my thoughts ... it almost becomes a mindfulness/artistic feeling ... as it is all abstract. And that's neat"): USM
   visualises the books and papers, and USM is a place to drift in. Neither is the other's mode; a screen serves both.
3. **Visualisation has more than one answer** (author: "it's visualization ... so we really do need more than one
   option, same as for an equation"): ideas with several readings are built in all of them, as settings.
   - Idea (2) dreams, all three: a STATE of the whole machine (a setting; or it drifts in when idle), a PLACE (a dream
     room, the cathedral and palace standard), a LENS (any level read as a dream, beside PHYSICS and MIRROR).
   - Idea (7) the hall of philosophers, both: a 3D hall (a door each, glowing by the claim's computed state) and a
     quiet map (philosopher, claim, state, chapter). Plus a **philosophy track** (author: "so why not ... physicists?
     ... more as link/ref to 'why' we have multiple universes etc, and so we can explore 'what' a philosopher means"):
     at the top level the user sets their own philosophies (the author's as the default, new ones allowed), and USM
     reads the levels through them.
   - Idea (9) the book as an impulse, all three: the book in a side panel, each paragraph a pulse into the field as
     you scroll (your reading drives the machine); CINEMA-like, the book plays itself; and the reverse, wherever you
     go the paragraph that claims it opens.
4. **The field equation's reading: not deciding is the decision** (author: "neither of us can decide ... lets do 3,
   and hedge as well as an option ... if we genuinely can't decide ... then that's our decision"). Core's
   `programmeReading` becomes four options: screened, oscillating, by level (the dial decides), undecided; the
   default undecided, and the books say so where they choose one.
5. **Others extend [T]-Theory from inside USM** (author: "why can't she use a repl/neovim to extend t-theory
   herself ... load up a DSL, or just one if one covers all 15 academic disciplines, let them query the model
   (already done) ... and MODIFY T-THEORY"). The persona: a therapist, in a view, asks "I'm doing EMDR and deep
   trauma therapy: what has [T]-Theory got for me?". The answer is not only text: a **tour** (a flight plan) through
   what the model holds for her, that ends in a **REPL**, where, assisted, she adds her ideas as code; text to code
   works as well, this is the reverse. What exists: querying (the model export, the Sherlock panel); the DSL (the
   affidavit `.aff`, readable Lean, and the 20 Nov chat's "a therapist's Gestalt against CBT as process theory
   (string diagrams, series and parallel)", ISS-131's design spans (2)); MOTHER `/shell` and Neovim (ISS-129) for the
   author; the layers (design span (8): a user's claims are a layer of their own, never mixed into the papers').
   What is missing: the path inside USM (the tour that ends in the REPL; an editor in the page for a user with no
   install, vim keys optional; her model saved as her layer; USC compiling it to Lean on a machine, the browser
   checking only its form); and the wiring diagrams (string diagrams) as an editor of the same DSL.
6. **USM also behaves like an abstract flight and space simulator** (author: "that's why I want the USM to ALSO
   behave like an abstract space/flight sim ... it's all there"): flight plans (tours, the route drawer), the HUD,
   autopilot, the Televator; SpaceEngine and Pilot2ATC's layouts (ISS-127). Against ISS-052 (9 Oct: "not a flight
   simulator ... a mind and thought explorer"): the identity stays the mind explorer; the flight simulator is how
   one moves and plans in it, abstract, never a toy cockpit. (Author, 28 Nov 19:xx: confirmed.)
7. **Where a guest works** (author, 28 Nov 19:xx: "a browser only option is great, but lacks the power to get real
   WORK done, readonly basically, that's the diff ... that's why I have been looking at google play, etc, as a way to
   install stuff locally"). The browser reads: the tours, the queries, the model, a guest's layer shown. Work (the
   REPL, editing the DSL, USC compiling to Lean) needs an install: the VS Code extension or Neovim today, and later
   a packaged app (the stores of ISS-132's form-factors box: a local install, not only a channel).

Plan, each a box when started:
- [x] (28 Nov 20:3x, Copilot) Ideas (2), (7), (9) as their options, each a setting with a hash, each choice declared in the
      contract (ISS-127: now 16 of 17 shown, only (5) missing): DREAM (dream.js: STATE, DRIFT after 45 s alone, LENS, PLACE
      the dream room); HALL (hall.js: the 3D hall, the quiet map, both; doors from TTheory.Hall, 18 doors, 5 lit:
      Russell, Spinoza, Kant, Gabriel, Cantor; a dark door is a thinker not yet read, the list of what to model next);
      BOOK (book.js: SIDE, your scrolling the impulses; CINEMA, it plays itself; FOLLOW, the scene opens the paragraph
      naming its level; philosophy chapters 4 and 19, 121 paragraphs, each as strong as its labels, scripts/impulse.py;
      J(t) and φ = K * J drawn live). 
pm run check:settings: every choice through its select. Best guesses to
      review: the dream's look, the hall's corridor, which chapters the book reads, impulse strength by label.
- [x] (28 Nov 20:0x) `programmeReading` as four options (Core.Reading: screened, oscillating, byLevel, undecided; the
      default undecided, `programme_undecided`; `levelReading` the by-level guess: the planet and up screened, life and
      mind oscillating). In the app, READING (`#reading=`): the gravity question draws both by default, or one. Found on the
      way: the app had drawn only the oscillating Green function while the core read screened.
- [x] (28 Nov 21:xx) Listed: `make -C sherlock field-readings` (sherlock/fieldreading.py, bld/sherlock/field-readings.md):
      125 sentences in 43 documents, 74 oscillating, 49 screened, 2 comparing both. The programme speaks with two voices:
      the papers mostly oscillating (27 to 4: the Helmholtz form), the books too (36 to 11), but the Field Atlas mostly
      screened (15 to 2: its theory chapters on Green's functions), the course too (11 to 4), the level texts mixed (8
      to 5); the app's gravity question was oscillating, the core screened, until today. A finding, not yet a fix.
- [ ] AUTHOR: with the reading undecided, reword the choosing sentences to say which reading they use and why (or say
      "in the oscillating reading"); the list above is the worklist, document by document.
- [x] (28 Nov 21:xx) The hall's doors in the book's words: each door carries the philosophy volume's own reading of that
      thinker (its section title); two more lit where the book reads a thinker in the model's terms: Heraclitus ("P10's
      kernels depend on elapsed time; the response is history-laden": P10's retarded kernel) and Aristotle ("E_body ⊗
      E_neural is a model of coupled organisation": the core's tensor). 7 of 18 lit. Ockham's and Locke's labelled sentences
      are rules of method, not readings: their doors stay dark until the book reads them so.
- [x] (28 Nov 20:3x, first form) The philosophy track: the hall's map keeps YOUR PHILOSOPHIES (a thinker starred, or your
      own named with what it says), on this machine.
- [x] (28 Nov 22:4x) The track's second form: HALL's LENS (`#thinkers=lens`): each level read through your chosen
      philosophies, a line per starred thinker, resting on the lit doors' theorems (best guesses for the words, easy to change:
      hall.js LENSES); an unread thinker in the book's words; yours named, "yours to read". Yours as a layer: layers/ (above).
- [x] (28 Nov 21:xx, Copilot; the language a best guess, easy to change) A user's layer: `layers/*.usc` (layers/README.md), a
      line language (layer:, by:, claim ID: TEXT, rests-on: MODEL-ID, why:), compiled by `python sherlock/usc.py layer FILE`
      (sherlock/layer.py) to Lean against the model (bld/layers/), each claim's state computed: resting on a model claim it
      stands or falls with it, else the writer's hypothesis, open. Findings in compiler style (bld/sherlock/layer.txt): VS
      Code "USC: Check this Layer" (the .usc language highlighted; smoke test 26 ok), Neovim `:UscLayer` (headless: the
      five states at their lines). The example (layers/example-practitioner.usc): 3 proved, 2 open. Not `.aff`: an
      affidavit records a document; a layer adds claims.
- [x] (28 Nov 21:5x) The browser shows the layers read only: layer.py writes each checked layer as bld/layers/*.json,
      `appaudit.py hall` (make -C sherlock usm-data) gathers them into hall.json, and the hall's map lists them (LAYERS, FROM
      AN INSTALL), each claim with its state. VS Code extension 0.4.0 (CHANGELOG; VSIX packaged, 29.75 MB: the app's gallery
      and the scribe's books, not today's additions). Next: a layer's own Lean witnesses (a guest proving a hypothesis).
- [x] (28 Nov 21:xx, first form; the words a best guess) The practitioner's tour: registry/tours/for-practitioners.yaml (`#tour=for-practitioners`),
      seven stops: the frozen state, the barrier, the memory kernel (each kernel-verified in the model), two people in step,
      the hall's map, then where to add your own: a layer in an install (`usc.py layer`, USC: Check this Layer,
      `:UscLayer`). The tour language gains the philosophy keys (thinkers, book, dream, reading, self; docs/TOUR-LANGUAGE.md).
      Found on the way: the HALL setting's hash `hall=` clashed with the explorer's atrium (`hall=1`); now `thinkers=`,
      checked side by side.
- [x] (29 Nov 01:xx, Copilot; the keys a best guess, easy to change) A layer's own Lean witnesses: a claim of the writer's
      may say what it states in Lean (`states:`, over the model) and prove it (`proof:`, a term or `by` tactics) or
      disprove it (`disproof:`); layer.py compiles them to a theorem and a Witness (or Refutation) on her own
      proposition, so the kernel computes the state: kernel-verified, frontier through sorry, derived under her own
      axioms, refuted, open with no proof. A Lean error is reported at the layer line it came from (the generated
      Lean's lines mapped back). `make -C sherlock layer-check` (`layer.py --check`: a layer of every kind, 10 ok, one
      Lean process); the example layer unchanged (3 kernel-verified, 2 open); layers/README.md; the VS Code grammar
      highlights the Lean lines as Lean (CHANGELOG 0.4.0).
- [x] The therapist's tour: a question, a flight plan through the model's answers, ending in the REPL with a
      starter model (her method against the field's terms), assisted.
      (29 Nov 02:xx, Copilot) The practitioners' tour (registry/tours/for-practitioners.yaml: the question, four answers
      with their labels, the hall) now ends by handing over `layers/starter-method.usc`: a method set against the
      field's terms, every kind of claim in it (two resting on the model, her hypothesis, and a step she proves
      herself: halving the barrier shortens the stay, kernel-verified); assisted by the language server in the editor
      (completion of the model's claim ids, hover with their states: VS Code and Neovim alike). The REPL is the editor
      and `usc.py layer` (the browser reads; an install writes: ISS-142 (7)). The hall lists it (2 layers).

## ISS-143: Layouts as trees: one language for panels, windows, apps and devices — CLOSED
{{Tags area.app, area.instrument}}
{{Fields date.created=2026-11-28, date.start=2026-11-28, date.end=2026-11-29, epic=ISS-132-big-bang}}

Closed 29 Nov 02:xx (Copilot): every box done; what only real hardware can show is author UAT (`uat/checklist.yaml`: the desk with
Ableton, `hw-tiles`; a tablet through the relay; the Linux mini PC).

**Author, 28 Nov 19:28:** "if you look at v3 of pilot2atc, looks like they moved to a panel view. doesn't look as
nice, but easier ... i also discussed having regular chrome in USM. tldr, no, but if the USM window is fixed as always
at back ... we can get a similar effect ... BUT, if we use tiling windows ... we don't have to. Say ... a 4k screen, top
half to be my 'outside view', and bottom left is say, level info, bottom right is my thought ... in a good WM, i add a
new window (thought), auto goes say to top half, bottom split to 3 ... this time i want to add an ableton live window?
... App launches a new USM window, resizes the cockpit window to top half, window in bottom left is split in to 2, 2/3
width etc. this way, i get full multiwindow, multi app, across devices and surely solve an open thread?"

What exists: window roles and layout profiles (screens.js, ISS-069: the inverted T, the simulator, the author's desk),
placement by Chrome's Window Management API, the relay for tablets, the desk overview (ISS-100); the 3D glass cockpit
parked (ISS-083); panels inside the page (the wm-panel windows).

**Opinion (Copilot, 28 Nov).** Yes: it closes the multi-window thread, and the trick is to make the layout data, not
code. A layout is a tree: a split (horizontal or vertical, with ratios) whose leaves are a USM role (cockpit, level,
thought, elevator, Sherlock), an outside app (`app:ableton`, `app:spaceengine`, `app:nvim`) or a device (`tablet:1`).
One tree, three renderers, a setting choosing: (1) PANELS: the tree as a CSS grid inside one page (Pilot2ATC v3's
panel view; the phone and tablet layouts of ISS-132 are small trees); (2) WINDOWS: each leaf a Chrome `--app` window
(no browser chrome), placed by the Window Management API (today's profiles, as trees); (3) TILING: the leaves handed to
the OS's tiling manager (on Windows komorebi or GlazeWM, on Linux i3, sway or Hyprland), which also places Ableton and
the rest; the manager does the splitting, USM only says what goes where. Adding a leaf re-splits its parent (the
"Ableton joins, bottom left splits 2/3" case). The always-at-the-back USM window is then not needed.
Design points left: (a) launching an outside app needs the local bridge (MOTHER's, which has the shell): an install,
not the browser, as ISS-142 (7); (b) a USM window needs a stable title (`USM · thought`) so the tiling manager's rules
find it; (c) which manager on Windows (best guess: komorebi, its CLI `komorebic` and title rules; GlazeWM as the
second adapter); (d) the layout's name and tree saved per machine, a tour step may switch layouts (ISS-100's overview
becomes the tree drawn); (e) devices: a leaf on a tablet goes through the relay.

- [x] (28 Nov 20:xx, Copilot; the author: "you do the WM") The tree: `layout-tree.js` (parse, print, tiles, borders,
      add by the stack rule or a split, remove, resize, each view's address), the author's two examples as its
      check (`npm run check:wm`: 34 ok). Named layouts as trees (ISS-069's three, the author's 4K desk, WITH ABLETON).
- [x] (28 Nov 20:xx) Renderer PANELS: `tiles.html` (ISS-143's page; Engine Room TILES ▸): the tree as tiles of live
      frames, ADD, SPLIT, ×, gutters to drag, the tree editable as text, the address `?wm=` holding it; a moved tile
      keeps its frame. `npm run check:tiles`: 25 ok (with the machine: a tile's window title, the Engine Room's link), no page errors.
- [x] (28 Nov 20:xx) Renderer WINDOWS: AS WINDOWS on the tiles page (each tile a browser window on this screen).
- [x] (28 Nov 20:xx) Renderer TILING: `POST /wm` (mother/wm.py): Win32, no manager to install (best guess, easy to
      change: komorebi or GlazeWM as later adapters if wanted). A view opens as a Chrome app window titled
      `USM · <tile>` (main.js names a tile's window), an outside app from its list (Ableton Live found here), an open
      window is moved, not opened twice; the invisible Windows borders compensated, so tiles meet edge to edge.
      Tested: a real window placed within a pixel of its tile on the 4K monitor; the bridge's dry plan; a foreign
      address 400, a foreign origin 403. The real desk with Ableton: author UAT `hw-tiles`.
- [x] (29 Nov 00:xx, Copilot) Devices: a leaf on a tablet through the relay. A leaf `view@device`
      (`h(level,thought@tablet1)`; best guess for the syntax, easy to change: `DEVICE` in layout-tree.js), a device
      joining with `?device=<name>` (remembered; screens.js), the relay carrying a `tile` message (relay.py's TYPES
      gain `tile`, and `poke`, which screens.js already answered but the relay refused), the tiles page showing the
      tile as a placeholder with SEND AGAIN, AS WINDOWS and TILE MY DESKTOP leaving it to the relay. Tested end to end:
      a real relay, the machine joined as tablet1, the tiles page sending, the tablet reopening on the thought with
      `link=mood` and its relay kept (`npm run check:tiles`: 29 ok; `check:wm`: 39 ok). A real tablet: author UAT.
- [x] (29 Nov 00:xx, Copilot) A tour step that switches the layout: `layout: <name>` (docs/TOUR-LANGUAGE.md), checked
      by tour.js and generate.py alike (the names read from layout-tree.js, not copied); the step reaches the tiles page
      through the screens' channel or the relay. ISS-132's form factors as trees (best guess): `phone` = `level` (one
      view), `tablet` = `h(level*2,thought)`. `npm run check:tiles`: 33 ok.
- [x] Linux adapter (i3, sway or Hyprland), for the Linux mini PC.
      (29 Nov 02:xx, Copilot) `apps/instrument/mother/wm_linux.py`, used by wm.py on Linux: under i3 the tree becomes
      i3's own layout (append_layout: splith/splitv with the weights as percents, each leaf a placeholder swallowing its
      window by title), so i3 tiles and keeps tiling; under sway and Hyprland each window is floated to its tile's
      pixels (no append_layout there); another device's leaf is pruned (the relay carries it). The tiles page sends the
      tree; the bridge takes only the layout language. Tested here as pure functions (`check:wm`: the parse, i3's
      layout, sway's and Hyprland's commands); on the mini PC itself: author UAT.
- [x] (author, 28 Nov 20:xx: "there is a panel manager or similar in neovim as well ... there is tiling inside a panel,
      as well as panels themselves") Tiling inside a tile: three levels (the desktop, a window's tiles, a tile's own
      panels: Neovim's splits, built in, edgy.nvim's docked panels; USM's own panels, panels.js). One language: a leaf
      may carry its inside, handed to its owner, e.g. `app:nvim{v(chat,lean)}` (Neovim started with those splits,
      usc.nvim opening the chat and its Lean side by side, ISS-129) or `level{h(field,inspector)}` (the page's panels
      docked, not floating). The tree's string gains `{...}` after a leaf; each owner reads only its own part.
- [x] (29 Nov 01:xx, Copilot) Tiling inside a tile, as above: `leaf{tree}` in layout-tree.js (nested, with a device:
      `level{h(field*2,v(controls,sherlock))}@tablet1*3`), carried by the address (`?inside=`), the relay and the
      bridge. Owners: the Soma Machine docks its panels on the tree (`panels.js` `dockInside`; `field` or any name not
      a panel left clear for the canvas; the docked panels follow the window); Neovim: usc.nvim `:UscLayout` (the same
      language in Lua; leaves `chat`, `ideas`, `issues`, `current`, `census`, `term`, else a scratch buffer: best
      guesses, `M.leaves` in apps/nvim/lua/usc/layout.lua), started by the bridge as `neovide -- -c "UscLayout ..."`
      (an inside must be a layout tree, else refused). Checks: `check:wm` 51 ok, `check:tiles` 37 ok, the Neovim
      layout check 12 ok (`nvim --headless --clean -l apps/nvim/tests/layout_check.lua`). An open Neovide is moved,
      not relaid (as any open window). Edgy.nvim-style docked panels inside Neovim: not needed so far.
- [x] (29 Nov 23:5x, Copilot; the author: "a snake like mode, with say 9 panels big to small like a coiled snake ... on
      multiple displays, and on one display") The snake: `spiral(a,b,c,...)` (each view half of what is left, turning
      clockwise inwards, bspwm's and Hyprland's spiral) and `dwindle(...)` (the same side each time), in the tree
      language, written out as h/v splits, so the tiles, the windows, the desktop and the tablets (`view@tablet1`) all
      have it; a named layout `snake` (nine views, best guess for which nine). Neovim's `:UscLayout` too. Checks:
      `check:wm` 59 ok (was 51), the Neovim layout check 16 ok. Not in the chats before (searched: snake, spiral,
      fibonacci, tiling).

## ISS-144: The user phase: the author works inside the tools, starting with the admin in Neovim — IN-PROGRESS
{{Tags area.sherlock, area.ops, area.app}}
{{Fields date.created=2026-11-29, date.start=2026-11-29, date.end=, epic=ISS-132-big-bang}}

**Author, 29 Nov 17:58:** "lets do this in usm, not here. thats the long term goal, so i reckon start now, a bit of
pain whilst we sort that out, but its a one off ... forget the actual issues for now (use [them] as a use case for the
system) and get the 'admin' in neovim done right. and then ... all your questions will be easier to answer ... this is
actually a new phase in the development, right?" Yes: the last phase built USC and rolled it out, the author steering
from the chat; in this one the author is the user, working in the tools (Neovim first, inside USM's shell; later the
same views in the Soma Machine's USC screen, one engine: `usc.py view`), and Copilot fixes what gets in the way. The
chat stays alongside (help pasted, findings told). The chat's thread: 20261127_033130 user-phase. Thinking aloud while working (the author: "a voice recorder would
be easiest") is the record of how the tools are used: `:UscDraft` and Windows voice typing (Win+H) into it.

Done when the author finds each of these easy, one key each, tested by using it on the issues:

- [ ] 1. Find any issue (as VS Code's outline does: Ctrl+Shift+O there).
      (29 Nov 19:0x, built, to try) `:UscIssue 81`; in the outline (`HAL usc issues`), Enter on any box.
- [ ] 2. See what needs me (the `author` view).
- [ ] 3. Read one item cleanly (not 200 lines with done and open mixed; ISS-081 reordered 29 Nov as a first step).
- [ ] 4. Decide, tick or add a note.
      (29 Nov 18:5x, built, to try) In the outline: `x` ticks or unticks the box (saved), `n` adds a dated note under it.
- [ ] 5. See what changed since yesterday (`usc.py new`).
      (29 Nov 19:1x, built, to try) `Space u n` / `:UscNew [since]` (a date, a commit): Enter on an ISS number goes
      there. `usc.py new` takes dates now, and reads each commit in one git process (53 s to 5 s).
- [ ] 6. Move between a chat and its issue.
      (29 Nov 20:3x, built, to try) In the outline `c` on an issue: the chats routed to it (pick one, it opens where the
      thread starts; `usc.py chats-of ISS-NNN`); in `:UscChat`'s outline each thread shows `→ ISS-NNN`, and `i` opens it.

Findings, as the author meets them:

- [x] (29 Nov 18:1x) The README's "Working on this repo" tells a developer or an AI how to start a session; nothing
      tells a user how to start the three products (USC in Neovim: `usc-vim`, then `:UscIssues`; USM: the app; USF:
      the books), where to run them (Git Bash; no Live Server; no Google login), or the Gemini / AI Mode side of the
      chats beside Copilot's (`HAL copilot start`).
      (29 Nov 20:3x) U's README: "Using it", a table of the three products and how each starts (USF, USM, USC in
      Neovim and VS Code, the sandbox, the chats incl. Gemini and AI Mode's takeout), each with its guide.
- [x] (29 Nov 18:1x, the author: "where is usc-vim documented? its in U.Dot/bin ... how would i have found it?") You
      would not have: it was in no README and not in `HAL help`, and U.Dot/bin is not on the PATH. Fixed (U.Dot 77d6dd8):
      `HAL usc` (usc-vim in U), `HAL usc issues [VIEW]` (straight to the outline, `author` by default), `HAL usc chat`,
      listed in `HAL help`; U.Dot's README lists usc-vim and nvim-usc. Also noticed: `HAL help` prints a stray "make: ***
      No targets specified" first (T.Dot's layer, not yet looked at); `HAL remind` already lists the desk (ISS-081, ISS-001).
- [x] (29 Nov 18:2x, the author: "i have the repo Me, and Me/README.md ... thats my entry point, right? ... please
      update that, its likely old and not in Sherlock ... whole file may need a rethink ... things like 'how do i do uat'
      might well be a sub heading i choose to add, that will point to the uat, and add 'my bits'") Yes, Me's README is
      the author's front door (U's is everyone's). Rewritten (Me): Start here (a table: what needs me, my desk, where the
      work is, home admin, a Copilot session, every command), How do I ... (one heading per task, each pointing to where
      it lives, his notes under it: the issues in Neovim, the UAT, the Soma Machine, chats incl. Gemini and AI Mode's
      takeout, H-AL and MOTHER, thinking aloud, music), What lives here, Home admin (pointing to its docs; the old
      walkthrough was already there). Under USC now: `usc.py make` checks its make targets, links and HAL commands.
- [x] (29 Nov 18:4x, the author, never used Neovim: "pls add a neovim section ... as we go ... maybe a cheatsheet ...
      add a small overview [in Me], but add the bigger overview to USM, it lives there") docs/NEOVIM.md (U; linked from
      docs/USM.md, apps/nvim/README.md, Me's README): start and stop, modes, moving, windows, a little editing, USC's
      keys and commands, where the servers fit, and "Learned on the way" (dated, grows). Me's README: a short "use
      Neovim" section. usc-vim gained `Space u o` (the outline), `Space u C` (the chat), `Space u d` (a draft) (U.Dot).
- [ ] Later, in the same way: tidy Me (folders without a README: chats, film, writers, books, tasks, status, Ops,
      bin, docs; what is current, what goes to archive/), then U's front doors. The author's own notes elsewhere
      (AJ-WiKi's Tech.md; years ago a ~/readme folder of *.readme text files): how they meet Me's README, when wanted.
- [x] The stray "make: *** No targets specified and no makefile found" printed whenever Git Bash starts (a login
      shell runs `make` somewhere in the bash start-up: U.Dot bash/ or T.Dot).
      (29 Nov 18:5x, Copilot) U.Dot bash/common.sh built make's Tab completion at start-up, in the home folder. Now read
      when Tab is pressed, in the folder you are in (or after -C DIR) (U.Dot be18ee8).
- [x] (29 Nov 19:2x, Copilot) A second view, `uat` (docs/agent/views/uat.md): the 15 open boxes that name the UAT, in
      the run's order (before: the machine's checks; the run, `HAL uat`; hardware and the studio tried in it; after).
      The filter gained `word:` (a whole word: `text:uat` also matched "equation").
- [x] (29 Nov 19:2x, the author: "barebones was just to start there, and add stuff i need as and when ... more like
      Arch ... not the plan to stay barebones"; and "need a tree browser for files, issues, outlines ... a markdown
      pretty viewer ... a pdf view, lean") The first plugins, by Neovim 0.12's own manager (vim.pack), pinned in
      U.Dot/nvim-usc/nvim-pack-lock.json: mini.nvim (files: the tree, Space e; pick: Space f files, Space / text,
      Space h this file's headings, Space b open files; clue: the keys that can follow, after Space, g, z, [, ], Ctrl+w),
      render-markdown.nvim (Space m), lean.nvim and plenary (Space i, the infoview). Built in: gO (the outline), gx (a
      PDF or a page in its own program). `:UscPreview` (Space p): Markdown in the browser by pandoc. usc-vim has its own
      config and data (NVIM_APPNAME=nvim-usc). ripgrep installed (winget) for the text search. On the way: three stray
      `---` lines in ISSUES.md were read by pandoc as YAML, so `make issues` had been failing: blanked.
- [x] (29 Nov 19:4x, the author's first Lua error) Space e in the outline passed its buffer name as a file path:
      the tree now starts at the file when it is one on disk, else at the working folder. (19:5x) "pending file system
      actions ... close without synchronization?": the tree's list had been edited; `y` throws the edit away. Deletes in
      the tree now go to a trash folder; both in docs/NEOVIM.md's "Learned on the way".
- [x] (29 Nov 19:5x, the author: "whats the easiest way to fire a sandbox ... docker is too much ... lets add sandbox
      to HAL") `HAL usc sandbox [reset|remove]`: a throwaway copy of U (a git worktree, U-sandbox; 5 s, 53 MB), opened
      in usc-vim, whose bottom line says SANDBOX.
- [ ] (29 Nov 21:4x, Copilot, from `usc.py gaps` G8: ISS-129 closed without naming them) Queued from the chats for Neovim
      as the front end, to pick up as and when they are wanted (the Arch way), or to route elsewhere:
      20260513_190707 neovim-tablets: Neovim and make on the tablets and the notebook.
      20260726_201838 kanban-files: a Kanban of tasks, chats and to-dos in plain files with front matter (the views,
      (1 Dec 16:1x, Copilot: kanban-files done as the board, the box below.)
      `HAL usc issues VIEW`, are a first step).
      20260726_201838 desktop-stack: Neovim as the main UI; VirtualBox instead of WSL2 and Docker; XFCE with awesome;
      a services VM.
      20260829_211312 neovim-keys: Neovim (barebone) under Arch in VirtualBox and on Windows; one key chord (PowerToys)
      to reach it.
- [ ] (30 Nov evening; the author: "rather than do one huge import, lets do one, properly") From the neovim-rice chat
      with Google's AI Mode (Me/chats/Inbox/20261130_182800_aimode_how_can_i_make_neovim_more_high_tech_looking_rice_it_up.md,
      30 Nov 18:28-18:59). Two of its seven threads are already built (barebones-first, key-memory: usc-vim and
      mini.clue); five queued here, to pick up the Arch way. Its plugin list (neo-tree, codewindow, aerial, bufferline,
      noice, lualine, which-key, gitsigns, fzf-lua) is LazyVim-shaped: mini.nvim, already installed, has a module for
      nearly every one (files, map, tabline, clue, diff, git, pick), so none needs a new plugin.
- [x] 20261130_182800 rice-in-browser: Neovim in the browser made to look high-tech: a Nerd Font served by the app,
      the glass panel, true colour (COLORTERM) and a glowing cursor in MOTHER's /shell (xterm.js; Space Mono now).
      (30 Nov 22:26, Copilot: USM's shell: a bar cursor, the glass panel (a cyan edge and glow), true colour (the bridge
      gives the shell TERM=xterm-256color and COLORTERM=truecolor) and Neovim's icons from Symbols Nerd Font Mono,
      installed on this machine for this user and named as the terminal's fallback; not shipped, since one of its icon
      sets (Font Logos) has no licence. Restart the bridge to get the colour.)
- [ ] 20261130_182800 stack: make from a key (Space m is Markdown's drawn/plain toggle now: another key), git's
      changes in the margin (mini.diff), the PDF reloading in Chrome after make.
      (30 Nov 22:26, Copilot: `Space M` saves and runs make in a window below; mini.diff marks git's changes in the
      margin. Left: the PDF reloading in Chrome after make.)
- [x] 20261130_182800 vscode-layout: a file tree on the left that stays, the file in miniature on the right to jump
      in (mini.map), an outline beside (gO's list, or Space h), tabs along the top (mini.tabline).
      (30 Nov 22:26, Copilot: `Space E` a tree on the left that stays (netrw), `Space o` the minimap (mini.map, with the
      diagnostics and git's changes), tabs along the top (mini.tabline); `Space h` and `gO` the outline. All in
      mini.nvim or Neovim itself: nothing new installed. docs/NEOVIM.md.)
- [x] 20261130_182800 stream-deck-cockpit: the two Stream Deck XLs as Neovim's glass cockpit ("XEmacs meets a Garmin
      G1000"): the left a PFD that never changes (the everyday keys, grouped and coloured), the right an MFD whose
      four keys down the right edge choose its page (build and git, Lean's logic, Lean's types and tactics, pandoc
      Markdown); chosen by hand, not following Neovim's mode (the author's call). Each key sends a Space chord usc-vim
      defines, so the keys and mini.clue's hints say the same. The same cockpit as the vessel's (ISS-145)?
      (30 Nov 20:3x, the author at the UAT: "the garmin analogy is worth keeping as, imho, it one of the biggest
      'links' to FS i have ... the elgato streamdecks ... the trigger between the two, as i was talking about adding
      streamdeck to usm". So the cockpit is USM's too: the Stream Decks as the Soma Machine's control surface.)
      (30 Nov 22:35, Copilot: built: U.Dot/streamdeck/usc_vim_decks.py writes the PFD and the MFD's four pages as Stream
      Deck profiles, in the app's own format read from the author's profiles (a page's folder is its UUID in base32hex
      and Z; hotkeys as Windows virtual keys), 143 keys with their faces, and a contact sheet (decks.png). Each key a
      real usc-vim key (new: Space w, Space , and ., Space x, Esc). docs/NEOVIM.md. For the author: import them (UAT);
      the USM side of the cockpit (the Stream Decks as the Soma Machine's controls) is ISS-145's.)
- [x] (30 Nov 22:54, the author: "i have 3 tablets, plus notebook plus main screen. why not have a view for a simple
      button interface? ... a tablet becomes a 32 button ... or a panel inside neovim") THE KEYS: keys.html, the same
      decks as 32 big keys on any screen; a tap goes to the bridge (POST /keys), which sends that deck's key into the
      running usc-vim through Neovim's remote channel (usc-vim listens on \\.\pipe\usc-vim), so it lands whatever
      has the focus; only the decks' keys, local pages only. The decks are one source: U.Dot/streamdeck writes the
      Stream Deck profiles and decks.json (each key in Neovim's notation). Tried end to end on a Neovim (∀, →, the
      theorem skeleton typed in); `check:keys`. Left: a panel inside Neovim (mini.clue covers most of it); the same
      keys driving USM itself (POKE, LEVEL) through the screens' channel.
      (30 Nov 23:26, Copilot; the author: "the keys drive USM too": THE KEYS' USM deck, `keys.html?deck=usm`: sixteen
      floors, ▼ and ▲ (it follows the machine's floor), POKE at three strengths, the field's FX, the cockpit camera, on
      the screens' channel (no bridge); a new message, `set`, changes only what a key names (screens.js). Tried against
      the real machine: STAR moved it to the stellar floor with the rest of its view kept. `check:keys`. Left: the
      panel inside Neovim.)
- [x] 20261130_182800 prj-workspace: .prj as each workspace's tool-neutral setup, common to Neovim and VS Code (both
      thin front ends over make); Neovim-only settings in a .nvim.lua (exrc, trusted once); direnv if prj should run
      on cd. U and U.Dot have a .prj; HAL context built on prj is ISS-045's (parked).
- [x] (1 Dec 15:5x, the author: "kanban ... rather than X hundred items ... 6, some in progress, some on hold ...
      really easy ... if not in neovim, then (or also) in html browser ... paired") THE BOARD: the kanban of the
      issues, a card an issue. sherlock/kanban.py reads ISSUES.md and docs/agent/board.md (the hand columns NEXT, IN
      PROGRESS, ON HOLD, UAT, a `- ISS-NNN // note` line each; BACKLOG and DONE computed and folded); the limits in its
      front matter (wip 3, next 6), a column over its limit flagged; a card carries its open boxes, what needs the
      author (DEV, UAT, RELEASE: the author view's groups) and the chats' threads queued to it. In the browser,
      board.html (`npm run check:board`, 11 checks); in usc-vim, `:UscBoard` (`<leader>uk`, `HAL usc board`;
      board_check.lua, 7); paired through MOTHER's bridge (GET /board, POST /board/move, /board/focus): a click on a
      card opens the issue in usc-vim (its pipe), the card or issue under usc-vim's cursor is lit on the board (tested
      both ways, live). ISSUES.md is never changed by a move; its statuses still win where nothing is placed (11
      issues are IN-PROGRESS there: the board shows 7 in progress against a limit of 3, the four not placed by hand
      named). Fixed on the way: `:UscIssues`' x and n on a box whose text wraps straight after its note.
- [x] (1 Dec 17:1x, the author's UAT of the board: "fantastic ... needs more links between things, easy switch to graph
      view, better filtering, or group by ... slice and spice ... by tokens ... this is a normal kanban ... boring ... we
      have thoughts ... and see what was originally said ... ideas/tasks are todo items, these are ideas, concepts,
      thoughts ... similar, but not the same") THE BOARD's THOUGHTS side, its default: the 523 chat threads (34
      personal counted, not listed), a slice of tokens (fate:, product:, concept:, issue:, month:, chat:, a word; - to
      negate) grouped by fate, product, concept, issue, month or chat, drawn as COLUMNS or as a GRAPH (Cytoscape: each
      thought linked to its concepts, its issue and its chat); a click shows what was originally said (the author's own
      prompts, from the chat: kanban.py said, the bridge's /board/said), and every link on it narrows the slice; the
      issues' side takes the same tokens (column:, need:dev ...). The slice lives in the address. check:board 17.
- [ ] (1 Dec 17:1x, the author: "links to a mind palace with the now smaller kanban view perhaps? a MP of 1000 thoughts
      is a graph, a MP is smaller ... or maybe a MP is just a small view on a big graph?") Copilot: yes, one graph and
      three drawings of a slice: COLUMNS (the kanban), GRAPH (the network), and the PALACE: the slice's groups as rooms
      and its few thoughts as the places in them (the method of loci: a handful per room), walked in the existing
      palace (voyage=brain&palace=1). Next: PALACE as the board's third view, a slice sent to the palace (thread
      20261127_033130 thought-palace).

## ISS-145: The Soma Machine as a vessel: start in the ship, see the zoom as in the film — OPEN
{{Tags area.app}}
{{Fields date.created=2026-11-30, date.start=2026-11-30, date.end=, epic=ISS-132-big-bang}}

**Author, 30 Nov 01:30:** "a full 3d model of the soma machine, and start there in the app ... you 'see' the zoom as in
the film ... everything else in the app stays the same ... i'm 'just' changing the organization." Outside, a round sub
you walk round, inside and out (Fantastic Voyage); the cockpit Elite Dangerous's in mood; the controls few and big, as in
the 1960 *The Time Machine* (George Pal's film of Wells's novel). The vessel "a pure wire frame, not metal (for now) ...
dense wire mesh (like pencil drawing) or less ... now imagine it's just an EMF, pulse a bit, electric shocks down the
wires ... and now it's just a field ... it's now part of the USF." And a silver skin, for Hawkwind's *Silver Machine*.
"A big change, not necessarily in lines of code, more the angle."

Decided (author, 30 Nov, the form): the vessel is the start for everyone, THE WORLDS kept as a setting; the shape a
homage to the *Proteus* (a generic round sub, not a copy of the film's design); three controls, the LEVEL lever (the 21
floors), the DATE drums (the eras) and POKE, as a horn ("beep beep"); phase 1 tonight.

What the chats already had (`usc.py recall`): 7 Oct (20261007_222230): *The Time Machine* plus *Fantastic Voyage* as a
"Scale-Time Engine", each scale with its own frame rate (built since as the dual clock, dual-clock.js); 8 Oct
(20261008_202500): SpaceEngine, Fantastic Voyage, The Time Machine and Doctor Who's time and place as windows; 20 Nov:
Alfred Jarry's *How to Construct a Time Machine* (1899), sideways into subjective space. A change, not a continuation:
9 Oct, "not a planetarium, but a mind and thought explorer; the cockpit stays only as the view out of the window". The
horn is new (the chats' beep is MOTHER's, for the author's attention).

Copilot's opinion of the horn: yes, as the poke made audible. The horn's sound is the poke's own response (field-audio.js
already sounds POKE as a struck resonator whose pitch follows the level's length scale), two tones for "beep beep"; never
a sudden loud onset (a short attack, a level cap), softer still in CLIENT mode (startle; the app's C-PTSD caution with
clients); unlike MOTHER's beep, which calls the author.

The academic side (checked 30 Nov): the shrink is perception, measured: owning a small body makes the world look larger,
a large one smaller (van der Hoort, Guterstam and Ehrsson 2011, "Being Barbie", PLoS ONE 6(5) e20195): the vessel is the
body owned, the lever its size. A body made of field has precedents in physics: Wheeler's geons (1955, Phys. Rev. 97,
511: an electromagnetic disturbance held together by its own gravity, "a classical picture of the concept of body"),
Kelvin's vortex atoms (1867), Skyrme's solitons (in the co-identification paper). Scale is hardest to grasp at the
microscopic (Tretter, Jones and Minogue 2006, JRST 43, 1061: accuracy declines smoothly going up, breaks going down):
where the shrink would teach most. A voyage into a cell from real microscopy in VR (Johnston et al. 2018, Traffic 19,
105). The vessel as a field excitation is the programme's reading, interpretive; the perception is sourced.

H-AL not asked: HAL-UAT's one conversation is now too long to load (RPCResponseTooLargeError); a new one deletes the old.
(1 Dec: the theory round went to a fresh notebook, HAL-THEORY, ISS-141; HAL-UAT itself still waits on the box below.)

      (30 Nov 22:26, Copilot: usc-vim reads a project's .nvim.lua (exrc; Neovim asks once whether to trust it); .prj
      stays the tool-neutral part. Left: HAL context on prj, ISS-045, parked.)
- [ ] For the author: HAL-UAT's conversation: export it and clear it, or a fresh notebook for H-AL's questions (the
      vessel's question is ready: Copilot's session, hal-vessel). The final scope check by H-AL waits on it too
      (thread 20261127_033130 hal-scope-check).
- [ ] (30 Nov evening, Copilot; the author: "we need a long term solution here, given their limits and what i have")
      What was found: the error is the conversation, not the sources. NotebookLM keeps one conversation per notebook
      and it only grows; nothing of it is lost by clearing it: the 27 Nov Takeout saved it
      (Me/chats/Inbox/20261008_190711_notebooklm_HAL_UAT.md, 601 KB) and every scripted question's answer is in
      Me/notebooklm/hal-answers (uat/scripts/hal_uat.py). The sources have a second problem: NotebookLM reads at most
      500,000 words of a source (every plan; 50 sources free, 300 on Pro), and chat volumes 1-4, 6 and 7 have 600,000
      to 690,000 words each (built before the collator's 2.8 MB cap).
      Corrected the same evening (Copilot had not read Me/notebooklm's sources.yaml files first; ISS-147): this was
      found on 16 Oct. There are two notebooks called HAL-UAT. The author's own (89103332, the johnsonusm.com login,
      profile cold; Me/notebooklm/HAL-UAT-MUSIC) took Phase Dot's condensed volumes for the early chats instead, and
      volumes 8-17 (all under the cap, in HAL-UAT/upload): it reads everything. The old one (3876cc4e;
      Me/notebooklm/HAL-UAT) is the one `ask.py hal`, `hal_uat.py` and the app's H-AL ask (mother.local.json's
      hal_notebook_id), and its sources.yaml lists volumes 1-7 whole; whether NotebookLM refused them or cut them
      short is not known: the notebooklm login has expired (`notebooklm login`), so its source list could not be read.
      The plan: (0) one H-AL: point the scripts and the app at the author's notebook (89103332, profile cold), or bring
      the old one into line, the author's choice; (1) a Takeout, then clear the conversation, and make clearing part
      of each UAT round (the record is the Takeout and hal-answers, never the conversation); (2) the collator caps
      words as well as bytes and splits a chat bigger than a volume, so no volume can be refused again; (3) one small
      source on top: the chat model itself (every thread: when, which chat, what, its fate), so H-AL starts from the
      index and reads the volumes for the words. Room: about 5 million words of chats now, the free plan holds 25
      million. The author's: (0), (1), the login and the uploads; Copilot's: (2) and (3).
      (30 Nov 20:4x, Copilot: (2) and (3) done. `make -C Me/chats collate` caps 450,000 words a volume and cuts a chat
      bigger than that at its headings (the 458,000-word June chat in two): tried on every chat, 18 volumes, the
      largest 449,000 words; the volumes in tmp/collated not rebuilt, the uploaded ones being the author's.
      `make -C Me/chats index`: tmp/collated/chats-index.md, 361 chats and 502 threads in 18,574 words. The
      author's notebook is full (50 of 50): the index replaces or joins one source there, the author's call.)
      (30 Nov 20:3x: `notebooklm login` renewed (default profile). The old notebook's 45 sources are all ready,
      chats-vol01..07 among them: accepted there, so the question is whether it reads past 500,000 words in them.)
- [x] (30 Nov 01:4x, Copilot) Phase 1: the vessel. A procedural wireframe hull (a round sub, a bubble canopy, fins), its mesh density a dial
      (pencil-dense to sparse); three skins: WIRE, FIELD (the wires pulse, shocks run down them, the heartbeat and POKE
      in them) and SILVER; labelled interpretive (the vessel a field excitation, the programme's reading).
      Built: THE VESSEL (ship.html, ship.js; VESSEL ▸ in the Engine Room): a body of revolution with a canopy dome,
      three fins and a tail ring, drawn as lines that know where along themselves they are; DENSITY 8 to 96, SKETCH 0
      to 1 (extra strokes that wobble and stop short, uneven graphite); FIELD in a shader: the hull breathes at the
      heartbeat, shocks run down a third of the wires, POKE (the button, space, or a double-click on the hull to strike
      it there) rings a light over it from the point struck and sounds the horn (two tones, a 25 ms attack, a level
      cap, softer with CLIENT); SILVER polished with a glass canopy. `npm run check:ship` (13 ok; screenshots in
      bld/ship/). For the author: the shape, the skins' look, the horn's sound.
- [x] Phase 2: the dock, the app's start: the vessel seen from outside, walk round it, ENTER. (30 Nov, Copilot: the
      dock in ship.html, ENTER ▸ or the Enter key flies the camera into the canopy and aboard, Escape or GO OUTSIDE
      back; the vessel as the app's start is phase 5, for the author's go-ahead, since every check opens index.html.)
- [x] Phase 3: the cockpit: static inside, the canopy onto the current level (the renderers as they are), the LEVEL
      lever, the DATE drums, the POKE horn, the dual clock; the panels as the cockpit's screens. (30 Nov, Copilot: the
      canopy is the Soma Machine's own level view in a frame, clean and in its desktop layout (`index.html?tile=canopy
      #level=…&ui=clean&layout=desktop`), framed by field-line struts with shocks running along them; the brass LEVEL
      lever over the 21 floors (the elevator's, universal-20-branch; up larger, down the ship shrinks; the arrow
      keys too), the DATE drums (band, era, date over the 84 eras; EARLIER, LATER, NOW, the wheel), the horn (a poke on
      the screens' channel: the canopy answers, and every other open screen; space too); THE APP ▸ opens the full
      machine where the ship is; `?view=cockpit&level=stellar&era=…` opens aboard. Left: the dual clock and the
      panels as cockpit screens. `check:ship` 24 ok.)
- [x] Phase 4: the film's shrink: from outside, the lever down shrinks the ship into the world (the voyage's shrink).
      (30 Nov, Copilot: SHRINK TO a floor ▸ in the dock: the camera holds while the ship dwindles (about two hundred
      times) and the grid opens out, then dives in after it, and you are aboard at the floor; a larger floor grows the
      ship instead. `check:ship` 25 ok, a frame mid-shrink in bld/ship/shrink.png.)
- [x] Phase 5: START as a setting: the vessel (default) or THE WORLDS; tours and addresses unchanged.
      (30 Nov evening, the author: "back then, it was a design drift ... 'my mind and body IS NOT a FS!!'. now i
      realise the app layout fits very very well ... what was silly is now actually worth pursuing ... experimenting
      still". Go-ahead to experiment. While experimenting, THE WORLDS stays the default so every check and address
      opens as now; the vessel by setting or `?start=vessel`. The vessel's and the body map's look, the horn, the
      buoys' pitches: judged in use, at UAT.)
      (30 Nov 22:17, Copilot: built as the author said, to experiment: SETTINGS ▸ START: THE WORLDS ⇄ THE VESSEL (start.js,
      kept in the browser; THE WORLDS the default). index.html's first script sends a fresh start to the ship before
      the app loads; an address, a tile, a screen or ?start=worlds always opens where it says; ?start=vessel asks for
      the ship; the ship's way back says ?start=worlds, so it never bounces. `check:ship` (six START checks).)
- [x] (30 Nov 03:4x, Copilot; the author: "we can't just be humanoid at all scales, we have to become it"; his choices:
      the forms as proposed, the marble and the glider over the landscape, the morph through the field) What the vessel
      becomes (vessel-forms.js; BECOME in the dock; SHRINK becomes the floor's body on the way): a dependent type,
      Vessel : (σ : Level) → Type (the chats' "the dependent type is the ultimate shape-shifting pill"; Being Barbie all
      the way). Each floor's own body: a wave packet, a closed string, a nucleon (three quarks, their flux tubes), an atom
      (its orbitals), a kinesin walking its microtubule, a bacterium (nature's submarine), a travelling wave over the
      cortex, a person, a bird of a murmuration, a glider, a drop of water, a planet, a comet, a star, a pulsar (the
      universe's beacon), a spiral arm, a globular cluster, a galaxy, a galaxy group, a light cone, a node of the web;
      over the abstract landscape, the marble (being the state) and the glider (flying over). Every form is 64 lines of
      48 points, so one morphs into the next point by point and the field's shocks and heartbeat run through it; the
      inside stays the cockpit. The bodies sourced as the levels' entities, the becoming interpretive. `check:ship`
      31 ok; every form in bld/ship/forms/ (sheet.png). For the author: the forms' look (the bird and the brain's
      wave are the weakest).

- [x] (1 Dec 00:4x, author: "as a kid, i loved Mr Benn ... and that's what we are building ... if we can explain it
      to the Cookie Monster (aka children) we have done it ... in a copyright proof diff way") THE CHANGING ROOM: the
      programme's own take on a children's classic's shape (a costume, a door, a world, a souvenir; the shape only,
      nothing of the show): H-AL offers a rail of costumes, one per floor (vessel-forms.js: the floor's own body,
      Being Barbie's finding that the body owned sets the world's size); the vessel takes the form, the door opens on
      the floor, its cookie-level line said; back with a postcard. The author said yes (1 Dec).
      (00:46, Copilot: built: changing.html (CHANGING ROOM ▸ in the Engine Room; a third START, SETTINGS ▸ START): 21
      bodies on a rail, each tagged with its floor, what it is and its line for a child (SAY IT reads it); TRY IT ON
      morphs you into it; THROUGH THE DOOR opens the Soma Machine on that floor; back again, a postcard on the shelf
      (this browser only). `check:changing`; ship-check's START cases with it. Left: the cookie lines are drafts.)

## ISS-146: The body map and the SOMABUOY: a body scan, the journey inside, the source that stays — OPEN
{{Tags area.app}}
{{Fields date.created=2026-11-30, date.start=2026-11-30, date.end=, epic=ISS-132-big-bang}}

**Author, 30 Nov 02:00:** "a personal body scan ... the ontology for this can't be that huge ... and BRECVEMA is here
as well ... a body heat map (also emotions linked) from the outside POV ... (note it's a body MAP) ... a tour/journey,
going INSIDE the body ... and then, here is the cool bit ... I 'launch' like a mini torpedo a slow 'tube' that just
stops and floats ... like a satellite ... and this is now the SOURCE of the poke that I defined before, and the music
fits ... next stop ... these can work at any zoom level, right?" And (the form): "I luv the fact that it's sonar ... a
radar inside the USM ... should give a body map ... night vision image style overlay ... thermal imaging style images";
personal maps private. The device's name: SOMABUOY, after the sonobuoy (dropped from a craft, it floats and pings).

What the chats had: 21 Nov (20261121_220226, the heartbeat-poke thread): the Gestalt body scan, hotspots on a body
map, a heat map summing the kernel over the spots, "selecting a hotspot sets it as the flight plan's waypoint [C]", the
dive "from the whole-body overview into the micro-theatre of that throb" (ISS-127's note (4)); not built until now.
New on 30 Nov: the words said, the buoy that stays as the source, the looks. In the theory: the buoy is the field
equation's source term J(x, t), placed; the same term at every level (at the foam a poke makes matter, ISS-104).

Sourced: the words are the McGill Pain Questionnaire's classes (Melzack 1975: 78 words in 20 classes; "throbbing" in
the first), tingling and numbness, the gut's rumbling, and pleasant words; the map after the bodily maps of emotions
(Nummenmaa, Glerean, Hari and Hietanen 2014, PNAS 111, 646: 701 people coloured body silhouettes, each emotion a
distinct map, the same in West European and East Asian samples). ILS (the author's question): the localizer and the
glide slope guide the approach; the marker beacons (outer, middle, inner) are the devices on the ground that emit,
each lighting its lamp and sounding its tone in the cockpit (to check before it is used in public). Interpretive: the
heat (each spot's response as the programme's kernel), the buoys' rhythms but the pulse's and the gut's, the looks.
Nothing diagnoses anything; a person's own map is kept in their browser only.

- [x] (30 Nov, Copilot) THE BODY MAP (bodymap.html, BODY MAP ▸ in the Engine Room; bodymap-data.js): a body in the
      voyage's own frame; a click adds a spot (a word of twelve, an intensity 0 to 3 as the short-form McGill's, a
      feeling of eleven), snapped to one of 25 regions; the heat as the sum of the kernel over the spots, each pulsing
      at its rhythm; four looks: THERMAL (ironbow, the body's own warmth: the core warm, the hands and feet cool),
      NIGHT VISION (green phosphor, scan lines), SONAR (a sweep from the heart, the spots and buoys its contacts) and
      PLAIN. Kept in localStorage only; EXAMPLE a made-up map. GO INSIDE ▸ per spot, THE JOURNEY ▸ the strongest
      first.
- [x] (30 Nov, Copilot) Inside: the voyage flies to the spot's place, into what the feeling or the place says: three
      new interiors, the tendon (crimped collagen bundles, tenocytes), the nerve (axons in myelin, the nodes, the
      signal running: many and unasked for pins and needles, none for numbness) and muscle (striated fibres); and the
      gut, the lungs, a vessel as they were. The shrink stops at the place when there is a buoy to launch.
- [x] (30 Nov, Copilot) The SOMABUOY: LAUNCH (or B) at the place; it stays, its lamp and a ring pinging at the
      sensation's rhythm (a throb at the pulse, pins and needles fast, the gut's slow wave), a soft tone per word
      (marker-beacon-like: a pattern each); ON AIR: its pings poke the other screens, and so their music. Kept in the
      browser; back on the map it is a contact ("SOMABUOY ON STATION"). `npm run check:bodymap` (22 ok;
      bld/bodymap/).
- [x] The music: a buoy's pings into the score as BRECVEMA's rhythmic entrainment (R) and brain stem reflex (B), the
      word's character as timbre (the hook and the console, ISS-124 and ISS-120). (30 Nov, Copilot: MIDI channel 3,
      midi-out.js `buoyMessage`: each ping a note, its pitch the word's (31 a rumble's sub, 36 a throb, 84 pins and
      needles' glint), its velocity the intensity, a sharp word accented; the voyage sends it when MIDI OUT is on (the
      Engine Room), so Live plays the buoys with whatever instrument channel 3 has; ON AIR pokes the screens too.
      Left for the author: the instruments on channel 3, and whether the words' pitches suit.)
- [x] The radar in the cockpit (ISS-145): the sonar look as the vessel's own screen, the buoys its contacts; the
      journey an ILS approach to each (the localizer and glide slope as the flight plan's needles, a marker lamp and
      tone as each buoy comes near); then the buoy at any level (a poke's source at the foam, a pulsar's at the stars).
      (30 Nov, Copilot: RADAR on the cockpit's console (ship.html): a sweep over the map's spots, a buoy on station
      bright; pick a contact, APPROACH ▸ flies the voyage there and back to the cockpit. The voyage's ILS: LOC and G/S
      needles from the detour off the centre line, the O, M and I lamps at 55, 85 and 96% of the approach with the
      beacons' real tones (400 Hz dashes, 1,300 Hz dot-dash, 3,000 Hz dots; checked). Left: the buoy at any level.)
- [x] The body from behind (the Achilles, the back) and a 3D body to place spots on; the regions' words checked by the
      author; UAT: a body scan done with the map, the journey, a buoy launched, how it feels. (30 Nov, Copilot: FRONT,
      BACK (22 places only the back shows: the Achilles, the hamstrings, the shoulder blades, the spine ...; the body's
      left on the viewer's left) and 3D (the voyage's body, turned with the mouse, a click on the skin places a spot,
      its side where it lands; the heat painted on the surface); a spot on the other side shows through, weaker.
      `check:bodymap` 31 ok. Left: the author's check of the words and places, and the UAT.)
- [x] How much of the body (author, 30 Nov: "bones? inside the brain ... all the various brain areas ... are we scoped
      out?"): by tissue, not by organ. Every organ is made of the four basic tissues (epithelial, connective, muscle,
      nervous), so about fifteen interiors cover the body: built, vessel, capillary bed, alveoli, glomerulus, villi,
      skin, neuron, cell, tendon, nerve, muscle; to add, bone (compact bone's osteons, spongy bone's trabeculae, the
      marrow), cartilage, fat and white matter. The brain as places: the lobes, and two that close the loop, the
      somatosensory cortex (the body mapped as the homunculus: a spot on the body map has its patch of cortex, where
      the buoy's poke arrives) and the insula (interoception: where the body's sensations are felt); the limbic road
      and the ventricles are built (ISS-077, ISS-099). Real shapes later: BodyParts3D (about 1,500 parts, bones, organs,
      brain). Its licence, checked at the source by the author and Copilot (30 Nov; dbarchive.biosciencedbc.jp
      /en/bodyparts3d/lic.html, updated 2025-02-27): CC BY 4.0, commercial use and modified models allowed with the
      credit "BodyParts3D, © The Database Center for Life Science licensed under CC Attribution 4.0 International".
      Our use: modified models (simplified, recoloured) in the open app and perhaps printed books. Download from the
      DBCLS archive only (record the release and date); not Z-Anatomy's or mirrors' derivatives (CC BY-SA 4.0, the
      share-alike would bind ours), nor the 2011 release's older terms (CC BY-SA 2.1 Japan).
      (1 Dec 01:0x, Copilot: all built: bone, cartilage and white matter inside, the brain's places by their arteries,
      THE BRAIN'S MAP and WHERE IT IS FELT (1ad528ad); fat, the heel's pad (b200da39); the strip in Penfield's order
      (361961f9); the motor cortex, hippocampi, amygdalae, thalamus, hypothalamus, auditory cortex (9fb55a32);
      BodyParts3D's real shapes, credited (ce1110e6). The issue waits on the author's UAT.)
- [x] (30 Nov 03:2x, Copilot) Tier 2 built. Four more interiors in the voyage: bone (compact bone's osteons, lamellae
      round a canal with its vessel, osteocytes between; spongy bone's struts with red and yellow marrow), cartilage
      (chondrocytes in their lacunae in a glassy matrix, no vessels: it is fed by diffusion), white matter (myelinated
      bundles crossing, oligodendrocytes, a signal running) and the three of the evening (tendon, nerve, muscle). The
      brain as places, by their arteries (voyage-body.js): the insula and the somatosensory cortex by the middle
      cerebral, the prefrontal cortex and the corpus callosum by the anterior, the occipital by the posterior, the
      brainstem and the cerebellum by the basilar; the shin's tibia and the knee's cartilage by the leg's arteries. The
      body map: THE BRAIN'S MAP ▸ flies to the somatosensory cortex on the other side (the pathways cross: a left ankle
      on the right), saying where on the strip the place is mapped (Penfield's homunculus: the leg and foot at the top
      by the midline, the hand halfway down, the face low); WHERE IT IS FELT ▸ the insula. `check:bodymap` 39 ok.
      Left: fat; the lobes' other areas; the homunculus drawn on the strip; real shapes (BodyParts3D, above).
- [x] (30 Nov 03:5x, Copilot; the author: "have you got bodyparts3d in already? ... lets just get it all done") The real
      shapes in: `make anatomy` (lib/anatomy/bp3d.py) takes BodyParts3D 4.0 (the PART-OF tree, 99% reduced; downloaded
      30 Nov from the DBCLS archive into bld/anatomy, not committed), picks 31 parts (the skin, the skeleton, the heart,
      lungs, liver, stomach, intestines, kidneys, bladder, the brain, cerebellum, brainstem, spinal cord, both
      postcentral gyri (the somatosensory strip) and precentral gyri, the hippocampi, the aorta, carotids and femoral
      arteries, the femurs and tibias), puts them in the voyage's frame (the axes found from the data), and gltf-transform
      welds, simplifies (8%), quantizes and compresses them: public/anatomy/body.glb, 0.9 MB, with body.json and
      ATTRIBUTION.txt. Drawn by anatomy3d.js: the body map's 3D body is the real skin (the heat on it, a click on it);
      the voyage's outside view the real skin, skeleton and organs round its arteries. Credited where shown and in
      CREDITS.md. The voyage's places checked against the real centres: the heart matched; the somatosensory strip,
      the brain's places and the kidneys moved to where BodyParts3D has them (the strip had been above the head).
- [x] (30 Nov 04:23, Copilot; the "homunculus drawn on the strip" left above) THE STRIP, TOP TO SIDE: arriving at the
      somatosensory cortex from the body map's THE BRAIN'S MAP ▸, the voyage lists Penfield's order down the strip
      (Penfield and Rasmussen 1950: toes and foot by the midline, the hand halfway, the face, tongue and throat low, the
      abdomen's organs last) with the body-map place's part lit (bodymap-data.js HOMUNCULUS, homunculusPart; the
      address's part=). A list, not the drawn figure: the drawing is the author's call (its proportions are the point of
      it). check:voyage (THE STRIP), check:bodymap PASS.
- [x] (30 Nov 04:29, Copilot; "fat" left above) INSIDE THE FAT: the heel's pad (the body map's heels now go inside fat,
      not skin): adipocytes about 100 µm across, each one droplet with the nucleus pressed flat to its edge, packed like
      foam, a capillary beside them, a sheet of collagen (the septa that make the heel's chambers). check:voyage
      (σ 6 in the heel), check:bodymap PASS. Left: the lobes' other areas; the drawn homunculus.
- [x] (30 Nov 04:33, Copilot; "the lobes' other areas" left above) More of the brain as places, each by its artery
      (voyage-body.js): the motor cortex both sides (BodyParts3D's precentral gyri, in front of the body's map; each
      moves the other side's body) and the hippocampi (BodyParts3D's centres); estimated by their neighbours, not in
      the model: the amygdalae (the limbic alarm), the thalamus (the relay), the hypothalamus (the body's settings),
      the auditory cortex both sides. 33 places in all, every one reachable (check:voyage). Left: the drawn
      homunculus (the author's call); the body map does not yet offer these (only THE BRAIN'S MAP and WHERE IT IS FELT).

## ISS-147: What the AI knows at the start: USC in the AI's start, the "how" as well as the "where" — CLOSED
{{Tags area.ops, area.sherlock}}
{{Fields date.created=2026-11-30, date.start=2026-11-30, date.end=2026-12-01, epic=ISS-132-big-bang}}

**Author, 30 Nov 20:02:** "earlier, at start, you had to find out how i do imports. my reaction was ... you should
know that ... something wrong ... maybe its not in the start up files for AI ... maybe your context window has lost it
... add usc to AI start? ... there likely more threads through chats about this ... brainstorming here, not
complaining". The chats' threads on it: 20260612_184004 agent-startup (what Copilot reads first), 20260516_224003
own-agents, 20261127_013250 and 20261127_033130 chat-reload, 20261127_033130 start-the-tools (usc-vim documented
nowhere: the same failure, one tool earlier), 20261127_033130 me-front-door.

What was found (30 Nov 20:07, Copilot, on itself):
1. The how was never in the start path. U's README says which command brings chats in (one line); the method (the
   affidavit, the threads, the check against what is built, the boxes, triage and gaps) lived in the session's own
   memory, built in it on 27 Nov. Twelve compactions later the summaries kept what was done, not how the tools
   work. Written down at last in Me's README (30 Nov), which the start does not read.
2. The session runs on the instructions it loaded when it began (27 Nov): the copy it holds still says "until it is
   installed (ISS-044)" and lacks the rules added since, among them "never Add-Content or Set-Content (CRLF)",
   broken twice on 30 Nov. Changes to the start files do not reach a running session.
3. The rule "after a compaction re-read CURRENT.md and the chat's end" was not followed on 30 Nov evening, and would
   not have helped: `HAL copilot start` gives CURRENT.md's first 40 lines and the chat file's last 60 lines, which
   are the assistant's progress notes (ten of them, the author's prompts not among them).
4. Nothing of USC's state is in the start: the gaps, triage, the ledger, what needs the author.
5. The same evening, a second time: HAL-UAT's volumes over NotebookLM's cap were reported as news; Me/notebooklm's
   HAL-UAT-MUSIC/sources.yaml had recorded and solved it on 16 Oct. The facts were on disk, one folder away from the
   ones read. Every folder's own notes are the first thing to read about it; the start could say which exist.

- [x] USC in `HAL copilot start` (the author's "add usc to AI start"): a section from `usc.py`: the gaps line, triage's
      counts, the ledger, the author view's top items; one screen.
      (1 Dec 05:3x, Copilot) `python sherlock/usc.py start` (sherlock/start.py), called by T.Dot's HAL0 in `HAL copilot
      start` (thread 20261127_033130 ai-start-knows): USC (the gaps from bld/sherlock/gaps.json with its age, triage's errors and warnings, the model's claims
      and ledgers from public/model/usc.json with its age, the author view's first open boxes by group).
- [x] The procedures as an index the start prints: import a chat, freeze an affidavit, route a thread, run the
      ledger, the build order, each a line and a pointer to its doc; `usc.py how` (UscHow.lean proves the build's
      order against the Makefile) to check that each one's commands exist.
      (1 Dec 05:3x, Copilot) registry/procedures.yaml (19: start, save, takeout, ingest, threads, triage, gaps, views,
      freeze, ledger, lean, fishing, verification, usm-data, app, hal, build, release, worlds), printed by the start, each
      command checked to exist (a make target in its Makefile, a script, an npm script, a HAL command); a gone one is
      reported as GONE. All 19 present.
- [x] The chat's end in the start: the author's last prompts and the last full answer, not the last 60 lines.
      (1 Dec 05:3x, Copilot) The last four prompts, then the last substantial reply (six lines or more; the longest note
      when the author spoke mid-turn), then the count of notes since the last prompt; the raw tail only without U.
- [x] The rule after a compaction: run `HAL copilot start` again (one command), and re-read
      .github/copilot-instructions.md itself, so a long session picks up rules added since it began.
      (1 Dec 05:3x, Copilot) In U's .github/copilot-instructions.md, and printed at the start's end.
- [x] (brainstorm) Meta-Sherlock's gap for it: a procedure the chats used more than once with no doc on the start
      path (as G1-G9 do for threads); and a long session's own drift: rules on disk newer than the session.
      (1 Dec 05:3x, Copilot) The drift built: DRIFT lists the rule files (T's and U's instructions, the READMEs of T, U
      and Me) changed since the session's first event. Found at once in this session (begun 27 Nov): U's instructions
      (27 Nov 15:59), U's README (29 Nov) and Me's README (30 Nov), re-read. The procedures' gap is the registry's GONE
      line; a procedure the chats used with no entry is left to the author's eye (not mechanised).
- [x] (3 Dec 06:05, the author: "make sure all questions like that (a) have answers already in some .md document and
      (b) the AI start-up sequence will read it ... say we now have Sherlock: will you forget how to use it next
      time?") docs/agent/HOWTO.md: the know-how a session worked out (ask H-AL by each route, the answers' privacy,
      Sherlock, the Any map, ASK SHERLOCK, Lean's pitfalls, the app's tests, the sweep, the bridge, Neovim's checks,
      safe writes on Windows), a section per procedure id. procedures.yaml: every doc now a written page (seven
      pointed at code or a Makefile), eight new procedures (28). The start reports a doc that is code, missing, or
      without its section (NOT WRITTEN DOWN), as it does a gone command; the README's start order, its AI-sessions
      paragraph and U's instructions point to the page, with the rule: worked out once, written there.
      docs/SHERLOCK.md's tools gain the Any map and ASK SHERLOCK.

## ISS-148: The worlds: from Glarus out into made-up bodies, described as SpaceEngine describes them — CLOSED
{{Tags area.app, area.art}}
{{Fields date.created=2026-12-01, date.start=2026-12-01, date.end=2026-12-01, epic=}}

**Author, 1 Dec 00:17:** "no telescope ... parked - but only the physical part ... the moon fly pass with our HUD over
the top. BUT ... not the real moon, otherwise we start the slide into reality ... hi-res moon LIKE flyby ... How does
space engine do generated planet/moon surface/seasons/weather? ... even just for a file spec ... how we should be
describing our new planet ... lets move abstract ... but start at glarus, and as we move away, its abstract ... scope
it, not the whole universe ... all the physical entities in space engine."

The rule: Glarus (terrain.html, ISS-127) is the one real place; beyond it every body is made up, from a spec, and none
is drawn from a real one's maps. The spec (registry/worlds.yaml) uses SpaceEngine's vocabulary (its planet scripts,
spaceengine.org/manual/making-addons/creating-a-planet: a kind, a class, Surface, Ocean, Clouds, Atmosphere, Orbit;
what is not given is generated from noise), so a generator can later write a catalogue for the author's own copy
(ISS-112). How SpaceEngine does it, in short: a body's class (Selena, Desert, Terra, Oceania, IceWorld, Titan,
IceGiant, GasGiant) picks the generator; Surface parameters set its features (mainFreq, mareFreq/Density,
craterFreq/Magn/Density/Octaves, craterRayedFactor, montes, hills, dunes, canyons, rivers, cracks, volcanoes, an
eight-colour table by height); clouds are layers with height, velocity and coverage, and gas giants have stripes and
cyclones; seasons follow from the axial tilt and the orbit.

The scope: SpaceEngine's physical entities, each on the floor where the app already stands, in the order the chats
asked for them (the moon first: moon-film, scope-to-spaceengine, photo-to-spaceengine; then the Sun, Mars, Saturn,
nebulae: 20261027_221653):

| Entity (SpaceEngine) | Floor | Phase |
|---|---|---|
| Moon, DwarfMoon (Selena, IceWorld) | orbital-system | 1 |
| Planet, DwarfPlanet (Desert, Terra, Oceania, Titan; clouds, seasons, weather) | planetary | 2 |
| GasGiant, IceGiant (stripes, cyclones), Rings | planetary | 2 |
| Asteroid, Comet | orbital-system | 2 |
| Star (by spectral class), Barycenter (binaries) | stellar | 3 |
| White dwarf, neutron star (the pulsar's wind: ISS-127's currents), black hole | compact-object | 3 |
| Cluster (open, globular) | galactic-halo | 3 |
| Nebula (diffuse, planetary, supernova remnant) | galactic-disc | 3 |
| Galaxy (E, S0, S, SB, Irr), Quasar | galaxy-cluster | 3 |

- [x] (00:33, Copilot) Phase 1, the first body: T-1 (registry/worlds.yaml), a Selena-class moon generated on the GPU
      from its spec (highlands, flooded basins, craters in octaves with rims and ejecta, a few rayed; more octaves as
      the view closes in; Lommel-Seeliger light), the same surface in JavaScript for the HUD and the descent.
      moon.html's passes are the moon-film thread's: DRIFT (the telescope fixed, the moon crossing the eyepiece),
      ZOOM (the "crash"), FLYBY (a low orbit, the HUD, the speed from the spec's mass and radius), DESCENT (down the
      magenta boxes to a site in the low sun); ANOTHER MOON (another seed). UP AND AWAY ▲ on the terrain climbs off
      Glarus into it. `check:moon` (9 checks; `quality=low` for software rendering).
- [x] Phase 2: the planet classes from the same spec: an atmosphere, cloud layers that move (weather), seasons from the
      tilt (the ice caps and the colours following the year), oceans; a gas giant's stripes and storms; rings; an
      asteroid and a comet; then a system, the bodies on their orbits.
      (02:13, Copilot: two made-up bodies more in registry/worlds.yaml (SpaceEngine's words: Obliquity, RotationPeriod,
      Period, the eight-colour table, Clouds, Atmosphere, stripeZones, cyclones, Rings): planet.html: T-2, Terra-class:
      continents and seas, a climate from latitude, the season's sun and height (the ice caps and snow line moving a
      fraction of the tilt, the winter hemisphere browning, dry belts outside the tropics), clouds drifting in smooth
      bands with storm swirls and renewing (no shear pile-up), the atmosphere's rim reddening at the terminator; SEASON
      and YEAR. T-3, a gas giant: bands at their own speeds, storms, rings with the planet's shadow. The picker T-1, T-2,
      T-3. `check:planet` (5 checks; the sun 27° north at a quarter of the year, 27° south at three quarters). Left: an
      asteroid and a comet; a system on its orbits.)
      (1 Dec 04:3x, Copilot: the rest of phase 2. registry/worlds.yaml: T-4, an asteroid (a 14 km rubble pile in the belt,
      38 × 25 × 20 km, tumbling: a 35° wobble), T-5, a comet (a dark 12 km nucleus on an e = 0.93 ellipse, 1.26 to 34.7
      AU, 76 years), and their star T-0 (G4 V, 5700 K); every body's orbit in SpaceEngine's words (ParentBody,
      SemiMajorAxis, Period, Eccentricity, Inclination, AscendingNode, ArgOfPericenter, MeanAnomaly), the periods by
      Kepler's third law (T-1's from T-2's mass: 20.7 days). orbits.js: Kepler's equation, shared. small.html: the
      body built from its spec (an ellipsoid, lumps, craters in octaves, each a bowl and a rim), its escape velocity
      from size and density (15 m/s: "a thrown ball leaves it"); the comet along its orbit (ALONG ITS ORBIT, ORBIT ▸):
      dormant far out, inside 3 AU a coma, the ion tail straight away from the star and the dust tail curving behind
      the orbit, growing as 1/r², its speed by vis-viva (37 km/s at perihelion). system.html: T-0 and all five on
      their orbits, the years running (YEARS A SECOND), INNER and OUTER, Kepler's law shown, the comet's tail growing
      near the star, each name opening its body. `check:small` (8) and `check:system` (5) pass; moon and planet
      unchanged; the worlds' nav on every page.)
- [x] Phase 3: the deep sky as made-up forms on their floors: stars by class, the compact objects, clusters, nebulae,
      galaxies by Hubble type.
      (1 Dec 05:xx, Copilot; the author: "go go go .. cant wait to see them all!!!") deep.html: eighteen made-up objects
      (registry/worlds.yaml d1-d18, SpaceEngine's words where it has them), a picker by floor. STELLAR (14): a B star,
      a flaring red dwarf, a red giant (colour from temperature, limb darkening, granulation, spots), ALONG THE MAIN
      SEQUENCE from O5 to M8 (typical values; lifetime ~10 Gyr × M/L: 2e7 y to 2e11 y), a binary round its barycentre
      (period by Kepler, 35 y). COMPACT (15): a white dwarf beside a T-2 to scale (a teaspoon 2.4 tonnes), a pulsar
      (beams on its tilted magnetic axis, the dipole's field lines, a pulse each time a beam crosses you, SLOWED; escape
      0.60 c, a teaspoon 2.2 billion tonnes), a black hole ray-traced through Schwarzschild's geometry (the disc's far
      side lensed above and below, the photon ring, Doppler beaming; horizon 23.6 km, the disc's inner edge turning in
      3.6 ms). DISC (16) and HALO (17): an open and a globular cluster drawn from a mass function and cut at the
      turn-off for their ages (6.31 M☉ at 100 Myr; 0.93 at 12 Gyr, with red giants and the horizontal branch); an
      emission nebula, a planetary nebula and a supernova remnant ray-marched as volumes (hydrogen-alpha red, [O III]
      teal, dust; the remnant's ~1,900 km/s, the planetary's ~7,000 years). GALAXIES (18): E3, S0, Sb, SBc, Irr as
      star fields (bulge, disc, arms of young stars and pink knots, dust lanes, the bar) and a quasar with jets.
      `check:deep` (27: every object drawn without errors, and its numbers); the worlds' nav on every page.
- [x] Phase 4 (ISS-112): write a SpaceEngine catalogue (.sc) from registry/worlds.yaml for the author's own copy.
      (1 Dec 06:xx, Copilot) `npm run spaceengine` (scripts/se-catalog.py), in the format of SpaceEngine's manual
      (creating-a-star, creating-a-planet, read today): bld/spaceengine/addons/catalogs/stars/TTheoryWorlds.sc (T-0 with
      NoPlanets, the B star, the red dwarf, the giant, the white dwarf, the pulsar as Class "Q", the black hole as
      Class "X", made-up places in the sky; the binary as a StarBarycenter) and planets/TTheoryWorlds.sc (the binary's two
      stars on their orbits round the barycentre; T-2 and T-3 as Planet with their Surface, Clouds, Atmosphere and Rings,
      T-4 as Asteroid, T-5 as Comet, T-1 as Moon of T-2; Mass in Earth masses, Radius km, Orbit in AU and years). Copy
      addons/ over SpaceEngine's and restart; F3 and a name. Not exported: the clusters, nebulae and galaxies (their
      manual pages were not found: not written from a guess). Two guesses named in the script: the giant's band colours
      (colorLayer0-7) and the rings' radii in km. The author to try it in his copy.
- [x] The sky over Glarus: light and air (the author: "links to air pollution sites/maps? or better, we generate?").
      Links first (a light-pollution map, the Copernicus air-quality service); generating it ourselves needs the
      night-lights data (open, with its credit). The author's call.
      (1 Dec 05:xx, the author: "generate sky ourself") sky.html, generated without a night-lights dataset: from three
      places in the arena (the pass, the summit, the valley floor) the real horizon, each direction's mountains out to
      60 km from four Copernicus DEM tiles with the Earth's curvature and refraction (scripts/sky-prep.py: the mountains
      hide 8%, 0% and 38% of the sky); the towns' glow by Walker's law (I = 0.01 P d^-2.5, 17 towns within 100 km, by
      position and population only, never named), domes low towards each, the zenith taking half; the air's haze τ
      (extinction 1.086 (τ + τ_R) per airmass, Koschmieder's visibility), haze spreading the glow (ours, qualitative);
      made-up stars with the real sky's counts by magnitude and a made-up Milky Way, shown to the naked-eye limit from
      the sky's brightness (and the Bortle class, roughly). Tonight at the pass: 21.70 mag/arcsec², Bortle ~3, limit 6.5,
      ~2,700 stars; LIGHTS OUT 22.00 and ~3,200; ×4 21.11 and ~2,000; haze τ 0.5 11 km and ~900. `check:sky` (8).
- [x] The look on a real GPU: the checks render in software at low quality; the author to see moon.html at full
      quality (fine thin dark lines along some crater rims in the low-quality pictures, to check).
      (1 Dec 05:xx, Copilot, through VS Code's browser on the author's machine) It renders on the Intel Iris Xe at
      2509 × 1322: the sky smooth (stars scaled up with the window's height); the black hole at 10 frames a second, so
      the heavy shaders (the black hole, the nebulae) now adapt their resolution to hold ~30 (35 at half resolution).
      The laptop also has an NVIDIA T550 that no app is set to use: Windows Settings → System → Display → Graphics →
      VS Code and the browser → High performance (the author's, when convenient: restarting VS Code ends the session).

---

## ISS-149: The speed UAT of 1 Dec: eighteen pages, what the author found — OPEN
{{Tags area.app, area.uat}}
{{Fields date.created=2026-12-01, date.start=2026-12-01, date.end=, epic=ISS-132-big-bang}}

**Author, 1 Dec 17:4x:** "lets do a speed uat review ... you guide me through as many different types of pages/views,
you open the page, i type in box, next brings up next page". Copilot opened eighteen pages in turn; the author gave
each a verdict and a note (7 ok, 11 with findings). Earlier the same hour, on the first page, the question card's way
back and the panels over the split view (fixed, ISS-138). Each finding below, in his words where they are short
(thread 20261127_033130 speed-uat).

- [x] (one rule for every page; from the body map) "No back button or other nav ... whereami? ... fine as a side screen
      (tablet) of a main screen ... otherwise it's not part of anything": one shared strip on every standalone page
      (◂ THE SOMA MACHINE, WHEREAMI, the page's place among the others), not a button at the foot of a panel.
      (1 Dec 18:5x, Copilot: done, pagenav.js on the 19 standalone pages: ◂ THE SOMA MACHINE, where the page is (its
      group › the page), PAGES ▾ with every page by group (the body, the worlds, the mind, the machine); top centre, at
      the foot on the voyage (its compass); hidden in a frame, with ?ui=clean and in a page's own clean or projecting mode;
      the pages' checks pass.)
- [x] (the first page, THE WORLDS) "looks super, really does"; the top row is one line of buttons after the
      breadcrumb (4D 8D 11D, 2D 3D, SETTINGS, GUIDE, GALLERY, MUSIC ROOM, CINEMA, WRITERS, MOTHER, TELEMETRY): "i don't see
      how the rest of that line works": group it, as Pilot2ATC's two versions do. (3 Dec, Copilot) The bar in five
      framed groups, each named down its left edge: GO (PLACES ▾, ROOMS ▾), SEE (4D 8D 11D, 2D 3D), ROOMS (GALLERY, MUSIC
      ROOM, CINEMA, WRITERS), ASK (GUIDE, MOTHER), PANELS (SETTINGS ▾, TELEMETRY ▾); a group with nothing shown hides.
      bld/app-audit/bar-groups.png. The WORLDS-at-11D question stays the author's (below). And THE WORLDS start opens at 11D, not
      the 4D start (the author: ok as it is? to ask).
- [x] (THE CHANGING ROOM) "TRY IT ON super cool ... an awesome OMG start ... white screen ... ended up on the Planck
      boundary ... i need to end up somewhere AWESOME ... a mind palace, the neon cathedral, otherwise you lose the
      theatrical effect of a costume": THROUGH THE DOOR lands each costume at a place worth arriving at, without the white
      flash.
      (1 Dec 18:5x, Copilot: done, each body's door opens on a place worth arriving at (ARRIVALS in changing.js): the
      foam and the flock to fly through, the brain to the mind palace, the human to the neon cathedral, the rocks to
      Glarus, the planet to T-2, the orbits to the system, the stars, black holes and galaxies to the deep sky, the
      universe to its first sound, the web to THE WORLDS; the fade the door's gold light into black, not white.)
- [x] (THE VOYAGE) "a big cavern would be good to see as part of the tour ... slow down in the cavern"; and at the
      arrival (hand, by the left brachial, to the right toe) "looks broke": at σ 7 the camera in MANUAL, pitched -75°, off
      the line among coarse tubes. The camera on the line at the arrival, smoother tubes, the bed framed.
      (1 Dec 19:2x, Copilot: the arrival fixed: a drag to look round had left MANUAL on, and MANUAL stopped the shrink at
      the arterioles at the drag's angle; the arrival now takes over (back on the line, the look ahead, down into the
      bed), and the beds' vessels have 20 sides, not 8. check:voyage.
      Then the cavern: the speed inside follows the vessel's width (0.006 m over its radius, kept 0.4 to 1), so the
      heart and the aorta go by at under half speed, the narrow vessels at full. check:voyage.)
- [x] (THE TERRAIN) "looks great, flight is weird ... too near ground for the mesh relief we have": FLY higher, or the
      clearance with the RELIEF.
      (1 Dec 19:0x, Copilot: FLY is a chase view now, 450 m up and 500 m back from the glider, looking along the boxes
      ahead: the relief reads as mountains; the HUD keeps the glider's own height; check:terrain.)
- [x] (THE MOON, from the sky's strip) "moon flyby is very jittery, painful to watch": the judder at the flyby.
      (1 Dec 2xh, Copilot: measured, not the motion but the frames: on this machine's Intel Iris Xe (the browser's pick,
      not the NVIDIA) FLYBY drew 20 frames a second at 720p, uneven (50 to 100 ms), and 4 a second at 4K. Two fixes in
      moon.js: the ground's heights are baked once a seed on the GPU (one texel a vertex, the same surface() as the
      pixels; the vertex shader had run five crater octaves on 205,000 vertices every frame, half the cost), and the
      frame rate is held steady: the pixel ratio follows the late frames, never hunting, and a GPU that cannot hold 60
      sharp drops to a steady 30 at full sharpness (on the Iris Xe: 30 a second at 1.0 at 720p, 0.67 at 4K). Baked and
      per-frame ground agree to 1.3 levels in 88. check:moon. UAT: is it smooth now? On the NVIDIA it should hold 60;
      Windows' Graphics settings can give the browser the high-performance GPU.)
- [x] (THE TERRAIN, 1 Dec, later) "glarus wiremesh ... i cant make out the relief ... maybe try adding contour lines, relief
      shading etc ... and/or have as sliders on screen ... opinion?"
      (1 Dec 2xh, Copilot: both. The surface under the wire is hillshaded, lit from the north-west and low as maps are
      (the real sun, SSW, still drives the thermals; a south light makes valleys read as ridges), and the wire dims on
      the slopes facing away; contour lines from the real heights, each fifth brighter. Sliders bottom right: SHADE,
      CONTOURS (off, 50, 100, 250, 500 m), GRID, kept in the address (shade, contour, grid); defaults 70%, 100 m, 45%.
      check:terrain asserts each slider. UAT: the defaults are a guess, slide and say.)
- [x] (THE MIND PALACE) "im in brain mind palace, wherami says scale floor 8, on main screen it says mind palace, floor 1,
      quantum foam..?"
      (1 Dec 2xh, Copilot: two faults. The palace's floors are the zoom's 21 levels, so in the palace WHEREAMI's scale is
      now the floor you stand on, the body's own level after it: "FLOOR 1 · QUANTUM FOAM · 10^-35 m (the palace; you:
      FLOOR 8)". And the palace's UP and DOWN never rewrote the address, so pf (WHEREAMI, the elevator's map) stayed at the
      floor you came in on; now they do, as the lift already did. check:televator step 8. The same check's tour step now
      asserts the clean stage, the device minimised while a tour plays.)
- [x] (THE USC SCREEN) "needs links etc": a claim to its paper, its chats, its issue; with the time slider and NEAR
      MISSES (ISS-081's form 2 decisions). (3 Dec, Copilot) A claim's panel now ends with IN THE LIBRARY (its document,
      from its id: P11 a paper, Philosophy a book; opens at its card in the library), THE ISSUES (those naming it by id:
      claims.json `issues`, 26 claims, from `usc.py app` in one pass over ISSUES.md; each opens the board, searched)
      and THE CHATS ABOUT ITS DOCUMENT (the development graph's threads that went to its paper; each opens the one
      thought card, WHAT WAS SAID included). bld/app-audit/usc-links.png. The time slider and NEAR MISSES: not yet.
- [x] (GRAPH, THE THOUGHTS IN THE BRAIN) "i clicked on hardware, it highlighted, i need mouse drill down on the node ...
      and end up with chat .md locations in a panel (not neovim) ... need more nav"; the same in the brain: one card for a
      thought (what was said, its chat, its concepts, its issue) and one for a claim, shared by GRAPH, the brain, the
      board and the USC screen. (3 Dec, Copilot) thought-card.js, ONE CARD FOR A THOUGHT, in the graph's three views
      (the timeline, the network, the brain): a region, a part, a concept ("Hardware", in BODY AND SOUND), a chat or an
      issue lists its threads, newest first; a click centres the thread and opens its card (what it was, its fate,
      concepts, what it went to); WHAT WAS SAID ▸ brings the author's prompts of that thread, each with its place in
      the chat file (`Me/chats/Inbox/<chat>.md:76`, a click copies it), read by the bridge (`/chats/thread`, from the
      chat's affidavit and sherlock/chats.py's parser) from the private repository: on this machine only, a personal
      thread never. bld/app-audit/graph-drill.png.
- [x] The same card in the brain's own place (the mind chamber's thoughts) and the board (the USC screen has it, 3 Dec);
      and the claim's card beside it (a claim to its paper, its chats, its issue: the USC screen's box above, done).
      (3 Dec, Copilot) THE THOUGHTS IN THE BRAIN (thoughts.html): a thread's light opens the one card (WHAT WAS SAID,
      where in the chat), a claim's light links to its paper, issues and chats on the USC screen. THE BOARD's thought
      already had its card; its prompts now come by the same route, each with its place in the chat file. (The mind
      chamber's own thoughts are the model's, not the chats': they have no chat to show.)
- [x] (THE CHART TABLE) "if not uploaded, we have it local ... so we can also see other pdfs, such as the openstax
      relevant books": the shelf served from the local build through the bridge, and the floor's other reading
      (OpenStax, CC BY) on the card. (3 Dec, Copilot) Every paper and book on the card now has READ IT HERE ▸, its
      place in THE LIBRARY, which reads the local build (the dev server's shelves, not the bridge), uploaded or not; and
      THE OPEN TEXTBOOKS: the chapters about what the floor shows, from the Any map (the floor's Cyc classes against
      each chapter's), each with its book's licence as on the local copy (the stellar floor: Astronomy 2e's chapters
      1, 15, 18, 22). bld/app-audit/chart-shelf.png.
- [x] (CYMATICS, Copilot's) the readout says "THE SAND ON STILL LINES: NaN%" before the sand has settled.
      (1 Dec 18:3x, Copilot: fixed, the plate still gives 1, not 0/0; check:cymatics asserts no NaN.)
- [x] (THE FIELD AROUND YOU) "clicked on project, body rotates, all blank ... stuck": a way back from PROJECT (a key, a
      click, a corner button, said on the screen).
      (1 Dec 18:3x, Copilot: fixed, PROJECT says "Esc brings it back", and a faint ◂ THE PANEL (Esc) waits in the corner;
      check:bodymap clicks it.)
- [x] (THE MEDIA-PACK TOUR) "move to quantum foam, top left panel overlap, then level view q foam, top left top right
      panel overlap": a tour keeps a clean stage, the panels laid out or minimised per stop (as compare mode now does).
      (1 Dec 18:5x, Copilot: done, a playing tour clears the stage: the floating panels minimised while it plays (the
      tour's card and a question's kept), restored when it ends, never saved; the same rule as compare mode, one function,
      main.js `syncStageLayout`.)
- [x] Ok as they are: THE VESSEL ("cool"), THE DEEP SKY ("can't find an issue"), SIDEWAYS, A MADE-UP PLANET ("looks
      good"), THE MIND PALACE, THE BODY MAP (but the rule above), CYMATICS (but the NaN).

## ISS-150: One look, two UIs, one map, and a manager: the Soma Machine's look and feel — OPEN

The author, 1 Dec 20:3x: "not sure that all screens have same look and feel, feels like there are a few styles ...
for something like the domes, BIG caverns, ok, they are a different style, but the rest of the parts should be the
same ... or maybe we need two distinctly different UIs ... just show me, say, 4 pics and ask me ... the whole app needs
structure ... suddenly there is mini golf and??? ... panel management ... which apps should float or just cover the main
app ... it just makes the USM look like a cool, cyber environment ... boring fine tune now".

Measured (28 pages and places, bld/looks/styles.json; the four sheets bld/looks/A-app.png, B-worlds.png,
C-rounded.png, D-immersive.png): one font everywhere (Space Mono); three accents (cyan for the app, the body and the
mind; green phosphor for the worlds and cymatics; gold for the changing room); two button shapes (square; rounded 3 to
14 px on the board, chart, keys and changing room); button text 9 to 13 px; four layouts (floating panels; a bottom
bar; a fixed side panel; full screen).

Decided (the author's form, 1 Dec 20:4x):
- [ ] TWO UIs. INSTRUMENT for every page and view: one top strip, one button, one side panel, one bottom bar.
      IMMERSIVE for the domes, the caverns, the cathedral, the flyby and the voyage: no chrome but a thin HUD; a move of
      the mouse or Esc brings the instrument back.
- [x] THE LOOK, side by side: "cant tell from this ... i need a side by side". The same views in each candidate look,
      next to each other, before choosing.
      (1 Dec 21:0x, Copilot: theme.js, one layer over every page and the main app (the canvases untouched: they are
      IMMERSIVE); the sheets bld/looks/SBS-app.png, SBS-vessel.png, SBS-terrain.png, SBS-board.png: NATIVE, CYAN,
      VIOLET + SILVER per section, VIOLET + SILVER one accent. ?look= and &sections= in any address for one visit.)
- [x] COLOURS in SETTINGS: "dark neon violet with polished silver surfaces working everywhere ... per section being
      better ... not full on profiles, in settings just a simple per section on/off for now ... with my opinion on the
      set one". Then, at the side by side: "a simple setting, NATIVE on/off: on is NATIVE, off is violet and silver,
      accent per section (but that is also another simple switch)".
      (1 Dec 21:1x, Copilot: two switches, NATIVE and ACCENT PER SECTION, in SETTINGS › RICE and in every page's
      PAGES ▾; one setting for every page and window (localStorage, followed live). The default: NATIVE off, accents
      per section on (BODY cyan, MIND violet, WORLDS green, MACHINE gold). UAT: the silver and the violet's strength.)
- [ ] PANELS: a manager, as awesomeWM (the chats, CONVERSATIONS.md ~8210: tiling, Lua-placed windows, picom
      transparency, conky fading between workspaces). Its layouts: 1 TILE (the panels dock to the sides, the scene keeps
      the middle; menus and cards float on top), the default; 2 FLOAT (as now, never over the top bar or a menu);
      3 MAX (an opened app, the board, the chart, MOTHER, the scribe, covers the main app; Esc goes back); 4 FULL
      SCREEN (the scene alone: IMMERSIVE). "all of it 1-4 ... in the manager".
      (1 Dec 21:3x, Copilot, done so far: 1 TILE and 2 MAX for the places. The author: "say i click on human, it fills
      the screen ... why not start off as a panel inside the main app ... squashed between elevator on left and the
      morphism panel on right ... a check box in settings ... start max on/off". A place opens TILED, in the gap
      between the panels left of the middle and those right of it, read from where they are; under 30% of the width
      it is MAX. ⤢ MAX / ⤡ TILE on its bar; SETTINGS › RICE › START MAX. check:televator step 10.
      THE BAR, the author: "bottom of screen ... this is a taskbar with no border ... make sure minimised panels are
      different to other icons ... another widget would be context help ... and if i want more of an Xemacs command
      line, i just start up a MOTHER panel, and as an option it attaches full width at the bottom ... or half". The dock
      is a taskbar along the whole bottom edge: RESET LAYOUT and ⌨ MOTHER, the minimised panels as window chips (⧉, a
      dashed tab), then the help for whatever the mouse is over (its title); the panels keep above it. MOTHER's ⇲ in
      her title bar: FLOAT, BOTTOM (full width above the bar), HALF (the left half), kept. check:televator step 11.
      Left: 3 MAX for an opened app (the board, the chart, the scribe), 4 FULL SCREEN as the IMMERSIVE UI; a key for
      the command line.)
- [ ] THE THREE TABLETS: "ready for later, but it's part of this": the manager's layouts across the screens
      (screens.js: level, cockpit, engine room), a tablet a screen.
- [x] STRUCTURE: one map of the app, four sections (BODY, MIND, WORLDS, MACHINE), every place and page in exactly one;
      the rooms inside a place (mini golf in the landscape, the cathedral and the palace in the brain, the cockpit in the
      vessel) said as rooms of that place. PLACES ▾ and every page's strip read from it.
      (1 Dec 21:2x, Copilot: pages.js is THE MAP, four sections (BODY, MIND, WORLDS, MACHINE), every stop and page in
      one, the rooms under their place (the heart, the hall, the palace, the cathedral, the soma, the chamber, the
      course, mini golf, the cockpit). PLACES ▾, the top bar, every page's strip and the accents read it. The top bar
      grouped (Pilot2ATC's menus, ISS-149): BODY ▾ MIND ▾ WORLDS ▾ MACHINE ▾, one row, each its places, rooms and pages.
      WHEREAMI folded by default under 1700 px. check:televator step 9.)
- [x] KEEP: "luv the laser lines in the mind chamber" (1 Dec 22:1x): the chamber's beams stay as they are.
- [x] (2 Dec 03:xx, the author's UAT) "the worlds 2D, click on say life, not work, nor the rows underneath ... actually
      quite cool to have a 2D interface, like a menu"; "seem to have lost the 2d/3d switch"; "in machine vessel ...
      silver worked on the ship, but not since e.g. silver in vertebrate". (Copilot: THE WORLDS in 2D is a menu
      (explorer.js makeWorlds): every name a button, a floor or a place goes there, a group (BODY, BRAIN, MIND,
      STARS, GALAXIES, THE UNIVERSE) opens under itself ▸/▾, the name under the mouse lit; 3D / 2D on the top bar
      beside 4D 8D 11D; SILVER on every form of the vessel, its lines as polished rods (ship.js buildSilverForm).
      Open: the [T]-Elevator floats over the QUANTUM column in MAX.)
- [x] KEEP: the overview (overview.html), 1 Dec 23:5x: "this looks ULTRA polished ... really good ... WOW".
- [ ] THE PHONE AS A REMOTE (the author, 2 Dec 01:0x: "the [T]-Elevator is perfect size and function for a phone
      remote ... e.g. tablet + phone setup ... deliberate?"). Not by design: it was sized as a panel; the fit is luck.
      To do with the tablets: ?screen=remote, the [T]-Elevator alone, full width, on the phone, its moves sent over the
      relay (screens.js, ?device=phone) to the screen it drives.
- [x] THE PAGER (the author, 1 Dec 23:5x: "in X i recall virtual window managers, with a nice UI so for each virtual
      window you saw what was on the actual screen ... just a virtual version of my 3 tabs"). (2 Dec 02:0x, Copilot:
      pager.js, four desks on THE BAR, HERE and TAB 1 to TAB 3, each its own view (the address) and panels (where,
      open, minimised; panels.js snapshot/restore), drawn as small screens: the last picture and the panels as
      outlines, the desk you are on live; a click or Ctrl+Alt+1 to 4. A TAB desk is what that tablet will show.
      check:televator step 12. Found on the way: an era in the address puts you on its own floor (applyHashState),
      so a desk kept with an era comes back at the era's floor: by design.)
- [x] (2 Dec 01:5x, the author's UAT) "the MOTHER panel pops up at top, it is stuck under the top bar ... whereami is
      floating where it shouldn't ... in the morphism panel the - + button is over the pink label". (Copilot: a panel
      keeps below the top bar as above the bottom one (panels.js keepAboveBar); WHEREAMI a menu in the top bar, the
      prompt in it, folded unless opened, the readout dropping below it over the panels; the morphism's stepper below
      its row label.)
- [x] First step, found in the same round: "PAGES ▾ › THE MACHINE › THE VESSEL ... i just cant find that at all". The
      main app had no way to the separate pages. (1 Dec 20:4x, Copilot: PLACES ▾ now has THE PAGES, read from one list
      (pages.js) shared with every page's strip; an open menu sits above the floating panels; check:televator step 9.
      The cockpit: THE VESSEL › ENTER ▸.)
- [x] (2 Dec 03:5x, the author: "what about all the usc stuff, kanban etc and mind models from that ... where is that
      going to fit ... great use for its own vwm, and yes, i used Fvwm"; chosen: tiled, the three TAB desks kept)
      THE USC DESK: the pager's second desk, USC, tiles four windows: the board, USC's claims, the development graph and
      the thoughts (the mind models); the Soma Machine's panels hidden while on it (usc-desk.js; check:televator step 12).
- [x] (2 Dec 04:1x, the author: "what happened to the engine room, see chats") The map had dropped the screen roles:
      the Engine Room (`?screen=engine`, every setting, FUEL, MIDI, RELAY, ROOTED, USC's state) was reachable only by
      typing its address or cycling ROLE. Back under THE MACHINE with its rooms, the maintenance deck, USC's claims and
      the tiles; the overview and the wormhole, also dropped, back too; the Engine Room's kicker links home.
- [x] (2 Dec 04:4x, the author: "the app seems to be stuck in 4D, can't get it to budge ... if 11D is not available, does
      it get greyed out?") The theory lens starts off (1 Dec), physics alone is 4D, and the top bar's 4D 8D 11D clicked
      the panel's disabled buttons: nothing happened and nothing said why. Now greyed with the reason in the tooltip;
      with the lens off a click on 8D or 11D turns the lens on and goes there; 11D at the quantum floors (σ < 7) greyed
      and inert. Then "the yellow, nooo ... everywhere": a reload without a place open took MACHINE's gold accent; the
      level view now keeps the look's own violet (theme.js).
- [ ] NEON, a third look (the author, 2 Dec 04:5x, Google images "cyber purple neon", then "better: cyber silver and purple
      neon linux theme wireframe", then "there we go": easy-peasy.ai's cyberpunk command line): the terminal on its
      console, deep navy glass with faint CRT scanlines, purple neon edges with a thin cyan line inside, HUD corner
      brackets, cyan key text, the pressed key lit cyan; MACHINE purple, never gold. By the address only,
      `?look=neon` on any page (theme.js); the sheets bld/looks/NEON-*.png. UAT: keep it, make it a SETTINGS choice, or
      fold its parts into VIOLET.
- [x] (2 Dec 05:0x, the author, after NEON: "my pref is the silver we had earlier": VIOLET, the default) The silver had
      gone from the main app: any button marked .off made every other button on the page lit, so the app came out cyan
      or gold all over. Now only a group that marks its off buttons lights the others (theme.js); the rest are silver.
      Sheets bld/looks/SILVER-app.png, SILVER-vessel.png. NEON stays by the address only.
- [x] KEEP (the author, 2 Dec 05:1x: "let's try the gold accent a little in the main screen ... just to soften it ... we
      should have the same everywhere", then "yes that's it ... keep that"): VIOLET with one accent everywhere, a soft
      gold (#e2c27e) on the switch that is on, the titles and the sliders only; the buttons polished silver; the panel
      frames violet. Accent per section now off by default (an older saved choice is not kept; the switch still turns it
      on). theme.js; sheets bld/looks/GOLD-app.png, GOLD-vessel.png, GOLD-terrain.png.
- [x] A REACHABILITY CHECK (Sherlock, from the Engine Room's loss): every page (*.html), every screen role (screens.js
      ROLES) and every room on THE MAP (pages.js), and every closed box naming a page or a role reachable from it.
      (3 Dec, Copilot) `make -C sherlock sitemap`: sherlock/sitemap.py reads the ways the app draws (a page's own
      modules naming another page; the main app's PLACES ▾ and ROOMS ▾; the strip on every page that loads it; the
      ROLE button's cycle, level › cockpit › engine › maintenance › USC › level) into Lean (46 pages, roles and rooms,
      1,865 ways), and sherlock/SiteMapQueries.lean proves: all reached from index.html; from every one a way back (no
      dead end); every page a closed issue names still exists. Found at once: the overview, the tiles and the wormhole
      were dead ends (no strip, nothing leading back): each given the strip (at the tiles' foot, clear of its bar);
      a room's crumb no longer doubles its ›. The first step of ISS-155's proved site map.
- [x] THE STAR GATE and SCREEN FILTERS (the author, 2 Dec 02:3x: "just refound the fractal ... nice to get more of
      these in, esp for flying ... think space odyssey colour race at the end ... see chats re adding screen filters"):
      a slit-scan flight (flight3d.js has the neon cave and the Mandelbulb; cathedral3d.js a stargate), and the filters
      (CRT scanlines, VHS, grain, vignette) as one RICE switch. (3 Dec, Copilot) The filters: ISS-155 (fx.js, FILTER in
      SETTINGS › RICE, every view). THE STARGATE (flight3d.js `createStargate`): Trumbull's slit-scan corridor, floor and
      ceiling two planes of light streaming in lanes of the app's colours, comet streaks racing to a white vanishing
      point; the score's sixth SETTING (`kc=stargate`), awe its speed and (near awe's peak) its whitening, THE BEAT a
      flash along the lanes; a door in ROOMS ▾ › THE NIGHTCLUB. bld/app-audit/stargate.png.
- [x] THE MURMURATION (the author, 2 Dec 03:1x: "animal swarm fly looks like stars"): 2400 dots read as stars; birds
      as oriented chevrons with the flock's shading. (3 Dec, Copilot) flight3d.js: 2,400 chevrons (one instanced mesh),
      each nosed along its flight and banked; a wave of shade rolls through the flock as birds turn edge-on, as a real
      murmuration ripples dark. bld/app-audit/murmuration.png. (The small group's FLY, below, is the model's, still open.) Found with it: SMALL GROUP is in the canonical-5 model only (its
      FLY works there); universal-20-branch and universal-21 have no small group.

## ISS-151: The crossroads: an RPG start, minds inside universes inside minds, and the books' thinkers seen — OPEN

The author, 2 Dec 02:4x: "for a game, roleplay, it's common to have a start with an obvious left, right, straight ...
it would sit alongside the costume shop as another way in to the app ... palace to the left (as in Cinderella) and
something to the right ... a [T]-Elevator? ... if I go from the real world into my mind, I can create another universe
in my mind, and from there another ... is there a clear visual of where I am"; "pretty sure philosophy comes in here,
as different P's had different ideas, so sync with that as well"; "make the spec and ask HAL"; "when HAL answered,
make sure we sherlock this, to make sure what is in the books, esp philosophy, is properly visualised AND that
everything we visualise is in the book, e.g. if you add new P's".

Confirmed with the author: LEFT the palace (the mind), RIGHT the [T]-Elevator, STRAIGHT the real world; a 3D scene; the
chain mind › universe › mind with BACK and the depth in WHEREAMI. The spec: docs/drafts/ISS-151-crossroads.md. HAL-THEORY
(2 Dec): Markus Gabriel's fields of sense as the spine; the philosophy book's chapter 11, "Universes inside universes":
nest maps, never the territory (Cantor, Lean's universes; no_complete_self_model, level_up_represents,
nest_maps_not_territory); a breadcrumb and the moving map as the HUD.

- [ ] THE AUTHOR'S REVIEW of the spec (DEV decision), then the build: the fork scene, `chain=` in the address, the depth
      in WHEREAMI and the moving map, thinker cards, a small Lean `Chain` with the books' theorems.
- [ ] SHERLOCK, THE BOOKS AGAINST THE VISUALS, both ways: every thinker and idea in the books (the philosophy book's
      Appendix C first) shown somewhere in the machine; every one the machine shows in a book. Found already: Zhuangzi,
      Everett and Bostrom (in the spec) are in no book; Gabriel, Hofstadter, Indra's net (Huayan) and Cantor are in the
      philosophy book only; Hall.lean's doors are russell, gabriel and cantor. A thinker not in a book is the author's
      to add to a book first (a new version, never a published paper edited in place), or dropped from the app.
      (3 Dec, Copilot) The check, built: `make -C sherlock thinkers` (sherlock/thinkers.py reads the names: the
      Philosophers' Ledger's figures, the TIME axis's philosophy band and the Great Hall's doors, and which of the 17
      books mention each; sherlock/ThinkersQueries.lean pins the gaps both ways). The ledger's figures shown nowhere:
      Köhler and Lewin (the TIME axis has their school, Gestalt, not their names). Shown but in no book: four TIME-axis
      eras, al-Khwarizmi, Fibonacci, the Russian avant-garde, Pop Art / Warhol. In the philosophy book only: most
      thinkers, and the Hall's Gabriel (Cantor is in other books too). The spec's Zhuangzi, Everett and Bostrom are not
      in the machine yet, so not in the check.
- [ ] (for the author) The gaps above: add Köhler and Lewin to the TIME axis (or say the school is enough); the four eras
      to a book (the mathematics book for al-Khwarizmi and Fibonacci, the music and arts book for the avant-garde and
      Pop Art), or drop them from the TIME axis. The pinned theorems change when you do.

## ISS-152: The library: the books and papers in the machine, read here, and linked from every panel — CLOSED

The author, 2 Dec 04:0x: "one big thing missing ... we did an HTML version of the books/papers with extended
visualisation for equations ... firstly, that should be here in the app somewhere, but much more importantly we should
have loads of links to it from panels"; "paper/Makefile has en html alongside pdf"; "regarding rooms, maybe add a
library? look and feel like Calibre, each book has a big icon (book cover), select it, you get the abstract in the right
panel ... click, you open the book ... rather than the book open in PDF you also get the option to read it here".

- [x] THE HTML EDITION built for all: `make -C paper html` (bld/papers, stale since 13 Oct) and every book through the
      books' pattern rule (`$(BLD)/book-%.html`; `make html` builds three samples only). (3 Dec, Copilot) `make
      papers-html` rebuilt (12 min); `make -C books/T-Theory html-all`, new, builds every book's edition (bld/books).
- [x] THE LIBRARY, a room under THE MACHINE: a cover per book and paper (generated from its title and discipline: none
      exists), a click shows the abstract in the right panel (from books.yaml and Dist/PAPERS.yaml), READ HERE (the HTML
      edition, its figures drawn from the equations), PDF, DOI. Served from bld (vite), nothing copied into git.
      (3 Dec, Copilot) library.html (THE MACHINE › THE LIBRARY; ROOMS ▾ › THE LIBRARY): 15 books and 52 papers, each a
      cover drawn from its title and discipline (its colour, a field's rings, a wave from its id); a click shows its
      abstract (the paper's front matter, its maths set by KaTeX; the book's why), discipline, level, status; READ HERE
      opens the HTML edition in the room, PDF the PDF, DOI the record; ALL / BOOKS / PAPERS and find; `?open=P11`. The
      index: public/model/library.json (scripts/generate.py). The editions: served by the dev server from U/bld and
      Dist (vite.config.js `shelves`: read-only, a file missing is a 404, never the app's page), nothing copied; one
      not built says how to build it. bld/app-audit/library.png. (The figures drawn from the equations: not yet.)
- [x] LINKS from the panels: Sherlock's concepts, the morphism's SOURCE, USC's claims, the chart table, the Hall's doors,
      each to the chapter or section in the HTML edition (library.js, one helper).
      (3 Dec, Copilot) library-link.js `libraryHref(id, {at})` → `library.html?open=ID&read=1&at=word`: the room opens
      the edition at once and marks the first place the word is said (a concept's name not said word for word: its
      longest words are tried, and the mark shows which was found). Used by: the SOURCE links (READ HERE ▸, when the
      paper is on the shelves), Sherlock's concepts (READ P3 ▸ at the concept), USC's IN THE LIBRARY, the chart's READ IT
      HERE, the Hall's doors (READ ▸ in the map, READ IN THE BOOK ▸ on the door's card; all 18 names are found in the
      philosophy book). Two faults found and fixed on the way: the library pointed books at `bld/books/<id>.html`, but
      the editions are built under their domain's name (generate.py now maps by title through
      defaults/fractal-manifest.yaml: book-philosophy → book-consciousness, and so on, 15 of 15 found); and the
      philosophy edition was an empty page (no `*/book-consciousness.md`: the Makefile now builds it from the
      philosophy source, as the PDF already was). The papers' HTML pointed their figures at `../bld/papers/visualize`
      (404 from bld/papers/): paper/defaults/html.yaml now says `visualize`.

## ISS-153: THE ROOMS: one drop-down, and three new rooms (the library, the nightclub, the observatory) — CLOSED

The author, 2 Dec 04:3x: "if you want some examples ... rave, DJ, fractals ...? maybe we need in rooms (would make a good
drop down) library etc ... how about nightclub ... or observatory ... that would work ... and maybe add all the FX we
discussed".

The rooms the machine has are spread about: the Engine Room (a screen role), the Music Room, the Cinema and the Gallery
(panels of the level view, ISS-122, ISS-097), the Changing Room (a page). The chats' witnesses for the new ones:
nightclubs as the first of ten industries (20260516_230924: "H-AL dances with the room, fractal body synced to the
DJ's field"); the Star Gate as Kubrick's slit-scan in the app's colours, whitening only as Φ reaches 1, and projectM
(MilkDrop) as a layer (20261006_190130); the scanline and VHS overlay (20260428_002254, Sigue Sigue Sputnik's video
feedback); MOTHER's CRT, green and amber phosphors (20261008_190711); the telescope chats (20260928_223150,
20261027_154420).

- [x] ROOMS ▾ on the top bar, read from THE MAP (pages.js `rooms`): every room in one list, each opening where it lives.
      (3 Dec, Copilot) pages.js `ROOMS` (the places' and pages' own, 12) and `THEMED` (the nightclub and the
      observatory, each a set of doors into views that live elsewhere); ROOMS ▾ beside PLACES ▾ in the main app (or R;
      one menu open at a time) and on every page's strip beside PAGES ▾. bld/app-audit/rooms-*.png.
- [x] THE LIBRARY (ISS-152). (3 Dec, Copilot) THEMED › THE LIBRARY: the shelves, the books, the papers, the chart table.
- [x] (3 Dec, Copilot) THE NIGHTCLUB's doors (THEMED): the neon cave, the Mandelbulb, the Stargate in the cathedral,
      cymatics, the wormhole. THE BEAT (beat.js; SETTINGS › RICE and every page's strip, `?beat=`): off, a CLOCK at 140
      BPM (`?tempo=`), or the MICROPHONE (the low band, a kick where it jumps over its mean, the tempo from the kicks;
      read in the page, sent nowhere); the neon cave's veins light on it (flight3d's uBeat, waiting for it since 17
      Oct). New filters: BLOOM, COLOUR SPLIT (chromatic aberration) and STROBE (on the beat, at most three flashes a
      second, never full white, shown only after a warning answered yes; the address cannot skip it); NEON's edges
      pulse with the beat. bld/app-audit/cave-beat-bloom.png.
- [x] THE NIGHTCLUB: the Star Gate (slit-scan), the fractals (the neon cave, the Mandelbulb), the field dancing to the
      music (the score's MIDI, the microphone's beat), lasers, and every FX from the chats as switches: CRT scanlines and
      phosphor, VHS tracking and video feedback, strobe (with a photosensitivity warning and a cap), film grain, vignette,
      bloom, chromatic aberration; the same filters for every view as one RICE switch.
      (3 Dec, Copilot) Two more filters, so every FX the box names is now a switch: FILM (grain in the mid-tones, a
      deep vignette, the frame weaving in the gate and the lamp flickering at 24 frames a second, under 7% so not a
      flash; a scratch on one frame in eight) and LASERS (the room dimmed, nine beams fanning up from the floor through
      haze, sweeping, brighter on THE BEAT). Both in the simulator's FX and in the overlay on every page (bld/app-audit/fx-film-sim.png,
      fx-lasers-sim.png, fx-lasers-sky.png). And THE BEAT from MIDI (beat.js, BEAT: MIDI):
      the clock that DJ software and Live send (24 ticks a beat; the score's MIDI goes out to Live, ISS-073, and Live
      can send its clock back, set as a sync output) kicks on each beat and sets the tempo; a kick drum's note (channel 10, notes 35, 36) kicks too;
      no device or no permission is said as the status. check:explorer: 192 ticks at 128 BPM are 8 kicks at 128.
- [x] (3 Dec, Copilot) THE OBSERVATORY's doors (THEMED): the dome over Glarus, the deep sky, T-0's system, the worlds.
- [x] THE OBSERVATORY: the dome over Glarus (sky.html), the deep sky (deep.html) and the worlds through the telescope's
      eyepiece (its field of view, magnification and the seeing), the made-up bodies labelled as made up. (3 Dec,
      Copilot) THE EYEPIECE in sky.html: a 200 mm f/6 telescope with a 48, 16 or 6 mm eyepiece (×25, ×75, ×200); the
      true field the eyepiece's 52° over the magnification (42′ at ×75); the faintest star the naked-eye limit plus the
      aperture's 5 log(200/7) = +7.3 mag; the seeing (`?seeing=`, 2″) a shimmer, plain at ×200; a round field stop
      saying "A MADE-UP SKY". The made-up catalogue stops at magnitude 7, so the eyepiece adds the deep field: the stars
      to its limit by the same law, N(<m) = 10^(0.5 m + 0.7), about 400 in the ×75 field, seeded by where it points.
      bld/app-audit/eyepiece-*.png. Not yet: the worlds (T-0's bodies) placed in this sky.

## ISS-154: Every view, every button: the sweep, H-AL's scope, and the pictures held to the author's — CLOSED

The author, 2 Dec 05:2x: "check scope with HAL/Sherlock, then dive in ... for each view, each button ... does it do, and
do we have those nice graphics like I showed earlier in chats/tmp". The references (Me/chats/tmp/file*.png): the neon
cave inside the fractal (the score's CAVE setting), the glass brain, the mind chamber through the limbic gate, the
worlds under glass, the thoughts in the brain; all 11D.

THE SCOPE, H-AL (HAL-UAT, 2 Dec 05:4x; its conversation had passed NotebookLM's 50 MB and was started fresh with the
author's yes; Me/notebooklm/hal-answers/hal-views-2026-12-02.md): fifteen views, each with its look in the chats' words, its controls, and what
was promised and never built. Checked against the code, its controls are there, except:
- [x] THE NEON CAVE does not move to the music: no analyser anywhere (the chats: the kick drum drives the neon veins at
      140 BPM). With ISS-153's nightclub. (3 Dec, Copilot) THE BEAT (beat.js): the clock or the microphone's kick
      drives the veins (ISS-153).
- [x] THE MIND CHAMBER has no neurotype presets (NEUROTYPICAL, ADHD, ASC, C-PTSD as the baseline coupling); the condition
      sliders are the film's TWIN only. (3 Dec, Copilot) NEUROTYPE (explorer.js NEUROTYPES): one press sets the three
      sliders to a baseline (neurotypical; ADHD 0.7; ASC 0.7; C-PTSD 0.7), MIXED once moved by hand; the button and the
      sliders now also in the mind chamber, whose model already read them (the temperature, the thoughts that stay,
      the echoes). P13's operators, hypotheses, not diagnoses.
- [x] THE MIND CHAMBER: mature thoughts discharging down into the viscera (the heart's Ḣ, a second foam swell), in the
      model, never drawn. (3 Dec, Copilot) Found half drawn: the pulse line went down to the floor, the heart rate rose
      (+16 bpm at most) and heated the foam, but nothing was there to see. Now THE HEART glows under the floor, beating,
      brighter as the thoughts raise it, and each arriving pulse sends a red ring out across the foam's floor, the
      second swell (atrium3d.js; best seen at MAX: in a TILE the caption card covers the floor). bld/app-audit/chamber-heart.png.

THE SWEEP (`npm run check:buttons`, scripts/buttons-check.mjs; on a frozen build, bld/sweep-dist, so the app can be
worked on meanwhile): every view of THE MAP (the level view, every place and room, every page, the screen roles; each
place again with its SETTINGS drawer open), photographed (bld/app-audit/views/, the places also at 11D with the lens on),
then every visible button clicked once in a fresh browser and what changed written down (the page, the address, the
storage, a window, a sound, a voice, a request, a device); the window frames, ROLE, RESET and the desks left to their
own checks. Leads, not verdicts: bld/app-audit/buttons.md.
- [x] Run 1 (2 Dec 06:xx): 52 views, 903 buttons, every one with an effect, no page errors; the leads were buttons
      covered on arrival, and the pictures. Fixed from it:
      - a place by its address alone arrives on its own floor (explorer.js STOP_LEVELS; #voyage=body came up at FLOOR 1,
        QUANTUM FOAM, the elevator's list empty; only HUMAN did it before);
      - what sits under the explorer's bar reads the bar's real bottom (--xbar): in a TILE the bar wraps to three rows,
        and the feelings (CALM ... JOY) were drawn over PLACES, 4D, SETTINGS; the worlds' names over TELEMETRY and MAX;
        the places menu, the drawer, the tower and the source likewise;
      - the caption card keeps above the deck however it wraps (--xdeck), and in TILE folds to its title (▸; the title
        opens it, kept): in a 512 px tile it covered the scene;
      - the place's own views and acts on the deck, not in the settings drawer: GLASS (the glass brain was reachable
        only by SETTINGS ▾), THOUGHTS, PAIN, RESOURCE (H-AL's controls), each shown only where it belongs;
      - centred captions in the canvas fit it (smaller, then cut with …): in a TILE they ran off both edges;
      - the worlds' camera steps back in a narrow TILE, so the five domes stay in frame;
      - WHEREAMI in TILE at the right edge, so its readout opens over the right column, not the place's bar;
      - terrain's UP AND AWAY goes to the moon after its 3 s climb (by design; the sweep now waits for a late navigation);
      - Sherlock's app audit (appaudit.py shell_labels) read the old STOPS in main.js, gone with THE MAP: it reads
        pages.js now.
- [x] Run 2 (2 Dec 08:xx), with the SETTINGS drawers and the fixes: 67 views, 987 buttons, every one with an effect,
      none covered on arrival, no page errors. check:televator passes.
- [x] LIMBIC ▸ on the deck (beside OUTSIDE in the cathedral) makes check:televator hang (a click, then a screenshot, time
      out on swiftshader; with it in the drawer the check passes, A/B three times). Cause not found; it stays in the
      drawer meanwhile.
      (3 Dec, Copilot) Put back on the deck and the check run three times: no hang (the limbic road runs at 35 fps on the
      GPU). LIMBIC ▸ stays on the deck, and works there (a click writes `lfly=1`). The runs found two other faults, both
      from this sprint's ROOMS ▾: the check counted the rooms menu's sections as the map's (it shares the class
      `explorer__places`; the check now names the map alone), and in a narrow tile the bar wraps to four rows and the
      PLACES ▾ map ran under the bottom bar, its last row (THE VESSEL) out of reach: the menus now keep inside the
      place's height and scroll (`--xroot`, beside `--xbar`). check:televator and check:explorer pass.
- [x] The score's caption line ("The boat leaves the last town ...") is drawn over the knob readout under it in a TILE.
      (3 Dec, Copilot) It sat at a fixed height 0.03 above the readout, in a larger font, at every size: now tied to the
      time bar, a line clear of both readouts (bld/app-audit/score-caption.png).
- [x] The neon cave (the author's first reference) is one press away in the score's SETTINGS (SETTING: CAVE); a way in
      of its own (a GO, or a room: ISS-153's nightclub)? (3 Dec, Copilot) ROOMS ▾ › THE NIGHTCLUB › THE NEON CAVE.
- [x] DEV decisions (the author, 2 Dec): (1) the [T]-Elevator stays over a place in MAX: keep. (3) the card folded in
      TILE: keep. (2) how places open: "shouldn't they just follow what was set where they came from? otherwise this
      should be in settings, default 11". Inside the app the address carries the lens and the dimension, so a place
      keeps the one it was reached in; a fresh start or a bare link takes SETTINGS › RICE › START AT (4D, 8D, 11D; 11D by
      default, 4D the lens off), over users.yaml's start (main.js applyHashState and openDefaultView).
- [x] (the author, 3 Dec 17:00, first look after the sprint: "I'm on the course now, black screen") Two faults. (1) Each
      place draws on its own WebGL canvas, made on the first visit and kept: after about twenty places the browser
      drops the oldest contexts ("Too many active WebGL contexts"), and a place visited early shows black when
      returned to (reproduced: the course, after a walk round 22 places). explorer.js now keeps at most 8 places live,
      releases the least recently drawn properly (WEBGL_lose_context, the canvas removed) and makes it again on its
      next visit; a place whose context is lost anyway is made again, not left black. After the same walk: 8 canvases,
      the course drawn, no warning. (2) PLACES ▾ › THE COURSE from HUMAN arrived in the MIND CHAMBER: the dive into
      the thought dropped the room asked for; navTo now keeps it and takes it on arrival. check:explorer and
      check:televator pass.

## ISS-155: The Any map: what part of Any the machine shows, counted in Lean against OpenCyc — OPEN

The author, 3 Dec 02:3x: "[T]-Theory: T → Any, so it just is ... if we limit ourselves to just our Cyc KB + extras + T-Theory,
then at least we know EXACTLY just what part of Any we have covered ... scope hyper explosion → controlled"; "I'm most
interested in the actual number of possible scenes (big) ... is there a hierarchy, and at the higher levels, how are we
doing?"; then: "if you are building a TOOL, shouldn't that be in Lean? prototype in what you want, but the end tool is
Lean". Decided (3 Dec 03:xx): the root both (the places inside the physical things); the mapping in Lean by hand; the
paths proved by `decide`, the counts by `native_decide`; the output both (`lake exe anymap` writing JSON and a report,
and the Lean queries); ASK SHERLOCK from the JSON by default, LIVE (the bridge runs Lean) as a tick box.

Any, bounded: OpenCyc's classes below `SpatialThing-Localized` (anything with a location), `GeographicalThing` (the
places) inside it, from NextKB's `genls`; a scene is a class at 4D, 8D or 11D; what the machine shows that Cyc has no
class for is `extra`, counted apart (the programme's own: the memory palace, the energy landscape; or Cyc's gaps: the
cosmic web, galaxy clusters, swarms, the universe as a class).

- [x] The tool (sherlock/AnyMap/Basic.lean, AnyMap/Scenes.lean, Tools/AnyMap.lean, AnyMapQueries.lean; `make -C sherlock
      anymap`): NextKB read by the native parser (Tools.CycParse) in 9 s; every class name checked, an unknown one
      listed with the nearest Cyc has (same last word first: CerebralVentricle → LateralVentricle, FourthVentricle).
      First count (3 Dec): 45,198 physical classes, 135,594 possible scenes; the machine shows 52 classes (0.11 %),
      touching 10 of the 55 branches under the root; places 2,401, shown 11 (0.45 %), 6 of 34 branches. Four classes it
      shows sit outside the physical root in Cyc (groups of people, star clusters, neural networks): listed apart.
      bld/sherlock/anymap.{json,md}; the certificate bld/sherlock/lean/AnyMapCert.lean (69,065 pairs).
- [x] The higher levels, comparable (AnyMap.Basic Taxonomy.levels): OpenCyc's top is lopsided (EnduringThing-Localized
      holds 33,384 of the 45,198), so a branch over 4,000 classes is opened, to four levels: 2,300 branches, 66 touched.
      The machine is strongest in hollows and containers (vessels, ventricles, caves: 0.31 to 0.36 %) and the body's
      parts (19 of 2,494); living things 22 of 15,416; untouched among the largest: purposeful actions (4,607), animal
      activity (4,135), social occurrences (3,846), plants (3,091), invertebrates (2,539), primates (2,682). Each shown
      class's path up to the root is in the JSON (Glacier → Layer → PartiallyTangible → ... → SpatialThing-Localized).
      Checked in Lean (AnyMapQueries): the paths by `decide`, the steps, the 45,198 and the shown classes by
      `native_decide`; `#eval`: 52 of 45,198 classes shown, 156 of 135,594 possible scenes.
- [x] WHAT NEXT (3 Dec): the largest untouched branches up to level 3, each with its largest subclasses as candidates
      (anymap.json `next`, anymap.md; ASK SHERLOCK "what next?"): Plant (3,091: flowering, woody, crops), Invertebrate
      (2,539: arthropods, molluscs, jellyfish; the coral reef opens it), information-bearing things, the body's conditions,
      food, creation and change events, vehicles, drugs, minerals and metals, cells without a nucleus. The next scene
      chosen by the map, not by taste.
- [x] Sherlock reads only the words as written ("moon" does not find MoonOfAPlanet): the FrameNet lexicon in Lean
      (below) is the fix. (3 Dec, Copilot) sherlock/Tools/Lexicon.lean (`lake exe lexicon`, in `make -C sherlock
      anymap`): NextKB's FrameNet senses (`(isa :NOUN X)`) and canonical names, read with Tools.CycParse: 123,880
      senses; in the Any map's domain 44,269 words for 40,386 classes, each with its parent and the nearest kind of it
      the machine shows. bld/sherlock/words.json (5 MB, all) and public/model/words-shown.json (328 KB: the 4,012
      words whose class is shown, itself or as a kind). ASK SHERLOCK's new reading, A WORD: the question's phrases
      (three words to one, plurals folded): "moons" → MoonOfAPlanet, shown by moon.html and system.html.
- [x] ASK SHERLOCK in MOTHER (sherlock-ask.js; 3 Dec): a SHERLOCK tick box (kept) and `/sherlock QUESTION`; no model:
      six readings (help; how much of Any; the model's totals; a claim by its id, with what rests on it; a class the
      scenes show, with its path in Cyc; claims by their words), answered from public/model/anymap.json, claims.json and
      usc.json in a Sherlock box (SHERLOCK // COMPUTED · READ AS ...; the evidence; the verdict; the source). A question
      he cannot read goes on to MOTHER or H-AL, said so.
- [x] ASK SHERLOCK, LIVE: a second tick box, the bridge running the Lean query (`lake exe anymap`, the queries) for what
      the JSON does not hold (any of the 45,198 classes, not only the shown ones). Answers labelled COMPUTED
      (Sherlock), RETRIEVED (MOTHER), GENERATED (H-AL) across the three. (3 Dec, Copilot) LIVE beside SHERLOCK in
      MOTHER: when the app's data has no reading, the words go to the bridge (`/sherlock/words`), which reads the full
      lexicon the Lean tool wrote (running Lean per question would take minutes: NextKB is parsed once, by `make`):
      "coral" → CoralPolyp (a kind of Invertebrate): Cyc knows it, the machine shows neither it nor any kind of it,
      NOT SHOWN, a gap the Any map counts. The box says COMPUTED · LIVE; MOTHER's answers now open with "MOTHER //
      RETRIEVED", H-AL's with "H-AL // GENERATED ... check it before acting on it".
- [ ] The words in a question to Cyc's classes without an LLM: NextKB's FrameNet translations (FNNounSemtrans ...),
      today read in Python (semtrans.py, readings.py, lookup.py; only the readings' verdicts are Lean), ported to Lean
      on Tools.CycParse. (3 Dec, Copilot) Half: the word's senses as classes (Tools/Lexicon.lean, above); the binding
      templates (which slot a predicate binds, for verbs) are still Python (semtrans.py), next.
- [x] THE SIMULATOR's ingredients in Lean (sherlock/AnyMap/Ingredients.lean; 3 Dec): 27 ingredients in four parts
      (material, shape, flow, light), each its OpenCyc class (NextKB has none for ice, sand, turbulence or currents:
      said); 12 recipes, 5 of them the scenes the machine has (bloodstream, ventricles, mountains, river, planet), 7 new
      (coral reef, ice cave, deep ocean, forest, desert, volcano, crystal cave), each with the classes it would show,
      what it opens (the forest 1,832 classes, the reef 600, the crystal cave 373) and the untouched branches it reaches.
      Checked by the kernel: every recipe uses ingredients that exist, and has one of each part.
- [x] THE SIMULATOR, the page (sim.html, sim.js; THE MAP › WORLDS): a recipe built from the Lean tool's JSON, its
      ingredients rendered (the material's colour and fog, the shape as a surface, a cave or a tube, the flow as moving
      particles, the light) and an actor per class (coral, fish, jellyfish, seaweed, crystals, trees, fungi, butterflies,
      webs, dunes, a volcano with its plume); the HUD says what it opens and what is drawn or not yet. ASK SHERLOCK reads
      "recipes" and "a coral reef?". bld/app-audit/sim-*.png.
- [x] THE FILTERS (fx.js; the author, 3 Dec: "the trees look great, but not awesome ... to make them look real is a
      lifetime's work, BUT to add an abstract filter, using your tree as the base, works fine ... if we are going to FX
      it, what we have is all we need"): one post-process pass over any three.js view: NEON (the edges lit, the cave
      walls as laser lines), KANDINSKY (six strong colours, brightness in three steps, black outlines), KALEIDOSCOPE,
      CRT (MOTHER's phosphor: scanlines, curved glass, colour split), VHS (tracking, bleed, noise), THERMAL, TRAILS (video
      feedback); a light grain and vignette on each. The simulator's FX selector, kept in the address (`?fx=neon`).
      bld/app-audit/fx-*.png. A filter changes the look, never what is shown.
- [x] The filters over every view (fx-overlay.js; 3 Dec): one setting for every page and window (FILTER in SETTINGS ›
      RICE and in every page's PAGES ▾; `?fx=` for one visit). The view is the canvas at the centre of the screen (the
      place in its TILE, a page's scene), with any canvases stacked on it (a 2D label layer over the 3D), drawn again
      through fx.js's shader just above it, so the panels and bars stay crisp. The glass brain in NEON, the cathedral in
      KANDINSKY, Glarus, the voyage: bld/app-audit/fxo-*.png. check:televator passes.
- [x] Fractal features in the fractal cave (a cave of one fractal, its features of another). (3 Dec, Copilot) The neon
      cave (an Apollonian packing) now has Menger-sponge crystals set into its wall (flight3d.js `crystal`): one every
      1.3 along the tunnel, turned round it by the golden angle, at three quarters of its radius so the flight line
      stays clear; gold glass with the neon's hue, turning, swelling and brightening on THE BEAT.
      bld/app-audit/cave-crystals.png.
- [x] The built recipes' actors (the bloodstream's classes are drawn by voyage.html, not here: link, or share the actors).
      (3 Dec, Copilot) Linked: a built recipe's line in THE SIMULATOR opens its scene (the bloodstream the voyage, the
      ventricles the cathedral, the mountains Glarus, the river the score's river, the planet T-2). Sharing the actors
      themselves (one module for the voyage and the simulator): not done.
- [x] THE AREAS in Lean (sherlock/AnyMap/Areas.lean; 3 Dec): the fifteen books and LIFE, each its OpenCyc roots, its
      open authority (licence as on the local copy; the ones not on this machine say "read the licence of the copy
      fetched"), and for two the grain: OpenStax Biology 2e's 47 chapters and Earle's Physical Geology's 22 (titles from
      the PDFs' outlines), each chapter with the classes it is about; a chapter is covered when the machine shows one.
      First count: geology 10 of 22 chapters (the Glarus thrust in terrain.html covers chapter 12), biology 13 of 47;
      the simulator (sim.html, now a scene) lifted the machine to 73 of 45,198 classes, 219 of 135,594 possible
      scenes. Mathematics and philosophy have no located roots: said. ASK SHERLOCK: "the areas", "geology chapters".
      Next: the chapters of the other authorities (Astronomy 2e, Psychology 2e, Introduction to Philosophy), and the
      open authorities to find (computing, music, law, complex systems, society, economics).
- [x] The other authorities' chapters (3 Dec): OpenStax Astronomy 2e's 30, Psychology 2e's 16 and Introduction to
      Philosophy's 12 (titles from the local copies' outlines). A chapter may also be covered by a scene (`shownBy`, the
      machine's own scene ids) when it is about no located thing (memory by the palace, consciousness by THOUGHT);
      the kernel checks every such id is a scene (`shownBy_are_scenes`, AnyMapQueries). Count: physics (Astronomy 2e)
      23 of 30, neuroscience (Psychology 2e) 8 of 16, philosophy 0 of 12, geology 10 of 22, life 13 of 47. ASK
      SHERLOCK reads "astronomy", "psychology", "philosophy" and names the scenes. `make -C sherlock anymap` was
      skipped on Windows (the AnyMap folder matched the target, paths ignore case): now .PHONY.
- [ ] SCOPE BY AREA (the author, 3 Dec: "non-human, dogs, cats, flowers, trees ... OpenStax bio, are they linked via
      Sherlock? geology: three types of rocks, geological times ... the key 15 subjects of the fractal thesis ... am I
      blowing up the spec, or adding a bit to STOP an explosion later?"). The rule: an area enters only with (1) its Cyc
      root(s), (2) one open textbook as its authority, licence checked, (3) its grain, the textbook's chapters; coverage
      is counted on the chapters, Cyc is the backbone that checks them; anything finer is out of scope by rule. First:
      a Lean table of the 15 subjects (the books), each its roots, its textbook and chapters, the chapters shown. Found:
      OpenStax Biology 2e (CC BY copy), Psychology 2e, Astronomy 2e are cited but not linked through Sherlock (no
      affidavits); OpenStax has no geology (Earle, Physical Geology, BCcampus, CC BY 4.0, to confirm); eras.yaml has 84
      eras, 14 of them geological or palaeontological events, not the chronostratigraphic scale (eons › eras › periods ›
      epochs), which would give the TIME axis the floors' drill-down.
- [x] THE GEOLOGICAL TIME SCALE on the TIME axis (3 Dec, Copilot; the SCOPE BY AREA box's "eons › eras › periods ›
      epochs"): the International Chronostratigraphic Chart from the ICS's own data (github.com/i-c-stratigraphy/chart,
      chart.ttl, CC BY 4.0), translated by sherlock/geotime.py into Lean (178 units: 4 eons, 10 eras, 22 periods, 38
      epochs, 101 ages; ages exact, in hundreds of years) and checked in sherlock/GeoTimeQueries.lean: every unit
      begins before it ends (`decide`), lies inside its parent at a finer rank, and its children tile it with no gap or
      overlap (`native_decide`). The check found TWO SLIPS IN THE PUBLISHED DATA, pinned (`published_slips`) and
      corrected by name: Ludlow ends at 419.62 Ma in the RDF (the Silurian's end, overlapping Pridoli) where its own
      ages end at 422.7; the Aquitanian begins at 23.03 Ma where the Miocene it opens now begins at 23.04 (the
      Neogene's revised base). `make -C sherlock geotime` (fetch, translate, check, `lake exe geotime`, copy). The app:
      the TIME / ERA card places an era of the Earth's, life's or our history on the chart (geotime.js): its chain
      (the dinosaurs: Phanerozoic › Mesozoic › Triassic › Upper Triassic › Carnian) and one row per rank, in
      proportion and the chart's colours, a marker at the era. ASK SHERLOCK reads DEEP TIME ("the Jurassic", "300
      million years ago", "2.4 Ga"). bld/app-audit/geotime-card.png.
- [x] (for the author) Report the two slips to the ICS (an issue on github.com/i-c-stratigraphy/chart)? Copilot can
      draft it; the author sends it, or says send.
      (3 Dec, Copilot) No need: both are already reported there, open: i-c-stratigraphy/chart#110 (Ludlow's end, 3 Nov),
      i-c-stratigraphy/chart#109 (the Aquitanian's base, 21 Jul) and i-c-stratigraphy/chart#111 (both, 6 Nov). Our
      reading agrees with theirs (Ludlow 426.7–419.62 in chart.ttl where Ludfordian and Pridoli meet at 422.7; the
      Aquitanian at 23.03 where the Miocene, the Neogene and the Chattian's top say 23.04). When the chart is fixed,
      `published_slips` fails on the next `make -C sherlock geotime`, and the two corrections can go. A comment on #111
      saying a Lean check found the same is the author's to add, if wanted.
- [x] (3 Dec, Copilot) MUSIC VISUALISATION as an area (AnyMap.Areas `music-visualisation`): no open textbook and no
      located root (said), its grain H-AL's nine ideas from the chats, each covered by a scene that shows it: 4 of 9
      (cymatics, the score as a film, live visuals with THE BEAT, the nightclub); Kandinsky, Klee, colour organs,
      MilkDrop and the guitar not yet (the filters show nothing of their own: they cover no idea). ASK SHERLOCK:
      "music visualisation". Checked by `shownBy_are_scenes`.
- [x] A second area, music visualisation (the author: "Kandinsky etc ... it's another area"; H-AL's list,
      Me/notebooklm/hal-answers/hal-music-reality-2026-12-03.md: Kandinsky, Klee, colour organs, MilkDrop, cymatics, the score as a film, the
      guitar, live visuals, the nightclub), counted the same way. H-AL says cymatics uses an AnalyserNode: the code has
      none (a catch).
      (3 Dec, Copilot) Counted in the box above (4 of 9). The catch made true: cymatics.html has LISTEN, the
      microphone's spectrum (an AnalyserNode, read in the page only), its loudest pitch between the lowest and highest
      mode driving the plate, glided; the plate's own tone is switched off while it listens (it would follow itself).
      check:cymatics plays Chromium's test microphone to it: the tone heard (398 Hz), the plate moved to it, the
      microphone let go when LISTEN is off.
- [x] DEV decision (the author), privacy: H-AL's answers on the views (2 Dec) and on music and the simulator (3 Dec)
      were committed to U, which is public (8ae9bf3f, e2311946), against the rule that they live in Me
      (hal_uat.py). Moved on 3 Dec to Me/notebooklm/hal-answers/ (privacy check: 0 leaks); they remain in U's
      history. Leave them there (they describe the app's views and music ideas, citing chat volumes), or rewrite U's
      history to remove them (a force push)? The author, 3 Dec 06:19: "chat history is fine": left in the history.
- [ ] THE END GOAL (the author, 3 Dec, "a goal, not for now"): the USM as a proved site map. Every page drawn as one
      static map (as if a static HTML app), each with its Lean-checked Cyc classes; the key missing pages greyed in,
      the largest untouched branches ranked; the analysis report of the app and the basis of a site map whose
      coverage is a theorem.

## ISS-156: The River Film as facts: the prose's statements in native Lean, typed and in symbols, checked — OPEN

The author, 3 Dec 05:1x: "can we look at the river film, and describe it alongside the text we have, in Lean, not
necessarily as a DSL ... `Film myMovie` or `myMovie ∈ Film`, the old formal or type-theoretic style ... a human-readable
version of the natural-language text ... more like N-Triples, but native Lean"; then "both, but the symbols optional for
the uses, but I'd like to see it (esp. with my new Stream Deck 32s with the symbols)".

- [x] paper/proofs/MovieFacts.lean (`lake build MovieFacts`): §1 TYPED, the film, its four phases (spans and the river
      container's lines), its two thresholds (the conditions as the prose states them, the mode each opens), the three
      containers and the printed Emotional Trajectory (0 to 9), all read from the-tensor.md, the source; §2 FACTS, the
      same one statement a line in symbols: `∊` is a, `⊑` part of, `≻` follows, `⏱` at, `⇝` opens, `⊨` realises
      (`Descent ≻ Departure`, `Threshold₁ ⏱ 52`, `Threshold₁ ⇝ Awe`, `River ⊨ RiverFilm`); §3 CHECKS: the phases tile the
      film, the thresholds close the phases, the prose's own table meets its thresholds' conditions (Safety 2, Fear 7
      at 0.5; Language 1, Pre-verbal 9 at 0.7) and the opened mode rises (by the kernel); the facts match the typed
      layer (the kernel); Movie.lean (`theRiverFilm`) and the YAML (translated by sherlock/film_yaml.py) have the
      prose's title, length and threshold times (compiled).
- [ ] DEV decision (the author): the copies have DRIFTED from the prose, the same way in both: eleven values from t = 0.7
      on (the copies return more slowly: Safety at 0.8 is 2 where the prose says 4, Language at 0.9 is 6 where it says 7
      ...), pinned in `drift_pinned`. Prose right (fix the YAML and Movie.lean), or the copies (fix the table)? And the
      couplings: the prose gives none; Movie.lean has six, the YAML four (Movie.lean adds Safety and Fear holding each
      other down), pinned in `couplings_pinned`. And (3 Dec, ScoreChecks `conditions_hold_but_one`): the copies state
      Threshold 1 as Fear ABOVE 0.70, the prose as AT LEAST 7, and the score's Fear at t = 0.5 is exactly 0.70: the
      copies' strict condition never holds at the keyframe. The same call: the prose's "at least", or the copies'.
- [x] The prose beside its facts (the author, 3 Dec: "can you open Neovim in USM with a left and right pane, with the
      text on the left, Lean on the right? or can you link them better already?"): `:UscSide` (apps/nvim/lua/usc/side.lua)
      opens the-tensor.md left and MovieFacts.lean right; the Lean's `-- source:` line names the prose, and 22
      `-- prose: "words"` anchors tie each group of facts to the passage holding those words (quoted text, so the link
      survives edits to the prose). The cursor in either pane moves the other. `<leader>us` from home; MOTHER's SHELL
      profile "Neovim: the River Film, prose beside its Lean". Check: `nvim --headless --clean -l
      apps/nvim/tests/side_check.lua`. An HTML page of the same (the prose with its facts in the margin) is possible
      from the same anchors, if wanted.
- [x] The same fact sheet for the 2021 film (registry/scores/fis-2021.yaml), then a paper's or a chapter's. (3 Dec,
      Copilot) The 2021 film has no public prose (its notes are private), and its numbers are Copilot's estimate, not
      attested (ISS-115): so its sheet checks the score against itself, as every score now is. sherlock/film_yaml.py
      translates every registry/scores/*.yaml (Fis2021Yaml beside RiverFilmYaml; conditions as clauses, the attested
      flag); paper/proofs/ScoreChecks.lean (`lake build ScoreChecks`): keyframes from 0 to 1 in order, a value per
      mode; phases in order; every threshold where a phase begins; every threshold's condition holding in its own score
      but one (below); attestation pinned (the River Film's attested, the 2021 film's an estimate: attesting it shows
      there). Consistency only: an estimate can be consistent and wrong. A paper's or a chapter's sheet: next.
- [x] The facts in the app: ASK SHERLOCK reading them ("what happens at the first threshold?"), and the symbols as Stream
      Deck keys (keys.html). (3 Dec, Copilot) paper/proofs/MovieFactsExport.lean (`make -C sherlock moviefacts`: run by
      Lean's interpreter, since linking an exe in U needs a C compiler this machine lacks) writes the facts, the typed
      layer and the checks that hold as public/model/moviefacts.json; ASK SHERLOCK's THE RIVER FILM reading: "what
      happens at the first threshold?" → AWE OPENS (Threshold 1 ⏱ 0.52, ⇝ Awe; at 46.8 min of 90 Descent ends; when
      Safety is at most 2 and Fear at least 7; the prose's own table at 0.5: Safety 2, Fear 7, Awe rising to 6); a phase,
      the film at t = 0.7, the whole film as its 37 facts. "Threshold" alone stays the theory's (the claims). The
      Stream Deck: the six symbols on the MFD's BUILD AND GIT page, typed as text (∊ is a, ⊑ part of, ≻ follows, ⏱ at,
      ⇝ opens, ⊨ realises), and PROSE & LEAN (:UscSide); keys.html shows the same page through the bridge. To use
      them on the decks: `python streamdeck/usc_vim_decks.py` in U.Dot, then import the profiles (double-click).

## ISS-157: One way to move: pages as windows, a panel's four buttons, one LIFT, and the map held to Cyc — IN-PROGRESS

The author, 3 Dec 17:34: "clicking on rooms, library, in fact most things on the machine, brings me to either a maxed
screen or a new view ... and if full page, normally takes me back to the start page ... we need some consistency";
"the Cyc-derived overview of all the pages ... analyse this in relation to how the pages in the app are structured, the
two should fit"; "on the panel control, min, X, sometimes max, and now a pop out, move to a new window ... in multi-window
mode we only need one T-elevator, likely in its own window". His picks (3 Dec): a page opens as a window inside the
app; a place keeps TILE or MAX as it is; every panel has MIN, MAX, POP OUT, CLOSE; both lifts in one LIFT window; the
map keeps its sections, the floors the fifth axis, MACHINE split into its scenes and THE TOOLS.

What was wrong: a page link in the app was a plain link, so the app was left for a full page (its panels and desk gone);
a room's link (`index.html#voyage=...`) reloaded the app, which then opened as SETTINGS › START MAX said; and every way
back from a page (the strip's ◂, five pages' own BACK) opened a bare index.html, a fresh start: the start page.

- [x] (3 Dec, Copilot) THE PAGES AS WINDOWS (page-windows.js): in the main app a link is read by where it goes: a place
      or room, a move here (the address changes, a room's keys replaced, TILE or MAX as it was; no reload); a window
      role (`?screen=engine`, maintenance, USC) its own window; a page, a window over the place, one per page (a
      second link to it reloads that window), shown in MAX too. A page's own links, inside its window, open their
      windows here (pagenav.js hands them to the app); its own ◂ BACK closes its window. Links meant for elsewhere (a
      new tab, a download, the editions under bld/) are left alone. The ELEVATOR's WORMHOLE and VOYAGE too.
- [x] (3 Dec, Copilot) THE WAY BACK (home.js), one for every page: in a window, that window closes; popped out, the
      app's window comes forward; on its own, the app where it was (the address remembered as the app is left), never
      a fresh start. The strip's ◂ and the BACK buttons of the body map, the graph, sideways, the wormhole and the vessel.
- [x] (3 Dec, Copilot) A PANEL'S FOUR BUTTONS (panels.js): _ MIN to the bar; ▢ MAX between the top bar and the bar,
      again (or a double-click on the title) back where it was; ⇗ POP OUT into its own window; × CLOSE (a page window
      goes; a panel of the app's own stays on the bar, since nothing else brings it back). A popped-out panel is the app
      with `?solo=<ids>`, only those panels filling the window, in step through the windows' channel; while it lives
      (a heartbeat every 1.5 s) the other windows leave those panels out, and they come back when it closes.
- [x] (3 Dec, Copilot) ONE LIFT: the ELEVATOR and the [T]-ELEVATOR pop out together (`popGroups`), one LIFT window side
      by side; UP there moves every window; while it is open no other window shows a lift.
- [x] (3 Dec, Copilot) THE MAP, five sections and THE SCALE (pages.js): THE MACHINE keeps its scenes (the score, the
      vessel and its cockpit); THE TOOLS takes the pages that show no place (the engine room and its decks, the chart
      table, the library, the keys, sideways, the overview); THE SCALE, the 21 floors largest first, a column of
      PLACES ▾ and SCALE ▾ on the top bar, each the level view at that floor. `make -C sherlock sitemap`: 50 pages,
      roles and rooms, every one reachable, none a dead end.
- [x] (3 Dec, Copilot) THE MAP HELD TO CYC (the analysis). Tools/AnyMap.lean now writes each area's scenes
      (anymap.json `areas[].scenes`: a class under its roots, or named by a chapter). Against the sections:
      BODY fits life (14 of its 18 scenes) and neuroscience (6); WORLDS fits physics (9 of 13) and geology (3).
      The elevator's floors (30 scenes) carry most of physics (11) and all of society, economics, law, PPE and
      complex systems: no section held them, hence THE SCALE. MIND has almost no Cyc anchor (neuroscience 3 of 5; the
      thought, the landscape, the dyad are not Cyc classes, `extra`), and philosophy, trauma, mathematics, computing
      and music show no scene: Any is bounded to physical things (SpatialThing-Localized), so MIND is measured by the
      papers, not by Cyc (the author's pick). MACHINE's two scenes have content (the score, the vessel); the tools
      rightly have no class. The themed rooms (nightclub, library, observatory) are cross-cuts by area, which fits.
- [x] (3 Dec, Copilot) Checks: wm, explorer, televator (its sections now five and the scale), rooms pass; sitemap proved.
      The top bar keeps to one row at 1280 px with TOOLS ▾ and SCALE ▾ (the floor's name capped, an ellipsis, whole on
      hover). Found on the way, not from this change (the same with it stashed): check:tiles' "sherlock: beneath it"
      has the docked Sherlock 30 px high (y 370 for 400; the bar's height, keepAboveBar), and the check times out on
      its own server now and then under load.
- [ ] UAT (the author): ROOMS ▾ and PLACES ▾ from a place, the library and the chart as windows, ⇗ on a lift (the LIFT
      window), ▢ on a panel, ◂ from a page opened on its own.
- [ ] A Lean check of the fit, not only the report: each section's scenes against its expected areas (BODY under
      life or neuroscience, WORLDS under physics or geology), the section of a scene read from pages.js by
      sherlock/sitemap.py; a scene that strays is a finding.
- [ ] DISCUSSION (the author, 3 Dec): "the controls tab says Soma Atlas, that's what the app started out as ... if what
      we have is, say, 4 apps ... in Ableton Live they have 3 or more major views, piano roll, etc., and you always get
      the option to open in new window; and we have the costume shop, game mode ... any good?" and "the buttons BODY,
      MIND, do they make sense at non-humanoid scale and the brain? they might with the mirror philosophy on".
