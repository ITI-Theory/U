"""Is it the population? The Sheffield-fitted typical brain (ISS-180; registered in commit f0116aa1 before anything was
computed).

Robinson's loop model (eeg_corticothalamic.fit: 1-40 Hz, log power) fitted to each of the 42 Sheffield recordings with an
alpha peak (Dickinson, Jeste and Milne, doi 10.15131/shef.data.16840351, CC BY 4.0; Oz, else O1, else O2; microvolts;
Welch 4 s). The Sheffield typical brain is the median of each fitted parameter, taken as sheet_flat.median_params takes
the EEGMMIDB fits' medians (gains, alpha, beta = alpha x ratio, t0). Then the flat sheet exactly as step 2: 5 + 60 s eyes
closed, the first 60 s measured by sheet_flat.main's methods (peak, line memory, background slope, amplitude DFA).
Writes TTLib/Books/Neuroscience/SheffieldBrain.lean (judged in SheffieldModelJudge.lean). Fits and simulates; decides
nothing.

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
from scipy.signal import welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_corticothalamic as ct  # noqa: E402
import memory_dfa as md  # noqa: E402
import sheet_flat as sf  # noqa: E402

U = Path(__file__).resolve().parents[3]
DATA = U / "bld" / "data" / "sheffield"
REC = U / "TTLib" / "Books" / "Neuroscience" / "LinewidthSheffield.lean"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "SheffieldBrain.lean"


def main():
    mne.set_log_level("ERROR")
    kept = {int(n) for n in re.findall(r"⟨(\d+), true,", REC.read_text(encoding="utf-8"))}
    xs = []
    for f in sorted(glob.glob(str(DATA / "*.set")), key=lambda x: int(re.match(r"\d+", os.path.basename(x)).group())):
        num = int(re.match(r"\d+", os.path.basename(f)).group())
        if num not in kept:
            continue
        raw = mne.io.read_raw_eeglab(f, preload=True)
        ch = next(c for c in ("Oz", "O1", "O2") if c in raw.ch_names)
        x = raw.get_data(picks=[ch], units="uV")[0]
        fs = raw.info["sfreq"]
        fr, p = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
        band = (fr >= 1) & (fr <= 40)
        par, r2 = ct.fit(fr[band], p[band])
        xs.append(par)
        print(f"{num}: R2 {r2:.3f} " + " ".join(f"{n} {v:.3g}" for n, v in zip(ct.NAMES, par)), flush=True)
    a = np.array(xs)
    med = np.median(a, axis=0)
    p = dict(gee=med[0], gei=med[1], gese=med[2], gesre=med[3], gsrs=med[4], alpha=med[5],
             beta=float(np.median(a[:, 5] * a[:, 6])), t0=med[7])
    print("Sheffield median parameters:", {k: round(float(v), 4) for k, v in p.items()}, flush=True)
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
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the Sheffield-fitted typical brain, the record (ISS-180), written by
books/T-Theory/neuroscience/sheffield_brain.py on {datetime.date.today()}

Robinson's loop model fitted to {len(xs)} Sheffield recordings; the flat sheet with the fits' medians ({", ".join(f"{k} {float(v):.4g}" for k, v in p.items())}),
60 s eyes closed: its alpha peak (mHz; 0 without a peak), line memory (ms), background slope and amplitude DFA
(thousandths); whether it was stable. Registered in commit f0116aa1; judged in `SheffieldModelJudge`. Generated: do
not edit.
-/

namespace TTLib.Books.Neuroscience.SheffieldBrain

def stable : Bool := {str(stable).lower()}
def peak : Int := {vals[0]}
def tauM : Int := {vals[1]}
def chi : Int := {vals[2]}
def dfa : Int := {vals[3]}

end TTLib.Books.Neuroscience.SheffieldBrain
""", encoding="utf-8", newline="\n")
    print("wrote", OUT, flush=True)


if __name__ == "__main__":
    main()
