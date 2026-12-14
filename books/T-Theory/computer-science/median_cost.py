"""Kernel-reducible statistics: the median by sorting against the median by counting (ISS-176, Computer Science;
registered in commit 3398c0c1 before any code).

Lists of n values in 0..40 (numpy seed 7), n in {200, 400, 800, 1600}. Each list is decided in its own Lean file:
(a) the middle element (index n/2) of Mathlib's List.insertionSort, (b) DeamJudge's counting kth (the least v in 0..40
with more than n/2 values <= v), each a `decide +kernel` that it equals the value numpy finds (sorted[n // 2]). The
cost is Lean's profiler's cumulative "type checking" time (best of 2), as in decide_cost.py --profile. Writes
TTLib/Books/ComputerScience/MedianCost.lean (judged in MedianCostJudge.lean). Measures; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import decide_cost as dc  # noqa: E402

OUT = dc.U / "TTLib" / "Books" / "ComputerScience" / "MedianCost.lean"
SIZES = [200, 400, 800, 1600]
HEAD = "import Mathlib.Data.List.Sort\n\n"


def data(n):
    xs = np.random.default_rng(7).integers(0, 41, size=n).tolist()
    return xs, int(sorted(xs)[n // 2])


def sort_file(n):
    xs, v = data(n)
    return HEAD + f"def xs : List Nat := {xs}\n\ntheorem t : (xs.insertionSort (· ≤ ·)).getD {n // 2} 0 = {v} := by decide +kernel\n"


def count_file(n):
    xs, v = data(n)
    return HEAD + (f"def xs : List Nat := {xs}\n\n"
                   "def kth (l : List Nat) (k : Nat) : Nat :=\n"
                   "  ((List.range 41).find? fun v => decide (k < (l.filter (· ≤ v)).length)).getD 0\n\n"
                   f"theorem t : kth xs {n // 2} = {v} := by decide +kernel\n")


def main():
    dc.WORK.mkdir(parents=True, exist_ok=True)
    rows = [(n, round(1000 * dc.profiled(f"msort_{n}", sort_file(n))), round(1000 * dc.profiled(f"mcount_{n}", count_file(n))))
            for n in SIZES]

    def slope(col):
        if any(r[col] <= 0 for r in rows):
            return "none"
        xs = [math.log(r[0]) for r in rows]
        ys = [math.log(r[col]) for r in rows]
        mx, my = sum(xs) / len(xs), sum(ys) / len(ys)
        return f"some {round(1000 * sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs))}"
    ss, sc = slope(1), slope(2)
    print("slopes (x1000):", ss, sc, flush=True)
    body = ",\n   ".join(f"⟨{n}, {a}, {b}⟩" for n, a, b in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the median by sorting against the median by counting, the record (ISS-176), written by
books/T-Theory/computer-science/median_cost.py on {datetime.date.today()}

Per n: Lean's profiler's type-checking time (ms, best of 2) for deciding the median by Mathlib's List.insertionSort
and by counting; the slopes of log time on log n (thousandths). Each decision also checks the median against numpy's.
Registered in commit 3398c0c1; judged in `MedianCostJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.MedianCost

def sizes : List (Nat × Int × Int) :=
  [{body}]

def slopeSort : Option Int := {ss}
def slopeCount : Option Int := {sc}

end TTLib.Books.ComputerScience.MedianCost
""", encoding="utf-8", newline="\n")
    print("wrote", OUT, flush=True)


if __name__ == "__main__":
    main()
