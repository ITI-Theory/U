"""Complex Systems: the pole selection rule (ISS-176; registered in commit 2d83d02d before any eigenvector beyond the first
was computed; the rule proposed after both thresholds were seen).

On ca-GrQc and p2p-Gnutella08: the 50 eigenvalues of largest real part of the non-backtracking matrix, the real ones in
decreasing order; for each, the participation ratio of its eigenvector's node marginal; the spanning pole is the first
with PR at least 0.05 N. Writes TTLib/Books/ComplexSystems/PoleSelect.lean (judged in PoleSelectJudge.lean). Moves
data; decides nothing.

Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
"""
import datetime
import sys
from pathlib import Path

import numpy as np
import scipy.sparse as sp
from scipy.sparse.linalg import eigs

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pole_network as pn  # noqa: E402

# the two networks of the rule (registered 2d83d02d), or the third, its real test (argument oregon; fd61e226)
THIRD = len(sys.argv) > 1 and sys.argv[1] == "oregon"
NAME = "PoleSelect3" if THIRD else "PoleSelect"
OUT = pn.U / "TTLib" / "Books" / "ComplexSystems" / f"{NAME}.lean"
NETS = [("oregon", "oregon1_010331.txt.gz")] if THIRD else [("grqc", "ca-GrQc.txt.gz"), ("gnutella", "p2p-Gnutella08.txt.gz")]


def poles(a, k=50):
    n = a.shape[0]
    deg = np.asarray(a.sum(axis=1)).ravel()
    d, i = sp.diags(deg), sp.identity(n, format="csr")
    m = sp.bmat([[a, i - d], [i, None]], format="csr").astype(float)
    vals, vecs = eigs(m, k=k, which="LR", tol=1e-8, maxiter=20000)
    order = np.argsort(-vals.real)
    out = []
    for j in order:
        lam = vals[j]
        if abs(lam.imag) > 1e-8 * abs(lam):
            continue
        w = np.abs(vecs[:n, j]) ** 2
        out.append((float(lam.real), float(w.sum() ** 2 / np.sum(w ** 2))))
    return n, out


def main():
    rows = []
    for name, file in NETS:
        pn.DATA = pn.U / "bld" / "complex" / file
        a = pn.load()
        n, ps = poles(a)
        first = ps[0][0]
        span = next(((lam, pr) for lam, pr in ps if pr >= 0.05 * n), None)
        for lam, pr in ps[:8]:
            print(f"{name}: lambda {lam:.3f} (1/lambda {1 / lam:.4f}) PR {pr:.0f} of {n}", flush=True)
        if span:
            print(f"{name}: spanning pole 1/lambda_s {1 / span[0]:.4f} (PR {span[1]:.0f}), first pole 1/lambda_B {1 / first:.4f}",
                  flush=True)
        rows.append((name, n, first, span))
    body = ",\n".join(
        f'   ⟨"{name}", {n}, {round(1e4 / first)}, {round(1e4 / span[0]) if span else 0}, {round(span[1]) if span else 0}⟩'
        for name, n, first, span in rows)
    lean = f'''/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the pole selection rule, its record (ISS-176), written by books/T-Theory/complex-systems/pole_selection.py on {datetime.date.today()}

Per network ({'oregon1_010331' if THIRD else 'ca-GrQc, p2p-Gnutella08'}): its name, N, 1/lambda_B (the first pole) and 1/lambda_s (the first real pole
of the non-backtracking matrix whose eigenvector's node marginal has participation at least 0.05 N; 0 if none among
the 50 of largest real part), in ten-thousandths, and that pole's participation. Registered before any eigenvector
beyond the first was computed (ISSUES.md, ISS-176, commit {'fd61e226' if THIRD else '2d83d02d'}); judged in `{NAME}Judge`. Generated: do not
edit.
-/

namespace TTLib.Books.ComplexSystems.{NAME}

/-- One network: its name, N, the first pole's threshold, the spanning pole's threshold, its participation. -/
structure Net where
  name : String
  n : Nat
  first : Nat
  spanning : Nat
  pr : Nat
  deriving Repr, Inhabited

def nets : List Net :=
  [{body.lstrip()}]

end TTLib.Books.ComplexSystems.{NAME}
'''
    OUT.write_text(lean, encoding="utf-8", newline="\n")
    print("wrote", OUT)


if __name__ == "__main__":
    main()
