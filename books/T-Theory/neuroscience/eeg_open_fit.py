"""The eyes open, from the data (ISS-180; registered in commit bd79a6e1 before any code).

The loop model (eeg_corticothalamic.py's fit, unchanged) fitted to the thirty subjects' eyes-open minute at Oz
(EEGMMIDB run 1); the eyes-open setting for the working model's sheet is the median ratio, open over closed, of each
fitted parameter, applied to the median set; W4 re-run on the flat sheet with it (W4'). Writes
TTLib/Books/Neuroscience/OpenFit.lean (judged in OpenFitJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
import sys
from pathlib import Path

import numpy as np
from scipy.signal import welch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eeg_corticothalamic as ct  # noqa: E402
import eeg_linewidth as el  # noqa: E402
import sheet_flat as sf  # noqa: E402

OUT = el.U / "TTLib" / "Books" / "Neuroscience" / "OpenFit.lean"
KEYS = ["gee", "gei", "gese", "gesre", "gsrs", "alpha", "beta", "t0"]


def closed_fits():
    txt = (el.U / "TTLib" / "Books" / "Neuroscience" / "Loop.lean").read_text(encoding="utf-8")
    out = {}
    for r in re.findall(r"⟨([^⟩]+)⟩", txt):
        v = [int(x) for x in r.replace("true", "1").replace("false", "0").split(",")]
        out[v[0]] = dict(gee=v[8] / 1000, gei=v[9] / 1000, gese=v[10] / 1000, gesre=v[11] / 1000, gsrs=v[12] / 1000,
                         alpha=v[13] / 1000, beta=v[14] / 1000, t0=v[2] / 1e6)
    return out


def main():
    closed = closed_fits()
    rows, ratios = [], {k: [] for k in KEYS}
    for s in el.SUBJECTS:
        sigs, fs = el.read_edf(el.CACHE / f"S{s:03d}R01.edf")
        x = sigs["Oz" if "Oz" in sigs else "O1"]
        f, p = welch(x, fs=fs, window="hann", nperseg=int(4 * fs), noverlap=int(2 * fs))
        band = (f >= 1) & (f <= 40)
        par, r2 = ct.fit(f[band], p[band])
        o = dict(zip(KEYS, [*par[:6], par[5] * par[6], par[7]]))
        c = closed[s]
        g_open, g_closed = o["gese"] + abs(o["gesre"]), c["gese"] + abs(c["gesre"])
        for k in KEYS:
            if abs(c[k]) >= 1e-3:
                ratios[k].append(o[k] / c[k])
        rows.append((s, round(1000 * r2), round(1000 * g_open), round(1000 * g_closed)))
        print(f"S{s:03d}: R2 {r2:.3f} loop gain open {g_open:.2f} closed {g_closed:.2f}", flush=True)
    setting = {k: float(np.median(v)) if v else 1.0 for k, v in ratios.items()}
    print("eyes-open setting (median ratios):", {k: round(v, 3) for k, v in setting.items()}, flush=True)
    base = sf.median_params()
    opened = {k: base[k] * setting[k] for k in KEYS}
    skip = int(5 * sf.FS)
    ec = sf.simulate(base, 5 + 60, seed=0)
    eo = sf.simulate(opened, 5 + 60, seed=1)
    stable = eo is not None and ec is not None
    ratio = 999999.0
    if stable:
        fc, pc = welch(ec[skip:], fs=sf.FS, window="hann", nperseg=int(4 * sf.FS), noverlap=int(2 * sf.FS))
        f0, _ = ct.measured(fc, pc)
        fo, po = welch(eo[skip:], fs=sf.FS, window="hann", nperseg=int(4 * sf.FS), noverlap=int(2 * sf.FS))
        sel = (fc >= f0 - 1) & (fc <= f0 + 1)
        ratio = float(po[sel].sum() / pc[sel].sum())
    print(f"W4': eyes-open power over closed {ratio:.3f} (stable {stable})", flush=True)
    body = ",\n".join(f"   ⟨{s}, {r2}, {go}, {gc}⟩" for s, r2, go, gc in rows)
    sett = ", ".join(str(round(1000 * setting[k])) for k in KEYS)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The eyes open, from the data (ISS-180), written by books/T-Theory/neuroscience/eeg_open_fit.py on {datetime.date.today()}

The loop model fitted to the thirty subjects' eyes-open minute at Oz (PhysioNet EEGMMIDB run 1). Per subject: its
number, the fit's R^2, the loop gain G_ese + |G_esre| with the eyes open and closed (thousandths). The eyes-open
setting: the median ratio, open over closed, of G_ee, G_ei, G_ese, G_esre, G_srs, alpha, beta, t0 (thousandths; 1000
where no subject's closed value was away from zero). W4': the flat sheet with that setting, its alpha power over the
closed sheet's (thousandths). Registered before any code was written (ISSUES.md, ISS-180, commit bd79a6e1); judged in
`OpenFitJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.OpenFit

/-- One subject's eyes-open fit. -/
structure Fit where
  id : Nat
  r2 : Int
  gainOpen : Int
  gainClosed : Int
  deriving Repr, Inhabited

def fits : List Fit :=
  [{body.lstrip()}]

/-- The eyes-open setting: G_ee, G_ei, G_ese, G_esre, G_srs, alpha, beta, t0 (thousandths). -/
def setting : List Int := [{sett}]

/-- The sheet stayed stable with the setting. -/
def stable : Bool := {str(stable).lower()}

/-- W4': the eyes-open sheet's alpha power over the closed sheet's (thousandths). -/
def openRatio : Nat := {round(1000 * ratio)}

end TTLib.Books.Neuroscience.OpenFit
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
