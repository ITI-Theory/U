"""Restoring order (ISS-176, Complex Systems; registered in commit d1810437 before it was run).

flock_break.py's flock and measure exactly, from disorder: committed members (held at heading 0) c = 0, 2, ..., 30%,
disruptors d = 0 and 10%, seeds 0-19 a cell.

Writes TTLib/Books/ComplexSystems/Restore.lean (judged in RestoreJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import flock_break as fb  # noqa: E402

OUT = fb.U / "TTLib" / "Books" / "ComplexSystems" / "Restore.lean"


def main():
    rows = {}
    for d in (0, 10):
        rows[d] = []
        for c in fb.GRID:
            ps = [fb.run(s, d, c, False) for s in range(fb.SEEDS)]
            print(f"d {d}% c {c}%: median P {np.median(ps) / 1000:.3f}", flush=True)
            rows[d].append((c, ps))
    fmt = lambda rs: ",\n   ".join(f"⟨{c}, {ps}⟩" for c, ps in rs)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.ComplexSystems.Break

/-!
# Complex Systems: restoring order, the record (ISS-176), written by books/T-Theory/complex-systems/flock_restore.py on {datetime.date.today()}

flock_break.py's flock from disorder, committed members c per cent (held at heading 0), disruptors 0 and 10%; each
cell its seeds' order P (thousandths). Registered before it was run (ISSUES.md, ISS-176, commit d1810437); judged in
`RestoreJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Restore

open Break

/-- No disruptors. -/
def clean : List Cell :=
  [{fmt(rows[0])}]

/-- Disruptors 10%. -/
def disrupted : List Cell :=
  [{fmt(rows[10])}]

end TTLib.Books.ComplexSystems.Restore
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
