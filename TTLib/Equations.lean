/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Equations.Master
import TTLib.Equations.Hopfield
import TTLib.Equations.Registry
import TTLib.Equations.Penrose
import TTLib.Equations.Books
import TTLib.Equations.Scaling
import TTLib.Equations.Course
import TTLib.Equations.Shared
import TTLib.Equations.NeuralField
import TTLib.Equations.Sync
import TTLib.Equations.Astro

/-!
# The programme's equations, all of them (TTLib)

One list of every `Equation`, family by family. Each id is unique; the export
(`TTLib/Tools/DataExport.lean`) writes this list for the papers, the books, the registry and the app.
-/

namespace TTLib

def catalogue : List Equation := Master.all ++ Hopfield.all ++ Books.all ++ Scaling.all ++ Registry.all ++ Penrose.all ++ Course.all ++ Shared.all ++ NeuralField.all ++ Sync.all ++ Astro.all

-- Every id once.
#guard (catalogue.map (·.id)).eraseDups.length == catalogue.length

-- A [T] form's baseline is an equation of the catalogue: a dangling or invented baseline does not compile.
#guard catalogue.all (fun e => e.baseline == "" || catalogue.any (·.id == e.baseline))

-- A symbol's meaning has no comma: the default "where ..." text joins the meanings with commas.
#guard catalogue.all fun e => e.symbols.all fun s => (s.meaning.splitOn ", ").length == 1

end TTLib
