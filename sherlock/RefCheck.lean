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
* **registered elsewhere**: Crossref has no such DOI but doi.org resolves it (DataCite: Zenodo, arXiv);
* **doi broken**: no registrar has it;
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

def words (s : String) : List String := (s.splitOn " ").filter (· != "")

/-- Two titles agree: equal; or one opens the other (a subtitle dropped on one side); or, of the shorter's words, at
least four in five are the other's (a record's "LVIII" or "VIII" before the title, a spelling, a word changed). -/
def titlesAgree (a b : String) : Bool :=
  let wa := words a
  let wb := words b
  let n := min wa.length wb.length
  a != "" && b != "" && (a == b || (n ≥ 3 && (a.startsWith b || b.startsWith a)) ||
    (n ≥ 3 && 5 * (if wa.length ≤ wb.length then wa.filter wb.contains else wb.filter wa.contains).length ≥ 4 * n))

/-- Two surnames agree: equal, or one inside the other (van der Kolk, kolk); a record with no personal first author
(a collaboration: Planck, the EHT) agrees with any. -/
def authorsAgree (a b : String) : Bool :=
  a == b || b == "" || (a != "" && ((a.splitOn b).length > 1 || (b.splitOn a).length > 1))

/-- Under a DOI the work is already pinned down, so less is asked of the title: identical titles (a collaboration's
record may name another first author), or one inside the other (a short record title: "Cyc", "String Theory", "II On
Denoting"), or the authors agreeing and half the shorter title's words shared (an umlaut a record dropped). -/
def doiAgrees (a b ourA crA : String) : Bool :=
  let wa := words a
  let wb := words b
  let n := min wa.length wb.length
  a == b || (titlesAgree a b && authorsAgree ourA crA) ||
    (authorsAgree ourA crA && ((a.splitOn b).length > 1 || (b.splitOn a).length > 1 ||
      2 * (if wa.length ≤ wb.length then wa.filter wb.contains else wb.filter wa.contains).length ≥ n))

def verdict (e : Entry) : String :=
  if how e == "doi" then
    if crTitle e == "" then (if e.2.2.2.2.2.2.2.2.2 == "doi.org:ok" then "registered elsewhere" else "doi broken")
    else if doiAgrees (ourTitle e) (crTitle e) (ourAuthor e) (crAuthor e) then "match"
    else "doi mismatch"
  else if titlesAgree (ourTitle e) (crTitle e) && authorsAgree (ourAuthor e) (crAuthor e) then "match"
  else "not found"

def inState (st : String) : List Entry := entries.filter (verdict · == st)

def count (st : String) : Nat := (inState st).length

#eval s!"{entries.length} entries: {count "match"} match, {count "doi mismatch"} DOI mismatches, {count "registered elsewhere"} registered elsewhere, {count "doi broken"} DOIs broken, {count "not found"} not found"
#eval (inState "doi mismatch").map fun e => (key e, ourTitle e, crTitle e, crAuthor e)
#eval (inState "doi broken").map key
/-- Found (9 Dec 02:xx, the first run): one DOI pointing at another work (Schore 2001's, at Kivijärvi et al.) and four
no registrar has (a refused PsyArXiv preprint's for the Soma-Field paper; Einthoven 1903, de Bruijn 1970, Prialnik
2009), on top of Garfinkel 2016's found by hand the same night. All fixed from Crossref (Prialnik's book has no DOI
there: dropped). Now every DOI resolves to its own work. -/
theorem every_doi_its_work : count "doi mismatch" = 0 ∧ count "doi broken" = 0 := by native_decide

/-- The suspicious kind of "not found": an article (a book is often missing from Crossref). -/
def articlesNotFound : List (String × String) :=
  ((inState "not found").filter (·.2.1 == "article")).map fun e => (key e, ourTitle e)
#eval articlesNotFound.length
#eval articlesNotFound

/-! ## The rules, on worked examples -/

example : titlesAgree "the perception of phantom limbs the d o hebb lecture" "the perception of phantom limbs" = true := by
  native_decide
example : titlesAgree "interoception in autism a review and research agenda"
    "understanding autism and other neurodevelopmental disorders" = false := by native_decide
example : authorsAgree "van der kolk" "kolk" = true := by native_decide
example : titlesAgree "on the physical character of the lines of magnetic force"
    "lviii on the physical character of the lines of magnetic force" = true := by native_decide

end RefCheck
