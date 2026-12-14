"""Rights as invariants (ISS-176, Law, K1-K3; registered in commit 2176cc9b before the data were downloaded).

Comparative Constitutions Project, Characteristics of National Constitutions v5.0 (Elkins and Ginsburg; the newest
Characteristics release on the download page; the page's v6.0 link is the Chronology of Constitutional Events, without
rights), the small file, cached in bld/data/ccp. Ten rights, identified from the codebook by their descriptions:
EXPRESS, FREEREL, ASSEM, ASSOC, PRIVACY, TORTURE, EQUAL, LIFE, FAIRTRI, PROPRGHT. Present: coded 1 (yes); absent:
coded 2 (no); for TORTURE, which has no "yes", present is any prohibition (1-3) and absent is 4 (explicitly allowed) or
98 (not specified) (decided from the codebook before any value was read; disclosed). Other codes and blanks are
skipped. A transition is a country's year with a constitutional event (EVNT 1) of type amendment (EVNTTYPE 1) or new
(3, a replacement), compared with the same country's previous year. Per type: rights present before and kept,
removed, absent before and added. Writes TTLib/Books/Law/RightsInvariant.lean (judged in RightsInvariantJudge.lean).
Moves data; decides nothing. BLIND: prints counts of transitions only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import pandas as pd

U = Path(__file__).resolve().parents[3]
CSV = U / "bld" / "data" / "ccp" / "ccpcnc_v5" / "ccpcnc" / "ccpcnc_v5_small.csv"
OUT = U / "TTLib" / "Books" / "Law" / "RightsInvariant.lean"
RIGHTS = ["express", "freerel", "assem", "assoc", "privacy", "torture", "equal", "life", "fairtri", "proprght"]


def present(right, v):
    if pd.isna(v):
        return None
    v = int(v)
    if right == "torture":
        return True if v in (1, 2, 3) else False if v in (4, 98) else None
    return True if v == 1 else False if v == 2 else None


def main():
    d = pd.read_csv(CSV, usecols=["country", "year", "evnt", "evnttype"] + RIGHTS, low_memory=False)
    d = d.sort_values(["country", "year"])
    counts = {1: [0, 0, 0, 0], 3: [0, 0, 0, 0]}  # kept, removed, added, stayed absent
    events = {1: 0, 3: 0}
    for _, g in d.groupby("country"):
        g = g.reset_index(drop=True)
        for i in range(1, len(g)):
            r, p = g.loc[i], g.loc[i - 1]
            if r["evnt"] != 1 or r["evnttype"] not in (1, 3) or r["year"] != p["year"] + 1:
                continue
            t = int(r["evnttype"])
            events[t] += 1
            for x in RIGHTS:
                a, b = present(x, p[x]), present(x, r[x])
                if a is None or b is None:
                    continue
                counts[t][0 if (a and b) else 1 if a else 2 if b else 3] += 1
    print("transitions: amendments", events[1], "replacements", events[3])
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: rights as invariants, the record (ISS-176, K1-K3), written by books/T-Theory/law/rights_invariant.py on
{datetime.date.today()}

Comparative Constitutions Project, Characteristics of National Constitutions v5.0: over ten rights and every
amendment and replacement (with the previous year coded), (kept, removed, added, stayed absent). Registered in commit
2176cc9b. Generated: do not edit.
-/

namespace TTLib.Books.Law.RightsInvariant

def amendments : Nat × Nat × Nat × Nat := ({counts[1][0]}, {counts[1][1]}, {counts[1][2]}, {counts[1][3]})
def replacements : Nat × Nat × Nat × Nat := ({counts[3][0]}, {counts[3][1]}, {counts[3][2]}, {counts[3][3]})
def events : Nat × Nat := ({events[1]}, {events[3]})

end TTLib.Books.Law.RightsInvariant
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
