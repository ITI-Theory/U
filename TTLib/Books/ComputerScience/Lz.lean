/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: information and complexity, the record (ISS-176), written by books/T-Theory/computer-science/lz_eeg.py on 2026-12-13

Lempel-Ziv 1976 complexity (normalised, thousandths) of a minute at Oz, binarised at its median: the subjects of
PhysioNet EEGMMIDB that load, eyes open (run 1) and closed (run 2); the flat sheet's EEG, closed and with OpenFit's
eyes-open setting, resampled to 160 Hz. Registered before any code (ISSUES.md, ISS-176, commit 85870b06); judged in
`LzJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.Lz

structure Subject where
  id : Nat
  openLz : Nat
  closedLz : Nat
  deriving Repr, Inhabited

def subjects : List Subject :=
  [⟨1, 489, 507⟩,
   ⟨2, 834, 703⟩,
   ⟨3, 513, 499⟩,
   ⟨4, 500, 526⟩,
   ⟨5, 398, 415⟩,
   ⟨6, 685, 736⟩,
   ⟨7, 672, 659⟩,
   ⟨8, 460, 456⟩,
   ⟨9, 730, 671⟩,
   ⟨10, 345, 375⟩,
   ⟨11, 383, 502⟩,
   ⟨12, 526, 482⟩,
   ⟨13, 635, 704⟩,
   ⟨14, 737, 690⟩,
   ⟨15, 805, 766⟩,
   ⟨16, 718, 606⟩,
   ⟨17, 511, 697⟩,
   ⟨18, 522, 619⟩,
   ⟨19, 725, 631⟩,
   ⟨20, 553, 649⟩,
   ⟨21, 427, 570⟩,
   ⟨22, 451, 426⟩,
   ⟨23, 626, 602⟩,
   ⟨24, 322, 401⟩,
   ⟨25, 657, 711⟩,
   ⟨26, 599, 670⟩,
   ⟨27, 550, 491⟩,
   ⟨28, 424, 394⟩,
   ⟨29, 413, 474⟩,
   ⟨30, 378, 526⟩]

def modelClosed : Nat := 725
def modelOpen : Nat := 769

end TTLib.Books.ComputerScience.Lz
