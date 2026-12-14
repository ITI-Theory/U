/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.Linewidth

/-!
# Neuroscience: the alpha line replicated, the record (ISS-176), written by
books/T-Theory/neuroscience/linewidth_replicate.py on 2026-12-14

The Sheffield recordings (Dickinson, Jeste and Milne, doi 10.15131/shef.data.16840351, CC BY 4.0), eyes closed, in
Linewidth's format (per recording: its number, kept, peak and FWHM in mHz, tau_m in ms, the two fits' normalised
residuals in millionths). Not loaded for want of an occipital channel: 9. Registered in commit f9af052b;
judged in `LinewidthSheffieldJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.LinewidthSheffield

def subjects : List Linewidth.Subject :=
  [⟨1, true, 10939, 1690, 188, 289109, 277407⟩,
   ⟨2, false, 0, 0, 0, 0, 0⟩,
   ⟨3, true, 11341, 954, 333, 92678, 65287⟩,
   ⟨4, true, 8546, 1208, 264, 81373, 83066⟩,
   ⟨5, true, 10944, 1498, 212, 390901, 442345⟩,
   ⟨6, true, 10131, 930, 342, 46969, 44651⟩,
   ⟨7, true, 8527, 833, 382, 93323, 228289⟩,
   ⟨8, false, 0, 0, 0, 0, 0⟩,
   ⟨9, true, 11563, 1580, 201, 86375, 51362⟩,
   ⟨10, true, 9046, 1004, 317, 203939, 55577⟩,
   ⟨11, true, 9971, 1064, 299, 65632, 138773⟩,
   ⟨12, true, 9037, 1501, 212, 202171, 138462⟩,
   ⟨13, false, 0, 0, 0, 0, 0⟩,
   ⟨14, true, 7860, 1193, 267, 33622, 42813⟩,
   ⟨15, true, 9578, 3328, 96, 518849, 453179⟩,
   ⟨16, true, 9695, 1086, 293, 785025, 656007⟩,
   ⟨17, true, 10326, 3778, 84, 1577844, 1293538⟩,
   ⟨18, true, 8936, 2241, 142, 212083, 111572⟩,
   ⟨19, true, 9989, 1872, 170, 906388, 825446⟩,
   ⟨20, true, 11534, 3033, 105, 564824, 449389⟩,
   ⟨21, true, 10737, 897, 355, 137542, 128185⟩,
   ⟨22, true, 11344, 2799, 114, 934596, 726335⟩,
   ⟨23, true, 9392, 1274, 250, 195779, 206213⟩,
   ⟨24, true, 8232, 6713, 47, 877810, 819248⟩,
   ⟨25, true, 10257, 1518, 210, 1244186, 1381156⟩,
   ⟨26, true, 10268, 1244, 256, 97981, 184898⟩,
   ⟨27, true, 13982, 3429, 93, 2440711, 2086649⟩,
   ⟨28, true, 10618, 952, 334, 10743662, 9741169⟩,
   ⟨29, true, 8710, 963, 330, 14720, 46773⟩,
   ⟨34, true, 10349, 655, 486, 66706, 35509⟩,
   ⟨35, true, 7242, 1878, 169, 75200, 139147⟩,
   ⟨36, true, 9816, 1074, 296, 52942, 48941⟩,
   ⟨37, false, 0, 0, 0, 0, 0⟩,
   ⟨38, true, 9862, 919, 346, 77931, 143282⟩,
   ⟨42, true, 10186, 905, 352, 95662, 117146⟩,
   ⟨45, true, 8872, 538, 591, 23537, 37700⟩,
   ⟨46, true, 8179, 600, 530, 41775, 71114⟩,
   ⟨47, true, 11248, 769, 414, 36989, 17911⟩,
   ⟨48, true, 10618, 1783, 179, 113906, 149221⟩,
   ⟨49, true, 9819, 940, 339, 624603, 608629⟩,
   ⟨50, true, 9898, 1101, 289, 125093, 264414⟩,
   ⟨51, true, 9508, 778, 409, 22821, 63860⟩,
   ⟨52, true, 10115, 1285, 248, 79816, 115094⟩,
   ⟨53, true, 10074, 764, 417, 78299, 60010⟩,
   ⟨54, true, 9775, 1879, 169, 501899, 906667⟩,
   ⟨55, true, 10129, 1391, 229, 153240, 176739⟩,
   ⟨56, false, 0, 0, 0, 0, 0⟩]

end TTLib.Books.Neuroscience.LinewidthSheffield
