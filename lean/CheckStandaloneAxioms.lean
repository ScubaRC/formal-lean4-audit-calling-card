import NarrowWaistAndLatticeConstantAudit
import Lean

open Lean in
#eval show CoreM Unit from do
  let env ← getEnv
  let allConsts := env.constants.fold (init := ([] : List (Name × ConstantInfo)))
    fun acc n ci => (n, ci) :: acc
  let mut thmCount := 0
  let mut declCount := 0
  let mut usedSet : List Name := []
  for (n, ci) in allConsts do
    if n.getRoot == `FormalMathAudit then
      declCount := declCount + 1
      if ci.isTheorem then
        thmCount := thmCount + 1
      let axs ← collectAxioms n
      for ax in axs do
        if !usedSet.contains ax then
          usedSet := ax :: usedSet
        if ax != `propext && ax != `Quot.sound then
          throwError s!"Non-constructive or unexpected axiom on {n}: {ax}"
  if thmCount == 0 then
    throwError "Expected nonzero theorem count in FormalMathAudit"
  IO.println s!"STANDALONE_AXIOM_AUDIT_PASS: declarations={declCount}, theorems={thmCount}, axioms={usedSet}, Classical.choice=0, sorryAx=0"
