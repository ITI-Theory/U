"""Trust on two timescales (ISS-176, PPE, D1-D3; registered in commit 66d45fa8 before the trust data were downloaded).

Citizens: confidence in national government, OECD from the Gallup World Poll, three-year averages (Our World in Data,
"oecd-average-trust-in-governments", bld/data/owid), in tenths of a per cent. Experts: World Bank WGI 2026, Government
Effectiveness (bld/data/wgi), in hundredths, offset by 300. Years 2007, 2010, 2013, 2019; countries: the European
crisis countries Greece, Ireland, Portugal, Spain, Italy, Cyprus, Iceland. A missing value is 0 with its flag false.
Writes TTLib/Books/PPE/TwoTimescales.lean (judged in TwoTimescalesJudge.lean). Moves data; decides nothing. BLIND:
prints which countries and years are present only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import csv
import datetime
from pathlib import Path

import openpyxl

U = Path(__file__).resolve().parents[3]
CSV = U / "bld" / "data" / "owid" / "oecd-average-trust-in-governments.csv"
XLSX = U / "bld" / "data" / "wgi" / "wgidataset-2026.xlsx"
OUT = U / "TTLib" / "Books" / "PPE" / "TwoTimescales.lean"
CODES = ["GRC", "IRL", "PRT", "ESP", "ITA", "CYP", "ISL"]
YEARS = [2007, 2010, 2013, 2019]


def citizens():
    out = {}
    with open(CSV, encoding="utf-8") as f:
        for r in csv.DictReader(f):
            if r["Code"] in CODES and int(r["Year"]) in YEARS and r["OECD average trust in governments"]:
                out[(r["Code"], int(r["Year"]))] = round(float(r["OECD average trust in governments"]) * 10)
    return out


def experts():
    ws = openpyxl.load_workbook(XLSX, read_only=True)["ge"]
    head = next(ws.iter_rows(max_row=1, values_only=True))
    ci, cy, ce = head.index("Economy (code)"), head.index("Year"), head.index("Governance estimate (approx. -2.5 to +2.5)")
    out = {}
    for r in ws.iter_rows(min_row=2, values_only=True):
        if r[ci] in CODES and r[cy] is not None and int(r[cy]) in YEARS and r[ce] is not None and not isinstance(r[ce], str):
            out[(r[ci], int(r[cy]))] = round(float(r[ce]) * 100) + 300
    return out


def lean_series(d, code):
    return "[" + ", ".join(f"({d.get((code, y), 0)}, {'true' if (code, y) in d else 'false'})" for y in YEARS) + "]"


def main():
    c, e = citizens(), experts()
    for code in CODES:
        print(code, "citizens:", [y for y in YEARS if (code, y) in c], "experts:", [y for y in YEARS if (code, y) in e])
    body = ",\n   ".join(f"(\"{code}\", {lean_series(c, code)}, {lean_series(e, code)})" for code in CODES)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: trust on two timescales, the record (ISS-176, D1-D3), written by books/T-Theory/ppe/two_timescales.py on
{datetime.date.today()}

Per crisis country, for 2007, 2010, 2013, 2019: citizens' confidence in national government (OECD/Gallup, tenths of a
per cent) and experts' Government Effectiveness (WGI 2026, hundredths offset by 300), each (value, present).
Registered in commit 66d45fa8. Generated: do not edit.
-/

namespace TTLib.Books.PPE.TwoTimescales

def countries : List (String × List (Nat × Bool) × List (Nat × Bool)) :=
  [{body}]

end TTLib.Books.PPE.TwoTimescales
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
