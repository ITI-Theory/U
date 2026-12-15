---
title: "[T]-Theory: Astrophysics and Cosmology"
subtitle: "The Missing Book: Gravity Against the Grammar"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "2026"
lang: en-GB
bibliography: ../../paper/bibliography.bib
csl: ../../paper/apa-7th.csl
abstract: |
  The programme's dial runs from the Planck length to the cosmic web, and its fifteen domain books cluster in the
  middle: the brain, the body, the city. This book covers the levels none of them covers: planets and their orbits,
  stars, compact objects, galaxies and their haloes, clusters, filaments and the observable universe. Its spine is the
  comparison the programme owes its readers: at each level, the standard physics beside the programme's response
  grammar, with a verdict on what the grammar adds, what it borrows and where it fails. Gravity itself is borrowed:
  the Physics volume proved Newton's law to be the grammar's massless response and refuted the reading of the zoom as
  gravity's mass. This book begins by checking the dial's own data at the cosmic end. Each level records a length and a
  response time, and each level has a law that ties them. Three levels pass and two fail: at the orbital system's
  recorded length a solar-mass orbit is more than a hundred times shorter than its recorded year, and at the stellar
  level's recorded length a star's dynamical time exceeds its recorded five-minute oscillation a thousandfold. Tests on
  public data, registered before their data are seen, follow: black-hole ringdowns, galactic rotation curves,
  the gravitational-wave background, stellar oscillations, the dark sector and the cosmic web. The intended reader is
  an astrophysicist or cosmologist who wants to see, level by level, what the programme claims at their scales and how
  those claims fare.
---

# Introduction: the missing book

The programme describes one response grammar across twenty-one levels, from quantum foam to the cosmic web. Every response is a source acting through an operator, under a boundary, read at an observable through a propagator, the Green's function. Its fifteen domain books test that grammar where their authors' fields live. Physics covers the small end and the cosmological budget. The neuroscience, clinical, social and legal volumes cover the middle. Geophysics reaches the planet. Above the planet, the dial goes on for twenty decades of length, and no book follows it.

That gap matters for two reasons. The first is coverage. A thesis about every level should be tested at every level, and the levels above the planet are where physics is most mature, where the grammar meets its strongest competitor. The second is shape. Penrose's catalogue of the equations of physics, indexed level by level in the programme's registry, is dense at the two ends of the dial and sparse in the middle. The programme's own ledgers are the reverse, crowded at the middle levels and thin at the ends. Mature physics lives where the programme has said least. This book takes the programme to where the competition is hardest `interpretive`.

The method is the series'. Each claim carries an evidence label. Each test is registered before its data are downloaded, and the verdict is decided by Lean's kernel from the data as recorded. Failures are reported in full. Three commitments are specific to this book. Gravity is borrowed, not derived: general relativity is Einstein's and is being formalised in Physlib, the physics library the programme's Lean imports, and this book cites it as physics has it. The cosmological budget, the programme's eleven-dimensional partition of dark energy, dark matter and baryons, was tested in the Physics volume against the latest surveys and is cross-referenced here, not re-argued. And where the grammar merely restates standard physics, the verdict says so. Restating it is not adding to it.

# Gravity against the grammar, level by level

This chapter is the book's spine: the comparison the author has long asked for. For each level above the planet it sets the standard law beside the grammar's reading and gives a verdict. The verdicts use four words. *Native*: the standard physics already is a Green's-function response problem, and the grammar describes it correctly without adding to it. *Borrowed*: the physics is not a response problem, or not a linear one, and the programme takes it as physics has it. *Refuted*: a programme claim at that level failed a test. *Open*: a claim is stated and not yet tested.

**Planetary (level 11).** Earth rings after a great earthquake. Its free oscillations, the longest with a period of about fifty-four minutes, are the normal modes of an elastic sphere. They are the poles of the elastic Green's function, and seismology computes them that way. The Geophysics volume tests the grammar here. Verdict: native.

**Orbital system (level 12).** The planets move under Newton's inverse-square force. The Physics volume proved that the grammar's static response to a point mass with zero mass parameter is Newton's $1/r$ (`Physics.GravityJudge`) `kernel-verified`. It also refuted the reading in which the zoom's wavenumber at each level is gravity's mass: at the orbital level that mass would cut gravity off at about sixty metres `empirical-result`. Gravity's strength, Newton's constant, and its sign are inputs to the grammar, not outputs. Verdict: native in form, borrowed in substance, and one programme reading refuted.

**Stellar (level 13).** A star's structure is set by hydrostatic equilibrium and nuclear burning, which are not response problems. A star's oscillations are. The Sun's five-minute p-modes and the oscillations Kepler and TESS measure in thousands of stars are the normal modes of the star's acoustic cavity. Their spacing is the inverse of the sound's crossing time, and their envelope peaks at a frequency set by surface gravity and temperature. Verdict: borrowed for structure, native for oscillation. A registered test on asteroseismic catalogues is planned.

**Compact objects (level 14).** A black hole formed in a merger settles by ringing down. In the linear regime after the merger, the gravitational-wave signal is a sum of quasinormal modes: damped oscillations at complex frequencies that are the poles of the Green's function of the equation for small perturbations of the final black hole [@leaver1985analytic; @berti2009quasinormal]. Their frequencies and damping times depend only on the hole's mass and spin, which is a test of general relativity that LIGO, Virgo and KAGRA carry out on every loud event. The grammar's description of a ringdown, a response read at its poles, is therefore exact, and it is general relativity's, not the programme's. The merger itself is nonlinear and is borrowed whole. Verdict: native in the ringdown, borrowed in the merger. A registered test on published ringdown measurements is planned. Its question is whether the grammar adds anything beyond restating the Kerr spectrum, such as the quality factors the programme uses at other levels.

**Galactic disc and halo (levels 15 and 16).** Stars in the outer parts of spiral galaxies orbit faster than the visible matter can hold them. Newton's Green's function applied to the visible matter fails. Physics answers with dark matter, a halo of unseen mass, or with modified dynamics at low accelerations. The programme identifies dark matter with the vacuum of its spatial sector and predicts that it is pressureless, does not interact except by gravity, and will never be detected directly. That identification says nothing about how a galaxy's rotation follows from its visible mass, which is the regularity the rotation-curve data show most sharply. Verdict: borrowed. No programme claim is yet stated at these levels that the data could test. A test is planned on SPARC's 175 rotation curves, but only once the programme states what it predicts there `open-hypothesis`.

**Galaxy clusters (level 17).** Clusters are weighed by their hot gas, their galaxies' speeds and the lensing of background light, and all three find dark matter. In colliding clusters the dark matter passes through with the galaxies while the gas is slowed. The programme's claim that its dark matter does not interact except by gravity is consistent with the published limits from such collisions. Being consistent is not a test, because cold dark matter makes the same prediction. Verdict: borrowed.

**Filaments, the observable universe and the cosmic web (levels 18 to 20).** On the largest scales, small density perturbations grow under gravity against the expansion. In linear theory each mode's growth is the response of a second-order equation, the grammar's territory again, and the web of filaments and voids is its nonlinear continuation. The programme's claims here are its cosmological budget. The Physics volume tested them. The matter share of seven twenty-seconds passed against the cosmic microwave background alone and failed against the combination with the latest baryon acoustic oscillations. The split of dark matter and baryons failed by more than five standard deviations each (`Physics.SkyJudge`) `empirical-result`. Verdict: native in linear growth, refuted in the budget's split.

The table is plainer than the thesis it serves. At most levels above the planet the grammar is either already physics' own language, ringdowns, oscillations and linear growth, or it is silent and borrows. Where the programme made its own claims, about the zoom as gravity's mass and about the budget's split, they have failed. What it might add is the subject of the tests that follow. The first is a check on the programme's own map `interpretive`.

# The dial at the cosmic end, checked

The programme's dial records, for each level, a length and a response time: the size of the level's typical structure and the time its typical response takes. At the cosmic end each level also has a law tying the two. An orbit's period follows from its size and the central mass by Kepler's third law. A star's oscillation periods are a few times shorter than its dynamical time, the time a body takes to fall across it. A galaxy's rotation period is its circumference divided by its circular speed. A cluster's crossing time is its size divided by its galaxies' speeds. The universe's age and size are set by the Hubble constant. The dial's own pairs can therefore be checked against the physics of their levels. The check is a computation, not a test on new data: it uses the values the programme already holds, read from its Lean model, and standard constants.

The constants are the Sun's gravitational parameter as fixed by the International Astronomical Union [@prsa2016nominal], the Milky Way's circular speed near the Sun, about 230 kilometres a second [@eilers2019circular], a rich cluster's velocity dispersion, about a thousand kilometres a second, and Planck's value of the Hubble constant, 67.4 kilometres a second per megaparsec [@planck2018cosmology]. Lean's kernel decided each comparison from the recorded values (`AstrophysicsCosmology.Dial`) `kernel-verified`.

Three levels pass. At the galactic disc's recorded length one rotation at 230 kilometres a second lies within a decade of the recorded response, about two hundred million years. At the galaxy cluster's recorded length the crossing time at a thousand kilometres a second lies within a decade of the recorded response. The Hubble length and the Hubble time lie within a decade of the observable universe's recorded length and response.

Two levels fail. The orbital system records a length of $10^9$ metres and a response time of one year. At $10^9$ metres from a solar mass, an orbit takes less than five hours. That is more than a hundred times shorter than the recorded year. A one-year orbit about the Sun needs a radius more than fifty times larger, the astronomical unit, about $1.5 \times 10^{11}$ metres. The stellar level records a length of $10^{11}$ metres and the Sun's five-minute oscillation as its response. At $10^{11}$ metres a solar mass's dynamical time is about a month, more than a thousand times the recorded response. A star that size, with a radius about a hundred and fifty times the Sun's, would oscillate over days. Five-minute oscillations belong to a star the Sun's size, about $7 \times 10^8$ metres.

The two failures look like a swap of scales. Each response describes the other level's natural length: the year belongs to $10^{11}$ metres, and the five minutes belong to something under $10^{9}$. Either the lengths were assigned to the wrong level, or each level's response was taken from a different object from its length. The dial's ordering by length would change if they were corrected. This book does not correct them, because the dial's values are the programme's placement and are the author's to change. It reports the inconsistency and the evidence for it, and the levels' entries in the model will be revised, or their mismatch disclosed, before release `interpretive`.

The check also says something about the dial as a whole. Where a level's physics is simple and its law well known, the programme's recorded pair agrees with it in three cases of five. The dial is not a fit to these laws: its lengths and times were assigned level by level from descriptions of typical objects. Its agreement at the galactic, cluster and cosmic scales is a modest point in its favour. Its failures at two adjacent levels show that the dial has not been checked against physics before, and now it has been.

# What this book will test

The levels above are where the programme has said least and physics has said most. The tests to come are chosen so that each could fail and each says something about the grammar beyond restating physics. Each will be registered in the programme's issue file before its data are downloaded.

- **Ringdowns.** From the published ringdown measurements of the loudest binary black-hole mergers, the quality factor of the fundamental mode, the number of oscillations it rings before fading, compared with the Kerr prediction from each remnant's mass and spin, and with the quality factors the programme uses at other levels.
- **Rotation curves.** From SPARC's 175 galaxies, the relation between the acceleration the visible matter supplies and the acceleration observed. This test waits for the programme to state what its dark-matter identification predicts there; without a prediction there is nothing to register.
- **The gravitational-wave background.** From the pulsar-timing arrays' reported background, whether its spectrum is the response of a population of supermassive binaries, as physics expects, or carries a scale the programme's dial would assign.
- **Stellar oscillations.** From asteroseismic catalogues of red giants, whether the scaling of oscillation frequency with density follows the cavity law across the population, and whether the dial's stellar level, corrected, sits where the stars are.
- **The cosmic web.** From galaxy surveys, whether the web's statistics carry a preferred scale at the dial's filament level.
- **The two bathtubs.** The figure that motivates this book, computed in the programme's Lean from the Penrose catalogue and the books' ledgers: where physics' equations lie on the dial, and where the programme's claims lie.

# Evidence Ledger

| Claim | Label | Source |
|---|---|---|
| With no mass the grammar's static response is Newton's $1/r$; gravity's strength and sign are inputs. | `kernel-verified` | `Physics.GravityJudge` |
| The zoom's wavenumber is not gravity's mass: at the orbital level it would cut gravity off at about sixty metres. | `empirical-result` | `Physics.GravityJudge` |
| Two cosmic levels' recorded lengths do not fit their recorded responses by their own physics (orbital system, stellar). | `kernel-verified` | `AstrophysicsCosmology.Dial` |
| The galactic disc, galaxy cluster and observable universe fit their recorded responses within a decade. | `kernel-verified` | `AstrophysicsCosmology.Dial` |
| Ringdowns are sums of quasinormal modes, the poles of the perturbation equation's Green's function; the grammar's description is general relativity's. | `sourced` | Leaver 1985; Berti, Cardoso and Starinets 2009 |
| At most levels above the planet the grammar is physics' own language or silent; its own claims there (the zoom as mass, the budget's split) have failed so far. | `interpretive` | Gravity against the grammar |

## The ledger against the model {.unnumbered}

Each row of the Evidence Ledger: its labels against the state the Lean model computes for it (`TTLib.Books.AstrophysicsCosmology`). Generated when the book is built: nothing in this table is typed.

The two columns answer different questions. For a computation or a test on data, the model's `kernel-verified` means the proof checker decided it from the values as recorded; the label says what kind of evidence that is.

::: {.model-ledger ledger="TTLib.Books.AstrophysicsCosmology.ledger"}
:::

The registered predictions that failed, as the model records them (generated):

::: {.model-refuted modules="TTLib.Books.AstrophysicsCosmology."}
:::
