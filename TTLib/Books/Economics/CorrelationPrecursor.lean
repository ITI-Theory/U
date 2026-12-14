/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Economics: correlation before market-wide falls, the record (ISS-176), written by
books/T-Theory/economics/correlation_precursor.py on 2026-12-14

20 stocks, 4285 common dates (2008-03-19 to 2025-03-28). Per event (the equal-weight index 20% below its
60-day high): its date, the precursor window's mean pairwise correlation and largest eigenvalue's share (thousandths);
the baseline medians over 81 windows. Registered in commit 879f5db4; judged in `PrecursorsJudge`. Generated: do
not edit.
-/

namespace TTLib.Books.Economics.CorrelationPrecursor

/-- One event: its date, the precursor's mean correlation and lambda_1 share (thousandths). -/
structure Event where
  date : String
  meanCorr : Int
  share : Int
  deriving Repr

def events : List Event :=
  [⟨"2008-10-07", 362, 421⟩,
   ⟨"2011-09-22", 696, 715⟩,
   ⟨"2016-02-08", 416, 468⟩,
   ⟨"2018-11-23", 298, 360⟩,
   ⟨"2020-03-12", 239, 306⟩,
   ⟨"2022-01-21", 228, 310⟩]

def baselineMeanCorr : Int := 257
def baselineShare : Int := 319

end TTLib.Books.Economics.CorrelationPrecursor
