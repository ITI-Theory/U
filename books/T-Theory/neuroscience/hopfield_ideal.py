"""The working model's step 3h (I): the ideal Hopfield network on the sheet's parcels (ISS-180).

A discrete Hopfield network on the 64 parcels, Hebb's W as sheet_memory.hebb (normalised by the parcels, diagonal 0),
the same patterns and cue plans as W6 (M = 6, seed 101) and W7's cold run (M = 9, seed 202); zero temperature, units
updated one at a time in fixed order, sweeps until none changes (at most 100); recalled if the overlap with the cued
pattern is at least 0.9. Writes TTLib/Books/Neuroscience/IdealRun.lean; judged in MemoryFJudge.lean.
"""
import datetime
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "Neuroscience" / "IdealRun.lean"
NP = 64


def trials(M, n, seed):
    r = np.random.default_rng(seed)
    pats = r.choice([-1.0, 1.0], size=(M, NP))
    W = pats.T @ pats / NP
    np.fill_diagonal(W, 0)
    plan = [(r.integers(M), r.random(NP) < 0.3, int(r.integers(1 << 30))) for _ in range(n)]
    hits, sweeps = 0, 0
    for mu, flip, _ in plan:
        s = np.where(flip, -pats[mu], pats[mu])
        for k in range(100):
            changed = False
            for i in range(NP):
                h = W[i] @ s
                new = s[i] if h == 0 else np.sign(h)
                if new != s[i]:
                    s[i], changed = new, True
            if not changed:
                break
        sweeps = max(sweeps, k + 1)
        hits += float(np.mean(pats[mu] * s)) >= 0.9
    return int(hits), sweeps


def main():
    six, s6 = trials(6, 100, 101)
    nine, s9 = trials(9, 100, 202)
    print(f"ideal: M = 6 recalled {six}/100 (sweeps <= {s6}); M = 9 {nine}/100 (sweeps <= {s9})")
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The working model, step 3h (I): the ideal Hopfield network on the sheet's parcels (ISS-180), written by books/T-Theory/neuroscience/hopfield_ideal.py on {datetime.date.today()}

A discrete Hopfield network on the 64 parcels, Hebb's W, the same patterns and cue plans as W6 (M = 6, seed 101) and
W7's cold run (M = 9, seed 202); zero temperature, units updated one at a time in fixed order until none changes (the
longest took {max(s6, s9)} sweeps); recalled if the overlap is at least 0.9. Registered (ISSUES.md, ISS-180, commit
12e847f7, after step 3g and because of it); judged in `MemoryFJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.IdealRun

/-- Recall of 100 cues (30% of signs flipped), six patterns. -/
def recallSix : Nat := {six}

/-- The same with nine patterns. -/
def recallNine : Nat := {nine}

end TTLib.Books.Neuroscience.IdealRun
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
