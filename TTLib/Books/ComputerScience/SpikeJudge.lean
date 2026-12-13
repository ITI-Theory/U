/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.Spike

/-!
# Computer Science: the tall thin barrier, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit 8face325); the record `Spike` is written by
books/T-Theory/computer-science/spike_barrier.py. Farhi, Goldstone and Gutmann's spike of height sqrt(n) on the cost
f(w) = w, thin (one weight) or wide (about sqrt(n) weights), n = 16 ... 512.

B1 (the quantum adiabatic algorithm crosses a thin barrier): the thin spike's minimum gap at n = 512 is at least its
gap at 16 over 32^2. B2 (thermal annealing does not): the best-temperature Metropolis time at 512 exceeds the time at
16 times 32^4. B3 (thinness is what matters): the wide spike's gap at 512 is below its gap at 16 over 32^2. B4 (no
tunnelling needed): on the thin spike the semiclassical energy has exactly one local minimum at every s and n.
-/

namespace TTLib.Books.ComputerScience.SpikeJudge

open TTLib Spike

opaque rowsObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  rows : rowsObs = Spike.rows

/-- The record's order: thin then wide, n = 16 ... 512. -/
theorem order : Spike.rows.map (fun r => (r.kind, r.n)) =
    [0, 1].flatMap fun k => [16, 32, 64, 128, 256, 512].map fun n => (k, n) := rfl

def get (l : List Row) (k n : Nat) : Row := (l.find? fun r => r.kind == k && r.n == n).getD default

def thin (l : List Row) : List Row := l.filter (·.kind = 0)
def wide (l : List Row) : List Row := l.filter (·.kind = 1)

def cB1 : Claim where
  id := "ComputerScience.b1-quantum-crosses-thin"
  text := "Registered B1: on a thin spike of height sqrt(n), the quantum adiabatic algorithm's minimum gap shrinks no \
    faster than n^-2 between n = 16 and 512. It does not shrink at all: 0.480 at 16, 0.482 at 512."
  statement := ∀ [Recorded], (get rowsObs 0 16).gap ≤ (get rowsObs 0 512).gap * 1024
  denial := ∀ [Recorded], ¬ (get rowsObs 0 16).gap ≤ (get rowsObs 0 512).gap * 1024

instance : Witness cB1 := .of fun {h} => by
  rw [h.rows]; decide

def cB2 : Claim where
  id := "ComputerScience.b2-thermal-fails-thin"
  text := "Registered B2: on the same spike, Metropolis at its best fixed temperature needs a time that grows faster \
    than n^4. It grows from about 10^3 steps at n = 16 to about 10^23 at 512."
  statement := ∀ [Recorded], (get rowsObs 0 16).tau * 32 ^ 4 < (get rowsObs 0 512).tau
  denial := ∀ [Recorded], ¬ (get rowsObs 0 16).tau * 32 ^ 4 < (get rowsObs 0 512).tau

instance : Witness cB2 := .of fun {h} => by
  rw [h.rows]; decide

def cB3 : Claim where
  id := "ComputerScience.b3-thinness-matters"
  text := "Registered B3: on a wide spike (about sqrt(n) weights, the same height) the quantum gap shrinks faster than \
    n^-2 between n = 16 and 512. It does not: it falls by a factor of about 300, slower than n^-2."
  statement := ∀ [Recorded], (get rowsObs 1 512).gap * 1024 < (get rowsObs 1 16).gap
  denial := ∀ [Recorded], ¬ (get rowsObs 1 512).gap * 1024 < (get rowsObs 1 16).gap

instance : Refutation cB3 := .ofDenial fun {h} => by
  rw [h.rows]; decide

def cB4 : Claim where
  id := "ComputerScience.b4-no-tunnelling-thin"
  text := "Registered B4: on the thin spike the spin-coherent (semiclassical) energy has exactly one local minimum at \
    every s and every n, so a classical spin following it slowly reaches the optimum without tunnelling."
  statement := ∀ [Recorded], (thin rowsObs).all (·.minima = 1) = true
  denial := ∀ [Recorded], ¬ (thin rowsObs).all (·.minima = 1) = true

instance : Witness cB4 := .of fun {h} => by
  rw [h.rows]; decide

def cWhatHolds : Claim where
  id := "ComputerScience.spike-what-holds"
  text := "What holds: on the wide spike the quantum gap falls by less than a factor of 300 from n = 16 to 512, while \
    the semiclassical energy has two local minima at every n, a barrier a slowly following classical spin cannot \
    cross; thermal annealing needs more than 10^22 steps at n = 512 on both spikes."
  statement := ∀ [Recorded], (get rowsObs 1 16).gap < (get rowsObs 1 512).gap * 300 ∧
    (wide rowsObs).all (·.minima = 2) = true ∧
    10 ^ 22 < (get rowsObs 0 512).tau ∧ 10 ^ 22 < (get rowsObs 1 512).tau

instance : Witness cWhatHolds := .of fun {h} => by
  rw [h.rows]; decide

def claims : List Claim := [cB1, cB2, cB3, cB4, cWhatHolds]

end TTLib.Books.ComputerScience.SpikeJudge
