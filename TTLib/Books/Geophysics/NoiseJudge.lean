/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Geophysics.Formal
import TTLib.Books.Geophysics.Noise

/-!
# Geophysics: the Green's function from real noise, judged (ISS-176, chapter N)

Two Swiss stations, CH.MUTEZ in the Jura foothills and CH.PANIX in the Grisons, 134 km apart; their vertical records
for January 2023 cross-correlated and stacked (`Noise`, written by books/T-Theory/geophysics/noise_ncf.py). Registered
before any waveform was fetched (ISSUES.md, ISS-176, commit 37cf3bf6); its predictions, decided here:

* **N1** (`cN1`): the month's stack peaks, on at least one side, inside the signal window (an apparent velocity of 2 to
  4 km/s) with a signal-to-noise ratio above 5. Holds: the causal side, at 49 s.
* **N2** (`cN2`): the causal side (waves from the north-west) is the larger. Holds: the noise is one-sided, the case
  `Formal.one_sided` models, in which only the causal half of the Green's function is retrieved.
* **N3** (`cN3`): the month's stack has a higher signal-to-noise ratio than the first five days'. Holds, on the side
  that carries the arrival; the other side, which carries none, does not grow (`cAcausalFlat`).

And the speed (`cSpeed`): 134 km in 49 s, between 2.7 and 2.8 km/s, a Rayleigh wave in the microseism band.
-/

namespace TTLib.Books.Geophysics.NoiseJudge

open TTLib

opaque monthObs : Noise.Stack
opaque fiveObs : Noise.Stack

/-- The stacks, as computed from the records (eida.ethz.ch; the processing fixed, so they reproduce). -/
class Recorded : Prop where
  month : monthObs = Noise.month
  five : fiveObs = Noise.firstFive

/-- A side's largest envelope value lies inside the signal window (2 to 4 km/s) and stands above the noise. -/
def emerges (d : ℚ) (s : Noise.Side) : Prop :=
  s.winLag = s.peakLag ∧ d / 4 ≤ s.peakLag ∧ (s.peakLag : ℚ) ≤ d / 2 ∧ 5 < s.snr

/-- A stack's signal-to-noise ratio: its better side's. -/
def snr (k : Noise.Stack) : ℚ := max k.causal.snr k.acausal.snr

def cN1 : Claim where
  id := "Geophysics.noise-n1"
  text := "Registered N1: the month's stacked correlation between MUTEZ and PANIX peaks, on at least one side, at a \
    lag whose apparent velocity is 2 to 4 km/s, with a signal-to-noise ratio above 5."
  statement := ∀ [Recorded], emerges monthObs.distance monthObs.causal ∨ emerges monthObs.distance monthObs.acausal

instance : Witness cN1 := .of fun {h} => by
  rw [h.month]; left; norm_num [emerges, Noise.month]

def cN2 : Claim where
  id := "Geophysics.noise-n2"
  text := "Registered N2: the causal side, waves travelling from MUTEZ to PANIX (from the north-west, where the winter \
    microseism comes from), has the larger peak: the noise is one-sided."
  statement := ∀ [Recorded], monthObs.acausal.peak < monthObs.causal.peak

instance : Witness cN2 := .of fun {h} => by rw [h.month]; norm_num [Noise.month]

def cN3 : Claim where
  id := "Geophysics.noise-n3"
  text := "Registered N3: the month's stack has a higher signal-to-noise ratio than the first five days' stack."
  statement := ∀ [Recorded], snr fiveObs < snr monthObs

instance : Witness cN3 := .of fun {h} => by
  rw [h.month, h.five]; norm_num [snr, Noise.month, Noise.firstFive]

def cAcausalFlat : Claim where
  id := "Geophysics.noise-acausal"
  text := "The acausal side, which carries no arrival, does not grow with the stack: its signal-to-noise ratio stays \
    below 5 in both stacks."
  statement := ∀ [Recorded], monthObs.acausal.snr < 5 ∧ fiveObs.acausal.snr < 5

instance : Witness cAcausalFlat := .of fun {h} => by
  rw [h.month, h.five]; norm_num [Noise.month, Noise.firstFive]

def cSpeed : Claim where
  id := "Geophysics.noise-speed"
  text := "The arrival travels the 134 km between the stations in 49 s: between 2.7 and 2.8 km/s, a Rayleigh wave in \
    the microseism band."
  statement := ∀ [Recorded], 27 / 10 < monthObs.distance / monthObs.causal.peakLag ∧
    monthObs.distance / monthObs.causal.peakLag < 28 / 10

instance : Witness cSpeed := .of fun {h} => by rw [h.month]; norm_num [Noise.month]

/-- The chapter's claims. -/
def claims : List Claim := [cN1, cN2, cN3, cAcausalFlat, cSpeed]

end TTLib.Books.Geophysics.NoiseJudge
