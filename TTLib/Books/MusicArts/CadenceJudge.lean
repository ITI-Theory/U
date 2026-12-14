/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.MusicArts.Cadence

/-!
# Music and Arts: the cadence as a basin's floor, judged (ISS-176)

Registered in commit 42942ce1 before any code; the record `Cadence` is written by
books/T-Theory/music-arts/cadence_surprisal.py.
-/

namespace TTLib.Books.MusicArts.CadenceJudge

open TTLib Cadence

opaque phrasesObs : List Phrase

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  phrases : phrasesObs = Cadence.phrases

def cS1 : Claim where
  id := "MusicArts.s1-cadence-predictable"
  text := "Registered S1: in at least two thirds of Bach's chorale phrases the last two melody notes are less surprising \
    than the rest of the phrase."
  statement := ∀ [Recorded], 2 * phrasesObs.length ≤ 3 * phrasesObs.countP (fun p => decide (p.lastTwo < p.rest))

set_option maxRecDepth 100000 in
instance : Witness cS1 := .of fun {h} => by rw [h.phrases]; decide +kernel

def cS2 : Claim where
  id := "MusicArts.s2-cadence-floor"
  text := "Registered S2: in at least half of the phrases the last note is the phrase's least surprising."
  statement := ∀ [Recorded], phrasesObs.length ≤ 2 * phrasesObs.countP (·.lastLowest)
  denial := ∀ [Recorded], ¬ phrasesObs.length ≤ 2 * phrasesObs.countP (·.lastLowest)

set_option maxRecDepth 100000 in
instance : Refutation cS2 := .ofDenial fun {h} => by rw [h.phrases]; decide +kernel

end TTLib.Books.MusicArts.CadenceJudge
