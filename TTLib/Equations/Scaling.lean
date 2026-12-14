/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Equations.Statements
import TTLib.Equations.Fields
import TTLib.Core.Equation

/-!
# The mind rank by scale (TTLib equations)

P11's equation (10): the tensor rank `N(σ)` of the mind matrix at a scale. The ranks are data, once; the
equation's LaTeX is built from them, so the two cannot disagree. Until 9 Dec the paper's equation (10) and
abstract gave 10² at the nuclear scale, the atomic scale's value (10² per atom), where its own Scale 2 entry
gives 10⁵ (nuclear energy levels across the stable nuclei): a copy.
-/

namespace TTLib.Scaling

/-- The mind rank's power of ten at a scale (`none`: unbounded), and the scale's name. -/
def mindRank : List (Nat × Option Nat × String) :=
  [(2, some 5, "nuclear"), (6, some 14, "brain"), (15, some 11, "galactic"), (20, none, "universal")]

/-- The finite ranks span nine orders of magnitude (10⁵ to 10¹⁴). -/
theorem span : mindRank.filterMap (·.2.1) = [5, 14, 11] ∧ 14 - 5 = 9 := by decide

/-- The nuclear rank is above the atomic per-atom rank (10²), which it had copied. -/
theorem nuclear_not_atomic : (mindRank.lookup 2).map (·.1) = some (some 5) := by decide

private def row : Nat × Option Nat × String → String
  | (s, some e, n) => s!"10^\{{e}} & \\sigma = {s} \\text\{ ({n})}"
  | (s, none, n) => s!"\\infty & \\sigma = {s} \\text\{ ({n})}"

def eqMindRank : Equation where
  id := "mind-rank"
  lean := [``TTLib.Statements.mindRank]
  name := "The mind rank by scale"
  family := "scaling"
  tex := "N(\\sigma) \\approx \\begin{cases} " ++ " \\\\ ".intercalate (mindRank.map row) ++ " \\end{cases}"
  symbols := [⟨"N(\\sigma)", "the tensor rank of the mind matrix at scale $\\sigma$", ""⟩]
  prose := "The mind matrix's rank grows with the scale's substrate; physical scale and mind rank zoom together."
  sources := [.document "P11"]
  levels := ["nuclear", "whole-brain-cemi", "galactic-disc", "observable-universe"]

/-- The zoom map: one step of the dial carries a level's substrate to the next (P20, the booklet). It is
    indexed by the twenty steps, not the twenty-one levels (`TTLib.Step`); both read `Scale₂₀` until 9 Dec. -/
def eqZoomMap : Equation where
  id := "zoom-map"
  lean := [``TTLib.Fields.ZoomMap]
  name := "The zoom map"
  family := "scaling"
  tex := "\\Lambda : (\\sigma : \\mathrm{Step}) \\to \\mathrm{Substrate}(\\sigma) \\to \\mathrm{Substrate}(\\sigma + 1)"
  symbols := [⟨"\\Lambda", "the zoom map (one step up the dial)", ""⟩,
    ⟨"\\mathrm{Step}", "the twenty steps between neighbouring levels", ""⟩,
    ⟨"\\mathrm{Substrate}(\\sigma)", "the physical substrate at level $\\sigma$", ""⟩]
  prose := "Zooming is a map from each level's substrate to the next one's, a step at a time."
  sources := [.document "P20", .document "booklet"]

def all : List Equation := [eqMindRank, eqZoomMap]

end TTLib.Scaling
