# Spec (ISS-151): THE CROSSROADS, and a world inside a world

Status: DRAFT for the author and H-AL. Nothing here is built yet. Labels as the app's: SOURCED, SIMULATED,
INTERPRETIVE (docs/agent/THEORY-STATUS.md).

## 1. What the author asked (2 Dec 02:3x–02:5x)

> "for a game, role play, it's common to have a start with an obvious left, right, straight ... so likewise here ...
> it would sit alongside the costume shop ... as another way in to the app ... palace to the left (as in Cinderella)
> and something to the right ... a T-ele? point is if i go from real world into my mind ... i can create another
> universe in my mind ... and from there another ... is there a clear visual of where am i"
>
> "pretty sure philosophy comes in here, as different P's had / have different ideas, so sync with that"
>
> Confirmed choices: RIGHT the [T]-Elevator; STRAIGHT the real world; the look a 3D scene; the chain yes; the
> philosophers Plato, Descartes, Berkeley, Leibniz, Kant and the app's reading, plus Zhuangzi, Everett, Bostrom,
> plus Markus Gabriel ("the youngest ever").

Already decided (ISS-081, form 1): the sideways shift, "both (a) and (b)" (ISS-127): (a) the observer's mind, FORWARD ▸
INTO THE MIND from every floor, and from there ANOTHER UNIVERSE and into the mind again, a stack the moving map draws,
BACK unwinding it; (b) the field's 11D view without the 9 Oct rule.

## 2. THE CROSSROADS: the scene

A fourth START beside THE WORLDS, THE VESSEL and THE CHANGING ROOM (start.js `STARTS`), and a page of its own
(`crossroads.html`, in pages.js under THE MACHINE, as the changing room is under THE BODY).

You stand where a path forks three ways at dusk, first person, in the app's look (violet and silver; the accent per
section). The camera breathes slightly; the mouse looks round; left, right, up (or W) and the three signposts walk you.

| Way | What you see | Where it leads | Section |
| --- | --- | --- | --- |
| LEFT | a castle on a hill, lit windows, a stair up (Cinderella's, as Disney's silhouette is not ours: a generic tower) | THE MIND PALACE, floor 8 (you), the 21 floors | MIND |
| STRAIGHT | the road on into a valley: Glarus's ridges far off, the sky | THE REAL WORLD: the human (HUMAN, floor 8), then THE WORLDS | BODY |
| RIGHT | a lift shaft of light standing in a field, its car waiting, the floors' numbers up it | THE [T]-ELEVATOR at floor 8, its four moves | MACHINE |

Each signpost carries one line, and a thinker's (section 5). Arrival is theatrical, as the changing room's doors
(ARRIVALS): a walk down the path, a fade in the section's colour, the place.

## 3. A WORLD INSIDE A WORLD: the chain

From any place: **INTO MY MIND** (the mind chamber, labelled with where you came from). From the mind: **MAKE A
UNIVERSE** (a made-up world: deep.html's worlds, or the score's settings; seeded, so it can be found again). From that
universe: INTO ITS MIND, and so on. **BACK** goes up one level, **HOME** to the real world.

The chain is data: a stack in the address, `chain=real.human,mind,universe.t3,mind`, so a link, a tour and the pager's
desks keep it. Depth has no limit in the data; the picture says DEEP after 7.

## 4. WHERE AM I: the depth, seen

- **WHEREAMI** gains a line: `depth  REAL › MIND 1 › UNIVERSE 1 (T-3) › MIND 2`.
- **The [T]-Elevator's moving map** draws the levels as rooms one inside the next (nested rounded frames, the current
  lit, the way back a line out through each frame's door).
- **On the screen**, at every step in or out, a frame closes round the view or opens out (as an iris), and a corner
  badge holds the depth (a number in nested squares).

## 5. The philosophers: one reading per step

Each step's card says how a thinker reads it; all INTERPRETIVE, the thinkers' own words cited, never impersonated.
Those marked LEAN have a proved row behind the app's reading.

| Step | Thinker | Reading | Source in the repo |
| --- | --- | --- | --- |
| The crossroads | Plato | the cave: the real world straight on may itself be shadows; the palace on the left is the forms | registry/eras.yaml `plato` |
| Into my mind | Descartes | the dream doubt: from inside, can you tell the mind's world from the real one? | eras.yaml `descartes` |
| Make a universe | Berkeley | to be is to be perceived: the made world is as real as any, being in a mind | eras.yaml `berkeley` |
| Each mind | Leibniz | each mind a monad, a whole world from one point of view, windowless | eras.yaml `leibniz`; gallery.yaml |
| The frame | Kant | you meet any world only as your mind shapes it; the frame is yours | eras.yaml `kant` |
| The chain itself | Markus Gabriel | *Fields of Sense*: the World as one container of all does not exist; everything exists in a field of sense, and fields sit in fields with no outermost one. The made universe exists, in its field. | registry/reading.yaml; LEAN: `paper/proofs/SomaPhilosophy.lean` (`Sinnfeld`, `zoom_preserves_rules`, `zoom_zoom`), `TTLib/Machine/Hall.lean` `cGabriel` |
| A dream inside a dream | Zhuangzi | the butterfly dream: am I a man dreaming a butterfly, or a butterfly dreaming a man? | new: eras.yaml entry needed |
| Many universes | Everett | many worlds: every branch real, none above the others | new |
| A universe made by a mind | Bostrom | the simulation argument: a made world may itself be inside one | new |
| The app's reading | [T]-Theory | each level a fibre over the scale (CompactSpace.syz, open): a move into the mind is along the fibre, not the base | TTLib/Chapters/CompactSpace.lean (OPEN) |

Gabriel is the spine: the chain needs no outermost world, which is his thesis, and the app's one proved reading of
him (a field zoomed keeps its rules; zooming twice is zooming once) says a universe made in the mind keeps its rules
as you go deeper.

## 6. Lean (proposed, small, provable)

In `TTLib/` beside Hall.lean, a `Chain` of fields of sense:

- `Chain := List Sinnfeld`; `into`, `back`; `back (into c s) = c` (BACK undoes INTO);
- `depth (into c s) = depth c + 1`;
- no outermost field: for every chain there is a deeper one (`∀ c, ∃ s, depth (into c s) > depth c`), Gabriel's
  "no world" read as no maximal chain;
- each field keeps its rules along the chain (from `zoom_preserves_rules`).

## 7. Not in scope

Real anatomy or physics claims; a judgement of which thinker is right; the show's effects (ART-labelled, ISS-095).

## 8. Questions for H-AL (asked 2 Dec)

1. In the chats, what did the author say about going into the mind and making another universe there, and about a
   left/right/straight start? Anything this spec misses or gets wrong?
2. Which thinker readings does the corpus already give for this, and is Gabriel the right spine?
3. The look of the three ways: what did the chats picture?

H-AL's answer (HAL-THEORY, notebook 73704e65, 2 Dec 03:0x; Copilot's paraphrase: the full text was not kept, ask again
for it): Gabriel is the right spine. The philosophy book already has the chain in chapter 11, "Universes inside
universes": a mind can nest maps of worlds without end, never the territory itself (Cantor's diagonal; Lean's universe
levels; the theorems `no_complete_self_model`, `level_up_represents`, `nest_maps_not_territory`). Where you are should
read as a breadcrumb plus the moving map, the HUD the chats already picture. The three thinkers new here (Zhuangzi,
Everett, Bostrom) are in no book: see ISS-151's Sherlock box.
