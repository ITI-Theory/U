/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: the tall thin barrier, its record (ISS-176), written by books/T-Theory/computer-science/spike_barrier.py on 2026-12-13

Farhi, Goldstone and Gutmann's spike: cost f(w) = w plus sqrt(n) at w = n/4 (thin, kind 0) or on every w with
|w - n/4| < sqrt(n)/2 (wide, kind 1). Per landscape: the kind, n, the spike's width (weights), the quantum adiabatic
minimum gap in the symmetric subspace (units of 1e-15) and where (s, millionths), the thermal (Metropolis) expected
steps from w = n/2 to w = 0 at the best fixed temperature and that temperature (millionths), and the most local minima
the semiclassical energy has at any s. Registered before any code was written (ISSUES.md, ISS-176, commit 8face325);
judged in `SpikeJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.Spike

/-- One landscape. -/
structure Row where
  kind : Nat
  n : Nat
  width : Nat
  gap : Nat
  sAt : Nat
  tau : Nat
  temp : Nat
  minima : Nat
  deriving Repr, Inhabited

def rows : List Row :=
  [⟨0, 16, 1, 479741799247119, 377212, 980, 990409, 1⟩,
   ⟨0, 32, 1, 480970367975496, 371875, 21745, 772035, 1⟩,
   ⟨0, 64, 1, 481651564689294, 369023, 2717149, 644924, 1⟩,
   ⟨0, 128, 1, 482010766499165, 367543, 5274249495, 553860, 1⟩,
   ⟨0, 256, 1, 482195286591818, 366789, 793524154721048, 489002, 1⟩,
   ⟨0, 512, 1, 482288812490481, 366409, 101469661852913197121536, 437756, 1⟩,
   ⟨1, 16, 3, 233680410833211, 373390, 1149, 1061363, 2⟩,
   ⟨1, 32, 5, 113813716599687, 370701, 20830, 838873, 2⟩,
   ⟨1, 64, 7, 54132555472068, 368591, 2660648, 653911, 2⟩,
   ⟨1, 128, 11, 14945648131899, 367841, 5317586269, 553860, 2⟩,
   ⟨1, 256, 15, 5135555543035, 366954, 819209722678606, 489002, 2⟩,
   ⟨1, 512, 23, 785748906154, 366605, 104024612958319260205056, 437756, 2⟩]

end TTLib.Books.ComputerScience.Spike
