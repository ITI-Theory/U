/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Social Science: conventions and committed minorities, the record (ISS-176), written by books/T-Theory/social-science/conventions.py on 2026-12-13

Centola, Becker and Baronchelli 2018, their complete trial data: per trial, the group's size, the committed
confederates, and the alternative name's adoption in the last round (per mille). Registered with the paper's headline
known (ISSUES.md, ISS-176, commit 51a4e1d2), a transfer test; judged in `ConventionsJudge`. Generated: do not edit.
-/

namespace TTLib.Books.SocialScience.Conventions

structure Trial where
  id : Nat
  size : Nat
  committed : Nat
  altPerMille : Nat
  deriving Repr, Inhabited

def trials : List Trial :=
  [⟨1, 20, 4, 0⟩,
   ⟨2, 20, 5, 933⟩,
   ⟨3, 21, 4, 67⟩,
   ⟨4, 18, 5, 1000⟩,
   ⟨5, 29, 6, 80⟩,
   ⟨6, 26, 8, 1000⟩,
   ⟨7, 26, 5, 53⟩,
   ⟨8, 29, 8, 696⟩,
   ⟨9, 30, 5, 0⟩,
   ⟨10, 30, 8, 750⟩]

end TTLib.Books.SocialScience.Conventions
