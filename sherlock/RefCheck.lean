/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import RefCheckData

/-!
# Every reference exists (ISS-130)

Each entry of paper/bibliography.bib against the record Crossref returns for it (`sherlock/refcheck.py`, cached):
by its DOI where it has one, else the top hit of a title-and-author search. Decided here:

* **match**: the titles agree (equal, or one the other's opening: a subtitle dropped) and so do the first authors;
* **doi mismatch**: the entry's DOI belongs to another work. The strong sign of a fabricated entry (Garfinkel 2016's
  was Homberg et al.'s, found 9 Dec): to fix first;
* **doi unknown**: Crossref has no such DOI;
* **not found**: no DOI, and the search's top hit is another work. Often a book, which Crossref covers poorly: not
  an error, but unverified.

Titles and names arrive normalised (lower case, accents and LaTeX removed). Compiled (`native_decide`).
-/

open RefCheckData

namespace RefCheck

def key (e : Entry) : String := e.1
def how (e : Entry) : String := e.2.2.1
def ourTitle (e : Entry) : String := e.2.2.2.1
def ourAuthor (e : Entry) : String := e.2.2.2.2.1
def crTitle (e : Entry) : String := e.2.2.2.2.2.2.1
def crAuthor (e : Entry) : String := e.2.2.2.2.2.2.2.1

/-- Two titles agree: equal, or one opens the other (a subtitle dropped on one side), at least three words long. -/
def titlesAgree (a b : String) : Bool :=
  a != "" && b != "" && (a == b ||
    (((a.splitOn " ").length ≥ 3 || (b.splitOn " ").length ≥ 3) && (a.startsWith b || b.startsWith a)))

/-- Two surnames agree: equal, or one inside the other (van der Kolk, kolk). -/
def authorsAgree (a b : String) : Bool :=
  a == b || (a != "" && b != "" && ((a.splitOn b).length > 1 || (b.splitOn a).length > 1))

def verdict (e : Entry) : String :=
  if how e == "doi" then
    if crTitle e == "" then "doi unknown"
    else if titlesAgree (ourTitle e) (crTitle e) && authorsAgree (ourAuthor e) (crAuthor e) then "match"
    else "doi mismatch"
  else if titlesAgree (ourTitle e) (crTitle e) && authorsAgree (ourAuthor e) (crAuthor e) then "match"
  else "not found"

def inState (st : String) : List Entry := entries.filter (verdict · == st)

def count (st : String) : Nat := (inState st).length

#eval s!"{entries.length} entries: {count "match"} match, {count "doi mismatch"} DOI mismatches, {count "doi unknown"} DOIs unknown, {count "not found"} not found"
#eval (inState "doi mismatch").map fun e => (key e, ourTitle e, crTitle e, crAuthor e)
#eval (inState "doi unknown").map key

/-! ## The rules, on worked examples -/

example : titlesAgree "the perception of phantom limbs the d o hebb lecture" "the perception of phantom limbs" = true := by
  native_decide
example : titlesAgree "interoception in autism a review and research agenda"
    "understanding autism and other neurodevelopmental disorders" = false := by native_decide
example : authorsAgree "van der kolk" "kolk" = true := by native_decide

end RefCheck
