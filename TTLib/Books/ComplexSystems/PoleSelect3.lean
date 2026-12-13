/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the pole selection rule, its record (ISS-176), written by books/T-Theory/complex-systems/pole_selection.py on 2026-12-13

Per network (oregon1_010331): its name, N, 1/lambda_B (the first pole) and 1/lambda_s (the first real pole
of the non-backtracking matrix whose eigenvector's node marginal has participation at least 0.05 N; 0 if none among
the 50 of largest real part), in ten-thousandths, and that pole's participation. Registered before any eigenvector
beyond the first was computed (ISSUES.md, ISS-176, commit fd61e226); judged in `PoleSelect3Judge`. Generated: do not
edit.
-/

namespace TTLib.Books.ComplexSystems.PoleSelect3

/-- One network: its name, N, the first pole's threshold, the spanning pole's threshold, its participation. -/
structure Net where
  name : String
  n : Nat
  first : Nat
  spanning : Nat
  pr : Nat
  deriving Repr, Inhabited

def nets : List Net :=
  [⟨"oregon", 10670, 216, 1640, 565⟩]

end TTLib.Books.ComplexSystems.PoleSelect3
