/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import ReadingData

/-!
# Papers read against [T]-Theory (ISS-161)

A set of papers (registry/reading-sets), each read once against the books: what [T]-Theory does with its main claim.
`adds` (the books supply a mechanism, a quantity or a prediction), `partly` (one layer of it), `silent` (nothing: a
gap) or `conflicts` (the books claim what its evidence goes against). An anchor is the books' own words, and must stand
in its file. The first set is Phil. Trans. B 378(1870), "Concepts in interaction": the test of what the theory does for
the social. Its finding is the silence: [T]-Theory's social is bodies in time with each other, and it has no account
of language between people. Compiled (`native_decide`: strings compared).
-/

open ReadingData

namespace Reading

def set_ (r : Row) : String := r.1
def doi (r : Row) : String := r.2.1
def verdict (r : Row) : String := r.2.2.2.1
def file (r : Row) : String := r.2.2.2.2.1
def quote (r : Row) : String := r.2.2.2.2.2.1
def lineNo (r : Row) : Nat := r.2.2.2.2.2.2.1
def lineText (r : Row) : String := r.2.2.2.2.2.2.2

/-- `q` stands somewhere in `t`. -/
def holds (t q : String) : Bool := (List.range (t.length + 1)).any fun i => (t.drop i).startsWith q

def verdicts : List String := ["adds", "partly", "silent", "conflicts"]

/-- A verdict other than silence must say where in the books; silence must not. -/
def anchored (r : Row) : Bool :=
  if verdict r == "silent" then file r == "" && quote r == "" else file r != "" && quote r != ""

/-- The anchor stands in its file: a line holds the quote. -/
def stands (r : Row) : Bool := file r == "" || (lineNo r != 0 && holds (lineText r) (quote r))

def rowsOf (s : String) : List Row := rows.filter (set_ · == s)

/-- Every paper of the issue read exactly once, and no row for a paper outside it. -/
def covered : Bool :=
  sets.all fun (s, _, ds) =>
    ds.all (fun d => ((rowsOf s).filter (doi · == d)).length == 1) && (rowsOf s).all (fun r => ds.contains (doi r))

def count (s v : String) : Nat := ((rowsOf s).filter (verdict · == v)).length

theorem covered_ok : covered = true := by native_decide
theorem verdicts_ok : (rows.all fun r => verdicts.contains (verdict r)) = true := by native_decide
theorem anchored_ok : (rows.all anchored) = true := by native_decide
theorem anchors_stand : (rows.all stands) = true := by native_decide

/-- "Concepts in interaction": 23 papers; two the books add to, four they speak to in part, seventeen they are silent
on, none they conflict with. -/
theorem concepts_in_interaction :
    ((rowsOf "rstb-378-1870").length, count "rstb-378-1870" "adds", count "rstb-378-1870" "partly",
      count "rstb-378-1870" "silent", count "rstb-378-1870" "conflicts") = (23, 2, 4, 17, 0) := by native_decide

/-- "Levels and minds" (ISS-163's fishing): 21 works; none the books add to, six they speak to in part, fifteen they
are silent on (most of them theories the programme missed: causal emergence, minds at every scale, Markov blankets,
Gaia, biosemiotics), none they conflict with. -/
theorem levels_and_minds :
    ((rowsOf "levels-and-minds").length, count "levels-and-minds" "adds", count "levels-and-minds" "partly",
      count "levels-and-minds" "silent", count "levels-and-minds" "conflicts") = (21, 0, 6, 15, 0) := by native_decide

-- whether the issue's own DOI list was here (Me) or only the table's
#eval sets.map fun (s, k, ds) => (s, if k then "issue list from Me" else "table's own list", ds.length)
-- each anchor and the line it stands on
#eval rows.filter (file · != "") |>.map fun r => (doi r, verdict r, file r, lineNo r)

end Reading
