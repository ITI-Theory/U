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

The method is the series'. Each claim carries an evidence label. Each test is registered before its data are downloaded, and the verdict is decided by Lean's kernel from the data as recorded. Failures are reported in full. Three commitments are specific to this book. Gravity is borrowed, not derived: general relativity is Einstein's and is being formalised in Physlib, the physics library the programme's Lean imports, and this book cites it as physics has it. The cosmological budget, the programme's eleven-dimensional partition of dark energy, dark matter and baryons, was tested in the Physics volume against the latest surveys and is cross-referenced here, not re-argued. And where the grammar merely restates standard physics, the verdict says so. Restating it is not adding to it. The levels above the planet are where a new theory is tested hardest: Einstein waited years for the eclipse that tested his. If the programme's grammar holds here, it adds something to the best-tested physics there is; if it fails here, the failure is found where it is easiest to see. Either outcome is worth having `interpretive`.

# The two bathtubs

Where on the dial does physics have its equations, and where does the programme have its claims? Both can be counted. The programme's registry indexes Roger Penrose's *The Road to Reality*, a survey of the mathematics of physics, chapter by chapter: thirty-four chapters, sixty-two key equations, each chapter assigned to the levels its physics concerns. The level assignment is the catalogue's, not Penrose's, and is disclosed as such. The fifteen domain books each have a ledger of claims and a sheet naming the levels they work at. Spread each chapter's equations evenly over its levels, and each book's ledger rows evenly over its levels. That gives two densities for each of the Atlas's thirty-one levels, ordered from the smallest to the largest. The proof checker computes both from the catalogue and the ledgers, nothing typed, and compares the thirds of the Atlas: the ten smallest levels, the eleven in the middle and the ten largest (`AstrophysicsCosmology.Bathtubs`). The ledgers' sizes are read from the model's own export, recorded like a dataset, so the result is the kernel's computation from recorded counts `empirical-result`.

| Third of the Atlas | Penrose's equations per level | The books' claims per level |
|:--|--:|--:|
| Smallest ten (quantum foam to the animal swarm) | 3.4 | 29.1 |
| Middle eleven (the bird to the civilisational and solar) | 0.9 | 34.0 |
| Largest ten (the orbital system to the cosmic web) | 1.6 | 7.4 |

Physics is a bathtub. Penrose's equations are dense at the small end, where quantum theory and particle physics live, and rise again at the large end, with relativity, black holes and cosmology. The middle, from organisms to societies, has almost none, even though the Atlas, which orders levels by their smallest length, puts the planet and the compact objects, which begin at a few kilometres, in the middle third too. The programme is the other way round, but not symmetrically. Its claims are densest in the middle third and almost as dense in the smallest, which in the Atlas's ordering includes cells, circuits and the brain. In the largest third they fall to less than a third of the smallest's density and less than a quarter of the middle's. Most of what the largest levels do get comes from the Physics volume, whose ledger is spread over its eleven levels; Formal Mathematics and the Gateway, which cover the whole Atlas, add a little.

The figure explains two things. It explains why the programme could produce so much so fast: it worked where physics has written least, the levels of the mind, the body and society, where a response grammar meets little established competition. And it explains why this book was missing. The largest levels are where physics is densest after the quantum end, and where the programme had said least. The tests in the chapters that follow are aimed at that gap. The counts carry the catalogue's level assignment and the books' sheets, both the programme's own, and they change as the books grow `interpretive`.

# Gravity against the grammar, level by level

This chapter is the book's spine: the comparison the author has long asked for. For each level above the planet it sets the standard law beside the grammar's reading and gives a verdict. The verdicts use five words. *Native*: the standard physics already is a Green's-function response problem, and the grammar describes it correctly without adding to it. *Borrowed*: the physics is not a response problem, or not a linear one, and the programme takes it as physics has it. *Held*: a programme claim at that level passed a registered test. *Refuted*: a programme claim at that level failed a test. *Open*: a claim is stated and not yet tested.

The whole comparison fits in one table. Its rows are the programme's model of the spine (`AstrophysicsCosmology.Spine`): each level's standard equation and the grammar's beside it, both cited from the library's catalogue of equations, a verdict, and the claims that back the verdict where a test or a proof decided it. The table and its tally are drawn from that data when the book is built; nothing in them is typed. The paragraphs after it take the levels one at a time.

{{Spine}}


**Planetary (level 11).** Earth rings after a great earthquake. Its free oscillations, the longest with a period of about fifty-four minutes, are the normal modes of an elastic sphere. They are the poles of the elastic Green's function, and seismology computes them that way. The Geophysics volume tests the grammar here. Verdict: native.

**Orbital system (level 12).** The planets move under Newton's inverse-square force. The Physics volume proved that the grammar's static response to a point mass with zero mass parameter is Newton's $1/r$ (`Physics.GravityJudge`) `kernel-verified`. It also refuted the reading in which the zoom's wavenumber at each level is gravity's mass: at the orbital level that mass would cut gravity off at about sixty metres `empirical-result`. Gravity's strength, Newton's constant, and its sign are inputs to the grammar, not outputs. Verdict: native in form, borrowed in substance, and one programme reading refuted.

{{Scene einstein-wireframes | THE COSMOS | Einstein's spacetime wireframe around a mass beside the grammar's: the massless static response bends the same way; then give the grammar the zoom's mass and watch gravity cut off before the first planet's orbit, the reading the Physics volume refuted}}

**Stellar (level 13).** A star's structure is set by hydrostatic equilibrium and nuclear burning, which are not response problems. A star's oscillations are. The Sun's five-minute p-modes and the oscillations Kepler and TESS measure in thousands of stars are the normal modes of the star's acoustic cavity. Their spacing is the inverse of the sound's crossing time, and their envelope peaks at a frequency set by surface gravity and temperature. Verdict: borrowed for structure, native for oscillation. A registered test on asteroseismic catalogues is planned.

**Compact objects (level 14).** A black hole formed in a merger settles by ringing down. In the linear regime after the merger, the gravitational-wave signal is a sum of quasinormal modes: damped oscillations at complex frequencies that are the poles of the Green's function of the equation for small perturbations of the final black hole [@leaver1985analytic; @berti2009quasinormal]. Their frequencies and damping times depend only on the hole's mass and spin, which is a test of general relativity that LIGO, Virgo and KAGRA carry out on every loud event. The grammar's description of a ringdown, a response read at its poles, is therefore exact, and it is general relativity's, not the programme's. The merger itself is nonlinear and is borrowed whole. Verdict: native in the ringdown, borrowed in the merger. A registered test on published ringdown measurements is planned. Its question is whether the grammar adds anything beyond restating the Kerr spectrum, such as the quality factors the programme uses at other levels.

**Galactic disc and halo (levels 15 and 16).** Stars in the outer parts of spiral galaxies orbit faster than the visible matter can hold them. Newton's Green's function applied to the visible matter fails. Physics answers with dark matter, a halo of unseen mass, or with modified dynamics at low accelerations. The programme identifies dark matter with the vacuum of its spatial sector and predicts that it is pressureless, does not interact except by gravity, and will never be detected directly. That identification says nothing about how a galaxy's rotation follows from its visible mass, which is the regularity the rotation-curve data show most sharply. Verdict: borrowed for the halo. The chapter on rotation curves then gives the programme a claim of its own here, an acceleration scale taken from the Hubble rate, and it held on SPARC's galaxies `empirical-result`.

**Galaxy clusters (level 17).** Clusters are weighed by their hot gas, their galaxies' speeds and the lensing of background light, and all three find dark matter. In colliding clusters the dark matter passes through with the galaxies while the gas is slowed. The programme's claim that its dark matter does not interact except by gravity is consistent with the published limits from such collisions. Being consistent is not a test, because cold dark matter makes the same prediction. Verdict: borrowed.

**Filaments, the observable universe and the cosmic web (levels 18 to 20).** On the largest scales, small density perturbations grow under gravity against the expansion. In linear theory each mode's growth is the response of a second-order equation, the grammar's territory again, and the web of filaments and voids is its nonlinear continuation. The programme's claims here are its cosmological budget. The Physics volume tested them. The matter share of seven twenty-seconds passed against the cosmic microwave background alone and failed against the combination with the latest baryon acoustic oscillations. The split of dark matter and baryons failed by more than five standard deviations each (`Physics.SkyJudge`) `empirical-result`. Verdict: native in linear growth, refuted in the budget's split.

The table is plainer than the thesis it serves. At most levels above the planet the grammar is either already physics' own language, ringdowns, oscillations and linear growth, or it is silent and borrows. Where the programme made its own claims, about the zoom as gravity's mass and about the budget's split, they have failed. What it might add is the subject of the tests that follow. The first is a check on the programme's own map `interpretive`.

# Pokes at the largest scale

## The blue rubber ball

The author's picture of the universe, which opens a tour of the Soma Machine, is a solid blue rubber ball. Cut it anywhere and it is still blue: the field is defined at every point. The crystals in the rubber, the bits that make it heavy, are not foreign objects held in place by wires; they are made of the rubber itself. That is standard physics stated plainly. In quantum field theory a particle is an excitation of its field, not a thing added to it, and the field comes first.

The ball replaces an older picture, the rubber sheet of popular gravity, where a heavy ball dents a stretched membrane and smaller balls roll towards it. The sheet is two-dimensional and needs an outside: it explains gravity by a dent that only gravity, pulling down from beneath the sheet, could make. The ball needs nothing beneath or outside it. It is three-dimensional, and everything that happens in it happens within it.

The picture has three limits, agreed when it was first proposed, and each becomes a section of this chapter. Strike the ball and it rings: what is a strike at the largest scale, and what is the ring? Rubber suggests a medium at rest, a preferred frame, and the field has none: what is left of gravity when no frame is preferred? And a ball has an edge and an outside, while the universe has neither: what does it mean to observe from inside the rubber?

{{Scene blue-rubber-ball | THE OBSERVATORY | hold the blue rubber ball and cut it in half: blue all through, the field at every point; zoom into a crystal and find it is a knot of the same rubber; strike the ball and watch the ring spread through it, then step inside: no edge, no outside, the ring arriving from every direction}}

## Strike the ball

The grammar begins with a poke: a source, brief and local, whose effects the propagator carries outward. At the human scale a poke is a touch, a word or a shock. Above the planet the pokes are a supernova driving a shock into the gas around it, two black holes merging and setting spacetime ringing, a galaxy collision lasting a hundred million years, a quasar switching on. The first pokes of all were the small density ripples in the early universe, and they give the grammar its cleanest example at any scale.

Some pokes reorganise whole systems. When two clusters of galaxies collide, their hot gas, which interacts, is slowed and shocked and glows in X-rays between them, while their galaxies and their dark matter, which barely interact, pass through. The Bullet Cluster shows the separation directly: the mass mapped by gravitational lensing lies with the galaxies, not with the gas [@clowe2006bullet]. The system takes a billion years to settle into a new equilibrium. In the programme's vocabulary, which the author proposed for the Soma Machine's poke, it is a cosmic trauma: a single violent event after which the system reorganises and keeps the record of the blow in its shape. The physics is borrowed; the reading of a collision as the cosmic form of a trauma, a poke the system carries afterwards, is the programme's `interpretive`.

{{Scene cosmic-collision | THE OBSERVATORY, through THE EYEPIECE | two galaxy clusters collide: the gas slows, shocks and glows between them while the galaxies and the dark matter sail through; then fast-forward a billion years as the merged cluster settles, the collision's record kept in its shape}}

### The acoustic ring

Before atoms formed, the universe was a hot plasma of photons, electrons and nuclei, in which sound travelled at more than half the speed of light. Each small overdensity was a poke. Its pressure pushed the plasma outward in a spherical sound wave, while its dark matter, which feels no pressure, stayed behind. About 380,000 years after the beginning, the plasma cooled into neutral gas, the photons escaped, and the sound waves stopped where they were. Each early overdensity was left with a shell of extra matter around it at one fixed radius, the distance sound had travelled. Galaxies later formed where matter was densest, so they are slightly more likely to be separated by that radius than by any other.

That is the baryon acoustic scale. It was detected in the clustering of galaxies in 2005 [@eisenstein2005bao], and Planck's measurement of the early universe puts it at 147.09 megaparsecs, about $4.5 	imes 10^{24}$ metres [@planck2018cosmology]. Eisenstein, Seo and White explained it in the grammar's own terms. They followed a single point-like initial perturbation through the plasma and showed that the acoustic peak in the galaxies' correlation function is that perturbation's response, a Green's function: an expanding spherical shell, frozen at decoupling and slightly blurred by later gravitational infall [@eisenstein2007robustness]. The real universe is the superposition of countless such responses, one for every initial ripple, which is the grammar's description of any linear field. The universe's largest standard ruler is a propagator's ring.

The moment the ring froze is also a horizon in the other direction. Before decoupling the universe was opaque: light scattered off free electrons and could not travel far. The microwave background is the light released at that moment, the last-scattering surface, and nothing before it can be seen directly by light. It is a one-way window. Its earliest epochs reach us only through what they left behind, the ripples and their frozen rings, as a person's earliest years reach them only through what those years shaped. The author's chats drew that parallel between the universe's first epochs and a person's; it is a structural one, labelled as such `interpretive`.

{{Scene acoustic-ring | THE COSMOS | poke the early plasma once and watch one sound shell spread, and the dark matter stay behind; at decoupling the shell freezes at 147 Mpc; then let a thousand pokes overlap until the galaxies' faint preference for that separation appears in the noise}}

The verdict is *native*. The physics is cosmology's, and the description was cosmologists' before it was the programme's. What it does for the programme is show that the grammar's picture, a poke and its ring, is how the largest structure in nature is understood by the people who measure it. It also gives the dial a check. The acoustic scale lies within a decade of the dial's cosmic-filament length (`AstrophysicsCosmology.Dial`) `kernel-verified`. The filament level is where the dial puts the web's largest coherent structures, and the frozen ring sits there.

## No preferred frame: gravity as a point of view

At the largest scales the poke and the medium are not separate. Sound in air disturbs a medium that does not itself make sound. Mass both bends spacetime and is moved by its bending, so the response to a poke becomes a source of further response. That is why gravity is a clean Green's-function problem only when it is weak, and why the ringdown after a merger is the grammar's while the merger itself is not.

Einstein began from a change of viewpoint. A person falling freely feels no weight: in a small enough region, gravity disappears for the observer who falls with it. That is the equivalence principle, tested to about one part in $10^{15}$ [@will2014confrontation]. To that extent gravity is a matter of perspective. Change from the frame of the ground to the frame of the falling lift, and the force is gone. What no change of frame removes is the tidal part, the slow drift together or apart of two nearby falling bodies, and that remainder is spacetime's curvature. General relativity is the theory of what is left when every removable part of gravity has been removed by a change of viewpoint. It is physics, not a reinterpretation, and the programme borrows it.

## No outside: the observer inside

One feature of the largest scale has no counterpart at the human scale. Every source and every observer is inside the system. No one can stand outside the universe to poke it and watch it ring; the measurements are made from within, by matter that is itself part of the response. Cosmology lives with this as a practical fact: one universe, observed from one place, and the sample of cosmic history it gives cannot be repeated.

The programme's reading, labelled as a reading, is a parallel with its own subject at the other end of the dial. The mind is also observed from inside, by the system whose responses are being described, and the programme's papers argue that this is what makes its first-person reports a kind of measurement. At both ends the observer cannot step outside. The parallel is structural, not physical. It claims no causal link between cosmology and consciousness, and it does not make the cosmos a mind. It notes that the grammar must work for an observer who is part of what it describes, at the largest scale as at the most personal `interpretive`.

# Hubble friction: the oscillator at the edge

## The term a new theory adds

A new theory must reduce to the old one where the old one has been tested. This is the correspondence principle. In practice it means keeping the old law and adding a term that vanishes where the old law was checked. For gravity the classic added term is Yukawa's: Newton's $1/r$ multiplied by $(1 + \alpha e^{-r/\lambda})$, a mass for part of gravity, negligible at short range if $\alpha$ is small or $\lambda$ large. Reading the zoom's wavenumber as gravity's mass amounted to adding such a term with $\alpha = 1$ at every level, and the Physics volume found where it fails: at the orbital level it would cut gravity off at sixty metres. Gravity, where it is measured, keeps no mass term. If the programme adds a term at the cosmic end, it must be somewhere else.

## The damped oscillator in an expanding universe

There is a place where a mass term does work, and it is the grammar's own equation. A light scalar field filling an expanding universe obeys

$$\ddot\phi + 3H\dot\phi + m^2\phi = 0,$$

where $H$ is the Hubble rate and $m$ the field's mass. This is the damped master equation of the Physics volume, a damped harmonic oscillator, with the damping supplied by the expansion itself, $\gamma = 3H$: Hubble friction. Everything such a field does follows from which side of critical damping it is on.

*Overdamped*, with $m$ below $3H/2, the field barely moves. The Physics volume proved that the slow mode's decay rate lies between $m^2/\gamma$ and $2m^2/\gamma$ (`Physics.Slowing`) `kernel-verified`. With $\gamma = 3H$ and $m \ll H$, that rate is far below the expansion rate. A field held almost still has almost constant energy density, and a constant energy density in an expanding universe acts as dark energy: its pressure is close to minus its density.

*Underdamped*, with $m$ above $3H/2$, the field oscillates at $\omega = \sqrt{m^2 - \gamma^2/4}$ inside an envelope that decays at $\gamma/2$. The library proves both halves (`AstrophysicsCosmology.Friction`) `kernel-verified`. The complex root $-\gamma/2 + i\omega$ solves the characteristic equation. And with $\gamma = 3H$ and a scale factor growing as $e^{Ht}$, the envelope squared falls as the cube of the scale factor. An oscillation's energy goes as its amplitude squared, so an oscillating field's energy dilutes exactly as ordinary matter does. Averaged over its oscillations it has no pressure. It is dark matter. Turner showed this in 1983 [@turner1983coherent], and it is the basis of ultralight or "fuzzy" dark matter, a field so light that its wave nature shows on the scale of galaxies [@hu2000fuzzy] `sourced`.

At critical damping, $m = 3H/2$, the slow rate equals the mass itself, as the Physics volume proved. That is the edge between the two behaviours.

## Not static

The Hubble rate falls as the universe ages. A field of fixed mass is therefore overdamped early, when $H$ is large, and frozen, acting as dark energy. It crosses the edge when $H$ falls to about its mass, and afterwards it oscillates, acting as dark matter. The same field changes its cosmological role with time. Caldwell and Linder classified the possibilities for dark energy built this way: "thawing" fields that were frozen and have begun to roll, and "freezing" fields that were rolling and are coming to rest [@caldwell2005limits]. A thawing field's equation of state starts at $-1$ and rises. DESI's second release, fitted with an equation of state allowed to change, prefers one whose value today lies above $-1$, by between about three and four standard deviations depending on the supernova sample combined with it. The Physics volume tested P21's constant $w = -1$ against that preference: it survives the paper's own five-sigma falsifier and fails the conventional three-sigma line in three combinations of four (`Physics.SkyJudge`) `empirical-result`.

This bears directly on the programme's cosmological budget. Its fractions, seven elevenths for dark energy and three elevenths for dark matter, are constants. The observed shares are not. Dark energy's share was negligible when the universe was young and grows as matter dilutes. Dark matter's share was larger in the past. Constant fractions can match the observed ones at one epoch only, and the P22 paper concedes that the epoch of comparison is one of its discrete choices. The programme therefore owes an account of why its budget holds now, or a budget that changes with time. A damped field crossing its edge is one way to have the second `interpretive`.

{{Scene hubble-friction | THE COSMOS | a pendulum hung in an expanding universe: while the expansion is fast it hangs frozen, holding its energy like dark energy; as the expansion slows it begins to swing, and its swing's energy thins as matter's does; slide the pendulum's mass to watch the moment it starts}}

## A reading of the dial

The oscillator suggests a reading of the dial, set out here as a hypothesis, not a result. Suppose each level's response rate were the mass of a field. Each level would then "switch on", change from frozen to oscillating, when the universe's Hubble rate fell below its rate. Small, fast levels would have switched on almost at once. The largest levels would be switching on in the present or the future. The dial's top level, the cosmic web, has the Hubble time as its response time, so it would sit at the edge today.

The reading has a limit of kind as well as of evidence. Hubble friction acts on fields spread smoothly through expanding space. Stars, orbits, organisms and galaxies are bound systems: their own gravity or chemistry holds them together, and they do not take part in the expansion at all. A level's objects therefore cannot switch on in this way. The reading can only concern a field, spread through space, whose mass happened to equal that level's rate.

That last point is not evidence, and it must not be mistaken for it. The dial's top was set to the Hubble scale by construction, as the Physics volume found, so its sitting at today's edge is built in. A real test needs a field whose mass the programme fixes independently of today's Hubble rate. It then needs the evolution of the equation of state that mass implies, compared with DESI's measurement. The programme has no such mass yet. Until it states one, the reading is an open hypothesis about a mechanism the grammar contains, the damped oscillator crossing its edge as the universe slows `open-hypothesis`.

# Rotation curves: laws in one socket

The rotation of galaxies is where dark matter was first demanded and where its rivals are tested hardest. The visible matter in a spiral galaxy, its stars and gas, accounts for only part of the pull that keeps its outer parts in orbit. Physics offers two kinds of answer. Either there is unseen mass, a halo of dark matter, or gravity itself behaves differently at the very low accelerations of a galaxy's outskirts, which is Milgrom's modified Newtonian dynamics [@milgrom1983modification]. The data's sharpest statement of the problem is the radial acceleration relation: across 153 well-measured disc galaxies, the acceleration observed at each radius follows the acceleration the visible matter alone would produce by a single curve, with one acceleration scale, about $1.2 \times 10^{-10}$ metres per second squared, and very little scatter [@mcgaugh2016radial].

The programme does not have to choose between the two answers in advance. The author's suggestion was to treat a rotation law as a socket, as the Law volume treated theories of punishment: anything that takes a galaxy's visible matter and returns the rotation it should have can be plugged in, and every plug is judged on the same data. The test was registered before the data were downloaded (ISSUES.md, ISS-176, S1 to S3). It used SPARC, Lelli, McGaugh and Schombert's 175 galaxies with infrared photometry and resolved rotation curves [@lelli2016sparc], with the selection of the published relation: good-quality galaxies, inclined at least thirty degrees, and points whose velocities are known to better than ten per cent. That left 2,696 points in 147 galaxies, close to the published 2,693 in 153. The visible matter's acceleration was computed with the published mass-to-light ratios for discs and bulges. A point counts as described when a plug's prediction lies within 0.15 dex, a factor of about 1.41, of the observed acceleration.

Two plugs were judged. The first is Newton alone: the visible matter and nothing else. The second is an acceleration scale with the standard simple interpolating function, the scale fixed in advance at $g_\dagger = cH_0/2\pi$, the speed of light times the Hubble rate over $2\pi$, about $1.04 \times 10^{-10}$ metres per second squared. The Hubble rate is the dial's top level, the same rate whose fall sets the edge in the chapter on Hubble friction. No parameter was fitted to any galaxy. S1, a check, said Newton alone describes fewer than half the points. S2, the risky one, said the scale from the Hubble rate describes at least two thirds. S3 said it does no worse than the published fitted scale by more than five percentage points.

All three hold (`AstrophysicsCosmology.Sparc`, `AstrophysicsCosmology.RotationJudge`) `empirical-result`. Newton alone describes 434 of the 2,696 points, sixteen per cent; on average the visible matter falls short of the observed acceleration by a factor of about 2.7. The scale from the Hubble rate describes 2,099 points, seventy-eight per cent, with a scatter of 0.133 dex. The published fitted scale describes 2,096. The scale the programme takes from the top of its dial does as well as the one fitted to the galaxies.

Three things limit what this shows, and the book states them with the result. First, the closeness of the galaxies' acceleration scale to $cH_0/2\pi$ is not the programme's discovery. Milgrom noted it in the paper that proposed his dynamics, and it has been discussed ever since as either a clue or a coincidence. What the programme adds is a reason to choose it in advance, the Hubble rate as the top level's rate, and a test run blind. Second, the test does not decide between dark matter and modified dynamics. Halos of cold dark matter, shaped by how galaxies form, can produce a similar relation, and the socket's next plug, a halo with no freedom per galaxy, is registered to test exactly that. Third, the result sits awkwardly with the programme's own dark matter, which in P22 behaves like cold dark matter. If the acceleration scale is real, the programme owes an account of how its dark sector produces it. One candidate is the oscillating field of the friction chapter, the socket's third plug: its halos have cores whose size is set by the field's mass, and SPARC's small galaxies could fix that mass `open-hypothesis`.

The result also fits the pattern the cosmic chapters keep showing. The programme's cosmic numbers failed where it tried to derive a constant: the budget's fractions and the zoom read as gravity's mass. This one held where it took a constant the world already supplies, the Hubble rate, and carried it from the top level of the dial to the galaxies' outskirts. One rate, two levels: the edge of the oscillator and the scale of rotation `interpretive`.

{{Scene rotation-socket | THE COSMOS | a spiral galaxy spinning with its stars' and gas's pull drawn in, its outer stars flying off under Newton alone; plug in the acceleration scale taken from the Hubble rate and watch them settle into their observed orbits; then the 2,696 points of SPARC's galaxies falling onto one curve, with the plugs to switch between}}

# The eleven at the largest scale

This chapter is the most speculative in the book, and says so at every step. It asks what the programme's own eleven dimensions would mean if they were taken seriously at the size of the universe. The author asked it for fun at two in the morning; it is kept because the programme's papers already answer more of it than one would expect, and because the answers show where its claims stop.

## A field everywhere

The programme divides the eleven dimensions into four blocks: spacetime, four dimensions; a propagator, three, the field that carries responses, which the papers call the electromagnetic field or field carrier; a limbic axis, one, the regulator; and a cortex, three, the router of information. The last seven together are the compact part, the part that is not spacetime. Because the division is a product, every point of spacetime carries all seven. If the decomposition held physically, the propagator, the limbic axis and the cortex would be present everywhere in the universe, not only inside heads.

Half of that is ordinary physics. The electromagnetic field is defined at every point of space. Most of it is close to zero, but none of it is empty: the microwave background fills it, starlight crosses it, and magnetic fields are found wherever astronomers look, at a few microgauss threading every spiral galaxy [@beck2015magnetic], weaker in clusters, and recently along a filament of the cosmic web between two clusters, lit up in radio [@govoni2019radio]. The universe is full of field.

The other half is the programme's. Its cosmology paper identifies the vacuum of the compact seven with dark energy, the seven elevenths of the budget. On the programme's own reading, then, the sector it names for feeling and thought does fill all of space, as the smooth background energy that drives the expansion. The reading's two limits come straight from the record. The Lean model proves that the programme's eleven dimensions have M-theory's structure, four plus seven, with its limbic axis in the place of M-theory's interval; it proves a match of dimensions and of which fields are carried, not a physical equivalence (`MTheoryWeb.t-to-m`) `kernel-verified`. And the seven-elevenths share failed every dataset the Physics volume tested it on `empirical-result`. What survives is an identification by dimension-counting whose number is wrong `open-hypothesis`.

## Dimensions of mind without a mind

If the cortex's three dimensions are everywhere, is the universe thinking? The programme's own theorem says no, and for a reason worth stating. In the papers, awareness is not a matter of having the dimensions; it is a matter of amplitude. The consciousness threshold is a split around a critical value of the limbic field's amplitude (`consciousness_dichotomy`, formal arithmetic over a defined predicate) `kernel-verified`. Below it, the field propagates without anything being felt, the regime the papers assign to simple organisms and to deep sleep. A vacuum amplitude spread evenly through space, with no structure to concentrate it, is the clearest case of below-threshold there could be. On the programme's own terms the universe carries the dimensions of mind everywhere, as a quiet background, and is not a mind. The Soma Machine's card for the acoustic ring says the same thing in five words: a cosmic ruler, not cosmic mind `interpretive`.

## The universe's limbic system

The best answer is the strangest. The programme models its limbic axis as Hořava and Witten's interval: in their version of M-theory the eleventh dimension is not a circle but a line segment with a ten-dimensional world at each end [@horava1996; @witten1995]. Remove the interval and what is left is the heterotic string theory's ten dimensions, which the Lean model records. In the programme's labels, the limbic axis is the gap between two worlds.

In M-theory cosmology that gap is not decoration. In the ekpyrotic model of Khoury, Ovrut, Steinhardt and Turok, the hot big bang is the collision of the two boundary worlds across exactly this interval [@khoury2001ekpyrotic]. One world drifts across the gap and strikes the other; the energy of the impact becomes the hot matter and radiation of the early universe, and the small ripples of the impact become the seeds of galaxies. Read in the programme's vocabulary, the universe's limbic system would be the interval between two worlds, and its one great flooding, the overwhelming of the regulator that the clinical volumes describe in a body, would be the big bang itself: the first poke, delivered across the limbic gap.

The reading has to be held at arm's length, for three reasons. The ekpyrotic model is a minority alternative to inflation, not the standard picture of the early universe. The programme's limbic axis is the interval only as a type: the dimensions and the carried metric match, and nothing in the programme derives Hořava–Witten's physics. And the parallel between a limbic flood and a brane collision is a likeness of shape, a regulator overwhelmed by a single blow, with no causal link between the two. The author asked for it to be kept real; this is it kept as real as it can be. It is more than a picture and not much more `interpretive`.

{{Scene limbic-gap | THE COSMOS | two glowing worlds facing each other across a thin gap, the eleventh dimension; one drifts across and strikes the other, the flash spreads into the hot early universe, and its ripples become the first pokes of the acoustic ring; a label stays on screen throughout: a minority model, and the programme's limbic axis only as a type}}

# The dial at the cosmic end, checked

The programme's dial records, for each level, a length and a response time: the size of the level's typical structure and the time its typical response takes. At the cosmic end each level also has a law tying the two. An orbit's period follows from its size and the central mass by Kepler's third law. A star's oscillation periods are a few times shorter than its dynamical time, the time a body takes to fall across it. A galaxy's rotation period is its circumference divided by its circular speed. A cluster's crossing time is its size divided by its galaxies' speeds. The universe's age and size are set by the Hubble constant. The dial's own pairs can therefore be checked against the physics of their levels. The check is a computation, not a test on new data: it uses the values the programme already holds, read from its Lean model, and standard constants.

The constants are the Sun's gravitational parameter as fixed by the International Astronomical Union [@prsa2016nominal], the Milky Way's circular speed near the Sun, about 230 kilometres a second [@eilers2019circular], a rich cluster's velocity dispersion, about a thousand kilometres a second, and Planck's value of the Hubble constant, 67.4 kilometres a second per megaparsec [@planck2018cosmology]. Lean's kernel decided each comparison from the recorded values (`AstrophysicsCosmology.Dial`) `kernel-verified`.

Three levels pass. At the galactic disc's recorded length one rotation at 230 kilometres a second lies within a decade of the recorded response, about two hundred million years. At the galaxy cluster's recorded length the crossing time at a thousand kilometres a second lies within a decade of the recorded response. The Hubble length and the Hubble time lie within a decade of the observable universe's recorded length and response.

Two levels fail. The orbital system records a length of $10^9$ metres and a response time of one year. At $10^9$ metres from a solar mass, an orbit takes less than five hours. That is more than a hundred times shorter than the recorded year. A one-year orbit about the Sun needs a radius more than fifty times larger, the astronomical unit, about $1.5 \times 10^{11}$ metres. The stellar level records a length of $10^{11}$ metres and the Sun's five-minute oscillation as its response. At $10^{11}$ metres a solar mass's dynamical time is about a month, more than a thousand times the recorded response. A star that size, with a radius about a hundred and fifty times the Sun's, would oscillate over days. Five-minute oscillations belong to a star the Sun's size, about $7 \times 10^8$ metres.

The two failures look like a swap of scales. Each response describes the other level's natural length: the year belongs to $10^{11}$ metres, and the five minutes belong to something under $10^{9}$. Either the lengths were assigned to the wrong level, or each level's response was taken from a different object from its length. The dial's ordering by length would change if they were corrected. This book does not correct them, because the dial's values are the programme's placement and are the author's to change. It reports the inconsistency and the evidence for it, and the levels' entries in the model will be revised, or their mismatch disclosed, before release `interpretive`.

The check also says something about the dial as a whole. Where a level's physics is simple and its law well known, the programme's recorded pair agrees with it in three cases of five. The dial is not a fit to these laws: its lengths and times were assigned level by level from descriptions of typical objects. Its agreement at the galactic, cluster and cosmic scales is a modest point in its favour. Its failures at two adjacent levels show that the dial has not been checked against physics before, and now it has been.

# What this book will test

The levels above are where the programme has said least and physics has said most. The tests to come are chosen so that each could fail and each says something about the grammar beyond restating physics. Each will be registered in the programme's issue file before its data are downloaded. An outside review of this draft by the programme's own notebook proposed six, and they are adopted here with one reservation.

- **Ringdown quality factors.** From the gravitational-wave open data of the loudest binary black-hole mergers, the quality factor of the fundamental mode, the number of oscillations it rings before fading, against the Kerr prediction from each remnant's mass and spin. The grammar's reading of a ringdown is general relativity's, so the test registers what failure would mean: a damping the Kerr spectrum does not predict.
- **A thawing field against DESI.** The damped master equation integrated through cosmic time for a field whose mass places its edge in the recent past, giving an equation of state that rises from $-1$; compared with DESI's measured evolution. The registration must fix the mass by a route independent of today's Hubble rate, or say that it cannot.
- **Stellar oscillations and the stellar level.** From asteroseismic catalogues of thousands of Kepler and TESS stars, the scaling of oscillation frequency with density and surface gravity, and the length and time the stars themselves give the dial's stellar level.
- **The gravitational-wave background.** From the pulsar-timing arrays' reported background, whether its spectrum is that of a population of supermassive black-hole binaries, as physics expects, or turns over at a scale the dial would assign.
- **The cosmic web's shape.** From galaxy surveys, the web's topological measures at the dial's filament level, against the standard model's simulations.
- **More plugs in the rotation socket.** A cold dark matter halo with no freedom per galaxy, its mass from the galaxy's stars and its concentration from its mass; and the oscillating field's cored halo, whose cores on SPARC's small galaxies would fix the field's mass, the number the friction chapter lacks.

# Evidence Ledger

| Claim | Label | Source |
|---|---|---|
| With no mass the grammar's static response is Newton's $1/r$; gravity's strength and sign are inputs. | `kernel-verified` | `Physics.GravityJudge` |
| The zoom's wavenumber is not gravity's mass: at the orbital level it would cut gravity off at about sixty metres. | `empirical-result` | `Physics.GravityJudge` |
| Two cosmic levels' recorded lengths do not fit their recorded responses by their own physics (orbital system, stellar). | `kernel-verified` | `AstrophysicsCosmology.Dial` |
| The galactic disc, galaxy cluster and observable universe fit their recorded responses within a decade. | `kernel-verified` | `AstrophysicsCosmology.Dial` |
| The acoustic scale, the frozen ring of a single early overdensity's sound wave (147.09 Mpc), lies within a decade of the dial's cosmic-filament length. | `kernel-verified` | `AstrophysicsCosmology.Dial` |
| The baryon acoustic peak is the Green's function of the early plasma: a point-like perturbation's expanding shell, frozen at decoupling. | `sourced` | Eisenstein, Seo and White 2007 |
| Gravity is removable by a change of frame only locally; what no frame removes, the tidal part, is curvature (the equivalence principle). | `sourced` | Will 2014 |
| At the largest and the most personal scales the observer is inside the system observed: a structural parallel, no causal link. | `interpretive` | Pokes at the largest scale |
| Overdamped, the damped master equation's slow rate lies between m²/γ and 2m²/γ: with γ = 3H a light field is nearly frozen. | `kernel-verified` | `Physics.Slowing` |
| Underdamped, the mode oscillates inside an envelope decaying at γ/2; with γ = 3H its energy dilutes as a⁻³, as matter's does. | `kernel-verified` | `AstrophysicsCosmology.Friction` |
| An oscillating scalar field acts as pressureless dark matter (Turner 1983; fuzzy dark matter). | `sourced` | Turner 1983; Hu, Barkana and Gruzinov 2000 |
| Constant budget fractions can match the evolving observed shares at one epoch only: the programme owes an account of why now. | `interpretive` | Hubble friction |
| Each dial level switching on when the Hubble rate falls below its rate is a hypothesis; the top level's sitting at today's edge is built in, not evidence. | `open-hypothesis` | Hubble friction |
| The programme's eleven dimensions have M-theory's structure, the limbic axis in the place of Hořava–Witten's interval: a match of dimensions and carried fields, not a physical equivalence. | `kernel-verified` | `MTheoryWeb.t-to-m` |
| The compact seven's vacuum as dark energy fills all space on the programme's reading; its seven-elevenths share failed every dataset tested. | `open-hypothesis` | The eleven at the largest scale; `Physics.SkyJudge` |
| By the programme's own threshold, a smooth vacuum amplitude is below awareness: the dimensions of mind everywhere, not a mind. | `interpretive` | The eleven at the largest scale |
| In the ekpyrotic model the big bang is two boundary worlds colliding across M-theory's interval; read in the programme's labels, the universe's limbic flood. A likeness of shape, no causal link. | `interpretive` | Khoury, Ovrut, Steinhardt and Turok 2001 |
| On SPARC's 2,696 points (147 galaxies), Newton on the visible matter describes 16% within 0.15 dex (S1); an acceleration scale fixed at cH₀/2π describes 78% (S2), as well as the published fitted scale (S3). | `empirical-result` | `AstrophysicsCosmology.RotationJudge` |
| Penrose's key equations, shared over the Atlas's levels, are denser in the outer thirds than in the middle; the books' claims are densest in the middle third and, in the largest third, less than a third as dense as in the smallest and less than a quarter as dense as in the middle. | `empirical-result` | `AstrophysicsCosmology.Bathtubs` |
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
