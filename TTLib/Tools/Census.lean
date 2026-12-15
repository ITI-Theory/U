/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib
import TTLib.Core.Symbolic

/-!
# The census

Every chapter's claims in one `#status`, the model's state in one line at the end: how many are
kernel-verified, derived under assumptions, frontier, open, refuted and inconsistent; then `#holes`, each
document's rows by shape (□ the rows in words only, ≡ another claim's, ⊨ stated there). Run with
`lake env lean TTLib/Tools/Census.lean`. The two dial claims (`TTLib.Papers.P19.Dial`, `TTLib.Papers.P20.Dial`)
are not here: their module imports Physlib, which cannot share an environment with OSforGFF.
-/

namespace TTLib.Tools.Census

open TTLib

/-- All the chapters' claims, in the order of the papers. -/
def all : List Claim :=
  Papers.P1.claims ++ Papers.P1.Cyc.claims ++ Papers.P2.claims ++ Papers.P3.claims ++
    Papers.P3Rows.claims ++ Papers.P4.claims ++ Papers.P5.claims ++ Papers.P6.claims ++
    Papers.P7.claims ++ Papers.P8.claims ++ Papers.P9.claims ++ Papers.P10.claims ++
    Papers.P11.claims ++ Papers.P12.claims ++ Papers.P13.claims ++ Papers.P14.claims ++
    Papers.P15.claims ++ Papers.P16.claims ++ Papers.P17.claims ++ Papers.P18.claims ++
    Papers.P19.claims ++ Papers.P20.claims ++ Papers.P21.claims ++ Papers.P22.claims ++
    Papers.P23.claims ++ Papers.P24.claims ++ Papers.P25.claims ++ Papers.SH1.claims ++
    Papers.P26.claims ++ Chapters.ScaleTime.claims ++ Chapters.Reading.claims ++
    Machine.Browser.claims ++ Chapters.MTheoryWeb.claims ++ Chapters.CompactSpace.claims

#status all

/-- The books' own rows (a row the books share is counted once). -/
def books : List Claim :=
  Books.Gateway.ledger.map (·.2) ++ Books.Physics.ledger.map (·.2) ++
    Books.FormalMathematics.ledger.map (·.2) ++ Books.Neuroscience.ledger.map (·.2) ++
    Books.ComputerScience.ledger.map (·.2) ++ Books.Economics.ledger.map (·.2) ++
    Books.PPE.ledger.map (·.2) ++ Books.Geophysics.ledger.map (·.2) ++
    Books.AstrophysicsCosmology.ledger.map (·.2) ++
    Books.Law.ledger.map (·.2) ++ Books.MusicArts.ledger.map (·.2) ++
    Books.ClinicalPsychology.ledger.map (·.2) ++ Books.ComplexSystems.ledger.map (·.2) ++
    Books.PsychiatryASD.ledger.map (·.2) ++ Books.SocialScience.ledger.map (·.2) ++
    Books.Philosophy.ledger.map (·.2) ++ Books.Background.ledger.map (·.2)

/-! The census of open contracts (ISS-141): each document's rows by shape, □ the rows still in words only. -/

#holes all ++ books

end TTLib.Tools.Census
