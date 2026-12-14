/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.Law.AfterCrisis

/-!
# Law: after a legal crisis, judged (ISS-176, H1-H3)

Registered in commit 3e9885b0 before anything after a trough was computed; the record `AfterCrisis` is written by
books/T-Theory/law/after_crisis.py, blind. A decline recovers when a later year regains half its fall.
-/

namespace TTLib.Books.Law.AfterCrisisJudge

open TTLib AfterCrisis

opaque ruleOfLawObs : List Decline
opaque voiceObs : List Decline

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  ruleOfLaw : ruleOfLawObs = AfterCrisis.ruleOfLaw
  voice : voiceObs = AfterCrisis.voice

def recovered (ds : List Decline) : List Decline := ds.filter (·.half != 0)

/-- Fewer than half recover. -/
def fewRecover (ds : List Decline) : Bool := decide (2 * (recovered ds).length < ds.length)

/-- Of those that recover, more than half take longer to regain half than they took to fall. -/
def slowerBack (ds : List Decline) : Bool :=
  let r := recovered ds
  decide (r.length < 2 * (r.filter fun d => d.trough - d.peak < d.half - d.trough).length)

def h1 (ds : List Decline) : Bool := fewRecover ds
def h2 (ds : List Decline) : Bool := slowerBack ds
def h3 (ds : List Decline) : Bool := fewRecover ds

def cH1 : Claim where
  id := "Law.h1-rule-of-law-no-return"
  text := "Registered H1: fewer than half of the large Rule of Law declines (WGI, at least 0.75, trough by 2020) regain \
    half their fall. Refuted: 13 of 19 do."
  statement := ∀ [Recorded], h1 ruleOfLawObs = true
  denial := ∀ [Recorded], ¬ h1 ruleOfLawObs = true

instance : Refutation cH1 := .ofDenial fun {h} => by rw [h.ruleOfLaw]; decide +kernel

def cH2 : Claim where
  id := "Law.h2-slower-back"
  text := "Registered H2: of the Rule of Law declines that recover, most take longer to regain half than they took to \
    fall. Refuted."
  statement := ∀ [Recorded], h2 ruleOfLawObs = true
  denial := ∀ [Recorded], ¬ h2 ruleOfLawObs = true

instance : Refutation cH2 := .ofDenial fun {h} => by rw [h.ruleOfLaw]; decide +kernel

def cH3 : Claim where
  id := "Law.h3-voice-no-return"
  text := "Registered H3: fewer than half of the large Voice and Accountability declines regain half their fall. \
    Refuted: 6 of 8 do."
  statement := ∀ [Recorded], h3 voiceObs = true
  denial := ∀ [Recorded], ¬ h3 voiceObs = true

instance : Refutation cH3 := .ofDenial fun {h} => by rw [h.voice]; decide +kernel

/-- Counts for the text: 13 of 19 Rule of Law declines recover; 6 of 8 Voice and Accountability declines. -/
theorem counts : (recovered AfterCrisis.ruleOfLaw).length = 13 ∧ AfterCrisis.ruleOfLaw.length = 19 ∧
    (recovered AfterCrisis.voice).length = 6 ∧ AfterCrisis.voice.length = 8 := by decide +kernel

def claims : List Claim := [cH1, cH2, cH3]

end TTLib.Books.Law.AfterCrisisJudge
