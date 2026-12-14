/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Economics: markets near criticality, the record (ISS-176), written by books/T-Theory/economics/criticality.py on
2026-12-14

20 large US stocks (Zenodo 10.5281/zenodo.20192822, CC BY 4.0), daily log returns. Per stock (thousandths): the Hill tail
exponent on the largest 5% of absolute returns, the DFA exponent of |returns|, the same on shuffled returns. Registered
in commit 5b8ecc40; judged in `CriticalityJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Economics.Criticality

structure Stock where
  name : String
  hill : Nat
  dfa : Nat
  dfaShuffled : Nat
  deriving Repr

def stocks : List Stock :=
  [⟨"AAPL", 3338, 783, 496⟩,
   ⟨"BA", 2948, 846, 498⟩,
   ⟨"CAT", 3321, 837, 512⟩,
   ⟨"CRM", 2872, 830, 488⟩,
   ⟨"CVX", 3250, 897, 517⟩,
   ⟨"HD", 2885, 837, 525⟩,
   ⟨"JNJ", 3374, 860, 517⟩,
   ⟨"JPM", 2787, 932, 495⟩,
   ⟨"KO", 3127, 890, 489⟩,
   ⟨"MCD", 3205, 851, 511⟩,
   ⟨"MSFT", 3097, 849, 543⟩,
   ⟨"NFLX", 2526, 820, 566⟩,
   ⟨"NKE", 3014, 835, 515⟩,
   ⟨"PFE", 3683, 842, 507⟩,
   ⟨"PG", 3153, 855, 505⟩,
   ⟨"UNH", 2895, 829, 550⟩,
   ⟨"V", 2982, 949, 501⟩,
   ⟨"VZ", 3245, 845, 513⟩,
   ⟨"WMT", 3207, 845, 524⟩,
   ⟨"XOM", 3153, 892, 532⟩]

end TTLib.Books.Economics.Criticality
