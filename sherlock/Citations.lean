/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import CitationsData

/-!
# References listed and never cited (ISS-130)

Every paper's reference list against its text, in the three forms the papers cite in: author and year ("Anand et
al., 1999"; "Anand and Scalzo (2000)"), a pandoc key (`[@ho1998]`), or a name alone ("Popp argues"). `sherlock/
citations.py` copies the entries and the citations (`CitationsData`); here each entry is decided:

* **cited**: its key is in the text, or its year stands in the text with its first author's surname just before it;
* **named**: its author is named in the text but never with the year (discussed, not cited: add the year);
* **never cited**: neither (cite it where the paper discusses it, or drop it).

A `nocite:` list is how a citeproc paper lists a work it never cites, so its entries count by key only. Each paper's
findings are pinned; fixing a paper changes them. Compiled (`native_decide`: strings compared).
-/

open CitationsData

namespace Citations

/-- `p` occurs in `s` (both lower case). -/
def has (s p : String) : Bool := p != "" && (s.splitOn p).length > 1

/-- The surname's last word (van der Kolk → kolk), as the text's capitalised words are kept. -/
def lastWord (s : String) : String := ((s.splitOn " ").filter (· != "")).getLastD s

def status (p : Paper) (e : String × String × String × String) : String :=
  let (sur, year, key, _) := e
  if p.keys.contains key then "cited"
  else if sur != "" && p.windows.any (fun (y, w) => y == year && has w sur) then "cited"
  else if sur != "" && p.names.contains (lastWord sur) then "named"
  else "never cited"

/-- A paper's entries in one state: (surname or key, year). -/
def inState (st : String) (p : Paper) : List (String × String) :=
  (p.entries.filter (status p · == st)).map fun (s, y, k, _) => (if s == "" then k else s, y)

def report (st : String) : List (String × List (String × String)) :=
  (papers.map fun p => (p.file, inState st p)).filter (!·.2.isEmpty)

def count (st : String) : Nat := (papers.map fun p => (inState st p).length).foldl (· + ·) 0

#eval s!"{papers.length} papers, {(papers.map (·.entries.length)).foldl (· + ·) 0} entries: {count "cited"} cited, {count "named"} named only, {count "never cited"} never cited"
#eval report "never cited"
#eval report "named"

/-- Per paper, how many entries in a state. -/
def perPaper (st : String) : List (String × Nat) := (report st).map fun (f, xs) => (f, xs.length)

/-- The first run (9 Dec 01:5x) found 54 entries never cited in 12 papers and 16 named only in 4 (the earlier counts
were wrong both ways: 30 by any surname, so co-authors counted; 59 by first author and year, blind to keys and names).
Fixed the same night, paper by paper: each work cited where the paper discusses it, or dropped from a `nocite:` list
where it does not; one fabricated entry (Garfinkel 2016) and two garbled ones (P2's Shadows, Rotondo) corrected. Now
every listed work is cited. -/
theorem every_entry_cited : count "never cited" = 0 ∧ count "named" = 0 := by native_decide

#eval perPaper "never cited"

/-! ## The rules, on worked examples -/

private def ex : Paper :=
  { file := "x", entries := [("anand", "1999", "anand1999", ""), ("popp", "2003", "popp2003", ""),
      ("felitti", "1998", "felitti1998", ""), ("", "1982", "hopfield1982neural", "nocite")],
    windows := [("1999", "(anand et al., ")], keys := [], names := ["anand", "popp"] }

example : status ex ("anand", "1999", "anand1999", "") = "cited" := by native_decide
example : status ex ("popp", "2003", "popp2003", "") = "named" := by native_decide
example : status ex ("felitti", "1998", "felitti1998", "") = "never cited" := by native_decide
example : status ex ("", "1982", "hopfield1982neural", "nocite") = "never cited" := by native_decide

end Citations
