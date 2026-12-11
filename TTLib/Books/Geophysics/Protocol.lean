/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Geophysics.Data
import TTLib.Books.Geophysics.Sensitivity

/-!
# Geophysics: how much the verdicts depend on the protocol (ISS-176, chapter S)

The sensitivity study, registered before it was computed (ISSUES.md, ISS-176, commit dff47425) and after prediction 1
had failed, so it cannot reverse that verdict. The Swiss catalogue under three variants of the pilot's protocol
(`Sensitivity`, written by books/T-Theory/geophysics/sed_sensitivity.py): (a) the completeness magnitude by b-value
stability, (b) by goodness of fit at a 10% residual, (c) the pilot's on a declustered catalogue. Its three predictions,
decided here:

* **S1** (`cS1`): with (a), Switzerland's b is above the pilot's. Holds.
* **S2** (`cS2`): declustering moves Switzerland's b by less than 0.1. Holds.
* **S3** (`cS3`): prediction 2 (the Valais above the northern foreland, the intervals apart) holds under (a), (b) and
  (c). Refuted: under (a) the order stays but the intervals overlap (`cS3Stability`); under (c) they stay apart
  (`cS3Declustered`); under (b) no completeness magnitude meets the registered criterion in the foreland
  (`cGoodnessUndefined`).

And what the variants show together (`cMcDecides`): with either completeness method the study registered, Switzerland's b
lies inside prediction 1's range; the pilot's narrow failure rests on its choice of completeness magnitude.
-/

namespace TTLib.Books.Geophysics.Protocol

open TTLib TTLib.Books.Geophysics.Data

/-! ## The study's record -/

opaque stabSwissObs : Catalogue.Region
opaque stabValaisObs : Catalogue.Region
opaque stabForelandObs : Catalogue.Region
opaque fitSwissObs : Catalogue.Region
opaque declSwissObs : Catalogue.Region
opaque declValaisObs : Catalogue.Region
opaque declForelandObs : Catalogue.Region
opaque undefinedObs : List String

/-- The sensitivity study's summaries, as written by the script (seed fixed; the study reproduces). -/
class Analysed : Prop where
  stabSwiss : stabSwissObs = Sensitivity.mbs_switzerland
  stabValais : stabValaisObs = Sensitivity.mbs_valais
  stabForeland : stabForelandObs = Sensitivity.mbs_foreland
  fitSwiss : fitSwissObs = Sensitivity.gft_switzerland
  declSwiss : declSwissObs = Sensitivity.decl_switzerland
  declValais : declValaisObs = Sensitivity.decl_valais
  declForeland : declForelandObs = Sensitivity.decl_foreland
  undefined : undefinedObs = Sensitivity.undefinedVariants

/-! ## The registered predictions -/

def cS1 : Claim where
  id := "Geophysics.sensitivity-s1"
  text := "Registered S1: with the completeness magnitude by b-value stability, Switzerland's b is above the pilot's \
    0.798."
  statement := ∀ [Catalogued] [Analysed], swissObs.b < stabSwissObs.b

instance : Witness cS1 := .of fun {hc ha} => by
  rw [hc.swiss, ha.stabSwiss]; norm_num [Catalogue.switzerland, Sensitivity.mbs_switzerland]

def cS2 : Claim where
  id := "Geophysics.sensitivity-s2"
  text := "Registered S2: declustering the catalogue (Gardner and Knopoff's windows) moves Switzerland's b by less \
    than 0.1."
  statement := ∀ [Catalogued] [Analysed], |declSwissObs.b - swissObs.b| < 1 / 10

instance : Witness cS2 := .of fun {hc ha} => by
  rw [hc.swiss, ha.declSwiss]; norm_num [Catalogue.switzerland, Sensitivity.decl_switzerland, abs_lt]

/-- Prediction 2's test, the 95% intervals apart, on a pair of summaries. -/
def apart (valais foreland : Catalogue.Region) : Prop := foreland.hi < valais.lo

def cS3 : Claim where
  id := "Geophysics.sensitivity-s3"
  text := "Registered S3: prediction 2 (the Valais above the northern foreland, the 95% intervals apart) holds under \
    each variant."
  statement := ∀ [Analysed], apart stabValaisObs stabForelandObs ∧ apart declValaisObs declForelandObs ∧
    "gft-foreland" ∉ undefinedObs
  denial := ∀ [Analysed], ¬ (apart stabValaisObs stabForelandObs ∧ apart declValaisObs declForelandObs ∧
    "gft-foreland" ∉ undefinedObs)

instance : Refutation cS3 := .ofDenial fun {h} => by
  rw [h.stabValais, h.stabForeland]
  norm_num [apart, Sensitivity.mbs_valais, Sensitivity.mbs_foreland]

/-! ## What each variant shows -/

def cS3Stability : Claim where
  id := "Geophysics.sensitivity-s3-stability"
  text := "With the completeness magnitude by b-value stability the Valais's b is still above the foreland's, but \
    their 95% intervals overlap."
  statement := ∀ [Analysed], stabForelandObs.b < stabValaisObs.b ∧ stabValaisObs.lo ≤ stabForelandObs.hi

instance : Witness cS3Stability := .of fun {h} => by
  rw [h.stabValais, h.stabForeland]; norm_num [Sensitivity.mbs_valais, Sensitivity.mbs_foreland]

def cS3Declustered : Claim where
  id := "Geophysics.sensitivity-s3-declustered"
  text := "On the declustered catalogue the Valais's b is above the foreland's, the 95% intervals apart."
  statement := ∀ [Analysed], apart declValaisObs declForelandObs

instance : Witness cS3Declustered := .of fun {h} => by
  rw [h.declValais, h.declForeland]; norm_num [apart, Sensitivity.decl_valais, Sensitivity.decl_foreland]

def cGoodnessUndefined : Claim where
  id := "Geophysics.sensitivity-gft-undefined"
  text := "With the completeness magnitude by goodness of fit at a 10% residual, no magnitude meets the criterion in \
    the northern foreland or Glarus: the variant is undefined there."
  statement := ∀ [Analysed], undefinedObs = ["gft-foreland", "gft-glarus"]

instance : Witness cGoodnessUndefined := .of fun {h} => by rw [h.undefined]; rfl

def cMcDecides : Claim where
  id := "Geophysics.sensitivity-mc"
  text := "With either completeness method the study registered, Switzerland's b lies inside prediction 1's range \
    [0.8, 1.2]; the pilot's narrow failure rests on its choice of completeness magnitude."
  statement := ∀ [Catalogued] [Analysed], swissObs.b < 4 / 5 ∧
    (4 / 5 ≤ stabSwissObs.b ∧ stabSwissObs.b ≤ 6 / 5) ∧ (4 / 5 ≤ fitSwissObs.b ∧ fitSwissObs.b ≤ 6 / 5)

instance : Witness cMcDecides := .of fun {hc ha} => by
  rw [hc.swiss, ha.stabSwiss, ha.fitSwiss]
  norm_num [Catalogue.switzerland, Sensitivity.mbs_switzerland, Sensitivity.gft_switzerland]

/-- The study's claims. -/
def claims : List Claim :=
  [cS1, cS2, cS3, cS3Stability, cS3Declustered, cGoodnessUndefined, cMcDecides]

end TTLib.Books.Geophysics.Protocol
