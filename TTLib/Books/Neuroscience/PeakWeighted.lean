/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.LoopLinewidth

/-!
# Neuroscience: the peak-weighted fit and its typical brain, the record (ISS-180), written by
books/T-Theory/neuroscience/peak_weighted.py on 2026-12-14

Per Sheffield recording: number, measured and weighted-fit alpha FWHM (mHz). The typical brain from the weighted fits'
medians (gee 0.6452, gei -9.304, gese 8.197, gesre -4.702, gsrs -0.4345, alpha 143.2, beta 1037, t0 0.08712), 60 s eyes closed: whether stable, its alpha peak
(mHz; 0 without a peak), line memory (ms), background slope and amplitude DFA (thousandths). Registered in commit
27929d64; judged in `LoopLinewidthJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.PeakWeighted

def rows : List LoopLinewidth.Row := [⟨1, 1690, 2811⟩, ⟨3, 954, 697⟩, ⟨4, 1208, 1150⟩, ⟨5, 1498, 2206⟩, ⟨6, 930, 742⟩, ⟨7, 833, 1345⟩, ⟨9, 1580, 1241⟩, ⟨10, 1004, 762⟩, ⟨11, 1064, 1350⟩, ⟨12, 1501, 1164⟩, ⟨14, 1193, 916⟩, ⟨15, 3328, 4430⟩, ⟨16, 1086, 1669⟩, ⟨17, 3778, 2298⟩, ⟨18, 2241, 2104⟩, ⟨19, 1872, 1926⟩, ⟨20, 3033, 3929⟩, ⟨21, 897, 1542⟩, ⟨22, 2799, 3337⟩, ⟨23, 1274, 1374⟩, ⟨24, 6713, 5480⟩, ⟨25, 1518, 2435⟩, ⟨26, 1244, 1646⟩, ⟨27, 3429, 2151⟩, ⟨28, 952, 1408⟩, ⟨29, 963, 682⟩, ⟨34, 655, 862⟩, ⟨35, 1878, 1809⟩, ⟨36, 1074, 1167⟩, ⟨38, 919, 812⟩, ⟨42, 905, 1488⟩, ⟨45, 538, 252⟩, ⟨46, 600, 1308⟩, ⟨47, 769, 505⟩, ⟨48, 1783, 2146⟩, ⟨49, 940, 1849⟩, ⟨50, 1101, 1975⟩, ⟨51, 778, 803⟩, ⟨52, 1285, 2096⟩, ⟨53, 764, 785⟩, ⟨54, 1879, 3416⟩, ⟨55, 1391, 1099⟩]
def stable : Bool := true
def peak : Int := 9702
def tauM : Int := 104
def chi : Int := 740
def dfa : Int := 587

end TTLib.Books.Neuroscience.PeakWeighted
