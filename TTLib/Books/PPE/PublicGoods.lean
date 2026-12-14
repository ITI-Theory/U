/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: collective action, basins against a slide, the record (ISS-176), written by books/T-Theory/ppe/public_goods.py on
2026-12-14

Wang, Hilbe and Zhang's public goods games (Zenodo 10.5281/zenodo.16918146, CC BY 4.0), session-1 pairs. Per game: the
number of pairs, how many contributed less over the last 5 rounds than the first 5, and Sarle's bimodality coefficient
of the pairs' last-5 means (thousandths). Registered in commit 0c185b0e; judged in `PublicGoodsJudge`. Generated: do
not edit.
-/

namespace TTLib.Books.PPE.PublicGoods

structure Game where
  name : String
  pairs : Nat
  declined : Nat
  bimodality : Nat
  deriving Repr

def games : List Game :=
  [⟨"threshold", 277, 130, 801⟩,
   ⟨"linear", 275, 118, 674⟩]

end TTLib.Books.PPE.PublicGoods
