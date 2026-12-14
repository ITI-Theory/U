"""Trust in the professions, a slow variable? (ISS-176, Law, T1-T4; registered in commit f4af973b before the data were
read).

Ipsos Veracity Index, Great Britain: "Trust in professions: long-term trends" (ipsos.com/en-uk), the share who would
generally trust each profession to tell the truth, 1983-2017, cached in bld/data/ipsos. The 2024 tables (a PDF) were
downloaded but not used: the registered "and the 2024 tables" is dropped, disclosed (reading a PDF table blind was not
attempted). Writes TTLib/Books/Law/Veracity.lean (judged in VeracityJudge.lean). Moves data; decides nothing. BLIND:
prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

from bs4 import BeautifulSoup

U = Path(__file__).resolve().parents[3]
HTML = U / "bld" / "data" / "ipsos" / "trust-long-term.html"
OUT = U / "TTLib" / "Books" / "Law" / "Veracity.lean"


def main():
    t = BeautifulSoup(HTML.read_bytes(), "html.parser").find("table")
    rows = [[c.get_text(" ", strip=True) for c in r.find_all(["th", "td"])] for r in t.find_all("tr")]
    codes = rows[0][1:]
    start = next(i for i, r in enumerate(rows) if r and r[0] == "Tell the truth") + 1
    series = {c: [] for c in codes}
    for r in rows[start:]:
        if not r or not r[0].isdigit():
            break
        for c, v in zip(codes, r[1:]):
            if v.strip().isdigit():
                series[c].append((int(r[0]), int(v)))
    print(len(codes), "professions,", sum(len(s) for s in series.values()), "values")
    body = ",\n   ".join(f"(\"{c}\", [" + ", ".join(f"({y}, {v})" for y, v in s) + "])" for c, s in series.items())
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: trust in the professions, the record (ISS-176, T1-T4), written by books/T-Theory/law/veracity.py on
{datetime.date.today()}

Ipsos Veracity Index, Great Britain, 1983-2017: per profession (Ipsos's codes: Doc doctors, Jud judges, Law lawyers,
Plt politicians generally, ...), (year, per cent who trust them to tell the truth). Registered in commit f4af973b.
Generated: do not edit.
-/

namespace TTLib.Books.Law.Veracity

def trust : List (String × List (Nat × Nat)) :=
  [{body}]

end TTLib.Books.Law.Veracity
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
