"""The medoid typical brain (ISS-180, MD1-MD3; registered in commit 72d8d09f before this was written).

Among the 42 Sheffield recordings with an alpha peak, the one minimising the sum over line memory (LinewidthSheffield),
amplitude DFA (SheffieldDfa) and peak of |value - median| / IQR (numpy percentiles 25, 50, 75); its peak-weighted fit
(peak_weighted.wfit); the flat sheet with those parameters, simulated and measured as sheffield_brain.py. Writes
TTLib/Books/Neuroscience/MedoidBrain.lean (judged in LoopLinewidthJudge.lean). Fits and simulates; decides nothing.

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
import peak_weighted as pw  # noqa: E402
import sheet_flat as sf  # noqa: E402

U = Path(__file__).resolve().parents[3]
DATA = U / "bld" / "data" / "sheffield"
LW = U / "TTLib" / "Books" / "Neuroscience" / "LinewidthSheffield.lean"
DFA = U / "TTLib" / "Books" / "Neuroscience" / "SheffieldDfa.lean"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "MedoidBrain.lean"


def main():
    mne.set_log_level("ERROR")
    rows = [(int(n), int(pk), int(tau)) for n, pk, tau in
            re.findall(r"⟨(\d+), true, (\d+), \d+, (\d+),", LW.read_text(encoding="utf-8"))]
    dfa = [int(v) for v in re.search(r"def dfa : List Int := \[([^\]]*)\]", DFA.read_text(encoding="utf-8")).group(1).split(",")]
    assert len(rows) == len(dfa)
    cols = np.array([[tau, d, pk] for (_, pk, tau), d in zip(rows, dfa)], float)
    q1, q2, q3 = np.percentile(cols, [25, 50, 75], axis=0)
    score = (np.abs(cols - q2) / (q3 - q1)).sum(axis=1)
    i = int(np.argmin(score))
    num = rows[i][0]
    print(f"medoid: recording {num} (tau {cols[i, 0]:.0f} ms, DFA {cols[i, 1]:.0f}, peak {cols[i, 2]:.0f} mHz; score "
          f"{score[i]:.3f})", flush=True)
    fn = next(f for f in glob.glob(str(DATA / "*.set")) if int(re.match(r"\d+", os.path.basename(f)).group()) == num)
    raw = mne.io.read_raw_eeglab(fn, preload=True)
    ch = next(c for c in ("Oz", "O1", "O2") if c in raw.ch_names)
    x = raw.get_data(picks=[ch], units="uV")[0]
    fs = raw.info["sfreq"]
    f, p = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
    band = (f >= 1) & (f <= 40)
    par = pw.wfit(f[band], p[band])
    prm = dict(gee=par[0], gei=par[1], gese=par[2], gesre=par[3], gsrs=par[4], alpha=par[5], beta=par[5] * par[6],
               t0=par[7])
    print("medoid parameters:", {k: round(float(v), 4) for k, v in prm.items()}, flush=True)
    skip = int(5 * sf.FS)
    eeg = sf.simulate(prm, 5 + 60)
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
        dfa_ = md.dfa(md.envelope(x60, sf.FS, f0), sizes)
        vals = (round(1000 * f0) if has else 0, round(1000 * tau) if has else 0, round(1000 * chi), round(1000 * dfa_))
        print(f"peak rule {has} f0 {f0:.2f} Hz tau {1000 * tau:.0f} ms chi {chi:.3f} dfa {dfa_:.3f}", flush=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the medoid typical brain, the record (ISS-180), written by
books/T-Theory/neuroscience/medoid_brain.py on {datetime.date.today()}

The Sheffield recording nearest the population's medians (number {num}: line memory {cols[i, 0]:.0f} ms, DFA
{cols[i, 1]:.0f}, peak {cols[i, 2]:.0f} mHz), its peak-weighted fit ({", ".join(f"{k} {float(v):.4g}" for k, v in prm.items())}),
the flat sheet 60 s eyes closed: whether stable, its alpha peak (mHz; 0 without a peak), line memory (ms), background
slope and amplitude DFA (thousandths). Registered in commit 72d8d09f; judged in `LoopLinewidthJudge`. Generated: do not
edit.
-/

namespace TTLib.Books.Neuroscience.MedoidBrain

def recording : Nat := {num}
def stable : Bool := {str(stable).lower()}
def peak : Int := {vals[0]}
def tauM : Int := {vals[1]}
def chi : Int := {vals[2]}
def dfa : Int := {vals[3]}

end TTLib.Books.Neuroscience.MedoidBrain
""", encoding="utf-8", newline="\n")
    print("wrote", OUT, flush=True)


if __name__ == "__main__":
    main()
