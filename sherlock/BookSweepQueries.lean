/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import BookSweep

/-!
# The chats against each book (ISS-114, dev-done point 7)

Run by `make -C sherlock book-sweep`: for each book, the pending threads that touch it, to triage by hand. The
acceptance test first: the sweep finds the author's helicopter orchestra for the music book unasked.
-/
open BookSweep

#guard found musicArts "20260605_204722" "helicopter-orchestra"

#eval books.map fun s => (s.book, (sweep Chats.all s).length)

#eval sweepTopics Chats.all geophysics
#eval sweepTopics Chats.all physics
#eval sweepTopics Chats.all philosophy
#eval sweepTopics Chats.all complexSystems
#eval sweepTopics Chats.all musicArts
#eval sweepTopics Chats.all formalMathematics
#eval sweepTopics Chats.all computerScience
#eval sweepTopics Chats.all neuroscience
#eval sweepTopics Chats.all astrophysicsCosmology
