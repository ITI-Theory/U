"""History as a slow variable (ISS-176, PPE, S1-S3; registered in commit 36e0e87f before the data were downloaded).

Acemoglu, Johnson and Robinson (2001), maketable4 (the authors' data archive, bld/data/ajr), the base sample (baseco 1,
64 former colonies): log settler mortality (logem4) and average protection against expropriation 1985-95 (avexpr);
WGI 2026 Rule of Law in each economy's latest year (bld/data/wgi), matched by ISO3 code (shortnam; AJR's ZAR, Zaire, is the WGI's COD). Values in
hundredths; logem4 and Rule of Law offset by 300 to stay natural numbers. Writes TTLib/Books/PPE/ColonialHistory.lean
(judged in ColonialHistoryJudge.lean). Moves data; decides nothing. BLIND: prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
import zipfile
from pathlib import Path

import openpyxl
import pandas as pd

U = Path(__file__).resolve().parents[3]
ZIP = U / "bld" / "data" / "ajr" / "maketable4.zip"
XLSX = U / "bld" / "data" / "wgi" / "wgidataset-2026.xlsx"
OUT = U / "TTLib" / "Books" / "PPE" / "ColonialHistory.lean"
ALIAS = {"ZAR": "COD"}  # AJR code Zaire for the Democratic Republic of the Congo


def ruleoflaw():
    ws = openpyxl.load_workbook(XLSX, read_only=True)["rl"]
    head = next(ws.iter_rows(max_row=1, values_only=True))
    ci, cy, ce = head.index("Economy (code)"), head.index("Year"), head.index("Governance estimate (approx. -2.5 to +2.5)")
    best = {}
    for r in ws.iter_rows(min_row=2, values_only=True):
        c, y, e = r[ci], r[cy], r[ce]
        if c is None or y is None or e is None or isinstance(e, str):
            continue
        if c not in best or int(y) > best[c][0]:
            best[c] = (int(y), round(float(e) * 100) + 300)
    return {c: v[1] for c, v in best.items()}


def main():
    d = pd.read_stata(zipfile.ZipFile(ZIP).open("maketable4.dta"))
    d = d[d["baseco"] == 1]
    rl = ruleoflaw()
    rows, missing = [], []
    for _, r in d.iterrows():
        if pd.isna(r["logem4"]) or pd.isna(r["avexpr"]):
            missing.append(r["shortnam"]); continue
        code = ALIAS.get(r["shortnam"], r["shortnam"])
        if code not in rl:
            missing.append(r["shortnam"]); continue
        rows.append((r["shortnam"], round(r["logem4"] * 100) + 300, round(r["avexpr"] * 100), rl[code]))
    print(len(rows), "colonies matched; unmatched:", missing)
    body = ",\n   ".join(f"(\"{c}\", {m}, {a}, {l})" for c, m, a, l in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: history as a slow variable, the record (ISS-176, S1-S3), written by books/T-Theory/ppe/colonial_history.py on
{datetime.date.today()}

AJR (2001) base sample: (ISO3, log settler mortality x100 + 300, protection against expropriation 1985-95 x100,
WGI 2026 Rule of Law latest year x100 + 300). Registered in commit 36e0e87f. Generated: do not edit.
-/

namespace TTLib.Books.PPE.ColonialHistory

def colonies : List (String × Nat × Nat × Nat) :=
  [{body}]

end TTLib.Books.PPE.ColonialHistory
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
