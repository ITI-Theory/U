/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.Dfa

/-!
# Neuroscience: memory in time, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit bdaed63c); the record `Dfa` is written by
books/T-Theory/neuroscience/memory_dfa.py. Detrended fluctuation analysis exponents in thousandths (500: no memory).

D1 (memory beyond the alpha line, in its amplitude): the EEG exponent exceeds its phase-randomised control's by at
least 0.05 in at least 20 of 30. D2: the EEG exponent at least 0.55 in at least 20 of 30. D3 (memory beyond the
0.1 Hz line, in the heart): the RR exponent over 16-64 beats at least 0.55 in at least 27 of 40. D4, a check: the
controls' median within 0.40-0.65 (the median of an even count taken as the upper middle value).
-/

namespace TTLib.Books.Neuroscience.DfaJudge

open TTLib Dfa

opaque eegObs : List Eeg
opaque heartObs : List Heart

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  eeg : eegObs = Dfa.eeg
  heart : heartObs = Dfa.heart

/-- The record's order: EEG subjects 1 to 30, heart records 1 to 40. -/
theorem order : Dfa.eeg.map (·.id) = (List.range 30).map (· + 1) ∧
    Dfa.heart.map (·.n) = (List.range 40).map (· + 1) := ⟨rfl, rfl⟩

/-- Structural insertion sort, so that `decide` can evaluate it. -/
def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

def sort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (sort xs)

def median (l : List Nat) : Nat := (sort l).getD (l.length / 2) 0

def beyond (l : List Eeg) : Nat := (l.filter fun e => e.control + 50 ≤ e.alpha).length

def cD1 : Claim where
  id := "Neuroscience.d1-alpha-amplitude-memory"
  text := "Registered D1: the alpha rhythm's amplitude carries memory its spectrum cannot show: its DFA exponent over \
    2-10 s exceeds that of a phase-randomised copy (same spectrum) by at least 0.05 in at least 20 of 30 subjects. It \
    does in 19."
  statement := ∀ [Recorded], 20 ≤ beyond eegObs
  denial := ∀ [Recorded], ¬ 20 ≤ beyond eegObs

instance : Refutation cD1 := .ofDenial fun {h} => by
  rw [h.eeg]; decide

def cD2 : Claim where
  id := "Neuroscience.d2-alpha-amplitude-persistent"
  text := "Registered D2: the alpha amplitude's DFA exponent over 2-10 s is at least 0.55 in at least 20 of 30 \
    subjects. It is in 26."
  statement := ∀ [Recorded], 20 ≤ (eegObs.filter (550 ≤ ·.alpha)).length
  denial := ∀ [Recorded], ¬ 20 ≤ (eegObs.filter (550 ≤ ·.alpha)).length

instance : Witness cD2 := .of fun {h} => by
  rw [h.eeg]; decide

def cD3 : Claim where
  id := "Neuroscience.d3-heart-memory"
  text := "Registered D3: heart rate at rest carries memory far beyond its 0.1 Hz line: the RR intervals' DFA exponent \
    over 16-64 beats (about 15 s to a minute) is at least 0.55 in at least 27 of 40 records. It is in all 40, from 0.79 \
    to 1.25."
  statement := ∀ [Recorded], 27 ≤ (heartObs.filter (550 ≤ ·.rr)).length
  denial := ∀ [Recorded], ¬ 27 ≤ (heartObs.filter (550 ≤ ·.rr)).length

instance : Witness cD3 := .of fun {h} => by
  rw [h.heart]; decide

def cD4 : Claim where
  id := "Neuroscience.d4-dfa-control"
  text := "Registered D4, a check: the phase-randomised controls' median exponent lies within 0.40-0.65. It is 0.633: \
    inside, but above the 0.5 of no memory, so a minute of EEG leaves the method a bias and a wide spread."
  statement := ∀ [Recorded], 400 ≤ median (eegObs.map (·.control)) ∧ median (eegObs.map (·.control)) ≤ 650
  denial := ∀ [Recorded], ¬ (400 ≤ median (eegObs.map (·.control)) ∧ median (eegObs.map (·.control)) ≤ 650)

instance : Witness cD4 := .of fun {h} => by
  rw [h.eeg]; decide

def cWhatHolds : Claim where
  id := "Neuroscience.dfa-what-holds"
  text := "What holds: the alpha amplitude's exponent exceeds its control's in 20 of 30 subjects (by 0.05 or more in \
    19), the control's median being 0.633; every heart record persists over 16-64 beats, the least at 0.785."
  statement := ∀ [Recorded], (eegObs.filter fun e => e.control < e.alpha).length = 20 ∧ beyond eegObs = 19 ∧
    median (eegObs.map (·.control)) = 633 ∧ (sort (heartObs.map (·.rr))).head? = some 785

instance : Witness cWhatHolds := .of fun {h} => by
  rw [h.eeg, h.heart]; decide

def claims : List Claim := [cD1, cD2, cD3, cD4, cWhatHolds]

end TTLib.Books.Neuroscience.DfaJudge
