/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Claims
import TTLib.P1
import TTLib.P2
import TTLib.P3
import TTLib.P4
import TTLib.P5
import TTLib.P6
import TTLib.P7
import TTLib.P8
import TTLib.P9
import TTLib.P10
import TTLib.P11
import TTLib.P12
import TTLib.P13
import TTLib.P14
import TTLib.P15
import TTLib.P16
import TTLib.P17
import TTLib.P18
import TTLib.P19
import TTLib.P20
import TTLib.P21
import TTLib.P22
import TTLib.P23
import TTLib.P24
import TTLib.P25
import TTLib.SH1
import TTLib.P26
import TTLib.ScaleTime
import TTLib.Reading
import TTLib.Browser
import TTLib.MTheoryWeb
import TTLib.CompactSpace
import TTLib.P3Rows
import TTLib.Labels
import TTLib.Books.Common
import TTLib.Books.Gateway
import TTLib.Books.Physics
import TTLib.Books.FormalMathematics
import TTLib.Books.Neuroscience
import TTLib.Books.ComputerScience
import TTLib.Books.Economics
import TTLib.Books.PPE
import TTLib.Books.Geophysics
import TTLib.Books.Law
import TTLib.Books.MusicArts
import TTLib.Books.ClinicalPsychology
import TTLib.Books.ComplexSystems
import TTLib.Books.PsychiatryASD
import TTLib.Books.SocialScience
import TTLib.Books.Philosophy
import TTLib.Books.Background
import TTLib.Core
import TTLib.Course
import TTLib.Atlas
import TTLib.Hall
import TTLib.Equations
import TTLib.Concepts
import TTLib.Observations

/-!
# [T]-Theory

The model of [T]-Theory in Lean. Open this file and read on.

**How it is built.** The mathematics and physics are Mathlib's and physlib's; common knowledge (what
a person, a language, a brain region is) is OpenCyc's, as Lean types; what is [T]-Theory's own is
written here, in chapters. The theory's languages (emotions, fields, the ladder of scales, the
eleven dimensions, designs of studies) are each written once and read by interpreters: their
meaning, with proofs; their text, the sentences of the papers and books; their OpenCyc typing; the
Soma Machine's data.

**How far each thing stands.** A chapter ends with its claims and `#status`, which computes each
claim's state from its witness (`TTLib.Claims`): kernel-verified; derived under assumptions (the
assumptions named); frontier (`sorry`); open (no witness); refuted (a proof that it is false).
Witnesses chain: a claim built on another stands or falls with it, so a new proof or a changed
import moves the states on the next build. Nothing is set by hand. The whole model's state in one
line: `lake env lean TTLib/Census.lean`.

**The chapters.** One per paper, read like the paper; the papers' ids, titles and DOIs are in
`Dist/PAPERS.yaml`. The plan and its state: ISSUES.md, ISS-141.

* `TTLib.P1`: The Soma-Field, a wave-based model of emotional dynamics.
* `TTLib.P1.Cyc`: P1's feelings, anatomy and nervous systems in native OpenCyc, kernel-verified
  in `UniversalVocabularyMt`.
* `TTLib.P2`: Quantum topology and trauma, attractor reachability (QUANT-EXP-1).
* `TTLib.P3`: Mathematical co-identification, run on its own row COID-ENG-2 (`TTLib.Method`
  is the method itself: rows, the target check, the negative control).
* `TTLib.P4`: The research programme's synthesis: its claims chained to P1, P2 and P3, its
  numbers checked against P2's.
* `TTLib.P5`: The physical substrate: the bridges' logic checked, the predictions open until
  measured.
* `TTLib.P6`: The book: the structural fraction and its values, its Lean sketch proved, the
  figures' matrices exactly (one direction refuted).
* `TTLib.P7`: Field notes from the inside: P1's witnesses carry it; its figure, operators and
  the antisymmetric coupling checked (a limit cycle open).
* `TTLib.P8`: The Tensor: the River Film's score as a table; the phases agree, the threshold
  events and the resonance knob do not.
* `TTLib.P9`: Music-induced affect: energy, threshold and noise from P1, P2 and P7; the pilot's
  figures checked (the occupancy short by 105 samples); H2 and H3 open.
* `TTLib.P10`: Temporal dynamics: carried by the fishing's Klein-Gordon and Kramers theorems; the
  memory kernel refuted as the equation's own, kept as its Euclidean correlation.
* `TTLib.P11`: The zoomable field: the correspondence limit, FM-HN, the eleven dimensions and the
  well proved or chained; eq. (1)-(2)'s sign and the catalogue's order refuted.
* `TTLib.P12`: Experimental benchmarks: the cited theorems chained, Britain 1939 and Kuramoto
  proved; the gate exp(-W) refuted; the swarm module's variational axiom inconsistent.
* `TTLib.P13`: The missing limbic layer: the coupling equations and figures checked; the cold
  limit proved (one-step retrieval of the nearest pattern); the 1982 limit and strict descent
  refuted.
* `TTLib.P14`: The USF as a Euclidean QFT: the OS axioms derived under the identification m = k;
  the propagators matched; decay at the library's rate k/2, rate k open; the cited G_R and the
  quartic interaction refuted.
* `TTLib.P15`: The interacting USF: mass renormalisation, Conjecture 1 mode by mode and the
  proposed below-critical OS theorem proved; V quartic and the trauma phase's attractor refuted.
* `TTLib.P16`: The geographic field: the wave-guide's modes proved (above the cutoff they
  travel); the paper's short-wavelength decay, eq. (1)'s sign (P11) and the swarm scale refuted.
* `TTLib.P17`: Gestalt field dynamics: Proof 2's Lyapunov descent proved for any number of
  modes; the circulations and the fold checked; "negative semi-definite W bounds H" refuted.
* `TTLib.P18`: The pre-verbal manifold (N = 1): collapse and return chained to P2 and P17; the
  reading and the ten cohort predictions open. The case history is not modelled.
* `TTLib.P19`: The swarm propagator: costs, table and eigenvalues checked; one-step consensus
  forces the averaging matrix; the Gram diagonal and the CEMI scale refuted; P12's axiom
  inconsistent.
* `TTLib.P20`: The Universal Somatic Field: the 1D SHO and the radial equation proved; the 3D G
  as the oscillator, characteristicLength and the equation-free FieldEquation refuted.
* `TTLib.P21`: The cosmological constant: the arithmetic and 7/11 checked; "consistent with
  Planck" refuted (more than 6.5σ); the caption's H₀/c rounding refuted; w = -1 and the correction
  open.
* `TTLib.P22`: Dark matter as 3/11: fractions, budget, chance (about 20%) and the KK scales
  checked; the shortfall is not curvature; w = 0 and the corrections open.
* `TTLib.P23`: The [T]-Theory phenomena: the fixed point open; the seeds (type inhabitation),
  the lens laws and a merged dominant mode proved.
* `TTLib.P24`: G₂ symmetry breaking: W8ℝ is the table; the unique split and its norms checked;
  ‖W₈‖ = 3.877, "relaxes toward 6/5" and the holonomy axiom's fit to W₈ refuted.
* `TTLib.P25`: Path-sensitive transitions: the paper's three toy targets proved (the barrier
  as the soft-maximum's limit, same barrier at different cost, hysteresis); its signatures open.
* `TTLib.SH1`: Sherlock: its counts and examples checked; containment of a contradiction and
  the category error shown in the native form that replaces the design it describes.
* `TTLib.P26`: Compose once, play live: the registry score's shape checked; T1 never fires,
  T2 not at 0.74, and the file is not the appendix (P8): refuted; the listener's experience open.

**The core.** `TTLib.Core`: each concept once (the dial, W8, the field equation's two readings,
the body-neural tensor, the emotion language), for the chapters, the books and the Soma Machine's
views to point to.

**The books.** A book restates the papers: its claims chain to the chapters, and `#labels` holds
the book's own evidence labels against the computed states (`TTLib.Labels`).

* `TTLib.Books.Common`: the rows the books' ledgers share, written once.
* `TTLib.Books.Gateway`: The Green Propagator, the gateway volume; P11 included whole.
* `TTLib.Books.Physics`: physics; nine papers.
* `TTLib.Books.FormalMathematics`: formal mathematics (rows 1-5 in `.Scales`, apart: Physlib).
* `TTLib.Books.Neuroscience`: neuroscience.
* `TTLib.Books.ComputerScience`: computer science.
* `TTLib.Books.Economics`: economics.
* `TTLib.Books.PPE`: philosophy, politics and economics (shares the economics rows).
* `TTLib.Books.Geophysics`: geophysics.
* `TTLib.Books.Law`: law.
* `TTLib.Books.MusicArts`: music and the arts.
* `TTLib.Books.ClinicalPsychology`: clinical psychology.
* `TTLib.Books.ComplexSystems`: complex systems.
* `TTLib.Books.PsychiatryASD`: psychiatry and autism.
* `TTLib.Books.SocialScience`: social science (row 5 in `.Dyadic`, apart: DyadicField).
* `TTLib.Books.Philosophy`: philosophy, Appendix A (rows 36-37 in `.Dyadic`, apart: DyadicField).
* `TTLib.Books.Background`: Book 0, each entry's verdict and label.

Each book's counts are its `#labels` line, not copied here.

**The course.** `TTLib.Course`: the textbook's labelled claims, chapter by chapter (the dyadic
coupling in `.Dyadic`, apart: DyadicField).
`TTLib.Atlas`: the Field Atlas's labelled claims; its plates' rows wait for the Soma Machine's
views (the visualisation contract).

**The hall of philosophers.** `TTLib.Hall`: a door for each thinker on the Soma Machine's philosophy band,
each with what the model reads in that thinker; a dark door is a thinker not yet read.
-/
