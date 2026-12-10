# USM: the Soma Machine, how to use it and what it shows

USM, the Universal Soma Machine, is [T]-Theory made visible: one field from the whole person to the cosmos, each
level with what the model holds about it. It is an **externalisation instrument**: a person expresses what is going on
inside (inner speech, inner seeing, thinking without words, feelings, the body's sensations) through controls, with no
body sensors (it is not another electrode kit: the person is the instrument; a heart strap can be added, below), and
flies it as journeys through a typed model of the world's levels, played back with sound and light.
Experience is data for interpretation here, not proof (the Philosophy book's line); how that could be studied, and what
is not claimed, is in the USM's paper (ISS-160). This page says how to open it, what you see, and where each part is
described; the details live in the app's [README](../apps/instrument/visuals/soma-field-operator/README.md).

**Where it sits (the author, 9 Dec).** In Popper's three worlds (physical, mental, the products of minds) the USM is a
World 3 object: the theory made into a place one can enter (the Philosophy book, ch. 17; interpretive). Its cockpit flies
the real world, the levels as physics describes them, like a flight simulator; it never flies "into the mind", which on
the programme's reading is the same field from inside, reached by other routes (the explorer's halls and doors, DREAM,
the MIRROR lens), the subject test (ISS-163) saying whose mind is shown. The vessel changes with the world it is in (its
form per level, the CHANGING ROOM); its LIBRARY and CINEMA hold the books and films.

## Open it

- In a browser: [t-theory.org](https://www.t-theory.org) (reads: the tours, the model, the levels).
- From the repository: `cd apps/instrument/visuals/soma-field-operator && npm run start` (an install works: the
  bridge, the tiles on your desktop, the layers you write). Installable as an app from the browser (a PWA).

**The editor.** Neovim is the Soma Machine's editor (MOTHER's `/shell`) and USC's first face: [docs/NEOVIM.md](NEOVIM.md),
a cheatsheet for someone new to it (`HAL usc issues` to start).

## What you see

| Where | What it shows | Described in |
|---|---|---|
| The levels (the elevator, the [T]-Elevator) | 21 levels in the default model (universal-21), from the quantum foam to the observable universe; 31 in the registry (registry/levels, each a two-letter code), all shown by the whole atlas (atlas-31); at each, 4D (the physical row), 8D (the field), 11D (the mind), each row with its claim | README: Runtime contract, Splash-page layers |
| The explorer's stops | the whole person: the body, the brain, thought, the dyad, the score | README: Atriums |
| The tours | guided flights, each step a view and a sentence with its evidence label; the practitioners' tour ends where you add your own | [docs/TOUR-LANGUAGE.md](TOUR-LANGUAGE.md) |
| SETTINGS | every option with its screen reference in the address (`#reading=`, `#thinkers=`, `#book=`, `#dream=`, `#self=`, `#layout=`, `#clock=`: the dual clock; `#hud=bar`, `#aperture=`; `#dock=rail`: every panel a button down the left edge; `#drawer=route`: the path as a flight plan on the right; `#heart=beat`: a poke each heartbeat at the human scale); the USF MODEL (the catalogue as a branch, or the paper's order) | README: The philosophy settings, LAYOUT |
| The hall of philosophers | a door per thinker, as bright as the model reads them; the layers guests have written | README: The philosophy settings |
| The screens and tiles | several windows, a tablet through the relay, the layout as a tree (`tiles.html`), real windows on Windows and Linux | README: Tiles |
| The Engine Room | the relay, the bridge, MOTHER and H-AL; USC: THE MODEL'S STATE (the claims by state, the ledgers, the axioms, the findings; public/model/usc.json from `usc.py app`) | README: MOTHER / H-AL terminal |
| USC (`?screen=usc`) | the Soma Machine as USC's GUI: every claim with its computed state, its document's label and the verdict, filtered by state, document and words (public/model/claims.json from `usc.py app`) | ISS-132 |

## The instrument, on every page

The knobs are not a place: a tab on the right edge of every page (THE INSTRUMENT) opens the seven modes, Safety to
the Pre-verbal, and the weather inside. Moving a knob takes HOLD: the knobs then stand for the modes in every window
and on every page you go to, mid-flight too, and the filters follow them while no score plays; RELEASE gives the modes
back (`instrument-layer.js`; ISS-160, rule 11; `npm run check:instrument`).

## Thoughts as paths

A journey is a route through the levels; a thought is a route too, through concepts (ISS-162). Of the five
phenomena of inner experience, unsymbolized thinking is a definite thought with no words or images: the machine reads
it as a chain from one concept to another, each step a typed relation, no word needed at any step (the Philosophy
book; *Path-Sensitive Transition Dynamics*, "A thought as a path"; an open hypothesis). The stress of moving along it
sits at its end, along the way, or both, and is set on the knobs. Today the thought chamber draws a plan's options as
paths leaving it, the one travelled before grooved and brighter. In the EFB's FLIGHT PLAN, + THOUGHT adds a waypoint
that is a chain from one concept to another (the Any map's OpenCyc concepts, joined through their nearest shared
kind), folded as one waypoint, as an airway is one line of a real plan, and unfolded on a tap; the cockpit flies it in
place, link by link, across the glass. The EFB's MAP is the route map: the profile with the levels for altitudes,
thoughts as airways drawn as heavy as each link's stress, the conditions, a nav log, and PRINT (`npm run
check:thought`).

## Optional: the heart strap

Nothing has to be worn: what a person sets on the knobs is their own report, and that is the instrument. If they
want, a standard Bluetooth heart strap (Polar, Garmin, Wahoo; Chrome
or Edge) adds a measure from outside the report: `heart.js` reads the rate and the beat-to-beat intervals and
estimates heart-rate variability (RMSSD), breathing rate and coherence. Two of the five modes already have inputs this
way: sensory awareness through the microphone, feelings through the strap. The machine uses it today: low variability,
a sign of stress, shakes the explorer's landscape harder (`hrvNoise`), and it lowers the score's safety reading.

That is close to a published result. Barca and colleagues mapped how people move between emotion concepts (by the
curvature of their mouse paths when choosing) and found the map differs with resting heart-rate variability
(Phil. Trans. B 378(1870), 2023, doi 10.1098/rstb.2021.0367). The field model gives a mechanism for that (the body's
state changes the landscape's temperature and coupling), and the machine already acts it out. It can also keep a
record: the knob settings over time held against the strap's readings. With that record, the knobs' reports
could be compared with an outside measure, which is what Varela's neurophenomenology asks of first-person methods:
a research use for those who choose it, not a requirement. The machine is the externalisation instrument with or
without it. The record exists: THE INSTRUMENT's ● RECORD keeps the knobs once a second on every page, and the heart
beside them when a strap is connected; ⇩ SAVE downloads it as JSON (ISS-091). Nothing here is a clinical measure.

## How it is kept true

- **The visualisation contract** (`TTLib/Core/Contract.lean`): every core concept of the theory has a declared view,
  checked in Lean against what the app has (`make -C sherlock contract`).
- **The app audit** (`make -C sherlock app-audit`, ISS-127): every level at 4D, 8D and 11D captured; what the page
  says and what the screen shows (OCR, and measured contrast) checked in Lean: nothing from a higher row leaks into
  a lower one, and each row's claim is on screen.
- **The checks** (`npm run check:*` in the app): settings, mobile, tiles, the window manager, the rooms, and more.

The Soma Machine is a research and teaching instrument. Its body and mind views are models and illustrations,
**not medical advice**.

The other two products: [USF](USF.md), the theory it shows; [USC](SHERLOCK.md), the compiler that checks both.
