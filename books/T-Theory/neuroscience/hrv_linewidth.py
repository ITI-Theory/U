"""The memory in the body's slow rhythm (ISS-176, Neuroscience; registered in commit 12c424b2 before any code).

PhysioNet Fantasia: 40 healthy adults, two hours supine at rest, beat annotations. Heart rate from normal-to-normal
beats, cleaned, at 4 Hz; Welch with 256 s windows; the LF line (0.02-0.15 Hz) fitted as a power-law background plus a
Lorentzian, and plus a Gaussian; tau_m = 1/(pi FWHM). Writes TTLib/Books/Neuroscience/SlowLine.lean (judged in
SlowLineJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import urllib.request
from pathlib import Path

import numpy as np
import wfdb
from scipy.optimize import curve_fit
from scipy.signal import welch

U = Path(__file__).resolve().parents[3]
CACHE = U / "bld" / "data" / "fantasia"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "SlowLine.lean"
BASE = "https://physionet.org/files/fantasia/1.0.0/"
RECORDS = [f"f{a}{g}{i:02d}" for g in ("y", "o") for a in (1, 2) for i in range(1, 11)]
FS = 4.0


def fetch(rec):
    CACHE.mkdir(parents=True, exist_ok=True)
    for ext in ("hea", "ecg"):
        p = CACHE / f"{rec}.{ext}"
        if not p.exists():
            urllib.request.urlretrieve(BASE + f"{rec}.{ext}", p)
    return wfdb.rdann(str(CACHE / rec), "ecg")


def heart_rate(ann):
    t = ann.sample / ann.fs
    normal = np.array([s == "N" for s in ann.symbol])
    rr = np.diff(t)
    ok = normal[1:] & normal[:-1] & (rr >= 0.3) & (rr <= 2.0)
    med = np.array([np.median(rr[max(0, i - 5):i + 6]) for i in range(len(rr))])
    ok &= np.abs(rr - med) <= 0.2 * med
    tb, hr = t[1:][ok], 60 / rr[ok]
    grid = np.arange(tb[0], tb[-1], 1 / FS)
    x = np.interp(grid, tb, hr)
    return x - x.mean(), ok.mean()


def lorentz(f, h, c, w):
    return h / (1 + 4 * (f - c) ** 2 / w ** 2)


def gauss(f, h, c, w):
    return h * np.exp(-4 * math.log(2) * (f - c) ** 2 / w ** 2)


def fit_line(f, p):
    band = (f >= 0.02) & (f <= 0.15)
    fb, pb = f[band], p[band]
    ends = (fb < 0.035) | (fb > 0.14)
    k = np.polyfit(np.log(fb[ends]), np.log(pb[ends]), 1)
    a0, chi0 = math.exp(k[1]), -k[0]
    inner = (fb >= 0.04) & (fb <= 0.15)
    resid = pb - a0 * fb ** -chi0
    i = np.argmax(np.where(inner, resid, -np.inf))
    h0, c0 = max(resid[i], 1e-6), fb[i]
    out = {}
    for name, shape in (("l", lorentz), ("g", gauss)):
        def model(f_, a, chi, h, c, w, shape=shape):
            return a * f_ ** -chi + shape(f_, h, c, w)
        par, _ = curve_fit(model, fb, pb, p0=[a0, chi0, h0, c0, 0.03],
                           bounds=([0, -2, 0, 0.04, 0.004], [np.inf, 6, np.inf, 0.15, 0.2]), maxfev=50000)
        out[name] = (par, float(np.sum((pb - model(fb, *par)) ** 2)))
    (a, chi, h, c, w), rl = out["l"]
    rg = out["g"][1]
    peak = h >= a * c ** -chi
    return peak, rl < rg, c, w, 1 / (math.pi * w)


def main():
    rows = []
    for n, rec in enumerate(RECORDS, start=1):
        x, kept = heart_rate(fetch(rec))
        f, p = welch(x, fs=FS, window="hann", nperseg=int(256 * FS), noverlap=int(128 * FS))
        peak, lbetter, c, w, tau = fit_line(f, p)
        old = 1 if rec[2] == "o" else 0
        rows.append((n, old, peak, lbetter, round(1e4 * c), round(1e6 * w), round(1000 * tau), round(1000 * kept)))
        print(f"{rec}: kept {kept:.3f} peak {peak} lorentz better {lbetter} centre {c:.4f} Hz FWHM {w:.4f} Hz "
              f"tau {tau:.2f} s", flush=True)
    body = ",\n".join(f"   ⟨{n}, {o}, {str(pk).lower()}, {str(lb).lower()}, {c}, {w}, {t}, {k}⟩"
                      for n, o, pk, lb, c, w, t, k in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the memory in the body's slow rhythm, its record (ISS-176), written by books/T-Theory/neuroscience/hrv_linewidth.py on {datetime.date.today()}

PhysioNet Fantasia, 40 records (f1y01-f2y10 young, then f1o01-f2o10 elderly), two hours at rest. Per record: its
number, elderly (1) or young (0), whether the LF line (0.02-0.15 Hz) was found, whether the Lorentzian fitted better
than the Gaussian, the line's centre (ten-thousandths of a hertz), its FWHM (micro-hertz), tau_m = 1/(pi FWHM)
(milliseconds), the share of RR intervals kept (thousandths). Registered before any code was written (ISSUES.md,
ISS-176, commit 12c424b2); judged in `SlowLineJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.SlowLine

/-- One record. -/
structure Rec where
  n : Nat
  elderly : Nat
  peak : Bool
  lorentzBetter : Bool
  centre : Nat
  fwhm : Nat
  tau : Nat
  kept : Nat
  deriving Repr, Inhabited

def recs : List Rec :=
  [{body.lstrip()}]

end TTLib.Books.Neuroscience.SlowLine
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
