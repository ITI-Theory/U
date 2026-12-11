/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Geophysics.Branching

/-!
# Geophysics: Prediction 3 tested, judged (ISS-176, chapter G)

The programme's statement that b tracks the spectral gap (the anchor paper: b proportional to the gap over an effective
temperature), given an operator: the triggering operator of a branching model of the catalogue, whose spectral radius
is the branching ratio n, so that its gap from criticality is 1 - n. n is each unit's fraction of clustered events by
Zaliapin and Ben-Zion's nearest-neighbour proximity (`Branching`, written by books/T-Theory/geophysics/g_branching.py).
Registered before it was computed (ISSUES.md, ISS-176, commits a0bd45ad and a3388850).

The model does not take Spearman's rho from the script: it checks that the units' ranks order their values
(`ranksAgree`) and computes rho from the ranks (`rho`). The permutation p-values are the script's.

* **G1** (`cG1`): across cells, rho > 0 with p < 0.05. Refuted: rho is 0.27, p 0.19.
* **G2** (`cG2`): across years, the same. Refuted: rho is 0.11, p 0.34.
* What holds (`cDirection`): rho is positive in both, the direction the programme predicts, and in neither significant.
-/

namespace TTLib.Books.Geophysics.GapJudge

open TTLib Branching

/-- A unit's gap from criticality, 1 - n, n its fraction of clustered events. -/
def gap (u : Group) : ℚ := 1 - (u.clustered : ℚ) / u.events

/-- The ranks order the values: by b and by gap, a smaller value has the smaller rank. -/
def ranksAgree (us : List Group) : Prop :=
  ∀ u ∈ us, ∀ v ∈ us, (u.b < v.b → u.rb < v.rb) ∧ (gap u < gap v → u.rg < v.rg)

/-- The ranks are 1 to n, each once. -/
def ranksComplete (us : List Group) : Prop :=
  (us.map (·.rb)).Perm (List.range' 1 us.length) ∧ (us.map (·.rg)).Perm (List.range' 1 us.length)

/-- Spearman's rho from the ranks (the values have no ties). -/
def rho (us : List Group) : ℚ :=
  1 - 6 * (((us.map fun u => ((u.rb : ℤ) - u.rg) ^ 2).sum : ℤ) : ℚ) / (us.length * ((us.length : ℚ) ^ 2 - 1))

theorem cells_ranks : ranksAgree cells := by
  unfold ranksAgree
  simp only [cells, List.mem_cons, List.not_mem_nil, or_false]
  rintro u (rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl) v (rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl) <;> norm_num [gap]

theorem years_ranks : ranksAgree years := by
  unfold ranksAgree
  simp only [years, List.mem_cons, List.not_mem_nil, or_false]
  rintro u (rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl) v (rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl) <;> norm_num [gap]

theorem cells_complete : ranksComplete cells := by
  unfold ranksComplete; decide

theorem years_complete : ranksComplete years := by
  unfold ranksComplete; decide

theorem cells_rho : rho cells = 3 / 11 := by norm_num [rho, cells]

theorem years_rho : rho years = 3 / 28 := by norm_num [rho, years]

/-! ## The record and the verdicts -/

opaque cellsObs : List Group
opaque yearsObs : List Group
opaque cellPObs : ℚ
opaque yearPObs : ℚ

/-- Chapter G's record, as written by the script (seed fixed; it reproduces). -/
class Gapped : Prop where
  cells : cellsObs = Branching.cells
  years : yearsObs = Branching.years
  cellP : cellPObs = Branching.cellP
  yearP : yearPObs = Branching.yearP

def cG1 : Claim where
  id := "Geophysics.gap-g1"
  text := "Registered G1: across the Swiss cells, b rises with the branching operator's gap 1 - n (Spearman's rho \
    positive, one-sided permutation p below 0.05)."
  statement := ∀ [Gapped], 0 < rho cellsObs ∧ cellPObs < 1 / 20
  denial := ∀ [Gapped], ¬ (0 < rho cellsObs ∧ cellPObs < 1 / 20)

instance : Refutation cG1 := .ofDenial fun {h} => by
  rw [h.cellP]; norm_num [Branching.cellP]

def cG2 : Claim where
  id := "Geophysics.gap-g2"
  text := "Registered G2: across the years 2010-2024, b rises with the branching operator's gap 1 - n (Spearman's \
    rho positive, one-sided permutation p below 0.05)."
  statement := ∀ [Gapped], 0 < rho yearsObs ∧ yearPObs < 1 / 20
  denial := ∀ [Gapped], ¬ (0 < rho yearsObs ∧ yearPObs < 1 / 20)

instance : Refutation cG2 := .ofDenial fun {h} => by
  rw [h.yearP]; norm_num [Branching.yearP]

def cDirection : Claim where
  id := "Geophysics.gap-direction"
  text := "Across cells and across years b and the gap 1 - n are positively rank-correlated (rho 3/11 and 3/28, from \
    ranks checked against the values), the direction the programme predicts, and in neither significantly (p 0.19 \
    and 0.34)."
  statement := ∀ [Gapped], ranksAgree cellsObs ∧ ranksAgree yearsObs ∧ rho cellsObs = 3 / 11 ∧ rho yearsObs = 3 / 28 ∧
    1 / 20 ≤ cellPObs ∧ 1 / 20 ≤ yearPObs

instance : Witness cDirection := .of fun {h} => by
  rw [h.cells, h.years, h.cellP, h.yearP]
  exact ⟨cells_ranks, years_ranks, cells_rho, years_rho, by norm_num [Branching.cellP], by norm_num [Branching.yearP]⟩

/-- The chapter's claims. -/
def claims : List Claim := [cG1, cG2, cDirection]

end TTLib.Books.Geophysics.GapJudge
