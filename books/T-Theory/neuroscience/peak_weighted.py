"""The peak-weighted fit and its typical brain (ISS-180, P1-P4; registered in commit 27929d64 before this was written).

As eeg_corticothalamic.fit (same starts, bounds and offset), but each 6-14 Hz bin's residual weighted 10 (sqrt(10) on the
residual), others 1. On the 42 Sheffield recordings with an alpha peak (Oz/O1/O2, microvolts, Welch 4 s, 1-40 Hz): the
alpha FWHM measured and as the weighted fit draws it (as loop_linewidth.py); then the Sheffield typical brain from the
weighted fits' medians, simulated and measured exactly as sheffield_brain.py. Writes
TTLib/Books/Neuroscience/PeakWeighted.lean (judged in LoopLinewidthJudge.lean). Fits and simulates; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import glob
import math
import os
import re
import sys
from pathlib import Path

import mne
import numpy as np
from scipy.optimize import least_squares
from scipy.signal import welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_corticothalamic as ct  # noqa: E402
import memory_dfa as md  # noqa: E402
import sheet_flat as sf  # noqa: E402

U = Path(__file__).resolve().parents[3]
DATA = U / "bld" / "data" / "sheffield"
REC = U / "TTLib" / "Books" / "Neuroscience" / "LinewidthSheffield.lean"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "PeakWeighted.lean"


def wfit(f, y):
    ly = np.log10(y)
    sw = np.where((f >= 6) & (f <= 14), math.sqrt(10), 1.0)

    def resid(x):
        ls = ct.log_shape(f, x)
        return sw * (ls + np.mean(ly - ls) - ly)

    rng = np.random.default_rng(0)
    starts = [ct.NOMINAL] + [np.clip(ct.NOMINAL * rng.uniform(0.7, 1.3, ct.NOMINAL.size), ct.LO, ct.HI) for _ in range(7)]
    best = None
    for x0 in starts:
        try:
            r = least_squares(resid, x0, bounds=(ct.LO, ct.HI), max_nfev=4000)
        except Exception:
            continue
        if best is None or r.cost < best.cost:
            best = r
    return best.x


def main():
    mne.set_log_level("ERROR")
    kept = {int(n) for n in re.findall(r"⟨(\d+), true,", REC.read_text(encoding="utf-8"))}
    rows, xs = [], []
    for fn in sorted(glob.glob(str(DATA / "*.set")), key=lambda x: int(re.match(r"\d+", os.path.basename(x)).group())):
        num = int(re.match(r"\d+", os.path.basename(fn)).group())
        if num not in kept:
            continue
        raw = mne.io.read_raw_eeglab(fn, preload=True)
        ch = next(c for c in ("Oz", "O1", "O2") if c in raw.ch_names)
        x = raw.get_data(picks=[ch], units="uV")[0]
        fs = raw.info["sfreq"]
        f, p = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
        band = (f >= 1) & (f <= 40)
        f, p = f[band], p[band]
        par = wfit(f, p)
        ls = ct.log_shape(f, par)
        pf = 10 ** (ls + np.mean(np.log10(p) - ls))
        m, w = ct.measured(f, p)[1], ct.measured(f, pf)[1]
        rows.append((num, round(1000 * m), round(1000 * w)))
        xs.append(par)
        print(f"{num}: measured {m:.2f} Hz weighted fit {w:.2f} Hz | " + " ".join(f"{n} {v:.3g}" for n, v in zip(ct.NAMES, par)),
              flush=True)
    a = np.array(xs)
    med = np.median(a, axis=0)
    p = dict(gee=med[0], gei=med[1], gese=med[2], gesre=med[3], gsrs=med[4], alpha=med[5],
             beta=float(np.median(a[:, 5] * a[:, 6])), t0=med[7])
    print("weighted median parameters:", {k: round(float(v), 4) for k, v in p.items()}, flush=True)
    skip = int(5 * sf.FS)
    eeg = sf.simulate(p, 5 + 60)
    if eeg is None:
        vals, stable = (0, 0, 0, 0), False
        print("unstable", flush=True)
    else:
        stable = True
        x60 = eeg[skip:skip + int(60 * sf.FS)]
        f6, p6 = welch(x60, fs=sf.FS, window="hann", nperseg=int(4 * sf.FS), noverlap=int(2 * sf.FS))
        has = sf.peak_rule(f6, p6)
        f0, fwhm = ct.measured(f6, p6)
        tau = 1 / (math.pi * fwhm)
        chi = sf.chi_simple(f6, p6)
        sizes = np.unique(np.round(np.geomspace(2 * sf.FS, 10 * sf.FS, 8)).astype(int))
        dfa = md.dfa(md.envelope(x60, sf.FS, f0), sizes)
        vals = (round(1000 * f0) if has else 0, round(1000 * tau) if has else 0, round(1000 * chi), round(1000 * dfa))
        print(f"peak rule {has} f0 {f0:.2f} Hz tau {1000 * tau:.0f} ms chi {chi:.3f} dfa {dfa:.3f}", flush=True)
    body = ", ".join(f"⟨{n}, {m}, {w}⟩" for n, m, w in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.LoopLinewidth

/-!
# Neuroscience: the peak-weighted fit and its typical brain, the record (ISS-180), written by
books/T-Theory/neuroscience/peak_weighted.py on {datetime.date.today()}

Per Sheffield recording: number, measured and weighted-fit alpha FWHM (mHz). The typical brain from the weighted fits'
medians ({", ".join(f"{k} {float(v):.4g}" for k, v in p.items())}), 60 s eyes closed: whether stable, its alpha peak
(mHz; 0 without a peak), line memory (ms), background slope and amplitude DFA (thousandths). Registered in commit
27929d64; judged in `LoopLinewidthJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.PeakWeighted

def rows : List LoopLinewidth.Row := [{body}]
def stable : Bool := {str(stable).lower()}
def peak : Int := {vals[0]}
def tauM : Int := {vals[1]}
def chi : Int := {vals[2]}
def dfa : Int := {vals[3]}

end TTLib.Books.Neuroscience.PeakWeighted
""", encoding="utf-8", newline="\n")
    print("wrote", OUT, flush=True)


if __name__ == "__main__":
    main()
