/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Books.Geophysics.Catalogue

/-! The sensitivity study, summarised: the Swiss catalogue under three registered variants (Mc by b-value
    stability, Mc by goodness of fit, the catalogue declustered); written by
    books/T-Theory/geophysics/sed_sensitivity.py; do not edit. Judged in `Data.lean`. -/

namespace TTLib.Books.Geophysics.Sensitivity

open TTLib.Books.Geophysics.Catalogue

/-- The catalogue's events, and those left after declustering. -/
def catalogued : ℕ := 15444
def declustered : ℕ := 9541

def mbs_switzerland : Region := ⟨"mbs-switzerland", 15444, (16000 / 10000 : ℚ), 2660, (20105 / 10000 : ℚ), (9431 / 10000 : ℚ), (9086 / 10000 : ℚ), (9788 / 10000 : ℚ)⟩

def gft_switzerland : Region := ⟨"gft-switzerland", 15444, (15000 / 10000 : ℚ), 3221, (19216 / 10000 : ℚ), (9209 / 10000 : ℚ), (8917 / 10000 : ℚ), (9520 / 10000 : ℚ)⟩

def decl_switzerland : Region := ⟨"decl-switzerland", 9541, (10000 / 10000 : ℚ), 5199, (15283 / 10000 : ℚ), (7510 / 10000 : ℚ), (7332 / 10000 : ℚ), (7693 / 10000 : ℚ)⟩

def mbs_valais : Region := ⟨"mbs-valais", 6019, (14000 / 10000 : ℚ), 1082, (18128 / 10000 : ℚ), (9383 / 10000 : ℚ), (8846 / 10000 : ℚ), (9949 / 10000 : ℚ)⟩

def gft_valais : Region := ⟨"gft-valais", 6019, (8000 / 10000 : ℚ), 3427, (12573 / 10000 : ℚ), (8562 / 10000 : ℚ), (8273 / 10000 : ℚ), (8859 / 10000 : ℚ)⟩

def decl_valais : Region := ⟨"decl-valais", 3656, (8000 / 10000 : ℚ), 2202, (12843 / 10000 : ℚ), (8128 / 10000 : ℚ), (7818 / 10000 : ℚ), (8446 / 10000 : ℚ)⟩

def mbs_foreland : Region := ⟨"mbs-foreland", 1670, (16000 / 10000 : ℚ), 392, (20536 / 10000 : ℚ), (8624 / 10000 : ℚ), (7827 / 10000 : ℚ), (9453 / 10000 : ℚ)⟩

def decl_foreland : Region := ⟨"decl-foreland", 1188, (11000 / 10000 : ℚ), 637, (16614 / 10000 : ℚ), (7103 / 10000 : ℚ), (6637 / 10000 : ℚ), (7652 / 10000 : ℚ)⟩

def mbs_glarus : Region := ⟨"mbs-glarus", 866, (14000 / 10000 : ℚ), 259, (18255 / 10000 : ℚ), (9134 / 10000 : ℚ), (8072 / 10000 : ℚ), (10449 / 10000 : ℚ)⟩

def decl_glarus : Region := ⟨"decl-glarus", 324, (10000 / 10000 : ℚ), 208, (15284 / 10000 : ℚ), (7509 / 10000 : ℚ), (6618 / 10000 : ℚ), (8636 / 10000 : ℚ)⟩

/-- The variants whose registered criterion is never met in a region: no Mc, no b. -/
def undefinedVariants : List String := ["gft-foreland", "gft-glarus"]

end TTLib.Books.Geophysics.Sensitivity
