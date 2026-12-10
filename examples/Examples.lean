/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Symbolic
import TTLib.Books.FormalMathematics

/-!
# The examples, written by Lean (examples/README.md)

`make examples` runs this file: the formal-mathematics volume's ledger in symbols. `make examples-check` writes
the same into bld/examples and compares.
-/

#symbolic "examples/formal-mathematics.ledger.txt" TTLib.Books.FormalMathematics.ledger
