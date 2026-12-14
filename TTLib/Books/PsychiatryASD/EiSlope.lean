/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Psychiatry and ASD: the resting EEG's background slope, the record (ISS-176), written by
books/T-Theory/psychiatry-asd/ei_slope.py on 2026-12-14

Dickinson, Jeste and Milne's EEG (Sheffield ORDA, doi 10.15131/shef.data.16840351, CC BY 4.0), eyes closed. Per
recording: its set name, whether the group is autistic, the background slope chi of the occipital mean (thousandths;
the working model's measure). Excluded for want of an occipital channel: 9 (P1, P5, P6, P9, P20, P24, P25, P29, P31).
Registered in commit 43cdcecb, dataset amended in commit e51f1598; judged in `EiSlopeJudge`. Generated: do not edit.
-/

namespace TTLib.Books.PsychiatryASD.EiSlope

structure Subject where
  name : String
  autistic : Bool
  chi : Int
  deriving Repr

def subjects : List Subject :=
  [⟨"ASD1", true, 1175⟩,
   ⟨"ASD2", true, 975⟩,
   ⟨"ASD3", true, 1001⟩,
   ⟨"ASD4", true, 896⟩,
   ⟨"ASD5", true, 1303⟩,
   ⟨"ASD6", true, 1054⟩,
   ⟨"ASD7", true, 1628⟩,
   ⟨"ASD8", true, 1197⟩,
   ⟨"ASD9", true, 670⟩,
   ⟨"ASD10", true, 1124⟩,
   ⟨"ASD11", true, 1098⟩,
   ⟨"ASD12", true, 2014⟩,
   ⟨"ASD13", true, 1187⟩,
   ⟨"ASD14", true, 1316⟩,
   ⟨"ASD15", true, 1229⟩,
   ⟨"ASD16", true, 1232⟩,
   ⟨"ASD17", true, 1370⟩,
   ⟨"ASD18", true, 1282⟩,
   ⟨"ASD19", true, 614⟩,
   ⟨"ASD20", true, 1565⟩,
   ⟨"ASD21", true, 852⟩,
   ⟨"ASD22", true, 733⟩,
   ⟨"P51", false, 1004⟩,
   ⟨"ASD24", true, 1379⟩,
   ⟨"ASD25", true, 394⟩,
   ⟨"ASD26", true, 637⟩,
   ⟨"ASD27", true, 592⟩,
   ⟨"ASD28", true, 1752⟩,
   ⟨"ASD29", true, 1353⟩,
   ⟨"P10", false, 798⟩,
   ⟨"P12", false, 1644⟩,
   ⟨"P16", false, 1220⟩,
   ⟨"P17", false, 1614⟩,
   ⟨"P18", false, 1071⟩,
   ⟨"P26", false, 1660⟩,
   ⟨"P32", false, 1120⟩,
   ⟨"P37", false, 1160⟩,
   ⟨"P38", false, 415⟩,
   ⟨"P41", false, 941⟩,
   ⟨"P42", false, 1052⟩,
   ⟨"P43", false, 722⟩,
   ⟨"P44", false, 817⟩,
   ⟨"P52", false, 630⟩,
   ⟨"P53", false, 1369⟩,
   ⟨"P54", false, 1111⟩,
   ⟨"P56", false, 1562⟩,
   ⟨"P60", false, 1495⟩]

end TTLib.Books.PsychiatryASD.EiSlope
