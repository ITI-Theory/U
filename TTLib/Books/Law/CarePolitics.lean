/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Law and Psychiatry: the politics of care, the record (ISS-176), written by books/T-Theory/law/care_politics.py on
2026-12-14

The EIU's Mental Health Integration Index (2014), 30 European countries, against the World Bank's Government
Effectiveness (2013) and health expenditure per capita, PPP (2012). Spearman coefficients in thousandths, computed by
the script (a Lean rank correlation is still to be written); Switzerland's domain ranks in halves (ties averaged).
Registered in commit 5dd60b1d; judged in `CarePoliticsJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Law.CarePolitics

def rhoOverallGE : Int := 715
def rhoOverallHE : Int := 604
def rhoGEHE : Int := 840
def partialOverallGE : Int := 480
def rhoGovOpp : Int := 568
def rhoAccOpp : Int := 664
/-- Switzerland's ranks in Environment, Access, Opportunities, Governance, doubled (ties averaged). -/
def swissRanks2 : List Nat := [54, 40, 44, 42]

end TTLib.Books.Law.CarePolitics
