/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Papers.P1
import TTLib.Papers.P2
import TTLib.Papers.P3
import TTLib.Papers.P4
import TTLib.Papers.P5
import TTLib.Papers.P6
import TTLib.Papers.P7
import TTLib.Papers.P8
import TTLib.Papers.P9
import TTLib.Papers.P10
import TTLib.Papers.P11
import TTLib.Papers.P12
import TTLib.Papers.P13
import TTLib.Papers.P14
import TTLib.Papers.P15
import TTLib.Papers.P16
import TTLib.Papers.P17
import TTLib.Papers.P18
import TTLib.Papers.P19
import TTLib.Papers.P20
import TTLib.Papers.P21
import TTLib.Papers.P22
import TTLib.Papers.P23
import TTLib.Papers.P24
import TTLib.Papers.P25
import TTLib.Papers.SH1
import TTLib.Papers.P26
import TTLib.Chapters.ScaleTime
import TTLib.Chapters.Reading
import TTLib.Machine.Browser
import TTLib.Chapters.MTheoryWeb
import TTLib.Chapters.CompactSpace
import TTLib.Papers.P3Rows
import TTLib.Core.Labels
import TTLib.Books.Common
import TTLib.Books.Gateway
import TTLib.Books.Physics
import TTLib.Books.FormalMathematics
import TTLib.Books.Neuroscience
import TTLib.Books.ComputerScience
import TTLib.Books.Economics
import TTLib.Books.PPE
import TTLib.Books.Geophysics
import TTLib.Books.AstrophysicsCosmology
import TTLib.Books.Law
import TTLib.Books.MusicArts
import TTLib.Books.ClinicalPsychology
import TTLib.Books.ComplexSystems
import TTLib.Books.PsychiatryASD
import TTLib.Books.SocialScience
import TTLib.Books.Philosophy
import TTLib.Books.Background
import TTLib.Books.Works
import TTLib.Core
import TTLib.Course
import TTLib.Machine.Atlas
import TTLib.Machine.Hall
import TTLib.Equations
import TTLib.Concepts
import TTLib.Observations
import TTLib.History
import TTLib.Media
import TTLib.Programme
import TTLib.Papers.Registry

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
line: `lake env lean TTLib/Tools/Census.lean`.

**The chapters.** One per paper, read like the paper; the papers' ids, titles and DOIs are in
`Dist/PAPERS.yaml`. The plan and its state: ISSUES.md, ISS-141.

* `TTLib.Papers.P1`: The Soma-Field, a wave-based model of emotional dynamics.
* `TTLib.Papers.P1.Cyc`: P1's feelings, anatomy and nervous systems in native OpenCyc, kernel-verified
  in `UniversalVocabularyMt`.
* `TTLib.Papers.P2`: Quantum topology and trauma, attractor reachability (QUANT-EXP-1).
* `TTLib.Papers.P3`: Mathematical co-identification, run on its own row COID-ENG-2 (`TTLib.Chapters.Method`
  is the method itself: rows, the target check, the negative control).
* `TTLib.Papers.P4`: The research programme's synthesis: its claims chained to P1, P2 and P3, its
  numbers checked against P2's.
* `TTLib.Papers.P5`: The physical substrate: the bridges' logic checked, the predictions open until
  measured.
* `TTLib.Papers.P6`: The book: the structural fraction and its values, its Lean sketch proved, the
  figures' matrices exactly (one direction refuted).
* `TTLib.Papers.P7`: Field notes from the inside: P1's witnesses carry it; its figure, operators and
  the antisymmetric coupling checked (a limit cycle open).
* `TTLib.Papers.P8`: The Tensor: the River Film's score as a table; the phases agree, the threshold
  events and the resonance knob do not.
* `TTLib.Papers.P9`: Music-induced affect: energy, threshold and noise from P1, P2 and P7; the pilot's
  figures checked (the occupancy short by 105 samples); H2 and H3 open.
* `TTLib.Papers.P10`: Temporal dynamics: carried by the fishing's Klein-Gordon and Kramers theorems; the
  memory kernel refuted as the equation's own, kept as its Euclidean correlation.
* `TTLib.Papers.P11`: The zoomable field: the correspondence limit, FM-HN, the eleven dimensions and the
  well proved or chained; eq. (1)-(2)'s sign and the catalogue's order refuted.
* `TTLib.Papers.P12`: Experimental benchmarks: the cited theorems chained, Britain 1939 and Kuramoto
  proved; the gate exp(-W) refuted; the swarm module's variational axiom inconsistent.
* `TTLib.Papers.P13`: The missing limbic layer: the coupling equations and figures checked; the cold
  limit proved (one-step retrieval of the nearest pattern); the 1982 limit and strict descent
  refuted.
* `TTLib.Papers.P14`: The USF as a Euclidean QFT: the OS axioms derived under the identification m = k;
  the propagators matched; decay at the library's rate k/2, rate k open; the cited G_R and the
  quartic interaction refuted.
* `TTLib.Papers.P15`: The interacting USF: mass renormalisation, Conjecture 1 mode by mode and the
  proposed below-critical OS theorem proved; V quartic and the trauma phase's attractor refuted.
* `TTLib.Papers.P16`: The geographic field: the wave-guide's modes proved (above the cutoff they
  travel); the paper's short-wavelength decay, eq. (1)'s sign (P11) and the swarm scale refuted.
* `TTLib.Papers.P17`: Gestalt field dynamics: Proof 2's Lyapunov descent proved for any number of
  modes; the circulations and the fold checked; "negative semi-definite W bounds H" refuted.
* `TTLib.Papers.P18`: The pre-verbal manifold (N = 1): collapse and return chained to P2 and P17; the
  reading and the ten cohort predictions open. The case history is not modelled.
* `TTLib.Papers.P19`: The swarm propagator: costs, table and eigenvalues checked; one-step consensus
  forces the averaging matrix; the Gram diagonal and the CEMI scale refuted; P12's axiom
  inconsistent.
* `TTLib.Papers.P20`: The Universal Somatic Field: the 1D SHO and the radial equation proved; the 3D G
  as the oscillator, characteristicLength and the equation-free FieldEquation refuted.
* `TTLib.Papers.P21`: The cosmological constant: the arithmetic and 7/11 checked; "consistent with
  Planck" refuted (more than 6.5σ); the caption's H₀/c rounding refuted; w = -1 and the correction
  open.
* `TTLib.Papers.P22`: Dark matter as 3/11: fractions, budget, chance (about 20%) and the KK scales
  checked; the shortfall is not curvature; w = 0 and the corrections open.
* `TTLib.Papers.P23`: The [T]-Theory phenomena: the fixed point open; the seeds (type inhabitation),
  the lens laws and a merged dominant mode proved.
* `TTLib.Papers.P24`: G₂ symmetry breaking: W8ℝ is the table; the unique split and its norms checked;
  ‖W₈‖ = 3.877, "relaxes toward 6/5" and the holonomy axiom's fit to W₈ refuted.
* `TTLib.Papers.P25`: Path-sensitive transitions: the paper's three toy targets proved (the barrier
  as the soft-maximum's limit, same barrier at different cost, hysteresis); its signatures open.
* `TTLib.Papers.SH1`: Sherlock: its counts and examples checked; containment of a contradiction and
  the category error shown in the native form that replaces the design it describes.
* `TTLib.Papers.P26`: Compose once, play live: the registry score's shape checked; T1 never fires,
  T2 not at 0.74, and the file is not the appendix (P8): refuted; the listener's experience open.

**The core.** `TTLib.Core`: each concept once (the dial, W8, the field equation's two readings,
the body-neural tensor, the emotion language), for the chapters, the books and the Soma Machine's
views to point to.

**The history.** `TTLib.History`: the programme's dated events, each with its evidence (a commit, its date read
from git as Lean reads the file); the books cite them (`{{When id}}`) and never retype a date.

**The media.** `TTLib.Media`: the two marks ([T], the symbol; [T]-Theory, the wordmark) and where each is used,
every sticker, label and QR code with the address it must carry, the mark's dated story and its printed texts: one
place (11 Dec 2026).

**What [T]-Theory is.** `TTLib.Programme`: the statement, the products (USF, USM, USC) and the key claims, each an
existing claim cited by name; documents cite them with `{{Claim id}}` (11 Dec 2026, ISS-175).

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
* `TTLib.Books.AstrophysicsCosmology`: astrophysics and cosmology, the levels above the planet (ISS-114).
* `TTLib.Books.Law`: law.
* `TTLib.Books.MusicArts`: music and the arts.
* `TTLib.Books.ClinicalPsychology`: clinical psychology.
* `TTLib.Books.ComplexSystems`: complex systems.
* `TTLib.Books.PsychiatryASD`: psychiatry and autism.
* `TTLib.Books.SocialScience`: social science (row 5 in `.Dyadic`, apart: DyadicField).
* `TTLib.Books.Philosophy`: philosophy, Appendix A (rows 36-37 in `.Dyadic`, apart: DyadicField).
* `TTLib.Books.Background`: Background, the course's companion (not of the Fractal Thesis), each entry's verdict and label.
* `TTLib.Books.Works`: [T]-Theory's books outside the Fractal Thesis (the Atlas, the course, Background, the Gallery,
  the art programme), and the counts of all its books.

Each book's counts are its `#labels` line, not copied here.

**The course.** `TTLib.Course`: the textbook's labelled claims, chapter by chapter (the dyadic
coupling in `.Dyadic`, apart: DyadicField).
`TTLib.Machine.Atlas`: the Field Atlas's labelled claims; its plates' rows wait for the Soma Machine's
views (the visualisation contract).

**The hall of philosophers.** `TTLib.Machine.Hall`: a door for each thinker on the Soma Machine's philosophy band,
each with what the model reads in that thinker; a dark door is a thinker not yet read.
-/
