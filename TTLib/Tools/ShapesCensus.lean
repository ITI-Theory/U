/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.Shapes
import TTLib.Equations
import Mathlib.Data.List.Sort

/-!
# The shapes census: the library reading itself (ISS-141, SHAPES)

Run with `lake env lean TTLib/Tools/ShapesCensus.lean`. Four parts:

1. `placed`: each theory placed under a shape, the placement a proof (`TTLib.Theories.Shapes`).
2. `checked`: the theories checked against every shape and placed under none, with the reason.
3. `gaps`: results in the books with a shape and no Lean theory behind them (listed by hand from the ISSUES verdicts:
   the leads for new theory modules).
4. The equations: how many of the programme's own (not Penrose's baseline, not the course's examples) have Lean
   holding them; computed from `TTLib.catalogue`, the counts checked by `#guard`.

Also `restated`: theorems in the theories that restate Mathlib or a shape's theorem (kept, now cross-referenced).

5. `candidates` (step 5, the census turned round): the 30 domains named as future work (the author's list, 17 Aug 2026;
   five of them in the Gateway's conclusion), each with the shapes its own literature already shows (a judgement, with
   the textbook example) and its open data (`open`: a named dataset with an open licence; `named`: a dataset exists,
   licence or access to check; `none` known). Ranked by shapes plus data (open 2, named 1).
-/

namespace TTLib.Tools.ShapesCensus

open TTLib TTLib.Shapes TTLib.Theories

inductive Shape
  | tipping
  | deepening
  | monotoneAlong
  | exactPotential
  /-- A stable state losing stability as a parameter crosses a bound (a shape since 14 Dec 11:3x). -/
  | onset
  /-- Two outcomes under the same rule, chosen by history (a shape since 14 Dec 11:3x). -/
  | hysteresis
  deriving Repr, DecidableEq

/-- A theory placed under a shape; the placement is a proof. -/
structure Placed where
  theory : String
  shape : Shape
  what : String
  statement : Prop
  proof : statement

def placed : List Placed :=
  [⟨"Conventions", .tipping, "a convention rides out any minority at or below a/(a+b)",
      ∀ (g : Conventions.Game) (q : ℚ), q ≤ g.a / (g.a + g.b) → ¬ Conventions.payA g q < Conventions.payB g q,
      fun g _ h => Shapes.conventions_tolerate g h⟩,
   ⟨"Conventions", .deepening, "five remembered names pull a minority's share further down than one",
      ∀ c : ℚ, 0 < c → c < 1 / 2 → Conventions.maj5 c < Conventions.maj1 c,
      fun _ h0 h => Shapes.memory15_below h0 h⟩,
   ⟨"Polyvagal", .monotoneAlong, "dissolution, reversed; parity: equal threat, the same state",
      AntitoneAlong Polyvagal.threat (Polyvagal.age ∘ Polyvagal.neuroception) ∧
        ∀ c d, Polyvagal.threat c = Polyvagal.threat d → Polyvagal.neuroception c = Polyvagal.neuroception d,
      ⟨Shapes.polyvagal_antitone, fun _ _ e => Shapes.polyvagal_parity e⟩⟩,
   ⟨"Proportionality", .monotoneAlong, "ordinal proportionality is the shape, record by record",
      ∀ (O R : Type) (s : Proportionality.Scale O R),
        Proportionality.Ordinal s ↔ ∀ r, MonotoneAlong s.seriousness (fun a => s.severity a r),
      fun _ _ s => Shapes.ordinal_iff s⟩,
   ⟨"EquityDefaultSwap", .monotoneAlong, "the chance of paying rises with the barrier, the premium leg falls",
      ∀ (Ω : Type) [Fintype Ω] (m : EquityDefaultSwap.Market Ω) (T : ℕ),
        Monotone (fun b => EquityDefaultSwap.probHit m b T) ∧ Antitone (fun b => EquityDefaultSwap.annuity m b T),
      fun _ _ m T => ⟨Shapes.eds_monotone m T, Shapes.eds_annuity_antitone m T⟩⟩,
   ⟨"Core.Ladder", .monotoneAlong, "the universal ladder's lengths",
      Monotone SomaField.Universal.characteristicLength, Shapes.ladder_monotone⟩,
   ⟨"Conventions", .exactPotential, "Lewis's game between two players: a potential game, both conventions equilibria",
      ∀ g : Conventions.Game, ExactPotential (fun _ : Fin 2 => Shapes.coordination g) (Shapes.coordination g) ∧
        IsNash (fun _ : Fin 2 => Shapes.coordination g) (fun _ => false) ∧
        IsNash (fun _ : Fin 2 => Shapes.coordination g) (fun _ => true),
      fun g => ⟨Shapes.coordination_potential g, Shapes.coordination_two_equilibria g⟩⟩,
   ⟨"Complex Systems' ring (optimal velocity)", .onset, "the phantom jam's margin changes sign at V' = a/(2c2)",
      ∀ (a c2 : ℝ) (ha : 0 < a) (hc : 0 < c2), (Shapes.ovRing a c2 ha hc).margin ((Shapes.ovRing a c2 ha hc).critical) = 0,
      fun a c2 ha hc => (Shapes.ovRing a c2 ha hc).margin_critical⟩,
   ⟨"Locking (Adler)", .onset, "an oscillator locks exactly when its detuning is within the coupling",
      ∀ Δ K : ℝ, 0 < K → ((∃ φ, Δ - K * Real.sin φ = 0) ↔ ¬ 0 < (Shapes.locking K).margin |Δ|),
      Shapes.locks_iff_margin⟩,
   ⟨"Complex Systems' single file (stop and restart)", .hysteresis, "the walkers' relay: an 8 mm window, history decides",
      Shapes.walkers.stable (442 / 1000) false ∧ Shapes.walkers.stable (442 / 1000) true, Shapes.walkers_bistable⟩]

/-- Checked against every shape, placed under none. -/
def checked : List (String × String) :=
  [("RingStability", "its boundary equalities (FVD, the delayed ring); the optimal-velocity margin is placed as an onset"),
   ("SocialChoice", "aggregation: no threshold, no ordering of a response along a measure"),
   ("Mechanism", "dominance of truthful bidding: a comparison of payoffs, none of the shapes"),
   ("DecidableStats", "tooling for the judges, not a theory")]

/-- Results in the books with a shape and no Lean theory behind them. -/
def gaps : List (String × Shape × String) :=
  [("Complex Systems", .hysteresis, "the flock: no share of disruptors to 30% breaks an aligned flock, and at every \
      share an aligned start stays ordered and a disordered one does not (A1 refuted, A2 holds): tolerance by history; \
      the shape exists, the flock has no Lean model"),
   ("Complex Systems", .tipping, "the flock: 4% committed restore a fragmented flock (R1 holds)"),
   ("Social Science", .tipping, "Centola's groups tip at 25% committed, not at 21% (L1-L3)"),
   ("Social Science", .deepening, "the naming game's threshold rises with memory, 4% to 29% (C1-C3); only the \
      per-agent pull is proved (memory15), not the threshold's rise"),
   ("PPE", .deepening, "punishment deepens the cooperative basin of groups of four (G1-G3)"),
   ("PPE", .tipping, "the threshold public goods game's two basins (T1)"),
   ("Computer Science", .onset, "the Hopfield network's retrieval cliff near load 0.14"),
   ("Neuroscience", .onset, "the corticothalamic loop's alpha pole; the memory fold's band (4d-4f)"),
   ("Psychiatry and ASD, Music and Arts", .onset, "the Arnold tongue's width from the oscillator's quality factor \
      (Adler's rule, omega0/2Q times the pull): the locking condition is placed (Locking), the width formula is not")]

/-- Theorems restating Mathlib or a shape's theorem. -/
def restated : List (String × String) :=
  [("Proportionality.ordinal_parity", "MonotoneAlong.eq_of_eq (Shapes.ordinal_parity)"),
   ("Proportionality.anchoring_free", "MonotoneAlong.comp, i.e. Mathlib's Monotone.comp (Shapes.anchoring_free)"),
   ("Proportionality.severity_mono", "Mathlib's monotone_nat_of_le_succ (Shapes.severity_monotone)")]

/-! ## Aesop with the shapes' rule set (item 8)

The ten placement obligations, tried with `aesop (rule_sets := [Shapes])` and no hints at the call: nine close (below,
compiled with this file). Without the rule set none closed; with hand hints at each call, six. The tenth, Lewis's gap
being negative exactly below the threshold, needs a division rewritten under a sign condition and stays a hand proof
(`Theories.Shapes.conventions`). -/

example (g : Conventions.Game) : 0 < g.a / (g.a + g.b) := by aesop (rule_sets := [Shapes])
example (g : Conventions.Game) : g.a / (g.a + g.b) < 1 := by aesop (rule_sets := [Shapes])
example (g : Conventions.Game) (q : ℚ) :
    0 < Conventions.payB g q - Conventions.payA g q ↔ g.a / (g.a + g.b) < q := by aesop (rule_sets := [Shapes])
example (c : ℚ) (h0 : 0 < c) (h : c < 1 / 2) : Conventions.maj3 c < Conventions.maj1 c := by
  aesop (rule_sets := [Shapes])
example : AntitoneAlong Polyvagal.threat (Polyvagal.age ∘ Polyvagal.neuroception) := by aesop (rule_sets := [Shapes])
example {O R : Type} (s : Proportionality.Scale O R) :
    Proportionality.Ordinal s ↔ ∀ r, MonotoneAlong s.seriousness (fun a => s.severity a r) := by
  aesop (rule_sets := [Shapes])
example {Ω : Type} [Fintype Ω] (m : EquityDefaultSwap.Market Ω) (T : ℕ) :
    Monotone (fun b => EquityDefaultSwap.probHit m b T) := by aesop (rule_sets := [Shapes])
example : Monotone SomaField.Universal.characteristicLength := by aesop (rule_sets := [Shapes])
example {O : Type} (s : Proportionality.Scale O Nat) (hm : ∀ a r, s.severity a r ≤ s.severity a (r + 1)) (a : O) :
    Monotone (s.severity a) := by aesop (rule_sets := [Shapes])

/-- Aesop's score on the ten placements: bare, with hints at each call, with the rule set alone. -/
def aesopScore : Nat × Nat × Nat := (0, 6, 9)

/-! ## Candidate disciplines -/

inductive Data
  | open_ (dataset : String)
  | named (dataset : String)
  | none
  deriving Repr

def Data.score : Data → Nat
  | .open_ _ => 2
  | .named _ => 1
  | .none => 0

/-- A domain not yet written: the shapes its literature shows (each with its textbook case), and its data. -/
structure Candidate where
  domain : String
  shapes : List (Shape × String)
  data : Data

def Candidate.score (c : Candidate) : Nat := c.shapes.length + c.data.score

def candidates : List Candidate :=
  [⟨"Ecology and conservation", [(.hysteresis, "lake regime shifts (Scheffer)"), (.tipping, "collapse of a harvested \
      stock"), (.onset, "critical slowing down before a shift")], .named "LTER lake data (EDI repository)"⟩,
   ⟨"Public health", [(.onset, "the epidemic threshold R0 = 1"), (.tipping, "vaccine uptake as a convention"),
      (.monotoneAlong, "dose-response")], .open_ "Our World in Data (CC BY 4.0)"⟩,
   ⟨"Urban planning", [(.tipping, "Schelling's segregation"), (.onset, "traffic stop-and-go"), (.hysteresis,
      "neighbourhood decline and renewal")], .named "city open-data portals"⟩,
   ⟨"Sports and athletics", [(.onset, "team coordination as locking"), (.hysteresis, "momentum"),
      (.monotoneAlong, "rankings")], .named "StatsBomb open data (licence to check)"⟩,
   ⟨"Diplomacy and conflict resolution", [(.hysteresis, "escalation and de-escalation"), (.exactPotential,
      "coordination and deterrence games")], .open_ "UCDP conflict data (CC BY 4.0)"⟩,
   ⟨"Cardiology", [(.onset, "arrhythmia as a bifurcation"), (.monotoneAlong, "heart-rate variability with \
      load")], .open_ "PhysioNet (open licences)"⟩,
   ⟨"Journalism and mass media", [(.tipping, "agenda-setting cascades"), (.deepening, "repetition deepening \
      belief")], .named "GDELT (free use, terms to check)"⟩,
   ⟨"Anthropology", [(.tipping, "norm change"), (.exactPotential, "conventions as coordination games")],
      .open_ "D-PLACE (CC BY 4.0)"⟩,
   ⟨"Social media and influencer marketing", [(.tipping, "threshold cascades (Granovetter)"), (.deepening,
      "echo chambers")], .named "SNAP cascade datasets"⟩,
   ⟨"Pedagogy and education", [(.monotoneAlong, "grading scales (as sentencing)"), (.tipping, "mastery \
      thresholds")], .named "PISA (OECD terms)"⟩,
   ⟨"Pharmacy and pharmacology", [(.monotoneAlong, "dose-response"), (.onset, "the therapeutic window's \
      edge")], .named "ChEMBL (CC BY-SA)"⟩,
   ⟨"Public policy", [(.tipping, "policy diffusion"), (.monotoneAlong, "proportionality of sanctions")],
      .named "government open data"⟩,
   ⟨"History and historiography", [(.tipping, "revolutions"), (.hysteresis, "path dependence")],
      .named "Seshat (CC BY-NC-SA: not for a sold release)"⟩,
   ⟨"Game design", [(.exactPotential, "potential games"), (.onset, "difficulty spikes as barriers")], .none⟩,
   ⟨"Logistics and supply chain", [(.onset, "the bullwhip effect; jams"), (.hysteresis, "backlog")], .none⟩,
   ⟨"Human resources and organisation design", [(.onset, "team synchronisation"), (.tipping, "culture \
      change")], .none⟩,
   ⟨"Fashion and apparel", [(.tipping, "fads"), (.hysteresis, "revivals")], .none⟩,
   ⟨"Theology and religious practice", [(.onset, "ritual synchrony"), (.tipping, "conversion")], .none⟩,
   ⟨"Sales and negotiation", [(.tipping, "closing"), (.onset, "rapport as locking")], .none⟩,
   ⟨"Veterinary medicine", [(.hysteresis, "herd and flock order")], .named "Movebank (licences vary)"⟩,
   ⟨"Creative writing and literature", [(.hysteresis, "emotional arcs")], .open_ "Project Gutenberg (public \
      domain)"⟩,
   ⟨"Cybersecurity", [(.onset, "worm spread thresholds")], .named "CAIDA (by request)"⟩,
   ⟨"Marketing and advertising", [(.tipping, "diffusion of innovations (Bass)")], .none⟩,
   ⟨"Acting and performance arts", [(.onset, "audience-performer entrainment")], .none⟩,
   ⟨"Gerontology", [(.onset, "stiffening with age")], .open_ "Sheffield ageing EEG (CC BY 4.0)"⟩,
   ⟨"Hospitality", [(.monotoneAlong, "music tempo and turnover")], .none⟩,
   ⟨"Architecture and interior design", [(.monotoneAlong, "comfort along enclosure")], .none⟩,
   ⟨"Culinary arts and gastronomy", [(.monotoneAlong, "dose-response of flavour")], .none⟩,
   ⟨"Robotics and human-robot interaction", [(.onset, "interaction locking")], .none⟩,
   ⟨"Dermatology and skin science", [(.monotoneAlong, "skin conductance along arousal")], .none⟩]

#guard candidates.length == 30

/-- The candidates whose literature shows onset or hysteresis, the shapes added on 14 Dec. -/
def needNewShape : List Candidate :=
  candidates.filter fun c => c.shapes.any fun s => s.1 == .onset || s.1 == .hysteresis

/-- Ranked, best first (a stable insertion sort by score). -/
def ranked : List Candidate := candidates.insertionSort fun a b => b.score ≤ a.score

/-! ## The equations -/

/-- The programme's own equations: not Penrose's baseline, not the cosmos book's standard laws (`TTLib.Astro`), not
the course's worked examples. -/
def own : List Equation := catalogue.filter fun e => e.family != "penrose" && e.family != "astro" && e.family != "example"

def held : List Equation := own.filter fun e => !e.lean.isEmpty

#guard catalogue.length == 191
#guard own.length == 81
#guard held.length == 79

/-- Per family: (family, held in Lean, all). -/
def byFamily : List (String × Nat × Nat) :=
  (own.map (·.family)).eraseDups.map fun f =>
    (f, (held.filter (·.family == f)).length, (own.filter (·.family == f)).length)

#eval do
  IO.println s!"placed: {placed.length} placements of {(placed.map Placed.theory).eraseDups.length} theories"
  for p in placed do IO.println s!"  {p.theory} : {repr p.shape} : {p.what}"
  IO.println s!"checked, none: {checked.length}"
  for (t, r) in checked do IO.println s!"  {t}: {r}"
  IO.println s!"gaps (a book's result with a shape, no Lean theory): {gaps.length}"
  for (b, s, r) in gaps do IO.println s!"  {b} : {repr s} : {r}"
  IO.println s!"Aesop on the ten placements: bare {aesopScore.1}, hinted {aesopScore.2.1}, rule set alone {aesopScore.2.2}"
  IO.println s!"restated: {restated.length}"
  for (t, r) in restated do IO.println s!"  {t} = {r}"
  IO.println s!"candidates showing onset or hysteresis (shapes added 14 Dec): {needNewShape.length} of {candidates.length}"
  IO.println s!"candidates, ranked (shapes + data):"
  for c in ranked do IO.println s!"  {c.score}  {c.domain}: {c.shapes.length} shapes, {repr c.data}"
  IO.println s!"equations: {held.length} of {own.length} of the programme's own held in Lean"
  for (f, h, n) in byFamily do IO.println s!"  {f}: {h} of {n}"

end TTLib.Tools.ShapesCensus
