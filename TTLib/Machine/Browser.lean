/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import Mathlib.Logic.Equiv.Defs

/-!
# The academic dependent-type browser

The author, 1 Dec 2026: "for the academic dep type browser, if only physics is turned on we get the zoom op, right(ish)?
so say i turn on t-t, law, philosophy, etc ... surely i now have a new dep T, that still has the physics DP, plus more
... so we can summarize LOADS with the formal DT equ?". ISS-126's box (9): the app's layer switches are microtheories
opened; with only 4D physics on, all that is seen is 4D physics; a bridge is seen only with both its domains on.

With the domains `D` switched on, the browser's type at floor `σ` is

    Soma(D, σ) = Σ (φ : Field σ), Π d ∈ D, Layer(d, σ, φ)

the physical state and, for each domain on, a layer that depends on it (empty where a domain says nothing at that
floor). The author's own June form for the thesis (the Rosetta notebook: `PhDThesis := Σ d:D, Monograph(d)`,
`createThesis : M₁₁ → Π d:D, Monograph(d)`) is this over the domains alone; here it is over the floors too.

Proved once, for every model and every set of domains: with no domain on the browser is the physics (an equivalence);
the zoom's physical part is the physics' zoom; switching domains off commutes with the zoom (non-interference: the
domains add to the physics and never alter it); a bridge between two domains needs both on, and is the same whatever
else is on. The type gives coherence, not content: every layer is still to be filled, sourced or interpretive.
-/

namespace TTLib.Machine.Browser

open TTLib

/-- The domains a reader can switch on beside the physics: T-Theory's own, the books' (books/T-Theory), and
    M-theory's web (TTLib/Chapters/MTheoryWeb.lean, CompactSpace.lean; the author, 1 Dec). -/
inductive Domain where
  | tTheory | mathematics | neuroscience | computing | trauma | philosophy | complexSystems | musicArts
  | geophysics | society | economics | law | ppe | rewiring | mTheory
  deriving DecidableEq, Repr

def domains : List Domain :=
  [.tTheory, .mathematics, .neuroscience, .computing, .trauma, .philosophy, .complexSystems, .musicArts,
   .geophysics, .society, .economics, .law, .ppe, .rewiring, .mTheory]

/-- A model for the browser: the physics at each floor and its zoom, each domain's layer over the physical state, and
    how a layer travels with the zoom. -/
structure Model (Level : Type) where
  Field : Level → Type
  zoom : (n m : Level) → Field n → Field m
  Layer : Domain → (σ : Level) → Field σ → Type
  carry : (d : Domain) → (n m : Level) → (φ : Field n) → Layer d n φ → Layer d m (zoom n m φ)

variable {L : Type}

/-- The browser's type: the physical state and a layer for each domain on. -/
def Soma (M : Model L) (D : List Domain) (σ : L) : Type :=
  Σ φ : M.Field σ, (d : {d // d ∈ D}) → M.Layer d.1 σ φ

/-- The zoom on the whole: the physics zooms, each layer is carried along. -/
def Soma.zoom (M : Model L) (D : List Domain) (n m : L) (s : Soma M D n) : Soma M D m :=
  ⟨M.zoom n m s.1, fun d => M.carry d.1 n m s.1 (s.2 d)⟩

/-- Switching domains off: forget their layers. -/
def Soma.project (M : Model L) {D D' : List Domain} (h : ∀ d ∈ D, d ∈ D') (σ : L) (s : Soma M D' σ) : Soma M D σ :=
  ⟨s.1, fun d => s.2 ⟨d.1, h d.1 d.2⟩⟩

/-- Non-interference: switching domains off commutes with the zoom. -/
theorem non_interference (M : Model L) {D D' : List Domain} (h : ∀ d ∈ D, d ∈ D') (n m : L) (s : Soma M D' n) :
    Soma.project M h m (Soma.zoom M D' n m s) = Soma.zoom M D n m (Soma.project M h n s) := rfl

/-- The zoom's physical part is the physics' zoom, whatever is on. -/
theorem physics_part (M : Model L) (D : List Domain) (n m : L) (s : Soma M D n) :
    (Soma.zoom M D n m s).1 = M.zoom n m s.1 := rfl

/-- With no domain on, the browser is the physics. -/
def physicsOnly (M : Model L) (σ : L) : Soma M [] σ ≃ M.Field σ where
  toFun s := s.1
  invFun φ := ⟨φ, fun d => absurd d.2 (by simp)⟩
  left_inv s := Sigma.ext rfl (heq_of_eq (funext fun d => absurd d.2 (by simp)))
  right_inv _ := rfl

/-- A bridge between two domains: both their layers at once; it needs both on. -/
def bridge {M : Model L} {D : List Domain} {σ : L} (s : Soma M D σ) {d₁ d₂ : Domain} (h₁ : d₁ ∈ D) (h₂ : d₂ ∈ D) :
    M.Layer d₁ σ s.1 × M.Layer d₂ σ s.1 :=
  (s.2 ⟨d₁, h₁⟩, s.2 ⟨d₂, h₂⟩)

/-- A bridge is the same whatever else is on. -/
theorem bridge_stable (M : Model L) {D D' : List Domain} (h : ∀ d ∈ D, d ∈ D') {σ : L} (s : Soma M D' σ)
    {d₁ d₂ : Domain} (h₁ : d₁ ∈ D) (h₂ : d₂ ∈ D) :
    bridge (Soma.project M h σ s) h₁ h₂ = bridge s (h d₁ h₁) (h d₂ h₂) := rfl

def cNonInterference : Claim where
  id := "Browser.non-interference"
  text := "For every model and every set of domains, switching domains off commutes with the zoom: the domains add to \
    the physics and never alter it."
  statement := ∀ (L : Type) (M : Model L) (D D' : List Domain) (h : ∀ d ∈ D, d ∈ D') (n m : L) (s : Soma M D' n),
    Soma.project M h m (Soma.zoom M D' n m s) = Soma.zoom M D n m (Soma.project M h n s)

instance : Witness cNonInterference := .of fun _ M _ _ h n m s => non_interference M h n m s

def cPhysics : Claim where
  id := "Browser.physics"
  text := "With only the physics on the browser is the physics (an equivalence), and with any domains on the zoom's \
    physical part is the physics' zoom: the zoom operator, untouched."
  statement := (∀ (L : Type) (M : Model L) (σ : L), Nonempty (Soma M [] σ ≃ M.Field σ)) ∧
    ∀ (L : Type) (M : Model L) (D : List Domain) (n m : L) (s : Soma M D n), (Soma.zoom M D n m s).1 = M.zoom n m s.1

instance : Witness cPhysics := .of ⟨fun _ M σ => ⟨physicsOnly M σ⟩, fun _ M D n m s => physics_part M D n m s⟩

def cBridge : Claim where
  id := "Browser.bridge"
  text := "A bridge between two domains needs both on, and is the same whatever else is on."
  statement := ∀ (L : Type) (M : Model L) (D D' : List Domain) (h : ∀ d ∈ D, d ∈ D') (σ : L) (s : Soma M D' σ)
    (d₁ d₂ : Domain) (h₁ : d₁ ∈ D) (h₂ : d₂ ∈ D), bridge (Soma.project M h σ s) h₁ h₂ = bridge s (h d₁ h₁) (h d₂ h₂)

instance : Witness cBridge := .of fun _ M _ _ h _ s _ _ h₁ h₂ => bridge_stable M h s h₁ h₂

def cDomains : Claim where
  id := "Browser.domains"
  text := "Fifteen domains beside the physics: T-Theory's own, the books' and M-theory's web (1 Dec)."
  statement := domains.length = 15

instance : Witness cDomains := .of rfl

/-- The browser's claims. -/
def claims : List Claim := [cPhysics, cNonInterference, cBridge, cDomains]

#status claims

end TTLib.Machine.Browser
