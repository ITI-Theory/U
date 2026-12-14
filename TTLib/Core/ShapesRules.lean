/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Aesop

/-!
# The shapes' Aesop rule set (ISS-141, SHAPES)

A rule set `Shapes` for Aesop, so that placing a theory under a shape needs no hints at the call: `aesop (rule_sets :=
[Shapes])`. The shapes' definitions are registered as unfold rules in `TTLib.Core.Shapes`, the theories' key lemmas in
`TTLib.Theories.Shapes`, with two arithmetic finishers (`linarith`, `positivity`) as unsafe tactic rules. Here only
the declaration: Aesop requires a rule set to be declared in a module of its own.
-/

declare_aesop_rule_sets [Shapes]
