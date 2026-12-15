/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import Lean.Data.Json
import TTLib.Concepts.Levels

/-!
# The spine: gravity against the grammar, level by level (Astrophysics and Cosmology)

The author's long-asked diagram as data. For each level above the planet, and each aspect of it, the standard
physics (equation ids in TTLib's catalogue or the Penrose index), the grammar's equation beside it, a verdict, and the
claims that back the verdict (claim ids; `TTLib.Books.AstrophysicsCosmology` checks each names a claim). Written to
`TTLib/data/spine.json` by `make ttlib`; the book's `{{Spine}}` macro draws it. The verdicts:

* `native`: the standard physics already is a Green's-function response problem; the grammar describes it correctly
  and adds nothing to it.
* `borrowed`: not a response problem, or not a linear one; the programme takes the physics as it is.
* `held`: a programme claim at that level passed a registered test.
* `refuted`: a programme claim at that level failed a test.
* `open`: a programme claim is stated and not yet tested.
-/

namespace TTLib.Books.AstrophysicsCosmology.Spine

inductive Verdict | native | borrowed | held | refuted | open
  deriving DecidableEq, Repr

def Verdict.word : Verdict → String
  | .native => "native" | .borrowed => "borrowed" | .held => "held" | .refuted => "refuted" | .open => "open"

structure Row where
  level : String
  aspect : String
  standard : List String
  grammar : List String
  verdict : Verdict
  backing : List String
  note : String
  deriving Repr

def rows : List Row := [
  ⟨"planetary", "free oscillations", ["astro-free-oscillation"], ["retarded-green-damped"], .native, ["AstrophysicsCosmology.linewidth-is-damping"],
    "the Earth's normal modes are the elastic Green's function's poles (Geophysics); each peak's width is its damping"⟩,
  ⟨"orbital-system", "the static pull", ["astro-poisson", "astro-kepler-third"], ["master-screened"],
    .native, ["Physics.gravity-newton"],
    "with no mass the static response is Newton's 1/r; G and the sign are inputs"⟩,
  ⟨"orbital-system", "the zoom as gravity's mass", ["astro-yukawa"], ["master-screened"], .refuted,
    ["Physics.g1-orbits", "Physics.g2-graviton", "Physics.gravity-massless"],
    "with the zoom's k as its mass, gravity would end at about sixty metres"⟩,
  ⟨"stellar", "structure", ["astro-hydrostatic"], [], .borrowed, [], "a balance, not a response"⟩,
  ⟨"stellar", "oscillations", ["astro-acoustic-cavity"], ["master-helmholtz"], .native, ["AstrophysicsCosmology.linewidth-is-damping"],
    "the p-modes are the acoustic cavity's normal modes; a mode's linewidth is its damping, exactly"⟩,
  ⟨"compact-object", "the ringdown", ["astro-ringdown"], ["retarded-green-damped"], .native,
    ["AstrophysicsCosmology.ringdown-poles", "AstrophysicsCosmology.ringdown-four-of-five"],
    "the quasinormal modes are the perturbation Green's function's poles; four of five GWTC-3 ringdowns ring as Kerr's"⟩,
  ⟨"compact-object", "the merger", ["astro-einstein-field"], [], .borrowed, [], "nonlinear: general relativity's own"⟩,
  ⟨"galactic-disc", "rotation: visible matter alone", ["astro-poisson"], ["master-screened"], .borrowed,
    ["AstrophysicsCosmology.s1-newton-fails"], "Newton on the visible matter falls short by a factor of about 2.7"⟩,
  ⟨"galactic-disc", "rotation: a scale from the Hubble rate", ["astro-radial-acceleration"], ["master-screened"], .held,
    ["AstrophysicsCosmology.s2-scale-describes", "AstrophysicsCosmology.s3-programme-scale"],
    "g† = cH₀/2π puts 78% of SPARC's points within 0.15 dex, as well as the fitted scale; dark matter is not ruled out"⟩,
  ⟨"galactic-halo", "rotation: a cold dark matter halo", ["astro-poisson"], [], .borrowed,
    ["AstrophysicsCosmology.c1-halo-describes", "AstrophysicsCosmology.c2-halo-matches-scale"],
    "a halo from standard relations, nothing fitted, describes 73% of SPARC's points, near the Hubble-rate scale's 78%: the data do not choose"⟩,
  ⟨"galaxy-cluster", "the mass: a scale from the Hubble rate", ["astro-radial-acceleration"], ["master-screened"],
    .refuted, ["AstrophysicsCosmology.x1-scale-clusters"],
    "on Vikhlinin's relaxed clusters g† = cH₀/2π falls short by a factor of about 1.75: none of ten within 0.15 dex"⟩,
  ⟨"galaxy-cluster", "the mass: the cosmic baryon fraction", ["astro-poisson"], [], .borrowed,
    ["AstrophysicsCosmology.x2-baryon-fraction", "AstrophysicsCosmology.x3-plugs-part"],
    "the gas and stars times Ω_m/Ω_b describe eight of ten clusters: where the galaxies did not choose, the clusters do"⟩,
  ⟨"galaxy-cluster", "collisions", ["astro-poisson", "astro-einstein-field"], [], .borrowed, [],
    "the Bullet Cluster: dark matter passes through; consistent with the programme, as with cold dark matter"⟩,
  ⟨"cosmic-filaments", "the acoustic ring", ["astro-sound-horizon"], ["master-klein-gordon"], .native,
    ["AstrophysicsCosmology.acoustic-green", "AstrophysicsCosmology.acoustic-at-filaments"],
    "the early plasma's Green's function: one poke's shell, frozen at 147 Mpc"⟩,
  ⟨"observable-universe", "linear growth", ["astro-linear-growth"], ["retarded-green-damped"], .native, ["AstrophysicsCosmology.growth-modes"],
    "each mode's growth is a second-order response with Hubble friction 2H: t^(2/3) and t^(-1)"⟩,
  ⟨"observable-universe", "the budget", ["penrose-27-friedmann-equation"], [], .refuted,
    ["Physics.p3-dm", "Physics.p3-b", "Physics.sky"], "3/11 and 1/22 each miss ACT's densities by more than 5 sigma"⟩,
  ⟨"cosmic-web", "the dark sector's field", ["astro-hubble-friction", "penrose-28-slow-roll-friedmann"],
    ["retarded-green-damped"], .open,
    ["AstrophysicsCosmology.friction-oscillates", "AstrophysicsCosmology.levels-switch-on",
      "AstrophysicsCosmology.f0-cores-fix-mass", "AstrophysicsCosmology.two-roles"],
    "frozen or oscillating by Hubble friction; not both at one mass; the galaxies' cores fix no mass, so none yet"⟩
]

/-- Every row's level is on the dial. -/
theorem rows_on_dial : rows.all (fun r => Levels.order.contains r.level) = true := by decide

/-- How many rows carry each verdict. -/
def count (v : Verdict) : Nat := (rows.filter (·.verdict == v)).length

/-- A held, refuted or open row names the claims that make it so. -/
theorem backed : (rows.filter (fun r => r.verdict == .refuted || r.verdict == .open || r.verdict == .held)).all (!·.backing.isEmpty) = true := by
  decide

open Lean in
def toJson : Json :=
  Json.arr (rows.map fun r => Json.mkObj [("level", r.level), ("aspect", r.aspect),
    ("standard", Json.arr (r.standard.map Json.str).toArray), ("grammar", Json.arr (r.grammar.map Json.str).toArray),
    ("verdict", r.verdict.word), ("backing", Json.arr (r.backing.map Json.str).toArray), ("note", r.note)]).toArray


end TTLib.Books.AstrophysicsCosmology.Spine
