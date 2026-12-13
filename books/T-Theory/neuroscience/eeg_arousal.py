"""The field's temperature with the eyes open (ISS-176, Neuroscience; registered in commit c82d1550 before any code).

The same 30 subjects of PhysioNet's EEGMMIDB as eeg_linewidth.py, runs 1 (eyes open) and 2 (eyes closed), channel Oz,
the same Welch spectrum and the same fits. The aperiodic exponent chi: minus the slope of the power law fitted on 3-6 and
15-30 Hz (log power on log frequency). The alpha line: the Lorentzian fitted to the background-subtracted peak on
6-14 Hz, when the peak rule finds one. Writes TTLib/Books/Neuroscience/Arousal.lean (judged in ArousalJudge.lean): per
subject chi open and closed (thousandths), whether a peak was found in each, the FWHM (mHz) and the height (thousandths
of a microvolt squared per hertz) in each. Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
import urllib.request
from pathlib import Path

import numpy as np
from scipy.optimize import curve_fit
from scipy.signal import welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_linewidth as el  # noqa: E402

OUT = el.U / "TTLib" / "Books" / "Neuroscience" / "Arousal.lean"
URL1 = "https://physionet-open.s3.amazonaws.com/eegmmidb/1.0.0/S{0:03d}/S{0:03d}R01.edf"


def analyse(path):
    sigs, fs = el.read_edf(path)
    ch = "Oz" if "Oz" in sigs else "O1"
    f, p = welch(sigs[ch], fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
    m = ((f >= 3) & (f <= 6)) | ((f >= 15) & (f <= 30))
    coef = np.polyfit(np.log10(f[m]), np.log10(p[m]), 1)
    chi = -coef[0]
    bg = 10 ** np.polyval(coef, np.log10(np.maximum(f, 1e-9)))
    r = p - bg
    band = (f >= 7) & (f <= 13)
    i = np.argmax(np.where(band, r, -np.inf))
    if r[i] < bg[i]:
        return chi, False, 0.0, 0.0
    fit = (f >= 6) & (f <= 14)
    pl, _ = curve_fit(el.lorentz, f[fit], r[fit], p0=[r[i], f[i], 2.0], bounds=([0, 6, 0.1], [np.inf, 14, 10]),
                      maxfev=20000)
    return chi, True, pl[2], pl[0]


def main():
    rows = []
    for s in el.SUBJECTS:
        p1, p2 = el.CACHE / f"S{s:03d}R01.edf", el.CACHE / f"S{s:03d}R02.edf"
        try:
            if not p1.exists():
                urllib.request.urlretrieve(URL1.format(s), p1)
            if not p2.exists():
                urllib.request.urlretrieve(el.URL.format(s), p2)
            co, ko, wo, ho = analyse(p1)
            cc, kc, wc, hc = analyse(p2)
        except Exception as e:
            print(f"S{s:03d} failed to load: {e}", flush=True)
            continue
        rows.append((s, round(1000 * co), round(1000 * cc), ko, kc, round(1000 * wo), round(1000 * wc),
                     round(1000 * ho), round(1000 * hc)))
        print(f"S{s:03d} chi open {co:.3f} closed {cc:.3f} | peak open {ko} FWHM {wo:.2f} h {ho:.2f} | "
              f"closed {kc} FWHM {wc:.2f} h {hc:.2f}", flush=True)
    body = ",\n".join(f"   ⟨{s}, {co}, {cc}, {str(ko).lower()}, {str(kc).lower()}, {wo}, {wc}, {ho}, {hc}⟩"
                      for s, co, cc, ko, kc, wo, wc, ho, hc in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the field's temperature with the eyes open, its record (ISS-176), written by books/T-Theory/neuroscience/eeg_arousal.py on {datetime.date.today()}

PhysioNet EEGMMIDB, subjects S001-S030 (those that loaded), runs 1 (eyes open) and 2 (eyes closed), Oz. Per subject:
the aperiodic exponent chi in each run (thousandths), whether an alpha peak was found in each, its Lorentzian FWHM
(mHz) and height (thousandths of a microvolt squared per hertz) in each. Registered before any code was written
(ISSUES.md, ISS-176, commit c82d1550); judged in `ArousalJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.Arousal

/-- One subject, eyes open and closed. -/
structure Pair where
  id : Nat
  chiOpen : Int
  chiClosed : Int
  peakOpen : Bool
  peakClosed : Bool
  fwhmOpen : Nat
  fwhmClosed : Nat
  heightOpen : Nat
  heightClosed : Nat
  deriving Repr, Inhabited

def pairs : List Pair :=
  [{body.lstrip()}]

end TTLib.Books.Neuroscience.Arousal
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT, len(rows), "subjects")


if __name__ == "__main__":
    main()
