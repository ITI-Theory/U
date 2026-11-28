/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTheory.Core
import TTheory.Atlas
import UsmData

/-!
# The visualisation contract: the core's concepts against the Soma Machine (ISS-127)

The author, 28 Nov: "run usc on usm to make sure that it doesnt just fit usf, but the right concepts
in USF/T-T are actually visualized in the USM ... where do we specify this?". Here: each concept of
the core (`TTheory.Core`) declares the views that must show it, and Lean decides each against the
Soma Machine's model (`UsmData`, generated from the app by `make -C sherlock usm`: its levels' rows
and its switches). A concept is a claim, "it is visualised", with `#status`'s words:

* kernel-verified: **shown**, every declared view exists in the app;
* open: **missing**, no view is declared yet (the default: a new concept is missing until shown);
* refuted: **wrong**, a declared view the app does not have.

`unclaimed` lists the app's switches that no concept declares: **unbacked** until a concept, or a
reason, is given. Run with `lake env lean TTheory/Contract.lean` (after `lake build UsmData`); not
imported by `TTheory`, since `UsmData` is generated.
-/

namespace TTheory.Contract

open TTheory

/-- A view of the Soma Machine. -/
inductive View where
  /-- every level has this row (physical, field, mind) -/
  | everyLevel (row : String)
  /-- one level's row -/
  | level (level row : String)
  /-- a switch of the page -/
  | switch (id : String)
  /-- an Atlas plate: captured from the app, at an explorer stop the app has -/
  | plate (id : String)
  deriving DecidableEq, Repr

/-- Does the app have the view (its model, `UsmData`)? -/
def View.inApp : View → Bool
  | .everyLevel r =>
    let levels := (UsmData.rows.map (·.level)).eraseDups
    levels.all fun l => UsmData.rows.any fun x => x.level == l && x.row == r
  | .level l r => UsmData.rows.any fun x => x.level == l && x.row == r
  | .switch t => UsmData.toggles.any (·.1 == t)
  | .plate p =>
    UsmData.plates.any fun x => x.1 == p && x.2.2 && UsmData.stops.contains x.2.1

/-- A concept's entry: the core claim and the views declared for it. -/
structure Entry where
  concept : Claim
  views : List View

/-- The contract, concept by concept. An empty list of views: none declared yet (missing). -/
def eDial : Entry := ⟨Core.cDial, [.everyLevel "physical"]⟩
def eW8 : Entry := ⟨Core.cW8, []⟩
def eScreened : Entry := ⟨Core.cScreened, [.everyLevel "field", .switch "lens-response"]⟩
def eOscillating : Entry := ⟨Core.cOscillating, [.everyLevel "field", .switch "lens-response"]⟩
def eAffect : Entry := ⟨Core.cAffect, [.everyLevel "field", .everyLevel "mind", .switch "t-theory"]⟩
def eAwe : Entry := ⟨Core.cAwe, []⟩

def entries : List Entry := [eDial, eW8, eScreened, eOscillating, eAffect, eAwe]

/-- Is a concept visualised: every view declared for it is in the app. -/
def visualised (e : Entry) : Prop := e.views ≠ [] ∧ e.views.all View.inApp = true

/-- A concept with no view declared: its visualisation is open. -/
opaque noViewYet (concept : String) : Prop

def claimOf (e : Entry) (decl : Bool) : Claim where
  id := "Contract." ++ e.concept.id.replace "Core." ""
  text := "Visualised: " ++ e.concept.text
  statement := if decl then visualised e else noViewYet e.concept.id

def cDial := claimOf eDial true
def cW8 := claimOf eW8 false
def cScreened := claimOf eScreened true
def cOscillating := claimOf eOscillating true
def cAffect := claimOf eAffect true
def cAwe := claimOf eAwe false

instance : Witness cDial := .of (show visualised eDial by unfold visualised; decide)
instance : Witness cScreened := .of (show visualised eScreened by unfold visualised; decide)
instance : Witness cOscillating := .of (show visualised eOscillating by unfold visualised; decide)
instance : Witness cAffect := .of (show visualised eAffect by unfold visualised; decide)

/-! ## The Atlas's plates

Each row of the Field Atlas that captions a plate (`TTheory.Atlas.plateRows`) is the plate's
claim; its view is the plate itself, captured from the app at a stop the app has. -/

/-- The plates whose view the app does not have (none, when every plate is shown). -/
def platesMissing : List String :=
  (Atlas.plateRows.filter fun r => !(View.plate r.2).inApp).map (·.2)

def cPlates : Claim where
  id := "Contract.atlas-plates"
  text := "Every plate of the Field Atlas is a view of the Soma Machine: captured from the app, \
    at an explorer stop the app has."
  statement := Atlas.plateRows.all (fun r => (View.plate r.2).inApp) = true

instance : Witness cPlates :=
  .of (show Atlas.plateRows.all (fun r => (View.plate r.2).inApp) = true by decide)

/-! ## Philosophy in the Soma Machine (ISS-127, the author's "be bold", 28 Nov)

Nine ideas for showing the philosophy volume in USM. Three rest on a theorem (the threshold, the
self-model that never completes, memory as a wake), so their concept is that claim; the others are
designs, so their concept is open. None has a view yet: each is missing until USM shows it, which
makes them USM's list of what to build. -/

opaque dreamsAreBlends : Prop
opaque twoScreensOneState : Prop
opaque cameraIsTheSubject : Prop
opaque hallOfPhilosophers : Prop
opaque epistemicLight : Prop
opaque bookIsAnImpulse : Prop

def idea (n : Nat) (text : String) (st : Prop) : Claim :=
  { id := s!"Idea.{n}", text := text, statement := st }

def ideas : List Claim :=
  [ idea 1 "The threshold as a sea surface: modes below move unseen, a crossing breaks into light."
      Books.cThreshold.statement,
    idea 2 "Dreams: warmer, looser, the surface porous; attractors rise and blend." dreamsAreBlends,
    idea 3 "Neutral monism as one state, two screens: physics left, mind right, one state."
      twoScreensOneState,
    idea 4 "The camera is the subject: fear narrows the view, awe widens it." cameraIsTheSubject,
    idea 5 "The self-model that never completes: USM inside USM, floor under floor."
      (Nonempty (type_of% @SomaPhilosophy.nest_maps_not_territory.{0})),
    idea 6 "Memory as a wake: nothing ripples ahead of now." P10.cRetarded.statement,
    idea 7 "A hall of philosophers: a door each, with its claim's live state." hallOfPhilosophers,
    idea 8 "Epistemic light: every element as bright as its computed state." epistemicLight,
    idea 9 "The book as an impulse: the text a source J(t), scrolling is time." bookIsAnImpulse ]

/-- Each idea, visualised: no view declared yet, so open (missing) until USM shows it. -/
def ideaClaims : List Claim :=
  ideas.map fun c => claimOf ⟨c, []⟩ false

def claims : List Claim :=
  [cDial, cW8, cScreened, cOscillating, cAffect, cAwe, cPlates] ++ ideaClaims

#status claims

/-- Switches that show no concept, with the reason: display (how, not what; `Usm.visible_display`
    proves a display option never changes what a level shows) or a tool for the developer. -/
def reasons : List (String × String) :=
  [("style-fluorescence", "display"), ("style-falsecolour", "display"), ("style-glow", "display"),
   ("style-motion", "display"), ("style-rhyme", "display"), ("contours", "display"),
   ("developer-sources", "developer")]

/-- The app's switches no concept declares and no reason covers: unbacked. -/
def unclaimed : List String :=
  let declared := entries.flatMap fun e => e.views.filterMap fun
    | .switch t => some t
    | _ => none
  (UsmData.toggles.map (·.1)).filter fun t =>
    !declared.contains t && !(reasons.map (·.1)).contains t

#eval unclaimed

#eval platesMissing

end TTheory.Contract
