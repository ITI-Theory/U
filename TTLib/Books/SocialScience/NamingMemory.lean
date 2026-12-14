/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Social Science: a naming game with finite memory, the record (ISS-176), written by
books/T-Theory/social-science/naming_memory.py on 2026-12-14

N = 24 agents, 100 rounds, 40 seeds; c*(M) for memory M = 1..16: the least number of committed agents (of
24) that tips the convention (13 if none up to 12). Registered in commit 8433de81; judged in
`NamingMemoryJudge`. Generated: do not edit.
-/

namespace TTLib.Books.SocialScience.NamingMemory

def agents : Nat := 24
def cstar : List Nat := [1, 1, 3, 3, 4, 4, 5, 5, 6, 6, 6, 6, 7, 7, 7, 7]

end TTLib.Books.SocialScience.NamingMemory
