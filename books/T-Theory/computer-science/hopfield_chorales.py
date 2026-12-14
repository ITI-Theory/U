"""Hopfield memory with real patterns: Bach's chorale contours (ISS-176, Computer Science; registered in commit 8b74c617
before any code).

Bach's chorales from music21's corpus (public domain): the soprano's melodic contour over its first 49 notes (48 steps:
+1 up or same, -1 down), every chorale with at least 49 soprano notes. Hebb's W = sum of outer products / N, zero
diagonal; a stored pattern is stable if sign(W x) = x (sign(0) = +1). Capacity: the largest M in 1..30 at which, over 20
draws of M patterns (numpy seed 11), at least 90% of the stored patterns are stable on average. Baseline: random
unbiased patterns, N = 48. Centred: Hebb's rule on the patterns minus each bit's corpus mean, stability judged on the
raw pattern. Writes TTLib/Books/ComputerScience/HopfieldChorales.lean (judged in HopfieldChoralesJudge.lean). Simulates;
decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np
from music21 import corpus

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComputerScience" / "HopfieldChorales.lean"
N = 48


def contours():
    pats = []
    for score in corpus.chorales.Iterator():
        try:
            notes = [n for n in score.parts[0].flatten().notes if n.isNote]
        except (IndexError, AttributeError):
            continue
        if len(notes) < N + 1:
            continue
        p = [n.pitch.midi for n in notes[:N + 1]]
        pats.append([1.0 if b >= a else -1.0 for a, b in zip(p, p[1:])])
    return np.array(pats)


def stable_frac(X, centre=None, centred_input=False):
    Y = X if centre is None else X - centre
    W = Y.T @ Y / N
    np.fill_diagonal(W, 0.0)
    h = (Y if centred_input else X) @ W.T
    s = np.where(h >= 0, 1.0, -1.0)
    return float(np.mean(np.all(s == X, axis=1)))


def capacity(pool, rng, centre=None, random=False, centred_input=False):
    best = 0
    for M in range(1, 31):
        fr = []
        for _ in range(20):
            X = rng.choice([-1.0, 1.0], size=(M, N)) if random else pool[rng.choice(len(pool), size=M, replace=False)]
            fr.append(stable_frac(X, centre, centred_input))
        if np.mean(fr) >= 0.9:
            best = M
    return best


def main():
    pool = contours()
    m = pool.mean(axis=0)
    print(f"chorales with >= {N + 1} soprano notes: {len(pool)}; mean bit {m.mean():+.3f} (range {m.min():+.2f}..{m.max():+.2f})")
    cr = capacity(pool, np.random.default_rng(11), random=True)
    cc = capacity(pool, np.random.default_rng(11))
    cz = capacity(pool, np.random.default_rng(11), centre=m)
    ci = capacity(pool, np.random.default_rng(11), centre=m, centred_input=True)
    print(f"capacity: random {cr}, chorales {cc}, chorales centred {cz}, centred learning and input {ci}")
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: Hopfield memory with Bach's chorale contours, the record (ISS-176), written by
books/T-Theory/computer-science/hopfield_chorales.py on {datetime.date.today()}

N = {N} contour bits; {len(pool)} chorales. Capacity (the largest M in 1..30 with at least 90% of stored patterns stable,
over 20 draws): random patterns, chorale contours, chorale contours with Hebb's rule centred. Registered in commit
8b74c617; judged in `HopfieldChoralesJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.HopfieldChorales

def chorales : Nat := {len(pool)}
def capRandom : Nat := {cr}
def capChorales : Nat := {cc}
def capCentred : Nat := {cz}
/-- H3 (registered in commit 6417d399): centred learning and centred input. -/
def capCentredInput : Nat := {ci}

end TTLib.Books.ComputerScience.HopfieldChorales
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
