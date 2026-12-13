"""Complex Systems: stop-and-go in a single file of walkers against the measured even flow's linear stability (ISS-176).

Registered before any analysis code (ISSUES.md, ISS-176, commit 38c19bfd). Data: Juelich BaSiGo single-file experiment
(DOI 10.34735/ped.2013.7), six runs on an oval ring of centre length 26.5 m. Moves data only: the verdicts are Lean's
(TTLib/Books/ComplexSystems/CrowdJudge.lean). Writes TTLib/Books/ComplexSystems/Crowd.lean.
"""
import datetime
import io
import re
import urllib.request
import zipfile
from pathlib import Path

import h5py
import numpy as np
from scipy.optimize import curve_fit
from scipy.spatial import cKDTree

ROOT = Path(__file__).resolve().parents[3]
DATA = ROOT / "bld" / "data" / "basigo" / "h5"
URL = ("http://ped.fz-juelich.de/experiments/2013.06.19_Duesseldorf_Messe_BaSiGo/data/2013singlefile/"
       "2013singlefile_trajectories_hdf5.zip")
OUT = ROOT / "TTLib" / "Books" / "ComplexSystems" / "Crowd.lean"
L = 26.5
FPS = 16
HALF = 8            # +-8 frames: 1 s centred differences
SKIP = 10 * FPS     # the first 10 s dropped
SLOW, FAST, SHARE = 0.1, 0.3, 0.05


def fetch():
    if not (DATA / "PHASE_SEP_1.h5").exists():
        DATA.mkdir(parents=True, exist_ok=True)
        zipfile.ZipFile(io.BytesIO(urllib.request.urlopen(URL).read())).extractall(DATA)


def rings(wkt):
    parts = re.findall(r"\(([^()]+)\)", wkt)
    return [np.array([[float(v) for v in p.split()] for p in part.split(",")]) for part in parts]


def dense(poly, n):
    seg = np.diff(poly, axis=0)
    cum = np.concatenate([[0], np.cumsum(np.hypot(*seg.T))])
    t = np.linspace(0, cum[-1], n, endpoint=False)
    return np.column_stack([np.interp(t, cum, poly[:, 0]), np.interp(t, cum, poly[:, 1])])


def centre_line(wkt):
    outer, inner = rings(wkt)
    o, i = dense(outer, 4000), dense(inner, 4000)
    _, j = cKDTree(i).query(o)
    c = (o + i[j]) / 2
    closed = np.vstack([c, c[:1]])
    cum = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(closed, axis=0).T))])
    return c, cum[:-1], cum[-1]


def unwrap(col):
    ok = ~np.isnan(col)
    out = np.full_like(col, np.nan)
    out[ok] = np.unwrap(col[ok], period=L)
    return out


def load(path):
    f = h5py.File(path)
    wkt = f.attrs["wkt_geometry"]
    tr = f["trajectory"][()]
    c, cum, length = centre_line(wkt)
    _, k = cKDTree(c).query(np.column_stack([tr["x"], tr["y"]]))
    s = cum[k] * (L / length)
    ids = np.unique(tr["id"])
    frames = np.arange(tr["frame"].min(), tr["frame"].max() + 1)
    S = np.full((len(frames), len(ids)), np.nan)
    S[tr["frame"] - frames[0], np.searchsorted(ids, tr["id"])] = s
    S = np.column_stack([unwrap(S[:, j]) for j in range(len(ids))])
    if np.nanmean(S[-1] - S[0]) < 0:
        S = -S
    return S, len(ids), length


def derived(S):
    T = len(S)
    V = np.full_like(S, np.nan)
    V[HALF:T - HALF] = (S[2 * HALF:] - S[:T - 2 * HALF]) / (2 * HALF / FPS)
    A = np.full_like(S, np.nan)
    A[HALF:T - HALF] = (V[2 * HALF:] - V[:T - 2 * HALF]) / (2 * HALF / FPS)
    use = np.arange(T) >= SKIP
    use &= ~np.isnan(S).any(axis=1) & ~np.isnan(V).any(axis=1) & ~np.isnan(A).any(axis=1)
    return V, A, np.flatnonzero(use)


def headways(S, rows):
    H = np.empty((len(rows), S.shape[1]))
    orders = []
    for n, f in enumerate(rows):
        p = np.mod(S[f], L)
        o = np.argsort(p)
        ahead = np.roll(o, -1)
        H[n, o] = np.mod(p[ahead] - p[o], L)
        r = list(o)
        m = r.index(min(r))
        orders.append(tuple(r[m:] + r[:m]))
    changes = sum(1 for a, b in zip(orders, orders[1:]) if a != b)
    return H, changes


def V_of(h, v0, hc, w):
    return v0 * (np.tanh((h - hc) / w) + np.tanh(hc / w))


def dV(h, v0, hc, w):
    return v0 / w / np.cosh((h - hc) / w) ** 2


def stopgo(speeds):
    slow = float(np.mean(speeds < SLOW))
    fast = float(np.mean(speeds > FAST))
    return slow, fast


def simulate(N, p, a):
    hbar = L / N
    x = np.arange(N) * hbar
    x[0] += 0.01 * hbar
    v = np.full(N, V_of(hbar, *p))

    def rhs(x, v):
        h = np.roll(x, -1) - x
        h[-1] += L
        return v, a * (V_of(h, *p) - v)

    dt, T = 0.05, 300.0
    samples, nxt, t = [], 200.0, 0.0
    minh = hbar
    while t < T - 1e-9:
        k1x, k1v = rhs(x, v)
        k2x, k2v = rhs(x + dt / 2 * k1x, v + dt / 2 * k1v)
        k3x, k3v = rhs(x + dt / 2 * k2x, v + dt / 2 * k2v)
        k4x, k4v = rhs(x + dt * k3x, v + dt * k3v)
        xn = x + dt / 6 * (k1x + 2 * k2x + 2 * k3x + k4x)
        vn = v + dt / 6 * (k1v + 2 * k2v + 2 * k3v + k4v)
        while nxt <= t + dt + 1e-12 and nxt < T + 1e-9:
            samples.append(v + (vn - v) * (nxt - t) / dt)
            nxt += 1 / FPS
        x, v, t = xn, vn, t + dt
        h = np.roll(x, -1) - x
        h[-1] += L
        minh = min(minh, h.min())
    return stopgo(np.concatenate(samples)), minh


def main():
    fetch()
    runs = []
    for i in range(1, 7):
        S, N, length = load(DATA / f"PHASE_SEP_{i}.h5")
        V, A, rows = derived(S)
        H, changes = headways(S, rows)
        runs.append(dict(i=i, N=N, length=length, v=V[rows].ravel(), a=A[rows].ravel(), h=H.ravel(),
                         frames=len(rows), changes=changes))
        print(f"run {i}: N {N}, centre line {length:.2f} m, frames used {len(rows)}, order changes {changes}",
              flush=True)
    h = np.concatenate([r["h"] for r in runs])
    v = np.concatenate([r["v"] for r in runs])
    acc = np.concatenate([r["a"] for r in runs])
    wt = np.concatenate([np.full(len(r["h"]), 1 / len(r["h"])) for r in runs])
    p, _ = curve_fit(V_of, h, v, p0=(0.6, 0.8, 0.3), sigma=1 / np.sqrt(wt), bounds=([0, 0, 0.01], [5, 5, 5]),
                     maxfev=20000)
    g = V_of(h, *p) - v
    a = float(np.sum(wt * g * acc) / np.sum(wt * g * g))
    print(f"fit: v0 {p[0]:.4f} hc {p[1]:.4f} w {p[2]:.4f} a {a:.4f}", flush=True)
    rows = []
    for r in sorted(runs, key=lambda r: r["N"]):
        N = r["N"]
        hbar = L / N
        margin = 2 * dV(hbar, *p) * np.cos(np.pi / N) ** 2 - a
        slow, fast = stopgo(r["v"])
        (sslow, sfast), minh = simulate(N, p, a)
        print(f"N {N} hbar {hbar:.3f} margin {margin:+.4f} obs slow {slow:.3f} fast {fast:.3f} "
              f"sim slow {sslow:.3f} fast {sfast:.3f} min headway {minh:.3f}", flush=True)
        rows.append((r["i"], N, r["frames"], r["changes"], round(1000 * hbar), round(1e6 * margin),
                     round(1e4 * slow), round(1e4 * fast), round(1e4 * sslow), round(1e4 * sfast),
                     round(1e4 * minh)))
    body = ",\n".join("   ⟨" + ", ".join(str(x) for x in row) + "⟩" for row in rows)
    fit = ", ".join(str(round(1e6 * x)) for x in (*p, a))
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: stop-and-go in a single file, its record (ISS-176), written by books/T-Theory/complex-systems/crowd_singlefile.py on {datetime.date.today()}

Juelich BaSiGo single-file experiment (DOI 10.34735/ped.2013.7): six runs of walkers on an oval ring of centre length
{L} m. The even flow V(h) = v0 (tanh((h - hc)/w) + tanh(hc/w)) and the relaxation rate a fitted on all runs pooled, each
weighted equally (millionths; m, m/s, 1/s). Per run, in order of N: the file's run number, N, frames used, frames where
the walkers' order along the ring changed, the mean headway 26.5/N (mm), the linear margin 2 V'(hbar) cos^2(pi/N) - a
(millionths; unstable iff positive), the shares of walker-frames slower than 0.1 m/s and faster than 0.3 m/s, observed
then simulated (ten-thousandths), the simulation's smallest headway (ten-thousandths of a metre). Registered before any
analysis code (ISSUES.md, ISS-176, commit 38c19bfd); judged in `CrowdJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Crowd

/-- The fitted even flow: v0, hc, w, a (millionths). -/
structure Fit where
  v0 : Int
  hc : Int
  w : Int
  a : Int
  deriving Repr, Inhabited

/-- One run. -/
structure Run where
  file : Nat
  n : Nat
  frames : Nat
  orderChanges : Nat
  hbar : Nat
  margin : Int
  slow : Nat
  fast : Nat
  simSlow : Nat
  simFast : Nat
  simMinHeadway : Int
  deriving Repr, Inhabited

def fit : Fit := ⟨{fit}⟩

def runs : List Run :=
  [{body.lstrip()}]

end TTLib.Books.ComplexSystems.Crowd
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
