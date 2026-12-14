/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Tactic.Linarith
import TTLib.Core.Shapes
import TTLib.Core.Claims
import TTLib.Core.Basic
import TTLib.Theories.Conventions
import TTLib.Theories.Polyvagal
import TTLib.Theories.Proportionality
import TTLib.Theories.EquityDefaultSwap
import TTLib.Theories.Locking
import Mathlib.Tactic.Positivity

/-!
# The theories' shapes (ISS-141, SHAPES)

Each theory written for the books, placed under the shapes of `TTLib.Core.Shapes` where it has one, and what it gets
from the shape for free. Proved here, from each module's own theorems:

* Lewis's conventions are a `Tipping` (threshold a/(a+b)): tolerance below it, the threshold the only crossing.
* Memory is a `Deepening` (majority of the last 1, 3, 5 names); chained, five names deepen one name's pull.
* Polyvagal dissolution is `AntitoneAlong` threat; the shape's parity then says equally threatening cues recruit the
  same state, which the module never stated.
* Von Hirsch's ordinal proportionality is `MonotoneAlong` seriousness, record held fixed; its parity and anchoring
  theorems are the shape's `eq_of_eq` and `comp`.
* Lewis's game between two players is an `ExactPotential` game (its potential the common payoff); both conventions are
  equilibria because neither is raised by one player's move: the Economics volume's potential-game equation, held.
* Onsets: the optimal-velocity ring (the phantom jam) in the speed function's slope, and Adler's locking (the Arnold
  tongue) in the detuning.
* Hysteresis: a walker's stop and restart (the single file's Y test), a relay with a window between the stopping and
  restarting gaps; the measured window is 8 mm.
* The EDS's chance of paying is `Monotone` in the barrier and its premium leg `Antitone`; the universal ladder is
  `Monotone` (strictly).
-/

namespace TTLib.Theories.Shapes

open TTLib.Shapes

/-! ## The theories' key lemmas, as Aesop rules (rule set `Shapes`) -/

attribute [aesop norm simp (rule_sets := [Shapes])] Conventions.switch_iff
-- The memory lemmas read their hypotheses before simp rewrites `1 / 2` (negative penalty).
attribute [aesop norm -1 forward (rule_sets := [Shapes])] Conventions.memory_shields Conventions.memory_amplifies
attribute [aesop safe apply (rule_sets := [Shapes])] Conventions.Game.ha Conventions.Game.hb
attribute [aesop safe apply (rule_sets := [Shapes])] Polyvagal.dissolution EquityDefaultSwap.probHit_mono
  EquityDefaultSwap.annuity_anti TTLib.Core.Ladder.length_strictMono
attribute [aesop norm unfold (rule_sets := [Shapes])] Proportionality.Ordinal Proportionality.RankOrdered

/-- The universal ladder's characteristic lengths are its instance's lengths (so a search can apply the ladder's
theorem). -/
@[aesop norm simp (rule_sets := [Shapes])]
theorem ladder_length :
    SomaField.Universal.characteristicLength = (TTLib.Core.Ladder.length : SomaField.Universal.ScaleLevel → ℝ) :=
  rfl

/-! ## Tipping -/

/-- Lewis's two-convention game as a tipping point. -/
def conventions (g : Conventions.Game) : Tipping ℚ where
  gap q := Conventions.payB g q - Conventions.payA g q
  threshold := g.a / (g.a + g.b)
  pos := div_pos g.ha (by linarith [g.ha, g.hb])
  lt_one := (div_lt_one (by linarith [g.ha, g.hb])).2 (by linarith [g.hb])
  gap_pos_iff q := sub_pos.trans (Conventions.switch_iff g q)
  gap_neg_iff q := by
    rw [sub_neg]
    unfold Conventions.payA Conventions.payB
    have hs : 0 < g.a + g.b := by linarith [g.ha, g.hb]
    rw [lt_div_iff₀ hs]
    constructor <;> intro h <;> linarith

/-- A convention rides out any minority at or below its threshold. -/
theorem conventions_tolerate (g : Conventions.Game) {q : ℚ} (h : q ≤ g.a / (g.a + g.b)) :
    ¬ Conventions.payA g q < Conventions.payB g q := fun hp =>
  (conventions g).tolerates h (sub_pos.2 hp)

/-! ## Deepening -/

/-- Three remembered names pull further from one half than one does. -/
def memory13 : Deepening ℚ where
  shallow := Conventions.maj1
  deep := Conventions.maj3
  centre := 1 / 2
  lo := 0
  hi := 1
  below _ h0 h := (Conventions.memory_shields h0 h).2
  above _ h h1 := (Conventions.memory_amplifies h h1).1

/-- Five remembered names pull further than three. -/
def memory35 : Deepening ℚ where
  shallow := Conventions.maj3
  deep := Conventions.maj5
  centre := 1 / 2
  lo := 0
  hi := 1
  below _ h0 h := (Conventions.memory_shields h0 h).1
  above _ h h1 := (Conventions.memory_amplifies h h1).2

/-- Chained: five remembered names pull further than one (not stated in `Conventions`; the shape gives it). -/
def memory15 : Deepening ℚ := memory13.trans memory35 rfl rfl rfl rfl

theorem memory15_below {c : ℚ} (h0 : 0 < c) (h : c < 1 / 2) : Conventions.maj5 c < Conventions.maj1 c :=
  memory15.below c h0 h

/-! ## Monotone along a measure -/

/-- Dissolution, as the shape. -/
theorem polyvagal_antitone : AntitoneAlong Polyvagal.threat (Polyvagal.age ∘ Polyvagal.neuroception) :=
  Polyvagal.dissolution

/-- From the shape, not the module: equally threatening cues recruit the same state. -/
theorem polyvagal_parity {c d : Polyvagal.Cue} (e : Polyvagal.threat c = Polyvagal.threat d) :
    Polyvagal.neuroception c = Polyvagal.neuroception d := by
  have h := polyvagal_antitone.eq_of_eq e
  revert h e; cases c <;> cases d <;> decide

/-- Ordinal proportionality is exactly the shape, record by record. -/
theorem ordinal_iff {O R : Type} (s : Proportionality.Scale O R) :
    Proportionality.Ordinal s ↔ ∀ r, MonotoneAlong s.seriousness (fun a => s.severity a r) :=
  ⟨fun h r a b e => h a b r e, fun h a b r e => h r a b e⟩

/-- Von Hirsch's parity is the shape's. -/
theorem ordinal_parity {O R : Type} (s : Proportionality.Scale O R) (h : Proportionality.Ordinal s) :
    Proportionality.Parity s := fun a b r e => ((ordinal_iff s).1 h r).eq_of_eq e

/-- Von Hirsch's anchoring freedom is the shape's re-scaling. -/
theorem anchoring_free {O R : Type} (s : Proportionality.Scale O R) {f : Nat → Nat} (hf : Monotone f)
    (h : Proportionality.Ordinal s) : Proportionality.Ordinal (Proportionality.reanchor s f) :=
  (ordinal_iff _).2 fun r => ((ordinal_iff s).1 h r).comp hf

/-- A record never lowers severity: Mathlib's `monotone_nat_of_le_succ`. -/
theorem severity_monotone {O : Type} (s : Proportionality.Scale O Nat)
    (hm : ∀ a r, s.severity a r ≤ s.severity a (r + 1)) (a : O) : Monotone (s.severity a) :=
  monotone_nat_of_le_succ (hm a)

/-- The EDS: a higher barrier pays at least as often. -/
theorem eds_monotone {Ω : Type} [Fintype Ω] (m : EquityDefaultSwap.Market Ω) (T : ℕ) :
    Monotone (fun b => EquityDefaultSwap.probHit m b T) :=
  fun _ _ h => EquityDefaultSwap.probHit_mono m h T

/-- And its premium leg is no longer. -/
theorem eds_annuity_antitone {Ω : Type} [Fintype Ω] (m : EquityDefaultSwap.Market Ω) (T : ℕ) :
    Antitone (fun b => EquityDefaultSwap.annuity m b T) :=
  fun _ _ h => EquityDefaultSwap.annuity_anti m h T

/-- The universal ladder. -/
theorem ladder_monotone : Monotone SomaField.Universal.characteristicLength :=
  (TTLib.Core.Ladder.length_strictMono (L := SomaField.Universal.ScaleLevel)).monotone

/-! ## Exact potential -/

/-- Lewis's game between two players: `false` is A, `true` is B; matching pays a or b to both, mismatching nothing. -/
def coordination (g : Conventions.Game) (s : Fin 2 → Bool) : ℚ :=
  if s 0 = s 1 then (if s 0 then g.b else g.a) else 0

/-- A pure coordination game is an exact potential game, its potential the common payoff. -/
theorem coordination_potential (g : Conventions.Game) :
    ExactPotential (fun _ : Fin 2 => coordination g) (coordination g) :=
  fun _ _ _ => rfl

/-- Both conventions are equilibria: neither is raised by one player's move (the potential's two local maxima). -/
theorem coordination_two_equilibria (g : Conventions.Game) :
    IsNash (fun _ : Fin 2 => coordination g) (fun _ => false) ∧
      IsNash (fun _ : Fin 2 => coordination g) (fun _ => true) := by
  refine ⟨(ExactPotential.nash_iff (coordination_potential g) _).2 ?_,
    (ExactPotential.nash_iff (coordination_potential g) _).2 ?_⟩ <;>
  · intro i a
    fin_cases i <;> cases a <;> simp [coordination, Function.update, g.ha.le, g.hb.le]

/-! ## Onset -/

/-- The optimal-velocity ring's longest mode (the phantom jam): with `c2 = cos²(π/N) > 0` and sensitivity `a > 0`,
its margin `2 V' c2 - a` changes sign at `V' = a / (2 c2)`. That the margin's sign is the mode's growth is Bando's
linear analysis (the Complex Systems volume); the shape here is the margin's. -/
noncomputable def ovRing (a c2 : ℝ) (ha : 0 < a) (hc : 0 < c2) : Onset ℝ ℝ where
  margin v := 2 * v * c2 - a
  critical := a / (2 * c2)
  neg_iff v := by
    have h2 : (0 : ℝ) < 2 * c2 := by positivity
    rw [sub_neg, lt_div_iff₀ h2, show v * (2 * c2) = 2 * v * c2 by ring]
  pos_iff v := by
    have h2 : (0 : ℝ) < 2 * c2 := by positivity
    rw [sub_pos, div_lt_iff₀ h2, show v * (2 * c2) = 2 * v * c2 by ring]

/-- Locking as an onset: with coupling `K`, the margin `d - K` of a detuning of size `d` is negative exactly while the
oscillator can lock. -/
def locking (K : ℝ) : Onset ℝ ℝ where
  margin d := d - K
  critical := K
  neg_iff _ := sub_neg
  pos_iff _ := sub_pos

/-- An oscillator with coupling `K > 0` locks exactly when its detuning's margin is not positive. -/
theorem locks_iff_margin (Δ K : ℝ) (hK : 0 < K) :
    (∃ φ, Δ - K * Real.sin φ = 0) ↔ ¬ 0 < (locking K).margin |Δ| := by
  rw [Locking.adler_locks Δ K hK]
  show |Δ| ≤ K ↔ ¬ 0 < |Δ| - K
  rw [sub_pos, not_lt]

/-! ## Hysteresis -/

/-- A walker's stop and restart (the Complex Systems volume's Y test): standing (`false`) is kept while the gap is
below the restarting gap; walking (`true`) is kept while it is above the stopping gap. -/
def relayStable (dStop dRestart g : ℝ) : Bool → Prop
  | false => g < dRestart
  | true => dStop < g

/-- The relay is hysteresis whenever the restarting gap exceeds the stopping gap. -/
def relay (dStop dRestart : ℝ) (h : dStop < dRestart) : Hysteresis ℝ Bool where
  stable := relayStable dStop dRestart
  low := false
  high := true
  distinct := by decide
  lower := dStop
  upper := dRestart
  window := h
  low_iff _ := Iff.rfl
  high_iff _ := Iff.rfl

/-- The walkers measured: they stand at a gap of 0.438 m and move off at 0.446 m, a window of 8 mm. -/
noncomputable def walkers : Hysteresis ℝ Bool := relay (438 / 1000) (446 / 1000) (by norm_num)

/-- Within those 8 mm both standing and walking persist: history decides. -/
theorem walkers_bistable : walkers.stable (442 / 1000) false ∧ walkers.stable (442 / 1000) true :=
  walkers.bistable (by norm_num [walkers, relay]) (by norm_num [walkers, relay])

/-! ## The claims (the Formal Mathematics volume, "The library reading itself") -/

def cTolerance : Claim where
  id := "Shapes.conventions-tolerate"
  text := "Lewis's conventions are a tipping point: a convention rides out any minority at or below a/(a+b), the \
    shape's tolerance theorem applied."
  statement := ∀ (g : Conventions.Game) (q : ℚ), q ≤ g.a / (g.a + g.b) →
    ¬ Conventions.payA g q < Conventions.payB g q

instance : Witness cTolerance := .of fun g _ h => conventions_tolerate g h

def cMemoryChain : Claim where
  id := "Shapes.memory-chain"
  text := "Memory is a deepening, and deepenings chain: an agent remembering five names is pulled less by a minority \
    than one remembering one (not stated in Conventions; the shape gives it)."
  statement := ∀ c : ℚ, 0 < c → c < 1 / 2 → Conventions.maj5 c < Conventions.maj1 c

instance : Witness cMemoryChain := .of fun _ h0 h => memory15_below h0 h

def cPolyvagalParity : Claim where
  id := "Shapes.polyvagal-parity"
  text := "Polyvagal dissolution has the shape of a sentencing scale, reversed; the shape's parity then says equally \
    threatening cues recruit the same state (not stated in Polyvagal; proportionality's parity, carried over)."
  statement := ∀ c d : Polyvagal.Cue, Polyvagal.threat c = Polyvagal.threat d →
    Polyvagal.neuroception c = Polyvagal.neuroception d

instance : Witness cPolyvagalParity := .of fun _ _ e => polyvagal_parity e

def cPotential : Claim where
  id := "Shapes.coordination-potential"
  text := "Lewis's game between two players is an exact potential game (the Economics volume's equation, now held in \
    Lean), and both conventions are equilibria because no single move raises the potential."
  statement := ∀ g : Conventions.Game, ExactPotential (fun _ : Fin 2 => coordination g) (coordination g) ∧
    IsNash (fun _ : Fin 2 => coordination g) (fun _ => false) ∧ IsNash (fun _ : Fin 2 => coordination g) (fun _ => true)

instance : Witness cPotential := .of fun g => ⟨coordination_potential g, coordination_two_equilibria g⟩

def cLocksOnset : Claim where
  id := "Shapes.locking-onset"
  text := "Locking is an onset: an oscillator with coupling K locks exactly when its detuning's margin |Δ| - K is not \
    positive (Adler's theorem, placed under the shape)."
  statement := ∀ Δ K : ℝ, 0 < K → ((∃ φ, Δ - K * Real.sin φ = 0) ↔ ¬ 0 < (locking K).margin |Δ|)

instance : Witness cLocksOnset := .of locks_iff_margin

def cWalkersWindow : Claim where
  id := "Shapes.walkers-hysteresis"
  text := "A walker's stop and restart is hysteresis: inside the measured window (0.438 to 0.446 m) both standing and \
    walking persist and history decides; outside it only one does."
  statement := walkers.stable (442 / 1000) false ∧ walkers.stable (442 / 1000) true

instance : Witness cWalkersWindow := .of walkers_bistable

def claims : List Claim := [cTolerance, cMemoryChain, cPolyvagalParity, cPotential, cLocksOnset, cWalkersWindow]

end TTLib.Theories.Shapes
