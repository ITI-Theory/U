"""bait_floors.py: the fishing's bait from the floor type (TTLib/Chapters/Reading.lean; the author, 1 Dec: "if we are in some
way changing the base equation, does that mean (meta) Sherlock will auto start trying to find new physics ... go
fishing?"). Read off the model, so a change to the floor table changes the bait: `make -C sherlock fishing` builds it
first (Make remakes it whenever TTLib/Chapters/Reading.lean changes).

  1. the floors whose equation is of another form: linearised round a steady state, each falls into a form; the
     textbook's hint for which, to be fished for (a Lean row per floor closes it);
  2. the assumption the vector and tensor floors rest on (`Gauged`: the Lorenz and harmonic gauges), not proved here;
  3. the floors sharing a form, each pair a candidate for scale time's similarity (same shape on two clocks?).

    python sherlock/bait_floors.py      # -> bld/sherlock/bait-floors.md
"""
from __future__ import annotations

import re
from pathlib import Path

U = Path(__file__).resolve().parents[1]
LEAN = U / "TTLib" / "Chapters" / "Reading.lean"
OUT = U / "bld" / "sherlock" / "bait-floors.md"
FISH = U / "sherlock" / "Fishing"
ROW = r'\| "([a-z-]+)" => \.(\w+)'

# the textbook's hint for each floor of another form: what its equation becomes linearised round a steady state
HINTS = {
    "quantum-foam": "an amplitude ⟨x|G|x'⟩: the propagator of whatever field is chosen; massless (a free field) as the default",
    "string-boundary": "the worldsheet's log is the 2D massless propagator: massless, in two dimensions",
    "molecular": "Schrödinger's: oscillating where E > V (the wave), screened where E < V (the evanescent tail)",
    "human-vertebrate": "Langevin near a minimum is Ornstein-Uhlenbeck: a relaxation, screened (the well's curvature the mass)",
    "animal-swarm": "the flock's alignment linearised (Toner-Tu): sound-like modes, oscillating, damped",
    "society-city": "reaction-diffusion linearised round a stable state: (D∇² + f'(u*)) with f'(u*) < 0, screened",
    "planetary": "convection linearised (Rayleigh-Bénard): stable below onset (screened), growing rolls above it",
}


def tables() -> tuple[dict, dict, list]:
    src = LEAN.read_text(encoding="utf-8")
    block = lambda a, b: src[src.index(a):src.index(b, src.index(a))]
    form = dict(re.findall(ROW, block("def floorForm", "def floors")))
    rank = dict(re.findall(ROW, block("def floorRank", "opaque ComponentsObeyScalar")))
    floors = re.findall(r'"([a-z-]+)"', block("def floors", "def floorReading"))
    return form, rank, floors


def main() -> int:
    form, rank, floors = tables()
    fished = " ".join(p.read_text(encoding="utf-8") for p in FISH.glob("*.lean"))
    out = ["# The bait from the floor type", "",
           "Made by `sherlock/bait_floors.py` from `TTLib/Chapters/Reading.lean` (remade whenever the floor table changes; "
           "`make -C sherlock fishing` builds it first). A row in `sherlock/Fishing/` that names a floor closes its bait.", ""]
    other = [f for f in floors if form.get(f) == "other"]
    out += [f"## 1. Floors of another form ({len(other)}): linearise, then which form?", ""]
    for f in other:
        state = "a Fishing row names it" if f in fished else "open"
        out.append(f"- **{f}** ({rank.get(f, '?')}): {HINTS.get(f, 'no hint yet')}. *{state}*")
    gauged = [f for f in floors if rank.get(f) in ("vector", "tensor")]
    out += ["", f"## 2. The assumption the vector and tensor floors rest on ({len(gauged)} floors)", "",
            "`Reading.Gauged`: in the Lorenz gauge (electromagnetism) and the harmonic gauge (weak-field gravity) each "
            "component obeys the scalar equation (Jackson 6.3; Carroll 7.1). Assumed, not proved: a Lean derivation, "
            "even for Maxwell's equations alone, would witness it.", "",
            "- " + ", ".join(f"{f} ({rank[f]})" for f in gauged)]
    out += ["", "## 3. Floors sharing a form: similar in scale time?", "",
            "`ScaleTime.similar` holds for floors sharing a response shape; sharing a form is necessary, not enough. "
            "Each group below is a candidate: is their shape the same on their own clocks?", ""]
    for k in ("screened", "massless", "oscillating"):
        group = [f for f in floors if form.get(f) == k]
        out.append(f"- **{k}** ({len(group)}): {', '.join(group)}")
    web = U / "TTLib" / "Chapters" / "MTheoryWeb.lean"
    if web.exists():
        out += ["", "## 4. The fields M-theory has and T-Theory does not (TTLib/Chapters/MTheoryWeb.lean)", "",
                "`MTheoryWeb.t-to-m`: the dimensions and the metric are matched; the 3-form and the gravitino are not "
                "(`MTheoryWeb.fields-isomorphic` is open). Which floor's field would a 3-form be, and where would fermions "
                "enter? Each answer a Fishing row; supersymmetry follows only if both come."]
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(out) + "\n", encoding="utf-8", newline="\n")
    print(f"bait: {len(other)} floors of another form ({sum(f not in fished for f in other)} open), {len(gauged)} resting on Gauged -> {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
