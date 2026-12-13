/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The working model, step 3h (I): the ideal Hopfield network on the sheet's parcels (ISS-180), written by books/T-Theory/neuroscience/hopfield_ideal.py on 2026-12-13

A discrete Hopfield network on the 64 parcels, Hebb's W, the same patterns and cue plans as W6 (M = 6, seed 101) and
W7's cold run (M = 9, seed 202); zero temperature, units updated one at a time in fixed order until none changes (the
longest took 8 sweeps); recalled if the overlap is at least 0.9. Registered (ISSUES.md, ISS-180, commit
12e847f7, after step 3g and because of it); judged in `MemoryFJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.IdealRun

/-- Recall of 100 cues (30% of signs flipped), six patterns. -/
def recallSix : Nat := 72

/-- The same with nine patterns. -/
def recallNine : Nat := 43

end TTLib.Books.Neuroscience.IdealRun
