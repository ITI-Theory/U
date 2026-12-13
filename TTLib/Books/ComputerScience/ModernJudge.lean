/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComputerScience.Modern

/-!
# Computer Science: FM-HN against the modern Hopfield network, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit 67e45ce8; the chats' own test, Phase Dot
20260516_11); the record `Modern` is written by books/T-Theory/computer-science/modern_hopfield.py. FM-HN is the
modern update at the limbic temperature, beta = 1/(T0 + sigma Phi).

F1 (the Phase Dot claim): at some M and Phi > 0 FM-HN retrieves more cues than the modern network. F2, a check: at
Phi = 0 FM-HN equals the modern network at every M. F3: at M = 200 the modern network retrieves at least 20 more than
the classical. F4: at M = 200 FM-HN's retrieval never rises with Phi.
-/

namespace TTLib.Books.ComputerScience.ModernJudge

open TTLib Modern

opaque rowsObs : List Row

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  rows : rowsObs = Modern.rows

theorem order : Modern.rows.map (·.m) = [10, 50, 200] := rfl

def at200 (l : List Row) : Row := (l.find? (·.m == 200)).getD default

def cF1 : Claim where
  id := "ComputerScience.f1-fmhn-supersedes"
  text := "Registered F1 (the Phase Dot claim that FM-HN supersedes the modern Hopfield network): at some load and some \
    limbic heat FM-HN retrieves more correlated patterns exactly than the modern network. It never does: heat only \
    lowers retrieval (at 50 patterns, 171 of 200 calm, none at Phi 0.5)."
  statement := ∀ [Recorded], rowsObs.any (fun r => r.modern < r.fm5 || r.modern < r.fm10) = true
  denial := ∀ [Recorded], ¬ rowsObs.any (fun r => r.modern < r.fm5 || r.modern < r.fm10) = true

instance : Refutation cF1 := .ofDenial fun {h} => by rw [h.rows]; decide

def cF2 : Claim where
  id := "ComputerScience.f2-correspondence"
  text := "Registered F2, a check: calm (Phi = 0) FM-HN retrieves exactly as the modern network does at every load, \
    as the correspondence principle in LimbicHopfield.lean says."
  statement := ∀ [Recorded], rowsObs.all (fun r => r.fm0 == r.modern) = true
  denial := ∀ [Recorded], ¬ rowsObs.all (fun r => r.fm0 == r.modern) = true

instance : Witness cF2 := .of fun {h} => by rw [h.rows]; decide

def cF3 : Claim where
  id := "ComputerScience.f3-modern-beats-classical-high-load"
  text := "Registered F3: at 200 correlated patterns the modern network retrieves at least 20 more cues than the \
    classical. It does not: both retrieve none; the patterns of a prototype are then as close to each other as a cue \
    is to its target, and no network separates them."
  statement := ∀ [Recorded], (at200 rowsObs).classical + 20 ≤ (at200 rowsObs).modern
  denial := ∀ [Recorded], ¬ (at200 rowsObs).classical + 20 ≤ (at200 rowsObs).modern

instance : Refutation cF3 := .ofDenial fun {h} => by rw [h.rows]; decide

def cF4 : Claim where
  id := "ComputerScience.f4-heat-blurs"
  text := "Registered F4: at 200 patterns FM-HN's retrieval never rises with the limbic heat. It holds, but only \
    trivially: it is zero at every Phi."
  statement := ∀ [Recorded], (at200 rowsObs).fm5 ≤ (at200 rowsObs).fm0 ∧ (at200 rowsObs).fm10 ≤ (at200 rowsObs).fm5
  denial := ∀ [Recorded], ¬ ((at200 rowsObs).fm5 ≤ (at200 rowsObs).fm0 ∧ (at200 rowsObs).fm10 ≤ (at200 rowsObs).fm5)

instance : Witness cF4 := .of fun {h} => by rw [h.rows]; decide

def cWhatHolds : Claim where
  id := "ComputerScience.modern-what-holds"
  text := "What holds: on correlated patterns the classical network retrieves none at any load; the modern network \
    retrieves all at 10 patterns and 171 of 200 at 50; FM-HN equals it calm and loses with heat, to none at 50 \
    patterns from Phi 0.5. The limbic heat is a cost to retrieval, not an advantage."
  statement := ∀ [Recorded], rowsObs.all (·.classical == 0) = true ∧
    rowsObs.map (·.modern) = [200, 171, 0] ∧ rowsObs.map (·.fm5) = [200, 0, 0] ∧ rowsObs.map (·.fm10) = [187, 0, 0]

instance : Witness cWhatHolds := .of fun {h} => by rw [h.rows]; decide

def claims : List Claim := [cF1, cF2, cF3, cF4, cWhatHolds]

end TTLib.Books.ComputerScience.ModernJudge
