/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: differentiation by arousal, the record (ISS-176), written by
books/T-Theory/neuroscience/arousal_differentiation.py on 2026-12-14

Kossakowski et al. 2017 (CC BY 4.0), one person, 1473 complete beeps in arousal tertiles (restless and agitated).
Per tertile: beeps, items dropped as constant, and the differentiation 1 - mean Spearman correlation of the twelve
mood items (thousandths). Registered in commit d209492a; judged in `ArousalDiffJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.ArousalDiff

def beeps : List Nat := [491, 491, 491]
def dropped : List Nat := [0, 0, 0]
def differentiation : List Int := [978, 984, 996]

end TTLib.Books.Neuroscience.ArousalDiff
