/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Analysis.Real.Pi.Bounds
import TTLib.Core.Claims

/-!
# Physics: scale time, one shape at every floor? (ISS-176)

Registered before the quality factors were computed (ISSUES.md, ISS-176, commit 7759f5f7). The claim (the 1 Dec chats;
the app's NOW dial): each floor's response is one shape stretched by its own time, `G(t) = g(t/τ)/τ`; a shape's
stretch-free measure is its quality factor `Q` (its frequency over its decay rate), so one shape means one `Q`.

The floors' published values, as recorded (`Published`): hydrogen's 2p-1s line (NIST, `A = 6.2648 × 10⁸ s⁻¹` at
121.567 nm; `Q = 2πν/A`); lead-208's giant dipole resonance (13.5 MeV, width 4 MeV; `Q = E/Γ`); the Earth's ₀S₂
(`Q = 501.7`); a Schwarzschild black hole's fundamental `l = 2` mode (`Mω = 0.3737 - 0.0890 i`; `Q = Re/(2 Im)`); the
passive membrane, first order, which relaxes without ringing (`Q ≤ 1/2`). S1: all within a factor 10; S2: the four
that ring within a factor 100.
-/

namespace TTLib.Books.Physics.ScaleTime

open Real TTLib

/-- The published numbers. -/
structure Floors where
  aH : ℚ          -- hydrogen 2p-1s Einstein A, 1/s
  lamH : ℚ        -- its wavelength, m
  eGDR : ℚ        -- lead-208 GDR energy, MeV
  gGDR : ℚ        -- its width, MeV
  qEarth : ℚ      -- the Earth's 0S2
  reBH : ℚ        -- Schwarzschild l = 2: M Re ω
  imBH : ℚ        -- M Im ω (its magnitude)
  qMembrane : ℚ   -- the passive membrane's Q, an upper bound

def published : Floors := ⟨6.2648e8, 121.567e-9, 13.5, 4, 501.7, 0.3737, 0.0890, 1 / 2⟩

instance : Inhabited Floors := ⟨published⟩

opaque floorsObs : Floors

/-- The record: the floors' values are the cited ones. -/
class Published : Prop where
  floors : floorsObs = published

/-- The speed of light, m/s. -/
def c : ℚ := 299792458

noncomputable def qHydrogen (f : Floors) : ℝ := 2 * π * ((c / f.lamH : ℚ) / f.aH : ℚ)
def qNucleus (f : Floors) : ℚ := f.eGDR / f.gGDR
def qBlackHole (f : Floors) : ℚ := f.reBH / (2 * f.imBH)

theorem hydrogen_big : (10 : ℝ) ^ 7 < qHydrogen published := by
  unfold qHydrogen
  have h : (((c / published.lamH : ℚ) / published.aH : ℚ) : ℝ) > 3.9e6 := by
    norm_num [c, published]
  nlinarith [Real.pi_gt_three]

theorem nucleus_q : qNucleus published = 27 / 8 := by norm_num [qNucleus, published]
theorem blackhole_q : 2 < qBlackHole published ∧ qBlackHole published < 2.1 := by
  constructor <;> norm_num [qBlackHole, published]

/-- S1 as a statement about the floors: every `Q` within a factor 10 of every other. -/
def withinFactor (k : ℝ) (qs : List ℝ) : Prop := ∀ a ∈ qs, ∀ b ∈ qs, a ≤ k * b

noncomputable def ringing (f : Floors) : List ℝ :=
  [qHydrogen f, (qNucleus f : ℝ), (f.qEarth : ℝ), (qBlackHole f : ℝ)]

noncomputable def all (f : Floors) : List ℝ := ringing f ++ [(f.qMembrane : ℝ)]

theorem s2_fails : ¬ withinFactor 100 (ringing published) := by
  intro h
  have := h (qHydrogen published) (by simp [ringing]) (qBlackHole published) (by simp [ringing])
  have hb := blackhole_q.2
  have hh := hydrogen_big
  have hbr : ((qBlackHole published : ℚ) : ℝ) < 2.1 := by unfold qBlackHole; norm_num [published]
  linarith

theorem s1_fails : ¬ withinFactor 10 (all published) := fun h =>
  s2_fails fun a ha b hb => le_trans (h a (by simp [all, ha]) b (by simp [all, hb]))
    (by
      have : (0 : ℝ) ≤ b := by
        simp only [ringing, List.mem_cons, List.mem_nil_iff, or_false] at hb
        rcases hb with rfl | rfl | rfl | rfl
        · unfold qHydrogen
          have : (0 : ℝ) ≤ (((c / published.lamH : ℚ) / published.aH : ℚ) : ℝ) := by norm_num [c, published]
          exact mul_nonneg (mul_nonneg (by norm_num) Real.pi_pos.le) this
        · norm_num [qNucleus, published]
        · norm_num [published]
        · norm_num [qBlackHole, published]
      nlinarith)

def cS1 : Claim where
  id := "Physics.s1-one-shape"
  text := "Registered S1: the floors' quality factors (hydrogen's line, lead-208's giant resonance, the Earth's 0S2, a \
    black hole's ringdown, the passive membrane) lie within a factor 10 of each other: one shape, one Q."
  statement := ∀ [Published], withinFactor 10 (all floorsObs)
  denial := ∀ [Published], ¬ withinFactor 10 (all floorsObs)

instance : Refutation cS1 := .ofDenial fun {h} => by rw [h.floors]; exact s1_fails

def cS2 : Claim where
  id := "Physics.s2-ringing"
  text := "Registered S2, weaker: the four floors that ring lie within a factor 100 of each other."
  statement := ∀ [Published], withinFactor 100 (ringing floorsObs)
  denial := ∀ [Published], ¬ withinFactor 100 (ringing floorsObs)

instance : Refutation cS2 := .ofDenial fun {h} => by rw [h.floors]; exact s2_fails

def cSpan : Claim where
  id := "Physics.scale-span"
  text := "What holds: the floors' quality factors run from at most 1/2 (the membrane, which does not ring) through \
    about 2 (a black hole) and 3.4 (a nucleus) to 502 (the Earth) and more than ten million (hydrogen): the shapes \
    differ by more than six orders of magnitude, so scale time does not make the floors respond alike."
  statement := ∀ [Published], floorsObs.qMembrane ≤ 1 / 2 ∧ (10 : ℝ) ^ 7 < qHydrogen floorsObs ∧
    qNucleus floorsObs = 27 / 8 ∧ qBlackHole floorsObs < 2.1 ∧ floorsObs.qEarth = 501.7

instance : Witness cSpan := .of fun {h} => by
  rw [h.floors]
  exact ⟨by norm_num [published], hydrogen_big, nucleus_q, blackhole_q.2, by norm_num [published]⟩

def claims : List Claim := [cS1, cS2, cSpan]

end TTLib.Books.Physics.ScaleTime
