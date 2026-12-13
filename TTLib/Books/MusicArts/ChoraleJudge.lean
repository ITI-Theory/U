/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.MusicArts.Chorale

/-!
# Music and Arts: composition as attractor traversal, judged (ISS-176)

Registered before any code (ISSUES.md, ISS-176, commit 79bb1460); the record `Chorale` is written by
books/T-Theory/music-arts/chorale_energy.py. C1: an arch (the middle above both ends, over all phrases, and in at least
60% of phrases). C2: the end below the start. C3, a check: at least 90% of chorales end on I or i.
-/

namespace TTLib.Books.MusicArts.ChoraleJudge

open TTLib Chorale

opaque phrasesObs : List Phrase
opaque tonicObs : Nat

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  phrases : phrasesObs = Chorale.phrases
  tonic : tonicObs = Chorale.tonicEndings

def sumStart (ps : List Phrase) : Nat := (ps.map (·.start)).sum
def sumMiddle (ps : List Phrase) : Nat := (ps.map (·.middle)).sum
def sumFinish (ps : List Phrase) : Nat := (ps.map (·.finish)).sum
def arches (ps : List Phrase) : Nat := (ps.filter fun p => decide (p.start < p.middle ∧ p.finish < p.middle)).length

def cC1 : Claim where
  id := "MusicArts.c1-arch"
  text := "Registered C1, composition as departure and return: over Bach's 2,121 chorale phrases the middle fifth's \
    mean energy (rarity) exceeds both ends', and the middle exceeds both ends in at least 60% of the phrases. The \
    first part holds; the second does not: 943 phrases of 2,121 (44%) are arches. The arch is in the average, not the \
    rule."
  statement := ∀ [Recorded], sumStart phrasesObs < sumMiddle phrasesObs ∧ sumFinish phrasesObs < sumMiddle phrasesObs ∧
    3 * phrasesObs.length ≤ 5 * arches phrasesObs
  denial := ∀ [Recorded], ¬ (sumStart phrasesObs < sumMiddle phrasesObs ∧ sumFinish phrasesObs < sumMiddle phrasesObs ∧
    3 * phrasesObs.length ≤ 5 * arches phrasesObs)

set_option maxRecDepth 20000 in
instance : Refutation cC1 := .ofDenial fun {h} => by rw [h.phrases]; decide

def cArchMean : Claim where
  id := "MusicArts.arch-in-the-mean"
  text := "In the mean over all phrases the arch is there: the middle fifth's energy (2.55) above the start's (2.30) \
    and the end's (2.34)."
  statement := ∀ [Recorded], sumStart phrasesObs < sumMiddle phrasesObs ∧ sumFinish phrasesObs < sumMiddle phrasesObs

set_option maxRecDepth 20000 in
instance : Witness cArchMean := .of fun {h} => by rw [h.phrases]; decide

def cC2 : Claim where
  id := "MusicArts.c2-deeper-return"
  text := "Registered C2: the return lands deeper than the departure (the end's mean energy below the start's). It \
    does not: 2.34 against 2.30."
  statement := ∀ [Recorded], sumFinish phrasesObs < sumStart phrasesObs
  denial := ∀ [Recorded], ¬ sumFinish phrasesObs < sumStart phrasesObs

set_option maxRecDepth 20000 in
instance : Refutation cC2 := .ofDenial fun {h} => by rw [h.phrases]; decide

def cC3 : Claim where
  id := "MusicArts.c3-tonic-endings"
  text := "Registered C3, a check: at least 90% of the chorales end on I or i by music21's key analysis. 314 of 371 \
    (85%): modal endings and the key analysis's own errors among them."
  statement := ∀ [Recorded], 9 * Chorale.chorales ≤ 10 * tonicObs
  denial := ∀ [Recorded], ¬ 9 * Chorale.chorales ≤ 10 * tonicObs

instance : Refutation cC3 := .ofDenial fun {h} => by rw [h.tonic]; decide

def claims : List Claim := [cC1, cArchMean, cC2, cC3]

end TTLib.Books.MusicArts.ChoraleJudge
