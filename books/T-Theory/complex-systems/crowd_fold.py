"""The single file's fold: a delayed two-gap model with a body's stop (ISS-176, Complex Systems; registered in commit
9a789cfc after B1-B2 and because of their reading).

v_n(t) = 0 if h1_n(t - tau) < d, else clip(b0 + b1 h1 + b2 h2 at t - tau, 0, v0); tau = 0.8125 s; b0, b1, b2 A1's pooled
fit; v0 the 99th percentile of observed speeds; d the median gap in front of walker-frames slower than 0.1 m/s in the runs
N = 52-59. Each ring from even flow, Euler dt 1/16 s, 300 s, the last 100 s judged (10% of walker-frames slower than
0.1 m/s); a collision is a runaway. Small kick: one walker forward by 1% of its headway. Large kick: one walker held at
0 for 2 s. Writes TTLib/Books/ComplexSystems/CrowdFold.lean (judged in CrowdFoldJudge.lean). Moves data, fits and
simulates; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys

SMOOTH = "--smooth" in sys.argv
HYST = "--hysteresis" in sys.argv
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import crowd_singlefile as cs  # noqa: E402
import crowd_cfsm as cf  # noqa: E402
import crowd_anticipation as ca  # noqa: E402

OUT = cs.ROOT / "TTLib" / "Books" / "ComplexSystems" / ("CrowdFoldSmooth.lean" if SMOOTH else "CrowdFoldHyst.lean" if HYST else "CrowdFold.lean")
K = 13
DT = 1 / cs.FPS
SLOW = 0.1


def measure():
    ys, h1s, h2s, ws, speeds, stopgaps = [], [], [], [], [], []
    for i in range(1, 7):
        S, N, _ = cs.load(cs.DATA / f"PHASE_SEP_{i}.h5")
        V, _, rows = cs.derived(S)
        H, AH = cf.frame_tables(S, V)
        v = V[rows]
        speeds.append(v[np.isfinite(v)])
        if N >= 52:
            h = H[rows]
            ok = np.isfinite(h) & np.isfinite(v) & (v < SLOW)
            stopgaps.append(h[ok])
        if N < 30:
            continue
        r = rows[rows - K >= 0]
        h1 = H[r - K]
        h2 = np.take_along_axis(H[r - K], AH[r - K], axis=1)
        y = V[r]
        ok = np.isfinite(h1) & np.isfinite(h2) & np.isfinite(y) & (AH[r - K] >= 0)
        ys.append(y[ok]); h1s.append(h1[ok]); h2s.append(h2[ok]); ws.append(np.full(ok.sum(), 1 / ok.sum()))
    y, h1, h2, w = (np.concatenate(a) for a in (ys, h1s, h2s, ws))
    (b0, b1, b2), _ = ca.r2(np.column_stack([np.ones_like(y), h1, h2]), y, w)
    v0 = float(np.percentile(np.concatenate(speeds), 99))
    d = float(np.median(np.concatenate(stopgaps)))
    return b0, b1, b2, v0, d


def restart_gap():
    """The median gap in front of a walker, read K frames earlier, where its speed rises through SLOW (runs N >= 52)."""
    gaps = []
    for i in range(1, 7):
        S, N, _ = cs.load(cs.DATA / f"PHASE_SEP_{i}.h5")
        if N < 52:
            continue
        V, _, rows = cs.derived(S)
        H, _ = cf.frame_tables(S, V)
        ok = set(rows.tolist())
        for f in rows:
            if f - 1 in ok and f - K >= 0:
                up = (V[f - 1] < SLOW) & (V[f] >= SLOW) & np.isfinite(H[f - K])
                gaps.extend(H[f - K][up].tolist())
    return float(np.median(gaps)), len(gaps)


def simulate(N, b, v0, d, kick, d_go=None):
    b0, b1, b2 = b
    hbar = cs.L / N
    x = np.arange(N) * hbar
    if kick == "small":
        x[0] += 0.01 * hbar
    hist = [x.copy()] * (K + 1)
    steps, keep = int(300 / DT), int(100 / DT)
    slow = []
    stopped = np.zeros(N, dtype=bool)
    for s in range(steps):
        xd = hist[-(K + 1)]
        h1 = np.roll(xd, -1) - xd
        h1[-1] += cs.L
        h2 = np.roll(h1, -1)
        v = np.clip(b0 + b1 * h1 + b2 * h2, 0, v0)
        if d_go is not None:
            stopped = (stopped & (h1 <= d_go)) | (h1 < d)
            v[stopped] = 0.0
        elif not SMOOTH:
            v[h1 < d] = 0.0
        if kick == "large" and s * DT < 2.0:
            v[0] = 0.0
        x = x + DT * v
        hist.append(x.copy())
        hist.pop(0)
        g = np.roll(x, -1) - x
        g[-1] += cs.L
        if not (np.all(np.isfinite(x)) and g.min() > 0):
            return 0.0, True
        if s >= steps - keep:
            slow.append(v)
    return float(np.mean(np.concatenate(slow) < SLOW)), False


def main():
    cs.fetch()
    b0, b1, b2, v0, d = measure()
    print(f"b0 {b0:.4f} b1 {b1:.4f} b2 {b2:.4f}  v0 {v0:.4f}  d {d:.4f}", flush=True)
    d_go = None
    if HYST:
        d_go, n_up = restart_gap()
        print(f"restart gap d_go {d_go:.4f} m from {n_up} restarts" + ("  (not above d: reported, judged as is)" if d_go <= d else ""), flush=True)
    rows = []
    for N in (15, 30, 47, 52, 55, 59):
        s_small, a_small = simulate(N, (b0, b1, b2), v0, d, "small", d_go)
        s_large, a_large = simulate(N, (b0, b1, b2), v0, d, "large", d_go)
        print(f"N {N:2} hbar {cs.L / N:.3f}: small kick slow {s_small:.3f} away {a_small}; "
              f"large kick slow {s_large:.3f} away {a_large}", flush=True)
        rows.append((N, round(1e4 * s_small), str(a_small).lower(), round(1e4 * s_large), str(a_large).lower()))
    body = ",\n   ".join("⟨" + ", ".join(str(x) for x in r) + "⟩" for r in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the single file's fold, the record (ISS-176), written by
books/T-Theory/complex-systems/crowd_fold.py on {datetime.date.today()}

A delayed two-gap model with a body's stop at d = {d:.4f} m (the median gap of standing walkers, N = 52-59), tau =
0.8125 s, A1's pooled fit, v0 = {v0:.4f} m/s. Per ring: N; after a small kick, the fraction of walker-frames slower than
0.1 m/s in the last 100 s (ten-thousandths) and whether it ran away; the same after a large kick. Registered in commit
9a789cfc{' (the smooth stop, no hard stop: registered after C1-C2)' if SMOOTH else (' (stop and restart, d_go ' + format(d_go, '.4f') + ' m: registered in commit 18a7d288)') if HYST else ''}; judged in `CrowdFoldJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.{'CrowdFoldSmooth' if SMOOTH else 'CrowdFoldHyst' if HYST else 'CrowdFold'}

structure Ring where
  n : Nat
  slowSmall : Nat
  awaySmall : Bool
  slowLarge : Nat
  awayLarge : Bool
  deriving Repr

def dMicro : Int := {round(1e6 * d)}

def rings : List Ring :=
  [{body}]

end TTLib.Books.ComplexSystems.{'CrowdFoldSmooth' if SMOOTH else 'CrowdFoldHyst' if HYST else 'CrowdFold'}
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
