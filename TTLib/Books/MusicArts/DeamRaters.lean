/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/

/-!
# Music and Arts: whose clock? the record (ISS-176), written by books/T-Theory/music-arts/deam_raters.py on
2026-12-14

DEAM's per-rater dynamic arousal: 1802 songs with at least 5 complete rater series (17720 series); ICC(1) of the series'
timescale tau with song as the group (thousandths). Registered in commit 59d7e1fc; judged in `DeamJudge`. Generated: do
not edit.
-/

namespace TTLib.Books.MusicArts.DeamRaters

def songs : Nat := 1802
def series : Nat := 17720
def icc : Int := 45
/-- R3 (amended in commit 70382b56): raters with at least 5 complete series, their series, ICC(1) by rater. -/
def raters : Nat := 574
def raterSeries : Nat := 14942
def iccRater : Int := 289

end TTLib.Books.MusicArts.DeamRaters
