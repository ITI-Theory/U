"""Anticipation in the single file: does a walker's speed follow the gap two ahead? (ISS-176, Complex Systems;
registered in commit 801a9173 after the collision-free speed model's CF2 and because of its reading.)

Same data and preprocessing as crowd_singlefile.py; tau = 13 frames (0.8125 s, crowd_cfsm.py's CF1). In the runs with
N >= 30, pooled, each run weighted equally: v(t) on h1(t - tau) and h2(t - tau), with a constant, by least squares;
and on h1 alone. Writes TTLib/Books/ComplexSystems/CrowdAnticipation.lean (judged in CrowdAnticipationJudge.lean): the
coefficients and the two weighted R^2, in millionths. Moves data and fits; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import crowd_singlefile as cs  # noqa: E402
import crowd_cfsm as cf  # noqa: E402

OUT = cs.ROOT / "TTLib" / "Books" / "ComplexSystems" / "CrowdAnticipation.lean"
K = 13


def r2(X, y, w):
    beta = np.linalg.lstsq(X * np.sqrt(w)[:, None], y * np.sqrt(w), rcond=None)[0]
    res = y - X @ beta
    ybar = np.sum(w * y) / np.sum(w)
    return beta, 1 - np.sum(w * res ** 2) / np.sum(w * (y - ybar) ** 2)


def main():
    cs.fetch()
    ys, h1s, h2s, ws = [], [], [], []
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
        ys.append(y[ok]); h1s.append(h1[ok]); h2s.append(h2[ok]); ws.append(np.full(ok.sum(), 1 / ok.sum()))
        print(f"run {i}: N {N}, samples {ok.sum()}", flush=True)
    y, h1, h2, w = (np.concatenate(a) for a in (ys, h1s, h2s, ws))
    one = np.ones_like(y)
    (b0, b1, b2), R2both = r2(np.column_stack([one, h1, h2]), y, w)
    _, R2one = r2(np.column_stack([one, h1]), y, w)
    print(f"v = {b0:.4f} + {b1:.4f} h1 + {b2:.4f} h2;  R2 both {R2both:.4f}, h1 alone {R2one:.4f}", flush=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: anticipation in the single file, the record (ISS-176), written by
books/T-Theory/complex-systems/crowd_anticipation.py on {datetime.date.today()}

Juelich BaSiGo single file (DOI 10.34735/ped.2013.7), runs with N >= 30 pooled, each weighted equally: v(t) on the gap
to the one ahead h1 and that one's gap h2, both 0.8125 s earlier, with a constant (millionths: m/s, 1/s, 1/s); the
weighted R^2 with both and with h1 alone (millionths). Registered in commit 801a9173; judged in
`CrowdAnticipationJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.CrowdAnticipation

def b1 : Int := {round(1e6 * b1)}
def b2 : Int := {round(1e6 * b2)}
def r2Both : Int := {round(1e6 * R2both)}
def r2One : Int := {round(1e6 * R2one)}

end TTLib.Books.ComplexSystems.CrowdAnticipation
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
