/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law and Psychiatry: recidivism as a basin, the record (ISS-176), written by books/T-Theory/law/recidivism.py on
2026-12-14

NIJ's Recidivism Forecasting Challenge (Georgia parole releases 2013-2015, public domain), 25835 people. Per group:
the number of people, arrests in year 1, those at risk in year 2 and their arrests, those at risk in year 3 and their
arrests, and those arrested within three years. Groups: all; parole conditions with or without mental health or
substance abuse programming; prior felony arrest episodes 0-2, 3-5, 6-9, 10+. Registered in commit 6121638c; judged in
`RecidivismJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Law.Recidivism

/-- One group's counts. -/
structure Hazards where
  n : Nat
  arrests1 : Nat
  atRisk2 : Nat
  arrests2 : Nat
  atRisk3 : Nat
  arrests3 : Nat
  within3 : Nat
  deriving Repr

def all : Hazards := ⟨25835, 7724, 18111, 4567, 13544, 2613, 14904⟩
def mhsaNo : Hazards := ⟨8827, 2197, 6630, 1382, 5248, 824, 4403⟩
def mhsaYes : Hazards := ⟨17008, 5527, 11481, 3185, 8296, 1789, 10501⟩
def p0_2 : Hazards := ⟨5105, 918, 4187, 695, 3492, 435, 2048⟩
def p3_5 : Hazards := ⟨7948, 2254, 5694, 1387, 4307, 816, 4457⟩
def p6_9 : Hazards := ⟨6642, 2198, 4444, 1238, 3206, 721, 4157⟩
def p10 : Hazards := ⟨6140, 2354, 3786, 1247, 2539, 641, 4242⟩

end TTLib.Books.Law.Recidivism
