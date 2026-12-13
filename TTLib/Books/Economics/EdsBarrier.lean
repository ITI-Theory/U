/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Economics: the EDS barrier against geometric Brownian motion, the record (ISS-176), written by
books/T-Theory/economics/eds_barrier.py on 2026-12-14

Al Ridhawi, Haj Ali and Al Osman's 20 S&P 500 equities, daily 1982-2025 (Zenodo, doi 10.5281/zenodo.20192822, CC BY 4.0
for the curation; prices from Yahoo Finance), Adjusted Close. Per stock: the quarterly-start windows of 1260 trading days,
the windows whose price closed at or below 30% of the start, and GBM's expected count in millionths. Registered before
the archive was opened (ISSUES.md, ISS-176, commit c6689eac); judged in `EdsBarrierJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Economics.EdsBarrier

structure Stock where
  name : String
  windows : Nat
  observed : Nat
  expectedMicro : Nat
  deriving Repr

def stocks : List Stock :=
  [⟨"AAPL", 153, 9, 8751240⟩,
   ⟨"BA", 153, 7, 3749798⟩,
   ⟨"CAT", 153, 3, 2770918⟩,
   ⟨"CRM", 64, 0, 2257237⟩,
   ⟨"CVX", 153, 0, 944634⟩,
   ⟨"HD", 153, 0, 1325617⟩,
   ⟨"JNJ", 153, 0, 71896⟩,
   ⟨"JPM", 153, 4, 5589813⟩,
   ⟨"KO", 153, 0, 83304⟩,
   ⟨"MCD", 153, 2, 108898⟩,
   ⟨"MSFT", 137, 0, 628332⟩,
   ⟨"NFLX", 72, 4, 5571355⟩,
   ⟨"NKE", 153, 1, 3073711⟩,
   ⟨"PFE", 153, 0, 906882⟩,
   ⟨"PG", 153, 0, 84196⟩,
   ⟨"UNH", 142, 9, 3322400⟩,
   ⟨"V", 49, 0, 75248⟩,
   ⟨"VZ", 146, 0, 354193⟩,
   ⟨"WMT", 153, 0, 199481⟩,
   ⟨"XOM", 153, 0, 279595⟩]

end TTLib.Books.Economics.EdsBarrier
