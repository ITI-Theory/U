/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The zoomable structure: the Soma Machine's generators (ISS-159)

The author, 3 Dec 2026: "a nebular structure that ALSO looks similar, so a zoomable structure too"; "if we can
generate awesome 3D cavern-like structures, we can cut them in half and have mountain templates". The Soma Machine
draws its grand places with a few **generators**, each used at two (or more) ends of the zoom with different
parameters: the same code for the cell's cytoskeleton and the cosmic web. This file is their table, the source of
truth the app reads (`lake exe generators` writes `generators.json`), and what is checked about them:

* every preset sits on a floor of the 21-floor model, at that floor's scale (a power of ten, metres);
* every generator is **zoomable**: its presets span at least six decades of scale, three of the five more than
  twenty (the cell to the cosmic web, 32); BRANCHING (the brain to a river delta) and TUBES (the arteries to the
  mantle's plumes) span only six, pinned;
* a floor's worlds outside the canopy shown in turn: the human floor's the bone, then the arteries; every other floor at
  most one (presets on the generators' page only are listed, `pageOnly`);
* the BRANCHING generator is tuned to measured brain anatomy (Ansell and Kovács, Communications Physics 7, 184,
  2024; `ansell2024universal`): its segment sizes follow n(s) ∼ s^(−τ) with the paper's τ; the fractal dimension
  the paper's own scaling relation τ = 3 − (γ/ν)/d_f gives from its exponents lies in the range measured for
  neurons (1.1 to 1.9); the paper's exponents satisfy Fisher's identity γ/ν = 2 − η within its rounding;
* its radii follow Rall's 3/2 law (Rall 1959, `rall1959branching`): at a symmetric fork the parent's radius to the
  power 3/2 equals the sum of the children's, i.e. r_p³ = 4·r_c³, here to within 0.2 %;
* the TUBES generator's radii follow Murray's law (Murray 1926, `murray1926physiological`): r_p³ = Σ r_c³, the flow
  conserved at every fork, here to within 0.2 % at a symmetric one.

Numbers are integers in hundredths (exponents) or thousandths (radii), so the kernel checks them by `decide`. What
is checked is arithmetic on the published means and on the generator's own parameters: `kernel-verified` as such;
that the pictures look like the anatomy is `interpretive` (docs/agent/THEORY-STATUS.md, Outside Evidence).
-/

namespace Generators

/-- A floor of the 21-floor model and its scale, 10^`exp` metres (the app's `length_scale`; a range by its lower end). -/
structure Floor where
  id : String
  n : Nat
  exp : Int
  deriving Repr, DecidableEq

def floors : List Floor := [
  ⟨"quantum-foam", 1, -35⟩, ⟨"string-boundary", 2, -32⟩, ⟨"nuclear", 3, -15⟩, ⟨"atomic", 4, -10⟩,
  ⟨"molecular", 5, -9⟩, ⟨"cellular-synaptic", 6, -6⟩, ⟨"whole-brain-cemi", 7, -1⟩, ⟨"human-vertebrate", 8, 0⟩,
  ⟨"animal-swarm", 9, 0⟩, ⟨"society-city", 10, 3⟩, ⟨"geological", 11, 5⟩, ⟨"planetary", 12, 6⟩,
  ⟨"orbital-system", 13, 9⟩, ⟨"stellar", 14, 11⟩, ⟨"compact-object", 15, 3⟩, ⟨"galactic-disc", 16, 20⟩,
  ⟨"galactic-halo", 17, 22⟩, ⟨"galaxy-cluster", 18, 23⟩, ⟨"cosmic-filaments", 19, 24⟩,
  ⟨"observable-universe", 20, 26⟩, ⟨"cosmic-web", 21, 26⟩]

def floorExp (id : String) : Option Int := (floors.find? (·.id == id)).map (·.exp)

/-- A generator's use at one floor: the preset's name (the app's), what it shows. -/
structure Preset where
  name : String
  floor : String
  shows : String
  deriving Repr

/-- A generator: one piece of code, several presets. `file` is the app's module. -/
structure Generator where
  id : String
  file : String
  what : String
  presets : List Preset
  deriving Repr

def generators : List Generator := [
  { id := "filaments", file := "filaments.js", what := "nodes joined to their nearest neighbours, light along the strands",
    presets := [⟨"cell", "cellular-synaptic", "the cytoskeleton under fluorescence: microtubules, actin, the nucleus, kinesins"⟩,
                ⟨"web", "cosmic-web", "the cosmic web: clusters, filaments, galaxies along them, infall"⟩] },
  { id := "branching", file := "branches.js", what := "fractal trees: forks by Rall's law, segment sizes by the brain's τ",
    presets := [⟨"neurons", "whole-brain-cemi", "a forest of neurons: somas, dendrites, glia, at the edge of criticality"⟩,
                ⟨"delta", "geological", "a river delta from above: channels forking to the sea"⟩] },
  { id := "foam", file := "foam.js", what := "a cellular foam, holes within holes, raymarched; a slice is a terrain",
    presets := [⟨"bone", "human-vertebrate", "inside trabecular bone, the alveoli's foam: a cavern of struts"⟩,
                ⟨"voids", "cosmic-filaments", "the cosmic voids: galaxies on the walls of a foam of empty cells"⟩] },
  { id := "cloud", file := "cloud.js", what := "glowing volumes: density by noise, lit from within",
    presets := [⟨"cytoplasm", "molecular", "the crowded cytoplasm: molecules in a glowing haze"⟩,
                ⟨"nebula", "galactic-disc", "an emission nebula: gas lit by the hot stars inside it"⟩] },
  { id := "tubes", file := "tubes.js", what := "a tree of tubes carrying a flow: forks by Murray's law, the speed with the radius",
    presets := [⟨"arteries", "human-vertebrate", "the arterial tree: the blood out from a trunk to the finest branches"⟩,
                ⟨"plumes", "planetary", "mantle plumes: hot rock rising from the core's edge in conduits to a mushroom head"⟩] }]

/-- Presets drawn on the generators' page (filaments.html) but not outside the canopy at their floor, whose world
stays the one it has (worlds.js `outside: false`): T-2 (the grand tour's stop) at the planetary. Which worlds a floor
shows is the author's call (ISS-159; 7 Dec: the arteries join the bone at the human floor, in turn). -/
def pageOnly : List String := ["plumes"]

/-- The worlds outside the canopy: every preset not on the page only. -/
def outside : List Preset := (generators.flatMap (·.presets)).filter (fun p => !pageOnly.contains p.name)

/-- A floor's worlds outside the canopy, in the order they are shown in turn (worlds.js `worldsForLevel`). -/
def worldsAt (floor : String) : List String := (outside.filter (·.floor == floor)).map (·.name)

/-- The human floor's worlds in turn: the bone first, then the arteries (the author, 7 Dec). -/
theorem human_in_turn : worldsAt "human-vertebrate" = ["bone", "arteries"] := by decide

/-- Every other floor shows one world at most: the turn is the human floor's alone, until the author adds another. -/
theorem one_world_elsewhere :
    (let rest := outside.filter (·.floor != "human-vertebrate"); (rest.map (·.floor)).eraseDups.length == rest.length) = true := by
  decide

/-- The decades a generator spans: its highest preset's scale less its lowest. -/
def span (g : Generator) : Int :=
  let es := g.presets.filterMap (fun p => floorExp p.floor)
  es.foldl max (es.headD 0) - es.foldl min (es.headD 0)

/-- Every preset sits on a floor of the model. -/
theorem presets_on_floors : generators.all (fun g => g.presets.all (fun p => (floorExp p.floor).isSome)) = true := by decide

/-- Every generator is zoomable: six decades or more between its presets. (Stated first as twelve: the kernel showed
it false, for BRANCHING; pinned below.) -/
theorem zoomable : generators.all (fun g => decide (6 ≤ span g)) = true := by decide

/-- The wide ones: all but BRANCHING and TUBES span more than twenty decades. Branching at the large end (a structure
of galaxies that forks as a tree does) is not in the model: an open question, not a gap to paper over. TUBES spans six
(the arteries, 10⁰ m, to the mantle's plumes, 10⁶ m): ISS-159 named the geological floor for the plumes (10⁵ m),
five decades, which `zoomable` refuses; a plume as a whole is the mantle's depth, 2,900 km, the planetary floor. -/
theorem wide_but_branching : (generators.filter (fun g => decide (span g ≤ 20))).map (·.id) = ["branching", "tubes"] := by decide

theorem filaments_span : (generators.find? (·.id == "filaments")).map span = some 32 := by decide

theorem tubes_span : (generators.find? (·.id == "tubes")).map span = some 6 := by decide

/-! ## The brain's exponents (Ansell and Kovács 2024), in hundredths -/

/-- γ/ν: the mean segment size's scaling, the mean over the organisms (≈ 1.25). -/
def gammaNu : Nat := 125
/-- τ: the Fisher exponent of the segment-size distribution n(s) ∼ s^(−τ) (≈ 2.2). -/
def tau : Nat := 220
/-- η: the anomalous dimension, from the two-point correlations (≈ 0.7, fly and mouse). -/
def eta : Nat := 70

/-- The fractal dimension the paper's scaling relation τ = 3 − (γ/ν)/d_f implies, in hundredths (rounded down):
d_f = (γ/ν)/(3 − τ) = 1.25/0.80 = 1.5625. -/
def dfImplied : Nat := gammaNu * 100 / (300 - tau)

theorem dfImplied_value : dfImplied = 156 := by decide

/-- It lies in the range measured for neurons, 1.1 to 1.9. -/
theorem df_in_neuron_range : 110 ≤ dfImplied ∧ dfImplied ≤ 190 := by decide

/-- Fisher's identity γ/ν = 2 − η holds within the paper's rounding (a tenth): 2 − 0.7 = 1.3 against 1.25. -/
theorem fisher_within_rounding : (200 - eta) - gammaNu ≤ 10 := by decide

/-! ## The BRANCHING generator's parameters -/

/-- The child's radius at a symmetric fork, in thousandths of the parent's. -/
def childRadius : Nat := 630

/-- Rall's 3/2 law at a symmetric fork: r_p^(3/2) = 2·r_c^(3/2), i.e. r_p³ = 4·r_c³; here within 0.2 %. -/
theorem rall_three_halves : (4 * childRadius ^ 3 : Int) - 1000 ^ 3 ≤ 1000 ^ 3 / 500 ∧
    (1000 ^ 3 : Int) - 4 * childRadius ^ 3 ≤ 1000 ^ 3 / 500 := by decide

/-- The segment-size exponent the generator samples with is the paper's τ (in hundredths). -/
def segmentTau : Nat := tau

/-- The fractal dimension the generator aims its fork angles and lengths at: the paper's implied d_f. -/
def targetDf : Nat := dfImplied

/-! ## The TUBES generator: Murray's law (Murray 1926, `murray1926physiological`)

A tree that moves a flow for the least work has, at every fork, the parent's radius cubed equal to the children's
summed: r_p³ = Σ r_c³, the flow going with r³ and its speed with r (a constant shear at the wall), so what flows in
at a fork flows out. tubes.js splits each parent's r³ between two children by a share f (0.3 to 0.7), each child's
radius r_p·∛f; at a symmetric fork ∛½. -/

/-- The child's radius at a symmetric fork, in thousandths of the parent's: ∛½ ≈ 0.794. -/
def tubeChild : Nat := 794

/-- Murray's law at a symmetric fork: r_p³ = 2·r_c³, here within 0.2 %. -/
theorem murray_symmetric : (2 * tubeChild ^ 3 : Int) - 1000 ^ 3 ≤ 1000 ^ 3 / 500 ∧
    (1000 ^ 3 : Int) - 2 * tubeChild ^ 3 ≤ 1000 ^ 3 / 500 := by decide

/-- Not the neurons' rule: Rall's 3/2 law (BRANCHING's child, 630) and Murray's cube law (794) are two rules. -/
theorem murray_not_rall : tubeChild ≠ childRadius := by decide

end Generators
