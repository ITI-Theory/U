"""The propagator, not the pole (ISS-176, Complex Systems; registered in commit ad9b6799, amended in 25ca2265, before
any code).

Karrer, Newman and Zdeborova's message passing (2014) on ca-GrQc, p2p-Gnutella08 and oregon1_010331, each its largest
component loaded as pole_network.py does: u_(i<-j) = 1 - T + T prod_(k in N(j) minus i) u_(j<-k), iterated to a change
below 1e-10 (at most 20,000 sweeps); S_MP = 1 - mean_i prod_(j in N(i)) u_(i<-j). The configuration model from the degree
sequence alone: u = 1 - T + T g1(u), S_CM = 1 - g0(u). At each network's recorded T_sim and 2 T_sim, against the
recorded simulated giant shares; and S_MP at 0.9/lambda_B (the recorded 1/lambda_B).

Writes TTLib/Books/ComplexSystems/PoleMP.lean (judged in PoleMPJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
import sys
from pathlib import Path

import numpy as np

sys.argv = sys.argv[:1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import pole_network as pn  # noqa: E402

U = pn.U
OUT = U / "TTLib" / "Books" / "ComplexSystems" / "PoleMP.lean"
NETS = [("grqc", "ca-GrQc.txt.gz", "Pole"), ("gnutella", "p2p-Gnutella08.txt.gz", "PoleGnutella"),
        ("oregon", "oregon1_010331.txt.gz", "PoleOregon")]


def recorded(name):
    text = (U / "TTLib" / "Books" / "ComplexSystems" / f"{name}.lean").read_text(encoding="utf-8")
    return {k: int(v) for k, v in re.findall(r"def (\w+) : Nat := (\d+)", text)}


def edges(a):
    a = a.tocoo()
    tail, head = a.row, a.col                 # the directed edge tail -> head carries u_(head <- tail)
    order = {(int(x), int(y)): d for d, (x, y) in enumerate(zip(tail, head))}
    rev = np.array([order[(int(y), int(x))] for x, y in zip(tail, head)])
    return tail, head, rev, a.shape[0]


def mp_share(net, T):
    tail, head, rev, n = net
    logu = np.full(len(tail), np.log(1 - T))
    for _ in range(20000):
        logp = np.bincount(head, weights=logu, minlength=n)
        new = np.log(1 - T + T * np.exp(logp[tail] - logu[rev]))
        done = np.max(np.abs(np.exp(new) - np.exp(logu))) < 1e-10
        logu = new
        if done:
            break
    logp = np.bincount(head, weights=logu, minlength=n)
    return float(1 - np.mean(np.exp(logp)))


def cm_share(deg, T):
    k = deg.astype(float)
    mean = k.mean()
    u = 0.0
    for _ in range(200000):
        g1 = np.mean(k * u ** (k - 1)) / mean
        new = 1 - T + T * g1
        if abs(new - u) < 1e-12:
            u = new
            break
        u = new
    return float(1 - np.mean(u ** k))


def q(x):
    return int(round(10000 * x))


def main():
    rows = []
    for key, file, name in NETS:
        pn.DATA = U / "bld" / "complex" / file
        pn.URL = f"https://snap.stanford.edu/data/{file}"
        a = pn.load()
        deg = np.asarray(a.sum(axis=1)).ravel().astype(int)
        net = edges(a)
        r = recorded(name)
        t1, t2, lb = r["tSim"] / 10000, 2 * r["tSim"] / 10000, r["invLambdaB"] / 10000
        mp1, mp2, below = mp_share(net, t1), mp_share(net, t2), mp_share(net, 0.9 * lb)
        cm1, cm2 = cm_share(deg, t1), cm_share(deg, t2)
        print(f"{key}: T_sim {t1}: sim {r['giantAt'] / 1e4:.4f} MP {mp1:.4f} CM {cm1:.4f}; 2 T_sim {t2}: sim "
              f"{r['giantAtTwice'] / 1e4:.4f} MP {mp2:.4f} CM {cm2:.4f}; MP at 0.9/lambda_B {below:.6f}", flush=True)
        rows.append((key, r["giantAt"], q(mp1), q(cm1), r["giantAtTwice"], q(mp2), q(cm2), int(round(1e6 * below))))
    body = ",\n   ".join(f'⟨"{k}", {a}, {b}, {c}, {d}, {e}, {f}, {g}⟩' for k, a, b, c, d, e, f, g in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the propagator, not the pole, its record (ISS-176), written by books/T-Theory/complex-systems/pole_mp.py on {datetime.date.today()}

Karrer, Newman and Zdeborova's message passing and the configuration model's share, at each network's recorded T_sim
and 2 T_sim, beside the simulated giant shares recorded by pole_network.py; and message passing at 0.9/lambda_B.
Registered before any code (ISSUES.md, ISS-176, commits ad9b6799 and 25ca2265); judged in `PoleMPJudge`. Shares in
ten-thousandths; the share below the pole in millionths. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.PoleMP

structure Net where
  name : String
  simAt : Nat
  mpAt : Nat
  cmAt : Nat
  simTwice : Nat
  mpTwice : Nat
  cmTwice : Nat
  mpBelow : Nat
  deriving Repr, Inhabited

def nets : List Net :=
  [{body}]

end TTLib.Books.ComplexSystems.PoleMP
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
