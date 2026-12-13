"""The memory timescale from the EEG linewidth (ISS-176, Neuroscience; registered in commit 8c4b9cd7 before any code).

PhysioNet's EEG Motor Movement/Imagery Database (Schalk et al. 2004), run 2 (eyes closed, one minute, 160 Hz),
subjects S001-S030, channel Oz (O1 if absent), cached in bld/data/eegmmidb (never committed). Welch spectrum (4 s Hann
windows, half overlap); a power-law background fitted on 3-6 and 15-30 Hz and subtracted; the peak on 6-14 Hz fitted
by least squares to a Lorentzian and to a Gaussian. A subject whose residual maximum on 7-13 Hz is below the
background there is dropped. Writes TTLib/Books/Neuroscience/Linewidth.lean (judged in LinewidthJudge.lean): per
subject the peak frequency and the Lorentzian's FWHM (mHz), tau_m = 1/(pi FWHM) (ms), and the two fits' residual sums
of squares (normalised to the peak height squared, millionths). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import urllib.request
from pathlib import Path

import numpy as np
from scipy.optimize import curve_fit
from scipy.signal import welch

U = Path(__file__).resolve().parents[3]
CACHE = U / "bld" / "data" / "eegmmidb"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "Linewidth.lean"
URL = "https://physionet-open.s3.amazonaws.com/eegmmidb/1.0.0/S{0:03d}/S{0:03d}R02.edf"
SUBJECTS = range(1, 31)


def read_edf(path):
    b = path.read_bytes()
    ns = int(b[252:256].decode().strip())
    nrec = int(b[236:244].decode().strip())
    dur = float(b[244:252].decode().strip())
    h = 256

    def field(width, conv):
        nonlocal h
        vals = [conv(b[h + i * width: h + (i + 1) * width].decode("latin-1").strip()) for i in range(ns)]
        h += width * ns
        return vals
    labels = field(16, str); field(80, str); field(8, str)
    pmin = field(8, float); pmax = field(8, float); dmin = field(8, float); dmax = field(8, float)
    field(80, str); nsamp = field(8, int); field(32, str)
    data = np.frombuffer(b[h:], dtype="<i2")
    per = sum(nsamp)
    data = data[: nrec * per].reshape(nrec, per)
    sigs, off = {}, 0
    for i, lab in enumerate(labels):
        raw = data[:, off: off + nsamp[i]].reshape(-1).astype(float)
        off += nsamp[i]
        gain = (pmax[i] - pmin[i]) / (dmax[i] - dmin[i])
        sigs[lab.strip(".").strip()] = (raw - dmin[i]) * gain + pmin[i]
    return sigs, nsamp[0] / dur


def lorentz(f, a, f0, w):
    return a / (1 + ((f - f0) / (w / 2)) ** 2)


def gauss(f, a, f0, s):
    return a * np.exp(-((f - f0) ** 2) / (2 * s ** 2))


def main():
    CACHE.mkdir(parents=True, exist_ok=True)
    rows = []
    for s in SUBJECTS:
        path = CACHE / f"S{s:03d}R02.edf"
        try:
            if not path.exists():
                urllib.request.urlretrieve(URL.format(s), path)
            sigs, fs = read_edf(path)
        except Exception as e:  # reported and dropped, as registered
            print(f"S{s:03d} failed to load: {e}", flush=True)
            continue
        ch = "Oz" if "Oz" in sigs else "O1"
        f, p = welch(sigs[ch], fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
        m = ((f >= 3) & (f <= 6)) | ((f >= 15) & (f <= 30))
        coef = np.polyfit(np.log10(f[m]), np.log10(p[m]), 1)
        bg = 10 ** np.polyval(coef, np.log10(np.maximum(f, 1e-9)))
        r = p - bg
        band = (f >= 7) & (f <= 13)
        i = np.argmax(np.where(band, r, -np.inf))
        if r[i] < bg[i]:
            rows.append((s, ch, False, 0, 0, 0, 0, 0))
            print(f"S{s:03d} {ch} no peak (residual {r[i]:.3g} below background {bg[i]:.3g})", flush=True)
            continue
        fit = (f >= 6) & (f <= 14)
        x, y = f[fit], r[fit]
        a0, f00 = r[i], f[i]
        pl, _ = curve_fit(lorentz, x, y, p0=[a0, f00, 2.0], bounds=([0, 6, 0.1], [np.inf, 14, 10]), maxfev=20000)
        pg, _ = curve_fit(gauss, x, y, p0=[a0, f00, 1.0], bounds=([0, 6, 0.05], [np.inf, 14, 5]), maxfev=20000)
        norm = a0 ** 2
        rss_l = float(((y - lorentz(x, *pl)) ** 2).sum() / norm)
        rss_g = float(((y - gauss(x, *pg)) ** 2).sum() / norm)
        fwhm = pl[2]
        tau = 1 / (np.pi * fwhm)
        rows.append((s, ch, True, round(1000 * pl[1]), round(1000 * fwhm), round(1000 * tau),
                     round(1e6 * rss_l), round(1e6 * rss_g)))
        print(f"S{s:03d} {ch} f0 {pl[1]:.2f} Hz FWHM {fwhm:.2f} Hz tau {1000 * tau:.0f} ms rssL {rss_l:.4f} "
              f"rssG {rss_g:.4f}", flush=True)
    body = ",\n".join(f"   ⟨{s}, {str(k).lower()}, {f0}, {w}, {t}, {rl}, {rg}⟩" for s, ch, k, f0, w, t, rl, rg in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the memory timescale from the EEG linewidth, its record (ISS-176), written by books/T-Theory/neuroscience/eeg_linewidth.py on {datetime.date.today()}

PhysioNet EEGMMIDB, run 2 (eyes closed), subjects S001-S030 (those that loaded), channel Oz. Per subject: whether a
peak was found, its frequency and the Lorentzian's FWHM (mHz), tau_m = 1/(pi FWHM) (ms), and the Lorentzian's and
the Gaussian's residual sums of squares (normalised, millionths). Registered before any code was written (ISSUES.md,
ISS-176, commit 8c4b9cd7); judged in `LinewidthJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.Linewidth

/-- One subject: its number, whether kept, peak frequency, FWHM, tau_m, the two fits' residuals. -/
structure Subject where
  id : Nat
  kept : Bool
  peak : Nat
  fwhm : Nat
  tau : Nat
  rssL : Nat
  rssG : Nat
  deriving Repr, Inhabited

def subjects : List Subject :=
  [{body.lstrip()}]

end TTLib.Books.Neuroscience.Linewidth
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT, len(rows), "subjects")


if __name__ == "__main__":
    main()
