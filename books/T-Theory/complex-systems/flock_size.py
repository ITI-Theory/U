"""The stubbornness ladder by size (ISS-176, Complex Systems; registered in commit 07bce1e0 before it was run).

The flock of flock_sim.py (its rules and success rule unchanged), the density kept: N = 100, 400, 1600 in discs of
radius 5, 10, 20, 5% informed, the stubborn share 0-3% of N, protocols D and Z, seeds 0-19 per cell. Each seed's turn
time, 0 if the flock never turns within 500 steps.

Writes TTLib/Books/ComplexSystems/Size.lean (judged in SizeJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import flock_sim as f

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComplexSystems" / "Size.lean"
SIZES = [(100, 5.0), (400, 10.0), (1600, 20.0)]
SHARES = [0, 1, 2, 3]
SEEDS = 20


def main():
    rows = []
    for n, radius in SIZES:
        f.N, f.RADIUS, f.INFORMED, f.LOST = n, radius, n // 20, n // 10
        for p in ("D", "Z"):
            for s in SHARES:
                k = n * s // 100
                times = [f.run(seed, p, "stubborn", k) for seed in range(SEEDS)]
                rows.append((n, p, s, times))
                print(n, p, f"{s}%", sum(1 for x in times if x), "/", SEEDS, flush=True)
    body = ",\n".join(f'   ⟨{n}, "{p}", {s}, {times}⟩' for n, p, s, times in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the ladder by size, its record (ISS-176), written by books/T-Theory/complex-systems/flock_size.py on {datetime.date.today()}

The flock of `Flock` at three sizes, the density kept (N = 100, 400, 1600; radius 5, 10, 20), 5% informed, the stubborn
0-3% of N, protocols D and Z, seeds 0-{SEEDS - 1}. Registered before it was run (ISSUES.md, ISS-176, commit 07bce1e0);
judged in `SizeJudge`. Each seed's turn time, 0 for a flock that never turns. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Size

/-- One cell: the flock's size, the protocol, the stubborn share in per cent, the seeds' turn times (0 a failure). -/
structure Cell where
  size : Nat
  protocol : String
  share : Nat
  times : List Nat
  deriving Repr, Inhabited

def cells : List Cell :=
  [{body.lstrip()}]

end TTLib.Books.ComplexSystems.Size
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
