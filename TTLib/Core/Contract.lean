/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Basic
import TTLib.Machine.Atlas
import UsmData

/-!
# The visualisation contract: the core's concepts against the Soma Machine (ISS-127)

The author, 28 Nov: "run usc on usm to make sure that it doesnt just fit usf, but the right concepts
in USF/T-T are actually visualized in the USM ... where do we specify this?". Here: each concept of
the core (`TTLib.Core`) declares the views that must show it, and Lean decides each against the
Soma Machine's model (`UsmData`, generated from the app by `make -C sherlock usm`: its levels' rows
and its switches). A concept is a claim, "it is visualised", with `#status`'s words:

* kernel-verified: **shown**, every declared view exists in the app;
* open: **missing**, no view is declared yet (the default: a new concept is missing until shown);
* refuted: **wrong**, a declared view the app does not have.

`unclaimed` lists the app's switches that no concept declares: **unbacked** until a concept, or a
reason, is given. Run with `lake env lean TTLib/Core/Contract.lean` (after `lake build UsmData`); not
imported by `TTLib`, since `UsmData` is generated.
-/

namespace TTLib.Contract

open TTLib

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
  /-- a setting of the page (a select: the eye, the HUD, W8) -/
  | setting (id : String)
  /-- one choice of a setting (the eye's FEELING, the screens' TWO) -/
  | choice (setting value : String)
  deriving DecidableEq, Repr

/-- Does the app have the view (its model, `UsmData`)? -/
def View.inApp : View → Bool
  | .everyLevel r =>
    let levels := (UsmData.rows.map (·.level)).eraseDups
    levels.all fun l => UsmData.rows.any fun x => x.level == l && x.row == r
  | .level l r => UsmData.rows.any fun x => x.level == l && x.row == r
  | .switch t => UsmData.toggles.any (·.1 == t)
  | .setting t => UsmData.settings.contains t
  | .choice t v => UsmData.settings.contains t && UsmData.choices.contains (t, v)
  | .plate p =>
    UsmData.plates.any fun x => x.1 == p && x.2.2 && UsmData.stops.contains x.2.1

/-- A concept's entry: the core claim and the views declared for it. -/
structure Entry where
  concept : Claim
  views : List View

/-- The contract, concept by concept. An empty list of views: none declared yet (missing).
    The dial, and the catalogue as a ladder with a branch (P11.cCatalogueRepaired: the USF MODEL universal-20-branch;
    the paper's order stays as universal-21). -/
def eDial : Entry := ⟨Core.cDial, [.everyLevel "physical", .switch "lens-physics",
  .choice "implementation" "universal-20-branch", .choice "implementation" "universal-21"]⟩
def eW8 : Entry := ⟨Core.cW8, [.choice "w8-mode" "grid", .choice "w8-mode" "chords"]⟩
def eScreened : Entry := ⟨Core.cScreened, [.everyLevel "field", .switch "lens-response", .choice "reading-mode" "screened"]⟩
def eOscillating : Entry := ⟨Core.cOscillating, [.everyLevel "field", .switch "lens-response",
  .choice "reading-mode" "oscillating"]⟩
def eAffect : Entry := ⟨Core.cAffect, [.everyLevel "field", .everyLevel "mind", .switch "t-theory"]⟩
def eAwe : Entry := ⟨Core.cAwe, [.plate "mind-chamber"]⟩
def eGrammar : Entry := ⟨Core.cGrammar, [.switch "lens-mirror"]⟩

def entries : List Entry := [eDial, eW8, eScreened, eOscillating, eAffect, eAwe, eGrammar]

/-- Is a concept visualised: every view declared for it is in the app. -/
def visualised (e : Entry) : Prop := e.views ≠ [] ∧ e.views.all View.inApp = true

/-- A concept with no view declared: its visualisation is open. -/
opaque noViewYet (concept : String) : Prop

def claimOf (e : Entry) (decl : Bool) : Claim where
  id := "Contract." ++ e.concept.id.replace "Core." ""
  text := "Visualised: " ++ e.concept.text
  statement := if decl then visualised e else noViewYet e.concept.id

def cDial := claimOf eDial true
def cW8 := claimOf eW8 true
def cScreened := claimOf eScreened true
def cOscillating := claimOf eOscillating true
def cAffect := claimOf eAffect true
def cAwe := claimOf eAwe true
def cGrammar := claimOf eGrammar true

instance : Witness cDial := .of (show visualised eDial by unfold visualised; decide)
instance : Witness cScreened := .of (show visualised eScreened by unfold visualised; decide)
instance : Witness cOscillating := .of (show visualised eOscillating by unfold visualised; decide)
instance : Witness cAffect := .of (show visualised eAffect by unfold visualised; decide)
instance : Witness cW8 := .of (show visualised eW8 by unfold visualised; decide)
instance : Witness cAwe := .of (show visualised eAwe by unfold visualised; decide)
instance : Witness cGrammar := .of (show visualised eGrammar by unfold visualised; decide)

/-! ## The Atlas's plates

Each row of the Field Atlas that captions a plate (`TTLib.Machine.Atlas.plateRows`) is the plate's
claim; its view is the plate itself, captured from the app at a stop the app has. -/

/-- The plates whose view the app does not have (none, when every plate is shown). -/
def platesMissing : List String :=
  (Machine.Atlas.plateRows.filter fun r => !(View.plate r.2).inApp).map (·.2)

def cPlates : Claim where
  id := "Contract.atlas-plates"
  text := "Every plate of the Field Atlas is a view of the Soma Machine: captured from the app, \
    at an explorer stop the app has."
  statement := Machine.Atlas.plateRows.all (fun r => (View.plate r.2).inApp) = true

instance : Witness cPlates :=
  .of (show Machine.Atlas.plateRows.all (fun r => (View.plate r.2).inApp) = true by decide)

/-! ## Philosophy in the Soma Machine (ISS-127, the author's "be bold", 28 Nov)

Nine ideas for showing the philosophy volume in USM. Three rest on a theorem (the threshold, the
self-model that never completes, memory as a wake), so their concept is that claim; the others are
designs, so their concept is open. Each idea's entry declares its views; an idea with none is missing
until USM shows it, which makes them USM's list of what to build. -/

opaque dreamsAreBlends : Prop
opaque twoScreensOneState : Prop
opaque cameraIsTheSubject : Prop
opaque hallOfPhilosophers : Prop
opaque epistemicLight : Prop
opaque bookIsAnImpulse : Prop

def idea (n : Nat) (text : String) (st : Prop) : Claim :=
  { id := s!"Idea.{n}", text := text, statement := st }

/-- Each idea's views: (1) the mind chamber's gold threshold plane; (2) DREAM's four readings (a state, a
    drift, a lens, a place); (3) the SCREENS setting's TWO; (4) the EYE's FEELING; (5) SELF's nest (the machine inside itself, the last floor empty); (6) the mind
    chamber's echoes (the memory kernel); (7) HALL's 3D hall and quiet map (TTLib.Machine.Hall's doors); (8) the city
    of code's towers coloured by state; (9) BOOK's three readings (beside, cinema, follow). -/
def eIdea1 : Entry := ⟨idea 1 "The threshold as a sea surface: modes below move unseen, a crossing breaks \
  into light." Books.cThreshold.statement, [.plate "mind-chamber"]⟩
def eIdea2 : Entry := ⟨idea 2 "Dreams: warmer, looser, the surface porous; attractors rise and blend."
  dreamsAreBlends, [.choice "dream-mode" "state", .choice "dream-mode" "idle", .choice "dream-mode" "lens",
    .choice "dream-mode" "place"]⟩
def eIdea3 : Entry := ⟨idea 3 "Neutral monism as one state, two screens: physics left, mind right, one state."
  twoScreensOneState, [.choice "screens-mode" "two"]⟩
def eIdea4 : Entry := ⟨idea 4 "The camera is the subject: fear narrows the view, awe widens it."
  cameraIsTheSubject, [.choice "eye-mode" "feeling"]⟩
def eIdea5 : Entry := ⟨idea 5 "The self-model that never completes: USM inside USM, floor under floor."
  (Nonempty (type_of% @SomaPhilosophy.nest_maps_not_territory.{0})), [.choice "self-mode" "nest"]⟩
def eIdea6 : Entry := ⟨idea 6 "Memory as a wake: nothing ripples ahead of now." Papers.P10.cRetarded.statement,
  [.plate "mind-chamber"]⟩
def eIdea7 : Entry := ⟨idea 7 "A hall of philosophers: a door each, with its claim's live state."
  hallOfPhilosophers, [.choice "hall-mode" "hall", .choice "hall-mode" "map"]⟩
def eIdea8 : Entry := ⟨idea 8 "Epistemic light: every element as bright as its computed state."
  epistemicLight, [.plate "city"]⟩
def eIdea9 : Entry := ⟨idea 9 "The book as an impulse: the text a source J(t), scrolling is time."
  bookIsAnImpulse, [.choice "book-mode" "side", .choice "book-mode" "cinema", .choice "book-mode" "follow"]⟩

def ideaEntries : List Entry :=
  [eIdea1, eIdea2, eIdea3, eIdea4, eIdea5, eIdea6, eIdea7, eIdea8, eIdea9]

def cIdea1 := claimOf eIdea1 true
def cIdea2 := claimOf eIdea2 true
def cIdea3 := claimOf eIdea3 true
def cIdea4 := claimOf eIdea4 true
def cIdea5 := claimOf eIdea5 true
def cIdea6 := claimOf eIdea6 true
def cIdea7 := claimOf eIdea7 true
def cIdea8 := claimOf eIdea8 true
def cIdea9 := claimOf eIdea9 true

instance : Witness cIdea1 := .of (show visualised eIdea1 by unfold visualised; decide)
instance : Witness cIdea2 := .of (show visualised eIdea2 by unfold visualised; decide)
instance : Witness cIdea3 := .of (show visualised eIdea3 by unfold visualised; decide)
instance : Witness cIdea4 := .of (show visualised eIdea4 by unfold visualised; decide)
instance : Witness cIdea5 := .of (show visualised eIdea5 by unfold visualised; decide)
instance : Witness cIdea6 := .of (show visualised eIdea6 by unfold visualised; decide)
instance : Witness cIdea7 := .of (show visualised eIdea7 by unfold visualised; decide)
instance : Witness cIdea8 := .of (show visualised eIdea8 by unfold visualised; decide)
instance : Witness cIdea9 := .of (show visualised eIdea9 by unfold visualised; decide)

def ideaClaims : List Claim := [cIdea1, cIdea2, cIdea3, cIdea4, cIdea5, cIdea6, cIdea7, cIdea8, cIdea9]

/-- Every idea that declares views has them all in the app. -/
theorem ideas_shown :
    (ideaEntries.filter (!·.views.isEmpty)).all (fun e => e.views.all View.inApp) = true := by
  decide

def claims : List Claim :=
  [cDial, cW8, cScreened, cOscillating, cAffect, cAwe, cGrammar, cPlates] ++ ideaClaims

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

end TTLib.Contract
