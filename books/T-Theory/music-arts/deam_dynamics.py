"""BRECVEMA as dynamics (ISS-176, Music and Arts; registered in commit 9fa2c23b before the data were downloaded).

DEAM (Aljanaki, Yang and Soleymani; Zenodo 11400122, CC BY 4.0): the dynamic annotations averaged per song, arousal
and valence at 2 Hz. Per song with at least 30 samples, each series demeaned: tau, the first lag (samples) at which its
autocorrelation falls below 1/e (the series' length if never); and the lag in -20..20 samples at which the
cross-correlation of the first differences of arousal and valence is largest (positive: arousal leads).

Writes TTLib/Books/MusicArts/Deam.lean (judged in DeamJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import csv
import datetime
import math
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "MusicArts" / "Deam.lean"


def series(name):
    path = next((U / "bld" / "data" / "deam").rglob(f"annotations averaged per song/dynamic (per second annotations)/{name}.csv"))
    out = {}
    with open(path, encoding="utf-8") as f:
        for row in csv.reader(f):
            if row[0] == "song_id":
                continue
            vals = [float(v) for v in row[1:] if v.strip() not in ("", "nan", "NaN")]
            out[int(row[0])] = np.array(vals)
    return out


def tau(x):
    x = x - x.mean()
    v = float(x @ x)
    if v == 0:
        return len(x)
    for k in range(1, len(x)):
        if float(x[:-k] @ x[k:]) / v < 1 / math.e:
            return k
    return len(x)


def lead(a, v):
    da, dv = np.diff(a), np.diff(v)
    best, arg = -np.inf, 0
    for k in range(-20, 21):
        # positive k: arousal at t predicts valence at t + k
        x, y = (da[:len(da) - k], dv[k:]) if k >= 0 else (da[-k:], dv[:len(dv) + k])
        if len(x) < 10 or x.std() == 0 or y.std() == 0:
            continue
        c = float(np.corrcoef(x, y)[0, 1])
        if c > best:
            best, arg = c, k
    return arg


def main():
    A, V = series("arousal"), series("valence")
    rows = []
    for sid in sorted(A):
        if sid not in V:
            continue
        a, v = A[sid], V[sid]
        n = min(len(a), len(v))
        if n < 30:
            continue
        a, v = a[:n], v[:n]
        rows.append((sid, tau(a), tau(v), lead(a, v)))
    ta = np.array([r[1] for r in rows]); tv = np.array([r[2] for r in rows]); lg = np.array([r[3] for r in rows])
    print(f"{len(rows)} songs; arousal tau median {np.median(ta)}, valence {np.median(tv)}; arousal faster in "
          f"{int((ta < tv).sum())}, slower in {int((ta > tv).sum())}; lead median {np.median(lg)} "
          f"(positive {int((lg > 0).sum())}, negative {int((lg < 0).sum())}, zero {int((lg == 0).sum())})")
    body = ",\n   ".join(f"⟨{s}, {a}, {b}, {l + 20}⟩" for s, a, b, l in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Music and Arts: BRECVEMA as dynamics, the record (ISS-176), written by books/T-Theory/music-arts/deam_dynamics.py on {datetime.date.today()}

DEAM's dynamic annotations averaged per song (Zenodo 11400122, CC BY 4.0), {len(rows)} songs of at least 30 samples at 2
Hz: per song, arousal's and valence's decorrelation times (samples) and the lag of the largest cross-correlation of their
first differences, plus 20 (so 20 is no lag, above 20 arousal leads). Registered before the data were downloaded
(ISSUES.md, ISS-176, commit 9fa2c23b); judged in `DeamJudge`. Generated: do not edit.
-/

namespace TTLib.Books.MusicArts.Deam

structure Song where
  id : Nat
  tauArousal : Nat
  tauValence : Nat
  lagPlus20 : Nat
  deriving Repr, Inhabited

set_option maxRecDepth 100000 in
def songs : List Song :=
  [{body}]

end TTLib.Books.MusicArts.Deam
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
