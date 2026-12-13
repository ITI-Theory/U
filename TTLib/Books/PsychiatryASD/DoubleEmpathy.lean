/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Psychiatry and ASD: double empathy on data, the record (ISS-176), written by books/T-Theory/psychiatry-asd/double_empathy.py on 2026-12-13

Schnitzler, Perla and Korn's whole-body synchrony (PsyArXiv 74zqp; OSF pvgwe): per dyad, its type and its mean
interpersonal synchrony (z, thousandths, plus 5000), observed and with shuffled pairs. Registered before the values
were read (ISSUES.md, ISS-176, commit 9b7a18b8); judged in `DoubleEmpathyJudge`. Generated: do not edit.
-/

namespace TTLib.Books.PsychiatryASD.DoubleEmpathy

structure Dyad where
  session : String
  kind : String
  observed : Nat
  shuffled : Nat
  deriving Repr, Inhabited

def dyads : List Dyad :=
  [⟨"testung10_aufgabe", "ASD-ASD", 5105, 5044⟩,
   ⟨"testung11_aufgabe", "ASD-ASD", 5132, 5068⟩,
   ⟨"testung12_aufgabe", "ASD-ASD", 5110, 5066⟩,
   ⟨"testung13_aufgabe", "NT-NT", 5095, 5049⟩,
   ⟨"testung14_aufgabe", "ASD-NT", 5102, 5045⟩,
   ⟨"testung15_aufgabe", "ASD-ASD", 5128, 5051⟩,
   ⟨"testung16_aufgabe", "NT-NT", 5091, 5049⟩,
   ⟨"testung17_aufgabe", "ASD-NT", 5104, 5044⟩,
   ⟨"testung18_aufgabe", "ASD-ASD", 5109, 5061⟩,
   ⟨"testung19_aufgabe", "ASD-ASD", 5120, 5070⟩,
   ⟨"testung1_aufgabe", "NT-NT", 5103, 5050⟩,
   ⟨"testung20_aufgabe", "ASD-ASD", 5106, 5050⟩,
   ⟨"testung21_aufgabe", "ASD-ASD", 5084, 5040⟩,
   ⟨"testung22_aufgabe", "ASD-ASD", 5121, 5051⟩,
   ⟨"testung24_aufgabe", "NT-NT", 5083, 5035⟩,
   ⟨"testung25_aufgabe", "NT-NT", 5093, 5050⟩,
   ⟨"testung26_aufgabe", "ASD-NT", 5097, 5050⟩,
   ⟨"testung27_aufgabe", "ASD-NT", 5120, 5065⟩,
   ⟨"testung28_aufgabe", "ASD-NT", 5119, 5077⟩,
   ⟨"testung29_aufgabe", "ASD-NT", 5110, 5063⟩,
   ⟨"testung2_aufgabe", "NT-NT", 5100, 5043⟩,
   ⟨"testung30_aufgabe", "NT-NT", 5130, 5069⟩,
   ⟨"testung31_aufgabe", "ASD-NT", 5106, 5059⟩,
   ⟨"testung32_aufgabe", "NT-NT", 5107, 5062⟩,
   ⟨"testung33_aufgabe", "NT-NT", 5087, 5039⟩,
   ⟨"testung3_aufgabe", "ASD-NT", 5107, 5051⟩,
   ⟨"testung4_aufgabe", "ASD-NT", 5117, 5065⟩,
   ⟨"testung5_aufgabe", "ASD-NT", 5089, 5046⟩,
   ⟨"testung6_aufgabe", "NT-NT", 5089, 5041⟩,
   ⟨"testung7_aufgabe", "ASD-ASD", 5103, 5052⟩,
   ⟨"testung8_aufgabe002", "NT-NT", 5093, 5046⟩,
   ⟨"testung9_aufgabe", "ASD-ASD", 5113, 5077⟩]

end TTLib.Books.PsychiatryASD.DoubleEmpathy
