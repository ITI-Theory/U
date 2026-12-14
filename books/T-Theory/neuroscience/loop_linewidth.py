"""Is the brevity the fit's? (ISS-180, L1-L3; registered in commit b6da6b4c before this was written.)

Per recording (the 42 Sheffield with an alpha peak, Oz/O1/O2 in microvolts; the 30 EEGMMIDB at Oz/O1, as
eeg_corticothalamic.main): Welch 4 s; eeg_corticothalamic.fit on 1-40 Hz; the alpha FWHM by eeg_corticothalamic.measured
on the measured spectrum and on the fitted spectrum (10^(log_shape + the fit's own offset)) on the same 1-40 Hz grid.
Writes TTLib/Books/Neuroscience/LoopLinewidth.lean (judged in LoopLinewidthJudge.lean). Fits and measures; decides
nothing.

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
from scipy.signal import welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_corticothalamic as ct  # noqa: E402
import eeg_linewidth as el  # noqa: E402

U = Path(__file__).resolve().parents[3]
DATA = U / "bld" / "data" / "sheffield"
REC = U / "TTLib" / "Books" / "Neuroscience" / "LinewidthSheffield.lean"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "LoopLinewidth.lean"


def widths(x, fs):
    f, p = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
    band = (f >= 1) & (f <= 40)
    f, p = f[band], p[band]
    par, _ = ct.fit(f, p)
    ls = ct.log_shape(f, par)
    pf = 10 ** (ls + np.mean(np.log10(p) - ls))
    return ct.measured(f, p)[1], ct.measured(f, pf)[1]


def main():
    mne.set_log_level("ERROR")
    kept = {int(n) for n in re.findall(r"⟨(\d+), true,", REC.read_text(encoding="utf-8"))}
    shef, mmi = [], []
    for f in sorted(glob.glob(str(DATA / "*.set")), key=lambda x: int(re.match(r"\d+", os.path.basename(x)).group())):
        num = int(re.match(r"\d+", os.path.basename(f)).group())
        if num not in kept:
            continue
        raw = mne.io.read_raw_eeglab(f, preload=True)
        ch = next(c for c in ("Oz", "O1", "O2") if c in raw.ch_names)
        m, w = widths(raw.get_data(picks=[ch], units="uV")[0], raw.info["sfreq"])
        shef.append((num, round(1000 * m), round(1000 * w)))
        print(f"Sheffield {num}: measured {m:.2f} Hz fitted {w:.2f} Hz", flush=True)
    for s in el.SUBJECTS:
        sigs, fs = el.read_edf(el.CACHE / f"S{s:03d}R02.edf")
        ch = "Oz" if "Oz" in sigs else "O1"
        m, w = widths(sigs[ch], fs)
        mmi.append((s, round(1000 * m), round(1000 * w)))
        print(f"EEGMMIDB {s}: measured {m:.2f} Hz fitted {w:.2f} Hz", flush=True)

    def body(rows):
        return ", ".join(f"⟨{n}, {a}, {b}⟩" for n, a, b in rows)

    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the alpha line, measured and as the loop's fit draws it, the record (ISS-180), written by
books/T-Theory/neuroscience/loop_linewidth.py on {datetime.date.today()}

Per recording: its number, the alpha FWHM of the measured spectrum and of the fitted spectrum (mHz, by the alpha
chapter's measure on the same 1-40 Hz grid). Sheffield ({len(shef)}) and EEGMMIDB ({len(mmi)}). Registered in commit
b6da6b4c; judged in `LoopLinewidthJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.LoopLinewidth

/-- One recording: number, measured FWHM, fitted FWHM (mHz). -/
structure Row where
  id : Nat
  measured : Int
  fitted : Int
  deriving Repr

def sheffield : List Row := [{body(shef)}]
def eegmmidb : List Row := [{body(mmi)}]

end TTLib.Books.Neuroscience.LoopLinewidth
""", encoding="utf-8", newline="\n")
    print("wrote", OUT, flush=True)


if __name__ == "__main__":
    main()
