/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims
import TTLib.Books.ComplexSystems.Traffic

/-!
# Complex Systems: the phantom jam as a pole, judged (ISS-176)

Registered before any code was written (ISSUES.md, ISS-176, commit c53e97c6); the record `Traffic` is written by
books/T-Theory/complex-systems/traffic_ov.py. Bando's optimal-velocity model on a ring of 50 cars; ring mode 1 grows
iff its linear margin 2 V'(h) cos^2(pi/N) - a is positive. A jam: the final speed spread above 0.1.

P1 (the threshold is the pole, small kicks): a jam iff the margin is positive, at every h except the two nearest each
change of the margin's sign. P2 (not only a pole, large kicks): a jam at one or more h where the margin is not
positive. P3, a check: no headway ever reaches zero (no car overtakes).
-/

namespace TTLib.Books.ComplexSystems.TrafficJudge

open TTLib Traffic

opaque runsObs : List Run

/-- The record, as the script wrote it. -/
class Recorded : Prop where
  runs : runsObs = Traffic.runs

/-- The record's order, checked: kick 0 then kick 1, h = 0.8 ... 3.4. -/
theorem order : Traffic.runs.map (fun r => (r.kick, r.h)) =
    [0, 1].flatMap fun k => (List.range 27).map fun i => (k, 80 + 10 * i) := rfl

def jam (r : Run) : Bool := 1000 < r.spread
def unstable (r : Run) : Bool := 0 < r.margin

def small (l : List Run) : List Run := l.filter (·.kick = 0)
def large (l : List Run) : List Run := l.filter (·.kick = 1)

/-- Run `i` of a sweep is next to a boundary if the margin's sign changes between it and a neighbour. -/
def nearBoundary (l : List Run) (i : Nat) : Bool :=
  (i + 1 < l.length && unstable (l.getD i default) != unstable (l.getD (i + 1) default)) ||
  (0 < i && unstable (l.getD (i - 1) default) != unstable (l.getD i default))

def agrees (l : List Run) : Bool :=
  (List.range l.length).all fun i => nearBoundary l i || jam (l.getD i default) == unstable (l.getD i default)

def cP1 : Claim where
  id := "ComplexSystems.p1-jam-is-pole"
  text := "Registered P1 (the threshold is the pole): after a small kick, the ring of 50 cars jams exactly where the \\
    linearised flow's first ring mode grows, at every headway but the two nearest each boundary."
  statement := ∀ [Recorded], agrees (small runsObs) = true
  denial := ∀ [Recorded], ¬ agrees (small runsObs) = true

instance : Witness cP1 := .of fun {h} => by
  rw [h.runs]; decide

def cP2 : Claim where
  id := "ComplexSystems.p2-not-only-a-pole"
  text := "Registered P2 (not only a pole): after a large kick, the ring jams at one or more headways where the \\
    linearised flow is stable: metastability, a fold beside the pole."
  statement := ∀ [Recorded], (large runsObs).any (fun r => jam r && !unstable r) = true
  denial := ∀ [Recorded], ¬ (large runsObs).any (fun r => jam r && !unstable r) = true

instance : Witness cP2 := .of fun {h} => by
  rw [h.runs]; decide

def cP3 : Claim where
  id := "ComplexSystems.p3-no-overtaking"
  text := "Registered P3, a check: in every run every headway stays positive; no car overtakes another."
  statement := ∀ [Recorded], runsObs.all (fun r => 0 < r.minHeadway) = true
  denial := ∀ [Recorded], ¬ runsObs.all (fun r => 0 < r.minHeadway) = true

instance : Witness cP3 := .of fun {h} => by
  rw [h.runs]; decide

def cExact : Claim where
  id := "ComplexSystems.traffic-exact"
  text := "What holds, beyond P1: after a small kick the ring jams at exactly the headways where the first ring mode \
    grows, 1.2 to 2.8, the boundaries included; after a large kick it jams also at 1.1, just inside the stable side \
    (margin -0.03), and nowhere else that is stable: a thin metastable band at the dense edge."
  statement := ∀ [Recorded], ((small runsObs).all fun r => jam r == unstable r) = true ∧
    ((large runsObs).filter fun r => jam r && !unstable r).map (·.h) = [110]

instance : Witness cExact := .of fun {h} => by
  rw [h.runs]; decide

def claims : List Claim := [cP1, cP2, cP3, cExact]

end TTLib.Books.ComplexSystems.TrafficJudge
