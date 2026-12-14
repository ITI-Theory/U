"""The alpha line replicated on independent data (ISS-176, Neuroscience; registered in commit f9af052b before any peak was
computed).

eeg_linewidth.py's method exactly, on the 56 Sheffield recordings (Dickinson, Jeste and Milne, University of Sheffield
ORDA, doi 10.15131/shef.data.16840351, CC BY 4.0; eyes closed, 512 Hz; cached in bld/data/sheffield), channel Oz, else
O1, else O2 (a recording with none is not loaded, and counted). Writes TTLib/Books/Neuroscience/LinewidthSheffield.lean
in Linewidth's format (judged in LinewidthSheffieldJudge.lean). Moves data and fits; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import glob
import os
import re
import sys
from pathlib import Path

import mne
import numpy as np
from scipy.optimize import curve_fit
from scipy.signal import welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_linewidth as el  # noqa: E402

U = el.U
DATA = U / "bld" / "data" / "sheffield"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "LinewidthSheffield.lean"


def main():
    mne.set_log_level("ERROR")
    rows, missing = [], []
    for f in sorted(glob.glob(str(DATA / "*.set")), key=lambda x: int(re.match(r"\d+", os.path.basename(x)).group())):
        num = int(re.match(r"\d+", os.path.basename(f)).group())
        raw = mne.io.read_raw_eeglab(f, preload=True)
        ch = next((c for c in ("Oz", "O1", "O2") if c in raw.ch_names), None)
        if ch is None:
            missing.append(num)
            continue
        x = raw.get_data(picks=[ch], units="uV")[0]  # microvolts, as eeg_linewidth's EDF data (in volts the fits never left their start)
        fs = raw.info["sfreq"]
        fr, p = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
        m = ((fr >= 3) & (fr <= 6)) | ((fr >= 15) & (fr <= 30))
        coef = np.polyfit(np.log10(fr[m]), np.log10(p[m]), 1)
        bg = 10 ** np.polyval(coef, np.log10(np.maximum(fr, 1e-9)))
        r = p - bg
        i = np.argmax(np.where((fr >= 7) & (fr <= 13), r, -np.inf))
        if r[i] < bg[i]:
            rows.append((num, False, 0, 0, 0, 0, 0))
            print(f"{num} {ch} no peak", flush=True)
            continue
        fit = (fr >= 6) & (fr <= 14)
        xx, yy = fr[fit], r[fit]
        a0, f00 = r[i], fr[i]
        pl, _ = curve_fit(el.lorentz, xx, yy, p0=[a0, f00, 2.0], bounds=([0, 6, 0.1], [np.inf, 14, 10]), maxfev=20000)
        pg, _ = curve_fit(el.gauss, xx, yy, p0=[a0, f00, 1.0], bounds=([0, 6, 0.05], [np.inf, 14, 5]), maxfev=20000)
        norm = a0 ** 2
        rss_l = float(((yy - el.lorentz(xx, *pl)) ** 2).sum() / norm)
        rss_g = float(((yy - el.gauss(xx, *pg)) ** 2).sum() / norm)
        tau = 1 / (np.pi * pl[2])
        rows.append((num, True, round(1000 * pl[1]), round(1000 * pl[2]), round(1000 * tau), round(1e6 * rss_l),
                     round(1e6 * rss_g)))
        print(f"{num} {ch} f0 {pl[1]:.2f} FWHM {pl[2]:.2f} tau {1000 * tau:.0f} ms L {rss_l:.4f} G {rss_g:.4f}", flush=True)
    print("no occipital channel:", missing)
    body = ",\n   ".join(f"⟨{s}, {str(k).lower()}, {f0}, {w}, {t}, {rl}, {rg}⟩" for s, k, f0, w, t, rl, rg in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.Linewidth

/-!
# Neuroscience: the alpha line replicated, the record (ISS-176), written by
books/T-Theory/neuroscience/linewidth_replicate.py on {datetime.date.today()}

The Sheffield recordings (Dickinson, Jeste and Milne, doi 10.15131/shef.data.16840351, CC BY 4.0), eyes closed, in
Linewidth's format (per recording: its number, kept, peak and FWHM in mHz, tau_m in ms, the two fits' normalised
residuals in millionths). Not loaded for want of an occipital channel: {len(missing)}. Registered in commit f9af052b;
judged in `LinewidthSheffieldJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.LinewidthSheffield

def subjects : List Linewidth.Subject :=
  [{body}]

end TTLib.Books.Neuroscience.LinewidthSheffield
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
