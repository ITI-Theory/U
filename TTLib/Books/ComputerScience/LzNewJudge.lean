/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.LzNew

/-!
# Computer Science: information and complexity on unseen subjects, judged (ISS-176)

Registered after Z1 and because of it, before these subjects were read (ISSUES.md, ISS-176, commit 04b3e072); the
record `LzNew` is written by lz_eeg.py with the argument new. Z4: band-passed 1-40 Hz, the eyes-open minute more complex
in at least two thirds of the subjects that load. Z5: fewer rises raw than band-passed.
-/

namespace TTLib.Books.ComputerScience.LzNewJudge

open TTLib LzNew

opaque subjectsObs : List Subject

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  subjects : subjectsObs = LzNew.subjects

def risesBand (ss : List Subject) : Nat := (ss.filter (fun s => decide (s.closedBand < s.openBand))).length
def risesRaw (ss : List Subject) : Nat := (ss.filter (fun s => decide (s.closedRaw < s.openRaw))).length

theorem thirty : LzNew.subjects.length = 30 := rfl

def cZ4 : Claim where
  id := "ComputerScience.z4-band-complexity-new"
  text := "Registered Z4, on thirty unseen subjects: band-passed 1-40 Hz, opening the eyes raises Lempel-Ziv complexity \
    in at least two thirds. It does in 14 of 30: the first set's 20 of 30, found after looking, does not replicate."
  statement := ∀ [Recorded], 2 * subjectsObs.length ≤ 3 * risesBand subjectsObs
  denial := ∀ [Recorded], ¬ 2 * subjectsObs.length ≤ 3 * risesBand subjectsObs

set_option maxRecDepth 8000 in
instance : Refutation cZ4 := .ofDenial fun {h} => by rw [h.subjects]; decide

def cZ5 : Claim where
  id := "ComputerScience.z5-raw-fewer"
  text := "Registered Z5: raw, fewer rises than band-passed. Yes, narrowly: 12 against 14."
  statement := ∀ [Recorded], risesRaw subjectsObs < risesBand subjectsObs

set_option maxRecDepth 8000 in
instance : Witness cZ5 := .of fun {h} => by rw [h.subjects]; decide

def claims : List Claim := [cZ4, cZ5]

end TTLib.Books.ComputerScience.LzNewJudge
