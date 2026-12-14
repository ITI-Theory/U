/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Psychiatry and ASD: line memory and amplitude memory by group, the record (ISS-176), written by
books/T-Theory/psychiatry-asd/sheffield_groups.py on 2026-12-14

The Sheffield recordings with an alpha peak (42: 25 autistic, 17 neurotypical): number, autistic
(setname ASD..), line memory tau_m (ms, from `Neuroscience.LinewidthSheffield`), amplitude DFA (thousandths, from
`Neuroscience.SheffieldDfa`). Registered in commit 49e78b5b; judged in `LineGroupsJudge`. Generated: do not edit.
-/

namespace TTLib.Books.PsychiatryASD.LineGroups

/-- One recording. -/
structure Row where
  id : Nat
  asd : Bool
  tau : Int
  dfa : Int
  deriving Repr

def rows : List Row :=
  [⟨1, true, 188, 669⟩,
   ⟨3, true, 333, 800⟩,
   ⟨4, true, 264, 686⟩,
   ⟨5, true, 212, 672⟩,
   ⟨6, true, 342, 800⟩,
   ⟨7, true, 382, 679⟩,
   ⟨9, true, 201, 813⟩,
   ⟨10, true, 317, 892⟩,
   ⟨11, true, 299, 737⟩,
   ⟨12, true, 212, 692⟩,
   ⟨14, true, 267, 770⟩,
   ⟨15, true, 96, 665⟩,
   ⟨16, true, 293, 572⟩,
   ⟨17, true, 84, 707⟩,
   ⟨18, true, 142, 615⟩,
   ⟨19, true, 170, 697⟩,
   ⟨20, true, 105, 521⟩,
   ⟨21, true, 355, 724⟩,
   ⟨22, true, 114, 839⟩,
   ⟨23, false, 250, 688⟩,
   ⟨24, true, 47, 556⟩,
   ⟨25, true, 210, 577⟩,
   ⟨26, true, 256, 801⟩,
   ⟨27, true, 93, 653⟩,
   ⟨28, true, 334, 720⟩,
   ⟨29, true, 330, 852⟩,
   ⟨34, false, 486, 890⟩,
   ⟨35, false, 169, 715⟩,
   ⟨36, false, 296, 772⟩,
   ⟨38, false, 346, 900⟩,
   ⟨42, false, 352, 825⟩,
   ⟨45, false, 591, 708⟩,
   ⟨46, false, 530, 734⟩,
   ⟨47, false, 414, 944⟩,
   ⟨48, false, 179, 595⟩,
   ⟨49, false, 339, 808⟩,
   ⟨50, false, 289, 813⟩,
   ⟨51, false, 409, 835⟩,
   ⟨52, false, 248, 718⟩,
   ⟨53, false, 417, 842⟩,
   ⟨54, false, 169, 723⟩,
   ⟨55, false, 229, 838⟩]

end TTLib.Books.PsychiatryASD.LineGroups
