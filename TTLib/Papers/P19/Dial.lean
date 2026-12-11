/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Papers.P19
import EffectSpec

/-!
# P19 · the scale dial

P19's scale table against the dial it cites ("the 20-level scale dial from
`MTheoryIsomorphism.lean`"; the dial is `ScaleUniverse.ScaleStep`, numbered by
`EffectSpec.stepIndex`). Apart from `TTLib.Papers.P19` because `ScaleUniverse` imports Physlib, whose
`SpaceTime` clashes with OSforGFF's (P14, P15): the two cannot be loaded together, so `TTLib`
does not import this module.
-/

namespace TTLib.Papers.P19

open TTLib

def cDial : Claim where
  id := "P19.dial"
  text := "The scale dial maps the brain (Neural EMF, CEMI), the swarm, the city and the planetary and \
    orbital levels, each cited from TTLib's levels (6, 8, 9, 11-12)."
  statement := SomaField.Effect.stepIndex .BrainCEMI = 6 ∧
    SomaField.Effect.stepIndex .SwarmCrowd = 8 ∧
    SomaField.Effect.stepIndex .SocietyCity = 9 ∧
    SomaField.Effect.stepIndex .PlanetaryMantle = 11 ∧ SomaField.Effect.stepIndex .OrbitalSystem = 12

/-- Until 11 Dec the table typed 7, 9, 10 and 12-13 (the Lean's dial of 16 Jul, which agreed with it) and the
    claim quoted an older "5 (biological)": refuted then. Both are the universal model's now. -/
instance : Witness cDial := .of (by show _ ∧ _; decide)

#status [cDial]

end TTLib.Papers.P19
