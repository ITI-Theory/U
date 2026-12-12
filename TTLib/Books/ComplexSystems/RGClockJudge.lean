/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.RGClock
import TTLib.Books.ComplexSystems.RGJudge

/-!
# Complex Systems: the flock renormalised on its own clock, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit 182ecb8a); the record `RGClock` is written by
books/T-Theory/complex-systems/flock_rg_clock.py from the flocks and blocks of `RG`. A block of b birds answers over
tau = b^(z/2) birds' steps, z = 1 (ballistic) and z = 2 (diffusive). Criteria on the means over the ten seeds, compared
as sums.

T0, a check: at b = 1, tau = 1 the fit equals `RG`'s. T1: with z = 2, R^2_16 ≥ R^2_1 / 2 and a_16 ≥ 0.25. T2: the same
with z = 1. T3: with z = 2, a_64 ≥ 0.25.
-/

namespace TTLib.Books.ComplexSystems.RGClockJudge

open TTLib RGClock

opaque fitsObs : List Fit

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  fits : fitsObs = RGClock.fits

/-- The record's order, checked: seed by seed, b = 1, 4, 16, 64, z = 1 then 2. -/
theorem order : RGClock.fits.map (fun f => (f.seed, f.block, f.z)) =
    (List.range 10).flatMap fun s => [1, 4, 16, 64].flatMap fun b => [1, 2].map fun z => (s, b, z) := rfl

/-- The fit for seed `s`, block index `i` (0: b = 1, 1: 4, 2: 16, 3: 64), clock `z`. -/
def pick (l : List Fit) (s i z : Nat) : Fit := l.getD (8 * s + 2 * i + (z - 1)) default

def sumA (l : List Fit) (i z : Nat) : Int := ((List.range 10).map fun s => (pick l s i z).coupling).sum
def sumR2 (l : List Fit) (i z : Nat) : Int := ((List.range 10).map fun s => (pick l s i z).r2).sum

/-- The registered survival test on clock `z`, at block index 2 (b = 16). -/
def survives (l : List Fit) (z : Nat) : Prop := sumR2 l 0 z ≤ 2 * sumR2 l 2 z ∧ 2500 ≤ sumA l 2 z

instance (l : List Fit) (z : Nat) : Decidable (survives l z) := by unfold survives; infer_instance

def cT0 : Claim where
  id := "ComplexSystems.t0-same-flocks"
  text := "Registered T0, a check: at b = 1 and tau = 1 the clock record's fits equal the one-step record's, on both \
    clocks and every seed (the same flocks)."
  statement := ∀ [Recorded] [RGJudge.Recorded], ∀ s ∈ List.range 10, ∀ z ∈ [1, 2],
    (pick fitsObs s 0 z).coupling = (RGJudge.pick RGJudge.fitsObs s 0).coupling ∧
    (pick fitsObs s 0 z).noise = (RGJudge.pick RGJudge.fitsObs s 0).noise ∧
    (pick fitsObs s 0 z).r2 = (RGJudge.pick RGJudge.fitsObs s 0).r2

instance : Witness cT0 := .of fun {h} {g} => by
  rw [h.fits, g.fits]; decide

def cT1 : Claim where
  id := "ComplexSystems.t1-diffusive-clock"
  text := "Registered T1 (the rule survives on the diffusive clock, z = 2): at b = 16 the block rule's R^2 is at least \
    half the birds' and its coupling at least 0.25. It is not: R^2 0.079 against 0.464, a 0.20."
  statement := ∀ [Recorded], survives fitsObs 2
  denial := ∀ [Recorded], ¬ survives fitsObs 2

instance : Refutation cT1 := .ofDenial fun {h} => by
  rw [h.fits]; decide

def cT2 : Claim where
  id := "ComplexSystems.t2-ballistic-clock"
  text := "Registered T2 (the same on the ballistic clock, z = 1). It is not: R^2 0.035, a 0.079."
  statement := ∀ [Recorded], survives fitsObs 1
  denial := ∀ [Recorded], ¬ survives fitsObs 1

instance : Refutation cT2 := .ofDenial fun {h} => by
  rw [h.fits]; decide

def cT3 : Claim where
  id := "ComplexSystems.t3-largest-block"
  text := "Registered T3 (to the largest block): with z = 2, the coupling at b = 64 is at least 0.25. It is 0.11, \
    the seeds spread from -0.07 to 0.32 over 14-17 blocks."
  statement := ∀ [Recorded], 2500 ≤ sumA fitsObs 3 2
  denial := ∀ [Recorded], ¬ 2500 ≤ sumA fitsObs 3 2

instance : Refutation cT3 := .ofDenial fun {h} => by
  rw [h.fits]; decide

def cClockHelps : Claim where
  id := "ComplexSystems.rg-clock-helps"
  text := "What holds: giving a block time to answer recovers part of the coupling, the diffusive clock more than the \
    ballistic: at b = 4 the mean coupling is 0.50, 0.41 and 0.33 on the diffusive clock, the ballistic and one step; \
    at b = 16, 0.20, 0.079 and 0.030. The coupling still falls with the block, on every clock."
  statement := ∀ [Recorded] [RGJudge.Recorded],
    (∀ i ∈ [1, 2], RGJudge.sumA RGJudge.fitsObs i < sumA fitsObs i 1 ∧ sumA fitsObs i 1 < sumA fitsObs i 2) ∧
    ∀ z ∈ [1, 2], sumA fitsObs 2 z < sumA fitsObs 1 z ∧ sumA fitsObs 1 z < sumA fitsObs 0 z

instance : Witness cClockHelps := .of fun {h} {g} => by
  rw [h.fits, g.fits]; decide

def claims : List Claim := [cT0, cT1, cT2, cT3, cClockHelps]

end TTLib.Books.ComplexSystems.RGClockJudge
