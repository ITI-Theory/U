"""The common drive and the coupling (ISS-176, Complex Systems; registered in commit ec605a2e before any code).

N = 400 phase oscillators, natural frequencies normal (mean 0, sd 1) in the drive's rotating frame:
dtheta_i/dt = omega_i + K r sin(psi - theta_i) - F sin(theta_i) (TTLib's `forced-kuramoto`). RK4, dt 0.05, to t = 200
from uniform random phases; R the mean of r over t 100-200. K = 0, 0.2, ..., 4.0; F = 0, 0.25, 0.5, 1.0; seeds 0-9.

Writes TTLib/Books/ComplexSystems/Drive.lean (judged in DriveJudge.lean). Moves data; decides nothing: the medians and
thresholds are Lean's.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
from pathlib import Path

import numpy as np

U = Path(__file__).resolve().parents[3]
OUT = U / "TTLib" / "Books" / "ComplexSystems" / "Drive.lean"
N, DT, T, SEEDS = 400, 0.05, 200.0, 10
KS = [round(0.2 * i, 1) for i in range(21)]
FS = [0.0, 0.25, 0.5, 1.0]


def run(K, F, seed):
    rng = np.random.default_rng(seed)
    omega = rng.normal(0.0, 1.0, N)
    theta = rng.uniform(-np.pi, np.pi, N)

    def f(th):
        z = np.exp(1j * th).mean()
        return omega + K * abs(z) * np.sin(np.angle(z) - th) - F * np.sin(th)

    steps = int(round(T / DT))
    rs = []
    for s in range(steps):
        k1 = f(theta)
        k2 = f(theta + DT / 2 * k1)
        k3 = f(theta + DT / 2 * k2)
        k4 = f(theta + DT * k3)
        theta = theta + DT / 6 * (k1 + 2 * k2 + 2 * k3 + k4)
        if (s + 1) * DT > T / 2:
            rs.append(abs(np.exp(1j * theta).mean()))
    return int(round(1000 * float(np.mean(rs))))


def main():
    rows = []
    for F in FS:
        for K in KS:
            rr = [run(K, F, s) for s in range(SEEDS)]
            print(f"F {F} K {K}: median R {np.median(rr) / 1000:.3f}", flush=True)
            rows.append((F, K, rr))
    body = ",\n   ".join(f"⟨{round(1000 * F)}, {round(1000 * K)}, {rr}⟩" for F, K, rr in rows)
    OUT.write_text(f"""/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the common drive and the coupling, the record (ISS-176), written by books/T-Theory/complex-systems/kuramoto_drive.py on {datetime.date.today()}

{N} phase oscillators (TTLib's `forced-kuramoto`), own frequencies normal (sd 1), RK4 at {DT} to t = {T:g}; each cell the
drive F and coupling K (thousandths) and its {SEEDS} seeds' R (thousandths), the mean order over t {T / 2:g}-{T:g}.
Registered before any code (ISSUES.md, ISS-176, commit ec605a2e); judged in `DriveJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.Drive

structure Cell where
  drive : Nat
  coupling : Nat
  orders : List Nat
  deriving Repr, Inhabited

def cells : List Cell :=
  [{body}]

end TTLib.Books.ComplexSystems.Drive
""", encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
