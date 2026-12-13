/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Combinatorics.SimpleGraph.CycleGraph
import Mathlib.Combinatorics.SimpleGraph.LapMatrix
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Tactic
import TTLib.Core.Claims
import TTLib.Books.FormalMathematics.Green

/-!
# Formal Mathematics: the network's Green function, from Mathlib (ISS-176)

The programme's propagator on a network is the inverse of the graph Laplacian plus a mass, `(L + k²)⁻¹` (the Complex
Systems volume's pole test used it on a collaboration network). Mathlib has the Laplacian of any finite simple graph
(`SimpleGraph.lapMatrix`) and proves it positive semidefinite. Proved here, from that:

* for every finite graph and every `k² > 0`, `L + k²` is positive definite, so it has a Green matrix `G` with
  `(L + k²) G = 1 = G (L + k²)` (`netGreen`);
* with no mass there is none: the Laplacian of a non-empty graph is singular (`massless_no_green`), the discrete
  face of the Complex Systems volume's massless flock;
* the ring operator of `Green` is Mathlib's cycle graph's Laplacian plus `k²` (`ring_is_cycle`), so the earlier
  chapter's hand-built Gershgorin proof is one case of this one.
-/

namespace TTLib.Books.FormalMathematics.Network

open TTLib Matrix

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- The massive network operator: the graph Laplacian plus `k²`. -/
noncomputable def netOp (G : SimpleGraph V) [DecidableRel G.Adj] (k2 : ℝ) : Matrix V V ℝ :=
  G.lapMatrix ℝ + k2 • 1

theorem netOp_posDef (G : SimpleGraph V) [DecidableRel G.Adj] {k2 : ℝ} (hk : 0 < k2) : (netOp G k2).PosDef := by
  unfold netOp
  rw [add_comm]
  exact (PosDef.one.smul hk).add_posSemidef (SimpleGraph.posSemidef_lapMatrix (R := ℝ) (G := G))

theorem netGreen (G : SimpleGraph V) [DecidableRel G.Adj] {k2 : ℝ} (hk : 0 < k2) :
    ∃ Gr : Matrix V V ℝ, netOp G k2 * Gr = 1 ∧ Gr * netOp G k2 = 1 := by
  have hu := (Matrix.isUnit_iff_isUnit_det _).mp (netOp_posDef G hk).isUnit
  exact ⟨(netOp G k2)⁻¹, mul_nonsing_inv _ hu, nonsing_inv_mul _ hu⟩

theorem massless_no_green (G : SimpleGraph V) [DecidableRel G.Adj] [Nonempty V] :
    ¬ ∃ Gr : Matrix V V ℝ, G.lapMatrix ℝ * Gr = 1 := by
  rintro ⟨Gr, h⟩
  have := congrArg det h
  rw [det_mul, G.det_lapMatrix_eq_zero, zero_mul, det_one] at this
  exact zero_ne_one this

theorem ne_add_one_add_one {n : ℕ} (i : Fin (n + 3)) : i ≠ i + 1 + 1 := by
  intro h
  have h' : (1 + 1 : Fin (n + 3)) = 0 := by
    have := congrArg (· - i) h.symm
    simpa [add_assoc] using this
  have h2 : (1 + 1 : Fin (n + 3)).val = 0 := by rw [h']; rfl
  rw [Fin.val_add, Fin.val_one', Nat.mod_eq_of_lt (by omega : 1 < n + 3),
    Nat.mod_eq_of_lt (by omega : 1 + 1 < n + 3)] at h2
  omega

theorem ring_is_cycle (n : ℕ) (k2 : ℝ) :
    Green.ringOp (n + 3) k2 = netOp (SimpleGraph.cycleGraph (n + 3)) k2 := by
  ext i j
  simp only [Green.ringOp, netOp, SimpleGraph.lapMatrix, SimpleGraph.degMatrix, Matrix.add_apply, Matrix.sub_apply,
    Matrix.smul_apply, Matrix.one_apply, Matrix.diagonal_apply, SimpleGraph.adjMatrix_apply,
    SimpleGraph.cycleGraph_degree_three_le, SimpleGraph.cycleGraph_adj, smul_eq_mul]
  by_cases hij : i = j
  · subst hij
    have h1 : ¬ (i = i + 1) := by
      intro h
      have : (1 : Fin (n + 3)) = 0 := by simpa using congrArg (· - i) h.symm
      exact absurd (congrArg Fin.val this) (by simp)
    simp [h1]
  · have hji : j ≠ i := Ne.symm hij
    by_cases ha : j = i + 1
    · have hb : ¬ (i = j + 1) := by rw [ha]; exact ne_add_one_add_one i
      have hadj : i - j = 1 ∨ j - i = 1 := Or.inr (by rw [ha]; simp)
      simp [hij, ha, hb, hadj, ne_add_one_add_one i]
    · by_cases hb : i = j + 1
      · have hadj : i - j = 1 ∨ j - i = 1 := Or.inl (by rw [hb]; simp)
        simp [hij, ha, hb, hadj, ne_add_one_add_one j]
      · have hadj : ¬ (i - j = 1 ∨ j - i = 1) := by
          rintro (h | h)
          · exact hb (by rw [← h]; simp)
          · exact ha (by rw [← h]; simp)
        simp [hij, ha, hb, hadj]

def cNetwork : Claim where
  id := "FormalMathematics.network-green"
  text := "For every finite graph and every k² > 0, Mathlib's graph Laplacian plus k² is positive definite and has a \\
    Green matrix G with (L + k²) G = 1 = G (L + k²); with no mass there is none, the Laplacian being singular."
  statement := (∀ (V : Type) [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] (k2 : ℝ), 0 < k2 →
      ∃ Gr : Matrix V V ℝ, netOp G k2 * Gr = 1 ∧ Gr * netOp G k2 = 1) ∧
    ∀ (V : Type) [Fintype V] [DecidableEq V] (G : SimpleGraph V) [DecidableRel G.Adj] (_ : V),
      ¬ ∃ Gr : Matrix V V ℝ, G.lapMatrix ℝ * Gr = 1

instance : Witness cNetwork := .of ⟨fun _ _ _ G _ _ hk => netGreen G hk, fun _ _ _ G _ v => haveI : Nonempty _ := ⟨v⟩; massless_no_green G⟩

def cRingIsCycle : Claim where
  id := "FormalMathematics.ring-is-cycle"
  text := "The ring operator of 'A Green Function That Carries Its Equation' is exactly Mathlib's cycle graph's \\
    Laplacian plus k² on three or more sites: the hand-built Gershgorin proof is one case of the network theorem."
  statement := ∀ n : ℕ, ∀ k2 : ℝ, Green.ringOp (n + 3) k2 = netOp (SimpleGraph.cycleGraph (n + 3)) k2

instance : Witness cRingIsCycle := .of ring_is_cycle

/-- The chapter's claims. -/
def claims : List Claim := [cNetwork, cRingIsCycle]

end TTLib.Books.FormalMathematics.Network
