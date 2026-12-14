"""The return of fear (ISS-176, the Trauma volume; registered in commit 452c0507 before any code).

The network of emdr_network.py (N = 400, Hebb, zero diagonal, 20 background patterns at weight 1); units 0-199 the cue,
200-399 the response. The fear memory F = [C, A] at weight 2; S a safe response. Extinction: ten sessions each adding
0.3 of E = [C, S]. Reconsolidation-update: ten reactivations, each W <- W - rho w F F^T / N + rho w F' F'^T / N with
F' = [C, S], rho 0.2, w 2. Time: every weight change since F was stored multiplied by 0.3, in both arms. The test: 50
cues [C, a random response], zero-temperature dynamics (or Glauber at 0.2 for R4) to rest; fear returned if the
response's overlap with A is at least 0.9; seeds 0-9, per cent.

Writes TTLib/Books/ClinicalPsychology/FearReturn.lean (judged in FearReturnJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ClinicalPsychology" / "FearReturn.lean"
N, BG, WF, SEEDS, RHO, FADE = 400, 20, 2.0, 10, 0.2, 0.3
CUE, RESP = slice(0, 200), slice(200, 400)


def store(p, w):
    M = w * np.outer(p, p) / N
    np.fill_diagonal(M, 0)
    return M


def test(W, C, A, rng, theta=0.0):
    hits = 0
    for _ in range(50):
        x = np.concatenate([C, rng.choice([-1.0, 1.0], 200)])
        for sweep in range(50 if theta == 0 else 30):
            changed = False
            for i in rng.permutation(N):
                h = W[i] @ x
                if theta == 0:
                    new = 1.0 if h >= 0 else -1.0
                else:
                    new = 1.0 if rng.random() < 1 / (1 + np.exp(np.clip(-2 * h / theta, -50, 50))) else -1.0
                if new != x[i]:
                    changed, x[i] = True, new
            if theta == 0 and not changed:
                break
        hits += float(np.mean(x[RESP] * A)) >= 0.9
    return 2 * int(hits)


PROP = "--proportional" in sys.argv


def test_full(W, F, rng):
    """R7: cued with the whole fear memory, does the network rest within overlap 0.9 of it?"""
    hits = 0
    for _ in range(50):
        x = F.copy()
        for sweep in range(50):
            changed = False
            for i in rng.permutation(N):
                new = 1.0 if W[i] @ x >= 0 else -1.0
                if new != x[i]:
                    changed, x[i] = True, new
            if not changed:
                break
        hits += float(np.mean(x * F)) >= 0.9
    return 2 * int(hits)


def run(seed):
    rng = np.random.default_rng([seed, 31])
    xi = rng.choice([-1.0, 1.0], size=(BG, N))
    C, A, S = rng.choice([-1.0, 1.0], 200), rng.choice([-1.0, 1.0], 200), rng.choice([-1.0, 1.0], 200)
    F, Fs = np.concatenate([C, A]), np.concatenate([C, S])
    W0 = xi.T @ xi / N
    np.fill_diagonal(W0, 0)
    W0 = W0 + store(F, WF)
    ext = W0.copy()
    for _ in range(10):
        ext = ext + store(Fs, 0.3)
    upd = W0.copy()
    for _ in range(10):
        upd = upd - RHO * store(F, WF) + RHO * store(Fs, WF)
    fade = lambda W: W0 + FADE * (W - W0)
    trng = lambda k: np.random.default_rng([seed, 37, k])
    out = {"extinctionNow": test(ext, C, A, trng(0)), "extinctionLater": test(fade(ext), C, A, trng(1)),
           "updateLater": test(fade(upd), C, A, trng(2)), "extinctionLaterHot": test(fade(ext), C, A, trng(3), 0.2)}
    if PROP:
        # the proportional update: each reactivation moves a fraction RHO of the fear memory's remaining weight to F'
        prop, w = W0.copy(), WF
        for _ in range(10):
            prop = prop - RHO * store(F, w) + RHO * store(Fs, w)
            w = (1 - RHO) * w
        out["updatePropLater"] = test(fade(prop), C, A, trng(4))
        out["fearRecalledProp"] = test_full(fade(prop), F, trng(5))
        out["updatePropNow"] = test(prop, C, A, trng(6))
        out["fearRecalledPropNow"] = test_full(prop, F, trng(7))
    return out


def main():
    runs = [run(s) for s in range(SEEDS)]
    keys = ["extinctionNow", "extinctionLater", "updateLater", "extinctionLaterHot"]
    if PROP:
        keys += ["updatePropLater", "fearRecalledProp", "updatePropNow", "fearRecalledPropNow"]
    for k in keys:
        print(f"{k}: fear returns {np.mean([r[k] for r in runs]):.1f}% ({[r[k] for r in runs]})", flush=True)
    body = ",\n   ".join(f'⟨"{k}", {[r[k] for r in runs]}⟩' for k in keys)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The Trauma volume: the return of fear, the record (ISS-176), written by books/T-Theory/clinical-psychology/fear_return.py on {datetime.date.today()}

N = {N}; the fear memory at weight {WF:g}; extinction (ten sessions of 0.3 of the safe memory) against
reconsolidation-update (ten reactivations, rho {RHO}); time fading every change since the fear memory by {FADE}. Each
condition: for seeds 0-{SEEDS - 1}, the per cent of 50 cues from which fear returned. Registered before any code
(ISSUES.md, ISS-176, commit 452c0507); judged in `FearReturnJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ClinicalPsychology.FearReturn

structure Condition where
  name : String
  returns : List Nat
  deriving Repr, Inhabited

def conditions : List Condition :=
  [{body}]

end TTLib.Books.ClinicalPsychology.FearReturn
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
