"""Correlation before market-wide falls (ISS-176, Economics, K1-K2; registered in commit 879f5db4 before any correlation was
computed).

The EDS test's 20 stocks (Zenodo 10.5281/zenodo.20192822, CC BY 4.0), Adjusted Close, on the dates common to all; the
equal-weight index (mean of each price relative to its first common close). Events: a day the index closes at least 20%
below its highest close of the previous 60 trading days, the first of an episode (none in the 250 days before).
Precursor window: the 60 trading days ending 20 days before the event. Baseline: the 60-day windows stepping 20 days
that end at least 250 days from any event. Per window: the mean pairwise correlation of the 20 stocks' daily log returns
and the largest eigenvalue's share of their correlation matrix. Writes TTLib/Books/Economics/CorrelationPrecursor.lean
(judged in PrecursorsJudge.lean). Measures; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eds_barrier as eb  # noqa: E402

OUT = eb.U / "TTLib" / "Books" / "Economics" / "CorrelationPrecursor.lean"
W, GAP, SEP = 60, 20, 250


def stats(r):
    c = np.corrcoef(r.T)
    n = c.shape[0]
    mean = float((c.sum() - n) / (n * (n - 1)))
    lam = float(np.linalg.eigvalsh(c)[-1] / n)
    return mean, lam


def main():
    series = {}
    for path in sorted(eb.DIR.glob("*.csv")):
        if path.stem == "VIX":
            continue
        series[path.stem] = dict(eb.load(path))
    dates = sorted(set.intersection(*(set(s) for s in series.values())))
    names = sorted(series)
    P = np.array([[series[n][d] for n in names] for d in dates])
    print(f"stocks {len(names)}, common dates {len(dates)}: {dates[0]} to {dates[-1]}", flush=True)
    idx = (P / P[0]).mean(axis=1)
    R = np.diff(np.log(P), axis=0)  # R[i] is the return into day i + 1
    ev = []
    for d in range(W, len(idx)):
        if idx[d] <= 0.8 * idx[d - W:d].max() and (not ev or d - ev[-1] > SEP):
            ev.append(d)
    base = [stats(R[end - W:end]) for end in range(W, len(R), GAP) if all(abs(end - e) >= SEP for e in ev)]
    mm, ml = np.median([b[0] for b in base]), np.median([b[1] for b in base])
    rows = []
    for e in ev:
        end = e - GAP - 1
        if end - W < 0:
            continue
        m, lam = stats(R[end - W:end])
        rows.append((str(dates[e]), round(1000 * m), round(1000 * lam)))
        print(f"event {dates[e]}: mean corr {m:.3f} (baseline median {mm:.3f}), lambda1 share {lam:.3f} ({ml:.3f})", flush=True)
    body = ",\n   ".join(f'⟨"{d}", {m}, {lam}⟩' for d, m, lam in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Economics: correlation before market-wide falls, the record (ISS-176), written by
books/T-Theory/economics/correlation_precursor.py on {datetime.date.today()}

{len(names)} stocks, {len(dates)} common dates ({dates[0]} to {dates[-1]}). Per event (the equal-weight index 20% below its
60-day high): its date, the precursor window's mean pairwise correlation and largest eigenvalue's share (thousandths);
the baseline medians over {len(base)} windows. Registered in commit 879f5db4; judged in `PrecursorsJudge`. Generated: do
not edit.
-/

namespace TTLib.Books.Economics.CorrelationPrecursor

/-- One event: its date, the precursor's mean correlation and lambda_1 share (thousandths). -/
structure Event where
  date : String
  meanCorr : Int
  share : Int
  deriving Repr

def events : List Event :=
  [{body}]

def baselineMeanCorr : Int := {round(1000 * mm)}
def baselineShare : Int := {round(1000 * ml)}

end TTLib.Books.Economics.CorrelationPrecursor
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
