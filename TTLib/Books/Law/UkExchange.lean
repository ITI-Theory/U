/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: the exchange law on unseen grids, the record (ISS-176, E1-E4), written by books/T-Theory/law/uk_exchange.py on
2026-12-14

Sentencing Council guidelines (OGL v3.0) named in the registration (commit 88c4a8c8): each main grid's starting points
as severities (discharge 0; fine bands A-F 1-6; community orders 10-12; custody 100 + weeks), rows harm from the most
harmful, columns culpability from the highest; `drug` marks the grids whose culpability is a role. Generated: do not
edit.
-/

namespace TTLib.Books.Law.UkExchange

structure Grid where
  name : String
  drug : Bool
  rows : List (List Nat)
  deriving Repr

def grids : List Grid :=
  [⟨"Non-domestic burglary", false, [[204, 152, 126], [152, 126, 11], [126, 11, 2]]⟩,
   ⟨"Aggravated burglary", false, [[620, 516, 412], [516, 412, 308], [412, 308, 204]]⟩,
   ⟨"Handling stolen goods", false, [[360, 256, 152], [256, 152, 12], [152, 12, 3], [12, 10, 2]]⟩,
   ⟨"Theft from a shop or stall", false, [[126, 11, 3], [112, 10, 2], [12, 3, 1]]⟩,
   ⟨"Robbery (dwelling)", false, [[776, 516, 360], [516, 360, 256], [360, 256, 178]]⟩,
   ⟨"Inflicting GBH / unlawful wounding (s20)", false, [[308, 256, 204], [256, 204, 152], [204, 152, 126]]⟩,
   ⟨"Causing GBH with intent (s18)", false, [[724, 464, 360], [464, 360, 308], [360, 308, 256]]⟩,
   ⟨"Arson", false, [[308, 178, 139], [204, 139, 12], [152, 12, 10]]⟩,
   ⟨"Money laundering", false, [[620, 464, 308], [516, 412, 282], [464, 360, 256], [360, 256, 178], [256, 178, 126], [152, 12, 10]]⟩,
   ⟨"Blackmail", false, [[412, 308, 204], [308, 204, 152], [204, 152, 126]]⟩,
   ⟨"Harassment / stalking (fear of violence)", false, [[360, 230, 136, 112], [230, 136, 112, 12], [136, 112, 12, 10]]⟩,
   ⟨"Production of a controlled drug", true, [[828, 620, 464], [672, 516, 360], [542, 334, 256], [386, 282, 178]]⟩,
   ⟨"Importation of a controlled drug", true, [[828, 620, 516], [672, 516, 412], [542, 412, 256], [360, 256, 10]]⟩]

end TTLib.Books.Law.UkExchange
