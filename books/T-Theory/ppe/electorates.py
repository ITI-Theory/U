"""Do real electorates cycle? (ISS-176, PPE, V1-V3; registered before any ballot was read.)

PrefLib (Mattei and Walsh; github.com/PrefLib/PrefLib-Data, the new format), the sixteen datasets of real ranked-ballot
elections: 00001 irish, 00002 debian, 00005 burlington, 00007 ers, 00008 glasgow, 00016 aspen, 00017 berkley,
00018 minneapolis, 00019 oakland, 00020 pierce, 00021 sf, 00022 sl, 00023 takomapark, 00030 uklabor, 00031 vermont,
00058 nswla. Every .soc and .soi file (complete and incomplete strict orders); .toc and .toi (with ties) left out and
counted. Elections with more than 30 alternatives left out (two Minneapolis files whose write-ins make 477 and
379; decided on sizes alone, before any result, disclosed). A ballot ranks a above b when it lists a before b, or lists a and not b. Per election: the number of
alternatives m, the pairwise counts N(a over b), and the Borda energies (the sum of rank positions, an unlisted
alternative at the mean of the positions left), times 2 to stay integral. Writes TTLib/Books/PPE/Electorates.lean
(judged in ElectoratesJudge.lean). Moves data; decides nothing. BLIND: prints counts only.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import json
import subprocess
from pathlib import Path

U = Path(__file__).resolve().parents[3]
CACHE = U / "bld" / "data" / "preflib"
OUT = U / "TTLib" / "Books" / "PPE" / "Electorates.lean"
SETS = ["00001 - irish", "00002 - debian", "00005 - burlington", "00007 - ers", "00008 - glasgow", "00016 - aspen",
        "00017 - berkley", "00018 - minneapolis", "00019 - oakland", "00020 - pierce", "00021 - sf", "00022 - sl",
        "00023 - takomapark", "00030 - uklabor", "00031 - vermont", "00058 - nswla"]
RAW = "https://raw.githubusercontent.com/PrefLib/PrefLib-Data/main/datasets/"
MAXALT = 30  # decided on sizes alone, before any result: two Minneapolis files count write-ins (477, 379)


def files(ds):
    out = subprocess.run(["gh", "api", f"repos/PrefLib/PrefLib-Data/contents/datasets/{ds.replace(' ', '%20')}"],
                         capture_output=True, text=True, check=True).stdout
    return [f["name"] for f in json.loads(out)]


def fetch(ds, name):
    path = CACHE / ds / name
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        url = RAW + ds.replace(" ", "%20") + "/" + name
        subprocess.run(["curl", "-s", "-L", "-o", str(path), url], check=True)
    return path.read_text(encoding="utf-8", errors="replace")


def parse(text):
    m = None
    ballots = []
    for line in text.splitlines():
        line = line.strip()
        if not line:
            continue
        if line.startswith("#"):
            if line.startswith("# NUMBER ALTERNATIVES:"):
                m = int(line.split(":")[1])
            continue
        count, order = line.split(":", 1)
        ranking = [int(a) for a in order.strip().split(",") if a.strip()]
        ballots.append((int(count), ranking))
    return m, ballots


def tally(m, ballots):
    n = [[0] * m for _ in range(m)]
    borda2 = [0] * m
    for c, r in ballots:
        pos = {a - 1: i for i, a in enumerate(r)}
        rest = m - len(r)
        unl2 = 2 * len(r) + rest - 1  # twice the mean of the positions len(r) .. m-1
        for a in range(m):
            borda2[a] += c * (2 * pos[a] if a in pos else unl2)
            for b in range(m):
                if a != b and a in pos and (b not in pos or pos[a] < pos[b]):
                    n[a][b] += c
    return n, borda2


def main():
    elections, skipped = [], 0
    for ds in SETS:
        for name in files(ds):
            ext = name.rsplit(".", 1)[-1]
            if ext in ("toc", "toi"):
                skipped += 1
                continue
            if ext not in ("soc", "soi"):
                continue
            m, ballots = parse(fetch(ds, name))
            if m is None or m < 3 or not ballots:
                continue
            if m > MAXALT:
                print("left out (alternatives):", ds, name, m)
                continue
            n, borda2 = tally(m, ballots)
            elections.append((f"{ds.split(' - ')[1]}/{name}", m, n, borda2))
    print(len(elections), "elections;", skipped, "files with ties left out;",
          "alternatives from", min(e[1] for e in elections), "to", max(e[1] for e in elections))
    rows = [f"(\"{k}\", {m}, [{', '.join('[' + ', '.join(map(str, r)) + ']' for r in n)}], [{', '.join(map(str, b))}])"
            for k, m, n, b in elections]
    parts = [rows[i:i + 20] for i in range(0, len(rows), 20)]
    typ = "String × Nat × List (List Nat) × List Nat"
    defs = "\n\n".join(f"def e{k} : List ({typ}) :=\n  [" + ",\n   ".join(p) + "]" for k, p in enumerate(parts))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: do real electorates cycle?, the record (ISS-176, V1-V3), written by books/T-Theory/ppe/electorates.py on
{datetime.date.today()}

PrefLib's real ranked-ballot elections (sixteen datasets; strict orders only): per election (file, alternatives,
pairwise counts N(a over b), Borda energies times 2). Generated: do not edit.
-/

namespace TTLib.Books.PPE.Electorates

{defs}

def elections : List ({typ}) :=
  {" ++ ".join(f"e{k}" for k in range(len(parts)))}

end TTLib.Books.PPE.Electorates
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
