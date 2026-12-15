/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Rat.Defs
import TTLib.Core.Claims
import TTLib.Books.PsychiatryASD.StartingData

/-!
# The chemistry of starting, judged (Psychiatry and ASD, S1-S3)

Registered in commit b51cd4b2 before any reaction time was downloaded; the record `StartingData` is written by
books/T-Theory/psychiatry-asd/starting.py from OpenNeuro ds005899. Per child, from the kept reaction times `xᵢ` in
whole ms (`n` of them, sum `S`): `A = Σ (n xᵢ - S)³`, so the third central moment is `A / n⁴`, the ex-Gaussian tail
`τ³ = A / (2 n⁴)` (a negative `A` counts as `τ = 0`), and the tail's share of the mean `(τ / mean)³ = A / (2 n S³)`.
Cubes keep order, so the groups are compared on them. A group's median is its lower middle value (the registration
named no convention; disclosed). Everything is decided in the kernel on the record as written.
-/

namespace TTLib.Books.PsychiatryASD.StartingJudge

open TTLib

abbrev Child := String × Nat × Nat × Nat × List Nat

opaque childrenObs : List Child

class Recorded : Prop where
  children : childrenObs = StartingData.children

def cubeSum (xs : List Nat) : Int :=
  let n : Int := xs.length; let s : Int := (xs.map (fun (x : Nat) => (x : Int))).sum
  (xs.map fun (x : Nat) => (n * (x : Int) - s) ^ 3).sum

/-- `τ³`, the ex-Gaussian tail cubed, in ms³. -/
def tauCube (c : Child) : ℚ :=
  let xs := c.2.2.2.2; let n : ℚ := xs.length
  max 0 ((cubeSum xs : ℚ) / (2 * n ^ 4))

/-- `(τ / mean)³`. -/
def shareCube (c : Child) : ℚ :=
  let xs := c.2.2.2.2; let n : ℚ := xs.length; let s : ℚ := (xs.map (fun (x : Nat) => (x : ℚ))).sum
  max 0 ((cubeSum xs : ℚ) / (2 * n * s ^ 3))

/-- Wrong-direction presses per go trial. -/
def wrongRate (c : Child) : ℚ := (c.2.2.2.1 : ℚ) / c.2.2.1

def insertQ (x : ℚ) : List ℚ → List ℚ
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insertQ x ys

def sortQ : List ℚ → List ℚ
  | [] => []
  | x :: xs => insertQ x (sortQ xs)

/-- The lower middle value. -/
def median (xs : List ℚ) : ℚ := (sortQ xs).getD ((xs.length - 1) / 2) 0

def group (d : List Child) (g : Nat) : List Child := d.filter (·.2.1 == g)

def s1 (d : List Child) : Bool := decide (median ((group d 0).map tauCube) < median ((group d 1).map tauCube))
def s2 (d : List Child) : Bool := decide (median ((group d 0).map shareCube) < median ((group d 1).map shareCube))
def s3 (d : List Child) : Bool := decide (median ((group d 0).map wrongRate) < median ((group d 1).map wrongRate))

def cS1 : Claim where
  id := "PsychiatryASD.s1-adhd-tail"
  text := "Registered S1 (the tilt against heat alone): on OpenNeuro ds005899's go trials, the ADHD group's median \
    ex-Gaussian tail tau (from the third moment) exceeds the typically developing group's."
  statement := ∀ [Recorded], s1 childrenObs = true
  denial := ∀ [Recorded], ¬ s1 childrenObs = true

set_option maxHeartbeats 0 in
instance : Refutation cS1 := .ofDenial fun {h} => by rw [h.children]; decide +kernel

def cS2 : Claim where
  id := "PsychiatryASD.s2-adhd-tail-share"
  text := "Registered S2 (the tail more than the centre): the ADHD group's median tau / mean exceeds the typically \
    developing group's."
  statement := ∀ [Recorded], s2 childrenObs = true
  denial := ∀ [Recorded], ¬ s2 childrenObs = true

set_option maxHeartbeats 0 in
instance : Refutation cS2 := .ofDenial fun {h} => by rw [h.children]; decide +kernel

def cS3 : Claim where
  id := "PsychiatryASD.s3-adhd-wrong-direction"
  text := "Registered S3 (undirected escapes): the ADHD group's median rate of wrong-direction presses on go trials \
    exceeds the typically developing group's."
  statement := ∀ [Recorded], s3 childrenObs = true
  denial := ∀ [Recorded], ¬ s3 childrenObs = true

set_option maxHeartbeats 0 in
instance : Refutation cS3 := .ofDenial fun {h} => by rw [h.children]; decide +kernel

def claims : List Claim := [cS1, cS2, cS3]

end TTLib.Books.PsychiatryASD.StartingJudge
