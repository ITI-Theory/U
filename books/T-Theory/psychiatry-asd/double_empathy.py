"""Double empathy on data (ISS-176, Psychiatry and ASD; registered in commit 9b7a18b8 before the values were read).

Schnitzler, Perla and Korn, "Whole-body synchronization in autistic adults" (PsyArXiv 74zqp, CC BY; data and code
public on OSF pvgwe, no licence stated; used with the author's decision): the authors' own dyad-level synchrony,
results/movement_synchrony/interpersonal_session_synchrony.csv (mean_interpersonal_z per dyad, observed and
shuffled-pair null), cached in bld/data/wholebody. Values in thousandths, shifted by +5000 so that every value is a
natural number (the shift is the same for all, so orders and comparisons are unchanged).

Writes TTLib/Books/PsychiatryASD/DoubleEmpathy.lean (judged in DoubleEmpathyJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import csv
import datetime
from pathlib import Path

U = Path(__file__).resolve().parents[3]
DATA = U / "bld" / "data" / "wholebody" / "interpersonal_session_synchrony.csv"
OUT = U / "TTLib" / "Books" / "PsychiatryASD" / "DoubleEmpathy.lean"
SHIFT = 5000


def main():
    rows = list(csv.DictReader(open(DATA, encoding="utf-8")))
    by = {}
    for r in rows:
        by.setdefault(r["session_id"], {"type": r["dyad_type"]})[r["analysis_variant"]] = float(r["mean_interpersonal_z"])
    dyads = sorted(by.items())
    for sid, d in dyads:
        print(sid, d["type"], round(d["observed"], 3), round(d["shuffled"], 3))
    q = lambda v: round(1000 * v) + SHIFT
    assert all(q(d["observed"]) >= 0 and q(d["shuffled"]) >= 0 for _, d in dyads)
    body = ",\n   ".join(f'⟨"{sid}", "{d["type"]}", {q(d["observed"])}, {q(d["shuffled"])}⟩' for sid, d in dyads)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Psychiatry and ASD: double empathy on data, the record (ISS-176), written by books/T-Theory/psychiatry-asd/double_empathy.py on {datetime.date.today()}

Schnitzler, Perla and Korn's whole-body synchrony (PsyArXiv 74zqp; OSF pvgwe): per dyad, its type and its mean
interpersonal synchrony (z, thousandths, plus {SHIFT}), observed and with shuffled pairs. Registered before the values
were read (ISSUES.md, ISS-176, commit 9b7a18b8); judged in `DoubleEmpathyJudge`. Generated: do not edit.
-/

namespace TTLib.Books.PsychiatryASD.DoubleEmpathy

structure Dyad where
  session : String
  kind : String
  observed : Nat
  shuffled : Nat
  deriving Repr, Inhabited

def dyads : List Dyad :=
  [{body}]

end TTLib.Books.PsychiatryASD.DoubleEmpathy
""", encoding="utf-8", newline="\n")
    print("wrote", OUT, len(dyads), "dyads")


if __name__ == "__main__":
    main()
