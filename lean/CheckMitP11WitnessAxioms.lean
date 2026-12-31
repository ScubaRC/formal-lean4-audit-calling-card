import Lean
import MitProject11StatementBridge

open Lean Elab Command

#eval show CommandElabM Unit from do
  let env ← getEnv
  let allowed : List Name := [`propext, `Classical.choice, `Quot.sound]
  let targets : List Name := [
    `w072955.w765667,
    `w193900.w765667,
    `w363960.w765667,
    `w310549.w765667,
    `w546447.w765667,
    `MitProject11StatementBridge.all_five_stock_project11_statements_proved
  ]
  for nm in targets do
    match env.find? nm with
    | none => throwError s!"FAIL: missing target theorem {nm}"
    | some ci =>
      match ci with
      | .thmInfo _ => pure ()
      | _ => throwError s!"FAIL: {nm} is not a kernel theorem (ConstantInfo.thmInfo)"
      let axs ← liftCoreM (Lean.collectAxioms nm)
      for ax in axs do
        if ax == `sorryAx then
          throwError s!"FAIL: {nm} depends on sorryAx"
        if !allowed.contains ax then
          throwError s!"FAIL: {nm} depends on non-standard axiom {ax}"
      IO.println s!"WITNESS_AXIOM_OK: {nm} -> axioms={axs.toList}"
  IO.println "MIT_P11_WITNESS_AXIOM_AUDIT_PASS: all 5 tightened endpoints + stock bridge verified (sorryAx=0)."
