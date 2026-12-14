/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: antisocial punishment and the second basin, the record (ISS-176), written by
books/T-Theory/ppe/antisocial_basins.py on 2026-12-14

Almeida 2023 (CC BY 4.0), 24 groups of four, three punishment treatments pooled. Groups split at the median share of
punishment points the authors label antisocial (12 low, 12 high); per group, the mean contribution over
the last three rounds (thousandths of a token, of 20); the bimodality coefficients of each side (thousandths).
Registered in commit bc2a5ab1, amended in commit 91dcf9a4; judged in `PublicGoodsJudge`. Generated: do not edit.
-/

namespace TTLib.Books.PPE.AntisocialBasins

/-- One group's last-three mean contribution (thousandths). -/
structure Ending where
  last3 : Int
  deriving Repr

def lowAP : List Ending := [⟨12250⟩, ⟨17917⟩, ⟨1000⟩, ⟨1500⟩, ⟨9917⟩, ⟨1833⟩, ⟨14750⟩, ⟨2667⟩, ⟨7917⟩, ⟨19917⟩, ⟨18167⟩, ⟨8333⟩]
def highAP : List Ending := [⟨20000⟩, ⟨11167⟩, ⟨8750⟩, ⟨1917⟩, ⟨19333⟩, ⟨20000⟩, ⟨5917⟩, ⟨19750⟩, ⟨11583⟩, ⟨9083⟩, ⟨17667⟩, ⟨17500⟩]
def bcLow : Int := 402
def bcHigh : Int := 423

end TTLib.Books.PPE.AntisocialBasins
