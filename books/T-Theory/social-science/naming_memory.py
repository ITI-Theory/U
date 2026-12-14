"""Memory as the basin's depth: a naming game with finite memory (ISS-176, Social Science, C1-C3; registered in commit
8433de81 before this was written).

N = 24 agents, k committed (always the new name), the rest starting with the old name. Each round every agent is paired
at random once; each partner hears the other's name. An uncommitted agent remembers the last M names heard (initially M
old names) and says the most frequent (a tie: the most recent). 100 rounds; a run tips if at least half the uncommitted
say the new name at the end; k tips if at least half of 40 seeded runs tip; c*(M) = the least k in 1..12 that tips (13
if none). Writes TTLib/Books/SocialScience/NamingMemory.lean (judged in NamingMemoryJudge.lean). Simulates; decides
nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "SocialScience" / "NamingMemory.lean"
N, ROUNDS, SEEDS, KMAX, MMAX = 24, 100, 40, 12, 16


def says(mem, pos, M):
    c = mem.sum(axis=1)
    last = mem[np.arange(len(mem)), (pos - 1) % M]
    return np.where(2 * c > M, 1, np.where(2 * c < M, 0, last))


def run(M, k, rng):
    committed = np.zeros(N, bool)
    committed[:k] = True
    mem = np.zeros((N, M), np.int8)
    pos = 0
    for _ in range(ROUNDS):
        s = says(mem, pos, M)
        s[committed] = 1
        perm = rng.permutation(N)
        heard = np.empty(N, np.int8)
        heard[perm[0::2]] = s[perm[1::2]]
        heard[perm[1::2]] = s[perm[0::2]]
        mem[:, pos % M] = heard
        pos += 1
    s = says(mem, pos, M)
    return 2 * int(s[~committed].sum()) >= N - k


def main():
    cstar = []
    for M in range(1, MMAX + 1):
        c = KMAX + 1
        for k in range(1, KMAX + 1):
            tips = sum(run(M, k, np.random.default_rng(1000 * M + 100 * k + s)) for s in range(SEEDS))
            if 2 * tips >= SEEDS:
                c = k
                break
        cstar.append(c)
        print(f"M {M}: c* {c} ({100 * c / N:.0f}%)", flush=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Social Science: a naming game with finite memory, the record (ISS-176), written by
books/T-Theory/social-science/naming_memory.py on {datetime.date.today()}

N = {N} agents, {ROUNDS} rounds, {SEEDS} seeds; c*(M) for memory M = 1..{MMAX}: the least number of committed agents (of
{N}) that tips the convention ({KMAX + 1} if none up to {KMAX}). Registered in commit 8433de81; judged in
`NamingMemoryJudge`. Generated: do not edit.
-/

namespace TTLib.Books.SocialScience.NamingMemory

def agents : Nat := {N}
def cstar : List Nat := [{", ".join(map(str, cstar))}]

end TTLib.Books.SocialScience.NamingMemory
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
