/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the Sheffield-fitted typical brain, the record (ISS-180), written by
books/T-Theory/neuroscience/sheffield_brain.py on 2026-12-14

Robinson's loop model fitted to 42 Sheffield recordings; the flat sheet with the fits' medians (gee 2.534, gei -6.205, gese 3.868, gesre -4.074e-14, gsrs -0.4364, alpha 191, beta 1108, t0 0.07547),
60 s eyes closed: its alpha peak (mHz; 0 without a peak), line memory (ms), background slope and amplitude DFA
(thousandths); whether it was stable. Registered in commit f0116aa1; judged in `SheffieldModelJudge`. Generated: do
not edit.
-/

namespace TTLib.Books.Neuroscience.SheffieldBrain

def stable : Bool := true
def peak : Int := 9790
def tauM : Int := 96
def chi : Int := 838
def dfa : Int := 587

end TTLib.Books.Neuroscience.SheffieldBrain
