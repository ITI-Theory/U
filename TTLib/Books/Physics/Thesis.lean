/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Physics.SkyJudge
import TTLib.Books.Physics.Slowing
import TTLib.Books.Physics.Critical

/-!
# Physics: the thesis, as far as it is proved (ISS-176)

The book's thesis: the response grammar, `response = G * source`, is physics' Green's function. What its chapters
prove of it, joined in one statement: the master equation's static Green's function with a mass is Yukawa's, solving
its radial equation (`SkyJudge.cRadial`); its damped mode at rest forgets at the rate `m` exactly at critical damping
(`Slowing.cCritical`) and ever more slowly as the mass vanishes, the memory time growing as `1/m²` (`Slowing.cSlowing`);
and an interacting field's squared mass closes linearly at its critical coupling (`Critical.cGap`). What the chapters
refute is kept beside it in the book: one ladder of equal steps, one response shape, one operator for every level.
-/

namespace TTLib.Books.Physics.Thesis

open TTLib

def cThesis : Claim where
  id := "Physics.thesis"
  text := "The thesis as far as it is proved: the master equation's static Green's function with a mass is Yukawa's; \
    its damped mode forgets at the mass's rate exactly at critical damping and, overdamped, ever more slowly as the \
    mass vanishes (memory time as 1/m²); an interacting field's squared mass closes linearly at its critical coupling."
  statement := SkyJudge.cRadial.statement ∧ Slowing.cCritical.statement ∧ Slowing.cSlowing.statement ∧
    Critical.cGap.statement

instance : Witness cThesis := .of
  ⟨(inferInstance : Witness SkyJudge.cRadial).proof, (inferInstance : Witness Slowing.cCritical).proof,
   (inferInstance : Witness Slowing.cSlowing).proof, (inferInstance : Witness Critical.cGap).proof⟩

end TTLib.Books.Physics.Thesis
