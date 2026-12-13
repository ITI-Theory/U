"""The equity default swap's barrier against geometric Brownian motion (ISS-176, Economics; registered in commit
c6689eac before the archive was opened).

Al Ridhawi, Haj Ali and Al Osman's 20 S&P 500 equities, daily 1982-2025 (Zenodo, doi 10.5281/zenodo.20192822, CC BY 4.0
for the curation; prices from Yahoo Finance), cached in bld/data/eds. The README does not say Close is split-adjusted,
so by the registered rule the price is Adjusted Close. VIX is an index, not one of the equities, and is left out.

For each stock: windows from its first trading day of each calendar quarter, 1260 trading days long, wholly inside its
data; an event when the price closes at or below 30% of the window's start. GBM's expected count: per window the
continuous-monitoring first-passage probability to ln 0.3, from the stock's mean and standard deviation of daily log
returns. Writes TTLib/Books/Economics/EdsBarrier.lean (judged in EdsBarrierJudge.lean); the expected count in
millionths. Moves data and evaluates GBM's formula; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import csv
import datetime
import math
from pathlib import Path

U = Path(__file__).resolve().parents[3]
DIR = U / "bld" / "data" / "eds" / "daily_ohlcv"
OUT = U / "TTLib" / "Books" / "Economics" / "EdsBarrier.lean"
T = 1260
BARRIER = 0.3


def phi(x):
    return 0.5 * (1 + math.erf(x / math.sqrt(2)))


def first_passage(nu, sigma, t, a):
    s = sigma * math.sqrt(t)
    return phi((a - nu * t) / s) + math.exp(2 * nu * a / sigma ** 2) * phi((a + nu * t) / s)


def load(path):
    rows = []
    with open(path, newline="", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            try:
                p = float(r["Adj Close"])
            except (KeyError, ValueError):
                continue
            if p > 0:
                rows.append((r["Date"][:10], p))
    return rows


def main():
    a = math.log(BARRIER)
    stocks = []
    for path in sorted(DIR.glob("*.csv")):
        name = path.stem
        if name == "VIX":
            continue
        rows = load(path)
        prices = [p for _, p in rows]
        logs = [math.log(prices[i + 1] / prices[i]) for i in range(len(prices) - 1)]
        nu = sum(logs) / len(logs)
        sigma = math.sqrt(sum((x - nu) ** 2 for x in logs) / (len(logs) - 1))
        starts, seen = [], set()
        for i, (d, _) in enumerate(rows):
            q = (d[:4], (int(d[5:7]) - 1) // 3)
            if q not in seen:
                seen.add(q)
                starts.append(i)
        windows = [s for s in starts if s + T < len(prices)]
        observed = sum(1 for s in windows if min(prices[s + 1:s + T + 1]) <= BARRIER * prices[s])
        p = first_passage(nu, sigma, T, a)
        expected = round(p * len(windows) * 1_000_000)
        stocks.append((name, len(windows), observed, expected))
        print(f"{name:5} windows {len(windows):4} observed {observed:4} expected {p * len(windows):8.3f}  sigma {sigma:.4f} nu {nu:.5f}")
    body = ",\n   ".join(f'⟨"{n}", {w}, {o}, {e}⟩' for n, w, o, e in stocks)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Economics: the EDS barrier against geometric Brownian motion, the record (ISS-176), written by
books/T-Theory/economics/eds_barrier.py on {datetime.date.today()}

Al Ridhawi, Haj Ali and Al Osman's 20 S&P 500 equities, daily 1982-2025 (Zenodo, doi 10.5281/zenodo.20192822, CC BY 4.0
for the curation; prices from Yahoo Finance), Adjusted Close. Per stock: the quarterly-start windows of {T} trading days,
the windows whose price closed at or below 30% of the start, and GBM's expected count in millionths. Registered before
the archive was opened (ISSUES.md, ISS-176, commit c6689eac); judged in `EdsBarrierJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Economics.EdsBarrier

structure Stock where
  name : String
  windows : Nat
  observed : Nat
  expectedMicro : Nat
  deriving Repr

def stocks : List Stock :=
  [{body}]

end TTLib.Books.Economics.EdsBarrier
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
