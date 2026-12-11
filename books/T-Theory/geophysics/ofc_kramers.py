#!/usr/bin/env python3
"""ofc_kramers.py (ISS-176, the Geophysics pilot): does barrier crossing give Gutenberg-Richter? A synthetic test.

The book's question: the programme reads a fault's failure as a state crossing a barrier (Kramers, WKB). Simulated:

  D1  one patch, loaded slowly, failing by noise-driven escape: every event has the same size (no magnitude law).
  D2  Olami, Feder and Christensen's spring-block lattice (1992): 24 x 24 patches, uniform slow loading, a patch at the
      threshold fails and passes a fraction alpha of its stress to each of its four neighbours (open boundaries).
  D3  the same lattice, a patch failing below the threshold too, at the Arrhenius rate 0.05 exp(-(1 - s)/T) per unit of
      loading (the programme's barrier crossing, noise T).

Each event's size S is its number of failures; moment scales with S, so N(>= S) ~ S^-beta gives b = 3 beta / 2
(TTLib.Books.Geophysics.Formal.b_from_moment). beta by the discrete maximum-likelihood estimate (Clauset, Shalizi and
Newman 2009, the continuous approximation for S >= Smin): beta = n / sum(ln(S / (Smin - 1/2))), Smin = 10.
Writes TTLib/Books/Geophysics/Synthetic.lean (judged in Data.lean). Moves and computes; Lean decides.
Usage: python books/T-Theory/geophysics/ofc_kramers.py
"""
import math
import random
from pathlib import Path

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "Geophysics" / "Synthetic.lean"
L, ALPHA, EVENTS, WARM, SMIN, SEED = 24, 0.2, 40000, 10000, 10, 20261211


def single_patch(T: float, events: int, rng: random.Random) -> list[int]:
    """D1: one patch; loading raises s by small steps; it fails at 1, or below by escape; one failure per event."""
    sizes, s, dl = [], 0.0, 0.002
    while len(sizes) < events:
        s += dl
        if s >= 1.0 or (T > 0 and rng.random() < math.exp(-(1.0 - s) / T) * dl):
            sizes.append(1)
            s = 0.0
    return sizes


def lattice(T: float, events: int, rng: random.Random, alpha: float = ALPHA) -> list[int]:
    """D2 (T = 0) and D3 (T > 0): the OFC lattice, loaded uniformly to the next failure; escape below the threshold."""
    n = L * L
    s = [rng.random() for _ in range(n)]
    nbrs = []
    for i in range(n):
        x, y = divmod(i, L)
        nbrs.append([j for j in ((x - 1) * L + y, (x + 1) * L + y, x * L + y - 1, x * L + y + 1)
                     if 0 <= j < n and (abs(j // L - x) + abs(j % L - y)) == 1])
    sizes = []
    while len(sizes) < events + WARM:
        if T > 0:
            # load in small steps; at each step any patch may escape, the most loaded first
            dl = 0.0005
            for i in range(n):
                s[i] += dl
            start = [i for i in range(n) if s[i] >= 1.0 or rng.random() < math.exp(-(1.0 - s[i]) / T) * dl * 0.05]
            if not start:
                continue
        else:
            top = max(range(n), key=s.__getitem__)
            gap = 1.0 - s[top]
            for i in range(n):
                s[i] += gap
            start = [top]
        size, stack = 0, list(start)
        while stack:
            i = stack.pop()
            if s[i] < 1.0 and i not in start:
                continue
            give = alpha * s[i]
            s[i] = 0.0
            size += 1
            for j in nbrs[i]:
                s[j] += give
                if s[j] >= 1.0:
                    stack.append(j)
            if i in start:
                start = [k for k in start if k != i]
        sizes.append(size)
    return sizes[WARM:]


def beta_mle(sizes: list[int]) -> tuple[float, int]:
    tail = [x for x in sizes if x >= SMIN]
    if len(tail) < 50:
        return float("nan"), len(tail)
    return len(tail) / sum(math.log(x / (SMIN - 0.5)) for x in tail), len(tail)


def main() -> None:
    rng = random.Random(SEED)
    rows = []
    d1 = single_patch(0.05, 2000, rng)
    rows.append(("d1-single-patch", 0.05, len(d1), len(set(d1)), max(d1), float("nan"), 0, 0.0))
    for name, T, a in [("d2-ofc", 0.0, ALPHA), ("d2-ofc-a015", 0.0, 0.15), ("d2-ofc-a024", 0.0, 0.24),
                       ("d3-escape-low", 0.02, ALPHA), ("d3-escape-high", 0.08, ALPHA)]:
        sz = lattice(T, EVENTS, rng, a)
        beta, ntail = beta_mle(sz)
        rows.append((name, T, len(sz), len(set(sz)), max(sz), beta, ntail, a))
        print(f"{name:16} T {T:.2f}  alpha {a:.2f}  events {len(sz):6}  distinct sizes {len(set(sz)):4}  largest {max(sz):5}  "
              f"tail(S>={SMIN}) {ntail:6}  beta {beta:.3f}  b {1.5 * beta:.3f}")
    print(f"{'d1-single-patch':16} T 0.05  events {len(d1):6}  distinct sizes {len(set(d1))}  (every event one failure)")
    q = lambda x: "(0 : ℚ)" if math.isnan(x) else f"({round(x * 10000)} / 10000 : ℚ)"
    lines = ["/-", "Copyright (c) 2026 Alistair Johnson. All rights reserved.",
             "Released under Apache 2.0 license as described in the file LICENSE-APACHE.", "Authors: Alistair Johnson",
             "-/", "import Mathlib", "",
             "/-! The synthetic test, summarised: written by books/T-Theory/geophysics/ofc_kramers.py; do not edit.",
             "    Judged in `Data.lean`. -/", "", "namespace TTLib.Books.Geophysics.Synthetic", "",
             "/-- A run: its noise T, its coupling α, its events, how many distinct event sizes, the largest, the events of size at",
             "    least 10 and the maximum-likelihood exponent β of their sizes (0 where there is no tail). -/",
             "structure Run where", "  name : String", "  noise : ℚ", "  alpha : ℚ", "  events : ℕ", "  distinct : ℕ", "  largest : ℕ",
             "  beta : ℚ", "  tail : ℕ", "  deriving Inhabited", ""]
    for name, T, ev, dist, big, beta, ntail, a in rows:
        ident = name.replace("-", "_")
        lines += [f"def {ident} : Run := ⟨\"{name}\", {q(T)}, {q(a)}, {ev}, {dist}, {big}, {q(beta)}, {ntail}⟩", ""]
    lines += [f"def runs : List Run := [{', '.join(r[0].replace('-', '_') for r in rows)}]", "",
              "end TTLib.Books.Geophysics.Synthetic", ""]
    OUT.write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print(f"-> {OUT.relative_to(U)}")


if __name__ == "__main__":
    main()
