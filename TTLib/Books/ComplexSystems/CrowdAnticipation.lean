/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: anticipation in the single file, the record (ISS-176), written by
books/T-Theory/complex-systems/crowd_anticipation.py on 2026-12-14

Juelich BaSiGo single file (DOI 10.34735/ped.2013.7), runs with N >= 30 pooled, each weighted equally: v(t) on the gap
to the one ahead h1 and that one's gap h2, both 0.8125 s earlier, with a constant (millionths: m/s, 1/s, 1/s); the
weighted R^2 with both and with h1 alone (millionths). Registered in commit 801a9173; judged in
`CrowdAnticipationJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.CrowdAnticipation

def b1 : Int := 531107
def b2 : Int := 460675
def r2Both : Int := 748754
def r2One : Int := 613511

end TTLib.Books.ComplexSystems.CrowdAnticipation
