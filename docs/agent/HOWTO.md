# How to: the AI's working know-how

The author, 3 Dec 2026: "make sure all questions like that (a) have answers already in some .md document and (b) the
AI start-up sequence will read it ... say we now have Sherlock: will you forget how to use it next time?"

**The rule.** Before working out how to do something, look here. Having worked it out, write it here, under a
heading `## <id>: <the question>`, and add a line with the same id to `registry/procedures.yaml` (its command and
`doc: docs/agent/HOWTO.md#<id>`). `HAL copilot start` prints every procedure, and reports a procedure whose
command has gone or whose doc has no such heading. This page says *how*; the manuals it points to say *what*. The
author's own "How do I ..." is in Me/README.md.

## start: begin, save and end a session (on Windows)

`HAL` is a Bash script: from PowerShell, run it through Git Bash,
`& "C:\Program Files\Git\bin\bash.exe" -lc "HAL copilot start"` (and `save`, `wrapup`). After `HAL copilot save`,
commit and push Me (the chat file in `Me/chats/Inbox/`). Save at milestones and before long work. A chat VS Code
can no longer reload: README.md, "AI sessions".

## hal: ask H-AL or MOTHER

- **One question:** `HAL hal ask "..."` (H-AL: the private HAL-UAT notebook, the chats and the baseline science)
  or `HAL mother ask "..."` (MOTHER: public). Both go through `apps/instrument/mother/ask.py`, one call per 30 s.
- **Several questions:** a file with one `## Qn` heading per question, then
  `apps/instrument/mother/.venv/Scripts/python uat/scripts/hal_uat.py FILE`.
- **One long question:** `apps/instrument/mother/.venv/Scripts/notebooklm.exe ask -n <notebook id> --prompt-file FILE`.
  The ids are in `apps/instrument/mother/mother.local.json` (ignored by Git); which notebook holds what:
  Me/notebooklm/README.md (HAL-UAT for the chats; H-AL theory for the theory).
- **The answers are private** (they quote the chats): save them in `Me/notebooklm/hal-answers/`, never in U, which
  is public; point to them from U by that path. Then `python sherlock/privacy.py` (0 leaks).
- **Login expired:** the author runs `apps/instrument/mother/.venv/Scripts/notebooklm login` (a browser); an AI
  cannot. **"Conversation too large"** (about 50 MB): `--new --yes` deletes the conversation, so ask the author
  first.
- **It stalls** ("this write could not be confirmed ... no streamed chat bytes for 180s"): the read timeout is 180 s by
  default. Look first, `notebooklm.exe history -n <id> -l 1 --json --show-all`: the question recorded with an empty
  answer means nothing came back, so ask again with `--timeout 600`. Never resend without looking (a duplicate turn).
  Run long asks in the background and go on meanwhile.
- **Add a source** (a book's new PDF, a pack): `notebooklm.exe source add FILE -n <id> --type file --timeout 300`, then
  `source rename`, `source wait`, and its line in the notebook's `sources.yaml` (Me/notebooklm/README.md). The theory
  notebook (HAL-THEORY, H-AL theory) holds the papers, books and chats: a book's review goes there.
- **A book's review** (ISS-114, dev-done point 7; Geophysics the pilot, 12 Dec): upload the book's PDF, then four
  questions, one long ask each, 30 s apart, in the background: where it overstates or contradicts (its papers, the
  chats); what the chats discussed that it does not cover; what an expert in the field expects that is missing; and a bold one, the golden nugget and new chapter titles.
  Feedback, not a test: the check is that we asked and considered. The answers to Me/notebooklm/hal-answers/<date>-<book>-q*.md; each finding triaged (fixed, registered as a test, or
  declined with the reason) in ISS-176. HAL advises; it does not sign off.
  Before a review, refresh the notebook's sources the book's papers come from (the pilot found H-AL quoting Dist's
  cheatsheet PDF of 13 Aug, long corrected at source). H-AL also answered an earlier conversation's question once:
  begin each question "A new question, about one source only: <title>", and pass `-s <source id>` (ask's option):
  without it the long conversation drifted to an earlier book twice; with it the answer kept to the book. Check every
  finding against the files.
  A re-check (new chapters after a review): replace the book's source (`source delete`, then add the new PDF), and ask
  two questions only, the new chapters' accuracy and whether the last review's findings were dealt with.
  Mind the compute: two full reviews (eight long answers) used up the five-hour window on 12 Dec; `notebooklm.exe
  usage` shows it and when it resets ("rate limited or rejected" means it is spent). Queue the rest after the reset.
- **Two accounts, kept apart** (12 Dec): the default profile (the author's own account) holds H-AL, MOTHER and the reviews;
  the `cold` profile (`notebooklm.exe -p cold ...`, the author's second account, no compute meter) holds only
  private reading work, such as the Penrose index (notebook "Penrose index (private)", ISS-178). A stuck `-p cold
  login` (the window closes at once on stale cookies; `--browser-cookies chrome` fails while Chrome is open, the
  database locked): rename `%USERPROFILE%\.notebooklm\profiles\cold\browser_profile`, then the author logs in again.
- **Indexing a book's equations** (the Penrose pilot, chapter 18): one ask for the chapter (YAML: section, printed
  page, standard name, LaTeX written fresh, steps counted, figures by kind) found 11 of the 18 known; a second ask
  pointed at the pages with displays found the other 7 and 4 more. So two asks per chapter, then check the page
  numbers (one off in 3 of 18) against the rendered pages.
- **H-AL can be wrong** about the code (it said cymatics uses an AnalyserNode; it does not): check what it says
  against the files before acting on it.

## book-sweep: the chats against a book

Before a book goes to the author's reading (ISS-114, dev-done point 7), after H-AL's review: `make -C sherlock
book-sweep` regenerates the chat model and runs `sherlock/BookSweepQueries.lean`. For each book in `BookSweep.books`
(its topic tags and the words that mark its matter in a thread's topic) it lists the threads that touch the book and
are neither implemented nor discarded. Its acceptance test: the author's helicopter orchestra (5 Jun 2026), queued and
in no book, is found for the music book unasked. Add a book's `Spec` when its turn comes. The output names private
threads, so save it to the session folder, never to U. Triage each: taken into the book (then `python sherlock/chats.py
route STAMP THREAD implemented "path"`), its Future Work, routed (`queued "ISS-NNN"`), or declined with the reason in
the book's ISS-176 entry. Most hits are noise from the words (rock and roll for "rock"); the tags are coarse (no
Geophysics tag), so the words matter.

## book-gaps: what a book should cover and does not

Three ways to find a book's gaps, all before the author's reading (ISS-114, dev-done point 7), each finding then
judged by worth (done now, Future Work, or dropped):

1. **The chats** (`make -C sherlock book-sweep`, above): ideas the author had that no book carries.
2. **The neighbours' expectations** (the author, 12 Dec 20:3x: "pick some areas that are close-ish ... and think what
   would someone writing that book expect a more general theory to have already covered"). Take the domains near the
   book (the Fractal Thesis's other books, and the future domains in the Gateway's conclusion,
   `books/T-Theory/conclusions/conclusion-gateway.md`, "reach"); for each, name the results its author would expect a
   general response theory to explain, and check the book for them. Complex Systems, the pilot: epidemiology expected
   the epidemic threshold (a pole of the network's propagator), traffic the phantom jam, ecology hysteresis.
3. **Where the book is in OpenCyc** (the author: "where is the book in opencyc, whats beneath it"). OpenCyc is common
   sense, not science, so it lists the everyday phenomena a book should be able to speak about. Find the book's
   concepts in `bld/sherlock/cycids/readable.tsv` (`C` lines: name and ID; `E` lines: a subclass and its parent;
   `make -C sherlock cycids` makes it), list what lies beneath them, and count each in the book. Complex Systems, the
   pilot: under the crowd and hazard concepts, Stampede, Rioting, Panic, Epidemic, RumorPropagation, Avalanche, Herd
   (flocks, schools, herds); the book named none but the flock. A Lean query over Sherlock's OpenCyc data is the end
   tool (ask before building it); reading the TSV is the prototype.

## scene: a book asks the Soma Machine for a scene

Where a chapter's science would look good in the USM, say so there, in one paragraph of its own:
`{{Scene id | where | what}}` (id in kebab case; where: the machine's place, e.g. THE SWARM; what: what the visitor
should see and do). It is a requirement and its check in one (the author, 12 Dec 2026). In print it is a note, "In the
Soma Machine (where): what" (`lib/format/macros.lua`; a malformed tag fails the build). `make -C sherlock scenes`
collects every tag in books/ and paper/ (`sherlock/scenes.py` -> `bld/sherlock/lean/ScenesData.lean`) against
`registry/scenes-built.yaml` (each scene built or partial, what it has, its check) and `SceneQueries.lean` lists the
scenes wanted, partial and built, failing if a built scene answers no tag or one id asks for two scenes. When a scene
is built, add or update its entry there. Not `registry/scenes.yaml`, which holds ISS-125's narrated scenes (a place and
its spoken words); a built scene can become one of those under the same id. First tags: Complex Systems,
`flock-protocols` and `reef-school`.

A test's verdict in a room: `registry/model.yaml`'s claims are what each stop shows ("THE MODEL HERE", `shown_at`);
a claim's `tested:` lists the books' registered tests by TTLib claim id, and the app's card shows each with its
verdict as Lean computes it (`generate.py` resolves the ids from bld/usc/model.json, `make -C sherlock export` first,
and fails on an unknown one; `npm run check:settings` checks the landscape's). A tested result that changes a room's
reading goes three ways: the claim's `say` and `tested`, the room's caption (explorer.js, no typed numbers), and a
`{{Scene}}` tag in the book for what the room should show next (first: heat-or-tunnel, thin-and-wide, afterglow).

## sherlock: use Sherlock

Sherlock is USC's checker: documents' claims as affidavits, checked against OpenCyc and the Lean model. Its tools,
one table: docs/SHERLOCK.md, "Tools". Most used: `make -C sherlock aff`, `make -C sherlock ledger`,
`python sherlock/lookup.py WORD` (the Cyc class for a word), `python sherlock/usc.py gaps` and `view`,
`make -C sherlock anymap`.
`make -C sherlock ledger` is slow by design: its judge (`ledger.py judge`) runs one fresh Lean process per cited
module, each loading that module's environment (up to 5 GB), one after another. 37 modules took about three hours
(14 Dec: 4-5 min each, 8-9 for TTLib's; longer while other Lean builds run). It holds one of the two Lean slots
throughout; progress is the count of `bld/sherlock/ledger/*.json`. Start it before long work or overnight.

## aff: write, refreeze and check an affidavit

An affidavit is Lean: `<doc>.aff` beside its document (`x.md` gets `x.aff`; Dist's beside Dist's file, with
`repo "Dist"`; one with no source in `sherlock/Affidavits/<id>.aff`). The language and every check it makes:
`sherlock/Affidavits/DSL.lean`; the sample: `paper/soma/the-tensor/the-tensor.aff`; how to write one:
docs/SHERLOCK.md, "Writing an affidavit". Check them all with `make -C sherlock aff` (Git Bash; about 30 minutes
when the language changed, since every affidavit is rebuilt, else only the changed ones), or one with
`python sherlock/aff.py ID` (no reports). Errors are at the `.aff`'s own line.

- **Refreeze** after the document changed: set `frozen` to `git log -1 --format=%h -- FILE` and `blob` to
  `git rev-parse COMMIT:FILE` (in `../Dist` for Dist's), then check it: a quote the edit changed fails, at its line.
- **The records**: each `.aff` is the module `AffDocs.<id>` (bld/sherlock/aff/, written by `sherlock/aff.py`, which
  only moves files); `sherlock/report/Affidavits.lean` reads them all and writes `bld/sherlock/affidavits.md`,
  `values.md` (DIFFER: two values of a quantity not equal as rationals), `palace.json` and `bld/usc/affidavits.json`,
  which Sherlock's Python readers (usc.py, ledger.py, delta.py, cover_letter.py ...) read.
- **Symbols or keywords**: the same language (`✓ ⊢ thm [K]` is `confirmed by thm label kernelVerified`); the table is
  in `DSL.lean`. The report writes each affidavit in symbols to `bld/sherlock/aff-symbolic/<id>.aff`.
- **Formal sentences** are checked against OpenCyc's constants (`bld/sherlock/kb-index-lean.json`, from
  `make -C sherlock semtrans-check`); a constant the document invents goes in the header's `constants [...]`.
- The YAML registry (registry/affidavits.OBSOLETE) and registry.py are retired (ISS-141, 10 Dec).

- An edit to a sentence an affidavit quotes breaks it ("the quote is not in the frozen source"): change the quote in
  the `.aff` to the new words, inner double quotes escaped as `\"`, then refreeze and `python sherlock/aff.py ID`.

## anymap: count what part of Any the Soma Machine shows

`make -C sherlock anymap` (from Git Bash; about 8 minutes, the lexicon's 4 more: `lake exe lexicon` writes the words,
bld/sherlock/words.json and the app's words-shown.json). To add a scene, an ingredient or an area, edit
`sherlock/AnyMap/` (Scenes, Ingredients, Areas). A Cyc name must be NextKB's: `python sherlock/lookup.py WORD`
finds it, and the tool prints any name it does not know with the nearest it does. An area enters only with its Cyc
roots, one open textbook (licence read on the local copy) and its chapters (ISS-155).

## ask-sherlock: ask Sherlock in the app, or from a script

In the app: MOTHER, tick SHERLOCK, or `/sherlock QUESTION` (`/sherlock help`); tick LIVE too for words the app's
data does not hold (the bridge reads the full lexicon, bld/sherlock/words.json; restart the bridge after changing
bridge.py). From a script, with the dev server
running: `import('./sherlock-ask.js')`, then `askSherlock(q, { base: 'http://127.0.0.1:5299/' })` (Node, in the app
folder). A new kind of question: a rule in `RULES` in sherlock-ask.js, on data the Lean tools computed.

## lean: build and check Lean

At most two Lean processes at once (`lake build`, `lake env lean`, the ledger judge: one each); a long build with
`LEAN_NUM_THREADS=2`. Try a new theorem in a scratch file first (`lake env lean FILE`, from the package that has
its imports) before a build that takes minutes. The standard: docs/LEAN.md. The River Film's facts:
`lake build MovieFacts` from U (paper/proofs/MovieFacts.lean; ISS-156); for the app, `make -C sherlock moviefacts`.
An exe in U's root package will not link here (its dependencies need a C compiler): run a Lean `main` with
`lake env lean --run FILE.lean`, or put the exe in the sherlock package. The geological time scale:
`make -C sherlock geotime` (ISS-155). Mistakes made before:

- an anonymous constructor `⟨...⟩` needs every field, the defaulted ones too;
- a `/-- -/` doc comment before `#eval` is an error (use `--`);
- `at` is a keyword (not a field name);
- inside a namespace, a structure's name hides an inductive's constructor of the same name: write `.Phase`;
- `decide` cannot reduce ℚ arithmetic (Rat's gcd sticks in the kernel): decide a computation over data in integers
  (scale by a power of ten, as `TTLib.Books.Physics.ZoomJudge` and `Landscape` do), and prove ℚ facts with `norm_num`;
- `∀ n ∈ List.range 256, ...` by `decide` needs `set_option maxRecDepth 8000 in` before the theorem;
- A registered bar must be set against its own measurement's scatter, not the theory's precision (13 Dec: a
  spectrum over 60 s scatters ~0.085 dec, a peak from one minute up to 0.9 Hz; W8's 0.05 dec was for 180 s). Before
  registering, run the measurement on the model twice and look at the spread.
- `decide` cannot evaluate `List.mergeSort` (well-founded recursion): for a median in a judge, write a structural
  insertion sort (`ComplexSystems/BreakJudge.lean`, `isort`).
- `decide` times out at `whnf` (200000 heartbeats) on heavy but finite work (ranks over 200 rows, O(n²)):
  `decide +kernel` skips the elaborator's evaluation and lets the kernel decide (`PPE/LegitimacyJudge.lean`, L2).
- Never round-trip a file through PowerShell's `Get-Content ... | python` or `-replace`: it reads UTF-8 as cp1252 and
  writes mojibake (`∀` became `âˆ€`). Edit in Python with `encoding="utf-8"`; to repair, `t.encode("cp1252").decode("utf-8")`.
- The working model's scripts pass settings to each other through `sys.argv` (`sheet_fold_memory.py`, `cortex_export.py`,
  `modes_export.py` overwrite it on import): a script that imports them reads its own flags BEFORE those imports
  (`sheet_fold_band.py`'s `AREA`), or the flag is silently lost.
- An idle `lean --server` with no tab open (VS Code's Lean extension keeps it after a `.lean` file is closed; its
  parents are `lake serve -- <folder>`) counts against the two-Lean rule, and with no tab the author cannot stop it
  from the editor. Find it: `Get-CimInstance Win32_Process -Filter "Name='lean.exe'"` (the command line says
  `--server`); stop it and its two `lake serve` parents by `Stop-Process -Id` (14 Dec: PID 21888, from 20:25 the day
  before, `sherlock`).
- A `class Recorded` field may not be named `rec` (Lean generates `Recorded.rec`, the recursor: "constant has already
  been declared"); call it `values` (`ClinicalPsychology/EsmCaptureJudge.lean`). Build before committing: a chained
  `make lean-seq ...; git commit` commits even when the build fails.
- Aesop rule sets (TTLib's `Shapes`, `Core/ShapesRules.lean`): declare the set in a module of its own and tag rules
  in importing modules. Norm rules are committed (no backtracking): a norm `apply` or `unfold` that fires on the
  wrong goal sinks the search (unfolding `Monotone` blocked `StrictMono.monotone`). Keep a definition folded and give
  unsafe intro rules instead; give forward rules a negative norm penalty when simp would rewrite their hypotheses
  first (`1 / 2` becomes `2⁻¹`); register a structure's positivity fields (`Game.ha`) as safe apply rules.
- Writing LaTeX into a book from Python: use raw strings (`r\"\"\"...\"\"\"`). In a plain string `\t`, `\b`, `\f`, `\r`
  and `\n` are escapes: `\tfrac` and `\top` became a tab (14 Dec, Neuroscience); check `"\t" not in t` before writing.
- Certified numerics (14 Dec; `Theories/CertifiedSoftmax`, `LimbicGain`, `BoxChain`): plain `decide` gets stuck on
  rational division, use `decide +kernel`. The kernel cannot run well-founded recursion usefully (`Nat.find` in an
  argument reduction never finished): use fixed parameters with a checked range (`|q| ≤ 16`). Never decide a long run
  as one computation: a box whose ends are functions of the previous box makes every read replay the history (123
  steps: 8.5 GB after 15 minutes). Prove an invariant box (one step, then induction) or write a certificate chain: a
  script writes the intermediate boxes as numbers, the kernel checks each step locally (`BoxChain.chainCheck`), one
  induction (`chain_sound`) carries the real model. Split long chains into theorems of a few links: memory accumulates
  within a declaration; time is roughly linear up to 48 links either way (CC1-CC3, registered, 14 Dec). Time Lean
  only with no other Lean process running (timings under load misled once). Check `#print axioms` (propext, Classical.choice, Quot.sound).
- Generated Lean data: integers, not fractions (each `a/b` literal costs an instance search; 6,400 of them timed
  out), over a fixed denominator divided once in Lean; lists in chunks of about 50 with `set_option maxHeartbeats
  2000000 in`, joined by `++`. A file without imports has no `ℚ` or `ℤ`: with autoImplicit `ℤ` silently becomes a type
  variable ("failed to synthesize OfNat"); write `Int`.
- A run-length test on a Likert item against Gaussian surrogates is unfair: ties at the median break runs. Round the
  surrogates to the scale's steps (`clinical-psychology/esm_capture.py`, WC3).
- a module edited but not rebuilt is read stale by `lake env lean` on its importers: `lake build` the edited module
  first (the ledger printed old claim texts until it was);
- a registered verdict on published or recorded numbers: `opaque` observations, a `class Published`/`Recorded` saying
  they are the record, claims `∀ [Published], ...` (`SkyJudge`, `QuantumJudge`); the ledger reads them as
  "kernel-verified in context", which an `empirical-result` label agrees with.

## ttlib: an equation in TTLib, cited by id

TTLib (ISS-141) is the library: Lean defines, the documents cite. An equation is an `Equation` in a family file
under `TTLib/Equations/` (its LaTeX, its symbols with their meanings, its default prose, its sources, its cases, the
Lean that holds it), listed in `TTLib/Equations.lean`'s `catalogue`. `make ttlib` builds it and writes the library's
published data, `TTLib/data/equations.json` (commit it; `make ttlib-check` fails when it is stale). A paper, book or
registry YAML cites it: `{{Eq id}}` alone in its paragraph is the display with its "where ..." text; parameters
`case=`, `where="..."` (the document's own text; `where=none` drops it), `tag=`, `punct=","`, `label=eq:...` (a
pandoc-crossref label, so `@eq:...` still refers to it; not with `tag=`); inside a sentence or a
table cell it is the equation inline; in YAML `equation: '{{Eq id}}'`. `python sherlock/equations.py ttlib`: the
copies written out that should cite, the own texts against the symbols, and the census of the equations shared by
two or more files (bld/sherlock/equations-census.md). Notation: vectors bold (`\mathbf{e}`), matrices and scalars
plain; a symbol's meaning has no comma (a `#guard`). TTLib is closed: `lake env lean TTLib/Tools/Closure.lean` lists its
imports from outside it.
Where each id is cited: `make -C sherlock ttlib-index` (sherlock/report/TTLibIndex.lean) reads every document,
fails on an id TTLib does not have, and writes bld/usc/ttlib-index.json (each id: the documents, lines, a displayed
equation's link target `eq-<id>`, the built HTML and PDF), which the app's "?" and the Library read (ISS-168).
A macro is expanded wherever it stands, inside a code span too (`` `{{When day}}` `` fails the build: "no event
`day`"). To write about a macro in a document, name it without the double braces ("`When` and an event, between
double braces"); there is no escape.

The same for a count and a date: `{{Val levels | form=word}}` ("twenty-one"; `TTLib/Concepts/Scale.lean`) and
`{{When sherlock-built}}` ("October 2026"; `form=day` "11 October 2026", `form=year`): an event of the programme's
history, in `TTLib/History/Events.lean` with its evidence (a commit; Lean checks, as it reads the file, that the
commit exists and carries the date). A document never retypes a count or a dated event; to add one, add it there and
run `make ttlib`. The dimensions: `{{Val dimensions}}` (the eleven, 4 + 3 + 1 + 3) and `{{Val m-theory-dimensions}}`
(M-theory's): equal numbers, two facts; a sentence about M-theory cites M-theory's. The Gateway's doors: `{{Doors}}`,
alone in its paragraph (TTLib/Books/Doors.lean: each domain book's reader, question and equation or tagline, from its
sheet). The layout of the library and what goes where: TTLib/README.md; the rules: docs/LEAN.md.

## app: run and test the Soma Machine

The splash is what [T]-Theory is, from TTLib (TTLib/Programme.lean: headline, statement, key claims; their states
from bld/usc/model.json): after changing it, `make ttlib`, `make -C sherlock export`, `make operator-generate`, then
`npm run check:splash` (the title, the six paragraphs, the source; a screenshot in bld/splash/).

The guide: docs/USM.md. Dev server: `npm run start` in the app folder (or `npx vite --host 127.0.0.1 --port 5299
--strictPort` beside the author's). Tests are Playwright scripts, `npm run check:*`; launch Chromium with
`--use-angle=d3d11` or WebGL views draw nothing. On a first visit the splash screen covers the page: click by
`element.click()` in `page.evaluate`, not `page.click`. A new page: load pagenav.js (the strip: the way back), add it to pages.js (THE MAP), then
`make -C sherlock sitemap` proves it reachable and not a dead end.

Moving in the app (ISS-157): a page opens as a window inside it (page-windows.js), a place's link is a hash move,
a window role (`?screen=`) its own window; every way back from a page is home.js `backToMachine()`; a panel has
_ ▢ ⇗ × (panels.js; ⇗ opens `index.html?solo=<ids>`, and the other windows leave those panels out while it lives).
The cockpit (ISS-158): ship.html?view=cockpit is cockpit3d.js (the HUD on the glass as SVG, the tablet a mesh; round:
the canopy and the desk all the way round, drag to look); the EFB is efb.html, talking to the cockpit over BroadcastChannel 'soma-cockpit';
the route is tour.js's `soma-route` everywhere. Its taskbar's settings are kept in localStorage (`soma-cockpit-view`
COCKPIT/FOLLOW/FRONT, `-hud`, `-jump` ZOOM/SHIELD, `-look`, `-pose`); 3D is the app's own stereo setting
(`soma-stereo` off/half/full, or `?stereo=`; stereo-depth.js `renderStereo` for any view that is not the explorer's;
the engine room's DEPTH multiplies every view's separation). Outside the canopy at a floor is that floor's generator
(worlds.js, the registry: a new generator is one line there and one preset on a floor in sherlock/Generators.lean;
a generator exports PRESETS, create...World(preset) and holo(preset), the NOW dome's lines; bio-look.js tones it NEON or WARM;
`make -C sherlock generators` checks the table and writes public/model/generators.json); elsewhere the stars and the
target world. ▶ flies the route as a tour (cruise, an ILS approach to a televator, the jump): a waypoint may carry
`cruise` (s), `speed`, `approach` and `chamber` (an explorer stage's name, drawn outside the canopy, or
`voyage:from>to`); route-default.js `ROUTES`, `?route=grand|magic`; `?tourspeed=N` flies it N times faster (the check uses 40). Every `check:*` loads scripts/check-defaults.mjs first (pages wait up to 120 s to navigate; CHECK_NAV_TIMEOUT to
change it). In a check the cockpit runs on SwiftShader at a few frames a second: wait for a state with
`waitForFunction`, never a fixed delay, and ease by time, not by frame. Actions wait up to 90 s (the same preload).
Run checks one at a time: side by side (one SwiftShader each) they race and time out; the 31 in a row take about 4 h.
On the laptop's NVIDIA card instead: `CHECK_GPU=nvidia npm run check:settings` (PowerShell: `$env:CHECK_GPU='nvidia'`);
check-defaults.mjs swaps SwiftShader for `--use-angle=d3d11 --force_high_performance_gpu` (without the last flag ANGLE
takes the Intel Iris Xe). Heavy views halve (check:settings 187 s against 367 s, 7 Dec); light ones gain nothing.
SwiftShader stays the baseline, the same on every machine: a check must pass there.
The ship's `window.ship.cockpit.cockpit3d` shows only the fields its getter in ship.js lists, from cockpit3d.js's
returned getters: add a new readout to both (and keep a `//` comment off a line that goes on). Speed on the author's
4K Iris Xe is draw calls first (`cockpit3d.drawn`: merge strokes into one LineSegments) and pixels second
(`cockpit3d.pixels`; stereo-depth.js `cappedRatio`). A new page link needs nothing special: a plain `<a href="./x.html">` is handled. pages.js has five sections and
THE SCALE (the 21 floors, `scaleLink`).
The main app's state is in the address's hash (`/#thinkers=hall`, `#voyage=brain&cave=1`), not its query; the other
pages read the query (`library.html?open=P3`). To link a panel to a book or paper, use library-link.js
`libraryHref(id, {at: 'a word'})`: the library opens the HTML edition and marks the first place the word is said. A
book's edition is built under its domain's name (`bld/books/book-consciousness.html` is book-philosophy;
defaults/fractal-manifest.yaml maps them by title); `make -C books/T-Theory html-all`, `make -C paper html` (12 min).
The microphone and MIDI in a check: Chromium's `--use-fake-ui-for-media-stream --use-fake-device-for-media-stream`
and the `microphone` permission give a test tone (about 400 Hz; check:cymatics); MIDI is denied headless, so test its
pure function (beat.js `midiBeat`, in check:explorer). A filter is one more branch of fx.js's shader, appended to
`FX_MODES` (the index is the mode): the explorer, the simulator and the overlay on every page take it from there.

## usm: the USM's model (ISS-160)

What the Soma Machine shows is a model, not a list in the app: registry/usm.yaml (the places by code, their `views`,
the doors, the vessel's rooms, the journeys), with registry/levels (the master: each level's two-letter `code`) and
registry/models (a level a model includes has its view and the televator). `make -C sherlock usm`: sherlock/usm.py
translates it and the app's own lists (stops, voyage places, presets, chambers, roles, pages, worlds); UsmModel.lean
decides THE RULES (codes, levels, doors, every view opens, ONE MODEL: everything the app has is held; the minimum and
the journeys' findings pinned) and prints the coverage against 20 places a level; `lake exe usm` writes usm.json
(copied to the app's public/model). A new page, stop or place: add it to registry/usm.yaml, or the build fails
(`one_model`). The architecture and the rules: docs/drafts/ISS-160-usm-architecture.md.

## reading: read a set of papers against the books

A set (a journal issue, a reading list) goes in `registry/reading-sets/SET.yaml`: one row a paper, its DOI and `key`
(its entry in paper/bibliography.bib), who, its main claim (a paraphrase of the abstract), a verdict (adds, partly,
silent, conflicts) and, unless silent, an `anchor`: a book file and a quote of the books' own words. The papers stay
private in `Me/reading/SET/` (`python Me/reading/fetch.py`: Crossref, Unpaywall, Europe PMC; what it cannot get, the
author downloads by hand; papers.yaml records each one's source and licence). `make -C sherlock reading`:
sherlock/reading.py copies the rows, finds each quote's line, and takes the issue's own DOI list from Me; Reading.lean
decides (every paper read once, every anchor standing, the counts pinned). Judge from the abstracts and the books
yourself: H-AL's readings count resemblances as mechanisms and invent conflicts. In a document: `{{ReadingSet FILE}}`
prints the table, `{{AddSection FILE#id}}` quotes a book's chapter or a fenced div (lib/format/include.lua, the first filter); a one-off
note built that way: Me/reading/rstb-378-1870/share (`make`, Git Bash). ISS-161.

**OpenCyc by ID.** `make -C sherlock cycids`: sherlock/cycids.py copies the 2012-05-10 release's two OWL files (the
permanent IDs and the readable names, private in U.Ops/opencyc/raw) into bld/sherlock/cycids/*.tsv; `lake exe cycids`
(Tools/CycIds.lean) decides at run time that the names are a renaming of the IDs and the subClassOf links one set
(bld/sherlock/cycids.md; exit 1 if not); CycIdsQueries.lean pins the thought concepts' IDs and links (ISS-162). Too
large for Lean terms (116,822 classes), so read at run time; a link to owl:Thing or xsd:* is the same URI in both.

## sweep: press every button of every view

`npm run check:buttons`, on a frozen build so a file save does not reload the page: `npx vite build --outDir
../../../../bld/sweep-dist`, `npx vite preview --outDir ../../../../bld/sweep-dist --port 5310`, then
`BASE=http://127.0.0.1:5310 npm run check:buttons` (about 1.5 minutes a view); a few views only: name them after
`--` (`npm run check:buttons -- human brain/hall`). Out: bld/app-audit/buttons.md and a photo per view. ISS-154.

## bridge: run MOTHER's bridge, and its SHELL

`apps/instrument/mother/run_bridge.ps1` (port 8765). Restart it after editing bridge.py. `/health` lists the SHELL
profiles (`shell_profiles()` in bridge.py: Git Bash, Neovim, the side view, Python). Its read-only routes for the app:
`/sherlock/words?w=...` (ASK SHERLOCK LIVE, the full lexicon), `/chats/thread?chat=STAMP&thread=ID` (a thread's prompts
and their lines in the chat file, from Me: local origins only, a personal thread never), `/keys/layout` (the decks).
Test a route with an `Origin: http://127.0.0.1:5299` header: without one it answers 403.

## nvim: check the Neovim plugin, and open prose beside its Lean

The plugin is `apps/nvim` (`:help usc`, docs/NEOVIM.md). Its checks, from U: `nvim --headless --clean -l
apps/nvim/tests/<name>_check.lua` (home, layout, side, ...). `:UscSide [lean file]` opens a document beside its
Lean facts, linked by the Lean's `-- source:` line and `-- prose: "words"` anchors (ISS-156).

## worlds: export THE WORLDS to SpaceEngine

`npm run spaceengine` (scripts/se-catalog.py) writes registry/worlds.yaml's made-up stars and planets as SpaceEngine
catalogues in `bld/spaceengine/addons/`; the author copies that folder over SpaceEngine's `addons/` and restarts it
(F3 and a name, T-2, D-7). What is exported and what is guessed: the script's opening comment. ISS-148.

## data: bring outside data in (a chart, a lexicon, a score)

A translator script (Python) turns the data into Lean terms in `bld/`; a Lean module checks them; a Lean exe (or
`lake env lean --run`) writes the app's JSON from the checked data. Check the data against itself and pin what fails
by name rather than fixing it quietly: the ICS chart had two slips (GeoTimeQueries `published_slips`), the River
Film's copies a strict condition the prose does not have (ScoreChecks `conditions_hold_but_one`). Keep the licence
on the generated file (CC BY 4.0 for NextKB and the ICS chart). A score that is an estimate stays marked unattested.

Dryad (datadryad.org) needs a login and has a bot check (Anubis) on its download links. The author logs in with ORCID
in a shared browser tab (the "Choose a partner" page that follows is for depositing; skip it). A fetch or a click from
Playwright does not give the file, but `page.goto('https://datadryad.org/downloads/file_stream/<id>')` passes the check
and redirects to a signed S3 link, valid a day, shown in the page's failed requests. `curl.exe -L -o <file> "<link>"`
then downloads it into `bld/data/<name>/`; never commit the link. Check the size against the page's. Before any result,
check the group key: a dataset's "group" column may be a matching group (Herrmann et al.'s `mgroupid`) and a session may
be split across two ids.

## files: write files safely on Windows

Write text with LF endings: Python `open(..., "w", encoding="utf-8", newline="\n")` (a PowerShell here-string piped
to `python -`). Compute the new text before opening the file: a write that fails after opening leaves it empty
(restore with `git checkout -- FILE`). A Make target with the name of a folder is skipped on Windows (paths ignore
case: `anymap` and `AnyMap/`): declare it `.PHONY`.

## typed-counts: find a count typed where TTLib should be cited

`make -C sherlock typed-counts` (ISS-141 box 17): `sherlock/typed_counts.py` finds every number written before what the
model counts (levels, steps, decades, papers, modes ...), skipping macros, code and math; `sherlock/report/
TypedCounts.lean` decides each against TTLib (bld/sherlock/typed-counts.txt). A total that disagrees is an error; one
that agrees is a warning (cite `{{Val id}}`, `{{Level id}}`); a count in a dated sentence is that time's (history, so
date it); another quantity goes in the file's `accepted` list with its reason. Moriarty's `count-typed` fault is its
test. A level's position or name: `{{Level id}}`, `{{Level id | form=name}}` (TTLib/Concepts/Levels.lean).

## cheatsheet: write a domain cheat sheet (four pages)

A domain book's cheat sheet (ISS-169) is `books/T-Theory/<domain>/booklet-<domain>.md`, whose `{{BookletBody
booklet-<domain>-body.md}}` brings in the body written from that book (the Gateway's keeps the shared body). The
header, the why, the FIELD NOTES and Sherlock's HUD come from TTLib (`TTLib/Books/Series.lean`, books.json) and the
book's affidavit (bld/usc/hud.json); the body is the book's own: a claim panel (`::: claim-panel` with `::: proved`,
what is checked, and `::: numerical-hits`, what would break it), section I the field equation (`{{Eq
master-helmholtz}}`) and the way back to the Gateway's, section II the book's G-ID and its equation (`{{Eq id}}`),
then the book's argument, cases, tests, papers and labelled claims, every count, date or level cited (`{{Val}}`,
`{{When}}`, `{{Level}}`, `{{Book <folder> | form=placement}}`), nothing the book does not say. Lists, not tables
(longtable fails in the two columns); no Greek inside backticks (the mono font has none). About 12 to 13.5 KB fills
exactly four pages with the notes and HUD at the foot of page 4: build to /tmp (`pandoc <domain>/booklet-<domain>.md
--defaults=defaults/booklet-pdf.yaml --output=/tmp/x.pdf` in books/T-Theory), render pages 3 and 4 (`pdftoppm -r 40
-f 3 -l 4`) and look; notes split across pages 3 and 4 means too little, page 4 holding only the notes too much.
`make -C books/T-Theory booklets` builds all fifteen.

## book-changed: what a changed book makes stale

Make rebuilds a book's PDF when any book or paper source, the bibliography, TTLib's data (TTLib/data/*.json) or the
model's export (bld/usc/model.json) is newer; its cheat sheet when its booklet, its body, TTLib's data or the HUD
(bld/usc/hud.json) is. Make cannot see three things a book's edit stales, so after one, in this order:

1. **The affidavit:** re-freeze `book-<domain>.aff` (section aff) and check it, `python sherlock/aff.py ID`.
2. **The HUD:** `make -C sherlock aff` rewrites hud.json; until then the cheat sheet (and the book, which embeds it)
   stops with "hud.json is older than" (the `hud-fresh` guard).
3. **The cheat sheet's words:** its body and its sheet in `TTLib/Books/Series.lean` (the FIELD NOTES) are written
   from the book; a changed claim, result or paper list must be carried there by hand (`make ttlib`, `make generate`,
   `make ttlib-check` after Series.lean).

Then `make -C sherlock export` if the book's Lean model changed (its ledger against the model), `make -C sherlock
ttlib-index`, and `make -C books/T-Theory book-<domain>`. A bare paper id (P1, P12) in a book's prose is printed as
that paper's citation: name a book's own predictions or steps otherwise.

## media: the marks, stickers, labels and codes (TTLib.Media, one place)

Everything [T]-Theory puts into the world as a sign is in `TTLib/Media.lean`: the marks (`[T]` in papers and on the
round sticker, `[T]-Theory` in books, on the web and on labels), every asset with the address it must carry and its
status (`printed`: out in the world, its address must keep working), the dated story, the printed texts. After a
change: `make ttlib` (media.json), `make -C lib/images/sticker` (the drawings, from the author's originals: never redraw
the mark), `make -C sherlock media` (every code decoded, Lean decides; all on one sheet, `bld/sherlock/media.png`).
In running text the build sets the symbol in the mark's face (IBM Plex Serif Medium; lib/format/ttlib.lua, from
media.json; headings, code and maths plain): write `[T]-Theory` as it is, never a macro.

## penrose-lean: which of Penrose's equations the libraries hold (TTLib.Penrose.InLean)

Each baseline equation (`TTLib.Penrose.all`, the catalogue registry/catalogues/penrose-road-to-reality.yaml) has a row in
`TTLib/Penrose/InLean.lean`: `proved` (our statement, proved there by the library theorem it names; Lean checks the
proof uses it), `held` (the library's declaration, with what it states), `ours` (our Lean, in no library: what could
go upstream; TTLib/Penrose/Ours.lean), `stated` (our typed definition, no theorem yet) or `missing` (with why). Every name is written with double backticks (a wrong name does not compile) and
nothing named may rest on `sorryAx`. To grade a row: find the declaration in `.lake/packages/mathlib` or `physlib`
(Physlib is a module-system package: a theorem outside its file's `public section` is private, so cite the public one
it rests on), then `make ttlib` (it builds the module and writes TTLib/data/penrose-lean.json). The module imports
Physlib, so TTLib's root does not import it (OSforGFF's `SpaceTime` clashes). A theorem's body is read with
`value? (allowOpaque := true)` (plain `value?` returns none for theorems in Lean 4.33).

## publishing: change a DOI, a status or a file (Dist/publishing.yaml)

Dist/PAPERS.yaml is generated, edited by nobody (ISS-141 box 9): what each paper and book is comes from TTLib
(`TTLib/Papers/Registry.lean`, `TTLib/Books/Series.lean`), how it is published from `Dist/publishing.yaml`, the file
to edit (DOI, status, notes, files, make fields, Lulu, NotebookLM, collections, datasets). After editing it (or after
`bin/zenodo-publish fill-dois`, which writes the reserved DOIs there), `make generate` writes PAPERS.yaml
(paper/scripts/papers_view.py), then lib/mk/dist.mk and the mirror registry/papers.yaml; `make ttlib-check` fails if
the view is stale or disagrees with TTLib. A paper's title or level is changed in TTLib, never in Dist.

## help: a panel's "?" and its entry

Help is data (ISS-168): `registry/help.yaml`, one entry per panel (its id as registered in panels.js): `what` (what the
panel is for), optional `keys` (a CSS selector and its words, for a control whose hover text is missing or thin),
`cites` (TTLib ids as the documents cite them, `Eq id`, `Val id`, `Level id`: the documents that cite them become READ
links at their anchors) and `ask` (MOTHER's question). `make operator-generate` writes `public/model/help.json`
(it needs `make -C sherlock ttlib-index` first). In the app: a panel's "?" (help.js) numbers the controls it shows; a
control's words are its key, else its own hover text (`data-help`, `title`, `aria-label`), else its label's or group's;
a label of three words or more explains itself. MOTHER: `/help <panel>`. A control whose words come from other data
gets them from there (the [T]-Elevator's moves: registry/televator.yaml `say`), never typed twice.

## usm-bridge: what the app shows, checked in Lean

`make -C sherlock usm-bridge` (ISS-168; the author, 11 Dec: "the app can 'ask' Lean ... compile time only"): `npm run
bridge` opens the app as a reader would (each USF MODEL by its address, `#model=<id>`; never by setting a select by
hand) and writes what it shows to bld/usm/app.json; `sherlock/report/USMBridge.lean` decides it against TTLib. It fails
when an elevator shows a floor TTLib does not know, the dial's levels out of the dial's order, the universal model's
elevator not the dial, a panel without its help entry, or a control its "?" cannot explain; it prints findings (the
Atlas's levels missing from atlas-31, a level off the dial below a larger one, a panel with no control showing). Length
is not the floors' rule: the dial puts the compact object after the stellar level. To check something new the app
shows: add it to bridge.mjs's JSON and decide it in USMBridge.lean.

## axioms: what the programme assumes, from Lean (ISS-179)

Lean decides what is an axiom and what rests on it; nothing else does. `lake env lean TTLib/Tools/Axioms.lean` (on
demand: one Lean process, about two minutes) walks every TTLib declaration's axioms (`collectAxioms`'s walk, memoised)
and prints K1 (no `sorryAx`) and K2 (nothing beyond Lean's three outside Experiments). It also writes
`bld/sherlock/field-axioms.json`: every axiom of `paper/FieldAxioms.lean` as Lean has it (statement, doc comment,
line) and the TTLib declarations resting on it. `make -C sherlock axioms` runs it, then `sherlock/axioms.py` lays the
registry out with the towers export's `paper/proofs` axioms (`make -C sherlock towers`, Lean) as docs/AXIOMS.md;
the Python only moves data. A book cites the Lean (`FieldAxioms.lean`, the census), not the generated page. Until
13 Dec a regular expression found FieldAxioms' axioms and missed the two `@[instance]` ones.

## labels: the evidence labels, once (TTLib.labels)

The seven labels and their meanings are `TTLib.labels` in `TTLib/Core/Labels.lean`, beside the rules `#labels` uses
to set a document's label against the model's state. docs/agent/THEORY-STATUS.md explains their use and points
there; a document that defines a label in prose should cite it instead (ISS-179 lists the copies left).

