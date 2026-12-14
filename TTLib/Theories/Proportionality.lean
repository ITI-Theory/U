/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Mathlib.Order.Fin.Basic
import TTLib.Core.Claims

/-!
# Proportionality in punishment as a model (ISS-176, the Law volume; ISS-141, the DSL's second outside user)

Andrew von Hirsch, "Proportionality in the Philosophy of Punishment", Crime and Justice 16 (1992) 55-98, doi
10.1086/449204, written as a model into which a sentencing law is plugged. The theory's vocabulary is a trimmed subset
of OpenCyc's law (`cycSubset`, quoted from OpenCyc's UniversalVocabularyMt, HumanSocialLifeMt and HumanActivitiesMt; to
come from `TTLib.Cyc` once OpenCyc moves into TTLib, ISS-179).

The theory's shape: a seriousness order on offences (harm and culpability), a severity scale on sanctions, and the
requirements that tie them. Ordinal proportionality (parity, rank-ordering, spacing) is decidable on any given scale;
cardinal proportionality (the scale's anchoring) is underdetermined by the ordinal requirements, and that is a theorem
here, not a remark. Prior record's limited weight is von Hirsch's "progressive loss of mitigation": a first offender's
discount, lost over a few convictions, after which record adds nothing.

A law plugs in as a `Scale`: the US Sentencing Table is judged against these requirements in
`TTLib.Books.Law.SentencingJudge` (rank-ordering and spacing hold; limited weight refuted).
-/

namespace TTLib.Theories.Proportionality

/-- The law subset of OpenCyc the model uses, each fact as OpenCyc's native Lean names it (`A ⊑ B`: every A is a B;
`A ∈ B`: A is one of the Bs), with the microtheory it comes from. -/
def cycSubset : List (String × String) :=
  [("CriminalAct ⊑ IllegalAction", "UniversalVocabularyMt"),
   ("CriminalAct ⊑ HumanActivity", "UniversalVocabularyMt"),
   ("CriminalAct ∈ ActTypeCommonlyConsideredCriminal", "HumanSocialLifeMt"),
   ("Criminal ⊑ Person", "UniversalVocabularyMt"),
   ("Punishment ⊑ NormativeSpecification", "UniversalVocabularyMt"),
   ("LegalCode ⊑ CodeOfConduct", "UniversalVocabularyMt"),
   ("Law ⊑ GovernmentCOC", "UniversalVocabularyMt"),
   ("CourtCase ⊑ LegalConflict", "UniversalVocabularyMt")]

/-- A sentencing law: for each offence and prior record, a sanction's severity. `O` carries the seriousness order. -/
structure Scale (O R : Type) where
  seriousness : O → Nat
  severity : O → R → Nat

variable {O R : Type}

/-- Parity: equally serious offences, with the same record, are punished equally severely. -/
def Parity (s : Scale O R) : Prop :=
  ∀ a b r, s.seriousness a = s.seriousness b → s.severity a r = s.severity b r

/-- Rank-ordering, read with `≤`: an offence no more serious is never punished more severely, record held fixed. (Read
strictly, with `<`, it would not contain parity.) -/
def RankOrdered (s : Scale O R) : Prop :=
  ∀ a b r, s.seriousness a ≤ s.seriousness b → s.severity a r ≤ s.severity b r

/-- Ordinal proportionality: rank-ordering (which brings parity with it). -/
def Ordinal (s : Scale O R) : Prop := RankOrdered s

theorem ordinal_parity (s : Scale O R) (h : Ordinal s) : Parity s := by
  intro a b r e
  exact Nat.le_antisymm (h a b r (Nat.le_of_eq e)) (h b a r (Nat.le_of_eq e.symm))

/-- A finite law indexed by levels is ordinally proportionate as soon as each level is punished no more mildly than the
one below: the adjacent check (linear) decides the theory's predicate (quadratic) faithfully. -/
theorem ordinal_of_adjacent {n : ℕ} (s : Scale (Fin (n + 1)) R) (hs : ∀ a, s.seriousness a = a.val)
    (h : ∀ (i : Fin n) r, s.severity i.castSucc r ≤ s.severity i.succ r) : Ordinal s := by
  intro a b r hab
  rw [hs, hs] at hab
  have hm : Monotone (fun a => s.severity a r) := Fin.monotone_iff_le_succ.mpr fun i => h i r
  exact hm (Fin.le_iff_val_le_val.mpr hab)

/-- The same law, re-anchored: every severity passed through a monotone map (a harsher or milder scale). -/
def reanchor (s : Scale O R) (f : Nat → Nat) : Scale O R :=
  { seriousness := s.seriousness, severity := fun a r => f (s.severity a r) }

/-- Cardinal anchoring is underdetermined: any monotone re-anchoring of an ordinally proportionate scale is ordinally
proportionate too. The ordinal requirements cannot say how harsh the scale as a whole should be. -/
theorem anchoring_free (s : Scale O R) (f : Nat → Nat) (hf : ∀ x y, x ≤ y → f x ≤ f y) (h : Ordinal s) :
    Ordinal (reanchor s f) :=
  fun a b r e => hf _ _ (h a b r e)

/-- Progressive loss of mitigation, with records numbered 0, 1, 2, ...: severity never falls as record grows, and from
record `k` on, record adds nothing. -/
def LimitedWeight (s : Scale O Nat) (k : Nat) : Prop :=
  (∀ a r, s.severity a r ≤ s.severity a (r + 1)) ∧ ∀ a r, k ≤ r → s.severity a r = s.severity a k

/-- A record never lowers severity, however many convictions are added. -/
theorem severity_mono (s : Scale O Nat) (hm : ∀ a r, s.severity a r ≤ s.severity a (r + 1)) :
    ∀ a r n, s.severity a r ≤ s.severity a (r + n) := by
  intro a r n
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih => exact Nat.le_trans ih (hm a (r + n))

/-- Under limited weight, no record is ever punished above the plateau: record's whole weight is the lost discount. -/
theorem limitedWeight_bounded (s : Scale O Nat) (k : Nat) (h : LimitedWeight s k) :
    ∀ a r, s.severity a r ≤ s.severity a k := by
  intro a r
  rcases Nat.lt_or_ge r k with hr | hr
  · have := severity_mono s h.1 a r (k - r)
    rwa [Nat.add_sub_cancel' (Nat.le_of_lt hr)] at this
  · exact Nat.le_of_eq (h.2 a r hr)

def cAnchoring : Claim where
  id := "Proportionality.anchoring-free"
  text := "Within von Hirsch's theory, the ordinal requirements leave the scale's anchoring free: any monotone \
    re-anchoring of an ordinally proportionate scale is ordinally proportionate. A theorem about the theory, not about \
    any law."
  statement := ∀ (s : Scale Nat Nat) (f : Nat → Nat), (∀ x y, x ≤ y → f x ≤ f y) → Ordinal s → Ordinal (reanchor s f)

instance : Witness cAnchoring := .of fun s f hf h => anchoring_free s f hf h

def cParity : Claim where
  id := "Proportionality.rank-gives-parity"
  text := "Within the theory, rank-ordering read with ≤ (an offence no more serious is never punished more) brings \
    parity with it: such a scale punishes equally serious offences equally. Read strictly it would not."
  statement := ∀ s : Scale Nat Nat, Ordinal s → Parity s

instance : Witness cParity := .of fun s h => ordinal_parity s h

def cPlateau : Claim where
  id := "Proportionality.limited-weight-bounded"
  text := "Within the theory, progressive loss of mitigation bounds prior record: once the discount is lost, no further \
    conviction raises the sentence."
  statement := ∀ (s : Scale Nat Nat) (k : Nat), LimitedWeight s k → ∀ a r, s.severity a r ≤ s.severity a k

instance : Witness cPlateau := .of fun s k h => limitedWeight_bounded s k h

def cAdjacent : Claim where
  id := "Proportionality.adjacent-decides-ordinal"
  text := "A finite law indexed by levels is ordinally proportionate as soon as each level is punished no more mildly \
    than the one below: the linear adjacent check decides the theory's quadratic predicate faithfully."
  statement := ∀ (n : ℕ) (s : Scale (Fin (n + 1)) Nat), (∀ a, s.seriousness a = a.val) →
    (∀ (i : Fin n) r, s.severity i.castSucc r ≤ s.severity i.succ r) → Ordinal s

instance : Witness cAdjacent := .of fun _ s hs h => ordinal_of_adjacent s hs h

/-- The theory's empirical premise, about the world: that people rank offences' seriousness much alike (the consensus
the ordinal scale presupposes). Open: the model records no survey. -/
opaque seriousnessConsensus : Prop

def cConsensus : Claim where
  id := "Proportionality.seriousness-consensus"
  text := "Premise: people rank the seriousness of offences much alike, so a seriousness order exists to scale against. \
    Open: no survey is recorded here."
  statement := seriousnessConsensus

def claims : List Claim := [cAnchoring, cParity, cPlateau, cAdjacent, cConsensus]

end TTLib.Theories.Proportionality
