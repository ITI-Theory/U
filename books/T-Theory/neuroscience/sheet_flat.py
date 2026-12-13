"""The working model, step 2: Robinson's corticothalamic field on a flat periodic sheet (ISS-180; registered in commit
656918f3 before any code).

A 0.5 m x 0.5 m periodic sheet of 32 x 32 patches, the 5-point Laplacian; the cortical wave phi_e, the cortical source
u_e (e and i share the potential), relay s and reticular r, the half delay t0/2 between cortex and thalamus; the
median of the thirty fits in TTLib's Loop record; white noise into the relay; RK4 at 0.5 ms. The EEG is the sheet seen
through the electrode's spatial filter. W8 against the analytic spectrum on the grid's own Laplacian; W1-W3 and W5 by
the chapters' own methods on 60 s; W4 from a second run with the corticothalamic gains times 0.7. Writes
TTLib/Books/Neuroscience/SheetRun.lean (judged in WorkingModelJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import re
import sys
import time
from pathlib import Path

import numpy as np
from scipy.signal import welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_corticothalamic as ct  # noqa: E402
import memory_dfa as md  # noqa: E402

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "Neuroscience" / "SheetRun.lean"
N, SIDE = 32, 0.5
H = SIDE / N
DT = 0.0005
FS = 500.0
EVERY = int(round(1 / (FS * DT)))
RE, GAMMA, K0 = ct.RE, ct.GAMMA, ct.K0


def median_params():
    txt = (U / "TTLib" / "Books" / "Neuroscience" / "Loop.lean").read_text(encoding="utf-8")
    rows = [[int(v) for v in r.replace("true", "1").replace("false", "0").split(",")] for r in re.findall(r"⟨([^⟩]+)⟩", txt)]
    a = np.array(rows, dtype=float)
    t0 = np.median(a[:, 2]) / 1e6
    gee, gei, gese, gesre, gsrs = (np.median(a[:, i]) / 1000 for i in range(8, 13))
    alpha, beta = np.median(a[:, 13]) / 1000, np.median(a[:, 14]) / 1000
    return dict(gee=gee, gei=gei, gese=gese, gesre=gesre, gsrs=gsrs, alpha=alpha, beta=beta, t0=t0)


def lap(x):
    return (np.roll(x, 1, 0) + np.roll(x, -1, 0) + np.roll(x, 1, 1) + np.roll(x, -1, 1) - 4 * x) / H ** 2


def wavenumbers():
    m = np.fft.fftfreq(N, d=1 / N)
    kd2 = (4 / H ** 2) * (np.sin(np.pi * m[:, None] / N) ** 2 + np.sin(np.pi * m[None, :] / N) ** 2)
    kx = 2 * np.pi * m / SIDE
    kc2 = kx[:, None] ** 2 + kx[None, :] ** 2
    return kd2, kc2


def electrode():
    _, kc2 = wavenumbers()
    w = np.real(np.fft.ifft2(np.exp(-kc2 / (2 * K0 ** 2))))
    return np.roll(np.roll(w, N // 2, 0), N // 2, 1)


def simulate(p, seconds, gscale=1.0, seed=0):
    rng = np.random.default_rng(seed)
    a, b = p["alpha"], p["beta"]
    D = max(1, int(round(p["t0"] / 2 / DT)))
    g = dict(ee=p["gee"], ei=p["gei"], es=1.0, se=p["gese"] * gscale, sr=-1.0, re=-p["gesre"] * gscale,
             rs=-p["gsrs"], sn=1.0)
    W = electrode()
    shape = (N, N)
    y = np.zeros((8,) + shape)          # phi_e, phi_e', u, u', s, s', r, r'
    hist_e = np.zeros((D + 2,) + shape)
    hist_s = np.zeros((D + 2,) + shape)
    steps = int(round(seconds / DT))
    out = np.empty(steps // EVERY)

    def deriv(y, de, ds, n):
        pe, pe1, u, u1, s, s1, r, r1 = y
        f = np.empty_like(y)
        f[0] = pe1
        f[1] = GAMMA ** 2 * (u - pe + RE ** 2 * lap(pe)) - 2 * GAMMA * pe1
        f[2] = u1
        f[3] = a * b * (g["ee"] * pe + g["ei"] * u + g["es"] * ds - u) - (a + b) * u1
        f[4] = s1
        f[5] = a * b * (g["se"] * de + g["sr"] * r + g["sn"] * n - s) - (a + b) * s1
        f[6] = r1
        f[7] = a * b * (g["re"] * de + g["rs"] * s - r) - (a + b) * r1
        return f

    for k in range(steps):
        # delayed values at t - T and t - T + dt (the buffer is circular, D + 2 long)
        e0, e1 = hist_e[(k - D) % (D + 2)], hist_e[(k - D + 1) % (D + 2)]
        s0, s1 = hist_s[(k - D) % (D + 2)], hist_s[(k - D + 1) % (D + 2)]
        n = rng.standard_normal(shape) / math.sqrt(DT)
        k1 = deriv(y, e0, s0, n)
        k2 = deriv(y + DT / 2 * k1, (e0 + e1) / 2, (s0 + s1) / 2, n)
        k3 = deriv(y + DT / 2 * k2, (e0 + e1) / 2, (s0 + s1) / 2, n)
        k4 = deriv(y + DT * k3, e1, s1, n)
        y = y + DT / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
        hist_e[(k + 1) % (D + 2)] = y[0]
        hist_s[(k + 1) % (D + 2)] = y[4]
        if not np.isfinite(y[0, 0, 0]) or abs(y[0]).max() > 1e8:
            return None
        if k % EVERY == 0 and k // EVERY < out.size:
            out[k // EVERY] = np.sum(W * y[0])
    return out


def analytic(f, p):
    kd2, kc2 = wavenumbers()
    w = 2 * np.pi * f
    x = np.array([p["gee"], p["gei"], p["gese"], p["gesre"], p["gsrs"], p["alpha"], p["beta"] / p["alpha"], p["t0"]])
    q2, pre = ct.parts(w, x)
    wt = np.exp(-kc2 / K0 ** 2).ravel()
    return pre * (wt[None, :] / np.abs(kd2.ravel()[None, :] * RE ** 2 + q2[:, None]) ** 2).sum(axis=1)


def chi_simple(f, p):
    m = ((f >= 3) & (f <= 6)) | ((f >= 15) & (f <= 30))
    return -np.polyfit(np.log10(f[m]), np.log10(p[m]), 1)[0]


def peak_rule(f, p):
    m = ((f >= 3) & (f <= 6)) | ((f >= 15) & (f <= 30))
    coef = np.polyfit(np.log10(f[m]), np.log10(p[m]), 1)
    bg = 10 ** np.polyval(coef, np.log10(np.maximum(f, 1e-9)))
    r = p - bg
    i = np.argmax(np.where((f >= 7) & (f <= 13), r, -np.inf))
    return r[i] >= bg[i]


def main():
    p = median_params()
    print("median parameters:", {k: round(v, 4) for k, v in p.items()}, flush=True)
    t = time.time()
    skip = int(5 * FS)
    eeg = simulate(p, 5 + 180)
    print(f"closed run: {time.time() - t:.0f} s wall", flush=True)
    if eeg is None:
        sheet = (0, 0, 0, 0, 0, 999999)
        stable = False
    else:
        stable = True
        x = eeg[skip:]
        f, pw = welch(x, fs=FS, window="hann", nperseg=int(4 * FS), noverlap=int(2 * FS))
        band = (f >= 2) & (f <= 40)
        r = np.log10(pw[band]) - np.log10(analytic(f[band], p))
        spec_err = float(np.sqrt(np.mean((r - r.mean()) ** 2)))
        x60 = x[:int(60 * FS)]
        f6, p6 = welch(x60, fs=FS, window="hann", nperseg=int(4 * FS), noverlap=int(2 * FS))
        has = peak_rule(f6, p6)
        f0, fwhm = ct.measured(f6, p6)
        tau = 1 / (math.pi * fwhm)
        chi = chi_simple(f6, p6)
        sizes = np.unique(np.round(np.geomspace(2 * FS, 10 * FS, 8)).astype(int))
        dfa = md.dfa(md.envelope(x60, FS, f0), sizes)
        eo = simulate(p, 5 + 60, gscale=0.7, seed=1)
        if eo is None:
            ratio = 999999
        else:
            fo, po = welch(eo[skip:], fs=FS, window="hann", nperseg=int(4 * FS), noverlap=int(2 * FS))
            sel = (f6 >= f0 - 1) & (f6 <= f0 + 1)
            ratio = float(po[sel].sum() / p6[sel].sum())
        print(f"W8 spec err {spec_err:.4f} dec | peak rule {has} f0 {f0:.2f} Hz tau {1000 * tau:.0f} ms chi {chi:.3f} "
              f"dfa {dfa:.3f} | eyes open ratio {ratio:.3f}", flush=True)
        sheet = (round(1000 * f0) if has else 0, round(1000 * tau) if has else 0, round(1000 * chi),
                 round(1000 * ratio), round(1000 * dfa), round(1000 * spec_err))
    params = ", ".join(f"{k} {v:.4g}" for k, v in p.items())
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 2: the flat sheet's run (ISS-180), written by books/T-Theory/neuroscience/sheet_flat.py on {datetime.date.today()}

Robinson's corticothalamic field on a 0.5 m periodic sheet of 32 x 32 patches, the median of the thirty fits ({params}),
white noise into the relay, RK4 at 0.5 ms; stable: {str(stable).lower()}. The record: the alpha peak (mHz; 0 if the peak
rule finds none), its memory (ms), the eyes-closed aperiodic exponent, the eyes-open power ratio, the alpha amplitude's
DFA exponent (thousandths), and the spectrum's RMS log error against the analytic one (thousandths of a decade).
Registered before any code was written (ISSUES.md, ISS-180, commit 656918f3); judged in `WorkingModelJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.SheetRun

/-- Whether the median set was stable on the grid. -/
def stable : Bool := {str(stable).lower()}

def sheet : WorkingModel.Sheet := ⟨{", ".join(str(v) for v in sheet)}⟩

end TTLib.Books.Neuroscience.SheetRun
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
