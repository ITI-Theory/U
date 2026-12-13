"""Information and complexity (ISS-176, Computer Science; registered in commit 85870b06 before any code).

Lempel and Ziv's 1976 complexity (Kaspar and Schuster's algorithm), normalised c log2(n) / n, of a minute's signal
binarised at its median. Data: PhysioNet EEGMMIDB S001-S030 (eeg_linewidth.py's cache and channel), run 1 (eyes open)
and run 2 (eyes closed), the first 60 s, the mean removed, at 160 Hz. Model: the flat sheet (sheet_flat.py, the median
of the thirty fits), 65 s with the first 5 dropped, eyes closed (seed 0) and with OpenFit's eyes-open setting (seed 1),
resampled to 160 Hz.

Writes TTLib/Books/ComputerScience/Lz.lean (judged in LzJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import re
import sys
from pathlib import Path

import numpy as np
from scipy.signal import resample_poly

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "neuroscience"))
import eeg_linewidth as el  # noqa: E402
import sheet_flat as sf  # noqa: E402

U = HERE.parents[2]
OUT = U / "TTLib" / "Books" / "ComputerScience" / "Lz.lean"
SECONDS = 60


def lz76(s):
    """Lempel-Ziv 1976 complexity of a binary sequence (Kaspar and Schuster 1987)."""
    n = len(s)
    i, k, l, c, kmax = 0, 1, 1, 1, 1
    while True:
        if s[i + k - 1] == s[l + k - 1]:
            k += 1
            if l + k > n:
                c += 1
                break
        else:
            kmax = max(kmax, k)
            i += 1
            if i == l:
                c += 1
                l += kmax
                if l + 1 > n:
                    break
                i, k, kmax = 0, 1, 1
            else:
                k = 1
    return c


def complexity(x):
    x = np.asarray(x, float)
    x = x - x.mean()
    b = (x > np.median(x)).astype(np.int8).tolist()
    n = len(b)
    return lz76(b) * math.log2(n) / n


def minute(path):
    sigs, fs = el.read_edf(path)
    ch = "Oz" if "Oz" in sigs else "O1"
    return np.asarray(sigs[ch], float)[:int(round(SECONDS * fs))], fs


def main():
    rows = []
    for s in el.SUBJECTS:
        try:
            xo, fo = minute(el.CACHE / f"S{s:03d}R01.edf")
            xc, fc = minute(el.CACHE / f"S{s:03d}R02.edf")
        except Exception as e:  # a subject that does not load is left out, as in the alpha chapter
            print(f"S{s:03d}: not loaded ({e})")
            continue
        lo, lc = complexity(xo), complexity(xc)
        print(f"S{s:03d} ({fo:g} Hz): open {lo:.3f} closed {lc:.3f}", flush=True)
        rows.append((s, round(1000 * lo), round(1000 * lc)))
    p = sf.median_params()
    txt = (U / "TTLib" / "Books" / "Neuroscience" / "OpenFit.lean").read_text(encoding="utf-8")
    setting = [int(v) / 1000 for v in re.search(r"def setting : List Int := \[([^\]]+)\]", txt).group(1).split(",")]
    keys = ["gee", "gei", "gese", "gesre", "gsrs", "alpha", "beta", "t0"]
    model = []
    for name, params, seed in (("closed", p, 0), ("open", {k: p[k] * v for k, v in zip(keys, setting)}, 1)):
        eeg = sf.simulate(params, 5 + SECONDS, seed=seed)
        x = resample_poly(eeg[int(5 * sf.FS):], 8, 25)[:SECONDS * 160]
        model.append(round(1000 * complexity(x)))
        print(f"model {name}: {model[-1] / 1000:.3f}", flush=True)
    body = ",\n   ".join(f"⟨{s}, {o}, {c}⟩" for s, o, c in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: information and complexity, the record (ISS-176), written by books/T-Theory/computer-science/lz_eeg.py on {datetime.date.today()}

Lempel-Ziv 1976 complexity (normalised, thousandths) of a minute at Oz, binarised at its median: the subjects of
PhysioNet EEGMMIDB that load, eyes open (run 1) and closed (run 2); the flat sheet's EEG, closed and with OpenFit's
eyes-open setting, resampled to 160 Hz. Registered before any code (ISSUES.md, ISS-176, commit 85870b06); judged in
`LzJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.Lz

structure Subject where
  id : Nat
  openLz : Nat
  closedLz : Nat
  deriving Repr, Inhabited

def subjects : List Subject :=
  [{body}]

def modelClosed : Nat := {model[0]}
def modelOpen : Nat := {model[1]}

end TTLib.Books.ComputerScience.Lz
""", encoding="utf-8", newline="\n")
    print("wrote", OUT, len(rows), "subjects")


def fetch(s, run):
    import urllib.request
    path = el.CACHE / f"S{s:03d}R{run:02d}.edf"
    if not path.exists():
        el.CACHE.mkdir(parents=True, exist_ok=True)
        urllib.request.urlretrieve(f"https://physionet-open.s3.amazonaws.com/eegmmidb/1.0.0/S{s:03d}/S{s:03d}R{run:02d}.edf", path)
    return path


def main_new():
    """The filtered measure on unseen subjects (registered in commit 04b3e072): S031-S060, raw and 1-40 Hz."""
    from scipy.signal import butter, sosfiltfilt
    rows = []
    for s in range(31, 61):
        try:
            xo, fo = minute(fetch(s, 1))
            xc, fc = minute(fetch(s, 2))
        except Exception as e:
            print(f"S{s:03d}: not loaded ({e})")
            continue
        sos = butter(4, [1, 40], btype="band", fs=fo, output="sos")
        r = [complexity(xo), complexity(xc), complexity(sosfiltfilt(sos, xo)), complexity(sosfiltfilt(sos, xc))]
        print(f"S{s:03d}: raw open {r[0]:.3f} closed {r[1]:.3f}; 1-40 Hz open {r[2]:.3f} closed {r[3]:.3f}", flush=True)
        rows.append((s, *[round(1000 * v) for v in r]))
    out = U / "TTLib" / "Books" / "ComputerScience" / "LzNew.lean"
    body = ",\n   ".join(f"⟨{s}, {a}, {b}, {c}, {d}⟩" for s, a, b, c, d in rows)
    out.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: information and complexity on unseen subjects, the record (ISS-176), written by books/T-Theory/computer-science/lz_eeg.py on {datetime.date.today()}

PhysioNet EEGMMIDB S031-S060 (those that load), a minute at Oz, eyes open (run 1) and closed (run 2); Lempel-Ziv 1976
complexity (normalised, thousandths), raw and band-passed 1-40 Hz. Registered before these subjects were read
(ISSUES.md, ISS-176, commit 04b3e072); judged in `LzNewJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.LzNew

structure Subject where
  id : Nat
  openRaw : Nat
  closedRaw : Nat
  openBand : Nat
  closedBand : Nat
  deriving Repr, Inhabited

def subjects : List Subject :=
  [{body}]

end TTLib.Books.ComputerScience.LzNew
""", encoding="utf-8", newline="\n")
    print("wrote", out, len(rows), "subjects")


if __name__ == "__main__":
    main_new() if len(sys.argv) > 1 and sys.argv[1] == "new" else main()
