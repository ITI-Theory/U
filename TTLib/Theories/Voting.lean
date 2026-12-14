/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims

/-!
# Voting rules against the landscape (ISS-176, the PPE volume)

`TTLib.Theories.SocialChoice` shows that adding people's energies gives a social ordering that escapes Arrow by using
cardinal, comparable information. Real elections use ordinal ballots, and the classical rules sit on either side of
that escape.

* `condorcet_cycle`: majority rule over three voters with rotated rankings is cyclic: x beats y, y beats z, z beats x.
  Majority comparison has no landscape: no function whose lower values it always prefers.
* `borda_is_landscape`: Borda's count is the summed landscape with each voter's rank positions as energies, so it is
  always an ordering.
* `borda_not_iia`: and it pays for that with Arrow's independence: moving a third alternative, with nobody's ranking
  of x against y changed, reverses society's verdict on x and y.
* `borda_manipulable`: voters can gain by misreporting: two who prefer y turn x's win into y's by ranking x last.
-/

namespace TTLib.Theories.Voting

/-- Three alternatives. -/
inductive Alt | x | y | z
  deriving DecidableEq, Repr

open Alt

/-- A ballot: the alternatives from best to worst. -/
abbrev Ballot := List Alt

/-- A ballot's rank of an alternative: 0 for the top. -/
def rank (b : Ballot) (a : Alt) : Nat := b.idxOf a

/-- `a` beats `c` by majority: more ballots rank `a` above `c` than below. -/
def beats (bs : List Ballot) (a c : Alt) : Bool :=
  decide ((bs.filter fun b => decide (rank b c < rank b a)).length < (bs.filter fun b => decide (rank b a < rank b c)).length)

/-- The rotated profile behind Condorcet's paradox. -/
def rotated : List Ballot := [[x, y, z], [y, z, x], [z, x, y]]

/-- Majority rule is cyclic on the rotated profile. -/
theorem condorcet_cycle : beats rotated x y = true ∧ beats rotated y z = true ∧ beats rotated z x = true := by
  decide

/-- No landscape represents a cyclic majority: if lower energy always meant majority preference, energy would fall
round a cycle and return to itself. -/
theorem no_landscape_for_cycle (E : Alt → Int)
    (h : ∀ a c, beats rotated a c = true → E a < E c) : False := by
  have h1 := h x y condorcet_cycle.1
  have h2 := h y z condorcet_cycle.2.1
  have h3 := h z x condorcet_cycle.2.2
  omega

/-- Borda's score, as an energy: the sum of the ranks (lower is better). -/
def borda (bs : List Ballot) (a : Alt) : Nat := (bs.map fun b => rank b a).sum

/-- Borda's count is the summed landscape whose energies are the rank positions: an ordering, always. -/
theorem borda_is_landscape (bs : List Ballot) (a c : Alt) : borda bs a ≤ borda bs c ∨ borda bs c ≤ borda bs a :=
  Nat.le_total _ _

/-- Two profiles in which every voter ranks `x` against `y` the same way; only `z` moves. -/
def before : List Ballot := [[x, y, z], [x, y, z], [x, y, z], [y, z, x], [y, z, x]]
def after : List Ballot := [[x, z, y], [x, z, y], [x, z, y], [y, x, z], [y, x, z]]

/-- Borda's count breaks Arrow's independence: the same x-against-y rankings, opposite verdicts on x and y. -/
theorem borda_not_iia :
    (∀ i : Fin 5, decide (rank (before.getD i []) x < rank (before.getD i []) y) =
      decide (rank (after.getD i []) x < rank (after.getD i []) y)) ∧
    borda before y < borda before x ∧ borda after x < borda after y := by
  decide

/-- Borda is manipulable: with the honest ballots `x` wins; the two voters who prefer `y` move `x` from second to
last and turn the win to `y`. -/
def honest : List Ballot := [[x, y, z], [x, y, z], [x, y, z], [y, x, z], [y, x, z]]
def strategic : List Ballot := [[x, y, z], [x, y, z], [x, y, z], [y, z, x], [y, z, x]]

theorem borda_manipulable :
    borda honest x < borda honest y ∧ borda strategic y < borda strategic x := by
  decide

def cCycle : Claim where
  id := "Voting.condorcet-cycle"
  text := "Majority rule can be cyclic (Condorcet's paradox), so no landscape represents it: energy would fall round \
    the cycle and return to itself."
  statement := ∀ E : Alt → Int, (∀ a c, beats rotated a c = true → E a < E c) → False

instance : Witness cCycle := .of no_landscape_for_cycle

def cBorda : Claim where
  id := "Voting.borda-landscape-not-iia"
  text := "Borda's count is the summed landscape with rank positions as energies, so it always orders the \
    alternatives, and it breaks Arrow's independence: moving a third alternative reverses society's verdict on two \
    others whose relative rankings nobody changed."
  statement := (∀ (bs : List Ballot) (a c : Alt), borda bs a ≤ borda bs c ∨ borda bs c ≤ borda bs a) ∧
    borda before y < borda before x ∧ borda after x < borda after y

instance : Witness cBorda := .of ⟨borda_is_landscape, borda_not_iia.2⟩

def cManipulable : Claim where
  id := "Voting.borda-manipulable"
  text := "Borda's count is manipulable: two voters who prefer y can turn x's win into y's by ranking x last instead \
    of second."
  statement := borda honest x < borda honest y ∧ borda strategic y < borda strategic x

instance : Witness cManipulable := .of borda_manipulable

def claims : List Claim := [cCycle, cBorda, cManipulable]

end TTLib.Theories.Voting
