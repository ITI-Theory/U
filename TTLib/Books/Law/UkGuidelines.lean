/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: the Sentencing Council's grids, the record (ISS-176), written by books/T-Theory/law/uk_guidelines.py on
2026-12-14

Six offence guidelines for England and Wales (Sentencing Council, OGL v3.0): each main grid's starting points as
severities (discharge 0; fine bands A-F 1-6; community orders 10-12; custody 100 + weeks), rows harm from the most
harmful, columns culpability from the highest. Registered in commit ada4c240; judged in `UkGuidelinesJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.Law.UkGuidelines

structure Grid where
  name : String
  rows : List (List Nat)
  deriving Repr

def grids : List Grid :=
  [⟨"Theft (general)", [[282, 204, 152], [204, 152, 12], [152, 12, 3], [12, 10, 2]]⟩,
   ⟨"Domestic burglary", [[256, 204, 178], [204, 178, 152], [178, 152, 12]]⟩,
   ⟨"Assault occasioning ABH", [[230, 178, 136], [178, 136, 12], [136, 12, 11]]⟩,
   ⟨"Fraud", [[464, 360, 256], [360, 256, 178], [256, 178, 126], [178, 126, 11], [136, 11, 2]]⟩,
   ⟨"Robbery (street)", [[516, 360, 308], [360, 308, 204], [308, 204, 152]]⟩,
   ⟨"Supplying a class A drug", [[828, 620, 464], [672, 516, 360], [542, 334, 256], [386, 282, 178]]⟩]

end TTLib.Books.Law.UkGuidelines
