"""The alpha line as the cortex-thalamus loop's pole (ISS-176, Neuroscience; registered in commit 9cb2ca46 before any
code).

Robinson's corticothalamic neural field model in the spectral form of Rowe, Robinson and Rennie (2004), fitted to the
alpha chapter's 30 eyes-closed EEG spectra at Oz (PhysioNet EEGMMIDB, the same Welch spectra); the alpha pole of its
uniform mode against the memory the alpha chapter measured, tau_m = 1/(pi FWHM). Writes
TTLib/Books/Neuroscience/Loop.lean (judged in LoopJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import sys
from pathlib import Path

import numpy as np
from scipy.optimize import curve_fit, least_squares, newton
from scipy.signal import welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_linewidth as el  # noqa: E402

OUT = el.U / "TTLib" / "Books" / "Neuroscience" / "Loop.lean"
RE, GAMMA, K0, LX = 0.08, 116.0, 10.0, 0.5
# the cortex's spatial modes, grouped by k^2 with their multiplicities (m, n = -10..10)
_k2 = {}
for m in range(-10, 11):
    for n in range(-10, 11):
        k2 = (2 * math.pi * m / LX) ** 2 + (2 * math.pi * n / LX) ** 2
        _k2[round(k2, 9)] = _k2.get(round(k2, 9), 0) + 1
K2 = np.array(sorted(_k2))
MULT = np.array([_k2[k] for k in K2]) * np.exp(-K2 / K0 ** 2)
NAMES = ["G_ee", "G_ei", "G_ese", "G_esre", "G_srs", "alpha", "ratio", "t0"]
NOMINAL = np.array([5.4, -7.0, 5.6, -2.8, -0.6, 83.0, 4.0, 0.085])
LO = np.array([0, -40, 0, -40, -15, 10, 1, 0.040])
HI = np.array([20, 0, 40, 0, 0, 200, 8, 0.140])


def parts(w, x):
    gee, gei, gese, gesre, gsrs, a, ratio, t0 = x
    b = a * ratio
    L = 1 / ((1 - 1j * w / a) * (1 - 1j * w / b))
    q2 = (1 - 1j * w / GAMMA) ** 2 - (gee * L + (gese * L ** 2 + gesre * L ** 3) * np.exp(1j * w * t0)
                                      / (1 - gsrs * L ** 2)) / (1 - gei * L)
    pre = np.abs(L ** 2 / ((1 - gsrs * L ** 2) * (1 - gei * L))) ** 2
    return q2, pre


def log_shape(f, x):
    w = 2 * math.pi * f
    q2, pre = parts(w, x)
    s = (MULT[None, :] / np.abs(K2[None, :] * RE ** 2 + q2[:, None]) ** 2).sum(axis=1)
    return np.log10(pre * s)


def fit(f, y):
    ly = np.log10(y)

    def resid(x):
        ls = log_shape(f, x)
        return ls + np.mean(ly - ls) - ly

    rng = np.random.default_rng(0)
    starts = [NOMINAL] + [np.clip(NOMINAL * rng.uniform(0.7, 1.3, NOMINAL.size), LO, HI) for _ in range(7)]
    best = None
    for x0 in starts:
        try:
            r = least_squares(resid, x0, bounds=(LO, HI), max_nfev=4000)
        except Exception:
            continue
        if best is None or r.cost < best.cost:
            best = r
    res = resid(best.x)
    r2 = 1 - np.sum(res ** 2) / np.sum((ly - ly.mean()) ** 2)
    return best.x, float(r2)


def measured(f, p):
    """The alpha chapter's measure: a power law fitted on 3-6 and 15-30 Hz, a Lorentzian on 6-14 Hz above it."""
    m = ((f >= 3) & (f <= 6)) | ((f >= 15) & (f <= 30))
    coef = np.polyfit(np.log10(f[m]), np.log10(p[m]), 1)
    r = p - 10 ** np.polyval(coef, np.log10(np.maximum(f, 1e-9)))
    band = (f >= 7) & (f <= 13)
    i = np.argmax(np.where(band, r, -np.inf))
    fit_ = (f >= 6) & (f <= 14)
    pl, _ = curve_fit(el.lorentz, f[fit_], r[fit_], p0=[r[i], f[i], 2.0], bounds=([0, 6, 0.1], [np.inf, 14, 10]),
                      maxfev=20000)
    return pl[1], pl[2]


def pole(x, f0, fwhm):
    try:
        w = newton(lambda w: parts(np.array([w]), x)[0][0], 2 * math.pi * f0 - 1j * math.pi * fwhm, maxiter=200,
                   tol=1e-10)
    except Exception:
        return None
    if not np.isfinite(w) or abs(parts(np.array([w]), x)[0][0]) > 1e-6:
        return None
    return complex(w)


def main():
    rows = []
    for s in el.SUBJECTS:
        sigs, fs = el.read_edf(el.CACHE / f"S{s:03d}R02.edf")
        ch = "Oz" if "Oz" in sigs else "O1"
        f, p = welch(sigs[ch], fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
        band = (f >= 1) & (f <= 40)
        x, r2 = fit(f[band], p[band])
        f0, fwhm = measured(f, p)
        tau_m = 1 / (math.pi * fwhm)
        w = pole(x, f0, fwhm)
        near = bool(w is not None and w.imag < 0 and abs(w.real / (2 * math.pi) - f0) <= 2)
        fp = w.real / (2 * math.pi) if w is not None else 0.0
        tau_p = 1 / abs(w.imag) if near else 0.0
        rows.append((s, round(1000 * r2), round(1e6 * x[7]), near, round(1000 * f0), round(1000 * tau_m),
                     round(1000 * fp), round(1000 * tau_p), *[round(1000 * v) for v in x[:5]], round(1000 * x[5]),
                     round(1000 * x[5] * x[6])))
        print(f"S{s:03d}: R2 {r2:.3f} t0 {1000 * x[7]:.1f} ms | measured f0 {f0:.2f} Hz tau_m {1000 * tau_m:.0f} ms | "
              f"pole {'%.2f Hz' % fp if w is not None else 'none'} tau {1000 * tau_p:.0f} ms near {near} | "
              + " ".join(f"{n} {v:.3g}" for n, v in zip(NAMES, x)), flush=True)
    body = ",\n".join("   ⟨" + ", ".join(str(v).lower() if isinstance(v, bool) else str(v) for v in r) + "⟩" for r in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the alpha line as the cortex-thalamus loop's pole, its record (ISS-176), written by books/T-Theory/neuroscience/eeg_corticothalamic.py on {datetime.date.today()}

Robinson's corticothalamic model (Rowe, Robinson and Rennie 2004) fitted to the 30 eyes-closed EEG spectra at Oz
(PhysioNet EEGMMIDB), 1-40 Hz, log power. Per subject: its number, the fit's R^2 (thousandths), the loop delay t0
(microseconds), whether the uniform mode's alpha pole lies within 2 Hz of the measured peak, the measured peak (mHz)
and memory tau_m = 1/(pi FWHM) (ms), the pole's frequency (mHz) and decay time (ms; 0 if not near), the gains G_ee,
G_ei, G_ese, G_esre, G_srs (thousandths), alpha and beta (thousandths of 1/s). Registered before any code was written
(ISSUES.md, ISS-176, commit 9cb2ca46); judged in `LoopJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.Loop

/-- One subject's fit. -/
structure Fit where
  id : Nat
  r2 : Int
  t0 : Nat
  near : Bool
  f0 : Nat
  tauM : Nat
  fPole : Int
  tauPole : Nat
  gee : Int
  gei : Int
  gese : Int
  gesre : Int
  gsrs : Int
  alpha : Nat
  beta : Nat
  deriving Repr, Inhabited

def fits : List Fit :=
  [{body.lstrip()}]

end TTLib.Books.Neuroscience.Loop
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
