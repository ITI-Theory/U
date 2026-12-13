"""The working model, step 4c': the modes' record (ISS-180; registered in commit 3fab4015 before any code).

Reads bld/workingmodel/modes.json (scripts/cortex-modes-check.mjs: W9''s wall time, 65 simulated seconds of the EEG at
500 Hz) and the modes (the app's public/anatomy/cortex-modes.json and .bin: the eigenvalues and the electrode's
weights). B1': the EEG's Welch spectrum (the first 5 s dropped) against the analytic one on the 200 modes, 2-40 Hz, as
W8. B2': the alpha peak (the first 60 s after the drop). Writes TTLib/Books/Neuroscience/ModesRun.lean (judged in
ModesJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import json
import sys
from pathlib import Path

import numpy as np
from scipy.signal import welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_corticothalamic as ct  # noqa: E402
import sheet_flat as sf  # noqa: E402
import sheet_fold as sfo  # noqa: E402

U = sf.U
APP = U / "apps" / "instrument" / "visuals" / "soma-field-operator" / "public" / "anatomy"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "ModesRun.lean"


def main():
    r = json.loads((U / "bld" / "workingmodel" / "modes.json").read_text(encoding="utf-8"))
    meta = json.loads((APP / "cortex-modes.json").read_text(encoding="utf-8"))
    blob = (APP / "cortex-modes.bin").read_bytes()
    lay = meta["layout"]
    lam = np.frombuffer(blob, np.float32, lay["lambda"]["length"], lay["lambda"]["offset"]).astype(float)
    w = np.frombuffer(blob, np.float32, lay["weights"]["length"], lay["weights"]["offset"]).astype(float)
    fs = r["fs"]
    x = np.array(r["eeg"])[int(5 * fs):]
    f, pw = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
    band = (f >= 2) & (f <= 40)
    ratio = np.log10(pw[band]) - np.log10(sfo.analytic(f[band], sf.median_params(), lam, w))
    spec_err = float(np.sqrt(np.mean((ratio - ratio.mean()) ** 2)))
    x60 = x[:int(60 * fs)]
    f6, p6 = welch(x60, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
    has = bool(sf.peak_rule(f6, p6))
    f0, _ = ct.measured(f6, p6)
    print(f"{r['n']} vertices from {r['K']} modes: a simulated second in {r['wallMs']:.0f} ms; B1' {spec_err:.4f} dec; "
          f"B2' peak {f0:.2f} Hz (peak rule {has})")
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 4c': the field in the browser in the cortex's modes, the record (ISS-180), written by books/T-Theory/neuroscience/modes_record.py on {datetime.date.today()}

scripts/cortex-modes-check.mjs ran cortex-modes.js on the CPU ({r['date'][:10]}): {r['K']} modes, the field rebuilt at
{r['n']} vertices 60 times a simulated second, RK4 at {r['dt'] * 1e3:g} ms. Registered before any code (ISSUES.md,
ISS-180, commit 3fab4015); judged in `ModesJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.ModesRun

def vertices : Nat := {r['n']}

/-- W9': the wall time of a simulated second (ms). -/
def browser : WorkingModel.Browser := ⟨{round(r['wallMs'])}⟩

/-- B1': the spectrum against the analytic one on the modes (thousandths of a decade). -/
def specErr : Nat := {round(1000 * spec_err)}

/-- B2': the alpha peak (mHz; 0 if the peak rule fails). -/
def alphaPeak : Nat := {round(1000 * f0) if has else 0}

end TTLib.Books.Neuroscience.ModesRun
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
