"""Excitation and inhibition in the resting EEG's background, autistic and neurotypical adults (ISS-176, Psychiatry and
ASD, test 2; registered in commit 43cdcecb, dataset amended in commit e51f1598 before any data were seen).

Dickinson, Jeste and Milne's EEG (University of Sheffield ORDA, doi 10.15131/shef.data.16840351, CC BY 4.0): 28 adults
with an autism diagnosis (setname ASD..) and 28 neurotypical controls (setname P..), 150 s eyes closed, Biosemi at 512 Hz,
EEGLAB files cached in bld/data/sheffield. Per subject: the mean of O1, Oz and O2 (those present; a recording with none
is excluded and counted), Welch (4 s Hann, half overlap), the background slope chi by the working model's own measure
(sheet_flat.chi_simple: the log-log fit over 3-6 and 15-30 Hz). Writes TTLib/Books/PsychiatryASD/EiSlope.lean (judged in
EiSlopeJudge.lean). Moves data and measures; decides nothing.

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

U = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(U / "books" / "T-Theory" / "neuroscience"))
import sheet_flat as sf  # noqa: E402

DATA = U / "bld" / "data" / "sheffield"
OUT = U / "TTLib" / "Books" / "PsychiatryASD" / "EiSlope.lean"
OCC = ("O1", "Oz", "O2")


def main():
    mne.set_log_level("ERROR")
    rows, excluded = [], []
    for f in sorted(glob.glob(str(DATA / "*.set")), key=lambda x: int(re.match(r"\d+", os.path.basename(x)).group())):
        raw = mne.io.read_raw_eeglab(f, preload=True)
        name = raw.info.get("description") or ""
        import scipy.io as sio
        setname = str(sio.loadmat(f, squeeze_me=True, struct_as_record=False, variable_names=["EEG"])["EEG"].setname)
        group = "asd" if setname.startswith("ASD") else "nt"
        chans = [c for c in OCC if c in raw.ch_names]
        if not chans:
            excluded.append((setname, group))
            continue
        x = raw.get_data(picks=chans).mean(axis=0)
        fs = raw.info["sfreq"]
        fr, pw = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
        chi = float(sf.chi_simple(fr, pw))
        rows.append((setname, group, chi))
    for g in ("asd", "nt"):
        v = [r[2] for r in rows if r[1] == g]
        print(f"{g}: n {len(v)}, median chi {np.median(v):.3f}")
    print("excluded (no occipital channel):", excluded)
    body = ",\n   ".join(f'⟨"{s}", {str(g == "asd").lower()}, {round(1000 * c)}⟩' for s, g, c in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Psychiatry and ASD: the resting EEG's background slope, the record (ISS-176), written by
books/T-Theory/psychiatry-asd/ei_slope.py on {datetime.date.today()}

Dickinson, Jeste and Milne's EEG (Sheffield ORDA, doi 10.15131/shef.data.16840351, CC BY 4.0), eyes closed. Per
recording: its set name, whether the group is autistic, the background slope chi of the occipital mean (thousandths;
the working model's measure). Excluded for want of an occipital channel: {len(excluded)} ({", ".join(s for s, _ in excluded) or "none"}).
Registered in commit 43cdcecb, dataset amended in commit e51f1598; judged in `EiSlopeJudge`. Generated: do not edit.
-/

namespace TTLib.Books.PsychiatryASD.EiSlope

structure Subject where
  name : String
  autistic : Bool
  chi : Int
  deriving Repr

def subjects : List Subject :=
  [{body}]

end TTLib.Books.PsychiatryASD.EiSlope
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
