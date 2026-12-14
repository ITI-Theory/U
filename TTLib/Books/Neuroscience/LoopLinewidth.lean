/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Neuroscience: the alpha line, measured and as the loop's fit draws it, the record (ISS-180), written by
books/T-Theory/neuroscience/loop_linewidth.py on 2026-12-14

Per recording: its number, the alpha FWHM of the measured spectrum and of the fitted spectrum (mHz, by the alpha
chapter's measure on the same 1-40 Hz grid). Sheffield (42) and EEGMMIDB (30). Registered in commit
b6da6b4c; judged in `LoopLinewidthJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.LoopLinewidth

/-- One recording: number, measured FWHM, fitted FWHM (mHz). -/
structure Row where
  id : Nat
  measured : Int
  fitted : Int
  deriving Repr

def sheffield : List Row := [⟨1, 1690, 5100⟩, ⟨3, 954, 580⟩, ⟨4, 1208, 1409⟩, ⟨5, 1498, 2534⟩, ⟨6, 930, 1321⟩, ⟨7, 833, 3041⟩, ⟨9, 1580, 1330⟩, ⟨10, 1004, 1543⟩, ⟨11, 1064, 3168⟩, ⟨12, 1501, 1542⟩, ⟨14, 1193, 1754⟩, ⟨15, 3328, 4899⟩, ⟨16, 1086, 2889⟩, ⟨17, 3778, 4071⟩, ⟨18, 2241, 2497⟩, ⟨19, 1872, 3617⟩, ⟨20, 3033, 6061⟩, ⟨21, 897, 4574⟩, ⟨22, 2799, 3887⟩, ⟨23, 1274, 2118⟩, ⟨24, 6713, 6011⟩, ⟨25, 1518, 5816⟩, ⟨26, 1244, 2094⟩, ⟨27, 3429, 1698⟩, ⟨28, 952, 1269⟩, ⟨29, 963, 773⟩, ⟨34, 655, 2041⟩, ⟨35, 1878, 1898⟩, ⟨36, 1074, 2426⟩, ⟨38, 919, 863⟩, ⟨42, 905, 3202⟩, ⟨45, 538, 312⟩, ⟨46, 600, 2381⟩, ⟨47, 769, 579⟩, ⟨48, 1783, 3256⟩, ⟨49, 940, 1779⟩, ⟨50, 1101, 3013⟩, ⟨51, 778, 1119⟩, ⟨52, 1285, 2394⟩, ⟨53, 764, 2796⟩, ⟨54, 1879, 3600⟩, ⟨55, 1391, 2004⟩]
def eegmmidb : List Row := [⟨1, 863, 788⟩, ⟨2, 675, 919⟩, ⟨3, 1108, 726⟩, ⟨4, 374, 1183⟩, ⟨5, 3593, 5959⟩, ⟨6, 580, 2402⟩, ⟨7, 655, 1426⟩, ⟨8, 1321, 2043⟩, ⟨9, 953, 2263⟩, ⟨10, 1459, 1267⟩, ⟨11, 859, 1157⟩, ⟨12, 1362, 2599⟩, ⟨13, 1944, 3212⟩, ⟨14, 1867, 3221⟩, ⟨15, 1781, 3695⟩, ⟨16, 2919, 4374⟩, ⟨17, 1701, 2524⟩, ⟨18, 800, 2469⟩, ⟨19, 714, 3395⟩, ⟨20, 1239, 2639⟩, ⟨21, 496, 2042⟩, ⟨22, 1325, 3773⟩, ⟨23, 748, 1875⟩, ⟨24, 1076, 2425⟩, ⟨25, 1074, 2249⟩, ⟨26, 1648, 2565⟩, ⟨27, 787, 748⟩, ⟨28, 1783, 3371⟩, ⟨29, 738, 459⟩, ⟨30, 1274, 958⟩]

end TTLib.Books.Neuroscience.LoopLinewidth
