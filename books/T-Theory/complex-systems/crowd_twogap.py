"""The two-gap delayed model's ring stability (ISS-176, Complex Systems; registered in commit 5b9dca76 after A1-A2).

Linearised: dv_n(t) = b1 dh1_n(t - tau) + b2 dh2_n(t - tau). On a ring of N, mode theta_k = 2 pi k / N: z = A_k e^(-z tau),
A_k = (e^(i theta_k) - 1)(b1 + b2 e^(i theta_k)); stable iff |A_k| tau < pi/2 - |arg(-A_k)|. The margin
|A_k| tau - (pi/2 - |arg(-A_k)|), worst over k, per ring: with A1's pooled b1, b2 (B1) and with each run's own (B2).
tau = 13 frames (0.8125 s). Writes TTLib/Books/ComplexSystems/CrowdTwoGap.lean (judged in CrowdTwoGapJudge.lean).
Evaluates the derivation; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import cmath
import datetime
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import crowd_singlefile as cs  # noqa: E402
import crowd_cfsm as cf  # noqa: E402
import crowd_anticipation as ca  # noqa: E402

OUT = cs.ROOT / "TTLib" / "Books" / "ComplexSystems" / "CrowdTwoGap.lean"
K = 13
TAU = K / cs.FPS


def worst_margin(N, b1, b2):
    worst = -math.inf
    for k in range(1, N):
        th = 2 * math.pi * k / N
        A = (cmath.exp(1j * th) - 1) * (b1 + b2 * cmath.exp(1j * th))
        worst = max(worst, abs(A) * TAU - (math.pi / 2 - abs(cmath.phase(-A))))
    return worst


def own_coefficients():
    out = {}
    for i in range(1, 7):
        S, N, _ = cs.load(cs.DATA / f"PHASE_SEP_{i}.h5")
        if N < 30:
            continue
        V, _, rows = cs.derived(S)
        H, AH = cf.frame_tables(S, V)
        rows = rows[rows - K >= 0]
        h1 = H[rows - K]
        h2 = np.take_along_axis(H[rows - K], AH[rows - K], axis=1)
        y = V[rows]
        ok = np.isfinite(h1) & np.isfinite(h2) & np.isfinite(y) & (AH[rows - K] >= 0)
        y, h1, h2 = y[ok], h1[ok], h2[ok]
        (_, b1, b2), _ = ca.r2(np.column_stack([np.ones_like(y), h1, h2]), y, np.ones_like(y))
        out[N] = (b1, b2)
    return out


def main():
    rec = open(cs.ROOT / "TTLib" / "Books" / "ComplexSystems" / "CrowdAnticipation.lean", encoding="utf-8").read()
    b1p = int(rec.split("def b1 : Int := ")[1].split()[0]) / 1e6
    b2p = int(rec.split("def b2 : Int := ")[1].split()[0]) / 1e6
    own = own_coefficients()
    rows = []
    for N in sorted(own):
        mp = worst_margin(N, b1p, b2p)
        mo = worst_margin(N, *own[N])
        print(f"N {N}: pooled worst margin {mp:+.4f}; own (b1 {own[N][0]:.3f}, b2 {own[N][1]:.3f}) worst margin {mo:+.4f}")
        rows.append((N, round(1e6 * mp), round(1e6 * mo)))
    body = ",\n   ".join(f"⟨{n}, {a}, {b}⟩" for n, a, b in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the two-gap delayed model's ring stability, the record (ISS-176), written by
books/T-Theory/complex-systems/crowd_twogap.py on {datetime.date.today()}

Per ring N: the worst margin over modes, |A_k| tau - (pi/2 - |arg(-A_k)|) (millionths; positive: unstable), with A1's
pooled coefficients and with the run's own. tau = 0.8125 s. Registered in commit 5b9dca76; judged in
`CrowdTwoGapJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.CrowdTwoGap

structure Ring where
  n : Nat
  pooled : Int
  own : Int
  deriving Repr

def rings : List Ring :=
  [{body}]

end TTLib.Books.ComplexSystems.CrowdTwoGap
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
