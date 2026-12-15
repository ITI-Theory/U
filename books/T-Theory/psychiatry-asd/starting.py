"""The chemistry of starting, the record (Psychiatry and ASD, S1-S3).
Registered in commit b51cd4b2 before any reaction time was downloaded.

OpenNeuro ds005899 (ADHD Dualcontrol; Gao, Menon and Cai; CC0): per child, the runs participants.tsv names
(runid1, runid2), their events.tsv. Go trials are those with a correct response defined (corr_resp 1 or 2; a stop
trial's correct response is none), as registered ("go trials with no stop signal, as coded"). Kept: correct presses
with rt in [150, 2000] ms; counted: go trials and wrong-direction presses. rt is converted to whole milliseconds (the
files' unit read from their magnitude). Children with at least 40 kept trials. Writes
TTLib/Books/PsychiatryASD/Starting.lean's record, StartingData.lean. Prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import csv
import datetime
import io
import statistics
import urllib.request
from pathlib import Path

U = Path(__file__).resolve().parents[3]
D = U / "bld" / "data" / "ds005899"
OUT = U / "TTLib" / "Books" / "PsychiatryASD" / "StartingData.lean"
BASE = "https://raw.githubusercontent.com/OpenNeuroDatasets/ds005899/main"


def fetch(rel):
    p = D / rel
    if not p.exists():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(urllib.request.urlopen(f"{BASE}/{rel}", timeout=60).read())
    return p.read_text(encoding="utf-8")


def tsv(text):
    return list(csv.DictReader(io.StringIO(text), delimiter="\t"))


def main():
    people = tsv(fetch("participants.tsv"))
    rows, groups, dropped = [], {0: 0, 1: 0}, 0
    scale = None
    for pr in people:
        sid = pr["participant_id"]
        runs = [pr.get("runid1", ""), pr.get("runid2", "")]
        trials = []
        for r in runs:
            r = (r or "").strip()
            if not r or r.lower() == "n/a" or r == "NaN":
                continue
            run = f"{int(float(r)):02d}"
            rel = f"openneuro/{sid}/func/{sid}_task-csst_run-{run}_events.tsv"
            try:
                trials += tsv(fetch(rel))
            except Exception:
                continue
        go = [t for t in trials if t["corr_resp"] in ("1", "2")]
        if scale is None:
            vals = [float(t["rt"]) for t in go if t["rt"] not in ("", "NaN", "n/a")]
            if vals:
                scale = 1000 if statistics.median(vals) < 10 else 1
        wrong = sum(1 for t in go if t["response"] in ("1", "2") and t["response"] != t["corr_resp"])
        kept = []
        for t in go:
            if t["response"] != t["corr_resp"] or t["rt"] in ("", "NaN", "n/a"):
                continue
            ms = int(round(float(t["rt"]) * (scale or 1)))
            if 150 <= ms <= 2000:
                kept.append(ms)
        if len(kept) < 40:
            dropped += 1
            continue
        adhd = int(float(pr["ADHD"]))
        groups[adhd] += 1
        rows.append(f'("{sid}", {adhd}, {len(go)}, {wrong}, [{", ".join(map(str, kept))}])')
    parts = [rows[i:i + 5] for i in range(0, len(rows), 5)]
    defs = "\n\n".join(f"def children{k} : List (String × Nat × Nat × Nat × List Nat) :=\n  [" + ",\n   ".join(q) + "]"
                       for k, q in enumerate(parts))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# The chemistry of starting, the record (Psychiatry and ASD, S1-S3), written by
books/T-Theory/psychiatry-asd/starting.py on {datetime.date.today()}

OpenNeuro ds005899 (CC0), as registered (commit b51cd4b2): per child (id, ADHD 1 or 0, go trials, wrong-direction
presses, the kept reaction times in ms). Generated: do not edit.
-/

namespace TTLib.Books.PsychiatryASD.StartingData

{defs}

def children : List (String × Nat × Nat × Nat × List Nat) :=
  {" ++ ".join(f"children{k}" for k in range(len(parts)))}

end TTLib.Books.PsychiatryASD.StartingData
""", encoding="utf-8", newline="\n")
    print(f"{len(rows)} children kept (ADHD {groups[1]}, typical {groups[0]}), {dropped} with too few trials; "
          f"rt unit factor {scale}")


if __name__ == "__main__":
    main()
