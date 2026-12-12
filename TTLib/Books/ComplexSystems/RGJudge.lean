/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.RG

/-!
# Complex Systems: the flock renormalised, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit e23c4fc7); the record `RG` is written by
books/T-Theory/complex-systems/flock_rg.py. Does a coarse-grained flock obey the birds' rule with a renormalised
coupling? Blocks of b = 1, 4, 16, 64 agents; per block and step, the turn fitted against the drive towards the
neighbouring blocks: the coupling a_b, the noise sigma_b, R^2_b. The criteria are on the means over the ten seeds,
compared here as sums (the same ten seeds at every b).

R1: R^2_16 ≥ R^2_1 / 2. R2: a_16 ≥ 0.25. R3: the exponent x of sigma_b ~ b^-x is below 0.4.

R3 is decided from the noise itself, not from the script's exponent. With log b = k log 4 (k = 0..3), the
least-squares slope is x = -Σ (k - 3/2) log sigma_k / (5 log 4), so x < c exactly when
sigma_1³ sigma_4 < 4^(10c) sigma_16 sigma_64³: 256 for c = 0.4, 1024 for c = 1/2 (independent noise). Both sides have
degree four, so sums over seeds may stand for means and the unit cancels.
-/

namespace TTLib.Books.ComplexSystems.RGJudge

open TTLib RG

opaque fitsObs : List Fit

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  fits : fitsObs = RG.fits

/-- The record's order, checked: seed by seed, b = 1, 4, 16, 64. -/
theorem order : RG.fits.map (fun f => (f.seed, f.block)) =
    (List.range 10).flatMap fun s => [1, 4, 16, 64].map fun b => (s, b) := rfl

/-- The fit for seed `s` at block index `i` (0: b = 1, 1: 4, 2: 16, 3: 64). -/
def pick (l : List Fit) (s i : Nat) : Fit := l.getD (4 * s + i) default

/-- Sums over the ten seeds at block index `i`: the coupling, R^2, the noise. -/
def sumA (l : List Fit) (i : Nat) : Int := ((List.range 10).map fun s => (pick l s i).coupling).sum
def sumR2 (l : List Fit) (i : Nat) : Int := ((List.range 10).map fun s => (pick l s i).r2).sum
def sumN (l : List Fit) (i : Nat) : Nat := ((List.range 10).map fun s => (pick l s i).noise).sum

/-- `x < c` for `c = e / 10`, as `sigma_1³ sigma_4 < 4^e sigma_16 sigma_64³`. -/
def slopeBelow (l : List Fit) (e : Nat) : Prop :=
  sumN l 0 ^ 3 * sumN l 1 < 4 ^ e * sumN l 2 * sumN l 3 ^ 3

instance (l : List Fit) (e : Nat) : Decidable (slopeBelow l e) := by unfold slopeBelow; infer_instance

def cR1 : Claim where
  id := "ComplexSystems.r1-rule-survives"
  text := "Registered R1 (the rule survives coarse-graining): the block rule's R^2 at b = 16 is at least half the \
    birds' (mean over ten seeds). It is not: 0.014 against 0.464."
  statement := ∀ [Recorded], sumR2 fitsObs 0 ≤ 2 * sumR2 fitsObs 2
  denial := ∀ [Recorded], ¬ sumR2 fitsObs 0 ≤ 2 * sumR2 fitsObs 2

instance : Refutation cR1 := .ofDenial fun {h} => by
  rw [h.fits]; decide

def cR2 : Claim where
  id := "ComplexSystems.r2-coupling-renormalises"
  text := "Registered R2 (the coupling renormalises, it does not vanish): the mean block coupling at b = 16 is at least \
    0.25. It is 0.030."
  statement := ∀ [Recorded], 2500 ≤ sumA fitsObs 2
  denial := ∀ [Recorded], ¬ 2500 ≤ sumA fitsObs 2

instance : Refutation cR2 := .ofDenial fun {h} => by
  rw [h.fits]; decide

def cR3 : Claim where
  id := "ComplexSystems.r3-scale-free-noise"
  text := "Registered R3 (the massless reading): the block noise falls more slowly than independent averaging, the \
    exponent x of sigma_b ~ b^-x below 0.4. It is 0.51."
  statement := ∀ [Recorded], slopeBelow fitsObs 4
  denial := ∀ [Recorded], ¬ slopeBelow fitsObs 4

instance : Refutation cR3 := .ofDenial fun {h} => by
  rw [h.fits]; decide

def cFades : Claim where
  id := "ComplexSystems.rg-fades"
  text := "What holds: under one-step block coarse-graining the alignment coupling fades at every step of scale \
    (mean a 0.854, 0.33, 0.030, 0.003 at b = 1, 4, 16, 64), and the block noise falls at least as fast as \
    independent averaging (x ≥ 1/2; 0.51). At the scale of a few dozen birds the one-step rule is gone."
  statement := ∀ [Recorded], (sumA fitsObs 3 < sumA fitsObs 2 ∧ sumA fitsObs 2 < sumA fitsObs 1 ∧
    sumA fitsObs 1 < sumA fitsObs 0) ∧ ¬ slopeBelow fitsObs 5

instance : Witness cFades := .of fun {h} => by
  rw [h.fits]; decide

def claims : List Claim := [cR1, cR2, cR3, cFades]

end TTLib.Books.ComplexSystems.RGJudge
