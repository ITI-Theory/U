/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import TTLib.Core.Claims

/-!
# Evidence labels against computed states

The papers and books label their claims: `kernel-verified`, `derived-under-assumptions`, `simulated`,
`empirical-result`, `sourced`, `open-hypothesis`, `interpretive`. The labels and what each means are defined
here, once (`Label`, `labels`); `docs/agent/THEORY-STATUS.md` points here and explains their use. A label is what the document says of a claim; the state is what the model computes
(`#status`). `#labels ledger` sets them side by side, row by row, and says where they agree.

What agrees with what:
* `kernel-verified`: kernel-verified, with no context.
* `derived-under-assumptions`: derived under assumptions, or kernel-verified in a context (the
  assumptions as a class). Kernel-verified outright is **understated**: the label could be stronger.
* `simulated`, `empirical-result`, `sourced`: kernel-verified in a context (the run's or the
  source's record); open is **unrecorded** (no record in the model yet), not a disagreement.
* `open-hypothesis`, `interpretive`: open. Proved is **understated**.

Two ways to disagree. **Contradicted**: the model refutes the claim (or it is inconsistent, or a
frontier), whatever the label. **Unbacked**: the label is stronger than the state, a proof
promised that the model does not hold (`kernel-verified` on a claim that holds only in a context,
`derived-under-assumptions` on one with no witness): add the Lean, or weaken the label.
A row may carry two labels (`kernel-verified / derived-under-assumptions`): it agrees if either
does.
-/

namespace TTLib

/-- The evidence labels. -/
inductive Label where
  | kernelVerified | derivedUnderAssumptions | simulated | empiricalResult | sourced
  | openHypothesis | interpretive

/-- Each label as the documents write it, and what it means: the one definition of the labels. -/
def labels : List (Label × String × String) := [
  (.kernelVerified, "kernel-verified",
    "A named Lean theorem compiles without `sorry` or a programme axiom in the named proof surface."),
  (.derivedUnderAssumptions, "derived-under-assumptions",
    "A mathematical result follows from explicitly stated assumptions, axioms, or model choices."),
  (.simulated, "simulated", "A computational model or numerical experiment produced the stated output."),
  (.empiricalResult, "empirical-result", "A documented measurement or experiment produced the stated result."),
  (.sourced, "sourced", "A named paper, book or dataset outside the programme states it; cited, not derived here."),
  (.openHypothesis, "open-hypothesis", "A proposed claim with a stated path to formal or empirical discrimination."),
  (.interpretive, "interpretive", "A conceptual mapping, explanatory reading, or philosophical position.")]

#guard labels.length == 7

open Lean Meta Elab Command

/-- The verdict for one label: 0 agrees, 1 understated, 2 unrecorded, 3 unbacked, 4 contradicted. -/
def verdict (label : Name) (k : Nat) (inCtx : Bool) : Nat :=
  if k ≥ 2 && k != 3 then 4 else
  match label with
  | ``Label.kernelVerified => if k == 0 && !inCtx then 0 else 3
  | ``Label.derivedUnderAssumptions =>
    if k == 1 || (k == 0 && inCtx) then 0 else if k == 0 then 1 else 3
  | ``Label.simulated | ``Label.empiricalResult | ``Label.sourced =>
    if k == 0 && inCtx then 0 else if k == 3 then 2 else if k == 0 then 1 else 0
  | _ => if k == 3 then 0 else 1

def verdictWords : Nat → String
  | 0 => "agrees" | 1 => "understated" | 2 => "unrecorded" | 3 => "UNBACKED" | _ => "CONTRADICTED"

def labelWords : Name → String
  | ``Label.kernelVerified => "kernel-verified"
  | ``Label.derivedUnderAssumptions => "derived-under-assumptions"
  | ``Label.simulated => "simulated"
  | ``Label.empiricalResult => "empirical-result"
  | ``Label.sourced => "sourced"
  | ``Label.openHypothesis => "open-hypothesis"
  | _ => "interpretive"

/-- `#labels ledger`: each row's declared labels against its claim's computed state. -/
elab "#labels " t:term : command => liftTermElabM do
  let claimTy := mkConst ``TTLib.Claim
  let labelsTy := mkApp (mkConst ``List [Level.zero]) (mkConst ``TTLib.Label)
  let pairTy := mkApp2 (mkConst ``Prod [Level.zero, Level.zero]) labelsTy claimTy
  let e ← instantiateMVars (← Term.elabTermEnsuringType t
    (mkApp (mkConst ``List [Level.zero]) pairTy))
  let mut lines : Array MessageData := #[]
  let mut counts : Array Nat := #[0, 0, 0, 0, 0]
  for p in ← listElems e do
    let args := (← whnf p).getAppArgs
    let c := args[3]!
    let mut labels : Array Name := #[]
    for l in ← listElems args[2]! do
      if let some n := (← whnf l).constName? then labels := labels.push n
    let id ← strField ``TTLib.Claim.id c
    let (k, state) ← stateOf c
    let inCtx := (state.splitOn " in [").length > 1
    let v := (labels.map (verdict · k inCtx)).foldl min 4
    counts := counts.modify v (· + 1)
    let ls := " / ".intercalate (labels.map labelWords).toList
    lines := lines.push m!"{id}: {verdictWords v} (labelled {ls}; the model: {state})"
  logInfo (MessageData.joinSep lines.toList "\n" ++
    m!"\n{counts[0]!} agree, {counts[1]!} understated, {counts[2]!} unrecorded, " ++
    m!"{counts[3]!} unbacked, {counts[4]!} contradicted")

end TTLib
