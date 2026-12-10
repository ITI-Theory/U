/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Papers.P10
import TTLib.Papers.P20
import TTLib.Papers.P24
import EmotionOntology

/-!
# The [T]-Theory core: each concept once

The papers each state the theory from their own side; the chapters (`TTLib.Papers.P1` ... `TTLib.Papers.P26`)
model what each says. The core states each concept of the theory once, so that the chapters, the
books and the Soma Machine's views (the visualisation contract, ISS-127) can point to one place:

1. **The dial.** A ladder of scale levels, in order, each with a characteristic length that grows
   with the level. The universal ladder (`ScaleLevel`, 21 levels, `10^(3n-35)` m) is one; P11's
   catalogue, whose sizes do not increase, is refuted (`P11.catalogue`), and this is its repair.
2. **The coupling, W8.** The programme's one 8×8 coupling matrix (`W8ℝ`): Hermitian, and its G₂
   split `W8 = (6/5) I + δW` with `δW` traceless.
3. **The field equation.** The master equation's two readings: with a mass term (screened, the
   Yukawa response, Newton's `1/r` as `k → 0`) and with a wavenumber (oscillating). Both are proved
   to have their solutions; which one the programme means is open (`COID-GRAV-1`, the author's).
4. **The body-neural tensor.** Affect as `E_body ⊗ E_neural`: a state space of dimension
   `n_body · n_neural`. That the programme's affect is this tensor is the modelling choice.
5. **The emotion language.** In every interpreter of `EmotionLang`, awe is the blend of fear and
   surprise: a definition, so the same in all of them.
-/

namespace TTLib.Core

open TTLib TensorProduct

/-! ## 1. The dial -/

/-- A ladder: scale levels in order, each with a characteristic length that grows with the level. -/
class Ladder (L : Type) [LinearOrder L] where
  length : L → ℝ
  length_strictMono : StrictMono length

/-- The universal ladder: level `n` is `10^(3n-35)` m. -/
noncomputable instance : Ladder SomaField.Universal.ScaleLevel where
  length := SomaField.Universal.characteristicLength
  length_strictMono := by
    intro a b h
    unfold SomaField.Universal.characteristicLength
    apply Real.exp_lt_exp.mpr
    have h10 : 0 < Real.log 10 := Real.log_pos (by norm_num)
    have hab : (a.val : ℝ) < b.val := by exact_mod_cast h
    exact mul_lt_mul_of_pos_left (by linarith) h10

def cDial : Claim where
  id := "Core.dial"
  text := "The dial: the universal ladder's 21 levels in order, each 10^(3n-35) m, longer than the \
    one below (the repair of P11's catalogue order)."
  statement := StrictMono SomaField.Universal.characteristicLength

instance : Witness cDial :=
  .of (Ladder.length_strictMono (L := SomaField.Universal.ScaleLevel))

/-! ## 2. The coupling, W8 -/

/-- The programme's one coupling matrix. -/
noncomputable abbrev W8 : Matrix (Fin 8) (Fin 8) ℝ := W8ℝ

/-- W8 as exact rationals, for the Soma Machine: the app reads these (`make -C sherlock
    usm-data`), so no coupling is typed twice. -/
def W8q : Fin 8 → Fin 8 → ℚ := fun i j =>
  if i = j then 6/5 else
  match min i.val j.val, max i.val j.val with
  | 0, 2 => 3/10 | 0, 3 => 2/5 | 1, 3 => 1/2 | 2, 3 => 2/5
  | 4, 5 => 3/5 | 6, 7 => 7/10 | 0, 7 => -2/5 | 2, 4 => -3/10
  | _, _ => 0

-- `1/2` reaches ℝ through `One`, not `OfNat`: these two entries are stated unfolded, closed by
-- rfl.
private lemma w8_13 : W8ℝ 1 3 = 1 / 2 := by
  show (if (1 : Fin 8) = 3 then (6 : ℝ) / 5 else _) = 1 / 2
  norm_num
  with_unfolding_all rfl

private lemma w8_31 : W8ℝ 3 1 = 1 / 2 := by
  show (if (3 : Fin 8) = 1 then (6 : ℝ) / 5 else _) = 1 / 2
  norm_num
  with_unfolding_all rfl

/-- The rationals are W8, entry by entry. -/
theorem w8q_eq (i j : Fin 8) : (W8q i j : ℝ) = W8 i j := by
  fin_cases i <;> fin_cases j <;>
    first
    | (simp [W8q, w8_13]; done)
    | (simp [W8q, w8_31]; done)
    | (simp [W8q, W8ℝ]; done)
    | (simp [W8q, W8ℝ]; rfl)

/-- The eight mechanisms in W8's order (`Mechanism.dim`), by their abbreviations. -/
def mechanisms : List String := ["BS", "RE", "EC", "CO", "VI", "EM", "ME", "AJ"]

theorem mechanisms_eq : mechanisms =
    [Mechanism.BrainStem, .RhythmicEntrainment, .EvaluativeConditioning, .Contagion, .VisualImagery,
      .EpisodicMemory, .MusicalExpectancy, .AestheticJudgement].map Mechanism.abbrev ∧
    [Mechanism.BrainStem, .RhythmicEntrainment, .EvaluativeConditioning, .Contagion, .VisualImagery,
      .EpisodicMemory, .MusicalExpectancy, .AestheticJudgement].map (·.dim.val) = List.range 8 :=
  ⟨rfl, rfl⟩

def cW8 : Claim where
  id := "Core.w8"
  text := "W8, the 8×8 coupling of the eight mechanisms, is Hermitian, and W8 - (6/5) I is \
    traceless (the G₂ split)."
  statement := W8.IsHermitian ∧
    Matrix.trace (W8 - (6 / 5 : ℝ) • (1 : Matrix (Fin 8) (Fin 8) ℝ)) = 0

instance : Witness cW8 := .of ⟨W8ℝ_isHermitian, brecvema_G2_decomposition⟩

/-! ## 3. The field equation -/

def cScreened : Claim where
  id := "Core.screened"
  text := "With a mass term, (∇² - k²) G = -δ: the screened response e^{-kr}/r solves it, does not \
    oscillate, and is Newton's 1/r as k → 0."
  statement := Nonempty (type_of% @Fishing.Gravity.yukawa_solves) ∧
    Nonempty (type_of% @Fishing.Gravity.yukawa_not_oscillating) ∧
    Nonempty (type_of% @Fishing.Gravity.newton_limit)

instance : Witness cScreened :=
  .of ⟨⟨@Fishing.Gravity.yukawa_solves⟩, ⟨@Fishing.Gravity.yukawa_not_oscillating⟩,
    ⟨@Fishing.Gravity.newton_limit⟩⟩

def cOscillating : Claim where
  id := "Core.oscillating"
  text := "With a wavenumber, (∇² + k²) G = -δ: the wave cos(kr)/r solves it."
  statement := Nonempty (type_of% @Fishing.Gravity.wave_solves)

instance : Witness cOscillating := .of ⟨@Fishing.Gravity.wave_solves⟩

/-- The readings of the master equation: the two proved above, each level its own, by regime, or none chosen. -/
inductive Reading where
  | screened | oscillating
  /-- each level reads it its own way: read off its own equation (`TTLib.Chapters.Reading.floorForm`) -/
  | byLevel
  /-- one equation, both readings: a disturbance faster than the floor's own frequency `kv` travels (oscillating), a
      slower one is screened (`TTLib.Chapters.Reading.regime`) -/
  | byRegime
  /-- not chosen: both stay, and the books say so where they choose one -/
  | undecided
  deriving DecidableEq, Repr

/-- The readings a user can pick (USM's READING setting, ISS-142). -/
def readings : List Reading := [.undecided, .screened, .oscillating, .byLevel, .byRegime]

/-- The programme's reading. Undecided from 28 Nov (the author: "neither of us can decide ... let's do 3, and hedge as
    well as an option ... if we genuinely can't decide ... then that's our decision"); decided 9 Dec 01:15 (ISS-142,
    D): both, from one equation, each in its regime (`TTLib.Chapters.Reading.regime`: ω against kv). Both readings stay
    proved (`cScreened`, `cOscillating`); whether nature reads it screened on every floor is open (`cSign`). -/
def programmeReading : Reading := .byRegime

theorem programme_byRegime : programmeReading = .byRegime ∧ readings.length = 5 := ⟨rfl, rfl⟩

/-- Whether one reading, the screened, holds on every floor: open (COID-GRAV-1), and superseded: each floor reads
    its own equation (`TTLib.Chapters.Reading`, 1 Dec), and gravity's floors are `k = 0`, where both readings coincide. -/
opaque masterIsScreened : Prop

def cSign : Claim where
  id := "Core.sign"
  text := "One reading for every floor, the screened (a mass term, decaying), as gravity was thought to need: open, \
    and superseded by each floor's own reading (TTLib.Chapters.Reading: gravity's floors are k = 0, Newton, where the two \
    readings coincide)."
  statement := masterIsScreened

/-! ## 4. The body-neural tensor -/

/-- The body's field and the neural field, as real spaces of `nb` and `nn` components. -/
abbrev Body (nb : ℕ) := Fin nb → ℝ
abbrev Neural (nn : ℕ) := Fin nn → ℝ

/-- Affect: the tensor product of the two. -/
abbrev Affect (nb nn : ℕ) := Body nb ⊗[ℝ] Neural nn

theorem affect_finrank (nb nn : ℕ) : Module.finrank ℝ (Affect nb nn) = nb * nn := by
  simp [Affect, Body, Neural, Module.finrank_tensorProduct]

def cAffect : Claim where
  id := "Core.affect"
  text := "Affect as a body-neural tensor field E_body ⊗ E_neural: a state space of dimension \
    n_body · n_neural."
  statement := ∀ nb nn : ℕ, Module.finrank ℝ (Affect nb nn) = nb * nn

instance : Witness cAffect := .of affect_finrank

/-- That the programme's affect is this tensor: the modelling choice, not a theorem. -/
opaque affectIsTheTensor : Prop

def cAffectIsTensor : Claim where
  id := "Core.affect-is-tensor"
  text := "Felt affect is the body-neural tensor field (the programme's thesis)."
  statement := affectIsTheTensor

/-! ## The zoom's grammar -/

/-- That one response grammar (source, kernel, boundary, response) holds at every level: the zoom's
    organising idea, interpretive, testable level by level. -/
opaque oneGrammar : Prop

def cGrammar : Claim where
  id := "Core.grammar"
  text := "One response grammar at every level: the zoom's organising idea (interpretive), testable \
    level by level."
  statement := oneGrammar

/-! ## 5. The emotion language -/

def cAwe : Claim where
  id := "Core.awe"
  text := "In every interpreter of the emotion language, awe is the blend of fear and surprise."
  statement := ∀ (r : Type) [EmotionLang r],
    (Emotion.awe : r) = EmotionLang.blend EmotionLang.fear EmotionLang.surprise

instance : Witness cAwe := .of fun _ _ => rfl

/-- The core's claims. -/
def claims : List Claim :=
  [cDial, cW8, cScreened, cOscillating, cSign, cAffect, cAffectIsTensor, cGrammar, cAwe]

#status claims

end TTLib.Core
