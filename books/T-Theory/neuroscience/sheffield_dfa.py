"""The alpha amplitude's memory in time in the Sheffield adults (ISS-180; registered in commit b23f3498 before any
Sheffield DFA was computed).

The Sheffield recordings (Dickinson, Jeste and Milne, doi 10.15131/shef.data.16840351, CC BY 4.0), channel Oz, else O1,
else O2; kept by the linewidth replication's peak rule, its Lorentzian peak (LinewidthSheffield.lean) as f0. Per
recording: memory_dfa.dfa of memory_dfa.envelope(x, fs, f0), sizes 8 log-spaced from 2 to 10 s, as the working
model's sheet was measured. Writes TTLib/Books/Neuroscience/SheffieldDfa.lean (judged in SheffieldModelJudge.lean).
Measures; decides nothing.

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

sys.path.insert(0, str(Path(__file__).resolve().parent))
import memory_dfa as md  # noqa: E402

U = Path(__file__).resolve().parents[3]
DATA = U / "bld" / "data" / "sheffield"
REC = U / "TTLib" / "Books" / "Neuroscience" / "LinewidthSheffield.lean"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "SheffieldDfa.lean"


def main():
    mne.set_log_level("ERROR")
    peaks = {int(n): int(f0) for n, k, f0 in re.findall(r"⟨(\d+), (true), (\d+),", REC.read_text(encoding="utf-8"))}
    rows = []
    for f in sorted(glob.glob(str(DATA / "*.set")), key=lambda x: int(re.match(r"\d+", os.path.basename(x)).group())):
        num = int(re.match(r"\d+", os.path.basename(f)).group())
        if num not in peaks:
            continue
        raw = mne.io.read_raw_eeglab(f, preload=True)
        ch = next(c for c in ("Oz", "O1", "O2") if c in raw.ch_names)
        x = raw.get_data(picks=[ch], units="uV")[0]
        fs = raw.info["sfreq"]
        sizes = np.unique(np.round(np.geomspace(2 * fs, 10 * fs, 8)).astype(int))
        a = md.dfa(md.envelope(x, fs, peaks[num] / 1000), sizes)
        rows.append((num, round(1000 * a)))
    v = [r[1] for r in rows]
    print(f"recordings {len(rows)}: DFA min {min(v)} q1 {np.percentile(v, 25):.0f} median {np.median(v):.0f} "
          f"q3 {np.percentile(v, 75):.0f} max {max(v)} (thousandths)")
    body = ", ".join(str(a) for _, a in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the alpha amplitude's memory in time in the Sheffield adults, the record (ISS-180), written by
books/T-Theory/neuroscience/sheffield_dfa.py on {datetime.date.today()}

Per recording with an alpha peak: the DFA exponent of the alpha-band envelope (thousandths), as the working model's
sheet was measured. Registered in commit b23f3498; judged in `SheffieldModelJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.SheffieldDfa

def dfa : List Int := [{body}]

end TTLib.Books.Neuroscience.SheffieldDfa
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
