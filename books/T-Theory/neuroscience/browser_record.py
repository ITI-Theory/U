"""The working model, step 4c: the browser's record (ISS-180; registered in commit e903fd40, the mesh amended before any
result).

Reads bld/workingmodel/browser.json (scripts/cortex-check.mjs: W9's wall time, 65 simulated seconds of the EEG at 500
Hz) and bld/workingmodel/cortex-modes.npz (cortex_export.py: the mesh's 200 lowest modes and the electrode's weights on
them). B1: the EEG's Welch spectrum (the first 5 s dropped) against the analytic one on those modes, 2-40 Hz, the RMS of
the demeaned log ratio, as W8. B2: the alpha peak (the first 60 s after the drop, the chapter's method). Writes
TTLib/Books/Neuroscience/BrowserRun.lean (judged in BrowserJudge.lean). Moves data; decides nothing.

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
BLD = U / "bld" / "workingmodel"
OUT = U / "TTLib" / "Books" / "Neuroscience" / "BrowserRun.lean"


def main():
    r = json.loads((BLD / "browser.json").read_text(encoding="utf-8"))
    modes = np.load(BLD / "cortex-modes.npz")
    fs = r["fs"]
    x = np.array(r["eeg"])[int(5 * fs):]
    f, pw = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
    band = (f >= 2) & (f <= 40)
    p = sf.median_params()
    ratio = np.log10(pw[band]) - np.log10(sfo.analytic(f[band], p, modes["lam"], modes["w"]))
    spec_err = float(np.sqrt(np.mean((ratio - ratio.mean()) ** 2)))
    x60 = x[:int(60 * fs)]
    f6, p6 = welch(x60, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
    has = bool(sf.peak_rule(f6, p6))
    f0, _ = ct.measured(f6, p6)
    print(f"{r['adapter']['vendor']} ({r['gpu']}): {r['n']} patches, a simulated second in {r['wallMs']:.0f} ms; "
          f"B1 {spec_err:.4f} dec; B2 peak {f0:.2f} Hz (peak rule {has})")
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 4c: the field in the browser, the record (ISS-180), written by books/T-Theory/neuroscience/browser_record.py on {datetime.date.today()}

scripts/cortex-check.mjs ran the cortex field (cortex-field.js, WebGPU) on {r['adapter']['vendor']} {r['adapter']['architecture']}
(CHECK_GPU={r['gpu']}, {r['date'][:10]}): {r['n']} patches, RK4 at {r['dt'] * 1e3:g} ms. Registered before any code (ISSUES.md,
ISS-180, commit e903fd40; the mesh amended before any result); judged in `BrowserJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.BrowserRun

def patches : Nat := {r['n']}

/-- W9: the wall time of a simulated second (ms). -/
def browser : WorkingModel.Browser := ⟨{round(r['wallMs'])}⟩

/-- B1: the spectrum against the analytic one on the 200 lowest modes (thousandths of a decade). -/
def specErr : Nat := {round(1000 * spec_err)}

/-- B2: the alpha peak (mHz; 0 if the peak rule fails). -/
def alphaPeak : Nat := {round(1000 * f0) if has else 0}

end TTLib.Books.Neuroscience.BrowserRun
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
