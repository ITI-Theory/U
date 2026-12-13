/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Neuroscience.WorkingModel

/-!
# The working model, step 4a: the field on the folded sheet (ISS-180), written by books/T-Theory/neuroscience/sheet_fold.py on 2026-12-13

BodyParts3D 4.0's left cerebral hemisphere (DBCLS, CC BY 4.0), welded at 0.5 mm, the largest component; the
cotangent Laplacian and lumped mass, the 200 lowest eigenmodes; step 2's model in those modes; the electrode over
the occipital pole. Registered before this code (ISSUES.md, ISS-180, commit 98c8629c); judged in `FoldJudge`.
Generated: do not edit.
-/

namespace TTLib.Books.Neuroscience.FoldRun

/-- The hemisphere's element vertices, and those (welded) in the largest component. -/
def vertices : Nat := 58143
def keptVertices : Nat := 57831

/-- The surface's area (cm^2), the 200th eigenvalue and Weyl's estimate 4 pi 200 / area (per m^2). -/
def areaCm2 : Nat := 2079
def lambdaTop : Nat := 15145
def weylTop : Nat := 12089

/-- The alpha peak, its memory, the background, the eyes-open ratio, the DFA exponent, W8's error. -/
def sheet : WorkingModel.Sheet := ⟨10113, 111, 675, 378, 699, 47⟩

end TTLib.Books.Neuroscience.FoldRun
