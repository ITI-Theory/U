"""The stubbornness ladder (ISS-176, Complex Systems; registered in commit 2edea22d before it was run).

The flock of flock_sim.py (its parameters and success rule unchanged), protocols D (the one-step kernel) and Z (the zero
centre), 20 informed, the stubborn share 0-10% of 400, seeds 0-19 per share. Each seed's turn time, 0 if the flock never
turns within 500 steps.

Writes TTLib/Books/ComplexSystems/Ladder.lean (judged in LadderJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import flock_sim as f

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComplexSystems" / "Ladder.lean"
SHARES = [0, 4, 8, 12, 16, 20, 24, 32, 40]
SEEDS = 20


def main():
    rows = []
    for p in ("D", "Z"):
        for k in SHARES:
            times = [f.run(s, p, "stubborn", k) for s in range(SEEDS)]
            rows.append((p, k, times))
            print(p, k, sum(1 for x in times if x), "/", SEEDS, flush=True)
    body = ",\n".join(f'   ⟨"{p}", {k}, {times}⟩' for p, k, times in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the stubbornness ladder's record (ISS-176), written by books/T-Theory/complex-systems/flock_ladder.py on {datetime.date.today()}

The flock of `Flock` (400 agents, 20 informed), protocols D and Z, the stubborn 0-40 agents, seeds 0-{SEEDS - 1}.
Registered before it was run (ISSUES.md, ISS-176, commit 2edea22d); judged in `LadderJudge`. Each seed's turn time, 0
for a flock that never turns. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Ladder

/-- One protocol with a number of stubborn agents: its turn time for each seed, 0 for a failed run. -/
structure Rung where
  protocol : String
  stubborn : Nat
  times : List Nat
  deriving Repr, Inhabited

def rungs : List Rung :=
  [{body.lstrip()}]

end TTLib.Books.ComplexSystems.Ladder
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
