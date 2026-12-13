"""The single file as a collision-free speed model with a reaction time (ISS-176, Complex Systems; registered in commit
f5dd36e0 after crowd_fvd.py's F1-F3 and because of them).

Tordeux, Chraibi and Seyfried's collision-free speed model in one dimension: dx/dt (t) = V(h(t - tau)),
V(h) = max(0, min(v0, (h - l)/T)). Same data and preprocessing as crowd_singlefile.py (imported). tau measured first:
the lag (0 to 2 s, steps of 1/16 s) maximising the mean over runs of the correlation between a walker's speed and the
speed of the one ahead that lag earlier. Then l, T, v0 by least squares of v(t) on h(t - tau), pooled, each run
weighted equally. Per run: the ring margin V'(hbar) tau - theta / (4 sin(theta/2)), theta = 2 pi / N (positive:
unstable); observed and simulated stop-and-go (at least 10% of walker-frames slower than 0.1 m/s). Writes
TTLib/Books/ComplexSystems/CrowdCfsm.lean (judged in CrowdCfsmJudge.lean). Moves data and fits; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import curve_fit

sys.path.insert(0, str(Path(__file__).resolve().parent))
import crowd_singlefile as cs  # noqa: E402

OUT = cs.ROOT / "TTLib" / "Books" / "ComplexSystems" / "CrowdCfsm.lean"
SLOW = 0.1
LAGS = range(0, 33)  # 0 to 2 s in frames


def Vcf(h, l, T, v0):
    return np.clip((h - l) / T, 0.0, v0)


def frame_tables(S, V):
    """Per frame (NaN where a walker is missing): the headway and the index of the one ahead."""
    F, N = S.shape
    H = np.full((F, N), np.nan)
    AH = np.full((F, N), -1, dtype=int)
    for f in range(F):
        if np.isnan(S[f]).any():
            continue
        p = np.mod(S[f], cs.L)
        o = np.argsort(p)
        ahead = np.roll(o, -1)
        H[f, o] = np.mod(p[ahead] - p[o], cs.L)
        AH[f, o] = ahead
    return H, AH


def lag_corr(V, AH, rows, k):
    rows = rows[rows - k >= 0]
    a = V[rows]
    lead = np.take_along_axis(V[rows - k], AH[rows], axis=1)
    ok = (AH[rows] >= 0) & np.isfinite(a) & np.isfinite(lead)
    return float(np.corrcoef(a[ok], lead[ok])[0, 1])


def simulate(N, p, k):
    l, T, v0 = p
    dt = 1 / cs.FPS
    hbar = cs.L / N
    x = np.arange(N) * hbar
    x[0] += 0.01 * hbar
    hist = [x.copy()] * (k + 1)
    steps = int(300 / dt)
    keep = int(100 / dt)
    slow = []
    for s in range(steps):
        xd = hist[-(k + 1)]
        h = np.roll(xd, -1) - xd
        h[-1] += cs.L
        v = Vcf(h, l, T, v0)
        x = x + dt * v
        hist.append(x.copy())
        if len(hist) > k + 2:
            hist.pop(0)
        hn = np.roll(x, -1) - x
        hn[-1] += cs.L
        if not (np.all(np.isfinite(x)) and hn.min() > 0):
            return 0.0, True
        if s >= steps - keep:
            slow.append(v)
    return float(np.mean(np.concatenate(slow) < SLOW)), False


def main():
    cs.fetch()
    runs = []
    for i in range(1, 7):
        S, N, _ = cs.load(cs.DATA / f"PHASE_SEP_{i}.h5")
        V, _, rows = cs.derived(S)
        H, AH = frame_tables(S, V)
        runs.append(dict(N=N, V=V, H=H, AH=AH, rows=rows))
    corr = {k: float(np.mean([lag_corr(r["V"], r["AH"], r["rows"], k) for r in runs])) for k in LAGS}
    k = max(corr, key=corr.get)
    tau = k / cs.FPS
    print(f"tau {tau:.4f} s (frames {k}), mean correlation {corr[k]:.3f}", flush=True)
    hs, vs, ws = [], [], []
    for r in runs:
        rows = r["rows"][r["rows"] - k >= 0]
        h = r["H"][rows - k].ravel()
        v = r["V"][rows].ravel()
        ok = np.isfinite(h) & np.isfinite(v)
        hs.append(h[ok]); vs.append(v[ok]); ws.append(np.full(ok.sum(), 1 / ok.sum()))
    h, v, w = np.concatenate(hs), np.concatenate(vs), np.concatenate(ws)
    p, _ = curve_fit(Vcf, h, v, p0=(0.3, 1.0, 0.6), sigma=1 / np.sqrt(w), bounds=([0, 0.01, 0.01], [2, 20, 3]),
                     maxfev=20000)
    l, T, v0 = p
    print(f"fit: l {l:.4f} m  T {T:.4f} s  v0 {v0:.4f} m/s", flush=True)
    out = []
    for r in sorted(runs, key=lambda r: r["N"]):
        N = r["N"]
        hbar = cs.L / N
        th = 2 * np.pi / N
        dV = 1 / T if l < hbar < l + v0 * T else 0.0
        m = dV * tau - th / (4 * np.sin(th / 2))
        sv = r["V"][r["rows"]].ravel()
        slow = float(np.mean(sv[np.isfinite(sv)] < SLOW))
        sslow, away = simulate(N, p, k)
        print(f"N {N:2} hbar {hbar:.3f} margin {m:+.4f} observed slow {slow:.3f} simulated slow {sslow:.3f} "
              f"ran away {away}", flush=True)
        out.append((N, round(1e6 * m), round(1e4 * slow), round(1e4 * sslow), str(away).lower()))
    body = ",\n   ".join("⟨" + ", ".join(str(x) for x in row) + "⟩" for row in out)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the single file as a collision-free speed model, the record (ISS-176), written by
books/T-Theory/complex-systems/crowd_cfsm.py on {datetime.date.today()}

Juelich BaSiGo single file (DOI 10.34735/ped.2013.7). The reaction time tau measured from the follow lag; l, T, v0 of
V(h) = max(0, min(v0, (h - l)/T)) fitted on the headway tau earlier (millionths; s, m, s, m/s). Per run, in order of
N: N, the ring margin V'(hbar) tau - theta/(4 sin(theta/2)) (millionths; positive: unstable), the observed and the
simulated fraction of walker-frames slower than 0.1 m/s (ten-thousandths), whether the simulation ran away. Registered
in commit f5dd36e0; judged in `CrowdCfsmJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.CrowdCfsm

structure Run where
  n : Nat
  margin : Int
  slowObs : Nat
  slowSim : Nat
  ranAway : Bool
  deriving Repr

def tau : Int := {round(1e6 * tau)}
def l : Int := {round(1e6 * l)}
def timeGap : Int := {round(1e6 * T)}
def v0 : Int := {round(1e6 * v0)}

def runs : List Run :=
  [{body}]

end TTLib.Books.ComplexSystems.CrowdCfsm
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
