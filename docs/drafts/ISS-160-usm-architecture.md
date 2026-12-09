# ISS-160: The USM's architecture as a model (draft for the author's review)

Status: DRAFT, 4 Dec 2026, Copilot; in review with the author from 6 Dec (ISS-160 records each question). Nothing here is built yet beyond what is marked "exists". For the author to
review before any Lean is written for it (ISS-160).

The author, 4 Dec 01:40: "I did a paper on Sherlock; I think we should do one for the USM ... my main thought is
finalising what the architecture should be, and I think we are pretty much there, so by designing this properly (in
Lean, where we can; it's a node app) I reckon we will iron out the correct structure much more easily, and separate
out what is builders/generators versus the app. What I'm looking for, for example, is the 20+ pages for each level,
described in a formal (type-theoretic) fashion ... for us only, or the rest too?"

The answer given (same night): for us first, as the architecture's specification, the paper written alongside it as
the Sherlock paper was; published later, once the structure has held through a round of UAT and the app's lists are
really generated from it.

## 0. The whole workflow, in one line (6 Dec, proposed; for the author to confirm)

    thoughts → chats → USC → md + config + Lean (= USF) → USM (model → generators → renderers)
             → papers · books · atlas · app · tours · film · music → Dist → readers → thoughts

| Arrow | What happens | In the repos |
|---|---|---|
| thoughts → chats | the author thinks aloud with the AIs and H-AL | Me/chats (Inbox, the takeouts), `HAL copilot save` |
| chats → USC | Sherlock reads the chats: threads, thoughts, issues, the claims made | sherlock/chats.py → the Lean libraries Chats, Issues; ISSUES.md |
| USC → md + config + Lean | what survives is written down as the theory: prose, the registry, the formal model | papers' and books' markdown; registry/*.yaml; TTheory/*.lean (= USF) |
| USF → USM | the theory's levels, places and types become the machine's model, with the sources (footage, NextKB, anatomy, terrain) | registry/levels and models; Generators.lean; this draft's section 3 |
| model → generators → renderers | the builders bake what must be baked, the generators make the scenes, the renderers draw them | make, pandoc + Lua, `lake exe …`; the generators' JS; the app |
| → the products | papers, books (print, from USF directly); the atlas (a book of the model); the app, the tours (live); the film and the music (one journey on one clock) | bld/ (the products), Dist (the released) |
| → Dist → readers → thoughts | released, read, answered: UAT and readers' replies come back as chats | Dist/PAPERS.yaml, Zenodo; the UAT notes → ISSUES.md |

USC is also a rail beside every arrow: it checks each step (the claims against OpenCyc, the affidavits, the site map,
the app's audit, the generators' numbers, the release check).

## 1. Why: the same structure, written six times

The app knows what it is in several places, each kept by hand, none checked against the others (all in
apps/instrument/visuals/soma-field-operator):

| List | Where | What it says | Overlaps with |
|---|---|---|---|
| THE MAP | pages.js | the pages, in five sections and THE SCALE | the site map's nodes |
| THE STOPS | explorer.js `STOPS`, `STOP_LEVELS`, `LEVEL_STOPS`, `PLACE_PARENT` | the explorer's stops, their floor and dimension, the breadcrumb | THE MAP; the floors |
| THE 3D STAGES | explorer.js `GL_MAKERS` | which 3D chamber each stop draws | cockpit3d.js `CHAMBERS` (the same, copied) |
| THE GENERATORS | worlds.js; sherlock/Generators.lean (exists) | each preset's floor | cockpit3d.js's outside |
| THE ROUTES | route-default.js | the GRAND TOUR, the MAGICAL TRIP: waypoints by address | the places above |
| THE VOYAGE'S PLACES | voyage-body.js `PLACES`, `VESSELS` | the body's arterial tree, the beds | the body's stops |
| THE FLOORS | registry/levels (the source), Generators.lean's `floors`, app's levels JSON | the 21 floors, their exponents | everything |

The cockpit work of 3-4 Dec showed the cost: the neon chambers had to be wired into the cockpit by hand though the
explorer knew them; a route names places by address strings nothing checks; a generator's floor is written twice.

## 2. What already exists in Lean (sherlock/)

- `Usm` (Usm/Basic.lean): a level's rows (physical 4D, field 8D, mind 11D), options (a dimension and switches),
  `visible_mono` (turning features on never hides a row). Data `UsmData` from sherlock/appaudit.py.
- `App` (App/Basic.lean): the screen audit, rules and observations, completeness and soundness of what is shown.
- `SiteMap` (SiteMapQueries.lean): 54 pages, roles and rooms; `all_reachable`, `no_dead_ends`, `named_exist`.
- `AnyMap`: the scenes possible per area (45,198 located classes, 135,594 possible scenes; the machine shows 73).
- `Generators` (Generators.lean): the four generators, each preset on a floor; the outside numbers checked.

Each covers a slice. The proposal ties them into one model of what the USM is, with the app an interpreter of it.

## 3. The model (revised 6 Dec with the author: 4D first; the first version is in git, 2c1594c0)

The review's decisions so far (ISS-160 has each question and answer): LEVEL, not floor (a physical zoom level);
the USM in three layers (the model; the generators and builders; the renderers); the 4D world first, the 7D, 8D and
11D aspects later; the address waits. Written as relations first, as the author put them, then as Lean would have
them (Bool-valued and `decide`-checked over tables, as sherlock/ is; Python translates the app's lists, Lean checks).

### 3.1 The relations

| Relation | Means | Today in the app |
|---|---|---|
| Registry.has.Level | the master list of levels: 31 today (the Atlas's), open-ended; each a two-letter code, a scale (an interval of 10^n m) and a sector | registry/levels |
| Level.within.Level | a drill-down: the dyad within the human scale | none: implied by the Atlas's order |
| Model.has.Level | a model picks levels from the registry, or groups them; two models' levels match when they share a registry level (scale is only a check) | registry/models: universal-21, universal-20-branch, canonical-5, bird-flock |
| Level.has.Place | a place is in exactly one REGISTRY level (never a model's: a place keeps its code when the model changes) | explorer stops, chambers, worlds, voyage places, pages |
| Level.has.Chart | the level's documents: its sectional chart, its plates | chart.js (the chart table), the atlas's plates |
| Place.has.Chart | a place's documents: its diagram, its procedures (an approach to its televator) | the EFB, the cockpit's ILS |
| Place.code | a place's KEY, as an airport's code: the level's two letters and the place's (HV-HRT, the heart's hall; WB-HAL, the brain's great hall), with a readable name beside it; charts, journeys and links name a place by its code | none: places are named by address strings today |
| Place.isa.Type | the brain hall isa Hall; the bone isa Foam | GL_MAKERS' stage, worlds.js' generator |
| Type.occursAt.Level | a type's levels: Foam at the human level and at the cosmic filaments | Generators.lean's presets |
| Place.has.Facility | a televator (a way to another level), a door (to a place on the same level), a landing strip (the approach), a dock (where a vessel stops) | the cockpit's televators and ILS, the atria's doorways |
| Vessel.works.Level | the levels a vessel can go to | none: the ship goes everywhere |
| Vessel.hasRoom.Room | the cockpit, the library, the nightclub, the observatory | registry/rooms.yaml, the cockpit |
| Vessel.at.Place | where it is; its rooms are there too (a room is in its construction: OpenCyc's RoomInAConstruction) | the address in the hash |
| Journey.from / to / via Place | a start, a destination, the places between | route-default.js (by address) |

The chart KINDS (sectional, place diagram, procedure, plate) are defined in the model's vocabulary, the lower layer;
the charts themselves belong to a level or to a place under it, found by the place's code.

### 3.1a The level codes (proposed 6 Dec, mnemonic, for the author to check)

The 31 registry levels in order of scale:

| Code | Level |
|---|---|
| QF | quantum-foam |
| SB | string-boundary |
| NU | nuclear |
| AT | atomic |
| MO | molecular |
| CS | cellular-synaptic |
| LC | local-circuit |
| WB | whole-brain-cemi |
| AS | animal-swarm |
| BD | bird |
| FL | flock |
| HV | human-vertebrate |
| DY | dyad |
| HG | human-group |
| CR | colony-roost |
| CO | compact-object |
| SC | society-city |
| RI | regional-institutional |
| GE | geological |
| CV | civilisational-solar |
| PL | planetary |
| OS | orbital-system |
| SP | species-stellar |
| ST | stellar |
| SL | stellar-cluster |
| GD | galactic-disc |
| GH | galactic-halo |
| GC | galaxy-cluster |
| CF | cosmic-filaments |
| CW | cosmic-web |
| OU | observable-universe |

### 3.2 As Lean

```lean
structure Level where
  id : String              -- "whole-brain-cemi" (registry/levels)
  code : String            -- "WB": two letters, mnemonic, unique
  lo hi : Int              -- the scale, 10^lo to 10^hi metres
  sector : String          -- "organismal"
  within : Option String   -- a drill-down's parent level

structure Model where
  id : String              -- "universal-21"
  levels : List (List String)   -- each model level: the registry levels it is (one, or a group)

inductive Facility
  | televator              -- a way to another level
  | door (to : String)     -- a way to a place on the same level, by its code
  | landingStrip           -- the approach to the televator
  | dock                   -- a vessel may stop here

structure Place where
  code : String            -- the key
  name : String
  level : String           -- exactly one
  types : List String
  facilities : List Facility

structure PlaceType where
  id : String
  cyc : Option String      -- its OpenCyc collection, where there is one
  occursAt : List String   -- levels

inductive ChartKind | sectional | diagram | procedure | plate

structure Chart where
  id : String
  kind : ChartKind
  level : String
  place : Option String    -- none: the level's own (a sectional, a plate); some code: a place's

inductive Room | cockpit | library | nightclub | observatory

structure Vessel where
  id : String
  works : List String      -- levels
  rooms : List Room

structure Journey where
  vessel : String
  start : String           -- place codes
  stops : List String
```

### 3.3 The rules (the theorems)

- `level_codes_unique`; `models_in_registry`: every model's levels are registry levels; `groups_cover`: a group's
  scale covers its members'; `match`: two models' levels match when they share a registry level.
- `codes_unique`: no two places share a code; `place_on_a_level`: every place's level is in the registry, and its
  code begins with that level's two letters.
- `types_fit`: a place's types occur at its level.
- `chart_fits`: a place's chart is on that place's level; a sectional or a plate has no place.
- `door_same_level`: a door joins two places on one level.
- `journey_valid`: each leg is through a door (one level) or from a televator to a televator (a level change);
  every place on a journey is in a level the vessel works.
- `every_level_has_a_place`: the level's own view at least (true today; the coverage table prints the rest).

### 3.4 Later

The 7D, 8D and 11D aspects (the app's FEELING and MIND columns), and with them the address; the generators'
parameters (exists, Generators.lean) joined as types; the display options (exists, Usm.Options).

### 3.5 Everything the app has today, sorted (Copilot's proposal, 6 Dec; for the author to check)

pages.js's MAP (five sections, its stops, pages and rooms) and its THEMED rooms, sorted into the model. A code is
proposed for each place; "?" marks a call for the author.

**Places** (4D, each in one registry level; a stop's rooms are places within it):

| Code | Place | Level | Today |
|---|---|---|---|
| HV-HUM | the human body, home | human | stop `human` |
| HV-HRT | the heart's hall | human | stop `body`, room `hall` |
| HV-URE | the ureter | human | stop `ureter` |
| HV-BON | the bone (FOAM) | human | filaments.html?preset=bone |
| HV-ART | the arteries (TUBES) | human | filaments.html?preset=arteries |
| WB-BRN | the brain | whole brain | stop `brain` |
| WB-HAL | the great hall | whole brain | stop `brain`, room `hall` |
| WB-CAV | the cathedral (the ventricles) | whole brain | stop `brain`, room `cave` |
| WB-LMB | the limbic gate | whole brain | stop `limbic` |
| WB-NRN | the neurons (BRANCHING) | whole brain | filaments.html?preset=neurons |
| CS-NEU | the neuron | cellular | stop `neuron` |
| CS-SOM | the soma's hall | cellular | stop `neuron`, room `hall` |
| CS-CEL | the cell (FILAMENTS) | cellular | filaments.html?preset=cell |
| MO-CYT | the cytoplasm (CLOUD) | molecular | filaments.html?preset=cytoplasm |
| GE-GLA | Glarus, the terrain | geological | terrain.html |
| GE-DLT | the delta (BRANCHING) | geological | filaments.html?preset=delta |
| PL-T01, PL-T02, PL-T03 | T-1 the moon, T-2 Terra, T-3 the giant | planetary | moon.html, planet.html |
| PL-T04, PL-T05 | T-4 the asteroid, T-5 the comet (types asteroid, comet) | planetary | small.html |
| PL-PLU | the mantle plumes (TUBES) | planetary | filaments.html?preset=plumes |
| OS-T00 | T-0, the system | orbital system | system.html |
| CO-WRM | the wormhole | compact object | wormhole.html |
| GD-NEB | the nebula (CLOUD) | galactic disc | filaments.html?preset=nebula |
| GD-DSK | the deep sky's objects (D-1 to D-18: each its own place, at its level ?) | galactic disc and up | deep.html |
| CF-VOI | the voids (FOAM) | cosmic filaments | filaments.html?preset=voids |
| CW-WEB | the cosmic web (FILAMENTS) | cosmic web | filaments.html?preset=web |

**Ways** (not places): WAY IN (stop `wayin`: the blood from the heart to the brain, HV-HRT to WB-HAL) and WAY UP
(stop `tunnel`: the signal from the body to the cortex); the voyage's vessels inside the body (voyage-body.js).

**The vessel's rooms** (Vessel.hasRoom; each room's instruments):

| Room | Its instruments and views | Today |
|---|---|---|
| THE COCKPIT | the HUD, the [T]-Elevator, the chart table, the EFB, the radar, the score's telemetry, the keys | ship.html?view=cockpit; chart.html, efb.html, keys.html; stop `score` |
| THE LIBRARY | the shelves: the books and papers (documents) | library.html |
| THE NIGHTCLUB | cymatics, the beat, the neon cave's and the stargate's music views | THEMED nightclub; cymatics.html |
| THE OBSERVATORY | the dome over Glarus (the sky), the deep sky's eyepiece, the map of the worlds | sky.html; stop `worlds` |
| THE ENGINE ROOM | the settings, the maintenance deck, the screens (tiles, sideways, the overview) | index.html?screen=engine and its neighbours |
| THE CHANGING ROOM | the costumes: a body per level | changing.html (ISS-157's stray) |
| THE LAB | the simulator, the generators' bench (the builders' layer, run by hand) | sim.html; filaments.html as a bench |
| THE SCANNER | the body map, the field around you: the crew's own body read | bodymap.html, aura.html (ISS-157's stray) |

**The vessel** (the author, 6 Dec): ONE vessel, picked at the start as an aircraft in MSFS; it IS a somatic field: its
rooms never change, its SHAPE does, per level (Vessel.shape.Level: ship.js's forms, BECOME, already one per level).

**Journeys** (a renderer's run, not places): THE VOYAGE (inside the body: the same vessel, the body's shape),
FLY (stop `flight`: the levels flown), the cockpit's two expeditions.

**Documents** (about a level, a type or a place): the books and papers, the atlas's plates, the charts, the thoughts
in the brain (thoughts.html: thought cards placed at brain places, Document.about.Place).

**Not the USM's** (USC's, opened from the vessel as the EFB opens an app): THE BOARD, THE DEVELOPMENT GRAPH, USC: THE
CLAIMS.

**Later (the 7D to 11D aspects)**: the mind's stops (MEMORY, THOUGHT and its mind chamber and course, LANDSCAPE and its
mini golf, the mind palace), and the DYAD (a registry level, DY, but shown as a coupling of minds).

ISS-157's strays and uncounted pages, so: the changing room and the scanner are rooms; cymatics the nightclub's; the
worlds' map the observatory's; FLY a journey; the landscape and the golf later; the eight generator pages places; the
thought hall and course later; thoughts.html documents; the graph and the board USC's.

### 3.6 Modes (the author, 6 Dec: one app with modes, not several apps)

After SpaceEngine (a planetarium mode and a flight mode) and MSFS (a menu; FREE FLIGHT to set the aircraft and the
flight plan; FLY, and the app becomes another beast, its options CONTINUE, PAUSE, STOP). A mode is how the renderers
behave around the one model:

**Decided 7 Dec (the author, in chat):** the first screen after the splash is THE MAIN MENU, a menu and not a place
(MSFS's main screen: big picture tiles, small icons for the rest, each tile with a casual line saying what is there).
Its activities are what a person chooses; the states are how a journey behaves:

| On the main menu | What | GPU |
|---|---|---|
| WELCOME | first, one click, no options: the welcome tour | as the tour |
| JOURNEY | the one way to fly (rule 12): the vessel; FROM → TO (free flight, to a place, an expedition; the detailed route in the EFB); CONDITIONS: TIME (an era) and WEATHER (the somagraph's starting state: presets, LIVE by the strap, CUSTOM by the knobs); FLY; CONTINUE | light, then heavy |
| FIELD ATLAS | look, never fly: every level by code, its places and worlds; ADD TO FLIGHT PLAN | light |
| ROOMS | the vessel's 13 rooms (the model's list) | per room |
| ⚙ SETTINGS, ♡ the strap, ? | small, top right | none |

| A journey's state | What | GPU |
|---|---|---|
| FLIGHT | FLY pressed: the cockpit, a journey running; RESUME, PAUSE, STOP; no settings but the cockpit's | heavy |
| PAUSED | the frame held, the EFB, the map and the charts still open (MSFS's active pause); also by itself when idle | near none |
| ARRIVED | the journey's end: the debrief, back to the MAIN MENU or on | light |

MAIN MENU → JOURNEY → FLY → FLIGHT ⇄ PAUSED → ARRIVED → MAIN MENU; the FIELD ATLAS and ROOMS from the menu and from
PAUSED. START means start again: the splash. THE ESCAPE ROUTE (the author, 6 Dec: "wherever I am, I need an escape
route ... in a movie you can't have a menu, but you can have the floating taskbar: just make sure there is something
there"): every page and state has a way back to the MAIN MENU that can be seen (◂ MAIN MENU in the strip; in a film, a
tour or 3D the floating taskbar, shown on a move of the mouse) and Esc, always; FLIGHT goes to PAUSED by itself when
idle (SETTINGS, 15 minutes by default; a journey or a film playing counts as watched). (6 Dec's HANGAR, the start with
the vessel, the flight plan and the atlas in one, was split on 7 Dec: a hangar has a vessel, not a flight plan.)

### 3.7 THE RULES (agreed with the author, 6 Dec: what every page and mode keeps; the rebuild's checklist)

Each to be checked: in Lean where it is about the model (places, levels, ways, modes), by the app's audit where it is
about the screen.

1. **ESCAPE**: wherever you are, a visible way out (a menu, or in a film, a tour or 3D the floating taskbar on a move
   of the mouse), and Esc, always.
2. **ONE PLACE, NAMED**: a view shows one place, LEVEL › PLACE on two plain lines, the codes beside the names.
3. **LEVELS ONLY BY TELEVATOR**: the siblings are the places on the same level; another level only through the
   televator.
4. **BACK IS HISTORY**: back returns where you came from, never to a fixed place.
5. **MODES**: the MAIN MENU's activities (JOURNEY, FIELD ATLAS, ROOMS) and a journey's states (FLIGHT, PAUSED, ARRIVED); FLY
   only with a valid flight plan; settings only outside FLIGHT.
6. **SPARE THE GPU**: a heavy mode pauses when idle (idle.js, done 6 Dec).
7. **ONE MODEL**: the app never hard-codes a list the model holds (places, journeys, rooms, charts).
8. **LIVE BY DEFAULT**: a scene is drawn live; baked only where a renderer cannot afford live.
9. **ONE VESSEL**: the Soma Machine itself; its shape per level, its rooms fixed (13, the model's list).
10. **HONEST LABELS**: what is made up says so; what is interpretive says so (THEORY-STATUS's labels).
11. **THE INSTRUMENT, EVERYWHERE** (the author, 7 Dec): the controls for the emotions (the seven modes, the 32
    emotions, the heart) are a layer over every page, mode and room, mid-flight and mid-film; never a place.
12. **ONE WAY TO FLY** (the author, 7 Dec): a flight starts only in JOURNEY (free flight or an expedition, the plan
    in the EFB); a place found anywhere else offers ADD TO FLIGHT PLAN, never a side door into flight.

## 4. Builders and generators versus the app

The line the model draws (the author: "separate out what is builders/generators vs the app"):

| Layer | What | Where | Owns |
|---|---|---|---|
| THE MODEL | what exists, where, how joined, which numbers | sherlock/Usm/*.lean, checked | nothing drawn |
| THE BUILDERS | read the registry and sources, write the data | sherlock/*.py (translate only) and `lake exe usm` | public/model/usm.json |
| THE GENERATORS | pure functions: a preset, a seed, the numbers → a scene | filaments.js, branches.js, (foam.js, cloud.js) | no app state, no DOM but their canvas |
| THE STAGES | the 3D chambers: (state) → a frame | atrium3d.js, cathedral3d.js, flight3d.js, tunnel3d.js ... | their own canvas |
| THE APP | navigation, the cockpit, the HUD, the EFB, settings | explorer.js, cockpit3d.js, ship.js, main.js | reads usm.json; never a hand-kept list of what exists |
| THE RENDERERS (6 Dec) | one model, several renderings: the Soma Machine (live), the cockpit's tours (a journey, live), the River Film (a journey, offline, to frames), the Soma Atlas (the model as pages) | the app; the film's build; the atlas's book | a scene is a place: live by default, baked only where a renderer cannot afford live |
| THE SOURCES (6 Dec) | what the builders take in besides the model: real footage (a drone over a river), the outside simulators (MSFS for the globe, SpaceEngine for space), the registry, NextKB, the anatomy, the terrain | bld/'s downloads; ISS-112 | each with its licence: publishable, or private only (MSFS's footage, SpaceEngine's soundtrack) |
| THE SCORE AND THE MUSIC (6 Dec) | the score: the clock a journey runs on (the modes over time, thresholds, phases; ISS-112 one clock); music a renderer of it: MIDI out to Ableton (done, ISS-073), the author's own sound (ISS-118, ISS-124); the USM helps SCORE a piece: a journey played, its music written to it | midi-out.js, score.js; ISS-107, ISS-119 | the film = a journey rendered twice on one clock: frames and music |

The rule that keeps it: **the app never hard-codes a list that Lean writes.** A check (in check:sitemap) fails if a
place in the app is not in usm.json or the other way round.

## 5. Phases

1. Floors and places: `Usm/Place.lean`, the data from pages.js, explorer.js STOPS/STOP_LEVELS, GL_MAKERS, worlds.js,
   voyage-body.js PLACES (a Python translator, as sitemap.py). Prove the per-floor table and `every_floor_has_a_view`;
   print the coverage. No app change.
2. Ways and routes: the two routes as Lean data, their validity; `lake exe usm` writes usm.json; the cockpit reads its
   routes and its CHAMBERS from it (route-default.js and the copied stage list go).
3. The explorer reads STOPS and GL_MAKERS' names from usm.json; pages.js its entries; THE SCALE greys the gaps.
4. The paper: written alongside from phase 1 (below).

## 6. The paper (alongside, not first)

Working title (7 Dec, the author's decision): *The Universal Soma Machine: an externalisation instrument for first-person
experience, its structure a proved type*. The USM paper is the method paper. What the USM is: a first-person
EXTERNALISATION INSTRUMENT (the author's word since October, ISS-053: "a Sensory and Emotion eXternalising machine"): a
person expresses the modes of inner experience (Hurlburt's five: inner speech, inner seeing, unsymbolized thinking,
feelings, sensory awareness) through controls, without body sensors, and flies them as journeys through a typed model
of the world's levels, played back with sound and light. Phenomenology in the Philosophy book's sense (first-person
experience as data for interpretation, not proof). It becomes a neurophenomenological instrument (Varela 1996: first-
person reports held against third-person measures) only if a study holds its records against an outside measure; the
paper names that study and its two questions (externalising inner states by manual controls, reliably across
sessions; whether the feedback changes the states, against reflecting unaided), it does not claim them. Not claimed:
phenomenology in the physics sense; M-theory beyond the type-level map (the Physics book, l.158; the Philosophy book,
ch. 11).
Its frame (9 Dec, the author): in Popper's three worlds the USM is a World 3 object, the theory made enterable; the
cockpit flies World 1, the mind is the same field read from inside (not a second world, against Popper and Eccles's
dualism), and the lived world is Uexküll's Umwelt, the body's coupling to its surroundings (the Philosophy book, ch. 17).
And its first result: building it corrected the papers (the reading by regime, ISS-142; the count of levels, ISS-130).
Sections: the problem (a visualisation of a 21-floor theory drifts from its theory); the model (3.1-3.6); the
checks (what is proved, what is only tested: the look is not); the generators and their cited numbers (the brain's
criticality, Rall); the cockpit and routes as a reading of the model; what Lean cannot do here (rendering, the look,
perception); the companion to the Sherlock paper. Audience: us now; a short tools paper later.

## 7. Questions for the author

1. The target per floor: 20 places on every floor, or on the floors you name (the human, the brain, the cell, the
   cosmic web), fewer elsewhere?
2. Which kinds count as a "page" towards it (a chamber yes; a generator world yes; a chart? a room?)
3. Phase 1 now (no app change, only the table and the gaps), or wait for this draft's review?

## Appendix: the inventory today (measured 4 Dec, Copilot)

What each floor has now, counted from the app's own lists: the level view (one each), explorer.js `STOP_LEVELS`, the
3D chambers of `GL_MAKERS` (mapped to a floor by their stop), the generator worlds (public/model/generators.json), the
pages of pages.js (mapped to a floor by hand, below; the tools, on no floor, left out) and the voyage's places inside
the body (voyage-body.js, kind organ). A measurement for the review, not yet the model: phase 1 would make it a proved
table. Against a target of 20 places a floor:

| # | Floor | Stops | Chambers | Worlds | Pages | Body places | Total (with the view) |
|---|---|---|---|---|---|---|---|
| 21 | cosmic-web | 0 | 1 | 1 | 0 | 0 | 3 |
| 20 | observable-universe | 0 | 0 | 0 | 0 | 0 | 1 |
| 19 | cosmic-filaments | 0 | 0 | 1 | 0 | 0 | 2 |
| 18 | galaxy-cluster | 0 | 0 | 0 | 0 | 0 | 1 |
| 17 | galactic-halo | 0 | 0 | 0 | 0 | 0 | 1 |
| 16 | galactic-disc | 0 | 0 | 1 | 2 | 0 | 4 |
| 15 | compact-object | 0 | 0 | 0 | 2 | 0 | 3 |
| 14 | stellar | 0 | 0 | 0 | 0 | 0 | 1 |
| 13 | orbital-system | 0 | 0 | 0 | 4 | 0 | 5 |
| 12 | planetary | 0 | 0 | 0 | 5 | 0 | 6 |
| 11 | geological | 0 | 0 | 1 | 1 | 0 | 3 |
| 10 | society-city | 0 | 0 | 0 | 0 | 0 | 1 |
| 9 | animal-swarm | 0 | 0 | 0 | 0 | 0 | 1 |
| 8 | human-vertebrate | 5 | 4 | 1 | 6 | 28 | 45 |
| 7 | whole-brain-cemi | 6 | 10 | 1 | 1 | 0 | 19 |
| 6 | cellular-synaptic | 1 | 1 | 1 | 0 | 0 | 4 |
| 5 | molecular | 0 | 0 | 1 | 0 | 0 | 2 |
| 4 | atomic | 0 | 0 | 0 | 0 | 0 | 1 |
| 3 | nuclear | 0 | 0 | 0 | 0 | 0 | 1 |
| 2 | string-boundary | 0 | 0 | 0 | 0 | 0 | 1 |
| 1 | quantum-foam | 0 | 0 | 0 | 0 | 0 | 1 |

At 20 or more: human-vertebrate. Only the level view and at most one more: 12 of 21.
The weight is on the human and the brain; the cosmos and the very small are mostly a level view and a generated world.
Pages mapped by hand: bodymap.html → human-vertebrate; voyage.html → human-vertebrate; aura.html → human-vertebrate; changing.html → human-vertebrate; cymatics.html → human-vertebrate; thoughts.html → whole-brain-cemi; terrain.html → geological; sky.html → planetary; moon.html → planetary; planet.html → planetary; small.html → orbital-system; system.html → orbital-system; deep.html → galactic-disc; wormhole.html → compact-object.
