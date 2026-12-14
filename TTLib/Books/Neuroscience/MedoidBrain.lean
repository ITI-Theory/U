/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the medoid typical brain, the record (ISS-180), written by
books/T-Theory/neuroscience/medoid_brain.py on 2026-12-14

The Sheffield recording nearest the population's medians (number 52: line memory 248 ms, DFA
718, peak 10115 mHz), its peak-weighted fit (gee 5.623e-29, gei -9.188, gese 7.686, gesre -1.452e-17, gsrs -0.192, alpha 200, beta 1600, t0 0.08037),
the flat sheet 60 s eyes closed: whether stable, its alpha peak (mHz; 0 without a peak), line memory (ms), background
slope and amplitude DFA (thousandths). Registered in commit 72d8d09f; judged in `LoopLinewidthJudge`. Generated: do not
edit.
-/

namespace TTLib.Books.Neuroscience.MedoidBrain

def recording : Nat := 52
def stable : Bool := true
def peak : Int := 9500
def tauM : Int := 159
def chi : Int := 583
def dfa : Int := 601

end TTLib.Books.Neuroscience.MedoidBrain
