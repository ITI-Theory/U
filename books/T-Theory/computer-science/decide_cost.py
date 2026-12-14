"""The cost of judging a law by its theory (ISS-176, Computer Science; registered in commit 038bd3e1 before any code).

Synthetic monotone tables (levels n in {16, 32, 64, 128}, six categories; the minimum at level a, category r is
7 a + 3 r + 1, a closed form so that reading a cell costs the same at every size and the measurement is of the
predicate's quantifiers, not of list indexing). Each table is decided in its own Lean file, importing
TTLib.Theories.Proportionality: (a) the theory's own predicate `Ordinal` on the table as a `Scale (Fin n) (Fin 6)`
(all pairs), (b) the adjacent paraphrase (each level against the next), both by `decide +kernel`; a baseline file
(the import, a trivial decide). Wall time of `lake env lean`, one process at a time, best of 2; cost = time - baseline,
in milliseconds. Writes TTLib/Books/ComputerScience/DecideCost.lean (judged in DecideCostJudge.lean). Measures;
decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import math
import subprocess
import sys
import time
from pathlib import Path

U = Path(__file__).resolve().parents[3]
WORK = U / "bld" / "decide_cost"
OUT = U / "TTLib" / "Books" / "ComputerScience" / "DecideCost.lean"
SIZES = [16, 32, 64, 128]
HEAD = "import TTLib.Theories.Proportionality\nopen TTLib.Theories.Proportionality\n\n"


def scale(n):
    return (f"def sc : Scale (Fin {n}) (Fin 6) where\n  seriousness a := a.val\n"
            f"  severity a r := 7 * a.val + 3 * r.val + 1\n\n")


def full(n):
    return HEAD + scale(n) + ("instance : Decidable (Ordinal sc) := by\n  unfold Ordinal RankOrdered; infer_instance\n\n"
                              "theorem t : Ordinal sc := by decide +kernel\n")


def adjacent(n):
    return HEAD + scale(n) + (f"def adj : Bool := (List.range {n - 1}).all fun i => (List.range 6).all fun r =>\n"
                              f"  decide (7 * i + 3 * r + 1 ≤ 7 * (i + 1) + 3 * r + 1)\n\n"
                              "theorem t : adj = true := by decide +kernel\n")


def baseline():
    return HEAD + "theorem t : (2 : Nat) + 2 = 4 := by decide\n"


def timed(name, text):
    f = WORK / f"{name}.lean"
    f.write_text(text, encoding="utf-8", newline="\n")
    best = None
    for _ in range(2):
        t0 = time.perf_counter()
        r = subprocess.run(["lake", "env", "lean", str(f)], cwd=U, capture_output=True, text=True)
        dt = time.perf_counter() - t0
        out = (r.stdout + r.stderr).strip().splitlines()
        errs = [l for l in out if "error" in l]
        if r.returncode != 0 or errs:
            raise SystemExit(f"{name} failed: {errs[:3] or out[-3:]}")
        best = dt if best is None else min(best, dt)
    print(f"{name:12} {best:8.2f} s", flush=True)
    return best


def main():
    WORK.mkdir(parents=True, exist_ok=True)
    if len(sys.argv) > 2 and sys.argv[1] == "--from-log":
        # the times a measuring run printed (its log), so a record can be rewritten without measuring again
        logged = {l.split()[0]: float(l.split()[1]) for l in open(sys.argv[2], encoding="utf-8") if l.strip().endswith(" s")}
        get = lambda name, _text: logged[name]
        src = f" Times from the measuring run's log ({Path(sys.argv[2]).name}), the registered first run."
    else:
        get = timed
        src = ""
    base = get("baseline", baseline())
    rows = []
    for n in SIZES:
        a = get(f"full_{n}", full(n))
        b = get(f"adjacent_{n}", adjacent(n))
        rows.append((n, round(1000 * (a - base)), round(1000 * (b - base))))
    def slope(col):
        pts = [(math.log(r[0]), r[col]) for r in rows]
        if any(c <= 0 for _, c in pts):
            return "none"
        xs, ys = [x for x, _ in pts], [math.log(c) for _, c in pts]
        mx, my = sum(xs) / len(xs), sum(ys) / len(ys)
        return f"some {round(1000 * sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs))}"
    sf, sa = slope(1), slope(2)
    print("slopes (x1000):", sf, sa, flush=True)
    body = ",\n   ".join(f"⟨{n}, {a}, {b}⟩" for n, a, b in rows)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the cost of judging a law by its theory, the record (ISS-176), written by
books/T-Theory/computer-science/decide_cost.py on {datetime.date.today()}

Synthetic monotone tables of n levels by 6 categories, decided by `decide +kernel` in `lake env lean`: (a) the theory's
own `Ordinal` (all pairs), (b) the adjacent paraphrase. Per n: the cost over the baseline ({round(1000 * base)} ms) in
milliseconds, best of 2; the least-squares slopes of log cost on log n (thousandths; none if a cost is not positive,
the log undefined).{src} Registered in commit 038bd3e1; judged in `DecideCostJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.DecideCost

structure Size where
  n : Nat
  fullMs : Int
  adjacentMs : Int
  deriving Repr

def sizes : List Size :=
  [{body}]

def slopeFull : Option Int := {sf}
def slopeAdjacent : Option Int := {sa}

end TTLib.Books.ComputerScience.DecideCost
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


PROFILE_OUT = U / "TTLib" / "Books" / "ComputerScience" / "DecideProfile.lean"
PROFILE_SIZES = [32, 64, 128, 256]


def profiled(name, text):
    """Lean's own measure: the cumulative "type checking" time the profiler prints for the file (seconds)."""
    text = text.replace("theorem t :", "set_option profiler true in\nset_option profiler.threshold 0 in\ntheorem t :")
    f = WORK / f"prof_{name}.lean"
    f.write_text(text, encoding="utf-8", newline="\n")
    best = None
    for _ in range(2):
        r = subprocess.run(["lake", "env", "lean", str(f)], cwd=U, capture_output=True, text=True)
        out = r.stdout + r.stderr
        line = [l for l in out.splitlines() if l.strip().startswith("type checking ") and "took" not in l]
        if r.returncode != 0 or not line:
            raise SystemExit(f"{name} failed: {out[-300:]}")
        v = line[0].split()[-1]
        sec = float(v[:-2]) / 1000 if v.endswith("ms") else float(v[:-1])
        best = sec if best is None else min(best, sec)
    print(f"{name:12} type checking {best:8.3f} s", flush=True)
    return best


def profile():
    WORK.mkdir(parents=True, exist_ok=True)
    rows = [(n, round(1000 * profiled(f"full_{n}", full(n))), round(1000 * profiled(f"adjacent_{n}", adjacent(n))))
            for n in PROFILE_SIZES]

    def slope(col):
        if any(r[col] <= 0 for r in rows):
            return "none"
        xs = [math.log(r[0]) for r in rows]
        ys = [math.log(r[col]) for r in rows]
        mx, my = sum(xs) / len(xs), sum(ys) / len(ys)
        return f"some {round(1000 * sum((x - mx) * (y - my) for x, y in zip(xs, ys)) / sum((x - mx) ** 2 for x in xs))}"
    sf, sa = slope(1), slope(2)
    print("slopes (x1000):", sf, sa, flush=True)
    body = ",\n   ".join(f"⟨{n}, {a}, {b}⟩" for n, a, b in rows)
    PROFILE_OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the cost of judging a law by its theory, measured inside Lean, the record (ISS-176), written by
books/T-Theory/computer-science/decide_cost.py --profile on {datetime.date.today()}

The same synthetic tables; per n, Lean's profiler's cumulative "type checking" time for the file (milliseconds, best
of 2): the theory's own `Ordinal`, the adjacent check; the slopes of log time on log n (thousandths). Registered in
commit dddbc5f7; judged in `DecideCostJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.DecideProfile

def sizes : List (Nat × Int × Int) :=
  [{body}]

def slopeFull : Option Int := {sf}
def slopeAdjacent : Option Int := {sa}

end TTLib.Books.ComputerScience.DecideProfile
""", encoding="utf-8", newline="\n")
    print("wrote", PROFILE_OUT)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--profile":
        profile()
    else:
        main()
