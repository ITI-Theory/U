"""The eyes-open slope with the spectrum parameterised (ISS-176, Neuroscience; registered in commit e02939a1 before
any code).

The same 30 subjects of PhysioNet's EEGMMIDB as eeg_arousal.py, runs 1 (eyes open) and 2 (eyes closed), the same Welch
spectra. specparam as released (fooof 1.1.1): 2-40 Hz, aperiodic mode fixed, peak widths 1-8 Hz, at most 6 peaks,
minimum peak height 0.1. Writes TTLib/Books/Neuroscience/Aperiodic.lean (judged in AperiodicJudge.lean): per subject
the exponent at Oz open and closed, the mean exponent over eight occipito-parietal channels open and closed
(thousandths), and the fit's R^2 at Oz open and closed (thousandths). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np
from fooof import FOOOF
from scipy.signal import welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_linewidth as el  # noqa: E402

OUT = el.U / "TTLib" / "Books" / "Neuroscience" / "Aperiodic.lean"
SET = ["O1", "Oz", "O2", "Po7", "Po3", "Poz", "Po4", "Po8"]


def exponent(x, fs):
    f, p = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
    fm = FOOOF(peak_width_limits=(1, 8), max_n_peaks=6, min_peak_height=0.1, aperiodic_mode="fixed", verbose=False)
    fm.fit(f, p, [2, 40])
    return fm.get_params("aperiodic_params", "exponent"), fm.get_params("r_squared")


def analyse(path):
    sigs, fs = el.read_edf(path)
    oz, r2 = exponent(sigs["Oz"], fs)
    mean = float(np.mean([exponent(sigs[c], fs)[0] for c in SET]))
    return oz, mean, r2


def main():
    rows = []
    for s in el.SUBJECTS:
        p1, p2 = el.CACHE / f"S{s:03d}R01.edf", el.CACHE / f"S{s:03d}R02.edf"
        if not (p1.exists() and p2.exists()):
            print(f"S{s:03d} not cached; run eeg_arousal.py first", flush=True)
            continue
        oo, mo, ro = analyse(p1)
        oc, mc, rc = analyse(p2)
        rows.append((s, round(1000 * oo), round(1000 * oc), round(1000 * mo), round(1000 * mc), round(1000 * ro),
                     round(1000 * rc)))
        print(f"S{s:03d} Oz open {oo:.3f} closed {oc:.3f} | set open {mo:.3f} closed {mc:.3f} | R2 {ro:.3f} {rc:.3f}",
              flush=True)
    body = ",\n".join("   ⟨" + ", ".join(str(x) for x in r) + "⟩" for r in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the eyes-open slope with the spectrum parameterised, its record (ISS-176), written by books/T-Theory/neuroscience/eeg_specparam.py on {datetime.date.today()}

PhysioNet EEGMMIDB, subjects S001-S030, runs 1 (eyes open) and 2 (eyes closed); specparam (fooof 1.1.1), 2-40 Hz,
aperiodic mode fixed. Per subject: the aperiodic exponent at Oz open and closed, its mean over O1, Oz, O2, PO7, PO3,
POz, PO4, PO8 open and closed, and the fit's R^2 at Oz open and closed (all thousandths). Registered before any code
was written (ISSUES.md, ISS-176, commit e02939a1); judged in `AperiodicJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.Aperiodic

/-- One subject. -/
structure Subject where
  id : Nat
  ozOpen : Int
  ozClosed : Int
  setOpen : Int
  setClosed : Int
  r2Open : Int
  r2Closed : Int
  deriving Repr, Inhabited

def subjects : List Subject :=
  [{body.lstrip()}]

end TTLib.Books.Neuroscience.Aperiodic
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
