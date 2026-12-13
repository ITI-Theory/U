/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Computer Science: information and complexity on unseen subjects, the record (ISS-176), written by books/T-Theory/computer-science/lz_eeg.py on 2026-12-13

PhysioNet EEGMMIDB S031-S060 (those that load), a minute at Oz, eyes open (run 1) and closed (run 2); Lempel-Ziv 1976
complexity (normalised, thousandths), raw and band-passed 1-40 Hz. Registered before these subjects were read
(ISSUES.md, ISS-176, commit 04b3e072); judged in `LzNewJudge`. Generated: do not edit.
-/

namespace TTLib.Books.ComputerScience.LzNew

structure Subject where
  id : Nat
  openRaw : Nat
  closedRaw : Nat
  openBand : Nat
  closedBand : Nat
  deriving Repr, Inhabited

def subjects : List Subject :=
  [⟨31, 648, 708, 582, 537⟩,
   ⟨32, 606, 569, 668, 659⟩,
   ⟨33, 914, 883, 697, 701⟩,
   ⟨34, 357, 531, 543, 553⟩,
   ⟨35, 102, 254, 588, 535⟩,
   ⟨36, 707, 732, 609, 642⟩,
   ⟨37, 630, 736, 677, 722⟩,
   ⟨38, 649, 634, 573, 583⟩,
   ⟨39, 390, 338, 529, 570⟩,
   ⟨40, 745, 780, 653, 656⟩,
   ⟨41, 411, 547, 595, 617⟩,
   ⟨42, 536, 521, 595, 456⟩,
   ⟨43, 314, 459, 482, 577⟩,
   ⟨44, 667, 533, 588, 440⟩,
   ⟨45, 688, 645, 634, 609⟩,
   ⟨46, 474, 542, 580, 617⟩,
   ⟨47, 610, 674, 650, 569⟩,
   ⟨48, 441, 499, 557, 602⟩,
   ⟨49, 652, 685, 631, 642⟩,
   ⟨50, 708, 582, 652, 544⟩,
   ⟨51, 508, 508, 594, 613⟩,
   ⟨52, 499, 499, 553, 484⟩,
   ⟨53, 739, 769, 612, 657⟩,
   ⟨54, 686, 531, 608, 451⟩,
   ⟨55, 462, 429, 495, 423⟩,
   ⟨56, 582, 550, 503, 508⟩,
   ⟨57, 368, 462, 635, 619⟩,
   ⟨58, 646, 597, 783, 757⟩,
   ⟨59, 179, 107, 570, 591⟩,
   ⟨60, 652, 652, 725, 513⟩]

end TTLib.Books.ComputerScience.LzNew
