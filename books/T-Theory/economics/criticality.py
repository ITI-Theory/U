"""Markets near criticality: heavy tails and long memory in volatility (ISS-176, Economics; registered in commit 5b8ecc40
before any return was computed; the stylised facts known, so a check, labelled so).

The EDS test's 20 stocks (Al Ridhawi, Haj Ali and Al Osman, Zenodo 10.5281/zenodo.20192822, CC BY 4.0), Adjusted Close,
daily log returns over each stock's whole series. Per stock: the Hill estimator of the tail exponent on the largest 5%
of absolute returns; the DFA exponent of |returns| (scales 16-1024 days, 10 log-spaced, linear detrending); the same
DFA on the returns shuffled once (numpy seed 5). Writes TTLib/Books/Economics/Criticality.lean (judged in
CriticalityJudge.lean). Measures; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eds_barrier as eb  # noqa: E402

OUT = eb.U / "TTLib" / "Books" / "Economics" / "Criticality.lean"


def hill(x, frac=0.05):
    a = np.sort(np.abs(x))[::-1]
    k = max(int(frac * len(a)), 10)
    return 1.0 / np.mean(np.log(a[:k] / a[k]))


def dfa(x):
    y = np.cumsum(x - x.mean())
    sizes = np.unique(np.round(np.geomspace(16, 1024, 10)).astype(int))
    F = []
    for s in sizes:
        n = len(y) // s
        segs = y[: n * s].reshape(n, s)
        t = np.arange(s)
        res = [np.sqrt(np.mean((seg - np.polyval(np.polyfit(t, seg, 1), t)) ** 2)) for seg in segs]
        F.append(np.mean(res))
    return float(np.polyfit(np.log(sizes), np.log(F), 1)[0])


def main():
    rng = np.random.default_rng(5)
    rows = []
    for path in sorted(eb.DIR.glob("*.csv")):
        if path.stem == "VIX":
            continue
        p = np.array([v for _, v in eb.load(path)])
        r = np.diff(np.log(p))
        h = hill(r)
        d = dfa(np.abs(r))
        ds = dfa(np.abs(rng.permutation(r)))
        print(f"{path.stem:5} n {len(r):5} Hill {h:.2f} DFA|r| {d:.3f} shuffled {ds:.3f}", flush=True)
        rows.append((path.stem, round(1000 * h), round(1000 * d), round(1000 * ds)))
    body = ",\n   ".join(f'⟨"{n}", {h}, {d}, {s}⟩' for n, h, d, s in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Economics: markets near criticality, the record (ISS-176), written by books/T-Theory/economics/criticality.py on
{datetime.date.today()}

20 large US stocks (Zenodo 10.5281/zenodo.20192822, CC BY 4.0), daily log returns. Per stock (thousandths): the Hill tail
exponent on the largest 5% of absolute returns, the DFA exponent of |returns|, the same on shuffled returns. Registered
in commit 5b8ecc40; judged in `CriticalityJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Economics.Criticality

structure Stock where
  name : String
  hill : Nat
  dfa : Nat
  dfaShuffled : Nat
  deriving Repr

def stocks : List Stock :=
  [{body}]

end TTLib.Books.Economics.Criticality
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
