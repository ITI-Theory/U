/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 4a': the field on the folded sheet (ISS-180), written by books/T-Theory/neuroscience/sheet_fold.py on 2026-12-13

The ICBM 2009c template's left mid-thickness surface (TemplateFlow's seg-aseg; the MNI licence: Copyright (C)
1993-2004 Louis Collins, McConnell Brain Imaging Centre, Montreal Neurological Institute, McGill University),
the largest component; the cotangent Laplacian and lumped mass, the 200 lowest eigenmodes; step 2's model in those modes;
the electrode over the occipital pole. Registered before this code (ISSUES.md, ISS-180, commit
4b0cdf3e); judged in `FoldMniJudge`. Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.FoldMniRun

/-- The surface's vertices, and those in the largest component. -/
def vertices : Nat := 102451
def keptVertices : Nat := 101639

/-- The surface's area (cm^2), the 200th eigenvalue and Weyl's estimate 4 pi 200 / area (per m^2). -/
def areaCm2 : Nat := 700
def lambdaTop : Nat := 32746
def weylTop : Nat := 35925

/-- The alpha peak, its memory, the background, the eyes-open ratio, the DFA exponent, W8's error. -/
def sheet : WorkingModel.Sheet := ⟨10070, 113, 663, 386, 714, 48⟩

end TTLib.Books.Neuroscience.FoldMniRun
