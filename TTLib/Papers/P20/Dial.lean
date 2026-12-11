/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Papers.P20
import TTLib.Books.Series
import EffectSpec
import Fishing.Scales

/-!
# P20 · the scale dial

P20's table of the twenty-scale dial against the dial in Lean (`ScaleUniverse.ScaleStep`, numbered
by `EffectSpec.stepIndex`). Apart from `TTLib.Papers.P20` for the reason `TTLib.Papers.P19.Dial` is: the
dial's module imports Physlib, whose `SpaceTime` clashes with OSforGFF's.
-/

namespace TTLib.Papers.P20

open TTLib SomaField.Effect

def cDial : Claim where
  id := "P20.dial"
  text := "The scale table, each row cited from TTLib's levels: 0 quantum foam, 2 nuclear, 5 cellular, \
    6 the brain (CEMI), 7 the human, 8 the swarm, 10 geological, 11 planetary, 16 the galactic halo, \
    19 the observable universe."
  statement := stepIndex .PlanckFoam = 0 ∧ stepIndex .NuclearQuark = 2 ∧
    stepIndex .CellularSynapse = 5 ∧ stepIndex .BrainCEMI = 6 ∧ stepIndex .OrganismBody = 7 ∧
    stepIndex .SwarmCrowd = 8 ∧ stepIndex .GeologicalSeismic = 10 ∧
    stepIndex .PlanetaryMantle = 11 ∧ stepIndex .GalacticHalo = 16 ∧
    stepIndex .ObservableUniverse = 19

instance : Witness cDial := .of (by show _ ∧ _; decide)

/-- Each level of the Lean's dial as TTLib names it. -/
def levelOf : SomaField.Universe.ScaleStep → String
  | .PlanckFoam => "quantum-foam" | .StringScale => "string-boundary" | .NuclearQuark => "nuclear"
  | .AtomicOrbital => "atomic" | .MolecularBond => "molecular" | .CellularSynapse => "cellular-synaptic"
  | .BrainCEMI => "whole-brain-cemi" | .OrganismBody => "human-vertebrate" | .SwarmCrowd => "animal-swarm"
  | .SocietyCity => "society-city" | .GeologicalSeismic => "geological" | .PlanetaryMantle => "planetary"
  | .OrbitalSystem => "orbital-system" | .Stellar => "stellar" | .CompactObject => "compact-object"
  | .GalacticDisc => "galactic-disc" | .GalacticHalo => "galactic-halo" | .GalaxyCluster => "galaxy-cluster"
  | .LargeScaleStruct => "cosmic-filaments" | .ObservableUniverse => "observable-universe"
  | .CosmicWeb => "cosmic-web"

/-- The Lean's dial is TTLib's: its levels, numbered by `stepIndex`, are the universal model's order
    (ISS-130; the dial of 16 Jul had an axon level at 6 and every level from the brain to the stars one
    place up). -/
theorem dial_is_universal :
    (List.finRange 21).map (fun i => levelOf (stepOfIndex i)) = TTLib.Levels.order := by decide

-- The paper proofs' own names for the levels (`scaleNames`) begin with TTLib's.
#guard (List.finRange 21).all fun i =>
  (SomaField.Universal.scaleNames i).startsWith
    (TTLib.Books.Series.levelName (levelOf (stepOfIndex i)))

-- The fishing's copy of the names' lengths (`Fishing.Scales.namedExp`) is TTLib's extents.
#guard Fishing.Scales.namedExp == (TTLib.Levels.extents.take 20).map (·.2.lengthLo)

#status [cDial]

end TTLib.Papers.P20
