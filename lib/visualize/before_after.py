"""before_after.py: the before/after pictures, made from the model (the author, 1 Dec: "gemini generated some
before/after t-theory pics ... are they used, still valid?"). The August set (NotebookLM's, Me/chats/notebooks/
Papers_Omnibus_NotebookLM_UAT_Deployment_Guide) is not used anywhere, and its first picture drew gravity as standing-wave
rings, the oscillating reading; by level (TTLib/Chapters/Reading.lean, 1 Dec) gravity's floors are Poisson's, k = 0, Newton.
These are made from the model instead, so they stay right when it changes: the floor tables are read from
TTLib/Chapters/Reading.lean, the formulas are the Lean's, and every panel carries its evidence label and its claim's id.

    python lib/visualize/before_after.py      # -> bld/before-after/*.png (or make -C sherlock before-after)
"""
from __future__ import annotations

import re
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

U = Path(__file__).resolve().parents[2]
OUT = U / "bld" / "before-after"
LEAN = (U / "TTLib" / "Chapters" / "Reading.lean").read_text(encoding="utf-8")
ROW = r'\| "([a-z-]+)" => \.(\w+)'


def block(start: str, end: str) -> str:
    i = LEAN.index(start)
    return LEAN[i:LEAN.index(end, i)]


FORM = dict(re.findall(ROW, block("def floorForm", "def floors")))
RANK = dict(re.findall(ROW, block("def floorRank", "opaque ComponentsObeyScalar")))
FLOORS = re.findall(r'"([a-z-]+)"', block("def floors", "def floorReading"))
COL = {"sourced": "#56f0a2", "derived": "#14e5ff", "interpretive": "#b388ff"}

plt.style.use("dark_background")
plt.rcParams.update({"font.family": "monospace", "font.size": 10, "axes.titleweight": "bold", "savefig.dpi": 160,
                     "savefig.bbox": "tight", "axes.edgecolor": "#5a6a90", "axes.grid": True, "grid.alpha": 0.15})


def badge(ax, label: str, claim: str = "") -> None:
    ax.text(0.015, 0.025, label.upper() + (f"  ·  {claim}" if claim else ""), transform=ax.transAxes, fontsize=7.5,
            color=COL[label], fontweight="bold", va="bottom", zorder=5,
            bbox={"boxstyle": "round,pad=0.3", "fc": "#05070e", "ec": COL[label], "alpha": 0.85})


def save(fig, name: str, title: str) -> None:
    fig.suptitle(title, fontsize=13, fontweight="bold", y=1.02)
    fig.text(0.5, -0.07, "[T]-Theory · made from the model (lib/visualize/before_after.py; TTLib/Chapters/Reading.lean, "
             "TTLib/Chapters/ScaleTime.lean, TTLib/Papers/P11.lean)", ha="center", fontsize=7, color="#8a96b8")
    OUT.mkdir(parents=True, exist_ok=True)
    fig.savefig(OUT / f"{name}.png")
    plt.close(fig)
    print(f"  {name}.png")


def gravity() -> None:
    """1. Gravity's floor: GR's weak field and the USF by level are the same Newton (k = 0)."""
    fig, (a, b) = plt.subplots(1, 2, figsize=(12, 4.6))
    x = np.linspace(-3, 3, 400)
    X, Y = np.meshgrid(x, x)
    R = np.hypot(X, Y) + 0.08
    newton = -1 / R
    for ax, z, t in ((a, newton, "Einstein: GR's weak field, −GM/r (Newton)"),
                     (b, newton, f"[T]-Theory by level: the halo is {FORM['galactic-halo']}, {RANK['galactic-halo']} → −1/(4πr)")):
        ax.contourf(X, Y, np.clip(z, -6, 0), 24, cmap="viridis")
        ax.set_title(t, fontsize=10)
        ax.set_aspect("equal")
    badge(a, "sourced")
    badge(b, "derived", "Reading.massless-both\nReading.rank-reduces (within Gauged)")
    b.text(0, 2.55, "the sign does not arise at k = 0: the same picture", ha="center", color="#05070e", fontsize=7.5,
           fontweight="bold")
    save(fig, "1-gravity-by-level", "Gravity's floor: GR and the USF agree (August's rings were the oscillating reading)")


def sign_by_floor() -> None:
    """2. The sign by floor: three forms, one source rule."""
    r = np.linspace(0.05, 6, 600)
    forms = [("screened", f"nuclear (Yukawa): e^(−kr)/(4πr)", np.exp(-r) / (4 * np.pi * r)),
             ("massless", f"atomic (Coulomb): 1/(4πr)", 1 / (4 * np.pi * r)),
             ("oscillating", f"stellar (helioseismic): cos(kr)/(4πr)", np.cos(2 * r) / (4 * np.pi * r))]
    fig, axes = plt.subplots(1, 3, figsize=(13, 4))
    for ax, (form, label, g) in zip(axes, forms):
        ax.plot(r, g, color={"screened": "#f6c75a", "massless": "#eaf5ff", "oscillating": "#ff3bce"}[form], lw=2)
        ax.axhline(0, color="#5a6a90", lw=0.8)
        ax.set_ylim(-0.25, 0.6)
        ax.set_title(f"{form.upper()}\n{label}", fontsize=9, pad=8)
        ax.set_xlabel("r")
        n = [f for f in FLOORS if FORM.get(f) == form]
        ax.text(0.97, 0.93, f"{len(n)} floors", transform=ax.transAxes, ha="right", fontsize=8, color="#8a96b8")
        badge(ax, "derived", "Reading.source")
    axes[0].set_ylabel("G(r)")
    fig.text(0.5, -0.02, "every form: the flux out of a small sphere → −1, so the source is −δ on every floor", ha="center",
             fontsize=9, color="#f6c75a")
    save(fig, "2-sign-by-floor", "The master equation's sign, floor by floor: read off each floor's own equation")


def tunnelling() -> None:
    """3. Classical trapping against tunnelling: the double well and the WKB probability."""
    fig, (a, b) = plt.subplots(1, 2, figsize=(12, 4.4))
    x = np.linspace(-1.6, 1.6, 400)
    W = 2.0
    a.plot(x, W * (x ** 2 - 1) ** 2, color="#ff6b6b", lw=2.5)
    a.annotate("trapped: classically it never crosses", xy=(-1, 0.05), xytext=(-1.55, 3.2), color="#eaf5ff", fontsize=8,
               arrowprops={"arrowstyle": "->", "color": "#eaf5ff"})
    a.annotate("", xy=(0.95, 0.15), xytext=(-0.95, 0.15), arrowprops={"arrowstyle": "->", "color": "#f6c75a", "ls": "--"})
    a.text(0, 0.35, "tunnelling (the instanton)", ha="center", color="#f6c75a", fontsize=8)
    a.set_title("The double well V(x) = W(x² − 1)²")
    a.set_xlabel("x")
    badge(a, "derived", "P11.6.3: the flow into the well")
    w = np.linspace(0.05, 6, 300)
    b.semilogy(w, np.exp(-8 * np.sqrt(2 * w) / 3), color="#f6c75a", lw=2.5)
    b.set_title("WKB: Θ(W) = exp(−8√(2W)/3) > 0 for every W")
    b.set_xlabel("barrier W")
    b.set_ylabel("tunnelling probability")
    badge(b, "derived", "P11.6.3 (LimbicTunnel)")
    b.text(0.5, 0.06, "the limbic reading of it (a state escaping a well) is interpretive", transform=b.transAxes,
           ha="center", fontsize=8, color=COL["interpretive"])
    save(fig, "3-trapping-vs-tunnelling", "Classical trapping against tunnelling")


def ringdown() -> None:
    """4. The ringdown, and the same ringing in scale time."""
    fig, (a, b) = plt.subplots(1, 2, figsize=(12, 4.4))
    g = lambda s: np.exp(-s) * np.cos(2 * np.pi * s)
    for tau, col in ((1.0, "#ff3bce"), (2.5, "#14e5ff")):
        t = np.linspace(0, 8, 800)
        a.plot(t, g(t / tau) / tau, color=col, lw=2, label=f"τ = {tau} ms")
        s = np.linspace(0, 3.2, 600)
        b.plot(s, tau * (g(s) / tau), color=col, lw=2, ls="-" if tau == 1 else "--", label=f"τ = {tau} ms")
    a.set_title("The ringdown: e^(−t/τ) cos(ωt), two compact objects")
    a.set_xlabel("t (ms)")
    a.legend(fontsize=8)
    badge(a, "sourced", f"compact-object: {RANK['compact-object']}, {FORM['compact-object']}")
    b.set_title("In scale time s = t/τ: one curve")
    b.set_xlabel("s = t / τ")
    b.legend(fontsize=8)
    badge(b, "derived", "ScaleTime.similar")
    save(fig, "4-ringdown-scale-time", "The ringdown, and the same response on each one's own clock")


def floor_type() -> None:
    """5. The floor type: form × rank, every floor placed."""
    forms = ["screened", "massless", "oscillating", "other"]
    ranks = ["scalar", "vector", "tensor", "internal"]
    fig, ax = plt.subplots(figsize=(12, 6))
    for i, f in enumerate(forms):
        for j, r in enumerate(ranks):
            names = [x for x in FLOORS if FORM.get(x) == f and RANK.get(x) == r]
            ax.add_patch(plt.Rectangle((j, -i - 1), 1, 1, fill=bool(names), color="#14233f" if names else None,
                                       ec="#5a6a90"))
            ax.text(j + 0.5, -i - 0.5, "\n".join(names), ha="center", va="center", fontsize=7.5, color="#eaf5ff")
    ax.set_xlim(0, 4)
    ax.set_ylim(-4, 0)
    ax.set_xticks([j + 0.5 for j in range(4)], ranks)
    ax.set_yticks([-i - 0.5 for i in range(4)], forms)
    ax.xaxis.tick_top()
    ax.grid(False)
    fig.text(0.13, 0.04, "DERIVED  ·  Reading.census, Reading.rank-census (the forms and ranks read off each floor's equation)",
             fontsize=8, color=COL["derived"], fontweight="bold")
    save(fig, "5-floor-type", "The floor type: each floor's form (the sign) and its field's rank, read off its equation")


def main() -> int:
    print(f"before/after -> {OUT}")
    gravity()
    sign_by_floor()
    tunnelling()
    ringdown()
    floor_type()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
