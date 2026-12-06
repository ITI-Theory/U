# ISS-160: The USM's architecture as a model (draft for the author's review)

Status: DRAFT, 4 Dec 2026, Copilot. Nothing here is built yet beyond what is marked "exists". For the author to
review before any Lean is written for it (ISS-160).

The author, 4 Dec 01:40: "I did a paper on Sherlock; I think we should do one for the USM ... my main thought is
finalising what the architecture should be, and I think we are pretty much there, so by designing this properly (in
Lean, where we can; it's a node app) I reckon we will iron out the correct structure much more easily, and separate
out what is builders/generators versus the app. What I'm looking for, for example, is the 20+ pages for each level,
described in a formal (type-theoretic) fashion ... for us only, or the rest too?"

The answer given (same night): for us first, as the architecture's specification, the paper written alongside it as
the Sherlock paper was; published later, once the structure has held through a round of UAT and the app's lists are
really generated from it.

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

## 3. The model

Types first, then the theorems that make it hard. Written as Lean would have them; Bool-valued and `decide`/
`native_decide`-checked where the data is a table, as the existing modules are (no Mathlib in sherlock/).

### 3.1 The floors

```lean
structure Floor where
  id : String          -- "whole-brain-cemi"
  n : Nat              -- 1..21
  exp : Int            -- the length scale, a power of ten
```

One table, from registry/levels (Python translates, Lean checks): `floors.length = 21`, numbered 1..21 in order.
Generators.lean's own copy goes.

### 3.2 The places: "the pages for each level"

A place is anything the USM can show: a page, an explorer stop, a 3D chamber, a generator's world, a voyage bed, a
chart, a room. Each is ON a floor (or on none: the tools, MOTHER, the library) and has a kind:

```lean
inductive Kind
  | levelView      -- the level itself (the jellyfish row, Usm.Row by dimension)
  | stop           -- an explorer stop (explorer.js STOPS)
  | chamber        -- a 3D place (an atrium, the cathedral, the neon cave, the vessel)
  | world          -- a generator's preset (worlds.js)
  | voyageBed      -- a place inside the body the voyage flies to (voyage-body.js)
  | chart          -- a floor's chart, its table (chart.js)
  | page           -- a page of its own (pages.js)
  | room           -- a themed room (ROOMS)

structure Place where
  id : String
  kind : Kind
  floor : Option String     -- none: not of one floor (a tool)
  dim : Nat := 4            -- the dimension it needs (Usm.Options)
  gate : String := ""       -- the switch it needs
  address : String          -- how the app opens it (a page, a hash, a query)
  stage : Option String     -- the 3D stage that draws it (one name, used by the explorer AND the cockpit)
  generator : Option String -- or the generator preset that draws it

/-- The pages of one floor: the dependent view the author asked for. -/
def PlacesOf (f : Floor) := { p : Place // p.floor = some f.id }
```

The "20+ pages per level" becomes a measured, proved fact per floor, not a feeling:

- `coverage f` = the places on f, by kind; `#eval` prints the table (21 rows).
- `target f` = the author's target per floor (20 for the floors he names; others lower), a table he sets.
- `gaps` = the floors under target, with what kinds are missing: the list of pages still to make. The app greys
  them on THE SCALE (ISS-155's end goal: "the USM as a proved site map, missing pages greyed").
- theorem `every_floor_has_a_view`: each of the 21 floors has at least its level view (true now).
- theorem `stage_on_its_floor`: a place drawn by a generator is on that generator preset's floor
  (Generators.presets_on_floors, joined).

### 3.3 The ways between places

```lean
inductive Way
  | link (a b : String)          -- a link or button the app draws (SiteMapData's edges: exists)
  | door (a b : String)          -- a doorway between two places on the same floor (an atrium's doorways)
  | televator (a b : String)     -- a floor change, through a televator's gate (the [T]-Elevator, the cockpit's gate)
  | vessel (a b : String)        -- inside the body, along a vessel (voyage-body.js VESSELS)
```

Theorems: `door_same_floor` (a door never changes floor); `televator_changes_floor`; every way's ends are places;
SiteMap's three theorems lifted to places (reachable from the front door, a way back, nothing named gone).

### 3.4 Routes

```lean
structure Waypoint where
  place : String
  label : String
  cruise : Nat     -- seconds
  approach : Nat := 20

structure Route where
  id : String
  name : String
  start : Waypoint
  waypoints : List Waypoint
```

A leg is the way between two consecutive waypoints, and must exist: same floor, a door; else a televator (or the
vessels for a voyage leg). Theorems: `grand_tour_valid`, `magic_trip_valid`; `magic_trip_one_televator` (the brain to
the blood is the one floor change; the rest are doors), `grand_tour_descends` (the floors only go down). Lean writes
the routes to public/model/usm.json; route-default.js goes (its routes become Lean data the author edits).

### 3.5 Generators (exists, joined)

Generators.lean stays as is; its floors come from 3.1, its presets become places of kind `world` (3.2).

### 3.6 Options and display (exists)

Usm.Options (dimension, switches; `visible_mono`) decides which rows and places are shown. The cockpit's settings
(view, HUD, jump, pose, 3D) are display options like the eye and the HUD in `visible_display`: theorem that they never
change what is shown, only how (they are not structure; they stay in localStorage).

## 4. Builders and generators versus the app

The line the model draws (the author: "separate out what is builders/generators vs the app"):

| Layer | What | Where | Owns |
|---|---|---|---|
| THE MODEL | what exists, where, how joined, which numbers | sherlock/Usm/*.lean, checked | nothing drawn |
| THE BUILDERS | read the registry and sources, write the data | sherlock/*.py (translate only) and `lake exe usm` | public/model/usm.json |
| THE GENERATORS | pure functions: a preset, a seed, the numbers → a scene | filaments.js, branches.js, (foam.js, cloud.js) | no app state, no DOM but their canvas |
| THE STAGES | the 3D chambers: (state) → a frame | atrium3d.js, cathedral3d.js, flight3d.js, tunnel3d.js ... | their own canvas |
| THE APP | navigation, the cockpit, the HUD, the EFB, settings | explorer.js, cockpit3d.js, ship.js, main.js | reads usm.json; never a hand-kept list of what exists |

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

Working title: *The Universal Soma Machine: an interactive visualisation whose structure is a proved type*.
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
