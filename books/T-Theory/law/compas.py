"""Fairness impossible by arithmetic: COMPAS (ISS-176, Law, G1-G2 and V1-V4; registered in commit ae381c20 before the
download).

ProPublica's compas-analysis (github.com/propublica/compas-analysis; no licence stated, so only aggregate counts leave
bld/): Broward County, Florida. Rows filtered as ProPublica's own notebook does (decided after the registration, before
any output): screening within 30 days of the arrest, a known outcome (is_recid != -1), no ordinary traffic charge
(c_charge_degree != "O"), a score present. Groups African-American and Caucasian. A score is high at decile 5 or above
(ProPublica's medium-or-high). The general file: decile_score against two_year_recid. The violent file: v_decile_score
against its first two_year_recid column (the file has a second, two_year_recid.1; the registration named the first).
Per group: the four counts at the threshold, and per decile the number of people and of reoffenders. Writes
TTLib/Books/Law/Compas.lean (judged in CompasJudge.lean). Moves data; decides nothing. BLIND: prints row counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import pandas as pd

U = Path(__file__).resolve().parents[3]
DATA = U / "bld" / "data" / "compas"
OUT = U / "TTLib" / "Books" / "Law" / "Compas.lean"
FILES = [("general", "compas-scores-two-years.csv", "decile_score", "score_text"),
         ("violent", "compas-scores-two-years-violent.csv", "v_decile_score", "v_score_text")]
GROUPS = [("black", "African-American"), ("white", "Caucasian")]


def load(fname, score, text):
    d = pd.read_csv(DATA / fname)
    d = d[(d["days_b_screening_arrest"] <= 30) & (d["days_b_screening_arrest"] >= -30) & (d["is_recid"] != -1)
          & (d["c_charge_degree"] != "O") & (d[text] != "N/A")]
    return d


def main(show):
    blocks = []
    for key, fname, score, text in FILES:
        d = load(fname, score, text)
        print(f"{key}: {len(d)} rows after the filter")
        for g, race in GROUPS:
            x = d[d["race"] == race]
            hi = x[score] >= 5
            y = x["two_year_recid"] == 1
            tp, fp = int((hi & y).sum()), int((hi & ~y).sum())
            fn, tn = int((~hi & y).sum()), int((~hi & ~y).sum())
            dec = [(int((x[score] == k).sum()), int(((x[score] == k) & y).sum())) for k in range(1, 11)]
            print(f"  {g}: {len(x)} people")
            if show:
                print("   ", (tp, fp, fn, tn), dec)
            blocks.append((key, g, (tp, fp, fn, tn), dec))
    body = ",\n   ".join(f"⟨\"{k}\", \"{g}\", ⟨{c[0]}, {c[1]}, {c[2]}, {c[3]}⟩, ["
                         + ", ".join(f"({n}, {r})" for n, r in dec) + "]⟩" for k, g, c, dec in blocks)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.Fairness

/-!
# Law: COMPAS, the record (ISS-176, G1-G2, V1-V4), written by books/T-Theory/law/compas.py on {datetime.date.today()}

ProPublica's Broward County files, filtered as ProPublica did; aggregate counts only. Per file (general, violent) and
group (black: African-American; white: Caucasian): the four counts with "high" at decile 5 or above, and per decile
1-10 the number of people and of those who reoffended within two years. Registered in commit ae381c20. Generated: do
not edit.
-/

namespace TTLib.Books.Law.Compas

open TTLib.Theories.Fairness

structure Cell where
  file : String
  group : String
  counts : Confusion
  deciles : List (Nat × Nat)
  deriving Repr

def cells : List Cell :=
  [{body}]

end TTLib.Books.Law.Compas
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main("--show" in sys.argv)
