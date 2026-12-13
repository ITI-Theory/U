"""Non-verbal communication and rapport (ISS-176, Social Science; registered in commit 51a4e1d2 before the questionnaire
values were read).

Schnitzler, Perla and Korn's whole-body synchrony (OSF pvgwe; used with the author's decision): per dyad, the observed
synchrony (results/movement_synchrony/interpersonal_session_synchrony.csv, as the ASD test) and the dyad's mean change
in PANAS positive affect, post minus pre (data/questionnaire_observations.csv, all of the dyad's participants with both).
Spearman's rho (Pearson on average ranks), over all dyads and within the non-autistic dyads.

Writes TTLib/Books/SocialScience/Rapport.lean (judged in RapportJudge.lean). Moves data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import csv
import datetime
from collections import defaultdict
from pathlib import Path

import numpy as np
from scipy.stats import spearmanr

U = Path(__file__).resolve().parents[3]
D = U / "bld" / "data" / "wholebody"
OUT = U / "TTLib" / "Books" / "SocialScience" / "Rapport.lean"


def main():
    sync, kind = {}, {}
    for r in csv.DictReader(open(D / "interpersonal_session_synchrony.csv", encoding="utf-8")):
        if r["analysis_variant"] == "observed":
            sync[r["session_id"]] = float(r["mean_interpersonal_z"])
            kind[r["session_id"]] = r["dyad_type"]
    times = defaultdict(dict)
    for r in csv.DictReader(open(D / "questionnaire_observations.csv", encoding="utf-8")):
        if r["panas_pos"].strip():
            times[(r["session_id"], r["participant_id"])][r["time"].strip().lower()] = float(r["panas_pos"])
    labels = sorted({t for v in times.values() for t in v})
    print("time labels:", labels)
    pre, post = ("pre", "post") if {"pre", "post"} <= set(labels) else (labels[0], labels[-1])
    change = defaultdict(list)
    for (sid, _), v in times.items():
        if pre in v and post in v:
            change[sid].append(v[post] - v[pre])
    dyads = [(sid, kind[sid], sync[sid], float(np.mean(change[sid]))) for sid in sorted(sync) if change.get(sid)]
    rho_all = float(spearmanr([d[2] for d in dyads], [d[3] for d in dyads]).statistic)
    nt = [d for d in dyads if d[1] == "NT-NT"]
    rho_nt = float(spearmanr([d[2] for d in nt], [d[3] for d in nt]).statistic)
    print(f"{len(dyads)} dyads; rho all {rho_all:.3f}; rho NT-NT ({len(nt)}) {rho_nt:.3f}")
    q = lambda x: round(1000 * x) + 1000
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Social Science: synchrony and rapport, the record (ISS-176), written by books/T-Theory/social-science/synchrony_affect.py on {datetime.date.today()}

Schnitzler, Perla and Korn's whole-body synchrony and PANAS positive affect ({pre} and {post}): Spearman's rho between
the dyad's synchrony and its mean change in positive affect, over {len(dyads)} dyads and within the {len(nt)}
non-autistic ones; in thousandths, plus 1000 (so 1000 is zero). Registered before the questionnaire values were read
(ISSUES.md, ISS-176, commit 51a4e1d2); judged in `RapportJudge`. Generated: do not edit.
-/

namespace TTLib.Books.SocialScience.Rapport

def dyads : Nat := {len(dyads)}
def rhoAll : Nat := {q(rho_all)}
def rhoNonAutistic : Nat := {q(rho_nt)}

end TTLib.Books.SocialScience.Rapport
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
