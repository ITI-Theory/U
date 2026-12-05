# Current Work

Where the work is now and what comes next: one screen, rewritten (never
appended) at the end of each session (`HAL copilot wrapup`). Older states are
in git history and in `CURRENT-2026-10-01-to-06.md.OBSOLETE`; open items live
in [ISSUES.md](../../ISSUES.md); how we work is in [README.md](../../README.md);
the other working documents are listed in [docs/agent/README.md](README.md).

## Now (5 Dec 2026, overnight: the cockpit at 4K, the Lean ports, every app check swept)

- **The author's evening on the cockpit (4 Dec).** "Black, unusable" had two causes, both fixed: main.js read
  `nativeFov` before its declaration when a stored 3D setting was applied at start; and the cockpit made about 5,800
  draw calls a frame (one Line per hologram stroke), 2–4 fps at his 3840×2400 on the Intel Iris Xe. The holograms are
  now merged LineSegments (80–160 calls) and the pixels capped and adaptive (stereo-depth.js `cappedRatio`,
  `adaptiveQuality`): about 35 fps. Both tours "look awesome"; 3D on his Dangbei projector left for later (its steps in
  ISS-158).
- **Lean ports (ISS-155).** Tools/Semtrans.lean (`lake exe semtrans`) and Tools/KbIndex.lean (`lake exe kbindex`)
  give exactly what semtrans.py and build_kb did; semtrans.py now takes both from Lean; `make -C sherlock
  semtrans-check` compares. ISS-157: the site map's fit checked in Lean (SiteMapQueries.lean), its strays and
  uncounted pages pinned for the author's decision.
- **The release check (ISS-138):** only the promotion step fails (10, 12a: `make dist`, the author's).
- **All 31 app checks swept, one after the other (ISS-138's box).** Real faults fixed: the tiles over the bar, MOTHER's
  bridge's 220 s import (voices now lazy), the board's thought text (the check faked an old route), the 3D cockpit's
  lost RADAR (now a scope low on the right, ISS-146), the cockpit's route readouts. Fixed waits replaced by waits for
  the state in seven checks. Run checks one at a time: side by side they race.
- **The phone remote (ISS-150):** `index.html?screen=remote`, the [T]-Elevator alone on a phone, driving the big
  screen (the relay for a real phone); check:televator step 8.
- **A fifth generator, TUBES (ISS-159):** a tree of tubes by Murray's law, the flow conserved at every fork: THE
  ARTERIES and THE MANTLE PLUMES on the generators' page (filaments.html), not yet outside the canopy (the author's
  call). The vocabulary's checks are Lean's too (`lake exe vocabcheck`, ISS-155).
- **Waiting for the author:** ISS-160's review (the USM architecture draft), ISS-157's strays, 3D on the projector,
  the tours' pacing (ISS-158's UAT boxes), `make dist`, and whether TUBES goes outside the canopy (ISS-159).

## Before (4 Dec 2026, overnight: the cockpit flies; the biological world's generators; the USM's architecture drafted)

- **3 Dec evening to 4 Dec: the 3D cockpit (ISS-158), ship.html?view=cockpit.** Round (a 360° canopy and ring desk,
  drag to look), standing by default; the HUD on the glass (THE FLOORS, Φ, Garmin's compass, rates, WPT), on/off; VIEW
  COCKPIT / FOLLOW / FRONT; the JUMP between floors (ZOOM, or SHIELD: a hex force field closes, the scene changes, it
  opens); the micro zoom (the wheel); 3D side by side for the projector (the app's stereo setting); the EFB (efb.html).
  ▶ flies a route with movement: a cruise at each floor, a 20 s ILS approach to a televator at the end of its landing
  strip, the jump through its gate. Two EXPEDITIONS (route-default.js): 01 THE GRAND TOUR, the cosmic web down nine
  floors to the cytoplasm, every generated world on the way; 02 THE MAGICAL TRIP, inside the brain to inside the lungs
  through the explorer's neon chambers (doorways and a gold light tunnel between them, a televator into the blood, the
  voyage to the alveoli). Departure through an airlock (after Human Universe, Madrid 2026).
- **The biological world (ISS-159): generators, not scenes.** Four rules, each at two ends of the zoom, the table in
  Lean (sherlock/Generators.lean, `make -C sherlock generators`): FILAMENTS (the cell ↔ the cosmic web), BRANCHING (the
  neurons ↔ a delta; by the brain's measured criticality, Ansell and Kovács 2024, and Rall's law; avalanches at
  σ = 2Φ), FOAM (trabecular bone ↔ the cosmic voids, raymarched), CLOUD (the cytoplasm ↔ a nebula). Each measures
  itself (d_f, porosity, fill). worlds.js the registry; filaments.html shows all eight; outside the canopy at their
  floors; the NOW dome holds the floor's rule in small; THE SLICE cuts the foam into a mountain range. THE LOOK, NEON or WARM (bio-look.js; SETTINGS › LOOK, the EFB,
  the page). The paper cited in paper/bibliography.bib and THEORY-STATUS.md's "Outside Evidence".
- **ISS-160, the USM's architecture as a model: a draft for the author** (docs/drafts/ISS-160-usm-architecture.md).
  The six hand-kept lists of what the app is, typed in Lean (floors, the places of a floor, ways, routes), the app an
  interpreter of usm.json. Waiting for his review; its three questions in the issue.
- **Checks.** check:ship 75 cases (the views, the jump, the shield, 3D, the micro zoom, both expeditions flown to their
  ends, the look); sitemap 60 proved. Known: on a busy machine every check's first load of index.html can pass 30 s
  (vite transforming main.js cold); check:settings, check:voyage and check:console timed out so, with or without the
  night's changes (tested). Fixed for all: scripts/check-defaults.mjs (every check's pages wait up to 120 s to load,
  `node --import` in package.json) and vite's `server.warmup` (main.js, ship.js, explorer.js, cockpit3d.js transformed
  as the server starts); settings, voyage, console and ship then PASS. Still timing-sensitive under load: a few of
  check:settings' cases with fixed waits (DOCK RAIL, HUD BAR, now waited for): a rerun passes.

## Before (3 Dec 2026, night: the Any map in Lean, ASK SHERLOCK, the simulator; 2 Dec: the look, the map, the sweep)

- **1–2 Dec, the author's UAT through the night (ISS-149, ISS-150).** THE MAP (pages.js), the window manager (TILE/MAX, THE
  BAR, MOTHER attached, the pager's five desks with USC's own), the voyage (YOU, the walls, THROUGH, TUNNEL). The look
  kept (05:1x): VIOLET, polished silver buttons, one soft gold accent everywhere, violet frames (theme.js); NEON only by
  `?look=neon`. The Engine Room back on the map (MACHINE).
- **New issues:** ISS-151 the crossroads (spec docs/drafts/ISS-151-crossroads.md, waiting for the author's review),
  ISS-152 the library (the HTML editions in the app), ISS-153 the rooms (ROOMS ▾: library, nightclub, observatory).
- **ISS-154, the sweep.** H-AL's scope of the views (Me/notebooklm/hal-answers/hal-views-2026-12-02.md; HAL-UAT's conversation restarted, it
  had passed 50 MB). `npm run check:buttons` (on a frozen build, BASE=...): 67 views, 987 buttons, none dead, none
  covered after the fixes. Open: LIMBIC ▸'s hang, H-AL's unbuilt items. SETTINGS › START AT (11D by default).
- **3 Dec: ISS-155, the Any map, in Lean** (`make -C sherlock anymap`; sherlock/AnyMap, Tools/AnyMap.lean,
  AnyMapQueries). Any bounded by OpenCyc (NextKB): 45,198 located classes, 135,594 possible scenes; the machine shows 73.
  The higher levels, WHAT NEXT, the simulator's ingredients and recipes, THE AREAS (15 books + life, roots, authorities,
  Biology 2e and Physical Geology chapters). The tool rule (stored): prototype anywhere, the end tool is Lean.
  App: ASK SHERLOCK in MOTHER (sherlock-ask.js, no model), THE SIMULATOR (sim.html), THE FILTERS (fx.js: neon,
  Kandinsky, kaleidoscope, CRT, VHS, thermal, trails). H-AL on music and the simulator: Me/notebooklm/hal-answers/hal-music-reality-2026-12-03.md.
  The end goal (the author's): the USM as a proved site map, missing pages greyed.
- **3 Dec, 06:19 on: the author's six-hour sprint ("as many of the open points as possible").** Know-how written down
  (docs/agent/HOWTO.md, read at the start). ROOMS ▾ and the themed rooms (nightclub, observatory, library); THE BEAT
  (beat.js) and the nightclub's filters; the mind chamber's NEUROTYPE and its heart; Menger crystals in the neon cave;
  THE STARGATE (the score's sixth setting); the murmuration's birds; the bar in groups. In Lean: the words of Any
  (Tools/Lexicon.lean; ASK SHERLOCK reads words, LIVE through the bridge), the geological time scale (the ICS chart,
  two slips in the published data pinned), the site map (every page reachable, no dead end), the books against the
  visuals (ThinkersQueries), every score against itself (ScoreChecks). The graph's thread card (what was said, where
  in the chat), the USC screen's links, THE LIBRARY (every book and paper, read here), the chart table's open
  textbooks, the observatory's eyepiece. Each in ISSUES.md with its date; decisions for the author marked there.
- **3 Dec, later: the chapters and the River Film's facts.** Astronomy 2e, Psychology 2e and Introduction to Philosophy
  chapters in AnyMap.Areas; a chapter also covered by a scene (`shownBy`, checked by the kernel). The filters over every
  view (fx-overlay.js). ISS-156: paper/proofs/MovieFacts.lean (`lake build MovieFacts`), the River Film as typed facts
  and symbol triples, checked against the prose and its copies (drift pinned: the author decides later). `:UscSide`
  (`<leader>us`, SHELL profile "side"): the prose left, the Lean right, linked by `-- prose:` anchors.
- **3 Dec, the sprint's last hours: three issues closed.** ISS-152 (the library linked from every panel at the place:
  library-link.js; the books' editions found by domain, the philosophy edition built, the papers' figures shown),
  ISS-153 (the rooms: FILM and LASERS, THE BEAT from MIDI) and ISS-154 (LIMBIC ▸ on the deck; the PLACES ▾ map kept
  inside a narrow tile and scrolled). Cymatics LISTENs (the microphone drives the plate). The ICS slips were already
  reported upstream (i-c-stratigraphy/chart#109, #110, #111): nothing to send.

## Before (30 Nov 2026, night: the vessel, the body map, meta-Sherlock; the ISS-130 sprint before it)

- **30 Nov evening: one chat imported properly, its UAT, and the thoughts drawn.** The neovim-rice chat is the worked
  example of importing one chat at a time (the steps: docs/SHERLOCK.md and Me's README; ISS-144 has its five open
  threads). Its UAT gave GRAPH three new views (`graph.html?chat=STAMP`, `?view=network`, `?view=brain` with
  `&split=1`: the thoughts in Yeo's seven networks, the hippocampus and the cerebellum, then the hemispheres, then 18
  parts; registry/thought-regions.yaml is the author's to correct), THE THOUGHTS IN THE BRAIN (thoughts.html: every
  thread a light in the real BodyParts3D brain), Cytoscape Desktop (`npm run cytoscape`; it needs a full Java 17 JDK)
  and a chat marked up by its threads (`make -C sherlock chat-markup CHAT=STAMP`, private). START is a setting
  (ISS-145 phase 5; THE WORLDS by default). The parser now reads the AI Exporter's layout. What the AI knows at the
  start, and why it had to look up the import: ISS-147. HAL-UAT: two notebooks, the plan in ISS-145.
- **30 Nov, late.** The theory in the brain too: thoughts.html has the model's 805 claims as rings coloured by
  evidence, where a claim names a place it sits there, a BRECVEMA mechanism at Juslin's regions, else by its paper
  (registry/thought-regions.yaml). The neovim-rice chat's cockpit: usc-vim's layout keys (Space M make, Space E a
  tree, Space o the minimap, tabs, git in the margin, .nvim.lua), USM's shell riced, the Stream Deck profiles
  (U.Dot/streamdeck, the PFD and the MFD's four pages) and THE KEYS on a tablet (keys.html, through the bridge into
  usc-vim). THE FIELD AROUND YOU (aura.html): the body map as a field of light round the body (ISS-127).
- **1 Dec, small hours.** The keys drive USM (keys.html?deck=usm); SIDEWAYS (sideways.html: two decks on two floors
  and eras, side by side or mixed, SPIN through the eras); THE CHART TABLE (chart.html, the author's EFB idea: the
  moving map, the floors against the eras, and the floor's papers, books, chapters, eras, routes and reading, for a
  tablet beside the big screen; GO sends the machine; docs/NEOVIM.md). The Rosetta notebook read in full (24 threads
  added; the 8 Aug file is a second copy of it); five new ideas wait in ISS-135. THE TERRAIN (terrain.html, ISS-127): the
  Tectonic Arena Sardona in lines (Copernicus DEM, OSM's summits), the Glarus thrust, thermals, slope winds and the
  pathway's magenta boxes with FLY; next, the currents at every floor (ISS-127's new box). THE WORLDS (moon.html,
  ISS-148): a made-up moon from a SpaceEngine-style spec (registry/worlds.yaml), DRIFT, ZOOM, FLYBY and DESCENT with
  the HUD; UP AND AWAY from Glarus. THE CHANGING ROOM (changing.html, ISS-145; after the shape of Mr Benn, the
  programme's own): a body per floor, try it on, through the door, a postcard back; a third START.
- **1 Dec, 01:00 to 02:30: the floor type.** CURRENTS (each floor's real flow over the view, registry/currents.yaml).
  Scale time, kept apart from relativity (TTheory/ScaleTime.lean; P11 4.3 drafted for the author in
  paper/soma/zoomable-somatic-field/drafts/). The master equation's sign by floor, read off each floor's equation, and
  the field's rank (TTheory/Reading.lean: the -δ rule holds on every floor; gravity's floors are k = 0, Newton; the
  tensor gap under the gauges as a microtheory); the generator checks the table, BY LEVEL draws it. The before/after
  pictures made from the model (`make -C sherlock before-after`); the fishing's bait follows the model
  (`make -C sherlock bait-floors`). Lean checked file by file; the full build waits (author: "hold off the full build").
  Then: the academic dependent-type browser's type (TTheory/Browser.lean: Soma(D, σ), non-interference, bridges); M-theory
  as a web with the map from T-Theory (TTheory/MTheoryWeb.lean: the dimensions and the metric matched, the 3-form and
  the gravitino open); FLY's pathway boxes; the cockpit's clock and field; THE WORLDS phase 2 (planet.html: T-2, a
  Terra-class planet with seasons and weather; T-3, a gas giant with rings). A publicity hero shot
  (`npm run publicity`, bld/publicity/) waits for the author's pick.
- **1 Dec, 02:40 to 03:30: regroup, Sherlock, H-AL.** Tagged `regroup-2026-12-01` on U and Dist (no full build).
  `make -C sherlock fishing`, then three catches from the bait, each a registered row (sherlock/Fishing/Linear.lean,
  MTheory.lean): COID-LIN-1 (the seven floors of another form, linearised), COID-C3-1 (M-theory's 3-form in 4D as a
  vacuum energy; open), COID-F-1 (fermions as sources: not supersymmetric). H-AL read all of it in a fresh notebook
  (HAL-THEORY, the author's choice): it supports scale time, the dimensions-only isomorphism, the linearised floors and
  the browser's type; weakest is the 3-form row; its one dispute (P21's k as a mass) checked and not upheld (ISS-141).
- **1 Dec, 03:10 to 04:00: the 3-form repaired.** COID-C3-2: P21's condensate and the 3-form's flux are one constant
  (Hodge), Freund-Rubin's stress gives the compact axes 7/11, the flux integers are Betti numbers; COID-F-2: the
  gravitino truncated, T-Theory is 11D supergravity's bosonic sector (MTheoryWeb.bosonic-sector). H-AL on the repair:
  gravitino answered, the rest partly; it caught L₁ as the interval (corrected). The author chose X₇ = CY₃ × S¹/ℤ₂
  (TTheory/CompactSpace.lean: h¹¹ flux integers, generations |h¹¹ - h²¹|). The cheatsheet's form labels name their
  floors (still four pages). Open: Λ's sign (the walls), which threefold, what fixes n.
- **1 Dec, 04:00 to 04:40: the full build, the small bodies.** `Core.levelReading` removed and `Core.sign` restated;
  `lake build TTheory` 9093 jobs, 0 errors; the census 164 kernel-verified, 46 open, 37 refuted, 0 inconsistent.
  THE WORLDS phase 2 done (ISS-148): T-4 an asteroid and T-5 a comet (small.html: craters in octaves, tumbling, escape
  velocity; the comet's coma and two tails along its orbit), their star T-0, and system.html (all five on Kepler
  orbits, the comet's tail growing near the star; orbits.js).
- **1 Dec, 04:40 to 05:00: DOMAINS.** The academic browser in the app (domains.js, ISS-141): fourteen switches, the
  panel listing each domain's book rows at the floor in view, the view untouched (`check:domains`); the rows' floors
  suggested by Sherlock (sherlock/book_floors.py, registry/book-floors.yaml), for the author to confirm.
- **1 Dec, 05:00 to 05:40: THE DEEP SKY (ISS-148 phase 3).** deep.html: eighteen made-up objects on floors 14-18,
  stars by class to a ray-traced black hole, clusters cut at their turn-offs, ray-marched nebulae, galaxies by Hubble
  type and a quasar (`check:deep`, 27 checks).
- **1 Dec, 05:50 to 06:30: ISS-148 done.** THE SKY OVER GLARUS, generated (sky.html: the real horizon from the DEM,
  the towns' glow by Walker's law, the air's haze, made-up stars to the naked-eye limit; `check:sky`); the heavy
  shaders adapt their resolution (seen on the author's Iris Xe at 4K; his NVIDIA T550 unused by VS Code: a Windows
  setting, his); the SpaceEngine catalogue (`npm run spaceengine`, bld/spaceengine/addons/).
- **1 Dec, from 06:30: the open issues, the author asleep ("keep going").** ISS-147 closed: `HAL copilot start` runs
  `usc.py start` (USC's state, the procedures in registry/procedures.yaml, the chat's real end, the rules changed since).
  The eye's HUD shows N(σ) (ISS-052). The SheerLuck view of one claim in the USC screen (`?claim=`: what it rests on,
  what rests on it, where in the Lean); CYMATICS (cymatics.html, Chladni figures). docs/ARCHITECTURE.md: USC's map.
  NotebookLM packs (`make -C sherlock nlm-pack`: one Markdown source, a USC manifest and an open agenda; HAL-THEORY
  has its sources.yaml in Me). The branch stack in `:UscChat` (the offers not taken, newest first). P3's worked
  external example as a row, COID-BS-HEAT-1, the Black-Scholes transform proved (census 168 kernel-verified, 46
  open, 37 refuted, 0 inconsistent; the app 835 claims). For the author:
  the privacy check's clearing of claims.json and its .lean gap (ISS-140), the mind's sideways shift (ISS-127, two
  readings), the NotebookLM login (expired).

- **The vessel (ISS-145, the author's design, 30 Nov).** The Soma Machine as a round sub drawn in lines (ship.html,
  VESSEL in the Engine Room): WIRE (density, a pencil sketch), FIELD (the hull breathes, shocks down the wires, POKE
  rings it; the vessel a field excitation, interpretive), SILVER (Hawkwind). The dock, ENTER, the cockpit (the canopy is
  the machine's own level view; the LEVEL lever, the DATE drums, the horn's poke to every screen, the RADAR), the
  film's SHRINK to a floor. Phase 5, the vessel as the app's start, waits for the author (it reverses 9 Oct's "the
  cockpit only as the view out of the window"; every check opens index.html).
- **The body map and the SOMABUOY (ISS-146).** bodymap.html (BODY MAP in the Engine Room): a body scan in words (the
  McGill classes, tingling, numbness, rumbling) on FRONT, BACK or a 3D body; THERMAL, NIGHT VISION, SONAR, PLAIN; private
  to the browser. GO INSIDE flies the voyage to the place and into it (tendon, nerve, muscle, bone, cartilage, white
  matter, the gut ...; an ILS approach with the marker lamps and tones); a SOMABUOY launched there pings at the
  feeling's rhythm (MIDI channel 3 into Live; ON AIR pokes the screens). THE BRAIN'S MAP (the somatosensory cortex on
  the other side) and WHERE IT IS FELT (the insula). The body's scope: by tissue, about fifteen interiors (twelve
  built, fat the last: the heel's pad); the brain as 33 places' worth of the voyage (the motor cortex, hippocampi,
  amygdalae, thalamus, hypothalamus and auditory cortex added); at the strip, Penfield's order with the place lit.
- **The real body (BodyParts3D, CC BY 4.0, confirmed at the source).** `make anatomy` (lib/anatomy/bp3d.py) builds
  public/anatomy/body.glb (31 parts, 0.9 MB) from the downloaded release in bld/anatomy: the body map's 3D body is the
  real skin; the voyage's outside view the real skin, skeleton and organs, the places moved to the real centres (the
  strip had been above the head). SHERLOCK'S GLASSES name the organs where they are, with their measured sizes.
  Credited where shown and in CREDITS.md.
- **The vessel becomes what it visits (ISS-145).** vessel-forms.js: each floor its own body (a wave packet, an atom,
  a kinesin, a bacterium, a person, a bird, a planet, a pulsar, a node of the cosmic web ...; one for each of the 21 floors), the marble
  and the glider for the abstract landscape; BECOME morphs through the field.
- **The voyage (ISS-127).** voyage.html: the body's arteries, a flight plan A to C to B, the shrink into the beds and a
  cell, the HUD (VOYAGE on the elevator's human floor).
- **Meta-Sherlock (ISS-126).** `usc.py footprint` ranks the chats' promises against the built work (backtested: words
  cannot tell built from not; the bookkeeping can). `usc.py gaps` G9: a queued thread named only by its routing box;
  82 found, each now has a box of its own (ticked with a pointer where built). The poke making matter was built on
  1 Oct; the 29 Nov note saying otherwise was wrong, corrected, and named on screen for UAT.
- **The development graph (ISS-136).** `make -C sherlock devgraph`: every public thread by month and product, its
  fate, dead ends kept (SVGs in bld/sherlock); GRAPH in the Engine Room, interactive (Cytoscape.js).
- **The release (30 Nov, 05:36-06:50).** `make lean-appendix` and `make build` pass (54 min); `make lean` up to date
  (8930 jobs); `make -C sherlock verification axioms usm-data check`: 561 of 561 kernel-checked, every cited theorem
  exists. `bin/release-check` 28 pass, 3 warn, 2 fail (both `make dist`'s, the author's: four PDFs not yet in Dist,
  Dist's cheatsheets stale). Three checks fixed (Lean names are not bare paper ids; the graph's JSON is prose;
  Cytoscape.js and BodyParts3D's body.glb credited in registry/licences.yaml). The ledger: 19 cited
  names it could not find, from the sprint: the judge now loads the TTheory modules a citation names, and
  missing-limbic-layer says its three obligations are not yet proved (affidavit re-frozen). The rerun: 646 citations,
  4 left, all the extractor misreading the sprint's rewordings; accepted in registry/ledger-accepted.yaml for the
  author to confirm; 0 disagree.
- **H-AL** (HAL-UAT) could not be asked: its one conversation is too long to load; a new one deletes the old (the
  author's call, ISS-145). The 1 Dec theory round used a fresh notebook, HAL-THEORY.
- **The ISS-130 sprint (29 Nov, evening).** The fishing's corrections in the papers' next versions, the cheatsheet and
  the books; 21 boxes ticked; left, all the author's (group 2 of `HAL usc issues overnight`).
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

0. AUTHOR (4 Dec): ISS-160's draft and its three questions (the target per floor; what counts as a page; phase 1
   now); the UAT of the cockpit (ISS-158: the round cockpit, the views, the jump, 3D on the projector, standing) and
   of both expeditions at their own speed; the eight worlds in NEON and WARM (ISS-159).
0. AUTHOR (3 Dec sprint): the decisions in ISSUES.md: the River Film's drift and its strict Fear > 0.70 (ISS-156),
   the thinkers' gaps (ThinkersQueries), WORLDS at 11D, ISS-151's spec, the NEON look; the UAT of the library's links,
   FILM and LASERS, cymatics' LISTEN and BEAT: MIDI (with Live or a DJ deck sending clock). Open next for Copilot: the
   semtrans binding templates in Lean (ISS-155), the worlds in the eyepiece, a paper's fact sheet.
0. AUTHOR (30 Nov): HAL-UAT's conversation (export and clear, or a fresh notebook); the vessel as the app's start (ISS-145 phase 5); the vessel's and the body map's look, the horn, the buoys' pitches on channel 3; the body map's words and places (ISS-146); then the UAT of both.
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
