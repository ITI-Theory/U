/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# PPE: trust on two timescales, the record (ISS-176, D1-D3), written by books/T-Theory/ppe/two_timescales.py on
2026-12-14

Per crisis country, for 2007, 2010, 2013, 2019: citizens' confidence in national government (OECD/Gallup, tenths of a
per cent) and experts' Government Effectiveness (WGI 2026, hundredths offset by 300), each (value, present).
Registered in commit 66d45fa8. Generated: do not edit.
-/

namespace TTLib.Books.PPE.TwoTimescales

def countries : List (String × List (Nat × Bool) × List (Nat × Bool)) :=
  [("GRC", [(435, true), (280, true), (150, true), (233, true)], [(348, true), (337, true), (342, true), (344, true)]),
   ("IRL", [(630, true), (377, true), (390, true), (600, true)], [(436, true), (412, true), (439, true), (428, true)]),
   ("PRT", [(450, true), (287, true), (207, true), (487, true)], [(376, true), (382, true), (390, true), (410, true)]),
   ("ESP", [(505, true), (433, true), (277, true), (310, true)], [(413, true), (386, true), (404, true), (411, true)]),
   ("ITA", [(270, true), (363, true), (230, true), (220, true)], [(320, true), (343, true), (354, true), (359, true)]),
   ("CYP", [(0, false), (0, false), (0, false), (0, false)], [(415, true), (439, true), (438, true), (402, true)]),
   ("ISL", [(0, false), (240, true), (360, true), (445, true)], [(439, true), (458, true), (469, true), (465, true)])]

end TTLib.Books.PPE.TwoTimescales
