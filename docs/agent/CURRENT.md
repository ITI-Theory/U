# Current Work

Where the work is now and what comes next: one screen, rewritten (never
appended) at the end of each session (`HAL copilot wrapup`). Older states are
in git history and in `CURRENT-2026-10-01-to-06.md.OBSOLETE`; open items live
in [ISSUES.md](../../ISSUES.md); how we work is in [README.md](../../README.md);
the other working documents are listed in [docs/agent/README.md](README.md).

## Now (7 Dec 2026, overnight: the USM's architecture agreed and the rebuild begun; the FX renderer; LEVEL)

- **ISS-160, the USM's architecture, agreed with the author (6 to 7 Dec), each answer a dated box:** levels (31, a
  two-letter code each), places (a code each, the key, as an airport's), the vessel and its rooms, journeys, modes
  (HANGAR, ATLAS, FLIGHT, PAUSED, ARRIVED), THE RULES (ten), the whole workflow in one line; the draft is
  docs/drafts/ISS-160-usm-architecture.md. The USM named an **externalisation instrument**; its method paper is the
  USM paper (docs/USM.md; the phenomenology chat, H-AL's test). Tag `pre-usm-rebuild` before the rebuild.
- **The rebuild, on main:** A, the model in Lean (registry/usm.yaml, `make -C sherlock usm`: UsmModel.lean's rules,
  usm.json for the app; everything the app has must be in it); B1, every level a view (atlas-31); B2, HANGAR, the
  start (hangar.html); B3, the cockpit's journeys from the model; B4, **LEVEL › PLACE and ◂ BACK on every page**
  (pagenav.js, from usm.json; check:pagenav opens all 70 place pages: each names its place, none errs). C1, the worlds'
  pages (D-10 among them): the level's places in the strip, OTHER LEVELS by the televator; their old rows across
  levels hidden and marked (`?redundant=1` shows them).
- **THE FX RENDERER (from the MilkDrop chat):** fx-overlay.js's feedback stage (two framebuffers in turn): **SUBTLE**,
  the default, and **PSYTRANCE**, led by the score's seven modes from any window (fx-modes.js). check:fx. Checks keep
  NONE.
- **A level's worlds in turn:** the human level shows the bone, then the arteries, every 45 s (Generators.lean:
  `human_in_turn`).
- **FLOOR → LEVEL** in the app's words (310) and code names (about 220); real floors kept. Left: the data's fields and
  the addresses (`floor:`, `pf`, `selffloor`, `data-floor`), which saved links use.
- **The NVIDIA card for checks:** `CHECK_GPU=nvidia` (HOWTO, app); heavy checks halve. SwiftShader stays the baseline.
- **Chats:** two AI Mode chats landed (`make -C chats page`), H-AL's answers in Me/notebooklm/hal-answers; this chat's
  affidavit to prompt 335; gaps all 0, privacy clean.
- **Known flake:** check:televator's remote-UP step fails on the old code too (pre-existing, left).

## Before (5 Dec 2026, overnight: the cockpit at 4K, the Lean ports, every app check swept)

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

## Next

0. AUTHOR (7 Dec morning): look at HANGAR (the default start), the strip on any page (LEVEL › PLACE, ◂ BACK), SUBTLE
   and PSYTRANCE (PAGES ▾ › FILTER), the bone and arteries in turn at the human level, D-10 and its neighbours (and
   `?redundant=1`: may the hidden rows go?); then: the data's FLOOR fields
   and addresses (rename, keeping old links working?); stage C's order (ISS-160); ISS-157's strays; 3D on the
   projector; the tours' pacing; `make dist`.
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
