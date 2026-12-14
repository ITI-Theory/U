"""The narrow tongue as a narrow line (ISS-176, Psychiatry and ASD, N1-N4; registered in commit 49e78b5b before this
was written).

Joins each Sheffield recording's group (its setname: ASD.. autistic, P.. neurotypical; Dickinson, Jeste and Milne, doi
10.15131/shef.data.16840351, CC BY 4.0) to the line memory tau_m already recorded in
TTLib/Books/Neuroscience/LinewidthSheffield.lean and the amplitude DFA in TTLib/Books/Neuroscience/SheffieldDfa.lean
(the same recordings in the same order: those with an alpha peak, by number). No new signal processing. Writes
TTLib/Books/PsychiatryASD/LineGroups.lean (judged in LineGroupsJudge.lean). Decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import glob
import os
import re
from pathlib import Path

import scipy.io as sio

U = Path(__file__).resolve().parents[3]
DATA = U / "bld" / "data" / "sheffield"
LW = U / "TTLib" / "Books" / "Neuroscience" / "LinewidthSheffield.lean"
DFA = U / "TTLib" / "Books" / "Neuroscience" / "SheffieldDfa.lean"
OUT = U / "TTLib" / "Books" / "PsychiatryASD" / "LineGroups.lean"


def main():
    taus = [(int(n), int(t)) for n, t in re.findall(r"⟨(\d+), true, \d+, \d+, (\d+),", LW.read_text(encoding="utf-8"))]
    dfa = [int(v) for v in re.search(r"def dfa : List Int := \[([^\]]*)\]", DFA.read_text(encoding="utf-8")).group(1).split(",")]
    assert len(taus) == len(dfa), (len(taus), len(dfa))
    files = {int(re.match(r"\d+", os.path.basename(f)).group()): f for f in glob.glob(str(DATA / "*.set"))}
    rows = []
    for (num, tau), d in zip(taus, dfa):
        setname = str(sio.loadmat(files[num], squeeze_me=True, struct_as_record=False, variable_names=["EEG"])["EEG"].setname)
        rows.append((num, setname.startswith("ASD"), tau, d))
    na = sum(r[1] for r in rows)
    print(f"recordings {len(rows)}: autistic {na}, neurotypical {len(rows) - na}")
    body = ",\n   ".join(f"⟨{n}, {str(a).lower()}, {t}, {d}⟩" for n, a, t, d in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Psychiatry and ASD: line memory and amplitude memory by group, the record (ISS-176), written by
books/T-Theory/psychiatry-asd/sheffield_groups.py on {datetime.date.today()}

The Sheffield recordings with an alpha peak ({len(rows)}: {na} autistic, {len(rows) - na} neurotypical): number, autistic
(setname ASD..), line memory tau_m (ms, from `Neuroscience.LinewidthSheffield`), amplitude DFA (thousandths, from
`Neuroscience.SheffieldDfa`). Registered in commit 49e78b5b; judged in `LineGroupsJudge`. Generated: do not edit.
-/

namespace TTLib.Books.PsychiatryASD.LineGroups

/-- One recording. -/
structure Row where
  id : Nat
  asd : Bool
  tau : Int
  dfa : Int
  deriving Repr

def rows : List Row :=
  [{body}]

end TTLib.Books.PsychiatryASD.LineGroups
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
