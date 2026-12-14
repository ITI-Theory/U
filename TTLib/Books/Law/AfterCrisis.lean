/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law: after a legal crisis, the record (ISS-176, H1-H3), written by books/T-Theory/law/after_crisis.py on
2026-12-14

World Bank WGI 2026 (CC BY 4.0): each country's largest fall (hundredths) from a peak year to a later trough year, at
least 0.75 with the trough in 2020 or earlier, and the first later year regaining half the fall (0: none), for Rule of
Law and Voice and Accountability. Registered in commit 3e9885b0. Generated: do not edit.
-/

namespace TTLib.Books.Law.AfterCrisis

structure Decline where
  code : String
  fall : Nat
  peak : Nat
  trough : Nat
  half : Nat
  deriving Repr

def ruleOfLaw : List Decline :=
  [⟨"AIA", 163, 2007, 2014, 0⟩,
   ⟨"BLZ", 93, 2005, 2014, 0⟩,
   ⟨"BMU", 111, 2011, 2014, 2015⟩,
   ⟨"CAF", 83, 2002, 2013, 0⟩,
   ⟨"COK", 131, 2005, 2013, 2018⟩,
   ⟨"CYM", 82, 2002, 2014, 2025⟩,
   ⟨"FJI", 115, 2005, 2010, 2014⟩,
   ⟨"FSM", 117, 2005, 2018, 2021⟩,
   ⟨"GMB", 99, 2003, 2016, 2018⟩,
   ⟨"KNA", 91, 2013, 2014, 2015⟩,
   ⟨"MAC", 78, 2003, 2007, 2009⟩,
   ⟨"MTQ", 110, 2002, 2014, 2016⟩,
   ⟨"NRU", 104, 2005, 2018, 0⟩,
   ⟨"SLB", 135, 2003, 2007, 2020⟩,
   ⟨"TLS", 110, 2003, 2013, 2021⟩,
   ⟨"TON", 94, 2002, 2004, 2005⟩,
   ⟨"VEN", 108, 2004, 2020, 0⟩,
   ⟨"VIR", 110, 2005, 2014, 2015⟩,
   ⟨"XKX", 109, 2003, 2013, 0⟩]

def voice : List Decline :=
  [⟨"BDI", 109, 2009, 2019, 0⟩,
   ⟨"CYM", 93, 2002, 2018, 2025⟩,
   ⟨"FJI", 144, 2005, 2010, 2014⟩,
   ⟨"GMB", 81, 2003, 2015, 2017⟩,
   ⟨"GNB", 77, 2005, 2012, 2018⟩,
   ⟨"MDG", 90, 2007, 2013, 2020⟩,
   ⟨"MDV", 75, 2009, 2017, 2019⟩,
   ⟨"THA", 127, 2002, 2018, 0⟩]

end TTLib.Books.Law.AfterCrisis
