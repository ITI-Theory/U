/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import ThinkersData

/-!
# The books against the visuals, both ways (ISS-151)

The names in the philosophy book's Philosophers' Ledger (Appendix C) against what the machine shows (the TIME axis's
philosophy band, the Great Hall's doors), and every book's text against the machine's names (`ThinkersData`, read by
`sherlock/thinkers.py`). What is missing where is pinned: each gap is the author's to close, by adding it to a book (a
new version, never a published paper edited in place), to the machine, or by dropping it (ISS-151). Compiled
(`native_decide`: names compared).
-/

open ThinkersData

namespace Thinkers

def shown : List String := machine.flatMap (·.2.2)
def booksOf (n : String) : List String := (mentions.lookup n).getD []

/-- The ledger's figures the machine shows nowhere (none of the row's names on the TIME axis or at a Hall door). -/
def notShown : List String := (ledger.filter (fun (_, ns) => !ns.any shown.contains)).map (·.1)

/-- What the machine shows that no book mentions. -/
def inNoBook : List String := (machine.filter (fun (_, _, ns) => ns.all (fun n => (booksOf n).isEmpty))).map (·.2.1)

/-- What the machine shows that only the philosophy book mentions. -/
def onlyPhilosophy : List String :=
  (machine.filter (fun (_, _, ns) => ns.all (fun n => booksOf n == ["book-philosophy"]))).map (·.2.1)

/-- The ledger's figures the machine shows nowhere: Köhler and Lewin (the TIME axis has their school, Gestalt / field
psychology, not their names). -/
theorem not_shown_pinned : notShown = ["Köhler and Lewin"] := by native_decide

/-- What the machine shows that no book mentions: four of the TIME axis's eras. -/
theorem in_no_book_pinned :
    inNoBook = ["al-Khwarizmi and algebra", "Fibonacci / Liber Abaci", "Russian avant-garde / Suprematism and Constructivism",
      "Pop Art / Warhol"] := by native_decide

-- what the machine shows that only the philosophy book mentions (expected for most thinkers; the Hall's Gabriel among them)
#eval onlyPhilosophy.eraseDups

end Thinkers
