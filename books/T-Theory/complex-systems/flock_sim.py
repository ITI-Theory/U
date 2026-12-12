"""A flock without a brain: the dictator, the kernel and the zero centre (ISS-176, Complex Systems; registered in commit
e5d4d376 before any code was written).

N = 400 agents in the plane, uniform in a disc of radius 10, speed 0.1 per step, headings 0 plus Gaussian noise
(sd 0.05) at the start. Each step an agent's heading is set from a weighted mean of headings (informed agents add 0.5
times the target vector, pi/2, before normalising), turned by Gaussian noise (sd 0.1), and the agent moves.
Protocols: C, the centre (every other agent takes the one informed leader's heading); D, the one-step kernel (the swarm
paper's protocol: R = (I - 0.9 A0)^-1 from the starting 7-nearest-neighbour graph, row-normalised, fixed); Z, the zero
centre (itself and its 7 nearest neighbours, recounted every step). D and Z have the same 20 informed agents.
Conditions: intact; lost (40 agents removed before the turn); stubborn (40 uninformed agents held at heading 0, seen).
Seeds 0-49. A run's turn time is the first step at which the active agents' mean heading, projected on the target,
reaches 0.8, within 500 steps; 0 if it never does.

Writes TTLib/Books/ComplexSystems/Flock.lean (judged in FlockJudge.lean). Moves data; decides nothing: the counts and
medians are Lean's.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComplexSystems" / "Flock.lean"

N, RADIUS, SPEED, SD0, SD = 400, 10.0, 0.1, 0.05, 0.1
TARGET = np.pi / 2
BIAS, K, ALPHA = 0.5, 7, 0.9
INFORMED, LOST, STUBBORN = 20, 40, 40
SEEDS, STEPS, THRESHOLD = 50, 500, 0.8
PROTOCOLS, CONDITIONS = ("C", "D", "Z"), ("intact", "lost", "stubborn")
TV = np.array([np.cos(TARGET), np.sin(TARGET)])


def knn_graph(pos):
    """Row-normalised graph of each agent's K nearest neighbours and itself."""
    d = ((pos[:, None, :] - pos[None, :, :]) ** 2).sum(-1)
    idx = np.argpartition(d, K, axis=1)[:, :K + 1]
    a = np.zeros((len(pos), len(pos)))
    np.put_along_axis(a, idx, 1.0, axis=1)
    return a / a.sum(axis=1, keepdims=True)


def setup(seed, stubborn_n=STUBBORN):
    rng = np.random.default_rng(seed)
    r = RADIUS * np.sqrt(rng.random(N))
    phi = 2 * np.pi * rng.random(N)
    pos = np.c_[r * np.cos(phi), r * np.sin(phi)]
    theta = rng.normal(0.0, SD0, N)
    informed = rng.choice(N, INFORMED, replace=False)
    leader = informed[0]
    lost = rng.choice(N, LOST, replace=False)
    stubborn = rng.choice(np.setdiff1d(np.arange(N), informed), stubborn_n, replace=False)
    return pos, theta, informed, leader, lost, stubborn


def run(seed, protocol, condition, stubborn_n=STUBBORN):
    pos, theta, informed, leader, lost, stubborn = setup(seed, stubborn_n)
    noise = np.random.default_rng([seed, 1]).normal(0.0, SD, (STEPS, N))
    present = np.ones(N, bool)
    held = np.zeros(N, bool)
    if condition == "lost":
        present[lost] = False
    if condition == "stubborn":
        held[stubborn] = True
        theta[held] = 0.0
    active = present & ~held
    bias = np.zeros(N, bool)
    if protocol == "C":
        bias[leader] = True
    else:
        bias[informed] = True
    bias &= present
    if protocol == "D":
        r = np.linalg.inv(np.eye(N) - ALPHA * knn_graph(pos))
        r = r[np.ix_(present, present)]
        kernel = r / r.sum(axis=1, keepdims=True)
    ids = np.flatnonzero(present)
    leader_here = present[leader]
    for t in range(1, STEPS + 1):
        u = np.c_[np.cos(theta[ids]), np.sin(theta[ids])]
        if protocol == "Z":
            m = knn_graph(pos[ids]) @ u
        elif protocol == "D":
            m = kernel @ u
        else:
            m = np.repeat(u[ids == leader], len(ids), axis=0) if leader_here else u.copy()
        m = m + BIAS * bias[ids][:, None] * TV
        new = np.arctan2(m[:, 1], m[:, 0]) + noise[t - 1, ids]
        theta[ids] = np.where(held[ids], 0.0, new)
        pos[ids] += SPEED * np.c_[np.cos(theta[ids]), np.sin(theta[ids])]
        if np.sin(theta[active]).mean() >= THRESHOLD:
            return t
    return 0


def main():
    record = {}
    for protocol in PROTOCOLS:
        for condition in CONDITIONS:
            times = [run(s, protocol, condition) for s in range(SEEDS)]
            record[(protocol, condition)] = times
            ok = [x for x in times if x]
            med = float(np.median(ok)) if ok else float("nan")
            print(f"{protocol} {condition:8s} success {len(ok):2d}/{SEEDS} median {med}", flush=True)

    leader_lost = [bool(np.isin(setup(s)[3], setup(s)[4])) for s in range(SEEDS)]
    runs = ",\n".join(
        f'   ⟨"{p}", "{c}", {record[(p, c)]}⟩' for p in PROTOCOLS for c in CONDITIONS)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the flock's record (ISS-176), written by books/T-Theory/complex-systems/flock_sim.py on {datetime.date.today()}

{N} agents, three protocols (C the centre, D the one-step kernel, Z the zero centre), three conditions (intact, lost,
stubborn), seeds 0-{SEEDS - 1}. Registered before any code was written (ISSUES.md, ISS-176, commit e5d4d376); judged in
`FlockJudge`. Each seed's turn time: the first step at which the active agents' mean heading, projected on the target,
reaches {THRESHOLD}, within {STEPS} steps; 0 if it never does. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Flock

/-- One protocol in one condition: its turn time for each seed, 0 for a failed run. -/
structure Run where
  protocol : String
  condition : String
  times : List Nat
  deriving Repr, Inhabited

def runs : List Run :=
  [{runs.lstrip()}]

/-- For each seed, whether the centre's leader is among the lost. -/
def leaderLost : List Bool := {str(leader_lost).replace("True", "true").replace("False", "false")}

end TTLib.Books.ComplexSystems.Flock
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
