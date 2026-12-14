"""Certificate chains for the repaired eight-mechanism model (ISS-141; the fair benchmark FB3 and learned fear).

Writes TTLib/Theories/LimbicChains.lean: two lists of boxes (eight lower and eight upper ends each, multiples of 2^-40)
in which each box, stepped once by the certified box step of TTLib.Theories.BoxChain (gain 1, dt 1/20, with a bias),
lands inside the next. The boxes are found here in floating point and widened outward by 1e-9 before rounding outward
to the grid, so the kernel's exact check of each single step passes with room to spare; nothing is decided here.
The Lean side (BoxChain.chain_sound) turns a checked chain into a theorem about the real-valued model.

fb3: from the cue box (half the awe pattern, widened by 1e-4) with no bias, until inside the box about the state the
awe pattern runs to at gain 1 (safety). loss: from safety's centre with the learned-fear bias 3/5 (signs of fear's
valley), until inside the box about the deepened fear.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
from fractions import Fraction as Fr
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Theories" / "LimbicChains.lean"
G = 2 ** 40
PAD = 1e-9

W = np.eye(8) * 1.2
for (a, b), v in {(0, 2): .3, (0, 3): .4, (1, 3): .5, (2, 3): .4, (4, 5): .6, (6, 7): .7, (0, 7): -.4, (2, 4): -.3}.items():
    W[a, b] = W[b, a] = v
FEAR_C = [Fr(9, 4), Fr(8, 5), Fr(107, 50), Fr(121, 50), Fr(-201, 100), Fr(-17, 10), Fr(-91, 50), Fr(-223, 100)]
SAFE_C = [-x for x in FEAR_C]
SIGNS = [1, 1, 1, 1, -1, -1, -1, -1]
CUE = [Fr(-1, 4), Fr(0), Fr(0), Fr(1, 5), Fr(0), Fr(0), Fr(1, 2), Fr(2, 5)]
DEEP_C = [Fr(289, 100), Fr(227, 100), Fr(139, 50), Fr(77, 25), Fr(-67, 25), Fr(-237, 100), Fr(-62, 25), Fr(-72, 25)]


def step(lo, hi, bias):
    tl, th = np.tanh(lo), np.tanh(hi)
    wl = np.where(W >= 0, W * tl[None, :], W * th[None, :]).sum(1)
    wh = np.where(W >= 0, W * th[None, :], W * tl[None, :]).sum(1)
    return 0.95 * lo + 0.05 * (wl + bias), 0.95 * hi + 0.05 * (wh + bias)


def grid(lo, hi):
    return [Fr(math.floor((x - PAD) * G), G) for x in lo], [Fr(math.ceil((x + PAD) * G), G) for x in hi]


def inside(lo, hi, centre, r=Fr(1, 2)):
    return all(c - r <= l and h <= c + r for l, h, c in zip(lo, hi, centre))


def chain(lo, hi, bias, target, limit, links=3):
    """Boxes from (lo, hi) until inside the target box, padded to a multiple of `links` steps (the target box is
    invariant, so the padding stays inside; checked)."""
    boxes = [(lo, hi)]
    for _ in range(limit):
        if inside(lo, hi, target) and (len(boxes) - 1) % links == 0:
            return boxes
        a, b = step(np.array([float(x) for x in lo]), np.array([float(x) for x in hi]), np.array(bias, float))
        lo, hi = grid(a, b)
        boxes.append((lo, hi))
    raise SystemExit(f"target not reached in {limit} steps")


def lit(xs):
    return "[" + ", ".join(f"{x.numerator}/{x.denominator}" if x.denominator != 1 else f"{x.numerator}" for x in xs) + "]"


def outward(lo, hi):
    return [Fr(math.floor(x * G), G) for x in lo], [Fr(math.ceil(x * G), G) for x in hi]


def nums(xs):
    assert all((x * G).denominator == 1 for x in xs)
    return "[" + ", ".join(str((x * G).numerator) for x in xs) + "]"


SHIFT = 2 ** 47
WIDTH = 2 ** 48


def pack(lo, hi):
    """One certificate entry as one natural number: the box's eight lower and eight upper ends, then eight lower and
    eight upper bounds of tanh at those ends (widened outward by 1e-9), all numerators over 2^40, each shifted by
    2^47, in base 2^48."""
    tl = [Fr(math.floor((math.tanh(float(x)) - PAD) * G), G) for x in lo]
    th = [Fr(math.ceil((math.tanh(float(x)) + PAD) * G), G) for x in hi]
    n = 0
    for k, x in enumerate(list(lo) + list(hi) + tl + th):
        v = (x * G)
        assert v.denominator == 1 and -SHIFT <= v.numerator < SHIFT
        n += (v.numerator + SHIFT) * WIDTH ** k
    return n


def chunks(name, doc, bs, size=50):
    parts = [bs[i:i + size] for i in range(0, len(bs), size)]
    out = []
    for k, part in enumerate(parts):
        rows = ",\n    ".join(str(pack(lo, hi)) for lo, hi in part)
        out.append(f"def {name}{k} : List Nat :=\n  [{rows}]")
    out.append(f"/-- {doc} -/\ndef {name} : List Nat :=\n  " + " ++ ".join(f"{name}{k}" for k in range(len(parts))))
    return "\n\n".join(out)


def main():
    fb3 = chain(*outward([c - Fr(1, 10000) for c in CUE], [c + Fr(1, 10000) for c in CUE]), [0.0] * 8, SAFE_C, 1000)
    loss = chain(*outward(SAFE_C, SAFE_C), [0.6 * s for s in SIGNS], DEEP_C, 3000)
    persist = chain(*loss[-1], [0.0] * 8, FEAR_C, 1000)
    print(f"fb3: {len(fb3) - 1} steps; loss: {len(loss) - 1} steps; persist: {len(persist) - 1} steps")
    body = lambda bs: ",\n    ".join(f"({nums(lo)}, {nums(hi)})" for lo, hi in bs)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Certificate chains for the repaired eight-mechanism model, written by
books/T-Theory/neuroscience/limbic_chains.py on {datetime.date.today()}

Each chain is a list of certificate entries, each packed as one natural number (`BoxChain.ofPacked`: a box's eight lower and eight upper ends, then bounds of `tanh` at them, thirty-two numerators over `2⁴⁰`, each shifted by `2⁴⁷`, in base `2⁴⁸`). `BoxChain.chainCheck` checks, step by
step, that the certified box step takes each box inside the next. `fb3`: {len(fb3)} boxes from the cue to safety's
valley, no bias. `loss`: {len(loss)} boxes from safety's centre to the deepened fear, learned-fear bias `3/5`.
`persist`: {len(persist)} boxes from the end of `loss`, the bias removed, into fear's valley.
Generated: do not edit.
-/

namespace TTLib.Theories.LimbicChains

{chunks("fb3", "The fair benchmark's hinge, after the cue.", fb3)}

{chunks("loss", "Learned fear without learned safety: from safety's centre.", loss)}

{chunks("persist", "The learned fear removed: from the end of `loss`, no bias, into fear's valley.", persist)}

/-- The deepened fear's centre under the learned-fear bias `3/5`, in hundredths (computed numerically). -/
def deepFear100 : List Int := [{", ".join(str(int(x * 100)) for x in DEEP_C)}]

end TTLib.Theories.LimbicChains
""", encoding="utf-8", newline="\n")
    print("wrote", OUT, OUT.stat().st_size, "bytes")
    checks(fb3, loss, persist)


CHECKS = U / "TTLib" / "Theories" / "LimbicChainChecks.lean"
L = 3


def seg_theorems(name, bias, n):
    assert n % L == 0, (name, n)
    K = n // L
    lines = []
    for k in range(K):
        lines.append(f"theorem {name}_seg_{k} : chainCheck {bias} (((LimbicChains.{name}.drop ({L} * {k})).take ({L} + 1)).map"
                     f" ofPacked) = true := by\n  decide +kernel")
    arms = "\n".join(f"  | {k}, _ => {name}_seg_{k}" for k in range(K))
    lines.append(f"theorem {name}_segs : ∀ k < {K}, chainCheck {bias} (((LimbicChains.{name}.drop ({L} * k)).take ({L} + 1)).map"
                 f" ofPacked) = true\n{arms}\n  | k + {K}, h => absurd h (by omega)")
    return "\n\n".join(lines), K


def checks(fb3, loss, persist):
    a, ka = seg_theorems("fb3", "0", len(fb3) - 1)
    b, kb = seg_theorems("loss", "lossBias", len(loss) - 1)
    c, kc = seg_theorems("persist", "0", len(persist) - 1)
    CHECKS.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.BoxChain
import TTLib.Theories.LimbicChains

/-!
# The certificate chains, checked a segment at a time, written by books/T-Theory/neuroscience/limbic_chains.py on
{datetime.date.today()}

Each theorem checks {L} links of a chain (`BoxChain.chainCheck`, decided by the kernel); one declaration per segment
keeps the kernel's memory small (a whole chain in one declaration grew past 13 GB). `BoxChain.chain_segs` composes them.
`fb3`: {ka} segments; `loss`: {kb} segments; `persist`: {kc} segments. Generated: do not edit.
-/

namespace TTLib.Theories.LimbicChainChecks

open TTLib.Theories BoxChain

{a}

{b}

{c}

end TTLib.Theories.LimbicChainChecks
""", encoding="utf-8", newline="\n")
    print("wrote", CHECKS, ka, kb, kc)


if __name__ == "__main__":
    main()
