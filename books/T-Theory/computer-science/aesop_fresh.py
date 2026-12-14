"""Does a proof-search rule set generalise? (ISS-176, Computer Science, AG1-AG2; registered in commit c3109b6e before any
run.)

Writes TTLib/Tools/AesopFresh.lean: the twelve fresh obligations, each tried with `aesop (rule_sets := [Shapes])` (the
rule set frozen at commit 742bc6d2) and with bare `aesop`, a failed attempt falling back to `sorry` so the file always
compiles. Runs it with `lake env lean` and reads which examples Lean reports as using `sorry`. Writes
TTLib/Books/ComputerScience/AesopFresh.lean (judged in AesopFreshJudge.lean). Runs a proof search; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import re
import subprocess
from pathlib import Path

U = Path(__file__).resolve().parents[3]
LEAN = U / "TTLib" / "Tools" / "AesopFresh.lean"
OUT = U / "TTLib" / "Books" / "ComputerScience" / "AesopFresh.lean"

OBLIGATIONS = [
    "(K d : ℝ) : (locking K).margin d < 0 ↔ d < (locking K).critical",
    "(K d : ℝ) : 0 < (locking K).margin d ↔ (locking K).critical < d",
    "(a c2 v : ℝ) (ha : 0 < a) (hc : 0 < c2) : 2 * v * c2 - a < 0 ↔ v < a / (2 * c2)",
    "(a c2 v : ℝ) (ha : 0 < a) (hc : 0 < c2) : 0 < 2 * v * c2 - a ↔ a / (2 * c2) < v",
    "(dS dR g : ℝ) : relayStable dS dR g false ↔ g < dR",
    "(dS dR g : ℝ) : relayStable dS dR g true ↔ dS < g",
    "(a b b' : ℚ) (ha : 0 < a) (hb : 0 < b) (h : b < b') : a / (a + b') < a / (a + b)",
    "{Ω : Type} [Fintype Ω] (m : EquityDefaultSwap.Market Ω) (T : ℕ) : Antitone (fun b => EquityDefaultSwap.annuity m b T)",
    ": MonotoneAlong id SomaField.Universal.characteristicLength",
    "(c d : Polyvagal.Cue) (e : Polyvagal.threat c = Polyvagal.threat d) : "
    "Polyvagal.neuroception c = Polyvagal.neuroception d",
    "{O : Type} (s : Proportionality.Scale O Nat) (k : Nat) (h : Proportionality.LimitedWeight s k) (a : O) (r : Nat) : "
    "s.severity a r ≤ s.severity a k",
    "(c : ℚ) (h : 1 / 2 < c) (h1 : c < 1) : Conventions.maj1 c < Conventions.maj5 c",
]
TACTICS = {"rules": "aesop (rule_sets := [Shapes])", "bare": "aesop"}


def write_lean():
    lines = ["/-", "Copyright (c) 2026 Alistair Johnson. All rights reserved.",
             "Released under Apache 2.0 license as described in the file LICENSE-APACHE.", "Authors: Alistair Johnson",
             "-/", "import TTLib.Theories.Shapes", "",
             "/-! The twelve fresh obligations of AG1-AG2 (ISS-176; registered in commit c3109b6e), each tried with the",
             "frozen rule set and bare; written by books/T-Theory/computer-science/aesop_fresh.py. A failed attempt falls",
             "back to `sorry`, so this file always compiles and its `sorry` warnings are the misses. -/", "",
             "open TTLib TTLib.Shapes TTLib.Theories TTLib.Theories.Shapes", ""]
    where = {}
    for mode, tac in TACTICS.items():
        for i, ob in enumerate(OBLIGATIONS, 1):
            where[len(lines) + 1] = (mode, i)
            lines.append(f"example {ob} := by first | ({tac}; done) | sorry")
    LEAN.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    return where


def main():
    where = write_lean()
    r = subprocess.run(["lake", "env", "lean", str(LEAN.relative_to(U))], cwd=U, capture_output=True, text=True,
                       encoding="utf-8", errors="replace")
    out = r.stdout + r.stderr
    missed = {where[int(m)] for m in re.findall(r"AesopFresh\.lean:(\d+):\d+: warning: declaration uses [`']sorry[`']", out)
              if int(m) in where}
    errors = re.findall(r"AesopFresh\.lean:\d+:\d+: error", out)
    assert not errors, out[-2000:]
    closed = {mode: [i for i in range(1, len(OBLIGATIONS) + 1) if (mode, i) not in missed] for mode in TACTICS}
    for mode in TACTICS:
        print(f"{mode}: {len(closed[mode])} of {len(OBLIGATIONS)} closed: {closed[mode]}")
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: does a proof-search rule set generalise? The record (ISS-176), written by
books/T-Theory/computer-science/aesop_fresh.py on {datetime.date.today()}

The twelve fresh obligations of TTLib/Tools/AesopFresh.lean: which closed with the frozen `Shapes` rule set and which
with bare Aesop (numbers 1-12, as registered). Registered in commit c3109b6e; judged in `AesopFreshJudge`. Generated:
do not edit.
-/

namespace TTLib.Books.ComputerScience.AesopFresh

def obligations : Nat := {len(OBLIGATIONS)}
def closedWithRules : List Nat := {closed["rules"]}
def closedBare : List Nat := {closed["bare"]}

end TTLib.Books.ComputerScience.AesopFresh
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
