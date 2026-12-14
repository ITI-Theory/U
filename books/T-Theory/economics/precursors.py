"""Precursors of large falls: critical slowing down in stock returns? (ISS-176, Economics; registered in commit 916fce9e
after C1-C3, before any precursor statistic was computed.)

The EDS test's 20 stocks (Zenodo 10.5281/zenodo.20192822, CC BY 4.0), Adjusted Close, daily log returns. Events: a day
whose close is at least 25% below the highest close of the previous 60 trading days, the first of an episode (no other
event in the 250 days before). Precursor window: the 60 trading days ending 20 days before the event. Baseline: the
stock's 60-day windows stepping 20 days that end at least 250 days from any event. Per event: whether the precursor's
return variance exceeds the baseline median (P1), whether its lag-1 autocorrelation does (P2). Writes
TTLib/Books/Economics/Precursors.lean (judged in PrecursorsJudge.lean). Measures; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import eds_barrier as eb  # noqa: E402

OUT = eb.U / "TTLib" / "Books" / "Economics" / "Precursors.lean"
W, GAP, SEP = 60, 20, 250


def ac1(x):
    x = x - x.mean()
    return float(np.sum(x[1:] * x[:-1]) / np.sum(x * x))


def main():
    events = []
    for path in sorted(eb.DIR.glob("*.csv")):
        if path.stem == "VIX":
            continue
        p = np.array([v for _, v in eb.load(path)])
        r = np.diff(np.log(p))  # r[i] is the return into day i + 1
        ev = []
        for d in range(W, len(p)):
            if p[d] <= 0.75 * p[d - W:d].max() and (not ev or d - ev[-1] > SEP):
                ev.append(d)
        base_v, base_a = [], []
        for end in range(W, len(r), GAP):
            if all(abs(end - e) >= SEP for e in ev):
                seg = r[end - W:end]
                base_v.append(seg.var())
                base_a.append(ac1(seg))
        mv, ma = np.median(base_v), np.median(base_a)
        for e in ev:
            end = e - GAP - 1
            if end - W < 0:
                continue
            seg = r[end - W:end]
            events.append((path.stem, e, bool(seg.var() > mv), bool(ac1(seg) > ma)))
        print(f"{path.stem:5} events {len(ev)} baseline windows {len(base_v)}", flush=True)
    n = len(events)
    print(f"events {n}: variance above {sum(e[2] for e in events)}, autocorrelation above {sum(e[3] for e in events)}")
    body = ",\n   ".join(f'⟨"{s}", {d}, {str(v).lower()}, {str(a).lower()}⟩' for s, d, v, a in events)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Economics: precursors of large falls, the record (ISS-176), written by books/T-Theory/economics/precursors.py on
{datetime.date.today()}

20 large US stocks (Zenodo 10.5281/zenodo.20192822, CC BY 4.0). Per event (a close 25% below the 60-day high, the first
in 250 days): the stock, the day's index, whether the 60 days ending 20 before it had a return variance and a lag-1
autocorrelation above the stock's baseline medians. Registered in commit 916fce9e; judged in `PrecursorsJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.Economics.Precursors

structure Event where
  stock : String
  day : Nat
  varianceUp : Bool
  autocorrUp : Bool
  deriving Repr

def events : List Event :=
  [{body}]

end TTLib.Books.Economics.Precursors
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
