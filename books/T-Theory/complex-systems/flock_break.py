"""Breaking and restoring order (ISS-176, Complex Systems; registered in commit b4ab3daa before any code).

flock_sim.py's flock (400 agents, disc radius 10, speed 0.1, noise sd 0.1), the zero centre's rule (itself and its 7
nearest, recounted every step), no informed agents. Disruptors (a share d) take a fresh uniform heading every step;
committed agents (a share c) are held at heading 0; both are seen. Order P: the length of the ordinary agents' mean unit
heading, averaged over steps 901-1000. Seeds 0-19 per cell. Break: from aligned, d = 0, 2, ..., 30%. Restore: from
disorder, d = d_b, c = 0, 2, ..., 30%. Hysteresis: from disorder, the d grid, no committed.

Writes TTLib/Books/ComplexSystems/Break.lean (judged in BreakJudge.lean). Moves data; decides nothing: the medians and
thresholds are Lean's.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np
from scipy.spatial import cKDTree

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComplexSystems" / "Break.lean"
N, RADIUS, SPEED, SD0, SD, K = 400, 10.0, 0.1, 0.05, 0.1, 7
STEPS, WINDOW, SEEDS = 1000, 100, 20
GRID = list(range(0, 31, 2))


def neighbours(pos):
    """Each agent and its K nearest."""
    return cKDTree(pos).query(pos, k=K + 1)[1]


def run(seed, d_pct, c_pct, aligned):
    rng = np.random.default_rng([seed, d_pct, c_pct, int(aligned)])
    r = RADIUS * np.sqrt(rng.random(N))
    phi = 2 * np.pi * rng.random(N)
    pos = np.c_[r * np.cos(phi), r * np.sin(phi)]
    theta = rng.normal(0.0, SD0, N) if aligned else rng.uniform(-np.pi, np.pi, N)
    order = rng.permutation(N)
    nd, nc = N * d_pct // 100, N * c_pct // 100
    dis, com = order[:nd], order[nd:nd + nc]
    ordinary = order[nd + nc:]
    theta[com] = 0.0
    ps = []
    for t in range(1, STEPS + 1):
        theta[dis] = rng.uniform(-np.pi, np.pi, nd)
        u = np.c_[np.cos(theta), np.sin(theta)]
        m = u[neighbours(pos)].sum(axis=1)
        theta = np.arctan2(m[:, 1], m[:, 0]) + rng.normal(0.0, SD, N)
        theta[com] = 0.0
        theta[dis] = rng.uniform(-np.pi, np.pi, nd)
        pos += SPEED * np.c_[np.cos(theta), np.sin(theta)]
        if t > STEPS - WINDOW:
            ps.append(np.hypot(np.cos(theta[ordinary]).mean(), np.sin(theta[ordinary]).mean()))
    return int(round(1000 * float(np.mean(ps))))


def cell(d, c, aligned):
    ps = [run(s, d, c, aligned) for s in range(SEEDS)]
    print(f"d {d}% c {c}% {'aligned' if aligned else 'disorder'}: median P {np.median(ps) / 1000:.3f}", flush=True)
    return ps


def main():
    brk = [(d, cell(d, 0, True)) for d in GRID]
    hyst = [(d, cell(d, 0, False)) for d in GRID]
    db = next((d for d, ps in brk if np.median(ps) < 500), None)
    restore = [] if db is None else [(c, cell(db, c, False)) for c in GRID if db + c <= 100]
    fmt = lambda rows: ",\n   ".join(f"⟨{x}, {ps}⟩" for x, ps in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: breaking and restoring order, the record (ISS-176), written by books/T-Theory/complex-systems/flock_break.py on {datetime.date.today()}

{N} agents, the zero centre's rule, disruptors (a fresh random heading each step) and committed agents (held at 0).
Each cell: a share in per cent and its seeds' order P (thousandths), the ordinary agents' mean heading's length over
steps {STEPS - WINDOW + 1}-{STEPS}. Registered before any code (ISSUES.md, ISS-176, commit b4ab3daa); judged in
`BreakJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Break

structure Cell where
  share : Nat
  orders : List Nat
  deriving Repr, Inhabited

/-- From aligned, disruptors d per cent. -/
def breaking : List Cell :=
  [{fmt(brk)}]

/-- From disorder, disruptors d per cent, no committed. -/
def fromDisorder : List Cell :=
  [{fmt(hyst)}]

/-- The disruptor share the script read off the breaking cells (Lean re-derives it), 0 if none broke. -/
def dB : Nat := {db if db is not None else 0}

/-- From disorder with dB disruptors, committed c per cent (empty if none broke). -/
def restoring : List Cell :=
  [{fmt(restore)}]

end TTLib.Books.ComplexSystems.Break
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
