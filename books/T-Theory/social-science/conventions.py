"""Language and conventions: does the flock's committed share transfer to people? (ISS-176, Social Science;
registered in commit 51a4e1d2, the paper's headline known: a transfer test).

Centola, Becker and Baronchelli 2018 (Science 360:1116), their complete trial data (the PDF on ndg.asc.upenn.edu,
cached in bld/data/centola; no licence stated; facts): per trial, N, the committed confederates and, in the last round,
the alternative name's adoption. Writes TTLib/Books/SocialScience/Conventions.lean (judged in ConventionsJudge.lean).
Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
from pathlib import Path

from pypdf import PdfReader

U = Path(__file__).resolve().parents[3]
PDF = U / "bld" / "data" / "centola" / "complete-data.pdf"
OUT = U / "TTLib" / "Books" / "SocialScience" / "Conventions.lean"
ROW = re.compile(r"^(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+([\d.]+)%\s+([\d.]+)%\s+([\d.]+)%\s*$")


def main():
    text = "\n".join(p.extract_text() for p in PdfReader(PDF).pages)
    last = {}
    for line in text.splitlines():
        m = ROW.match(line.strip())
        if m:
            trial, n, cm, rnd = map(int, m.groups()[:4])
            alt = float(m.group(6))
            if trial not in last or rnd >= last[trial][2]:
                last[trial] = (n, cm, rnd, alt)
    rows = sorted(last.items())
    for trial, (n, cm, rnd, alt) in rows:
        print(f"trial {trial}: N {n}, committed {cm} ({100 * cm / n:.1f}%), last round {rnd}, alternative {alt:.1f}%")
    body = ",\n   ".join(f"⟨{tr}, {n}, {cm}, {round(10 * alt)}⟩" for tr, (n, cm, rnd, alt) in rows)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Social Science: conventions and committed minorities, the record (ISS-176), written by books/T-Theory/social-science/conventions.py on {datetime.date.today()}

Centola, Becker and Baronchelli 2018, their complete trial data: per trial, the group's size, the committed
confederates, and the alternative name's adoption in the last round (per mille). Registered with the paper's headline
known (ISSUES.md, ISS-176, commit 51a4e1d2), a transfer test; judged in `ConventionsJudge`. Generated: do not edit.
-/

namespace TTLib.Books.SocialScience.Conventions

structure Trial where
  id : Nat
  size : Nat
  committed : Nat
  altPerMille : Nat
  deriving Repr, Inhabited

def trials : List Trial :=
  [{body}]

end TTLib.Books.SocialScience.Conventions
""", encoding="utf-8", newline="\n")
    print("wrote", OUT, len(rows), "trials")


if __name__ == "__main__":
    main()
