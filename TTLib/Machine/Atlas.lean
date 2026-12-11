/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Common
import TTLib.Papers.P19
import TTLib.Papers.P21
import TTLib.Papers.P22
import TTLib.Papers.P24
import LocalGR
import SomaPhilosophy

/-!
# The Field Atlas: its labelled claims against the model

Source: `Part2/book/field-atlas` (the front matter, the theory, the voyage, the sectors, the back
matter). Most of the Atlas's claims are about its own pictures: a plate is `sourced` for what
anatomy or physics supplies and `interpretive` for what is drawn for the eye, and the moving parts
are the explorer's simulations (`simulated`). Those rows are the visualisation contract's (ISS-127):
here they are open, and the Soma Machine's views will be their witnesses. The claims that carry
theory are chained to the chapters. Left out: the plate legends of the city of code (its ring
colours) and sentences about the labels themselves.
-/

namespace TTLib.Machine.Atlas

open TTLib TTLib.Label TTLib.Books
opaque row1 : Prop

def c1 : Claim where
  id := "Atlas.the-mind-palace-1"
  text := "Ancient orators placed each thing to be remembered in a room of an imagined palace and \
      walked through it to recall them in order: the method of loci `sourced`."
  statement := row1

opaque row2 : Prop

def c2 : Claim where
  id := "Atlas.the-mind-palace-2"
  text := "The palace is a building for the mind, not a claim about the cosmos `interpretive`."
  statement := row2

def c3 : Claim where
  id := "Atlas.the-mind-palace-3"
  text := "The programme's Lean proves both, and Lean's own universes are built the same way \
      `kernel-verified`."
  statement := Nonempty (type_of% @SomaPhilosophy.nest_maps_not_territory.{0})

instance : Witness c3 := .of ⟨@SomaPhilosophy.nest_maps_not_territory.{0}⟩

opaque row4 : Prop

def c4 : Claim where
  id := "Atlas.the-mind-palace-4"
  text := "The palace is the universe drawn again, for the mind to walk through `interpretive`."
  statement := row4

opaque row5 : Prop

def c5 : Claim where
  id := "Atlas.the-mind-palace-5"
  text := "::: {.figure src=\"theory/P1_palace_tower.png\"} The mind palace as one tower: the \
      zoom dial's 21 levels as floors, quantum foam at the bottom and the cosmic web at the top, \
      each with its scale and sector, read from the registry's universal-21 model (`interpretive`)."
  statement := row5

opaque row6 : Prop

def c6 : Claim where
  id := "Atlas.greens-functions-and-propagators-6"
  text := "The use of screened kernels as a cross-level modelling vocabulary is a programme \
      choice, usually `derived-under-assumptions` when equations are supplied and \
      `open-hypothesis` when only a proposed measurement path exists."
  statement := row6

opaque row7 : Prop

def c7 : Claim where
  id := "Atlas.zoom-operator-and-scale-7"
  text := "Any claim that a pattern is the same across those arrows is `interpretive` unless the \
      edge file supplies equations and tests."
  statement := row7

def c8 : Claim where
  id := "Atlas.eleven-dimensions-m-theory-8"
  text := "The trace statement is formal arithmetic in the defined matrix; the claim that this \
      measures biological symmetry breaking is `derived-under-assumptions` and open to \
      re-estimation."
  statement := Papers.P24.cDecomposition.statement

instance [h : Witness Papers.P24.cDecomposition] : Witness c8 := .of h.proof
instance [r : Refutation Papers.P24.cDecomposition] : Refutation c8 := .of r.disproof

def c9 : Claim where
  id := "Atlas.eleven-dimensions-m-theory-9"
  text := "Until then, the proper label for the bridge from M-theory compactification to the \
      programme's dimensional grammar is `open-hypothesis`, while the arithmetic inside the \
      grammar remains `derived-under-assumptions` or `kernel-verified where named`."
  statement := Papers.P11.cLedger.statement

instance [h : Witness Papers.P11.cLedger] : Witness c9 := .of h.proof
instance [r : Refutation Papers.P11.cLedger] : Refutation c9 := .of r.disproof

opaque row12 : Prop

def c12 : Claim where
  id := "Atlas.the-city-of-code-12"
  text := "::: {.plate id=\"city\"} The landscape of states as one world: the mountains of the \
      energy landscape, the country of the field, and on the horizon the city of code, a tower \
      per Lean module, with OpenCyc's microtheories beyond (`interpretive` as a picture; every \
      ring is from the Lean export)."
  statement := row12

def c14 : Claim where
  id := "Atlas.the-city-of-code-14"
  text := "::: {.plate id=\"city-floor\"} A floor of that tower: `greens_fn_is_SHO`, which until \
      October 2026 proved only `True` and now proves the classical Green's-function identity of \
      the oscillator (`kernel-verified`)."
  statement := Papers.P20.cSHO.statement

instance [h : Witness Papers.P20.cSHO] : Witness c14 := .of h.proof
instance [r : Refutation Papers.P20.cSHO] : Refutation c14 := .of r.disproof

def c15 : Claim where
  id := "Atlas.the-city-of-code-15"
  text := "::: {.plate id=\"city-beams\"} In LocalGR, the theorem that gives the dark-energy \
      fraction 7/11, with its amber beams down to the two programme axioms it rests on: a theorem \
      only as strong as its assumptions (`derived-under-assumptions`)."
  statement := Nonempty (type_of% @SomaField.LocalGR.g2_implies_omega_lambda_static)

instance : Witness c15 := .of ⟨@SomaField.LocalGR.g2_implies_omega_lambda_static⟩

opaque row16 : Prop

def c16 : Claim where
  id := "Atlas.synthesis-response-grammar-16"
  text := "String | pluck force | wave operator | fixed endpoints | displacement or sound"
  statement := row16

opaque row17 : Prop

def c17 : Claim where
  id := "Atlas.synthesis-response-grammar-17"
  text := "Membrane | local impulse | Laplacian modes | clamped edge | nodal pattern"
  statement := row17

opaque row18 : Prop

def c18 : Claim where
  id := "Atlas.synthesis-response-grammar-18"
  text := "Neural field | input current | conductance/network response | tissue and coupling \
      limits | voltage, rate, spectrum"
  statement := row18

def c19 : Claim where
  id := "Atlas.synthesis-response-grammar-19"
  text := "Flock | local alignment cue | dense update or active-matter kernel | sensing radius \
      and environment | velocity field"
  statement := Papers.P19.cCost.statement

instance [h : Witness Papers.P19.cCost] : Witness c19 := .of h.proof
instance [r : Refutation Papers.P19.cCost] : Refutation c19 := .of r.disproof

opaque row20 : Prop

def c20 : Claim where
  id := "Atlas.synthesis-response-grammar-20"
  text := "Cosmology | density perturbation | Einstein-Boltzmann response | background metric | \
      CMB/lensing spectra"
  statement := row20

def c21 : Claim where
  id := "Atlas.synthesis-response-grammar-21"
  text := "Dark-sector programme | sector count | LocalGR-gated Friedmann comparison | \
      cosmological model assumptions | Planck comparison"
  statement := Papers.P21.cPartition.statement

instance [h : Witness Papers.P21.cPartition] : Witness c21 := .of h.proof
instance [r : Refutation Papers.P21.cPartition] : Refutation c21 := .of r.disproof

opaque row23 : Prop

def c23 : Claim where
  id := "Atlas.the-voyage-inside-23"
  text := "The anatomy is drawn schematically and labelled where ordinary science supplies it \
      `sourced`."
  statement := row23

opaque row24 : Prop

def c24 : Claim where
  id := "Atlas.the-voyage-inside-24"
  text := "The moving parts are small simulations with stated rules: a branching process, a \
      Hopfield network, coupled oscillators, a gradient flow on an energy landscape `simulated`."
  statement := row24

opaque row25 : Prop

def c25 : Claim where
  id := "Atlas.the-voyage-inside-25"
  text := "The field that runs through all of them, the \"second nervous system\" of the model, \
      is the programme's hypothesis, not a finding `open-hypothesis`."
  statement := row25

opaque row26 : Prop

def c26 : Claim where
  id := "Atlas.the-voyage-inside-26"
  text := "Their anatomy is named where it is real; their light and proportions are for the eye \
      `interpretive`."
  statement := row26

opaque row27 : Prop

def c27 : Claim where
  id := "Atlas.the-jellyfish-human-27"
  text := "The figure is a picture of the model, not of anatomy `interpretive`."
  statement := row27

opaque row28 : Prop

def c28 : Claim where
  id := "Atlas.the-jellyfish-human-28"
  text := "A picture of the model, not of anatomy (`interpretive`)."
  statement := row28

opaque row29 : Prop

def c29 : Claim where
  id := "Atlas.the-jellyfish-human-29"
  text := "The domes are a map of the levels, not places in the universe: worlds nest inside \
      worlds in the picture only, and the territory is the ladder of length scales the atlas's \
      sectors set out `interpretive`."
  statement := row29

opaque row30 : Prop

def c30 : Claim where
  id := "Atlas.the-jellyfish-human-30"
  text := "A map, not the territory (`interpretive`)."
  statement := row30

opaque row31 : Prop

def c31 : Claim where
  id := "Atlas.the-body-31"
  text := "Ask people where in the body they feel anger, fear, sadness or happiness, and they \
      colour different maps, consistently across cultures: anger warms the head, chest, arms and \
      hands; sadness cools the limbs; happiness warms almost everything `sourced`."
  statement := row31

opaque row32 : Prop

def c32 : Claim where
  id := "Atlas.the-body-32"
  text := "Three further states the explorer offers, freeze, hypervigilance and flow, are \
      artistic placements with no such map behind them `interpretive`."
  statement := row32

opaque row33 : Prop

def c33 : Claim where
  id := "Atlas.the-body-33"
  text := "At 11D the model draws one field that couples the whole body at once, its \"second \
      nervous system\" `open-hypothesis`."
  statement := row33

opaque row34 : Prop

def c34 : Claim where
  id := "Atlas.the-body-34"
  text := "(2014) (`sourced` for the map, `interpretive` for the drawing)."
  statement := row34

opaque row35 : Prop

def c35 : Claim where
  id := "Atlas.the-body-35"
  text := "The same body, another feeling (`sourced` for the map)."
  statement := row35

opaque row36 : Prop

def c36 : Claim where
  id := "Atlas.the-body-36"
  text := "Blood fresh from the lungs enters it through the four pulmonary veins, and with each \
      beat the mitral (bicuspid) valve in its floor opens into the left ventricle, which sends \
      the blood up the aorta `sourced`."
  statement := row36

opaque row37 : Prop

def c37 : Claim where
  id := "Atlas.the-body-37"
  text := "In the plate the veins are the light, the valve the floor, and ridges like the \
      pectinate muscles of the atrium's appendage line the walls; the proportions are for the eye \
      `interpretive`."
  statement := row37

opaque row38 : Prop

def c38 : Claim where
  id := "Atlas.the-body-38"
  text := "::: {.plate id=\"heart-atrium\"} The heart's left atrium as a hall: the four pulmonary \
      veins as light, the mitral valve in the floor, the doorways to the voyage's stops \
      (`sourced` for the anatomy, `interpretive` for the look)."
  statement := row38

opaque row40 : Prop

def c40 : Claim where
  id := "Atlas.the-way-in-40"
  text := "::: {.plate id=\"wayin\"} The way in: a schematic arterial voyage from the heart to \
      the brain, aorta to the middle cerebral artery, with approximate calibres after OpenStax \
      Anatomy and Physiology 2e (CC BY 4.0) (`sourced` for the route, schematic drawing)."
  statement := row40

opaque row41 : Prop

def c41 : Claim where
  id := "Atlas.the-brain-41"
  text := "The amygdala can therefore react before we know why `sourced`."
  statement := row41

opaque row42 : Prop

def c42 : Claim where
  id := "Atlas.the-brain-42"
  text := "As the limbic field rises the explorer lets the amygdala glow and the prefrontal \
      cortex dim; that is a picture of the model's temperature, not a scan `interpretive`."
  statement := row42

opaque row43 : Prop

def c43 : Claim where
  id := "Atlas.the-brain-43"
  text := "At 11D the brain's own electromagnetic field is drawn as ripples from the limbic core, \
      after McFadden's conscious electromagnetic information field theory `open-hypothesis`."
  statement := row43

opaque row44 : Prop

def c44 : Claim where
  id := "Atlas.the-brain-44"
  text := "Schematic (`sourced` for the two roads, `interpretive` for the glow)."
  statement := row44

opaque row45 : Prop

def c45 : Claim where
  id := "Atlas.the-brain-45"
  text := "From the lateral ventricles the fluid passes through the interventricular foramina to \
      the third ventricle and down the cerebral aqueduct to the fourth `sourced`."
  statement := row45

opaque row46 : Prop

def c46 : Claim where
  id := "Atlas.the-brain-46"
  text := "The plate's curtains are the choroid plexus; its webs borrow the arachnoid's \
      trabeculae from the space outside the brain, and the water's light and the scale are for \
      the eye `interpretive`."
  statement := row46

opaque row47 : Prop

def c47 : Claim where
  id := "Atlas.the-brain-47"
  text := "::: {.plate id=\"great-hall\"} The great hall: the atrium of the lateral ventricle \
      under cerebrospinal fluid, the choroid plexus as curtains, doorways to the brain's stops \
      (`sourced` for the anatomy, `interpretive` for the look)."
  statement := row47

opaque row48 : Prop

def c48 : Claim where
  id := "Atlas.the-cathedral-48"
  text := "The brain has a cave of its own: the ventricles, linked chambers full of cerebrospinal \
      fluid, from the fourth ventricle by the brainstem up the narrow aqueduct to the third \
      ventricle and out through the interventricular foramen into the two lateral ventricles \
      `sourced`."
  statement := row48

opaque row49 : Prop

def c49 : Claim where
  id := "Atlas.the-cathedral-49"
  text := "The explorer flies them as a cathedral: stone walls, curtains for the choroid plexus \
      that makes the fluid, light for the field `interpretive`."
  statement := row49

opaque row50 : Prop

def c50 : Claim where
  id := "Atlas.the-cathedral-50"
  text := "The walls are drawn as stone, the light as the field (`interpretive`)."
  statement := row50

opaque row51 : Prop

def c51 : Claim where
  id := "Atlas.the-cathedral-51"
  text := "::: {.plate id=\"cave-outside\"} The same cave from outside: the ventricles as one \
      shape inside the brain (`interpretive`)."
  statement := row51

opaque row52 : Prop

def c52 : Claim where
  id := "Atlas.the-cathedral-52"
  text := "The ventricles in side view, labelled, in the order the cave is flown; schematic \
      positions, not measurements (`sourced` for the anatomy)."
  statement := row52

opaque row53 : Prop

def c53 : Claim where
  id := "Atlas.thoughts-as-avalanches-53"
  text := "Recorded in slices, the bursts have sizes that follow a power law: many small, a few \
      large, with no typical size, the signature of a system at the edge of instability `sourced`."
  statement := row53

opaque row54 : Prop

def c54 : Claim where
  id := "Atlas.thoughts-as-avalanches-54"
  text := "Each burst is a cascade of a branching process in which every active unit wakes each \
      of two neighbours with probability $\\sigma/2$; at $\\sigma = 1$ the process is critical \
      and the sizes follow $P(s) \\propto s^{-3/2}$ `simulated`."
  statement := row54

opaque row55 : Prop

def c55 : Claim where
  id := "Atlas.thoughts-as-avalanches-55"
  text := "A burst that spreads far enough becomes, in the picture, a thought that reaches \
      awareness, the global-workspace reading of ignition `interpretive`."
  statement := row55

opaque row56 : Prop

def c56 : Claim where
  id := "Atlas.thoughts-as-avalanches-56"
  text := "Those are the model's operators, not diagnoses `open-hypothesis`."
  statement := row56

opaque row57 : Prop

def c57 : Claim where
  id := "Atlas.thoughts-as-avalanches-57"
  text := "::: {.plate id=\"thoughts\"} Thoughts as avalanches in the brain: each burst is a \
      cascade of a critical branching process, many small and a few large (`simulated`; the \
      reading as thoughts is `interpretive`)."
  statement := row57

opaque row58 : Prop

def c58 : Claim where
  id := "Atlas.thoughts-as-avalanches-58"
  text := "::: {.figure src=\"theory/V1_avalanche_power_law.png\"} The explorer's avalanche rule \
      run 60,000 times: at the critical value $\\sigma = 1$ the sizes follow the power law $P(s) \
      \\propto s^{-3/2}$ seen in cortical tissue; at $\\sigma = 0.8$ the large avalanches vanish \
      (`simulated`)."
  statement := row58

opaque row59 : Prop

def c59 : Claim where
  id := "Atlas.the-limbic-hinge-59"
  text := "One number, the limbic field Φ, sets the temperature of the mind's network, T = T₀ + \
      σΦ: hot, and its picture blurs while the calming signals thin `open-hypothesis`."
  statement := row59

opaque row60 : Prop

def c60 : Claim where
  id := "Atlas.the-limbic-hinge-60"
  text := "Trauma therapies that work with the body aim here, at the alarm rather than only at \
      the thoughts `sourced`; the model gives that aim a coordinate."
  statement := row60

opaque row61 : Prop

def c61 : Claim where
  id := "Atlas.the-limbic-hinge-61"
  text := "::: {.plate id=\"limbic\"} The limbic hinge: the eleven dimensions as an hourglass, \
      the body field's seven rings narrowing to the limbic ring D8 and opening into the mind \
      field's three; the band widens as the limbic field rises (`open-hypothesis`)."
  statement := row61

opaque row62 : Prop

def c62 : Claim where
  id := "Atlas.emotion-and-thought-62"
  text := "An emotion and a thought are the same field at different types, as in the Gestalt \
      paper's reading of Russell's theory of types `interpretive`."
  statement := row62

def c63 : Claim where
  id := "Atlas.emotion-and-thought-63"
  text := "The threshold itself is the one formal fact here: Lean checks that every amplitude is \
      either below the model's threshold or at or above it (`consciousness_dichotomy`), an order \
      fact about real numbers and nothing more `kernel-verified`."
  statement := Books.cThreshold.statement

instance [h : Witness Books.cThreshold] : Witness c63 := .of h.proof
instance [r : Refutation Books.cThreshold] : Refutation c63 := .of r.disproof

opaque row64 : Prop

def c64 : Claim where
  id := "Atlas.emotion-and-thought-64"
  text := "That crossing it is becoming conscious is the hypothesis `open-hypothesis`."
  statement := row64

def c65 : Claim where
  id := "Atlas.emotion-and-thought-65"
  text := "::: {.plate id=\"thought\"} Emotion and thought as types of one field: swells of the \
      sub-threshold sea rise through the threshold plane into emotions, and the strongest on to \
      thoughts at the cortex level (`interpretive`; the threshold order fact is `kernel-verified`)."
  statement := Books.cThreshold.statement

instance [h : Witness Books.cThreshold] : Witness c65 := .of h.proof
instance [r : Refutation Books.cThreshold] : Refutation c65 := .of r.disproof

opaque row66 : Prop

def c66 : Claim where
  id := "Atlas.emotion-and-thought-66"
  text := "A sphere shows how it is expressed (a bright core for an emotion, fused spheres for a \
      blend, a clamped one for one damped down, a spark for the mechanism that evoked it); with \
      the model's C-PTSD operator some stay up instead of falling back `interpretive`."
  statement := row66

opaque row67 : Prop

def c67 : Claim where
  id := "Atlas.emotion-and-thought-67"
  text := "The course is a picture of the model's terms, not of a brain `interpretive`."
  statement := row67

opaque row68 : Prop

def c68 : Claim where
  id := "Atlas.emotion-and-thought-68"
  text := "::: {.plate id=\"mind-chamber\"} The mind chamber: the gold threshold plane, the sea \
      below it, feelings and thoughts as spheres above, each showing its expression \
      (`interpretive`, from the model)."
  statement := row68

opaque row69 : Prop

def c69 : Claim where
  id := "Atlas.emotion-and-thought-69"
  text := "::: {.plate id=\"the-course\"} THE COURSE: \"should I do it?\" A field of small SAFE, \
      FIGHT and FREEZE holes under the glass of the threshold; each consideration a ripple that \
      settles them, height the cost, colour the feeling (`interpretive`)."
  statement := row69

opaque row70 : Prop

def c70 : Claim where
  id := "Atlas.one-neuron-70"
  text := "The dendrites on the left gather input, the cell body decides, the axon on the right \
      sends; myelin wraps the axon, and the spikes jump from gap to gap along it `sourced`."
  statement := row70

opaque row71 : Prop

def c71 : Claim where
  id := "Atlas.one-neuron-71"
  text := "The trace in the plate is the membrane voltage of a simple model neuron whose firing \
      rate rises with the limbic field `simulated`."
  statement := row71

opaque row72 : Prop

def c72 : Claim where
  id := "Atlas.one-neuron-72"
  text := "Each spike adds a little to the electric field around the axon, and that field can \
      nudge a neighbouring cell: ephaptic coupling, small but measured in brain tissue `sourced`."
  statement := row72

opaque row73 : Prop

def c73 : Claim where
  id := "Atlas.one-neuron-73"
  text := "Whether such fields matter for experience is the open question the 11D layer carries \
      `open-hypothesis`."
  statement := row73

opaque row74 : Prop

def c74 : Claim where
  id := "Atlas.one-neuron-74"
  text := "::: {.plate id=\"neuron\"} One neuron: dendrites gather, the cell body decides, the \
      axon sends; spikes jump from node to node along the myelin, each with a ring of field, and \
      a neighbour sits behind (`simulated`; the field's role is `open-hypothesis`)."
  statement := row74

opaque row75 : Prop

def c75 : Claim where
  id := "Atlas.one-neuron-75"
  text := "The nucleus sits in the middle with its nucleolus; the walls are stacked rough \
      endoplasmic reticulum, the Nissl substance, where the cell makes its proteins; mitochondria \
      supply its energy, and microtubules run towards the axon hillock, where a spike begins \
      `sourced`."
  statement := row75

opaque row76 : Prop

def c76 : Claim where
  id := "Atlas.one-neuron-76"
  text := "Proportions and light are for the eye `interpretive`; the doorways go to the hillock, \
      out along the dendrites to memory, into the sea of many cells, and up to the great hall."
  statement := row76

opaque row77 : Prop

def c77 : Claim where
  id := "Atlas.one-neuron-77"
  text := "::: {.plate id=\"soma\"} The soma: the nucleus and nucleolus, the stacked Nissl \
      substance, mitochondria, the way to the axon hillock (`sourced` for the anatomy, \
      `interpretive` for the look)."
  statement := row77

opaque row78 : Prop

def c78 : Claim where
  id := "Atlas.memory-78"
  text := "This is where the project started: a Hopfield network stores memories as stable \
      patterns of activity, and recall is the network falling into the nearest one `sourced`."
  statement := row78

opaque row79 : Prop

def c79 : Claim where
  id := "Atlas.memory-79"
  text := "Recall is done the 2020 way, in which the state is compared with every memory and \
      pulled towards the best match by softmax attention, the same operation as in transformer \
      networks `simulated`."
  statement := row79

opaque row80 : Prop

def c80 : Claim where
  id := "Atlas.memory-80"
  text := "That a stuck state moves when the field is raised and a resource is present is the \
      model's account of what therapy does `open-hypothesis`."
  statement := row80

opaque row81 : Prop

def c81 : Claim where
  id := "Atlas.memory-81"
  text := "::: {.plate id=\"memory\"} Memory as a Hopfield network of 49 cells holding three \
      patterns, SAFE, FIGHT and FREEZE, recalled by attention; the limbic field heats it \
      (`simulated`)."
  statement := row81

opaque row82 : Prop

def c82 : Claim where
  id := "Atlas.the-landscape-82"
  text := "The terrain in the plate is computed from the same energy as the checked simulation, \
      and the ball follows its gradient flow with noise `simulated`."
  statement := row82

opaque row83 : Prop

def c83 : Claim where
  id := "Atlas.the-landscape-83"
  text := "Raised, it melts the valleys and the ball can cross a ridge it could not cross cold; \
      at 11D the model adds tunnelling through a barrier rather than over it `open-hypothesis`."
  statement := row83

opaque row84 : Prop

def c84 : Claim where
  id := "Atlas.the-landscape-84"
  text := "::: {.plate id=\"landscape\"} The landscape of states: valleys are attractors, the \
      ball is the person's state, the limbic field melts the valleys so it can move; the energy \
      is the checked simulation's (`simulated`)."
  statement := row84

opaque row85 : Prop

def c85 : Claim where
  id := "Atlas.the-dyad-85"
  text := "Coupled across the contact boundary, the rhythms can lock, as weakly coupled \
      oscillators do when their natural rates are close enough `sourced`."
  statement := row85

opaque row86 : Prop

def c86 : Claim where
  id := "Atlas.the-dyad-86"
  text := "In the plate the limbic field widens the gap between the two rates, and a resource \
      strengthens the coupling; in step, the shared field around both is bright `simulated`."
  statement := row86

opaque row87 : Prop

def c87 : Claim where
  id := "Atlas.the-dyad-87"
  text := "The clinical reading belongs to the dyad level of the atlas: attunement, rupture when \
      the two drift apart, and repair when they lock again, the co-regulation that therapy relies \
      on `interpretive`."
  statement := row87

opaque row88 : Prop

def c88 : Claim where
  id := "Atlas.the-dyad-88"
  text := "::: {.plate id=\"dyad\"} The dyad: two people, two rhythms, coupled across the contact \
      boundary; in step, the shared field is bright (`simulated`; rupture and repair as a \
      clinical reading are `interpretive`)."
  statement := row88

opaque row89 : Prop

def c89 : Claim where
  id := "Atlas.the-path-of-a-thought-89"
  text := "The plate draws a thought as a ball racing along a tunnel through the brain, with each \
      boundary a gate on its path: a gate opens when the limbic field is above its height, and a \
      closed gate stops the thought `simulated`."
  statement := row89

def c90 : Claim where
  id := "Atlas.the-path-of-a-thought-90"
  text := "Where a gate is closed the thought can still try to tunnel through, with a chance that \
      falls exponentially with the height of the gap but never reaches zero; Lean checks that the \
      WKB probability behind that chance is positive (`wkbProbability_pos`) `kernel-verified`."
  statement := Papers.P11.cTrauma.statement

instance [h : Witness Papers.P11.cTrauma] : Witness c90 := .of h.proof
instance [r : Refutation Papers.P11.cTrauma] : Refutation c90 := .of r.disproof

opaque row91 : Prop

def c91 : Claim where
  id := "Atlas.the-path-of-a-thought-91"
  text := "Which path a thought takes is set by which gates are open, which is the model's \
      reading of how a state finds, or fails to find, a way out `open-hypothesis`."
  statement := row91

opaque row92 : Prop

def c92 : Claim where
  id := "Atlas.the-path-of-a-thought-92"
  text := "The walls are the fractal of the level and the Mandelbulb at the centre is the mind: \
      pictures around a simulated rule `interpretive`."
  statement := row92

def c93 : Claim where
  id := "Atlas.the-path-of-a-thought-93"
  text := "::: {.plate id=\"path\"} The path of a thought: boundaries as gates on a tunnel, open \
      when the limbic field is above their height, crossed otherwise only by tunnelling \
      (`simulated`; LimbicTunnel.lean's positive amplitude is `kernel-verified`)."
  statement := Papers.P11.cTrauma.statement

instance [h : Witness Papers.P11.cTrauma] : Witness c93 := .of h.proof
instance [r : Refutation Papers.P11.cTrauma] : Refutation c93 := .of r.disproof

opaque row94 : Prop

def c94 : Claim where
  id := "Atlas.the-ureter-94"
  text := "Each wave that crashes into the stone is a spasm, so the pain comes in waves: colic \
      `sourced`."
  statement := row94

opaque row95 : Prop

def c95 : Claim where
  id := "Atlas.the-ureter-95"
  text := "Each plate shows the inside of the tube and the body from outside together \
      `interpretive`."
  statement := row95

opaque row96 : Prop

def c96 : Claim where
  id := "Atlas.the-ureter-96"
  text := "Visceral pain travels as C-fibre signals to the spinal cord and on to the thalamus and \
      the insula `sourced`, and the last plate follows that route."
  statement := row96

opaque row97 : Prop

def c97 : Claim where
  id := "Atlas.the-ureter-97"
  text := "With the alarm raised, the same stone hurts more `interpretive`."
  statement := row97

opaque row98 : Prop

def c98 : Claim where
  id := "Atlas.the-ureter-98"
  text := "::: {.plate id=\"ureter-1\"} The ureter, stage 1, the stone: inside, the tube swells \
      above it and the waves crash into it; outside, where the pain is felt (`interpretive`; a \
      teaching picture, not medical advice)."
  statement := row98

opaque row99 : Prop

def c99 : Claim where
  id := "Atlas.the-ureter-99"
  text := "::: {.plate id=\"ureter-2\"} Stage 2, the stent: a tube holds the ureter open; a mild, \
      persistent signal while it is in (`interpretive`)."
  statement := row99

opaque row100 : Prop

def c100 : Claim where
  id := "Atlas.the-ureter-100"
  text := "::: {.plate id=\"ureter-3\"} Stage 3, the laser: the stone broken to dust, the flow \
      returns (`interpretive`)."
  statement := row100

opaque row101 : Prop

def c101 : Claim where
  id := "Atlas.the-ureter-101"
  text := "::: {.plate id=\"ureter-4\"} Stage 4, the stent out: the tube heals and the waves \
      settle (`interpretive`)."
  statement := row101

opaque row102 : Prop

def c102 : Claim where
  id := "Atlas.the-ureter-102"
  text := "::: {.plate id=\"pain-path\"} Pain's path: the colic followed from the stone up the \
      spinal cord to the thalamus and the brain's pain regions (`sourced` for the route, \
      schematic drawing; the brain's response to it is `interpretive`)."
  statement := row102

opaque row103 : Prop

def c103 : Claim where
  id := "Atlas.the-score-103"
  text := "The paper's own example is *Heart of Darkness* and *Apocalypse Now*: one upriver \
      score, two rivers `interpretive`."
  statement := row103

opaque row104 : Prop

def c104 : Claim where
  id := "Atlas.the-score-104"
  text := "Whether such a score moves a viewer as the model says is `open-hypothesis`."
  statement := row104

opaque row105 : Prop

def c105 : Claim where
  id := "Atlas.the-score-105"
  text := "::: {.plate id=\"score-mind\"} The score in the mind: the Mandelbulb, its power set by \
      awe, its light by safety, its colour cooled by fear, at story-time 0.45 (`interpretive`)."
  statement := row105

opaque row106 : Prop

def c106 : Claim where
  id := "Atlas.the-score-106"
  text := "::: {.plate id=\"score-river\"} The same moment on the river: the boat upriver, the \
      banks closing in with fear (`interpretive`)."
  statement := row106

opaque row107 : Prop

def c107 : Claim where
  id := "Atlas.the-score-107"
  text := "::: {.plate id=\"score-body\"} The same moment in the body: the submarine in the \
      bloodstream (`interpretive`)."
  statement := row107

opaque row108 : Prop

def c108 : Claim where
  id := "Atlas.the-score-108"
  text := "::: {.plate id=\"score-session\"} The same moment in the session: client and \
      therapist, the score as the room between them (`interpretive`)."
  statement := row108

opaque row109 : Prop

def c109 : Claim where
  id := "Atlas.quantum-to-classical-109"
  text := "The idea carried through the sector by [T]-Theory is deliberately modest: each level \
      can be displayed as an impulse-response grammar--source, kernel, boundary condition, \
      response `interpretive`."
  statement := row109

opaque row110 : Prop

def c110 : Claim where
  id := "Atlas.quantum-to-classical-110"
  text := "Where the kernel and variables are ordinary measured science, the atlas says so \
      `empirical-result`."
  statement := row110

opaque row111 : Prop

def c111 : Claim where
  id := "Atlas.quantum-to-classical-111"
  text := "Where the programme reuses the same grammar across unlike substrates, the claim is a \
      modelling architecture from *The Zoomable Universal Somatic Field: A Scale-Invariant \
      Green's Function Architecture* `open-hypothesis`."
  statement := row111

opaque row112 : Prop

def c112 : Claim where
  id := "Atlas.quantum-to-classical-112"
  text := "No level in this sector is assigned feeling, intention, or consciousness \
      `interpretive`. \"Information\" means amplitude, state, quantum number, spectrum, sequence, \
      conformation, or constraint, depending on the ordinary substrate. \"Memory\" first becomes \
      safe at the molecular level only in the physical-chemical sense that a conformation or \
      sequence can persist and affect later reactions."
  statement := row112

opaque row113 : Prop

def c113 : Claim where
  id := "Atlas.quantum-to-classical-113"
  text := "A picture of the scale, not data (`interpretive`)."
  statement := row113

opaque row114 : Prop

def c114 : Claim where
  id := "Atlas.chemistry-to-biology-114"
  text := "The programme reads this as the organism-scale place where forcing, damping, memory, \
      and attractor language can be organised into a state vector `interpretive`."
  statement := row114

opaque row115 : Prop

def c115 : Claim where
  id := "Atlas.chemistry-to-biology-115"
  text := "That does not prove consciousness, therapy, or a clinical mechanism `open-hypothesis`; \
      it only defines the organismal substrate from which dyads and groups can later be modelled."
  statement := row115

opaque row116 : Prop

def c116 : Claim where
  id := "Atlas.chemistry-to-biology-116"
  text := "Hameroff--Penrose Orch OR is therefore kept only as an `open-hypothesis`, with \
      decoherence objections explicitly visible."
  statement := row116

opaque row117 : Prop

def c117 : Claim where
  id := "Atlas.chemistry-to-biology-117"
  text := "Ordinary measurements of brain fields are `empirical-result`; the claim that those \
      fields are the integrating medium of consciousness is `open-hypothesis`."
  statement := row117

opaque row118 : Prop

def c118 : Claim where
  id := "Atlas.chemistry-to-biology-118"
  text := "The carrying idea for the sector is response grammar `interpretive`."
  statement := row118

opaque row119 : Prop

def c119 : Claim where
  id := "Atlas.chemistry-to-biology-119"
  text := "A perturbation enters a substrate; the substrate filters, delays, amplifies, damps, \
      synchronises, or thresholds it; the next scale sees the surviving response, not the full \
      microscopic history `interpretive`."
  statement := row119

opaque row120 : Prop

def c120 : Claim where
  id := "Atlas.chemistry-to-biology-120"
  text := "In [T]-Theory this cross-scale grammar is `interpretive`, with some formal statements \
      `derived-under-assumptions` inside *The Universal Somatic Field: Green's Functions as \
      Scale-Invariant Oscillators across Twenty Scale Levels*."
  statement := row120

opaque row121 : Prop

def c121 : Claim where
  id := "Atlas.chemistry-to-biology-121"
  text := "No level in this sector is claimed to prove consciousness, therapy, or feeling in \
      isolated matter `open-hypothesis`."
  statement := row121

opaque row122 : Prop

def c122 : Claim where
  id := "Atlas.chemistry-to-biology-122"
  text := "A picture, not a model of the brain (`interpretive`)."
  statement := row122

opaque row123 : Prop

def c123 : Claim where
  id := "Atlas.individual-to-collective-123"
  text := "Each participant remains a separate person; the group propagates and coordinates but \
      does not feel as one subject `interpretive`."
  statement := row123

opaque row124 : Prop

def c124 : Claim where
  id := "Atlas.individual-to-collective-124"
  text := "In the programme, those mechanisms become candidate parameter operations in a response \
      field `open-hypothesis`."
  statement := row124

opaque row125 : Prop

def c125 : Claim where
  id := "Atlas.individual-to-collective-125"
  text := "Language, law, ritual, norm, legitimacy, and institutional memory are not shared by \
      default `interpretive`."
  statement := row125

opaque row126 : Prop

def c126 : Claim where
  id := "Atlas.individual-to-collective-126"
  text := "The path labelled **Engineered Agent Network** uses the clean coordination side of \
      this distinction, moving from swarms of agents to urban infrastructures where precomputed \
      response can sometimes reduce message passing `derived-under-assumptions`."
  statement := row126

opaque row127 : Prop

def c127 : Claim where
  id := "Atlas.individual-to-collective-127"
  text := "It also prevents a human-centred reading of all collectives: the response grammar can \
      compare propagation, but it may not import human affect into birds or roosts \
      `open-hypothesis`."
  statement := row127

opaque row128 : Prop

def c128 : Claim where
  id := "Atlas.individual-to-collective-128"
  text := "They function as memory systems and boundary conditions, lowering some coordination \
      costs while preserving exclusions or brittle rules `interpretive`."
  statement := row128

opaque row129 : Prop

def c129 : Claim where
  id := "Atlas.individual-to-collective-129"
  text := "They compare persistence under long constraint without claiming that culture is \
      gravity, species are stars, or history is orbital mechanics `interpretive`."
  statement := row129

opaque row130 : Prop

def c130 : Claim where
  id := "Atlas.individual-to-collective-130"
  text := "Sector III carries one idea upward: a bounded source, declared state space, and \
      measured response can be projected to a larger scale only when lost variables, new \
      variables, instruments, baselines, and failure conditions are named \
      `derived-under-assumptions`."
  statement := row130

opaque row131 : Prop

def c131 : Claim where
  id := "Atlas.individual-to-collective-131"
  text := "A picture of the scale, not a map of any real network (`interpretive`)."
  statement := row131

opaque row132 : Prop

def c132 : Claim where
  id := "Atlas.geological-to-stellar-132"
  text := "`empirical-result`: The strongest statements in the sector are ordinary measurements."
  statement := row132

opaque row133 : Prop

def c133 : Claim where
  id := "Atlas.geological-to-stellar-133"
  text := "`interpretive`: The [T]-Theory layer is a secondary way to mark how those measurements \
      can be read as source, medium, response, and boundary."
  statement := row133

opaque row134 : Prop

def c134 : Claim where
  id := "Atlas.geological-to-stellar-134"
  text := "`interpretive`: The [T]-Theory idea carried through the sector is a conservative \
      response grammar."
  statement := row134

def c135 : Claim where
  id := "Atlas.geological-to-stellar-135"
  text := "`derived-under-assumptions`: *The Universal Somatic Field: Green's Functions as \
      Scale-Invariant Oscillators across Twenty Scale Levels* provides the catalogue framework, \
      but the ordinary science at each level remains the primary content."
  statement := ∀ [Papers.P11.CatalogueAsBranch], Papers.P11.cCatalogueRepaired.statement

/-- The catalogue as repaired (28 Nov, ISS-130): a ladder with compact objects as a branch, in the reading that takes
    it so (the paper's order is refuted, so the row holds under that choice: derived under assumptions). -/
instance [h : Witness Papers.P11.cCatalogueRepaired] : Witness c135 := .of h.proof

opaque row136 : Prop

def c136 : Claim where
  id := "Atlas.geological-to-stellar-136"
  text := "`open-hypothesis`: Any stronger cross-scale identification would need declared \
      variables, predictions, and failure conditions."
  statement := row136

opaque row137 : Prop

def c137 : Claim where
  id := "Atlas.geological-to-stellar-137"
  text := "A picture of the scale, not a section of any real outcrop (`interpretive`)."
  statement := row137

opaque row138 : Prop

def c138 : Claim where
  id := "Atlas.stellar-to-cosmic-138"
  text := "`empirical-result`: The lens-off atlas must show these as measurements and model fits \
      with uncertainty, not as cosmic iconography."
  statement := row138

opaque row139 : Prop

def c139 : Claim where
  id := "Atlas.stellar-to-cosmic-139"
  text := "`interpretive`: The [T]-Theory idea carried through Sector V is response grammar under \
      increasingly severe coarse-graining."
  statement := row139

def c140 : Claim where
  id := "Atlas.stellar-to-cosmic-140"
  text := "`derived-under-assumptions`: The programme's $7/11$ dark-energy and $3/11$ dark-matter \
      numbers are model-dependent comparisons from the cosmology papers, to be placed beside \
      Planck values and never described as empirical derivations of nature."
  statement := Papers.P21.cPartition.statement ∧ Papers.P22.cFractions.statement

instance [h : Witness Papers.P21.cPartition] [g : Witness Papers.P22.cFractions] : Witness c140 :=
  .of ⟨h.proof, g.proof⟩
instance [r : Refutation Papers.P21.cPartition] : Refutation c140 := .of fun h => r.disproof h.1
instance [r : Refutation Papers.P22.cFractions] : Refutation c140 := .of fun h => r.disproof h.2

opaque row141 : Prop

def c141 : Claim where
  id := "Atlas.stellar-to-cosmic-141"
  text := "Sector V does not claim feelings, intention, agency, or proved consciousness in \
      clusters, galaxies, haloes, filaments, the observable universe, or the cosmic web \
      `open-hypothesis`."
  statement := row141

opaque row142 : Prop

def c142 : Claim where
  id := "Atlas.stellar-to-cosmic-142"
  text := "A picture of the scale, not a survey map (`interpretive`)."
  statement := row142

def c143 : Claim where
  id := "Atlas.open-questions-143"
  text := "**`simulated` Independent replication of QUANT-EXP-1.** The present result is an exact \
      8-qubit statevector simulation of an annealing-style reachability problem."
  statement := Books.cStatevector.statement

instance [h : Witness Books.cStatevector] : Witness c143 := .of h.proof
instance [r : Refutation Books.cStatevector] : Refutation c143 := .of r.disproof

opaque row144 : Prop

def c144 : Claim where
  id := "Atlas.open-questions-144"
  text := "**`open-hypothesis` Device execution.** If the simulation reproduces, the next \
      question is whether a comparable instance can run on real quantum devices."
  statement := row144

opaque row145 : Prop

def c145 : Claim where
  id := "Atlas.open-questions-145"
  text := "**`open-hypothesis` Microtubule coherence in living tissue.** The Penrose-Hameroff \
      substrate remains controversial because warm, wet biological coherence is difficult to \
      measure."
  statement := row145

opaque row146 : Prop

def c146 : Claim where
  id := "Atlas.open-questions-146"
  text := "**`open-hypothesis` Catastrophic-fold clinical transitions.** The programme proposes \
      that some abrupt state changes can be modelled with catastrophe geometry."
  statement := row146

opaque row147 : Prop

def c147 : Claim where
  id := "Atlas.open-questions-147"
  text := "**`open-hypothesis` Group coupling in music and collective affect.** The music paper \
      predicts that non-uniform groups may synchronise most strongly when music supplies an \
      integrative perturbation."
  statement := row147

opaque row148 : Prop

def c148 : Claim where
  id := "Atlas.open-questions-148"
  text := "**`open-hypothesis` The eightfold mode structure.** The eight named modes are a useful \
      model grammar, not a proven taxonomy of affective state."
  statement := row148

def c149 : Claim where
  id := "Atlas.open-questions-149"
  text := "**`kernel-verified`/`derived-under-assumptions` Proof-surface closure.** Lean 4 checks \
      formal statements under definitions and axioms."
  statement := Books.cLean.statement

instance [h : Witness Books.cLean] : Witness c149 := .of h.proof
instance [r : Refutation Books.cLean] : Refutation c149 := .of r.disproof

opaque row150 : Prop

def c150 : Claim where
  id := "Atlas.open-questions-150"
  text := "**`open-hypothesis` Compact $G_2$ geometry and the origin of eight.** The proposed \
      relation between M-theory compactification, $G_2$ geometry, and soma-field modes depends on \
      mathematical and interpretive assumptions."
  statement := row150

opaque row151 : Prop

def c151 : Claim where
  id := "Atlas.open-questions-151"
  text := "**`open-hypothesis` Scale invariance across the whole ladder.** The recurring \
      Green's-function grammar is a disciplined comparison, not proof that every level is the \
      same system."
  statement := row151

/-- The rows that caption a plate, with the plate's id (atlas.yaml): the visualisation contract
    checks each against the Soma Machine (ISS-127). -/
def plateRows : List (Claim × String) :=
  [(c12, "city"),
   (c14, "city-floor"),
   (c15, "city-beams"),
   (c38, "heart-atrium"),
   (c40, "wayin"),
   (c47, "great-hall"),
   (c51, "cave-outside"),
   (c57, "thoughts"),
   (c61, "limbic"),
   (c65, "thought"),
   (c68, "mind-chamber"),
   (c69, "the-course"),
   (c74, "neuron"),
   (c77, "soma"),
   (c81, "memory"),
   (c84, "landscape"),
   (c88, "dyad"),
   (c93, "path"),
   (c98, "ureter-1"),
   (c99, "ureter-2"),
   (c100, "ureter-3"),
   (c101, "ureter-4"),
   (c102, "pain-path"),
   (c105, "score-mind"),
   (c106, "score-river"),
   (c107, "score-body"),
   (c108, "score-session")]

/-- The Atlas's labelled claims, in the order of its parts. -/
def ledger : List (List Label × Claim) :=
  [([sourced], c1),
   ([interpretive], c2),
   ([kernelVerified], c3),
   ([interpretive], c4),
   ([interpretive], c5),
   ([derivedUnderAssumptions, openHypothesis], c6),
   ([interpretive], c7),
   ([kernelVerified], c8),
   ([openHypothesis, kernelVerified], c9),
   ([interpretive], c12),
   ([kernelVerified], c14),
   ([derivedUnderAssumptions], c15),
   ([sourced], c16),
   ([sourced], c17),
   ([openHypothesis], c18),
   ([kernelVerified], c19),
   ([sourced], c20),
   ([kernelVerified], c21),
   ([sourced], c23),
   ([simulated], c24),
   ([openHypothesis], c25),
   ([interpretive], c26),
   ([interpretive], c27),
   ([interpretive], c28),
   ([interpretive], c29),
   ([interpretive], c30),
   ([sourced], c31),
   ([interpretive], c32),
   ([openHypothesis], c33),
   ([sourced, interpretive], c34),
   ([sourced], c35),
   ([sourced], c36),
   ([interpretive], c37),
   ([sourced, interpretive], c38),
   ([sourced], c40),
   ([sourced], c41),
   ([interpretive], c42),
   ([openHypothesis], c43),
   ([sourced, interpretive], c44),
   ([sourced], c45),
   ([interpretive], c46),
   ([sourced, interpretive], c47),
   ([sourced], c48),
   ([interpretive], c49),
   ([interpretive], c50),
   ([interpretive], c51),
   ([sourced], c52),
   ([sourced], c53),
   ([simulated], c54),
   ([interpretive], c55),
   ([openHypothesis], c56),
   ([simulated, interpretive], c57),
   ([simulated], c58),
   ([openHypothesis], c59),
   ([sourced], c60),
   ([openHypothesis], c61),
   ([interpretive], c62),
   ([kernelVerified], c63),
   ([openHypothesis], c64),
   ([interpretive, kernelVerified], c65),
   ([interpretive], c66),
   ([interpretive], c67),
   ([interpretive], c68),
   ([interpretive], c69),
   ([sourced], c70),
   ([simulated], c71),
   ([sourced], c72),
   ([openHypothesis], c73),
   ([simulated, openHypothesis], c74),
   ([sourced], c75),
   ([interpretive], c76),
   ([sourced, interpretive], c77),
   ([sourced], c78),
   ([simulated], c79),
   ([openHypothesis], c80),
   ([simulated], c81),
   ([simulated], c82),
   ([openHypothesis], c83),
   ([simulated], c84),
   ([sourced], c85),
   ([simulated], c86),
   ([interpretive], c87),
   ([simulated, interpretive], c88),
   ([simulated], c89),
   ([kernelVerified], c90),
   ([openHypothesis], c91),
   ([interpretive], c92),
   ([simulated, kernelVerified], c93),
   ([sourced], c94),
   ([interpretive], c95),
   ([sourced], c96),
   ([interpretive], c97),
   ([interpretive], c98),
   ([interpretive], c99),
   ([interpretive], c100),
   ([interpretive], c101),
   ([sourced, interpretive], c102),
   ([interpretive], c103),
   ([openHypothesis], c104),
   ([interpretive], c105),
   ([interpretive], c106),
   ([interpretive], c107),
   ([interpretive], c108),
   ([interpretive], c109),
   ([empiricalResult], c110),
   ([openHypothesis], c111),
   ([interpretive], c112),
   ([interpretive], c113),
   ([interpretive], c114),
   ([openHypothesis], c115),
   ([openHypothesis], c116),
   ([empiricalResult, openHypothesis], c117),
   ([interpretive], c118),
   ([interpretive], c119),
   ([interpretive, derivedUnderAssumptions], c120),
   ([openHypothesis], c121),
   ([interpretive], c122),
   ([interpretive], c123),
   ([openHypothesis], c124),
   ([interpretive], c125),
   ([interpretive], c126),
   ([openHypothesis], c127),
   ([interpretive], c128),
   ([interpretive], c129),
   ([interpretive], c130),
   ([interpretive], c131),
   ([empiricalResult], c132),
   ([interpretive], c133),
   ([interpretive], c134),
   ([derivedUnderAssumptions], c135),
   ([openHypothesis], c136),
   ([interpretive], c137),
   ([empiricalResult], c138),
   ([interpretive], c139),
   ([kernelVerified], c140),
   ([openHypothesis], c141),
   ([interpretive], c142),
   ([simulated], c143),
   ([openHypothesis], c144),
   ([openHypothesis], c145),
   ([openHypothesis], c146),
   ([openHypothesis], c147),
   ([openHypothesis], c148),
   ([kernelVerified, derivedUnderAssumptions], c149),
   ([openHypothesis], c150),
   ([openHypothesis], c151)]

#labels ledger

/-- The Atlas's claims. -/
def claims : List Claim := ledger.map (·.2)

#status claims

end TTLib.Machine.Atlas
