"""The cost of a certificate check (ISS-176, Computer Science, CC1-CC3; registered in commit 81e01339 before the runs).

The learned-fear chain (TTLib.Theories.LimbicChains.loss), links from entry 100, k in {6, 12, 24, 48}. (a) ONE: one
theorem deciding BoxChain.chainCheck on links 100..100+k. (b) SPLIT: k/3 theorems of 3 links each. A baseline file
(the imports, a trivial decide). Wall time of `lake env lean`, one Lean process at a time, best of 2; cost = time -
baseline, floored at 0.5 s. Slopes: least squares of log cost on log k. Writes TTLib/Books/ComputerScience/CertCost.lean
(judged in CertCostJudge.lean) and the run's log beside the scratch files (bld/certcost/run.log). Moves data and
computes the slopes; the comparisons are decided in Lean.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import subprocess
import time
from pathlib import Path

U = Path(__file__).resolve().parents[3]
DIR = U / "bld" / "certcost"
OUT = U / "TTLib" / "Books" / "ComputerScience" / "CertCost.lean"
KS = [6, 12, 24, 48]
START = 100
HEAD = """import TTLib.Theories.BoxChain
import TTLib.Theories.LimbicChains
open TTLib.Theories TTLib.Theories.BoxChain
set_option maxHeartbeats 0
"""


def seg(i, links):
    return (f"chainCheck lossBias (((LimbicChains.loss.drop {i}).take ({links} + 1)).map ofPacked) = true := by\n"
            "  decide +kernel\n")


def files():
    DIR.mkdir(parents=True, exist_ok=True)
    out = {"base": HEAD + "example : (1 : Nat) + 1 = 2 := by decide\n"}
    for k in KS:
        out[f"one{k}"] = HEAD + "theorem t : " + seg(START, k)
        out[f"split{k}"] = HEAD + "".join(f"theorem t{j} : " + seg(START + 3 * j, 3) for j in range(k // 3))
    for name, text in out.items():
        (DIR / f"{name}.lean").write_text(text, encoding="utf-8", newline="\n")
    return list(out)


def timed(name, log):
    t0 = time.perf_counter()
    r = subprocess.run(["lake", "env", "lean", str(DIR / f"{name}.lean")], cwd=U, capture_output=True, text=True)
    dt = time.perf_counter() - t0
    bad = [l for l in (r.stdout + r.stderr).splitlines() if "error" in l]
    log.write(f"{name} {dt:.2f} s rc={r.returncode} {' | '.join(bad[:2])}\n")
    log.flush()
    if r.returncode != 0:
        raise SystemExit(f"{name} failed: {bad[:3]}")
    return dt


def slope(ks, cs):
    xs, ys = [math.log(k) for k in ks], [math.log(c) for c in cs]
    mx, my = sum(xs) / len(xs), sum(ys) / len(ys)
    return sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs)


def main():
    names = files()
    best = {n: float("inf") for n in names}
    with open(DIR / "run.log", "w", encoding="utf-8", newline="\n") as log:
        log.write(f"run {datetime.datetime.now():%Y-%m-%d %H:%M}\n")
        for rep in range(2):
            for n in names:
                best[n] = min(best[n], timed(n, log))
                print(f"rep {rep} {n}: {best[n]:.1f} s", flush=True)
    base = best["base"]
    one = [max(best[f"one{k}"] - base, 0.5) for k in KS]
    split = [max(best[f"split{k}"] - base, 0.5) for k in KS]
    so, ss = slope(KS, one), slope(KS, split)
    print(f"base {base:.1f} s; one {[round(c, 1) for c in one]}; split {[round(c, 1) for c in split]}")
    print(f"CC1 slope(one) {so:.3f}; CC2 slope(split) {ss:.3f}; CC3 split48 {split[-1]:.1f} vs one48 {one[-1]:.1f}")
    rows = ",\n   ".join(f"⟨{k}, {round(1000 * o)}, {round(1000 * s)}⟩" for k, o, s in zip(KS, one, split))
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the cost of a certificate check, the record (ISS-176), written by
books/T-Theory/computer-science/certificate_cost.py on {datetime.date.today()}

The learned-fear chain from entry {START}: k links checked in one theorem (one) or in k/3 theorems of three links
(split). Per k: the cost over the baseline ({round(1000 * base)} ms) in milliseconds, best of 2, floored at 500; the
least-squares slopes of log cost on log k (thousandths). Registered in commit 81e01339; judged in `CertCostJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.CertCost

structure Size where
  k : Nat
  oneMs : Int
  splitMs : Int
  deriving Repr

def sizes : List Size :=
  [{rows}]

def slopeOne : Int := {round(1000 * so)}
def slopeSplit : Int := {round(1000 * ss)}

end TTLib.Books.ComputerScience.CertCost
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
