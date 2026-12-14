/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.MusicArts.Deam
import TTLib.Books.MusicArts.DeamRaters

/-!
# Music and Arts: BRECVEMA as dynamics, judged (ISS-176)

Registered before the data were downloaded (ISSUES.md, ISS-176, commit 9fa2c23b); the record `Deam` is written by
books/T-Theory/music-arts/deam_dynamics.py from DEAM's per-song dynamic annotations. B0: at least 1,000 songs. B1:
arousal's decorrelation shorter than valence's in at least 60% of the songs where they differ. B2: the median lag
positive (arousal leads): twice the median of the lag plus 20 above 40.
-/

namespace TTLib.Books.MusicArts.DeamJudge

open TTLib Deam

opaque songsObs : List Song
opaque iccObs : Int × Int

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  songs : songsObs = Deam.songs
  icc : iccObs = (DeamRaters.icc, DeamRaters.iccRater)

/-- The k-th smallest (from 0) of values in 0..40: the first value whose count of values at or below it exceeds k. -/
def kth (l : List Nat) (k : Nat) : Nat :=
  ((List.range 41).find? fun v => decide (k < (l.filter (· ≤ v)).length)).getD 0

/-- Twice the median of values in 0..40, exactly, by counting. -/
def twiceMedian (l : List Nat) : Nat :=
  let n := l.length
  if n % 2 == 1 then 2 * kth l (n / 2) else kth l (n / 2 - 1) + kth l (n / 2)

def faster (ss : List Song) : Nat := (ss.filter fun s => decide (s.tauArousal < s.tauValence)).length
def slower (ss : List Song) : Nat := (ss.filter fun s => decide (s.tauValence < s.tauArousal)).length

def cB0 : Claim where
  id := "MusicArts.b0-deam-songs"
  text := "Registered B0, a check: at least 1,000 songs with 30 samples or more. 1,802."
  statement := ∀ [Recorded], 1000 ≤ songsObs.length

set_option maxRecDepth 20000 in
instance : Witness cB0 := .of fun {h} => by rw [h.songs]; decide

def cB1 : Claim where
  id := "MusicArts.b1-arousal-faster"
  text := "Registered B1, BRECVEMA's timescales: arousal changes faster than valence in at least 60% of the songs where \
    they differ. In 760 of 1,622 (47%); its median decorrelation time is the longer (9 samples against 8)."
  statement := ∀ [Recorded], 3 * (faster songsObs + slower songsObs) ≤ 5 * faster songsObs
  denial := ∀ [Recorded], ¬ 3 * (faster songsObs + slower songsObs) ≤ 5 * faster songsObs

set_option maxRecDepth 20000 in
instance : Refutation cB1 := .ofDenial fun {h} => by rw [h.songs]; decide

def cB2 : Claim where
  id := "MusicArts.b2-arousal-leads"
  text := "Registered B2: arousal's changes lead valence's (the median lag positive). The median lag is zero: 806 songs \
    lead, 829 lag."
  statement := ∀ [Recorded], 40 < twiceMedian (songsObs.map (·.lagPlus20))
  denial := ∀ [Recorded], ¬ 40 < twiceMedian (songsObs.map (·.lagPlus20))

set_option maxRecDepth 20000 in
instance : Refutation cB2 := .ofDenial fun {h} => by rw [h.songs]; decide

def claims : List Claim := [cB0, cB1, cB2]

/-! R1-R3, registered in commit 59d7e1fc (R3 added in commit 70382b56), before any value: whose clock?
(`DeamRaters`; ICC(1) in thousandths). -/

def cR1 : Claim where
  id := "MusicArts.r1-music-sets-clock"
  text := "Registered R1 (the music sets the clock): the song accounts for at least half the variance of the arousal \
    ratings' timescale across raters (ICC(1) at least 0.5)."
  statement := ∀ [Recorded], 500 ≤ iccObs.1
  denial := ∀ [Recorded], ¬ 500 ≤ iccObs.1

instance : Refutation cR1 := .ofDenial fun {h} => by rw [h.icc]; decide

def cR2 : Claim where
  id := "MusicArts.r2-raters-set-clock"
  text := "Registered R2 (the raters' inertia sets it): the song accounts for less than a fifth of that variance."
  statement := ∀ [Recorded], iccObs.1 < 200
  denial := ∀ [Recorded], ¬ iccObs.1 < 200

instance : Witness cR2 := .of fun {h} => by rw [h.icc]; decide

def cR3 : Claim where
  id := "MusicArts.r3-rater-over-song"
  text := "Registered R3: the rater accounts for more of it than the song does."
  statement := ∀ [Recorded], iccObs.1 < iccObs.2
  denial := ∀ [Recorded], ¬ iccObs.1 < iccObs.2

instance : Witness cR3 := .of fun {h} => by rw [h.icc]; decide

end TTLib.Books.MusicArts.DeamJudge
