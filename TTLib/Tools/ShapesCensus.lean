/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.Shapes
import TTLib.Equations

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
-/

namespace TTLib.Tools.ShapesCensus

open TTLib TTLib.Shapes TTLib.Theories

inductive Shape
  | tipping
  | deepening
  | monotoneAlong
  | exactPotential
  /-- Not yet a shape in `Core.Shapes`: a stable state losing stability as a parameter crosses a bound. -/
  | onset
  /-- Not yet a shape: two outcomes under the same rule, chosen by history (a fold). -/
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
      fun g => ⟨Shapes.coordination_potential g, Shapes.coordination_two_equilibria g⟩⟩]

/-- Checked against every shape, placed under none. -/
def checked : List (String × String) :=
  [("RingStability", "an onset (the FVD and delayed-ring boundaries are proved), but onset is not yet a shape"),
   ("SocialChoice", "aggregation: no threshold, no ordering of a response along a measure"),
   ("Mechanism", "dominance of truthful bidding: a comparison of payoffs, none of the shapes"),
   ("DecidableStats", "tooling for the judges, not a theory")]

/-- Results in the books with a shape and no Lean theory behind them. -/
def gaps : List (String × Shape × String) :=
  [("Complex Systems", .hysteresis, "the flock: no share of disruptors to 30% breaks an aligned flock, and at every \
      share an aligned start stays ordered and a disordered one does not (A1 refuted, A2 holds): tolerance by history"),
   ("Complex Systems", .tipping, "the flock: 4% committed restore a fragmented flock (R1 holds)"),
   ("Social Science", .tipping, "Centola's groups tip at 25% committed, not at 21% (L1-L3)"),
   ("Social Science", .deepening, "the naming game's threshold rises with memory, 4% to 29% (C1-C3); only the \
      per-agent pull is proved (memory15), not the threshold's rise"),
   ("PPE", .deepening, "punishment deepens the cooperative basin of groups of four (G1-G3)"),
   ("PPE", .tipping, "the threshold public goods game's two basins (T1)"),
   ("Complex Systems", .onset, "the phantom jam: a ring mode grows iff 2 V'(h) cos^2(theta/2) > a"),
   ("Computer Science", .onset, "the Hopfield network's retrieval cliff near load 0.14"),
   ("Neuroscience", .onset, "the corticothalamic loop's alpha pole; the memory fold's band (4d-4f)"),
   ("Psychiatry and ASD, Music and Arts", .onset, "the Arnold tongue: locking iff detuning within the coupling's range")]

/-- Theorems restating Mathlib or a shape's theorem. -/
def restated : List (String × String) :=
  [("Proportionality.ordinal_parity", "MonotoneAlong.eq_of_eq (Shapes.ordinal_parity)"),
   ("Proportionality.anchoring_free", "MonotoneAlong.comp, i.e. Mathlib's Monotone.comp (Shapes.anchoring_free)"),
   ("Proportionality.severity_mono", "Mathlib's monotone_nat_of_le_succ (Shapes.severity_monotone)")]

/-! ## The equations -/

/-- The programme's own equations: not Penrose's baseline, not the course's worked examples. -/
def own : List Equation := catalogue.filter fun e => e.family != "penrose" && e.family != "example"

def held : List Equation := own.filter fun e => !e.lean.isEmpty

#guard catalogue.length == 179
#guard own.length == 81
#guard held.length == 7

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
  IO.println s!"restated: {restated.length}"
  for (t, r) in restated do IO.println s!"  {t} = {r}"
  IO.println s!"equations: {held.length} of {own.length} of the programme's own held in Lean"
  for (f, h, n) in byFamily do IO.println s!"  {f}: {h} of {n}"

end TTLib.Tools.ShapesCensus
