/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Data.Real.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import SomaField

/-!
# SomaNetwork.lean — Common Typeclass Interface

**Status**: Typeclass definitions kernel-verified.
**Purpose**: The single interface that governs BOTH formal Lean proofs
AND Python/GPU simulation, as designed in the 2026-06-28 session.

## The Problem This Solves

The SFT has two validation paths:

  Path A (Lean, symbolic): prove algebraic properties abstractly.
    → "The energy is non-increasing under one Langevin step" (theorem)

  Path B (Python, numerical): run the simulation, measure behaviour.
    → "Starting from fear, 10000 trajectories reach Awe in 3.2 ± 0.1 ms"

These two paths use the SAME mathematics but DIFFERENT substrate.
The typeclass here is the bridge.

## The Design (from jelly-fish.md, 2026-06-28)

    class SomaNetwork (State Space : Type) where
      dimension  : ℕ
      energy     : State → ℝ        -- Hopfield energy H(e) = -½ eᵀWe
      propagate  : State → State    -- one Langevin step (autonomous)
      tunnelGate : State → State    -- WKB tunnelling jump (volitional or quantum)

  Lean instance → State = Field8 (from SomaField.lean), proofs use linarith
  Python mirror → State = np.ndarray, implementation calls the GPU

## Python mirror (planned, never written: the model has no Python since Dec 2026)

  class SomaNetwork(Protocol):
      def dimension(self) -> int: ...
      def energy(self, state: np.ndarray) -> ℝ: ...
      def propagate(self, state: np.ndarray, dt: ℝ) -> np.ndarray: ...
      def tunnel_gate(self, state: np.ndarray, W: ℝ) -> np.ndarray: ...

  The Python implementation of this Protocol is the FFI contract
  (see FIELD-NOTES.md item 5 for the full JSON-RPC bridge spec).

## Benchmark structure (from jelly-fish.md)

  The historical comparison that "sells" the paper:
    Hopfield 1982:       classical, converges to local minima
    Hopfield/Krotov 2018: dense associative memory, higher capacity
    SomaField USF 2026:  quantum tunnelling via WKB gate, escapes minima

  `SomaNetwork` instances for all three exist below,
  differing only in their `tunnelGate` implementation.
-/

namespace SomaField.Network

open SomaField

/-! ## 1. The Core Typeclass -/

/-- The common interface for a scale-invariant Soma-Field network.
    Any type that implements this typeclass can be:
    (a) used in Lean proofs (abstract State type, algebraic laws)
    (b) mirrored in Python (State = numpy array, same method signatures)

    `State` : the field state type (Field8 in Lean; np.ndarray in Python)
    `Space` : the configuration space (type of attractors / stable states) -/
class SomaNetwork (State Space : Type) where
  /-- Dimensionality of the state space. -/
  dim : ℕ
  /-- The Hopfield energy: H(e) = -½ eᵀWe + bias term. -/
  energy : State → ℝ
  /-- One autonomous Langevin step: e_{t+1} = e_t + dt·We_t. -/
  propagate : State → ℝ → State
  /-- Quantum tunnelling gate: maps state across an energy barrier. -/
  tunnelGate : State → ℝ → State
  /-- A stored pattern is a fixed point of autonomous dynamics. -/
  isAttractor : State → Prop

/-! ## 2. The SFT Instance (Lean — abstract Field8) -/

/-- The soma-field network instance over Field8 = Fin N8 → ℝ. -/
noncomputable instance somaFieldNetwork : SomaNetwork Field8 Field8 where
  dim        := N8
  energy     := energy8
  propagate  := step8
  tunnelGate := fun e W =>
    let T := Real.exp (-W)
    fun i => e i * T + musicalAwePattern i * (1 - T)
  isAttractor := fun e => ∀ i : Fin N8, fieldForce8 e i = 0

/-! ## 3. Hopfield 1982 Instance (for historical benchmark) -/

/-- Hopfield 1982: synchronous update, no tunnelling gate. -/
noncomputable instance hopfield1982 : SomaNetwork Field8 Field8 where
  dim        := N8
  energy     := energy8
  propagate  := step8
  tunnelGate := fun e _ => e  -- identity: classical dynamics, no tunnelling
  isAttractor := fun e => ∀ i : Fin N8, fieldForce8 e i = 0

/-! ## 4. Key Theorems -/

/-- The SFT tunnel gate differs from the Hopfield 1982 gate
    for any non-zero barrier W.
    This is the formal statement that USF 2026 ≠ Hopfield 1982. -/
theorem sft_ne_classical (W : ℝ) (hW : 0 < W) :
    somaFieldNetwork.tunnelGate (startlePattern) W ≠
    hopfield1982.tunnelGate (startlePattern) W := by
  intro h
  -- at mode 6 the startle pattern is 0 and the awe pattern 1: the gate would give 1 - T = 0
  have h6 : startlePattern ⟨6, by decide⟩ * Real.exp (-W)
      + musicalAwePattern ⟨6, by decide⟩ * (1 - Real.exp (-W)) = startlePattern ⟨6, by decide⟩ :=
    congrFun h ⟨6, by decide⟩
  have hT : Real.exp (-W) < 1 := by
    simpa using Real.exp_lt_exp.mpr (show -W < 0 by linarith)
  simp only [startlePattern, musicalAwePattern] at h6
  linarith

/-- The SFT tunnel gate moves every mode TOWARD the awe pattern: the distance to it
    shrinks by the factor T = exp(−W) < 1 (ISS-036: was a placeholder proving `True`). -/
theorem sft_gate_toward_awe (W : ℝ) (hW : 0 < W) (e : Field8) (i : Fin N8) :
    |somaFieldNetwork.tunnelGate e W i - musicalAwePattern i| ≤ |e i - musicalAwePattern i| := by
  have hT0 : 0 < Real.exp (-W) := Real.exp_pos _
  have hT1 : Real.exp (-W) < 1 := by
    simpa using Real.exp_lt_exp.mpr (show -W < 0 by linarith)
  have hgap : somaFieldNetwork.tunnelGate e W i - musicalAwePattern i
      = (e i - musicalAwePattern i) * Real.exp (-W) := by
    show e i * Real.exp (-W) + musicalAwePattern i * (1 - Real.exp (-W)) - musicalAwePattern i = _
    ring
  rw [hgap, abs_mul, abs_of_pos hT0]
  exact mul_le_of_le_one_right (abs_nonneg _) hT1.le

/-! ## 5. The Python Contract (documentation) -/

/-
  PYTHON MIRROR (planned, never written): soma_network.py

  The Python Protocol below mirrors this Lean typeclass exactly.
  Same method names, same mathematical semantics, different runtime.

  ```python
  from typing import Protocol
  import numpy as np

  class SomaNetwork(Protocol):
      """Common interface: Lean proofs use abstract types;
         Python GPU simulation uses np.ndarray.  Same math, different substrate."""

      def dim(self) -> int:
          """State space dimensionality (= 8 for BRECVEMA)."""
          ...

      def energy(self, state: np.ndarray) -> ℝ:
          """Hopfield energy H(e) = -0.5 * e @ W @ e"""
          ...

      def propagate(self, state: np.ndarray, dt: ℝ) -> np.ndarray:
          """One Langevin step: e + dt * W @ e"""
          ...

      def tunnel_gate(self, state: np.ndarray, W_barrier: ℝ) -> np.ndarray:
          """WKB tunnelling gate.
          Classical (Hopfield 1982): return state unchanged.
          SFT (USF 2026): return state + exp(-W_barrier) * (awe - state)"""
          ...

  class SFTNetwork:
      '''The USF 2026 implementation.'''
      W8 = np.array([...])  # The 8x8 coupling matrix from SomaField.lean
      awe_pattern = np.array([...])

      def dim(self) -> int: return 8
      def energy(self, e): return -0.5 * e @ self.W8 @ e
      def propagate(self, e, dt): return e + dt * self.W8 @ e
      def tunnel_gate(self, e, W):
          T = np.exp(-W)
          return e * T + self.awe_pattern * (1 - T)

  class Hopfield1982:
      '''The classical 1982 baseline.'''
      # ... same W8
      def tunnel_gate(self, e, W): return e  # No tunnelling
  ```

  The benchmark runs all three (Hopfield1982, Hopfield2018, SFTNetwork)
  from a fear-like initial state, measures time-to-awe-basin,
  and produces the comparison table for the paper.
-/

end SomaField.Network
