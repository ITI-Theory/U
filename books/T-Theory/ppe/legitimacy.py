"""Legitimacy as a basin on the Worldwide Governance Indicators (ISS-176, PPE; registered in commit 8c3c7e0b before the
data were downloaded).

World Bank, Worldwide Governance Indicators, 2026 release (estimates 1996-2025; CC BY 4.0), cached in bld/data/wgi.
Three indicators: Voice and Accountability (va), Political Stability and Absence of Violence (pv), Rule of Law (rl);
the estimate (approx. -2.5 to +2.5) in hundredths, annual years only (2002 on). Writes TTLib/Books/PPE/Legitimacy.lean:
L1, every annual change of at least 0.5 either way; L2, Rule of Law in 2002 and in the latest year, for countries with
both (Lean ranks them); L3, each country and indicator's largest fall from a peak to a later trough, with the largest
single annual fall inside it, where the fall is at least 0.75. Judged in LegitimacyJudge.lean. Moves data; decides
nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import openpyxl

U = Path(__file__).resolve().parents[3]
XLSX = U / "bld" / "data" / "wgi" / "wgidataset-2026.xlsx"
OUT = U / "TTLib" / "Books" / "PPE" / "Legitimacy.lean"
SHEETS = ["va", "pv", "rl"]
FIRST = 2002


def series(ws):
    head = next(ws.iter_rows(max_row=1, values_only=True))
    ci, cy, ce = head.index("Economy (code)"), head.index("Year"), head.index("Governance estimate (approx. -2.5 to +2.5)")
    out = {}
    for row in ws.iter_rows(min_row=2, values_only=True):
        code, year, est = row[ci], row[cy], row[ce]
        if code is None or year is None or est is None or isinstance(est, str):
            continue
        year = int(year)
        if year >= FIRST:
            out.setdefault(code, {})[year] = round(float(est) * 100)
    return out


def drawdown(s):
    """The largest fall from a peak to a later trough, over consecutive available years; the largest single annual
    fall inside it (between consecutive calendar years, both present)."""
    years = sorted(s)
    best = (0, 0, 0)
    for i, p in enumerate(years):
        for q in years[i + 1:]:
            fall = s[p] - s[q]
            if fall > best[0]:
                best = (fall, p, q)
    fall, p, q = best
    step = max((s[y] - s[y + 1] for y in range(p, q) if y in s and y + 1 in s), default=0)
    return fall, step


def main():
    wb = openpyxl.load_workbook(XLSX, read_only=True)
    data = {k: series(wb[k]) for k in SHEETS}
    latest = max(y for s in data["rl"].values() for y in s)
    big, episodes = {}, {}
    for k in SHEETS:
        big[k] = [s[y + 1] - s[y] for s in data[k].values() for y in sorted(s) if y + 1 in s and abs(s[y + 1] - s[y]) >= 50]
        episodes[k] = [d for d in (drawdown(s) for s in data[k].values()) if d[0] >= 75]
    pairs = [(s[FIRST], s[latest]) for s in data["rl"].values() if FIRST in s and latest in s]
    for k in SHEETS:
        print(k, "countries", len(data[k]), "big changes", len(big[k]), "episodes", len(episodes[k]))
    print("rl pairs", len(pairs), "latest", latest)
    ints = lambda xs: ", ".join(str(x) for x in xs)
    tup = lambda xs: ", ".join(f"({a}, {b})" for a, b in xs)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: legitimacy as a basin, the record (ISS-176), written by books/T-Theory/ppe/legitimacy.py on {datetime.date.today()}

World Bank, Worldwide Governance Indicators, 2026 release (CC BY 4.0): the estimates of Voice and Accountability (`va`),
Political Stability and Absence of Violence (`pv`) and Rule of Law (`rl`), in hundredths, annual years {FIRST}-{latest}.
Registered before the data were downloaded (ISSUES.md, ISS-176, commit 8c3c7e0b); judged in `LegitimacyJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.PPE.Legitimacy

/-- L1: every annual change of at least 50 hundredths either way. -/
def bigVA : List Int := [{ints(big["va"])}]
def bigPV : List Int := [{ints(big["pv"])}]
def bigRL : List Int := [{ints(big["rl"])}]

/-- L2: Rule of Law in {FIRST} and in {latest}, one pair per country with both. -/
def rlPairs : List (Int × Int) := [{tup(pairs)}]

/-- L3: (fall from peak to later trough, largest single annual fall inside it), where the fall is at least 75. -/
def episodes : List (Int × Int) := [{tup([e for k in SHEETS for e in episodes[k]])}]

end TTLib.Books.PPE.Legitimacy
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
