/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Neuroscience.Linewidth
import TTLib.Books.Neuroscience.Arousal
import TTLib.Books.Neuroscience.Dfa

/-!
# Neuroscience and Computing: the working model, its acceptance tests (ISS-180)

The soma-field network as a working model (the author, 13 Dec: "does it work, performance, benefits"): Robinson's
corticothalamic neural field on the cortical sheet (`cortical-wave`, `dendritic-response`, `firing-response`,
`loop-spectrum`), the memory layer written into the sheet's wiring (`memory-layer`), the limbic layer's temperature
and weights cited (`limbic-temperature`, `limbic-weights`). Registered before any of it is built (ISSUES.md, ISS-180).

What it must reproduce is taken from the records of the book's own tests, not typed: the range of the thirty
subjects' alpha peaks and memories (`Linewidth`), of their eyes-closed backgrounds (`Arousal`), of their alpha
amplitudes' memory in time (`Dfa`). `Sheet`, `Memory` and `Browser` are what
each stage's run will record; until a stage is run its record does not exist and its claims are open.
-/

namespace TTLib.Books.Neuroscience.WorkingModel

open TTLib

/-- What a run of the sheet records (steps 2 and 4: the field, flat then folded). -/
structure Sheet where
  /-- The alpha peak at an occipital patch, eyes closed (mHz). -/
  alphaPeak : Nat
  /-- Its memory, 1/(pi FWHM), by the alpha chapter's method (ms). -/
  tauM : Nat
  /-- The aperiodic exponent, eyes closed, by the eyes-open chapter's simple fit (thousandths). -/
  chi : Int
  /-- Alpha peak power with the eyes-open setting over that with the eyes closed (thousandths). -/
  openRatio : Nat
  /-- The alpha amplitude's DFA exponent over 2-10 s (thousandths). -/
  dfa : Nat
  /-- On a flat periodic sheet, the RMS of log10(simulated / analytic) spectrum over 2-40 Hz (thousandths of a decade). -/
  specErr : Nat
  deriving Repr, Inhabited

/-- What a run of the memory layer records (step 3). -/
structure Memory where
  /-- Recall from a cue at 30% noise with patterns at a tenth of the patches, of 100 trials. -/
  recallLow : Nat
  /-- Recall at patterns 0.14 of the patches, cold and hot (of 100). -/
  recallCold : Nat
  recallHot : Nat
  deriving Repr, Inhabited

/-- What the browser run records (step 4). -/
structure Browser where
  /-- Wall time per simulated second for a sheet of 20,000 patches in the browser (ms). -/
  wallMs : Nat
  deriving Repr, Inhabited

opaque sheetObs : Sheet
opaque memoryObs : Memory
opaque browserObs : Browser

def lo (l : List Nat) : Nat := l.foldl min (l.headD 0)
def hi (l : List Nat) : Nat := l.foldl max 0
def loI (l : List Int) : Int := l.foldl min (l.headD 0)
def hiI (l : List Int) : Int := l.foldl max (l.headD 0)

def peaks : List Nat := (Linewidth.subjects.filter (·.kept)).map (·.peak)
def taus : List Nat := (Linewidth.subjects.filter (·.kept)).map (·.tau)
def chis : List Int := Arousal.pairs.map (·.chiClosed)
def dfas : List Nat := Dfa.eeg.map (·.alpha)

/-- The acceptance tests as predicates on a stage's record; the claims below apply them to the record still to come,
    and a stage's judge applies them to the record its run wrote. -/
def w1 (r : Sheet) : Bool := decide (lo peaks ≤ r.alphaPeak) && decide (r.alphaPeak ≤ hi peaks)
def w2 (r : Sheet) : Bool := decide (lo taus ≤ r.tauM) && decide (r.tauM ≤ hi taus)
def w3 (r : Sheet) : Bool := decide (loI chis ≤ r.chi) && decide (r.chi ≤ hiI chis)
def w4 (r : Sheet) : Bool := decide (r.openRatio ≤ 500)
def w5 (r : Sheet) : Bool := decide (lo dfas ≤ r.dfa) && decide (r.dfa ≤ hi dfas)
def w6 (r : Memory) : Bool := decide (90 ≤ r.recallLow)
def w7 (r : Memory) : Bool := decide (r.recallHot < r.recallCold)
def w8 (r : Sheet) : Bool := decide (r.specErr ≤ 50)
def w9 (r : Browser) : Bool := decide (r.wallMs ≤ 1000)

def cW1 : Claim where
  id := "WorkingModel.w1-alpha-peak"
  text := "Registered W1 (the rhythm): the working model's alpha peak at an occipital patch, eyes closed, lies within \
    the range of the thirty subjects' measured peaks."
  statement := w1 sheetObs = true

def cW2 : Claim where
  id := "WorkingModel.w2-alpha-line"
  text := "Registered W2 (its line): the model's alpha memory, 1/(pi FWHM) by the alpha chapter's method, lies within \
    the range of the thirty subjects'."
  statement := w2 sheetObs = true

def cW3 : Claim where
  id := "WorkingModel.w3-background"
  text := "Registered W3 (the background): the model's aperiodic exponent, eyes closed, lies within the range of the \
    thirty subjects'."
  statement := w3 sheetObs = true

def cW4 : Claim where
  id := "WorkingModel.w4-eyes-open"
  text := "Registered W4 (Berger): with the eyes-open setting (the corticothalamic gains G_ese and G_esre times 0.7), \
    the model's alpha peak power falls to at most half."
  statement := w4 sheetObs = true

def cW5 : Claim where
  id := "WorkingModel.w5-memory-in-time"
  text := "Registered W5 (memory in time): the model's alpha amplitude has a DFA exponent over 2-10 s within the \
    range of the thirty subjects'."
  statement := w5 sheetObs = true

def cW6 : Claim where
  id := "WorkingModel.w6-recall"
  text := "Registered W6 (the memory layer): with patterns at a tenth of the sheet's patches, a cue at 30% noise is \
    recalled (overlap at least 0.9) in at least 90 of 100 trials."
  statement := w6 memoryObs = true

def cW7 : Claim where
  id := "WorkingModel.w7-heat-near-capacity"
  text := "Registered W7 (the Computing book's capacity result, reproduced): at patterns 0.14 of the patches, raising \
    the limbic temperature lowers recall."
  statement := w7 memoryObs = true

def cW8 : Claim where
  id := "WorkingModel.w8-propagator"
  text := "Registered W8 (the numerics): on a flat periodic sheet the simulated spectrum matches the analytic \
    loop spectrum to an RMS of at most 0.05 decades over 2-40 Hz."
  statement := w8 sheetObs = true

def cW9 : Claim where
  id := "WorkingModel.w9-real-time"
  text := "Registered W9 (Computing, performance): a sheet of 20,000 patches runs in real time in the browser, a \
    simulated second in at most a second."
  statement := w9 browserObs = true

/-- The acceptance tests, open until the model is built and run. -/
def claims : List Claim := [cW1, cW2, cW3, cW4, cW5, cW6, cW7, cW8, cW9]

end TTLib.Books.Neuroscience.WorkingModel
