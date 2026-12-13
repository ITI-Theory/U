/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Complex Systems: the propagator, not the pole, its record (ISS-176), written by books/T-Theory/complex-systems/pole_mp.py on 2026-12-13

Karrer, Newman and Zdeborova's message passing and the configuration model's share, at each network's recorded T_sim
and 2 T_sim, beside the simulated giant shares recorded by pole_network.py; and message passing at 0.9/lambda_B.
Registered before any code (ISSUES.md, ISS-176, commits ad9b6799 and 25ca2265); judged in `PoleMPJudge`. Shares in
ten-thousandths; the share below the pole in millionths. Generated: do not edit.
-/

namespace TTLib.Books.ComplexSystems.PoleMP

structure Net where
  name : String
  simAt : Nat
  mpAt : Nat
  cmAt : Nat
  simTwice : Nat
  mpTwice : Nat
  cmTwice : Nat
  mpBelow : Nat
  deriving Repr, Inhabited

def nets : List Net :=
  [⟨"grqc", 1234, 1937, 3270, 4522, 5055, 5966, 0⟩,
   ⟨"gnutella", 1365, 1372, 1837, 4785, 4777, 4920, 0⟩,
   ⟨"oregon", 143, 117, 251, 623, 628, 573, 0⟩]

end TTLib.Books.ComplexSystems.PoleMP
