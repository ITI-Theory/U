"""EMDR's working-memory account in the memory network (ISS-176, the Trauma volume; registered in commit b5b1f926 before
any code).

A Hopfield network as Computer Science's capacity test (N = 400, Hebb, zero diagonal): 20 background patterns at
weight 1, a trauma pattern T at weight 3, a neutral pattern Q at weight 1; units 0-99 "verbal", 100-399 not, 100-139
"orienting". An episode: a cue (the pattern with 20% of its units flipped), Glauber dynamics at temperature theta (0:
sign updates) in random asynchronous order for 10 sweeps, a load lambda L on the non-verbal units (L fresh each episode);
then reconsolidation: W <- W - rho w p p^T / N + rho w x x^T / N (rho 0.2; for a pre-verbal pattern both restricted to the
non-verbal units). Twenty episodes, then R: recall from 50 cues with 30% flipped at zero temperature, success overlap
(on the pattern's stored units) at least 0.9, in per cent; seeds 0-9.

Writes TTLib/Books/ClinicalPsychology/Emdr.lean (judged in EmdrJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ClinicalPsychology" / "Emdr.lean"
N, BG, WT, RHO, EPISODES, SWEEPS, SEEDS = 400, 20, 3.0, 0.2, 20, 10, 10
NONVERBAL = np.arange(N) >= 100
ORIENTING = np.arange(100, 140)
# the arms: (name, which pattern, lambda, theta, pre-verbal, DBR)
ARMS = [("exposure", "T", 0.0, 0.0, False, False), ("half", "T", 0.5, 0.0, False, False),
        ("load", "T", 1.0, 0.0, False, False), ("neutral", "Q", 1.0, 0.0, False, False),
        ("preverbalExposure", "T", 0.0, 0.0, True, False), ("preverbalLoad", "T", 1.0, 0.0, True, False),
        ("hotExposure", "T", 0.0, 0.3, False, False), ("hotLoad", "T", 1.0, 0.3, False, False),
        ("dbr", "T", 0.0, 0.0, False, True)]


def outer(p, mask):
    q = np.where(mask, p, 0.0)
    return np.outer(q, q) / N


def episode(W, p, lam, theta, dbr, rng):
    x = p * np.where(rng.random(N) < 0.2, -1, 1)
    L = rng.choice([-1.0, 1.0], N) * NONVERBAL
    held = rng.choice([-1.0, 1.0], len(ORIENTING))
    for sweep in range(SWEEPS):
        if dbr and sweep < 2:
            x[ORIENTING] = held
        for i in rng.permutation(N):
            if dbr and sweep < 2 and 100 <= i < 140:
                continue
            h = W[i] @ x + lam * L[i]
            if theta == 0:
                x[i] = 1.0 if h >= 0 else -1.0
            else:
                x[i] = 1.0 if rng.random() < 1 / (1 + np.exp(np.clip(-2 * h / theta, -50, 50))) else -1.0
    return x


def recall(W, p, mask, rng):
    X = np.tile(p, (50, 1)) * np.where(rng.random((50, N)) < 0.3, -1, 1)
    for _ in range(50):
        changed = False
        for i in rng.permutation(N):
            new = np.where(X @ W[i] >= 0, 1.0, -1.0)
            if np.any(new != X[:, i]):
                changed, X[:, i] = True, new
        if not changed:
            break
    ov = (X[:, mask] * p[mask]).mean(axis=1)
    return 2 * int(np.sum(ov >= 0.9))


def run(arm, seed):
    name, which, lam, theta, pre, dbr = arm
    rng = np.random.default_rng([seed, 7])
    xi = rng.choice([-1.0, 1.0], size=(BG, N))
    T, Q = rng.choice([-1.0, 1.0], N), rng.choice([-1.0, 1.0], N)
    allm = np.ones(N, bool)
    tmask = NONVERBAL if pre else allm
    W = xi.T @ xi / N + WT * outer(T, tmask) + outer(Q, allm)
    np.fill_diagonal(W, 0)
    p, w, mask = (T, WT, tmask) if which == "T" else (Q, 1.0, allm)
    erng = np.random.default_rng([seed, 11, [a[0] for a in ARMS].index(name)])
    for _ in range(EPISODES):
        x = episode(W, p, lam, theta, dbr, erng)
        W = W - RHO * w * outer(p, mask) + RHO * w * outer(x, mask)
        np.fill_diagonal(W, 0)
    return recall(W, p, mask, np.random.default_rng([seed, 13]))


def main():
    rows = []
    for arm in ARMS:
        rs = [run(arm, s) for s in range(SEEDS)]
        print(f"{arm[0]}: R {np.mean(rs):.1f}% ({rs})", flush=True)
        rows.append((arm[0], rs))
    body = ",\n   ".join(f'⟨"{n}", {rs}⟩' for n, rs in rows)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The Trauma volume: EMDR's working-memory account in the memory network, the record (ISS-176), written by books/T-Theory/clinical-psychology/emdr_network.py on {datetime.date.today()}

N = {N}, {BG} background patterns, the trauma pattern at weight {WT:g}, a neutral one at 1; {EPISODES} episodes of {SWEEPS}
sweeps with reconsolidation (rho {RHO}); then recall from 50 cues with 30% flipped, in per cent, for seeds 0-{SEEDS - 1}.
Registered before any code (ISSUES.md, ISS-176, commit b5b1f926); judged in `EmdrJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ClinicalPsychology.Emdr

structure Arm where
  name : String
  recall : List Nat
  deriving Repr, Inhabited

def arms : List Arm :=
  [{body}]

end TTLib.Books.ClinicalPsychology.Emdr
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


LAMBDAS = [0.0, 0.5, 1.0, 1.5, 2.0, 3.0, 4.0, 6.0]


def window_run(which, lam, seed):
    """Registered in commit cafd5974: up to 40 recalls, R after every 5."""
    rng = np.random.default_rng([seed, 7])
    xi = rng.choice([-1.0, 1.0], size=(BG, N))
    T, Q = rng.choice([-1.0, 1.0], N), rng.choice([-1.0, 1.0], N)
    allm = np.ones(N, bool)
    W = xi.T @ xi / N + WT * outer(T, allm) + outer(Q, allm)
    np.fill_diagonal(W, 0)
    p, w = (T, WT) if which == "T" else (Q, 1.0)
    erng = np.random.default_rng([seed, 17, int(10 * lam), 0 if which == "T" else 1])
    out = []
    for e in range(1, 41):
        x = episode(W, p, lam, 0.0, False, erng)
        W = W - RHO * w * outer(p, allm) + RHO * w * outer(x, allm)
        np.fill_diagonal(W, 0)
        if e % 5 == 0:
            out.append(recall(W, p, allm, np.random.default_rng([seed, 13, e])))
    return out


def main_window():
    rows = []
    for which in ("T", "Q"):
        for lam in LAMBDAS:
            runs = [window_run(which, lam, s) for s in range(SEEDS)]
            sums = [int(sum(r[k] for r in runs)) for k in range(8)]
            print(f"{which} lambda {lam}: mean R after 5..40 recalls {[s / SEEDS for s in sums]}", flush=True)
            rows.append((which, round(10 * lam), sums))
    out = U / "TTLib" / "Books" / "ClinicalPsychology" / "EmdrWindow.lean"
    body = ",\n   ".join(f'⟨"{w}", {l}, {s}⟩' for w, l, s in rows)
    out.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The Trauma volume: the EMDR window, the record (ISS-176), written by books/T-Theory/clinical-psychology/emdr_network.py on {datetime.date.today()}

The network and episode of `Emdr`; the load lambda (tenths) on the trauma memory (T, weight {WT:g}) and the neutral one (Q,
weight 1); up to 40 recalls; the sum over seeds 0-{SEEDS - 1} of R (per cent) after 5, 10, ..., 40 recalls. Registered
before any code (ISSUES.md, ISS-176, commit cafd5974); judged in `EmdrWindowJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ClinicalPsychology.EmdrWindow

structure Row where
  memory : String
  load : Nat
  sums : List Nat
  deriving Repr, Inhabited

def rows : List Row :=
  [{body}]

end TTLib.Books.ClinicalPsychology.EmdrWindow
""", encoding="utf-8", newline="\n")
    print("wrote", out)


if __name__ == "__main__":
    import sys
    main_window() if len(sys.argv) > 1 and sys.argv[1] == "window" else main()
