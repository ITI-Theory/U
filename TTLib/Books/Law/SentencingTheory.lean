/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Theories.Proportionality
import TTLib.Books.Law.SentencingJudge

/-!
# Law: the US Sentencing Table plugged into von Hirsch's theory (ISS-141, friction 6; ISS-176)

The judge `SentencingJudge` decides P1 with a Boolean that restates rank-ordering over the table. Here the table is
plugged into the theory itself, as a finite `Scale` (offence levels `Fin 43`, criminal history categories `Fin 6`), and
the theory's own predicate `Ordinal` is decided on it: the law is judged by the theory, not by a paraphrase of it. The
two agree, and the agreement is a theorem.
-/

namespace TTLib.Books.Law.SentencingTheory

open TTLib Theories.Proportionality Sentencing

/-- A sentencing table as a scale: seriousness is the offence level, severity the range's minimum in months. -/
def scaleOf (t : List Level) : Scale (Fin 43) (Fin 6) where
  seriousness a := a.val
  severity a r := (SentencingJudge.cell t (a.val + 1) r.val).lo

instance (t : List Level) : Decidable (Ordinal (scaleOf t)) := by
  unfold Ordinal RankOrdered; infer_instance

/-- Ordinal proportionality, the theory's own predicate, holds of the US table's minimums as transcribed. -/
theorem us_ordinal : Ordinal (scaleOf table) := by decide +kernel

/-- And so parity, by the theory's theorem. -/
theorem us_parity : Parity (scaleOf table) := ordinal_parity _ us_ordinal

def cOrdinal : Claim where
  id := "Law.us-table-ordinal-by-theory"
  text := "Plugged into von Hirsch's theory as a finite scale, the US Sentencing Table's minimums satisfy the theory's \
    own predicate of ordinal proportionality, decided by the kernel."
  statement := ∀ [SentencingJudge.Recorded], Ordinal (scaleOf SentencingJudge.tableObs)

instance : Witness cOrdinal := .of fun {h} => by rw [h.table]; exact us_ordinal

end TTLib.Books.Law.SentencingTheory
