# Soma Field Operator

The canonical visual template for the Soma Field Instrument, Hologram World,
projection work, and non-medical field figures.

## Design principles (author, 2026-10-01)

The app is the driving console for the whole programme, not a separate
product. Data comes from `registry/` (see `registry/README.md`).

- **No global level numbering.** Levels are nodes with stable ids; paths are
  graphs over levels; a model (`canonical-5`, `universal-21`, `bird-flock`)
  orders levels and gives them its own coordinates.
- **One name per level.** The app and the Field Atlas use the same label for a
  level; models only order levels.
- **Links both ways.** "More information" lists every document for the
  current level (Atlas plate, papers, book chapters, cheat sheets); documents
  link back through deep links such as
  `https://www.t-theory.org/app/#level=<id>&path=<id>&lens=<id>`, which can be
  printed as QR codes.
- **Readers never see repository paths.** Papers resolve through
  `Dist/PAPERS.yaml` to title and concept DOI; unpublished material resolves to
  its t-theory.org page or "not yet published". Paths appear only in the
  developer view.
- **Screenshots from the app, diagrams into the app.** Atlas figures are
  captured from the app; Atlas diagrams are attached to their level as media.
- **The Monster register.** Every level is explained at three registers:
  `cookie` (for a ten-year-old), `general`, `specialist`. If a level cannot be
  explained to a child, it is not yet understood.
- **Every displayed claim carries a badge** (FORMAL, SOURCED, INTERPRETIVE,
  mapped to the six labels in `docs/agent/THEORY-STATUS.md`). Cross-substrate
  edges never assert literal identity. The T-Theory-off lens shows ordinary 4D
  physics only.

## Names

Sherlock (the checker, and its label in the HUD) is named after Arthur Conan
Doyle's detective, whose stories are in the public domain; the Soma Machine is
not affiliated with the Conan Doyle Estate or with any adaptation, and uses no
imagery from them. The reader personas are our own: the Wizard, the Monster
and its kinds (the Chocolate Biscuit Monster, the Root Monster), MUNCH. A user
may give any layer or persona their own display name in settings; that name
stays in their browser (ISS-066, ISS-070).

## Visual language

- Cyan and hot pink: D1-4 somatic field layers through the whole body
- Gold: D5-7 physical nervous system, including spinal and peripheral electrical pathways
- Green: EMF / Green-function response shell extending around the complete body
- Electric violet: D8 limbic coupling core in the thorax
- Hot pink: D9-11 non-physical cortex/mind field around the physical brain
- Articulated male-coded wireframe: a symbolic field substrate, not anatomy or a clinical claim

The live and exported composition must read in this order: **BODY** (D1-4),
**NERVES** (D5-7), **LIMBIC** (D8), then **MIND** (D9-11). The green EMF
shell makes the causal relation visible: electrical nervous-system activity
produces a whole-body field response. The oversized labels are deliberate
projection and landing-page anchors, not UI decoration.

## Runtime contract

The scene exposes three normalised fields in `[0, 1]`:

| State | Current visual mapping | Future OSC source |
|---|---|---|
| `somatic` | D1-4 lower-body rings, torso field and wireframe opacity | somatic intensity aggregate |
| `limbic` | D8 thoracic core and coupling ring | coupling / limbic aggregate |
| `cognitive` | D5-7 neural tract and D9-11 cortex ring | perception-threshold aggregate |

## Splash-page layers

- **Organism hierarchy**: the default $\sigma=8$ state is the 11D thinking
	human ($M_4 + P_3 + L_1 + C_3$). At $\sigma=6$, the cortex is unavailable
	and the scene shows the 8D feeling organism ($M_4 + P_3 + L_1$). At
	planetary/orbital scales ($\sigma\ge12$), the internal structure is projected
	away into an inert 4D rock/worldline ($M_4$).
- **Hierarchy controls**: the 4D, 8D, and 11D controls are direct projection
	shortcuts: 4D selects the rock/worldline projection, 8D selects the feeling
	organism, and 11D selects the full human/vertebrate mind.
- **Zoom Operator**: selects $\sigma \in \{0,\ldots,19\}$ and updates the
	active substrate label, field spread, $k$, characteristic length $\ell$, mind
	matrix rank $N$, and equation ledger. The operator uses
	$k(\sigma) = k_0 / \Lambda^\sigma$ as its scale-law reference.
- **TIME / ERA**: selects a record from `registry/eras.yaml`, snaps the
	log-time slider to the nearest era, opens the era card, and switches to the
	registry level that best visualises that era. It is off by default; no
	`#era=<id>` means the existing zoom behaviour is unchanged. Era records may
	set `theme` to change the app surface with procedural CSS only: cosmic/current
	neon, earth strata, Egyptian sandstone, Babylonian clay, Greek marble,
	Islamic geometric tiling, medieval illumination, Renaissance notebook,
	Enlightenment copperplate, modern blueprint, present neon, and original
	20th-century art-movement treatments (Expressionism, Constructivism, Bauhaus,
	colour field, Pop Art, and street art). Human-history theme cards include
	sourced "MATHS OF THE ERA" KaTeX worked examples; art-movement cards use
	"IDEA OF THE ERA" notes and generated CSS/SVG geometry only.
- **BRECVEMA / P.N.S.**: reveals the eight mechanism channels -- BrainStem,
	Rhythmic Entrainment, Evaluative Conditioning, Contagion, Visual Imagery,
	Episodic Memory, Musical Expectancy, and Aesthetic Judgement -- converging
	on the D8 limbic coupling core.
- **Cosmic scale**: at $\sigma=19$, the panel shows the current sourced
	relations $\Lambda_\mathrm{USF}=(21/11)H_0^2/c^2$ and
	$\Omega_\mathrm{DM}=3/11$.
- **Mind-body explorer**: the BRAIN route now has THE WAY IN, a schematic
	arterial voyage from the heart through the aorta, carotids, circle of Willis
	and middle cerebral artery into the cathedral stop, with approximate calibre
	labels and OpenStax Anatomy & Physiology 2e credited in `CREDITS.md`.
- **Visual thoughts, PICTURES** (in the CAVE): the bubbles show the programme's
	own figures, avant-garde art, or both. The public art is public-domain
	Kandinsky and Klee from museum open-access files marked CC0
	(`scripts/fetch-public-art.py` writes `public/art/`; each work is in
	`CREDITS.md`). With RICE on, the author's own art books are added too:
	`apps/instrument/mother/art_private.py` extracts them into a folder outside
	every repository, and only the local MOTHER bridge serves them (`/art/`).
- **URETER / stent mode**: the stone sequence keeps a persistent mild stent
	signal while the stent is in, showing curled-end irritation and occasional
	reflux when the bladder empties, without treatment advice, sizes, or settings.

These are visual navigation states for the research model, not medical display
or diagnostic controls.

TouchDesigner can reproduce these same named layers for projection. The Three.js
scene is the portable visual reference and paper-frame exporter.

## Run

```bash
# npm install
cd apps/instrument/visuals/soma-field-operator/
npm run start
```

The `EXPORT FRAME` control writes a PNG from the current canvas state for a
paper or social derivative. Keep the procedural scene as the source of truth.

Deep-link hash keys include `level`, `path`, `lens`, `dim`, `model`, `reader`,
`compare`, `contours`, `styleoff`, `q`, `demo`, `era`, `ui`, `labels`, `eye`
and `hud` (the last two only when not the default).

## The overview: how it fits together

`overview.html` (ISS-100; linked from the opening abstract as FIRST TIME?) draws the
author's desk: the main screen and three tablets beneath it, each a live view of the app
drawn at a real screen's size and shrunk, with a label saying what it is for. Click a
screen to make it big (its controls come back); MINIMISE or Esc puts it back. OPEN ON MY
SCREENS opens the four as windows. The views are opened with `?link=mood`: they share only
the limbic field and the feeling (`phi`, `feel`), never the place, so each keeps its own view
while one slider moves them all. A fresh start (no address of its own) goes, after the
abstract, to the main screen's view: the jellyfish human with the level elevator
(`voyage=human`).

## Tiles: the layout as a tree

`tiles.html` (ISS-143; the Engine Room's WINDOWS links it) lays out views the way a tiling
window manager does. A layout is a tree (`layout-tree.js`): `h(...)` side by side, `v(...)`
stacked, `*2` twice the share, a leaf a view (`cockpit`, `level`, `thought`, `body`, `score`,
`human`, `limbic`, `engine`, `maintenance`) or an outside app (`app:ableton`, `app:obs`,
`app:spaceengine`, `app:nvim`). `tiles.html?wm=v(cockpit,h(level,thought))` puts the outside view
on the top half, the level bottom left and the thought bottom right; the address always holds the
tree, so every layout is a link. ADD puts a view in the row beneath the main tile (the bottom splits
to three); SPLIT on a tile divides it; × closes it; the gutters drag. The same tree has three
renderers: the page itself (PANELS), AS WINDOWS (this browser's windows, placed on this screen),
and TILE MY DESKTOP: MOTHER's bridge (`POST /wm`, `apps/instrument/mother/wm.py`) opens each view
as a browser app window titled `USM · <tile>` and each outside app as itself, and places them all
on this monitor with Win32 (no tiling manager to install; an open window is moved, not opened twice). On Linux
(`mother/wm_linux.py`) i3 is given the tree as its own layout and tiles it; sway and Hyprland have each window placed.
A leaf may live on another device: `h(level,thought@tablet1)`. The tablet opens the Soma Machine once with
`?device=tablet1&relay=<url>&token=<token>` (the relay: `python apps/instrument/mother/relay.py --lan`; the name is
remembered); the tiles page shows that tile as a placeholder and sends it through the relay (a `tile` message), and the
tablet opens the view with its role and link, keeping its relay. AS WINDOWS and TILE MY DESKTOP leave device tiles to it.
A leaf may carry its own tiling, `leaf{tree}`, read only by its owner: `level{h(field*2,v(controls,sherlock))}`
opens the machine with `?inside=`, its panels docked on that tree (`field`, or any name not a panel, left clear for
the canvas; `panels.js` `dockInside`), and `app:nvim{v(chat*2,h(ideas,term))}` starts Neovide laid out by usc.nvim's
`:UscLayout` (TILE MY DESKTOP; `wm.py` takes nothing but a layout tree as the inside).
Checks: `npm run check:wm` (the tree), `npm run check:tiles` (the page).

## CLOCK: the dual clock

CLOCK (SETTINGS, `#clock=dual`, `dual-clock.js`; ISS-127): the level's true period (its `response_time`, 10^-44 s for the
foam to 10^17 s for the cosmic web) beside a tempo an eye can follow (0.4 s to 4 s, log-linear, so a faster level beats
faster), with a live trace of the level's waveform: a sine for what oscillates or orbits, a pulse for what fires or breaks,
a decay for what relaxes (from its `response_time_basis`; a level may name one, `waveform:`). A display option.

## LAYOUT: desktop, tablet, phone

LAYOUT (SETTINGS, `#layout=`, `layout-mode.js`; ISS-132): AUTO picks the form factor from the screen (a phone: short
side under 600 px or under 700 px wide; a tablet: touch and under 1300 px wide; else a desktop), or choose one.
DESKTOP and TABLET are the machine as it was. PHONE shows one thing at a time: the view full screen, the top bar
folded into MENU, and a tab bar along the bottom bringing up one sheet (the stop's CARD, its controls DO, the
LEVELS rail, WHERE you are, or any open panel), every target at least 44 px. Check: `npm run check:mobile`
(Pixel 7 upright and on its side, iPad Pro 11, a desktop: nothing fixed off the screen, the cover, one sheet per
tab, the targets).

**Installable, offline.** The built machine is a PWA: `public/manifest.webmanifest` (its name, its icons in
`public/icons`) and `public/sw.js` (the page and its model from the network when there is one, kept for offline; the
hashed assets from the cache). Chrome, Edge and Android offer INSTALL; on iOS, Share > Add to Home Screen. The service
worker is registered by the built machine only, in its own window. Check: `npm run check:pwa` (builds, then the
manifest, the worker in control, a reload with the network off).

## The philosophy settings: READING, DREAM, HALL

Each is a select in SETTINGS with its own hash (the screen reference), and each choice is declared in the
visualisation contract (`TTLib/Core/Contract.lean`), so Lean decides that the app shows it (ISS-142).

- **READING** (`#reading=`): which reading of the field equation the gravity question draws: BY REGIME (both, the
  default: the programme's reading, `Core.programmeReading`, decided 9 Dec; one equation, the oscillating profile a
  disturbance faster than kv, the screened one slower or static: `TTLib.Chapters.Reading.regime`), UNDECIDED (both, the
  edition of 28 Nov to 9 Dec), SCREENED (∇² − k²: e^(−kr)/r),
  OSCILLATING (∇² + k²: cos(kr)/r), BY LEVEL (each level its own, read off its equation: `TTLib.Chapters.Reading.floorForm`;
  gravity's levels k = 0, where both coincide).
- **DREAM** (`#dream=`, `dream.js`): idea (2). STATE, the whole machine dreams (a warm veil, attractors rising
  and blending); DRIFT, the same after 45 s alone, any touch wakes it; LENS, the level read as a dream
  (interpretive); PLACE, the dream room (metaballs rising through a porous surface, the level's words floating
  up; WAKE or Esc).
- **HALL** (`#thinkers=`, `hall.js`; not `hall=`, the explorer's atrium): idea (7), the hall of philosophers, from the model (`TTLib.Machine.Hall`, exported to
  `public/model/hall.json` by `make -C sherlock usm-data`): a door for each thinker on the philosophy band, lit
  as bright as the claim the model reads in them (a dark door: a thinker not yet read). THE HALL is a 3D corridor
  (arrows or the wheel to walk, click a door), THE MAP the same quietly, with YOUR PHILOSOPHIES: star a thinker,
  or add your own (kept on this machine; not in the model until written in an install). LENS (`#thinkers=lens`):
  each level read through your philosophies, a line per starred thinker (the readings rest on the lit doors' theorems:
  Spinoza's parallelism, Kant's appearance, Cantor's nesting, Gabriel's zoom, Heraclitus' kernel, Aristotle's tensor;
  an unread thinker in the book's words), interpretive.

- **BOOK** (`#book=`, `book.js`): idea (9), the book as an impulse: the philosophy volume's chapters 4 and 19,
  paragraph by paragraph (`public/model/impulse.json`, `scripts/impulse.py`, run by `npm run generate`), each an
  impulse as strong as its evidence labels. SIDE: the paragraph crossing the reading line pokes the field (your
  scrolling is time); CINEMA: it plays itself; FOLLOW: the scene opens the paragraph naming its level. Above the
  text, J(t) and the response φ = K * J, live.
- **SELF** (`#self=nest`, `self-model.js`): idea (5), the machine inside itself: a live copy in a frame, which holds
  another, smaller; the copies stop at the second floor and the last frame is empty, saying why (no floor holds the
  whole of itself, `nest_maps_not_territory`). Not stored: two copies are two whole machines.

Check: `npm run check:settings` (each choice through its select: the hash and what it shows; `--idle` also
waits out DRIFT).

## Atriums: the hub standard

Every elevator exit opens into an atrium, a hub with routes going off it (ISS-103). The first is
the brain's great hall (`atrium3d.js`, GREAT HALL at the brain stop, `hall=1`), and the
author made its style the standard for all of them; the second is the heart's left atrium (THE
HEART at the body stop: the mitral valve and its strings, red cells, the walls beating). A click's
arrival at those stops, and the elevator's STEP OUT, open in the atrium; a link keeps its view.
The style: a vaulted place seen from inside, dark
stone raised by fractal noise with thin neon veins (pink above, blue below), the glow rising
with Φ and the walls folding when it is high; light falling from above; the level's own anatomy
hanging and crossing in it; drifters and motes; glowing doorways named with a line under each,
a click gliding through; the elevator at the entrance; POKE a pulse across the stone. Anatomy
for the route, sci-fi for the look.

## SNAP: somagrams for A Gallery of Thoughts

In the mind-body explorer, SNAP (or S) saves the moment as a somagram (ISS-097): the picture
as it is on the screen (full screen on a 4K display gives 3840 wide; no labels, Shift+S keeps
them) and a JSON file with its [T]-stop, the field's reading when it was taken (the address,
the stop, Φ, the dimension, the score's seven feelings as they were). SNAP + SAY (or V) then
listens for up to 8 s and what you say becomes the caption (`said`); the recognition is the
browser's (Chrome sends the audio to Google, Edge to Microsoft). Chrome and Edge ask once per
session for a folder: choose `bld/gallery/snaps`; elsewhere the files go to Downloads.
`python lib/art/gallery.py OUT --snaps` lists them as plate lines for `registry/gallery.yaml`.

The mind palace answers FX: up to Φ = 0.5 it is as it was; above, the halls light in the
programme's pink and blue, the fog thins, coloured motes fill the hall and placed thoughts
glow.

## Maintenance deck

Open `?screen=maintenance` (or ROLE until MAINTENANCE) for a static H-AL admin
deck. `registry/reminders.yaml` is baked into `generated/app-data.js`; the
browser stores only done/snooze state in localStorage.

## MOTHER / H-AL terminal

The MOTHER panel has `CHAT` and `SHELL` tabs. `CHAT` keeps the MOTHER/H-AL
persona switch and COMPARE mode, adds per-persona local prompt history
(`Up`/`Down`), and tab-completes slash commands plus generated level, question,
and era ids. Use `/help`, `/persona mother|hal`, `/compare on|off`, `/clear`,
and `/shell`.

The `SHELL` tab connects to the local bridge only when
`apps/instrument/mother/mother.local.json` contains `"shell": true`. It opens
Git Bash by default, offers the mother venv Python profile, and shows Neovim
only when `nvim` is already installed. MOTHER answer code blocks get a
`RUN IN SHELL` button that switches tabs and pastes the command without
pressing Enter.

## Cockpit vocabulary

The glass cockpit is the app's design vocabulary for the film and the score (ISS-075),
in generic terms only (PFD, MFD; no product names):

| Cockpit | The Soma Machine |
|---|---|
| Route plan | the film's score graph: phases as legs, thresholds as waypoints |
| Vertical profile | the trajectory over story-time |
| Speed tape | velocity (`kv`) |
| Altitude tape | depth (pre-verbal) |
| Attitude | the balance of safety and fear |
| Engine strip | heart rate, HRV, breathing (the chest strap) |
| Crew alerting | red WARNING (a freeze attractor near), amber CAUTION (heart rising), ADVISORY (a threshold in two minutes) |
| Terrain awareness | the energy landscape ahead ("deep basin ahead") |
| Synthetic vision | the viewer's version on the screen beneath (A/B, ISS-069) |
| Flight director | the score's target (the white ticks) |
| Autopilot panel | autopilot, co-pilot, manual (ISS-074) |
| Traffic | the other viewer in the twin view, or the dyad |
| Checklists | before a viewing: strap on, lights down, touch the page |

## Voice

`voice.js` speaks MOTHER, H-AL, tours and the Maintenance deck's briefing. RICE's VOICE
(engine room, `rice.js` `voiceStyle`) chooses how: **MS** (default), the browser's voices
with Microsoft's Natural ones first where the browser has them (Edge's online Natural
voices, Windows 11's installed ones); **H-AL**, H-AL in his Piper voice through the MOTHER
bridge with the HAL effect (a little lower and slower, a soft top, a small room; WebAudio),
MOTHER staying Natural. Without the bridge H-AL falls back to the browser voice.

## SCRIBE

`scribe.js` (ISS-079): the programme's papers, books and Lean in a read-only
reader with vim keys (CodeMirror 6 and `@replit/codemirror-vim`, loaded on
first open). `` ` `` or the SCRIBE button opens it, also beside the explorer;
`:q` closes it. `:e <name>` opens a file (fuzzy), `gd` on a Lean name flies to
its tower in the city of code, `gs` flies to the stop the section is about,
`]d` and `[d` step through Sherlock's findings. `npm run generate` copies the
sources to `public/scribe/` (git-ignored) and bakes the file list and
`bld/sherlock/ledger.txt` into `generated/app-data.js`. No bridge needed: it
works in the browser, the multi-screen windows and the VS Code extension.

## Panel window manager

Every major overlay has a neon title bar: drag it to move, use the corner grip
to resize, and dock/minimise it to the lower-left activity strip. Dock buttons
restore panels; `RESET LAYOUT` clears saved positions from local storage.

- `H`: toggle Clean Mode (hide panels, dock, DOM labels, HUD strips; world
  labels are off by default).
- `L`: while in Clean Mode, toggle world labels back on/off for diagnostics.
- `Esc`: exit Clean Mode.
- `#ui=clean`: open directly in Clean Mode for captures/presentation; implies
  `labels=off` unless `labels=on` is explicitly present.
- `#labels=off`: also hide the core built-in world-space label sprites.

`npm run capture -- --clean` appends `ui=clean&labels=off` to captured URLs
without changing normal capture defaults.

## The eye and the HUD

`eye.js` (ISS-127). The author: "I have climbed, but my eyes are still the size they were ... when we
change the zoom, we should feel that we *are* that size" (20 Oct), and "is the zooming different to
just putting myself somewhere" (21 Nov). A point camera has no size, so a zoom and a move look the
same. Two settings in FIELD CONTROLS, saved, and in the hash when not the default:

- **EYE**: `human` (default): while a zoom is under way the viewer is still the old size, peering at
  the new scale through an aperture (a microscope going down, a telescope going up): the field of
  view narrows to 40% and a round vignette closes over the 3D view; both open as the zoom arrives.
  `pinhole`: the plain point camera. Only a zoom (the ZOOM OPERATOR, the elevator, the transport)
  peers; a link jumps, like putting yourself somewhere.
- **HUD**: a panel, SpaceEngine-style: `scale` (default: the level and its evidence label, σ, ℓ, its
  NOW, the level's response time said as a person would, and the eye's mode, REMOTE APERTURE or
  CO-MOVING), `flight` (the camera's heading, pitch, roll and field of view), `both`, or `off`.

## Atlas anchor API

Atlas callouts use `renderers/lib/anchors.js`, a level-keyed registry of named
world-space parts with a short label and one-line caption. In development and
capture runs, `window.__somaAnchors()` returns the active level, lens,
dimension, viewport, and projected screen positions for those anchors, with a
`visible` flag that is false when the anchor falls outside the camera or under
a visible panel. `scripts/capture.mjs --only atlas-plates` records that JSON
beside the clean 4D, 8D, and 11D images for `Part2/book/field-atlas/scripts/plates.py`.

## Dimension dynamics demos

On `level=human-vertebrate`, `level=dyad`, or `level=cellular-synaptic` with
`T-THEORY: ON`, the 4D/8D/11D hierarchy buttons now change the POKE behaviour,
not only the image.

- 4D: POKE drives a damped baseline response that rings down to rest.
- 8D: POKE integrates the low-dimensional Langevin double well
  `gamma e_dot = -grad H(e) + sqrt(2D) xi(t) + J(t)` with the P10 exponential
  memory kernel; weak limbic settings return to calm, strong settings flip and
  stay in the high-arousal basin, and a second poke reports the changed
  response.
- 11D: POKE/entry replays the P2 QUANT-EXP-1 simulated tunnelling panel:
  classical cold `0/48` reach vs quantum anneal peak Awe-dominant probability
  about `0.408`. The panel is labelled `simulated` and carries the
  `THEORY-STATUS.md` caveat.
- DYAD: the STATE panel uses the two-oscillator Adler/Kuramoto form
  `phi_dot = Delta_omega - 2 kappa sin(phi)`. 4D has `kappa=0` drift, 8D is
  below `kappa_min=Delta_omega/2` and counts phase slips, and 11D exceeds the
  threshold so a poke knocks the pair out and the display reports re-lock time.
- CELLULAR-SYNAPTIC: the STATE panel uses a passive cable/leaky membrane
  baseline plus leaky integrate-and-fire spike threshold. 4D decays
  subthreshold, 8D spikes then suppresses an identical second poke during the
  refractory period, and 11D draws the spike as a next-level transition.

Dyad and cellular thresholds are standard sourced science; the [T]-Theory note
is only that they share the same source-kernel-threshold-response grammar as
the human-level demo.

## Data architecture freeze

Read this README before changing the Operator. The app is now frozen against
new hard-coded theory, publication, scale, route, equation, G-ID, or claim
tables in JavaScript. The existing hand-authored tables are migration debt,
not a pattern for new work.

Authority remains outside the browser bundle:

| Source | Owns |
|---|---|
| `Dist/PAPERS.yaml` | Publication metadata, domain-book G-IDs, HUD equation/operator/invariant/observable fields |
| `operator-theory.yaml` | Operator routes, visual contracts, scale transitions, and claim boundaries |
| Paper Markdown and Lean proofs | Scientific prose, equations, and formal-proof status |

The next implementation phase adds `make operator-generate`. It must validate
those source files and emit one generated app-data module. Browser JavaScript
may contain reusable renderers, controls, and a stable renderer registry such
as `renderers['quantum-foam']`; it must not copy the authority data. Missing
renderer IDs must appear as explicit placeholders and in a generated coverage
report. This boundary supports finite and unbounded path catalogues without
expanding control logic.
